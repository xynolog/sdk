// Generated from protocol/specs/src/service-telemetry/log-lines.json; do not edit.
// Regenerate: make generate (codegen/lib/bus/log_lines.ml)

package xynolog.bus

/** What a bus log line says was done: each of the table's ops. */
internal enum class BusOp(
    /** Its text, as the table writes it. */
    public val text: String,
) {
    Emit("EMIT"),
    Recv("RECV"),
    Sse("SSE"),
    Put("PUT"),
    Get("GET"),
    Linger("LINGER"),
}

/** What may follow a bus log line's head, in the table's order: each part's placeholder, which the part's text holds in braces after its label. */
internal enum class BusPart(
    /** Its text, as the table writes it. */
    public val text: String,
) {
    Scope("scope"),
    CorrelationId("correlationId"),
    TraceId("traceId"),
}
