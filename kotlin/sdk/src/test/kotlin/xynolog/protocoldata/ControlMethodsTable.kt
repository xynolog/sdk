// Generated from the model of specs/src/control/methods.json; do not edit.
// Regenerate: make generate (codegen/lib/loaders/kotlin.ml)

package xynolog.protocoldata

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import xynolog.Generated

/** `methods_item` of the model of ControlMethods. */
@Generated
@Serializable
public data class ControlMethodsMethodsItem(
    public val name: String,
    public val params: String,
    public val result: String,
    public val exclusive: Boolean,
    public val givesUpTurn: Boolean,
    public val sends: List<String>,
    public val docs: String,
)

/** `control_sender` of the model of ControlMethods. */
@Generated
@Serializable
public enum class ControlMethodsControlSender(
    /** The value as the wire spells it. */
    public val value: String,
) {
    @SerialName("client")
    Client("client"),

    @SerialName("launcher")
    Launcher("launcher"),
}

/** `notifications_item` of the model of ControlMethods. */
@Generated
@Serializable
public data class ControlMethodsNotificationsItem(
    public val name: String,
    public val from: ControlMethodsControlSender,
    public val params: String,
    public val docs: String,
)

/** The table, as its schema's model states it. */
@Generated
@Serializable
public data class ControlMethodsTable(
    @SerialName("\$comment")
    public val comment: String,
    public val apiVersion: String,
    public val errorData: String,
    public val methods: List<ControlMethodsMethodsItem>,
    public val notifications: List<ControlMethodsNotificationsItem>,
)
