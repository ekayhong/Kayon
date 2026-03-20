using Kayon.BackOffice.Application.DTOs;

namespace Kayon.BackOffice.Application.Interfaces;

public interface IMonitoringService
{
    Task<GlobalHealthStatusDto> GetGlobalHealthAsync(CancellationToken ct = default);
}
