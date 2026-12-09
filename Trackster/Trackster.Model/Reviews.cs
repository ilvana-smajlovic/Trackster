using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace Trackster.Model
{
    public class Reviews
    {
        [Key]
        public int review_id { get; set; }
        [ForeignKey("user_id")]
        public virtual Users user { get; set; }
        public int user_id { get; set; }
        [ForeignKey("media_id")]
        public Media media { get; set; }
        public int media_id { get; set; }
        public int rating { get; set; }
        public string? review_text { get; set; }
        public DateTime created_at { get; set; }

        [ForeignKey("review_status_id")]
        public ReviewStatuses? review_status { get; set; }
        public int review_status_id { get; set; } = ReviewStatuses.Pending;
        [ForeignKey("reviewed_by_user_id")]
        public Users? reviewed_by { get; set; }
        public int? reviewed_by_user_id { get; set; }
        public DateTime? reviewed_at { get; set; }
        [MaxLength(500)]
        public string? rejection_reason { get; set; }
        [NotMapped]
        public string? moderator_username => reviewed_by?.username;

        [NotMapped]
        public int like_count { get; set; }
        [NotMapped]
        public int dislike_count { get; set; }
        [NotMapped]
        public bool? user_reaction { get; set; }
    }
}
