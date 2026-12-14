using System.Text;
using System.Text.Json;
using Xynolog.Protocol;
using Xynolog.Session;
using Xunit;

namespace Xynolog.Tests;

public sealed class TokenTests
{
    [Fact]
    public void EveryTokenExpiryCaseRuns()
    {
        foreach (var row in ProtocolData.SessionCases(ProtocolTree.Root).TokenExpiry)
            Assert.Equal((double?)row.Exp, Tokens.TokenExpiry(row.Token));
    }

    [Fact]
    public void EveryRefreshScheduleCaseRuns()
    {
        foreach (var row in ProtocolData.SessionCases(ProtocolTree.Root).RefreshSchedule)
        {
            var token = row.Token ?? Jwt(row.Claims ?? throw new InvalidOperationException(row.Why + ": no token and no claims"));
            Assert.Equal((double?)row.Delay, Tokens.RefreshDelay(token, row.Now));
        }
    }

    [Theory]
    [InlineData("1")]
    [InlineData("1.7976931348623157e308")]
    public void ClaimsHeldBesideAnUnreadNumberAreRead(string unread)
    {
        var token = JwtOfText("{\"iss\":\"issuer\",\"exp\":4102444800,\"unread\":" + unread + "}");
        Assert.Equal("issuer", Tokens.TextClaim(token, "iss"));
        Assert.Equal(4102444800, Tokens.TokenExpiry(token));
    }

    [Theory]
    [InlineData("1e400")]
    [InlineData("-1e400")]
    [InlineData("1e9223372036854775808")]
    [InlineData("\"a\u0001b\"")]
    public void ClaimsThatAreNoJsonAreNone(string unread)
    {
        var token = JwtOfText("{\"iss\":\"issuer\",\"exp\":4102444800,\"unread\":" + unread + "}");
        Assert.Null(Tokens.TextClaim(token, "iss"));
        Assert.Null(Tokens.TokenExpiry(token));
        Assert.Null(Tokens.RefreshDelay(token, 0));
    }

    private static string JwtOfText(string claims) => "eyJhbGciOiJSUzI1NiJ9." + Convert.ToBase64String(Encoding.UTF8.GetBytes(claims)).TrimEnd('=').Replace('+', '-').Replace('/', '_') + ".c2lnbmF0dXJl";

    internal static string Jwt<T>(T claims) => "eyJhbGciOiJSUzI1NiJ9." + Convert.ToBase64String(JsonSerializer.SerializeToUtf8Bytes(claims)).TrimEnd('=').Replace('+', '-').Replace('/', '_') + ".c2lnbmF0dXJl";
}
