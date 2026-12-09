namespace Trackster.Model.SearchObjects
{
    public class BaseSearchObject
    {
        public const int DefaultPageSize = 20;
        public const int MaxPageSize = 100;

        public int? page { get; set; }
        public int? page_size { get; set; }

        public int PageIndex() => Math.Max(page ?? 0, 0);
        public int PageSize() => Math.Clamp(page_size ?? DefaultPageSize, 1, MaxPageSize);
    }
}
