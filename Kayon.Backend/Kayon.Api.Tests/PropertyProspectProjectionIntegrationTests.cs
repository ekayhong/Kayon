using System;
using System.Collections.Generic;
using System.Threading;
using System.Threading.Tasks;
using Kayon.Api.Localization;
using Kayon.Api.Models;
using Kayon.Api.Services;
using Microsoft.Extensions.Logging.Abstractions;
using Mongo2Go;
using MongoDB.Bson;
using MongoDB.Driver;
using Xunit;

namespace Kayon.Api.Tests;

public class PropertyProspectProjectionIntegrationTests
{
    [Fact]
    public async Task CreateContact_RecomputesProjection_ForAgencyProperties()
    {
        await using var harness = await ProjectionHarness.CreateAsync();

        var property = await harness.CreatePropertyAsync();

        var projectionBefore = await harness.GetProjectionAsync(property.Id);
        Assert.NotNull(projectionBefore);
        Assert.Equal(0, projectionBefore!.PotentialProspectsCount);

        await harness.CreateMatchingBuyerContactAsync();

        var projectionAfter = await harness.GetProjectionAsync(property.Id);
        Assert.NotNull(projectionAfter);
        Assert.Equal(1, projectionAfter!.PotentialProspectsCount);
    }

    [Fact]
    public async Task UpdateContact_RecomputesProjection_WhenContactStopsMatching()
    {
        await using var harness = await ProjectionHarness.CreateAsync();

        var property = await harness.CreatePropertyAsync();
        var contact = await harness.CreateMatchingBuyerContactAsync();

        var before = await harness.GetProjectionAsync(property.Id);
        Assert.NotNull(before);
        Assert.Equal(1, before!.PotentialProspectsCount);

        var updatedContact = harness.BuildUpdatedNonMatchingContact(contact);
        var updated = await harness.ContactService.UpdateAsync(contact.Id, updatedContact);

        Assert.True(updated);

        var after = await harness.GetProjectionAsync(property.Id);
        Assert.NotNull(after);
        Assert.Equal(0, after!.PotentialProspectsCount);
    }

    [Fact]
    public async Task DeleteContact_RecomputesProjection_ForAgencyProperties()
    {
        await using var harness = await ProjectionHarness.CreateAsync();

        var property = await harness.CreatePropertyAsync();
        var contact = await harness.CreateMatchingBuyerContactAsync();

        var before = await harness.GetProjectionAsync(property.Id);
        Assert.NotNull(before);
        Assert.Equal(1, before!.PotentialProspectsCount);

        var deleted = await harness.ContactService.DeleteAsync(contact.Id);

        Assert.True(deleted);

        var after = await harness.GetProjectionAsync(property.Id);
        Assert.NotNull(after);
        Assert.Equal(0, after!.PotentialProspectsCount);
    }

    [Fact]
    public async Task CreateProperty_CreatesProjection_WithCurrentAgencyMatches()
    {
        await using var harness = await ProjectionHarness.CreateAsync();

        await harness.CreateMatchingBuyerContactAsync();

        var property = await harness.CreatePropertyAsync();

        var projection = await harness.GetProjectionAsync(property.Id);
        Assert.NotNull(projection);
        Assert.Equal(1, projection!.PotentialProspectsCount);
    }

    [Fact]
    public async Task UpdateProperty_RecomputesProjection_WhenCriteriaNoLongerMatch()
    {
        await using var harness = await ProjectionHarness.CreateAsync();

        var property = await harness.CreatePropertyAsync();
        await harness.CreateMatchingBuyerContactAsync();

        var before = await harness.GetProjectionAsync(property.Id);
        Assert.NotNull(before);
        Assert.Equal(1, before!.PotentialProspectsCount);

        var updatedProperty = harness.BuildUpdatedNonMatchingProperty(property);
        var updated = await harness.PropertyService.UpdateAsync(property.Id, updatedProperty);

        Assert.True(updated);

        var after = await harness.GetProjectionAsync(property.Id);
        Assert.NotNull(after);
        Assert.Equal(0, after!.PotentialProspectsCount);
    }

    [Fact]
    public async Task DeleteProperty_RemovesProjectionRow()
    {
        await using var harness = await ProjectionHarness.CreateAsync();

        var property = await harness.CreatePropertyAsync();
        await harness.CreateMatchingBuyerContactAsync();

        var before = await harness.GetProjectionAsync(property.Id);
        Assert.NotNull(before);

        var deleted = await harness.PropertyService.DeleteAsync(property.Id);

        Assert.True(deleted);

        var after = await harness.GetProjectionAsync(property.Id);
        Assert.Null(after);
    }

    private sealed class ProjectionHarness : IAsyncDisposable
    {
        public const string AgencyId = "507f1f77bcf86cd799439011";

        private readonly MongoDbRunner _runner;
        private readonly IMongoClient _client;

        private readonly IMongoCollection<Agency> _agencies;
        private readonly IMongoCollection<PropertyProspectReadModel> _readModels;

        public IMongoDatabase Database { get; }
        public ContactService ContactService { get; }
        public PropertyService PropertyService { get; }

        private ProjectionHarness(MongoDbRunner runner)
        {
            _runner = runner;
            _client = new MongoClient(runner.ConnectionString);
            Database = _client.GetDatabase($"kayon-tests-{ObjectId.GenerateNewId()}");

            _agencies = Database.GetCollection<Agency>("agencies");
            _readModels = Database.GetCollection<PropertyProspectReadModel>("propertyProspectReadModels");

            var sequenceService = new SequenceService(Database, NullLogger<SequenceService>.Instance);
            var localizationService = new LocalizationService();
            var demembrementCalculator = new NoOpDemembrementCalculator();
            var prospectCounter = new PropertyProspectCounter(Database, NullLogger<PropertyProspectCounter>.Instance);

            ContactService = new ContactService(
                Database,
                sequenceService,
                prospectCounter,
                NullLogger<ContactService>.Instance);

            PropertyService = new PropertyService(
                Database,
                sequenceService,
                demembrementCalculator,
                localizationService,
                prospectCounter,
                NullLogger<PropertyService>.Instance);
        }

        public static async Task<ProjectionHarness> CreateAsync()
        {
            var runner = MongoDbRunner.Start(singleNodeReplSet: true);
            var harness = new ProjectionHarness(runner);
            await harness.SeedAgencyAsync();
            return harness;
        }

        public async Task<Property> CreatePropertyAsync()
        {
            var property = new Property
            {
                AgencyId = AgencyId,
                Title = "Appartement projection",
                PropertyType = PropertyType.Apartment,
                TransactionType = TransactionType.Sale,
                Status = PropertyStatus.Available,
                CreatedBy = "507f1f77bcf86cd799439098",
                NegotiatorUserId = "507f1f77bcf86cd799439099",
                PropertyCode = $"P-{Guid.NewGuid():N}"[..12],
                AgencyFeesIncludedPrice = 350_000m,
                NetSellerPrice = 330_000m,
                TotalArea = 95,
                LivingArea = 85,
                RoomsCount = 4,
                BedroomsCount = 3,
                ParkingsCount = 1,
                TerraceCount = 1,
                GardenArea = 50,
                PublicTown = "Paris",
                PublicPostalCode = "75001",
                Address = new Address
                {
                    Street = "1 rue de Test",
                    City = "Paris",
                    PostalCode = "75001",
                    Country = "France",
                    District = "1er"
                }
            };

            return await PropertyService.CreateAsync(property);
        }

        public async Task<Contact> CreateMatchingBuyerContactAsync()
        {
            var contact = new Contact
            {
                AgencyId = AgencyId,
                LastName = "Acheteur",
                ContactCode = $"C-{Guid.NewGuid():N}"[..12],
                Roles = new List<ContactType> { ContactType.Buyer },
                BuyerProfile = new BuyerProfile
                {
                    TransactionTypesWanted = new List<TransactionType> { TransactionType.Sale },
                    PropertyTypesWanted = new List<string> { nameof(PropertyType.Apartment) },
                    BudgetMin = 300_000,
                    BudgetMax = 400_000,
                    MinLivingArea = 80,
                    MaxLivingArea = 100,
                    MinRooms = 3,
                    MaxRooms = 5,
                    MinBedrooms = 2,
                    MaxBedrooms = 4,
                    PreferredCities = new List<string> { "Paris" },
                    PreferredPostalCodes = new List<string> { "75001" },
                    ParkingRequired = true,
                    TerraceRequired = true,
                    GardenRequired = true
                }
            };

            return await ContactService.CreateAsync(contact);
        }

        public Contact BuildUpdatedNonMatchingContact(Contact existing)
        {
            return new Contact
            {
                Id = existing.Id,
                AgencyId = existing.AgencyId,
                LastName = existing.LastName,
                ContactCode = existing.ContactCode,
                CreatedBy = existing.CreatedBy,
                Roles = new List<ContactType> { ContactType.Tenant },
                BuyerProfile = null,
                TenantProfile = new TenantProfile { MonthlyCapacity = 1000 }
            };
        }

        public Property BuildUpdatedNonMatchingProperty(Property existing)
        {
            return new Property
            {
                Id = existing.Id,
                AgencyId = existing.AgencyId,
                Title = existing.Title,
                PropertyCode = existing.PropertyCode,
                Status = existing.Status,
                CreatedBy = existing.CreatedBy,
                NegotiatorUserId = existing.NegotiatorUserId,
                PropertyType = existing.PropertyType,
                TransactionType = existing.TransactionType,
                AgencyFeesIncludedPrice = 1_800_000m,
                NetSellerPrice = 1_700_000m,
                TotalArea = 20,
                LivingArea = 20,
                RoomsCount = 1,
                BedroomsCount = 0,
                ParkingsCount = 0,
                TerraceCount = 0,
                GardenArea = 0,
                PublicTown = "Lille",
                PublicPostalCode = "59000",
                Address = new Address
                {
                    Street = "2 rue de Rupture",
                    City = "Lille",
                    PostalCode = "59000",
                    Country = "France"
                }
            };
        }

        public async Task<PropertyProspectReadModel?> GetProjectionAsync(string propertyId)
        {
            return await _readModels.Find(r => r.PropertyId == propertyId).FirstOrDefaultAsync();
        }

        private async Task SeedAgencyAsync()
        {
            var agency = new Agency
            {
                Id = AgencyId,
                Code = "TST1",
                LegalName = "Agence Test"
            };

            await _agencies.InsertOneAsync(agency);
        }

        public async ValueTask DisposeAsync()
        {
            await _client.DropDatabaseAsync(Database.DatabaseNamespace.DatabaseName);
            _runner.Dispose();
        }
    }

    private sealed class NoOpDemembrementCalculator : IDemembrementCalculator
    {
        public Task ApplyValuationAsync(Property property, DateTime? valuationDate = null, CancellationToken cancellationToken = default)
        {
            return Task.CompletedTask;
        }
    }
}
