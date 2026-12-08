// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import xynolog.Generated

/** One service of a stack, as xynolog status names it: its role, whatever product fills it. Each is in one ServiceGroup, as definitions/tables/control/service_groups.ml states, and these are in that table's order. The compiler holds the two to each other, and RunService's to these. */
@Generated
@Serializable
public enum class ServiceRole(
    /** The value as the wire spells it. */
    public val value: String,
) {
    @SerialName("gateway")
    Gateway("gateway"),

    @SerialName("archivist")
    Archivist("archivist"),

    @SerialName("dispatcher")
    Dispatcher("dispatcher"),

    @SerialName("messaging")
    Messaging("messaging"),

    @SerialName("librarian")
    Librarian("librarian"),

    @SerialName("smelter")
    Smelter("smelter"),

    @SerialName("weaver")
    Weaver("weaver"),

    @SerialName("graph")
    Graph("graph"),

    @SerialName("vectors")
    Vectors("vectors"),

    @SerialName("identity")
    Identity("identity"),

    @SerialName("identity-store")
    IdentityStore("identity-store"),

    @SerialName("browser")
    Browser("browser"),

    @SerialName("worker")
    Worker("worker"),

    @SerialName("inference")
    Inference("inference"),

    @SerialName("embedding")
    Embedding("embedding"),

    @SerialName("collector")
    Collector("collector"),

    @SerialName("traces")
    Traces("traces"),

    @SerialName("metrics")
    Metrics("metrics"),
}
