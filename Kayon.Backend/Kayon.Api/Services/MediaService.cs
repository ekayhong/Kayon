using System;
using System.Collections.Generic;
using System.IO;
using System.Linq;
using System.Threading;
using System.Threading.Tasks;
using Kayon.Api.Configurations;
using Kayon.Api.Models;
using MongoDB.Bson;
using MongoDB.Driver;
using Microsoft.AspNetCore.Http;

namespace Kayon.Api.Services;

public class MediaService : IMediaService
{
    private readonly IMongoCollection<Property> _properties;
    private readonly IFileStorage _fileStorage;

    public MediaService(IMongoDatabase database, IFileStorage fileStorage)
    {
        _properties = database.GetCollection<Property>(MongoDbSettings.Collections.Properties);
        _fileStorage = fileStorage;
    }

    public async Task<IReadOnlyList<Media>> ListAsync(string propertyId, CancellationToken cancellationToken)
    {
        var property = await GetPropertyOrThrowAsync(propertyId, cancellationToken);
        return property.Medias ?? new List<Media>();
    }

    public async Task<Media> AddAsync(
        string propertyId,
        IFormFile file,
        MediaType type,
        string? description,
        CancellationToken cancellationToken)
    {
        var property = await GetPropertyOrThrowAsync(propertyId, cancellationToken);

        var mediaId = ObjectId.GenerateNewId().ToString();
        var extension = Path.GetExtension(file.FileName);
        if (string.IsNullOrWhiteSpace(extension))
        {
            extension = ".bin";
        }

        var relativePath = $"properties/{propertyId}/{mediaId}{extension}";
        var url = await _fileStorage.SaveAsync(relativePath, file.OpenReadStream(), file.ContentType, cancellationToken);

        var media = new Media
        {
            Id = mediaId,
            Url = url,
            Type = type,
            Description = description,
        };

        property.Medias ??= new List<Media>();
        property.Medias.Add(media);

        await _properties.ReplaceOneAsync(p => p.Id == propertyId, property, cancellationToken: cancellationToken);

        return media;
    }

    public async Task<bool> DeleteAsync(string propertyId, string mediaId, CancellationToken cancellationToken)
    {
        var property = await GetPropertyOrThrowAsync(propertyId, cancellationToken);
        var media = property.Medias?.FirstOrDefault(m => m.Id == mediaId);
        if (media == null)
        {
            return false;
        }

        property.Medias!.Remove(media);
        await _properties.ReplaceOneAsync(p => p.Id == propertyId, property, cancellationToken: cancellationToken);

        await _fileStorage.DeleteByUrlAsync(media.Url, cancellationToken);
        return true;
    }

    public async Task<bool> UpdateDescriptionAsync(
        string propertyId,
        string mediaId,
        string? description,
        CancellationToken cancellationToken)
    {
        var property = await GetPropertyOrThrowAsync(propertyId, cancellationToken);
        var media = property.Medias?.FirstOrDefault(m => m.Id == mediaId);
        if (media == null)
        {
            return false;
        }

        media.Description = description;
        await _properties.ReplaceOneAsync(p => p.Id == propertyId, property, cancellationToken: cancellationToken);

        return true;
    }

    public async Task<bool> ReorderAsync(
        string propertyId,
        List<string> orderedMediaIds,
        CancellationToken cancellationToken)
    {
        var property = await GetPropertyOrThrowAsync(propertyId, cancellationToken);
        if (property.Medias == null || property.Medias.Count == 0)
        {
            return false;
        }

        var mediaById = property.Medias
            .Where(m => !string.IsNullOrWhiteSpace(m.Id))
            .ToDictionary(m => m.Id, m => m);

        var reordered = new List<Media>();
        foreach (var id in orderedMediaIds)
        {
            if (mediaById.TryGetValue(id, out var media))
            {
                reordered.Add(media);
            }
        }

        var remaining = property.Medias
            .Where(m => string.IsNullOrWhiteSpace(m.Id) || !orderedMediaIds.Contains(m.Id))
            .ToList();
        reordered.AddRange(remaining);

        property.Medias = reordered;
        await _properties.ReplaceOneAsync(p => p.Id == propertyId, property, cancellationToken: cancellationToken);

        return true;
    }

    private async Task<Property> GetPropertyOrThrowAsync(string propertyId, CancellationToken cancellationToken)
    {
        if (!ObjectId.TryParse(propertyId, out _))
        {
            throw new ArgumentException("Invalid property id");
        }

        var property = await _properties.Find(p => p.Id == propertyId)
            .FirstOrDefaultAsync(cancellationToken);
        if (property == null)
        {
            throw new InvalidOperationException("Property not found");
        }

        if (property.Medias != null && property.Medias.Any(m => string.IsNullOrWhiteSpace(m.Id)))
        {
            foreach (var media in property.Medias.Where(m => string.IsNullOrWhiteSpace(m.Id)))
            {
                media.Id = ObjectId.GenerateNewId().ToString();
            }
            await _properties.ReplaceOneAsync(p => p.Id == propertyId, property, cancellationToken: cancellationToken);
        }

        return property;
    }
}
