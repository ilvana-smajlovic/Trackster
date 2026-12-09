using Trackster.Model;
using Trackster.Model.SearchObjects;

namespace Trackster.Services
{
    public interface INotificationService
    {
        Task<PagedResult<Notifications>> GetMine(string? username, BaseSearchObject search);
        Task<int> GetUnreadCount(string? username);
        Task MarkRead(string? username, int notificationId);
        Task MarkUnread(string? username, int notificationId);
        Task MarkAllRead(string? username);

        Task<List<NotificationSettingItem>> GetSettings(string? username);
        Task<List<NotificationSettingItem>> UpdateSettings(string? username, List<NotificationSettingItem> settings);

        Task RegisterDevice(string? username, string token);
        Task UnregisterDevice(string? username, string token);
        Task SetLanguage(string? username, string language);
    }
}
