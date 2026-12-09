using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace Trackster.Model
{
    public class ReviewReactions
    {
        [Key]
        public int review_reaction_id { get; set; }

        [ForeignKey("review_id")]
        public virtual Reviews review { get; set; }
        public int review_id { get; set; }

        [ForeignKey("user_id")]
        public virtual Users user { get; set; }
        public int user_id { get; set; }

        public bool is_like { get; set; }
        public DateTime created_at { get; set; }
    }
}
