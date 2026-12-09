namespace Trackster.Model
{
    public class UserStats
    {
        public int total_minutes { get; set; }
        public int movie_count { get; set; }
        public int tvshow_count { get; set; }
        public int review_count { get; set; }
        public List<GenreStat> top_genres { get; set; } = new List<GenreStat>();
    }

    public class GenreStat
    {
        public string genre_name { get; set; }
        public int title_count { get; set; }
    }
}
