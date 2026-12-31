using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Configuration;
using Microsoft.Extensions.DependencyInjection;
using Pricing.Application;
using Pricing.Infrastructure.Repositories;

namespace Pricing.Infrastructure;

public static class InfrastructureDependencyInjection
{
    public static IServiceCollection AddInfrastructure(this IServiceCollection services, IConfiguration configuration)
    {
        services.AddHttpContextAccessor();
        services.AddScoped<AuditInterceptor>();
        
        var connString = configuration.GetConnectionString("DefaultConnection") 
            ?? throw new InvalidOperationException("Connection string 'DefaultConnection' not found.");

        var useSqlite = configuration.GetValue<bool>("Database:UseSqlite") || 
                        connString.Contains("DataSource", StringComparison.OrdinalIgnoreCase) ||
                        connString.Contains("Data Source", StringComparison.OrdinalIgnoreCase);

        services.AddDbContext<EstimatorDbContext>((sp, options) =>
        {
            if (useSqlite)
            {
                options.UseSqlite(connString);
            }
            else
            {
                options.UseSqlServer(connString, sqlOptions => sqlOptions.EnableRetryOnFailure());
            }
            options.AddInterceptors(sp.GetRequiredService<AuditInterceptor>());
        });

        services.AddScoped<IRoleRepository, RoleRepository>();
        services.AddScoped<IWorkstreamRepository, WorkstreamRepository>();
        services.AddScoped<IPersonaRepository, PersonaRepository>();
        services.AddScoped<IEstimateRepository, SqlEstimateRepository>();
        services.AddScoped<IRateCardVersionRepository, RateCardVersionRepository>();
        services.AddScoped<IAuditRepository, SqlAuditRepository>();
        
        return services;
    }
}
