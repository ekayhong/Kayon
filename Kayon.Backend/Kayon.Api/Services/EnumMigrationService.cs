using MongoDB.Bson;
using MongoDB.Driver;
using Serilog;

namespace Kayon.Api.Services;

/// <summary>
/// Service de migration pour convertir les enums des utilisateurs
/// Convertit les anciens enums (entiers) en strings pour MongoDB
/// </summary>
public interface IEnumMigrationService
{
    Task MigrateUsersEnumsAsync();
}

public class EnumMigrationService : IEnumMigrationService
{
    private readonly IMongoDatabase _database;
    private readonly ILogger<EnumMigrationService> _logger;

    public EnumMigrationService(IMongoDatabase database, ILogger<EnumMigrationService> logger)
    {
        _database = database;
        _logger = logger;
    }

    /// <summary>
    /// Migre les enums des utilisateurs d'entiers en strings
    /// - role: 0→"SuperAdmin", 1→"Administrator", 2→"Commercial", 3→"Secretary"
    /// - civility: 0→"Mrs", 1→"Mr", 2→"Doctor", 3→"Professor", 4→"Master"
    /// - themeMode: 0→"System", 1→"Light", 2→"Dark"
    /// </summary>
    public async Task MigrateUsersEnumsAsync()
    {
        try
        {
            var usersCollection = _database.GetCollection<BsonDocument>("users");

            _logger.LogInformation("[ENUM MIGRATION] Début de la migration des enums des utilisateurs...");

            // Migration des enums: entiers → strings via pipeline aggregation
            var pipeline = new[]
            {
                new BsonDocument("$set", new BsonDocument
                {
                    {
                        "role", new BsonDocument("$switch", new BsonDocument
                        {
                            {
                                "branches", new BsonArray
                                {
                                    new BsonDocument { { "case", new BsonDocument("$eq", new BsonArray { "$role", 0 }) }, { "then", "SuperAdmin" } },
                                    new BsonDocument { { "case", new BsonDocument("$eq", new BsonArray { "$role", 1 }) }, { "then", "Administrator" } },
                                    new BsonDocument { { "case", new BsonDocument("$eq", new BsonArray { "$role", 2 }) }, { "then", "Commercial" } },
                                    new BsonDocument { { "case", new BsonDocument("$eq", new BsonArray { "$role", 3 }) }, { "then", "Secretary" } }
                                }
                            },
                            { "default", "Administrator" }
                        })
                    },
                    {
                        "civility", new BsonDocument("$switch", new BsonDocument
                        {
                            {
                                "branches", new BsonArray
                                {
                                    new BsonDocument { { "case", new BsonDocument("$eq", new BsonArray { "$civility", 0 }) }, { "then", "Mrs" } },
                                    new BsonDocument { { "case", new BsonDocument("$eq", new BsonArray { "$civility", 1 }) }, { "then", "Mr" } },
                                    new BsonDocument { { "case", new BsonDocument("$eq", new BsonArray { "$civility", 2 }) }, { "then", "Doctor" } },
                                    new BsonDocument { { "case", new BsonDocument("$eq", new BsonArray { "$civility", 3 }) }, { "then", "Professor" } },
                                    new BsonDocument { { "case", new BsonDocument("$eq", new BsonArray { "$civility", 4 }) }, { "then", "Master" } }
                                }
                            },
                            { "default", "Mr" }
                        })
                    },
                    {
                        "themeMode", new BsonDocument("$switch", new BsonDocument
                        {
                            {
                                "branches", new BsonArray
                                {
                                    new BsonDocument { { "case", new BsonDocument("$eq", new BsonArray { "$themeMode", 0 }) }, { "then", "System" } },
                                    new BsonDocument { { "case", new BsonDocument("$eq", new BsonArray { "$themeMode", 1 }) }, { "then", "Light" } },
                                    new BsonDocument { { "case", new BsonDocument("$eq", new BsonArray { "$themeMode", 2 }) }, { "then", "Dark" } }
                                }
                            },
                            { "default", "System" }
                        })
                    }
                })
            };

            // Utiliser UpdateManyAsync avec une définition de mise à jour basée sur le pipeline
            var update = new BsonDocumentCommand<BsonDocument>(
                new BsonDocument("update", "users")
                    .Add("updates", new BsonArray
                    {
                        new BsonDocument
                        {
                            { "q", new BsonDocument() },
                            { "u", new BsonArray(pipeline) },
                            { "multi", true }
                        }
                    })
            );

            var result = await usersCollection.Database.RunCommandAsync(update);

            var modifiedCount = result["ok"].AsInt32 > 0 ? result.GetValue("nModified", 0).ToInt32() : 0;
            var matchedCount = result.GetValue("n", 0).ToInt32();

            _logger.LogInformation(
                "[ENUM MIGRATION] Migration terminée. Documents modifiés: {ModifiedCount}, Documents matchés: {MatchedCount}",
                modifiedCount,
                matchedCount
            );

            if (modifiedCount > 0)
            {
                _logger.LogWarning(
                    "[ENUM MIGRATION] ⚠️ {ModifiedCount} utilisateurs ont eu leurs enums convertis en strings",
                    modifiedCount
                );
            }
            else
            {
                _logger.LogInformation("[ENUM MIGRATION] ✅ Tous les utilisateurs ont déjà des enums en strings");
            }
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "[ENUM MIGRATION] Erreur lors de la migration des enums");
            throw;
        }
    }
}
