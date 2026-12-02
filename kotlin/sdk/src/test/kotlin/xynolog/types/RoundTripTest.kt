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
import xynolog.bus.REQUIRED_SCHEMAS
import xynolog.bus.Shape
import xynolog.bus.readAt
import xynolog.bus.readOf
import xynolog.bus.said
import xynolog.bus.shapeOf
import xynolog.sameJson
import kotlin.io.path.readText

/** A JSON integer as it is written: digits, and a sign where it is negative. */
private val WHOLE = Regex("-?[0-9]+")

/**
 * A client hands on what it was sent: every payload the three conformance
 * corpora state, read as the type its channel's schema is and written back,
 * is the JSON it was read as, and a member its schema holds to whole numbers
 * is written back as the same JSON integer. What a payload states is resolved as the suite resolves
 * it (protocol/conformance/sdk/README.md, Values): `$var` is a value the suite
 * binds before a case begins or a `let` step binds, and `$join` the text its
 * parts make. A payload that captures what only a run tells (an unbound
 * `$var`, or `_`) states nothing to compare, and is passed over. So is a frame
 * a `carry` step writes: the gateway never sends it, it is written for a client
 * to refuse, and its case holds the refusal. A payload is read as its channel
 * reads what it receives: a member that a gateway stamps (its name begins with
 * `_`) and the schema does not name left out, held to the table, and decoded.
 * An `emit` whose payload a client turns away says so (its step's
 * `turnedAway`): refused, or read without the members it names; every other
 * payload is read whole.
 */
class RoundTripTest {
    private val corpora = listOf("sdk/wire", "sdk/live", "worker").map { Spec.conformance.resolve(it) }

    /** The values the suite binds before every case begins, as values of their kinds. */
    private val bound: Map<String, JsonElement> =
        listOf("r1", "r2", "r3", "a1", "a2").associateWith { JsonPrimitive(it) } +
            listOf("client", "participant").associateWith { JsonPrimitive("did:web:example.org:users:$it") }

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

    /** A frame a case states: its channel, its payload resolved, and how the step that sends it says a client turns it away. */
    private class Stated(val channel: String, val payload: JsonElement?, val turnedAway: ConformanceStepBackendTurnedAway?)

    /** Every frame a case states, with the names bound by its `let` steps so far. */
    private fun frames(value: JsonElement, names: MutableMap<String, JsonElement>, found: MutableList<Stated>, turnedAway: ConformanceStepBackendTurnedAway? = null) {
        when (value) {
            is JsonObject -> {
                if ("backend" in value) {
                    val step = wireJson.decodeFromJsonElement(ConformanceStep.serializer(), value) as ConformanceStepBackend
                    if (step.backend == ConformanceStepBackendBackend.Carry) return
                    step.with?.let { frames(JsonObject(it), names, found, step.turnedAway) }
                    return
                }
                (value["let"] as? JsonObject)?.forEach { (name, bound) -> resolved(bound, names)?.let { names[name] = it } }
                val channel = value["channel"]
                val payload = value["payload"]
                if (channel is JsonPrimitive && channel.isString && payload != null) found += Stated(channel.content, resolved(payload, names), turnedAway)
                value.values.forEach { frames(it, names, found) }
            }
            is JsonArray -> value.forEach { frames(it, names, found) }
            else -> Unit
        }
    }

    /** The members of `read` that `written` leaves out, each by the names of the members it is within and its own, joined by dots. */
    private fun leftOut(read: JsonElement, written: JsonElement, path: String = ""): List<String> = when {
        read is JsonObject && written is JsonObject -> read.flatMap { (key, value) ->
            val at = if (path.isEmpty()) key else "$path.$key"
            written[key]?.let { leftOut(value, it, at) } ?: listOf(at)
        }
        read is JsonArray && written is JsonArray && read.size == written.size -> read.indices.flatMap { leftOut(read[it], written[it], "$path[$it]") }
        else -> emptyList()
    }

    /** Each component's shape, as the table states it. */
    private val shapes = mutableMapOf<String, Shape>()

    private tailrec fun own(shape: Shape): Shape =
        if (shape.ref == null) shape else own(shapes.getOrPut(shape.ref) { wireJson.decodeFromString(Shape.serializer(), REQUIRED_SCHEMAS.getValue(shape.ref)) })

    /**
     * Each member of `read`, by the names of the members it is within and its
     * own, that `shape` holds to whole numbers alone (`integer`, no `number`)
     * and that `back` writes as no JSON integer, or as another: a count read
     * as `2` is written back as `2`, never as `2.0`. `checked` is told each
     * such member it compares.
     */
    private fun integersMiswritten(shape: Shape, read: JsonElement, back: JsonElement, checked: () -> Unit, path: String = ""): List<String> {
        val held = own(shape)
        val kinds = held.kinds.orEmpty()
        val asOwn = when {
            read is JsonPrimitive && !read.isString && read.content.toBigDecimalOrNull() != null && "integer" in kinds && "number" !in kinds -> {
                checked()
                val written = (back as? JsonPrimitive)?.takeIf { !it.isString }?.content
                if (written != null && WHOLE.matches(written) && written.toBigDecimal().compareTo(read.content.toBigDecimal()) == 0) emptyList() else listOf(path)
            }
            read is JsonObject && back is JsonObject -> read.flatMap { (key, value) ->
                val at = if (path.isEmpty()) key else "$path.$key"
                val member = held.members?.get(key) ?: held.values
                val written = back[key]
                if (member == null || written == null) emptyList() else integersMiswritten(member, value, written, checked, at)
            }
            read is JsonArray && back is JsonArray && read.size == back.size && held.items != null ->
                read.indices.flatMap { integersMiswritten(held.items, read[it], back[it], checked, "$path[$it]") }
            else -> emptyList()
        }
        val variant = held.oneOf?.let { variants ->
            val named = held.discriminator?.let { by -> ((read as? JsonObject)?.get(by.property) as? JsonPrimitive)?.takeIf { it.isString }?.content?.let(by.mapping::get) }
            named?.let(variants::get) ?: variants.firstOrNull { readAt(it, read, "").fault == null }
        }
        return asOwn + listOfNotNull(variant).plus(held.allOf.orEmpty()).flatMap { integersMiswritten(it, read, back, checked, path) }
    }

    @Test
    fun aCountWrittenBackAsAFloatIsMiswrittenAndANumberIsNot() {
        val annotations = Shape(ref = "GetAnnotationsResponse")
        var checked = 0
        assertEquals(listOf("total"), integersMiswritten(annotations, json("""{"annotations":[],"total":2}"""), json("""{"annotations":[],"total":2.0}"""), { checked += 1 }))
        assertEquals(listOf("total"), integersMiswritten(annotations, json("""{"annotations":[],"total":2}"""), json("""{"annotations":[],"total":3}"""), { checked += 1 }))
        assertEquals(emptyList<String>(), integersMiswritten(annotations, json("""{"annotations":[],"total":2}"""), json("""{"annotations":[],"total":2}"""), { checked += 1 }))
        assertEquals(3, checked)
        // A percentage is a `number`: one read as 10 is the same written as 10.0.
        assertEquals(emptyList<String>(), integersMiswritten(Shape(ref = "JobProgress"), json("""{"percentage":10}"""), json("""{"percentage":10.0}"""), { checked += 1 }))
        // Within an `allOf`: a generation's token budget is a count.
        val generation = json("""{"title":"t","storageUri":"file://a.md","maxTokens":400,"context":{"focus":{"kind":"resource","resource":{"@context":"https://schema.org/","@id":"r1","name":"one","representations":[]}},"graph":{"nodes":[],"edges":[]},"metadata":{}}}""")
        val writtenAsFloat = JsonObject(generation.jsonObject + ("maxTokens" to JsonPrimitive(400.0)))
        assertEquals(listOf("maxTokens"), integersMiswritten(Shape(ref = "GenerationJobParams"), generation, writtenAsFloat, { checked += 1 }))
        assertEquals(4, checked)
    }

    private fun json(text: String): JsonElement = Json.parseToJsonElement(text)

    /** `payload` without each member a gateway stamps that `type`'s schema does not name. */
    private fun unstamped(type: KSerializer<Any>, payload: JsonElement): JsonElement {
        val named = type.descriptor.elementNames.toSet()
        return if (payload is JsonObject) JsonObject(payload.filterKeys { !it.startsWith("_") || it in named }) else payload
    }

    @Test
    fun everyPayloadTheCorporaStateIsWrittenBackAsItWasRead() {
        val failed = mutableListOf<String>()
        var held = 0
        var marked = 0
        var counts = 0
        for (file in corpora.flatMap(Spec::jsonFiles)) {
            val name = file.fileName.toString()
            val stated = mutableListOf<Stated>()
            frames(Json.parseToJsonElement(file.readText()), bound.toMutableMap(), stated)
            for (frame in stated) {
                val turnedAway = frame.turnedAway
                val payload = payloads[frame.channel]
                val sent = payload?.let { (_, at) -> frame.payload?.let(at) }
                if (payload == null || sent == null) {
                    // A payload said to be turned away is one the walk reads.
                    if (turnedAway != null) failed += "$name ${frame.channel}: a payload said to be turned away was passed over"
                    continue
                }
                val schema = payload.first
                val type: KSerializer<Any> = serializer(Class.forName("xynolog.types.$schema"))
                // The text one is `"refused"`, the schema's one text.
                val refused = turnedAway is ConformanceStepBackendTurnedAway.Text
                val readWithout = (turnedAway as? ConformanceStepBackendTurnedAwayObject)?.readWithout.orEmpty().toSet()
                if (turnedAway != null) marked += 1
                val asRead = readOf(type.descriptor, unstamped(type, sent))
                val fault = asRead.fault
                if (fault != null) {
                    if (!refused) failed += "$name ${frame.channel}: $sent was refused as a $schema: ${fault.said()}"
                    continue
                }
                if (refused) {
                    failed += "$name ${frame.channel}: $sent is said to be refused, and was read as a $schema"
                    continue
                }
                val dropped = leftOut(sent, asRead.value).filterNot { it.substringAfterLast('.').startsWith("_") }.toSet()
                if (dropped != readWithout) failed += "$name ${frame.channel}: $sent was read without $dropped, where it is read without $readWithout"
                held += 1
                runCatching { wireJson.encodeToJsonElement(type, wireJson.decodeFromJsonElement(type, asRead.value)) }.fold(
                    { back ->
                        if (!sameJson(asRead.value, back)) failed += "$name ${frame.channel}: ${asRead.value} was written back as $back"
                        integersMiswritten(shapeOf(type.descriptor), asRead.value, back, { counts += 1 }).forEach { failed += "$name ${frame.channel}: its count `$it` was written back as no JSON integer, or another, in $back" }
                    },
                    { failed += "$name ${frame.channel}: ${asRead.value} was not decoded as a $schema: ${it.message?.lineSequence()?.first()}" },
                )
            }
        }
        assertEquals(emptyList<String>(), failed)
        assertTrue(marked > 0, "no payload the corpora state was said to be turned away: the walk is not reading the marker")
        assertTrue(held >= 150, "the corpora gave $held payloads: the walk is reading the wrong thing")
        assertTrue(counts > 0, "no payload the corpora state held a count: the walk compares no integer")
    }
}
