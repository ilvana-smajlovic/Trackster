using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;
using System.Text.Json.Serialization;

namespace Trackster.Model
{
    public class PasswordResetCodes
    {
        [Key]
        public int password_reset_code_id { get; set; }
        [ForeignKey("user_id")]
        [JsonIgnore]
        public virtual Users? user { get; set; }
        public int user_id { get; set; }
        [MaxLength(200)]
        public string code_hash { get; set; } = "";
        [MaxLength(100)]
        public string code_salt { get; set; } = "";
        public DateTime created_at { get; set; }
        public DateTime expires_at { get; set; }
        public int failed_attempts { get; set; }
    }
}
