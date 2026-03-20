using Kayon.BackOffice.Application.DTOs;
using Kayon.BackOffice.Application.Interfaces;
using System.Net.Http.Json;
using System.Text.Json;
using System.Text.Json.Serialization;

namespace Kayon.BackOffice.Infrastructure.Http;

file record ApiResponse<T>(
    [property: JsonPropertyName("success")] bool Success,
    [property: JsonPropertyName("data")] T? Data
);

public class DocumentTemplateHttpService(IHttpClientFactory httpClientFactory)
    : BaseHttpService(httpClientFactory), IDocumentTemplateService
{
    protected override string ClientName => "KayonDocumentsApi";

    private static readonly JsonSerializerOptions _jsonOptions = new()
    {
        PropertyNameCaseInsensitive = true,
        Converters = { new JsonStringEnumConverter() }
    };

    public async Task<IEnumerable<DocumentTemplateDto>> GetAllAsync(
        string? agencyId = null,
        bool? globalOnly = null,
        CancellationToken ct = default)
    {
        var query = new List<string>();
        if (!string.IsNullOrEmpty(agencyId)) query.Add($"agencyId={Uri.EscapeDataString(agencyId)}");
        if (globalOnly.HasValue) query.Add($"globalOnly={globalOnly.Value.ToString().ToLower()}");
        var url = query.Count > 0 ? $"api/documents/templates?{string.Join("&", query)}" : "api/documents/templates";

        var response = await Client.GetAsync(url, ct);
        var json = await response.Content.ReadAsStringAsync(ct);
        response.EnsureSuccessStatusCode();

        var envelope = JsonSerializer.Deserialize<ApiResponse<List<DocumentTemplateDto>>>(json, _jsonOptions);
        return envelope?.Data ?? [];
    }

    public async Task<DocumentTemplateDto> UploadAsync(UploadDocumentTemplateDto dto, Stream fileStream, string fileName, CancellationToken ct = default)
    {
        using var content = new MultipartFormDataContent();
        content.Add(new StreamContent(fileStream), "file", fileName);
        content.Add(new StringContent(dto.Name), "name");
        content.Add(new StringContent(dto.Category), "category");
        content.Add(new StringContent(dto.Type), "type");
        if (!string.IsNullOrEmpty(dto.Description))
            content.Add(new StringContent(dto.Description), "description");

        var response = await Client.PostAsync("api/documents/templates/upload", content, ct);
        var json = await response.Content.ReadAsStringAsync(ct);
        response.EnsureSuccessStatusCode();

        var envelope = JsonSerializer.Deserialize<ApiResponse<DocumentTemplateDto>>(json, _jsonOptions);
        return envelope?.Data ?? throw new InvalidOperationException("Upload response was empty");
    }

    public async Task DeleteAsync(string id, CancellationToken ct = default)
        => await DeleteRequestAsync($"api/documents/templates/{id}", ct);
}
