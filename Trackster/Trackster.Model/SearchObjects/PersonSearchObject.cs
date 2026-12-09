namespace Trackster.Model.SearchObjects
{
    public class PersonSearchObject : BaseSearchObject
    {
        public string? name { get; set; }
        public string? last_name { get; set; }
        public int? gender_id { get; set; }
        public string? search { get; set; }
        // Admins only: also list deleted people, so they can be restored
        public bool? include_deleted { get; set; }
    }
}
