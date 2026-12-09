namespace Trackster.Model
{
    public class DashboardStats
    {
        public int user_count { get; set; }
        public int new_users_last_30_days { get; set; }
        public int movie_count { get; set; }
        public int tvshow_count { get; set; }
        public int review_count { get; set; }
        public int pending_review_count { get; set; }
        public double? average_rating { get; set; }

        public List<GenreStat> top_genres { get; set; } = new();
        public List<PopularMedia> popular_media { get; set; } = new();
        // Movies vs TV shows watched, per age group; users without a birth date are left out
        public List<AgeGroupStat> age_groups { get; set; } = new();
        public int users_without_birth_date { get; set; }
        public List<CountStat> genders { get; set; } = new();
        public int users_without_gender { get; set; }
        public int users_with_reviews { get; set; }
        // Sign-ups in each of the last 6 months, oldest first ("2026-06")
        public List<CountStat> new_users_by_month { get; set; } = new();
    }

    public class PopularMedia
    {
        public int media_id { get; set; }
        public string title { get; set; }
        public string? picture { get; set; }
        public int user_count { get; set; }
    }

    public class AgeGroupStat
    {
        public string age_group { get; set; }
        public int user_count { get; set; }
        public int movies_watched { get; set; }
        public int tvshows_watched { get; set; }
    }

    public class CountStat
    {
        public string name { get; set; }
        public int count { get; set; }
    }
}
