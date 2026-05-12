using MongoDB.Driver;
using MongoDB.Bson;
using Kayon.Api.Models;
using Kayon.Api.Configurations;

namespace Kayon.Api.Services;

/// <summary>
/// Service pour l'initialisation des indices MongoDB
/// Les indices améliorent les performances des requêtes fréquemment utilisées
/// </summary>
public static class MongoDbIndexService
{
    /// <summary>
    /// Créer tous les indices nécessaires pour les collections
    /// À appeler au démarrage de l'application
    /// </summary>
    public static async Task CreateIndicesAsync(IMongoDatabase database)
    {
        // Indices pour User
        await CreateUserIndicesAsync(database);
        
        // Indices pour Agency
        await CreateAgencyIndicesAsync(database);
        
        // Indices pour UserAgency
        await CreateUserAgencyIndicesAsync(database);
        
        // Indices pour Property
        await CreatePropertyIndicesAsync(database);
        
        // Indices pour Contact
        await CreateContactIndicesAsync(database);

        // Indices pour UserTablePreference
        await CreateUserTablePreferenceIndicesAsync(database);

        // Indices pour la projection des compteurs prospects
        await CreatePropertyProspectReadModelIndicesAsync(database);
    }

    private static async Task CreateUserIndicesAsync(IMongoDatabase database)
    {
        var usersCollection = database.GetCollection<User>(MongoDbSettings.Collections.Users);

        // Index sur email (unique)
        var emailIndexModel = new CreateIndexModel<User>(
            Builders<User>.IndexKeys.Ascending(u => u.Email),
            new CreateIndexOptions { Unique = true, Name = "idx_user_email" }
        );
        await usersCollection.Indexes.CreateOneAsync(emailIndexModel);

        // Index sur AgencyId (pour requêtes backwards compatible)

        // Index composite sur IsActive et CreatedAt
        var activeCreatedIndexModel = new CreateIndexModel<User>(
            Builders<User>.IndexKeys.Ascending(u => u.IsActive).Descending(u => u.CreatedAt),
            new CreateIndexOptions { Name = "idx_user_active_created" }
        );
        await usersCollection.Indexes.CreateOneAsync(activeCreatedIndexModel);
    }

    private static async Task CreateAgencyIndicesAsync(IMongoDatabase database)
    {
        var agenciesCollection = database.GetCollection<Agency>(MongoDbSettings.Collections.Agencies);

        // Index sur BusinessId
        var businessIdIndexModel = new CreateIndexModel<Agency>(
            Builders<Agency>.IndexKeys.Ascending(a => a.BusinessId),
            new CreateIndexOptions { Name = "idx_agency_businessId" }
        );
        await agenciesCollection.Indexes.CreateOneAsync(businessIdIndexModel);


        // Index sur LegalName (pour recherche)
        var legalNameIndexModel = new CreateIndexModel<Agency>(
            Builders<Agency>.IndexKeys.Ascending(a => a.LegalName),
            new CreateIndexOptions { Name = "idx_agency_legalName" }
        );
        await agenciesCollection.Indexes.CreateOneAsync(legalNameIndexModel);
    }

    private static async Task CreateUserAgencyIndicesAsync(IMongoDatabase database)
    {
        var userAgenciesCollection = database.GetCollection<UserAgency>(MongoDbSettings.Collections.UserAgencies);

        // Index composite sur UserId + AgencyId + IsActive (très utilisé)
        var userAgencyIndexModel = new CreateIndexModel<UserAgency>(
            Builders<UserAgency>.IndexKeys.Ascending(ua => ua.UserId).Ascending(ua => ua.AgencyId).Ascending(ua => ua.IsActive),
            new CreateIndexOptions { Name = "idx_useragency_user_agency_active", Unique = false }
        );
        await userAgenciesCollection.Indexes.CreateOneAsync(userAgencyIndexModel);

        // Index sur AgencyId + IsActive (pour lister les users d'une agence)
        var agencyActiveIndexModel = new CreateIndexModel<UserAgency>(
            Builders<UserAgency>.IndexKeys.Ascending(ua => ua.AgencyId).Ascending(ua => ua.IsActive),
            new CreateIndexOptions { Name = "idx_useragency_agency_active" }
        );
        await userAgenciesCollection.Indexes.CreateOneAsync(agencyActiveIndexModel);

        // Index sur UserId + IsActive (pour lister les agences d'un user)
        var userActiveIndexModel = new CreateIndexModel<UserAgency>(
            Builders<UserAgency>.IndexKeys.Ascending(ua => ua.UserId).Ascending(ua => ua.IsActive),
            new CreateIndexOptions { Name = "idx_useragency_user_active" }
        );
        await userAgenciesCollection.Indexes.CreateOneAsync(userActiveIndexModel);

        // Index sur JoinedAt (pour trierpour statistiques)
        var joinedAtIndexModel = new CreateIndexModel<UserAgency>(
            Builders<UserAgency>.IndexKeys.Descending(ua => ua.JoinedAt),
            new CreateIndexOptions { Name = "idx_useragency_joinedAt" }
        );
        await userAgenciesCollection.Indexes.CreateOneAsync(joinedAtIndexModel);
    }

    private static async Task CreatePropertyIndicesAsync(IMongoDatabase database)
    {
        var propertiesCollection = database.GetCollection<Property>(MongoDbSettings.Collections.Properties);

        // Index composite sur Status + TransactionType
        var statusTransactionIndexModel = new CreateIndexModel<Property>(
            Builders<Property>.IndexKeys.Ascending(p => p.Status).Ascending(p => p.TransactionType),
            new CreateIndexOptions { Name = "idx_property_status_transaction" }
        );
        await propertiesCollection.Indexes.CreateOneAsync(statusTransactionIndexModel);

        var scopeMatchIndexModel = new CreateIndexModel<Property>(
            Builders<Property>.IndexKeys
                .Ascending(p => p.AgencyId)
                .Ascending(p => p.Status)
                .Ascending(p => p.TransactionType)
                .Ascending(p => p.PropertyType),
            new CreateIndexOptions { Name = "idx_property_scope_match" }
        );
        await propertiesCollection.Indexes.CreateOneAsync(scopeMatchIndexModel);

        var locationMatchIndexModel = new CreateIndexModel<Property>(
            Builders<Property>.IndexKeys
                .Ascending(p => p.AgencyId)
                .Ascending(p => p.PublicTown)
                .Ascending(p => p.PublicPostalCode),
            new CreateIndexOptions { Name = "idx_property_location_match" }
        );
        await propertiesCollection.Indexes.CreateOneAsync(locationMatchIndexModel);

        var pricingMatchIndexModel = new CreateIndexModel<Property>(
            Builders<Property>.IndexKeys
                .Ascending(p => p.AgencyId)
                .Ascending(p => p.NetSellerPrice)
                .Ascending(p => p.AgencyFeesIncludedPrice)
                .Ascending(p => p.MonthlyRent),
            new CreateIndexOptions { Name = "idx_property_pricing_match" }
        );
        await propertiesCollection.Indexes.CreateOneAsync(pricingMatchIndexModel);

        var surfaceMatchIndexModel = new CreateIndexModel<Property>(
            Builders<Property>.IndexKeys
                .Ascending(p => p.AgencyId)
                .Ascending(p => p.TotalArea)
                .Ascending(p => p.LivingArea)
                .Ascending(p => p.LandArea)
                .Ascending(p => p.RoomsCount)
                .Ascending(p => p.BedroomsCount),
            new CreateIndexOptions { Name = "idx_property_surface_match" }
        );
        await propertiesCollection.Indexes.CreateOneAsync(surfaceMatchIndexModel);

        // Index géospatial sur Address.Coordinates
        var geoIndexModel = new CreateIndexModel<Property>(
            Builders<Property>.IndexKeys.Geo2DSphere("address.coordinates"),
            new CreateIndexOptions { Name = "idx_property_geo" }
        );
        await propertiesCollection.Indexes.CreateOneAsync(geoIndexModel);

        // Gère la transition legacy: ancien index "idx_property_agent" sur "agent"
        // et nouveau besoin sur "negotiatorUserId".
        await EnsurePropertyAgentIndexAsync(propertiesCollection);

        // Index unique sur propertyCode (compatibilité legacy via filtre partiel).
        await EnsurePropertyCodeUniqueIndexAsync(propertiesCollection);

        // Index sur CreatedAt
        var createdAtIndexModel = new CreateIndexModel<Property>(
            Builders<Property>.IndexKeys.Descending(p => p.CreatedAt),
            new CreateIndexOptions { Name = "idx_property_created" }
        );
        await propertiesCollection.Indexes.CreateOneAsync(createdAtIndexModel);
    }

    private static async Task EnsurePropertyCodeUniqueIndexAsync(IMongoCollection<Property> propertiesCollection)
    {
        const string indexName = "idx_property_code_unique";

        var propertyCodeIndexModel = new CreateIndexModel<Property>(
            Builders<Property>.IndexKeys.Ascending(p => p.PropertyCode),
            new CreateIndexOptions<Property>
            {
                Name = indexName,
                Unique = true,
                Sparse = true
            }
        );

        try
        {
            await propertiesCollection.Indexes.CreateOneAsync(propertyCodeIndexModel);
        }
        catch (MongoCommandException ex) when (ex.Message.Contains("existing index has the same name", StringComparison.OrdinalIgnoreCase))
        {
            // Si l'index existe avec de mauvaises options, on le recrée proprement.
            await propertiesCollection.Indexes.DropOneAsync(indexName);

            try
            {
                await propertiesCollection.Indexes.CreateOneAsync(propertyCodeIndexModel);
                Console.WriteLine("✅ Index idx_property_code_unique recréé après conflit de nom");
            }
            catch (MongoCommandException recreateEx) when (recreateEx.Message.Contains("E11000", StringComparison.OrdinalIgnoreCase))
            {
                // Ne pas bloquer le démarrage en présence de doublons legacy.
                Console.WriteLine("⚠️ Index unique propertyCode non créé: doublons détectés (E11000). Nettoyez les doublons puis redémarrez.");
            }
        }
        catch (MongoCommandException ex) when (ex.Message.Contains("E11000", StringComparison.OrdinalIgnoreCase))
        {
            // Ne pas bloquer le démarrage en présence de doublons legacy.
            Console.WriteLine("⚠️ Index unique propertyCode non créé: doublons détectés (E11000). Nettoyez les doublons puis redémarrez.");
        }
    }

    private static async Task EnsurePropertyAgentIndexAsync(IMongoCollection<Property> propertiesCollection)
    {
        const string indexName = "idx_property_agent";
        var existingIndexes = await propertiesCollection.Indexes.List().ToListAsync();
        var existingIndex = existingIndexes.FirstOrDefault(i =>
            i.TryGetValue("name", out var name) && name == indexName);

        if (existingIndex != null)
        {
            var keyDoc = existingIndex.GetValue("key", new BsonDocument()).AsBsonDocument;
            var isExpectedKey = keyDoc.ElementCount == 1 &&
                                keyDoc.TryGetValue("negotiatorUserId", out var keyValue) &&
                                keyValue.ToInt32() == 1;

            if (!isExpectedKey)
            {
                await propertiesCollection.Indexes.DropOneAsync(indexName);
                Console.WriteLine("✅ Index legacy idx_property_agent supprimé (clé != negotiatorUserId)");
            }
        }

        var agentIndexModel = new CreateIndexModel<Property>(
            Builders<Property>.IndexKeys.Ascending(p => p.NegotiatorUserId),
            new CreateIndexOptions { Name = indexName }
        );

        try
        {
            await propertiesCollection.Indexes.CreateOneAsync(agentIndexModel);
        }
        catch (MongoCommandException ex) when (ex.Message.Contains("existing index has the same name", StringComparison.OrdinalIgnoreCase))
        {
            // Dernier filet de sécurité: en cas de conflit tardif, on remplace l'index puis on retente.
            await propertiesCollection.Indexes.DropOneAsync(indexName);
            await propertiesCollection.Indexes.CreateOneAsync(agentIndexModel);
            Console.WriteLine("✅ Index idx_property_agent recréé après conflit de nom");
        }
    }

    private static async Task CreateContactIndicesAsync(IMongoDatabase database)
    {
        var contactsCollection = database.GetCollection<Contact>(MongoDbSettings.Collections.Contacts);

        // Lister tous les index existants
        var existingIndexes = await contactsCollection.Indexes.List().ToListAsync();
        
        // Supprimer tous les index sauf _id_
        foreach (var index in existingIndexes)
        {
            var indexName = index["name"].AsString;
            if (indexName != "_id_")
            {
                try
                {
                    await contactsCollection.Indexes.DropOneAsync(indexName);
                    Console.WriteLine($"✅ Index {indexName} supprimé");
                }
                catch (MongoCommandException ex)
                {
                    Console.WriteLine($"⚠️ Impossible de supprimer l'index {indexName}: {ex.Message}");
                }
            }
        }

        // Index sur Roles (mappé à "roles" dans MongoDB)
        var contactRolesIndexModel = new CreateIndexModel<Contact>(
            Builders<Contact>.IndexKeys.Ascending(c => c.Roles),
            new CreateIndexOptions { Name = "idx_contact_roles" }
        );
        await contactsCollection.Indexes.CreateOneAsync(contactRolesIndexModel);

        // Index principal des listings: scope agence + tri CreatedAt desc
        var contactAgencyCreatedAtIndexModel = new CreateIndexModel<Contact>(
            Builders<Contact>.IndexKeys
                .Ascending(c => c.AgencyId)
                .Descending(c => c.CreatedAt),
            new CreateIndexOptions { Name = "idx_contact_agency_created" }
        );
        await contactsCollection.Indexes.CreateOneAsync(contactAgencyCreatedAtIndexModel);

        // Index des listings filtrés par rôles dans une agence
        var contactAgencyRolesCreatedAtIndexModel = new CreateIndexModel<Contact>(
            Builders<Contact>.IndexKeys
                .Ascending(c => c.AgencyId)
                .Ascending(c => c.Roles)
                .Descending(c => c.CreatedAt),
            new CreateIndexOptions { Name = "idx_contact_agency_roles_created" }
        );
        await contactsCollection.Indexes.CreateOneAsync(contactAgencyRolesCreatedAtIndexModel);

        var contactBuyerBudgetMinIndexModel = new CreateIndexModel<Contact>(
            Builders<Contact>.IndexKeys.Ascending("BuyerProfile.BudgetMin"),
            new CreateIndexOptions { Name = "idx_contact_buyer_budget_min" }
        );
        await contactsCollection.Indexes.CreateOneAsync(contactBuyerBudgetMinIndexModel);

        var contactBuyerBudgetMaxIndexModel = new CreateIndexModel<Contact>(
            Builders<Contact>.IndexKeys.Ascending("BuyerProfile.BudgetMax"),
            new CreateIndexOptions { Name = "idx_contact_buyer_budget_max" }
        );
        await contactsCollection.Indexes.CreateOneAsync(contactBuyerBudgetMaxIndexModel);

        var contactBuyerPropertyTypesIndexModel = new CreateIndexModel<Contact>(
            Builders<Contact>.IndexKeys.Ascending("BuyerProfile.PropertyTypesWanted"),
            new CreateIndexOptions { Name = "idx_contact_buyer_property_types" }
        );
        await contactsCollection.Indexes.CreateOneAsync(contactBuyerPropertyTypesIndexModel);

        var contactBuyerTransactionTypesIndexModel = new CreateIndexModel<Contact>(
            Builders<Contact>.IndexKeys.Ascending("BuyerProfile.TransactionTypesWanted"),
            new CreateIndexOptions { Name = "idx_contact_buyer_transaction_types" }
        );
        await contactsCollection.Indexes.CreateOneAsync(contactBuyerTransactionTypesIndexModel);

        var contactBuyerCitiesIndexModel = new CreateIndexModel<Contact>(
            Builders<Contact>.IndexKeys.Ascending("BuyerProfile.PreferredCities"),
            new CreateIndexOptions { Name = "idx_contact_buyer_cities" }
        );
        await contactsCollection.Indexes.CreateOneAsync(contactBuyerCitiesIndexModel);

        var contactBuyerPostalCodesIndexModel = new CreateIndexModel<Contact>(
            Builders<Contact>.IndexKeys.Ascending("BuyerProfile.PreferredPostalCodes"),
            new CreateIndexOptions { Name = "idx_contact_buyer_postal_codes" }
        );
        await contactsCollection.Indexes.CreateOneAsync(contactBuyerPostalCodesIndexModel);

        // Index sur Email (non-unique pour éviter les conflits)
        // Note: L'email n'est pas forcément unique car plusieurs contacts peuvent partager un email
        var emailIndexModel = new CreateIndexModel<Contact>(
            Builders<Contact>.IndexKeys.Ascending(c => c.Email),
            new CreateIndexOptions { Sparse = true, Name = "idx_contact_email" }
        );
        await contactsCollection.Indexes.CreateOneAsync(emailIndexModel);

        await EnsureContactCodeUniqueIndexAsync(contactsCollection);

        // Index sur OwnedProperties
        var ownedPropertiesIndexModel = new CreateIndexModel<Contact>(
            Builders<Contact>.IndexKeys.Ascending(c => c.OwnedProperties),
            new CreateIndexOptions { Name = "idx_contact_owned_properties" }
        );
        await contactsCollection.Indexes.CreateOneAsync(ownedPropertiesIndexModel);

        // Index sur CreatedAt
        var createdAtIndexModel = new CreateIndexModel<Contact>(
            Builders<Contact>.IndexKeys.Descending(c => c.CreatedAt),
            new CreateIndexOptions { Name = "idx_contact_created" }
        );
        await contactsCollection.Indexes.CreateOneAsync(createdAtIndexModel);
    }

    private static async Task EnsureContactCodeUniqueIndexAsync(IMongoCollection<Contact> contactsCollection)
    {
        const string indexName = "idx_contact_code_unique";

        var contactCodeIndexModel = new CreateIndexModel<Contact>(
            Builders<Contact>.IndexKeys.Ascending(c => c.ContactCode),
            new CreateIndexOptions<Contact>
            {
                Name = indexName,
                Unique = true,
                Sparse = true
            }
        );

        try
        {
            await contactsCollection.Indexes.CreateOneAsync(contactCodeIndexModel);
        }
        catch (MongoCommandException ex) when (ex.Message.Contains("existing index has the same name", StringComparison.OrdinalIgnoreCase))
        {
            await contactsCollection.Indexes.DropOneAsync(indexName);

            try
            {
                await contactsCollection.Indexes.CreateOneAsync(contactCodeIndexModel);
                Console.WriteLine("✅ Index idx_contact_code_unique recréé après conflit de nom");
            }
            catch (MongoCommandException recreateEx) when (recreateEx.Message.Contains("E11000", StringComparison.OrdinalIgnoreCase))
            {
                Console.WriteLine("⚠️ Index unique contactCode non créé: doublons détectés (E11000). Nettoyez les doublons puis redémarrez.");
            }
        }
        catch (MongoCommandException ex) when (ex.Message.Contains("E11000", StringComparison.OrdinalIgnoreCase))
        {
            Console.WriteLine("⚠️ Index unique contactCode non créé: doublons détectés (E11000). Nettoyez les doublons puis redémarrez.");
        }
    }

    private static async Task CreateUserTablePreferenceIndicesAsync(IMongoDatabase database)
    {
        var collection = database.GetCollection<UserTablePreference>(
            MongoDbSettings.Collections.UserTablePreferences);

        var uniqueByScopeAndAgency = new CreateIndexModel<UserTablePreference>(
            Builders<UserTablePreference>.IndexKeys
                .Ascending(x => x.UserId)
                .Ascending(x => x.Scope)
                .Ascending(x => x.AgencyId),
            new CreateIndexOptions
            {
                Name = "idx_user_table_pref_user_scope_agency_unique",
                Unique = true
            }
        );

        var updatedAtIndex = new CreateIndexModel<UserTablePreference>(
            Builders<UserTablePreference>.IndexKeys
                .Descending(x => x.UpdatedAtUtc),
            new CreateIndexOptions
            {
                Name = "idx_user_table_pref_updatedAt"
            }
        );

        await collection.Indexes.CreateOneAsync(uniqueByScopeAndAgency);
        await collection.Indexes.CreateOneAsync(updatedAtIndex);
    }

    private static async Task CreatePropertyProspectReadModelIndicesAsync(IMongoDatabase database)
    {
        var collection = database.GetCollection<PropertyProspectReadModel>(
            MongoDbSettings.Collections.PropertyProspectReadModels);

        var agencyUpdatedAtIndex = new CreateIndexModel<PropertyProspectReadModel>(
            Builders<PropertyProspectReadModel>.IndexKeys
                .Ascending(x => x.AgencyId)
                .Descending(x => x.UpdatedAt),
            new CreateIndexOptions
            {
                Name = "idx_property_prospect_agency_updatedAt"
            }
        );

        await collection.Indexes.CreateOneAsync(agencyUpdatedAtIndex);
    }
}
