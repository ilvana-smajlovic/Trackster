using Microsoft.EntityFrameworkCore;
using Trackster.Model;
using Trackster.Model.SearchObjects;
using Trackster.Repository;

namespace Trackster.Services
{
    public class NotificationService : INotificationService
    {
        private const int MaxTokenLength = 450;
        private static readonly HashSet<string> SupportedLanguages = new() { "en", "bs" };

        private readonly TracksterContext _context;

        public NotificationService(TracksterContext context)
        {
            _context = context;
        }

        public Task<PagedResult<Notifications>> GetMine(string? username, BaseSearchObject search)
        {
            return _context.Notifications
                .Include(x => x.notification_type)
                .Where(x => x.user.username == username && x.in_app)
                .OrderByDescending(x => x.scheduled_time)
                .ThenByDescending(x => x.notification_id)
                .ToPagedAsync(search);
        }

        // Polled by the app every 30 seconds, so a single count query
        public Task<int> GetUnreadCount(string? username)
        {
            return _context.Notifications.CountAsync(x => x.user.username == username && x.in_app && !x.is_read);
        }

        public async Task MarkRead(string? username, int notificationId)
        {
            await _context.Notifications
                .Where(x => x.notification_id == notificationId && x.user.username == username)
                .ExecuteUpdateAsync(s => s.SetProperty(x => x.is_read, true));
        }

        public async Task MarkUnread(string? username, int notificationId)
        {
            await _context.Notifications
                .Where(x => x.notification_id == notificationId && x.user.username == username)
                .ExecuteUpdateAsync(s => s.SetProperty(x => x.is_read, false));
        }

        public async Task MarkAllRead(string? username)
        {
            await _context.Notifications
                .Where(x => x.user.username == username && !x.is_read)
                .ExecuteUpdateAsync(s => s.SetProperty(x => x.is_read, true));
        }

        // One entry per notification type, so not paged
        public async Task<List<NotificationSettingItem>> GetSettings(string? username)
        {
            var user = await GetLoggedInUser(username);
            var saved = await _context.NotificationSettings
                .Where(x => x.user_id == user.user_id)
                .ToDictionaryAsync(x => x.notification_type_id);

            return NotificationTypes.All.Select(type =>
            {
                var typeId = NotificationTypes.IdOf(type);
                saved.TryGetValue(typeId, out var setting);
                return new NotificationSettingItem
                {
                    notification_type_id = typeId,
                    code = type,
                    push_enabled = setting?.push_enabled ?? NotificationTypes.DefaultPush(type),
                    email_enabled = NotificationTypes.IsEmailRequired(type) || (setting?.email_enabled ?? NotificationTypes.DefaultEmail(type)),
                    email_required = NotificationTypes.IsEmailRequired(type)
                };
            }).ToList();
        }

        public async Task<List<NotificationSettingItem>> UpdateSettings(string? username, List<NotificationSettingItem> settings)
        {
            var user = await GetLoggedInUser(username);
            var saved = await _context.NotificationSettings
                .Where(x => x.user_id == user.user_id)
                .ToDictionaryAsync(x => x.notification_type_id);

            foreach (var item in settings ?? new List<NotificationSettingItem>())
            {
                if (item.notification_type_id < 1 || item.notification_type_id > NotificationTypes.All.Count)
                {
                    throw new UserException("Unknown notification type");
                }
                var type = NotificationTypes.All[item.notification_type_id - 1];

                if (!saved.TryGetValue(item.notification_type_id, out var setting))
                {
                    setting = new NotificationSettings
                    {
                        user_id = user.user_id,
                        notification_type_id = item.notification_type_id
                    };
                    _context.NotificationSettings.Add(setting);
                    saved[item.notification_type_id] = setting;
                }

                setting.push_enabled = item.push_enabled;
                // Required emails stay on whatever the app sends
                setting.email_enabled = item.email_enabled || NotificationTypes.IsEmailRequired(type);
            }

            await _context.SaveChangesAsync();
            return await GetSettings(username);
        }

        public async Task RegisterDevice(string? username, string token)
        {
            var user = await GetLoggedInUser(username);
            token = token?.Trim() ?? "";
            if (token.Length == 0 || token.Length > MaxTokenLength)
            {
                throw new UserException("Device token is not valid");
            }

            // The same phone may have been used by someone else before
            var device = await _context.DeviceTokens.FirstOrDefaultAsync(x => x.token == token);
            if (device == null)
            {
                device = new DeviceTokens { token = token };
                _context.DeviceTokens.Add(device);
            }

            device.user_id = user.user_id;
            device.updated_at = DateTime.UtcNow;
            await _context.SaveChangesAsync();
        }

        public async Task UnregisterDevice(string? username, string token)
        {
            await _context.DeviceTokens
                .Where(x => x.token == token && x.user.username == username)
                .ExecuteDeleteAsync();
        }

        public async Task SetLanguage(string? username, string language)
        {
            var user = await GetLoggedInUser(username);
            if (!SupportedLanguages.Contains(language))
            {
                throw new UserException("Language is not supported");
            }

            user.language = language;
            await _context.SaveChangesAsync();
        }

        private async Task<Users> GetLoggedInUser(string? username)
        {
            return await _context.Users.FirstOrDefaultAsync(u => u.username == username)
                ?? throw new NotFoundException("User not found");
        }
    }
}
