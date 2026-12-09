namespace Trackster.Model.SearchObjects
{
    public interface IWatchlistSearch
    {
        string? username { get; set; }
        string? email { get; set; }
        string? title { get; set; }
        string? watch_state { get; set; }
    }
}
