namespace Trackster.Model.Dtos
{
    public class PersonDto
    {
        public int person_id { get; set; }
        public string name { get; set; }
        public string last_name { get; set; }
        public DateTime birthday { get; set; }
        public string biography { get; set; }
        public string? picture { get; set; }
        public GenderDto? gender { get; set; }
        public int gender_id { get; set; }
        public bool is_deleted { get; set; }
        public DateTime? deleted_at { get; set; }
    }
}
