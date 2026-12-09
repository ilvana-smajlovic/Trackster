using Trackster.Model;
using Trackster.Model.Requests;
using Trackster.Model.SearchObjects;

namespace Trackster.Services
{
    public interface IUserFavoritesService : ICRUDService<UserFavorites, UserFavoriteSearchObject, UserFavoritesInsertRequest, UserFavoritesUpdateRequest>
    {
        Task<Dictionary<int, List<string>>> GetAlsoFavorited(int userId);
        Task RemoveMine(int mediaId);
    }
}
