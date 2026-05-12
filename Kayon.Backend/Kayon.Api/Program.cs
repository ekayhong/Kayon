using Azure.Monitor.Query;
using Azure.Identity;
using MongoDB.Driver;

using MongoDB.Bson;
using MongoDB.Bson.Serialization;
using MongoDB.Bson.Serialization.Serializers;
using Microsoft.AspNetCore.Authentication.JwtBearer;
using Microsoft.AspNetCore.Mvc;
using Microsoft.IdentityModel.Tokens;
using System.Text;
using System.IO;
using System.Text.Json.Serialization;
using Microsoft.Extensions.FileProviders;
using Kayon.Api.Configurations;
using Kayon.Api.Services;
using Kayon.Api.Services.Migrations;
using Kayon.Api.Hubs;
using Kayon.Api.Localization;
using FluentValidation;
using Kayon.Api.Models;
using Serilog;


Log.Logger = new LoggerConfiguration()
    .WriteTo.Console()
    .CreateBootstrapLogger();

var builder = WebApplication.CreateBuilder(args);

builder.Host.UseSerilog((ctx, cfg) =>
{
    cfg.ReadFrom.Configuration(ctx.Configuration)
       .WriteTo.Console();

    var aiConn = ctx.Configuration["ApplicationInsights:ConnectionString"];
    if (!string.IsNullOrWhiteSpace(aiConn))
        cfg.WriteTo.ApplicationInsights(aiConn, TelemetryConverter.Traces);
});

// In-memory log sink (ring buffer 1000 entrées) — exposé via /api/logs
var inMemoryLogSink = new Kayon.Api.Logging.InMemoryLogSink();
builder.Services.AddSingleton(inMemoryLogSink);
builder.Logging.AddProvider(new Kayon.Api.Logging.InMemoryLoggerProvider(inMemoryLogSink));


BsonSerializer.RegisterSerializer(new EnumSerializer<ContactType>(BsonType.String));

#region Configuration des services

// Configuration MongoDB
builder.Services.Configure<MongoDbSettings>(
    builder.Configuration.GetSection("MongoDbSettings"));

// Configuration Storage
builder.Services.Configure<StorageSettings>(
    builder.Configuration.GetSection("StorageSettings"));

// Configuration JWT
builder.Services.Configure<JwtSettings>(
    builder.Configuration.GetSection("JwtSettings"));

builder.Services.Configure<FcmSettings>(
    builder.Configuration.GetSection("FcmSettings"));

builder.Services.Configure<FirebaseSettings>(
    builder.Configuration.GetSection("FirebaseSettings"));

builder.Services.Configure<RabbitMqSettings>(
    builder.Configuration.GetSection("RabbitMqSettings"));

builder.Services.Configure<DemembrementBaremeSettings>(
    builder.Configuration.GetSection("DemembrementBareme"));

// Client MongoDB - Singleton car coûteux à créer
builder.Services.AddSingleton<IMongoClient>(serviceProvider =>
{
    var mongoSettings = builder.Configuration.GetSection("MongoDbSettings").Get<MongoDbSettings>();
    var clientSettings = MongoClientSettings.FromConnectionString(mongoSettings!.ConnectionString);

    // Listener MongoDB → Serilog (commandes lentes > 500ms et erreurs)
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

// Memory Cache for ALTCHA one-time use validation
builder.Services.AddMemoryCache();

// Services de localisation pour les messages de validation (FR/EN)
builder.Services.AddScoped<ILocalizationService, LocalizationService>();

// Services métier - Scoped pour être injectés dans les contrôleurs
builder.Services.AddScoped<IUserService, UserService>();
builder.Services.AddScoped<IAgencyService, AgencyService>();
builder.Services.AddScoped<IUserAgencyService, UserAgencyService>();
builder.Services.AddScoped<IAgencyOnboardingService, AgencyOnboardingService>();
builder.Services.AddScoped<IMigrationHistoryService, MigrationHistoryService>();
builder.Services.AddScoped<IPropertyService, PropertyService>();
builder.Services.AddScoped<IPropertyProspectCounter, PropertyProspectCounter>();
builder.Services.AddScoped<ISequenceService, SequenceService>();
builder.Services.AddScoped<IContactService, ContactService>();
builder.Services.AddScoped<ITransactionService, TransactionService>();
builder.Services.AddScoped<IMediaService, MediaService>();
builder.Services.AddScoped<INotificationService, NotificationService>();
builder.Services.AddSingleton<INotificationActionUrlValidator, NotificationActionUrlValidator>();
builder.Services.AddScoped<IDeviceTokenService, DeviceTokenService>();
builder.Services.AddScoped<IUserTablePreferenceService, UserTablePreferenceService>();
builder.Services.AddScoped<NotificationPushServiceV1>();
builder.Services.AddScoped<BillingEventHistoryService>();
builder.Services.AddScoped<Kayon.Api.Services.Dashboard.IDashboardService, Kayon.Api.Services.Dashboard.DashboardService>();
builder.Services.AddScoped<IAltchaService, AltchaService>();
builder.Services.AddScoped<IImageOptimizationService, ImageOptimizationService>();
builder.Services.AddScoped<IDemembrementBaremeProvider, DemembrementBaremeProvider>();
builder.Services.AddScoped<IDemembrementCalculator, DemembrementCalculator>();
builder.Services.AddScoped<IAddressLookupService, AddressLookupService>();
builder.Services.AddSingleton<IAddressLookupMetrics, AddressLookupMetrics>();
builder.Services.AddSingleton<IAddressLookupRuntimeConfig, AddressLookupRuntimeConfig>();

builder.Services.AddHttpClient<BanAddressProvider>(client =>
{
    client.BaseAddress = new Uri("https://api-adresse.data.gouv.fr/");
    client.Timeout = TimeSpan.FromSeconds(5);
});

builder.Services.AddHttpClient<NominatimAddressProvider>(client =>
{
    client.BaseAddress = new Uri("https://nominatim.openstreetmap.org/");
    client.Timeout = TimeSpan.FromSeconds(5);
    client.DefaultRequestHeaders.UserAgent.ParseAdd("KayonAddressLookup/1.0");
});

builder.Services.AddScoped<IAddressProvider>(serviceProvider =>
{
    var metrics = serviceProvider.GetRequiredService<IAddressLookupMetrics>();
    var runtimeConfig = serviceProvider.GetRequiredService<IAddressLookupRuntimeConfig>();
    var providers = new List<IAddressProvider>
    {
        new InstrumentedAddressProvider(
            serviceProvider.GetRequiredService<BanAddressProvider>(),
            metrics),
        new InstrumentedAddressProvider(
            serviceProvider.GetRequiredService<NominatimAddressProvider>(),
            metrics)
    };

    return new CompositeAddressProvider(providers, runtimeConfig);
});

// Service d'envoi d'email SMTP (doit être enregistré avant toute création de scope)
builder.Services.AddScoped<IEmailService, SmtpEmailService>();

builder.Services.AddHostedService<BillingEventsConsumer>();

builder.Services.AddSingleton<IFileStorage>(serviceProvider =>
{
    var options = serviceProvider.GetRequiredService<Microsoft.Extensions.Options.IOptions<StorageSettings>>();
    var provider = options.Value.Provider?.Trim() ?? "Local";
    if (provider.Equals("AzureBlob", StringComparison.OrdinalIgnoreCase))
    {
        return new AzureBlobFileStorage(options);
    }
    var logger = serviceProvider.GetRequiredService<ILogger<LocalFileStorage>>();
    return new LocalFileStorage(options, logger);
});

// Migrations
builder.Services.AddScoped<IMigrationRunner, MigrationRunner>();

// Migration des enums (entiers → strings)
builder.Services.AddScoped<IEnumMigrationService, EnumMigrationService>();

// AutoMapper pour la conversion DTO <-> Model
builder.Services.AddAutoMapper(typeof(Program));

// FluentValidation pour la validation des données
builder.Services.AddValidatorsFromAssemblyContaining<Program>();

// Contrôleurs API
builder.Services.AddHttpClient();
builder.Services.AddControllers()
    .AddJsonOptions(options =>
    {
        // Accept enum values as strings (e.g. "apartment") in requests/responses.
        options.JsonSerializerOptions.Converters.Add(new JsonStringEnumConverter());
    });

builder.Services.Configure<ApiBehaviorOptions>(options =>
{
    options.InvalidModelStateResponseFactory = context =>
    {
        static string NormalizeFieldName(string rawKey)
        {
            if (string.IsNullOrWhiteSpace(rawKey))
            {
                return "données";
            }

            var key = rawKey.Trim();
            if (key.StartsWith("$."))
            {
                key = key[2..];
            }
            else if (key.StartsWith("$"))
            {
                key = key[1..];
            }

            return key;
        }

        static bool IsTechnicalContainerField(string rawKey)
        {
            if (string.IsNullOrWhiteSpace(rawKey))
            {
                return true;
            }

            var key = rawKey.Trim();
            if (key.StartsWith("$."))
            {
                key = key[2..];
            }
            else if (key.StartsWith("$"))
            {
                key = key[1..];
            }

            return key.Equals("property", StringComparison.OrdinalIgnoreCase);
        }

        static string ToFriendlyMessage(string field, Microsoft.AspNetCore.Mvc.ModelBinding.ModelError error)
        {
            var sourceMessage = error.ErrorMessage?.Trim() ?? string.Empty;
            var lower = sourceMessage.ToLowerInvariant();

            if (error.Exception is System.Text.Json.JsonException)
            {
                if (lower.Contains("system.decimal"))
                {
                    return $"Le champ '{field}' doit être un nombre valide.";
                }

                return $"Le champ '{field}' contient une valeur invalide.";
            }

            if (lower.Contains("field is required"))
            {
                return $"Le champ '{field}' est obligatoire.";
            }

            if (lower.Contains("could not be converted"))
            {
                if (lower.Contains("system.decimal"))
                {
                    return $"Le champ '{field}' doit être un nombre valide.";
                }

                return $"Le champ '{field}' contient une valeur invalide.";
            }

            return string.IsNullOrWhiteSpace(sourceMessage)
                ? $"Le champ '{field}' contient une valeur invalide."
                : sourceMessage;
        }

        var formattedErrors = new Dictionary<string, List<string>>(StringComparer.OrdinalIgnoreCase);

        foreach (var entry in context.ModelState)
        {
            if (entry.Value is null || entry.Value.Errors.Count == 0)
            {
                continue;
            }

            if (IsTechnicalContainerField(entry.Key))
            {
                continue;
            }

            var field = NormalizeFieldName(entry.Key);
            foreach (var error in entry.Value.Errors)
            {
                var message = ToFriendlyMessage(field, error);
                if (!formattedErrors.TryGetValue(field, out var bucket))
                {
                    bucket = new List<string>();
                    formattedErrors[field] = bucket;
                }

                if (!bucket.Contains(message, StringComparer.OrdinalIgnoreCase))
                {
                    bucket.Add(message);
                }
            }
        }

        return new BadRequestObjectResult(new
        {
            title = "Données invalides",
            status = StatusCodes.Status400BadRequest,
            message = "Certaines informations saisies sont invalides. Merci de corriger les champs indiqués.",
            errors = formattedErrors,
            traceId = context.HttpContext.TraceIdentifier
        });
    };
});

// Configuration CORS pour Flutter
builder.Services.AddCors(options =>
{
    options.AddPolicy("FlutterPolicy", policy =>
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
            ClockSkew = TimeSpan.FromSeconds(Math.Max(0, jwtSettings.ClockSkewSeconds))
        };

        // SignalR WebSocket connections cannot send custom headers,
        // so the token is passed as ?access_token= in the query string.
        options.Events = new JwtBearerEvents
        {
            OnMessageReceived = context =>
            {
                var accessToken = context.Request.Query["access_token"];
                var path = context.HttpContext.Request.Path;
                if (!string.IsNullOrEmpty(accessToken) &&
                    path.StartsWithSegments("/hubs"))
                {
                    context.Token = accessToken;
                }
                return Task.CompletedTask;
            }
        };
    });

builder.Services.AddSignalR();

builder.Services.AddHealthChecks()
    .AddCheck<Kayon.Api.HealthChecks.MongoHealthCheck>("mongodb");

// Swagger pour la documentation API
builder.Services.AddEndpointsApiExplorer();
builder.Services.AddSwaggerGen(c =>
{
    c.SwaggerDoc("v1", new() { Title = "Kayon API", Version = "v1" });

    var xmlFile = $"{System.Reflection.Assembly.GetExecutingAssembly().GetName().Name}.xml";
    var xmlPath = Path.Combine(AppContext.BaseDirectory, xmlFile);
    if (File.Exists(xmlPath))
    {
        c.IncludeXmlComments(xmlPath);
    }
    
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

var firebaseSettings = app.Configuration.GetSection("FirebaseSettings").Get<FirebaseSettings>()
    ?? new FirebaseSettings();
if (string.IsNullOrWhiteSpace(firebaseSettings.ProjectId) ||
    string.IsNullOrWhiteSpace(firebaseSettings.ServiceAccountJson))
{
    app.Logger.LogWarning(
        "Firebase settings missing. ProjectId set: {ProjectIdSet}. ServiceAccountJson set: {ServiceAccountSet}.",
        !string.IsNullOrWhiteSpace(firebaseSettings.ProjectId),
        !string.IsNullOrWhiteSpace(firebaseSettings.ServiceAccountJson));
}
else
{
    app.Logger.LogInformation(
        "Firebase settings loaded. ProjectId={ProjectId}. ServiceAccountJsonLength={Length}.",
        firebaseSettings.ProjectId,
        firebaseSettings.ServiceAccountJson.Length);
}

#region Configuration du pipeline de requêtes

// Swagger - activé en développement ET production pour Docker
if (app.Environment.IsDevelopment() || app.Environment.IsProduction())
{
    app.UseSwagger();
    app.UseSwaggerUI();
}

// CORS - doit être avant Authentication
app.UseCors("FlutterPolicy");

// Rate Limiting personnalisé - Simple et efficace
app.UseMiddleware<Kayon.Api.Middleware.SimpleRateLimitMiddleware>();
Console.WriteLine("✅ Rate Limiting middleware activé");

// Localization - détection automatique de la langue depuis les headers HTTP
app.UseMiddleware<Kayon.Api.Middleware.LocalizationMiddleware>();
Console.WriteLine("✅ Localization middleware activé (FR/EN)");

// Static files for local uploads
var storageSettings = app.Configuration.GetSection("StorageSettings").Get<StorageSettings>() ?? new StorageSettings();
if (storageSettings.Provider.Equals("Local", StringComparison.OrdinalIgnoreCase))
{
    Directory.CreateDirectory(storageSettings.LocalRootPath);
    app.UseStaticFiles(new StaticFileOptions
    {
        FileProvider = new PhysicalFileProvider(storageSettings.LocalRootPath),
        RequestPath = "/uploads"
    });
}

// Authentification JWT
app.UseAuthentication();
app.UseAuthorization();

// Mapping des contrôleurs
app.MapControllers();

// SignalR hubs
app.MapHub<NotificationHub>("/hubs/notifications");

var healthResponseWriter = async (Microsoft.AspNetCore.Http.HttpContext ctx, Microsoft.Extensions.Diagnostics.HealthChecks.HealthReport report) =>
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
};

// Endpoint de santé global
app.MapHealthChecks("/health", new Microsoft.AspNetCore.Diagnostics.HealthChecks.HealthCheckOptions
{
    ResponseWriter = healthResponseWriter
});

#endregion

#region Initialisation de la base de données

// Créer les index MongoDB au démarrage
using (var scope = app.Services.CreateScope())
{
    try
    {
        var database = scope.ServiceProvider.GetRequiredService<IMongoDatabase>();
        
        // Vérifier la connexion MongoDB
        await database.RunCommandAsync<MongoDB.Bson.BsonDocument>(new MongoDB.Bson.BsonDocument("ping", 1));
        Console.WriteLine("✅ Connexion MongoDB établie");
        
        // Créer les indices MongoDB pour les performances
        await MongoDbIndexService.CreateIndicesAsync(database);
        Console.WriteLine("✅ Index MongoDB créés");

        // Exécuter toutes les migrations en attente
        var migrationRunner = scope.ServiceProvider.GetRequiredService<IMigrationRunner>();
        await migrationRunner.RunAllPendingMigrationsAsync();
        Console.WriteLine("✅ Migrations complétées");

        // Initialiser les services
        var userService = scope.ServiceProvider.GetRequiredService<IUserService>();
        var agencyService = scope.ServiceProvider.GetRequiredService<IAgencyService>();
        var userAgencyService = scope.ServiceProvider.GetRequiredService<IUserAgencyService>();
    }
    catch (Exception ex)
    {
        Console.WriteLine($"❌ Erreur de connexion MongoDB: {ex.Message}");
        // En production, vous pourriez vouloir arrêter l'application
        throw;
    }
}

#endregion

// Service d'envoi d'email SMTP

Console.WriteLine("🚀 API Kayon démarrée");
app.Run();