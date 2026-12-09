namespace Trackster.Model
{
    public class WatchOption
    {
        public string service_name { get; set; } = "";
        public string? url { get; set; }
        public string? logo { get; set; }
        public string type { get; set; } = "stream";
        public List<string> sources { get; set; } = new();
    }
}
