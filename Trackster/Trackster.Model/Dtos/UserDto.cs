namespace Trackster.Model.Dtos
{
    public class UserDto
    {
        public int user_id { get; set; }
        public string username { get; set; }
        public string email { get; set; }
        public string? profile_picture { get; set; }
        public string? bio { get; set; }
        public DateTime created_at { get; set; }
        public int user_role_id { get; set; }
        public UserRoleDto user_role { get; set; }
        public bool status { get; set; }
        public DateTime? birth_date { get; set; }
        public GenderDto? gender { get; set; }
        public int? gender_id { get; set; }
        public string? language { get; set; }
    }
}
