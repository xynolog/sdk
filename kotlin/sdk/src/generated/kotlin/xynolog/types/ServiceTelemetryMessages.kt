// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import xynolog.Generated

/** definitions/tables/service_telemetry/messages.ml: the words of the messages more than one service logs that a reader relies on. */
@Generated
@Serializable
public data class ServiceTelemetryMessages(
    /** The rule the table states, in prose. */
    @SerialName("\$comment")
    public val comment: String,
    /** The services that log every message of `logged`. */
    public val services: kotlin.collections.List<ServiceTelemetryTelemetrySpansItemServicesItem>,
    /** Each message every one of `services` logs. */
    public val logged: kotlin.collections.List<SmelterMessagesLoggedItem>,
) {
    /** How Java makes a `ServiceTelemetryMessages`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val comment: String,
        private val services: kotlin.collections.List<ServiceTelemetryTelemetrySpansItemServicesItem>,
        private val logged: kotlin.collections.List<SmelterMessagesLoggedItem>,
    ) {
        public fun build(): ServiceTelemetryMessages = ServiceTelemetryMessages(comment = comment, services = services, logged = logged)
    }

    public companion object {
        /** A builder of a `ServiceTelemetryMessages` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(comment: String, services: kotlin.collections.List<ServiceTelemetryTelemetrySpansItemServicesItem>, logged: kotlin.collections.List<SmelterMessagesLoggedItem>): Builder = Builder(comment, services, logged)
    }
}
