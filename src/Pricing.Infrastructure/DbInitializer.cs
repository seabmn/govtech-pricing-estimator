using Microsoft.EntityFrameworkCore;
using Pricing.Domain;

namespace Pricing.Infrastructure;

public static class DbInitializer
{
    public static async Task SeedAsync(EstimatorDbContext context, CancellationToken cancellationToken = default)
    {
        if (context.Database.IsRelational())
        {
            await context.Database.MigrateAsync(cancellationToken);
        }

        // 1. Seed RoleRates
        var defaultRoles = new Dictionary<string, decimal>(StringComparer.OrdinalIgnoreCase)
        {
            ["Junior Dev"] = 450m,
            ["Senior Dev"] = 650m,
            ["Principal Architect"] = 850m,
            ["Delivery / Project Manager"] = 750m,
            ["UX Designer"] = 600m,
            ["QA Tester"] = 500m,
            ["Business Analyst"] = 575m
        };

        foreach (var kvp in defaultRoles)
        {
            var existing = await context.RoleRates.FindAsync(new object[] { kvp.Key }, cancellationToken);
            if (existing == null)
            {
                context.RoleRates.Add(new RoleRateEntity { Name = kvp.Key, DayRate = kvp.Value });
            }
            else if (existing.DayRate != kvp.Value)
            {
                existing.DayRate = kvp.Value;
            }
        }

        // 2. Seed Workstreams
        var defaultWorkstreams = new[]
        {
            new WorkstreamEntity { Name = "Discovery", SortOrder = 1 },
            new WorkstreamEntity { Name = "Alpha", SortOrder = 2 },
            new WorkstreamEntity { Name = "Beta", SortOrder = 3 },
            new WorkstreamEntity { Name = "Live", SortOrder = 4 }
        };

        foreach (var ws in defaultWorkstreams)
        {
            var existing = await context.Workstreams.FirstOrDefaultAsync(w => w.Name == ws.Name, cancellationToken);
            if (existing == null)
            {
                context.Workstreams.Add(ws);
            }
            else
            {
                existing.SortOrder = ws.SortOrder;
            }
        }

        await context.SaveChangesAsync(cancellationToken);

        // 3. Seed Sample Estimates if empty
        if (!await context.Estimates.AnyAsync(cancellationToken))
        {
            var estimate1 = new Estimate
            {
                Id = Guid.NewGuid(),
                Title = "GOV.UK Digital Service Standard Discovery & Alpha",
                DiscountPercent = 0m,
                ContingencyPercent = 15m,
                VatPercent = 20m,
                CreatedAt = DateTime.UtcNow.AddDays(-5),
                Allocations = new List<EstimateAllocation>
                {
                    new EstimateAllocation { Id = Guid.NewGuid(), Workstream = "Discovery", Role = "Principal Architect", Days = 10, DayRate = 850m },
                    new EstimateAllocation { Id = Guid.NewGuid(), Workstream = "Discovery", Role = "Delivery Lead", Days = 15, DayRate = 750m },
                    new EstimateAllocation { Id = Guid.NewGuid(), Workstream = "Alpha", Role = "Senior Dev", Days = 40, DayRate = 650m },
                    new EstimateAllocation { Id = Guid.NewGuid(), Workstream = "Alpha", Role = "Junior Dev", Days = 60, DayRate = 450m }
                }
            };

            var estimate2 = new Estimate
            {
                Id = Guid.NewGuid(),
                Title = "HMRC Public Service Beta & Live Implementation",
                DiscountPercent = 5m,
                ContingencyPercent = 15m,
                VatPercent = 20m,
                CreatedAt = DateTime.UtcNow.AddDays(-2),
                Allocations = new List<EstimateAllocation>
                {
                    new EstimateAllocation { Id = Guid.NewGuid(), Workstream = "Beta", Role = "Principal Architect", Days = 20, DayRate = 850m },
                    new EstimateAllocation { Id = Guid.NewGuid(), Workstream = "Beta", Role = "Senior Dev", Days = 80, DayRate = 650m },
                    new EstimateAllocation { Id = Guid.NewGuid(), Workstream = "Beta", Role = "Junior Dev", Days = 100, DayRate = 450m },
                    new EstimateAllocation { Id = Guid.NewGuid(), Workstream = "Live", Role = "Delivery Lead", Days = 30, DayRate = 750m }
                }
            };

            context.Estimates.AddRange(estimate1, estimate2);
            await context.SaveChangesAsync(cancellationToken);
        }
    }
}
