using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace Trackster.Model
{
    public class Notifications
    {
        [Key]
        public int notification_id { get; set; }
        [ForeignKey("user_id")]
        public virtual Users user { get; set; }
        public int user_id { get; set; }
        public string title { get; set; }
        public string message { get; set; }
        [ForeignKey("notification_type_id")]
        public virtual NotificationTypes? notification_type { get; set; }
        public int notification_type_id { get; set; }
        public bool isSent { get; set; }
        public DateTime scheduled_time { get; set; }
        public DateTime sent_time { get; set; }
        // Rows are also kept for notifications that only went out by email, so the same thing isn't sent twice
        public bool in_app { get; set; }
        public bool is_read { get; set; }
        [ForeignKey("media_id")]
        [System.Text.Json.Serialization.JsonIgnore]
        public virtual Media? media { get; set; }
        public int? media_id { get; set; }
        [ForeignKey("from_user_id")]
        [System.Text.Json.Serialization.JsonIgnore]
        public virtual Users? from_user { get; set; }
        public int? from_user_id { get; set; }
    }
}
