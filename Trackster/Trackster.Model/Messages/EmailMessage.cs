namespace Trackster.Model.Messages
{
    public class EmailMessage
    {
        public string to { get; set; } = "";
        public string subject { get; set; } = "";
        public string text_body { get; set; } = "";
        public string html_body { get; set; } = "";
    }
}
