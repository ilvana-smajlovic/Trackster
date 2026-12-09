using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace Trackster.Model
{
    public class NotificationSettings
    {
        [Key]
        public int notification_setting_id { get; set; }
        [ForeignKey("user_id")]
        public virtual Users user { get; set; }
        public int user_id { get; set; }
        [ForeignKey("notification_type_id")]
        public virtual NotificationTypes? notification_type { get; set; }
        public int notification_type_id { get; set; }
        public bool push_enabled { get; set; }
        public bool email_enabled { get; set; }
    }

    public class NotificationSettingItem
    {
        public int notification_type_id { get; set; }
        public string code { get; set; } = "";
        public bool push_enabled { get; set; }
        public bool email_enabled { get; set; }
        public bool email_required { get; set; }
    }
}
