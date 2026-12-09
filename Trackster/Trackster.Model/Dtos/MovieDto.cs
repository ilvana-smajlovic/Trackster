namespace Trackster.Model.Dtos
{
    public class MovieDto
    {
        public int movie_id { get; set; }
        public MediaDto media { get; set; }
        public int media_id { get; set; }
        public int? runtime { get; set; }
    }
}
