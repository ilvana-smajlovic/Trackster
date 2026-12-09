namespace Trackster.Model
{
    public class ErrorResponse
    {
        public Dictionary<string, string[]> errors { get; set; } = new();
        public string trace_id { get; set; } = "";
    }
}
