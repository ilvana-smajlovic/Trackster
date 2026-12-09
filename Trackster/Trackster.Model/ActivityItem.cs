namespace Trackster.Model
{
    public class ActivityItem
    {
        public string kind { get; set; } = "";
        public int record_id { get; set; }
        public int media_id { get; set; }
        public string title { get; set; } = "";
        public string? picture { get; set; }
        public string media_type { get; set; } = "";
        public int release_year { get; set; }
        public DateTime date { get; set; }

        public string? watch_state { get; set; }
        public int? rating { get; set; }

        public string? review_text { get; set; }
        public string? review_status { get; set; }
        public string? rejection_reason { get; set; }
        public int like_count { get; set; }
        public int dislike_count { get; set; }
    }
}
