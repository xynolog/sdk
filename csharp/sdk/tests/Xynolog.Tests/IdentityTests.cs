using Xynolog.Protocol;
using Xynolog.Session;
using Xunit;

namespace Xynolog.Tests;

public sealed class IdentityTests
{
    [Fact]
    public void EveryDeclaredKnowledgeBaseDomainProducesItsDidAndResource()
    {
        foreach (var row in ProtocolData.KbIdentityCases(ProtocolTree.Root).Cases)
        {
            if (row.Domain is not string domain) continue;
            Assert.Equal(row.Did, Identity.KbDid(domain).ToString());
            Assert.Equal(row.Resource, Identity.KbResource(domain));
        }
    }

    [Theory]
    [InlineData("people")]
    [InlineData("agents")]
    public void EveryPrincipalCaseRuns(string group)
    {
        var table = ProtocolData.PrincipalsCases(ProtocolTree.Root);
        foreach (var row in group == "people" ? table.People : table.Agents)
        {
            var did = group == "people" ? Identity.PersonDid(row.Domain, row.Subject) : Identity.AgentDid(row.Domain, row.Subject);
            Assert.Equal(row.Did, did.ToString());
        }
    }
}
