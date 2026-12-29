// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import xynolog.Generated

/** A channel a resource's scope carries, by its name: each of definitions/tables/bus/registry.ml's channels that its `audience.scoped` lists, in the registry's order. One is read for a resource. */
@Generated
@Serializable
public enum class ScopedChannelName(
    /** The value as the wire spells it. */
    public val value: String,
) {
    @SerialName("yield:representation-added")
    YieldRepresentationAdded("yield:representation-added"),

    @SerialName("yield:representation-removed")
    YieldRepresentationRemoved("yield:representation-removed"),

    @SerialName("mark:added")
    MarkAdded("mark:added"),

    @SerialName("mark:removed")
    MarkRemoved("mark:removed"),

    @SerialName("mark:body-updated")
    MarkBodyUpdated("mark:body-updated"),

    @SerialName("mark:entity-tag-added")
    MarkEntityTagAdded("mark:entity-tag-added"),

    @SerialName("mark:entity-tag-removed")
    MarkEntityTagRemoved("mark:entity-tag-removed"),

    @SerialName("mark:archived")
    MarkArchived("mark:archived"),

    @SerialName("mark:unarchived")
    MarkUnarchived("mark:unarchived"),

    @SerialName("job:assigned")
    JobAssigned("job:assigned"),

    @SerialName("job:cancel-accepted")
    JobCancelAccepted("job:cancel-accepted"),

    @SerialName("job:released")
    JobReleased("job:released"),

    @SerialName("job:completed")
    JobCompleted("job:completed"),

    @SerialName("job:failed")
    JobFailed("job:failed"),

    @SerialName("job:cancelled")
    JobCancelled("job:cancelled"),
}
