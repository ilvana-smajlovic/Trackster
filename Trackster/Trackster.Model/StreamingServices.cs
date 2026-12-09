using System.ComponentModel.DataAnnotations;

namespace Trackster.Model
{
    public class StreamingServices
    {
        [Key]
        public int streaming_service_id { get; set; }
        public string service_name { get; set; }
        public string url { get; set; }
    }
}
