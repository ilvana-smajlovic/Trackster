namespace Trackster.Model.Dtos
{
    public class TokenDto
    {
        public int token_id { get; set; }
        public UserDto user { get; set; }
        public int user_id { get; set; }
        public DateTime expiration { get; set; }
    }
}
