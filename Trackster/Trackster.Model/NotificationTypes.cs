using System.ComponentModel.DataAnnotations;

namespace Trackster.Model
{
    public class NotificationTypes
    {
        [Key]
        public int notification_type_id { get; set; }
        [MaxLength(50)]
        public string code { get; set; } = "";

        public const string News = "news";
        public const string NewFollower = "new_follower";
        public const string ReviewLiked = "review_liked";
        public const string ReviewApproved = "review_approved";
        public const string ReviewRejected = "review_rejected";
        public const string WatchlistRelease = "watchlist_release";
        public const string PasswordChanged = "password_changed";

        public static readonly IReadOnlyList<string> All = new[]
        {
            News, NewFollower, ReviewLiked, ReviewApproved, ReviewRejected, WatchlistRelease, PasswordChanged
        };

        public static int IdOf(string code)
        {
            var index = All.ToList().IndexOf(code);
            if (index < 0)
            {
                throw new ArgumentException($"Unknown notification type '{code}'", nameof(code));
            }
            return index + 1;
        }

        public static bool IsKnown(string? code) => code != null && All.Contains(code);

        // A password change is always emailed, so someone who didn't make it finds out
        public static bool IsEmailRequired(string type) => type == PasswordChanged;

        // Used until the user changes a setting
        public static bool DefaultPush(string type) => true;
        public static bool DefaultEmail(string type) => IsEmailRequired(type);
    }
}
