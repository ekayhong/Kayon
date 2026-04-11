
using System.Text;
using System.Text.Json.Serialization;
using Kayon.Billing.Api.Configurations;
using Kayon.Billing.Api.Services;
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


// HealthChecks avancés (doit être après la déclaration de builder)
builder.Services.AddHealthChecks()
    .AddCheck<Kayon.Billing.Api.HealthChecks.MongoHealthCheck>("mongodb");

builder.Services.Configure<MongoDbSettings>(
    builder.Configuration.GetSection("MongoDbSettings"));

builder.Services.Configure<StripeSettings>(
    builder.Configuration.GetSection("StripeSettings"));

ValidateStripeProductionConfiguration(builder.Configuration, builder.Environment);

builder.Services.Configure<NotificationSettings>(
    builder.Configuration.GetSection("NotificationSettings"));

builder.Services.Configure<JwtSettings>(
    builder.Configuration.GetSection("JwtSettings"));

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

builder.Services.AddScoped<CustomerService>();
builder.Services.AddScoped<PlanService>();
builder.Services.AddScoped<SubscriptionService>();
builder.Services.AddScoped<PaymentService>();
builder.Services.AddScoped<EntitlementService>();
builder.Services.AddScoped<DonationService>();
builder.Services.AddScoped<BillingEventHistoryService>();
builder.Services.AddSingleton<StripeService>();
builder.Services.AddSingleton<NotificationPublisher>();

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

builder.Services.AddControllers()
    .AddJsonOptions(options =>
    {
        options.JsonSerializerOptions.Converters.Add(new JsonStringEnumConverter());
    });

builder.Services.AddEndpointsApiExplorer();
builder.Services.AddSwaggerGen(c =>
{
    c.SwaggerDoc("v1", new() { Title = "Kayon Billing API", Version = "v1" });
    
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

var allowedCorsOrigins = builder.Configuration
    .GetSection("Cors:AllowedOrigins")
    .Get<string[]>();

if (allowedCorsOrigins == null || allowedCorsOrigins.Length == 0)
{
    allowedCorsOrigins = new[]
    {
        "https://app.kayon.fr",
        "http://localhost:3000",
        "http://localhost:5173"
    };
}

builder.Services.AddCors(options =>
{
    options.AddPolicy("FlutterPolicy", policy =>
    {
        policy.SetIsOriginAllowed(origin =>
              {
                  if (allowedCorsOrigins.Contains(origin, StringComparer.OrdinalIgnoreCase))
                  {
                      return true;
                  }

                  if (Uri.TryCreate(origin, UriKind.Absolute, out var parsedOrigin))
                  {
                      return parsedOrigin.Scheme == Uri.UriSchemeHttps &&
                             parsedOrigin.Host.EndsWith(".azurestaticapps.net", StringComparison.OrdinalIgnoreCase);
                  }

                  return false;
              })
              .AllowAnyMethod()
              .AllowAnyHeader()
              .AllowCredentials();
    });
});

var app = builder.Build();

if (app.Environment.IsDevelopment() || app.Environment.IsProduction())
{
    app.UseSwagger();
    app.UseSwaggerUI();
}

app.UseCors("FlutterPolicy");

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

static void ValidateStripeProductionConfiguration(IConfiguration configuration, IWebHostEnvironment environment)
{
    if (!environment.IsProduction())
    {
        return;
    }

    var stripeSettings = configuration.GetSection("StripeSettings").Get<StripeSettings>() ?? new StripeSettings();

    if (string.IsNullOrWhiteSpace(stripeSettings.ApiKey))
    {
        throw new InvalidOperationException("StripeSettings:ApiKey is required in production.");
    }

    if (stripeSettings.ApiKey.StartsWith("pk_", StringComparison.OrdinalIgnoreCase))
    {
        throw new InvalidOperationException("StripeSettings:ApiKey must be a Stripe secret key (sk_live) in production. A publishable key (pk_) was provided.");
    }

    if (!stripeSettings.ApiKey.StartsWith("sk_", StringComparison.OrdinalIgnoreCase))
    {
        throw new InvalidOperationException("StripeSettings:ApiKey must start with 'sk_' in production.");
    }

    if (stripeSettings.ApiKey.StartsWith("sk_test_", StringComparison.OrdinalIgnoreCase))
    {
        throw new InvalidOperationException("Refusing to start in production with a Stripe test secret key (sk_test). Configure a live key (sk_live). ");
    }

    if (!stripeSettings.SuccessUrl.StartsWith("https://", StringComparison.OrdinalIgnoreCase) ||
        !stripeSettings.CancelUrl.StartsWith("https://", StringComparison.OrdinalIgnoreCase))
    {
        throw new InvalidOperationException("Stripe success/cancel URLs must use HTTPS in production.");
    }
}
