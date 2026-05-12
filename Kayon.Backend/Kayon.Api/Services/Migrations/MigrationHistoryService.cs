using MongoDB.Driver;
using Kayon.Api.Models;
using Kayon.Api.Configurations;

namespace Kayon.Api.Services.Migrations;

/// <summary>
/// Service pour gérer l'historique des migrations MongoDB
/// Enregistre quelles migrations ont été exécutées et quand
/// </summary>
public interface IMigrationHistoryService
{
    /// <summary>
    /// Vérifier si une migration a déjà été exécutée
    /// </summary>
    Task<bool> HasMigrationBeenAppliedAsync(string migrationName);

    /// <summary>
    /// Enregistrer une migration comme exécutée
    /// </summary>
    Task RecordMigrationAsync(string migrationName, long durationMs, int itemsProcessed, string? message = null);

    /// <summary>
    /// Enregistrer une migration en erreur
    /// </summary>
    Task RecordMigrationErrorAsync(string migrationName, long durationMs, string errorMessage);

    /// <summary>
    /// Récupérer l'historique complet des migrations
    /// </summary>
    Task<IEnumerable<MigrationHistory>> GetMigrationHistoryAsync();
}

public class MigrationHistoryService : IMigrationHistoryService
{
    private readonly IMongoCollection<MigrationHistory> _migrationHistories;
    private readonly ILogger<MigrationHistoryService> _logger;

    public MigrationHistoryService(IMongoDatabase database, ILogger<MigrationHistoryService> logger)
    {
        _migrationHistories = database.GetCollection<MigrationHistory>(MongoDbSettings.Collections.MigrationHistories);
        _logger = logger;
    }

    public async Task<bool> HasMigrationBeenAppliedAsync(string migrationName)
    {
        var filter = Builders<MigrationHistory>.Filter.And(
            Builders<MigrationHistory>.Filter.Eq(m => m.Name, migrationName),
            Builders<MigrationHistory>.Filter.Eq(m => m.Status, "Success")
        );

        var existing = await _migrationHistories.Find(filter).FirstOrDefaultAsync();
        return existing != null;
    }

    public async Task RecordMigrationAsync(string migrationName, long durationMs, int itemsProcessed, string? message = null)
    {
        var history = new MigrationHistory
        {
            Name = migrationName,
            AppliedAt = DateTime.UtcNow,
            DurationMs = durationMs,
            Status = "Success",
            Message = message,
            ItemsProcessed = itemsProcessed
        };

        await _migrationHistories.InsertOneAsync(history);
        _logger.LogInformation($"Migration '{migrationName}' recorded: {itemsProcessed} items, {durationMs}ms");
    }

    public async Task RecordMigrationErrorAsync(string migrationName, long durationMs, string errorMessage)
    {
        var history = new MigrationHistory
        {
            Name = migrationName,
            AppliedAt = DateTime.UtcNow,
            DurationMs = durationMs,
            Status = "Error",
            Message = errorMessage,
            ItemsProcessed = 0
        };

        await _migrationHistories.InsertOneAsync(history);
        _logger.LogError($"Migration '{migrationName}' failed: {errorMessage}");
    }

    public async Task<IEnumerable<MigrationHistory>> GetMigrationHistoryAsync()
    {
        return await _migrationHistories
            .Find(_ => true)
            .Sort(Builders<MigrationHistory>.Sort.Descending(m => m.AppliedAt))
            .ToListAsync();
    }
}
