namespace Kayon.Api.Models
{
    // ContactRole is replaced by ContactType (see Contact.cs)

    public enum ContactSource
    {
        Unknown,
        Manual,
        Imported,
        Referral,
        Other
    }

    public enum PreferredContactMethod
    {
        Unknown,
        Email,
        Phone,
        SMS,
        InPerson
    }

    public enum RelationStatus
    {
        Unknown,
        Active,
        Inactive,
        Pending,
        Blocked
    }

    public class BuyerProfile
    {
        public List<TransactionType> TransactionTypesWanted { get; set; } = new();

        public double? BudgetMin { get; set; }
        public double? BudgetMax { get; set; }
        public string? FinancingStatus { get; set; }
        public string? PurchaseHorizon { get; set; }
        public List<string> PropertyTypesWanted { get; set; } = new();
        public List<string> PreferredNeighborhoods { get; set; } = new();
        public List<string> PreferredCities { get; set; } = new();
        public List<string> PreferredPostalCodes { get; set; } = new();
        public string? RenovationTolerance { get; set; }
        public int? MinRooms { get; set; }
        public int? MaxRooms { get; set; }
        public int? MinBedrooms { get; set; }
        public int? MaxBedrooms { get; set; }
        public double? MinLivingArea { get; set; }
        public double? MaxLivingArea { get; set; }
        public bool? ParkingRequired { get; set; }
        public bool? TerraceRequired { get; set; }
        public bool? GardenRequired { get; set; }
    }

    public class TenantProfile
    {
        public double? MonthlyCapacity { get; set; }
        public string? PreferredDuration { get; set; }
        public string? LeaseType { get; set; }
        public int NumberOfLeasesSigned { get; set; }
        public int Incidents { get; set; }
    }

    public class OwnerProfile
    {
        public List<string> PortfolioPropertyIds { get; set; } = new();
        public string? Strategy { get; set; }
        public double? SerenityIndex { get; set; }
    }

    public class ContactInteraction
    {
        public string Type { get; set; } = string.Empty;
        public DateTime Date { get; set; }
        public string? PropertyId { get; set; }
        public string? DealId { get; set; }
        public string? Notes { get; set; }
        public string CreatedBy { get; set; } = string.Empty;
    }
}
