using Kayon.BackOffice.Application.DTOs;
using Kayon.BackOffice.Application.Interfaces;
using Kayon.BackOffice.Application.Models;

namespace Kayon.BackOffice.Infrastructure.Http;

public class NotificationHttpService(IHttpClientFactory httpClientFactory)
    : BaseHttpService(httpClientFactory), INotificationService
{
    public Task<PagedResult<NotificationDto>> GetHistoryAsync(int page = 1, int pageSize = 20, CancellationToken ct = default)
        => GetAsync<PagedResult<NotificationDto>>($"api/notifications?page={page}&pageSize={pageSize}", ct)!;

    public async Task SendGlobalAsync(SendGlobalNotificationDto dto, CancellationToken ct = default)
        => await PostAsync<object>("api/notifications/global", dto, ct);
}
