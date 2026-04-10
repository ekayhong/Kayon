namespace Kayon.Api.Services;

public interface INotificationActionUrlValidator
{
    bool TryNormalize(string? actionUrl, out string? normalizedActionUrl, out string? error);
}

public sealed class NotificationActionUrlValidator : INotificationActionUrlValidator
{
    private static readonly HashSet<string> DirectRoutes = new(StringComparer.Ordinal)
    {
        "/dashboard",
        "/transactions",
        "/settings",
        "/profile",
        "/properties",
        "/properties-sale",
        "/properties-rental",
        "/property-form",
        "/social/calendar"
    };

    private static readonly Dictionary<string, string> RouteAliases =
        new(StringComparer.Ordinal)
        {
            ["/home"] = "/dashboard",
            ["/transaction"] = "/transactions",
            ["/transactions/list"] = "/transactions",
            ["/property"] = "/properties",
            ["/properties/list"] = "/properties",
            ["/social"] = "/social/calendar"
        };

    public bool TryNormalize(string? actionUrl, out string? normalizedActionUrl, out string? error)
    {
        normalizedActionUrl = null;
        error = null;

        if (string.IsNullOrWhiteSpace(actionUrl))
        {
            return true;
        }

        var trimmed = actionUrl.Trim();
        if (!Uri.TryCreate(trimmed, UriKind.RelativeOrAbsolute, out var uri))
        {
            error = "actionUrl is not a valid URI.";
            return false;
        }

        if (uri.IsAbsoluteUri)
        {
            var scheme = uri.Scheme.ToLowerInvariant();
            if (scheme is "http" or "https")
            {
                var maybeInternal = TryBuildInternalAction(uri.AbsolutePath, uri.Query, out var normalizedInternal);
                if (maybeInternal)
                {
                    normalizedActionUrl = normalizedInternal;
                    return true;
                }

                normalizedActionUrl = uri.ToString();
                return true;
            }

            if (scheme != "kayon")
            {
                error = "actionUrl scheme is not supported. Allowed schemes: http, https, kayon.";
                return false;
            }

            var kayonPath = uri.AbsolutePath;
            if (string.IsNullOrWhiteSpace(kayonPath) || kayonPath == "/")
            {
                kayonPath = string.IsNullOrWhiteSpace(uri.Host) ? string.Empty : $"/{uri.Host}";
            }

            if (!TryBuildInternalAction(kayonPath, uri.Query, out var normalizedKayon))
            {
                error = "actionUrl does not match a supported internal route.";
                return false;
            }

            normalizedActionUrl = normalizedKayon;
            return true;
        }

        var queryIndex = trimmed.IndexOf('?');
        var relativePath = queryIndex >= 0 ? trimmed[..queryIndex] : trimmed;
        var relativeQuery = queryIndex >= 0 ? trimmed[queryIndex..] : string.Empty;

        if (!TryBuildInternalAction(relativePath, relativeQuery, out var normalizedRelative))
        {
            error = "actionUrl does not match a supported internal route.";
            return false;
        }

        normalizedActionUrl = normalizedRelative;
        return true;
    }

    private static bool TryBuildInternalAction(string pathValue, string queryString, out string normalized)
    {
        normalized = string.Empty;

        var path = NormalizePath(pathValue);
        var query = ParseQuery(queryString);

        if (DirectRoutes.Contains(path))
        {
            normalized = path;
            return true;
        }

        if (path == "/property-detail")
        {
            var propertyId = FirstNonEmpty(query, "propertyId", "id", "property");
            if (propertyId is null)
            {
                return false;
            }

            normalized = $"/property-detail?propertyId={Uri.EscapeDataString(propertyId)}";
            return true;
        }

        if (path == "/social/multidiffusion")
        {
            var propertyId = FirstNonEmpty(query, "propertyId", "id");
            if (propertyId is null)
            {
                return false;
            }

            normalized = $"/social/multidiffusion?propertyId={Uri.EscapeDataString(propertyId)}";
            var propertyReference = FirstNonEmpty(query, "propertyReference");
            if (propertyReference is not null)
            {
                normalized += $"&propertyReference={Uri.EscapeDataString(propertyReference)}";
            }

            return true;
        }

        if (path == "/social/editor")
        {
            var propertyId = FirstNonEmpty(query, "propertyId", "id");
            if (propertyId is null)
            {
                return false;
            }

            normalized = $"/social/editor?propertyId={Uri.EscapeDataString(propertyId)}";
            return true;
        }

        return false;
    }

    private static string NormalizePath(string pathValue)
    {
        var path = pathValue.Trim();
        if (string.IsNullOrWhiteSpace(path))
        {
            return "/dashboard";
        }

        if (!path.StartsWith('/'))
        {
            path = "/" + path;
        }

        if (path.Length > 1 && path.EndsWith('/'))
        {
            path = path[..^1];
        }

        return RouteAliases.TryGetValue(path, out var alias) ? alias : path;
    }

    private static Dictionary<string, string> ParseQuery(string queryString)
    {
        var query = new Dictionary<string, string>(StringComparer.OrdinalIgnoreCase);
        if (string.IsNullOrWhiteSpace(queryString))
        {
            return query;
        }

        var raw = queryString.StartsWith('?') ? queryString[1..] : queryString;
        if (string.IsNullOrWhiteSpace(raw))
        {
            return query;
        }

        var pairs = raw.Split('&', StringSplitOptions.RemoveEmptyEntries);
        foreach (var pair in pairs)
        {
            var idx = pair.IndexOf('=');
            if (idx <= 0)
            {
                continue;
            }

            var key = Uri.UnescapeDataString(pair[..idx]).Trim();
            var value = Uri.UnescapeDataString(pair[(idx + 1)..]).Trim();
            if (string.IsNullOrWhiteSpace(key) || string.IsNullOrWhiteSpace(value))
            {
                continue;
            }

            query[key] = value;
        }

        return query;
    }

    private static string? FirstNonEmpty(Dictionary<string, string> query, params string[] keys)
    {
        foreach (var key in keys)
        {
            if (query.TryGetValue(key, out var value) && !string.IsNullOrWhiteSpace(value))
            {
                return value;
            }
        }

        return null;
    }
}