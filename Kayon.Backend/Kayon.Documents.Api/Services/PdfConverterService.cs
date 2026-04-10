using Microsoft.Playwright;

namespace Kayon.Documents.Api.Services;

public interface IPdfConverterService
{
    Task<byte[]> ConvertHtmlToPdfAsync(string htmlContent, PdfOptions? options = null);
}

public class PdfOptions
{
    public string? PageSize { get; set; } = "A4";
    public string? Orientation { get; set; } = "Portrait";
    public int? MarginTop { get; set; } = 10;
    public int? MarginBottom { get; set; } = 10;
    public int? MarginLeft { get; set; } = 10;
    public int? MarginRight { get; set; } = 10;
    public bool EnableHeaderFooter { get; set; } = false;
    public string? HeaderHtml { get; set; }
    public string? FooterHtml { get; set; }
}

public class PdfConverterService : IPdfConverterService, IAsyncDisposable
{
    private readonly ILogger<PdfConverterService> _logger;
    private readonly SemaphoreSlim _browserLock = new(1, 1);
    private Task<IBrowser>? _browserTask;
    private IPlaywright? _playwright;

    public PdfConverterService(ILogger<PdfConverterService> logger)
    {
        _logger = logger;
    }

    public async Task<byte[]> ConvertHtmlToPdfAsync(string htmlContent, PdfOptions? options = null)
    {
        try
        {
            options ??= new PdfOptions();

            var browser = await GetBrowserAsync();
            var page = await browser.NewPageAsync(new BrowserNewPageOptions
            {
                ViewportSize = new ViewportSize { Width = 1280, Height = 720 }
            });

            await page.SetContentAsync(htmlContent, new PageSetContentOptions
            {
                WaitUntil = WaitUntilState.NetworkIdle
            });

            var pdfBytes = await page.PdfAsync(new PagePdfOptions
            {
                Format = MapPageSize(options.PageSize),
                Landscape = IsLandscape(options.Orientation),
                PrintBackground = true,
                Margin = new Margin
                {
                    Top = ToMillimeters(options.MarginTop),
                    Bottom = ToMillimeters(options.MarginBottom),
                    Left = ToMillimeters(options.MarginLeft),
                    Right = ToMillimeters(options.MarginRight)
                }
            });

            await page.CloseAsync();

            _logger.LogInformation("Successfully converted HTML to PDF with Playwright. Output size: {Size} bytes", pdfBytes.Length);

            return pdfBytes;
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Failed to convert HTML to PDF with Playwright");
            throw new InvalidOperationException("PDF conversion failed. Ensure HTML is valid and Playwright is properly installed.", ex);
        }
    }

    private async Task<IBrowser> GetBrowserAsync()
    {
        if (_browserTask != null)
        {
            return await _browserTask;
        }

        await _browserLock.WaitAsync();
        try
        {
            if (_browserTask == null)
            {
                _browserTask = LaunchBrowserAsync();
            }
        }
        finally
        {
            _browserLock.Release();
        }

        return await _browserTask;
    }

    private async Task<IBrowser> LaunchBrowserAsync()
    {
        _playwright = await Playwright.CreateAsync();
        return await _playwright.Chromium.LaunchAsync(new BrowserTypeLaunchOptions
        {
            Headless = true,
            Args = new[] { "--no-sandbox", "--disable-dev-shm-usage" }
        });
    }

    private static string MapPageSize(string? pageSize)
    {
        return pageSize?.ToUpperInvariant() switch
        {
            "A3" => "A3",
            "A4" => "A4",
            "A5" => "A5",
            "LETTER" => "Letter",
            "LEGAL" => "Legal",
            _ => "A4"
        };
    }

    private static bool IsLandscape(string? orientation)
    {
        return string.Equals(orientation, "Landscape", StringComparison.OrdinalIgnoreCase);
    }

    private static string ToMillimeters(int? value)
    {
        return $"{value ?? 10}mm";
    }

    public async ValueTask DisposeAsync()
    {
        try
        {
            if (_browserTask != null)
            {
                var browser = await _browserTask;
                await browser.CloseAsync();
            }
        }
        catch (Exception ex)
        {
            _logger.LogWarning(ex, "Failed to close Playwright browser");
        }
        finally
        {
            _playwright?.Dispose();
            _browserLock.Dispose();
        }
    }
}
