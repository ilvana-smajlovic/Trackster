namespace Trackster.Model.SearchObjects
{
    public class MediaPersonRoleSearchObject : BaseSearchObject
    {
        public int? media_id { get; set; }
        public int? person_id { get; set; }
        public int? role_id { get; set; }
    }
}
