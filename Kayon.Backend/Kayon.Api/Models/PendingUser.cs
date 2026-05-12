using System;

namespace Kayon.Api.Models
{
    /// <summary>
    /// Stocke une demande d'inscription en attente de confirmation email
    /// </summary>
    public class PendingUser
    {
        public string Id { get; set; } = Guid.NewGuid().ToString("N");
        public string Civility { get; set; }
        public string FirstName { get; set; }
        public string LastName { get; set; }
        public string Email { get; set; }
        public string Phone { get; set; }
        public string PasswordHash { get; set; }
        public string? Address { get; set; }
        public DateTime CreatedAt { get; set; } = DateTime.UtcNow;
        public string AltchaPayload { get; set; }
        public string? EmailConfirmationToken { get; set; }
        public DateTime? EmailConfirmationTokenExpiresAt { get; set; }
    }
}