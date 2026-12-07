package xynolog.retry

import kotlinx.coroutines.CancellationException
import kotlinx.coroutines.delay
import kotlinx.coroutines.launch
import kotlinx.coroutines.runBlocking
import kotlinx.coroutines.withTimeout
import kotlinx.serialization.json.JsonPrimitive
import org.junit.jupiter.api.Assertions.assertEquals
import org.junit.jupiter.api.Assertions.assertThrows
import org.junit.jupiter.api.Assertions.assertTrue
import org.junit.jupiter.api.DynamicTest
import org.junit.jupiter.api.Test
import org.junit.jupiter.api.TestFactory
import xynolog.PROTOCOL
import xynolog.errors.RequestFailureCode
import xynolog.errors.TransportError
import xynolog.protocoldata.ProtocolData
import xynolog.protocoldata.RetryCasesRulesItem
import xynolog.types.RetryBudget
import xynolog.types.wireJson

/** Trying again, held to the cases every SDK runs (protocol/specs/src/retry/cases.json). */
class RetryCasesTest {
    private val table = ProtocolData.retryCases(PROTOCOL)

    /** The rules of the table this SDK keeps none of, and why. */
    private val notThisSdks = mapOf("job" to "a job's retry budget is its worker's, which is not this SDK's")

    /** A follow row's code, as the SDK reads a code. */
    private fun codeOf(code: String): RequestFailureCode = wireJson.decodeFromJsonElement(RequestFailureCode.serializer(), JsonPrimitive(code))

    /** What `row` states, whichever rule it names: why, the rule, and whether the rule retries what the row asks it about. */
    private fun stated(row: RetryCasesRulesItem): Triple<String, String, Boolean> = when (row) {
        is RetryCasesRulesItem.Boot -> row.value.run { Triple(why, rule, retries) }
        is RetryCasesRulesItem.Job -> row.value.run { Triple(why, rule, retries) }
        is RetryCasesRulesItem.Transport -> row.value.run { Triple(why, rule, retries) }
        is RetryCasesRulesItem.Refresh -> row.value.run { Triple(why, rule, retries) }
        is RetryCasesRulesItem.Follow -> row.value.run { Triple(why, rule, retries) }
    }

    /** The facts `row` asks its rule about. */
    private fun factsOf(row: RetryCasesRulesItem): RetryFacts = when (row) {
        is RetryCasesRulesItem.Boot -> RetryFacts(status = row.value.status.toInt(), keyed = false)
        is RetryCasesRulesItem.Job -> RetryFacts(status = row.value.status.toInt(), keyed = false)
        // The table's `$comment`: a row that omits `keyed` states a request with no key.
        is RetryCasesRulesItem.Transport -> row.value.run { RetryFacts(status = status?.toInt(), method = method, keyed = keyed == true) }
        is RetryCasesRulesItem.Refresh -> RetryFacts(status = row.value.status?.toInt(), keyed = false)
        is RetryCasesRulesItem.Follow -> RetryFacts(keyed = false, code = codeOf(row.value.code))
    }

    @TestFactory
    fun eachRuleRetriesWhatTheTableSays(): List<DynamicTest> = table.rules.map { row ->
        val (why, named, retries) = stated(row)
        DynamicTest.dynamicTest(why) {
            if (named in notThisSdks) return@dynamicTest
            val rule = RETRY_RULES[named] ?: error("the table names the rule $named, which this SDK neither keeps nor says why not")
            assertEquals(retries, rule.retryable(factsOf(row)))
        }
    }

    @Test
    fun theRulesAreTheTablesAndNoneBeside() {
        val named = table.rules.map(::stated).map { (_, rule) -> rule }.toSet()
        assertEquals(named - notThisSdks.keys, RETRY_RULES.keys)
    }

    @TestFactory
    fun aRetryAfterHeaderStatesTheWaitTheTableGives(): List<DynamicTest> = table.retryAfter.map { row ->
        DynamicTest.dynamicTest(row.why) {
            assertEquals(row.ms, retryAfterMs(row.header))
        }
    }

    private fun refused(status: Int, retryAfterMs: Long? = null) = TransportError.ofStatus("refused $status", status, retryAfterMs)

    private val quick = RetryBudget(attempts = 3, initialDelayMs = 1, maxDelayMs = 2)

    @Test
    fun aFailureWorthAnotherAttemptIsTriedAgainUntilTheAttemptsAreSpent() = runBlocking {
        var made = 0
        val error = assertThrows(TransportError::class.java) {
            runBlocking {
                retryWithBackoff(quick, { BOOT.retryable(RetryFacts(status = it.status(), keyed = false)) }) {
                    made += 1
                    throw refused(503)
                }
            }
        }
        assertEquals(503, error.status)
        assertEquals(3, made)
    }

    @Test
    fun aFailureNotWorthAnotherAttemptIsThrownAtOnce() = runBlocking {
        var made = 0
        assertThrows(TransportError::class.java) {
            runBlocking {
                retryWithBackoff(quick, { BOOT.retryable(RetryFacts(status = it.status(), keyed = false)) }) {
                    made += 1
                    throw refused(400)
                }
            }
        }
        assertEquals(1, made)
    }

    @Test
    fun anAttemptThatSucceedsIsTheAnswer() = runBlocking {
        var made = 0
        val answer = retryWithBackoff(quick, { BOOT.retryable(RetryFacts(status = it.status(), keyed = false)) }) {
            made += 1
            if (made < 3) throw refused(429)
            "third time"
        }
        assertEquals("third time", answer)
    }

    @Test
    fun theWaitIsNeverLessThanTheFailureStated() = runBlocking {
        val started = System.nanoTime()
        var made = 0
        retryWithBackoff(RetryBudget(attempts = 2, initialDelayMs = 1, maxDelayMs = 1), { true }) {
            made += 1
            if (made == 1) throw refused(429, retryAfterMs = 200)
        }
        assertTrue((System.nanoTime() - started) / 1_000_000 >= 200)
    }

    @Test
    fun cancellingGivesUpAWaitInProgress() = runBlocking {
        var made = 0
        val retrying = launch {
            retryWithBackoff(RetryBudget(attempts = 5, initialDelayMs = 60_000, maxDelayMs = 60_000), { true }) {
                made += 1
                throw refused(429)
            }
        }
        delay(100)
        withTimeout(5_000) {
            retrying.cancel(CancellationException("given up"))
            retrying.join()
        }
        assertEquals(1, made)
    }

    private fun xynolog.errors.XynologError.status(): Int? = (this as? TransportError)?.status
}
