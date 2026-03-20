using System.Text;
using System.Security.Cryptography;

namespace Kayon.Documents.Api.Middleware;

public class SuperAdminMiddleware
{
    private const string HeaderName = "X-Super-Admin-Key";
    private readonly RequestDelegate _next;
    private readonly string _apiKey;

    public SuperAdminMiddleware(RequestDelegate next, IConfiguration configuration)
    {
        _next = next;
        _apiKey = configuration["SuperAdminApiKey"]
            ?? throw new InvalidOperationException("SuperAdminApiKey manquante");
    }

    public async Task InvokeAsync(HttpContext context)
    {
        if (!RequiresSuperAdmin(context.Request.Path))
        {
            await _next(context);
            return;
        }

        if (!context.Request.Headers.TryGetValue(HeaderName, out var extractedKey) ||
            string.IsNullOrWhiteSpace(extractedKey) ||
            !FixedTimeEquals(extractedKey.ToString(), _apiKey))
        {
            context.Response.StatusCode = StatusCodes.Status401Unauthorized;
            await context.Response.WriteAsync("Acces refuse: Cle super admin invalide.");
            return;
        }

        await _next(context);
    }

    private static bool RequiresSuperAdmin(PathString path)
    {
        if (!path.HasValue)
        {
            return false;
        }

        var value = path.Value!;
        return value.Equals("/api/documents/templates/make-global", StringComparison.OrdinalIgnoreCase)
            || (value.StartsWith("/api/documents/templates/", StringComparison.OrdinalIgnoreCase)
                && value.EndsWith("/make-global", StringComparison.OrdinalIgnoreCase));
    }

    private static bool FixedTimeEquals(string left, string right)
    {
        var leftBytes = Encoding.UTF8.GetBytes(left);
        var rightBytes = Encoding.UTF8.GetBytes(right);
        return CryptographicOperations.FixedTimeEquals(leftBytes, rightBytes);
    }
}
