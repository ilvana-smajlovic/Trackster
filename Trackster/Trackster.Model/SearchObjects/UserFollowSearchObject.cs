namespace Trackster.Model.SearchObjects
{
    public class UserFollowSearchObject : BaseSearchObject
    {
        public int? follow_id { get; set; }
        public int? follower_id { get; set; }
        public int? followed_user_id { get; set; }
    }
}
