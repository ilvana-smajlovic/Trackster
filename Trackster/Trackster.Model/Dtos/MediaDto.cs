namespace Trackster.Model.Dtos
{
    public class MediaDto
    {
        public int media_id { get; set; }
        public string title { get; set; }
        public string description { get; set; }
        public DateTime release_date { get; set; }
        public MediaStatusDto? media_status { get; set; }
        public int media_status_id { get; set; }
        public float rating { get; set; }
        public string? picture { get; set; }
        public string? backdrop { get; set; }
        public LanguageDto language { get; set; }
        public int language_id { get; set; }
        public StreamingServiceDto streaming_service { get; set; }
        public int streaming_service_id { get; set; }
        public string? trailerUrl { get; set; }
        public string state_machine { get; set; }
        public bool is_deleted { get; set; }
        public DateTime? deleted_at { get; set; }
    }
}
