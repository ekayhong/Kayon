using Kayon.BackOffice.Application.Interfaces;
using Kayon.BackOffice.Infrastructure.Auth;
using Kayon.BackOffice.Infrastructure.Http;
using Microsoft.AspNetCore.Components.Authorization;
using Microsoft.Extensions.Configuration;
using Microsoft.Extensions.DependencyInjection;
using Microsoft.Extensions.Logging;

namespace Kayon.BackOffice.Infrastructure.Extensions;

public static class ServiceCollectionExtensions
{
    public static IServiceCollection AddInfrastructure(this IServiceCollection services, IConfiguration configuration)
    {
        var apiBaseUrl = configuration["KayonApi:BaseUrl"]
            ?? throw new InvalidOperationException("KayonApi:BaseUrl is not configured.");

        var billingBaseUrl = configuration["KayonBillingApi:BaseUrl"]
            ?? throw new InvalidOperationException("KayonBillingApi:BaseUrl is not configured.");

        var documentsBaseUrl = configuration["KayonDocumentsApi:BaseUrl"]
            ?? throw new InvalidOperationException("KayonDocumentsApi:BaseUrl is not configured.");

        // Handler JWT — injecté dans le client authentifié
        services.AddScoped<AuthTokenHandler>();

        // Timeout élevé pour absorber le cold start (scale-to-zero)
        var timeout = TimeSpan.FromSeconds(300);

        // Client authentifié (avec JWT)
        services.AddHttpClient("KayonApi", c => { c.BaseAddress = new Uri(apiBaseUrl); c.Timeout = timeout; })
                .AddHttpMessageHandler<AuthTokenHandler>();

        // Client Billing authentifié (avec JWT)
        services.AddHttpClient("KayonBillingApi", c => { c.BaseAddress = new Uri(billingBaseUrl); c.Timeout = timeout; })
                .AddHttpMessageHandler<AuthTokenHandler>();

        // Client Documents authentifié (avec JWT)
        services.AddHttpClient("KayonDocumentsApi", c => { c.BaseAddress = new Uri(documentsBaseUrl); c.Timeout = timeout; })
                .AddHttpMessageHandler<AuthTokenHandler>();

        // Client anonyme (pour le login)
        services.AddHttpClient("KayonApiAnon", c => { c.BaseAddress = new Uri(apiBaseUrl); c.Timeout = timeout; });

        // Auth
        services.AddSingleton<AuthStateStore>();
        services.AddScoped<SuperAdminAuthStateProvider>();
        services.AddScoped<AuthenticationStateProvider>(sp => sp.GetRequiredService<SuperAdminAuthStateProvider>());
        services.AddScoped<IAuthService, JwtAuthService>();

        // Services métier
        services.AddScoped<IAgencyService, AgencyHttpService>();
        services.AddScoped<IUserService, UserHttpService>();
        services.AddScoped<INotificationService, NotificationHttpService>();
        services.AddScoped<IDocumentTemplateService, DocumentTemplateHttpService>();
        services.AddScoped<IDonationService, DonationHttpService>();
        services.AddScoped<IMonitoringService, MonitoringHttpService>(sp =>
            new MonitoringHttpService(
                sp.GetRequiredService<IHttpClientFactory>(),
                configuration,
                sp.GetRequiredService<ILogger<MonitoringHttpService>>()));

        return services;
    }
}
