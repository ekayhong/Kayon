using System.Diagnostics;

namespace Kayon.Api.Middleware;

public class RequestLoggingMiddleware
{
    private readonly RequestDelegate _next;
    private readonly ILogger<RequestLoggingMiddleware> _logger;

    public RequestLoggingMiddleware(RequestDelegate next, ILogger<RequestLoggingMiddleware> logger)
    {
        _next = next;
        _logger = logger;
    }

    public async Task InvokeAsync(HttpContext context)
    {
        var stopwatch = Stopwatch.StartNew();
        var request = context.Request;
        
        // Debug: afficher tous les claims
        var claims = context.User?.Claims.Select(c => $"{c.Type}={c.Value}").ToList();
        _logger.LogDebug("Claims: {Claims}", claims != null ? string.Join(", ", claims) : "none");
        
        var userId = context.User?.FindFirst(System.Security.Claims.ClaimTypes.NameIdentifier)?.Value 
                  ?? context.User?.FindFirst(System.Security.Claims.ClaimTypes.Email)?.Value 
                  ?? context.User?.FindFirst("sub")?.Value
                  ?? context.User?.FindFirst("email")?.Value
                  ?? "Anonymous";

        try
        {
            await _next(context);
            stopwatch.Stop();

            _logger.LogInformation(
                "HTTP {Method} {Path} responded {StatusCode} in {ElapsedMs}ms - User: {UserId}",
                request.Method,
                request.Path,
                context.Response.StatusCode,
                stopwatch.ElapsedMilliseconds,
                userId
            );
        }
        catch (Exception ex)
        {
            stopwatch.Stop();
            _logger.LogError(ex,
                "HTTP {Method} {Path} failed after {ElapsedMs}ms - User: {UserId}",
                request.Method,
                request.Path,
                stopwatch.ElapsedMilliseconds,
                userId
            );
            throw;
        }
    }
}
