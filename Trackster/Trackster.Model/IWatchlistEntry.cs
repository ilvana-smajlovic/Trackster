namespace Trackster.Model
{
    public interface IWatchlistEntry
    {
        int user_id { get; set; }
        Users user { get; set; }
        string watch_state { get; set; }
        DateTime added_at { get; set; }
    }
}
