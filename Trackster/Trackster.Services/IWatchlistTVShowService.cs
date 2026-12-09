using Trackster.Model;
using Trackster.Model.Requests;
using Trackster.Model.SearchObjects;

namespace Trackster.Services
{
    public interface IWatchlistTVShowService : ICRUDService<WatchlistTVShow, WatchlistTVShowSearchObject, WatchlistTVShowInsertRequest, WatchlistTVShowUpdateRequest>
    {
        Task<WatchlistTVShow> ChangeState(int id, string? username, string watchState);
        Task<WatchlistTVShow> Remove(int id, string? username);
    }
}
