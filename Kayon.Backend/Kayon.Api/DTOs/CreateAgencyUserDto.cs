using System.ComponentModel.DataAnnotations;

namespace Kayon.Api.DTOs
{
    public class CreateAgencyUserDto
    {
        [Required]
        public required string Civility { get; set; }
        [Required]
        public required string FirstName { get; set; }
        [Required]
        public required string LastName { get; set; }
        [Required]
        public required string Email { get; set; }
        public required string Phone { get; set; }
        [Required]
        public required string Role { get; set; }
    }
}
