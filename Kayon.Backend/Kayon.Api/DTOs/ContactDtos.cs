using Kayon.Api.Models;

namespace Kayon.Api.DTOs;

public class CreateContactDto
{
    public string? AgencyId { get; set; }
    public List<ContactType> Roles { get; set; } = new();
    public ContactSource? Source { get; set; }
    public Civility? Title { get; set; }
    public string FirstName { get; set; } = string.Empty;
    public string LastName { get; set; } = string.Empty;
    public string Email { get; set; } = string.Empty;
    public List<string> PhoneNumbers { get; set; } = new();
    public PreferredContactMethod? PreferredContactMethod { get; set; }
    public Address? Address { get; set; }
    public string? Language { get; set; }
    public string? Timezone { get; set; }
    public List<string> Tags { get; set; } = new();
    public int? TrustScore { get; set; }
    public BuyerProfile? BuyerProfile { get; set; }
    public TenantProfile? TenantProfile { get; set; }
    public OwnerProfile? OwnerProfile { get; set; }
    public List<string> LinkedPropertyIds { get; set; } = new();
    public string? Notes { get; set; }
}

public class UpdateContactDto
{
    public List<ContactType>? Roles { get; set; }
    public RelationStatus? RelationStatus { get; set; }
    public ContactSource? Source { get; set; }
    public Civility? Title { get; set; }
    public string? FirstName { get; set; }
    public string? LastName { get; set; }
    public string? Email { get; set; }
    public List<string>? PhoneNumbers { get; set; }
    public PreferredContactMethod? PreferredContactMethod { get; set; }
    public Address? Address { get; set; }
    public string? Language { get; set; }
    public string? Timezone { get; set; }
    public List<string>? Tags { get; set; }
    public int? TrustScore { get; set; }
    public BuyerProfile? BuyerProfile { get; set; }
    public TenantProfile? TenantProfile { get; set; }
    public OwnerProfile? OwnerProfile { get; set; }
    public List<string>? LinkedPropertyIds { get; set; }
    public string? Notes { get; set; }
}

public class ContactListItemDto
{
    public string Id { get; set; } = string.Empty;
    public string? FirstName { get; set; }
    public string LastName { get; set; } = string.Empty;
    public string FullName { get; set; } = string.Empty;
    public List<ContactType> Roles { get; set; } = new();
    public RelationStatus RelationStatus { get; set; }
    public string? Email { get; set; }
    public List<string> PhoneNumbers { get; set; } = new();
    public List<string> Tags { get; set; } = new();
    public double? HeatScore { get; set; }
    public double? MatchScore { get; set; }
    public DateTime? LastInteractionDate { get; set; }
    public int LinkedPropertiesCount { get; set; }
    public int LinkedDealsCount { get; set; }
}

public class ContactDetailDto
{
    public string Id { get; set; } = string.Empty;
    public string AgencyId { get; set; } = string.Empty;
    public List<ContactType> Roles { get; set; } = new();
    public RelationStatus RelationStatus { get; set; }
    public ContactSource? Source { get; set; }
    public Civility? Title { get; set; }
    public string? FirstName { get; set; }
    public string LastName { get; set; } = string.Empty;
    public string FullName { get; set; } = string.Empty;
    public string? Email { get; set; }
    public List<string> PhoneNumbers { get; set; } = new();
    public PreferredContactMethod? PreferredContactMethod { get; set; }
    public Address? Address { get; set; }
    public string? Language { get; set; }
    public string? Timezone { get; set; }
    public List<string> Tags { get; set; } = new();
    public int? TrustScore { get; set; }
    public BuyerProfile? BuyerProfile { get; set; }
    public TenantProfile? TenantProfile { get; set; }
    public OwnerProfile? OwnerProfile { get; set; }
    public List<string> LinkedPropertyIds { get; set; } = new();
    public List<string> LinkedDealIds { get; set; } = new();
    public List<ContactInteraction> Interactions { get; set; } = new();
    public double? MatchScore { get; set; }
    public double? HeatScore { get; set; }
    public DateTime? LastInteractionDate { get; set; }
    public string? Notes { get; set; }
    public DateTime CreatedAt { get; set; }
    public DateTime UpdatedAt { get; set; }
}

public class AddInteractionDto
{
    public string Type { get; set; } = string.Empty;
    public DateTime Date { get; set; } = DateTime.UtcNow;
    public string? PropertyId { get; set; }
    public string? DealId { get; set; }
    public string? Notes { get; set; }
}

public class ContactFilterDto
{
    public List<ContactType>? Roles { get; set; }
    public RelationStatus? RelationStatus { get; set; }
    public List<string>? Tags { get; set; }
    public string? Search { get; set; }
    public double? MinPrice { get; set; }
    public double? MaxPrice { get; set; }
    public int Page { get; set; } = 1;
    public int PageSize { get; set; } = 20;
}
