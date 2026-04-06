// Programme principal d'entrée pour Kayon.Documents.Api
// Configuration des services, middleware et base de données MongoDB

using MongoDB.Driver;
using Microsoft.AspNetCore.Authentication.JwtBearer;
using Microsoft.IdentityModel.Tokens;
using System.Text;
using System.Text.Json.Serialization;
using Kayon.Documents.Api.Configurations;
using Kayon.Documents.Api.Middleware;
using Kayon.Documents.Api.Services;
using Kayon.Documents.Api.Repositories;
using Kayon.Documents.Api.UseCases;
using FluentValidation;
using Serilog;
using Microsoft.AspNetCore.HttpOverrides;


Console.WriteLine("=== DEMARRAGE Kayon.Documents.Api ===");
try
{
    Log.Logger = new LoggerConfiguration().WriteTo.Console().CreateBootstrapLogger();

    var builder = WebApplication.CreateBuilder(args);

    builder.Host.UseSerilog((ctx, cfg) =>
    {
        cfg.ReadFrom.Configuration(ctx.Configuration)
           .WriteTo.Console();

        var aiConn = ctx.Configuration["ApplicationInsights:ConnectionString"];
        if (!string.IsNullOrWhiteSpace(aiConn))
            cfg.WriteTo.ApplicationInsights(aiConn, TelemetryConverter.Traces);
    });

    Console.WriteLine("[LOG] Configuration chargée, début configuration des services...");

#region Configuration des services

// Configuration MongoDB
builder.Services.Configure<MongoDbSettings>(
    builder.Configuration.GetSection("MongoDbSettings"));

// Configuration Storage
builder.Services.Configure<StorageSettings>(
    builder.Configuration.GetSection("StorageSettings"));



var storageSettings = builder.Configuration.GetSection("StorageSettings").Get<StorageSettings>()
    ?? new StorageSettings();
// LOGS détaillés pour toutes les variables critiques
Console.WriteLine($"[LOG] StorageSettings.Provider: {storageSettings.Provider}");
Console.WriteLine($"[LOG] StorageSettings.LocalRootPath: {storageSettings.LocalRootPath}");
Console.WriteLine($"[LOG] StorageSettings.PublicBaseUrl: {storageSettings.PublicBaseUrl}");
Console.WriteLine($"[LOG] StorageSettings.AzureBlobConnectionString: {(string.IsNullOrWhiteSpace(storageSettings.AzureBlobConnectionString) ? "NULL/EMPTY" : "***")}");
Console.WriteLine($"[LOG] StorageSettings.AzureContainer: {storageSettings.AzureContainer}");
Console.WriteLine($"[LOG] MongoDbSettings.ConnectionString: {builder.Configuration["MongoDbSettings:ConnectionString"]}");
Console.WriteLine($"[LOG] MongoDbSettings.DatabaseName: {builder.Configuration["MongoDbSettings:DatabaseName"]}");
Console.WriteLine($"[LOG] JwtSettings.SecretKey: {(string.IsNullOrWhiteSpace(builder.Configuration["JwtSettings:SecretKey"]) ? "NULL/EMPTY" : "***")}");
Console.WriteLine($"[LOG] JwtSettings.Issuer: {builder.Configuration["JwtSettings:Issuer"]}");
Console.WriteLine($"[LOG] JwtSettings.Audience: {builder.Configuration["JwtSettings:Audience"]}");
Console.WriteLine($"[LOG] SuperAdminApiKey: {(string.IsNullOrWhiteSpace(builder.Configuration["SuperAdminApiKey"]) ? "NULL/EMPTY" : "***")}");

// Configuration JWT
builder.Services.Configure<JwtSettings>(
    builder.Configuration.GetSection("JwtSettings"));

// Configuration Documents
builder.Services.Configure<DocumentSettings>(
    builder.Configuration.GetSection("DocumentSettings"));

// Client MongoDB - Singleton car coûteux à créer
builder.Services.AddSingleton<IMongoClient>(serviceProvider =>
{
    var mongoSettings = builder.Configuration.GetSection("MongoDbSettings").Get<MongoDbSettings>();
    var clientSettings = MongoClientSettings.FromConnectionString(mongoSettings!.ConnectionString);

    clientSettings.ClusterConfigurator = cb =>
    {
        cb.Subscribe<MongoDB.Driver.Core.Events.CommandSucceededEvent>(e =>
        {
            if (e.Duration > TimeSpan.FromMilliseconds(500))
                Log.Warning("[MongoDB] Commande lente {CommandName} ({Duration}ms)", e.CommandName, e.Duration.TotalMilliseconds);
        });
        cb.Subscribe<MongoDB.Driver.Core.Events.CommandFailedEvent>(e =>
        {
            Log.Error(e.Failure, "[MongoDB] Commande échouée {CommandName}", e.CommandName);
        });
    };

    return new MongoClient(clientSettings);
});

// Base de données MongoDB - Scoped car liée à la requête
builder.Services.AddScoped<IMongoDatabase>(serviceProvider =>
{
    var client = serviceProvider.GetRequiredService<IMongoClient>();
    var settings = builder.Configuration.GetSection("MongoDbSettings").Get<MongoDbSettings>();
    return client.GetDatabase(settings!.DatabaseName);
});

// HealthChecks avancés
builder.Services.AddHealthChecks()
    .AddCheck<Kayon.Documents.Api.HealthChecks.MongoHealthCheck>("mongodb");

// Repositories - Scoped
builder.Services.AddScoped<IDocumentTemplateRepository, DocumentTemplateRepository>();

// Use cases - Scoped
builder.Services.AddScoped<GetDocumentTemplateUseCase>();
builder.Services.AddScoped<ListDocumentTemplatesUseCase>();
builder.Services.AddScoped<UploadHtmlTemplateUseCase>();
builder.Services.AddScoped<UpdateDocumentTemplateUseCase>();
builder.Services.AddScoped<UpdateHtmlContentUseCase>();
builder.Services.AddScoped<DeleteDocumentTemplateUseCase>();
builder.Services.AddScoped<MakeDocumentTemplateGlobalUseCase>();
builder.Services.AddScoped<MakeDocumentTemplatesGlobalUseCase>();

// Services métier - Scoped
builder.Services.AddScoped<IDocumentGenerationService, DocumentGenerationService>();
builder.Services.AddScoped<IHtmlTemplateService, HtmlTemplateService>();
builder.Services.AddScoped<IHtmlValidationService, HtmlValidationService>();
builder.Services.AddScoped<IDefaultGlobalTemplateSeeder, DefaultGlobalTemplateSeeder>();
builder.Services.AddSingleton<IPdfConverterService, PdfConverterService>();
builder.Services.AddScoped<IFileStorageService, LocalFileStorageService>(); // Peut être remplacé par AzureBlobFileStorageService
if (storageSettings.Provider.Equals("Local", StringComparison.OrdinalIgnoreCase))
{
    builder.Services.AddScoped<IBlobStorageService, LocalBlobStorageService>();
}
else
{
    builder.Services.AddScoped<IBlobStorageService, BlobStorageService>();

    // Azure Blob Storage Client - Singleton
    builder.Services.AddSingleton(serviceProvider =>
    {
        var settings = serviceProvider.GetRequiredService<Microsoft.Extensions.Options.IOptions<StorageSettings>>().Value;
        return new Azure.Storage.Blobs.BlobServiceClient(settings.AzureBlobConnectionString);
    });
}

// FluentValidation pour la validation des données
builder.Services.AddValidatorsFromAssemblyContaining<Program>();

// Contrôleurs API
builder.Services.AddControllers()
    .AddJsonOptions(options =>
    {
        // Accept enum values as strings in requests/responses
        options.JsonSerializerOptions.Converters.Add(new JsonStringEnumConverter());
    });

builder.Services.AddHttpContextAccessor();

// Configuration CORS pour Flutter/Web
builder.Services.AddCors(options =>
{
    options.AddPolicy("DefaultPolicy", policy =>
    {
        policy.AllowAnyOrigin()      // En production, spécifier les domaines autorisés
              .AllowAnyMethod()       // GET, POST, PUT, DELETE, etc.
              .AllowAnyHeader();      // Authorization, Content-Type, etc.
    });
});

// Configuration de l'authentification JWT
var jwtSettings = builder.Configuration.GetSection("JwtSettings").Get<JwtSettings>();
builder.Services.AddAuthentication(JwtBearerDefaults.AuthenticationScheme)
    .AddJwtBearer(options =>
    {
        options.TokenValidationParameters = new TokenValidationParameters
        {
            ValidateIssuer = true,
            ValidateAudience = true,
            ValidateLifetime = true,
            ValidateIssuerSigningKey = true,
            ValidIssuer = jwtSettings!.Issuer,
            ValidAudience = jwtSettings.Audience,
            IssuerSigningKey = new SymmetricSecurityKey(Encoding.UTF8.GetBytes(jwtSettings.SecretKey)),
            ClockSkew = TimeSpan.FromSeconds(Math.Max(0, jwtSettings.ClockSkewSeconds)),
            RoleClaimType = "role",
            NameClaimType = "name"
        };
        options.MapInboundClaims = false;
    });

// Swagger pour la documentation API
builder.Services.AddEndpointsApiExplorer();
builder.Services.AddSwaggerGen(c =>
{
    c.SwaggerDoc("v1", new() { Title = "Kayon Documents API", Version = "v1" });

    // Clé super admin pour opérations sensibles (X-Super-Admin-Key)
    c.AddSecurityDefinition("SuperAdminKey", new Microsoft.OpenApi.Models.OpenApiSecurityScheme
    {
        Description = "Clé super admin pour ops (X-Super-Admin-Key)",
        In = Microsoft.OpenApi.Models.ParameterLocation.Header,
        Name = "X-Super-Admin-Key",
        Type = Microsoft.OpenApi.Models.SecuritySchemeType.ApiKey,
        Scheme = "SuperAdminKey"
    });

    c.AddSecurityRequirement(new Microsoft.OpenApi.Models.OpenApiSecurityRequirement
    {
        {
            new Microsoft.OpenApi.Models.OpenApiSecurityScheme
            {
                Reference = new Microsoft.OpenApi.Models.OpenApiReference
                {
                    Type = Microsoft.OpenApi.Models.ReferenceType.SecurityScheme,
                    Id = "SuperAdminKey"
                },
                Scheme = "SuperAdminKey",
                Name = "X-Super-Admin-Key",
                In = Microsoft.OpenApi.Models.ParameterLocation.Header,
            },
            Array.Empty<string>()
        }
    });

    // Configuration JWT dans Swagger
    c.AddSecurityDefinition("Bearer", new Microsoft.OpenApi.Models.OpenApiSecurityScheme
    {
        Description = "JWT Authorization header using the Bearer scheme. Example: \"Authorization: Bearer {token}\"",
        Name = "Authorization",
        In = Microsoft.OpenApi.Models.ParameterLocation.Header,
        Type = Microsoft.OpenApi.Models.SecuritySchemeType.ApiKey,
        Scheme = "Bearer"
    });

    c.AddSecurityRequirement(new Microsoft.OpenApi.Models.OpenApiSecurityRequirement
    {
        {
            new Microsoft.OpenApi.Models.OpenApiSecurityScheme
            {
                Reference = new Microsoft.OpenApi.Models.OpenApiReference
                {
                    Type = Microsoft.OpenApi.Models.ReferenceType.SecurityScheme,
                    Id = "Bearer"
                }
            },
            Array.Empty<string>()
        }
    });
});

#endregion


var app = builder.Build();

Console.WriteLine("[LOG] Application buildée, démarrage du seeder...");
try
{
    using (var scope = app.Services.CreateScope())
    {
        var defaultTemplateSeeder = scope.ServiceProvider.GetRequiredService<IDefaultGlobalTemplateSeeder>();
        Console.WriteLine("[LOG] Seeder résolu, lancement EnsureSeededAsync...");
        await defaultTemplateSeeder.EnsureSeededAsync();
        Console.WriteLine("[LOG] Seeder exécuté sans exception.");
    }
}
catch (Exception ex)
{
    Console.WriteLine($"[ERROR] Exception lors du seeder: {ex.Message}\n{ex.StackTrace}");
    throw;
}
Console.WriteLine("[LOG] Pipeline de requêtes en cours de configuration...");

#region Configuration du pipeline de requêtes

// Swagger - activé en développement ET production pour Docker
if (app.Environment.IsDevelopment() || app.Environment.IsProduction())
{
    app.UseSwagger();
    app.UseSwaggerUI();
}

// CORS - doit être avant Authentication
app.UseCors("DefaultPolicy");

// Reverse proxy support (X-Forwarded-Host / X-Forwarded-Proto)
app.UseForwardedHeaders(new ForwardedHeadersOptions
{
    ForwardedHeaders = ForwardedHeaders.XForwardedFor
        | ForwardedHeaders.XForwardedProto
        | ForwardedHeaders.XForwardedHost
});

// Protection super-admin pour endpoints sensibles sans JWT
app.UseMiddleware<SuperAdminMiddleware>();

// Static files for document downloads
if (storageSettings.Provider.Equals("Local", StringComparison.OrdinalIgnoreCase))
{
    var documentsPath = Path.IsPathRooted(storageSettings.LocalRootPath)
        ? storageSettings.LocalRootPath
        : Path.Combine(Directory.GetCurrentDirectory(), storageSettings.LocalRootPath);
    
    Directory.CreateDirectory(documentsPath);
    
    app.UseStaticFiles(new StaticFileOptions
    {
        FileProvider = new Microsoft.Extensions.FileProviders.PhysicalFileProvider(documentsPath),
        RequestPath = "/documents"
    });
    
    Console.WriteLine($"📁 Serving static files from: {documentsPath}");
}

// Authentification JWT
app.UseAuthentication();
app.UseAuthorization();

// Mapping des contrôleurs
app.MapControllers();

// Endpoint de santé avancé
app.MapHealthChecks("/health", new Microsoft.AspNetCore.Diagnostics.HealthChecks.HealthCheckOptions
{
    ResponseWriter = async (ctx, report) =>
    {
        ctx.Response.ContentType = "application/json";
        var result = new
        {
            status = report.Status.ToString(),
            totalDuration = report.TotalDuration,
            entries = report.Entries.Select(e => new
            {
                name = e.Key,
                status = e.Value.Status.ToString(),
                description = e.Value.Description ?? e.Value.Exception?.Message,
                duration = e.Value.Duration
            })
        };
        await ctx.Response.WriteAsJsonAsync(result);
    }
});

#endregion


Console.WriteLine("[LOG] Pipeline configuré, lancement de l'application...");
app.Run();
}
catch (Exception ex)
{
    Console.WriteLine($"[FATAL] Exception globale: {ex.Message}\n{ex.StackTrace}");
    throw;
}



