// Generated from the model of specs/src/text/chunk-cases.json; do not edit.
// Regenerate: make generate (codegen/lib/loaders/kotlin.ml)

package xynolog.protocoldata

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import xynolog.Generated

/** `smelter_chunking` of the model of TextChunkCases. */
@Generated
@Serializable
public data class TextChunkCasesSmelterChunking(
    public val chunkSize: Long,
    public val overlap: Long,
)

/** `cuts_item` of the model of TextChunkCases. */
@Generated
@Serializable
public data class TextChunkCasesCutsItem(
    public val at: Long,
    public val piece: String,
    public val next: Long,
)

/** `cases_item` of the model of TextChunkCases. */
@Generated
@Serializable
public data class TextChunkCasesCasesItem(
    public val why: String,
    public val text: String,
    public val estimatedTokens: Long,
    public val chunking: TextChunkCasesSmelterChunking,
    public val chunks: List<String>,
    public val cuts: List<TextChunkCasesCutsItem>,
)

/** `chunking` of the model of TextChunkCases. */
@Generated
@Serializable
public data class TextChunkCasesChunking(
    public val chunkSize: Long,
    public val overlap: Long,
)

/** `refused_item` of the model of TextChunkCases. */
@Generated
@Serializable
public data class TextChunkCasesRefusedItem(
    public val why: String,
    public val chunking: TextChunkCasesChunking,
)

/** The table, as its schema's model states it. */
@Generated
@Serializable
public data class TextChunkCasesTable(
    @SerialName("\$comment")
    public val comment: String,
    public val defaults: TextChunkCasesSmelterChunking,
    public val cases: List<TextChunkCasesCasesItem>,
    public val refused: List<TextChunkCasesRefusedItem>,
)
