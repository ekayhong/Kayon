using System.Text.Json;

namespace Kayon.Api.Models;

public class UpsertUserTablePreferenceRequest
{
    public string? AgencyId { get; set; }
    public DateTime? ClientUpdatedAtUtc { get; set; }
    public JsonElement Payload { get; set; }
}
