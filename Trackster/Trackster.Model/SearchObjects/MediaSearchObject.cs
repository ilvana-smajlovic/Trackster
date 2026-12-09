namespace Trackster.Model.SearchObjects
{
    public class MediaSearchObject : BaseSearchObject
    {
        public string? title { get; set; }
        public int? media_status_id { get; set; }
        // "popular": most favorited, watchlisted and reviewed first; "rating": highest rated first, deleted last
        public string? order_by { get; set; }
        // Only titles that come out after today, soonest first
        public bool? upcoming { get; set; }
        // Admins only: also list deleted titles, so they can be restored
        public bool? include_deleted { get; set; }
    }

    public static class MediaOrder
    {
        public const string Popular = "popular";
        public const string Rating = "rating";
    }
}
