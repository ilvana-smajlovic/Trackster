using System.ComponentModel.DataAnnotations;

namespace Trackster.Model.Requests
{
    public class WatchlistTVShowUpdateRequest : IWatchStateRequest
    {
        [Required(ErrorMessage = "Watch state is required")]
        public string watch_state { get; set; } = "";
    }
}
