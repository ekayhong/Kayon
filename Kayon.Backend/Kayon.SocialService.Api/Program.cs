using System.Text;
using Kayon.SocialService.Api.Configurations;
using Kayon.SocialService.Api.Middleware;
using Kayon.SocialService.Api.Services;
using Microsoft.AspNetCore.Authentication.JwtBearer;
using Microsoft.IdentityModel.Tokens;
using MongoDB.Driver;
using Serilog;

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

builder.Services.Configure<JwtSettings>(
    builder.Configuration.GetSection("JwtSettings"));

builder.Services.Configure<MongoDbSettings>(
    builder.Configuration.GetSection("MongoDbSettings"));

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

builder.Services.AddScoped<IMongoDatabase>(serviceProvider =>
{
    var client = serviceProvider.GetRequiredService<IMongoClient>();
    var settings = builder.Configuration.GetSection("MongoDbSettings").Get<MongoDbSettings>();
    return client.GetDatabase(settings!.DatabaseName);
});

// HealthChecks avancés
builder.Services.AddHealthChecks()
    .AddCheck<Kayon.SocialService.Api.HealthChecks.MongoHealthCheck>("mongodb");

builder.Services.AddControllers();

builder.Services.AddHttpClient("graph");

builder.Services.AddCors(options =>
{
    options.AddPolicy("DefaultPolicy", policy =>
    {
        policy.AllowAnyOrigin()
              .AllowAnyMethod()
              .AllowAnyHeader();
    });
});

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
            ClockSkew = TimeSpan.FromSeconds(Math.Max(0, jwtSettings.ClockSkewSeconds))
        };
    });

builder.Services.AddAuthorization();

builder.Services.AddEndpointsApiExplorer();
builder.Services.AddSwaggerGen(c =>
{
    c.SwaggerDoc("v1", new() { Title = "Kayon Social Service API", Version = "v1" });

    c.AddSecurityDefinition("SuperAdminKey", new Microsoft.OpenApi.Models.OpenApiSecurityScheme
    {
        Description = "Cle super admin pour ops (X-Super-Admin-Key)",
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

var app = builder.Build();

using (var scope = app.Services.CreateScope())
{
    var database = scope.ServiceProvider.GetRequiredService<IMongoDatabase>();
    await SocialMongoDbIndexService.CreateIndicesAsync(database);
}

if (app.Environment.IsDevelopment() || app.Environment.IsProduction())
{
    app.UseSwagger();
    app.UseSwaggerUI();
}

app.UseCors("DefaultPolicy");

app.UseMiddleware<SuperAdminMiddleware>();

app.UseAuthentication();
app.UseAuthorization();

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

app.Run();
