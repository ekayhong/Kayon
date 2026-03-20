using System.IO;
using System.Threading;
using System.Threading.Tasks;

namespace Kayon.Api.Services;

public interface IFileStorage
{
    Task<string> SaveAsync(
        string relativePath,
        Stream content,
        string contentType,
        CancellationToken cancellationToken);

    Task DeleteByUrlAsync(string url, CancellationToken cancellationToken);
}
