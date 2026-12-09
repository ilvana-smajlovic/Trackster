namespace Trackster.Model.SearchObjects
{
    public class WatchlistTVShowSearchObject : BaseSearchObject, IWatchlistSearch
    {
        public string? username { get; set; }
        public string? email { get; set; }
        public string? title { get; set; }
        public string? watch_state { get; set; }
    }
}
