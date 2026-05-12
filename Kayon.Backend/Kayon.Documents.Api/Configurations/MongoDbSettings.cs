namespace Kayon.Documents.Api.Configurations;

/// <summary>
/// Configuration MongoDB
/// Mappage: MongoDbSettings section in appsettings.json
/// </summary>
public class MongoDbSettings
{
    /// <summary>
    /// Chaîne de connexion MongoDB
    /// Format: mongodb://[username:password@]host:port[/database]
    /// </summary>
    public string ConnectionString { get; set; } = string.Empty;

    /// <summary>
    /// Nom de la base de données
    /// Exemple: kayon_documents_db
    /// </summary>
    public string DatabaseName { get; set; } = string.Empty;
}
