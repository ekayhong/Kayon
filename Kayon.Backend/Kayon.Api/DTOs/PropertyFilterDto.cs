// DTO pour les filtres de recherche de propriétés
// Utilise des flags pour les types de propriétés

using Kayon.Api.Models;

namespace Kayon.Api.DTOs;

public class PropertyFilterDto
{
    public int Page { get; set; } = 1;
    public int PageSize { get; set; } = 20;
    public string? Search { get; set; }
    public PropertyStatus? Status { get; set; }
    public TransactionType? TransactionType { get; set; }
    
    // Flags pour les types de propriétés
    public bool Apartment { get; set; }
    public bool House { get; set; }
    public bool Land { get; set; }
    public bool Commercial { get; set; }
    public bool Parking { get; set; }
    public bool Building { get; set; }
    public bool Office { get; set; }
    public bool Other { get; set; }
    
    // Caractéristiques
    public int? MinBedrooms { get; set; }
    public int? MaxBedrooms { get; set; }
    public int? MinBathrooms { get; set; }
    public int? MaxBathrooms { get; set; }
    public int? MinParking { get; set; }
    public int? MinGarages { get; set; }
    
    // Équipements
    public bool? HasPool { get; set; }
    public bool? HasElevator { get; set; }
    public bool? IsAccessible { get; set; }
    public bool? IsWaterfront { get; set; }
    
    // Prix
    public decimal? MinPrice { get; set; }
    public decimal? MaxPrice { get; set; }
    
    // Surface
    public double? MinLivingArea { get; set; }
    public double? MaxLivingArea { get; set; }
}
