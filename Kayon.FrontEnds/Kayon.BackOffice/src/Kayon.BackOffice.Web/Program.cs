using Kayon.BackOffice.Infrastructure.Extensions;
using Kayon.BackOffice.Web.Components;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.DataProtection;
using MudBlazor.Services;
using Serilog;

Log.Logger = new LoggerConfiguration()
    .ReadFrom.Configuration(new ConfigurationBuilder()
        .AddJsonFile("appsettings.json")
        .AddJsonFile($"appsettings.{Environment.GetEnvironmentVariable("ASPNETCORE_ENVIRONMENT") ?? "Production"}.json", optional: true)
        .Build())
    .Enrich.FromLogContext()
    .CreateLogger();

try
{
    var builder = WebApplication.CreateBuilder(args);
    builder.Host.UseSerilog();

    // Razor + Blazor Interactive Server
    builder.Services.AddRazorComponents()
        .AddInteractiveServerComponents();

    // MudBlazor UI
    builder.Services.AddMudServices();

    // Auth — Blazor Server requiert AddAuthentication + AddAuthorization (pas AddAuthorizationCore)
    builder.Services.AddAuthentication("BlazorCookies")
        .AddCookie("BlazorCookies", options =>
        {
            options.LoginPath = "/login";
        });

    builder.Services.AddAuthorization(options =>
    {
        options.AddPolicy("SuperAdmin", policy =>
            policy.RequireClaim("role", "superadmin"));

        // Pas de FallbackPolicy — l'auth est gérée par [Authorize] et AuthorizeRouteView dans Blazor
    });


    // Configure le HttpClient "KayonApi" avec l'URL de base depuis la configuration
    var kayonApiBaseUrl = builder.Configuration["KayonApi:BaseUrl"];
    if (!string.IsNullOrWhiteSpace(kayonApiBaseUrl))
    {
        builder.Services.AddHttpClient("KayonApi", client =>
        {
            client.BaseAddress = new Uri(kayonApiBaseUrl);
        });
    }

    // Infrastructure (HTTP clients, services)
    builder.Services.AddInfrastructure(builder.Configuration);

    // Ajoute le support des controllers API
    builder.Services.AddControllers();

    // Persister les clés DataProtection dans Azure Blob Storage
    // Évite l'invalidation des cookies à chaque redémarrage du container
    var storageConn = builder.Configuration["StorageSettings__AzureConnectionString"]
                   ?? builder.Configuration["StorageSettings:AzureConnectionString"];

    if (!string.IsNullOrWhiteSpace(storageConn))
    {
        var blobClient = new Azure.Storage.Blobs.BlobContainerClient(storageConn, "dataprotection");
        blobClient.CreateIfNotExists();
        builder.Services.AddDataProtection()
            .PersistKeysToAzureBlobStorage(blobClient.GetBlobClient("keys.xml"))
            .SetApplicationName("kayon-backoffice");
    }
    else
    {
        // Fallback local (dev uniquement)
        builder.Services.AddDataProtection()
            .PersistKeysToFileSystem(new System.IO.DirectoryInfo("/app/dataprotection-keys"))
            .SetApplicationName("kayon-backoffice");
    }

    var app = builder.Build();

    if (!app.Environment.IsDevelopment())
    {
        app.UseExceptionHandler("/Error", createScopeForErrors: true);
        app.UseHsts();
        app.UseHttpsRedirection();
    }

    // Fichiers statiques AVANT l'auth — sinon FallbackPolicy bloque les JS/CSS
    app.MapStaticAssets();

    app.UseAuthentication();
    app.UseAntiforgery();

    // Expose les endpoints API (controllers)
    app.MapControllers();

    // Health check endpoint pour les probes Container Apps
    app.MapGet("/health", () => Results.Ok(new { status = "healthy" }));

    app.MapRazorComponents<App>()
        .AddInteractiveServerRenderMode();

    app.Run();
}
catch (Exception ex)
{
    Log.Fatal(ex, "Application terminated unexpectedly");
}
finally
{
    Log.CloseAndFlush();
}
