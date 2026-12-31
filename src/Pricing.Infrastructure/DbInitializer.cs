using Microsoft.EntityFrameworkCore;
using Pricing.Domain;

namespace Pricing.Infrastructure;

public static class DbInitializer
{
    public static async Task SeedAsync(EstimatorDbContext context, CancellationToken cancellationToken = default)
    {
        if (context.Database.IsRelational())
        {
            if (context.Database.ProviderName?.Contains("Sqlite", StringComparison.OrdinalIgnoreCase) == true)
            {
                await context.Database.EnsureCreatedAsync(cancellationToken);
            }
            else
            {
                try
                {
                    await context.Database.MigrateAsync(cancellationToken);
                }
                catch
                {
                    await context.Database.EnsureCreatedAsync(cancellationToken);
                }
            }
        }
        else
        {
            await context.Database.EnsureCreatedAsync(cancellationToken);
        }

        // 1. Ensure a default RateCardVersion (v1.0) exists
        var defaultVersion = await context.RateCardVersions
            .Include(v => v.RoleRates)
            .FirstOrDefaultAsync(v => v.VersionLabel == "v1.0", cancellationToken);

        if (defaultVersion == null)
        {
            defaultVersion = new RateCardVersionEntity
            {
                Id = Guid.NewGuid(),
                VersionLabel = "v1.0",
                EffectiveFromUtc = DateTime.UtcNow.AddMonths(-1),
                DefaultAnnualUpliftPercent = 5.00m,
                IsLocked = false,
                CreatedByPersona = "CommercialDirector"
            };
            context.RateCardVersions.Add(defaultVersion);
            await context.SaveChangesAsync(cancellationToken);
        }

        // 2. Seed RoleRates for default RateCardVersion
        var defaultRoles = new Dictionary<string, (decimal rate, string sfia, string desc)>(StringComparer.OrdinalIgnoreCase)
        {
            ["Junior Dev"] = (450m, "Level 3", "Assists in software development and coding under supervision."),
            ["Senior Dev"] = (650m, "Level 4", "Designs, codes, and tests complex software components independently."),
            ["Principal Architect"] = (850m, "Level 6", "Provides technical leadership, architecture strategy, and governance."),
            ["Delivery / Project Manager"] = (750m, "Level 5", "Manages multidisciplinary agile delivery teams and stakeholder engagement."),
            ["UX Designer"] = (600m, "Level 4", "Designs user interfaces and user experience journeys."),
            ["QA Tester"] = (500m, "Level 3", "Executes software testing and quality assurance."),
            ["Business Analyst"] = (575m, "Level 4", "Gathers business requirements and defines functional specifications.")
        };

        foreach (var kvp in defaultRoles)
        {
            var existing = await context.RoleRates
                .FirstOrDefaultAsync(r => r.RateCardVersionId == defaultVersion.Id && r.Name == kvp.Key, cancellationToken);
            if (existing == null)
            {
                context.RoleRates.Add(new RoleRateEntity
                {
                    RateCardVersion = defaultVersion,
                    RateCardVersionId = defaultVersion.Id,
                    Name = kvp.Key,
                    DayRate = kvp.Value.rate,
                    SfiaLevel = kvp.Value.sfia,
                    Description = kvp.Value.desc
                });
            }
            else
            {
                existing.DayRate = kvp.Value.rate;
                existing.SfiaLevel = kvp.Value.sfia;
                existing.Description = kvp.Value.desc;
            }
        }

        // 3. Seed Workstreams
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

        // 4. Assign RateCardVersionId to any estimates lacking it, or seed sample estimates if empty
        var estimatesWithoutVersion = await context.Estimates
            .Where(e => e.RateCardVersionId == null || e.RateCardVersionId == Guid.Empty)
            .ToListAsync(cancellationToken);

        foreach (var est in estimatesWithoutVersion)
        {
            est.RateCardVersionId = defaultVersion.Id;
        }

        if (estimatesWithoutVersion.Count > 0)
        {
            await context.SaveChangesAsync(cancellationToken);
        }

        if (!context.Database.ProviderName?.Contains("Sqlite", StringComparison.OrdinalIgnoreCase) == true && !await context.Estimates.AnyAsync(cancellationToken))
        {
            var estimate1 = new Estimate
            {
                Id = Guid.NewGuid(),
                RowVersion = new byte[8],
                Title = "GOV.UK Digital Service Standard Discovery & Alpha",
                RateCardVersionId = defaultVersion.Id,
                DiscountPercent = 0m,
                ContingencyPercent = 15m,
                VatPercent = 20m,
                CreatedAt = DateTime.UtcNow.AddDays(-5),
                Allocations = new List<EstimateAllocation>
                {
                    new EstimateAllocation { Id = Guid.NewGuid(), Workstream = "Discovery", Role = "Principal Architect", Days = 10, DayRate = 850m },
                    new EstimateAllocation { Id = Guid.NewGuid(), Workstream = "Discovery", Role = "Delivery / Project Manager", Days = 15, DayRate = 750m },
                    new EstimateAllocation { Id = Guid.NewGuid(), Workstream = "Alpha", Role = "Senior Dev", Days = 40, DayRate = 650m },
                    new EstimateAllocation { Id = Guid.NewGuid(), Workstream = "Alpha", Role = "Junior Dev", Days = 60, DayRate = 450m }
                }
            };

            var estimate2 = new Estimate
            {
                Id = Guid.NewGuid(),
                RowVersion = new byte[8],
                Title = "HMRC Public Service Beta & Live Implementation",
                RateCardVersionId = defaultVersion.Id,
                DiscountPercent = 5m,
                ContingencyPercent = 15m,
                VatPercent = 20m,
                CreatedAt = DateTime.UtcNow.AddDays(-2),
                Allocations = new List<EstimateAllocation>
                {
                    new EstimateAllocation { Id = Guid.NewGuid(), Workstream = "Beta", Role = "Principal Architect", Days = 20, DayRate = 850m },
                    new EstimateAllocation { Id = Guid.NewGuid(), Workstream = "Beta", Role = "Senior Dev", Days = 80, DayRate = 650m },
                    new EstimateAllocation { Id = Guid.NewGuid(), Workstream = "Beta", Role = "Junior Dev", Days = 100, DayRate = 450m },
                    new EstimateAllocation { Id = Guid.NewGuid(), Workstream = "Live", Role = "Delivery / Project Manager", Days = 30, DayRate = 750m }
                }
            };

            context.Estimates.AddRange(estimate1, estimate2);
            await context.SaveChangesAsync(cancellationToken);
        }
    }
}
