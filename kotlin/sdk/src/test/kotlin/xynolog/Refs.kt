package xynolog

import kotlinx.serialization.descriptors.SerialDescriptor
import kotlinx.serialization.json.JsonObject
import kotlinx.serialization.json.jsonPrimitive
import kotlinx.serialization.serializer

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
