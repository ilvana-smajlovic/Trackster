using System.ComponentModel.DataAnnotations;

namespace Trackster.Model
{
    public class Languages
    {
        [Key]
        public int language_id { get; set; }
        public string language_name { get; set; }
    }
}
