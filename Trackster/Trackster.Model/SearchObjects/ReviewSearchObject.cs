namespace Trackster.Model.SearchObjects
{
    public class ReviewSearchObject : BaseSearchObject
    {
        public int? user_id { get; set; }
        public int? media_id { get; set; }
        public int? rating { get; set; }
        public int? review_status_id { get; set; }
        public string? search { get; set; }
    }
}
