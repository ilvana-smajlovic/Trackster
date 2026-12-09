namespace Trackster.Model
{
    public class UserFollowLists
    {
        public List<FollowUser> followers { get; set; } = new List<FollowUser>();
        public int followers_total { get; set; }
        public List<FollowUser> following { get; set; } = new List<FollowUser>();
        public int following_total { get; set; }
    }

    public class FollowResult
    {
        public FollowUser user { get; set; }
        public bool already_following { get; set; }
    }

    // Only what other users may see, so never the Users entity with its password fields
    public class FollowUser
    {
        public int user_id { get; set; }
        public string username { get; set; }
        public string? profile_picture { get; set; }
        public int follower_count { get; set; }
    }
}
