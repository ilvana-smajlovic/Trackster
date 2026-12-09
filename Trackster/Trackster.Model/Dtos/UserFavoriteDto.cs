namespace Trackster.Model.Dtos
{
    public class UserFavoriteDto
    {
        public int favorite_id { get; set; }
        public UserDto user { get; set; }
        public int user_id { get; set; }
        public MediaDto media { get; set; }
        public int media_id { get; set; }
        public DateTime added_at { get; set; }
    }
}
