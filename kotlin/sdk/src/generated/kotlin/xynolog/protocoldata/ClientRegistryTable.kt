// Generated from the model of specs/src/client/registry.json; do not edit.
// Regenerate: make generate (codegen/lib/loaders/kotlin.ml)

package xynolog.protocoldata

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import kotlinx.serialization.json.JsonElement
import xynolog.Generated

/** The table, as its schema's model states it. */
@Generated
@Serializable
public data class ClientRegistryTable(
    @SerialName("\$comment")
    public val comment: String,
    public val types: Map<String, JsonElement>,
)
