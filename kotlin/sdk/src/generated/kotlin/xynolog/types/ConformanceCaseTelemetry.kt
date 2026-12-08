// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import xynolog.Generated

/** Run the client exporting to an OTLP receiver, with an OpenTelemetry tracer installed. `recorded`: its sampler records every span, and once the client has exited what it exported is held to definitions/tables/sdk_telemetry/telemetry.ml; a worker case also holds the worker to a trace of its own for each job it ran (conformance/worker/README.md). `dropped`: its sampler drops every span (OTEL_TRACES_SAMPLER `always_off`), and once the client has exited it has exported the table's metrics and no span. Absent, the client runs with no tracer installed and exports nothing. */
@Generated
@Serializable
public enum class ConformanceCaseTelemetry(
    /** The value as the wire spells it. */
    public val value: String,
) {
    @SerialName("recorded")
    Recorded("recorded"),

    @SerialName("dropped")
    Dropped("dropped"),
}
