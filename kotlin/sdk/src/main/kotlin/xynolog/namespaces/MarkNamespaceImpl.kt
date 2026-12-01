@file:OptIn(kotlin.ExperimentalStdlibApi::class)

package xynolog.namespaces

import xynolog.Delegation
import xynolog.bus.Operations
import xynolog.channels.Channels
import xynolog.identifiers.AnnotationId
import xynolog.identifiers.ResourceId
import xynolog.types.AnnotationSelector
import xynolog.types.CreateAnnotationRequest
import xynolog.types.MarkArchiveCommand
import xynolog.types.MarkCreateOkResponse
import xynolog.types.MarkCreateRequest
import xynolog.types.MarkDeleteCommand
import xynolog.types.MarkJobCompleteCommand
import xynolog.types.MarkJobCreateCommand
import xynolog.types.MarkJobParams
import xynolog.types.MarkRequestedEvent
import xynolog.types.MarkSubmitEvent
import xynolog.types.MarkUnarchiveCommand
import xynolog.types.MarkUpdateEntityTypesCommand
import xynolog.types.Motivation
import xynolog.types.ResourceErrorEvent
import java.util.concurrent.CompletableFuture

/** Annotations, a resource's own metadata, and the annotating of a resource delegated as a job. */
public class MarkNamespaceImpl internal constructor(private val links: Links) : MarkNamespace {
    /** Create an annotation on the resource its target names: the annotation as the knowledge base made it. */
    override suspend fun annotation(input: CreateAnnotationRequest): MarkCreateOkResponse =
        links.request(Operations.MARK_CREATE_REQUEST, MarkCreateRequest(resourceId = input.target.source, request = input)).response

    /** `annotation`, for Java. */
    override fun annotationFuture(input: CreateAnnotationRequest): CompletableFuture<MarkCreateOkResponse> = links.future { annotation(input) }

    /** Delete an annotation of a resource. */
    override suspend fun delete(resourceId: ResourceId, annotationId: AnnotationId) {
        links.request(Operations.MARK_DELETE, MarkDeleteCommand(annotationId = annotationId, resourceId = resourceId))
    }

    /** `delete`, for Java. */
    @JvmExposeBoxed
    override fun deleteFuture(resourceId: ResourceId, annotationId: AnnotationId): CompletableFuture<Unit> = links.future { delete(resourceId, annotationId) }

    /** Archive a resource. */
    override suspend fun archive(resourceId: ResourceId) {
        links.request(Operations.MARK_ARCHIVE, MarkArchiveCommand(resourceId = resourceId))
    }

    /** `archive`, for Java. */
    @JvmExposeBoxed
    override fun archiveFuture(resourceId: ResourceId): CompletableFuture<Unit> = links.future { archive(resourceId) }

    /** Bring an archived resource back. */
    override suspend fun unarchive(resourceId: ResourceId) {
        links.request(Operations.MARK_UNARCHIVE, MarkUnarchiveCommand(resourceId = resourceId))
    }

    /** `unarchive`, for Java. */
    @JvmExposeBoxed
    override fun unarchiveFuture(resourceId: ResourceId): CompletableFuture<Unit> = links.future { unarchive(resourceId) }

    /** Change a resource's entity types from `current` to `updated`. */
    override suspend fun updateEntityTypes(resourceId: ResourceId, current: List<String>, updated: List<String>) {
        links.request(
            Operations.MARK_UPDATE_ENTITY_TYPES,
            MarkUpdateEntityTypesCommand(resourceId = resourceId, currentEntityTypes = current, updatedEntityTypes = updated),
        )
    }

    /** `updateEntityTypes`, for Java. */
    @JvmExposeBoxed
    override fun updateEntityTypesFuture(resourceId: ResourceId, current: List<String>, updated: List<String>): CompletableFuture<Unit> =
        links.future { updateEntityTypes(resourceId, current, updated) }

    /**
     * Delegate the annotating of a resource, as a `mark` job: its progress,
     * any attempt that will be tried again, and its completion. `params` is
     * the job's parameters, one shape for each motivation, and its
     * `motivation` says which.
     */
    @JvmExposeBoxed
    override fun delegate(resourceId: ResourceId, params: MarkJobParams): Delegation<MarkJobCompleteCommand> =
        follow(links, MarkJobCreateCommand(resourceId = resourceId, params = params), MarkJobCompleteCommand::class.java, resourceId, null)

    /** Signal: an annotation of a span is asked for in this viewer. */
    @JvmExposeBoxed
    override fun request(source: ResourceId, selector: AnnotationSelector, motivation: Motivation): Unit =
        links.signal(Channels.MARK_REQUESTED, MarkRequestedEvent(source = source, selector = selector, motivation = motivation))

    /** Signal: an annotation is submitted in this viewer. */
    override fun submit(input: MarkSubmitEvent): Unit = links.signal(Channels.MARK_SUBMIT, input)

    /** Signal: a deletion failed, for this viewer to say. */
    override fun reportDeleteError(input: ResourceErrorEvent): Unit = links.signal(Channels.MARK_DELETE_ERROR, input)
}
