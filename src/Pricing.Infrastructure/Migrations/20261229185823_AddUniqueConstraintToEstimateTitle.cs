using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace Pricing.Infrastructure.Migrations
{
    /// <inheritdoc />
    public partial class AddUniqueConstraintToEstimateTitle : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
                        migrationBuilder.Sql(@"
                WITH Ranked AS (
                    SELECT Id, Title, ROW_NUMBER() OVER (PARTITION BY LOWER(LTRIM(RTRIM(Title))) ORDER BY CreatedAt ASC, Id ASC) AS rn
                    FROM Estimates
                )
                UPDATE Ranked SET Title = LEFT(Title, 185) + ' v' + CAST(rn AS nvarchar(10)) WHERE rn > 1;
            ");
            migrationBuilder.CreateIndex(
                name: "IX_Estimates_Title",
                table: "Estimates",
                column: "Title",
                unique: true);
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropIndex(
                name: "IX_Estimates_Title",
                table: "Estimates");
        }
    }
}

