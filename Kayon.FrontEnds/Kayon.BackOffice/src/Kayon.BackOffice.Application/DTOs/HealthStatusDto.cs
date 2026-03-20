namespace Kayon.BackOffice.Application.DTOs;

public record HealthStatusDto(
    string Status,
    IEnumerable<HealthEntryDto> Entries,
    TimeSpan TotalDuration
);

public record HealthEntryDto(
    string Name,
    string Status,
    string? Description,
    TimeSpan Duration
);
