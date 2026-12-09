namespace Trackster.Model.Requests
{
    public class WatchlistMovieInsertRequest : IWatchStateRequest
    {
        public int user_id { get; set; }
        public int movie_id { get; set; }
        public string watch_state { get; set; }
    }
}
