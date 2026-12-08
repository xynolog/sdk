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

    internal static string Jwt<T>(T claims) => "eyJhbGciOiJSUzI1NiJ9." + Convert.ToBase64String(JsonSerializer.SerializeToUtf8Bytes(claims)).TrimEnd('=').Replace('+', '-').Replace('/', '_') + ".c2lnbmF0dXJl";
}
