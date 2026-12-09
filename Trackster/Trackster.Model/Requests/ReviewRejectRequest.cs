using System.ComponentModel.DataAnnotations;

namespace Trackster.Model.Requests
{
    public class ReviewRejectRequest
    {
        public int review_id { get; set; }
        [Required(ErrorMessage = "Enter the reason for rejecting the review")]
        [StringLength(500, MinimumLength = 3, ErrorMessage = "The reason must be between 3 and 500 characters")]
        public string reason { get; set; } = "";
    }
}
