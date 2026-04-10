using System.Net;
using System.Net.Mail;
using Microsoft.Extensions.Configuration;

namespace Kayon.Api.Services
{
    public class SmtpEmailService : IEmailService
    {
        private readonly IConfiguration _config;
        private readonly ILogger<SmtpEmailService>? _logger;

        public SmtpEmailService(IConfiguration config, ILogger<SmtpEmailService>? logger = null)
        {
            _config = config;
            _logger = logger;
        }

        public async Task SendEmailAsync(string to, string subject, string htmlBody, string? from = null)
        {
            try
            {
                var smtpHost = _config["Smtp:Host"] ?? throw new InvalidOperationException("Smtp:Host n'est pas configuré");
                var smtpPortStr = _config["Smtp:Port"] ?? throw new InvalidOperationException("Smtp:Port n'est pas configuré");
                if (!int.TryParse(smtpPortStr, out var smtpPort))
                    throw new InvalidOperationException($"Smtp:Port n'est pas un entier valide: {smtpPortStr}");
                var smtpUser = _config["Smtp:User"] ?? throw new InvalidOperationException("Smtp:User n'est pas configuré");
                var smtpPass = _config["Smtp:Pass"] ?? throw new InvalidOperationException("Smtp:Pass n'est pas configuré");
                var smtpFrom = from ?? _config["Smtp:From"] ?? throw new InvalidOperationException("Smtp:From n'est pas configuré");

                _logger?.LogInformation("[SMTP] Tentative d'envoi d'email à {To} depuis {From} via {Host}:{Port} (user={User})", to, smtpFrom, smtpHost, smtpPort, smtpUser);

                using var client = new SmtpClient(smtpHost, smtpPort)
                {
                    EnableSsl = true,
                    Credentials = new NetworkCredential(smtpUser, smtpPass)
                };

                var mail = new MailMessage(smtpFrom, to, subject, htmlBody)
                {
                    IsBodyHtml = true
                };

                await client.SendMailAsync(mail);
                _logger?.LogInformation("[SMTP] Email envoyé avec succès à {To}", to);
            }
            catch (Exception ex)
            {
                _logger?.LogError(ex, "[SMTP] Échec de l'envoi d'email à {To}", to);
                throw;
            }
        }
    }
}
