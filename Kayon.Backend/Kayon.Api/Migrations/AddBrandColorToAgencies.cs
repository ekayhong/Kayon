using MongoDB.Driver;
using Kayon.Api.Models;
using Kayon.Api.Services.Migrations;

namespace Kayon.Api.Migrations;

/// <summary>
/// Migration pour ajouter le champ brandColor aux agences existantes
/// </summary>
public class AddBrandColorToAgenciesMigration : IMigration
{
    private readonly IMongoDatabase _database;
    private readonly ILogger<AddBrandColorToAgenciesMigration> _logger;

    public string Name => "20260224_AddBrandColorToAgencies";
    public string Description => "Ajoute le champ brandColor avec une couleur aléatoire aux agences existantes";

    public AddBrandColorToAgenciesMigration(
        IMongoDatabase database,
        ILogger<AddBrandColorToAgenciesMigration> logger)
    {
        _database = database;
        _logger = logger;
    }

    public async Task ExecuteAsync()
    {
        var collection = _database.GetCollection<Agency>("agencies");
        
        // Trouver toutes les agences sans brandColor
        var filter = Builders<Agency>.Filter.Or(
            Builders<Agency>.Filter.Exists("brandColor", false),
            Builders<Agency>.Filter.Eq("brandColor", "")
        );
        
        var agencies = await collection.Find(filter).ToListAsync();
        
        _logger.LogInformation($"🎨 Found {agencies.Count} agencies without brandColor");
        
        foreach (var agency in agencies)
        {
            var randomColor = GenerateRandomColor();
            var update = Builders<Agency>.Update.Set("brandColor", randomColor);
            
            await collection.UpdateOneAsync(
                Builders<Agency>.Filter.Eq("_id", agency.Id),
                update
            );
            
            _logger.LogInformation($"   ✅ Updated agency {agency.LegalName} with color {randomColor}");
        }
        
        _logger.LogInformation($"🎨 Migration completed: {agencies.Count} agencies updated");
    }
    
    private static string GenerateRandomColor()
    {
        var random = new Random();
        var r = random.Next(50, 230); // Éviter les couleurs trop sombres ou trop claires
        var g = random.Next(50, 230);
        var b = random.Next(50, 230);
        return $"#{r:X2}{g:X2}{b:X2}";
    }
}
