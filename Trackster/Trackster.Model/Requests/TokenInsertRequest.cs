namespace Trackster.Model.Requests
{
    public class TokenInsertRequest
    {
        public int user_id { get; set; }
        public string token { get; set; }
        public DateTime expiration { get; set; }
    }
}
