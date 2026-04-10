using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace Kayon.Billing.Api.Controllers;

/// <summary>
/// Contrôleur pour les redirections Stripe
/// Gère les URLs de succès/annulation après paiement
/// </summary>
[AllowAnonymous]
[ApiController]
[Route("stripe")]
public class StripeRedirectController : ControllerBase
{
    /// <summary>
    /// Redirection après paiement réussi (Stripe Checkout)
    /// </summary>
    [HttpGet("success")]
    public IActionResult Success([FromQuery] string? session_id)
    {
        var html = GenerateSuccessHtml(session_id);
        return Content(html, "text/html");
    }

    /// <summary>
    /// Redirection après annulation du paiement
    /// </summary>
    [HttpGet("cancel")]
    public IActionResult Cancel([FromQuery] string? session_id)
    {
        var html = GenerateCancelHtml(session_id);
        return Content(html, "text/html");
    }

    private string GenerateSuccessHtml(string? sessionId)
    {
        return $@"
<!DOCTYPE html>
<html lang='fr'>
<head>
    <meta charset='UTF-8'>
    <meta name='viewport' content='width=device-width, initial-scale=1.0'>
    <title>Paiement réussi - Kayon</title>
    <style>
        * {{
            margin: 0;
            padding: 0;
            box-sizing: border-box;
        }}
        body {{
            font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, Oxygen, Ubuntu, Cantarell, sans-serif;
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            min-height: 100vh;
            display: flex;
            align-items: center;
            justify-content: center;
            padding: 20px;
        }}
        .container {{
            background: white;
            border-radius: 16px;
            box-shadow: 0 20px 60px rgba(0, 0, 0, 0.3);
            max-width: 500px;
            width: 100%;
            padding: 48px 32px;
            text-align: center;
            animation: slideUp 0.5s ease-out;
        }}
        @keyframes slideUp {{
            from {{
                opacity: 0;
                transform: translateY(30px);
            }}
            to {{
                opacity: 1;
                transform: translateY(0);
            }}
        }}
        .icon {{
            width: 80px;
            height: 80px;
            margin: 0 auto 24px;
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            border-radius: 50%;
            display: flex;
            align-items: center;
            justify-content: center;
            animation: scaleIn 0.5s ease-out 0.2s both;
        }}
        @keyframes scaleIn {{
            from {{
                transform: scale(0);
            }}
            to {{
                transform: scale(1);
            }}
        }}
        .icon svg {{
            width: 48px;
            height: 48px;
            stroke: white;
            stroke-width: 3;
            fill: none;
            stroke-linecap: round;
            stroke-linejoin: round;
        }}
        h1 {{
            font-size: 28px;
            color: #1a202c;
            margin-bottom: 16px;
            font-weight: 600;
        }}
        p {{
            font-size: 16px;
            color: #718096;
            line-height: 1.6;
            margin-bottom: 32px;
        }}
        .session-info {{
            background: #f7fafc;
            border-radius: 8px;
            padding: 12px 16px;
            margin-bottom: 32px;
            font-size: 14px;
            color: #4a5568;
            font-family: monospace;
        }}
        .button {{
            display: inline-block;
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            color: white;
            padding: 14px 32px;
            border-radius: 8px;
            text-decoration: none;
            font-weight: 600;
            font-size: 16px;
            transition: transform 0.2s, box-shadow 0.2s;
            border: none;
            cursor: pointer;
        }}
        .button:hover {{
            transform: translateY(-2px);
            box-shadow: 0 10px 20px rgba(102, 126, 234, 0.4);
        }}
        .button:active {{
            transform: translateY(0);
        }}
        .footer {{
            margin-top: 24px;
            font-size: 14px;
            color: #a0aec0;
        }}
    </style>
</head>
<body>
    <div class='container'>
        <div class='icon'>
            <svg viewBox='0 0 24 24'>
                <polyline points='20 6 9 17 4 12'></polyline>
            </svg>
        </div>
        <h1>Paiement réussi !</h1>
        <p>Merci beaucoup pour votre généreuse donation. Votre contribution nous aide à continuer notre mission.</p>
        {(string.IsNullOrWhiteSpace(sessionId) ? "" : $"<div class='session-info'>Session: {sessionId}</div>")}
        <button class='button' onclick='window.close()'>Fermer cette fenêtre</button>
        <div class='footer'>Vous pouvez revenir à l'application Kayon</div>
    </div>
    <script>
        // Auto-fermeture après 5 secondes si ouvert dans une popup
        if (window.opener) {{
            setTimeout(() => {{
                window.close();
            }}, 5000);
        }}
    </script>
</body>
</html>";
    }

    private string GenerateCancelHtml(string? sessionId)
    {
        return $@"
<!DOCTYPE html>
<html lang='fr'>
<head>
    <meta charset='UTF-8'>
    <meta name='viewport' content='width=device-width, initial-scale=1.0'>
    <title>Paiement annulé - Kayon</title>
    <style>
        * {{
            margin: 0;
            padding: 0;
            box-sizing: border-box;
        }}
        body {{
            font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, Oxygen, Ubuntu, Cantarell, sans-serif;
            background: linear-gradient(135deg, #f093fb 0%, #f5576c 100%);
            min-height: 100vh;
            display: flex;
            align-items: center;
            justify-content: center;
            padding: 20px;
        }}
        .container {{
            background: white;
            border-radius: 16px;
            box-shadow: 0 20px 60px rgba(0, 0, 0, 0.3);
            max-width: 500px;
            width: 100%;
            padding: 48px 32px;
            text-align: center;
            animation: slideUp 0.5s ease-out;
        }}
        @keyframes slideUp {{
            from {{
                opacity: 0;
                transform: translateY(30px);
            }}
            to {{
                opacity: 1;
                transform: translateY(0);
            }}
        }}
        .icon {{
            width: 80px;
            height: 80px;
            margin: 0 auto 24px;
            background: linear-gradient(135deg, #f093fb 0%, #f5576c 100%);
            border-radius: 50%;
            display: flex;
            align-items: center;
            justify-content: center;
            animation: scaleIn 0.5s ease-out 0.2s both;
        }}
        @keyframes scaleIn {{
            from {{
                transform: scale(0);
            }}
            to {{
                transform: scale(1);
            }}
        }}
        .icon svg {{
            width: 48px;
            height: 48px;
            stroke: white;
            stroke-width: 3;
            fill: none;
            stroke-linecap: round;
            stroke-linejoin: round;
        }}
        h1 {{
            font-size: 28px;
            color: #1a202c;
            margin-bottom: 16px;
            font-weight: 600;
        }}
        p {{
            font-size: 16px;
            color: #718096;
            line-height: 1.6;
            margin-bottom: 32px;
        }}
        .session-info {{
            background: #f7fafc;
            border-radius: 8px;
            padding: 12px 16px;
            margin-bottom: 32px;
            font-size: 14px;
            color: #4a5568;
            font-family: monospace;
        }}
        .button {{
            display: inline-block;
            background: linear-gradient(135deg, #f093fb 0%, #f5576c 100%);
            color: white;
            padding: 14px 32px;
            border-radius: 8px;
            text-decoration: none;
            font-weight: 600;
            font-size: 16px;
            transition: transform 0.2s, box-shadow 0.2s;
            border: none;
            cursor: pointer;
        }}
        .button:hover {{
            transform: translateY(-2px);
            box-shadow: 0 10px 20px rgba(240, 147, 251, 0.4);
        }}
        .button:active {{
            transform: translateY(0);
        }}
        .footer {{
            margin-top: 24px;
            font-size: 14px;
            color: #a0aec0;
        }}
    </style>
</head>
<body>
    <div class='container'>
        <div class='icon'>
            <svg viewBox='0 0 24 24'>
                <line x1='18' y1='6' x2='6' y2='18'></line>
                <line x1='6' y1='6' x2='18' y2='18'></line>
            </svg>
        </div>
        <h1>Paiement annulé</h1>
        <p>Vous avez annulé le processus de paiement. Aucun montant n'a été débité. Vous pouvez réessayer quand vous le souhaitez.</p>
        {(string.IsNullOrWhiteSpace(sessionId) ? "" : $"<div class='session-info'>Session: {sessionId}</div>")}
        <button class='button' onclick='window.close()'>Fermer cette fenêtre</button>
        <div class='footer'>Vous pouvez revenir à l'application Kayon</div>
    </div>
    <script>
        // Auto-fermeture après 5 secondes si ouvert dans une popup
        if (window.opener) {{
            setTimeout(() => {{
                window.close();
            }}, 5000);
        }}
    </script>
</body>
</html>";
    }
}
