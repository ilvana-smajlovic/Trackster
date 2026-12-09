namespace Trackster.Model.Requests
{
    public class ResetPasswordRequest
    {
        public string? username_or_email { get; set; }
        public string? code { get; set; }
        public string? password { get; set; }
        public string? password_repeat { get; set; }
    }
}
