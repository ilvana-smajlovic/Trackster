namespace Trackster.Model.Requests
{
    public class ReviewReactionRequest
    {
        public int review_id { get; set; }
        public bool is_like { get; set; }
    }
}
