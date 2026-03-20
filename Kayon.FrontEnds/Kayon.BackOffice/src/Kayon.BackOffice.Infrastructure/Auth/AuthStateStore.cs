namespace Kayon.BackOffice.Infrastructure.Auth;

public class AuthStateStore
{
    public string? Token { get; private set; }

    public void SetToken(string token) => Token = token;
    public void Clear() => Token = null;
    public bool IsAuthenticated => !string.IsNullOrEmpty(Token);
}
