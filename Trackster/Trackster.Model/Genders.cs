using System.ComponentModel.DataAnnotations;

namespace Trackster.Model
{
    public class Genders
    {
        [Key]
        public int gender_id { get; set; }
        [MaxLength(50)]
        public string gender_name { get; set; } = "";
    }
}
