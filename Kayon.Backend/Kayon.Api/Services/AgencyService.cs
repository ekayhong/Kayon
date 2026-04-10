using Kayon.Api.Models;
using Kayon.Api.Configurations;
using Microsoft.Extensions.Options;
using Microsoft.Extensions.Caching.Memory;
using MongoDB.Driver;
using MongoDB.Bson;
using System.Security.Cryptography;
using System.Threading;

namespace Kayon.Api.Services
{
    /// <summary>
    /// Implementation of agency service.
    /// </summary>
    public class AgencyService : IAgencyService
    {
        private const string AgencyCodeCharacters = "ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789";
        private const int AgencyCodeRandomLength = 3;
        private static readonly TimeSpan AgencyCodeReservationDuration = TimeSpan.FromMinutes(15);
        private static readonly SemaphoreSlim AgencyCodeLock = new(1, 1);

        private readonly IMongoCollection<Agency> _agencies;
        private readonly IMongoCollection<BsonDocument> _agenciesRaw;
        private readonly IMongoCollection<User> _users;
        private readonly IMongoCollection<DemembrementBaremeDocument> _demembrementBaremes;
        private readonly IMemoryCache _memoryCache;
        private readonly IOptionsMonitor<DemembrementBaremeSettings> _defaultBaremeOptions;
        private readonly ILogger<AgencyService> _logger;

        public AgencyService(
            IMongoDatabase database,
            IMemoryCache memoryCache,
            IOptionsMonitor<DemembrementBaremeSettings> defaultBaremeOptions,
            ILogger<AgencyService> logger)
        {
            _agencies = database.GetCollection<Agency>("agencies");
            _agenciesRaw = database.GetCollection<BsonDocument>("agencies");
            _users = database.GetCollection<User>("users");
            _demembrementBaremes = database.GetCollection<DemembrementBaremeDocument>("demembrement_baremes");
            _memoryCache = memoryCache;
            _defaultBaremeOptions = defaultBaremeOptions;
            _logger = logger;
        }

        public async Task<IEnumerable<Agency>> GetAllAsync()
        {
            _logger.LogInformation("GetAllAsync called");
            var agencies = await _agencies.Find(_ => true).ToListAsync();
            _logger.LogInformation($"Found {agencies.Count} agencies before populate");
            return await PopulateAdminInfoAsync(agencies);
        }

        public async Task<Agency> GetByIdAsync(string id)
        {
            var agency = await _agencies.Find(a => a.Id == id).FirstOrDefaultAsync();
            if (agency == null) return null!;

            var agencies = await PopulateAdminInfoAsync(new[] { agency });
            return agencies.FirstOrDefault()!;
        }

        public Task<string> ReserveNextAgencyCodeAsync()
        {
            return GenerateUniqueAgencyCodeAsync(reserveCode: true);
        }

        public async Task<Agency> CreateAsync(Agency agency)
        {
            agency.Code = agency.Code.Trim().ToUpperInvariant();

            if (!string.IsNullOrWhiteSpace(agency.Code))
            {
                var existingAgency = await _agencies.Find(a => a.Code == agency.Code).FirstOrDefaultAsync();
                if (existingAgency != null)
                {
                    throw new InvalidOperationException($"Agency code '{agency.Code}' already exists");
                }
            }

            // Générer le code unique si non fourni
            if (string.IsNullOrWhiteSpace(agency.Code))
            {
                agency.Code = await GenerateUniqueAgencyCodeAsync(reserveCode: false);
            }
            
            await _agencies.InsertOneAsync(agency);
            await EnsureAgencyBaremeAsync(agency.Id);
            _memoryCache.Remove(GetReservationCacheKey(agency.Code));
            return agency;
        }

        private async Task EnsureAgencyBaremeAsync(string? agencyId)
        {
            if (string.IsNullOrWhiteSpace(agencyId))
            {
                return;
            }

            var exists = await _demembrementBaremes
                .Find(x => x.AgencyId == agencyId && x.IsActive)
                .AnyAsync();

            if (exists)
            {
                return;
            }

            var fallback = _defaultBaremeOptions.CurrentValue;
            var now = DateTime.UtcNow;

            var bareme = new DemembrementBaremeDocument
            {
                AgencyId = agencyId,
                Name = "Barème par défaut",
                IsActive = true,
                EffectiveFrom = now,
                UpdatedAt = now,
                DefaultUsufructPercentage = fallback.DefaultUsufructPercentage,
                LifeUsufructByAge = fallback.LifeUsufructByAge
                    .Select(x => new AgeBracket { MaxAge = x.MaxAge, UsufructPercentage = x.UsufructPercentage })
                    .ToList(),
                FixedTermUsufructByYears = fallback.FixedTermUsufructByYears
                    .Select(x => new FixedTermBracket { MaxYears = x.MaxYears, UsufructPercentage = x.UsufructPercentage })
                    .ToList(),
            };

            await _demembrementBaremes.InsertOneAsync(bareme);
        }

        /// <summary>
        /// Génère un code d'agence au format K + 3 caractères alphanumériques.
        /// Ex: K7XQ, K0A9, KZ3M
        /// Thread-safe sur une instance applicative via verrou + réservation temporaire.
        /// </summary>
        private async Task<string> GenerateUniqueAgencyCodeAsync(bool reserveCode)
        {
            await AgencyCodeLock.WaitAsync();
            try
            {
                for (var attempt = 0; attempt < 100; attempt++)
                {
                    var code = $"K{GenerateRandomSuffix(AgencyCodeRandomLength)}";
                    if (_memoryCache.TryGetValue(GetReservationCacheKey(code), out _))
                    {
                        continue;
                    }

                    var alreadyExists = await _agencies.Find(a => a.Code == code).AnyAsync();
                    if (alreadyExists)
                    {
                        continue;
                    }

                    if (reserveCode)
                    {
                        _memoryCache.Set(
                            GetReservationCacheKey(code),
                            true,
                            AgencyCodeReservationDuration);
                    }

                    _logger.LogInformation(
                        "Generated agency code: {AgencyCode} (reserved: {Reserved})",
                        code,
                        reserveCode);

                    return code;
                }

                throw new InvalidOperationException("Unable to generate a unique agency code");
            }
            finally
            {
                AgencyCodeLock.Release();
            }
        }

        private static string GenerateRandomSuffix(int length)
        {
            Span<char> buffer = stackalloc char[length];
            for (var index = 0; index < length; index++)
            {
                var charIndex = RandomNumberGenerator.GetInt32(AgencyCodeCharacters.Length);
                buffer[index] = AgencyCodeCharacters[charIndex];
            }

            return new string(buffer);
        }

        private static string GetReservationCacheKey(string code)
        {
            return $"agency-code-reservation:{code}";
        }

        public async Task<bool> UpdateAsync(string id, Agency agency)
        {
            // Vérifier d'abord que l'agence existe
            var exists = await _agencies.Find(a => a.Id == id).AnyAsync();
            if (!exists) return false;

            // Faire le remplacement
            var result = await _agencies.ReplaceOneAsync(a => a.Id == id, agency);

            // Retourner true si l'agence existe, même si rien n'a été modifié
            // (le cas où ModifiedCount = 0 signifie que les données sont identiques)
            return result.MatchedCount > 0;
        }

        public async Task<bool> UpdateLogoUrlAsync(string id, string? logoUrl)
        {
            var update = Builders<Agency>.Update.Set(a => a.LogoUrl, logoUrl);

            try
            {
                var result = await _agencies.UpdateOneAsync(a => a.Id == id, update);
                return result.MatchedCount > 0;
            }
            catch (MongoCommandException ex) when (ex.Message.Contains("_namespace", StringComparison.OrdinalIgnoreCase))
            {
                _logger.LogWarning(ex,
                    "Typed UpdateLogoUrl failed for agency {AgencyId} with unsupported operation. Falling back to raw bson update.",
                    id);

                var bsonUpdate = Builders<BsonDocument>.Update.Set("logoUrl", logoUrl);

                // Primary fallback: _id as ObjectId.
                if (ObjectId.TryParse(id, out var objectId))
                {
                    var objectIdFilter = Builders<BsonDocument>.Filter.Eq("_id", objectId);
                    var objectIdResult = await _agenciesRaw.UpdateOneAsync(objectIdFilter, bsonUpdate);
                    if (objectIdResult.MatchedCount > 0)
                    {
                        return true;
                    }
                }

                // Secondary fallback: _id persisted as string in some environments.
                var stringIdFilter = Builders<BsonDocument>.Filter.Eq("_id", id);
                var stringIdResult = await _agenciesRaw.UpdateOneAsync(stringIdFilter, bsonUpdate);
                return stringIdResult.MatchedCount > 0;
            }
        }

        public async Task<bool> DeleteAsync(string id)
        {
            var result = await _agencies.DeleteOneAsync(a => a.Id == id);
            return result.DeletedCount > 0;
        }

        public async Task<PagedResult<Agency>> GetPagedAsync(int page, int pageSize, string? search)
        {
            var filter = Builders<Agency>.Filter.Empty;
            if (!string.IsNullOrWhiteSpace(search))
            {
                // Recherche sur le nom légal, l'adresse, l'email ou le téléphone (case-insensitive)
                var regex = new MongoDB.Bson.BsonRegularExpression(search, "i");
                filter = Builders<Agency>.Filter.Or(
                    Builders<Agency>.Filter.Regex(a => a.LegalName, regex),
                    Builders<Agency>.Filter.Regex(a => a.Email, regex),
                    Builders<Agency>.Filter.Regex(a => a.Phone, regex),
                    Builders<Agency>.Filter.Regex(a => a.Address, regex)
                );
            }

            var totalCount = await _agencies.CountDocumentsAsync(filter);
            var items = await _agencies
                .Find(filter)
                .Skip((page - 1) * pageSize)
                .Limit(pageSize)
                .ToListAsync();

            var populatedItems = await PopulateAdminInfoAsync(items);

            return new PagedResult<Agency>
            {
                Items = populatedItems.ToList(),
                TotalCount = (int)totalCount,
                Page = page,
                PageSize = pageSize
            };
        }

        private Task<IEnumerable<Agency>> PopulateAdminInfoAsync(IEnumerable<Agency> agencies)
        {
            // Suppression de la gestion AdminId : retourne la liste telle quelle
            return Task.FromResult<IEnumerable<Agency>>(agencies.ToList());
        }
    }
}
