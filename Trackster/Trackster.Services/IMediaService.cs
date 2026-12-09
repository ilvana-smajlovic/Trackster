using Trackster.Model;
using Trackster.Model.Requests;
using Trackster.Model.SearchObjects;

namespace Trackster.Services
{
    public interface IMediaService : ICRUDService<Media, MediaSearchObject, MediaInsertRequest, MediaUpdateRequest>
    {
        Task<Media> Activate(int id);
        Task<Media> Edit(int id);
        Task<Media> Hide(int id);
        Task<List<string>> AllowedActions(int id);

        // Saves a poster or backdrop and returns its path on the API
        Task<string> SaveImage(byte[] content, string? contentType, string imagesDirectory);

        // Titles similar in genres and tags, most popular with users first (at most 30)
        Task<List<SimilarMedia>> GetRecommendations(int id, int count);

        // Keywords that help "More like this" find similar titles
        Task<List<string>> GetTags(int id);
        Task<PagedResult<string>> GetAllTags(NameSearchObject search);
        Task<List<string>> SetTags(int id, List<string>? tags);
        // Brings back a soft-deleted title
        Task<Media> Restore(int id);
        // Removes a soft-deleted title for good, with everything linked to it
        Task<Media> Purge(int id);
    }
}
