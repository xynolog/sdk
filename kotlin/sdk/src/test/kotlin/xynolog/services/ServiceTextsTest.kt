package xynolog.services

import kotlinx.serialization.json.JsonArray
import kotlinx.serialization.json.JsonElement
import kotlinx.serialization.json.jsonObject
import kotlinx.serialization.json.jsonPrimitive
import kotlinx.serialization.serializer
import org.junit.jupiter.api.Assertions.assertEquals
import org.junit.jupiter.api.Assertions.assertTrue
import org.junit.jupiter.api.Test
import xynolog.types.wireJson

/**
 * A text of the services' tables, filled by its function: each placeholder is
 * the argument of its name, and a number is written in the digits its table
 * states. Every function, each placeholder given its own name, answers the
 * text of its table as ServiceTables holds it.
 */
class ServiceTextsTest {
    @Test
    fun aRefusalIsItsTextWithEachPlaceholderFilled() {
        assertEquals(
            "mark:commit refused: cites job job-1, but the log of res-1 holds no assignment of it, and the job did not make it",
            ServiceTexts.archivistMessagesRefusalsUnassignedJob(channel = "mark:commit", jobId = "job-1", resourceId = "res-1"),
        )
    }

    @Test
    fun aTextWithNoPlaceholderIsItsText() {
        assertEquals("Not found", ServiceTexts.gatewayMessagesMessagesNotFound())
    }

    @Test
    fun aPathIsFilledAndAnEventFilesNumberIsWrittenInItsDigits() {
        assertEquals(".xynolog/events/2b/bb/res-1", ServiceTexts.archivistLayoutStreamsResourcePath(shard = "2b/bb", resourceId = "res-1"))
        assertEquals("events-000007.jsonl", ServiceTexts.archivistLayoutEventFileName(number = 7u))
        assertEquals("events-1234567.jsonl", ServiceTexts.archivistLayoutEventFileName(number = 1234567u))
    }

    @Test
    fun everyTextGivenItsPlaceholdersNamesIsItsTablesText() {
        for (row in ServiceTextRows.ROWS) {
            assertEquals(textAt(row.table, row.place), row.filled, row.function)
        }
        for (row in ServiceTextRows.NUMBERED) {
            assertEquals(textAt(row.table, row.place).replace("{number}", row.number), row.filled, row.function)
        }
    }

    /** The text at [place] in [table], as ServiceTables holds it. */
    private fun textAt(table: String, place: List<String>): String {
        val held = ServiceTables.SERVICE_TABLES.getValue(table)
        var value: JsonElement = wireJson.encodeToJsonElement(serializer(held.javaClass), held)
        for (step in place) {
            value =
                when (value) {
                    is JsonArray -> value[step.toInt()]
                    else -> value.jsonObject.getValue(step)
                }
        }
        assertTrue(value.jsonPrimitive.isString, "$table holds no text at $place")
        return value.jsonPrimitive.content
    }
}
