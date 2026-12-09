namespace Trackster.Model.Requests
{
    public class WatchlistTVShowInsertRequest : IWatchStateRequest
    {
        public int user_id { get; set; }
        public int tvshow_id { get; set; }
        public string watch_state { get; set; }
    }
}
