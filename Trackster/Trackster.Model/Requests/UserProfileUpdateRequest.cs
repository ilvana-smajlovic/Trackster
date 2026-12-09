using System.ComponentModel.DataAnnotations;

namespace Trackster.Model.Requests
{
    public class UserProfileUpdateRequest
    {
        public string username { get; set; }
        public string email { get; set; }
        public string? bio { get; set; }
        [DateBetween(1900, 0, ErrorMessage = "Birth date must be between 1900 and today")]
        public DateTime? birth_date { get; set; }
        [Range(1, int.MaxValue, ErrorMessage = "Unknown gender")]
        public int? gender_id { get; set; }
    }
}
