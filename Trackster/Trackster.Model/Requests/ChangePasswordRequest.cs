namespace Trackster.Model.Requests
{
    public class ChangePasswordRequest
    {
        public string current_password { get; set; }
        public string password { get; set; }
        public string password_repeat { get; set; }
    }
}
