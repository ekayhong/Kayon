using FluentValidation;
using Kayon.Documents.Api.DTOs;

namespace Kayon.Documents.Api.Validators;

/// <summary>
/// Validateur pour GenerateDocumentRequest
/// </summary>
public class GenerateDocumentRequestValidator : AbstractValidator<GenerateDocumentRequest>
{
    public GenerateDocumentRequestValidator()
    {
        RuleFor(x => x.TemplateId)
            .NotEmpty()
            .WithMessage("Template ID is required");

        RuleFor(x => x.Data)
            .NotNull()
            .WithMessage("Data is required");

        RuleFor(x => x.OutputFileName)
            .MaximumLength(255)
            .WithMessage("Output file name cannot exceed 255 characters");
    }
}

/// <summary>
/// Validateur pour CreateTemplateRequest
/// </summary>
public class CreateTemplateRequestValidator : AbstractValidator<CreateTemplateRequest>
{
    public CreateTemplateRequestValidator()
    {
        RuleFor(x => x.Name)
            .NotEmpty()
            .WithMessage("Template name is required")
            .MaximumLength(200)
            .WithMessage("Template name cannot exceed 200 characters");

        RuleFor(x => x.Type)
            .NotEmpty()
            .WithMessage("Template type is required");

        RuleFor(x => x.Category)
            .IsInEnum()
            .WithMessage("Invalid template category");

        RuleFor(x => x.Variables)
            .NotNull()
            .WithMessage("Variables list is required");

        RuleForEach(x => x.Variables)
            .ChildRules(variable =>
            {
                variable.RuleFor(v => v.Name)
                    .NotEmpty()
                    .WithMessage("Variable name is required");

                variable.RuleFor(v => v.Type)
                    .IsInEnum()
                    .WithMessage("Invalid variable type");
            });
    }
}

/// <summary>
/// Validateur pour UpdateTemplateRequest
/// </summary>
public class UpdateTemplateRequestValidator : AbstractValidator<UpdateTemplateRequest>
{
    public UpdateTemplateRequestValidator()
    {
        RuleFor(x => x.Name)
            .NotEmpty()
            .WithMessage("Template name is required")
            .MaximumLength(200)
            .WithMessage("Template name cannot exceed 200 characters");

        RuleFor(x => x.Type)
            .NotEmpty()
            .WithMessage("Template type is required");

        RuleFor(x => x.Category)
            .IsInEnum()
            .WithMessage("Invalid template category");
    }
}
