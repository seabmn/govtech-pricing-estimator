using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Design;

namespace Pricing.Infrastructure
{
    public class DesignTimeEstimatorDbContextFactory : IDesignTimeDbContextFactory<EstimatorDbContext>
    {
        public EstimatorDbContext CreateDbContext(string[] args)
        {
            var optionsBuilder = new DbContextOptionsBuilder<EstimatorDbContext>();
            var connectionString = "Server=localhost;Database=GovTechEstimator_AB1052A;Trusted_Connection=True;TrustServerCertificate=True";
            optionsBuilder.UseSqlServer(connectionString);
            return new EstimatorDbContext(optionsBuilder.Options);
        }
    }
}
