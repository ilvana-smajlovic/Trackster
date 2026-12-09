using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace Trackster.Model
{
    public class DeviceTokens
    {
        [Key]
        public int device_token_id { get; set; }
        [ForeignKey("user_id")]
        public virtual Users user { get; set; }
        public int user_id { get; set; }
        [MaxLength(450)]
        public string token { get; set; } = "";
        public DateTime updated_at { get; set; }
    }
}
