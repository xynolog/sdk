package xynolog

import kotlinx.serialization.json.JsonArray
import kotlinx.serialization.json.JsonElement
import kotlinx.serialization.json.JsonObject
import kotlinx.serialization.json.JsonPrimitive
import kotlinx.serialization.json.jsonArray
import kotlinx.serialization.json.jsonPrimitive

/** The values the suite binds before every case begins, as values of their kinds (protocol/conformance/sdk/README.md, Values). */
internal val BOUND: Map<String, JsonElement> =
    listOf("r1", "r2", "r3", "a1", "a2").associateWith { JsonPrimitive(it) } +
        listOf("client", "participant").associateWith { JsonPrimitive("did:web:example.org:users:$it") }

/**
 * `value`, as a case states it, with what it states resolved as the suite
 * resolves it: `$var` a value `names` binds, and `$join` the text its parts
 * make. Null when part of it is known only to a run (an unbound `$var`, or `_`),
 * or is a `$number`, a number by the text it is written as, which its value
 * does not say.
 */
internal fun resolved(value: JsonElement, names: Map<String, JsonElement>): JsonElement? = when (value) {
    is JsonObject -> when {
        "\$number" in value -> null
        "\$var" in value -> names[value.getValue("\$var").jsonPrimitive.content]
        "\$join" in value -> value.getValue("\$join").jsonArray.map { resolved(it, names) as? JsonPrimitive ?: return null }
            .joinToString("") { it.content }.let(::JsonPrimitive)
        else -> JsonObject(value.mapValues { resolved(it.value, names) ?: return null })
    }
    is JsonArray -> JsonArray(value.map { resolved(it, names) ?: return null })
    is JsonPrimitive -> if (value.isString && value.content == "_") null else value
}
