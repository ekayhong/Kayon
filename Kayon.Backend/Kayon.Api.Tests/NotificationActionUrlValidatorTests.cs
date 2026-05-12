using Kayon.Api.Services;
using Xunit;

namespace Kayon.Api.Tests;

public class NotificationActionUrlValidatorTests
{
    private readonly NotificationActionUrlValidator _validator = new();

    [Fact]
    public void TryNormalize_Allows_Empty_ActionUrl()
    {
        var ok = _validator.TryNormalize(null, out var normalized, out var error);

        Assert.True(ok);
        Assert.Null(normalized);
        Assert.Null(error);
    }

    [Fact]
    public void TryNormalize_Normalizes_Alias_To_Canonical_Route()
    {
        var ok = _validator.TryNormalize("/home", out var normalized, out var error);

        Assert.True(ok);
        Assert.Equal("/dashboard", normalized);
        Assert.Null(error);
    }

    [Fact]
    public void TryNormalize_Normalizes_Dynamic_PropertyDetail()
    {
        var ok = _validator.TryNormalize(
            "/property-detail?id=prop-42",
            out var normalized,
            out var error);

        Assert.True(ok);
        Assert.Equal("/property-detail?propertyId=prop-42", normalized);
        Assert.Null(error);
    }

    [Fact]
    public void TryNormalize_Allows_External_Https()
    {
        var ok = _validator.TryNormalize(
            "https://example.org/doc?id=1",
            out var normalized,
            out var error);

        Assert.True(ok);
        Assert.Equal("https://example.org/doc?id=1", normalized);
        Assert.Null(error);
    }

    [Fact]
    public void TryNormalize_Rejects_Unsupported_Scheme()
    {
        var ok = _validator.TryNormalize(
            "mailto:test@example.org",
            out var normalized,
            out var error);

        Assert.False(ok);
        Assert.Null(normalized);
        Assert.NotNull(error);
    }

    [Fact]
    public void TryNormalize_Rejects_Dynamic_Route_Without_Required_Parameter()
    {
        var ok = _validator.TryNormalize(
            "/social/editor",
            out var normalized,
            out var error);

        Assert.False(ok);
        Assert.Null(normalized);
        Assert.NotNull(error);
    }
}
