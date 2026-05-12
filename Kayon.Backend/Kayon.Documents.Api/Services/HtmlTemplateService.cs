using Scriban;
using Scriban.Runtime;
using System.Text.RegularExpressions;

namespace Kayon.Documents.Api.Services;

public interface IHtmlTemplateService
{
    Task<string> RenderTemplateAsync(string htmlTemplate, Dictionary<string, object> data);
    List<string> ExtractVariablesFromTemplate(string htmlTemplate);
}

public class HtmlTemplateService : IHtmlTemplateService
{
    private readonly ILogger<HtmlTemplateService> _logger;

    public HtmlTemplateService(ILogger<HtmlTemplateService> logger)
    {
        _logger = logger;
    }

    /// <summary>
    /// Rend un template HTML avec les données fournies via Scriban
    /// Syntaxe template: {{ property.title }}, {{ agency.name }}, etc.
    /// </summary>
    public async Task<string> RenderTemplateAsync(string htmlTemplate, Dictionary<string, object> data)
    {
        try
        {
            var normalizedTemplate = NormalizeTemplateSyntax(htmlTemplate);
            var template = Template.Parse(normalizedTemplate);
            
            if (template.HasErrors)
            {
                var errors = string.Join(", ", template.Messages.Select(m => m.Message));
                throw new InvalidOperationException($"Template parsing errors: {errors}");
            }

            // Scriban context pour rendu
            var context = new TemplateContext();
            var scriptObject = new ScriptObject();

            // Ajoute toutes les données au contexte
            foreach (var kvp in data)
            {
                scriptObject.Add(kvp.Key, kvp.Value);
            }

            context.PushGlobal(scriptObject);

            // Rend le template
            var result = await template.RenderAsync(context);
            
            _logger.LogInformation("Template rendered successfully. Variables used: {Variables}", 
                string.Join(", ", data.Keys));

            return result;
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Failed to render HTML template");
            throw new InvalidOperationException("Template rendering failed. Verify template syntax and data.", ex);
        }
    }

    private static string NormalizeTemplateSyntax(string htmlTemplate)
    {
        if (string.IsNullOrWhiteSpace(htmlTemplate))
        {
            return htmlTemplate;
        }

        var normalized = htmlTemplate;

        // Accept common aliases from Jinja/Liquid style blocks.
        normalized = Regex.Replace(normalized, @"\{\{\s*endfor\s*\}\}", "{{ end }}", RegexOptions.IgnoreCase);
        normalized = Regex.Replace(normalized, @"\{\{\s*endif\s*\}\}", "{{ end }}", RegexOptions.IgnoreCase);

        // Convert Liquid/Jinja control tags into Scriban tags.
        normalized = Regex.Replace(normalized, @"\{%\s*for\s+([^%]+?)\s*%\}", "{{ for $1 }}", RegexOptions.IgnoreCase);
        normalized = Regex.Replace(normalized, @"\{%\s*if\s+([^%]+?)\s*%\}", "{{ if $1 }}", RegexOptions.IgnoreCase);
        normalized = Regex.Replace(normalized, @"\{%\s*else\s*%\}", "{{ else }}", RegexOptions.IgnoreCase);
        normalized = Regex.Replace(normalized, @"\{%\s*endfor\s*%\}", "{{ end }}", RegexOptions.IgnoreCase);
        normalized = Regex.Replace(normalized, @"\{%\s*endif\s*%\}", "{{ end }}", RegexOptions.IgnoreCase);
        normalized = Regex.Replace(normalized, @"\{%\s*end\s*%\}", "{{ end }}", RegexOptions.IgnoreCase);

        return normalized;
    }

    /// <summary>
    /// Extrait les variables d'un template HTML
    /// Exemple: {{ property.title }} → "property.title"
    /// </summary>
    public List<string> ExtractVariablesFromTemplate(string htmlTemplate)
    {
        var variables = new HashSet<string>();
        
        // Pattern pour capturer {{variable}} ou {{ variable }}
        var pattern = @"\{\{\s*([a-zA-Z0-9_.]+)\s*\}\}";
        var matches = System.Text.RegularExpressions.Regex.Matches(htmlTemplate, pattern);

        foreach (System.Text.RegularExpressions.Match match in matches)
        {
            if (match.Groups.Count > 1)
            {
                variables.Add(match.Groups[1].Value.Trim());
            }
        }

        return variables.OrderBy(v => v).ToList();
    }
}
