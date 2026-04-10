using Kayon.Api.Models;
using Kayon.Api.Configurations;
using Microsoft.Extensions.Options;

namespace Kayon.Api.Services;

public interface IDemembrementCalculator
{
    Task ApplyValuationAsync(Property property, DateTime? valuationDate = null, CancellationToken cancellationToken = default);
}

public class DemembrementCalculator : IDemembrementCalculator
{
    private readonly IDemembrementBaremeProvider _baremeProvider;

    public DemembrementCalculator(IDemembrementBaremeProvider baremeProvider)
    {
        _baremeProvider = baremeProvider;
    }

    public async Task ApplyValuationAsync(Property property, DateTime? valuationDate = null, CancellationToken cancellationToken = default)
    {
        if (property is null)
        {
            return;
        }

        if (!IsDemembrementTransaction(property.TransactionType))
        {
            property.Demembrement = null;
            return;
        }

        var demembrement = property.Demembrement;
        if (demembrement is null)
        {
            return;
        }

        var referenceDate = (valuationDate ?? DateTime.UtcNow).Date;

        var fullOwnershipValue =
            demembrement.FullOwnershipValue
            ?? property.NetSellerPrice
            ?? property.AgencyFeesIncludedPrice;

        if (fullOwnershipValue.HasValue && fullOwnershipValue.Value >= 0)
        {
            demembrement.FullOwnershipValue = RoundMoney(fullOwnershipValue.Value);
        }

        var bareme = await _baremeProvider.GetActiveBaremeAsync(property.AgencyId, cancellationToken);

        var usufructPercentage = NormalizePercentage(demembrement.UsufructPercentage);
        var bareOwnershipPercentage = NormalizePercentage(demembrement.BareOwnershipPercentage);

        if (demembrement.UseAutomaticBareme)
        {
            if (!usufructPercentage.HasValue && !bareOwnershipPercentage.HasValue)
            {
                usufructPercentage = EstimateUsufructPercentage(property.TransactionType, demembrement, referenceDate, bareme);
            }
        }

        if (usufructPercentage.HasValue && !bareOwnershipPercentage.HasValue)
        {
            bareOwnershipPercentage = 100m - usufructPercentage.Value;
        }

        if (!usufructPercentage.HasValue && bareOwnershipPercentage.HasValue)
        {
            usufructPercentage = 100m - bareOwnershipPercentage.Value;
        }

        if (usufructPercentage.HasValue && bareOwnershipPercentage.HasValue)
        {
            var sum = usufructPercentage.Value + bareOwnershipPercentage.Value;
            if (sum != 100m)
            {
                // Keep entered bare ownership percentage and rebalance usufruct.
                usufructPercentage = 100m - bareOwnershipPercentage.Value;
            }
        }

        demembrement.UsufructPercentage = usufructPercentage;
        demembrement.BareOwnershipPercentage = bareOwnershipPercentage;

        if (demembrement.FullOwnershipValue.HasValue)
        {
            var baseValue = demembrement.FullOwnershipValue.Value;

            if (usufructPercentage.HasValue)
            {
                demembrement.UsufructValue = RoundMoney(baseValue * usufructPercentage.Value / 100m);
            }

            if (bareOwnershipPercentage.HasValue)
            {
                demembrement.BareOwnershipValue = RoundMoney(baseValue * bareOwnershipPercentage.Value / 100m);
            }
        }
    }

    private static bool IsDemembrementTransaction(TransactionType transactionType)
    {
        return transactionType is TransactionType.LifeAnnuity
            or TransactionType.BareOwnership
            or TransactionType.UsufructSale;
    }

    private static decimal? EstimateUsufructPercentage(
        TransactionType transactionType,
        DemembrementDetails demembrement,
        DateTime referenceDate,
        DemembrementBaremeSettings bareme)
    {
        if (demembrement.UsufructType == UsufructType.FixedTerm && demembrement.UsufructEndDate.HasValue)
        {
            var years = Math.Max(0, (demembrement.UsufructEndDate.Value.Date - referenceDate).TotalDays / 365.25);
            var yearsInt = (int)Math.Ceiling(years);
            var bracket = bareme.FixedTermUsufructByYears
                .OrderBy(b => b.MaxYears)
                .FirstOrDefault(b => yearsInt <= b.MaxYears);

            if (bracket is not null)
            {
                return NormalizePercentage(bracket.UsufructPercentage);
            }
        }

        if (demembrement.UsufructType == UsufructType.Life && demembrement.UsufructHolderBirthDate.HasValue)
        {
            var age = GetAge(demembrement.UsufructHolderBirthDate.Value.Date, referenceDate);

            var bracket = bareme.LifeUsufructByAge
                .OrderBy(b => b.MaxAge)
                .FirstOrDefault(b => age <= b.MaxAge);

            if (bracket is not null)
            {
                return NormalizePercentage(bracket.UsufructPercentage);
            }
        }

        // Safe default when no configured bracket matches.
        return transactionType == TransactionType.UsufructSale
            ? NormalizePercentage(bareme.DefaultUsufructPercentage ?? 50m)
            : null;
    }

    private static int GetAge(DateTime birthDate, DateTime referenceDate)
    {
        var age = referenceDate.Year - birthDate.Year;
        if (birthDate.Date > referenceDate.AddYears(-age))
        {
            age--;
        }

        return Math.Max(age, 0);
    }

    private static decimal? NormalizePercentage(decimal? value)
    {
        if (!value.HasValue)
        {
            return null;
        }

        var clamped = Math.Clamp(value.Value, 0m, 100m);
        return Math.Round(clamped, 2, MidpointRounding.AwayFromZero);
    }

    private static decimal RoundMoney(decimal value)
    {
        return Math.Round(value, 2, MidpointRounding.AwayFromZero);
    }
}
