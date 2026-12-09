using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;
using System.Text.Json.Serialization;

namespace Trackster.Model
{
    public class Users
    {
        [Key]
        public int user_id { get; set; }
        public string username { get; set; }
        public string email { get; set; }
        // Only used on the server to check logins, so never sent in API responses
        [JsonIgnore]
        public string password_hash { get; set; }
        [JsonIgnore]
        public string password_salt { get; set; }
        public string? profile_picture { get; set; }
        public string? bio { get; set; }
        public DateTime created_at { get; set; }
        public int user_role_id { get; set; }

        [ForeignKey("user_role_id")]
        public virtual UserRoles user_role { get; set; }
        // False when an admin has banned the account; banned users can't log in
        public bool status { get; set; } = true;
        public DateTime? birth_date { get; set; }
        [ForeignKey("gender_id")]
        public virtual Genders? gender { get; set; }
        public int? gender_id { get; set; }
        // The app's language ("en" or "bs"), so push notifications and emails can be written in it
        [MaxLength(5)]
        public string? language { get; set; }
    }
}
