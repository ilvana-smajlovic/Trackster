using System.ComponentModel.DataAnnotations;

namespace Trackster.Model.Requests
{
    public class GenreMediaUpdateRequest
    {
        public int genre_media_id { get; set; }
        [Range(1, int.MaxValue, ErrorMessage = "Title is required")]
        public int media_id { get; set; }
        [Range(1, int.MaxValue, ErrorMessage = "Genre is required")]
        public int genre_id { get; set; }
    }
}
