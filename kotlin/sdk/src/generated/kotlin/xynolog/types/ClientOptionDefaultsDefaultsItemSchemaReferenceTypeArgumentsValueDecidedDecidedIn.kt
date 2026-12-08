// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import xynolog.Generated

/** The table that names the schema: `takes`, the member's own, by each of the enum's values in its order; `channels`, what definitions/tables/bus/registry.ml states a channel carries; `request` and `result`, what it states an operation's request or its result carries. */
@Generated
@Serializable
public enum class ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecidedDecidedIn(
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
