namespace Trackster.Model.Messages
{
    // An email the API has to know was sent before it goes on, e.g. a new password
    public class UrgentEmailRequest
    {
        public EmailMessage email { get; set; } = new();
    }

    public class EmailSendResult
    {
        public bool sent { get; set; }
        public string? error { get; set; }
    }
}
