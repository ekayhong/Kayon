using MongoDB.Driver;
using Kayon.Api.Models;
using Kayon.Api.Configurations;

namespace Kayon.Api.Services;

/// <summary>
/// Service pour gérer les associations utilisateur-agence
/// Implémente la relation many-to-many entre User et Agency
/// </summary>
public class UserAgencyService : BaseMongoService<UserAgency>, IUserAgencyService
{
    private readonly IMongoDatabase _database;
    private readonly IMongoCollection<UserAgency> _userAgencies;
    private readonly IMongoCollection<User> _users;
    private readonly IMongoCollection<Agency> _agencies;
    private readonly ILogger<UserAgencyService> _logger;

    public UserAgencyService(IMongoDatabase database, ILogger<UserAgencyService> logger)
        : base(database, MongoDbSettings.Collections.UserAgencies)
    {
        _database = database;
        _userAgencies = database.GetCollection<UserAgency>(MongoDbSettings.Collections.UserAgencies);
        _users = database.GetCollection<User>(MongoDbSettings.Collections.Users);
        _agencies = database.GetCollection<Agency>(MongoDbSettings.Collections.Agencies);
        _logger = logger;
    }

    public async Task<UserAgency> AddUserToAgencyAsync(string userId, string agencyId, UserRole role = UserRole.Secretary)
    {
        _logger.LogInformation($"Adding user {userId} to agency {agencyId} with role {role}");

        // Vérifier que l'association n'existe pas déjà
        var existing = await GetUserAgencyAsync(userId, agencyId);
        if (existing != null)
        {
            _logger.LogWarning($"User {userId} already belongs to agency {agencyId}");
            throw new InvalidOperationException($"User already belongs to this agency");
        }

        var userAgency = new UserAgency
        {
            UserId = userId,
            AgencyId = agencyId,
            Role = role,
            JoinedAt = DateTime.UtcNow,
            IsActive = true
        };

        await _collection.InsertOneAsync(userAgency);
        _logger.LogInformation($"User {userId} successfully added to agency {agencyId}");
        return userAgency;
    }

    public async Task<UserAgency?> GetUserAgencyAsync(string userId, string agencyId)
    {
        var filter = Builders<UserAgency>.Filter.And(
            Builders<UserAgency>.Filter.Eq(ua => ua.UserId, userId),
            Builders<UserAgency>.Filter.Eq(ua => ua.AgencyId, agencyId),
            Builders<UserAgency>.Filter.Eq(ua => ua.IsActive, true)
        );

        return await _collection.Find(filter).FirstOrDefaultAsync();
    }

    public async Task<IEnumerable<UserAgency>> GetUserAgenciesAsync(string userId)
    {
        _logger.LogInformation($"Getting all agencies for user {userId}");
        
        var filter = Builders<UserAgency>.Filter.And(
            Builders<UserAgency>.Filter.Eq(ua => ua.UserId, userId),
            Builders<UserAgency>.Filter.Eq(ua => ua.IsActive, true)
        );

        return await _collection
            .Find(filter)
            .Sort(Builders<UserAgency>.Sort.Descending(ua => ua.JoinedAt))
            .ToListAsync();
    }

    public async Task<IEnumerable<UserAgency>> GetAgencyUsersAsync(string agencyId)
    {
        _logger.LogInformation($"Getting all users for agency {agencyId}");
        
        var filter = Builders<UserAgency>.Filter.And(
            Builders<UserAgency>.Filter.Eq(ua => ua.AgencyId, agencyId),
            Builders<UserAgency>.Filter.Eq(ua => ua.IsActive, true)
        );

        return await _collection
            .Find(filter)
            .Sort(Builders<UserAgency>.Sort.Ascending(ua => ua.Role).Ascending(ua => ua.JoinedAt))
            .ToListAsync();
    }

    public async Task<PagedResult<UserAgency>> GetAgencyUsersPagedAsync(string agencyId, int page, int pageSize, string? search)
    {
        _logger.LogInformation($"Getting paged users for agency {agencyId}, page {page}, pageSize {pageSize}, search: {search}");

        // Filtre de base
        var filterBuilder = Builders<UserAgency>.Filter;
        var filter = filterBuilder.And(
            filterBuilder.Eq(ua => ua.AgencyId, agencyId),
            filterBuilder.Eq(ua => ua.IsActive, true)
        );

        // Si recherche, on doit faire une lookup pour chercher sur User.FirstName, LastName, Email
        if (!string.IsNullOrWhiteSpace(search))
        {
            // Pour la recherche simple, on peut aussi filtrer par userId pattern
            // mais idéalement on ferait une aggregation avec lookup
            // Pour l'instant, on va laisser la recherche optionnelle au niveau client
            _logger.LogWarning("Search functionality in UserAgency requires aggregation pipeline");
        }

        // Compter le total
        var totalCount = await _collection.CountDocumentsAsync(filter);

        // Récupérer les items paginés
        var userAgencies = await _collection
            .Find(filter)
            .Sort(Builders<UserAgency>.Sort.Ascending(ua => ua.Role).Ascending(ua => ua.JoinedAt))
            .Skip((page - 1) * pageSize)
            .Limit(pageSize)
            .ToListAsync();

        return new PagedResult<UserAgency>
        {
            Items = userAgencies,
            TotalCount = (int)totalCount,
            Page = page,
            PageSize = pageSize
        };
    }

    public async Task<bool> UpdateUserRoleInAgencyAsync(string userId, string agencyId, UserRole role)
    {
        _logger.LogInformation($"Updating role for user {userId} in agency {agencyId} to {role}");

        var filter = Builders<UserAgency>.Filter.And(
            Builders<UserAgency>.Filter.Eq(ua => ua.UserId, userId),
            Builders<UserAgency>.Filter.Eq(ua => ua.AgencyId, agencyId)
        );

        var update = Builders<UserAgency>.Update.Set(ua => ua.Role, role);
        var result = await _collection.UpdateOneAsync(filter, update);

        return result.ModifiedCount > 0;
    }

    public async Task<bool> RemoveUserFromAgencyAsync(string userId, string agencyId)
    {
        _logger.LogInformation($"Removing user {userId} from agency {agencyId}");

        var filter = Builders<UserAgency>.Filter.And(
            Builders<UserAgency>.Filter.Eq(ua => ua.UserId, userId),
            Builders<UserAgency>.Filter.Eq(ua => ua.AgencyId, agencyId)
        );

        var update = Builders<UserAgency>.Update
            .Set(ua => ua.IsActive, false)
            .Set(ua => ua.LeftAt, DateTime.UtcNow);

        var result = await _collection.UpdateOneAsync(filter, update);
        return result.ModifiedCount > 0;
    }

    public async Task<bool> DeleteUserAgencyAsync(string userAgencyId)
    {
        _logger.LogInformation($"Hard deleting UserAgency {userAgencyId}");
        return await base.DeleteAsync(userAgencyId);
    }

    public async Task<bool> IsAgencyAdminAsync(string userId, string agencyId)
    {
        var userAgency = await GetUserAgencyAsync(userId, agencyId);
        return userAgency?.Role == UserRole.Administrator;
    }

    public async Task<bool> UserBelongsToAgencyAsync(string userId, string agencyId)
    {
        var userAgency = await GetUserAgencyAsync(userId, agencyId);
        return userAgency != null;
    }
}
