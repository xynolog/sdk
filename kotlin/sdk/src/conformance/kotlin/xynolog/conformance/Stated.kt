package xynolog.conformance

import kotlinx.serialization.KSerializer
import kotlinx.serialization.SerializationException
import kotlinx.serialization.builtins.ListSerializer
import kotlinx.serialization.builtins.MapSerializer
import kotlinx.serialization.builtins.serializer
import kotlinx.serialization.descriptors.elementNames
import kotlinx.serialization.json.JsonElement
import kotlinx.serialization.json.JsonObject
import kotlinx.serialization.serializer
import xynolog.ClientTiming
import xynolog.TransportTiming
import xynolog.identifiers.JobId
import xynolog.types.Annotation
import xynolog.types.ClaimOptions
import xynolog.types.Engine
import xynolog.types.FailureClass
import xynolog.types.InferenceLimits
import xynolog.types.Instrument
import xynolog.types.JobAttempt
import xynolog.types.JobFilter
import xynolog.types.JobProgress
import xynolog.types.JobReply
import xynolog.types.MarkJobResult
import xynolog.types.RepresentationFields
import xynolog.types.ResourceOrigin
import xynolog.types.UnitCursor
import xynolog.types.WorkerVitals
import xynolog.types.YieldJobResult

/** The timing of a client and of its transport, as a case has them. */
public data class ClientAndTransportTiming(public val client: ClientTiming, public val transport: TransportTiming)

/** The timing of a worker case: the waits of its worker's claims, and its client's and its transport's. A worker case overrides no other row of client/timing.json. */
public class WorkerTiming(public val claimWaits: ClaimOptions, public val client: ClientTiming, public val transport: TransportTiming)

/**
 * What a case states, read as the SDK's types, and what the SDK holds,
 * written as the wire writes it: the drivers' timing, an upload's origin and
 * its further files, the `instrument` of an upload or of a worker's call, and
 * the worker driver's JSON, which it reads here so that every call it makes of
 * the SDK is Java's. A value the type refuses is the suite's mistake.
 */
public object Stated {
    private fun <T> read(name: String, serializer: KSerializer<T>, value: JsonElement): T = try {
        wire.decodeFromJsonElement(serializer, value)
    } catch (refused: SerializationException) {
        throw Misuse("$name: ${refused.message}")
    } catch (refused: IllegalArgumentException) {
        throw Misuse("$name: ${refused.message}")
    }

    /** The client's and its transport's timing with each row `stated` names, as it states it: a name neither holds is the suite's mistake. */
    public fun timings(stated: JsonObject): ClientAndTransportTiming {
        val (client, rest) = taking(stated, ClientTiming.serializer())
        return ClientAndTransportTiming(client, transportTiming(rest))
    }

    /** The transport's timing with each row `stated` names, as it states it: a name it does not hold is the suite's mistake. */
    public fun transportTiming(stated: JsonObject): TransportTiming {
        val (transport, rest) = taking(stated, TransportTiming.serializer())
        rest.keys.firstOrNull()?.let { throw Misuse("this driver cannot override $it") }
        return transport
    }

    /** Where an upload's content came from. */
    public fun origin(value: JsonElement): ResourceOrigin = read("originatedFrom", ResourceOrigin.serializer(), value)

    /** What an upload states of a further file of its resource, beside the file's bytes and its `instrument`: a form's is text, and a case's the list itself. */
    public fun representation(value: JsonObject): RepresentationFields = read("representations", RepresentationFields.serializer(), JsonObject(value - "instrument"))

    /** What something was done with. */
    @JvmStatic
    public fun instrument(value: JsonElement): List<Instrument> = read("instrument", ListSerializer(Instrument.serializer()), value)

    /** The rows of `stated` that `serializer`'s type holds, each by its name, read as one; and the rows it does not hold. */
    private fun <T> taking(stated: JsonObject, serializer: KSerializer<T>): Pair<T, JsonObject> {
        val names = serializer.descriptor.elementNames.toSet()
        val (held, rest) = stated.entries.partition { it.key in names }
        return read("timing", serializer, JsonObject(held.associate { it.toPair() })) to JsonObject(rest.associate { it.toPair() })
    }

    /** A worker case's timing: each row `stated` names, as it states it, whichever of the three holds it. */
    @JvmStatic
    public fun workerTiming(stated: JsonObject): WorkerTiming {
        val (claimWaits, rest) = taking(stated, ClaimOptions.serializer())
        val (client, transport) = timings(rest)
        return WorkerTiming(claimWaits, client, transport)
    }

    /** The jobs a worker takes. */
    @JvmStatic
    public fun accepts(value: JsonElement): List<JobFilter> = read("accepts", ListSerializer(JobFilter.serializer()), value)

    /** What a worker does its jobs with. */
    @JvmStatic
    public fun engine(value: JsonElement): Engine = read("engine", Engine.serializer(), value)

    /** The limits of a worker's engine. */
    @JvmStatic
    public fun limits(value: JsonElement): InferenceLimits = read("limits", InferenceLimits.serializer(), value)

    /** The job and the attempt an upload is made in, each where the case states it. */
    internal fun jobId(value: JsonElement): JobId = read("jobId", JobId.serializer(), value)

    internal fun attempt(value: JsonElement): JobAttempt = read("attempt", JobAttempt.serializer(), value)

    @JvmStatic
    public fun progress(value: JsonElement): JobProgress = read("progress", JobProgress.serializer(), value)

    @JvmStatic
    public fun cursors(value: JsonElement): Map<String, UnitCursor> = read("unitCursors", MapSerializer(String.serializer(), UnitCursor.serializer()), value)

    @JvmStatic
    public fun annotations(value: JsonElement): List<Annotation> = read("annotations", ListSerializer(Annotation.serializer()), value)

    @JvmStatic
    public fun markResult(value: JsonElement): MarkJobResult = read("result", serializer<MarkJobResult>(), value)

    @JvmStatic
    public fun yieldResult(value: JsonElement): YieldJobResult = read("result", serializer<YieldJobResult>(), value)

    @JvmStatic
    public fun failureClass(value: JsonElement): FailureClass = read("failureClass", FailureClass.serializer(), value)

    @JvmStatic
    public fun written(vitals: WorkerVitals): JsonElement = wire.encodeToJsonElement(WorkerVitals.serializer(), vitals)

    @JvmStatic
    public fun written(reply: JobReply): JsonElement = wire.encodeToJsonElement(JobReply.serializer(), reply)
}
