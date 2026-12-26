// Generated from the model of specs/src/media-types/cases.json; do not edit.
// Regenerate: make generate (codegen/lib/loaders/kotlin.ml)

package xynolog.protocoldata

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import xynolog.Generated

/** `clone_format_item` of the model of MediaTypesCases. */
@Generated
@Serializable
public data class MediaTypesCasesCloneFormatItem(
    public val why: String,
    public val source: String?,
    public val format: String,
)

/** `storage_file_name_item` of the model of MediaTypesCases. */
@Generated
@Serializable
public data class MediaTypesCasesStorageFileNameItem(
    public val why: String,
    public val name: String,
    public val format: String,
    public val fileName: String,
)

/** `text_source_item` of the model of MediaTypesCases. */
@Generated
@Serializable
public data class MediaTypesCasesTextSourceItem(
    public val why: String,
    public val format: String,
    public val textSource: String,
    public val yieldsGeometry: Boolean,
    public val derivesText: Boolean,
)

/** The table, as its schema's model states it. */
@Generated
@Serializable
public data class MediaTypesCasesTable(
    @SerialName("\$comment")
    public val comment: String,
    public val cloneFormat: List<MediaTypesCasesCloneFormatItem>,
    public val storageFileName: List<MediaTypesCasesStorageFileNameItem>,
    public val textSource: List<MediaTypesCasesTextSourceItem>,
)
