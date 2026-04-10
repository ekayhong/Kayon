using FluentValidation;
using Kayon.Api.Localization;

namespace Kayon.Api.Validators;

/// <summary>
/// Classe de base pour les validateurs avec support de localisation
/// </summary>
public abstract class LocalizedValidator<T> : AbstractValidator<T>
{
    protected readonly ILocalizationService LocalizationService;

    protected LocalizedValidator(ILocalizationService localizationService)
    {
        LocalizationService = localizationService;
    }

    /// <summary>
    /// Obtient un message traduit
    /// </summary>
    protected Func<ValidationContext<T>, string> Localize(string key)
    {
        return _ => LocalizationService.GetMessage(key);
    }
}
