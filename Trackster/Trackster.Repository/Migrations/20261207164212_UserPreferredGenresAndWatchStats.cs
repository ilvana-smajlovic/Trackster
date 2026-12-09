using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace Trackster.Repository.Migrations
{
    /// <inheritdoc />
    public partial class UserPreferredGenresAndWatchStats : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropForeignKey(
                name: "FK_Genres_UserPreferences_UserPreferencespreference_id",
                table: "Genres");

            migrationBuilder.DropIndex(
                name: "IX_UserPreferences_user_id",
                table: "UserPreferences");

            migrationBuilder.DropIndex(
                name: "IX_MediaStatistics_user_id",
                table: "MediaStatistics");

            migrationBuilder.DropIndex(
                name: "IX_Genres_UserPreferencespreference_id",
                table: "Genres");

            migrationBuilder.DropColumn(
                name: "UserPreferencespreference_id",
                table: "Genres");

            migrationBuilder.CreateTable(
                name: "UserPreferredGenres",
                columns: table => new
                {
                    UserPreferencespreference_id = table.Column<int>(type: "int", nullable: false),
                    preferred_genresgenre_id = table.Column<int>(type: "int", nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_UserPreferredGenres", x => new { x.UserPreferencespreference_id, x.preferred_genresgenre_id });
                    table.ForeignKey(
                        name: "FK_UserPreferredGenres_Genres_preferred_genresgenre_id",
                        column: x => x.preferred_genresgenre_id,
                        principalTable: "Genres",
                        principalColumn: "genre_id");
                    table.ForeignKey(
                        name: "FK_UserPreferredGenres_UserPreferences_UserPreferencespreference_id",
                        column: x => x.UserPreferencespreference_id,
                        principalTable: "UserPreferences",
                        principalColumn: "preference_id");
                });

            migrationBuilder.CreateIndex(
                name: "IX_UserPreferences_user_id",
                table: "UserPreferences",
                column: "user_id",
                unique: true);

            migrationBuilder.CreateIndex(
                name: "IX_MediaStatistics_user_id_media_id",
                table: "MediaStatistics",
                columns: new[] { "user_id", "media_id" },
                unique: true);

            migrationBuilder.CreateIndex(
                name: "IX_UserPreferredGenres_preferred_genresgenre_id",
                table: "UserPreferredGenres",
                column: "preferred_genresgenre_id");

            // Watch records for what users had already started or finished, so
            // their history counts from the start. The watchlist doesn't say when a
            // title was watched, so the time it was added stands in.
            migrationBuilder.Sql(@"
                INSERT INTO [MediaStatistics] ([user_id], [media_id], [total_watch_time], [last_watched_at], [completed])
                SELECT w.[user_id], m.[media_id],
                       CASE WHEN w.[watch_state] = 'Finished' THEN ISNULL(m.[runtime], 0) ELSE 0 END,
                       w.[added_at], CASE WHEN w.[watch_state] = 'Finished' THEN 1 ELSE 0 END
                FROM [WatchlistMovie] w JOIN [Movies] m ON m.[movie_id] = w.[movie_id]
                WHERE w.[watch_state] IN ('Watching', 'Finished');

                INSERT INTO [MediaStatistics] ([user_id], [media_id], [total_watch_time], [last_watched_at], [completed])
                SELECT w.[user_id], s.[media_id],
                       CASE WHEN w.[watch_state] = 'Finished' THEN ISNULL(s.[episode_count], 0) * ISNULL(s.[episode_runtime], 0) ELSE 0 END,
                       w.[added_at], CASE WHEN w.[watch_state] = 'Finished' THEN 1 ELSE 0 END
                FROM [WatchlistTVShow] w JOIN [TVShows] s ON s.[tvshow_id] = w.[tvshow_id]
                WHERE w.[watch_state] IN ('Watching', 'Finished')
                  AND NOT EXISTS (SELECT 1 FROM [MediaStatistics] x WHERE x.[user_id] = w.[user_id] AND x.[media_id] = s.[media_id]);");
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.Sql("DELETE FROM [MediaStatistics];");

            migrationBuilder.DropTable(
                name: "UserPreferredGenres");

            migrationBuilder.DropIndex(
                name: "IX_UserPreferences_user_id",
                table: "UserPreferences");

            migrationBuilder.DropIndex(
                name: "IX_MediaStatistics_user_id_media_id",
                table: "MediaStatistics");

            migrationBuilder.AddColumn<int>(
                name: "UserPreferencespreference_id",
                table: "Genres",
                type: "int",
                nullable: true);

            migrationBuilder.CreateIndex(
                name: "IX_UserPreferences_user_id",
                table: "UserPreferences",
                column: "user_id");

            migrationBuilder.CreateIndex(
                name: "IX_MediaStatistics_user_id",
                table: "MediaStatistics",
                column: "user_id");

            migrationBuilder.CreateIndex(
                name: "IX_Genres_UserPreferencespreference_id",
                table: "Genres",
                column: "UserPreferencespreference_id");

            migrationBuilder.AddForeignKey(
                name: "FK_Genres_UserPreferences_UserPreferencespreference_id",
                table: "Genres",
                column: "UserPreferencespreference_id",
                principalTable: "UserPreferences",
                principalColumn: "preference_id");
        }
    }
}
