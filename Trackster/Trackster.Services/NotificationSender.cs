using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Logging;
using Trackster.Model;
using Trackster.Model.Messages;
using Trackster.Repository;

namespace Trackster.Services
{
    public interface INotificationSender
    {
        // Sends one notification to each user the way their settings ask for
        Task Notify(IReadOnlyCollection<int> userIds, string type, Func<string?, NotificationContent> content, int? mediaId = null, int? fromUserId = null);

        Task NotifyOrUpdateUnread(int userId, string type, Func<string?, NotificationContent> content, int mediaId);

        // Tells users when something on their watchlist comes out today, and saves
        Task<int> SendReleaseNotifications(CancellationToken cancellationToken = default);
    }

    public class NotificationSender : INotificationSender
    {
        private record Recipient(int user_id, string email, string? language);

        private const string FinishedState = WatchStates.Finished;
        private const string HiddenState = MediaStates.Hidden;

        private readonly TracksterContext _context;
        private readonly IPushSender _pushSender;
        private readonly IEmailQueue _emailQueue;
        private readonly ILogger<NotificationSender> _logger;

        public NotificationSender(TracksterContext context, IPushSender pushSender, IEmailQueue emailQueue, ILogger<NotificationSender> logger)
        {
            _context = context;
            _pushSender = pushSender;
            _emailQueue = emailQueue;
            _logger = logger;
        }

        public async Task NotifyOrUpdateUnread(int userId, string type, Func<string?, NotificationContent> content, int mediaId)
        {
            var typeId = NotificationTypes.IdOf(type);
            try
            {
                var unread = await _context.Notifications
                    .Where(x => x.user_id == userId && x.notification_type_id == typeId && x.media_id == mediaId && x.in_app && !x.is_read)
                    .OrderByDescending(x => x.scheduled_time)
                    .FirstOrDefaultAsync();

                if (unread == null)
                {
                    await Notify(new[] { userId }, type, content, mediaId);
                    return;
                }

                var language = await _context.Users.Where(x => x.user_id == userId).Select(x => x.language).FirstOrDefaultAsync();
                var text = content(language);
                unread.title = text.Title;
                unread.message = text.Message;
                unread.scheduled_time = DateTime.UtcNow;
            }
            catch (Exception e)
            {
                _logger.LogError(e, "Couldn't update a {Type} notification for user {User}", type, userId);
            }
        }

        public async Task Notify(IReadOnlyCollection<int> userIds, string type, Func<string?, NotificationContent> content, int? mediaId = null, int? fromUserId = null)
        {
            if (userIds.Count == 0)
            {
                return;
            }

            try
            {
                await Send(userIds, type, content, mediaId, fromUserId);
            }
            catch (Exception e)
            {
                _logger.LogError(e, "Couldn't send {Type} notifications", type);
            }
        }

        private async Task Send(IReadOnlyCollection<int> userIds, string type, Func<string?, NotificationContent> content, int? mediaId, int? fromUserId)
        {
            var typeId = NotificationTypes.IdOf(type);
            var users = await _context.Users
                .Where(x => userIds.Contains(x.user_id))
                .Select(x => new Recipient(x.user_id, x.email, x.language))
                .ToListAsync();

            var settings = await _context.NotificationSettings
                .Where(x => x.notification_type_id == typeId && userIds.Contains(x.user_id))
                .ToDictionaryAsync(x => x.user_id);

            var now = DateTime.UtcNow;
            var pushRows = new Dictionary<int, Notifications>();
            var emailUsers = new List<Recipient>();

            foreach (var user in users)
            {
                settings.TryGetValue(user.user_id, out var setting);
                var push = setting?.push_enabled ?? NotificationTypes.DefaultPush(type);
                var email = NotificationTypes.IsEmailRequired(type) || (setting?.email_enabled ?? NotificationTypes.DefaultEmail(type));

                if (!push && !email)
                {
                    continue;
                }

                var text = content(user.language);
                var row = new Notifications
                {
                    user_id = user.user_id,
                    title = text.Title,
                    message = text.Message,
                    notification_type_id = typeId,
                    media_id = mediaId,
                    from_user_id = fromUserId,
                    in_app = push,
                    scheduled_time = now,
                    sent_time = now
                };
                _context.Notifications.Add(row);

                if (push)
                {
                    pushRows[user.user_id] = row;
                }
                if (email && !string.IsNullOrWhiteSpace(user.email))
                {
                    emailUsers.Add(user);
                }
            }

            if (pushRows.Count > 0)
            {
                await Push(pushRows, users.ToDictionary(x => x.user_id, x => x.language), type, content, mediaId, fromUserId);
            }

            foreach (var user in emailUsers)
            {
                var text = content(user.language);
                var footer = NotificationTexts.EmailFooter(user.language, !NotificationTypes.IsEmailRequired(type));
                _emailQueue.Enqueue(new EmailMessage
                {
                    to = user.email,
                    subject = $"Trackster: {text.Title}",
                    text_body = $"{text.Message}\n\n{footer}",
                    html_body = NotificationTexts.EmailHtml(text, footer)
                });
            }
        }

        private async Task Push(Dictionary<int, Notifications> rows, Dictionary<int, string?> languages, string type, Func<string?, NotificationContent> content, int? mediaId, int? fromUserId)
        {
            var userIds = rows.Keys.ToList();
            var tokens = await _context.DeviceTokens
                .Where(x => userIds.Contains(x.user_id))
                .Select(x => new { x.user_id, x.token })
                .ToListAsync();

            if (tokens.Count == 0)
            {
                return;
            }

            // Lets the app open the right screen when the notification is tapped
            var data = new Dictionary<string, string> { ["type"] = type };
            if (mediaId != null)
            {
                data["media_id"] = mediaId.Value.ToString();
            }
            if (fromUserId != null)
            {
                data["from_user_id"] = fromUserId.Value.ToString();
            }

            var delivered = new HashSet<string>();
            var stale = new List<string>();

            // Each language gets its own text, so phones are sent one batch per language
            foreach (var group in tokens.GroupBy(x => languages.GetValueOrDefault(x.user_id)))
            {
                var result = await _pushSender.Send(group.Select(x => x.token).ToList(), content(group.Key), data);
                delivered.UnionWith(result.Delivered);
                stale.AddRange(result.Stale);
            }

            foreach (var token in tokens.Where(x => delivered.Contains(x.token)))
            {
                rows[token.user_id].isSent = true;
            }

            // Phones Firebase no longer knows (e.g. the app was uninstalled)
            if (stale.Count > 0)
            {
                _context.DeviceTokens.RemoveRange(
                    await _context.DeviceTokens.Where(x => stale.Contains(x.token)).ToListAsync());
            }
        }

        public async Task<int> SendReleaseNotifications(CancellationToken cancellationToken = default)
        {
            // Release dates are plain dates (no time), compared with today's UTC date
            var today = DateTime.UtcNow.Date;
            var tomorrow = today.AddDays(1);

            var releases = await _context.Media
                .Where(x => x.release_date >= today && x.release_date < tomorrow && x.state_machine != HiddenState)
                .Select(x => new { x.media_id, x.title })
                .ToListAsync(cancellationToken);

            if (releases.Count == 0)
            {
                return 0;
            }

            var mediaIds = releases.Select(x => x.media_id).ToList();

            // Anyone who hasn't finished it yet wants to know
            var movieWatchers = await _context.WatchlistMovie
                .Where(x => mediaIds.Contains(x.movie.media_id) && x.watch_state != FinishedState)
                .Select(x => new { x.user_id, x.movie.media_id })
                .ToListAsync(cancellationToken);
            var showWatchers = await _context.WatchlistTVShow
                .Where(x => mediaIds.Contains(x.tvshow.media_id) && x.watch_state != FinishedState)
                .Select(x => new { x.user_id, x.tvshow.media_id })
                .ToListAsync(cancellationToken);

            var releaseTypeId = NotificationTypes.IdOf(NotificationTypes.WatchlistRelease);
            var alreadyTold = (await _context.Notifications
                .Where(x => x.notification_type_id == releaseTypeId && x.media_id != null && mediaIds.Contains(x.media_id.Value))
                .Select(x => new { x.user_id, media_id = x.media_id!.Value })
                .ToListAsync(cancellationToken))
                .Select(x => (x.user_id, x.media_id))
                .ToHashSet();

            var sent = 0;
            foreach (var release in releases)
            {
                var userIds = movieWatchers.Concat(showWatchers)
                    .Where(x => x.media_id == release.media_id && !alreadyTold.Contains((x.user_id, x.media_id)))
                    .Select(x => x.user_id)
                    .Distinct()
                    .ToList();

                await Notify(userIds, NotificationTypes.WatchlistRelease,
                    language => NotificationTexts.WatchlistRelease(language, release.title), release.media_id);
                sent += userIds.Count;
            }

            await _context.SaveChangesAsync(cancellationToken);
            return sent;
        }
    }
}
