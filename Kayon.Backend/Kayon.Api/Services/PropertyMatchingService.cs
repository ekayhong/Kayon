using Kayon.Api.Models;

namespace Kayon.Api.Services;

public sealed record PropertyMatchResult(
    bool IsMatch,
    double Score,
    IReadOnlyList<string> Warnings,
    bool IsStrictMatch);

public static class PropertyMatchingService
{
    private const double MatchThreshold = 50d;

    public static int CountPotentialMatches(Property property, IEnumerable<Contact> contacts)
    {
        return contacts.Count(contact => Evaluate(property, contact).IsMatch);
    }

    public static PropertyMatchResult Evaluate(Property property, Contact contact)
    {
        if (property is null)
        {
            return new PropertyMatchResult(false, 0, ["Bien invalide"], false);
        }

        if (contact is null)
        {
            return new PropertyMatchResult(false, 0, ["Contact invalide"], false);
        }

        var warnings = new List<string>();

        if (!IsRoleCompatible(property.TransactionType, contact, warnings))
        {
            return new PropertyMatchResult(false, 0, warnings, false);
        }

        var matchedWeight = 20d;
        var totalWeight = 20d;

        if (contact.BuyerProfile is null)
        {
            warnings.Add("Le contact n'a pas de critères de recherche acheteur");
            return new PropertyMatchResult(false, 0d, warnings, false);
        }

        var buyerProfile = contact.BuyerProfile;

        totalWeight += 20d;
        matchedWeight += ScoreTransactionPreference(property.TransactionType, buyerProfile, warnings);

        totalWeight += 15d;
        matchedWeight += ScorePropertyType(property.PropertyType, buyerProfile, warnings);

        var propertyPrice = ResolvePropertyPrice(property);
        var budgetScore = ScoreBudget(propertyPrice, buyerProfile, warnings);
        totalWeight += budgetScore.applicableWeight;
        matchedWeight += budgetScore.matchedWeight;

        var surfaceScore = ScoreSurface(property, buyerProfile, warnings);
        totalWeight += surfaceScore.applicableWeight;
        matchedWeight += surfaceScore.matchedWeight;

        var roomScore = ScoreRooms(property, buyerProfile, warnings);
        totalWeight += roomScore.applicableWeight;
        matchedWeight += roomScore.matchedWeight;

        var bedroomScore = ScoreBedrooms(property, buyerProfile, warnings);
        totalWeight += bedroomScore.applicableWeight;
        matchedWeight += bedroomScore.matchedWeight;

        var locationScore = ScoreLocation(property, buyerProfile, warnings);
        totalWeight += locationScore.applicableWeight;
        matchedWeight += locationScore.matchedWeight;

        var featureScore = ScoreFeatures(property, buyerProfile, warnings);
        totalWeight += featureScore.applicableWeight;
        matchedWeight += featureScore.matchedWeight;

        var score = totalWeight <= 0d
            ? 100d
            : Math.Round((matchedWeight / totalWeight) * 100d, 1, MidpointRounding.AwayFromZero);

        var isFlexibleMatch = score >= MatchThreshold;
        var isStrictCriteriaMatch = IsStrictCriteriaMatch(property, buyerProfile, warnings);
        var isStrictMatch = isFlexibleMatch && isStrictCriteriaMatch;

        return new PropertyMatchResult(isFlexibleMatch, score, warnings, isStrictMatch);
    }

    private static bool IsStrictCriteriaMatch(Property property, BuyerProfile profile, List<string> warnings)
    {
        var strictTransactionType = profile.StrictTransactionType;
        var strictPropertyType = profile.StrictPropertyType;
        var strictBudgetMin = profile.StrictBudget || profile.StrictBudgetMin;
        var strictBudgetMax = profile.StrictBudget || profile.StrictBudgetMax;
        var strictPreferredNeighborhoods = profile.StrictGeoLocation || profile.StrictPreferredNeighborhoods;
        var strictPreferredCities = profile.StrictGeoLocation || profile.StrictPreferredCities;
        var strictPreferredPostalCodes = profile.StrictGeoLocation || profile.StrictPreferredPostalCodes;
        var strictMinRooms = profile.StrictRooms || profile.StrictMinRooms;
        var strictMaxRooms = profile.StrictRooms || profile.StrictMaxRooms;
        var strictMinBedrooms = profile.StrictBedrooms || profile.StrictMinBedrooms;
        var strictMaxBedrooms = profile.StrictBedrooms || profile.StrictMaxBedrooms;
        var strictMinLivingArea = profile.StrictSurface || profile.StrictMinLivingArea;
        var strictMaxLivingArea = profile.StrictSurface || profile.StrictMaxLivingArea;
        var strictParkingRequired = profile.StrictFeatures || profile.StrictParkingRequired;
        var strictTerraceRequired = profile.StrictFeatures || profile.StrictTerraceRequired;
        var strictGardenRequired = profile.StrictFeatures || profile.StrictGardenRequired;

        if (strictTransactionType && profile.TransactionTypesWanted.Count > 0)
        {
            if (!profile.TransactionTypesWanted.Contains(property.TransactionType))
            {
                warnings.Add("[Strict] Type de transaction incompatible");
                return false;
            }
        }

        if (strictPropertyType && profile.PropertyTypesWanted.Count > 0)
        {
            var normalizedPropertyType = property.PropertyType.ToString();
            var isPropertyTypeMatch = profile.PropertyTypesWanted.Any(type =>
                string.Equals(type?.Trim(), normalizedPropertyType, StringComparison.OrdinalIgnoreCase));
            if (!isPropertyTypeMatch)
            {
                warnings.Add("[Strict] Type de bien incompatible");
                return false;
            }
        }

        var locationTokens = BuildLocationTokens(property);

        if (strictPreferredCities && profile.PreferredCities.Count > 0)
        {
            var cityMatch = profile.PreferredCities
                .Where(value => !string.IsNullOrWhiteSpace(value))
                .Select(NormalizeText)
                .Any(city => locationTokens.Contains(city, StringComparer.OrdinalIgnoreCase));
            if (!cityMatch)
            {
                warnings.Add("[Strict] Ville incompatible");
                return false;
            }
        }

        if (strictPreferredPostalCodes && profile.PreferredPostalCodes.Count > 0)
        {
            var postalMatch = profile.PreferredPostalCodes
                .Where(value => !string.IsNullOrWhiteSpace(value))
                .Select(NormalizeText)
                .Any(postal => locationTokens.Contains(postal, StringComparer.OrdinalIgnoreCase));
            if (!postalMatch)
            {
                warnings.Add("[Strict] Code postal incompatible");
                return false;
            }
        }

        if (strictPreferredNeighborhoods && profile.PreferredNeighborhoods.Count > 0)
        {
            var neighborhoodMatch = profile.PreferredNeighborhoods
                .Where(value => !string.IsNullOrWhiteSpace(value))
                .Select(NormalizeText)
                .Any(neighborhood => locationTokens.Contains(neighborhood, StringComparer.OrdinalIgnoreCase));
            if (!neighborhoodMatch)
            {
                warnings.Add("[Strict] Quartier incompatible");
                return false;
            }
        }

        if (strictBudgetMin && profile.BudgetMin.HasValue)
        {
            var price = ResolvePropertyPrice(property);
            if (!price.HasValue || (double)price.Value < profile.BudgetMin.Value)
            {
                warnings.Add("[Strict] Budget min incompatible");
                return false;
            }
        }

        if (strictBudgetMax && profile.BudgetMax.HasValue)
        {
            var price = ResolvePropertyPrice(property);
            if (!price.HasValue || (double)price.Value > profile.BudgetMax.Value)
            {
                warnings.Add("[Strict] Budget max incompatible");
                return false;
            }
        }

        if (strictMinLivingArea && profile.MinLivingArea.HasValue)
        {
            var surface = ResolvePropertySurface(property);
            if (!surface.HasValue || surface.Value < profile.MinLivingArea.Value)
            {
                warnings.Add("[Strict] Surface min incompatible");
                return false;
            }
        }

        if (strictMaxLivingArea && profile.MaxLivingArea.HasValue)
        {
            var surface = ResolvePropertySurface(property);
            if (!surface.HasValue || surface.Value > profile.MaxLivingArea.Value)
            {
                warnings.Add("[Strict] Surface max incompatible");
                return false;
            }
        }

        if (strictMinRooms && profile.MinRooms.HasValue)
        {
            if (!property.RoomsCount.HasValue || property.RoomsCount.Value < profile.MinRooms.Value)
            {
                warnings.Add("[Strict] Pieces min incompatibles");
                return false;
            }
        }

        if (strictMaxRooms && profile.MaxRooms.HasValue)
        {
            if (!property.RoomsCount.HasValue || property.RoomsCount.Value > profile.MaxRooms.Value)
            {
                warnings.Add("[Strict] Pieces max incompatibles");
                return false;
            }
        }

        if (strictMinBedrooms && profile.MinBedrooms.HasValue)
        {
            if (!property.BedroomsCount.HasValue || property.BedroomsCount.Value < profile.MinBedrooms.Value)
            {
                warnings.Add("[Strict] Chambres min incompatibles");
                return false;
            }
        }

        if (strictMaxBedrooms && profile.MaxBedrooms.HasValue)
        {
            if (!property.BedroomsCount.HasValue || property.BedroomsCount.Value > profile.MaxBedrooms.Value)
            {
                warnings.Add("[Strict] Chambres max incompatibles");
                return false;
            }
        }

        if (strictParkingRequired && profile.ParkingRequired == true)
        {
            if (!HasParking(property))
            {
                warnings.Add("[Strict] Parking requis non disponible");
                return false;
            }
        }

        if (strictTerraceRequired && profile.TerraceRequired == true)
        {
            if (!HasTerrace(property))
            {
                warnings.Add("[Strict] Terrasse requise non disponible");
                return false;
            }
        }

        if (strictGardenRequired && profile.GardenRequired == true)
        {
            if (!HasGarden(property))
            {
                warnings.Add("[Strict] Jardin requis non disponible");
                return false;
            }
        }

        return true;
    }

    private static bool IsRoleCompatible(TransactionType transactionType, Contact contact, List<string> warnings)
    {
        var hasCompatibleRole = transactionType == TransactionType.Rental
            ? contact.Roles.Contains(ContactType.Tenant)
            : contact.Roles.Contains(ContactType.Buyer) || contact.Roles.Contains(ContactType.Investor);

        if (!hasCompatibleRole)
        {
            warnings.Add(transactionType == TransactionType.Rental
                ? "Le contact n'est pas configuré comme locataire"
                : "Le contact n'est pas configuré comme acheteur ou investisseur");
            return false;
        }

        return true;
    }

    private static double ScoreTransactionPreference(TransactionType transactionType, BuyerProfile profile, List<string> warnings)
    {
        if (profile.TransactionTypesWanted.Count == 0)
        {
            return 20d;
        }

        if (profile.TransactionTypesWanted.Contains(transactionType))
        {
            return 20d;
        }

        warnings.Add($"Type de transaction non recherché: {transactionType}");
        return 0d;
    }

    private static double ScorePropertyType(PropertyType propertyType, BuyerProfile profile, List<string> warnings)
    {
        if (profile.PropertyTypesWanted.Count == 0)
        {
            return 15d;
        }

        var normalizedPropertyType = propertyType.ToString();
        if (profile.PropertyTypesWanted.Any(type => string.Equals(type?.Trim(), normalizedPropertyType, StringComparison.OrdinalIgnoreCase)))
        {
            return 15d;
        }

        warnings.Add($"Type de bien non recherché: {normalizedPropertyType}");
        return 0d;
    }

    private static (double applicableWeight, double matchedWeight) ScoreBudget(decimal? propertyPrice, BuyerProfile profile, List<string> warnings)
    {
        var hasCriteria = profile.BudgetMin.HasValue || profile.BudgetMax.HasValue;
        if (!hasCriteria)
        {
            return (0d, 0d);
        }

        const double weight = 20d;
        if (!propertyPrice.HasValue)
        {
            warnings.Add("Prix du bien non renseigné pour comparer le budget");
            return (weight, 0d);
        }

        var price = (double)propertyPrice.Value;
        var min = profile.BudgetMin;
        var max = profile.BudgetMax;

        if (IsWithinRange(price, min, max))
        {
            return (weight, weight);
        }

        if (IsWithinTolerance(price, min, max, 0.1d))
        {
            warnings.Add($"Budget légèrement hors cible: prix {price:0}€ / budget {DescribeRange(min, max)}");
            return (weight, weight * 0.5d);
        }

        warnings.Add($"Budget non compatible: prix {price:0}€ / budget {DescribeRange(min, max)}");
        return (weight, 0d);
    }

    private static (double applicableWeight, double matchedWeight) ScoreSurface(Property property, BuyerProfile profile, List<string> warnings)
    {
        var hasCriteria = profile.MinLivingArea.HasValue || profile.MaxLivingArea.HasValue;
        if (!hasCriteria)
        {
            return (0d, 0d);
        }

        const double weight = 15d;
        var surface = ResolvePropertySurface(property);
        if (!surface.HasValue)
        {
            warnings.Add("Surface du bien non renseignée pour comparer les critères de surface");
            return (weight, 0d);
        }

        var value = surface.Value;
        if (IsWithinRange(value, profile.MinLivingArea, profile.MaxLivingArea))
        {
            return (weight, weight);
        }

        if (IsWithinTolerance(value, profile.MinLivingArea, profile.MaxLivingArea, 0.15d))
        {
            warnings.Add($"Surface légèrement hors cible: surface {value:0.##} m² / cible {DescribeRange(profile.MinLivingArea, profile.MaxLivingArea)}");
            return (weight, weight * 0.5d);
        }

        warnings.Add($"Surface non compatible: surface {value:0.##} m² / cible {DescribeRange(profile.MinLivingArea, profile.MaxLivingArea)}");
        return (weight, 0d);
    }

    private static (double applicableWeight, double matchedWeight) ScoreRooms(Property property, BuyerProfile profile, List<string> warnings)
    {
        var hasCriteria = profile.MinRooms.HasValue || profile.MaxRooms.HasValue;
        if (!hasCriteria)
        {
            return (0d, 0d);
        }

        const double weight = 10d;
        if (!property.RoomsCount.HasValue)
        {
            warnings.Add("Nombre de pièces du bien non renseigné");
            return (weight, 0d);
        }

        var rooms = property.RoomsCount.Value;
        if (IsWithinRange(rooms, profile.MinRooms, profile.MaxRooms))
        {
            return (weight, weight);
        }

        if (IsWithinTolerance(rooms, profile.MinRooms, profile.MaxRooms, 1d))
        {
            warnings.Add($"Nombre de pièces légèrement hors cible: {rooms} / cible {DescribeRange(profile.MinRooms, profile.MaxRooms)}");
            return (weight, weight * 0.5d);
        }

        warnings.Add($"Nombre de pièces non compatible: {rooms} / cible {DescribeRange(profile.MinRooms, profile.MaxRooms)}");
        return (weight, 0d);
    }

    private static (double applicableWeight, double matchedWeight) ScoreBedrooms(Property property, BuyerProfile profile, List<string> warnings)
    {
        var hasCriteria = profile.MinBedrooms.HasValue || profile.MaxBedrooms.HasValue;
        if (!hasCriteria)
        {
            return (0d, 0d);
        }

        const double weight = 5d;
        if (!property.BedroomsCount.HasValue)
        {
            warnings.Add("Nombre de chambres du bien non renseigné");
            return (weight, 0d);
        }

        var bedrooms = property.BedroomsCount.Value;
        if (IsWithinRange(bedrooms, profile.MinBedrooms, profile.MaxBedrooms))
        {
            return (weight, weight);
        }

        if (IsWithinTolerance(bedrooms, profile.MinBedrooms, profile.MaxBedrooms, 1d))
        {
            warnings.Add($"Nombre de chambres légèrement hors cible: {bedrooms} / cible {DescribeRange(profile.MinBedrooms, profile.MaxBedrooms)}");
            return (weight, weight * 0.5d);
        }

        warnings.Add($"Nombre de chambres non compatible: {bedrooms} / cible {DescribeRange(profile.MinBedrooms, profile.MaxBedrooms)}");
        return (weight, 0d);
    }

    private static (double applicableWeight, double matchedWeight) ScoreLocation(Property property, BuyerProfile profile, List<string> warnings)
    {
        var hasCriteria = profile.PreferredCities.Count > 0 || profile.PreferredPostalCodes.Count > 0 || profile.PreferredNeighborhoods.Count > 0;
        if (!hasCriteria)
        {
            return (0d, 0d);
        }

        const double weight = 10d;
        var tokens = BuildLocationTokens(property);
        if (tokens.Count == 0)
        {
            warnings.Add("Localisation du bien insuffisamment renseignée pour comparer les critères géographiques");
            return (weight, 0d);
        }

        var preferredValues = profile.PreferredCities
            .Concat(profile.PreferredPostalCodes)
            .Concat(profile.PreferredNeighborhoods)
            .Where(value => !string.IsNullOrWhiteSpace(value))
            .Select(NormalizeText)
            .ToList();

        if (preferredValues.Any(preferred => tokens.Contains(preferred, StringComparer.OrdinalIgnoreCase)))
        {
            return (weight, weight);
        }

        warnings.Add("Localisation non compatible avec les zones recherchées");
        return (weight, 0d);
    }

    private static (double applicableWeight, double matchedWeight) ScoreFeatures(Property property, BuyerProfile profile, List<string> warnings)
    {
        var applicableWeight = 0d;
        var matchedWeight = 0d;

        if (profile.ParkingRequired == true)
        {
            applicableWeight += 3d;
            if (HasParking(property))
            {
                matchedWeight += 3d;
            }
            else
            {
                warnings.Add("Parking demandé mais non disponible");
            }
        }

        if (profile.TerraceRequired == true)
        {
            applicableWeight += 3d;
            if (HasTerrace(property))
            {
                matchedWeight += 3d;
            }
            else
            {
                warnings.Add("Terrasse demandée mais non disponible");
            }
        }

        if (profile.GardenRequired == true)
        {
            applicableWeight += 4d;
            if (HasGarden(property))
            {
                matchedWeight += 4d;
            }
            else
            {
                warnings.Add("Jardin demandé mais non disponible");
            }
        }

        return (applicableWeight, matchedWeight);
    }

    private static decimal? ResolvePropertyPrice(Property property)
    {
        return property.TransactionType switch
        {
            TransactionType.Rental => property.MonthlyRent ?? property.MinRent ?? property.MaxRent,
            _ => property.AgencyFeesIncludedPrice ?? property.NetSellerPrice
        };
    }

    private static double? ResolvePropertySurface(Property property)
    {
        return property.TotalArea ?? property.LivingArea ?? property.LandArea;
    }

    private static bool HasParking(Property property)
    {
        return (property.ParkingsCount ?? 0) > 0 || (property.GaragesCount ?? 0) > 0;
    }

    private static bool HasTerrace(Property property)
    {
        return (property.TerraceCount ?? 0) > 0 || (property.TerraceArea ?? 0d) > 0d;
    }

    private static bool HasGarden(Property property)
    {
        return (property.GardenArea ?? 0d) > 0d;
    }

    private static HashSet<string> BuildLocationTokens(Property property)
    {
        var tokens = new HashSet<string>(StringComparer.OrdinalIgnoreCase);

        void Add(string? value)
        {
            if (!string.IsNullOrWhiteSpace(value))
            {
                tokens.Add(NormalizeText(value));
            }
        }

        Add(property.PublicTown);
        Add(property.PublicPostalCode);
        Add(property.Sector);
        Add(property.Address?.City);
        Add(property.Address?.PostalCode);
        Add(property.Address?.District);
        Add(property.Address?.Region);

        return tokens;
    }

    private static bool IsWithinRange(double value, double? min, double? max)
    {
        if (min.HasValue && value < min.Value)
        {
            return false;
        }

        if (max.HasValue && value > max.Value)
        {
            return false;
        }

        return true;
    }

    private static bool IsWithinRange(int value, int? min, int? max)
    {
        if (min.HasValue && value < min.Value)
        {
            return false;
        }

        if (max.HasValue && value > max.Value)
        {
            return false;
        }

        return true;
    }

    private static bool IsWithinTolerance(double value, double? min, double? max, double toleranceRatio)
    {
        if (IsWithinRange(value, min, max))
        {
            return true;
        }

        if (min.HasValue && value < min.Value)
        {
            var lowerBound = min.Value * (1d - toleranceRatio);
            return value >= lowerBound;
        }

        if (max.HasValue && value > max.Value)
        {
            var upperBound = max.Value * (1d + toleranceRatio);
            return value <= upperBound;
        }

        return false;
    }

    private static bool IsWithinTolerance(int value, int? min, int? max, double tolerance)
    {
        if (IsWithinRange(value, min, max))
        {
            return true;
        }

        if (min.HasValue && value < min.Value)
        {
            return value >= min.Value - tolerance;
        }

        if (max.HasValue && value > max.Value)
        {
            return value <= max.Value + tolerance;
        }

        return false;
    }

    private static string DescribeRange(double? min, double? max)
    {
        return (min, max) switch
        {
            (not null, not null) => $"{min:0}€ - {max:0}€",
            (not null, null) => $">= {min:0}€",
            (null, not null) => $"<= {max:0}€",
            _ => "n/a"
        };
    }

    private static string DescribeRange(int? min, int? max)
    {
        return (min, max) switch
        {
            (not null, not null) => $"{min} - {max}",
            (not null, null) => $">= {min}",
            (null, not null) => $"<= {max}",
            _ => "n/a"
        };
    }

    private static string NormalizeText(string value)
    {
        return new string(value
            .Trim()
            .ToLowerInvariant()
            .Where(c => !char.IsWhiteSpace(c) && c != '-' && c != '_')
            .ToArray());
    }
}