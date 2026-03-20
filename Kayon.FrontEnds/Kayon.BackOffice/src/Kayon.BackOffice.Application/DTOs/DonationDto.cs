namespace Kayon.BackOffice.Application.DTOs;

public record DonationDto(
    string Id,
    string? DonorEmail,
    decimal Amount,
    string Currency,
    string Status,
    DateTime CreatedAt
);
