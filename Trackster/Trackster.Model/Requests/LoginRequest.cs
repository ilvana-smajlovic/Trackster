namespace Trackster.Model.Requests
{
    // Sent in the request body, so the password never ends up in a URL (and so in server and proxy logs)
    public class LoginRequest
    {
        public string username { get; set; } = "";
        public string password { get; set; } = "";
    }
}
