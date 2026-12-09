using System.ComponentModel.DataAnnotations;

namespace Trackster.Model
{
    public class Tags
    {
        [Key]
        public int tag_id { get; set; }
        // Saved trimmed and lowercase, so "Time Travel" and "time travel" are one tag
        [MaxLength(40)]
        public string name { get; set; } = "";
    }
}
