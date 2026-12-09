namespace Trackster.Model.Requests
{
    public class UserPreferenceUpdateRequest
    {
        public List<int> genre_ids { get; set; } = new();
    }
}
