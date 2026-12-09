using System.ComponentModel.DataAnnotations;

namespace Trackster.Model.Requests
{
    public class TVShowUpdateRequest
    {
        public int tvshow_id { get; set; }
        [Range(1, int.MaxValue, ErrorMessage = "Title is required")]
        public int media_id { get; set; }
        [Range(1, 100, ErrorMessage = "Seasons must be 1-100")]
        public int? season_count { get; set; }
        [Range(1, 10000, ErrorMessage = "Episodes must be 1-10000")]
        public int? episode_count { get; set; }
        [Range(1, 1000, ErrorMessage = "Episode runtime must be 1-1000 minutes")]
        public int? episode_runtime { get; set; }
    }
}
