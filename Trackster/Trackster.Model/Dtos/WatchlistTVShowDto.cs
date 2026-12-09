namespace Trackster.Model.Dtos
{
    public class WatchlistTVShowDto
    {
        public int watchlist_tvshow_id { get; set; }
        public UserDto user { get; set; }
        public int user_id { get; set; }
        public TVShowDto tvshow { get; set; }
        public int tvshow_id { get; set; }
        public string watch_state { get; set; }
        public DateTime added_at { get; set; }
    }
}
