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
        services.AddDbContext<EstimatorDbContext>((sp, options) =>
            options.UseSqlServer(configuration.GetConnectionString("DefaultConnection") 
                ?? throw new InvalidOperationException("Connection string 'DefaultConnection' not found."),
                sqlOptions => sqlOptions.EnableRetryOnFailure())
            .AddInterceptors(sp.GetRequiredService<AuditInterceptor>()));

        services.AddScoped<IRoleRepository, RoleRepository>();
        services.AddScoped<IWorkstreamRepository, WorkstreamRepository>();
        services.AddScoped<IPersonaRepository, PersonaRepository>();
        services.AddScoped<IEstimateRepository, SqlEstimateRepository>();
        services.AddScoped<IRateCardVersionRepository, RateCardVersionRepository>();
        services.AddScoped<IAuditRepository, SqlAuditRepository>();
        
        return services;
    }
}
