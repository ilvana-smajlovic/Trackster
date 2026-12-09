using System.ComponentModel.DataAnnotations;

namespace Trackster.Model
{
    public class MediaStatuses
    {
        [Key]
        public int media_status_id { get; set; }
        [MaxLength(50)]
        public string status_name { get; set; } = "";
    }
}
