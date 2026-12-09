using System.ComponentModel.DataAnnotations;

namespace Trackster.Model
{
    public class CrewRoles
    {
        [Key]
        public int crew_role_id { get; set; }
        public string crew_role_name { get; set; }
    }
}
