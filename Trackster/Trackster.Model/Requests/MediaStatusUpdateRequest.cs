namespace Trackster.Model.Requests
{
    public class MediaStatusUpdateRequest
    {
        public int media_status_id { get; set; }
        public string status_name { get; set; } = "";
    }
}
