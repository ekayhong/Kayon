using System.Text;
using System.Text.Json;
using Kayon.Api.Configurations;
using Kayon.Api.Models;
using Microsoft.Extensions.Hosting;
using Microsoft.Extensions.Options;
using RabbitMQ.Client;
using RabbitMQ.Client.Events;

namespace Kayon.Api.Services;

public class BillingEventsConsumer : BackgroundService
{
    private readonly RabbitMqSettings _settings;
    private readonly ILogger<BillingEventsConsumer> _logger;
    private readonly IServiceProvider _serviceProvider;
    private IConnection? _connection;
    private IModel? _channel;
    private const int MaxRetries = 10;
    private const int RetryDelayMs = 5000;

    public BillingEventsConsumer(
        IOptions<RabbitMqSettings> settings,
        ILogger<BillingEventsConsumer> logger,
        IServiceProvider serviceProvider)
    {
        _settings = settings.Value;
        _logger = logger;
        _serviceProvider = serviceProvider;
    }

    protected override async Task ExecuteAsync(CancellationToken stoppingToken)
    {
        int retryCount = 0;
        
        while (!stoppingToken.IsCancellationRequested && retryCount < MaxRetries)
        {
            try
            {
                await ConnectAndConsumeAsync(stoppingToken);
                retryCount = 0; // Reset retries on successful connection
            }
            catch (Exception ex)
            {
                retryCount++;
                _logger.LogWarning(
                    ex,
                    "Failed to connect to RabbitMQ (attempt {Attempt}/{MaxRetries}). Retrying in {DelayMs}ms...",
                    retryCount,
                    MaxRetries,
                    RetryDelayMs);
                
                if (retryCount < MaxRetries)
                {
                    await Task.Delay(RetryDelayMs, stoppingToken);
                }
            }
        }

        if (retryCount >= MaxRetries)
        {
            _logger.LogError("Failed to connect to RabbitMQ after {MaxRetries} attempts. Consumer stopped.", MaxRetries);
        }
    }

    private async Task ConnectAndConsumeAsync(CancellationToken stoppingToken)
    {
        var factory = new ConnectionFactory
        {
            HostName = _settings.HostName,
            Port = _settings.Port,
            UserName = _settings.UserName,
            Password = _settings.Password,
            VirtualHost = _settings.VirtualHost,
            DispatchConsumersAsync = true,
            AutomaticRecoveryEnabled = true,
            NetworkRecoveryInterval = TimeSpan.FromSeconds(10),
            RequestedConnectionTimeout = TimeSpan.FromSeconds(5)
        };

        _connection = factory.CreateConnection();
        _logger.LogInformation("✅ RabbitMQ connection established");

        _channel = _connection.CreateModel();
        _channel.ExchangeDeclare(
            _settings.ExchangeName,
            ExchangeType.Topic,
            durable: true,
            autoDelete: false);
        _channel.QueueDeclare(
            _settings.QueueName,
            durable: true,
            exclusive: false,
            autoDelete: false);

        var routingKeys = _settings.RoutingKeys.Length == 0
            ? new[] { BillingEventRoutingKeys.DonationWildcard }
            : _settings.RoutingKeys;

        foreach (var routingKey in routingKeys)
        {
            _channel.QueueBind(
                queue: _settings.QueueName,
                exchange: _settings.ExchangeName,
                routingKey: routingKey);
        }

        _channel.BasicQos(0, _settings.PrefetchCount, false);

        var consumer = new AsyncEventingBasicConsumer(_channel);
        consumer.Received += (model, args) => HandleMessageAsync(args, stoppingToken);

        _channel.BasicConsume(
            queue: _settings.QueueName,
            autoAck: false,
            consumer: consumer);

        _logger.LogInformation("🚀 BillingEventsConsumer started, listening on queue: {QueueName}", _settings.QueueName);

        // Keep consumer alive
        await Task.Delay(Timeout.Infinite, stoppingToken);
    }

    private async Task HandleMessageAsync(BasicDeliverEventArgs args, CancellationToken cancellationToken)
    {
        if (_channel == null)
        {
            return;
        }

        try
        {
            var json = Encoding.UTF8.GetString(args.Body.ToArray());
            var payload = JsonSerializer.Deserialize<BillingDonationStatusEvent>(json, new JsonSerializerOptions
            {
                PropertyNameCaseInsensitive = true
            });

            if (payload == null)
            {
                _logger.LogWarning("Billing event deserialization failed.");
                _channel.BasicAck(args.DeliveryTag, false);
                return;
            }

            using var scope = _serviceProvider.CreateScope();

            var targetUserId = payload.UserId;
            if (string.IsNullOrWhiteSpace(targetUserId) && !string.IsNullOrWhiteSpace(payload.CustomerEmail))
            {
                var userService = scope.ServiceProvider.GetRequiredService<IUserService>();
                var user = await userService.GetByEmailAsync(payload.CustomerEmail);
                targetUserId = user?.Id;

                if (!string.IsNullOrWhiteSpace(targetUserId))
                {
                    _logger.LogInformation(
                        "Resolved missing userId from email for donation event. DonationId={DonationId} UserId={UserId}",
                        payload.DonationId,
                        targetUserId);
                }
            }

            if (string.IsNullOrWhiteSpace(targetUserId))
            {
                _logger.LogWarning(
                    "Billing event missing resolvable userId. DonationId={DonationId} CustomerEmail={CustomerEmail}",
                    payload.DonationId,
                    payload.CustomerEmail);
                _channel.BasicAck(args.DeliveryTag, false);
                return;
            }

            var amount = payload.AmountMinor / 100.0m;
            var isSuccess = string.Equals(payload.Status, "succeeded", StringComparison.OrdinalIgnoreCase);

            var notification = new UserNotification
            {
                UserId = targetUserId,
                Type = isSuccess ? "success" : "error",
                Title = isSuccess ? "Don recu" : "Don echoue",
                Message = isSuccess
                    ? $"Merci pour votre don de {amount:F2} {payload.Currency}."
                    : $"Votre don de {amount:F2} {payload.Currency} a echoue.",
                ActionUrl = "/my-donation"
            };

            var notificationService = scope.ServiceProvider.GetRequiredService<INotificationService>();
            await notificationService.CreateAsync(notification);

            // Marquer l'event comme consommé
            var eventHistoryService = scope.ServiceProvider.GetRequiredService<BillingEventHistoryService>();
            var eventType = isSuccess ? "billing.donation.succeeded" : "billing.donation.failed";
            await eventHistoryService.MarkAsConsumedAsync(payload.DonationId, eventType);

            _logger.LogInformation(
                "✅ Notification created for donation {DonationId} (user: {UserId}). Event marked as consumed.",
                payload.DonationId,
                targetUserId);

            _channel.BasicAck(args.DeliveryTag, false);
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Billing event handling failed.");
            _channel.BasicNack(args.DeliveryTag, false, requeue: false);
        }
    }

    public override async Task StopAsync(CancellationToken cancellationToken)
    {
        _channel?.Close();
        _connection?.Close();
        _logger.LogInformation("🛑 BillingEventsConsumer stopped");
        await base.StopAsync(cancellationToken);
    }
}

