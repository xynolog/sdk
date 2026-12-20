// Generated from the model of specs/src/identifiers/link-cases.json; do not edit.
// Regenerate: make generate (codegen/lib/loaders/kotlin.ml)

package xynolog.protocoldata

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import xynolog.Generated

/** `links_item` of the model of IdentifiersLinkCases. */
@Generated
@Serializable
public data class IdentifiersLinkCasesLinksItem(
    public val why: String,
    public val link: String,
    public val knowledgeBase: String,
    public val resourceId: String?,
    public val annotationId: String?,
)

/** `spellings_item` of the model of IdentifiersLinkCases. */
@Generated
@Serializable
public data class IdentifiersLinkCasesSpellingsItem(
    public val why: String,
    public val spelling: String,
    public val knowledgeBase: String,
    public val resourceId: String?,
    public val annotationId: String?,
)

/** `reason` of the model of IdentifiersLinkCases. */
@Generated
@Serializable
public enum class IdentifiersLinkCasesReason(
    /** The value as the wire spells it. */
    public val value: String,
) {
    @SerialName("reads-as-resource")
    ReadsAsResource("reads-as-resource"),

    @SerialName("reads-as-annotation")
    ReadsAsAnnotation("reads-as-annotation"),

    @SerialName("not-did-web")
    NotDidWeb("not-did-web"),
}

/** `unwritable_item` of the model of IdentifiersLinkCases. */
@Generated
@Serializable
public data class IdentifiersLinkCasesUnwritableItem(
    public val why: String,
    public val knowledgeBase: String,
    public val reason: IdentifiersLinkCasesReason,
)

/** `refused_item` of the model of IdentifiersLinkCases. */
@Generated
@Serializable
public data class IdentifiersLinkCasesRefusedItem(
    public val why: String,
    public val link: String,
)

/** The table, as its schema's model states it. */
@Generated
@Serializable
public data class IdentifiersLinkCasesTable(
    @SerialName("\$comment")
    public val comment: String,
    public val links: List<IdentifiersLinkCasesLinksItem>,
    public val spellings: List<IdentifiersLinkCasesSpellingsItem>,
    public val unwritable: List<IdentifiersLinkCasesUnwritableItem>,
    public val refused: List<IdentifiersLinkCasesRefusedItem>,
)
