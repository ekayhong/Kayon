using MongoDB.Driver;
using Kayon.Api.Models;
using Kayon.Api.Services.Migrations;

namespace Kayon.Api.Migrations;

/// <summary>
/// Migration pour ajouter le champ agencyId aux contacts existants
/// </summary>
public class AddAgencyIdToContactsMigration : IMigration
{
    private readonly IMongoDatabase _database;
    private readonly ILogger<AddAgencyIdToContactsMigration> _logger;

    public string Name => "20260225_AddAgencyIdToContacts";
    public string Description => "Ajoute le champ agencyId aux contacts en récupérant l'agence du créateur";

    public AddAgencyIdToContactsMigration(
        IMongoDatabase database,
        ILogger<AddAgencyIdToContactsMigration> logger)
    {
        _database = database;
        _logger = logger;
    }

    public async Task ExecuteAsync()
    {
        var contactsCollection = _database.GetCollection<Contact>("contacts");
        var userAgenciesCollection = _database.GetCollection<UserAgency>("userAgencies");
        
        // Trouver tous les contacts sans agencyId
        var filter = Builders<Contact>.Filter.Or(
            Builders<Contact>.Filter.Exists("agencyId", false),
            Builders<Contact>.Filter.Eq<string?>("agencyId", null),
            Builders<Contact>.Filter.Eq("agencyId", "")
        );
        
        var contacts = await contactsCollection.Find(filter).ToListAsync();
        
        _logger.LogInformation($"👥 Found {contacts.Count} contacts without agencyId");
        
        int updated = 0;
        int skipped = 0;
        
        foreach (var contact in contacts)
        {
            if (string.IsNullOrEmpty(contact.CreatedBy))
            {
                _logger.LogWarning($"   ⚠️  Contact {contact.Id} has no creator, skipping");
                skipped++;
                continue;
            }
            
            // Trouver l'agence du créateur
            var userAgency = await userAgenciesCollection
                .Find(ua => ua.UserId == contact.CreatedBy)
                .FirstOrDefaultAsync();
            
            if (userAgency == null)
            {
                if (skipped < 5)
                {
                    _logger.LogWarning($"   ⚠️  No agency found for creator {contact.CreatedBy}, skipping contact {contact.Id}");
                }
                skipped++;
                continue;
            }
            
            // Mettre à jour le contact avec l'agencyId
            var update = Builders<Contact>.Update.Set("agencyId", userAgency.AgencyId);
            
            await contactsCollection.UpdateOneAsync(
                Builders<Contact>.Filter.Eq("_id", contact.Id),
                update
            );
            
            if (updated < 10)
            {
                _logger.LogInformation($"   ✅ Updated contact {contact.Id} with agencyId {userAgency.AgencyId}");
            }
            updated++;
            
            if (updated % 100 == 0)
            {
                _logger.LogInformation($"   Progress: {updated} contacts updated...");
            }
        }
        
        _logger.LogInformation($"👥 Migration completed: {updated} contacts updated, {skipped} skipped");
    }
}
