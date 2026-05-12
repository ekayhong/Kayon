using FluentValidation;
using Kayon.Api.DTOs;

namespace Kayon.Api.Validators;

public class CreateContactDtoValidator : AbstractValidator<CreateContactDto>
{
    public CreateContactDtoValidator()
    {
        RuleFor(x => x.FirstName)
            .NotEmpty()
            .WithMessage("Le prénom est obligatoire");

        RuleFor(x => x.LastName)
            .NotEmpty()
            .WithMessage("Le nom est obligatoire");

        RuleFor(x => x.Email)
            .NotEmpty()
            .WithMessage("L'email est obligatoire")
            .EmailAddress()
            .WithMessage("L'email n'est pas valide");

        RuleFor(x => x.PhoneNumbers)
            .NotEmpty()
            .WithMessage("Au moins un numéro de téléphone est obligatoire")
            .Must(phones => phones.Any(p => !string.IsNullOrWhiteSpace(p)))
            .WithMessage("Au moins un numéro de téléphone valide est obligatoire");
    }
}

public class AddInteractionDtoValidator : AbstractValidator<AddInteractionDto>
{
    public AddInteractionDtoValidator()
    {
        RuleFor(x => x.Type)
            .NotEmpty()
            .WithMessage("Le type d'interaction est obligatoire");

        RuleFor(x => x.Date)
            .NotEmpty()
            .WithMessage("La date est obligatoire");
    }
}
