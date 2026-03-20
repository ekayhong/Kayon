namespace Kayon.Documents.Api.DTOs;

/// <summary>
/// Réponse générique pour les appels API
/// </summary>
public class ApiResponse<T>
{
    /// <summary>
    /// Succès de la requête
    /// </summary>
    public bool Success { get; set; }

    /// <summary>
    /// Message utilisateur
    /// </summary>
    public string Message { get; set; } = string.Empty;

    /// <summary>
    /// Données retournées
    /// </summary>
    public T? Data { get; set; }

    /// <summary>
    /// Erreurs si applicable
    /// </summary>
    public List<string> Errors { get; set; } = new();
}
