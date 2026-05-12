namespace Kayon.Api.Services.Migrations;

/// <summary>
/// Interface de base pour toutes les migrations MongoDB
/// Permet de créer des migrations réutilisables et découvertes automatiquement
/// </summary>
public interface IMigration
{
    /// <summary>
    /// Nom unique de la migration (ex: "20260203_MigrateUserAgencies")
    /// Doit être unique et incrémental (format: yyyyMMdd_Description)
    /// </summary>
    string Name { get; }

    /// <summary>
    /// Description de ce que fait la migration
    /// </summary>
    string Description { get; }

    /// <summary>
    /// Exécuter la migration
    /// </summary>
    Task ExecuteAsync();
}
