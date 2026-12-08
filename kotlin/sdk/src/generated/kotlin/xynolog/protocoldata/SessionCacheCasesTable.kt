// Generated from the model of specs/src/session/cache-cases.json; do not edit.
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

/** `kept_item` of the model of SessionCacheCases. */
@Generated
@Serializable
public data class SessionCacheCasesKeptItem(
    public val key: String,
    public val value: JsonElement,
)

/** `resource` of the model of SessionCacheCases. */
@Generated
@Serializable
public data class SessionCacheCasesResource(
    public val name: String,
    public val query: String,
    @Serializable(with = StatedJsonSerializer::class)
    public val stored: JsonElement? = null,
    public val storedText: String? = null,
    public val kept: List<SessionCacheCasesKeptItem>,
) {
    init {
        require(query == "resource") { "SessionCacheCasesResource states query as \"resource\"" }
    }
}

/** `annotations_kept_item` of the model of SessionCacheCases. */
@Generated
@Serializable
public data class SessionCacheCasesAnnotationsKeptItem(
    public val key: String,
    public val value: JsonElement,
)

/** `annotations` of the model of SessionCacheCases. */
@Generated
@Serializable
public data class SessionCacheCasesAnnotations(
    public val name: String,
    public val query: String,
    @Serializable(with = StatedJsonSerializer::class)
    public val stored: JsonElement? = null,
    public val storedText: String? = null,
    public val kept: List<SessionCacheCasesAnnotationsKeptItem>,
) {
    init {
        require(query == "annotations") { "SessionCacheCasesAnnotations states query as \"annotations\"" }
    }
}

/** `annotation_kept_item` of the model of SessionCacheCases. */
@Generated
@Serializable
public data class SessionCacheCasesAnnotationKeptItem(
    public val key: String,
    public val value: JsonElement,
)

/** `annotation` of the model of SessionCacheCases. */
@Generated
@Serializable
public data class SessionCacheCasesAnnotation(
    public val name: String,
    public val query: String,
    @Serializable(with = StatedJsonSerializer::class)
    public val stored: JsonElement? = null,
    public val storedText: String? = null,
    public val kept: List<SessionCacheCasesAnnotationKeptItem>,
) {
    init {
        require(query == "annotation") { "SessionCacheCasesAnnotation states query as \"annotation\"" }
    }
}

/** `entity_types_kept_item` of the model of SessionCacheCases. */
@Generated
@Serializable
public data class SessionCacheCasesEntityTypesKeptItem(
    public val key: String,
    public val value: List<String>,
)

/** `entity_types` of the model of SessionCacheCases. */
@Generated
@Serializable
public data class SessionCacheCasesEntityTypes(
    public val name: String,
    public val query: String,
    @Serializable(with = StatedJsonSerializer::class)
    public val stored: JsonElement? = null,
    public val storedText: String? = null,
    public val kept: List<SessionCacheCasesEntityTypesKeptItem>,
) {
    init {
        require(query == "entityTypes") { "SessionCacheCasesEntityTypes states query as \"entityTypes\"" }
    }
}

/** `tag_schemas_kept_item` of the model of SessionCacheCases. */
@Generated
@Serializable
public data class SessionCacheCasesTagSchemasKeptItem(
    public val key: String,
    public val value: List<JsonElement>,
)

/** `tag_schemas` of the model of SessionCacheCases. */
@Generated
@Serializable
public data class SessionCacheCasesTagSchemas(
    public val name: String,
    public val query: String,
    @Serializable(with = StatedJsonSerializer::class)
    public val stored: JsonElement? = null,
    public val storedText: String? = null,
    public val kept: List<SessionCacheCasesTagSchemasKeptItem>,
) {
    init {
        require(query == "tagSchemas") { "SessionCacheCasesTagSchemas states query as \"tagSchemas\"" }
    }
}

/** `cases_item` of the model of SessionCacheCases: one of its cases, the one the value is. */
@Generated
@Serializable(with = SessionCacheCasesCasesItemSerializer::class)
public sealed interface SessionCacheCasesCasesItem {
    /** The case Resource: its payload, as `value`. */
    @Serializable(with = SessionCacheCasesCasesItem.Resource.Serializer::class)
    public data class Resource(public val value: SessionCacheCasesResource) : SessionCacheCasesCasesItem {
        internal object Serializer : WrapperSerializer<SessionCacheCasesCasesItem.Resource, SessionCacheCasesResource>(SessionCacheCasesCasesItem.Resource::class, SessionCacheCasesResource.serializer(), { SessionCacheCasesCasesItem.Resource(it) }, SessionCacheCasesCasesItem.Resource::value)
    }

    /** The case Annotations: its payload, as `value`. */
    @Serializable(with = SessionCacheCasesCasesItem.Annotations.Serializer::class)
    public data class Annotations(public val value: SessionCacheCasesAnnotations) : SessionCacheCasesCasesItem {
        internal object Serializer : WrapperSerializer<SessionCacheCasesCasesItem.Annotations, SessionCacheCasesAnnotations>(SessionCacheCasesCasesItem.Annotations::class, SessionCacheCasesAnnotations.serializer(), { SessionCacheCasesCasesItem.Annotations(it) }, SessionCacheCasesCasesItem.Annotations::value)
    }

    /** The case Annotation: its payload, as `value`. */
    @Serializable(with = SessionCacheCasesCasesItem.Annotation.Serializer::class)
    public data class Annotation(public val value: SessionCacheCasesAnnotation) : SessionCacheCasesCasesItem {
        internal object Serializer : WrapperSerializer<SessionCacheCasesCasesItem.Annotation, SessionCacheCasesAnnotation>(SessionCacheCasesCasesItem.Annotation::class, SessionCacheCasesAnnotation.serializer(), { SessionCacheCasesCasesItem.Annotation(it) }, SessionCacheCasesCasesItem.Annotation::value)
    }

    /** The case Entity_types: its payload, as `value`. */
    @Serializable(with = SessionCacheCasesCasesItem.EntityTypes.Serializer::class)
    public data class EntityTypes(public val value: SessionCacheCasesEntityTypes) : SessionCacheCasesCasesItem {
        internal object Serializer : WrapperSerializer<SessionCacheCasesCasesItem.EntityTypes, SessionCacheCasesEntityTypes>(SessionCacheCasesCasesItem.EntityTypes::class, SessionCacheCasesEntityTypes.serializer(), { SessionCacheCasesCasesItem.EntityTypes(it) }, SessionCacheCasesCasesItem.EntityTypes::value)
    }

    /** The case Tag_schemas: its payload, as `value`. */
    @Serializable(with = SessionCacheCasesCasesItem.TagSchemas.Serializer::class)
    public data class TagSchemas(public val value: SessionCacheCasesTagSchemas) : SessionCacheCasesCasesItem {
        internal object Serializer : WrapperSerializer<SessionCacheCasesCasesItem.TagSchemas, SessionCacheCasesTagSchemas>(SessionCacheCasesCasesItem.TagSchemas::class, SessionCacheCasesTagSchemas.serializer(), { SessionCacheCasesCasesItem.TagSchemas(it) }, SessionCacheCasesCasesItem.TagSchemas::value)
    }
}

internal object SessionCacheCasesCasesItemSerializer : SignatureUnionSerializer<SessionCacheCasesCasesItem>(
    SessionCacheCasesCasesItem::class,
    members = listOf(
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("name", "query", "kept"),
                allowed = listOf("name", "query", "stored", "storedText", "kept"),
                fixed = listOf("query" to listOf(Literal.Text("resource"))),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("name", "query", "kept"),
                allowed = listOf("name", "query", "stored", "storedText", "kept"),
                fixed = listOf("query" to listOf(Literal.Text("annotations"))),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("name", "query", "kept"),
                allowed = listOf("name", "query", "stored", "storedText", "kept"),
                fixed = listOf("query" to listOf(Literal.Text("annotation"))),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("name", "query", "kept"),
                allowed = listOf("name", "query", "stored", "storedText", "kept"),
                fixed = listOf("query" to listOf(Literal.Text("entityTypes"))),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("name", "query", "kept"),
                allowed = listOf("name", "query", "stored", "storedText", "kept"),
                fixed = listOf("query" to listOf(Literal.Text("tagSchemas"))),
                values = null,
            ),
        ),
    ),
    variants = {
        listOf(
            SessionCacheCasesCasesItem.Resource.serializer(),
            SessionCacheCasesCasesItem.Annotations.serializer(),
            SessionCacheCasesCasesItem.Annotation.serializer(),
            SessionCacheCasesCasesItem.EntityTypes.serializer(),
            SessionCacheCasesCasesItem.TagSchemas.serializer(),
        )
    },
)

/** `held_item` of the model of SessionCacheCases. */
@Generated
@Serializable
public data class SessionCacheCasesHeldItem(
    public val key: String,
    public val value: JsonElement,
)

/** `entries_item` of the model of SessionCacheCases. */
@Generated
@Serializable
public data class SessionCacheCasesEntriesItem(
    public val key: String,
    public val value: JsonElement,
)

/** `written` of the model of SessionCacheCases. */
@Generated
@Serializable
public data class SessionCacheCasesWritten(
    public val version: Long,
    public val entries: List<SessionCacheCasesEntriesItem>,
)

/** `writes_item_resource` of the model of SessionCacheCases. */
@Generated
@Serializable
public data class SessionCacheCasesWritesItemResource(
    public val name: String,
    public val query: String,
    public val held: List<SessionCacheCasesHeldItem>,
    public val written: SessionCacheCasesWritten,
) {
    init {
        require(query == "resource") { "SessionCacheCasesWritesItemResource states query as \"resource\"" }
    }
}

/** `writes_item_annotations_held_item` of the model of SessionCacheCases. */
@Generated
@Serializable
public data class SessionCacheCasesWritesItemAnnotationsHeldItem(
    public val key: String,
    public val value: JsonElement,
)

/** `written_entries_item` of the model of SessionCacheCases. */
@Generated
@Serializable
public data class SessionCacheCasesWrittenEntriesItem(
    public val key: String,
    public val value: JsonElement,
)

/** `writes_item_annotations_written` of the model of SessionCacheCases. */
@Generated
@Serializable
public data class SessionCacheCasesWritesItemAnnotationsWritten(
    public val version: Long,
    public val entries: List<SessionCacheCasesWrittenEntriesItem>,
)

/** `writes_item_annotations` of the model of SessionCacheCases. */
@Generated
@Serializable
public data class SessionCacheCasesWritesItemAnnotations(
    public val name: String,
    public val query: String,
    public val held: List<SessionCacheCasesWritesItemAnnotationsHeldItem>,
    public val written: SessionCacheCasesWritesItemAnnotationsWritten,
) {
    init {
        require(query == "annotations") { "SessionCacheCasesWritesItemAnnotations states query as \"annotations\"" }
    }
}

/** `writes_item_annotation_held_item` of the model of SessionCacheCases. */
@Generated
@Serializable
public data class SessionCacheCasesWritesItemAnnotationHeldItem(
    public val key: String,
    public val value: JsonElement,
)

/** `writes_item_annotation_written_entries_item` of the model of SessionCacheCases. */
@Generated
@Serializable
public data class SessionCacheCasesWritesItemAnnotationWrittenEntriesItem(
    public val key: String,
    public val value: JsonElement,
)

/** `writes_item_annotation_written` of the model of SessionCacheCases. */
@Generated
@Serializable
public data class SessionCacheCasesWritesItemAnnotationWritten(
    public val version: Long,
    public val entries: List<SessionCacheCasesWritesItemAnnotationWrittenEntriesItem>,
)

/** `writes_item_annotation` of the model of SessionCacheCases. */
@Generated
@Serializable
public data class SessionCacheCasesWritesItemAnnotation(
    public val name: String,
    public val query: String,
    public val held: List<SessionCacheCasesWritesItemAnnotationHeldItem>,
    public val written: SessionCacheCasesWritesItemAnnotationWritten,
) {
    init {
        require(query == "annotation") { "SessionCacheCasesWritesItemAnnotation states query as \"annotation\"" }
    }
}

/** `writes_item_entity_types_held_item` of the model of SessionCacheCases. */
@Generated
@Serializable
public data class SessionCacheCasesWritesItemEntityTypesHeldItem(
    public val key: String,
    public val value: List<String>,
)

/** `writes_item_entity_types_written_entries_item` of the model of SessionCacheCases. */
@Generated
@Serializable
public data class SessionCacheCasesWritesItemEntityTypesWrittenEntriesItem(
    public val key: String,
    public val value: List<String>,
)

/** `writes_item_entity_types_written` of the model of SessionCacheCases. */
@Generated
@Serializable
public data class SessionCacheCasesWritesItemEntityTypesWritten(
    public val version: Long,
    public val entries: List<SessionCacheCasesWritesItemEntityTypesWrittenEntriesItem>,
)

/** `writes_item_entity_types` of the model of SessionCacheCases. */
@Generated
@Serializable
public data class SessionCacheCasesWritesItemEntityTypes(
    public val name: String,
    public val query: String,
    public val held: List<SessionCacheCasesWritesItemEntityTypesHeldItem>,
    public val written: SessionCacheCasesWritesItemEntityTypesWritten,
) {
    init {
        require(query == "entityTypes") { "SessionCacheCasesWritesItemEntityTypes states query as \"entityTypes\"" }
    }
}

/** `writes_item_tag_schemas_held_item` of the model of SessionCacheCases. */
@Generated
@Serializable
public data class SessionCacheCasesWritesItemTagSchemasHeldItem(
    public val key: String,
    public val value: List<JsonElement>,
)

/** `writes_item_tag_schemas_written_entries_item` of the model of SessionCacheCases. */
@Generated
@Serializable
public data class SessionCacheCasesWritesItemTagSchemasWrittenEntriesItem(
    public val key: String,
    public val value: List<JsonElement>,
)

/** `writes_item_tag_schemas_written` of the model of SessionCacheCases. */
@Generated
@Serializable
public data class SessionCacheCasesWritesItemTagSchemasWritten(
    public val version: Long,
    public val entries: List<SessionCacheCasesWritesItemTagSchemasWrittenEntriesItem>,
)

/** `writes_item_tag_schemas` of the model of SessionCacheCases. */
@Generated
@Serializable
public data class SessionCacheCasesWritesItemTagSchemas(
    public val name: String,
    public val query: String,
    public val held: List<SessionCacheCasesWritesItemTagSchemasHeldItem>,
    public val written: SessionCacheCasesWritesItemTagSchemasWritten,
) {
    init {
        require(query == "tagSchemas") { "SessionCacheCasesWritesItemTagSchemas states query as \"tagSchemas\"" }
    }
}

/** `writes_item` of the model of SessionCacheCases: one of its cases, the one the value is. */
@Generated
@Serializable(with = SessionCacheCasesWritesItemSerializer::class)
public sealed interface SessionCacheCasesWritesItem {
    /** The case Resource: its payload, as `value`. */
    @Serializable(with = SessionCacheCasesWritesItem.Resource.Serializer::class)
    public data class Resource(public val value: SessionCacheCasesWritesItemResource) : SessionCacheCasesWritesItem {
        internal object Serializer : WrapperSerializer<SessionCacheCasesWritesItem.Resource, SessionCacheCasesWritesItemResource>(SessionCacheCasesWritesItem.Resource::class, SessionCacheCasesWritesItemResource.serializer(), { SessionCacheCasesWritesItem.Resource(it) }, SessionCacheCasesWritesItem.Resource::value)
    }

    /** The case Annotations: its payload, as `value`. */
    @Serializable(with = SessionCacheCasesWritesItem.Annotations.Serializer::class)
    public data class Annotations(public val value: SessionCacheCasesWritesItemAnnotations) : SessionCacheCasesWritesItem {
        internal object Serializer : WrapperSerializer<SessionCacheCasesWritesItem.Annotations, SessionCacheCasesWritesItemAnnotations>(SessionCacheCasesWritesItem.Annotations::class, SessionCacheCasesWritesItemAnnotations.serializer(), { SessionCacheCasesWritesItem.Annotations(it) }, SessionCacheCasesWritesItem.Annotations::value)
    }

    /** The case Annotation: its payload, as `value`. */
    @Serializable(with = SessionCacheCasesWritesItem.Annotation.Serializer::class)
    public data class Annotation(public val value: SessionCacheCasesWritesItemAnnotation) : SessionCacheCasesWritesItem {
        internal object Serializer : WrapperSerializer<SessionCacheCasesWritesItem.Annotation, SessionCacheCasesWritesItemAnnotation>(SessionCacheCasesWritesItem.Annotation::class, SessionCacheCasesWritesItemAnnotation.serializer(), { SessionCacheCasesWritesItem.Annotation(it) }, SessionCacheCasesWritesItem.Annotation::value)
    }

    /** The case Entity_types: its payload, as `value`. */
    @Serializable(with = SessionCacheCasesWritesItem.EntityTypes.Serializer::class)
    public data class EntityTypes(public val value: SessionCacheCasesWritesItemEntityTypes) : SessionCacheCasesWritesItem {
        internal object Serializer : WrapperSerializer<SessionCacheCasesWritesItem.EntityTypes, SessionCacheCasesWritesItemEntityTypes>(SessionCacheCasesWritesItem.EntityTypes::class, SessionCacheCasesWritesItemEntityTypes.serializer(), { SessionCacheCasesWritesItem.EntityTypes(it) }, SessionCacheCasesWritesItem.EntityTypes::value)
    }

    /** The case Tag_schemas: its payload, as `value`. */
    @Serializable(with = SessionCacheCasesWritesItem.TagSchemas.Serializer::class)
    public data class TagSchemas(public val value: SessionCacheCasesWritesItemTagSchemas) : SessionCacheCasesWritesItem {
        internal object Serializer : WrapperSerializer<SessionCacheCasesWritesItem.TagSchemas, SessionCacheCasesWritesItemTagSchemas>(SessionCacheCasesWritesItem.TagSchemas::class, SessionCacheCasesWritesItemTagSchemas.serializer(), { SessionCacheCasesWritesItem.TagSchemas(it) }, SessionCacheCasesWritesItem.TagSchemas::value)
    }
}

internal object SessionCacheCasesWritesItemSerializer : SignatureUnionSerializer<SessionCacheCasesWritesItem>(
    SessionCacheCasesWritesItem::class,
    members = listOf(
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("name", "query", "held", "written"),
                allowed = listOf("name", "query", "held", "written"),
                fixed = listOf("query" to listOf(Literal.Text("resource"))),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("name", "query", "held", "written"),
                allowed = listOf("name", "query", "held", "written"),
                fixed = listOf("query" to listOf(Literal.Text("annotations"))),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("name", "query", "held", "written"),
                allowed = listOf("name", "query", "held", "written"),
                fixed = listOf("query" to listOf(Literal.Text("annotation"))),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("name", "query", "held", "written"),
                allowed = listOf("name", "query", "held", "written"),
                fixed = listOf("query" to listOf(Literal.Text("entityTypes"))),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("name", "query", "held", "written"),
                allowed = listOf("name", "query", "held", "written"),
                fixed = listOf("query" to listOf(Literal.Text("tagSchemas"))),
                values = null,
            ),
        ),
    ),
    variants = {
        listOf(
            SessionCacheCasesWritesItem.Resource.serializer(),
            SessionCacheCasesWritesItem.Annotations.serializer(),
            SessionCacheCasesWritesItem.Annotation.serializer(),
            SessionCacheCasesWritesItem.EntityTypes.serializer(),
            SessionCacheCasesWritesItem.TagSchemas.serializer(),
        )
    },
)

/** `refused_writes_item_resource_held_item` of the model of SessionCacheCases. */
@Generated
@Serializable
public data class SessionCacheCasesRefusedWritesItemResourceHeldItem(
    public val key: String,
    public val value: JsonElement,
)

/** `refused_writes_item_resource_written_entries_item` of the model of SessionCacheCases. */
@Generated
@Serializable
public data class SessionCacheCasesRefusedWritesItemResourceWrittenEntriesItem(
    public val key: String,
    public val value: JsonElement,
)

/** `refused_writes_item_resource_written` of the model of SessionCacheCases. */
@Generated
@Serializable
public data class SessionCacheCasesRefusedWritesItemResourceWritten(
    public val version: Long,
    public val entries: List<SessionCacheCasesRefusedWritesItemResourceWrittenEntriesItem>,
)

/** `refused_writes_item_resource` of the model of SessionCacheCases. */
@Generated
@Serializable
public data class SessionCacheCasesRefusedWritesItemResource(
    public val name: String,
    public val query: String,
    public val held: List<SessionCacheCasesRefusedWritesItemResourceHeldItem>,
    public val written: SessionCacheCasesRefusedWritesItemResourceWritten,
) {
    init {
        require(query == "resource") { "SessionCacheCasesRefusedWritesItemResource states query as \"resource\"" }
    }
}

/** `refused_writes_item_annotations_held_item` of the model of SessionCacheCases. */
@Generated
@Serializable
public data class SessionCacheCasesRefusedWritesItemAnnotationsHeldItem(
    public val key: String,
    public val value: JsonElement,
)

/** `refused_writes_item_annotations_written_entries_item` of the model of SessionCacheCases. */
@Generated
@Serializable
public data class SessionCacheCasesRefusedWritesItemAnnotationsWrittenEntriesItem(
    public val key: String,
    public val value: JsonElement,
)

/** `refused_writes_item_annotations_written` of the model of SessionCacheCases. */
@Generated
@Serializable
public data class SessionCacheCasesRefusedWritesItemAnnotationsWritten(
    public val version: Long,
    public val entries: List<SessionCacheCasesRefusedWritesItemAnnotationsWrittenEntriesItem>,
)

/** `refused_writes_item_annotations` of the model of SessionCacheCases. */
@Generated
@Serializable
public data class SessionCacheCasesRefusedWritesItemAnnotations(
    public val name: String,
    public val query: String,
    public val held: List<SessionCacheCasesRefusedWritesItemAnnotationsHeldItem>,
    public val written: SessionCacheCasesRefusedWritesItemAnnotationsWritten,
) {
    init {
        require(query == "annotations") { "SessionCacheCasesRefusedWritesItemAnnotations states query as \"annotations\"" }
    }
}

/** `refused_writes_item_annotation_held_item` of the model of SessionCacheCases. */
@Generated
@Serializable
public data class SessionCacheCasesRefusedWritesItemAnnotationHeldItem(
    public val key: String,
    public val value: JsonElement,
)

/** `refused_writes_item_annotation_written_entries_item` of the model of SessionCacheCases. */
@Generated
@Serializable
public data class SessionCacheCasesRefusedWritesItemAnnotationWrittenEntriesItem(
    public val key: String,
    public val value: JsonElement,
)

/** `refused_writes_item_annotation_written` of the model of SessionCacheCases. */
@Generated
@Serializable
public data class SessionCacheCasesRefusedWritesItemAnnotationWritten(
    public val version: Long,
    public val entries: List<SessionCacheCasesRefusedWritesItemAnnotationWrittenEntriesItem>,
)

/** `refused_writes_item_annotation` of the model of SessionCacheCases. */
@Generated
@Serializable
public data class SessionCacheCasesRefusedWritesItemAnnotation(
    public val name: String,
    public val query: String,
    public val held: List<SessionCacheCasesRefusedWritesItemAnnotationHeldItem>,
    public val written: SessionCacheCasesRefusedWritesItemAnnotationWritten,
) {
    init {
        require(query == "annotation") { "SessionCacheCasesRefusedWritesItemAnnotation states query as \"annotation\"" }
    }
}

/** `refused_writes_item_entity_types_held_item` of the model of SessionCacheCases. */
@Generated
@Serializable
public data class SessionCacheCasesRefusedWritesItemEntityTypesHeldItem(
    public val key: String,
    public val value: List<String>,
)

/** `refused_writes_item_entity_types_written_entries_item` of the model of SessionCacheCases. */
@Generated
@Serializable
public data class SessionCacheCasesRefusedWritesItemEntityTypesWrittenEntriesItem(
    public val key: String,
    public val value: List<String>,
)

/** `refused_writes_item_entity_types_written` of the model of SessionCacheCases. */
@Generated
@Serializable
public data class SessionCacheCasesRefusedWritesItemEntityTypesWritten(
    public val version: Long,
    public val entries: List<SessionCacheCasesRefusedWritesItemEntityTypesWrittenEntriesItem>,
)

/** `refused_writes_item_entity_types` of the model of SessionCacheCases. */
@Generated
@Serializable
public data class SessionCacheCasesRefusedWritesItemEntityTypes(
    public val name: String,
    public val query: String,
    public val held: List<SessionCacheCasesRefusedWritesItemEntityTypesHeldItem>,
    public val written: SessionCacheCasesRefusedWritesItemEntityTypesWritten,
) {
    init {
        require(query == "entityTypes") { "SessionCacheCasesRefusedWritesItemEntityTypes states query as \"entityTypes\"" }
    }
}

/** `refused_writes_item_tag_schemas_held_item` of the model of SessionCacheCases. */
@Generated
@Serializable
public data class SessionCacheCasesRefusedWritesItemTagSchemasHeldItem(
    public val key: String,
    public val value: List<JsonElement>,
)

/** `refused_writes_item_tag_schemas_written_entries_item` of the model of SessionCacheCases. */
@Generated
@Serializable
public data class SessionCacheCasesRefusedWritesItemTagSchemasWrittenEntriesItem(
    public val key: String,
    public val value: List<JsonElement>,
)

/** `refused_writes_item_tag_schemas_written` of the model of SessionCacheCases. */
@Generated
@Serializable
public data class SessionCacheCasesRefusedWritesItemTagSchemasWritten(
    public val version: Long,
    public val entries: List<SessionCacheCasesRefusedWritesItemTagSchemasWrittenEntriesItem>,
)

/** `refused_writes_item_tag_schemas` of the model of SessionCacheCases. */
@Generated
@Serializable
public data class SessionCacheCasesRefusedWritesItemTagSchemas(
    public val name: String,
    public val query: String,
    public val held: List<SessionCacheCasesRefusedWritesItemTagSchemasHeldItem>,
    public val written: SessionCacheCasesRefusedWritesItemTagSchemasWritten,
) {
    init {
        require(query == "tagSchemas") { "SessionCacheCasesRefusedWritesItemTagSchemas states query as \"tagSchemas\"" }
    }
}

/** `refused_writes_item` of the model of SessionCacheCases: one of its cases, the one the value is. */
@Generated
@Serializable(with = SessionCacheCasesRefusedWritesItemSerializer::class)
public sealed interface SessionCacheCasesRefusedWritesItem {
    /** The case Resource: its payload, as `value`. */
    @Serializable(with = SessionCacheCasesRefusedWritesItem.Resource.Serializer::class)
    public data class Resource(public val value: SessionCacheCasesRefusedWritesItemResource) : SessionCacheCasesRefusedWritesItem {
        internal object Serializer : WrapperSerializer<SessionCacheCasesRefusedWritesItem.Resource, SessionCacheCasesRefusedWritesItemResource>(SessionCacheCasesRefusedWritesItem.Resource::class, SessionCacheCasesRefusedWritesItemResource.serializer(), { SessionCacheCasesRefusedWritesItem.Resource(it) }, SessionCacheCasesRefusedWritesItem.Resource::value)
    }

    /** The case Annotations: its payload, as `value`. */
    @Serializable(with = SessionCacheCasesRefusedWritesItem.Annotations.Serializer::class)
    public data class Annotations(public val value: SessionCacheCasesRefusedWritesItemAnnotations) : SessionCacheCasesRefusedWritesItem {
        internal object Serializer : WrapperSerializer<SessionCacheCasesRefusedWritesItem.Annotations, SessionCacheCasesRefusedWritesItemAnnotations>(SessionCacheCasesRefusedWritesItem.Annotations::class, SessionCacheCasesRefusedWritesItemAnnotations.serializer(), { SessionCacheCasesRefusedWritesItem.Annotations(it) }, SessionCacheCasesRefusedWritesItem.Annotations::value)
    }

    /** The case Annotation: its payload, as `value`. */
    @Serializable(with = SessionCacheCasesRefusedWritesItem.Annotation.Serializer::class)
    public data class Annotation(public val value: SessionCacheCasesRefusedWritesItemAnnotation) : SessionCacheCasesRefusedWritesItem {
        internal object Serializer : WrapperSerializer<SessionCacheCasesRefusedWritesItem.Annotation, SessionCacheCasesRefusedWritesItemAnnotation>(SessionCacheCasesRefusedWritesItem.Annotation::class, SessionCacheCasesRefusedWritesItemAnnotation.serializer(), { SessionCacheCasesRefusedWritesItem.Annotation(it) }, SessionCacheCasesRefusedWritesItem.Annotation::value)
    }

    /** The case Entity_types: its payload, as `value`. */
    @Serializable(with = SessionCacheCasesRefusedWritesItem.EntityTypes.Serializer::class)
    public data class EntityTypes(public val value: SessionCacheCasesRefusedWritesItemEntityTypes) : SessionCacheCasesRefusedWritesItem {
        internal object Serializer : WrapperSerializer<SessionCacheCasesRefusedWritesItem.EntityTypes, SessionCacheCasesRefusedWritesItemEntityTypes>(SessionCacheCasesRefusedWritesItem.EntityTypes::class, SessionCacheCasesRefusedWritesItemEntityTypes.serializer(), { SessionCacheCasesRefusedWritesItem.EntityTypes(it) }, SessionCacheCasesRefusedWritesItem.EntityTypes::value)
    }

    /** The case Tag_schemas: its payload, as `value`. */
    @Serializable(with = SessionCacheCasesRefusedWritesItem.TagSchemas.Serializer::class)
    public data class TagSchemas(public val value: SessionCacheCasesRefusedWritesItemTagSchemas) : SessionCacheCasesRefusedWritesItem {
        internal object Serializer : WrapperSerializer<SessionCacheCasesRefusedWritesItem.TagSchemas, SessionCacheCasesRefusedWritesItemTagSchemas>(SessionCacheCasesRefusedWritesItem.TagSchemas::class, SessionCacheCasesRefusedWritesItemTagSchemas.serializer(), { SessionCacheCasesRefusedWritesItem.TagSchemas(it) }, SessionCacheCasesRefusedWritesItem.TagSchemas::value)
    }
}

internal object SessionCacheCasesRefusedWritesItemSerializer : SignatureUnionSerializer<SessionCacheCasesRefusedWritesItem>(
    SessionCacheCasesRefusedWritesItem::class,
    members = listOf(
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("name", "query", "held", "written"),
                allowed = listOf("name", "query", "held", "written"),
                fixed = listOf("query" to listOf(Literal.Text("resource"))),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("name", "query", "held", "written"),
                allowed = listOf("name", "query", "held", "written"),
                fixed = listOf("query" to listOf(Literal.Text("annotations"))),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("name", "query", "held", "written"),
                allowed = listOf("name", "query", "held", "written"),
                fixed = listOf("query" to listOf(Literal.Text("annotation"))),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("name", "query", "held", "written"),
                allowed = listOf("name", "query", "held", "written"),
                fixed = listOf("query" to listOf(Literal.Text("entityTypes"))),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("name", "query", "held", "written"),
                allowed = listOf("name", "query", "held", "written"),
                fixed = listOf("query" to listOf(Literal.Text("tagSchemas"))),
                values = null,
            ),
        ),
    ),
    variants = {
        listOf(
            SessionCacheCasesRefusedWritesItem.Resource.serializer(),
            SessionCacheCasesRefusedWritesItem.Annotations.serializer(),
            SessionCacheCasesRefusedWritesItem.Annotation.serializer(),
            SessionCacheCasesRefusedWritesItem.EntityTypes.serializer(),
            SessionCacheCasesRefusedWritesItem.TagSchemas.serializer(),
        )
    },
)

/** `places_item` of the model of SessionCacheCases. */
@Generated
@Serializable
public data class SessionCacheCasesPlacesItem(
    public val name: String,
    @Serializable(with = StatedJsonSerializer::class)
    public val stored: JsonElement? = null,
    public val storedText: String? = null,
    public val kept: Map<String, String>,
)

/** The table, as its schema's model states it. */
@Generated
@Serializable
public data class SessionCacheCasesTable(
    @SerialName("\$comment")
    public val comment: String,
    public val cases: List<SessionCacheCasesCasesItem>,
    public val writes: List<SessionCacheCasesWritesItem>,
    public val refusedWrites: List<SessionCacheCasesRefusedWritesItem>,
    public val places: List<SessionCacheCasesPlacesItem>,
)
