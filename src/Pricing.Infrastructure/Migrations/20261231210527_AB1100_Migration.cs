using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace Pricing.Infrastructure.Migrations
{
    /// <inheritdoc />
    public partial class AB1100_Migration : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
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
            migrationBuilder.UpdateData(
                table: "Personas",
                keyColumn: "Code",
                keyValue: "CommercialDirector",
                column: "CanRePrice",
                value: false);

            migrationBuilder.UpdateData(
                table: "Personas",
                keyColumn: "Code",
                keyValue: "DeliveryManager",
                column: "CanRePrice",
                value: false);
        }
    }
}
