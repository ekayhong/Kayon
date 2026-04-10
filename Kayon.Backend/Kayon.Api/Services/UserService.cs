// Service UserService pour la gestion des utilisateurs
// Hérite de BaseMongoService et ajoute des méthodes spécifiques aux utilisateurs

using MongoDB.Driver;
using MongoDB.Bson;
using Kayon.Api.Models;
using Kayon.Api.Configurations;
using BCrypt.Net;

namespace Kayon.Api.Services;

/// <summary>
/// Service pour la gestion des utilisateurs
/// Hérite des opérations CRUD de base et ajoute des fonctionnalités spécifiques
/// </summary>
public class UserService : BaseMongoService<User>, IUserService
{
    private readonly IMongoDatabase _database;
    private readonly IMongoCollection<UserAgency> _userAgencies;
    private readonly IMongoCollection<PendingUser> _pendingUsers;
    private readonly IMongoCollection<EmailConfirmationRecord> _emailConfirmationRecords;

    /// <summary>
    /// Constructeur du service utilisateur
    /// </summary>
    /// <param name="database">Base de données MongoDB</param>
    public UserService(IMongoDatabase database) 
        : base(database, MongoDbSettings.Collections.Users)
    {
        _database = database;
        _userAgencies = database.GetCollection<UserAgency>(MongoDbSettings.Collections.UserAgencies);
        _pendingUsers = database.GetCollection<PendingUser>(MongoDbSettings.Collections.PendingUsers);
        _emailConfirmationRecords = database.GetCollection<EmailConfirmationRecord>(MongoDbSettings.Collections.EmailConfirmationRecords);
    }

    // Implémentations explicites pour matcher IUserService
    public new async Task<IEnumerable<User>> GetAllAsync()
    {
        // Appelle la méthode de base et retourne sous forme d'IEnumerable
        return await base.GetAllAsync();
    }

    public new async Task<User> GetByIdAsync(string id)
    {
        var user = await base.GetByIdAsync(id);
        if (user == null)
            throw new KeyNotFoundException($"User with id {id} not found.");
        return user;
    }

    public new async Task<User> CreateAsync(User user)
    {
        return await base.CreateAsync(user);
    }

    public new async Task<bool> UpdateAsync(string id, User user)
    {
        // Appelle la méthode de base, retourne true si l'utilisateur existe et a été mis à jour
        var updated = await base.UpdateAsync(id, user);
        return updated != null;
    }

    public new async Task<bool> DeleteAsync(string id)
    {
        return await base.DeleteAsync(id);
    }

    /// <summary>
    /// Récupère les utilisateurs d'une agence avec pagination et recherche
    /// </summary>
    /// <param name="agencyId">ID de l'agence</param>
    /// <param name="page">Numéro de page</param>
    /// <param name="pageSize">Taille de la page</param>
    /// <param name="search">Terme de recherche optionnel</param>
    /// <returns>Résultat paginé des utilisateurs</returns>
    public async Task<PagedResult<User>> GetByAgencyIdPagedAsync(string agencyId, int page, int pageSize, string? search)
    {
        // Récupérer tous les userAgencies pour cette agence (actifs)
        var userAgencyFilter = Builders<UserAgency>.Filter.And(
            Builders<UserAgency>.Filter.Eq(ua => ua.AgencyId, agencyId),
            Builders<UserAgency>.Filter.Eq(ua => ua.IsActive, true)
        );

        var userAgencies = await _userAgencies
            .Find(userAgencyFilter)
            .ToListAsync();

        // Extraire les IDs d'utilisateurs
        var userIds = userAgencies.Select(ua => ua.UserId).ToList();

        // Filtre de base pour les utilisateurs
        var filterBuilder = Builders<User>.Filter;
        var filter = filterBuilder.In(u => u.Id, userIds);

        // Ajouter le filtre de recherche si présent
        if (!string.IsNullOrWhiteSpace(search))
        {
            var searchFilter = filterBuilder.Or(
                filterBuilder.Regex(u => u.FirstName, new MongoDB.Bson.BsonRegularExpression(search, "i")),
                filterBuilder.Regex(u => u.LastName, new MongoDB.Bson.BsonRegularExpression(search, "i")),
                filterBuilder.Regex(u => u.Email, new MongoDB.Bson.BsonRegularExpression(search, "i"))
            );
            filter = filterBuilder.And(filter, searchFilter);
        }

        // Compter le total
        var totalCount = await _collection.CountDocumentsAsync(filter);

        // Récupérer les items paginés
        var users = await _collection
            .Find(filter)
            .Sort(Builders<User>.Sort.Ascending(u => u.LastName).Ascending(u => u.FirstName))
            .Skip((page - 1) * pageSize)
            .Limit(pageSize)
            .ToListAsync();

        return new PagedResult<User>
        {
            Items = users,
            TotalCount = (int)totalCount,
            Page = page,
            PageSize = pageSize
        };
    }

    #region Authentification

    /// <summary>
    /// Trouve un utilisateur par son email
    /// Utilisé pour la connexion
    /// </summary>
    /// <param name="email">Email de l'utilisateur</param>
    /// <returns>Utilisateur trouvé ou null</returns>
    public async Task<User?> GetByEmailAsync(string email)
    {
        // Validation et nettoyage de l'input
        if (string.IsNullOrWhiteSpace(email))
            return null;
            
        // Normaliser l'email en minuscules pour comparaison exacte
        var normalizedEmail = email.Trim().ToLowerInvariant();
        
        // Recherche exacte sur le champ "email" (en minuscule côté C#)
        var filter = Builders<User>.Filter.Eq("email", normalizedEmail);
        return await _collection.Find(filter).FirstOrDefaultAsync();
    }

    /// <summary>
    /// Met à jour l'URL de la photo de profil d'un utilisateur
    /// </summary>
    /// <param name="id">ID de l'utilisateur</param>
    /// <param name="profileImageUrl">Nouvelle URL de la photo de profil (null pour supprimer)</param>
    /// <returns>True si la mise à jour a réussi</returns>
    public async Task<bool> UpdateProfileImageUrlAsync(string id, string? profileImageUrl)
    {
        var update = Builders<User>.Update.Set(u => u.ProfileImageUrl, profileImageUrl);
        var result = await _collection.UpdateOneAsync(u => u.Id == id, update);
        return result.MatchedCount > 0;
    }

    /// <summary>
    /// Vérifie les identifiants de connexion
    /// </summary>
    /// <param name="email">Email</param>
    /// <param name="password">Mot de passe en clair</param>
    /// <returns>Utilisateur si identifiants corrects, null sinon</returns>
    public async Task<User?> ValidateCredentialsAsync(string email, string password)
    {
        var user = await GetByEmailAsync(email);
        
        // Vérifier si l'utilisateur existe et est actif
        if (user == null || !user.IsActive)
            return null;

        // Vérifier le mot de passe avec BCrypt
        // BCrypt.Verify compare le mot de passe en clair avec le hash stocké
        if (!BCrypt.Net.BCrypt.Verify(password, user.PasswordHash))
            return null;

        // Mettre à jour la date de dernière connexion
        await UpdateLastLoginAsync(user.Id);

        return user;
    }

    /// <summary>
    /// Crée un nouvel utilisateur avec mot de passe hashé
    /// </summary>
    /// <param name="user">Données utilisateur</param>
    /// <param name="password">Mot de passe en clair</param>
    /// <returns>Utilisateur créé</returns>
    public async Task<User> CreateUserAsync(User user, string password)
    {
        // Vérifier que l'email n'existe pas déjà
        var existingUser = await GetByEmailAsync(user.Email);
        if (existingUser != null)
            throw new InvalidOperationException("Un utilisateur avec cet email existe déjà");

        // Hasher le mot de passe avec BCrypt
        // WorkFactor 12 = bon compromis sécurité/performance
        user.PasswordHash = BCrypt.Net.BCrypt.HashPassword(password, workFactor: 12);
        
        // Définir les dates
        user.CreatedAt = DateTime.UtcNow;
        
        return await CreateAsync(user);
    }

    /// <summary>
    /// Change le mot de passe d'un utilisateur
    /// </summary>
    /// <param name="userId">ID de l'utilisateur</param>
    /// <param name="currentPassword">Mot de passe actuel</param>
    /// <param name="newPassword">Nouveau mot de passe</param>
    /// <returns>True si changé avec succès</returns>
    public async Task<bool> ChangePasswordAsync(string userId, string currentPassword, string newPassword)
    {
        var user = await GetByIdAsync(userId);
        if (user == null)
            return false;

        // Vérifier le mot de passe actuel
        if (!BCrypt.Net.BCrypt.Verify(currentPassword, user.PasswordHash))
            return false;

        // Hasher le nouveau mot de passe
        var newPasswordHash = BCrypt.Net.BCrypt.HashPassword(newPassword, workFactor: 12);

        // Mettre à jour en base
        var update = Builders<User>.Update.Set(u => u.PasswordHash, newPasswordHash);
        return await UpdatePartialAsync(userId, update);
    }

    /// <summary>
    /// Configure la récupération sans email (TOTP + recovery codes)
    /// </summary>
    public async Task<bool> ConfigureRecoveryAsync(string userId, string totpSecret, List<string> recoveryCodeHashes)
    {
        var update = Builders<User>.Update
            .Set(u => u.TotpRecoverySecret, totpSecret)
            .Set(u => u.RecoveryCodeHashes, recoveryCodeHashes)
            .Set(u => u.IsRecoveryEnabled, true)
            .Set(u => u.RecoveryConfiguredAt, DateTime.UtcNow);

        return await UpdatePartialAsync(userId, update);
    }

    /// <summary>
    /// Consomme un recovery code à usage unique
    /// </summary>
    public async Task<bool> TryConsumeRecoveryCodeAsync(string userId, string providedCode)
    {
        var user = await GetByIdAsync(userId);
        if (user == null || !user.IsRecoveryEnabled || user.RecoveryCodeHashes.Count == 0)
            return false;

        var matchedHash = user.RecoveryCodeHashes
            .FirstOrDefault(hash => BCrypt.Net.BCrypt.Verify(providedCode, hash));

        if (string.IsNullOrWhiteSpace(matchedHash))
            return false;

        var updatedHashes = user.RecoveryCodeHashes.Where(h => h != matchedHash).ToList();

        var update = Builders<User>.Update.Set(u => u.RecoveryCodeHashes, updatedHashes);
        return await UpdatePartialAsync(userId, update);
    }

    /// <summary>
    /// Réinitialise le mot de passe sans mot de passe courant (flow forgot password)
    /// </summary>
    public async Task<bool> ResetPasswordAsync(string userId, string newPassword)
    {
        var newPasswordHash = BCrypt.Net.BCrypt.HashPassword(newPassword, workFactor: 12);

        var update = Builders<User>.Update
            .Set(u => u.PasswordHash, newPasswordHash)
            .Unset(u => u.RefreshToken)
            .Unset(u => u.RefreshTokenExpiresAt);

        return await UpdatePartialAsync(userId, update);
    }

    #endregion

    #region Gestion des tokens de rafraîchissement

    /// <summary>
    /// Stocke un refresh token pour un utilisateur
    /// </summary>
    /// <param name="userId">ID de l'utilisateur</param>
    /// <param name="refreshToken">Token de rafraîchissement</param>
    /// <param name="expiresAt">Date d'expiration</param>
    /// <returns>True si mis à jour</returns>
    public async Task<bool> SetRefreshTokenAsync(string userId, string refreshToken, DateTime expiresAt)
    {
        var update = Builders<User>.Update
            .Set(u => u.RefreshToken, refreshToken)
            .Set(u => u.RefreshTokenExpiresAt, expiresAt);

        return await UpdatePartialAsync(userId, update);
    }

    /// <summary>
    /// Trouve un utilisateur par son refresh token
    /// </summary>
    /// <param name="refreshToken">Token de rafraîchissement</param>
    /// <returns>Utilisateur si token valide</returns>
    public async Task<User?> GetByRefreshTokenAsync(string refreshToken)
    {
        var filter = Builders<User>.Filter.And(
            Builders<User>.Filter.Eq(u => u.RefreshToken, refreshToken),
            Builders<User>.Filter.Gt(u => u.RefreshTokenExpiresAt, DateTime.UtcNow), // Token non expiré
            Builders<User>.Filter.Eq(u => u.IsActive, true) // Utilisateur actif
        );

        return await _collection.Find(filter).FirstOrDefaultAsync();
    }

    /// <summary>
    /// Révoque un refresh token (déconnexion)
    /// </summary>
    /// <param name="userId">ID de l'utilisateur</param>
    /// <returns>True si révoqué</returns>
    public async Task<bool> RevokeRefreshTokenAsync(string userId)
    {
        var update = Builders<User>.Update
            .Unset(u => u.RefreshToken)
            .Unset(u => u.RefreshTokenExpiresAt);

        return await UpdatePartialAsync(userId, update);
    }

    #endregion

    #region Gestion des utilisateurs

    /// <summary>
    /// Met à jour la date de dernière connexion
    /// </summary>
    /// <param name="userId">ID de l'utilisateur</param>
    /// <returns>True si mis à jour</returns>
    public async Task<bool> UpdateLastLoginAsync(string userId)
    {
        var update = Builders<User>.Update.Set(u => u.LastLoginAt, DateTime.UtcNow);
        return await UpdatePartialAsync(userId, update);
    }

    /// <summary>
    /// Active ou désactive un utilisateur
    /// </summary>
    /// <param name="userId">ID de l'utilisateur</param>
    /// <param name="isActive">Nouvel état</param>
    /// <returns>True si mis à jour</returns>
    public async Task<bool> SetActiveStatusAsync(string userId, bool isActive)
    {
        var update = Builders<User>.Update.Set(u => u.IsActive, isActive);
        return await UpdatePartialAsync(userId, update);
    }

    /// <summary>
    /// Récupère l'agencyId principal de l'utilisateur
    /// </summary>
    public async Task<string?> GetUserPrimaryAgencyIdAsync(string userId)
    {
        // 1) Preferred path: active user-agency association.
        var activeFilter = Builders<UserAgency>.Filter.And(
            Builders<UserAgency>.Filter.Eq(ua => ua.UserId, userId),
            Builders<UserAgency>.Filter.Eq(ua => ua.IsActive, true)
        );

        var userAgency = await _userAgencies
            .Find(activeFilter)
            .Sort(Builders<UserAgency>.Sort.Descending(ua => ua.JoinedAt))
            .FirstOrDefaultAsync();

        if (!string.IsNullOrWhiteSpace(userAgency?.AgencyId))
            return userAgency.AgencyId;

        // 2) Legacy/inconsistent data fallback: any user-agency association.
        var anyLinkFilter = Builders<UserAgency>.Filter.Eq(ua => ua.UserId, userId);
        var anyUserAgency = await _userAgencies
            .Find(anyLinkFilter)
            .Sort(
                Builders<UserAgency>.Sort
                    .Descending(ua => ua.IsActive)
                    .Descending(ua => ua.JoinedAt)
            )
            .FirstOrDefaultAsync();

        if (!string.IsNullOrWhiteSpace(anyUserAgency?.AgencyId))
            return anyUserAgency.AgencyId;

        // 3) Legacy users documents may still carry an agency field directly.
        if (!ObjectId.TryParse(userId, out var userObjectId))
            return null;

        var usersCollection = _database.GetCollection<BsonDocument>(MongoDbSettings.Collections.Users);
        var userDoc = await usersCollection
            .Find(new BsonDocument("_id", userObjectId))
            .FirstOrDefaultAsync();

        if (userDoc is null)
            return null;

        static string? ReadAgencyId(BsonDocument doc, string fieldName)
        {
            if (!doc.TryGetValue(fieldName, out var value) || value.IsBsonNull)
                return null;

            return value.BsonType switch
            {
                BsonType.ObjectId => value.AsObjectId.ToString(),
                BsonType.String => value.AsString,
                _ => null
            };
        }

        return ReadAgencyId(userDoc, "agencyId")
            ?? ReadAgencyId(userDoc, "AgencyId")
            ?? ReadAgencyId(userDoc, "agenceId");
    }

    #endregion

    public async Task<PendingUser> CreatePendingUserAsync(PendingUser pendingUser)
    {
        // Vérifier qu'il n'y a pas déjà une demande en attente pour cet email
        var filter = Builders<PendingUser>.Filter.Eq(u => u.Email, pendingUser.Email.ToLowerInvariant());
        var existing = await _pendingUsers.Find(filter).FirstOrDefaultAsync();
        if (existing != null)
            throw new InvalidOperationException("Une inscription en attente existe déjà pour cet email");

        pendingUser.Email = pendingUser.Email.ToLowerInvariant();
        pendingUser.CreatedAt = DateTime.UtcNow;
        await _pendingUsers.InsertOneAsync(pendingUser);
        return pendingUser;
    }

    public async Task<PendingUser?> GetPendingUserByIdAsync(string id)
    {
        return await _pendingUsers.Find(u => u.Id == id).FirstOrDefaultAsync();
    }

    public async Task<PendingUser?> GetPendingUserByEmailAsync(string email)
    {
        return await _pendingUsers.Find(u => u.Email == email.ToLowerInvariant()).FirstOrDefaultAsync();
    }

    public async Task<PendingUser?> GetPendingUserByConfirmationTokenAsync(string token)
    {
        return await _pendingUsers.Find(u => u.EmailConfirmationToken == token).FirstOrDefaultAsync();
    }

    public async Task<bool> DeletePendingUserAsync(string id)
    {
        var result = await _pendingUsers.DeleteOneAsync(u => u.Id == id);
        return result.DeletedCount > 0;
    }

    public async Task<EmailConfirmationRecord?> GetConsumedConfirmationTokenAsync(string token)
    {
        return await _emailConfirmationRecords.Find(r => r.Token == token).FirstOrDefaultAsync();
    }

    public async Task<bool> MarkConfirmationTokenAsConsumedAsync(string token, string email)
    {
        var filter = Builders<EmailConfirmationRecord>.Filter.Eq(r => r.Token, token);
        var update = Builders<EmailConfirmationRecord>.Update
            .SetOnInsert(r => r.Id, Guid.NewGuid().ToString("N"))
            .SetOnInsert(r => r.Token, token)
            .SetOnInsert(r => r.Email, email.ToLowerInvariant())
            .SetOnInsert(r => r.ConfirmedAt, DateTime.UtcNow);

        var result = await _emailConfirmationRecords.UpdateOneAsync(
            filter,
            update,
            new UpdateOptions { IsUpsert = true });

        return result.IsAcknowledged;
    }

    public async Task<bool> ReactivateUserFromPendingAsync(string userId, PendingUser pendingUser)
    {
        var civility = Civility.Mr;
        if (!string.IsNullOrWhiteSpace(pendingUser.Civility) &&
            Enum.TryParse<Civility>(pendingUser.Civility, true, out var parsedCivility))
        {
            civility = parsedCivility;
        }

        var update = Builders<User>.Update
            .Set(u => u.Civility, civility)
            .Set(u => u.FirstName, pendingUser.FirstName)
            .Set(u => u.LastName, pendingUser.LastName)
            .Set(u => u.PhoneNumber, pendingUser.Phone)
            .Set(u => u.PasswordHash, pendingUser.PasswordHash)
            .Set(u => u.IsActive, true)
            .Set(u => u.IsDeleted, false)
            .Unset(u => u.DeletionRequestedAt)
            .Unset(u => u.DeletionScheduledFor)
            .Unset(u => u.DeletionReason);

        return await UpdatePartialAsync(userId, update);
    }
}
