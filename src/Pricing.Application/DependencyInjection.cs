using Microsoft.Extensions.DependencyInjection;
using Pricing.Application;

namespace Microsoft.Extensions.DependencyInjection;

public static class ApplicationDependencyInjection
{
    public static IServiceCollection AddApplication(this IServiceCollection services)
    {
        services.AddScoped<IRoleService, RoleService>();
        services.AddScoped<IWorkstreamService, WorkstreamService>();
        services.AddScoped<IPersonaService, PersonaService>();
        services.AddScoped<IEstimateService, EstimateService>();
        services.AddScoped<IRateCardVersionService, RateCardVersionService>();
        return services;
    }
}
