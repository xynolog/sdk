package xynolog.protocoldata

import kotlinx.serialization.json.JsonArray
import kotlinx.serialization.json.JsonElement
import kotlinx.serialization.json.JsonObject
import kotlinx.serialization.json.JsonPrimitive
import kotlinx.serialization.json.jsonObject
import kotlinx.serialization.json.jsonPrimitive
import org.junit.jupiter.api.Assertions.assertEquals
import org.junit.jupiter.api.Assertions.assertTrue
import org.junit.jupiter.api.DynamicTest
import org.junit.jupiter.api.Test
import org.junit.jupiter.api.TestFactory
import xynolog.PROTOCOL

/**
 * ProtocolData reads the printed tree as Protocol lays it: every table, read
 * as its type, is written back as the JSON it is, each number as the number
 * it is, so its type states every member the table holds; every schema is
 * the one its `$id` names; each OpenAPI document and each case of each suite
 * is read.
 */
class ProtocolDataTest {
    @TestFactory
    fun everyTableReadAsItsTypeIsWrittenBackAsItIs(): List<DynamicTest> = ProtocolData.TABLES.map { table ->
        DynamicTest.dynamicTest(table.name) {
            assertEquals(emptyList<String>(), differences(table.json(PROTOCOL), table.written(table.load(PROTOCOL))))
        }
    }

    /** Where `written` is not `read`, a number apart from its spelling: each place by its JSON Pointer, with what each holds there. */
    private fun differences(read: JsonElement?, written: JsonElement?, at: String = ""): List<String> = when {
        read is JsonObject && written is JsonObject ->
            (read.keys + written.keys).flatMap { differences(read[it], written[it], "$at/$it") }
        read is JsonArray && written is JsonArray && read.size == written.size ->
            read.indices.flatMap { differences(read[it], written[it], "$at/$it") }
        read == written -> emptyList()
        read is JsonPrimitive && written is JsonPrimitive && !read.isString && !written.isString &&
            read.content.toBigDecimalOrNull()?.compareTo(written.content.toBigDecimalOrNull()) == 0 -> emptyList()
        else -> listOf("$at: ${read.toString().take(200)} was written as ${written.toString().take(200)}")
    }

    @Test
    fun everySchemaIsTheOneItsIdNames() {
        for (id in ProtocolData.SCHEMA_IDS) {
            assertEquals(id, ProtocolData.schema(PROTOCOL, id).jsonObject.getValue("\$id").jsonPrimitive.content)
        }
    }

    @Test
    fun eachOpenApiDocumentIsRead() {
        for (document in listOf(ProtocolData.openapi(PROTOCOL), ProtocolData.archivistOpenapi(PROTOCOL))) {
            assertTrue("openapi" in document.jsonObject)
        }
    }

    @Test
    fun eachSuitesCasesAreNamedOnceEach() {
        for (suite in listOf(ProtocolData.sdkSuite(PROTOCOL), ProtocolData.workerSuite(PROTOCOL))) {
            val names = suite.map { it.name }
            assertEquals(names.distinct(), names)
            assertTrue(suite.all { it.json is JsonObject })
        }
    }
}
