using System.ComponentModel.DataAnnotations;

namespace Trackster.Model.Requests
{
    public class MovieUpdateRequest
    {
        public int movie_id { get; set; }
        [Range(1, int.MaxValue, ErrorMessage = "Title is required")]
        public int media_id { get; set; }
        [Range(1, 1000, ErrorMessage = "Runtime must be 1-1000 minutes")]
        public int? runtime { get; set; }
    }
}
