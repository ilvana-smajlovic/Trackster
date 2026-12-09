namespace Trackster.Model.Requests
{
    public class ReviewStatusUpdateRequest
    {
        public int review_status_id { get; set; }
        public string status_name { get; set; } = "";
    }
}
