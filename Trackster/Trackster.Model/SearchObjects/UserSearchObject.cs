namespace Trackster.Model.SearchObjects
{
    public class UserSearchObject : BaseSearchObject
    {
        public string? username { get; set; }
        public string? email { get; set; }
        public string? search { get; set; }
    }
}
