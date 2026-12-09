using System.ComponentModel.DataAnnotations;

namespace Trackster.Model.Requests
{
    public class ReviewUpdateRequest
    {
        [Range(1, 10, ErrorMessage = "Rating must be between 1 and 10")]
        public int rating { get; set; }
        [StringLength(2000, ErrorMessage = "The review can be at most 2000 characters")]
        public string? review_text { get; set; }
    }
}
