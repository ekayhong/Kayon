namespace Kayon.Documents.Api.Configurations;

/// <summary>
/// Configuration spécifique au service Documents
/// Gère les paramètres de génération, chemins scripts, etc.
/// </summary>
public class DocumentSettings
{
    /// <summary>
    /// Chemin vers le répertoire des scripts Node.js
    /// Exemple: /app/node-scripts ou ./node-scripts
    /// </summary>
    public string NodeScriptsPath { get; set; } = "./node-scripts";

    /// <summary>
    /// Chemin du script DocxTemplater
    /// Exemple: docx-templater.js
    /// </summary>
    public string DocxTemplaterScriptName { get; set; } = "docx-templater.js";

    /// <summary>
    /// Chemin d'installation de LibreOffice (pour conversion PDF)
    /// Exemple Windows: C:\Program Files\LibreOffice\program\soffice.exe
    ///         Linux: /usr/bin/soffice
    ///         Docker: soffice
    /// </summary>
    public string LibreOfficePath { get; set; } = "soffice";

    /// <summary>
    /// Répertoire temporaire pour traitement des documents
    /// </summary>
    public string TempPath { get; set; } = "/tmp/kayon-documents";

    /// <summary>
    /// Taille maximale de template en MB
    /// </summary>
    public int MaxTemplateSize { get; set; } = 50;

    /// <summary>
    /// Timeout pour génération PDF en secondes
    /// </summary>
    public int PdfGenerationTimeout { get; set; } = 60;

    /// <summary>
    /// Timeout pour DocxTemplater en secondes
    /// </summary>
    public int DocxTemplaterTimeout { get; set; } = 30;
}
