@file:OptIn(kotlin.ExperimentalStdlibApi::class)

package xynolog.state

import kotlinx.coroutines.channels.Channel
import kotlinx.coroutines.coroutineScope
import kotlinx.coroutines.launch
import kotlinx.coroutines.withTimeoutOrNull
import xynolog.Delegation
import xynolog.StateUnit
import xynolog.Timings
import xynolog.XynologClient
import xynolog.bus.heard
import xynolog.channels.Channels
import xynolog.errors.BusRequestError
import xynolog.errors.DelegationFailure
import xynolog.errors.JobError
import xynolog.errors.TransportError
import xynolog.errors.XynologError
import xynolog.identifiers.JobId
import xynolog.identifiers.ResourceId
import xynolog.transport.Carried
import xynolog.transport.Heard
import xynolog.transport.Refused
import xynolog.transport.Variable
import xynolog.transport.Watched
import xynolog.types.AnnotationTarget
import xynolog.types.AssessingJobParams
import xynolog.types.CommentingJobParams
import xynolog.types.CreateAnnotationRequest
import xynolog.types.HighlightingJobParams
import xynolog.types.JobEvent
import xynolog.types.JobProgress
import xynolog.types.LinkingJobParams
import xynolog.types.MarkDelegateTimeoutEvent
import xynolog.types.MarkJobCompleteCommand
import xynolog.types.MarkJobParams
import xynolog.types.MarkSubmitEvent
import xynolog.types.Motivation
import xynolog.types.PendingAnnotation
import xynolog.types.ResourceErrorEvent
import xynolog.types.TaggingJobParams
import kotlin.time.Duration.Companion.milliseconds
import kotlin.time.TimeMark

/** The motivation a mark job's parameters are for. */
private fun motivationOf(params: MarkJobParams): Motivation = when (params) {
    is HighlightingJobParams -> Motivation.Highlighting
    is CommentingJobParams -> Motivation.Commenting
    is AssessingJobParams -> Motivation.Assessing
    is LinkingJobParams -> Motivation.Linking
    is TaggingJobParams -> Motivation.Tagging
}

/** What the reading of a delegated job gives its follower: an event, or the job's end, with the failure it ended on. */
private sealed interface Followed {
    class Event(val event: JobEvent<MarkJobCompleteCommand>) : Followed

    class Ended(val failure: DelegationFailure?) : Followed
}

/**
 * Marking, as one resource's state: the annotation being composed, and the
 * delegated job that is running.
 *
 * A selection (`client.mark.request`) becomes the annotation pending.
 * Submitting it (`client.mark.submit`) creates it, and it stops being pending
 * when the knowledge base says it is recorded; a creation that fails leaves it
 * pending and says `mark:create-error` on the client's own bus.
 * `cancelPending` drops it. A request and a submission are signals that name
 * the resource they are for, and a unit acts only on its own; a delegation, a
 * cancel and a dismissal are asked of the unit itself. So several units over
 * one client, one per open resource, do not answer for each other.
 *
 * `requestDelegate` starts the `mark` job of the parameters it is given, for
 * this unit's resource. The motivation those parameters state is held while it
 * runs, and its progress as it comes, with the motivation that progress is of.
 * A finished job's progress stays until it is dismissed or the next one
 * begins, and so does a cancelled one's: its commits stand. One that fails
 * clears it. Why a job ended without completing is held until the progress is
 * dismissed or the next job begins. The job's id is held from the queue's
 * answer to its creation to the job's end. A job that says nothing for
 * `Timings.DELEGATE_SILENCE_MS` has gone quiet, which is not over: the unit
 * says so once (`mark:delegate-timeout`) and keeps following it, so a
 * completion that comes later still ends it. A frame on the job's channels
 * that its follower refuses is not the job saying something: the silence goes
 * on being counted past it.
 */
public class MarkStateUnit @JvmExposeBoxed constructor(private val client: XynologClient, private val resourceId: ResourceId) : StateUnit {
    private val pending = Variable<PendingAnnotation?>(null)
    private val delegating = Variable<Motivation?>(null)
    private val progressing = Variable<JobProgress?>(null)
    private val progressingFor = Variable<Motivation?>(null)
    private val failing = Variable<DelegationFailure?>(null)
    private val job = Variable<JobId?>(null)
    private val tasks = Tasks(client.links.scope.coroutineContext)

    @Volatile
    private var closed = false

    /** The annotation being composed, or none. Its selector is what `client.mark.submit` takes. */
    public val pendingAnnotation: Watched<PendingAnnotation?> = pending.reading()

    /** The motivation of the delegated job that is running, or none. */
    public val delegatingMotivation: Watched<Motivation?> = delegating.reading()

    /** The progress of the delegated job that is running, or of the last one until it is dismissed. */
    public val progress: Watched<JobProgress?> = progressing.reading()

    /** The motivation of the run whose progress `progress` holds, until the progress is dismissed or cleared by a failure. */
    public val progressMotivation: Watched<Motivation?> = progressingFor.reading()

    /** Why the last delegated job ended without completing, until it is dismissed or the next job begins. */
    public val failure: Watched<DelegationFailure?> = failing.reading()

    /** The delegated job's id, from the queue's answer to its creation to its end: what `client.job.cancel` names. */
    public val jobId: Watched<JobId?> = job.reading()

    init {
        // One reader of every signal it hears, taken now, so what is said from here on is acted on in the order it was said.
        val heard = client.bus.framesAmong(listOf(Channels.MARK_REQUESTED.name, Channels.MARK_SUBMIT.name))
        tasks.run {
            heard.collect { heard(it) }
        }
    }

    /** Delegate the annotating of this unit's resource, as the `mark` job of `params`: what `client.mark.delegate` takes. */
    public fun requestDelegate(params: MarkJobParams) {
        if (closed) return
        val motivation = motivationOf(params)
        delegating.set(motivation)
        progressing.set(null)
        progressingFor.set(motivation)
        failing.set(null)
        job.set(null)
        val run = client.mark.delegate(resourceId, params)
        tasks.run { follow(run, motivation) }
    }

    /** Drop the annotation that is pending. */
    public fun cancelPending() {
        if (!closed) pending.set(null)
    }

    /** Clear the display of a delegated job: its progress, the motivation that progress is of, and why it ended. */
    public fun dismissProgress() {
        if (closed) return
        progressing.set(null)
        progressingFor.set(null)
        failing.set(null)
    }

    /** Act on what was heard. A frame refused, or one whose payload is not its channel's, is nobody's to act on. */
    private fun heard(carried: Carried) {
        when (carried.channel) {
            Channels.MARK_REQUESTED.name -> when (val request = heard(Channels.MARK_REQUESTED, carried)) {
                is Heard.Delivered -> if (request.frame.payload.source == resourceId) pending.set(PendingAnnotation(request.frame.payload.selector, request.frame.payload.motivation))
                is Refused -> Unit
            }
            Channels.MARK_SUBMIT.name -> when (val submission = heard(Channels.MARK_SUBMIT, carried)) {
                is Heard.Delivered -> if (submission.frame.payload.source == resourceId) tasks.run { create(submission.frame.payload) }
                is Refused -> Unit
            }
        }
    }

    /**
     * The annotation stops being pending here, when its own creation is
     * recorded, and not on any creation's reply: a reply does not say which
     * resource it was for, so another viewer's would drop this one's selection.
     */
    private suspend fun create(submission: MarkSubmitEvent) {
        val target = AnnotationTarget(source = resourceId, selector = submission.selector)
        try {
            client.mark.annotation(CreateAnnotationRequest(motivation = submission.motivation, target = target, body = submission.body))
        } catch (failure: XynologError) {
            client.bus.publish(Channels.MARK_CREATE_ERROR, ResourceErrorEvent(resourceId = resourceId, message = failure.message), null, null)
            return
        }
        pending.set(null)
    }

    private suspend fun follow(run: Delegation<MarkJobCompleteCommand>, motivation: Motivation) {
        // This job's id. At the job's end it is let go only while it is still the one held: a job delegated later replaces it.
        var created: JobId? = null
        // Whether the job's display stays once it has ended: a completed job's does, and a cancelled one's.
        var kept = false
        try {
            coroutineScope {
                // The job is read on a task of its own: a silence gives up waiting for its next event, never the reading,
                // since a delegation whose reader is cancelled is abandoned, and a quiet job is still followed.
                val heard = Channel<Followed>(Channel.UNLIMITED)
                launch {
                    val ended: DelegationFailure? = try {
                        run.collect { heard.send(Followed.Event(it)) }
                        null
                    } catch (failure: JobError) {
                        failure
                    } catch (failure: BusRequestError) {
                        failure
                    } catch (failure: TransportError) {
                        failure
                    }
                    heard.send(Followed.Ended(ended))
                }
                val clock = client.links.clock
                val silence = Timings.DELEGATE_SILENCE_MS.milliseconds
                // When the silence is to be said, by the client's clock, counted from the last thing the job said. It is
                // said once, and again only after the job has said something: none while it is not to be said again.
                var quietAt: TimeMark? = clock.markNow() + silence
                var ended: Followed.Ended? = null
                while (ended == null) {
                    val due = quietAt
                    val next = if (due != null) withTimeoutOrNull(-due.elapsedNow()) { heard.receive() } else heard.receive()
                    when (next) {
                        null -> {
                            quietAt = null
                            goneQuiet(motivation)
                        }
                        is Followed.Ended -> ended = next
                        is Followed.Event -> {
                            // A frame refused names no job: it is no word of this one, and the silence goes on being counted.
                            if (next.event !is JobEvent.Refused) quietAt = clock.markNow() + silence
                            when (val event = next.event) {
                                is JobEvent.Created -> {
                                    job.set(event.data.jobId)
                                    created = event.data.jobId
                                }
                                is JobEvent.Progress -> progressing.set(event.data)
                                // An attempt that will be tried again, a refused frame, which is no word of the job, or the
                                // completion, which the end follows.
                                is JobEvent.Failed, is JobEvent.Refused, is JobEvent.Complete -> Unit
                            }
                        }
                    }
                }
                // Why it ended is said before the end itself. A cancelled job's commits stand, and its display stays to say so.
                val failure = ended.failure
                if (failure != null) failing.set(failure)
                kept = failure == null || cancelled(failure)
            }
        } finally {
            // An error that is no follower's is thrown on, and the job is ended all the same, as one that failed is.
            if (!kept) {
                progressing.set(null)
                progressingFor.set(null)
            }
            delegating.set(null)
            if (created != null && job.value == created) job.set(null)
        }
    }

    /** The job is still running as far as anyone here knows, so its motivation stays; a display with no progress is given one. */
    private fun goneQuiet(motivation: Motivation) {
        if (progressing.value == null) progressing.set(JobProgress(percentage = 0.0))
        client.bus.publish(Channels.MARK_DELEGATE_TIMEOUT, MarkDelegateTimeoutEvent(resourceId = resourceId, motivation = motivation), null, null)
    }

    /** Stop marking: the job followed is abandoned, and every state ends. */
    override fun close() {
        closed = true
        tasks.stop()
        pending.end()
        delegating.end()
        progressing.end()
        progressingFor.end()
        failing.end()
        job.end()
    }
}
