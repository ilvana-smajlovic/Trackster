using System.ComponentModel.DataAnnotations;

namespace Trackster.Model
{
    public class ReviewStatuses
    {
        [Key]
        public int review_status_id { get; set; }
        [MaxLength(50)]
        public string status_name { get; set; } = "";

        public const int Pending = 1;
        public const int Approved = 2;
        public const int Rejected = 3;

        public static readonly IReadOnlyDictionary<int, string> Names = new Dictionary<int, string>
        {
            [Pending] = "Pending",
            [Approved] = "Approved",
            [Rejected] = "Rejected",
        };
    }
}
