package xynolog.state

import xynolog.Delegation
import xynolog.StateUnit
import xynolog.XynologClient
import xynolog.errors.BusRequestError
import xynolog.errors.DelegationFailure
import xynolog.errors.JobError
import xynolog.errors.TransportError
import xynolog.identifiers.JobId
import xynolog.transport.Variable
import xynolog.transport.Watched
import xynolog.types.GenerationJobParams
import xynolog.types.JobEvent
import xynolog.types.JobProgress
import xynolog.types.YieldJobCompleteCommand
import xynolog.types.YieldJobDone

/**
 * Generation, as state: whether a resource is being generated, the job's id
 * and progress, and what the finished run produced. The display it feeds
 * stays once the run is over: the progress and the outcome are there until
 * they are dismissed, or until the next run begins. A cancelled run's progress
 * stays too, though it made nothing. A run that fails, or stalls, clears its
 * progress and is no longer generating. Why a run ended without a result is
 * held with the rest. A stall is said nowhere else. `locale` is the language
 * a generation is written in when its request states none: BCP 47.
 */
public class YieldStateUnit(private val client: XynologClient, private val locale: String) : StateUnit {
    private val generating = Variable(false)
    private val progressing = Variable<JobProgress?>(null)
    private val produced = Variable<YieldJobDone?>(null)
    private val failing = Variable<DelegationFailure?>(null)
    private val job = Variable<JobId?>(null)
    private val tasks = Tasks(client.links.scope.coroutineContext)

    @Volatile
    private var closed = false

    /** Whether a run is under way: from its first progress to its end. */
    public val isGenerating: Watched<Boolean> = generating.reading()

    /** The progress of the run under way, or of the last one until it is dismissed. */
    public val progress: Watched<JobProgress?> = progressing.reading()

    /** What the last finished run produced; none while one runs, and none once dismissed. */
    public val outcome: Watched<YieldJobDone?> = produced.reading()

    /** Why the last run ended without a result: it failed, stalled or was cancelled. None while one runs, after one that completed, and once dismissed. */
    public val failure: Watched<DelegationFailure?> = failing.reading()

    /** The generation job's id, from the queue's answer to its creation to its end: what `client.job.cancel` names. */
    public val jobId: Watched<JobId?> = job.reading()

    /** Generate a resource from a gathered context, as `client.yield.delegate` does. It is written in this unit's locale when `params` states no language. */
    @JvmOverloads
    public fun generate(params: GenerationJobParams, stallDeadlineMs: Long? = null) {
        if (closed) return
        progressing.set(null)
        produced.set(null)
        failing.set(null)
        job.set(null)
        val written = if (params.language.isNullOrEmpty()) params.copy(language = locale) else params
        val run = client.yield.delegate(written, stallDeadlineMs)
        tasks.run { follow(run) }
    }

    /** Clear the display of a run: its progress, its outcome and why it failed. */
    public fun dismissProgress() {
        if (closed) return
        progressing.set(null)
        produced.set(null)
        failing.set(null)
    }

    private suspend fun follow(run: Delegation<YieldJobCompleteCommand>) {
        // This job's id. At the job's end it is let go only while it is still the one held: a run begun later replaces it.
        var created: JobId? = null
        // Whether the run's progress stays once it has ended: a completed run's does, and a cancelled one's.
        var kept = false
        try {
            run.collect { event ->
                when (event) {
                    is JobEvent.Created -> {
                        job.set(event.data.jobId)
                        created = event.data.jobId
                    }
                    is JobEvent.Progress -> {
                        progressing.set(event.data)
                        generating.set(true)
                    }
                    is JobEvent.Complete -> (event.data.result as? YieldJobDone)?.let(produced::set)
                    // An attempt that failed and will be tried again, or a refused frame, which is no word of the job:
                    // the run is not over.
                    is JobEvent.Failed, is JobEvent.Refused -> Unit
                }
            }
            kept = true
        } catch (failure: JobError) {
            kept = failed(failure)
        } catch (failure: BusRequestError) {
            kept = failed(failure)
        } catch (failure: TransportError) {
            kept = failed(failure)
        } finally {
            // An error that is no follower's is thrown on, and the run is ended all the same, as one that failed is.
            if (!kept) progressing.set(null)
            generating.set(false)
            if (created != null && job.value == created) job.set(null)
        }
    }

    /** Why the run ended is said before the end itself. Whether its progress stays: a cancelled run's does. */
    private fun failed(failure: DelegationFailure): Boolean {
        failing.set(failure)
        return cancelled(failure)
    }

    /** Stop following: the run under way is abandoned, and every state ends. */
    override fun close() {
        closed = true
        tasks.stop()
        generating.end()
        progressing.end()
        produced.end()
        failing.end()
        job.end()
    }
}
