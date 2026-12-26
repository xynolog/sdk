// Generated from the model of specs/src/bus/registry.json; do not edit.
// Regenerate: make generate (codegen/lib/loaders/kotlin.ml)

package xynolog.protocoldata

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import kotlinx.serialization.builtins.serializer
import xynolog.Generated
import xynolog.types.Kind
import xynolog.types.Literal
import xynolog.types.Signature
import xynolog.types.SignatureUnionSerializer
import xynolog.types.WrapperSerializer

/** `channel_order` of the model of BusRegistry. */
@Generated
@Serializable
public data class BusRegistryChannelOrder(
    public val eventMap: List<String>,
    public val schemas: List<String>,
)

/** `section` of the model of BusRegistry. */
@Generated
@Serializable
public data class BusRegistrySection(
    public val section: String,
)

/** `object_` of the model of BusRegistry. */
@Generated
@Serializable
public data class BusRegistryObject(
    public val items: List<String>,
)

/** `event_name_item` of the model of BusRegistry: one of its cases, the one the value is. */
@Generated
@Serializable(with = BusRegistryEventNameItemSerializer::class)
public sealed interface BusRegistryEventNameItem {
    /** The case String: its payload, as `value`. */
    @Serializable(with = BusRegistryEventNameItem.String.Serializer::class)
    public data class String(public val value: kotlin.String) : BusRegistryEventNameItem {
        internal object Serializer : WrapperSerializer<BusRegistryEventNameItem.String, kotlin.String>(BusRegistryEventNameItem.String::class, kotlin.String.serializer(), { BusRegistryEventNameItem.String(it) }, BusRegistryEventNameItem.String::value)
    }

    /** The case Object: its payload, as `value`. */
    @Serializable(with = BusRegistryEventNameItem.Object.Serializer::class)
    public data class Object(public val value: BusRegistryObject) : BusRegistryEventNameItem {
        internal object Serializer : WrapperSerializer<BusRegistryEventNameItem.Object, BusRegistryObject>(BusRegistryEventNameItem.Object::class, BusRegistryObject.serializer(), { BusRegistryEventNameItem.Object(it) }, BusRegistryEventNameItem.Object::value)
    }
}

internal object BusRegistryEventNameItemSerializer : SignatureUnionSerializer<BusRegistryEventNameItem>(
    BusRegistryEventNameItem::class,
    members = listOf(
        listOf(
            Signature(
                kind = Kind.TEXT,
                required = emptyList(),
                allowed = null,
                fixed = emptyList(),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("items"),
                allowed = listOf("items"),
                fixed = emptyList(),
                values = null,
            ),
        ),
    ),
    variants = {
        listOf(
            BusRegistryEventNameItem.String.serializer(),
            BusRegistryEventNameItem.Object.serializer(),
        )
    },
)

/** `comment` of the model of BusRegistry. */
@Generated
@Serializable
public data class BusRegistryComment(
    public val comment: List<BusRegistryEventNameItem>,
)

/** `doc` of the model of BusRegistry. */
@Generated
@Serializable
public data class BusRegistryDoc(
    public val doc: List<BusRegistryEventNameItem>,
)

/** `lead_item` of the model of BusRegistry: one of its cases, the one the value is. */
@Generated
@Serializable(with = BusRegistryLeadItemSerializer::class)
public sealed interface BusRegistryLeadItem {
    /** The case String: its payload, as `value`. */
    @Serializable(with = BusRegistryLeadItem.String.Serializer::class)
    public data class String(public val value: kotlin.String) : BusRegistryLeadItem {
        internal object Serializer : WrapperSerializer<BusRegistryLeadItem.String, kotlin.String>(BusRegistryLeadItem.String::class, kotlin.String.serializer(), { BusRegistryLeadItem.String(it) }, BusRegistryLeadItem.String::value)
    }

    /** The case Section: its payload, as `value`. */
    @Serializable(with = BusRegistryLeadItem.Section.Serializer::class)
    public data class Section(public val value: BusRegistrySection) : BusRegistryLeadItem {
        internal object Serializer : WrapperSerializer<BusRegistryLeadItem.Section, BusRegistrySection>(BusRegistryLeadItem.Section::class, BusRegistrySection.serializer(), { BusRegistryLeadItem.Section(it) }, BusRegistryLeadItem.Section::value)
    }

    /** The case Comment: its payload, as `value`. */
    @Serializable(with = BusRegistryLeadItem.Comment.Serializer::class)
    public data class Comment(public val value: BusRegistryComment) : BusRegistryLeadItem {
        internal object Serializer : WrapperSerializer<BusRegistryLeadItem.Comment, BusRegistryComment>(BusRegistryLeadItem.Comment::class, BusRegistryComment.serializer(), { BusRegistryLeadItem.Comment(it) }, BusRegistryLeadItem.Comment::value)
    }

    /** The case Doc: its payload, as `value`. */
    @Serializable(with = BusRegistryLeadItem.Doc.Serializer::class)
    public data class Doc(public val value: BusRegistryDoc) : BusRegistryLeadItem {
        internal object Serializer : WrapperSerializer<BusRegistryLeadItem.Doc, BusRegistryDoc>(BusRegistryLeadItem.Doc::class, BusRegistryDoc.serializer(), { BusRegistryLeadItem.Doc(it) }, BusRegistryLeadItem.Doc::value)
    }
}

internal object BusRegistryLeadItemSerializer : SignatureUnionSerializer<BusRegistryLeadItem>(
    BusRegistryLeadItem::class,
    members = listOf(
        listOf(
            Signature(
                kind = Kind.TEXT,
                required = emptyList(),
                allowed = null,
                fixed = emptyList(),
                values = listOf(Literal.Text("")),
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("section"),
                allowed = listOf("section"),
                fixed = emptyList(),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("comment"),
                allowed = listOf("comment"),
                fixed = emptyList(),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("doc"),
                allowed = listOf("doc"),
                fixed = emptyList(),
                values = null,
            ),
        ),
    ),
    variants = {
        listOf(
            BusRegistryLeadItem.String.serializer(),
            BusRegistryLeadItem.Section.serializer(),
            BusRegistryLeadItem.Comment.serializer(),
            BusRegistryLeadItem.Doc.serializer(),
        )
    },
)

/** `docs` of the model of BusRegistry. */
@Generated
@Serializable
public data class BusRegistryDocs(
    public val lead: List<BusRegistryLeadItem>,
    public val trailing: String,
)

/** `schema` of the model of BusRegistry. */
@Generated
@Serializable
public data class BusRegistrySchema(
    public val channel: String,
    public val shape: String,
    public val schema: String,
    public val validate: String?,
    public val docs: BusRegistryDocs,
    public val schemaDocs: BusRegistryDocs,
) {
    init {
        require(shape == "schema") { "BusRegistrySchema states shape as \"schema\"" }
    }
}

/** `envelope` of the model of BusRegistry. */
@Generated
@Serializable
public data class BusRegistryEnvelope(
    public val channel: String,
    public val shape: String,
    public val schema: String,
    public val validate: String?,
    public val docs: BusRegistryDocs,
    public val schemaDocs: BusRegistryDocs,
) {
    init {
        require(shape == "envelope") { "BusRegistryEnvelope states shape as \"envelope\"" }
    }
}

/** `kind` of the model of BusRegistry. */
@Generated
@Serializable
public enum class BusRegistryKind(
    /** The value as the wire spells it. */
    public val value: String,
) {
    @SerialName("resource")
    Resource("resource"),

    @SerialName("vocabulary")
    Vocabulary("vocabulary"),

    @SerialName("principal")
    Principal("principal"),

    @SerialName("conversation")
    Conversation("conversation"),
}

/** `stream` of the model of BusRegistry. */
@Generated
@Serializable
public data class BusRegistryStream(
    public val kind: BusRegistryKind,
    public val namedBy: String? = null,
)

/** `stored_event` of the model of BusRegistry. */
@Generated
@Serializable
public data class BusRegistryStoredEvent(
    public val channel: String,
    public val shape: String,
    public val event: String,
    public val payload: String,
    public val enriched: Boolean? = null,
    public val stream: BusRegistryStream,
    public val validate: String?,
    public val docs: BusRegistryDocs,
    public val schemaDocs: BusRegistryDocs,
) {
    init {
        require(shape == "storedEvent") { "BusRegistryStoredEvent states shape as \"storedEvent\"" }
        require(enriched == null || enriched == true) { "BusRegistryStoredEvent states enriched as true" }
    }
}

/** `void` of the model of BusRegistry. */
@Generated
@Serializable
public data class BusRegistryVoid(
    public val channel: String,
    public val shape: String,
    public val validate: String?,
    public val docs: BusRegistryDocs,
    public val schemaDocs: BusRegistryDocs,
) {
    init {
        require(shape == "void") { "BusRegistryVoid states shape as \"void\"" }
    }
}

/** `empty` of the model of BusRegistry. */
@Generated
@Serializable
public data class BusRegistryEmpty(
    public val channel: String,
    public val shape: String,
    public val validate: String?,
    public val docs: BusRegistryDocs,
    public val schemaDocs: BusRegistryDocs,
) {
    init {
        require(shape == "empty") { "BusRegistryEmpty states shape as \"empty\"" }
    }
}

/** `channels_item` of the model of BusRegistry: one of its cases, the one the value is. */
@Generated
@Serializable(with = BusRegistryChannelsItemSerializer::class)
public sealed interface BusRegistryChannelsItem {
    /** The case Schema: its payload, as `value`. */
    @Serializable(with = BusRegistryChannelsItem.Schema.Serializer::class)
    public data class Schema(public val value: BusRegistrySchema) : BusRegistryChannelsItem {
        internal object Serializer : WrapperSerializer<BusRegistryChannelsItem.Schema, BusRegistrySchema>(BusRegistryChannelsItem.Schema::class, BusRegistrySchema.serializer(), { BusRegistryChannelsItem.Schema(it) }, BusRegistryChannelsItem.Schema::value)
    }

    /** The case Envelope: its payload, as `value`. */
    @Serializable(with = BusRegistryChannelsItem.Envelope.Serializer::class)
    public data class Envelope(public val value: BusRegistryEnvelope) : BusRegistryChannelsItem {
        internal object Serializer : WrapperSerializer<BusRegistryChannelsItem.Envelope, BusRegistryEnvelope>(BusRegistryChannelsItem.Envelope::class, BusRegistryEnvelope.serializer(), { BusRegistryChannelsItem.Envelope(it) }, BusRegistryChannelsItem.Envelope::value)
    }

    /** The case Stored_event: its payload, as `value`. */
    @Serializable(with = BusRegistryChannelsItem.StoredEvent.Serializer::class)
    public data class StoredEvent(public val value: BusRegistryStoredEvent) : BusRegistryChannelsItem {
        internal object Serializer : WrapperSerializer<BusRegistryChannelsItem.StoredEvent, BusRegistryStoredEvent>(BusRegistryChannelsItem.StoredEvent::class, BusRegistryStoredEvent.serializer(), { BusRegistryChannelsItem.StoredEvent(it) }, BusRegistryChannelsItem.StoredEvent::value)
    }

    /** The case Void: its payload, as `value`. */
    @Serializable(with = BusRegistryChannelsItem.Void.Serializer::class)
    public data class Void(public val value: BusRegistryVoid) : BusRegistryChannelsItem {
        internal object Serializer : WrapperSerializer<BusRegistryChannelsItem.Void, BusRegistryVoid>(BusRegistryChannelsItem.Void::class, BusRegistryVoid.serializer(), { BusRegistryChannelsItem.Void(it) }, BusRegistryChannelsItem.Void::value)
    }

    /** The case Empty: its payload, as `value`. */
    @Serializable(with = BusRegistryChannelsItem.Empty.Serializer::class)
    public data class Empty(public val value: BusRegistryEmpty) : BusRegistryChannelsItem {
        internal object Serializer : WrapperSerializer<BusRegistryChannelsItem.Empty, BusRegistryEmpty>(BusRegistryChannelsItem.Empty::class, BusRegistryEmpty.serializer(), { BusRegistryChannelsItem.Empty(it) }, BusRegistryChannelsItem.Empty::value)
    }
}

internal object BusRegistryChannelsItemSerializer : SignatureUnionSerializer<BusRegistryChannelsItem>(
    BusRegistryChannelsItem::class,
    members = listOf(
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("channel", "shape", "schema", "validate", "docs", "schemaDocs"),
                allowed = listOf("channel", "shape", "schema", "validate", "docs", "schemaDocs"),
                fixed = listOf("shape" to listOf(Literal.Text("schema"))),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("channel", "shape", "schema", "validate", "docs", "schemaDocs"),
                allowed = listOf("channel", "shape", "schema", "validate", "docs", "schemaDocs"),
                fixed = listOf("shape" to listOf(Literal.Text("envelope"))),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("channel", "shape", "event", "payload", "stream", "validate", "docs", "schemaDocs"),
                allowed = listOf("channel", "shape", "event", "payload", "enriched", "stream", "validate", "docs", "schemaDocs"),
                fixed = listOf("shape" to listOf(Literal.Text("storedEvent")), "enriched" to listOf(Literal.Boolean(true))),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("channel", "shape", "validate", "docs", "schemaDocs"),
                allowed = listOf("channel", "shape", "validate", "docs", "schemaDocs"),
                fixed = listOf("shape" to listOf(Literal.Text("void"))),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("channel", "shape", "validate", "docs", "schemaDocs"),
                allowed = listOf("channel", "shape", "validate", "docs", "schemaDocs"),
                fixed = listOf("shape" to listOf(Literal.Text("empty"))),
                values = null,
            ),
        ),
    ),
    variants = {
        listOf(
            BusRegistryChannelsItem.Schema.serializer(),
            BusRegistryChannelsItem.Envelope.serializer(),
            BusRegistryChannelsItem.StoredEvent.serializer(),
            BusRegistryChannelsItem.Void.serializer(),
            BusRegistryChannelsItem.Empty.serializer(),
        )
    },
)

/** `service_telemetry_telemetry_services_item` of the model of BusRegistry. */
@Generated
@Serializable
public enum class BusRegistryServiceTelemetryTelemetryServicesItem(
    /** The value as the wire spells it. */
    public val value: String,
) {
    @SerialName("archivist")
    Archivist("archivist"),

    @SerialName("dispatcher")
    Dispatcher("dispatcher"),

    @SerialName("gateway")
    Gateway("gateway"),

    @SerialName("librarian")
    Librarian("librarian"),

    @SerialName("smelter")
    Smelter("smelter"),

    @SerialName("weaver")
    Weaver("weaver"),

    @SerialName("worker")
    Worker("worker"),
}

/** `operations_item` of the model of BusRegistry. */
@Generated
@Serializable
public data class BusRegistryOperationsItem(
    public val request: String,
    public val result: String,
    public val failure: String,
    public val answeredBy: BusRegistryServiceTelemetryTelemetryServicesItem,
    public val docs: BusRegistryDocs,
)

/** `bus_registry_docs` of the model of BusRegistry. */
@Generated
@Serializable
public data class BusRegistryBusRegistryDocs(
    public val eventName: List<BusRegistryEventNameItem>,
    public val enrichedEvents: List<BusRegistryEventNameItem>,
    public val channelSchemas: List<BusRegistryEventNameItem>,
    public val emittableChannel: List<BusRegistryEventNameItem>,
)

/** `in_process` of the model of BusRegistry. */
@Generated
@Serializable
public data class BusRegistryInProcess(
    public val doc: List<BusRegistryEventNameItem>,
    public val channels: List<String>,
)

/** `bus_registry_kind` of the model of BusRegistry. */
@Generated
@Serializable
public data class BusRegistryBusRegistryKind(
    public val doc: List<BusRegistryEventNameItem>,
    public val command: List<String>,
    public val event: List<String>,
)

/** `audience` of the model of BusRegistry. */
@Generated
@Serializable
public data class BusRegistryAudience(
    public val doc: List<BusRegistryEventNameItem>,
    public val everyone: List<String>,
    public val scoped: List<String>,
    public val declared: List<String>,
)

/** `effect_` of the model of BusRegistry. */
@Generated
@Serializable
public data class BusRegistryEffect(
    public val doc: List<BusRegistryEventNameItem>,
    public val writes: List<String>,
    public val reads: List<String>,
)

/** `roles_item` of the model of BusRegistry. */
@Generated
@Serializable
public data class BusRegistryRolesItem(
    public val role: String,
    public val channels: List<String>,
)

/** `may_emit` of the model of BusRegistry. */
@Generated
@Serializable
public data class BusRegistryMayEmit(
    public val doc: List<BusRegistryEventNameItem>,
    public val anyone: List<String>,
    public val roles: List<BusRegistryRolesItem>,
    public val nobody: List<String>,
    public val replies: String,
)

/** `takes_none_item` of the model of BusRegistry. */
@Generated
@Serializable
public data class BusRegistryTakesNoneItem(
    public val why: String,
    public val channels: List<String>,
)

/** `instrument` of the model of BusRegistry. */
@Generated
@Serializable
public data class BusRegistryInstrument(
    public val doc: List<BusRegistryEventNameItem>,
    public val field: String,
    public val takes: List<String>,
    public val takesNone: List<BusRegistryTakesNoneItem>,
)

/** `trace` of the model of BusRegistry. */
@Generated
@Serializable
public data class BusRegistryTrace(
    public val meaning: String,
    public val field: String,
)

/** `stamps` of the model of BusRegistry. */
@Generated
@Serializable
public data class BusRegistryStamps(
    public val meaning: String,
    public val emitter: String,
    public val roles: String,
)

/** The table, as its schema's model states it. */
@Generated
@Serializable
public data class BusRegistryTable(
    @SerialName("\$comment")
    public val comment: String,
    public val channelOrder: BusRegistryChannelOrder,
    public val channels: List<BusRegistryChannelsItem>,
    public val operations: List<BusRegistryOperationsItem>,
    public val docs: BusRegistryBusRegistryDocs,
    public val inProcess: BusRegistryInProcess,
    public val kind: BusRegistryBusRegistryKind,
    public val audience: BusRegistryAudience,
    public val effect: BusRegistryEffect,
    public val mayEmit: BusRegistryMayEmit,
    public val instrument: BusRegistryInstrument,
    public val trace: BusRegistryTrace,
    public val stamps: BusRegistryStamps,
)
