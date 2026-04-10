namespace Kayon.Api.Models;

/// <summary>
/// Trace un token de confirmation email deja consomme pour garantir l'idempotence.
/// </summary>
public class EmailConfirmationRecord
{
    public string Id { get; set; } = Guid.NewGuid().ToString("N");
    public string Token { get; set; } = string.Empty;
    public string Email { get; set; } = string.Empty;
    public DateTime ConfirmedAt { get; set; } = DateTime.UtcNow;
}
