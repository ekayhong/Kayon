using System;
using System.Collections.Generic;
using System.Threading.Tasks;
using Kayon.Api.Models;

namespace Kayon.Api.Services
{
    /// <summary>
    /// Service pour gérer les associations utilisateur-agence
    /// </summary>
    public interface IUserAgencyService
    {
        /// <summary>
        /// Ajouter un utilisateur à une agence
        /// </summary>
        Task<UserAgency> AddUserToAgencyAsync(string userId, string agencyId, UserRole role = UserRole.Secretary);

        /// <summary>
        /// Récupérer une association spécifique
        /// </summary>
        Task<UserAgency?> GetUserAgencyAsync(string userId, string agencyId);

        /// <summary>
        /// Récupérer toutes les agences d'un utilisateur (actives)
        /// </summary>
        Task<IEnumerable<UserAgency>> GetUserAgenciesAsync(string userId);

        /// <summary>
        /// Récupérer tous les utilisateurs d'une agence (actifs)
        /// </summary>
        Task<IEnumerable<UserAgency>> GetAgencyUsersAsync(string agencyId);

        /// <summary>
        /// Récupérer tous les utilisateurs d'une agence avec pagination
        /// </summary>
        Task<PagedResult<UserAgency>> GetAgencyUsersPagedAsync(string agencyId, int page, int pageSize, string? search);

        /// <summary>
        /// Mettre à jour le rôle d'un utilisateur dans une agence
        /// </summary>
        Task<bool> UpdateUserRoleInAgencyAsync(string userId, string agencyId, UserRole role);

        /// <summary>
        /// Retirer un utilisateur d'une agence (soft delete avec LeftAt)
        /// </summary>
        Task<bool> RemoveUserFromAgencyAsync(string userId, string agencyId);

        /// <summary>
        /// Supprimer une association (hard delete)
        /// </summary>
        Task<bool> DeleteUserAgencyAsync(string userAgencyId);

        /// <summary>
        /// Vérifier si un utilisateur est admin d'une agence
        /// </summary>
        Task<bool> IsAgencyAdminAsync(string userId, string agencyId);

        /// <summary>
        /// Vérifier si un utilisateur appartient à une agence
        /// </summary>
        Task<bool> UserBelongsToAgencyAsync(string userId, string agencyId);
    }
}
