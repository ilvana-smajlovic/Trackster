namespace Trackster.Model.Dtos
{
    public class UserFollowDto
    {
        public int follow_id { get; set; }
        public UserDto follower { get; set; }
        public int follower_id { get; set; }
        public UserDto followed_user { get; set; }
        public int followed_user_id { get; set; }
    }
}
