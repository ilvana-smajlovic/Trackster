using System.ComponentModel.DataAnnotations;

namespace Trackster.Model
{
    public class Genres
    {
        [Key]
        public int genre_id { get; set; }
        public string genre_name { get; set; }
    }
}
