using System.Reflection;
using Pricing.Domain;
using Pricing.Application;
using Pricing.Infrastructure;
using Pricing.Api;

namespace Pricing.Tests;

public class ArchitectureTests
{
    [Fact]
    public void Domain_HasNoDependenciesOnOtherAssemblies()
    {
        var domainAssembly = typeof(PricingCalculator).Assembly;
        var referencedAssemblies = domainAssembly.GetReferencedAssemblies();

        Assert.DoesNotContain(referencedAssemblies, a => a.Name == "Pricing.Application");
        Assert.DoesNotContain(referencedAssemblies, a => a.Name == "Pricing.Infrastructure");
        Assert.DoesNotContain(referencedAssemblies, a => a.Name == "Pricing.Api");
    }

    [Fact]
    public void Application_DependsOnlyOnDomain()
    {
        var appAssembly = typeof(EstimateService).Assembly;
        var referencedAssemblies = appAssembly.GetReferencedAssemblies();

        Assert.Contains(referencedAssemblies, a => a.Name == "Pricing.Domain");
        Assert.DoesNotContain(referencedAssemblies, a => a.Name == "Pricing.Infrastructure");
        Assert.DoesNotContain(referencedAssemblies, a => a.Name == "Pricing.Api");
    }

    [Fact]
    public void Infrastructure_DependsOnDomainAndApplication()
    {
        var infraAssembly = typeof(EstimatorDbContext).Assembly;
        var referencedAssemblies = infraAssembly.GetReferencedAssemblies();

        Assert.Contains(referencedAssemblies, a => a.Name == "Pricing.Domain");
        Assert.Contains(referencedAssemblies, a => a.Name == "Pricing.Application");
        Assert.DoesNotContain(referencedAssemblies, a => a.Name == "Pricing.Api");
    }
}
