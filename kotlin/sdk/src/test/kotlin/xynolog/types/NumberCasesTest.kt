package xynolog.types

import kotlinx.serialization.json.jsonArray
import kotlinx.serialization.json.jsonObject
import kotlinx.serialization.json.jsonPrimitive
import org.junit.jupiter.api.Assertions.assertEquals
import org.junit.jupiter.api.DynamicTest
import org.junit.jupiter.api.TestFactory
import xynolog.Spec

/**
 * A `number` member is written as every implementation writes it, whatever
 * text it was read as (protocol/specs/src/json/number-cases.json): each case's
 * `read` is read as a progress report's `percentage` and written back, as text
 * and as the JSON a driver writes, and is the case's `written`.
 */
class NumberCasesTest {
    @TestFactory
    fun eachNumberIsWrittenAsTheTableSays(): List<DynamicTest> = Spec.read("json/number-cases.json").jsonObject.getValue("cases").jsonArray.map { it.jsonObject }.map { case ->
        DynamicTest.dynamicTest(case.getValue("why").jsonPrimitive.content) {
            val read = wireJson.decodeFromString(JobProgress.serializer(), """{"percentage":${case.getValue("read").jsonPrimitive.content}}""")
            val written = """{"percentage":${case.getValue("written").jsonPrimitive.content}}"""
            assertEquals(written, wireJson.encodeToString(JobProgress.serializer(), read))
            assertEquals(written, wireJson.encodeToJsonElement(JobProgress.serializer(), read).toString())
        }
    }
}
