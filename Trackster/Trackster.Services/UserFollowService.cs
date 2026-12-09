using MapsterMapper;
using Microsoft.EntityFrameworkCore;
using Trackster.Model;
using Trackster.Model.Requests;
using Trackster.Model.SearchObjects;
using Trackster.Repository;

namespace Trackster.Services
{
    public class UserFollowService : BaseCRUDService<UserFollow, UserFollowSearchObject, UserFollowInsertRequest, UserFollowUpdateRequest>, IUserFollowService
    {
        private readonly INotificationSender _notificationSender;

        public UserFollowService(TracksterContext context, IMapper mapper, INotificationSender notificationSender) : base(context, mapper)
        {
            _notificationSender = notificationSender;
        }

        public override IQueryable<UserFollow> AddFilter(UserFollowSearchObject search, IQueryable<UserFollow> query)
        {
            query = query.Include(x => x.follower).Include(x => x.followed_user);
            if (search?.follow_id != null) query = query.Where(x => x.follow_id == search.follow_id);
            if (search?.follower_id != null) query = query.Where(x => x.follower_id == search.follower_id);
            if (search?.followed_user_id != null) query = query.Where(x => x.followed_user_id == search.followed_user_id);
            return query.OrderBy(x => x.follow_id);
        }

        // One page of each list, most followed first
        public async Task<UserFollowLists> GetForUser(string? username, BaseSearchObject search)
        {
            var followerIds = Context.UserFolllow
                .Where(f => f.followed_user.username == username)
                .Select(f => f.follower_id);
            var followingIds = Context.UserFolllow
                .Where(f => f.follower.username == username)
                .Select(f => f.followed_user_id);

            var followers = await GetFollowUsers(followerIds).ToPagedAsync(search);
            var following = await GetFollowUsers(followingIds).ToPagedAsync(search);
            return new UserFollowLists
            {
                followers = followers.ResultList.ToList(),
                followers_total = followers.Count ?? 0,
                following = following.ResultList.ToList(),
                following_total = following.Count ?? 0,
            };
        }

        // The follower is always the logged-in user, so nobody can follow on someone else's behalf
        public async Task<FollowResult> Follow(string? username, int followedUserId)
        {
            var follower = await Context.Users.FirstOrDefaultAsync(u => u.username == username)
                ?? throw new NotFoundException("User not found");

            if (follower.user_id == followedUserId)
            {
                throw new UserException("You can't follow yourself");
            }
            if (!await Context.Users.AnyAsync(u => u.user_id == followedUserId))
            {
                throw new NotFoundException("User not found");
            }

            var alreadyFollowing = await Context.UserFolllow
                .AnyAsync(f => f.follower_id == follower.user_id && f.followed_user_id == followedUserId);

            if (!alreadyFollowing)
            {
                Context.UserFolllow.Add(new UserFollow
                {
                    follower_id = follower.user_id,
                    followed_user_id = followedUserId
                });

                // Tapping it opens the follower list, so the target is the follower
                await _notificationSender.Notify(new[] { followedUserId }, NotificationTypes.NewFollower,
                    language => NotificationTexts.NewFollower(language, follower.username), fromUserId: follower.user_id);
                // The follow and its notification are saved together
                await Context.SaveChangesAsync();
            }

            return new FollowResult
            {
                user = await ToFollowUsers(Context.Users.Where(u => u.user_id == followedUserId)).FirstAsync(),
                already_following = alreadyFollowing
            };
        }

        public async Task Unfollow(string? username, int followedUserId)
        {
            var follower = await Context.Users.FirstOrDefaultAsync(u => u.username == username)
                ?? throw new NotFoundException("User not found");

            var follows = await Context.UserFolllow
                .Where(f => f.follower_id == follower.user_id && f.followed_user_id == followedUserId)
                .ToListAsync();
            if (follows.Count == 0)
            {
                throw new NotFoundException("You don't follow this user");
            }

            Context.UserFolllow.RemoveRange(follows);
            await Context.SaveChangesAsync();
        }

        // Most followed first
        private IQueryable<FollowUser> GetFollowUsers(IQueryable<int> userIds)
        {
            return ToFollowUsers(Context.Users.Where(u => userIds.Contains(u.user_id)))
                .OrderByDescending(u => u.follower_count)
                .ThenBy(u => u.username);
        }

        // Nothing stops a follow being saved twice, so people are counted once
        private IQueryable<FollowUser> ToFollowUsers(IQueryable<Users> users)
        {
            return users.Select(u => new FollowUser
            {
                user_id = u.user_id,
                username = u.username,
                profile_picture = u.profile_picture,
                follower_count = Context.UserFolllow
                    .Where(f => f.followed_user_id == u.user_id)
                    .Select(f => f.follower_id)
                    .Distinct()
                    .Count()
            });
        }

        public override async Task<UserFollow> GetById(int id)
        {
            return await Context.UserFolllow.FirstOrDefaultAsync(m => m.follow_id == id)
                ?? throw new NotFoundException("Follow not found");
        }

        public override async Task<UserFollow> Delete(int id)
        {
            var follow = await Context.UserFolllow.FindAsync(id) ?? throw new NotFoundException("Follow not found");
            Context.UserFolllow.Remove(follow);
            await Context.SaveChangesAsync();
            return follow;
        }
    }
}
