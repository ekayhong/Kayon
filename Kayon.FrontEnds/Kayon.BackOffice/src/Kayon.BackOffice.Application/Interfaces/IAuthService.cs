namespace Kayon.BackOffice.Application.Interfaces;

public record LoginRequest(string Email, string Password);
public record LoginResult(string Token, string Email, string Role);

public interface IAuthService
{
    Task<LoginResult?> LoginAsync(LoginRequest request, CancellationToken ct = default);
    Task LogoutAsync();
    Task<bool> IsAuthenticatedAsync();
}
