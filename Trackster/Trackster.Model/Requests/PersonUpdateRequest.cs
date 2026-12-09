using System.ComponentModel.DataAnnotations;

namespace Trackster.Model.Requests
{
    public class PersonUpdateRequest
    {
        public int person_id { get; set; }
        [Required(ErrorMessage = "First name is required")]
        [StringLength(100, MinimumLength = 1, ErrorMessage = "First name must be 1-100 characters")]
        public string name { get; set; }
        [Required(ErrorMessage = "Last name is required")]
        [StringLength(100, MinimumLength = 1, ErrorMessage = "Last name must be 1-100 characters")]
        public string last_name { get; set; }
        [DateBetween(1850, 0, ErrorMessage = "Birthday must be between 1850 and today")]
        public DateTime birthday { get; set; }
        [Required(ErrorMessage = "Biography is required")]
        [StringLength(4000, ErrorMessage = "Biography can be at most 4000 characters")]
        public string biography { get; set; }
        [StringLength(500)]
        public string? picture { get; set; }
        [Range(1, int.MaxValue, ErrorMessage = "Gender is required")]
        public int gender_id { get; set; }
    }
}
