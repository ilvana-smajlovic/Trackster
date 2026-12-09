namespace Trackster.Model.Dtos
{
    public class UserPreferenceDto
    {
        public int preference_id { get; set; }
        public UserDto user { get; set; }
        public int user_id { get; set; }
        public List<GenreDto> preferred_genres { get; set; }
    }
}
