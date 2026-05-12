using HtmlAgilityPack;

namespace Kayon.Documents.Api.Services;

public interface IHtmlValidationService
{
    Task<ValidationResult> ValidateHtmlTemplateAsync(string htmlContent);
    List<string> ExtractVariables(string htmlContent);
}

public class ValidationResult
{
    public bool IsValid { get; set; }
    public List<string> Errors { get; set; } = new();
    public List<string> Warnings { get; set; } = new();
}

public class HtmlValidationService : IHtmlValidationService
{
    private const int MaxHtmlSizeBytes = 500 * 1024; // 500 KB
    private readonly HashSet<string> _forbiddenTags = new(StringComparer.OrdinalIgnoreCase)
    {
        "script", "iframe", "object", "embed", "applet", "link", "base"
    };

    private readonly HashSet<string> _dangerousAttributes = new(StringComparer.OrdinalIgnoreCase)
    {
        "onclick", "onerror", "onload", "onmouseover", "onmouseout", "onmouseenter", 
        "onmouseleave", "onchange", "onfocus", "onblur", "onsubmit"
    };

    public Task<ValidationResult> ValidateHtmlTemplateAsync(string htmlContent)
    {
        var result = new ValidationResult { IsValid = true };

        if (string.IsNullOrWhiteSpace(htmlContent))
        {
            result.IsValid = false;
            result.Errors.Add("HTML content cannot be empty");
            return Task.FromResult(result);
        }

        // Check size
        var sizeBytes = System.Text.Encoding.UTF8.GetByteCount(htmlContent);
        if (sizeBytes > MaxHtmlSizeBytes)
        {
            result.IsValid = false;
            result.Errors.Add($"HTML size ({sizeBytes / 1024} KB) exceeds maximum allowed size ({MaxHtmlSizeBytes / 1024} KB)");
            return Task.FromResult(result);
        }

        // Parse HTML
        var doc = new HtmlDocument();
        doc.LoadHtml(htmlContent);

        if (doc.ParseErrors != null && doc.ParseErrors.Any())
        {
            result.Warnings.AddRange(doc.ParseErrors.Select(e => $"HTML parsing warning: {e.Reason}"));
        }

        // Check for forbidden tags
        foreach (var tag in _forbiddenTags)
        {
            var nodes = doc.DocumentNode.SelectNodes($"//{tag}");
            if (nodes != null && nodes.Any())
            {
                result.IsValid = false;
                result.Errors.Add($"Forbidden tag detected: <{tag}>. JavaScript and external content are not allowed for security reasons.");
            }
        }

        // Allow only safe meta tags (charset or viewport)
        var metaNodes = doc.DocumentNode.SelectNodes("//meta");
        if (metaNodes != null)
        {
            foreach (var node in metaNodes)
            {
                if (!IsAllowedMeta(node))
                {
                    result.IsValid = false;
                    result.Errors.Add("Forbidden meta tag detected. Only charset or viewport meta tags are allowed.");
                }
            }
        }

        // Check for dangerous attributes
        var allNodes = doc.DocumentNode.SelectNodes("//*[@*]");
        if (allNodes != null)
        {
            foreach (var node in allNodes)
            {
                foreach (var attr in node.Attributes)
                {
                    if (_dangerousAttributes.Contains(attr.Name))
                    {
                        result.IsValid = false;
                        result.Errors.Add($"Dangerous attribute detected: {attr.Name} in <{node.Name}>. JavaScript event handlers are not allowed.");
                    }

                    // Check for javascript: protocol in href/src
                    if ((attr.Name.Equals("href", StringComparison.OrdinalIgnoreCase) || 
                         attr.Name.Equals("src", StringComparison.OrdinalIgnoreCase)) &&
                        attr.Value.StartsWith("javascript:", StringComparison.OrdinalIgnoreCase))
                    {
                        result.IsValid = false;
                        result.Errors.Add($"JavaScript protocol detected in {attr.Name} attribute. This is not allowed for security reasons.");
                    }
                }
            }
        }

        // Verify variables are present
        var variables = ExtractVariables(htmlContent);
        if (variables.Count == 0)
        {
            result.Warnings.Add("No variables found in template. Consider adding {{variable_name}} placeholders.");
        }

        return Task.FromResult(result);
    }

    private static bool IsAllowedMeta(HtmlNode node)
    {
        if (node.Attributes.Contains("charset"))
        {
            return true;
        }

        var name = node.GetAttributeValue("name", string.Empty);
        var content = node.GetAttributeValue("content", string.Empty);

        return name.Equals("viewport", StringComparison.OrdinalIgnoreCase) &&
               !string.IsNullOrWhiteSpace(content);
    }

    public List<string> ExtractVariables(string htmlContent)
    {
        var variables = new HashSet<string>();
        var pattern = @"\{\{([a-zA-Z0-9_.]+)\}\}";
        var matches = System.Text.RegularExpressions.Regex.Matches(htmlContent, pattern);

        foreach (System.Text.RegularExpressions.Match match in matches)
        {
            if (match.Groups.Count > 1)
            {
                variables.Add(match.Groups[1].Value);
            }
        }

        return variables.OrderBy(v => v).ToList();
    }
}
