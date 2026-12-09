namespace Trackster.Model.Dtos
{
    public class RecommendationDto
    {
        public MediaDto media { get; set; } = null!;
        public string reason { get; set; } = RecommendationReasons.Popular;
        public int? anchor_media_id { get; set; }
        public string? anchor_title { get; set; }
        public int? anchor_rating { get; set; }
        public string? genre { get; set; }
        public int similar_users { get; set; }
        public double score { get; set; }
    }

    public class SimilarMediaDto
    {
        public MediaDto media { get; set; } = null!;
        public List<string> shared_genres { get; set; } = new();
        public List<string> shared_tags { get; set; } = new();
        public int popularity { get; set; }
        public int similarity { get; set; }
    }

    public class SessionLoginDto
    {
        public UserDto user { get; set; } = null!;
        public string access_token { get; set; } = "";
        public string token_type { get; set; } = "Bearer";
        public DateTime expires_at { get; set; }
        public bool is_new_user { get; set; }
    }
}
