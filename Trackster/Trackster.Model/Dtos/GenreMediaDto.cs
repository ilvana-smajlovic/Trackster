namespace Trackster.Model.Dtos
{
    public class GenreMediaDto
    {
        public int genremedia_id { get; set; }
        public MediaDto media { get; set; }
        public int media_id { get; set; }
        public GenreDto genre { get; set; }
        public int genre_id { get; set; }
    }
}
