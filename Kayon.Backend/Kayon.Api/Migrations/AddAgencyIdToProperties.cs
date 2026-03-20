using MongoDB.Driver;
using Kayon.Api.Models;
using Kayon.Api.Services.Migrations;

namespace Kayon.Api.Migrations;

/// <summary>
/// Migration pour ajouter le champ agencyId aux biens existants
/// </summary>
public class AddAgencyIdToPropertiesMigration : IMigration
{
    private readonly IMongoDatabase _database;
    private readonly ILogger<AddAgencyIdToPropertiesMigration> _logger;

    public string Name => "20260225_AddAgencyIdToProperties";
    public string Description => "Ajoute le champ agencyId aux biens en récupérant l'agence de l'agent";

    public AddAgencyIdToPropertiesMigration(
        IMongoDatabase database,
        ILogger<AddAgencyIdToPropertiesMigration> logger)
    {
        _database = database;
        _logger = logger;
    }

    public async Task ExecuteAsync()
    {
        var propertiesCollection = _database.GetCollection<Property>("properties");
        var userAgenciesCollection = _database.GetCollection<UserAgency>("userAgencies");
        
        // Trouver tous les biens sans agencyId
        var filter = Builders<Property>.Filter.Or(
            Builders<Property>.Filter.Exists("agencyId", false),
            Builders<Property>.Filter.Eq<string?>("agencyId", null),
            Builders<Property>.Filter.Eq("agencyId", "")
        );
        
        var properties = await propertiesCollection.Find(filter).ToListAsync();
        
        _logger.LogInformation($"🏠 Found {properties.Count} properties without agencyId");
        
        int updated = 0;
        int skipped = 0;
        
        foreach (var property in properties)
        {
            if (string.IsNullOrEmpty(property.NegotiatorUserId))
            {
                _logger.LogWarning($"   ⚠️  Property {property.Id} has no negotiator, skipping");
                skipped++;
                continue;
            }
            
            // Trouver l'agence du négociateur
            var userAgency = await userAgenciesCollection
                .Find(ua => ua.UserId == property.NegotiatorUserId)
                .FirstOrDefaultAsync();
            
            if (userAgency == null)
            {
                _logger.LogWarning($"   ⚠️  No agency found for negotiator {property.NegotiatorUserId}, skipping property {property.Id}");
                skipped++;
                continue;
            }
            
            // Mettre à jour le bien avec l'agencyId
            var update = Builders<Property>.Update.Set("agencyId", userAgency.AgencyId);
            
            await propertiesCollection.UpdateOneAsync(
                Builders<Property>.Filter.Eq("_id", property.Id),
                update
            );
            
            _logger.LogInformation($"   ✅ Updated property {property.Id} with agencyId {userAgency.AgencyId}");
            updated++;
        }
        
        _logger.LogInformation($"🏠 Migration completed: {updated} properties updated, {skipped} skipped");
    }
}
