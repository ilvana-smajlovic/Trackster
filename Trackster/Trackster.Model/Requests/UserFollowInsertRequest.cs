namespace Trackster.Model.Requests
{
    public class UserFollowInsertRequest
    {
        public int follower_id { get; set; }
        public int followed_user_id { get; set; }
    }
}
