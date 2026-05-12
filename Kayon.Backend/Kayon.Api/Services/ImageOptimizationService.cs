using System;
using System.IO;
using System.Linq;
using System.Threading;
using System.Threading.Tasks;
using Microsoft.Extensions.Logging;
using SixLabors.ImageSharp;
using SixLabors.ImageSharp.Processing;
using SixLabors.ImageSharp.Formats.Jpeg;
using SixLabors.ImageSharp.Formats.Png;
using SixLabors.ImageSharp.Formats.Webp;

namespace Kayon.Api.Services;

/// <summary>
/// Service d'optimisation d'images avec ImageSharp
/// Compresse et redimensionne les images pour améliorer les performances
/// </summary>
public class ImageOptimizationService : IImageOptimizationService
{
    private readonly ILogger<ImageOptimizationService> _logger;
    private static readonly string[] AllowedExtensions = { ".jpg", ".jpeg", ".png", ".webp", ".gif" };
    private static readonly string[] AllowedContentTypes = 
    { 
        "image/jpeg", 
        "image/jpg", 
        "image/png", 
        "image/webp", 
        "image/gif" 
    };

    public ImageOptimizationService(ILogger<ImageOptimizationService> logger)
    {
        _logger = logger;
    }

    public async Task<Stream> OptimizeImageAsync(
        Stream imageStream,
        int maxWidth,
        int maxHeight,
        int quality,
        CancellationToken cancellationToken)
    {
        try
        {
            _logger.LogInformation($"🖼️ Optimizing image - MaxWidth: {maxWidth}, MaxHeight: {maxHeight}, Quality: {quality}");

            // Charger l'image
            using var image = await Image.LoadAsync(imageStream, cancellationToken);
            
            var originalSize = new { Width = image.Width, Height = image.Height };
            _logger.LogInformation($"📐 Original image size: {originalSize.Width}x{originalSize.Height}");

            // Redimensionner si nécessaire
            if (image.Width > maxWidth || image.Height > maxHeight)
            {
                image.Mutate(x => x.Resize(new ResizeOptions
                {
                    Size = new Size(maxWidth, maxHeight),
                    Mode = ResizeMode.Max, // Conserve les proportions
                    Sampler = KnownResamplers.Lanczos3 // Meilleure qualité de redimensionnement
                }));

                _logger.LogInformation($"✂️ Image resized to: {image.Width}x{image.Height}");
            }

            // Encoder en JPEG avec compression
            var outputStream = new MemoryStream();
            var encoder = new JpegEncoder
            {
                Quality = quality // 1-100, 85 est un bon compromis qualité/taille
            };

            await image.SaveAsync(outputStream, encoder, cancellationToken);
            outputStream.Position = 0;

            _logger.LogInformation($"✅ Image optimized - Final size: {outputStream.Length / 1024}KB");

            return outputStream;
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "❌ Error optimizing image");
            throw;
        }
    }

    public async Task<Stream> CreateThumbnailAsync(
        Stream imageStream,
        int width,
        int height,
        CancellationToken cancellationToken)
    {
        try
        {
            _logger.LogInformation($"🖼️ Creating thumbnail - Size: {width}x{height}");

            using var image = await Image.LoadAsync(imageStream, cancellationToken);

            // Redimensionner en recadrant au centre (mode Crop)
            image.Mutate(x => x.Resize(new ResizeOptions
            {
                Size = new Size(width, height),
                Mode = ResizeMode.Crop,
                Position = AnchorPositionMode.Center,
                Sampler = KnownResamplers.Lanczos3
            }));

            // Compression maximale pour les miniatures
            var outputStream = new MemoryStream();
            var encoder = new JpegEncoder { Quality = 75 };

            await image.SaveAsync(outputStream, encoder, cancellationToken);
            outputStream.Position = 0;

            _logger.LogInformation($"✅ Thumbnail created - Size: {outputStream.Length / 1024}KB");

            return outputStream;
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "❌ Error creating thumbnail");
            throw;
        }
    }

    public bool IsValidImageFile(string contentType, string fileName)
    {
        if (string.IsNullOrWhiteSpace(contentType) || string.IsNullOrWhiteSpace(fileName))
        {
            return false;
        }

        var extension = Path.GetExtension(fileName).ToLowerInvariant();
        var isValidExtension = AllowedExtensions.Contains(extension);
        var isValidContentType = AllowedContentTypes.Contains(contentType.ToLowerInvariant());

        _logger.LogInformation($"🔍 Validating image - Extension: {extension}, ContentType: {contentType}, Valid: {isValidExtension && isValidContentType}");

        return isValidExtension && isValidContentType;
    }
}
