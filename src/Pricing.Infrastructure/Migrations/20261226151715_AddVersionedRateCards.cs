using System;
using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

#pragma warning disable CA1814 // Prefer jagged arrays over multidimensional

namespace Pricing.Infrastructure.Migrations
{
    /// <inheritdoc />
    public partial class AddVersionedRateCards : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.CreateTable(
                name: "RateCardVersions",
                columns: table => new
                {
                    Id = table.Column<Guid>(type: "uniqueidentifier", nullable: false),
                    VersionLabel = table.Column<string>(type: "nvarchar(50)", maxLength: 50, nullable: false),
                    EffectiveFromUtc = table.Column<DateTime>(type: "datetime2", nullable: false),
                    DefaultAnnualUpliftPercent = table.Column<decimal>(type: "decimal(18,2)", precision: 18, scale: 2, nullable: false),
                    IsLocked = table.Column<bool>(type: "bit", nullable: false),
                    CreatedByPersona = table.Column<string>(type: "nvarchar(100)", maxLength: 100, nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_RateCardVersions", x => x.Id);
                });

            migrationBuilder.Sql("IF NOT EXISTS (SELECT 1 FROM RateCardVersions WHERE Id = '00000000-0000-0000-0000-000000000000') INSERT INTO RateCardVersions (Id, VersionLabel, EffectiveFromUtc, DefaultAnnualUpliftPercent, IsLocked, CreatedByPersona) VALUES ('00000000-0000-0000-0000-000000000000', 'v1.0', GETUTCDATE(), 5.00, 1, 'CommercialDirector');");

            // [AllowDestructiveMigration]
            migrationBuilder.DropPrimaryKey(
                name: "PK_RoleRates",
                table: "RoleRates");

            migrationBuilder.AddColumn<Guid>(
                name: "RateCardVersionId",
                table: "RoleRates",
                type: "uniqueidentifier",
                nullable: false,
                defaultValue: Guid.Empty);

            migrationBuilder.AddColumn<string>(
                name: "Description",
                table: "RoleRates",
                type: "nvarchar(500)",
                maxLength: 500,
                nullable: false,
                defaultValue: "");

            migrationBuilder.AddColumn<string>(
                name: "SfiaLevel",
                table: "RoleRates",
                type: "nvarchar(50)",
                maxLength: 50,
                nullable: false,
                defaultValue: "");

            migrationBuilder.AddColumn<Guid>(
                name: "RateCardVersionId",
                table: "Estimates",
                type: "uniqueidentifier",
                nullable: true);

            migrationBuilder.AddPrimaryKey(
                name: "PK_RoleRates",
                table: "RoleRates",
                columns: new[] { "RateCardVersionId", "Name" });

            migrationBuilder.CreateIndex(
                name: "IX_Estimates_RateCardVersionId",
                table: "Estimates",
                column: "RateCardVersionId");

            migrationBuilder.AddForeignKey(
                name: "FK_Estimates_RateCardVersions_RateCardVersionId",
                table: "Estimates",
                column: "RateCardVersionId",
                principalTable: "RateCardVersions",
                principalColumn: "Id",
                onDelete: ReferentialAction.Restrict);

            migrationBuilder.AddForeignKey(
                name: "FK_RoleRates_RateCardVersions_RateCardVersionId",
                table: "RoleRates",
                column: "RateCardVersionId",
                principalTable: "RateCardVersions",
                principalColumn: "Id",
                onDelete: ReferentialAction.Cascade);
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            // [AllowDestructiveMigration]
            migrationBuilder.DropForeignKey(
                name: "FK_Estimates_RateCardVersions_RateCardVersionId",
                table: "Estimates");

            // [AllowDestructiveMigration]
            migrationBuilder.DropForeignKey(
                name: "FK_RoleRates_RateCardVersions_RateCardVersionId",
                table: "RoleRates");

            // [AllowDestructiveMigration]
            migrationBuilder.DropTable(
                name: "RateCardVersions");

            // [AllowDestructiveMigration]
            migrationBuilder.DropPrimaryKey(
                name: "PK_RoleRates",
                table: "RoleRates");

            migrationBuilder.DropIndex(
                name: "IX_Estimates_RateCardVersionId",
                table: "Estimates");

            // [AllowDestructiveMigration]
            migrationBuilder.DropColumn(
                name: "RateCardVersionId",
                table: "RoleRates");

            // [AllowDestructiveMigration]
            migrationBuilder.DropColumn(
                name: "Description",
                table: "RoleRates");

            // [AllowDestructiveMigration]
            migrationBuilder.DropColumn(
                name: "SfiaLevel",
                table: "RoleRates");

            // [AllowDestructiveMigration]
            migrationBuilder.DropColumn(
                name: "RateCardVersionId",
                table: "Estimates");

            migrationBuilder.AddPrimaryKey(
                name: "PK_RoleRates",
                table: "RoleRates",
                column: "Name");
        }
    }
}
