using System.ComponentModel.DataAnnotations.Schema;
using System.ComponentModel.DataAnnotations;

namespace Trackster.Model
{
    public class People
    {
        [Key]
        public int person_id { get; set; }
        public string name { get; set; }
        public string last_name { get; set; }
        public DateTime birthday { get; set; }
        public string biography { get; set; }
        public string? picture { get; set; }
        [ForeignKey("gender_id")]
        public virtual Genders? gender { get; set; }
        public int gender_id { get; set; }

        // Soft delete, like Media: hidden from cast lists and searches until an admin restores the person
        public bool is_deleted { get; set; }
        public DateTime? deleted_at { get; set; }
    }
}
