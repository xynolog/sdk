@file:OptIn(kotlin.ExperimentalStdlibApi::class)

package xynolog.state

import xynolog.StateUnit
import xynolog.XynologClient
import xynolog.bus.heard
import xynolog.channels.Channels
import xynolog.errors.DelegationFailure
import xynolog.errors.XynologError
import xynolog.identifiers.ResourceId
import xynolog.identifiers.UserId
import xynolog.transport.Carried
import xynolog.transport.Heard
import xynolog.transport.Refused
import xynolog.transport.Variable
import xynolog.transport.Watched
import xynolog.types.AnnotationTarget
import xynolog.types.AssessingJobParams
import xynolog.types.CommentingJobParams
import xynolog.types.HighlightingJobParams
import xynolog.types.Job
import xynolog.types.LinkingJobParams
import xynolog.types.MarkAnnotationRequest
import xynolog.types.MarkJobParams
import xynolog.types.MarkSubmitEvent
import xynolog.types.Motivation
import xynolog.types.PendingAnnotation
import xynolog.types.ResourceErrorEvent
import xynolog.types.TaggingJobParams

/** The motivation a mark job's parameters are for. */
private fun motivationOf(params: MarkJobParams): Motivation = when (params) {
    is HighlightingJobParams -> Motivation.Highlighting
    is CommentingJobParams -> Motivation.Commenting
    is AssessingJobParams -> Motivation.Assessing
    is LinkingJobParams -> Motivation.Linking
    is TaggingJobParams -> Motivation.Tagging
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
 * `requestDelegate` asks for the `mark` job of the parameters it is given, for
 * this unit's resource. The motivation those parameters state is held until the
 * job ends. The job is held as the queue has it, from its creation, and stays
 * once it has ended, until it is dismissed (`dismissJob`) or the next is asked
 * for. Why it ended without completing is held with it.
 */
public class MarkStateUnit @JvmExposeBoxed constructor(private val client: XynologClient, private val resourceId: ResourceId) : StateUnit {
    private val pending = Variable<PendingAnnotation?>(null)
    private val tasks = Tasks(client.links.scope.coroutineContext)
    private val delegated = Delegated<Motivation?>(null, tasks)

    /** The annotation being composed, or none. Its selector is what `client.mark.submit` takes. */
    public val pendingAnnotation: Watched<PendingAnnotation?> = pending.reading()

    /** The motivation of the delegated job that is under way, or none. */
    public val delegatingMotivation: Watched<Motivation?> get() = delegated.underWay

    /** The job asked for last, as the queue has it and then as it ended. None before the queue has it, and once dismissed. */
    public val job: Watched<Job?> get() = delegated.job

    /**
     * Why the last job ended without completing: it failed or was cancelled, or
     * it could be followed no further. None while one is under way, after one
     * that completed, and once dismissed.
     */
    public val failure: Watched<DelegationFailure?> get() = delegated.failure

    init {
        // One reader of every signal it hears, taken now, so what is said from here on is acted on in the order it was said.
        val heard = client.bus.framesAmong(listOf(Channels.MARK_REQUESTED.name, Channels.MARK_SUBMIT.name))
        tasks.run {
            heard.collect { heard(it) }
        }
    }

    /** Delegate the annotating of this unit's resource, as the `mark` job of `params`: what `client.mark.delegate` takes. */
    @JvmOverloads
    @JvmExposeBoxed
    public fun requestDelegate(params: MarkJobParams, askedOf: UserId? = null): Unit =
        delegated.show(motivationOf(params), client.mark.delegate(resourceId, params, askedOf))

    /** Drop the annotation that is pending. */
    public fun cancelPending(): Unit = pending.set(null)

    /** Show the last job no more, nor why it ended. */
    public fun dismissJob(): Unit = delegated.dismiss()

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
            client.mark.annotation(MarkAnnotationRequest(motivation = submission.motivation, target = target, body = submission.body))
        } catch (failure: XynologError) {
            client.bus.publish(Channels.MARK_CREATE_ERROR, ResourceErrorEvent(resourceId = resourceId, message = failure.message), null, null)
            return
        }
        pending.set(null)
    }

    /** Stop marking: the job asked for last goes on, and every state ends. */
    override fun close() {
        tasks.stop()
        pending.end()
        delegated.end()
    }
}
