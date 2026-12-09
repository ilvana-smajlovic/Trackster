namespace Trackster.Model.Dtos
{
    public class MediaStatisticDto
    {
        public int statistic_id { get; set; }
        public UserDto user { get; set; }
        public int user_id { get; set; }
        public MediaDto media { get; set; }
        public int media_id { get; set; }
        public int total_watch_time { get; set; }
        public DateTime last_watched_at { get; set; }
        public bool completed { get; set; }
    }
}
