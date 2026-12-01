package xynolog.types

import kotlinx.serialization.KSerializer
import kotlinx.serialization.descriptors.elementNames
import kotlinx.serialization.json.Json
import kotlinx.serialization.json.JsonArray
import kotlinx.serialization.json.JsonElement
import kotlinx.serialization.json.JsonObject
import kotlinx.serialization.json.JsonPrimitive
import kotlinx.serialization.json.jsonArray
import kotlinx.serialization.json.jsonObject
import kotlinx.serialization.json.jsonPrimitive
import kotlinx.serialization.serializer
import org.junit.jupiter.api.Assertions.assertEquals
import org.junit.jupiter.api.Assertions.assertTrue
import org.junit.jupiter.api.Test
import xynolog.Spec
import xynolog.bus.readOf
import xynolog.bus.said
import xynolog.sameJson
import kotlin.io.path.readText

/**
 * A client hands on what it was sent: every payload the three conformance
 * corpora state, read as the type its channel's schema is and written back,
 * is the JSON it was read as. What a payload states is resolved as the suite resolves
 * it (protocol/conformance/sdk/README.md, Values): `$var` is a value the suite
 * binds before a case begins or a `let` step binds, and `$join` the text its
 * parts make. A payload that captures what only a run tells (an unbound
 * `$var`, or `_`) states nothing to compare, and is passed over. So is a frame
 * a `carry` step writes: the gateway never sends it, it is written for a client
 * to refuse, and its case holds the refusal. A payload is read as its channel
 * reads what it receives: a member that a gateway stamps (its name begins with
 * `_`) and the schema does not name left out, held to the table (a member that
 * holds a text none of those its shape recognizes left out), and decoded.
 */
class RoundTripTest {
    private val corpora = listOf("sdk/wire", "sdk/live", "worker").map { Spec.conformance.resolve(it) }

    /** The values the suite binds before every case begins, as values of their kinds. */
    private val bound: Map<String, JsonElement> =
        listOf("r1", "r2", "r3", "a1", "a2").associateWith { JsonPrimitive(it) } +
            listOf("client", "participant").associateWith { JsonPrimitive("did:web:example.org:users:$it") }

    /** What a payload the corpus states to see a client turn it away is read as: refused, or read without the members at `paths`. */
    private sealed interface TurnedAway
    private data object Refused : TurnedAway
    private data class ReadWithout(val paths: Set<String>) : TurnedAway

    /** Each payload the corpus states to see a client turn it away, in the file it is in, with why. Each must be found, and be read as it says. */
    private val turnedAway: Map<Pair<String, String>, Pair<TurnedAway, String>> = mapOf(
        ("failure-codes.json" to """{"message":"a code from the future","code":"not-invented-yet"}""") to
            (ReadWithout(setOf("$.code")) to "a failure's code no client knows, which a reader leaves out: the request is rejected (errors/codes.json, busRequest's unrecognizedFailure)"),
        ("failure-codes.json" to """{"code":"not-found"}""") to
            (Refused to "a failure with no words, which the case expects every client to refuse"),
        ("malformed-reply.json" to """{"response":{"status":"running","params":{"resourceId":"r1"}}}""") to
            (Refused to "a reply missing what its schema requires, which the case expects a client to refuse"),
    )

    /** Each channel's payload schema, and where in a frame's payload a value of it is. */
    private val payloads: Map<String, Pair<String, (JsonElement) -> JsonElement?>> =
        Spec.read("bus/registry.json").jsonObject.getValue("channels").jsonArray.mapNotNull { entry ->
            val channel = entry.jsonObject
            val name = channel.getValue("channel").jsonPrimitive.content
            fun named(key: String) = channel.getValue(key).jsonPrimitive.content
            when (channel.getValue("shape").jsonPrimitive.content) {
                "schema" -> name to (named("schema") to { payload: JsonElement -> payload })
                "storedEvent" -> name to (named("payload") to { payload: JsonElement -> payload })
                "envelope" -> name to (named("schema") to { payload: JsonElement -> payload.jsonObject["response"] })
                else -> null
            }
        }.toMap()

    /** `value` with what it states resolved, or null when part of it is known only to a run. */
    private fun resolved(value: JsonElement, names: Map<String, JsonElement>): JsonElement? = when (value) {
        is JsonObject -> when {
            "\$var" in value -> names[value.getValue("\$var").jsonPrimitive.content]
            "\$join" in value -> value.getValue("\$join").jsonArray.map { resolved(it, names) as? JsonPrimitive ?: return null }
                .joinToString("") { it.content }.let(::JsonPrimitive)
            else -> JsonObject(value.mapValues { resolved(it.value, names) ?: return null })
        }
        is JsonArray -> JsonArray(value.map { resolved(it, names) ?: return null })
        is JsonPrimitive -> if (value.isString && value.content == "_") null else value
    }

    /** Every frame a case states, with the names bound by its `let` steps so far. */
    private fun frames(value: JsonElement, names: MutableMap<String, JsonElement>, found: MutableList<Pair<String, JsonElement?>>) {
        when (value) {
            is JsonObject -> {
                if ((value["backend"] as? JsonPrimitive)?.content == "carry") return
                (value["let"] as? JsonObject)?.forEach { (name, bound) -> resolved(bound, names)?.let { names[name] = it } }
                val channel = value["channel"]
                val payload = value["payload"]
                if (channel is JsonPrimitive && channel.isString && payload != null) found += channel.content to resolved(payload, names)
                value.values.forEach { frames(it, names, found) }
            }
            is JsonArray -> value.forEach { frames(it, names, found) }
            else -> Unit
        }
    }

    /** The members of `read` that `written` leaves out, by path. */
    private fun leftOut(read: JsonElement, written: JsonElement, path: String = "$"): List<String> = when {
        read is JsonObject && written is JsonObject ->
            read.flatMap { (key, value) -> written[key]?.let { leftOut(value, it, "$path.$key") } ?: listOf("$path.$key") }
        read is JsonArray && written is JsonArray && read.size == written.size -> read.indices.flatMap { leftOut(read[it], written[it], "$path[$it]") }
        else -> emptyList()
    }

    /** `payload` without each member a gateway stamps that `type`'s schema does not name. */
    private fun unstamped(type: KSerializer<Any>, payload: JsonElement): JsonElement {
        val named = type.descriptor.elementNames.toSet()
        return if (payload is JsonObject) JsonObject(payload.filterKeys { !it.startsWith("_") || it in named }) else payload
    }

    @Test
    fun everyPayloadTheCorporaStateIsWrittenBackAsItWasRead() {
        val failed = mutableListOf<String>()
        val found = mutableSetOf<Pair<String, String>>()
        var held = 0
        for (file in corpora.flatMap(Spec::jsonFiles)) {
            val stated = mutableListOf<Pair<String, JsonElement?>>()
            frames(Json.parseToJsonElement(file.readText()), bound.toMutableMap(), stated)
            for ((channel, payload) in stated) {
                val (schema, at) = payloads[channel] ?: continue
                val sent = payload?.let(at) ?: continue
                val type: KSerializer<Any> = serializer(Class.forName("xynolog.types.$schema"))
                val key = file.fileName.toString() to sent.toString()
                val turned = turnedAway[key]?.first
                if (turned != null) found += key
                val asRead = readOf(type.descriptor, unstamped(type, sent))
                val fault = asRead.fault
                if (fault != null) {
                    if (turned != Refused) failed += "${key.first} $channel: $sent was refused as a $schema: ${fault.said()}"
                    continue
                }
                if (turned == Refused) {
                    failed += "${key.first} $channel: $sent is said to be refused, and was read as a $schema"
                    continue
                }
                val dropped = leftOut(sent, asRead.value).filterNot { it.substringAfterLast('.').startsWith("_") }.toSet()
                val expected = (turned as? ReadWithout)?.paths.orEmpty()
                if (dropped != expected) failed += "${key.first} $channel: $sent was read without $dropped, where it is read without $expected"
                held += 1
                runCatching { wireJson.encodeToJsonElement(type, wireJson.decodeFromJsonElement(type, asRead.value)) }.fold(
                    { back -> if (!sameJson(asRead.value, back)) failed += "${key.first} $channel: ${asRead.value} was written back as $back" },
                    { failed += "${key.first} $channel: ${asRead.value} was not decoded as a $schema: ${it.message?.lineSequence()?.first()}" },
                )
            }
        }
        assertEquals(emptyList<String>(), failed)
        assertEquals(turnedAway.keys, found, "a payload said to be turned away was not found in the corpora")
        assertTrue(held >= 150, "the corpora gave $held payloads: the walk is reading the wrong thing")
    }
}
