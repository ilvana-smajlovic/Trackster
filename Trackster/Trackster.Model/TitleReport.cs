namespace Trackster.Model
{
    public class TitleReportRow
    {
        public int media_id { get; set; }
        public string title { get; set; } = "";
        public string type { get; set; } = "";
        public int release_year { get; set; }
        public List<string> genres { get; set; } = new();
        public string status { get; set; } = "";
        // Of approved reviews; null without any
        public double? average_rating { get; set; }
        public int review_count { get; set; }
        public int pending_review_count { get; set; }
        public int watchlist_count { get; set; }
        public int finished_count { get; set; }
        public int favorite_count { get; set; }
    }
}
