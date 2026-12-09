using System.ComponentModel.DataAnnotations;

namespace Trackster.Model
{
    public class UserRoles
    {
        [Key]
        public int user_role_id { get; set; }
        public string user_role_name { get; set; }
    }
}
