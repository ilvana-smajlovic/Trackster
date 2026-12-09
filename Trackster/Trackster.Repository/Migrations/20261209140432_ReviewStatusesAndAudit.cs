using System;
using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

#pragma warning disable CA1814 // Prefer jagged arrays over multidimensional

namespace Trackster.Repository.Migrations
{
    /// <inheritdoc />
    public partial class ReviewStatusesAndAudit : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.AddColumn<string>(
                name: "rejection_reason",
                table: "Reviews",
                type: "nvarchar(500)",
                maxLength: 500,
                nullable: true);

            migrationBuilder.AddColumn<int>(
                name: "review_status_id",
                table: "Reviews",
                type: "int",
                nullable: false,
                defaultValue: 1);

            // Approved reviews keep their status; the rest were waiting (rejected ones used to be deleted)
            migrationBuilder.Sql("UPDATE Reviews SET review_status_id = 2 WHERE isApproved = 1");

            migrationBuilder.DropColumn(
                name: "isApproved",
                table: "Reviews");

            migrationBuilder.AddColumn<DateTime>(
                name: "reviewed_at",
                table: "Reviews",
                type: "datetime2",
                nullable: true);

            migrationBuilder.AddColumn<int>(
                name: "reviewed_by_user_id",
                table: "Reviews",
                type: "int",
                nullable: true);

            migrationBuilder.CreateTable(
                name: "ReviewStatuses",
                columns: table => new
                {
                    review_status_id = table.Column<int>(type: "int", nullable: false)
                        .Annotation("SqlServer:Identity", "1, 1"),
                    status_name = table.Column<string>(type: "nvarchar(50)", maxLength: 50, nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_ReviewStatuses", x => x.review_status_id);
                });

            migrationBuilder.InsertData(
                table: "ReviewStatuses",
                columns: new[] { "review_status_id", "status_name" },
                values: new object[,]
                {
                    { 1, "Pending" },
                    { 2, "Approved" },
                    { 3, "Rejected" }
                });

            migrationBuilder.CreateIndex(
                name: "IX_Reviews_review_status_id",
                table: "Reviews",
                column: "review_status_id");

            migrationBuilder.CreateIndex(
                name: "IX_Reviews_reviewed_by_user_id",
                table: "Reviews",
                column: "reviewed_by_user_id");

            migrationBuilder.CreateIndex(
                name: "IX_ReviewStatuses_status_name",
                table: "ReviewStatuses",
                column: "status_name",
                unique: true);

            migrationBuilder.AddForeignKey(
                name: "FK_Reviews_ReviewStatuses_review_status_id",
                table: "Reviews",
                column: "review_status_id",
                principalTable: "ReviewStatuses",
                principalColumn: "review_status_id");

            migrationBuilder.AddForeignKey(
                name: "FK_Reviews_Users_reviewed_by_user_id",
                table: "Reviews",
                column: "reviewed_by_user_id",
                principalTable: "Users",
                principalColumn: "user_id");
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.AddColumn<bool>(
                name: "isApproved",
                table: "Reviews",
                type: "bit",
                nullable: true);

            migrationBuilder.Sql("UPDATE Reviews SET isApproved = 1 WHERE review_status_id = 2");

            migrationBuilder.DropForeignKey(
                name: "FK_Reviews_ReviewStatuses_review_status_id",
                table: "Reviews");

            migrationBuilder.DropForeignKey(
                name: "FK_Reviews_Users_reviewed_by_user_id",
                table: "Reviews");

            migrationBuilder.DropTable(
                name: "ReviewStatuses");

            migrationBuilder.DropIndex(
                name: "IX_Reviews_review_status_id",
                table: "Reviews");

            migrationBuilder.DropIndex(
                name: "IX_Reviews_reviewed_by_user_id",
                table: "Reviews");

            migrationBuilder.DropColumn(
                name: "rejection_reason",
                table: "Reviews");

            migrationBuilder.DropColumn(
                name: "review_status_id",
                table: "Reviews");

            migrationBuilder.DropColumn(
                name: "reviewed_at",
                table: "Reviews");

            migrationBuilder.DropColumn(
                name: "reviewed_by_user_id",
                table: "Reviews");
        }
    }
}
