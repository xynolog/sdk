package xynolog.jobs

import kotlinx.serialization.KSerializer
import xynolog.bus.UNDECODED
import xynolog.bus.readOf
import xynolog.bus.said
import xynolog.state.metadata
import xynolog.state.params
import xynolog.types.Job
import xynolog.types.JobParams
import xynolog.types.JobType
import xynolog.types.MarkJobParams
import xynolog.types.YieldJobRequest
import xynolog.types.wireJson

/** What a job was asked to do, told apart by its verb. */
public sealed interface JobRequest {
    /** A `mark` job's: what to mark, and how. */
    public data class Mark(public val params: MarkJobParams) : JobRequest

    /** A `yield` job's: a `GenerationJobRequest`, what resource to make, or an `AnchoredTextJobParams`, which file's text to read. */
    public data class Yield(public val params: YieldJobRequest) : JobRequest
}

/**
 * What `job` was asked to do, by its type.
 *
 * A job's `params` are what everybody is given of it: its resource, and what
 * was asked, whose schema the job's type says. This reads them as that
 * schema's, whoever asked for the job and however it stands. It reads the job
 * alone, so of a job that makes a resource it gives what was asked for without
 * the `context` it is made from, which only its holder is given.
 *
 * Throws `IllegalArgumentException`, naming the first fault, for a job whose
 * parameters are not its type's. The queue takes no such job.
 */
public fun jobDescription(job: Job): JobRequest = when (job.metadata.type) {
    JobType.Mark -> JobRequest.Mark(paramsAs(MarkJobParams.serializer(), JobType.Mark, job.params))
    JobType.Yield -> JobRequest.Yield(paramsAs(YieldJobRequest.serializer(), JobType.Yield, job.params))
}

/** What is thrown for a job's params that are not its job type's: its message says so, and names the first fault. */
internal class NotItsJobTypes(override val message: String) : IllegalArgumentException(message)

/** The params of a `jobType` job, read as the schema `serializer` reads, one of its type's. Throws `NotItsJobTypes` for others. */
internal fun <P> paramsAs(serializer: KSerializer<P>, jobType: JobType, params: JobParams): P {
    val asRead = readOf(serializer.descriptor, params.rest)
    val fault = asRead.fault ?: try {
        return wireJson.decodeFromJsonElement(serializer, asRead.value)
    } catch (_: IllegalArgumentException) {
        UNDECODED
    }
    val schema = serializer.descriptor.serialName.substringAfterLast('.')
    throw NotItsJobTypes("the params of a `${jobType.value}` job are not `$schema`'s: ${fault.said()}")
}
