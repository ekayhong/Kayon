using Kayon.Api.Models;

namespace Kayon.Api.Services;

/// <summary>
/// Service pour la création d'agence avec onboarding
/// Gère les étapes de création et le rollback en cas d'erreur
/// </summary>
public interface IAgencyOnboardingService
{
    /// <summary>
    /// Onboard un utilisateur dans une agence (création + association + rollback)
    /// </summary>
    /// <param name="agencyId">ID de l'agence</param>
    /// <param name="user">Données utilisateur</param>
    /// <param name="role">Rôle dans l'agence</param>
    /// <returns>Utilisateur créé</returns>
    Task<User> OnboardUserInAgencyAsync(string agencyId, User user, UserRole role);

    /// <summary>
    /// Créer une agence complète avec association utilisateur et rôle
    /// Transaction logique (rollback manuel si nécessaire)
    /// </summary>
    /// <param name="userId">ID de l'utilisateur fondateur</param>
    /// <param name="agency">Données de l'agence</param>
    /// <returns>Agence créée</returns>
    Task<Agency> CreateAgencyWithOnboardingAsync(string userId, Agency agency);
}

public class AgencyOnboardingService : IAgencyOnboardingService
{
    private readonly IAgencyService _agencyService;
    private readonly IUserService _userService;
    private readonly IUserAgencyService _userAgencyService;
    private readonly ILogger<AgencyOnboardingService> _logger;

    public AgencyOnboardingService(
        IAgencyService agencyService,
        IUserService userService,
        IUserAgencyService userAgencyService,
        ILogger<AgencyOnboardingService> logger)
    {
        _agencyService = agencyService;
        _userService = userService;
        _userAgencyService = userAgencyService;
        _logger = logger;
    }

    public async Task<User> OnboardUserInAgencyAsync(string agencyId, User user, UserRole role)
    {
        // Vérifier que l'agence existe
        var agency = await _agencyService.GetByIdAsync(agencyId);
        if (agency == null)
            throw new KeyNotFoundException($"Agency {agencyId} not found");

        try
        {
            // Étape 1 : Créer l'utilisateur
            var createdUser = await _userService.CreateAsync(user);

            // Étape 2 : Créer l'association UserAgency
            try
            {
                await _userAgencyService.AddUserToAgencyAsync(
                    createdUser.Id,
                    agencyId,
                    role
                );
            }
            catch (Exception ex)
            {
                // Rollback : supprimer l'utilisateur créé
                await _userService.DeleteAsync(createdUser.Id);
                throw new InvalidOperationException("Failed to create user agency association", ex);
            }

            return createdUser;
        }
        catch (Exception ex)
        {
            _logger.LogError($"Error during user onboarding in agency: {ex.Message}");
            throw;
        }
    }


    public async Task<Agency> CreateAgencyWithOnboardingAsync(string userId, Agency agency)
    {
        _logger.LogInformation($"Starting agency creation with onboarding for user {userId}");

        // Étape 1: Valider l'utilisateur (pas de modification en base)
        var currentUser = await _userService.GetByIdAsync(userId);
        if (currentUser == null)
        {
            _logger.LogWarning($"User {userId} not found");
            throw new KeyNotFoundException($"User {userId} not found");
        }

        try
        {
            // Étape 2: Créer l'agence
            var createdAgency = await _agencyService.CreateAsync(agency);
            _logger.LogInformation($"Agency {createdAgency.Id} created successfully");

            // Étape 3: Créer l'association UserAgency
            try
            {
                await _userAgencyService.AddUserToAgencyAsync(
                    userId,
                    createdAgency.Id!,
                    UserRole.Administrator
                );
                _logger.LogInformation($"UserAgency created for user {userId} in agency {createdAgency.Id}");
            }
            catch (Exception ex)
            {
                _logger.LogError($"Failed to create UserAgency for agency {createdAgency.Id}: {ex.Message}");
                
                // ROLLBACK: Supprimer l'agence créée
                try
                {
                    await _agencyService.DeleteAsync(createdAgency.Id!);
                    _logger.LogInformation($"Rolled back: deleted agency {createdAgency.Id}");
                }
                catch (Exception deleteEx)
                {
                    _logger.LogError($"CRITICAL: Failed to rollback agency deletion: {deleteEx.Message}");
                }

                throw new InvalidOperationException($"Failed to create user agency association", ex);
            }

            // Étape 4: Mettre à jour le rôle utilisateur (dernière étape, lowest risk)
            currentUser.Role = UserRole.Administrator;
            await _userService.UpdateAsync(userId, currentUser);
            _logger.LogInformation($"User {userId} role updated to Administrator");

            return createdAgency;
        }
        catch (Exception ex)
        {
            _logger.LogError($"Error during agency creation with onboarding: {ex.Message}");
            throw;
        }
    }
}
