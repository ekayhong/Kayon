namespace Kayon.BackOffice.Application.DTOs;

public record AgencyDto(
    string Id,
    string? LegalName,
    string? Email,
    string? Phone,
    bool IsActive,
    DateTime CreatedAt
)
{
    public string Name => LegalName ?? "-";
};

public record CreateAgencyDto(string Name, string? Email, string? Phone);
public record UpdateAgencyDto(string Name, string? Email, string? Phone, bool IsActive);
