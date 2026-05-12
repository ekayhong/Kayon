using System.IO;
using System.Threading;
using System.Threading.Tasks;

namespace Kayon.Api.Services;

/// <summary>
/// Interface pour l'optimisation et le redimensionnement d'images
/// </summary>
public interface IImageOptimizationService
{
    /// <summary>
    /// Optimise une image en la compressant et la redimensionnant
    /// </summary>
    /// <param name="imageStream">Stream de l'image source</param>
    /// <param name="maxWidth">Largeur maximale en pixels</param>
    /// <param name="maxHeight">Hauteur maximale en pixels</param>
    /// <param name="quality">Qualité JPEG (1-100)</param>
    /// <param name="cancellationToken">Token d'annulation</param>
    /// <returns>Stream de l'image optimisée</returns>
    Task<Stream> OptimizeImageAsync(
        Stream imageStream,
        int maxWidth,
        int maxHeight,
        int quality,
        CancellationToken cancellationToken);

    /// <summary>
    /// Crée une miniature à partir d'une image
    /// </summary>
    /// <param name="imageStream">Stream de l'image source</param>
    /// <param name="width">Largeur de la miniature</param>
    /// <param name="height">Hauteur de la miniature</param>
    /// <param name="cancellationToken">Token d'annulation</param>
    /// <returns>Stream de la miniature</returns>
    Task<Stream> CreateThumbnailAsync(
        Stream imageStream,
        int width,
        int height,
        CancellationToken cancellationToken);

    /// <summary>
    /// Valide si un fichier est une image supportée
    /// </summary>
    /// <param name="contentType">Type MIME du fichier</param>
    /// <param name="fileName">Nom du fichier</param>
    /// <returns>True si le fichier est une image valide</returns>
    bool IsValidImageFile(string contentType, string fileName);
}
