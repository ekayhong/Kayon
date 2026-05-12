using System.Collections.Generic;
using Kayon.Api.Models;
using Kayon.Api.Services;
using Xunit;

namespace Kayon.Api.Tests;

public class PropertyMatchingServiceTests
{
    [Fact]
    public void CountPotentialMatches_ReturnsOnlyMatchingContacts()
    {
        var property = BuildProperty();
        var matchingContact = BuildBuyerContact();
        var tenantContact = BuildTenantContact();

        var count = PropertyMatchingService.CountPotentialMatches(property, new[] { matchingContact, tenantContact });

        Assert.Equal(1, count);
    }

    [Fact]
    public void Evaluate_ReturnsWarningsAndPartialScore_WhenBudgetIsSlightlyOutsideRange()
    {
        var property = BuildProperty();
        property.AgencyFeesIncludedPrice = 410_000m;

        var contact = BuildBuyerContact();
        contact.BuyerProfile!.BudgetMax = 400_000d;

        var result = PropertyMatchingService.Evaluate(property, contact);

        Assert.True(result.IsMatch);
        Assert.True(result.Score < 100d);
        Assert.NotEmpty(result.Warnings);
    }

    [Fact]
    public void Evaluate_ReturnsNoMatch_WhenRoleIsIncompatible()
    {
        var property = BuildRentalProperty();
        var contact = BuildBuyerContact();

        var result = PropertyMatchingService.Evaluate(property, contact);

        Assert.False(result.IsMatch);
        Assert.Equal(0d, result.Score);
    }

    private static Property BuildProperty()
    {
        return new Property
        {
            AgencyId = "507f1f77bcf86cd799439011",
            PropertyType = PropertyType.Apartment,
            TransactionType = TransactionType.Sale,
            Status = PropertyStatus.Available,
            Title = "Appartement test",
            AgencyFeesIncludedPrice = 395_000m,
            LivingArea = 68d,
            RoomsCount = 3,
            BedroomsCount = 2,
            PublicTown = "Lyon",
            PublicPostalCode = "69006",
            Address = new Address
            {
                City = "Lyon",
                PostalCode = "69006",
                District = "6ème"
            },
            ParkingsCount = 1,
            TerraceCount = 1
        };
    }

    private static Property BuildRentalProperty()
    {
        var property = BuildProperty();
        property.TransactionType = TransactionType.Rental;
        property.MonthlyRent = 1_250m;
        property.AgencyFeesIncludedPrice = null;
        return property;
    }

    private static Contact BuildBuyerContact()
    {
        return new Contact
        {
            AgencyId = "507f1f77bcf86cd799439011",
            Roles = new List<ContactType> { ContactType.Buyer },
            LastName = "Martin",
            BuyerProfile = new BuyerProfile
            {
                BudgetMin = 350_000d,
                BudgetMax = 400_000d,
                PropertyTypesWanted = new List<string> { nameof(PropertyType.Apartment) },
                PreferredCities = new List<string> { "Lyon" },
                PreferredPostalCodes = new List<string> { "69006" },
                MinRooms = 2,
                MaxRooms = 4,
                MinLivingArea = 60d,
                MaxLivingArea = 80d,
                ParkingRequired = true,
                TerraceRequired = true
            }
        };
    }

    private static Contact BuildTenantContact()
    {
        return new Contact
        {
            AgencyId = "507f1f77bcf86cd799439011",
            Roles = new List<ContactType> { ContactType.Tenant },
            LastName = "Dupont",
            TenantProfile = new TenantProfile
            {
                MonthlyCapacity = 1_400d
            }
        };
    }
}