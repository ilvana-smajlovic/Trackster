using System.ComponentModel.DataAnnotations;

namespace Trackster.Model.Requests
{
    public class MediaPersonRoleUpdateRequest
    {
        public int mediapersonrole_id { get; set; }
        [Range(1, int.MaxValue, ErrorMessage = "Title is required")]
        public int media_id { get; set; }
        [Range(1, int.MaxValue, ErrorMessage = "Person is required")]
        public int person_id { get; set; }
        // Named like the entity's column, so the mapper fills it in
        [Range(1, int.MaxValue, ErrorMessage = "Role is required")]
        public int crew_role_id { get; set; }
        [StringLength(200, ErrorMessage = "Character name can be at most 200 characters")]
        public string? character_name { get; set; }
    }
}
