namespace Kayon.SocialService.Api.Models;

public enum SocialPostPlanStatus
{
    Draft,
    Scheduled,
    Published,
    Failed
}

public enum SocialPostItemStatus
{
    Draft,
    Scheduled,
    Published,
    Failed,
    Deleted
}

public enum SocialCampaignStatus
{
    Draft,
    Running,
    Completed,
    Paused
}

public enum SocialScheduleFrequency
{
    Once,
    Daily,
    Weekly,
    Biweekly
}
