namespace Kayon.Api.Configurations;

public class RabbitMqSettings
{
    public string HostName { get; set; } = "localhost";
    public int Port { get; set; } = 5672;
    public string UserName { get; set; } = "guest";
    public string Password { get; set; } = "guest";
    public string VirtualHost { get; set; } = "/";
    public string ExchangeName { get; set; } = "billing";
    public string QueueName { get; set; } = "billing.notifications";
    public ushort PrefetchCount { get; set; } = 10;
    public string[] RoutingKeys { get; set; } = new[] { "billing.donation.*" };
}
