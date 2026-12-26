// Generated from the model of specs/src/smelter/reconcile-cases.json; do not edit.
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

/** `resources_item` of the model of SmelterReconcileCases. */
@Generated
@Serializable
public data class SmelterReconcileCasesResourcesItem(
    public val id: String,
    public val checksum: String? = null,
    public val mediaType: String? = null,
    public val entityTypes: List<String>,
)

/** `declined_item` of the model of SmelterReconcileCases. */
@Generated
@Serializable
public data class SmelterReconcileCasesDeclinedItem(
    public val id: String,
    public val checksum: String,
    public val mediaType: String,
)

/** `annotations_item` of the model of SmelterReconcileCases. */
@Generated
@Serializable
public data class SmelterReconcileCasesAnnotationsItem(
    public val id: String,
    public val entityTypes: List<String>,
)

/** `index` of the model of SmelterReconcileCases. */
@Generated
@Serializable
public data class SmelterReconcileCasesIndex(
    public val resources: List<SmelterReconcileCasesResourcesItem>,
    public val declined: List<SmelterReconcileCasesDeclinedItem>,
    public val annotations: List<SmelterReconcileCasesAnnotationsItem>,
)

/** `item_annotations_item` of the model of SmelterReconcileCases. */
@Generated
@Serializable
public data class SmelterReconcileCasesItemAnnotationsItem(
    public val id: String,
    public val quote: String,
    public val entityTypes: List<String>,
)

/** `catalog_item` of the model of SmelterReconcileCases. */
@Generated
@Serializable
public data class SmelterReconcileCasesCatalogItem(
    public val id: String,
    public val mediaType: String? = null,
    public val checksum: String? = null,
    public val entityTypes: List<String>,
    public val annotations: List<SmelterReconcileCasesItemAnnotationsItem>,
)

/** `embed` of the model of SmelterReconcileCases. */
@Generated
@Serializable
public data class SmelterReconcileCasesEmbed(
    public val kind: String,
    public val resource: String,
) {
    init {
        require(kind == "embed") { "SmelterReconcileCasesEmbed states kind as \"embed\"" }
    }
}

/** `restamp` of the model of SmelterReconcileCases. */
@Generated
@Serializable
public data class SmelterReconcileCasesRestamp(
    public val kind: String,
    public val resource: String,
) {
    init {
        require(kind == "restamp") { "SmelterReconcileCasesRestamp states kind as \"restamp\"" }
    }
}

/** `reanchor` of the model of SmelterReconcileCases. */
@Generated
@Serializable
public data class SmelterReconcileCasesReanchor(
    public val kind: String,
    public val resource: String,
) {
    init {
        require(kind == "reanchor") { "SmelterReconcileCasesReanchor states kind as \"reanchor\"" }
    }
}

/** `purge` of the model of SmelterReconcileCases. */
@Generated
@Serializable
public data class SmelterReconcileCasesPurge(
    public val kind: String,
    public val resource: String,
) {
    init {
        require(kind == "purge") { "SmelterReconcileCasesPurge states kind as \"purge\"" }
    }
}

/** `embed_annotation` of the model of SmelterReconcileCases. */
@Generated
@Serializable
public data class SmelterReconcileCasesEmbedAnnotation(
    public val kind: String,
    public val annotation: String,
    public val resource: String,
) {
    init {
        require(kind == "embed-annotation") { "SmelterReconcileCasesEmbedAnnotation states kind as \"embed-annotation\"" }
    }
}

/** `purge_annotation` of the model of SmelterReconcileCases. */
@Generated
@Serializable
public data class SmelterReconcileCasesPurgeAnnotation(
    public val kind: String,
    public val annotation: String,
) {
    init {
        require(kind == "purge-annotation") { "SmelterReconcileCasesPurgeAnnotation states kind as \"purge-annotation\"" }
    }
}

/** `restamp_annotation` of the model of SmelterReconcileCases. */
@Generated
@Serializable
public data class SmelterReconcileCasesRestampAnnotation(
    public val kind: String,
    public val annotation: String,
    public val resource: String,
) {
    init {
        require(kind == "restamp-annotation") { "SmelterReconcileCasesRestampAnnotation states kind as \"restamp-annotation\"" }
    }
}

/** `work_item` of the model of SmelterReconcileCases: one of its cases, the one the value is. */
@Generated
@Serializable(with = SmelterReconcileCasesWorkItemSerializer::class)
public sealed interface SmelterReconcileCasesWorkItem {
    /** The case Embed: its payload, as `value`. */
    @Serializable(with = SmelterReconcileCasesWorkItem.Embed.Serializer::class)
    public data class Embed(public val value: SmelterReconcileCasesEmbed) : SmelterReconcileCasesWorkItem {
        internal object Serializer : WrapperSerializer<SmelterReconcileCasesWorkItem.Embed, SmelterReconcileCasesEmbed>(SmelterReconcileCasesWorkItem.Embed::class, SmelterReconcileCasesEmbed.serializer(), { SmelterReconcileCasesWorkItem.Embed(it) }, SmelterReconcileCasesWorkItem.Embed::value)
    }

    /** The case Restamp: its payload, as `value`. */
    @Serializable(with = SmelterReconcileCasesWorkItem.Restamp.Serializer::class)
    public data class Restamp(public val value: SmelterReconcileCasesRestamp) : SmelterReconcileCasesWorkItem {
        internal object Serializer : WrapperSerializer<SmelterReconcileCasesWorkItem.Restamp, SmelterReconcileCasesRestamp>(SmelterReconcileCasesWorkItem.Restamp::class, SmelterReconcileCasesRestamp.serializer(), { SmelterReconcileCasesWorkItem.Restamp(it) }, SmelterReconcileCasesWorkItem.Restamp::value)
    }

    /** The case Reanchor: its payload, as `value`. */
    @Serializable(with = SmelterReconcileCasesWorkItem.Reanchor.Serializer::class)
    public data class Reanchor(public val value: SmelterReconcileCasesReanchor) : SmelterReconcileCasesWorkItem {
        internal object Serializer : WrapperSerializer<SmelterReconcileCasesWorkItem.Reanchor, SmelterReconcileCasesReanchor>(SmelterReconcileCasesWorkItem.Reanchor::class, SmelterReconcileCasesReanchor.serializer(), { SmelterReconcileCasesWorkItem.Reanchor(it) }, SmelterReconcileCasesWorkItem.Reanchor::value)
    }

    /** The case Purge: its payload, as `value`. */
    @Serializable(with = SmelterReconcileCasesWorkItem.Purge.Serializer::class)
    public data class Purge(public val value: SmelterReconcileCasesPurge) : SmelterReconcileCasesWorkItem {
        internal object Serializer : WrapperSerializer<SmelterReconcileCasesWorkItem.Purge, SmelterReconcileCasesPurge>(SmelterReconcileCasesWorkItem.Purge::class, SmelterReconcileCasesPurge.serializer(), { SmelterReconcileCasesWorkItem.Purge(it) }, SmelterReconcileCasesWorkItem.Purge::value)
    }

    /** The case Embed_annotation: its payload, as `value`. */
    @Serializable(with = SmelterReconcileCasesWorkItem.EmbedAnnotation.Serializer::class)
    public data class EmbedAnnotation(public val value: SmelterReconcileCasesEmbedAnnotation) : SmelterReconcileCasesWorkItem {
        internal object Serializer : WrapperSerializer<SmelterReconcileCasesWorkItem.EmbedAnnotation, SmelterReconcileCasesEmbedAnnotation>(SmelterReconcileCasesWorkItem.EmbedAnnotation::class, SmelterReconcileCasesEmbedAnnotation.serializer(), { SmelterReconcileCasesWorkItem.EmbedAnnotation(it) }, SmelterReconcileCasesWorkItem.EmbedAnnotation::value)
    }

    /** The case Purge_annotation: its payload, as `value`. */
    @Serializable(with = SmelterReconcileCasesWorkItem.PurgeAnnotation.Serializer::class)
    public data class PurgeAnnotation(public val value: SmelterReconcileCasesPurgeAnnotation) : SmelterReconcileCasesWorkItem {
        internal object Serializer : WrapperSerializer<SmelterReconcileCasesWorkItem.PurgeAnnotation, SmelterReconcileCasesPurgeAnnotation>(SmelterReconcileCasesWorkItem.PurgeAnnotation::class, SmelterReconcileCasesPurgeAnnotation.serializer(), { SmelterReconcileCasesWorkItem.PurgeAnnotation(it) }, SmelterReconcileCasesWorkItem.PurgeAnnotation::value)
    }

    /** The case Restamp_annotation: its payload, as `value`. */
    @Serializable(with = SmelterReconcileCasesWorkItem.RestampAnnotation.Serializer::class)
    public data class RestampAnnotation(public val value: SmelterReconcileCasesRestampAnnotation) : SmelterReconcileCasesWorkItem {
        internal object Serializer : WrapperSerializer<SmelterReconcileCasesWorkItem.RestampAnnotation, SmelterReconcileCasesRestampAnnotation>(SmelterReconcileCasesWorkItem.RestampAnnotation::class, SmelterReconcileCasesRestampAnnotation.serializer(), { SmelterReconcileCasesWorkItem.RestampAnnotation(it) }, SmelterReconcileCasesWorkItem.RestampAnnotation::value)
    }
}

internal object SmelterReconcileCasesWorkItemSerializer : SignatureUnionSerializer<SmelterReconcileCasesWorkItem>(
    SmelterReconcileCasesWorkItem::class,
    members = listOf(
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("kind", "resource"),
                allowed = listOf("kind", "resource"),
                fixed = listOf("kind" to listOf(Literal.Text("embed"))),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("kind", "resource"),
                allowed = listOf("kind", "resource"),
                fixed = listOf("kind" to listOf(Literal.Text("restamp"))),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("kind", "resource"),
                allowed = listOf("kind", "resource"),
                fixed = listOf("kind" to listOf(Literal.Text("reanchor"))),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("kind", "resource"),
                allowed = listOf("kind", "resource"),
                fixed = listOf("kind" to listOf(Literal.Text("purge"))),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("kind", "annotation", "resource"),
                allowed = listOf("kind", "annotation", "resource"),
                fixed = listOf("kind" to listOf(Literal.Text("embed-annotation"))),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("kind", "annotation"),
                allowed = listOf("kind", "annotation"),
                fixed = listOf("kind" to listOf(Literal.Text("purge-annotation"))),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("kind", "annotation", "resource"),
                allowed = listOf("kind", "annotation", "resource"),
                fixed = listOf("kind" to listOf(Literal.Text("restamp-annotation"))),
                values = null,
            ),
        ),
    ),
    variants = {
        listOf(
            SmelterReconcileCasesWorkItem.Embed.serializer(),
            SmelterReconcileCasesWorkItem.Restamp.serializer(),
            SmelterReconcileCasesWorkItem.Reanchor.serializer(),
            SmelterReconcileCasesWorkItem.Purge.serializer(),
            SmelterReconcileCasesWorkItem.EmbedAnnotation.serializer(),
            SmelterReconcileCasesWorkItem.PurgeAnnotation.serializer(),
            SmelterReconcileCasesWorkItem.RestampAnnotation.serializer(),
        )
    },
)

/** `cases_item` of the model of SmelterReconcileCases. */
@Generated
@Serializable
public data class SmelterReconcileCasesCasesItem(
    public val why: String,
    public val index: SmelterReconcileCasesIndex,
    public val anchored: List<String>,
    public val catalog: List<SmelterReconcileCasesCatalogItem>,
    public val work: List<SmelterReconcileCasesWorkItem>,
)

/** The table, as its schema's model states it. */
@Generated
@Serializable
public data class SmelterReconcileCasesTable(
    @SerialName("\$comment")
    public val comment: String,
    public val cases: List<SmelterReconcileCasesCasesItem>,
)
