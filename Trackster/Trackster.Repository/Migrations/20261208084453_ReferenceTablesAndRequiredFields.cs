using System;
using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

#pragma warning disable CA1814 // Prefer jagged arrays over multidimensional

namespace Trackster.Repository.Migrations
{
    /// <inheritdoc />
    public partial class ReferenceTablesAndRequiredFields : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropTable(
                name: "Roles");

            migrationBuilder.DropTable(
                name: "UserSessions");

            migrationBuilder.DropIndex(
                name: "IX_NotificationSettings_user_id_notification_type",
                table: "NotificationSettings");

            migrationBuilder.DropIndex(
                name: "IX_Notifications_user_id_notification_type_target_id",
                table: "Notifications");

            migrationBuilder.DropColumn(
                name: "rating",
                table: "WatchlistTVShow");

            migrationBuilder.DropColumn(
                name: "rating",
                table: "WatchlistMovie");

            migrationBuilder.DropColumn(
                name: "state",
                table: "Media");

            migrationBuilder.AlterColumn<string>(
                name: "profile_picture",
                table: "Users",
                type: "nvarchar(max)",
                nullable: true,
                oldClrType: typeof(string),
                oldType: "nvarchar(max)");

            migrationBuilder.AlterColumn<string>(
                name: "bio",
                table: "Users",
                type: "nvarchar(max)",
                nullable: true,
                oldClrType: typeof(string),
                oldType: "nvarchar(max)");

            migrationBuilder.AddColumn<int>(
                name: "gender_id",
                table: "Users",
                type: "int",
                nullable: true);

            migrationBuilder.AddColumn<int>(
                name: "gender_id",
                table: "People",
                type: "int",
                nullable: false,
                defaultValue: 0);

            migrationBuilder.AddColumn<int>(
                name: "notification_type_id",
                table: "NotificationSettings",
                type: "int",
                nullable: false,
                defaultValue: 0);

            migrationBuilder.AddColumn<int>(
                name: "from_user_id",
                table: "Notifications",
                type: "int",
                nullable: true);

            migrationBuilder.AddColumn<int>(
                name: "notification_type_id",
                table: "Notifications",
                type: "int",
                nullable: false,
                defaultValue: 0);

            migrationBuilder.AlterColumn<string>(
                name: "trailerUrl",
                table: "Media",
                type: "nvarchar(max)",
                nullable: true,
                oldClrType: typeof(string),
                oldType: "nvarchar(max)");

            migrationBuilder.AddColumn<int>(
                name: "media_status_id",
                table: "Media",
                type: "int",
                nullable: false,
                defaultValue: 0);

            migrationBuilder.CreateTable(
                name: "Genders",
                columns: table => new
                {
                    gender_id = table.Column<int>(type: "int", nullable: false)
                        .Annotation("SqlServer:Identity", "1, 1"),
                    gender_name = table.Column<string>(type: "nvarchar(50)", maxLength: 50, nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_Genders", x => x.gender_id);
                });

            migrationBuilder.CreateTable(
                name: "MediaStatuses",
                columns: table => new
                {
                    media_status_id = table.Column<int>(type: "int", nullable: false)
                        .Annotation("SqlServer:Identity", "1, 1"),
                    status_name = table.Column<string>(type: "nvarchar(50)", maxLength: 50, nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_MediaStatuses", x => x.media_status_id);
                });

            migrationBuilder.CreateTable(
                name: "NotificationTypes",
                columns: table => new
                {
                    notification_type_id = table.Column<int>(type: "int", nullable: false)
                        .Annotation("SqlServer:Identity", "1, 1"),
                    code = table.Column<string>(type: "nvarchar(50)", maxLength: 50, nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_NotificationTypes", x => x.notification_type_id);
                });

            migrationBuilder.InsertData(
                table: "Genders",
                columns: new[] { "gender_id", "gender_name" },
                values: new object[,]
                {
                    { 1, "Female" },
                    { 2, "Male" },
                    { 3, "Other" }
                });

            migrationBuilder.InsertData(
                table: "MediaStatuses",
                columns: new[] { "media_status_id", "status_name" },
                values: new object[,]
                {
                    { 1, "Released" },
                    { 2, "Upcoming" },
                    { 3, "In production" },
                    { 4, "Ongoing" },
                    { 5, "Ended" }
                });

            migrationBuilder.InsertData(
                table: "NotificationTypes",
                columns: new[] { "notification_type_id", "code" },
                values: new object[,]
                {
                    { 1, "news" },
                    { 2, "new_follower" },
                    { 3, "review_liked" },
                    { 4, "review_approved" },
                    { 5, "review_rejected" },
                    { 6, "watchlist_release" },
                    { 7, "password_changed" }
                });

            // Existing rows: strings to reference ids, before the old columns go.
            // People were saved as "Male"/"Female"/"Other" by the admin app and as
            // "0" (male) / "1" (female) by an older import.
            migrationBuilder.Sql(@"
                UPDATE [People] SET [gender_id] = CASE
                    WHEN [gender] IN ('Female', 'female', '1') THEN 1
                    WHEN [gender] IN ('Male', 'male', '0') THEN 2
                    ELSE 3 END;
                UPDATE [Users] SET [gender_id] = CASE
                    WHEN [gender] IS NULL OR [gender] = '' THEN NULL
                    WHEN [gender] IN ('Female', 'female') THEN 1
                    WHEN [gender] IN ('Male', 'male') THEN 2
                    ELSE 3 END;
                UPDATE m SET [media_status_id] = ISNULL(s.[media_status_id], 1)
                    FROM [Media] m LEFT JOIN [MediaStatuses] s ON s.[status_name] = m.[status];
                UPDATE n SET [notification_type_id] = t.[notification_type_id]
                    FROM [Notifications] n JOIN [NotificationTypes] t ON t.[code] = n.[notification_type];
                UPDATE s SET [notification_type_id] = t.[notification_type_id]
                    FROM [NotificationSettings] s JOIN [NotificationTypes] t ON t.[code] = s.[notification_type];
                -- target_id held the follower for new_follower, the title otherwise
                UPDATE [Notifications] SET [from_user_id] = [target_id], [target_id] = NULL
                    WHERE [notification_type] = 'new_follower';
                UPDATE [Notifications] SET [target_id] = NULL
                    WHERE [target_id] IS NOT NULL AND [target_id] NOT IN (SELECT [media_id] FROM [Media]);
                UPDATE [Notifications] SET [from_user_id] = NULL
                    WHERE [from_user_id] IS NOT NULL AND [from_user_id] NOT IN (SELECT [user_id] FROM [Users]);
                -- Required now; older code left these empty
                UPDATE [Users] SET [user_role_id] = (SELECT TOP 1 [user_role_id] FROM [UserRoles] WHERE [user_role_name] = 'Regular')
                    WHERE [user_role_id] IS NULL;
                UPDATE [Users] SET [status] = 1 WHERE [status] IS NULL;
                UPDATE [Users] SET [created_at] = SYSUTCDATETIME() WHERE [created_at] IS NULL;
                UPDATE [Users] SET [bio] = NULL WHERE LTRIM([bio]) = '';
                UPDATE [Users] SET [profile_picture] = NULL WHERE LTRIM([profile_picture]) = '';
                UPDATE [Media] SET [trailerUrl] = NULL WHERE LTRIM([trailerUrl]) = '';
                UPDATE [Media] SET [state_machine] = 'active' WHERE [state_machine] IS NULL OR [state_machine] = '';");

            migrationBuilder.DropColumn(
                name: "gender",
                table: "Users");

            migrationBuilder.DropColumn(
                name: "gender",
                table: "People");

            migrationBuilder.DropColumn(
                name: "notification_type",
                table: "NotificationSettings");

            migrationBuilder.DropColumn(
                name: "notification_type",
                table: "Notifications");

            migrationBuilder.DropColumn(
                name: "status",
                table: "Media");

            migrationBuilder.RenameColumn(
                name: "target_id",
                table: "Notifications",
                newName: "media_id");

            migrationBuilder.AlterColumn<int>(
                name: "user_role_id",
                table: "Users",
                type: "int",
                nullable: false,
                defaultValue: 0,
                oldClrType: typeof(int),
                oldType: "int",
                oldNullable: true);

            migrationBuilder.AlterColumn<bool>(
                name: "status",
                table: "Users",
                type: "bit",
                nullable: false,
                defaultValue: false,
                oldClrType: typeof(bool),
                oldType: "bit",
                oldNullable: true);

            migrationBuilder.AlterColumn<DateTime>(
                name: "created_at",
                table: "Users",
                type: "datetime2",
                nullable: false,
                defaultValue: new DateTime(1, 1, 1, 0, 0, 0, 0, DateTimeKind.Unspecified),
                oldClrType: typeof(DateTime),
                oldType: "datetime2",
                oldNullable: true);

            migrationBuilder.AlterColumn<string>(
                name: "state_machine",
                table: "Media",
                type: "nvarchar(20)",
                maxLength: 20,
                nullable: false,
                defaultValue: "",
                oldClrType: typeof(string),
                oldType: "nvarchar(max)",
                oldNullable: true);

            migrationBuilder.CreateIndex(
                name: "IX_Users_gender_id",
                table: "Users",
                column: "gender_id");

            migrationBuilder.CreateIndex(
                name: "IX_People_gender_id",
                table: "People",
                column: "gender_id");

            migrationBuilder.CreateIndex(
                name: "IX_NotificationSettings_notification_type_id",
                table: "NotificationSettings",
                column: "notification_type_id");

            migrationBuilder.CreateIndex(
                name: "IX_NotificationSettings_user_id_notification_type_id",
                table: "NotificationSettings",
                columns: new[] { "user_id", "notification_type_id" },
                unique: true);

            migrationBuilder.CreateIndex(
                name: "IX_Notifications_from_user_id",
                table: "Notifications",
                column: "from_user_id");

            migrationBuilder.CreateIndex(
                name: "IX_Notifications_media_id",
                table: "Notifications",
                column: "media_id");

            migrationBuilder.CreateIndex(
                name: "IX_Notifications_notification_type_id",
                table: "Notifications",
                column: "notification_type_id");

            migrationBuilder.CreateIndex(
                name: "IX_Notifications_user_id_notification_type_id_media_id",
                table: "Notifications",
                columns: new[] { "user_id", "notification_type_id", "media_id" });

            migrationBuilder.CreateIndex(
                name: "IX_Media_media_status_id",
                table: "Media",
                column: "media_status_id");

            migrationBuilder.CreateIndex(
                name: "IX_Genders_gender_name",
                table: "Genders",
                column: "gender_name",
                unique: true);

            migrationBuilder.CreateIndex(
                name: "IX_MediaStatuses_status_name",
                table: "MediaStatuses",
                column: "status_name",
                unique: true);

            migrationBuilder.CreateIndex(
                name: "IX_NotificationTypes_code",
                table: "NotificationTypes",
                column: "code",
                unique: true);

            migrationBuilder.AddForeignKey(
                name: "FK_Media_MediaStatuses_media_status_id",
                table: "Media",
                column: "media_status_id",
                principalTable: "MediaStatuses",
                principalColumn: "media_status_id");

            migrationBuilder.AddForeignKey(
                name: "FK_Notifications_Media_media_id",
                table: "Notifications",
                column: "media_id",
                principalTable: "Media",
                principalColumn: "media_id");

            migrationBuilder.AddForeignKey(
                name: "FK_Notifications_NotificationTypes_notification_type_id",
                table: "Notifications",
                column: "notification_type_id",
                principalTable: "NotificationTypes",
                principalColumn: "notification_type_id");

            migrationBuilder.AddForeignKey(
                name: "FK_Notifications_Users_from_user_id",
                table: "Notifications",
                column: "from_user_id",
                principalTable: "Users",
                principalColumn: "user_id");

            migrationBuilder.AddForeignKey(
                name: "FK_NotificationSettings_NotificationTypes_notification_type_id",
                table: "NotificationSettings",
                column: "notification_type_id",
                principalTable: "NotificationTypes",
                principalColumn: "notification_type_id");

            migrationBuilder.AddForeignKey(
                name: "FK_People_Genders_gender_id",
                table: "People",
                column: "gender_id",
                principalTable: "Genders",
                principalColumn: "gender_id");

            migrationBuilder.AddForeignKey(
                name: "FK_Users_Genders_gender_id",
                table: "Users",
                column: "gender_id",
                principalTable: "Genders",
                principalColumn: "gender_id");
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropForeignKey(
                name: "FK_Media_MediaStatuses_media_status_id",
                table: "Media");

            migrationBuilder.DropForeignKey(
                name: "FK_Notifications_Media_media_id",
                table: "Notifications");

            migrationBuilder.DropForeignKey(
                name: "FK_Notifications_NotificationTypes_notification_type_id",
                table: "Notifications");

            migrationBuilder.DropForeignKey(
                name: "FK_Notifications_Users_from_user_id",
                table: "Notifications");

            migrationBuilder.DropForeignKey(
                name: "FK_NotificationSettings_NotificationTypes_notification_type_id",
                table: "NotificationSettings");

            migrationBuilder.DropForeignKey(
                name: "FK_People_Genders_gender_id",
                table: "People");

            migrationBuilder.DropForeignKey(
                name: "FK_Users_Genders_gender_id",
                table: "Users");

            migrationBuilder.DropTable(
                name: "Genders");

            migrationBuilder.DropTable(
                name: "MediaStatuses");

            migrationBuilder.DropTable(
                name: "NotificationTypes");

            migrationBuilder.DropIndex(
                name: "IX_Users_gender_id",
                table: "Users");

            migrationBuilder.DropIndex(
                name: "IX_People_gender_id",
                table: "People");

            migrationBuilder.DropIndex(
                name: "IX_NotificationSettings_notification_type_id",
                table: "NotificationSettings");

            migrationBuilder.DropIndex(
                name: "IX_NotificationSettings_user_id_notification_type_id",
                table: "NotificationSettings");

            migrationBuilder.DropIndex(
                name: "IX_Notifications_from_user_id",
                table: "Notifications");

            migrationBuilder.DropIndex(
                name: "IX_Notifications_media_id",
                table: "Notifications");

            migrationBuilder.DropIndex(
                name: "IX_Notifications_notification_type_id",
                table: "Notifications");

            migrationBuilder.DropIndex(
                name: "IX_Notifications_user_id_notification_type_id_media_id",
                table: "Notifications");

            migrationBuilder.DropIndex(
                name: "IX_Media_media_status_id",
                table: "Media");

            migrationBuilder.DropColumn(
                name: "gender_id",
                table: "Users");

            migrationBuilder.DropColumn(
                name: "gender_id",
                table: "People");

            migrationBuilder.DropColumn(
                name: "notification_type_id",
                table: "NotificationSettings");

            migrationBuilder.DropColumn(
                name: "from_user_id",
                table: "Notifications");

            migrationBuilder.DropColumn(
                name: "notification_type_id",
                table: "Notifications");

            migrationBuilder.DropColumn(
                name: "media_status_id",
                table: "Media");

            migrationBuilder.RenameColumn(
                name: "media_id",
                table: "Notifications",
                newName: "target_id");

            migrationBuilder.AddColumn<int>(
                name: "rating",
                table: "WatchlistTVShow",
                type: "int",
                nullable: true);

            migrationBuilder.AddColumn<int>(
                name: "rating",
                table: "WatchlistMovie",
                type: "int",
                nullable: true);

            migrationBuilder.AlterColumn<int>(
                name: "user_role_id",
                table: "Users",
                type: "int",
                nullable: true,
                oldClrType: typeof(int),
                oldType: "int");

            migrationBuilder.AlterColumn<bool>(
                name: "status",
                table: "Users",
                type: "bit",
                nullable: true,
                oldClrType: typeof(bool),
                oldType: "bit");

            migrationBuilder.AlterColumn<string>(
                name: "profile_picture",
                table: "Users",
                type: "nvarchar(max)",
                nullable: false,
                defaultValue: "",
                oldClrType: typeof(string),
                oldType: "nvarchar(max)",
                oldNullable: true);

            migrationBuilder.AlterColumn<DateTime>(
                name: "created_at",
                table: "Users",
                type: "datetime2",
                nullable: true,
                oldClrType: typeof(DateTime),
                oldType: "datetime2");

            migrationBuilder.AlterColumn<string>(
                name: "bio",
                table: "Users",
                type: "nvarchar(max)",
                nullable: false,
                defaultValue: "",
                oldClrType: typeof(string),
                oldType: "nvarchar(max)",
                oldNullable: true);

            migrationBuilder.AddColumn<string>(
                name: "gender",
                table: "Users",
                type: "nvarchar(20)",
                maxLength: 20,
                nullable: true);

            migrationBuilder.AddColumn<string>(
                name: "gender",
                table: "People",
                type: "nvarchar(max)",
                nullable: false,
                defaultValue: "");

            migrationBuilder.AddColumn<string>(
                name: "notification_type",
                table: "NotificationSettings",
                type: "nvarchar(50)",
                maxLength: 50,
                nullable: false,
                defaultValue: "");

            migrationBuilder.AddColumn<string>(
                name: "notification_type",
                table: "Notifications",
                type: "nvarchar(450)",
                nullable: false,
                defaultValue: "");

            migrationBuilder.AlterColumn<string>(
                name: "trailerUrl",
                table: "Media",
                type: "nvarchar(max)",
                nullable: false,
                defaultValue: "",
                oldClrType: typeof(string),
                oldType: "nvarchar(max)",
                oldNullable: true);

            migrationBuilder.AlterColumn<string>(
                name: "state_machine",
                table: "Media",
                type: "nvarchar(max)",
                nullable: true,
                oldClrType: typeof(string),
                oldType: "nvarchar(20)",
                oldMaxLength: 20);

            migrationBuilder.AddColumn<bool>(
                name: "state",
                table: "Media",
                type: "bit",
                nullable: true);

            migrationBuilder.AddColumn<string>(
                name: "status",
                table: "Media",
                type: "nvarchar(max)",
                nullable: false,
                defaultValue: "");

            migrationBuilder.CreateTable(
                name: "Roles",
                columns: table => new
                {
                    role_id = table.Column<int>(type: "int", nullable: false)
                        .Annotation("SqlServer:Identity", "1, 1"),
                    role_name = table.Column<string>(type: "nvarchar(max)", nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_Roles", x => x.role_id);
                });

            migrationBuilder.CreateTable(
                name: "UserSessions",
                columns: table => new
                {
                    session_id = table.Column<int>(type: "int", nullable: false)
                        .Annotation("SqlServer:Identity", "1, 1"),
                    user_id = table.Column<int>(type: "int", nullable: false),
                    ip_address = table.Column<string>(type: "nvarchar(max)", nullable: false),
                    login_time = table.Column<DateTime>(type: "datetime2", nullable: false),
                    logout_time = table.Column<DateTime>(type: "datetime2", nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_UserSessions", x => x.session_id);
                    table.ForeignKey(
                        name: "FK_UserSessions_Users_user_id",
                        column: x => x.user_id,
                        principalTable: "Users",
                        principalColumn: "user_id");
                });

            migrationBuilder.CreateIndex(
                name: "IX_NotificationSettings_user_id_notification_type",
                table: "NotificationSettings",
                columns: new[] { "user_id", "notification_type" },
                unique: true);

            migrationBuilder.CreateIndex(
                name: "IX_Notifications_user_id_notification_type_target_id",
                table: "Notifications",
                columns: new[] { "user_id", "notification_type", "target_id" });

            migrationBuilder.CreateIndex(
                name: "IX_UserSessions_user_id",
                table: "UserSessions",
                column: "user_id");
        }
    }
}
