package xynolog.identity

import org.junit.jupiter.api.Assertions.assertEquals
import org.junit.jupiter.api.Assertions.assertTrue
import org.junit.jupiter.api.DynamicTest
import org.junit.jupiter.api.Test
import org.junit.jupiter.api.TestFactory
import xynolog.PROTOCOL
import xynolog.protocoldata.ProtocolData

/**
 * How a knowledge base and its principals are named, held to the tables every
 * implementation runs: protocol/specs/src/principals/cases.json for a person and an
 * agent, and protocol/specs/src/kb-identity/cases.json for the knowledge base,
 * each case of which that has a domain this SDK derives the DID and the
 * resource from. Reading the project file is its readers', not this SDK's.
 */
class IdentityTest {
    private val principals = ProtocolData.principalsCases(PROTOCOL)

    /** Each case that has a domain, with that domain. */
    private val knowledgeBases = ProtocolData.kbIdentityCases(PROTOCOL).cases.mapNotNull { case -> case.domain?.let { case to it } }

    @TestFactory
    fun aPersonIsNamedAsTheTableNamesOne(): List<DynamicTest> = principals.people.map { case ->
        DynamicTest.dynamicTest(case.why) {
            assertEquals(case.did, personDid(case.domain, case.subject).value)
        }
    }

    @TestFactory
    fun anAgentIsNamedAsTheTableNamesOne(): List<DynamicTest> = principals.agents.map { case ->
        DynamicTest.dynamicTest(case.why) {
            assertEquals(case.did, agentDid(case.domain, case.subject).value)
        }
    }

    @TestFactory
    fun aKnowledgeBaseIsNamedByItsDomain(): List<DynamicTest> = knowledgeBases.map { (case, domain) ->
        DynamicTest.dynamicTest(case.why) {
            assertEquals(case.did, kbDid(domain).value)
            assertEquals(case.resource, kbResource(domain))
        }
    }

    @Test
    fun theTablesWereRead() {
        assertTrue(principals.people.isNotEmpty() && principals.agents.isNotEmpty())
        assertTrue(knowledgeBases.isNotEmpty())
    }
}
