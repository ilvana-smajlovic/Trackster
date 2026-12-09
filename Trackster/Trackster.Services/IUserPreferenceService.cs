using Trackster.Model;
using Trackster.Model.Requests;
using Trackster.Model.SearchObjects;

namespace Trackster.Services
{
    public interface IUserPreferenceService : ICRUDService<UserPreferences, UserPreferenceSearchObject, UserPreferenceInsertRequest, UserPreferenceUpdateRequest>
    {
        // The logged-in user's favourite genres, by name
        Task<List<Genres>> GetMyGenres(int userId);
        // Replaces them with these genres
        Task<List<Genres>> SetMyGenres(int userId, List<int> genreIds);
    }
}
