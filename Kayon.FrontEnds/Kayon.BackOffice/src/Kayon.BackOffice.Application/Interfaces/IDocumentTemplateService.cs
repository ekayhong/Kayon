using Kayon.BackOffice.Application.DTOs;

namespace Kayon.BackOffice.Application.Interfaces;

public interface IDocumentTemplateService
{
    Task<IEnumerable<DocumentTemplateDto>> GetAllAsync(string? agencyId = null, bool? globalOnly = null, CancellationToken ct = default);
    Task<DocumentTemplateDto> UploadAsync(UploadDocumentTemplateDto dto, Stream fileStream, string fileName, CancellationToken ct = default);
    Task DeleteAsync(string id, CancellationToken ct = default);
}
