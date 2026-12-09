namespace Trackster.Model.Dtos
{
    public class TVShowDto
    {
        public int tvshow_id { get; set; }
        public MediaDto media { get; set; }
        public int media_id { get; set; }
        public int? season_count { get; set; }
        public int? episode_count { get; set; }
        public int? episode_runtime { get; set; }
    }
}
