using System.IO;
using System.Linq;
using Xunit;

namespace Pricing.Tests;

public class MigrationSafetyTests
{
    private static string GetRootPath()
    {
        return Path.GetFullPath(Path.Combine(AppDomain.CurrentDomain.BaseDirectory, "../../../../../"));
    }

    [Fact]
    public void Migrations_ShouldNotContainDestructiveActions_WithoutJustification()
    {
        var migrationPath = Path.Combine(GetRootPath(), "src", "Pricing.Infrastructure", "Migrations");
        var migrationFiles = Directory.GetFiles(migrationPath, "*.cs")
            .Where(f => !f.EndsWith("Designer.cs") && !f.Contains("InitialMigration"))
            .ToList();

        foreach (var file in migrationFiles)
        {
            var content = File.ReadAllText(file);
            var lines = content.Split('\n');
            for (int i = 0; i < lines.Length; i++)
            {
                var line = lines[i];
                if (line.Contains("DropTable(") || line.Contains("DropColumn(") || line.Contains("TRUNCATE") || line.Contains("DELETE FROM"))
                {
                    // Check if previous line has justification
                    bool hasJustification = false;
                    if (i > 0 && lines[i - 1].Contains("[AllowDestructiveMigration]"))
                    {
                        hasJustification = true;
                    }
                    
                    Assert.True(hasJustification, $"Destructive action found in {Path.GetFileName(file)} at line {i + 1} without [AllowDestructiveMigration] justification.");
                }
            }
        }
    }

    [Fact]
    public void InfrastructureAndApi_ShouldNotContainEnsureDeleted()
    {
        var root = GetRootPath();
        var pathsToScan = new[] { Path.Combine(root, "src", "Pricing.Infrastructure"), Path.Combine(root, "src", "Pricing.Api") };
        foreach (var path in pathsToScan)
        {
            var files = Directory.GetFiles(path, "*.cs", SearchOption.AllDirectories);
            foreach (var file in files)
            {
                var content = File.ReadAllText(file);
                Assert.DoesNotContain("EnsureDeleted(", content);
            }
        }
    }
}
