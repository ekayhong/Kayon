namespace Kayon.Api.DTOs.Dashboard;

public class DashboardStatsDto
{
    public int TotalProperties { get; set; }
    public int ActiveProperties { get; set; }
    public int TotalContacts { get; set; }
    public int TotalAgencies { get; set; }
    public decimal AveragePrice { get; set; }
    public decimal OccupancyRate { get; set; }
    
    // Détail par statut
    public int AvailableProperties { get; set; }
    public int UnderOfferProperties { get; set; }
    public int SoldProperties { get; set; }
    public int RentedProperties { get; set; }
    public int ArchivedProperties { get; set; }
    public int WithdrawnProperties { get; set; }
    
    public List<TrendDataDto> PriceTrends { get; set; } = new();
    public List<OpportunityMatchDto> Opportunities { get; set; } = new();
    public List<DashboardAlertDto> Alerts { get; set; } = new();
}

public class TrendDataDto
{
    public DateTime Date { get; set; }
    public decimal Value { get; set; }
    public string Label { get; set; } = string.Empty;
}

public class OpportunityMatchDto
{
    public string Id { get; set; } = string.Empty;
    public string PropertyId { get; set; } = string.Empty;
    public string PropertyTitle { get; set; } = string.Empty;
    public string ContactId { get; set; } = string.Empty;
    public string ContactName { get; set; } = string.Empty;
    public double MatchScore { get; set; }
    public string Reason { get; set; } = string.Empty;
    public DateTime CreatedAt { get; set; }
}

public class DashboardAlertDto
{
    public string Id { get; set; } = string.Empty;
    public string Title { get; set; } = string.Empty;
    public string Description { get; set; } = string.Empty;
    public string Type { get; set; } = string.Empty;
    public string Priority { get; set; } = string.Empty;
    public DateTime CreatedAt { get; set; }
    public string? ActionUrl { get; set; }
}
