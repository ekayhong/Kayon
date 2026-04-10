using MongoDB.Driver;
using Kayon.Api.Models;
using Kayon.Api.Configurations;
using System.Diagnostics;

namespace Kayon.Api.Services.Migrations;

/// <summary>
/// Orchestrateur des migrations
/// Découvre automatiquement toutes les migrations et les exécute dans l'ordre
/// </summary>
public interface IMigrationRunner
{
    /// <summary>
    /// Exécuter toutes les migrations en attente
    /// </summary>
    Task RunAllPendingMigrationsAsync();
}

public class MigrationRunner : IMigrationRunner
{
    private readonly IServiceProvider _serviceProvider;
    private readonly IMigrationHistoryService _historyService;
    private readonly ILogger<MigrationRunner> _logger;

    public MigrationRunner(
        IServiceProvider serviceProvider,
        IMigrationHistoryService historyService,
        ILogger<MigrationRunner> logger)
    {
        _serviceProvider = serviceProvider;
        _historyService = historyService;
        _logger = logger;
    }

    public async Task RunAllPendingMigrationsAsync()
    {
        try
        {
            _logger.LogInformation("Starting migration runner...");

            // Découvrir toutes les migrations enregistrées
            var migrations = _serviceProvider.GetServices<IMigration>();
            var migrationList = migrations.OrderBy(m => m.Name).ToList();

            _logger.LogInformation($"Found {migrationList.Count} migrations");

            foreach (var migration in migrationList)
            {
                // Vérifier si déjà appliquée
                var alreadyApplied = await _historyService.HasMigrationBeenAppliedAsync(migration.Name);
                if (alreadyApplied)
                {
                    _logger.LogInformation($"⏭️  Migration '{migration.Name}' already applied, skipping");
                    continue;
                }

                _logger.LogInformation($"▶️  Running migration: {migration.Name}");
                _logger.LogInformation($"   Description: {migration.Description}");

                var stopwatch = Stopwatch.StartNew();

                try
                {
                    await migration.ExecuteAsync();
                    stopwatch.Stop();

                    // Enregistrer le succès
                    await _historyService.RecordMigrationAsync(
                        migration.Name,
                        stopwatch.ElapsedMilliseconds,
                        0, // itemsProcessed sera défini par la migration elle-même
                        migration.Description
                    );

                    _logger.LogInformation($"✅ Migration '{migration.Name}' completed in {stopwatch.ElapsedMilliseconds}ms");
                }
                catch (Exception ex)
                {
                    stopwatch.Stop();
                    _logger.LogError($"❌ Migration '{migration.Name}' failed: {ex.Message}");

                    // Enregistrer l'erreur
                    await _historyService.RecordMigrationErrorAsync(
                        migration.Name,
                        stopwatch.ElapsedMilliseconds,
                        ex.Message
                    );

                    throw;
                }
            }

            _logger.LogInformation("✅ All migrations completed successfully");
        }
        catch (Exception ex)
        {
            _logger.LogError($"❌ Critical error in migration runner: {ex.Message}");
            throw;
        }
    }
}
