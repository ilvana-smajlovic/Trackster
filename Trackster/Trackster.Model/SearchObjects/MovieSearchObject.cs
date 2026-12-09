namespace Trackster.Model.SearchObjects
{
    public class MovieSearchObject : NameSearchObject
    {
        public int? media_id { get; set; }
    }

    public class TVShowSearchObject : NameSearchObject
    {
        public int? media_id { get; set; }
    }
}
