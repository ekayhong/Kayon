using Kayon.Api.Configurations;
using Microsoft.Extensions.Diagnostics.HealthChecks;
using Microsoft.Extensions.Options;
using RabbitMQ.Client;

namespace Kayon.Api.HealthChecks;

public class RabbitMqHealthCheck(IOptions<RabbitMqSettings> options) : IHealthCheck
{
    public Task<HealthCheckResult> CheckHealthAsync(HealthCheckContext context, CancellationToken ct = default)
    {
        try
        {
            var s = options.Value;
            var factory = new ConnectionFactory
            {
                HostName = s.HostName,
                UserName = s.UserName,
                Password = s.Password
            };
            using var connection = factory.CreateConnection();
            return Task.FromResult(HealthCheckResult.Healthy());
        }
        catch (Exception ex)
        {
            return Task.FromResult(HealthCheckResult.Unhealthy(ex.Message));
        }
    }
}
