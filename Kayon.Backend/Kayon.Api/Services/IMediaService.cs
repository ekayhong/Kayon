using System.Collections.Generic;
using System.Threading;
using System.Threading.Tasks;
using Kayon.Api.Models;
using Microsoft.AspNetCore.Http;

namespace Kayon.Api.Services;

public interface IMediaService
{
    Task<IReadOnlyList<Media>> ListAsync(string propertyId, CancellationToken cancellationToken);

    Task<Media> AddAsync(
        string propertyId,
        IFormFile file,
        MediaType type,
        string? description,
        CancellationToken cancellationToken);

    Task<bool> DeleteAsync(string propertyId, string mediaId, CancellationToken cancellationToken);

    Task<bool> UpdateDescriptionAsync(
        string propertyId,
        string mediaId,
        string? description,
        CancellationToken cancellationToken);

    Task<bool> ReorderAsync(
        string propertyId,
        List<string> orderedMediaIds,
        CancellationToken cancellationToken);
}
