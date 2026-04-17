// Configuration MongoDB
// Classe pour configurer la connexion à MongoDB avec toutes les bonnes pratiques

namespace Kayon.Api.Configurations;

/// <summary>
/// Configuration MongoDB - Contient les paramètres de connexion à la base de données
/// MongoDB est une base NoSQL qui stocke les données sous forme de documents JSON (BSON)
/// </summary>
public class MongoDbSettings
{
    /// <summary>
    /// Chaîne de connexion MongoDB
    /// Format local: "mongodb://localhost:27017"
    /// Format Atlas (cloud): "mongodb+srv://username:password@cluster.mongodb.net"
    /// </summary>
    public string ConnectionString { get; set; } = string.Empty;

    /// <summary>
    /// Nom de la base de données
    /// MongoDB peut contenir plusieurs bases de données
    /// Chaque base contient des collections (équivalent des tables SQL)
    /// </summary>
    public string DatabaseName { get; set; } = string.Empty;

    /// <summary>
    /// Noms des collections MongoDB
    /// Une collection = un ensemble de documents du même type
    /// Équivalent d'une table en SQL mais plus flexible
    /// </summary>
    public class Collections
    {
        /// <summary>
        /// Collection temporaire des inscriptions en attente de confirmation email
        /// </summary>
        public const string PendingUsers = "pendingUsers";

        /// <summary>
        /// Collection des tokens de confirmation email consommes
        /// Permet une confirmation idempotente (rejouer le meme lien sans erreur)
        /// </summary>
        public const string EmailConfirmationRecords = "emailConfirmationRecords";

        /// <summary>
        /// Collection des utilisateurs (Users)
        /// Stocke : administrateurs, commerciaux, secrétaires
        /// </summary>
        public const string Users = "users";

        /// <summary>
        /// Collection des propriétés immobilières (Properties)
        /// Stocke : appartements, maisons, commerces, terrains
        /// </summary>
        public const string Properties = "properties";

        /// <summary>
        /// Collection des contacts clients (Contacts)
        /// Stocke : acheteurs, vendeurs, locataires, propriétaires, prospects
        /// </summary>
        public const string Contacts = "contacts";

        /// <summary>
        /// Collection des agences immobilières (Agencies)
        /// Stocke : informations des agences
        /// </summary>
        public const string Agencies = "agencies";

        /// <summary>
        /// Collection des associations utilisateur-agence (UserAgencies)
        /// Relation many-to-many : un utilisateur peut appartenir à plusieurs agences
        /// Chaque document représente l'association entre un user et une agence
        /// </summary>
        public const string UserAgencies = "userAgencies";

        /// <summary>
        /// Collection de l'historique des migrations (MigrationHistories)
        /// Enregistre les migrations MongoDB exécutées (similaire à EF __EFMigrationsHistory)
        /// </summary>
        public const string MigrationHistories = "migrationHistories";

        /// <summary>
        /// Collection des notifications (Notifications)
        /// Stocke : notifications utilisateurs avec statut lu/non lu
        /// </summary>
        public const string Notifications = "notifications";

        /// <summary>
        /// Collection des tokens d'appareils (DeviceTokens)
        /// Stocke : tokens FCM par utilisateur et plateforme
        /// </summary>
        public const string DeviceTokens = "deviceTokens";

        /// <summary>
        /// Collection des documents d'agence (Documents)
        /// Stocke : contrats, modèles, documents légaux
        /// </summary>
        public const string Documents = "documents";

        /// <summary>
        /// Collection des préférences de table par utilisateur
        /// Stocke : visibilité, largeur, tri et ordre des colonnes
        /// </summary>
        public const string UserTablePreferences = "userTablePreferences";

        /// <summary>
        /// Collection de projection des compteurs prospects par bien
        /// Stocke : compteur matérialisé pour les listes de biens
        /// </summary>
        public const string PropertyProspectReadModels = "propertyProspectReadModels";
    }
}