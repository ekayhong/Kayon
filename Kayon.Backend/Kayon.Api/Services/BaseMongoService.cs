// Service de base MongoDB générique
// Fournit les opérations CRUD de base pour toutes les collections MongoDB

using MongoDB.Driver;
using MongoDB.Bson;
using System.Linq.Expressions;

namespace Kayon.Api.Services;

/// <summary>
/// Service de base générique pour MongoDB
/// T = type du modèle (User, Property, Contact, etc.)
/// Implémente les opérations CRUD communes à toutes les collections
/// </summary>
/// <typeparam name="T">Type du modèle MongoDB</typeparam>
public class BaseMongoService<T> where T : class
{
    /// <summary>
    /// Collection MongoDB pour le type T
    /// IMongoCollection = interface MongoDB pour interagir avec une collection
    /// </summary>
    protected readonly IMongoCollection<T> _collection;

    /// <summary>
    /// Constructeur du service de base
    /// </summary>
    /// <param name="database">Base de données MongoDB</param>
    /// <param name="collectionName">Nom de la collection</param>
    public BaseMongoService(IMongoDatabase database, string collectionName)
    {
        // GetCollection<T> = récupère la collection typée
        // MongoDB crée automatiquement la collection si elle n'existe pas
        _collection = database.GetCollection<T>(collectionName);
    }

    #region Opérations de lecture (Read)

    /// <summary>
    /// Récupère tous les documents de la collection
    /// ATTENTION: À utiliser avec précaution sur de gros volumes
    /// </summary>
    /// <returns>Liste de tous les documents</returns>
    public virtual async Task<List<T>> GetAllAsync()
    {
        // Find({}) = équivalent de "SELECT * FROM table" en SQL
        // {} = filtre vide = tous les documents
        return await _collection.Find(_ => true).ToListAsync();
    }

    /// <summary>
    /// Récupère un document par son ID
    /// </summary>
    /// <param name="id">ID du document (ObjectId sous forme de string)</param>
    /// <returns>Document trouvé ou null</returns>
    public virtual async Task<T?> GetByIdAsync(string id)
    {
        // ObjectId.IsValid = vérifie si l'ID est un ObjectId MongoDB valide
        if (!ObjectId.TryParse(id, out var objectId))
            return null;

        // Eq = Equal, équivalent de "WHERE _id = @id" en SQL
        var filter = Builders<T>.Filter.Eq("_id", objectId);
        return await _collection.Find(filter).FirstOrDefaultAsync();
    }

    /// <summary>
    /// Recherche avec filtre personnalisé
    /// Expression&lt;Func&lt;T, bool&gt;&gt; = lambda expression pour le filtre
    /// Ex: x => x.Email == "test@test.com"
    /// </summary>
    /// <param name="filter">Expression lambda pour filtrer</param>
    /// <returns>Liste des documents correspondants</returns>
    public virtual async Task<List<T>> FindAsync(Expression<Func<T, bool>> filter)
    {
        return await _collection.Find(filter).ToListAsync();
    }

    /// <summary>
    /// Recherche avec filtre et pagination
    /// Essentiel pour les grandes collections
    /// </summary>
    /// <param name="filter">Filtre de recherche</param>
    /// <param name="skip">Nombre d'éléments à ignorer (pour pagination)</param>
    /// <param name="limit">Nombre maximum d'éléments à retourner</param>
    /// <returns>Liste paginée</returns>
    public virtual async Task<List<T>> FindWithPaginationAsync(
        Expression<Func<T, bool>> filter, 
        int skip = 0, 
        int limit = 10)
    {
        return await _collection
            .Find(filter)
            .Skip(skip)      // OFFSET en SQL
            .Limit(limit)    // LIMIT en SQL
            .ToListAsync();
    }

    /// <summary>
    /// Compte le nombre de documents correspondant au filtre
    /// Utile pour la pagination (calculer le nombre total de pages)
    /// </summary>
    /// <param name="filter">Filtre de recherche</param>
    /// <returns>Nombre de documents</returns>
    public virtual async Task<long> CountAsync(Expression<Func<T, bool>> filter)
    {
        return await _collection.CountDocumentsAsync(filter);
    }

    #endregion

    #region Opérations de création (Create)

    /// <summary>
    /// Insère un nouveau document
    /// MongoDB génère automatiquement un _id si non fourni
    /// </summary>
    /// <param name="entity">Document à insérer</param>
    /// <returns>Document inséré avec son ID généré</returns>
    public virtual async Task<T> CreateAsync(T entity)
    {
        // InsertOneAsync = INSERT en SQL
        await _collection.InsertOneAsync(entity);
        return entity;
    }

    /// <summary>
    /// Insère plusieurs documents en une seule opération
    /// Plus efficace que plusieurs CreateAsync
    /// </summary>
    /// <param name="entities">Liste des documents à insérer</param>
    /// <returns>Liste des documents insérés</returns>
    public virtual async Task<List<T>> CreateManyAsync(List<T> entities)
    {
        // InsertManyAsync = INSERT multiple en SQL
        await _collection.InsertManyAsync(entities);
        return entities;
    }

    #endregion

    #region Opérations de mise à jour (Update)

    /// <summary>
    /// Met à jour un document par son ID
    /// </summary>
    /// <param name="id">ID du document</param>
    /// <param name="entity">Nouvelles données</param>
    /// <returns>Document mis à jour ou null si non trouvé</returns>
    public virtual async Task<T?> UpdateAsync(string id, T entity)
    {
        if (!ObjectId.TryParse(id, out var objectId))
            return null;

        var filter = Builders<T>.Filter.Eq("_id", objectId);
        
        // ReplaceOneAsync = remplace complètement le document
        // Équivalent de "UPDATE table SET ... WHERE _id = @id"
        var result = await _collection.ReplaceOneAsync(filter, entity);
        
        return result.MatchedCount > 0 ? entity : null;
    }

    /// <summary>
    /// Met à jour partiellement un document
    /// Permet de modifier seulement certains champs
    /// </summary>
    /// <param name="id">ID du document</param>
    /// <param name="updateDefinition">Définition des champs à mettre à jour</param>
    /// <returns>True si mis à jour, False sinon</returns>
    public virtual async Task<bool> UpdatePartialAsync(string id, UpdateDefinition<T> updateDefinition)
    {
        if (!ObjectId.TryParse(id, out var objectId))
            return false;

        var filter = Builders<T>.Filter.Eq("_id", objectId);
        var result = await _collection.UpdateOneAsync(filter, updateDefinition);
        
        return result.MatchedCount > 0;
    }

    #endregion

    #region Opérations de suppression (Delete)

    /// <summary>
    /// Supprime un document par son ID
    /// </summary>
    /// <param name="id">ID du document à supprimer</param>
    /// <returns>True si supprimé, False si non trouvé</returns>
    public virtual async Task<bool> DeleteAsync(string id)
    {
        if (!ObjectId.TryParse(id, out var objectId))
            return false;

        var filter = Builders<T>.Filter.Eq("_id", objectId);
        
        // DeleteOneAsync = DELETE en SQL
        var result = await _collection.DeleteOneAsync(filter);
        
        return result.DeletedCount > 0;
    }

    /// <summary>
    /// Supprime plusieurs documents selon un filtre
    /// ATTENTION: Opération potentiellement dangereuse
    /// </summary>
    /// <param name="filter">Filtre pour sélectionner les documents à supprimer</param>
    /// <returns>Nombre de documents supprimés</returns>
    public virtual async Task<long> DeleteManyAsync(Expression<Func<T, bool>> filter)
    {
        var result = await _collection.DeleteManyAsync(filter);
        return result.DeletedCount;
    }

    #endregion

    #region Opérations avancées

    /// <summary>
    /// Vérifie si un document existe
    /// Plus efficace que GetByIdAsync si on veut juste vérifier l'existence
    /// </summary>
    /// <param name="filter">Filtre de recherche</param>
    /// <returns>True si existe, False sinon</returns>
    public virtual async Task<bool> ExistsAsync(Expression<Func<T, bool>> filter)
    {
        // Limit(1) = on s'arrête dès qu'on trouve un document
        var count = await _collection.Find(filter).Limit(1).CountDocumentsAsync();
        return count > 0;
    }

    /// <summary>
    /// Recherche textuelle (nécessite un index text sur MongoDB)
    /// Permet de faire des recherches dans le contenu des documents
    /// </summary>
    /// <param name="searchText">Texte à rechercher</param>
    /// <returns>Documents correspondants</returns>
    public virtual async Task<List<T>> TextSearchAsync(string searchText)
    {
        // $text = opérateur MongoDB pour la recherche textuelle
        // Nécessite un index text sur les champs concernés
        var filter = Builders<T>.Filter.Text(searchText);
        return await _collection.Find(filter).ToListAsync();
    }

    #endregion
}