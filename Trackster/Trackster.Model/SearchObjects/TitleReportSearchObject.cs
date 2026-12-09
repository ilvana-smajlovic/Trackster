namespace Trackster.Model.SearchObjects
{
    public class TitleReportSearchObject : BaseSearchObject
    {
        public string? search { get; set; }
        public string? type { get; set; }
        public int? genre_id { get; set; }
        public string? status { get; set; }
    }
}
