namespace Trackster.Model
{
    public static class RecommendationReasons
    {
        public const string BecauseFavorited = "because_favorited";
        // "Because you watched {anchor}"
        public const string BecauseWatched = "because_watched";
        // "Because you rated {anchor} {anchor_rating}/10"
        public const string BecauseRated = "because_rated";
        // "Because {anchor} is on your watchlist"
        public const string BecauseWatchlisted = "because_watchlisted";
        public const string SimilarUsers = "similar_users";
        // "Because you mostly watch {genre}": not enough similar users yet
        public const string TopGenre = "top_genre";
        // "Because you like {genre}": one of the genres the user picked as a favourite
        public const string PreferredGenre = "preferred_genre";
        // "Popular with Trackster users": no feedback from this user yet
        public const string Popular = "popular";
    }

    public class Recommendation
    {
        public Media media { get; set; } = null!;
        public string reason { get; set; } = RecommendationReasons.Popular;
        public int? anchor_media_id { get; set; }
        public string? anchor_title { get; set; }
        public int? anchor_rating { get; set; }
        public string? genre { get; set; }
        public int similar_users { get; set; }
        // Similar users only: their average score for the title, 0-1 (what this user would likely think of it)
        public double score { get; set; }
    }

    public class SimilarMedia
    {
        public Media media { get; set; } = null!;
        public List<string> shared_genres { get; set; } = new();
        public List<string> shared_tags { get; set; } = new();
        public int popularity { get; set; }
        // Shared genres + 2 x shared tags; titles are ranked by this first
        public int similarity { get; set; }
    }
}
