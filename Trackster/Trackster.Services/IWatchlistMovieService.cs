using Trackster.Model;
using Trackster.Model.Requests;
using Trackster.Model.SearchObjects;

namespace Trackster.Services
{
    public interface IWatchlistMovieService : ICRUDService<WatchlistMovie, WatchlistMovieSearchObject, WatchlistMovieInsertRequest, WatchlistMovieUpdateRequest>
    {
        Task<WatchlistMovie> ChangeState(int id, string? username, string watchState);
        Task<WatchlistMovie> Remove(int id, string? username);
    }
}
