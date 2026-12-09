using System.ComponentModel.DataAnnotations;

namespace Trackster.Model.Requests
{
    // Checked by the API before anything is saved (see Validation.cs)
    public class MediaInsertRequest
    {
        [Required(ErrorMessage = "Title is required")]
        [StringLength(200, MinimumLength = 1, ErrorMessage = "Title must be 1-200 characters")]
        public string title { get; set; }
        [Required(ErrorMessage = "Description is required")]
        [StringLength(4000, MinimumLength = 1, ErrorMessage = "Description must be 1-4000 characters")]
        public string description { get; set; }
        [DateBetween(1888, 10, ErrorMessage = "Release date must be between 1888 and 10 years from now")]
        public DateTime release_date { get; set; }
        [Range(1, int.MaxValue, ErrorMessage = "Status is required")]
        public int media_status_id { get; set; }
        [Range(0, 10, ErrorMessage = "Rating must be between 0 and 10")]
        public float rating { get; set; }
        [StringLength(500)]
        public string? picture { get; set; }
        [StringLength(500)]
        public string? backdrop { get; set; }
        [Range(1, int.MaxValue, ErrorMessage = "Language is required")]
        public int language_id { get; set; }
        [Range(1, int.MaxValue, ErrorMessage = "Streaming service is required")]
        public int streaming_service_id { get; set; }
        [StringLength(500, ErrorMessage = "Trailer link can be at most 500 characters")]
        [HttpUrl(ErrorMessage = "Trailer must be a link starting with http:// or https://")]
        public string? trailerUrl { get; set; }
    }
}
