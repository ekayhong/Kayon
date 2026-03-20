namespace Kayon.BackOffice.Application.DTOs;

public record UserDto(
    string Id,
    string Email,
    string? FirstName,
    string? LastName,
    string Role,
    bool IsActive,
    string? AgencyId,
    DateTime CreatedAt
);

public record UpdateUserStatusDto(bool IsActive);
