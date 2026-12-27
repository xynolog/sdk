@file:OptIn(kotlin.ExperimentalStdlibApi::class)

package xynolog.namespaces

import xynolog.Delegation
import xynolog.bus.Operations
import xynolog.channels.Channels
import xynolog.identifiers.AnnotationId
import xynolog.identifiers.ConversationId
import xynolog.identifiers.ResourceId
import xynolog.identifiers.UserId
import xynolog.types.AnnotationSelector
import xynolog.types.CreateAnnotationRequest
import xynolog.types.Instrument
import xynolog.types.MarkAnnotationRequest
import xynolog.types.MarkArchiveCommand
import xynolog.types.MarkCreateOkResponse
import xynolog.types.MarkCreateRequest
import xynolog.types.MarkDeleteCommand
import xynolog.types.MarkJobDescription
import xynolog.types.MarkJobParams
import xynolog.types.MarkNameConversationCommand
import xynolog.types.MarkRequestedEvent
import xynolog.types.MarkSubmitEvent
import xynolog.types.MarkUnarchiveCommand
import xynolog.types.MarkUpdateEntityTypesCommand
import xynolog.types.Motivation
import xynolog.types.ResourceErrorEvent
import java.util.concurrent.CompletableFuture

/**
 * Annotations, a resource's own metadata, a conversation's name, and the
 * annotating of a resource delegated as a job. A call that records something
 * sends the `instrument` it is given, what it was done with, as it is given.
 */
public class MarkNamespaceImpl internal constructor(private val links: Links) : MarkNamespace {
    /** Create an annotation on the resource its target names: the annotation as the knowledge base made it. Its `instrument` goes beside it, never in it, and so does the job it is for, where it is for one. */
    override suspend fun annotation(input: MarkAnnotationRequest, instrument: List<Instrument>?): MarkCreateOkResponse =
        links.request(
            Operations.MARK_CREATE_REQUEST,
            MarkCreateRequest(
                resourceId = input.target.source,
                request = CreateAnnotationRequest(motivation = input.motivation, target = input.target, body = input.body),
                instrument = instrument,
                jobId = input.jobId,
                attempt = input.attempt,
            ),
        ).response

    /** `annotation`, for Java. */
    override fun annotationFuture(input: MarkAnnotationRequest, instrument: List<Instrument>?): CompletableFuture<MarkCreateOkResponse> =
        links.future { annotation(input, instrument) }

    /** Delete an annotation of a resource. */
    override suspend fun delete(resourceId: ResourceId, annotationId: AnnotationId, instrument: List<Instrument>?) {
        links.request(Operations.MARK_DELETE, MarkDeleteCommand(annotationId = annotationId, resourceId = resourceId, instrument = instrument))
    }

    /** `delete`, for Java. */
    @JvmExposeBoxed
    override fun deleteFuture(resourceId: ResourceId, annotationId: AnnotationId, instrument: List<Instrument>?): CompletableFuture<Unit> =
        links.future { delete(resourceId, annotationId, instrument) }

    /** Archive a resource. */
    override suspend fun archive(resourceId: ResourceId, instrument: List<Instrument>?) {
        links.request(Operations.MARK_ARCHIVE, MarkArchiveCommand(resourceId = resourceId, instrument = instrument))
    }

    /** `archive`, for Java. */
    @JvmExposeBoxed
    override fun archiveFuture(resourceId: ResourceId, instrument: List<Instrument>?): CompletableFuture<Unit> = links.future { archive(resourceId, instrument) }

    /** Bring an archived resource back. */
    override suspend fun unarchive(resourceId: ResourceId, instrument: List<Instrument>?) {
        links.request(Operations.MARK_UNARCHIVE, MarkUnarchiveCommand(resourceId = resourceId, instrument = instrument))
    }

    /** `unarchive`, for Java. */
    @JvmExposeBoxed
    override fun unarchiveFuture(resourceId: ResourceId, instrument: List<Instrument>?): CompletableFuture<Unit> = links.future { unarchive(resourceId, instrument) }

    /** Change a resource's entity types from `current` to `updated`. */
    override suspend fun updateEntityTypes(resourceId: ResourceId, current: List<String>, updated: List<String>, instrument: List<Instrument>?) {
        links.request(
            Operations.MARK_UPDATE_ENTITY_TYPES,
            MarkUpdateEntityTypesCommand(resourceId = resourceId, currentEntityTypes = current, updatedEntityTypes = updated, instrument = instrument),
        )
    }

    /** `updateEntityTypes`, for Java. */
    @JvmExposeBoxed
    override fun updateEntityTypesFuture(resourceId: ResourceId, current: List<String>, updated: List<String>, instrument: List<Instrument>?): CompletableFuture<Unit> =
        links.future { updateEntityTypes(resourceId, current, updated, instrument) }

    /** Name a conversation: its title from now on. The last name given it is its name. */
    override suspend fun nameConversation(conversationId: ConversationId, name: String, instrument: List<Instrument>?) {
        links.request(Operations.MARK_NAME_CONVERSATION, MarkNameConversationCommand(conversationId = conversationId, name = name, instrument = instrument))
    }

    /** `nameConversation`, for Java. */
    @JvmExposeBoxed
    override fun nameConversationFuture(conversationId: ConversationId, name: String, instrument: List<Instrument>?): CompletableFuture<Unit> =
        links.future { nameConversation(conversationId, name, instrument) }

    /**
     * Delegate the annotating of a resource, as a `mark` job, asked of
     * `askedOf` alone where somebody is named: the job at each change, and as
     * it ended. The result of one that is complete says how many annotations
     * it found, or is a decline. `params` is the job's parameters, one shape
     * for each motivation, and its `motivation` says which.
     */
    @JvmExposeBoxed
    override fun delegate(resourceId: ResourceId, params: MarkJobParams, askedOf: UserId?): Delegation =
        follow(links, MarkJobDescription(resourceId = resourceId, params = params), askedOf)

    /** Signal: an annotation of a span is asked for in this viewer. */
    @JvmExposeBoxed
    override fun request(source: ResourceId, selector: AnnotationSelector, motivation: Motivation): Unit =
        links.signal(Channels.MARK_REQUESTED, MarkRequestedEvent(source = source, selector = selector, motivation = motivation))

    /** Signal: an annotation is submitted in this viewer. */
    override fun submit(input: MarkSubmitEvent): Unit = links.signal(Channels.MARK_SUBMIT, input)

    /** Signal: a deletion failed, for this viewer to say. */
    override fun reportDeleteError(input: ResourceErrorEvent): Unit = links.signal(Channels.MARK_DELETE_ERROR, input)
}
