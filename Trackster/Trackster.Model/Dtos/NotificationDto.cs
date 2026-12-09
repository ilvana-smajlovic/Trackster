namespace Trackster.Model.Dtos
{
    public class NotificationDto
    {
        public int notification_id { get; set; }
        public UserDto user { get; set; }
        public int user_id { get; set; }
        public string title { get; set; }
        public string message { get; set; }
        public NotificationTypeDto? notification_type { get; set; }
        public int notification_type_id { get; set; }
        public bool isSent { get; set; }
        public DateTime scheduled_time { get; set; }
        public DateTime sent_time { get; set; }
        public bool in_app { get; set; }
        public bool is_read { get; set; }
        public int? media_id { get; set; }
        public int? from_user_id { get; set; }
    }
}
