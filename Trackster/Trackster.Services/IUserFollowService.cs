using Trackster.Model;
using Trackster.Model.Requests;
using Trackster.Model.SearchObjects;

namespace Trackster.Services
{
    public interface IUserFollowService : ICRUDService<UserFollow, UserFollowSearchObject, UserFollowInsertRequest, UserFollowUpdateRequest>
    {
        Task<UserFollowLists> GetForUser(string? username, BaseSearchObject search);
        Task<FollowResult> Follow(string? username, int followedUserId);
        Task Unfollow(string? username, int followedUserId);
    }
}
