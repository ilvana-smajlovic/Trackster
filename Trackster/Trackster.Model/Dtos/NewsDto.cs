namespace Trackster.Model.Dtos
{
    public class NewsDto
    {
        public int news_id { get; set; }
        public string title { get; set; }
        public string summary { get; set; }
        public string? title_bs { get; set; }
        public string? summary_bs { get; set; }
        public string url { get; set; }
        public string? image_url { get; set; }
        public string source { get; set; }
        public DateTime published_at { get; set; }
        public DateTime created_at { get; set; }
    }
}
