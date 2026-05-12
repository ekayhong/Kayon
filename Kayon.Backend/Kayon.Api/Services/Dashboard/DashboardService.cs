using MongoDB.Driver;
using MongoDB.Bson;
using Kayon.Api.Models;
using Kayon.Api.DTOs.Dashboard;

namespace Kayon.Api.Services.Dashboard;

public interface IDashboardService
{
    Task<DashboardStatsDto> GetDashboardStatsAsync(string userId, string? agencyId = null);
}

public class DashboardService : IDashboardService
{
    private readonly IMongoCollection<Property> _properties;
    private readonly IMongoCollection<Contact> _contacts;
    private readonly IMongoCollection<Agency> _agencies;
    private readonly IMongoCollection<UserAgency> _userAgencies;

    public DashboardService(IMongoDatabase database)
    {
        _properties = database.GetCollection<Property>("properties");
        _contacts = database.GetCollection<Contact>("contacts");
        _agencies = database.GetCollection<Agency>("agencies");
        _userAgencies = database.GetCollection<UserAgency>("userAgencies");
    }

    public async Task<DashboardStatsDto> GetDashboardStatsAsync(string userId, string? agencyId = null)
    {
        var allowedAgencyIds = await GetAllowedAgencyObjectIdsAsync(userId);
        var scopedAgencyIds = ResolveScopedAgencyIds(allowedAgencyIds, agencyId);

        if (scopedAgencyIds.Count == 0)
        {
            return new DashboardStatsDto
            {
                TotalProperties = 0,
                ActiveProperties = 0,
                TotalContacts = 0,
                TotalAgencies = 0,
                AveragePrice = 0,
                OccupancyRate = 0,
                AvailableProperties = 0,
                UnderOfferProperties = 0,
                SoldProperties = 0,
                RentedProperties = 0,
                ArchivedProperties = 0,
                WithdrawnProperties = 0,
                PriceTrends = new List<TrendDataDto>(),
                Opportunities = new List<OpportunityMatchDto>(),
                Alerts = new List<DashboardAlertDto>()
            };
        }

        // Créer le filtre de base scoped
        var filterBuilder = Builders<Property>.Filter;
        var propertyFilter = filterBuilder.In("agencyId", scopedAgencyIds);
        var contactFilter = Builders<Contact>.Filter.In("agencyId", scopedAgencyIds);

        var totalProperties = await _properties.CountDocumentsAsync(propertyFilter);
        
        // Compter par statut - gérer à la fois int et string
        var availableFilter = filterBuilder.And(
            propertyFilter,
            filterBuilder.Or(
                filterBuilder.Eq(p => p.Status, PropertyStatus.Available),
                filterBuilder.Eq("status", "Available"),
                filterBuilder.Eq("status", 0)
            )
        );
        var underOfferFilter = filterBuilder.And(
            propertyFilter,
            filterBuilder.Or(
                filterBuilder.Eq(p => p.Status, PropertyStatus.UnderOffer),
                filterBuilder.Eq("status", "UnderOffer"),
                filterBuilder.Eq("status", 1)
            )
        );
        var soldFilter = filterBuilder.And(
            propertyFilter,
            filterBuilder.Or(
                filterBuilder.Eq(p => p.Status, PropertyStatus.Sold),
                filterBuilder.Eq("status", "Sold"),
                filterBuilder.Eq("status", 2)
            )
        );
        var rentedFilter = filterBuilder.And(
            propertyFilter,
            filterBuilder.Or(
                filterBuilder.Eq(p => p.Status, PropertyStatus.Rented),
                filterBuilder.Eq("status", "Rented"),
                filterBuilder.Eq("status", 3)
            )
        );
        var archivedFilter = filterBuilder.And(
            propertyFilter,
            filterBuilder.Or(
                filterBuilder.Eq(p => p.Status, PropertyStatus.Archived),
                filterBuilder.Eq("status", "Archived"),
                filterBuilder.Eq("status", 4)
            )
        );
        var withdrawnFilter = filterBuilder.And(
            propertyFilter,
            filterBuilder.Or(
                filterBuilder.Eq(p => p.Status, PropertyStatus.Withdrawn),
                filterBuilder.Eq("status", "Withdrawn"),
                filterBuilder.Eq("status", 5)
            )
        );
        
        var availableProperties = await _properties.CountDocumentsAsync(availableFilter);
        var underOfferProperties = await _properties.CountDocumentsAsync(underOfferFilter);
        var soldProperties = await _properties.CountDocumentsAsync(soldFilter);
        var rentedProperties = await _properties.CountDocumentsAsync(rentedFilter);
        var archivedProperties = await _properties.CountDocumentsAsync(archivedFilter);
        var withdrawnProperties = await _properties.CountDocumentsAsync(withdrawnFilter);
        
        var totalContacts = await _contacts.CountDocumentsAsync(contactFilter);
        
        var totalAgencies = scopedAgencyIds.Count;

        var properties = await _properties.Find(propertyFilter).ToListAsync();
        var averagePrice = properties.Any() 
            ? properties.Average(p => p.AgencyFeesIncludedPrice ?? p.NetSellerPrice ?? p.MonthlyRent ?? 0) 
            : 0;
        var occupancyRate = totalProperties > 0 ? (double)availableProperties / totalProperties * 100 : 0;

        var priceTrends = await GetPriceTrendsAsync(scopedAgencyIds);
        var opportunities = await GetOpportunitiesAsync(scopedAgencyIds);
        var alerts = await GetAlertsAsync();

        return new DashboardStatsDto
        {
            TotalProperties = (int)totalProperties,
            ActiveProperties = (int)availableProperties,
            TotalContacts = (int)totalContacts,
            TotalAgencies = (int)totalAgencies,
            AveragePrice = averagePrice,
            OccupancyRate = (decimal)occupancyRate,
            
            // Détail par statut
            AvailableProperties = (int)availableProperties,
            UnderOfferProperties = (int)underOfferProperties,
            SoldProperties = (int)soldProperties,
            RentedProperties = (int)rentedProperties,
            ArchivedProperties = (int)archivedProperties,
            WithdrawnProperties = (int)withdrawnProperties,
            
            PriceTrends = priceTrends,
            Opportunities = opportunities,
            Alerts = alerts
        };
    }

    private async Task<List<TrendDataDto>> GetPriceTrendsAsync(IReadOnlyCollection<ObjectId> scopedAgencyIds)
    {
        var now = DateTime.UtcNow;
        var trends = new List<TrendDataDto>();

        // Créer le filtre de base scoped
        var filterBuilder = Builders<Property>.Filter;
        var baseFilter = filterBuilder.In("agencyId", scopedAgencyIds);

        for (int i = 5; i >= 0; i--)
        {
            var date = now.AddMonths(-i);
            var startDate = new DateTime(date.Year, date.Month, 1);
            var endDate = startDate.AddMonths(1);

            var dateFilter = filterBuilder.And(
                baseFilter,
                filterBuilder.Gte(p => p.CreatedAt, startDate),
                filterBuilder.Lt(p => p.CreatedAt, endDate)
            );

            var properties = await _properties.Find(dateFilter).ToListAsync();

            var avgPrice = properties.Any() 
                ? properties.Average(p => p.AgencyFeesIncludedPrice ?? p.NetSellerPrice ?? p.MonthlyRent ?? 0) 
                : 0;

            trends.Add(new TrendDataDto
            {
                Date = startDate,
                Value = avgPrice,
                Label = startDate.ToString("MMM yyyy")
            });
        }

        return trends;
    }

    private async Task<List<OpportunityMatchDto>> GetOpportunitiesAsync(IReadOnlyCollection<ObjectId> scopedAgencyIds)
    {
        // Créer le filtre de base scoped
        var propertyFilterBuilder = Builders<Property>.Filter;
        var propertyFilter = propertyFilterBuilder.And(
            propertyFilterBuilder.Eq(p => p.Status, PropertyStatus.Available),
            propertyFilterBuilder.In("agencyId", scopedAgencyIds)
        );
        
        var contactFilterBuilder = Builders<Contact>.Filter;
        var contactFilter = contactFilterBuilder.And(
            contactFilterBuilder.AnyIn(c => c.Roles, new[] { ContactType.Buyer }),
            contactFilterBuilder.In("agencyId", scopedAgencyIds)
        );

        var properties = await _properties.Find(propertyFilter).Limit(10).ToListAsync();
        var contacts = await _contacts.Find(contactFilter).Limit(10).ToListAsync();

        var opportunities = new List<OpportunityMatchDto>();

        foreach (var property in properties.Take(5))
        {
            foreach (var contact in contacts.Take(2))
            {
                var matchScore = CalculateMatchScore(property, contact);
                if (matchScore > 50)
                {
                    opportunities.Add(new OpportunityMatchDto
                    {
                        Id = Guid.NewGuid().ToString(),
                        PropertyId = property.Id,
                        PropertyTitle = property.Title,
                        ContactId = contact.Id,
                        ContactName = contact.FullName,
                        MatchScore = matchScore,
                        Reason = GetMatchReason(property, contact),
                        CreatedAt = DateTime.UtcNow
                    });
                }
            }
        }

        return opportunities.OrderByDescending(o => o.MatchScore).Take(10).ToList();
    }

    private double CalculateMatchScore(Property property, Contact contact)
    {
        double score = 60;
        return score;
    }

    private string GetMatchReason(Property property, Contact contact)
    {
        return "Profil intéressant";
    }

    private Task<List<DashboardAlertDto>> GetAlertsAsync()
    {
        var alerts = new List<DashboardAlertDto>();
        return Task.FromResult(alerts);
    }

    private async Task<List<ObjectId>> GetAllowedAgencyObjectIdsAsync(string userId)
    {
        var userAgencies = await _userAgencies
            .Find(ua => ua.UserId == userId && ua.IsActive)
            .ToListAsync();

        return userAgencies
            .Select(ua => ua.AgencyId)
            .Where(id => !string.IsNullOrWhiteSpace(id) && ObjectId.TryParse(id, out _))
            .Select(ObjectId.Parse)
            .Distinct()
            .ToList();
    }

    private static List<ObjectId> ResolveScopedAgencyIds(IReadOnlyCollection<ObjectId> allowedAgencyIds, string? requestedAgencyId)
    {
        if (allowedAgencyIds.Count == 0)
        {
            return new List<ObjectId>();
        }

        if (string.IsNullOrWhiteSpace(requestedAgencyId))
        {
            return allowedAgencyIds.ToList();
        }

        if (!ObjectId.TryParse(requestedAgencyId, out var requestedId))
        {
            return new List<ObjectId>();
        }

        return allowedAgencyIds.Contains(requestedId)
            ? new List<ObjectId> { requestedId }
            : new List<ObjectId>();
    }
}
