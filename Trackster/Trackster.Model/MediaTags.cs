using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;
using System.Text.Json.Serialization;

namespace Trackster.Model
{
    public class MediaTags
    {
        [Key]
        public int media_tag_id { get; set; }
        [ForeignKey("media_id")]
        [JsonIgnore]
        public virtual Media? media { get; set; }
        public int media_id { get; set; }
        [ForeignKey("tag_id")]
        public virtual Tags? tag { get; set; }
        public int tag_id { get; set; }
    }
}
