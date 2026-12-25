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
        services.AddDbContext<EstimatorDbContext>(options =>
            options.UseSqlServer(configuration.GetConnectionString("DefaultConnection") ?? EstimatorDbContext.GetDefaultConnectionString()));

        services.AddScoped<IRoleRepository, RoleRepository>();
        services.AddScoped<IWorkstreamRepository, WorkstreamRepository>();
        services.AddScoped<IPersonaRepository, PersonaRepository>();
        services.AddScoped<IEstimateRepository, SqlEstimateRepository>();
        
        return services;
    }
}
