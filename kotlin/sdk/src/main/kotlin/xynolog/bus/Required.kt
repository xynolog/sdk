package xynolog.bus

import kotlinx.serialization.DeserializationStrategy
import kotlinx.serialization.Serializable
import kotlinx.serialization.SerializationException
import kotlinx.serialization.descriptors.PrimitiveKind
import kotlinx.serialization.descriptors.SerialDescriptor
import kotlinx.serialization.descriptors.SerialKind
import kotlinx.serialization.descriptors.StructureKind
import kotlinx.serialization.json.JsonArray
import kotlinx.serialization.json.JsonContentPolymorphicSerializer
import kotlinx.serialization.json.JsonElement
import kotlinx.serialization.json.JsonNull
import kotlinx.serialization.json.JsonObject
import kotlinx.serialization.json.JsonPrimitive
import kotlinx.serialization.json.booleanOrNull
import kotlinx.serialization.json.jsonObject
import xynolog.annotations.BY_CODE_POINT
import xynolog.annotations.codePointsOf
import xynolog.channels.Response
import xynolog.types.EmptyObject
import xynolog.types.Fault
import xynolog.types.FrameRefusalReason
import xynolog.types.jsonOf
import xynolog.types.wireJson
import java.util.concurrent.ConcurrentHashMap

/*
 * The first fault of a value as one of the protocol's shapes. Every SDK holds
 * what it reads to the table of what each component schema requires
 * (REQUIRED_SCHEMAS, which codegen/lib/required writes by the rules of
 * codegen/lib/required/shape.ml) before it decodes it, and
 * names the first fault it finds the same way: a member the value lacks, or
 * one that is not what its schema allows. What the decoder refuses that the
 * table does not state is a fault of the value itself. A member that holds a
 * text none of those its shape recognizes (a failure's code a later peer may
 * send) is no fault: a reader leaves it out before it decodes the value.
 */

/** What a value must be: codegen/lib/required/shape.ml states what each part means. */
@Serializable
internal data class Shape(
    val ref: String? = null,
    val kinds: List<String>? = null,
    /** Of an object's member, the texts it is read as: one that holds a text none of these is read as absent. */
    val recognized: List<String>? = null,
    val enum: List<JsonPrimitive>? = null,
    val pattern: List<Term>? = null,
    val minLength: Int? = null,
    val maxLength: Int? = null,
    val minimum: Double? = null,
    val maximum: Double? = null,
    val minItems: Int? = null,
    val maxItems: Int? = null,
    val required: List<String>? = null,
    val members: Map<String, Shape>? = null,
    /** The only members an object may carry; null, where it may carry any. */
    val closed: List<String>? = null,
    val items: Shape? = null,
    val values: Shape? = null,
    val oneOf: List<Shape>? = null,
    val discriminator: Discriminator? = null,
    val allOf: List<Shape>? = null,
    /** Sets of members an object does not carry all of. */
    val notAll: List<List<String>>? = null,
    val minMembers: Int? = null,
    /** What each of an object's members' names must be. */
    val names: Shape? = null,
)

/** One term of a pattern, repeated at least `min` times and at most `max` (null: any number): a step or a group. */
@Serializable(with = TermSerializer::class)
internal sealed interface Term {
    val min: Int
    val max: Int?
}

/** A step of a pattern: a text's next code point, in one of the ranges `of`. */
@Serializable
internal data class Step(val of: List<List<Int>>, override val min: Int, override val max: Int? = null) : Term

/** A group of a pattern: the text's next code points, one of the series `either`. */
@Serializable
internal data class Group(val either: List<List<Term>>, override val min: Int, override val max: Int? = null) : Term

/** A term as codegen/lib/required writes it: a group where it states `either`, and a step where it does not. */
internal object TermSerializer : JsonContentPolymorphicSerializer<Term>(Term::class) {
    override fun selectDeserializer(element: JsonElement): DeserializationStrategy<Term> =
        if ("either" in element.jsonObject) Group.serializer() else Step.serializer()
}

/** The member whose value names the variant a union is. */
@Serializable
internal data class Discriminator(val property: String, val mapping: Map<String, Int>)

/** What every SDK says of the fault. */
internal fun Fault.said(): String = when {
    reason == FrameRefusalReason.Lacks -> "it has no `$member`"
    member.isEmpty() -> "it is malformed"
    else -> "its `$member` is malformed"
}

/** The fault of a value its decoder refuses that has no fault the table states: the value itself is malformed. */
internal val UNDECODED: Fault = Fault("", FrameRefusalReason.Malformed)

/** Each component's shape, read from the table as it is first asked for. */
private val schemas = ConcurrentHashMap<String, Shape>()

private fun schema(name: String): Shape = schemas.getOrPut(name) {
    wireJson.decodeFromString(Shape.serializer(), REQUIRED_SCHEMAS[name] ?: error("$name is no component schema of the spec"))
}

private val RESPONSE: String = Response.serializer(JsonElement.serializer()).descriptor.serialName
private val EMPTY: String = EmptyObject.serializer().descriptor.serialName
private const val TYPES = "xynolog.types."
private const val IDENTIFIERS = "xynolog.identifiers."

/**
 * What a value of `descriptor`'s type must be: a type of `xynolog.types` or a
 * kind of id, each its component schema; `Response` of one; `EmptyObject`; a
 * list of one; or a text, a number or a boolean, which is only that. Any other
 * type is no shape of the protocol, and is refused.
 */
internal fun shapeOf(descriptor: SerialDescriptor): Shape {
    val named = descriptor.serialName
    val component = listOf(TYPES, IDENTIFIERS).firstOrNull(named::startsWith)?.let(named::removePrefix)
    return when {
        named == RESPONSE -> Shape(kinds = listOf("object"), required = listOf("response"), members = mapOf("response" to shapeOf(descriptor.getElementDescriptor(0))))
        named == EMPTY -> Shape(kinds = listOf("object"))
        component != null -> {
            require(component in REQUIRED_SCHEMAS) { "$named is no component schema of the spec" }
            Shape(ref = component)
        }
        descriptor.kind == StructureKind.LIST -> Shape(kinds = listOf("array"), items = shapeOf(descriptor.getElementDescriptor(0)))
        else -> Shape(kinds = listOf(requireNotNull(PRIMITIVE_KINDS[descriptor.kind]) { "$named is no shape of the protocol" }))
    }
}

/** The kind of JSON value each primitive is read from. */
private val PRIMITIVE_KINDS: Map<SerialKind, String> = mapOf(
    PrimitiveKind.STRING to "string",
    PrimitiveKind.BOOLEAN to "boolean",
    PrimitiveKind.BYTE to "integer",
    PrimitiveKind.SHORT to "integer",
    PrimitiveKind.INT to "integer",
    PrimitiveKind.LONG to "integer",
    PrimitiveKind.FLOAT to "number",
    PrimitiveKind.DOUBLE to "number",
)

private tailrec fun resolved(shape: Shape): Shape = if (shape.ref == null) shape else resolved(schema(shape.ref))

/**
 * Whether `kinds` allow `value`: none allow any, and an integer is a number
 * whose double, the one nearest its text, has no fractional part, whatever its
 * exponent (`1e-9223372036854775809` is 0).
 */
private fun allows(kinds: List<String>?, value: JsonElement): Boolean = kinds == null || when (value) {
    JsonNull -> "null" in kinds
    is JsonObject -> "object" in kinds
    is JsonArray -> "array" in kinds
    is JsonPrimitive -> when {
        value.isString -> "string" in kinds
        value.booleanOrNull != null -> "boolean" in kinds
        else -> "number" in kinds || ("integer" in kinds && value.content.toDouble() % 1.0 == 0.0)
    }
}

private fun within(way: String, name: String): String = if (way.isEmpty()) name else "$way.$name"

/** Whether `count` is at least `least` and at most `most`, where each is stated. */
private fun counted(least: Int?, count: Int, most: Int?): Boolean = (least == null || count >= least) && (most == null || count <= most)

/** Whether `value` is `one`: a number is one whose double is its, and a text, a boolean and null are each only themselves. */
private fun isValue(one: JsonPrimitive, value: JsonElement): Boolean = when {
    value !is JsonPrimitive -> false
    one is JsonNull || value is JsonNull -> one == value
    one.isString || value.isString -> one.isString && value.isString && one.content == value.content
    one.booleanOrNull != null || value.booleanOrNull != null -> one.booleanOrNull == value.booleanOrNull
    else -> one.content.toDouble() == value.content.toDouble()
}

/**
 * Whether the code points from `at` are of `terms`, with `rest` taking what is
 * left after them: a step takes as many code points as it may and gives them
 * back one by one, and a group repeats as often as it may and gives
 * repetitions back the same way, until `rest` takes what is left.
 */
private fun series(terms: List<Term>, points: IntArray, at: Int, rest: (Int) -> Boolean): Boolean {
    val first = terms.firstOrNull() ?: return rest(at)
    val next = { after: Int -> series(terms.subList(1, terms.size), points, after, rest) }
    return when (first) {
        is Group -> repeated(first, points, at, 0, next)
        is Step -> {
            var taken = 0
            while (at + taken < points.size && (first.max == null || taken < first.max) && first.of.any { (from, to) -> points[at + taken] in from..to }) taken++
            while (taken >= first.min) {
                if (next(at + taken)) return true
                taken--
            }
            false
        }
    }
}

/**
 * Whether the code points from `at` are of `group` repeated once more than
 * `count` times or more, then of `next`: a repetition past the group's `min`
 * takes at least one code point.
 */
private fun repeated(group: Group, points: IntArray, at: Int, count: Int, next: (Int) -> Boolean): Boolean {
    if (group.max == null || count < group.max) {
        for (alternative in group.either) {
            val again = { after: Int -> (count < group.min || after > at) && repeated(group, points, after, count + 1, next) }
            if (series(alternative, points, at, again)) return true
        }
    }
    return count >= group.min && next(at)
}

/**
 * Whether `value` is one of `shape`'s values, a text is of its pattern and has
 * as many code points as it allows, a number is within its bounds, and an
 * array has as many items and an object as many members as it allows.
 */
private fun isAsStated(shape: Shape, value: JsonElement): Boolean {
    if (shape.enum != null && shape.enum.none { isValue(it, value) }) return false
    return when {
        value is JsonArray -> counted(shape.minItems, value.size, shape.maxItems)
        value is JsonObject -> counted(shape.minMembers, value.size, null)
        value !is JsonPrimitive || value is JsonNull -> true
        value.isString -> {
            val points = codePointsOf(value.content)
            counted(shape.minLength, points.size, shape.maxLength) && (shape.pattern == null || series(shape.pattern, points, 0) { it == points.size })
        }
        value.booleanOrNull != null -> true
        else -> value.content.toDouble().let { (shape.minimum == null || it >= shape.minimum) && (shape.maximum == null || it <= shape.maximum) }
    }
}

/**
 * A value as a reader reads it: `value` without each member that holds a text
 * none of the texts its shape recognizes names, wherever the walk finds one,
 * and `fault`, the first fault of what it read; null when it has none. What a
 * value with a fault is read as is nothing anyone reads.
 */
internal class Read(val value: JsonElement, val fault: Fault?)

/** `value` read as a value of `shape`, from `way`. */
internal fun readAt(shape: Shape, value: JsonElement, way: String): Read {
    val own = resolved(shape)
    if (!allows(own.kinds, value) || !isAsStated(own, value)) return Read(value, Fault(way, FrameRefusalReason.Malformed))
    var read = value
    if (read is JsonObject) {
        val members = readMembers(own, read, way)
        if (members.fault != null) return members
        read = members.value
    }
    if (read is JsonArray && own.items != null) {
        val items = mutableListOf<JsonElement>()
        for (item in read) {
            val itemRead = readAt(own.items, item, way)
            if (itemRead.fault != null) return itemRead
            items += itemRead.value
        }
        read = JsonArray(items)
    }
    if (own.oneOf != null) {
        val variant = readOneOf(own, own.oneOf, read, way)
        if (variant.fault != null) return variant
        read = variant.value
    }
    for (part in own.allOf.orEmpty()) {
        val composed = readAt(part, read, way)
        if (composed.fault != null) return composed
        read = composed.value
    }
    return Read(read, null)
}

/**
 * An object read by the members `shape` requires, by what its members are, by
 * the members it may not carry, by its members' names, by the sets of members
 * it may not carry all of, and by its values. A member that holds a text
 * none of the texts its shape recognizes is no fault, and is left out.
 */
private fun readMembers(shape: Shape, value: JsonObject, way: String): Read {
    val members = shape.members.orEmpty()
    for (name in shape.required.orEmpty()) {
        val held = value[name]
        val member = members[name]
        if (held == null || (held == JsonNull && member != null && !allows(resolved(member).kinds, JsonNull))) return Read(value, Fault(within(way, name), FrameRefusalReason.Lacks))
    }
    val read = value.toMutableMap()
    for ((name, member) in members) {
        val held = value[name] ?: continue
        if (isUnrecognized(member, held)) {
            read.remove(name)
            continue
        }
        val memberRead = readAt(member, held, within(way, name))
        if (memberRead.fault != null) return memberRead
        read[name] = memberRead.value
    }
    shape.closed?.let { closed -> value.keys.filter { it !in closed }.minWithOrNull(BY_CODE_POINT)?.let { return Read(value, Fault(within(way, it), FrameRefusalReason.Malformed)) } }
    shape.names?.let { names -> value.keys.sortedWith(BY_CODE_POINT).firstOrNull { readAt(names, JsonPrimitive(it), "").fault != null }?.let { return Read(value, Fault(within(way, it), FrameRefusalReason.Malformed)) } }
    shape.notAll?.let { sets -> if (sets.any { set -> set.all { it in value } }) return Read(value, Fault(way, FrameRefusalReason.Malformed)) }
    shape.values?.let { values ->
        for (key in read.keys.sortedWith(BY_CODE_POINT)) {
            val valueRead = readAt(values, read.getValue(key), way)
            if (valueRead.fault != null) return valueRead
            read[key] = valueRead.value
        }
    }
    return Read(JsonObject(read), null)
}

/** Whether `held` is a text none of the texts `member`'s shape recognizes names. */
private fun isUnrecognized(member: Shape, held: JsonElement): Boolean {
    val recognized = resolved(member).recognized ?: return false
    return held is JsonPrimitive && held.isString && held.content !in recognized
}

/**
 * `value` read as one of `variants`: the variant its discriminator names, or
 * else each variant whose kinds allow it. It is read as the first of them that
 * finds no fault, and only that one's members are left out; when each finds
 * one, it has the first one's; and a value no variant allows is malformed.
 */
private fun readOneOf(shape: Shape, variants: List<Shape>, value: JsonElement, way: String): Read {
    val named = shape.discriminator?.let { discriminator ->
        ((value as? JsonObject)?.get(discriminator.property) as? JsonPrimitive)?.takeIf { it.isString }?.content?.let { discriminator.mapping[it] }
    }
    val candidates = named?.let { listOf(variants[it]) } ?: variants.filter { allows(resolved(it).kinds, value) }
    if (candidates.isEmpty()) return Read(value, Fault(way, FrameRefusalReason.Malformed))
    val first = readAt(candidates.first(), value, way)
    if (first.fault == null) return first
    for (candidate in candidates.drop(1)) {
        val read = readAt(candidate, value, way)
        if (read.fault == null) return read
    }
    return first
}

/** `value` as a reader reads it as a value of `descriptor`'s type, by the rules every SDK reads the table by, and its first fault. */
internal fun readOf(descriptor: SerialDescriptor, value: JsonElement): Read = readAt(shapeOf(descriptor), value, "")

/** The first fault `value` has as a value of `descriptor`'s type, by the rules every SDK reads the table by; null when it has none. */
internal fun faultOf(descriptor: SerialDescriptor, value: JsonElement): Fault? = readOf(descriptor, value).fault

/** The first fault `value` has as a value of the component schema `name`, which no type of `xynolog.types` is the class of; null when it has none. */
internal fun faultOfSchema(name: String, value: JsonElement): Fault? = readAt(Shape(ref = name), value, "").fault

/** The values the component schema `name` allows its member `member`, as its `enum` states them. */
internal fun valuesOf(name: String, member: String): List<JsonPrimitive> =
    checkNotNull(resolved(schema(name)).members?.get(member)?.let(::resolved)?.enum) { "$name's $member states no values" }

/** The first fault of the JSON `text` as a value of `descriptor`'s type: a text that is no JSON is malformed. */
internal fun faultIn(descriptor: SerialDescriptor, text: String): Fault? {
    val value = try {
        jsonOf(text)
    } catch (_: SerializationException) {
        return UNDECODED
    }
    return faultOf(descriptor, value)
}
