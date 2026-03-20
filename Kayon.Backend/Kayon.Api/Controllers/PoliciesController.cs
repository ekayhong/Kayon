using Microsoft.AspNetCore.Mvc;

namespace Kayon.Api.Controllers;

/// <summary>
/// Contrôleur pour les politiques publiques (confidentialité, CGU, etc.)
/// Endpoints publics - Pas d'authentification requise
/// Route de base: /api/policies
/// </summary>
[ApiController]
[Route("api/[controller]")]
public class PoliciesController : ControllerBase
{
    private readonly ILogger<PoliciesController> _logger;

    public PoliciesController(ILogger<PoliciesController> logger)
    {
        _logger = logger;
    }

    /// <summary>
    /// Récupère la politique de confidentialité
    /// GET /api/policies/privacy-policy
    /// Public - Pas d'authentification
    /// </summary>
    [HttpGet("privacy-policy")]
    [ProducesResponseType(typeof(PolicyDto), StatusCodes.Status200OK)]
    [ProducesResponseType(StatusCodes.Status404NotFound)]
    public ActionResult<PolicyDto> GetPrivacyPolicy()
    {
        try
        {
            var policy = new PolicyDto
            {
                Title = "Politique de Confidentialité",
                Slug = "privacy-policy",
                Content = GetPrivacyPolicyContent(),
                LastUpdated = new DateTime(2026, 3, 4),
                EffectiveDate = new DateTime(2026, 3, 4),
                Version = "1.0"
            };

            return Ok(policy);
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Erreur lors de la récupération de la politique de confidentialité");
            return StatusCode(500, new { message = "Erreur interne du serveur" });
        }
    }

    /// <summary>
    /// Récupère les conditions d'utilisation (CGU)
    /// GET /api/policies/terms-of-service
    /// Public - Pas d'authentification
    /// </summary>
    [HttpGet("terms-of-service")]
    [ProducesResponseType(typeof(PolicyDto), StatusCodes.Status200OK)]
    public ActionResult<PolicyDto> GetTermsOfService()
    {
        try
        {
            var policy = new PolicyDto
            {
                Title = "Conditions d'Utilisation",
                Slug = "terms-of-service",
                Content = GetTermsOfServiceContent(),
                LastUpdated = new DateTime(2026, 3, 4),
                EffectiveDate = new DateTime(2026, 3, 4),
                Version = "1.0"
            };

            return Ok(policy);
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Erreur lors de la récupération des CGU");
            return StatusCode(500, new { message = "Erreur interne du serveur" });
        }
    }

    /// <summary>
    /// Récupère la politique de cookies
    /// GET /api/policies/cookie-policy
    /// Public - Pas d'authentification
    /// </summary>
    [HttpGet("cookie-policy")]
    [ProducesResponseType(typeof(PolicyDto), StatusCodes.Status200OK)]
    public ActionResult<PolicyDto> GetCookiePolicy()
    {
        try
        {
            var policy = new PolicyDto
            {
                Title = "Politique de Cookies",
                Slug = "cookie-policy",
                Content = GetCookiePolicyContent(),
                LastUpdated = new DateTime(2026, 3, 4),
                EffectiveDate = new DateTime(2026, 3, 4),
                Version = "1.0"
            };

            return Ok(policy);
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Erreur lors de la récupération de la politique de cookies");
            return StatusCode(500, new { message = "Erreur interne du serveur" });
        }
    }

    /// <summary>
    /// Récupère toutes les politiques disponibles
    /// GET /api/policies/all
    /// Public - Pas d'authentification
    /// </summary>
    [HttpGet("all")]
    [ProducesResponseType(typeof(List<PolicySummaryDto>), StatusCodes.Status200OK)]
    public ActionResult<List<PolicySummaryDto>> GetAllPolicies()
    {
        try
        {
            var policies = new List<PolicySummaryDto>
            {
                new()
                {
                    Title = "Politique de Confidentialité",
                    Slug = "privacy-policy",
                    LastUpdated = new DateTime(2026, 3, 4),
                    Version = "1.0"
                },
                new()
                {
                    Title = "Conditions d'Utilisation",
                    Slug = "terms-of-service",
                    LastUpdated = new DateTime(2026, 3, 4),
                    Version = "1.0"
                },
                new()
                {
                    Title = "Politique de Cookies",
                    Slug = "cookie-policy",
                    LastUpdated = new DateTime(2026, 3, 4),
                    Version = "1.0"
                }
            };

            return Ok(policies);
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Erreur lors de la récupération des politiques");
            return StatusCode(500, new { message = "Erreur interne du serveur" });
        }
    }

    private string GetPrivacyPolicyContent()
    {
        return @"
# Politique de Confidentialité

## 1. Responsable du Traitement
**Kayon™** (ci-après « nous », « notre », « nôtre » ou « la Société »)
Adresse : [Votre adresse physique]
Email : privacy@kayon.fr
Téléphone : [Votre numéro]

## 2. Introduction
Nous nous engageons à protéger votre vie privée. Cette Politique de Confidentialité explique comment nous collectons, utilisons, divulguons et sauvegardons vos données.

## 3. Données Collectées

### 3.1 Données Fournies Directement
- **Inscription** : Nom, prénom, email, numéro de téléphone, civilité, adresse postal
- **Authentification** : Email et mot de passe
- **Profil** : Photo de profil, informations supplémentaires volontaires
- **Communications** : Messages, commentaires, signalements

### 3.2 Données Collectées Automatiquement
- **Données de connexion** : Adresse IP, type de navigateur, système d'exploitation
- **Données d'utilisation** : Pages visitées, durée de session, actions effectuées
- **Données de localisation** : GPS (si autorisé par l'utilisateur)
- **Identifiants de dispositif** : Pour les notifications push

### 3.3 Cookies et Technologie Similaire
Nous utilisons des cookies pour :
- Mémoriser vos préférences
- Comprendre comment vous utilisez notre service
- Améliorer votre expérience
- Fins de sécurité

## 4. Base Légale du Traitement

Nous traitons vos données selon :

### 4.1 Consentement (Article 6.1.a RGPD)
- Pour les cookies non-essentiels
- Pour l'envoi de newsletters marketing

### 4.2 Exécution du Contrat (Article 6.1.b RGPD)
- Création et gestion de votre compte
- Fourniture des services
- Paiements (si applicable)

### 4.3 Obligations Légales (Article 6.1.c RGPD)
- Respect des lois fiscales
- Obligation de conservation des logs
- Prévention de la fraude

### 4.4 Intérêts Légitimes (Article 6.1.f RGPD)
- Amélioration des services
- Sécurité des données
- Lutte contre les abus
- Support client

## 5. Finalités du Traitement

Nous utilisons vos données pour :

### 5.1 Essentielles
- Créer et gérer votre compte
- Fournir les services demandés
- Authentification et sécurité
- Service client
- Facturation et paiements

### 5.2 Amélioration des Services
- Analyser l'utilisation
- Développer de nouvelles fonctionnalités
- Personnaliser votre expérience
- Optimiser les performances

### 5.3 Communications
- Confirmations / notifications
- Support client
- Mises à jour importantes
- Offres et promotions (avec consentement)

### 5.4 Conformité Légale
- Respect des obligations légales
- Investigation des violations
- Application de nos conditions

## 6. Destinataires des Données

Vos données peuvent être communiquées à :

### 6.1 Prestataires
- Fournisseurs de cloud (Microsoft Azure, MongoDB)
- Prestataires de paiement
- Service d'authentification
- Fournisseurs d'email
- Prestataires d'analyse (si applicable)

### 6.2 Autorités Légales
- Si exigé par la loi
- Pour protéger nos droits
- En cas d'enquête judiciaire

### 6.3 Transferts
Nous sommes basé en France/UE. Si nous transférons des données hors UE, nous utilisons :
- Décisions d'adéquation de la Commission
- Clauses de protection standard

## 7. Durée de Conservation

| Type de Données | Durée |
|---|---|
| Compte utilisateur (actif) | Durée du compte + 6 mois |
| Compte utilisateur (supprimé) | 30 jours (délai de révocation) |
| Logs d'authentification | 12 mois |
| Données de paiement | 7 ans (obligation légale France) |
| Données de support | 3 ans |
| Cookies | Selon configuration (1 an max) |

## 8. Vos Droits (RGPD - Articles 15-23)

### 8.1 Droit d'Accès (Article 15)
Vous pouvez demander accès à vos données traitées.

### 8.2 Droit de Rectification (Article 16)
Vous pouvez corriger vos données inexactes.

### 8.3 Droit à l'Effacement (Article 17)
Vous pouvez demander la suppression de vos données (« droit à l'oubli »), sauf obligation légale.

### 8.4 Droit à la Limitation (Article 18)
Vous pouvez demander la limitation du traitement.

### 8.5 Droit à la Portabilité (Article 20)
Vous pouvez exporter vos données dans un format structuré et portable.

### 8.6 Droit d'Opposition (Article 21)
Vous pouvez vous opposer au traitement, notamment à des fins de marketing.

### 8.7 Droit de ne pas être soumis (Article 22)
Vous pouvez refuser une décision automatisée.

## 9. Comment Exercer Vos Droits

Pour exercer vos droits, contactez-nous :
- **Email** : privacy@kayon.fr
- **Formulaire** : Via votre compte
- **Courrier** : [Votre adresse]

Délai de réponse : 30 jours (extensible à 60 jours).

## 10. Sécurité des Données

Nous implémentons :
- Chiffrement TLS/SSL
- Chiffrement des données sensibles
- Authentification multi-facteurs
- Contrôles d'accès stricts
- Audit des logs
- Processus sécurisé de suppression

Cependant, aucune transmission n'est 100% sécurisée.

## 11. Données Sensibles

### 11.1 Nous ne collectons pas
- Données biométriques
- Données de santé
- Données de géolocalisation précises
- Données politiques/religieuses
- Données sur les infractions pénales

### 11.2 Si applicables
Elles nécessitent votre consentement explicite.

## 12. Enfants

Notre service n'est pas destiné aux enfants < 13 ans. Si nous découvrons qu'un enfant < 13 ans nous a fourni des données, nous supprimons immédiatement ses informations.

## 13. Cookies

### 13.1 Types de Cookies Utilisés
- **Essentiels** : Authentification, sécurité (sans consentement)
- **Fonctionnels** : Préférences, langue (avec consentement)
- **Analytiques** : Amélioration service (avec consentement)
- **Marketing** : Publicités personnalisées (avec consentement)

### 13.2 Gestion des Cookies
Vous pouvez refuser/accepter les cookies via :
- Banneau de consentement
- Paramètres de votre navigateur
- Notre centre de préférences

## 14. Plainti Auprès d'une Autorité

Si vous avez des réclamations, vous pouvez vous adresser à :
- **CNIL (France)** : www.cnil.fr
- **Autorité de données de votre pays**

## 15. Modifications de Cette Politique

Nous pouvons modifier cette politique. Les modifications importantes seront notifiées par email.

**Dernière mise à jour** : 4 mars 2026
**Version** : 1.0

---

Pour toute question, contactez-nous : privacy@kayon.fr
";
    }

    private string GetTermsOfServiceContent()
    {
        return @"
# Conditions d'Utilisation

## 1. Acceptation des Conditions

En accédant à Kayon™ (le « Service »), vous acceptez d'être lié par ces Conditions. Si vous n'acceptez pas, ne pas utiliser le Service.

## 2. Licence d'Utilisation

Nous vous accordons une licence non-exclusive, non-transférable, révocable pour :
- Accéder au Service
- Utiliser les fonctionnalités à titre personnel
- Selon ces Conditions

## 3. Restrictions

Vous ne devez pas :
- Copier, modifier ou créer des versions dérivées
- Vendre, louer ou exploiter commercialement
- Utiliser à fins concurrentes
- Obtenir d'accès non-autorisé
- Transmettre des logiciels malveillants
- Spam, harcèlement, diffamation
- Violer les droits d'autrui

## 4. Contenu Utilisateur

### 4.1 Propriété
Le contenu que vous créez reste votre propriété.

### 4.2 Licence
Vous nous accordez une licence pour utiliser, modifier, afficher votre contenu pour fournir le Service.

### 4.3 Responsabilité
Vous êtes responsable de tout contenu que vous publiez.

## 5. Propriété Intellectuelle

Kayon™, logos, designs sont protégés par copyright et marques déposées. Tous droits réservés.

## 6. Limitation de Responsabilité

### 6.1 Services « Tel Quel »
Fourni sans garanties (sauf exigences légales).

### 6.2 Limitation de Dommages
Nous ne sommes pas responsables des :
- Dommages indirects, consécutifs, punitifs
- Perte de profits, données, revenus

Responsabilité maximale : Montant payé 12 derniers mois (€0 si service gratuit).

## 7. Garanties et Exonérations

SAUF SI INTERDIT PAR LA LOI, NOUS EXCLUONS :
- Garanties commerciales
- Garantie de conformité à un usage particulier
- Garantie de non-violation

## 8. Indemnisation

Vous nous indemnirez contre les réclamations résultant de :
- Votre violation des Conditions
- Votre contenu
- Activité sur le Service

## 9. Fonctionnement du Service

Nous pouvons :
- Modifier le Service
- Effectuer maintenance (avec notification si possible)
- Arrêter des fonctionnalités

## 10. Résiliation

### 10.1 Par Vous
Vous pouvez supprimer votre compte à tout moment.

### 10.2 Par Nous
Nous pouvons suspendre/terminer pour :
- Violation des Conditions
- Activité légalement problématique
- Inactivité prolongée
- Raisons de sécurité

## 11. Contenu Tiers

Liens externes, services ne sont pas sous notre contrôle. Pas de responsabilité pour leur contenu.

## 12. Droit Applicable

Ces Conditions sont régies par les lois de France.

## 13. Intégralité

Ces Conditions constituent l'accord complet.

**Dernière mise à jour** : 4 mars 2026
";
    }

    private string GetCookiePolicyContent()
    {
        return @"
# Politique de Cookies

## 1. Qu'est-ce qu'un Cookie?

Un cookie est un petit fichier texte stocké sur votre appareil lors de votre visite du Service.

## 2. Cookies Utilisés

### 2.1 Cookies Essentiels (Aucun consentement requis)
| Cookie | Durée | Finalité |
|--------|-------|----------|
| session_id | Session | Authentification |
| csrf_token | Session | Protection CSRF |
| locale | 1 an | Langue préférée |

### 2.2 Cookies Fonctionnels (Consentement requis)
| Cookie | Durée | Finalité |
|--------|-------|----------|
| preferences | 1 an | Préférences utilisateur |
| theme | 1 an | Thème (sombre/clair) |

### 2.3 Cookies Analytiques (Consentement requis)
| Provider | Finalité | Lien |
|----------|----------|------|
| Google Analytics | Analyser l'utilisation | Link vers GA |
| Sentry | Rapports d'erreur | Link vers Sentry |

### 2.4 Cookies Marketing (Consentement requis)
Non utilisés actuellement.

## 3. Contrôle des Cookies

### 3.1 Navigateur
- Chrome : Settings → Privacy → Cookies
- Firefox : Preferences → Privacy → Cookies
- Safari : Preferences → Privacy

### 3.2 Refus Global
Tools.cookiebot.com, optout.aboutads.info

## 4. Modification

Ces politiques peuvent changer. Consultez régulièrement.

**Dernière mise à jour** : 4 mars 2026
";
    }
}

public class PolicyDto
{
    public string Title { get; set; } = string.Empty;
    public string Slug { get; set; } = string.Empty;
    public string Content { get; set; } = string.Empty;
    public DateTime LastUpdated { get; set; }
    public DateTime EffectiveDate { get; set; }
    public string Version { get; set; } = string.Empty;
}

public class PolicySummaryDto
{
    public string Title { get; set; } = string.Empty;
    public string Slug { get; set; } = string.Empty;
    public DateTime LastUpdated { get; set; }
    public string Version { get; set; } = string.Empty;
}
