package xynolog.services

import org.junit.jupiter.api.Assertions.assertEquals
import org.junit.jupiter.api.Test

/**
 * A text of the services' tables, filled by its function: each placeholder is
 * the argument of its name, and a number is written in the digits its table
 * states.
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
        assertEquals(".xynolog/events/2b/bb/res-1", ServiceTexts.archivistLayoutEventStreamPath(shard = "2b/bb", resourceId = "res-1"))
        assertEquals("events-000007.jsonl", ServiceTexts.archivistLayoutEventFileName(number = 7u))
        assertEquals("events-1234567.jsonl", ServiceTexts.archivistLayoutEventFileName(number = 1234567u))
    }
}
