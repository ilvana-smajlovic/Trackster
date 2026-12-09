namespace Trackster.Model.Requests
{
    public class UserFavoritesUpdateRequest
    {
        public int favorite_id { get; set; }
        public int user_id { get; set; }
        public int media_id { get; set; }
        public DateTime added_at { get; set; }
    }
}
