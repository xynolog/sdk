// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)
@file:OptIn(kotlin.ExperimentalStdlibApi::class)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated

/** One line one of a stack's services wrote. The launcher removes from it each secret value the launcher generated or read; anything else the service wrote is the client's to handle. The launcher keeps no copy. */
@Generated
@Serializable
public data class LogRecord(
    public val requestId: RequestId,
    /** The role whose container wrote the line. */
    public val service: ServiceRole,
    /** For the role worker: which of the machine's workers wrote the line. */
    @get:JvmExposeBoxed
    public val worker: WorkerName? = null,
    /** Which of the container's streams the line was on. */
    public val stream: OutputStream,
    /** The line, without its newline. */
    public val line: String,
    /** When the launcher read the line, in RFC 3339 with its fraction: a container's own lines carry the time it wrote them, if any. */
    public val receivedAt: String,
) {
    /** How Java makes a `LogRecord`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val requestId: RequestId,
        private val service: ServiceRole,
        private val stream: OutputStream,
        private val line: String,
        private val receivedAt: String,
    ) {
        private var worker: WorkerName? = null

        @JvmExposeBoxed
        public fun worker(worker: WorkerName?): Builder = apply { this.worker = worker }

        public fun build(): LogRecord = LogRecord(requestId = requestId, service = service, worker = worker, stream = stream, line = line, receivedAt = receivedAt)
    }

    public companion object {
        /** A builder of a `LogRecord` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(requestId: RequestId, service: ServiceRole, stream: OutputStream, line: String, receivedAt: String): Builder = Builder(requestId, service, stream, line, receivedAt)
    }
}
