using Trackster.Model;
using Trackster.Model.Requests;
using Trackster.Model.SearchObjects;

namespace Trackster.Services
{
    public interface IReviewService : ICRUDService<Reviews, ReviewSearchObject, ReviewInsertRequest, ReviewUpdateRequest>
    {
        Task<Reviews> ApproveReview(int review_id);
        Task<Reviews> RejectReview(ReviewRejectRequest request);
        Task<PagedResult<Reviews>> GetPending(ReviewSearchObject search);
        Task<PagedResult<Reviews>> GetByMediaId(int mediaId, string? username, BaseSearchObject search);
        Task<Reviews> React(string? username, ReviewReactionRequest request);
        Task<Reviews> DeleteMine(int id);
    }
}
