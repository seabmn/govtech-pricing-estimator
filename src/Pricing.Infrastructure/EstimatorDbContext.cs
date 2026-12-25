using Microsoft.EntityFrameworkCore;

namespace Pricing.Infrastructure;

public class EstimatorDbContext : DbContext
{
    public static string GetDefaultConnectionString()
    {
        var connectionString = Environment.GetEnvironmentVariable("GovTechEstimator_AB1060");
        if (!string.IsNullOrEmpty(connectionString))
        {
            return connectionString;
        }
        return "Server=localhost;Database=GovTechEstimator;Trusted_Connection=True;TrustServerCertificate=True";
    }

    public DbSet<Estimate> Estimates => Set<Estimate>();
    public DbSet<EstimateAllocation> EstimateAllocations => Set<EstimateAllocation>();
    public DbSet<PersonaEntity> Personas => Set<PersonaEntity>();
    public DbSet<RoleRateEntity> RoleRates => Set<RoleRateEntity>();
    public DbSet<WorkstreamEntity> Workstreams => Set<WorkstreamEntity>();

    public EstimatorDbContext()
    {
    }

    public EstimatorDbContext(DbContextOptions<EstimatorDbContext> options)
        : base(options)
    {
    }

    protected override void OnConfiguring(DbContextOptionsBuilder optionsBuilder)
    {
        if (!optionsBuilder.IsConfigured)
        {
            optionsBuilder.UseSqlServer(GetDefaultConnectionString());
        }
    }

    protected override void OnModelCreating(ModelBuilder modelBuilder)
    {
        base.OnModelCreating(modelBuilder);

        modelBuilder.Entity<Estimate>(entity =>
        {
            entity.HasKey(e => e.Id);
            entity.Property(e => e.Title).IsRequired().HasMaxLength(200);
            entity.HasMany(e => e.Allocations)
                  .WithOne(a => a.Estimate)
                  .HasForeignKey(a => a.EstimateId)
                  .OnDelete(DeleteBehavior.Cascade);
        });

        modelBuilder.Entity<EstimateAllocation>(entity =>
        {
            entity.HasKey(a => a.Id);
            entity.Property(a => a.Workstream).IsRequired().HasMaxLength(100);
            entity.Property(a => a.Role).IsRequired().HasMaxLength(100);
        });

        modelBuilder.Entity<PersonaEntity>(entity =>
        {
            entity.HasKey(p => p.Code);
            entity.Property(p => p.Code).IsRequired().HasMaxLength(50);
            entity.Property(p => p.Name).IsRequired().HasMaxLength(100);
            entity.Property(p => p.Description).HasMaxLength(500);
            entity.Property(p => p.MaxDiscount).HasPrecision(18, 2);
        });

        modelBuilder.Entity<PersonaEntity>().HasData(
            new PersonaEntity { Code = "BidViewer", Name = "Bid Reviewer", Description = "Read-only access: browse estimates and rate card, inspect estimates, cannot save/delete or edit discounts.", CanSave = false, CanDelete = false, CanEditRateCard = false, MaxDiscount = 0m },
            new PersonaEntity { Code = "DeliveryManager", Name = "Delivery Manager", Description = "Can build, save, and edit allocations up to 10% max discount.", CanSave = true, CanDelete = false, CanEditRateCard = false, MaxDiscount = 10m },
            new PersonaEntity { Code = "CommercialDirector", Name = "Commercial Director", Description = "Full access: unrestricted discount %, delete saved estimates, and edit day rates on rate card.", CanSave = true, CanDelete = true, CanEditRateCard = true, MaxDiscount = 100m }
        );

        modelBuilder.Entity<RoleRateEntity>(entity =>
        {
            entity.HasKey(r => r.Name);
            entity.Property(r => r.Name).IsRequired().HasMaxLength(100);
            entity.Property(r => r.DayRate).HasPrecision(18, 2);
        });

        modelBuilder.Entity<WorkstreamEntity>(entity =>
        {
            entity.HasKey(w => w.Id);
            entity.Property(w => w.Name).IsRequired().HasMaxLength(100);
        });
    }
}
