using Kayon.BackOffice.Application.DTOs;
using Kayon.BackOffice.Application.Models;

namespace Kayon.BackOffice.Application.Interfaces;

public interface INotificationService
{
    Task<PagedResult<NotificationDto>> GetHistoryAsync(int page = 1, int pageSize = 20, CancellationToken ct = default);
    Task SendGlobalAsync(SendGlobalNotificationDto dto, CancellationToken ct = default);
}
