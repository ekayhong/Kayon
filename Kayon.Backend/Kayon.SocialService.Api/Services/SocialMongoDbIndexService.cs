using Kayon.SocialService.Api.Configurations;
using Kayon.SocialService.Api.Models;
using MongoDB.Driver;

namespace Kayon.SocialService.Api.Services;

public static class SocialMongoDbIndexService
{
    public static async Task CreateIndicesAsync(IMongoDatabase database)
    {
        await CreateSocialConnectionIndicesAsync(database);
        await CreateSocialPostTemplateIndicesAsync(database);
        await CreateSocialPostPlanIndicesAsync(database);
        await CreateSocialCampaignIndicesAsync(database);
        await CreateSocialAnalyticsIndicesAsync(database);
    }

    private static async Task CreateSocialConnectionIndicesAsync(IMongoDatabase database)
    {
        var collection = database.GetCollection<SocialConnection>(SocialMongoCollections.SocialConnections);

        await collection.Indexes.CreateOneAsync(new CreateIndexModel<SocialConnection>(
            Builders<SocialConnection>.IndexKeys.Ascending(x => x.AgencyId),
            new CreateIndexOptions { Name = "idx_social_connection_agency" }));

        await collection.Indexes.CreateOneAsync(new CreateIndexModel<SocialConnection>(
            Builders<SocialConnection>.IndexKeys
                .Ascending(x => x.AgencyId)
                .Ascending(x => x.Platform)
                .Ascending(x => x.IsActive),
            new CreateIndexOptions { Name = "idx_social_connection_agency_platform_active" }));

        await collection.Indexes.CreateOneAsync(new CreateIndexModel<SocialConnection>(
            Builders<SocialConnection>.IndexKeys
                .Ascending(x => x.AgencyId)
                .Ascending(x => x.Platform)
                .Ascending(x => x.ProfileId),
            new CreateIndexOptions { Name = "ux_social_connection_agency_platform_profile", Unique = true }));
    }

    private static async Task CreateSocialPostTemplateIndicesAsync(IMongoDatabase database)
    {
        var collection = database.GetCollection<SocialPostTemplate>(SocialMongoCollections.SocialPostTemplates);

        await collection.Indexes.CreateOneAsync(new CreateIndexModel<SocialPostTemplate>(
            Builders<SocialPostTemplate>.IndexKeys.Ascending(x => x.Name),
            new CreateIndexOptions { Name = "idx_social_template_name" }));

        await collection.Indexes.CreateOneAsync(new CreateIndexModel<SocialPostTemplate>(
            Builders<SocialPostTemplate>.IndexKeys.Ascending(x => x.Type),
            new CreateIndexOptions { Name = "idx_social_template_type" }));

        await collection.Indexes.CreateOneAsync(new CreateIndexModel<SocialPostTemplate>(
            Builders<SocialPostTemplate>.IndexKeys.Ascending(x => x.Platforms),
            new CreateIndexOptions { Name = "idx_social_template_platforms" }));
    }

    private static async Task CreateSocialPostPlanIndicesAsync(IMongoDatabase database)
    {
        var collection = database.GetCollection<SocialPostPlan>(SocialMongoCollections.SocialPostPlans);

        await collection.Indexes.CreateOneAsync(new CreateIndexModel<SocialPostPlan>(
            Builders<SocialPostPlan>.IndexKeys
                .Ascending(x => x.AgencyId)
                .Ascending(x => x.Status)
                .Descending(x => x.ScheduledAt),
            new CreateIndexOptions { Name = "idx_social_plan_agency_status_scheduledAt" }));

        await collection.Indexes.CreateOneAsync(new CreateIndexModel<SocialPostPlan>(
            Builders<SocialPostPlan>.IndexKeys
                .Ascending(x => x.PropertyId)
                .Descending(x => x.ScheduledAt),
            new CreateIndexOptions { Name = "idx_social_plan_property_scheduledAt" }));

        await collection.Indexes.CreateOneAsync(new CreateIndexModel<SocialPostPlan>(
            Builders<SocialPostPlan>.IndexKeys.Ascending(x => x.TemplateId),
            new CreateIndexOptions { Name = "idx_social_plan_template" }));

        await collection.Indexes.CreateOneAsync(new CreateIndexModel<SocialPostPlan>(
            Builders<SocialPostPlan>.IndexKeys.Ascending(x => x.CampaignId),
            new CreateIndexOptions { Name = "idx_social_plan_campaign" }));
    }

    private static async Task CreateSocialCampaignIndicesAsync(IMongoDatabase database)
    {
        var collection = database.GetCollection<SocialCampaign>(SocialMongoCollections.SocialCampaigns);

        await collection.Indexes.CreateOneAsync(new CreateIndexModel<SocialCampaign>(
            Builders<SocialCampaign>.IndexKeys
                .Ascending(x => x.AgencyId)
                .Ascending(x => x.Status)
                .Descending(x => x.UpdatedAt),
            new CreateIndexOptions { Name = "idx_social_campaign_agency_status_updatedAt" }));

        await collection.Indexes.CreateOneAsync(new CreateIndexModel<SocialCampaign>(
            Builders<SocialCampaign>.IndexKeys.Ascending(x => x.TemplateId),
            new CreateIndexOptions { Name = "idx_social_campaign_template" }));

        await collection.Indexes.CreateOneAsync(new CreateIndexModel<SocialCampaign>(
            Builders<SocialCampaign>.IndexKeys.Ascending(x => x.PostPlanIds),
            new CreateIndexOptions { Name = "idx_social_campaign_postPlanIds" }));
    }

    private static async Task CreateSocialAnalyticsIndicesAsync(IMongoDatabase database)
    {
        var collection = database.GetCollection<SocialAnalytics>(SocialMongoCollections.SocialAnalytics);

        await collection.Indexes.CreateOneAsync(new CreateIndexModel<SocialAnalytics>(
            Builders<SocialAnalytics>.IndexKeys.Ascending(x => x.PostItemId),
            new CreateIndexOptions { Name = "ux_social_analytics_postItem", Unique = true }));

        await collection.Indexes.CreateOneAsync(new CreateIndexModel<SocialAnalytics>(
            Builders<SocialAnalytics>.IndexKeys
                .Ascending(x => x.AgencyId)
                .Ascending(x => x.Platform)
                .Ascending(x => x.Period)
                .Ascending(x => x.PropertyId),
            new CreateIndexOptions { Name = "idx_social_analytics_dashboard" }));
    }
}
