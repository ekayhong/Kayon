namespace Kayon.Api.Models
{
    /// <summary>
    /// DTO for user registration (sign up)
    /// </summary>
    public class RegisterUserDto
    {
        public required string FirstName { get; set; }
        public required string LastName { get; set; }
        public string? Civility { get; set; }
        public required string Email { get; set; }
        public required string Phone { get; set; }
        public required string Password { get; set; }

        /// <summary>
        /// Payload du challenge ALTCHA (anti-bot)
        /// </summary>
        public string? AltchaPayload { get; set; }
    }
}
