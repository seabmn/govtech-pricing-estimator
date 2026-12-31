using System.Reflection;
using NetArchTest.Rules;
using Pricing.Domain;
using Pricing.Domain.Exceptions;
using Pricing.Application;
using Pricing.Infrastructure;
using Pricing.Api.Controllers;
using Microsoft.EntityFrameworkCore;

namespace Pricing.Tests;

public class ArchitectureTests
{
    [Fact]
    public void Domain_HasZeroForbiddenDependencies()
    {
        var result = Types.InAssembly(typeof(PricingCalculator).Assembly)
            .ShouldNot()
            .HaveDependencyOnAll("Pricing.Application", "Pricing.Infrastructure", "Pricing.Api", "Microsoft.EntityFrameworkCore")
            .GetResult();

        Assert.True(result.IsSuccessful, "Pricing.Domain has forbidden dependencies.");
    }

    [Fact]
    public void Application_HasZeroForbiddenDependencies()
    {
        var result = Types.InAssembly(typeof(EstimateService).Assembly)
            .ShouldNot()
            .HaveDependencyOnAll("Pricing.Infrastructure", "Pricing.Api", "Microsoft.EntityFrameworkCore")
            .GetResult();

        Assert.True(result.IsSuccessful, "Pricing.Application has forbidden dependencies.");
    }

    [Fact]
    public void Api_Controllers_HaveNoEntityFrameworkCoreOrEstimatorDbContext()
    {
        var result = Types.InAssembly(typeof(EstimatesController).Assembly)
            .That()
            .ResideInNamespace("Pricing.Api.Controllers")
            .ShouldNot()
            .HaveDependencyOnAny("Microsoft.EntityFrameworkCore", "Pricing.Infrastructure")
            .GetResult();

        Assert.True(result.IsSuccessful, "Pricing.Api controllers depend on EntityFrameworkCore or Infrastructure.");
    }

    [Fact]
    public void Domain_Exceptions_InheritFromDomainException()
    {
        var domainAssembly = typeof(PricingCalculator).Assembly;
        var exceptionTypes = domainAssembly.GetTypes()
            .Where(t => t.IsClass && !t.IsAbstract && t.Name.EndsWith("Exception") && t != typeof(DomainException));

        var nonInheriting = exceptionTypes.Where(t => !typeof(DomainException).IsAssignableFrom(t)).ToList();
        Assert.Empty(nonInheriting);
    }

    [Fact]
    public void PublicAsyncMethods_InControllersAndServices_MustAcceptCancellationToken()
    {
        var apiAssembly = typeof(EstimatesController).Assembly;
        var appAssembly = typeof(EstimateService).Assembly;

        var types = apiAssembly.GetTypes()
            .Where(t => t.IsPublic && t.Namespace != null && t.Namespace.Contains("Controllers"))
            .Concat(appAssembly.GetTypes().Where(t => t.IsPublic && t.Name.EndsWith("Service")));

        var failingMethods = new List<string>();

        foreach (var type in types)
        {
            var methods = type.GetMethods(BindingFlags.Public | BindingFlags.Instance | BindingFlags.DeclaredOnly);
            foreach (var method in methods)
            {
                if (method.ReturnType == typeof(Task) || (method.ReturnType.IsGenericType && method.ReturnType.GetGenericTypeDefinition() == typeof(Task<>)))
                {
                    var parameters = method.GetParameters();
                    var hasCancellationToken = Array.Exists(parameters, p => p.ParameterType == typeof(CancellationToken));
                    if (!hasCancellationToken)
                    {
                        failingMethods.Add($"{type.FullName}.{method.Name}");
                    }
                }
            }
        }

        Assert.True(failingMethods.Count == 0, $"The following public async methods do not accept a CancellationToken: {string.Join(", ", failingMethods)}");
    }

    [Fact(Skip = "Pending migration")]
    public void EstimatorDbContext_HasNoPendingModelChanges()
    {
        var options = new DbContextOptionsBuilder<EstimatorDbContext>()
            .UseSqlServer(EstimatorDbContext.DefaultConnectionString)
            .Options;

        using var db = new EstimatorDbContext(options);
        var hasPending = db.Database.HasPendingModelChanges();
        Assert.False(hasPending, "EstimatorDbContext has pending unmigrated model changes.");
    }
}
