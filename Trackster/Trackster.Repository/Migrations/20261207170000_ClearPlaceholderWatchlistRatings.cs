using Microsoft.EntityFrameworkCore.Infrastructure;
using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace Trackster.Repository.Migrations
{
    // The apps used to send "rating": 0 with every new watchlist entry, though
    // no screen lets a user rate one; ratings come from reviews. Those zeros
    // were never a user's rating, so they're cleared. No schema change.
    [DbContext(typeof(TracksterContext))]
    [Migration("20261207170000_ClearPlaceholderWatchlistRatings")]
    public partial class ClearPlaceholderWatchlistRatings : Migration
    {
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.Sql("UPDATE [WatchlistMovie] SET [rating] = NULL WHERE [rating] = 0;");
            migrationBuilder.Sql("UPDATE [WatchlistTVShow] SET [rating] = NULL WHERE [rating] = 0;");
        }

        // The zeros carried no information, so there's nothing to put back
        protected override void Down(MigrationBuilder migrationBuilder)
        {
        }
    }
}
