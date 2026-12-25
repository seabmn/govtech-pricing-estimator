using Microsoft.EntityFrameworkCore;

namespace Pricing.Infrastructure;

public class EstimatorDbContext : DbContext
{
    public const string DefaultConnectionString = "Server=localhost;Database=GovTechEstimator;Trusted_Connection=True;TrustServerCertificate=True";

    public DbSet<Estimate> Estimates => Set<Estimate>();
    public DbSet<EstimateAllocation> EstimateAllocations => Set<EstimateAllocation>();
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
            optionsBuilder.UseSqlServer(DefaultConnectionString);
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
