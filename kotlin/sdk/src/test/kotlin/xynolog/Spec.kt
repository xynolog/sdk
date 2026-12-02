package xynolog

import kotlinx.serialization.descriptors.SerialDescriptor
import kotlinx.serialization.json.Json
import kotlinx.serialization.json.JsonArray
import kotlinx.serialization.json.JsonElement
import kotlinx.serialization.json.JsonNull
import kotlinx.serialization.json.JsonObject
import kotlinx.serialization.json.JsonPrimitive
import kotlinx.serialization.json.jsonArray
import kotlinx.serialization.json.jsonPrimitive
import kotlinx.serialization.serializer
import java.nio.file.Files
import java.nio.file.Path
import kotlin.io.path.extension
import kotlin.io.path.readText

/** What the repository states beside this SDK: the spec, and the corpora every SDK is run against. */
internal object Spec {
    val src: Path = Path.of("../../protocol/specs/src")
    val conformance: Path = Path.of("../../protocol/conformance")

    fun read(path: String): JsonElement = Json.parseToJsonElement(src.resolve(path).readText())

    /** The JSON files under `directory`, in order. */
    fun jsonFiles(directory: Path): List<Path> =
        Files.walk(directory).use { files -> files.filter { it.extension == "json" }.sorted().toList() }

    /** The values the suite binds before every case begins, as values of their kinds (protocol/conformance/sdk/README.md, Values). */
    val bound: Map<String, JsonElement> =
        listOf("r1", "r2", "r3", "a1", "a2").associateWith { JsonPrimitive(it) } +
            listOf("client", "participant").associateWith { JsonPrimitive("did:web:example.org:users:$it") }
}

/**
 * `value`, as a case states it, with what it states resolved as the suite
 * resolves it: `$var` a value `names` binds, and `$join` the text its parts
 * make. Null when part of it is known only to a run (an unbound `$var`, or `_`).
 */
internal fun resolved(value: JsonElement, names: Map<String, JsonElement>): JsonElement? = when (value) {
    is JsonObject -> when {
        "\$var" in value -> names[value.getValue("\$var").jsonPrimitive.content]
        "\$join" in value -> value.getValue("\$join").jsonArray.map { resolved(it, names) as? JsonPrimitive ?: return null }
            .joinToString("") { it.content }.let(::JsonPrimitive)
        else -> JsonObject(value.mapValues { resolved(it.value, names) ?: return null })
    }
    is JsonArray -> JsonArray(value.map { resolved(it, names) ?: return null })
    is JsonPrimitive -> if (value.isString && value.content == "_") null else value
}

/** The component schema a spec table's `$ref` names. */
internal fun schemaOf(ref: JsonObject): String = ref.getValue("\$ref").jsonPrimitive.content.substringBefore('#').substringAfterLast('/').removeSuffix(".json")

/**
 * What a spec table's `$ref` names, as Kotlin decodes it: a component schema's
 * type, or the type of the member its pointer names within one, member by
 * member (`#/properties/a/properties/b`).
 */
internal fun descriptorOf(ref: JsonObject): SerialDescriptor {
    val pointer = ref.getValue("\$ref").jsonPrimitive.content.substringAfter('#', "")
    val members = if (pointer.isEmpty()) emptyList() else pointer.removePrefix("/properties/").split("/properties/")
    return members.fold(serializer(Class.forName("xynolog.types.${schemaOf(ref)}")).descriptor) { within, member ->
        within.getElementDescriptor(within.getElementIndex(member))
    }
}

/**
 * Whether two JSON values are the same value: numbers by what they are, so a
 * `number` read as `72` and written as `72.0` is the same, and everything else
 * as it is written, a text never the same as a number that spells it.
 */
internal fun sameJson(a: JsonElement, b: JsonElement): Boolean = when {
    a is JsonObject && b is JsonObject -> a.keys == b.keys && a.keys.all { sameJson(a.getValue(it), b.getValue(it)) }
    a is JsonArray && b is JsonArray -> a.size == b.size && a.indices.all { sameJson(a[it], b[it]) }
    a is JsonNull || b is JsonNull -> a == b
    a is JsonPrimitive && b is JsonPrimitive && !a.isString && !b.isString && a.content.toBigDecimalOrNull() != null ->
        a.content.toBigDecimal().compareTo(b.content.toBigDecimalOrNull() ?: return false) == 0
    else -> a == b
}
