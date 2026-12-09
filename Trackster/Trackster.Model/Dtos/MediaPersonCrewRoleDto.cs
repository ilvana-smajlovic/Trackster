namespace Trackster.Model.Dtos
{
    public class MediaPersonCrewRoleDto
    {
        public int mediapersonrole_id { get; set; }
        public MediaDto media { get; set; }
        public int media_id { get; set; }
        public PersonDto person { get; set; }
        public int person_id { get; set; }
        public CrewRoleDto? crew_role { get; set; }
        public int? crew_role_id { get; set; }
        public string? character_name { get; set; }
    }
}
