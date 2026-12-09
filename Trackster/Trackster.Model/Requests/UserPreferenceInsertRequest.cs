using System.ComponentModel.DataAnnotations;

namespace Trackster.Model.Requests
{
    public class UserPreferenceInsertRequest
    {
        [Range(1, int.MaxValue, ErrorMessage = "User is required")]
        public int user_id { get; set; }
        public List<int> genre_ids { get; set; } = new();
    }
}
