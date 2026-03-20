using System.Text;
using System.Text.Json;
using Kayon.Billing.Api.Configurations;
using Kayon.Billing.Api.Models;
using Microsoft.Extensions.Options;
using RabbitMQ.Client;

namespace Kayon.Billing.Api.Services;

public class NotificationPublisher
{
    private readonly RabbitMqSettings _settings;
    private readonly ILogger<NotificationPublisher> _logger;
    private readonly IServiceScopeFactory _scopeFactory;
    private IConnection? _connection;
    private readonly object _lockObject = new();

    public NotificationPublisher(
        IOptions<RabbitMqSettings> settings,
        ILogger<NotificationPublisher> logger,
        IServiceScopeFactory scopeFactory)
    {
        _settings = settings.Value;
        _logger = logger;
        _scopeFactory = scopeFactory;
    }

    private IConnection GetConnection()
    {
        lock (_lockObject)
        {
            if (_connection == null || !_connection.IsOpen)
            {
                try
                {
                    var factory = new ConnectionFactory
                    {
                        HostName = _settings.HostName,
                        Port = _settings.Port,
                        UserName = _settings.UserName,
                        Password = _settings.Password,
                        VirtualHost = _settings.VirtualHost,
                        RequestedConnectionTimeout = TimeSpan.FromSeconds(5),
                        AutomaticRecoveryEnabled = true,
                        NetworkRecoveryInterval = TimeSpan.FromSeconds(10)
                    };
                    _connection = factory.CreateConnection();
                    _logger.LogInformation("✅ RabbitMQ connection established for billing events");
                }
                catch (Exception ex)
                {
                    _logger.LogError(ex, "❌ Failed to connect to RabbitMQ");
                    throw;
                }
            }
            return _connection;
        }
    }

    public async Task SendDonationNotificationAsync(
        Donation donation,
        DonationStatus status)
    {
        if (string.IsNullOrWhiteSpace(donation.UserId) &&
            string.IsNullOrWhiteSpace(donation.CustomerEmail))
        {
            _logger.LogWarning(
                "Donation notification skipped: missing userId and customer email. DonationId={DonationId}",
                donation.Id);
            return;
        }

        var routingKey = status == DonationStatus.Succeeded
            ? BillingEventRoutingKeys.DonationSucceeded
            : BillingEventRoutingKeys.DonationFailed;

        var payload = new BillingDonationStatusEvent
        {
            DonationId = donation.Id,
            UserId = donation.UserId,
            CustomerEmail = donation.CustomerEmail,
            AmountMinor = donation.AmountMinor,
            Currency = donation.Currency,
            Status = status == DonationStatus.Succeeded ? "succeeded" : "failed",
            OccurredAtUtc = DateTime.UtcNow
        };

        try
        {
            // Enregistrer l'event dans l'historique (utiliser un scope pour les services scoped)
            BillingEvent eventRecord;
            using (var scope = _scopeFactory.CreateScope())
            {
                var eventHistory = scope.ServiceProvider.GetRequiredService<BillingEventHistoryService>();
                eventRecord = await eventHistory.LogEventAsync(
                    routingKey,
                    routingKey,
                    donation,
                    payload);
            }

            // Publier sur RabbitMQ
            var connection = GetConnection();
            using var channel = connection.CreateModel();
            channel.ExchangeDeclare(
                _settings.ExchangeName,
                ExchangeType.Topic,
                durable: true,
                autoDelete: false);

            var body = JsonSerializer.Serialize(payload, new JsonSerializerOptions
            {
                PropertyNamingPolicy = JsonNamingPolicy.CamelCase
            });

            var properties = channel.CreateBasicProperties();
            properties.ContentType = "application/json";
            properties.DeliveryMode = 2;

            channel.BasicPublish(
                exchange: _settings.ExchangeName,
                routingKey: routingKey,
                basicProperties: properties,
                body: Encoding.UTF8.GetBytes(body));

            _logger.LogInformation(
                "✅ Billing event published: {RoutingKey} (donation: {DonationId}, eventRecord: {EventRecordId})",
                routingKey,
                donation.Id,
                eventRecord.Id);
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "⚠️  Failed to publish billing event for donation {DonationId}", donation.Id);
            // Ne pas lever l exception - on laisse le webhook Stripe reessayer
        }

        await Task.CompletedTask;
    }

    public void Dispose()
    {
        lock (_lockObject)
        {
            _connection?.Close();
            _connection?.Dispose();
        }
    }
}
