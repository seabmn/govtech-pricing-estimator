using Microsoft.AspNetCore.Hosting;
using Microsoft.AspNetCore.Mvc.Testing;
using Pricing.Api;

namespace Pricing.Tests;

public class SpaFallbackTests : IClassFixture<WebApplicationFactory<Program>>
{
    private readonly WebApplicationFactory<Program> _factory;

    public SpaFallbackTests(WebApplicationFactory<Program> factory)
    {
        _factory = factory.WithWebHostBuilder(builder =>
        {
            var tempRoot = Path.Combine(Path.GetTempPath(), "govtech-spa-test-" + Guid.NewGuid().ToString("N"));
            Directory.CreateDirectory(tempRoot);
            File.WriteAllText(Path.Combine(tempRoot, "index.html"), "<!doctype html><html><body><app-root></app-root></body></html>");
            builder.UseWebRoot(tempRoot);
        });
    }

    [Theory]
    [InlineData("/builder")]
    [InlineData("/estimates")]
    public async Task SpaRoutes_ReturnIndexHtml_With200Ok(string route)
    {
        var client = _factory.CreateClient();
        var response = await client.GetAsync(route);
        response.EnsureSuccessStatusCode();
        var html = await response.Content.ReadAsStringAsync();
        Assert.Contains("<app-root></app-root>", html);
    }
}
