namespace Trackster.Model.SearchObjects
{
    public class GenreMediaSearchObject : BaseSearchObject
    {
        public int? media_id { get; set; }
        public string? title { get; set; }
        public int? genre_id { get; set; }
        public string? genre_name { get; set; }
    }
}
