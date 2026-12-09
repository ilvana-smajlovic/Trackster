using System.ComponentModel.DataAnnotations;

namespace Trackster.Model
{
    public class News
    {
        [Key]
        public int news_id { get; set; }
        [MaxLength(500)]
        public string title { get; set; } = "";
        public string summary { get; set; } = "";
        [MaxLength(1000)]
        public string? title_bs { get; set; }
        public string? summary_bs { get; set; }
        [MaxLength(850)]
        public string url { get; set; } = "";
        [MaxLength(1000)]
        public string? image_url { get; set; }
        [MaxLength(200)]
        public string source { get; set; } = "";
        public DateTime published_at { get; set; }
        public DateTime created_at { get; set; }
    }
}
