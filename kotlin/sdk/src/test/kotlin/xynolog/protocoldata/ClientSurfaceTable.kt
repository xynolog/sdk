// Generated from the model of specs/src/client/surface.json; do not edit.
// Regenerate: make generate (codegen/lib/loaders/kotlin.ml)

package xynolog.protocoldata

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import kotlinx.serialization.builtins.serializer
import kotlinx.serialization.json.JsonElement
import xynolog.Generated
import xynolog.types.Kind
import xynolog.types.Literal
import xynolog.types.Signature
import xynolog.types.SignatureUnionSerializer
import xynolog.types.WrapperSerializer

/** `shapes` of the model of ClientSurface. */
@Generated
@Serializable
public data class ClientSurfaceShapes(
    public val promise: String,
    public val stream: String,
    public val delegation: String,
    public val upload: String,
    public val cache: String,
    public val signal: String,
    public val count: String,
    public val events: String,
    public val claims: String,
)

/** `via` of the model of ClientSurface. */
@Generated
@Serializable
public data class ClientSurfaceVia(
    public val request: String,
    public val emit: String,
    public val local: String,
    public val content: String,
    public val gateway: String,
    public val observes: String,
)

/** `fixtures` of the model of ClientSurface. */
@Generated
@Serializable
public data class ClientSurfaceFixtures(
    public val context: JsonElement,
    public val selector: JsonElement,
)

/** `shape` of the model of ClientSurface. */
@Generated
@Serializable
public enum class ClientSurfaceShape(
    /** The value as the wire spells it. */
    public val value: String,
) {
    @SerialName("promise")
    Promise("promise"),

    @SerialName("stream")
    Stream("stream"),

    @SerialName("delegation")
    Delegation("delegation"),

    @SerialName("upload")
    Upload("upload"),

    @SerialName("cache")
    Cache("cache"),

    @SerialName("signal")
    Signal("signal"),

    @SerialName("count")
    Count("count"),

    @SerialName("events")
    Events("events"),

    @SerialName("claims")
    Claims("claims"),
}

/** `request` of the model of ClientSurface. */
@Generated
@Serializable
public data class ClientSurfaceRequest(
    public val request: String,
)

/** `emit` of the model of ClientSurface. */
@Generated
@Serializable
public data class ClientSurfaceEmit(
    public val emit: String,
)

/** `local` of the model of ClientSurface. */
@Generated
@Serializable
public data class ClientSurfaceLocal(
    public val local: String,
)

/** `content` of the model of ClientSurface. */
@Generated
@Serializable
public data class ClientSurfaceContent(
    public val content: String,
)

/** `gateway` of the model of ClientSurface. */
@Generated
@Serializable
public data class ClientSurfaceGateway(
    public val gateway: String,
)

/** `observes` of the model of ClientSurface. */
@Generated
@Serializable
public data class ClientSurfaceObserves(
    public val observes: String,
)

/** `item_via` of the model of ClientSurface: one of its cases, the one the value is. */
@Generated
@Serializable(with = ClientSurfaceItemViaSerializer::class)
public sealed interface ClientSurfaceItemVia {
    /** The case Request: its payload, as `value`. */
    @Serializable(with = ClientSurfaceItemVia.Request.Serializer::class)
    public data class Request(public val value: ClientSurfaceRequest) : ClientSurfaceItemVia {
        internal object Serializer : WrapperSerializer<ClientSurfaceItemVia.Request, ClientSurfaceRequest>(ClientSurfaceItemVia.Request::class, ClientSurfaceRequest.serializer(), { ClientSurfaceItemVia.Request(it) }, ClientSurfaceItemVia.Request::value)
    }

    /** The case Emit: its payload, as `value`. */
    @Serializable(with = ClientSurfaceItemVia.Emit.Serializer::class)
    public data class Emit(public val value: ClientSurfaceEmit) : ClientSurfaceItemVia {
        internal object Serializer : WrapperSerializer<ClientSurfaceItemVia.Emit, ClientSurfaceEmit>(ClientSurfaceItemVia.Emit::class, ClientSurfaceEmit.serializer(), { ClientSurfaceItemVia.Emit(it) }, ClientSurfaceItemVia.Emit::value)
    }

    /** The case Local: its payload, as `value`. */
    @Serializable(with = ClientSurfaceItemVia.Local.Serializer::class)
    public data class Local(public val value: ClientSurfaceLocal) : ClientSurfaceItemVia {
        internal object Serializer : WrapperSerializer<ClientSurfaceItemVia.Local, ClientSurfaceLocal>(ClientSurfaceItemVia.Local::class, ClientSurfaceLocal.serializer(), { ClientSurfaceItemVia.Local(it) }, ClientSurfaceItemVia.Local::value)
    }

    /** The case Content: its payload, as `value`. */
    @Serializable(with = ClientSurfaceItemVia.Content.Serializer::class)
    public data class Content(public val value: ClientSurfaceContent) : ClientSurfaceItemVia {
        internal object Serializer : WrapperSerializer<ClientSurfaceItemVia.Content, ClientSurfaceContent>(ClientSurfaceItemVia.Content::class, ClientSurfaceContent.serializer(), { ClientSurfaceItemVia.Content(it) }, ClientSurfaceItemVia.Content::value)
    }

    /** The case Gateway: its payload, as `value`. */
    @Serializable(with = ClientSurfaceItemVia.Gateway.Serializer::class)
    public data class Gateway(public val value: ClientSurfaceGateway) : ClientSurfaceItemVia {
        internal object Serializer : WrapperSerializer<ClientSurfaceItemVia.Gateway, ClientSurfaceGateway>(ClientSurfaceItemVia.Gateway::class, ClientSurfaceGateway.serializer(), { ClientSurfaceItemVia.Gateway(it) }, ClientSurfaceItemVia.Gateway::value)
    }

    /** The case Observes: its payload, as `value`. */
    @Serializable(with = ClientSurfaceItemVia.Observes.Serializer::class)
    public data class Observes(public val value: ClientSurfaceObserves) : ClientSurfaceItemVia {
        internal object Serializer : WrapperSerializer<ClientSurfaceItemVia.Observes, ClientSurfaceObserves>(ClientSurfaceItemVia.Observes::class, ClientSurfaceObserves.serializer(), { ClientSurfaceItemVia.Observes(it) }, ClientSurfaceItemVia.Observes::value)
    }
}

internal object ClientSurfaceItemViaSerializer : SignatureUnionSerializer<ClientSurfaceItemVia>(
    ClientSurfaceItemVia::class,
    members = listOf(
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("request"),
                allowed = listOf("request"),
                fixed = emptyList(),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("emit"),
                allowed = listOf("emit"),
                fixed = emptyList(),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("local"),
                allowed = listOf("local"),
                fixed = emptyList(),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("content"),
                allowed = listOf("content"),
                fixed = emptyList(),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("gateway"),
                allowed = listOf("gateway"),
                fixed = emptyList(),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("observes"),
                allowed = listOf("observes"),
                fixed = emptyList(),
                values = null,
            ),
        ),
    ),
    variants = {
        listOf(
            ClientSurfaceItemVia.Request.serializer(),
            ClientSurfaceItemVia.Emit.serializer(),
            ClientSurfaceItemVia.Local.serializer(),
            ClientSurfaceItemVia.Content.serializer(),
            ClientSurfaceItemVia.Gateway.serializer(),
            ClientSurfaceItemVia.Observes.serializer(),
        )
    },
)

/** `value_schema` of the model of ClientSurface. */
@Generated
@Serializable
public data class ClientSurfaceValueSchema(
    public val typeParameter: String,
)

/** `by_member` of the model of ClientSurface. */
@Generated
@Serializable
public data class ClientSurfaceByMember(
    public val member: String,
)

/** `by_parameter` of the model of ClientSurface. */
@Generated
@Serializable
public data class ClientSurfaceByParameter(
    public val parameter: String,
)

/** `by` of the model of ClientSurface: one of its cases, the one the value is. */
@Generated
@Serializable(with = ClientSurfaceBySerializer::class)
public sealed interface ClientSurfaceBy {
    /** The case By_member: its payload, as `value`. */
    @Serializable(with = ClientSurfaceBy.ByMember.Serializer::class)
    public data class ByMember(public val value: ClientSurfaceByMember) : ClientSurfaceBy {
        internal object Serializer : WrapperSerializer<ClientSurfaceBy.ByMember, ClientSurfaceByMember>(ClientSurfaceBy.ByMember::class, ClientSurfaceByMember.serializer(), { ClientSurfaceBy.ByMember(it) }, ClientSurfaceBy.ByMember::value)
    }

    /** The case By_parameter: its payload, as `value`. */
    @Serializable(with = ClientSurfaceBy.ByParameter.Serializer::class)
    public data class ByParameter(public val value: ClientSurfaceByParameter) : ClientSurfaceBy {
        internal object Serializer : WrapperSerializer<ClientSurfaceBy.ByParameter, ClientSurfaceByParameter>(ClientSurfaceBy.ByParameter::class, ClientSurfaceByParameter.serializer(), { ClientSurfaceBy.ByParameter(it) }, ClientSurfaceBy.ByParameter::value)
    }
}

internal object ClientSurfaceBySerializer : SignatureUnionSerializer<ClientSurfaceBy>(
    ClientSurfaceBy::class,
    members = listOf(
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("member"),
                allowed = listOf("member"),
                fixed = emptyList(),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("parameter"),
                allowed = listOf("parameter"),
                fixed = emptyList(),
                values = null,
            ),
        ),
    ),
    variants = {
        listOf(
            ClientSurfaceBy.ByMember.serializer(),
            ClientSurfaceBy.ByParameter.serializer(),
        )
    },
)

/** `in_` of the model of ClientSurface. */
@Generated
@Serializable
public enum class ClientSurfaceIn(
    /** The value as the wire spells it. */
    public val value: String,
) {
    @SerialName("takes")
    Takes("takes"),

    @SerialName("channels")
    Channels("channels"),

    @SerialName("request")
    Request("request"),

    @SerialName("result")
    Result("result"),
}

/** `decided` of the model of ClientSurface. */
@Generated
@Serializable
public data class ClientSurfaceDecided(
    public val by: ClientSurfaceBy,
    public val `in`: ClientSurfaceIn,
)

/** `item_value_schema` of the model of ClientSurface. */
@Generated
@Serializable
public data class ClientSurfaceItemValueSchema(
    public val decided: ClientSurfaceDecided,
)

/** `type_arguments_value` of the model of ClientSurface: one of its cases, the one the value is. */
@Generated
@Serializable(with = ClientSurfaceTypeArgumentsValueSerializer::class)
public sealed interface ClientSurfaceTypeArgumentsValue {
    /** The case Type_parameter: its payload, as `value`. */
    @Serializable(with = ClientSurfaceTypeArgumentsValue.TypeParameter.Serializer::class)
    public data class TypeParameter(public val value: ClientSurfaceValueSchema) : ClientSurfaceTypeArgumentsValue {
        internal object Serializer : WrapperSerializer<ClientSurfaceTypeArgumentsValue.TypeParameter, ClientSurfaceValueSchema>(ClientSurfaceTypeArgumentsValue.TypeParameter::class, ClientSurfaceValueSchema.serializer(), { ClientSurfaceTypeArgumentsValue.TypeParameter(it) }, ClientSurfaceTypeArgumentsValue.TypeParameter::value)
    }

    /** The case Decided: its payload, as `value`. */
    @Serializable(with = ClientSurfaceTypeArgumentsValue.Decided.Serializer::class)
    public data class Decided(public val value: ClientSurfaceItemValueSchema) : ClientSurfaceTypeArgumentsValue {
        internal object Serializer : WrapperSerializer<ClientSurfaceTypeArgumentsValue.Decided, ClientSurfaceItemValueSchema>(ClientSurfaceTypeArgumentsValue.Decided::class, ClientSurfaceItemValueSchema.serializer(), { ClientSurfaceTypeArgumentsValue.Decided(it) }, ClientSurfaceTypeArgumentsValue.Decided::value)
    }
}

internal object ClientSurfaceTypeArgumentsValueSerializer : SignatureUnionSerializer<ClientSurfaceTypeArgumentsValue>(
    ClientSurfaceTypeArgumentsValue::class,
    members = listOf(
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("typeParameter"),
                allowed = listOf("typeParameter"),
                fixed = emptyList(),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("decided"),
                allowed = listOf("decided"),
                fixed = emptyList(),
                values = null,
            ),
        ),
    ),
    variants = {
        listOf(
            ClientSurfaceTypeArgumentsValue.TypeParameter.serializer(),
            ClientSurfaceTypeArgumentsValue.Decided.serializer(),
        )
    },
)

/** `reference` of the model of ClientSurface. */
@Generated
@Serializable
public data class ClientSurfaceReference(
    @SerialName("\$ref")
    public val ref: String,
    public val typeArguments: Map<String, ClientSurfaceTypeArgumentsValue>? = null,
)

/** `type_` of the model of ClientSurface. */
@Generated
@Serializable
public enum class ClientSurfaceType(
    /** The value as the wire spells it. */
    public val value: String,
) {
    @SerialName("integer")
    Integer("integer"),

    @SerialName("string")
    String("string"),

    @SerialName("boolean")
    Boolean("boolean"),
}

/** `scalar` of the model of ClientSurface. */
@Generated
@Serializable
public data class ClientSurfaceScalar(
    public val type: ClientSurfaceType,
    public val minimum: Long? = null,
    public val maximum: Long? = null,
    public val format: String? = null,
    public val description: String,
) {
    init {
        require(format == null || format == "date-time") { "ClientSurfaceScalar states format as \"date-time\"" }
    }
}

/** `schema` of the model of ClientSurface: one of its cases, the one the value is. */
@Generated
@Serializable(with = ClientSurfaceSchemaSerializer::class)
public sealed interface ClientSurfaceSchema {
    /** The case Reference: its payload, as `value`. */
    @Serializable(with = ClientSurfaceSchema.Reference.Serializer::class)
    public data class Reference(public val value: ClientSurfaceReference) : ClientSurfaceSchema {
        internal object Serializer : WrapperSerializer<ClientSurfaceSchema.Reference, ClientSurfaceReference>(ClientSurfaceSchema.Reference::class, ClientSurfaceReference.serializer(), { ClientSurfaceSchema.Reference(it) }, ClientSurfaceSchema.Reference::value)
    }

    /** The case Scalar: its payload, as `value`. */
    @Serializable(with = ClientSurfaceSchema.Scalar.Serializer::class)
    public data class Scalar(public val value: ClientSurfaceScalar) : ClientSurfaceSchema {
        internal object Serializer : WrapperSerializer<ClientSurfaceSchema.Scalar, ClientSurfaceScalar>(ClientSurfaceSchema.Scalar::class, ClientSurfaceScalar.serializer(), { ClientSurfaceSchema.Scalar(it) }, ClientSurfaceSchema.Scalar::value)
    }

    /** The case Type_parameter: its payload, as `value`. */
    @Serializable(with = ClientSurfaceSchema.TypeParameter.Serializer::class)
    public data class TypeParameter(public val value: ClientSurfaceValueSchema) : ClientSurfaceSchema {
        internal object Serializer : WrapperSerializer<ClientSurfaceSchema.TypeParameter, ClientSurfaceValueSchema>(ClientSurfaceSchema.TypeParameter::class, ClientSurfaceValueSchema.serializer(), { ClientSurfaceSchema.TypeParameter(it) }, ClientSurfaceSchema.TypeParameter::value)
    }

    /** The case Decided: its payload, as `value`. */
    @Serializable(with = ClientSurfaceSchema.Decided.Serializer::class)
    public data class Decided(public val value: ClientSurfaceItemValueSchema) : ClientSurfaceSchema {
        internal object Serializer : WrapperSerializer<ClientSurfaceSchema.Decided, ClientSurfaceItemValueSchema>(ClientSurfaceSchema.Decided::class, ClientSurfaceItemValueSchema.serializer(), { ClientSurfaceSchema.Decided(it) }, ClientSurfaceSchema.Decided::value)
    }
}

internal object ClientSurfaceSchemaSerializer : SignatureUnionSerializer<ClientSurfaceSchema>(
    ClientSurfaceSchema::class,
    members = listOf(
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("\$ref"),
                allowed = listOf("\$ref", "typeArguments"),
                fixed = emptyList(),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("type", "description"),
                allowed = listOf("type", "minimum", "maximum", "format", "description"),
                fixed = listOf("format" to listOf(Literal.Text("date-time"))),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("typeParameter"),
                allowed = listOf("typeParameter"),
                fixed = emptyList(),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("decided"),
                allowed = listOf("decided"),
                fixed = emptyList(),
                values = null,
            ),
        ),
    ),
    variants = {
        listOf(
            ClientSurfaceSchema.Reference.serializer(),
            ClientSurfaceSchema.Scalar.serializer(),
            ClientSurfaceSchema.TypeParameter.serializer(),
            ClientSurfaceSchema.Decided.serializer(),
        )
    },
)

/** `value` of the model of ClientSurface. */
@Generated
@Serializable
public data class ClientSurfaceValue(
    public val parameter: String,
    public val schema: ClientSurfaceSchema? = null,
    public val required: Boolean,
    public val absent: Boolean? = null,
    public val refused: ClientSurfaceReference? = null,
)

/** `handed` of the model of ClientSurface. */
@Generated
@Serializable
public data class ClientSurfaceHanded(
    public val parameter: String,
    public val handed: String,
    public val schema: ClientSurfaceSchema,
)

/** `callback` of the model of ClientSurface. */
@Generated
@Serializable
public data class ClientSurfaceCallback(
    public val parameter: String,
    public val calls: ClientSurfaceSchema,
    public val required: Boolean,
    public val returns: ClientSurfaceSchema?,
)

/** `parameters_item` of the model of ClientSurface: one of its cases, the one the value is. */
@Generated
@Serializable(with = ClientSurfaceParametersItemSerializer::class)
public sealed interface ClientSurfaceParametersItem {
    /** The case Value: its payload, as `value`. */
    @Serializable(with = ClientSurfaceParametersItem.Value.Serializer::class)
    public data class Value(public val value: ClientSurfaceValue) : ClientSurfaceParametersItem {
        internal object Serializer : WrapperSerializer<ClientSurfaceParametersItem.Value, ClientSurfaceValue>(ClientSurfaceParametersItem.Value::class, ClientSurfaceValue.serializer(), { ClientSurfaceParametersItem.Value(it) }, ClientSurfaceParametersItem.Value::value)
    }

    /** The case Handed: its payload, as `value`. */
    @Serializable(with = ClientSurfaceParametersItem.Handed.Serializer::class)
    public data class Handed(public val value: ClientSurfaceHanded) : ClientSurfaceParametersItem {
        internal object Serializer : WrapperSerializer<ClientSurfaceParametersItem.Handed, ClientSurfaceHanded>(ClientSurfaceParametersItem.Handed::class, ClientSurfaceHanded.serializer(), { ClientSurfaceParametersItem.Handed(it) }, ClientSurfaceParametersItem.Handed::value)
    }

    /** The case Callback: its payload, as `value`. */
    @Serializable(with = ClientSurfaceParametersItem.Callback.Serializer::class)
    public data class Callback(public val value: ClientSurfaceCallback) : ClientSurfaceParametersItem {
        internal object Serializer : WrapperSerializer<ClientSurfaceParametersItem.Callback, ClientSurfaceCallback>(ClientSurfaceParametersItem.Callback::class, ClientSurfaceCallback.serializer(), { ClientSurfaceParametersItem.Callback(it) }, ClientSurfaceParametersItem.Callback::value)
    }
}

internal object ClientSurfaceParametersItemSerializer : SignatureUnionSerializer<ClientSurfaceParametersItem>(
    ClientSurfaceParametersItem::class,
    members = listOf(
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("parameter", "required"),
                allowed = listOf("parameter", "schema", "required", "absent", "refused"),
                fixed = emptyList(),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("parameter", "handed", "schema"),
                allowed = listOf("parameter", "handed", "schema"),
                fixed = emptyList(),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("parameter", "calls", "returns", "required"),
                allowed = listOf("parameter", "calls", "required", "returns"),
                fixed = emptyList(),
                values = null,
            ),
        ),
    ),
    variants = {
        listOf(
            ClientSurfaceParametersItem.Value.serializer(),
            ClientSurfaceParametersItem.Handed.serializer(),
            ClientSurfaceParametersItem.Callback.serializer(),
        )
    },
)

/** `then_item_request` of the model of ClientSurface. */
@Generated
@Serializable
public data class ClientSurfaceThenItemRequest(
    public val request: String,
    public val sends: JsonElement,
)

/** `then_item_content` of the model of ClientSurface. */
@Generated
@Serializable
public data class ClientSurfaceThenItemContent(
    public val content: String,
    public val sends: JsonElement,
)

/** `then_item` of the model of ClientSurface: one of its cases, the one the value is. */
@Generated
@Serializable(with = ClientSurfaceThenItemSerializer::class)
public sealed interface ClientSurfaceThenItem {
    /** The case Request: its payload, as `value`. */
    @Serializable(with = ClientSurfaceThenItem.Request.Serializer::class)
    public data class Request(public val value: ClientSurfaceThenItemRequest) : ClientSurfaceThenItem {
        internal object Serializer : WrapperSerializer<ClientSurfaceThenItem.Request, ClientSurfaceThenItemRequest>(ClientSurfaceThenItem.Request::class, ClientSurfaceThenItemRequest.serializer(), { ClientSurfaceThenItem.Request(it) }, ClientSurfaceThenItem.Request::value)
    }

    /** The case Content: its payload, as `value`. */
    @Serializable(with = ClientSurfaceThenItem.Content.Serializer::class)
    public data class Content(public val value: ClientSurfaceThenItemContent) : ClientSurfaceThenItem {
        internal object Serializer : WrapperSerializer<ClientSurfaceThenItem.Content, ClientSurfaceThenItemContent>(ClientSurfaceThenItem.Content::class, ClientSurfaceThenItemContent.serializer(), { ClientSurfaceThenItem.Content(it) }, ClientSurfaceThenItem.Content::value)
    }
}

internal object ClientSurfaceThenItemSerializer : SignatureUnionSerializer<ClientSurfaceThenItem>(
    ClientSurfaceThenItem::class,
    members = listOf(
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("request", "sends"),
                allowed = listOf("request", "sends"),
                fixed = emptyList(),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("content", "sends"),
                allowed = listOf("content", "sends"),
                fixed = emptyList(),
                values = null,
            ),
        ),
    ),
    variants = {
        listOf(
            ClientSurfaceThenItem.Request.serializer(),
            ClientSurfaceThenItem.Content.serializer(),
        )
    },
)

/** `cases_item` of the model of ClientSurface. */
@Generated
@Serializable
public data class ClientSurfaceCasesItem(
    public val why: String? = null,
    public val args: JsonElement,
    public val sends: JsonElement,
    @Serializable(with = StatedJsonSerializer::class)
    public val answers: JsonElement? = null,
    public val then: List<ClientSurfaceThenItem>? = null,
    public val correlationId: String? = null,
)

/** `methods_item` of the model of ClientSurface. */
@Generated
@Serializable
public data class ClientSurfaceMethodsItem(
    public val method: String,
    public val shape: ClientSurfaceShape,
    public val via: ClientSurfaceItemVia,
    public val parameters: List<ClientSurfaceParametersItem>,
    public val returns: ClientSurfaceSchema?,
    public val cases: List<ClientSurfaceCasesItem>,
)

/** `namespaces_item` of the model of ClientSurface. */
@Generated
@Serializable
public data class ClientSurfaceNamespacesItem(
    public val namespace: String,
    public val docs: String,
    public val methods: List<ClientSurfaceMethodsItem>,
)

/** `named_value` of the model of ClientSurface. */
@Generated
@Serializable
public data class ClientSurfaceNamedValue(
    public val name: String,
    public val why: String,
)

/** `gives_value` of the model of ClientSurface. */
@Generated
@Serializable
public data class ClientSurfaceGivesValue(
    public val form: String,
    public val schema: ClientSurfaceSchema? = null,
    public val absent: Boolean? = null,
) {
    init {
        require(form == "value") { "ClientSurfaceGivesValue states form as \"value\"" }
    }
}

/** `watched` of the model of ClientSurface. */
@Generated
@Serializable
public data class ClientSurfaceWatched(
    public val form: String,
    public val schema: ClientSurfaceSchema? = null,
    public val absent: Boolean? = null,
) {
    init {
        require(form == "watched") { "ClientSurfaceWatched states form as \"watched\"" }
    }
}

/** `stream` of the model of ClientSurface. */
@Generated
@Serializable
public data class ClientSurfaceStream(
    public val form: String,
    public val schema: ClientSurfaceSchema? = null,
) {
    init {
        require(form == "stream") { "ClientSurfaceStream states form as \"stream\"" }
    }
}

/** `settles` of the model of ClientSurface. */
@Generated
@Serializable
public data class ClientSurfaceSettles(
    public val form: String,
) {
    init {
        require(form == "settles") { "ClientSurfaceSettles states form as \"settles\"" }
    }
}

/** `cancels` of the model of ClientSurface. */
@Generated
@Serializable
public data class ClientSurfaceCancels(
    public val form: String,
) {
    init {
        require(form == "cancels") { "ClientSurfaceCancels states form as \"cancels\"" }
    }
}

/** `returns_handed` of the model of ClientSurface. */
@Generated
@Serializable
public data class ClientSurfaceReturnsHanded(
    public val handed: String,
)

/** `returns_function` of the model of ClientSurface. */
@Generated
@Serializable
public data class ClientSurfaceReturnsFunction(
    public val function: String,
)

/** `returns_stream` of the model of ClientSurface. */
@Generated
@Serializable
public data class ClientSurfaceReturnsStream(
    public val stream: ClientSurfaceSchema,
    public val refused: ClientSurfaceReference? = null,
)

/** `items` of the model of ClientSurface. */
@Generated
@Serializable
public data class ClientSurfaceItems(
    public val list: ClientSurfaceSchema,
)

/** `returns` of the model of ClientSurface: one of its cases, the one the value is. */
@Generated
@Serializable(with = ClientSurfaceReturnsSerializer::class)
public sealed interface ClientSurfaceReturns {
    /** The case Reference: its payload, as `value`. */
    @Serializable(with = ClientSurfaceReturns.Reference.Serializer::class)
    public data class Reference(public val value: ClientSurfaceReference) : ClientSurfaceReturns {
        internal object Serializer : WrapperSerializer<ClientSurfaceReturns.Reference, ClientSurfaceReference>(ClientSurfaceReturns.Reference::class, ClientSurfaceReference.serializer(), { ClientSurfaceReturns.Reference(it) }, ClientSurfaceReturns.Reference::value)
    }

    /** The case Scalar: its payload, as `value`. */
    @Serializable(with = ClientSurfaceReturns.Scalar.Serializer::class)
    public data class Scalar(public val value: ClientSurfaceScalar) : ClientSurfaceReturns {
        internal object Serializer : WrapperSerializer<ClientSurfaceReturns.Scalar, ClientSurfaceScalar>(ClientSurfaceReturns.Scalar::class, ClientSurfaceScalar.serializer(), { ClientSurfaceReturns.Scalar(it) }, ClientSurfaceReturns.Scalar::value)
    }

    /** The case Type_parameter: its payload, as `value`. */
    @Serializable(with = ClientSurfaceReturns.TypeParameter.Serializer::class)
    public data class TypeParameter(public val value: ClientSurfaceValueSchema) : ClientSurfaceReturns {
        internal object Serializer : WrapperSerializer<ClientSurfaceReturns.TypeParameter, ClientSurfaceValueSchema>(ClientSurfaceReturns.TypeParameter::class, ClientSurfaceValueSchema.serializer(), { ClientSurfaceReturns.TypeParameter(it) }, ClientSurfaceReturns.TypeParameter::value)
    }

    /** The case Decided: its payload, as `value`. */
    @Serializable(with = ClientSurfaceReturns.Decided.Serializer::class)
    public data class Decided(public val value: ClientSurfaceItemValueSchema) : ClientSurfaceReturns {
        internal object Serializer : WrapperSerializer<ClientSurfaceReturns.Decided, ClientSurfaceItemValueSchema>(ClientSurfaceReturns.Decided::class, ClientSurfaceItemValueSchema.serializer(), { ClientSurfaceReturns.Decided(it) }, ClientSurfaceReturns.Decided::value)
    }

    /** The case Handed: its payload, as `value`. */
    @Serializable(with = ClientSurfaceReturns.Handed.Serializer::class)
    public data class Handed(public val value: ClientSurfaceReturnsHanded) : ClientSurfaceReturns {
        internal object Serializer : WrapperSerializer<ClientSurfaceReturns.Handed, ClientSurfaceReturnsHanded>(ClientSurfaceReturns.Handed::class, ClientSurfaceReturnsHanded.serializer(), { ClientSurfaceReturns.Handed(it) }, ClientSurfaceReturns.Handed::value)
    }

    /** The case Function: its payload, as `value`. */
    @Serializable(with = ClientSurfaceReturns.Function.Serializer::class)
    public data class Function(public val value: ClientSurfaceReturnsFunction) : ClientSurfaceReturns {
        internal object Serializer : WrapperSerializer<ClientSurfaceReturns.Function, ClientSurfaceReturnsFunction>(ClientSurfaceReturns.Function::class, ClientSurfaceReturnsFunction.serializer(), { ClientSurfaceReturns.Function(it) }, ClientSurfaceReturns.Function::value)
    }

    /** The case Stream: its payload, as `value`. */
    @Serializable(with = ClientSurfaceReturns.Stream.Serializer::class)
    public data class Stream(public val value: ClientSurfaceReturnsStream) : ClientSurfaceReturns {
        internal object Serializer : WrapperSerializer<ClientSurfaceReturns.Stream, ClientSurfaceReturnsStream>(ClientSurfaceReturns.Stream::class, ClientSurfaceReturnsStream.serializer(), { ClientSurfaceReturns.Stream(it) }, ClientSurfaceReturns.Stream::value)
    }

    /** The case Items: its payload, as `value`. */
    @Serializable(with = ClientSurfaceReturns.Items.Serializer::class)
    public data class Items(public val value: ClientSurfaceItems) : ClientSurfaceReturns {
        internal object Serializer : WrapperSerializer<ClientSurfaceReturns.Items, ClientSurfaceItems>(ClientSurfaceReturns.Items::class, ClientSurfaceItems.serializer(), { ClientSurfaceReturns.Items(it) }, ClientSurfaceReturns.Items::value)
    }
}

internal object ClientSurfaceReturnsSerializer : SignatureUnionSerializer<ClientSurfaceReturns>(
    ClientSurfaceReturns::class,
    members = listOf(
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("\$ref"),
                allowed = listOf("\$ref", "typeArguments"),
                fixed = emptyList(),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("type", "description"),
                allowed = listOf("type", "minimum", "maximum", "format", "description"),
                fixed = listOf("format" to listOf(Literal.Text("date-time"))),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("typeParameter"),
                allowed = listOf("typeParameter"),
                fixed = emptyList(),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("decided"),
                allowed = listOf("decided"),
                fixed = emptyList(),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("handed"),
                allowed = listOf("handed"),
                fixed = emptyList(),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("function"),
                allowed = listOf("function"),
                fixed = emptyList(),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("stream"),
                allowed = listOf("stream", "refused"),
                fixed = emptyList(),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("list"),
                allowed = listOf("list"),
                fixed = emptyList(),
                values = null,
            ),
        ),
    ),
    variants = {
        listOf(
            ClientSurfaceReturns.Reference.serializer(),
            ClientSurfaceReturns.Scalar.serializer(),
            ClientSurfaceReturns.TypeParameter.serializer(),
            ClientSurfaceReturns.Decided.serializer(),
            ClientSurfaceReturns.Handed.serializer(),
            ClientSurfaceReturns.Function.serializer(),
            ClientSurfaceReturns.Stream.serializer(),
            ClientSurfaceReturns.Items.serializer(),
        )
    },
)

/** `signature` of the model of ClientSurface. */
@Generated
@Serializable
public data class ClientSurfaceSignature(
    public val parameters: List<ClientSurfaceParametersItem>,
    public val returns: ClientSurfaceReturns?,
    public val absent: Boolean? = null,
)

/** `function_` of the model of ClientSurface. */
@Generated
@Serializable
public data class ClientSurfaceFunction(
    public val form: String,
    public val signature: ClientSurfaceSignature? = null,
) {
    init {
        require(form == "function") { "ClientSurfaceFunction states form as \"function\"" }
    }
}

/** `gives` of the model of ClientSurface: one of its cases, the one the value is. */
@Generated
@Serializable(with = ClientSurfaceGivesSerializer::class)
public sealed interface ClientSurfaceGives {
    /** The case Value: its payload, as `value`. */
    @Serializable(with = ClientSurfaceGives.Value.Serializer::class)
    public data class Value(public val value: ClientSurfaceGivesValue) : ClientSurfaceGives {
        internal object Serializer : WrapperSerializer<ClientSurfaceGives.Value, ClientSurfaceGivesValue>(ClientSurfaceGives.Value::class, ClientSurfaceGivesValue.serializer(), { ClientSurfaceGives.Value(it) }, ClientSurfaceGives.Value::value)
    }

    /** The case Watched: its payload, as `value`. */
    @Serializable(with = ClientSurfaceGives.Watched.Serializer::class)
    public data class Watched(public val value: ClientSurfaceWatched) : ClientSurfaceGives {
        internal object Serializer : WrapperSerializer<ClientSurfaceGives.Watched, ClientSurfaceWatched>(ClientSurfaceGives.Watched::class, ClientSurfaceWatched.serializer(), { ClientSurfaceGives.Watched(it) }, ClientSurfaceGives.Watched::value)
    }

    /** The case Stream: its payload, as `value`. */
    @Serializable(with = ClientSurfaceGives.Stream.Serializer::class)
    public data class Stream(public val value: ClientSurfaceStream) : ClientSurfaceGives {
        internal object Serializer : WrapperSerializer<ClientSurfaceGives.Stream, ClientSurfaceStream>(ClientSurfaceGives.Stream::class, ClientSurfaceStream.serializer(), { ClientSurfaceGives.Stream(it) }, ClientSurfaceGives.Stream::value)
    }

    /** The case Settles: its payload, as `value`. */
    @Serializable(with = ClientSurfaceGives.Settles.Serializer::class)
    public data class Settles(public val value: ClientSurfaceSettles) : ClientSurfaceGives {
        internal object Serializer : WrapperSerializer<ClientSurfaceGives.Settles, ClientSurfaceSettles>(ClientSurfaceGives.Settles::class, ClientSurfaceSettles.serializer(), { ClientSurfaceGives.Settles(it) }, ClientSurfaceGives.Settles::value)
    }

    /** The case Cancels: its payload, as `value`. */
    @Serializable(with = ClientSurfaceGives.Cancels.Serializer::class)
    public data class Cancels(public val value: ClientSurfaceCancels) : ClientSurfaceGives {
        internal object Serializer : WrapperSerializer<ClientSurfaceGives.Cancels, ClientSurfaceCancels>(ClientSurfaceGives.Cancels::class, ClientSurfaceCancels.serializer(), { ClientSurfaceGives.Cancels(it) }, ClientSurfaceGives.Cancels::value)
    }

    /** The case Function: its payload, as `value`. */
    @Serializable(with = ClientSurfaceGives.Function.Serializer::class)
    public data class Function(public val value: ClientSurfaceFunction) : ClientSurfaceGives {
        internal object Serializer : WrapperSerializer<ClientSurfaceGives.Function, ClientSurfaceFunction>(ClientSurfaceGives.Function::class, ClientSurfaceFunction.serializer(), { ClientSurfaceGives.Function(it) }, ClientSurfaceGives.Function::value)
    }
}

internal object ClientSurfaceGivesSerializer : SignatureUnionSerializer<ClientSurfaceGives>(
    ClientSurfaceGives::class,
    members = listOf(
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("form"),
                allowed = listOf("form", "schema", "absent"),
                fixed = listOf("form" to listOf(Literal.Text("value"))),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("form"),
                allowed = listOf("form", "schema", "absent"),
                fixed = listOf("form" to listOf(Literal.Text("watched"))),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("form"),
                allowed = listOf("form", "schema"),
                fixed = listOf("form" to listOf(Literal.Text("stream"))),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("form"),
                allowed = listOf("form"),
                fixed = listOf("form" to listOf(Literal.Text("settles"))),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("form"),
                allowed = listOf("form"),
                fixed = listOf("form" to listOf(Literal.Text("cancels"))),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("form"),
                allowed = listOf("form", "signature"),
                fixed = listOf("form" to listOf(Literal.Text("function"))),
                values = null,
            ),
        ),
    ),
    variants = {
        listOf(
            ClientSurfaceGives.Value.serializer(),
            ClientSurfaceGives.Watched.serializer(),
            ClientSurfaceGives.Stream.serializer(),
            ClientSurfaceGives.Settles.serializer(),
            ClientSurfaceGives.Cancels.serializer(),
            ClientSurfaceGives.Function.serializer(),
        )
    },
)

/** `members_item` of the model of ClientSurface. */
@Generated
@Serializable
public data class ClientSurfaceMembersItem(
    public val member: String,
    public val named: Map<String, ClientSurfaceNamedValue>? = null,
    public val takes: Map<String, String>? = null,
    public val gives: ClientSurfaceGives,
)

/** `worker_item` of the model of ClientSurface. */
@Generated
@Serializable
public data class ClientSurfaceWorkerItem(
    public val handed: String,
    public val docs: String,
    public val record: String? = null,
    public val members: List<ClientSurfaceMembersItem>,
)

/** `type_parameters_item` of the model of ClientSurface. */
@Generated
@Serializable
public data class ClientSurfaceTypeParametersItem(
    public val name: String,
    public val docs: String,
)

/** `item_members_item` of the model of ClientSurface. */
@Generated
@Serializable
public data class ClientSurfaceItemMembersItem(
    public val member: String,
    public val gives: ClientSurfaceGives,
)

/** `state_units_item` of the model of ClientSurface. */
@Generated
@Serializable
public data class ClientSurfaceStateUnitsItem(
    public val unit: String,
    public val docs: String,
    public val made: Map<String, String>,
    public val madeBy: Map<String, String>,
    public val typeParameters: List<ClientSurfaceTypeParametersItem>? = null,
    public val members: List<ClientSurfaceItemMembersItem>,
)

/** `wire_members_item` of the model of ClientSurface. */
@Generated
@Serializable
public data class ClientSurfaceWireMembersItem(
    public val member: String,
    public val gives: ClientSurfaceGives,
)

/** `wire` of the model of ClientSurface. */
@Generated
@Serializable
public data class ClientSurfaceWire(
    public val docs: String,
    public val made: Map<String, String>,
    public val members: List<ClientSurfaceWireMembersItem>,
)

/** `storage_members_item` of the model of ClientSurface. */
@Generated
@Serializable
public data class ClientSurfaceStorageMembersItem(
    public val member: String,
)

/** `storage` of the model of ClientSurface. */
@Generated
@Serializable
public data class ClientSurfaceStorage(
    public val docs: String,
    public val made: Map<String, String>,
    public val members: List<ClientSurfaceStorageMembersItem>,
)

/** `reader` of the model of ClientSurface. */
@Generated
@Serializable
public data class ClientSurfaceReader(
    public val member: String,
    public val kind: String,
) {
    init {
        require(kind == "reader") { "ClientSurfaceReader states kind as \"reader\"" }
    }
}

/** `modules_item_members_item_function` of the model of ClientSurface. */
@Generated
@Serializable
public data class ClientSurfaceModulesItemMembersItemFunction(
    public val member: String,
    public val kind: String,
    public val named: Map<String, String>? = null,
) {
    init {
        require(kind == "function") { "ClientSurfaceModulesItemMembersItemFunction states kind as \"function\"" }
    }
}

/** `modules_item_members_item_type` of the model of ClientSurface. */
@Generated
@Serializable
public data class ClientSurfaceModulesItemMembersItemType(
    public val member: String,
    public val kind: String,
    public val named: Map<String, String>? = null,
    public val fieldsNamed: Map<String, Map<String, String>>? = null,
    public val fields: List<String>? = null,
) {
    init {
        require(kind == "type") { "ClientSurfaceModulesItemMembersItemType states kind as \"type\"" }
    }
}

/** `names` of the model of ClientSurface. */
@Generated
@Serializable
public data class ClientSurfaceNames(
    public val repliesOf: List<String>,
    public val channels: List<String>,
)

/** `constant` of the model of ClientSurface. */
@Generated
@Serializable
public data class ClientSurfaceConstant(
    public val member: String,
    public val kind: String,
    public val named: Map<String, String>? = null,
    public val names: ClientSurfaceNames? = null,
    @Serializable(with = StatedJsonSerializer::class)
    public val value: JsonElement? = null,
) {
    init {
        require(kind == "constant") { "ClientSurfaceConstant states kind as \"constant\"" }
    }
}

/** `modules_item_members_item` of the model of ClientSurface: one of its cases, the one the value is. */
@Generated
@Serializable(with = ClientSurfaceModulesItemMembersItemSerializer::class)
public sealed interface ClientSurfaceModulesItemMembersItem {
    /** The case Reader: its payload, as `value`. */
    @Serializable(with = ClientSurfaceModulesItemMembersItem.Reader.Serializer::class)
    public data class Reader(public val value: ClientSurfaceReader) : ClientSurfaceModulesItemMembersItem {
        internal object Serializer : WrapperSerializer<ClientSurfaceModulesItemMembersItem.Reader, ClientSurfaceReader>(ClientSurfaceModulesItemMembersItem.Reader::class, ClientSurfaceReader.serializer(), { ClientSurfaceModulesItemMembersItem.Reader(it) }, ClientSurfaceModulesItemMembersItem.Reader::value)
    }

    /** The case Function: its payload, as `value`. */
    @Serializable(with = ClientSurfaceModulesItemMembersItem.Function.Serializer::class)
    public data class Function(public val value: ClientSurfaceModulesItemMembersItemFunction) : ClientSurfaceModulesItemMembersItem {
        internal object Serializer : WrapperSerializer<ClientSurfaceModulesItemMembersItem.Function, ClientSurfaceModulesItemMembersItemFunction>(ClientSurfaceModulesItemMembersItem.Function::class, ClientSurfaceModulesItemMembersItemFunction.serializer(), { ClientSurfaceModulesItemMembersItem.Function(it) }, ClientSurfaceModulesItemMembersItem.Function::value)
    }

    /** The case Type: its payload, as `value`. */
    @Serializable(with = ClientSurfaceModulesItemMembersItem.Type.Serializer::class)
    public data class Type(public val value: ClientSurfaceModulesItemMembersItemType) : ClientSurfaceModulesItemMembersItem {
        internal object Serializer : WrapperSerializer<ClientSurfaceModulesItemMembersItem.Type, ClientSurfaceModulesItemMembersItemType>(ClientSurfaceModulesItemMembersItem.Type::class, ClientSurfaceModulesItemMembersItemType.serializer(), { ClientSurfaceModulesItemMembersItem.Type(it) }, ClientSurfaceModulesItemMembersItem.Type::value)
    }

    /** The case Constant: its payload, as `value`. */
    @Serializable(with = ClientSurfaceModulesItemMembersItem.Constant.Serializer::class)
    public data class Constant(public val value: ClientSurfaceConstant) : ClientSurfaceModulesItemMembersItem {
        internal object Serializer : WrapperSerializer<ClientSurfaceModulesItemMembersItem.Constant, ClientSurfaceConstant>(ClientSurfaceModulesItemMembersItem.Constant::class, ClientSurfaceConstant.serializer(), { ClientSurfaceModulesItemMembersItem.Constant(it) }, ClientSurfaceModulesItemMembersItem.Constant::value)
    }
}

internal object ClientSurfaceModulesItemMembersItemSerializer : SignatureUnionSerializer<ClientSurfaceModulesItemMembersItem>(
    ClientSurfaceModulesItemMembersItem::class,
    members = listOf(
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("member", "kind"),
                allowed = listOf("member", "kind"),
                fixed = listOf("kind" to listOf(Literal.Text("reader"))),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("member", "kind"),
                allowed = listOf("member", "kind", "named"),
                fixed = listOf("kind" to listOf(Literal.Text("function"))),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("member", "kind"),
                allowed = listOf("member", "kind", "named", "fieldsNamed", "fields"),
                fixed = listOf("kind" to listOf(Literal.Text("type"))),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("member", "kind"),
                allowed = listOf("member", "kind", "named", "names", "value"),
                fixed = listOf("kind" to listOf(Literal.Text("constant"))),
                values = null,
            ),
        ),
    ),
    variants = {
        listOf(
            ClientSurfaceModulesItemMembersItem.Reader.serializer(),
            ClientSurfaceModulesItemMembersItem.Function.serializer(),
            ClientSurfaceModulesItemMembersItem.Type.serializer(),
            ClientSurfaceModulesItemMembersItem.Constant.serializer(),
        )
    },
)

/** `modules_item` of the model of ClientSurface. */
@Generated
@Serializable
public data class ClientSurfaceModulesItem(
    public val module: String,
    public val docs: String,
    public val members: List<ClientSurfaceModulesItemMembersItem>,
)

/** `clock_item` of the model of ClientSurface. */
@Generated
@Serializable
public data class ClientSurfaceClockItem(
    public val source: String,
    public val docs: String,
    public val typeWords: List<String>,
    public val outside: Map<String, String>,
    public val takes: Map<String, Map<String, List<String>>>,
)

/** The table, as its schema's model states it. */
@Generated
@Serializable
public data class ClientSurfaceTable(
    @SerialName("\$comment")
    public val comment: String,
    public val shapes: ClientSurfaceShapes,
    public val via: ClientSurfaceVia,
    public val fixtures: ClientSurfaceFixtures,
    public val namespaces: List<ClientSurfaceNamespacesItem>,
    public val worker: List<ClientSurfaceWorkerItem>,
    public val stateUnits: List<ClientSurfaceStateUnitsItem>,
    public val wire: ClientSurfaceWire,
    public val storage: ClientSurfaceStorage,
    public val modules: List<ClientSurfaceModulesItem>,
    public val clock: List<ClientSurfaceClockItem>,
)
