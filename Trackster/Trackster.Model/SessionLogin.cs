namespace Trackster.Model
{
    // The answer to a login: the account and the JWT to send with every request after it
    public class SessionLogin
    {
        public Users user { get; set; } = null!;
        public string access_token { get; set; } = "";
        public string token_type { get; set; } = "Bearer";
        public DateTime expires_at { get; set; }
        public bool is_new_user { get; set; }
    }
}
