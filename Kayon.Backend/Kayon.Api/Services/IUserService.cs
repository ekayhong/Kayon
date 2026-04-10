using System;
using System.Collections.Generic;
using System.Threading.Tasks;
using Kayon.Api.Models;

namespace Kayon.Api.Services
{
    /// <summary>
    /// Service for managing users.
    /// </summary>
    public interface IUserService
    {
        Task<IEnumerable<User>> GetAllAsync();
        Task<User> GetByIdAsync(string id);
        Task<User> CreateAsync(User user);
        Task<bool> UpdateAsync(string id, User user);
        Task<bool> DeleteAsync(string id);
        Task<PagedResult<User>> GetByAgencyIdPagedAsync(string agencyId, int page, int pageSize, string? search);

        // Authentification
        Task<User?> ValidateCredentialsAsync(string email, string password);
        Task<bool> SetRefreshTokenAsync(string userId, string refreshToken, DateTime expiresAt);
        Task<User?> GetByRefreshTokenAsync(string refreshToken);
        Task<bool> RevokeRefreshTokenAsync(string userId);
        Task<string?> GetUserPrimaryAgencyIdAsync(string userId);
        Task<bool> ConfigureRecoveryAsync(string userId, string totpSecret, List<string> recoveryCodeHashes);
        Task<bool> TryConsumeRecoveryCodeAsync(string userId, string providedCode);
        Task<bool> ResetPasswordAsync(string userId, string newPassword);

        Task<User?> GetByEmailAsync(string email);

        Task<bool> UpdateProfileImageUrlAsync(string id, string? profileImageUrl);
    }
}
