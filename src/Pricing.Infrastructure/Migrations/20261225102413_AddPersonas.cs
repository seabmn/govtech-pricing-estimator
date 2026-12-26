using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

#pragma warning disable CA1814 // Prefer jagged arrays over multidimensional

namespace Pricing.Infrastructure.Migrations
{
    /// <inheritdoc />
    public partial class AddPersonas : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.CreateTable(
                name: "Personas",
                columns: table => new
                {
                    Code = table.Column<string>(type: "nvarchar(50)", maxLength: 50, nullable: false),
                    Name = table.Column<string>(type: "nvarchar(100)", maxLength: 100, nullable: false),
                    Description = table.Column<string>(type: "nvarchar(500)", maxLength: 500, nullable: false),
                    CanSave = table.Column<bool>(type: "bit", nullable: false),
                    CanDelete = table.Column<bool>(type: "bit", nullable: false),
                    CanEditRateCard = table.Column<bool>(type: "bit", nullable: false),
                    MaxDiscount = table.Column<decimal>(type: "decimal(18,2)", precision: 18, scale: 2, nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_Personas", x => x.Code);
                });

            migrationBuilder.InsertData(
                table: "Personas",
                columns: new[] { "Code", "CanDelete", "CanEditRateCard", "CanSave", "Description", "MaxDiscount", "Name" },
                values: new object[,]
                {
                    { "BidViewer", false, false, false, "Read-only access: browse estimates and rate card, inspect estimates, cannot save/delete or edit discounts.", 0m, "Bid Reviewer" },
                    { "CommercialDirector", true, true, true, "Full access: unrestricted discount %, delete saved estimates, and edit day rates on rate card.", 100m, "Commercial Director" },
                    { "DeliveryManager", false, false, true, "Can build, save, and edit allocations up to 10% max discount.", 10m, "Delivery Manager" }
                });
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            // [AllowDestructiveMigration]
            migrationBuilder.DropTable(
                name: "Personas");
        }
    }
}
