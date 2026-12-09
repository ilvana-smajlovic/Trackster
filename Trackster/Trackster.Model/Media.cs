using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace Trackster.Model
{
    public class Media
    {
        [Key]
        public int media_id { get; set; }
        public string title { get; set; }
        public string description { get; set; }
        public DateTime release_date { get; set; }
        [ForeignKey("media_status_id")]
        public virtual MediaStatuses? media_status { get; set; }
        public int media_status_id { get; set; }
        public float rating { get; set; }
        public string? picture { get; set; }
        public string? backdrop { get; set; }

        [ForeignKey("language_id")]
        public virtual Languages language { get; set; }
        public int language_id { get; set; }

        [ForeignKey("streaming_service_id")]
        public virtual StreamingServices streaming_service { get; set; }
        public int streaming_service_id { get; set; }
        public string? trailerUrl { get; set; }
        [MaxLength(20)]
        public string state_machine { get; set; } = "draft";

        public bool is_deleted { get; set; }
        public DateTime? deleted_at { get; set; }
    }
}
