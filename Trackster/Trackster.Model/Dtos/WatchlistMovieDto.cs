namespace Trackster.Model.Dtos
{
    public class WatchlistMovieDto
    {
        public int watclist_movie_id { get; set; }
        public UserDto user { get; set; }
        public int user_id { get; set; }
        public MovieDto movie { get; set; }
        public int movie_id { get; set; }
        public string watch_state { get; set; }
        public DateTime added_at { get; set; }
    }
}
