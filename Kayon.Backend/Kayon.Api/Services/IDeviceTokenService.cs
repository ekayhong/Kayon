using Kayon.Api.Models;

namespace Kayon.Api.Services;

public interface IDeviceTokenService
{
    Task<DeviceToken> RegisterAsync(string userId, string token, string platform);
    Task<bool> UnregisterAsync(string userId, string token);
    Task<List<DeviceToken>> GetActiveTokensAsync(string userId);
}
