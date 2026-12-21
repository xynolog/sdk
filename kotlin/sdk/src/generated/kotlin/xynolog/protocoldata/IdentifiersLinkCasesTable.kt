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
    public val refused: List<IdentifiersLinkCasesRefusedItem>,
)
