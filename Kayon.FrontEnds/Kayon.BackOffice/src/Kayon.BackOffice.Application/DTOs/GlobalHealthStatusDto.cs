using System.Collections.Generic;

namespace Kayon.BackOffice.Application.DTOs;

public record GlobalHealthStatusDto(
    IEnumerable<ServiceHealthDto> Services
);

public record ServiceHealthDto(
    string ServiceName,
    string Status,
    IEnumerable<HealthEntryDto> Entries,
    double TotalDurationMs
);