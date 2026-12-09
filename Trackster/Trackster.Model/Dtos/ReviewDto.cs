namespace Trackster.Model.Dtos
{
    public class ReviewDto
    {
        public int review_id { get; set; }
        public UserDto user { get; set; }
        public int user_id { get; set; }
        public MediaDto media { get; set; }
        public int media_id { get; set; }
        public int rating { get; set; }
        public string? review_text { get; set; }
        public DateTime created_at { get; set; }
        public int review_status_id { get; set; }
        public ReviewStatusDto? review_status { get; set; }
        public int? reviewed_by_user_id { get; set; }
        public string? moderator_username { get; set; }
        public DateTime? reviewed_at { get; set; }
        public string? rejection_reason { get; set; }
        public int like_count { get; set; }
        public int dislike_count { get; set; }
        public bool? user_reaction { get; set; }
    }
}
