@file:OptIn(kotlin.ExperimentalStdlibApi::class)

package xynolog.namespaces

import kotlinx.coroutines.delay
import kotlinx.coroutines.withTimeoutOrNull
import xynolog.Timings
import xynolog.bus.Operations
import xynolog.bus.Typed
import xynolog.channels.Channels
import xynolog.errors.BusRequestError
import xynolog.errors.BusRequestErrorCode
import xynolog.identifiers.JobId
import xynolog.jobs.Claims
import xynolog.types.ClaimOptions
import xynolog.types.Job
import xynolog.types.JobAnnouncement
import xynolog.types.JobCancelRequest
import xynolog.types.JobCancelled
import xynolog.types.JobComplete
import xynolog.types.JobCompleteCommand
import xynolog.types.JobConclusion
import xynolog.types.JobFailCommand
import xynolog.types.JobFailed
import xynolog.types.JobListRequest
import xynolog.types.JobListResponse
import xynolog.types.JobPending
import xynolog.types.JobPollOptions
import xynolog.types.JobQueuedEvent
import xynolog.types.JobReportProgressCommand
import xynolog.types.JobRunning
import xynolog.types.JobStatusRequest
import java.util.concurrent.CompletableFuture
import java.util.function.Consumer

/** Jobs: their lifecycle, their status, the list of those the queue has, their cancellation, and a worker's claiming of them. */
public class JobNamespaceImpl internal constructor(private val links: Links) : JobNamespace {
    /** The jobs queued from now on, as this client hears of them. */
    override fun queued(): Typed<JobQueuedEvent> = links.own.frames(Channels.JOB_QUEUED, null)

    /** Each job's progress from now on. */
    override fun progress(): Typed<JobReportProgressCommand> = links.own.frames(Channels.JOB_REPORT_PROGRESS, null)

    /** Each job that completes from now on. */
    override fun complete(): Typed<JobCompleteCommand> = links.own.frames(Channels.JOB_COMPLETE, null)

    /** Each job that fails from now on. */
    override fun fail(): Typed<JobFailCommand> = links.own.frames(Channels.JOB_FAIL, null)

    /** Each job the dispatcher concludes itself from now on: a cancellation, or the conclusion of a job whose worker went silent, as its type says. */
    override fun conclude(): Typed<JobConclusion> = links.own.frames(Channels.JOB_CONCLUDE, null)

    /** Each change of a job from now on: the job as the queue has it after the change, or the id alone of one the queue has let go of. */
    override fun announce(): Typed<JobAnnouncement> = links.own.frames(Channels.JOB_ANNOUNCE, null)

    /**
     * A worker's claims of the jobs `options.accepts` takes: each job it comes
     * to hold, one at a time, and each claim it was refused
     * (protocol/contract/WORKER-CONTRACT.md). Nothing is claimed until they
     * are first read. A claim waits `jobClaimTimeoutMs` for its answer; a held
     * job silent for `heldJobStallMs` is stalled, looked for every
     * `heldJobStallCheckMs`; each sending of a commit waits
     * `markCommitTimeoutMs`, and one that failed otherwise than by its time is
     * followed by the next `markCommitAgainMs` later; each client/timing.json's
     * when `options` states none. The transport's stream names the replies of
     * `job:claim`, `job:queued` and `job:cancel-requested`, and, for a worker
     * that commits, the replies of `mark:commit`.
     */
    override fun claim(options: ClaimOptions): Claims = Claims(links.transport, links.wire, options, links.scope, links.clock)

    /** The job as the queue holds it now: which of `Job`'s members it is says its status. */
    override suspend fun status(jobId: JobId): Job = links.request(Operations.JOB_STATUS_REQUESTED, JobStatusRequest(jobId = jobId)).response

    /** `status`, for Java. */
    @JvmExposeBoxed
    override fun statusFuture(jobId: JobId): CompletableFuture<Job> = links.future { status(jobId) }

    /**
     * Ask a job's status every `everyMs` (`jobPollMs` when `options` states
     * none) until it has ended: the job as it ended. One that has not ended
     * `withinMs` (`jobPollTimeoutMs`) from the first ask, the asks and the
     * waits between them included, fails as a timeout at that moment: the last
     * wait is cut short there, and an ask still unanswered then is given up.
     * `onStatus` is given the job of each answer.
     */
    override suspend fun pollUntilComplete(
        jobId: JobId,
        options: JobPollOptions?,
        onStatus: ((Job) -> Unit)?,
    ): Job {
        val everyMs = options?.everyMs ?: Timings.JOB_POLL_MS
        val withinMs = options?.withinMs ?: Timings.JOB_POLL_TIMEOUT_MS
        val began = links.clock.markNow()
        fun left(): Long = withinMs - began.elapsedNow().inWholeMilliseconds
        while (true) {
            val answered = withTimeoutOrNull(left()) { status(jobId) } ?: throw BusRequestError(BusRequestErrorCode.Timeout, "Job polling timeout after ${withinMs}ms")
            onStatus?.invoke(answered)
            when (answered) {
                is JobComplete, is JobFailed, is JobCancelled -> return answered
                is JobPending, is JobRunning -> delay(minOf(everyMs, left()))
            }
        }
    }

    /** `pollUntilComplete`, for Java. */
    @JvmExposeBoxed
    override fun pollUntilCompleteFuture(
        jobId: JobId,
        options: JobPollOptions?,
        onStatus: Consumer<Job>?,
    ): CompletableFuture<Job> =
        links.future { pollUntilComplete(jobId, options, onStatus?.let { told -> { told.accept(it) } }) }

    /**
     * One page of the jobs the knowledge base's queue has, or of one
     * resource's, oldest first, the ended among them. A page begins `after` a
     * place, the `next` of the page before it. One with no `next` is the last.
     */
    override suspend fun list(page: JobListRequest): JobListResponse = links.request(Operations.JOB_LIST_REQUESTED, page).response

    /** `list`, for Java. */
    override fun listFuture(page: JobListRequest): CompletableFuture<JobListResponse> = links.future { list(page) }

    /**
     * Cancel a job. A pending job is cancelled outright; a running one is left
     * to its worker, so true means accepted, not stopped. False is a job the
     * queue does not know, or one already over.
     */
    override suspend fun cancel(jobId: JobId): Boolean = links.request(Operations.JOB_CANCEL_REQUESTED, JobCancelRequest(jobId = jobId)).response.cancelled

    /** `cancel`, for Java. */
    @JvmExposeBoxed
    override fun cancelFuture(jobId: JobId): CompletableFuture<Boolean> = links.future { cancel(jobId) }
}
