using System.Collections.Concurrent;
using System.Net;

namespace Kayon.Api.Middleware;

/// <summary>
/// Middleware de rate limiting simple et efficace
/// Limite le nombre de requêtes par IP et par endpoint
/// </summary>
public class SimpleRateLimitMiddleware
{
    private readonly RequestDelegate _next;
    private readonly ILogger<SimpleRateLimitMiddleware> _logger;
    
    // Stocke les compteurs de requêtes: Key = "IP:Endpoint:Period", Value = (Count, ResetTime)
    private static readonly ConcurrentDictionary<string, (int Count, DateTime ResetTime)> _requestCounters = new();
    
    // Configuration par endpoint
    private static readonly Dictionary<string, (int Limit, TimeSpan Period)> _endpointLimits = new()
    {
        { "GET:/api/altcha/challenge", (30, TimeSpan.FromMinutes(1)) },
        { "POST:/api/auth/login", (10, TimeSpan.FromMinutes(15)) },
        { "POST:/api/auth/signup", (5, TimeSpan.FromHours(1)) },
        { "POST:/api/auth/refresh", (10, TimeSpan.FromMinutes(5)) }
    };

    public SimpleRateLimitMiddleware(RequestDelegate next, ILogger<SimpleRateLimitMiddleware> logger)
    {
        _next = next;
        _logger = logger;
        
        // Nettoyer les entrées expirées toutes les minutes
        _ = Task.Run(async () =>
        {
            while (true)
            {
                await Task.Delay(TimeSpan.FromMinutes(1));
                CleanupExpiredEntries();
            }
        });
    }

    public async Task InvokeAsync(HttpContext context)
    {
        var endpoint = $"{context.Request.Method}:{context.Request.Path}";
        
        // Vérifier si cet endpoint est rate-limité
        if (_endpointLimits.TryGetValue(endpoint, out var limit))
        {
            var clientIp = GetClientIp(context);
            var key = $"{clientIp}:{endpoint}";
            
            var now = DateTime.UtcNow;
            var (count, resetTime) = _requestCounters.GetOrAdd(key, _ => (0, now.Add(limit.Period)));
            
            // Réinitialiser le compteur si la période est expirée
            if (now >= resetTime)
            {
                count = 0;
                resetTime = now.Add(limit.Period);
            }
            
            // Incrémenter le compteur
            count++;
            _requestCounters[key] = (count, resetTime);
            
            // Vérifier la limite
            if (count > limit.Limit)
            {
                var retryAfter = (int)(resetTime - now).TotalSeconds;
                
                _logger.LogWarning(
                    "Rate limit exceeded for {ClientIp} on {Endpoint}. {Count}/{Limit}. Reset in {RetryAfter}s",
                    clientIp, endpoint, count, limit.Limit, retryAfter);
                
                context.Response.StatusCode = (int)HttpStatusCode.TooManyRequests;
                context.Response.Headers["Retry-After"] = retryAfter.ToString();
                context.Response.Headers["X-RateLimit-Limit"] = limit.Limit.ToString();
                context.Response.Headers["X-RateLimit-Remaining"] = "0";
                context.Response.Headers["X-RateLimit-Reset"] = new DateTimeOffset(resetTime).ToUnixTimeSeconds().ToString();
                
                await context.Response.WriteAsJsonAsync(new
                {
                    success = false,
                    message = "Trop de tentatives. Veuillez réessayer plus tard.",
                    errors = new[] { $"Limite dépassée: {limit.Limit} requêtes par {FormatPeriod(limit.Period)}" },
                    retryAfter = retryAfter
                });
                
                return;
            }
            
            // Ajouter des headers informatifs
            var remaining = limit.Limit - count;
            context.Response.OnStarting(() =>
            {
                context.Response.Headers.TryAdd("X-RateLimit-Limit", limit.Limit.ToString());
                context.Response.Headers.TryAdd("X-RateLimit-Remaining", Math.Max(0, remaining).ToString());
                context.Response.Headers.TryAdd("X-RateLimit-Reset", new DateTimeOffset(resetTime).ToUnixTimeSeconds().ToString());
                return Task.CompletedTask;
            });
            
            _logger.LogDebug(
                "Rate limit check: {ClientIp} on {Endpoint} - {Count}/{Limit}",  
                clientIp, endpoint, count, limit.Limit);
        }
        
        await _next(context);
    }

    private string GetClientIp(HttpContext context)
    {
        // Essayer d'obtenir l'IP réelle depuis les headers de proxy
        var forwardedFor = context.Request.Headers["X-Forwarded-For"].FirstOrDefault();
        if (!string.IsNullOrEmpty(forwardedFor))
        {
            var ips = forwardedFor.Split(',', StringSplitOptions.RemoveEmptyEntries);
            if (ips.Length > 0)
            {
                return ips[0].Trim();
            }
        }
        
        var realIp = context.Request.Headers["X-Real-IP"].FirstOrDefault();
        if (!string.IsNullOrEmpty(realIp))
        {
            return realIp;
        }
        
        return context.Connection.RemoteIpAddress?.ToString() ?? "unknown";
    }
    
    private void CleanupExpiredEntries()
    {
        var now = DateTime.UtcNow;
        var expiredKeys = _requestCounters
            .Where(kvp => kvp.Value.ResetTime < now)
            .Select(kvp => kvp.Key)
            .ToList();
        
        foreach (var key in expiredKeys)
        {
            _requestCounters.TryRemove(key, out _);
        }
        
        if (expiredKeys.Count > 0)
        {
            _logger.LogDebug("Cleaned up {Count} expired rate limit entries", expiredKeys.Count);
        }
    }
    
    private static string FormatPeriod(TimeSpan period)
    {
        if (period.TotalMinutes < 60)
            return $"{period.TotalMinutes:F0} minutes";
        if (period.TotalHours < 24)
            return $"{period.TotalHours:F0} heures";
        return $"{period.TotalDays:F0} jours";
    }
}
