package xynolog.jobs

import kotlinx.serialization.json.JsonPrimitive
import kotlinx.serialization.json.jsonObject
import org.junit.jupiter.api.Assertions.assertEquals
import org.junit.jupiter.api.Assertions.assertFalse
import org.junit.jupiter.api.Assertions.assertTrue
import org.junit.jupiter.api.Test
import xynolog.PROTOCOL
import xynolog.protocoldata.JobsFilterCasesJob
import xynolog.protocoldata.JobsRetryCasesFailureClass
import xynolog.protocoldata.ProtocolData
import xynolog.types.FailureClass
import xynolog.types.wireJson

/** The SDK's failure class the table's `rendered` is, read as the wire spells it. */
private fun failureClassOf(rendered: JobsRetryCasesFailureClass): FailureClass = wireJson.decodeFromJsonElement(FailureClass.serializer(), JsonPrimitive(rendered.value))

/** The two tables a worker answers alike with the dispatcher: protocol/specs/src/jobs/filter-cases.json and retry-cases.json. */
class JobTablesTest {
    @Test
    fun whetherAJobMatchesAFilterIsTheTablesAnswer() {
        val cases = ProtocolData.jobsFilterCases(PROTOCOL).cases
        for (case in cases) {
            val job = wireJson.encodeToJsonElement(JobsFilterCasesJob.serializer(), case.job).jsonObject
            assertEquals(case.matches, jobMatchesFilter(case.filter.jsonObject, job), case.why)
        }
        assertEquals(setOf(true, false), cases.map { it.matches }.toSet(), "the table asks both ways")
    }

    @Test
    fun aValueIsComparedAsWhatItIsAndNotAsItIsWritten() {
        fun matches(stated: String, held: String) = jobMatchesFilter(wireJson.parseToJsonElement("""{"x": $stated}""").jsonObject, wireJson.parseToJsonElement("""{"x": $held}""").jsonObject)
        assertTrue(matches("1", "1.0"), "a number is the number it is, however it is written")
        assertTrue(matches("[1, \"a\"]", "[1.0, \"a\"]"), "and so is one in a list")
        assertFalse(matches("\"1\"", "1"), "a text is no number")
        assertFalse(matches("true", "1"), "and neither is a truth")
        assertFalse(matches("true", "\"true\""), "nor a text")
        assertFalse(matches("[1]", "[1, 2]"), "a list is compared whole")
    }

    @Test
    fun aNumberIsTheDoubleNearestItsText() {
        fun matches(stated: String, held: String) = jobMatchesFilter(wireJson.parseToJsonElement("""{"x": $stated}""").jsonObject, wireJson.parseToJsonElement("""{"x": $held}""").jsonObject)
        assertTrue(matches("0", "0e9223372036854775808"), "zero with an exponent no 64-bit integer holds is zero")
        assertTrue(matches("0", "1e-9223372036854775809"), "a number that rounds below the least double is zero")
        assertTrue(matches("0", "-0"), "negative zero is zero")
        assertTrue(matches("9007199254740992", "9007199254740993"), "an integer no double holds is the double nearest it")
        assertFalse(matches("1", "1.0000000000000002"), "a double apart is another number")
        assertFalse(matches("abc", "abc"), "a bare word is no value, not even itself")
        assertFalse(matches("NaN", "NaN"), "nor is NaN, which no JSON number is")
    }

    @Test
    fun whetherAFailedJobIsRetriedIsTheTablesAnswer() {
        val cases = ProtocolData.jobsRetryCases(PROTOCOL).cases
        assertTrue(cases.isNotEmpty())
        for (case in cases) {
            val retries = willRetryAfter(case.retryCount, case.maxRetries, case.failureClass?.let(::failureClassOf))
            assertEquals(case.retries, retries, case.why)
        }
    }
}
