using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace Pricing.Infrastructure.Migrations
{
    /// <inheritdoc />
    public partial class AddCanRePriceToPersona : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.AddColumn<bool>(
                name: "CanRePrice",
                table: "Personas",
                type: "bit",
                nullable: false,
                defaultValue: false);

            migrationBuilder.UpdateData(
                table: "Personas",
                keyColumn: "Code",
                keyValue: "BidViewer",
                column: "CanRePrice",
                value: false);

            migrationBuilder.UpdateData(
                table: "Personas",
                keyColumn: "Code",
                keyValue: "CommercialDirector",
                column: "CanRePrice",
                value: true);

            migrationBuilder.UpdateData(
                table: "Personas",
                keyColumn: "Code",
                keyValue: "DeliveryManager",
                column: "CanRePrice",
                value: true);
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            // [AllowDestructiveMigration] Rollback of added CanRePrice column
            migrationBuilder.DropColumn(
                name: "CanRePrice",
                table: "Personas");
        }
    }
}
