using System.ComponentModel.DataAnnotations;

namespace Trackster.Model.Requests
{
    public class ReviewInsertRequest
    {
        // Ignored: the review is always the logged-in user's
        public int user_id { get; set; }
        [Range(1, int.MaxValue, ErrorMessage = "Title is required")]
        public int media_id { get; set; }
        [Range(1, 10, ErrorMessage = "Rating must be between 1 and 10")]
        public int rating { get; set; }
        [StringLength(2000, ErrorMessage = "A review can be at most 2000 characters")]
        public string? review_text { get; set; }
    }
}
