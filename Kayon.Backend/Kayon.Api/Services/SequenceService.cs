using MongoDB.Bson;
using MongoDB.Driver;

namespace Kayon.Api.Services;

/// <summary>
/// Service pour générer des séquences atomiques dans MongoDB
/// Utilise le pattern "counters collection" pour éviter les race conditions
/// </summary>
public interface ISequenceService
{
    /// <summary>
    /// Génère le prochain numéro de séquence de manière atomique
    /// </summary>
    /// <param name="sequenceName">Nom de la séquence (ex: agency_code_2026)</param>
    /// <returns>Numéro de séquence suivant</returns>
    Task<int> GetNextSequenceAsync(string sequenceName);

    /// <summary>
    /// Réinitialise une séquence (utile pour reset annuel)
    /// </summary>
    /// <param name="sequenceName">Nom de la séquence</param>
    /// <returns>true si la séquence a été réinitialisée</returns>
    Task<bool> ResetSequenceAsync(string sequenceName);
}

/// <summary>
/// Implémentation du service de séquence
/// Classe de document interne pour stocker les compteurs
/// </summary>
internal class CounterDocument
{
    [MongoDB.Bson.Serialization.Attributes.BsonId]
    public string Id { get; set; } = string.Empty; // Nom de la séquence

    [MongoDB.Bson.Serialization.Attributes.BsonElement("sequence")]
    public int Sequence { get; set; } = 0;

    [MongoDB.Bson.Serialization.Attributes.BsonElement("createdAt")]
    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;

    [MongoDB.Bson.Serialization.Attributes.BsonElement("updatedAt")]
    public DateTime UpdatedAt { get; set; } = DateTime.UtcNow;
}

public class SequenceService : ISequenceService
{
    private readonly IMongoCollection<CounterDocument> _counters;
    private readonly ILogger<SequenceService> _logger;

    public SequenceService(IMongoDatabase database, ILogger<SequenceService> logger)
    {
        _counters = database.GetCollection<CounterDocument>("sequences");
        _logger = logger;
    }

    public async Task<int> GetNextSequenceAsync(string sequenceName)
    {
        try
        {
            // Utiliser FindOneAndUpdate pour incrémenter atomiquement
            // Cela garantit qu'une seule opération peut modifier le compteur à la fois
            var update = Builders<CounterDocument>.Update
                .Inc(c => c.Sequence, 1)
                .Set(c => c.UpdatedAt, DateTime.UtcNow);

            var options = new FindOneAndUpdateOptions<CounterDocument, CounterDocument>
            {
                IsUpsert = true, // Créer le document s'il n'existe pas
                ReturnDocument = ReturnDocument.After // Retourner le document APRÈS la mise à jour
            };

            var counter = await _counters.FindOneAndUpdateAsync(
                Builders<CounterDocument>.Filter.Eq(c => c.Id, sequenceName),
                update,
                options);

            _logger.LogInformation($"🔢 Sequence '{sequenceName}': next value = {counter.Sequence}");

            return counter.Sequence;
        }
        catch (Exception ex)
        {
            _logger.LogError($"❌ Error generating sequence '{sequenceName}': {ex.Message}");
            throw;
        }
    }

    public async Task<bool> ResetSequenceAsync(string sequenceName)
    {
        try
        {
            var result = await _counters.UpdateOneAsync(
                Builders<CounterDocument>.Filter.Eq(c => c.Id, sequenceName),
                Builders<CounterDocument>.Update
                    .Set(c => c.Sequence, 0)
                    .Set(c => c.UpdatedAt, DateTime.UtcNow));

            var success = result.ModifiedCount > 0 || result.UpsertedId != null;
            _logger.LogInformation($"🔄 Sequence '{sequenceName}' reset: {(success ? "✅" : "❌")}");

            return success;
        }
        catch (Exception ex)
        {
            _logger.LogError($"❌ Error resetting sequence '{sequenceName}': {ex.Message}");
            throw;
        }
    }
}
