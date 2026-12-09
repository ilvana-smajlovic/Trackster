using Microsoft.EntityFrameworkCore.Infrastructure;
using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace Trackster.Repository.Migrations
{
    // Timestamps are now saved with DateTime.UtcNow. These columns used to be
    // filled with DateTime.Now (the server's local time, Central European), so
    // existing rows are converted to UTC. Daylight saving is accounted for by
    // AT TIME ZONE. Columns that were already UTC (news, notifications, tokens,
    // device tokens) are left alone. No schema change.
    [DbContext(typeof(TracksterContext))]
    [Migration("20261202180000_ConvertTimestampsToUtc")]
    public partial class ConvertTimestampsToUtc : Migration
    {
        private const string LocalZone = "Central European Standard Time";

        private static readonly (string Table, string Column)[] Columns =
        {
            ("Reviews", "created_at"),
            ("ReviewReactions", "created_at"),
            ("UserFavorites", "added_at"),
            ("Users", "created_at"),
            ("WatchlistMovie", "added_at"),
            ("WatchlistTVShow", "added_at"),
            ("Media", "deleted_at"),
            ("People", "deleted_at"),
        };

        protected override void Up(MigrationBuilder migrationBuilder)
        {
            foreach (var (table, column) in Columns)
            {
                migrationBuilder.Sql(
                    $"UPDATE [{table}] SET [{column}] = CONVERT(datetime2, [{column}] AT TIME ZONE '{LocalZone}' AT TIME ZONE 'UTC') " +
                    $"WHERE [{column}] IS NOT NULL;");
            }
        }

        protected override void Down(MigrationBuilder migrationBuilder)
        {
            foreach (var (table, column) in Columns)
            {
                migrationBuilder.Sql(
                    $"UPDATE [{table}] SET [{column}] = CONVERT(datetime2, [{column}] AT TIME ZONE 'UTC' AT TIME ZONE '{LocalZone}') " +
                    $"WHERE [{column}] IS NOT NULL;");
            }
        }
    }
}
