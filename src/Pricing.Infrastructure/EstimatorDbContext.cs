using Microsoft.EntityFrameworkCore;
using Pricing.Domain.Entities;

namespace Pricing.Infrastructure;

public class EstimatorDbContext : DbContext
{
    public const string DefaultConnectionString = "Server=localhost;Database=GovTechEstimator_AB1053A;Trusted_Connection=True;TrustServerCertificate=True";
    public DbSet<Estimate> Estimates => Set<Estimate>();
    public DbSet<EstimateAllocation> EstimateAllocations => Set<EstimateAllocation>();
    public DbSet<PersonaEntity> Personas => Set<PersonaEntity>();
    public DbSet<RoleRateEntity> RoleRates => Set<RoleRateEntity>();
    public DbSet<WorkstreamEntity> Workstreams => Set<WorkstreamEntity>();
    public DbSet<RateCardVersionEntity> RateCardVersions => Set<RateCardVersionEntity>();
    public DbSet<AuditEntry> AuditEntries => Set<AuditEntry>();

    public EstimatorDbContext()
    {
    }

    public EstimatorDbContext(DbContextOptions<EstimatorDbContext> options)
        : base(options)
    {
    }

    protected override void OnConfiguring(DbContextOptionsBuilder optionsBuilder)
    {
        // Connection string is configured via dependency injection.
        optionsBuilder.ConfigureWarnings(w => w.Ignore(Microsoft.EntityFrameworkCore.Diagnostics.RelationalEventId.PendingModelChangesWarning));
    }

    protected override void OnModelCreating(ModelBuilder modelBuilder)
    {
        base.OnModelCreating(modelBuilder);

        modelBuilder.Entity<Estimate>(entity =>
        {
            entity.HasKey(e => e.Id);
            entity.Property(e => e.Title).IsRequired().HasMaxLength(200);
            entity.Property(e => e.Model).HasConversion<string>().HasMaxLength(50);
            entity.Property(e => e.RiskFactors).HasConversion(
                v => string.Join(",", v),
                v => string.IsNullOrEmpty(v) ? new List<string>() : v.Split(',', StringSplitOptions.RemoveEmptyEntries).ToList()
            ).HasMaxLength(1000);
            entity.Property(e => e.IsLocked);
            entity.HasIndex(e => e.Title).IsUnique(); if (Database.IsSqlite()) { entity.Property(e => e.RowVersion).ValueGeneratedNever(); }
            entity.HasMany(e => e.Allocations)
                  .WithOne(a => a.Estimate)
                  .HasForeignKey(a => a.EstimateId)
                  .OnDelete(DeleteBehavior.Cascade);
            entity.HasOne(e => e.RateCardVersion)
                  .WithMany(v => v.Estimates)
                  .HasForeignKey(e => e.RateCardVersionId)
                  .IsRequired(false)
                  .OnDelete(DeleteBehavior.Restrict);
        });

        modelBuilder.Entity<RateCardVersionEntity>(entity =>
        {
            entity.HasKey(e => e.Id);
            entity.Property(e => e.VersionLabel).IsRequired().HasMaxLength(50);
            entity.Property(e => e.DefaultAnnualUpliftPercent).HasPrecision(18, 2);
            entity.Property(e => e.CreatedByPersona).HasMaxLength(100);
            entity.HasMany(e => e.RoleRates)
                  .WithOne(r => r.RateCardVersion)
                  .HasForeignKey(r => r.RateCardVersionId)
                  .OnDelete(DeleteBehavior.Cascade);
            entity.HasMany(e => e.Estimates)
                  .WithOne(e => e.RateCardVersion)
                  .HasForeignKey(e => e.RateCardVersionId)
                  .OnDelete(DeleteBehavior.Restrict);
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
            new PersonaEntity { Code = "BidViewer", Name = "Bid Reviewer", Description = "Read-only access: browse estimates and rate card, inspect estimates, cannot save/delete or edit discounts.", CanSave = false, CanDelete = false, CanEditRateCard = false, CanRePrice = false, MaxDiscount = 0m },
            new PersonaEntity { Code = "DeliveryManager", Name = "Delivery Manager", Description = "Can build, save, and edit allocations up to 10% max discount.", CanSave = true, CanDelete = false, CanEditRateCard = false, CanRePrice = true, MaxDiscount = 10m },
            new PersonaEntity { Code = "CommercialDirector", Name = "Commercial Director", Description = "Full access: unrestricted discount %, delete saved estimates, and edit day rates on rate card.", CanSave = true, CanDelete = true, CanEditRateCard = true, CanRePrice = true, MaxDiscount = 100m }
        );

        modelBuilder.Entity<RoleRateEntity>(entity =>
        {
            entity.HasKey(r => new { r.RateCardVersionId, r.Name });
            entity.Property(r => r.Name).IsRequired().HasMaxLength(100);
            entity.Property(r => r.DayRate).HasPrecision(18, 2);
            entity.Property(r => r.SfiaLevel).HasMaxLength(50);
            entity.Property(r => r.Description).HasMaxLength(500);
        });

        modelBuilder.Entity<WorkstreamEntity>(entity =>
        {
            entity.HasKey(w => w.Id);
            entity.Property(w => w.Name).IsRequired().HasMaxLength(100);
        });

        modelBuilder.Entity<AuditEntry>(entity =>
        {
            entity.HasKey(a => a.Id);
            entity.Property(a => a.ActorPersona).IsRequired().HasMaxLength(100);
            entity.Property(a => a.Action).IsRequired().HasMaxLength(50);
            entity.Property(a => a.BeforeGrossTotal).HasPrecision(18, 2);
            entity.Property(a => a.AfterGrossTotal).HasPrecision(18, 2);
            entity.Property(a => a.Summary).IsRequired().HasMaxLength(1000);
            entity.Property(a => a.CorrelationId).HasMaxLength(100);
        });
    }
}

