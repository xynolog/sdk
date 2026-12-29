@file:OptIn(kotlin.ExperimentalStdlibApi::class)

package xynolog.namespaces

import xynolog.bus.Operations
import xynolog.bus.Typed
import xynolog.channels.Channels
import xynolog.identifiers.JobId
import xynolog.identifiers.UserId
import xynolog.jobs.Claims
import xynolog.jobs.Roster
import xynolog.jobs.Worker
import xynolog.state.metadata
import xynolog.types.ClaimOptions
import xynolog.types.CompletedJobSettleCommand
import xynolog.types.Instrument
import xynolog.types.Job
import xynolog.types.JobAnnouncement
import xynolog.types.JobCancelRequest
import xynolog.types.JobCancelled
import xynolog.types.JobComplete
import xynolog.types.JobDescription
import xynolog.types.JobFailed
import xynolog.types.JobListRequest
import xynolog.types.JobListResponse
import xynolog.types.JobPending
import xynolog.types.JobReached
import xynolog.types.JobReply
import xynolog.types.JobResult
import xynolog.types.JobRunning
import xynolog.types.JobSettleCommand
import xynolog.types.JobStatusRequest
import xynolog.types.JobTakeCommand
import xynolog.types.JobTakeReply
import xynolog.types.JobWorkersOfAccount
import xynolog.types.JobWorkersRequest
import xynolog.types.ReleasedJobSettleCommand
import java.util.concurrent.CompletableFuture

/**
 * The attempt at `job` that is over last: 0 when none is. Whoever takes a job
 * says which they saw, so that one taken since is not taken twice. A job that
 * has ended says none, and is nobody's to take.
 */
private fun lastAttempt(job: Job): Long = when (job) {
    is JobPending -> job.lastAttempt
    is JobRunning -> job.lastAttempt
    is JobComplete, is JobFailed, is JobCancelled -> null
}?.attempt?.value ?: 0

/**
 * Jobs: what is announced of them, their status, the list of those the queue
 * has, asking for one, taking and ending one, who takes them, and a worker's
 * claiming of them. A call that changes a job sends the `instrument` it is
 * given, what it was done with, as it is given.
 */
public class JobNamespaceImpl internal constructor(private val links: Links) : JobNamespace {
    /** The client's workers, whose list the queue is told. */
    private val roster = Roster(links)

    /** Each change of a job from now on: the job as the queue has it after the change, or the id alone of one the queue has let go of. */
    override fun announce(): Typed<JobAnnouncement> = links.own.frames(Channels.JOB_ANNOUNCE, null)

    /** The job as the queue holds it now: which of `Job`'s members it is says its status. A `yield` job's params are given without their `context`. */
    override suspend fun status(jobId: JobId): Job = links.request(Operations.JOB_STATUS_REQUESTED, JobStatusRequest(jobId = jobId)).response

    /** `status`, for Java. */
    @JvmExposeBoxed
    override fun statusFuture(jobId: JobId): CompletableFuture<Job> = links.future { status(jobId) }

    /**
     * One page of the jobs the knowledge base's queue has, or of one
     * resource's, oldest first, the ended among them. A page begins `after` a
     * place, the `next` of the page before it. One with no `next` is the last.
     */
    override suspend fun list(page: JobListRequest): JobListResponse = links.request(Operations.JOB_LIST_REQUESTED, page).response

    /** `list`, for Java. */
    override fun listFuture(page: JobListRequest): CompletableFuture<JobListResponse> = links.future { list(page) }

    /** Ask for `job`, of `askedOf` alone where somebody is named, and follow it no further: the job as the queue has it. Asked twice, two jobs are. */
    override suspend fun create(job: JobDescription, askedOf: UserId?): Job = links.request(Operations.JOB_CREATE, creationOf(job, askedOf)).response

    /** `create`, for Java. */
    @JvmExposeBoxed
    override fun createFuture(job: JobDescription, askedOf: UserId?): CompletableFuture<Job> = links.future { create(job, askedOf) }

    /**
     * Take `job`, as the caller saw it: they hold it from then on, when the
     * answer is that it was accepted, with the context a resource is made from
     * and what an earlier attempt made. Whoever holds a job already takes it
     * again, and is answered the same.
     */
    override suspend fun take(job: Job, instrument: List<Instrument>?): JobTakeReply =
        links.request(Operations.JOB_TAKE, JobTakeCommand(jobId = job.metadata.id, lastAttempt = lastAttempt(job), instrument = instrument)).response

    /** `take`, for Java. */
    override fun takeFuture(job: Job, instrument: List<Instrument>?): CompletableFuture<JobTakeReply> = links.future { take(job, instrument) }

    /** Say that `job`, which the caller holds, is done, with its result where there is one to give. */
    override suspend fun complete(job: JobRunning, result: JobResult?, instrument: List<Instrument>?): JobReply =
        settle(CompletedJobSettleCommand(jobId = job.metadata.id, attempt = job.attempt, result = result, instrument = instrument))

    /** `complete`, for Java. */
    override fun completeFuture(job: JobRunning, result: JobResult?, instrument: List<Instrument>?): CompletableFuture<JobReply> =
        links.future { complete(job, result, instrument) }

    /** Give back `job`, which the caller holds, for somebody else to take, and say how far they came. It counts as no failure. */
    override suspend fun release(job: JobRunning, reached: JobReached?, instrument: List<Instrument>?): JobReply = settle(
        ReleasedJobSettleCommand(
            jobId = job.metadata.id,
            attempt = job.attempt,
            completedUnits = reached?.completedUnits,
            unitCursors = reached?.unitCursors,
            instrument = instrument,
        ),
    )

    /** `release`, for Java. */
    override fun releaseFuture(job: JobRunning, reached: JobReached?, instrument: List<Instrument>?): CompletableFuture<JobReply> =
        links.future { release(job, reached, instrument) }

    private suspend fun settle(end: JobSettleCommand): JobReply = links.request(Operations.JOB_SETTLE, end).response

    /** Ask for a job to be stopped. One nobody holds is cancelled at once; of one that runs its holder is told, who ends it. */
    override suspend fun cancel(jobId: JobId, instrument: List<Instrument>?): JobReply =
        links.request(Operations.JOB_CANCEL_REQUESTED, JobCancelRequest(jobId = jobId, instrument = instrument)).response

    /** `cancel`, for Java. */
    @JvmExposeBoxed
    override fun cancelFuture(jobId: JobId, instrument: List<Instrument>?): CompletableFuture<JobReply> = links.future { cancel(jobId, instrument) }

    /**
     * Who takes jobs here, by account: the workers each said last that it runs,
     * what each takes and with which engine, and when that was said. It does
     * not say that they are there now.
     */
    override suspend fun workers(): List<JobWorkersOfAccount> = links.request(Operations.JOB_WORKERS_REQUESTED, JobWorkersRequest).response.accounts

    /** `workers`, for Java. */
    override fun workersFuture(): CompletableFuture<List<JobWorkersOfAccount>> = links.future { workers() }

    /**
     * The claims of `worker`, of the jobs it takes: each job it comes to hold,
     * one at a time, and each claim it was refused
     * (protocol/contract/WORKER-CONTRACT.md). Nothing is claimed until they are
     * first read. The worker is the caller's: given to another client's claims
     * later, it brings the job it holds.
     *
     * A claim, a list of the client's workers and the end of an attempt each
     * wait `jobClaimTimeoutMs` for an answer; a held job silent for
     * `heldJobStallMs` is stalled, looked for every `heldJobStallCheckMs`; each
     * sending of a commit waits `markCommitTimeoutMs`, and one that failed
     * otherwise than by its time is followed by the next `markCommitAgainMs`
     * later; each client/timing.json's when `options` states none. The
     * transport's stream names `JOB_CLAIM_CHANNELS`, and, for a worker that
     * commits, `JOB_COMMIT_CHANNELS`.
     */
    override fun claim(worker: Worker, options: ClaimOptions?): Claims = Claims(roster, worker, options)
}
