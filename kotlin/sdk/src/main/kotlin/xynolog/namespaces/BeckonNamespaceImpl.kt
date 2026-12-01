@file:OptIn(kotlin.ExperimentalStdlibApi::class)

package xynolog.namespaces

import xynolog.channels.Channels
import xynolog.identifiers.AnnotationId
import xynolog.identifiers.ResourceId
import xynolog.types.BeckonFocusEvent
import xynolog.types.BeckonHoverEvent
import xynolog.types.BeckonSparkleEvent
import xynolog.types.BrowseClickEvent
import xynolog.types.BrowseResourceOpenEvent
import java.util.concurrent.CompletableFuture

/** Attention: driving the other participants' viewers, each drive answered by how many of them the gateway reached. */
public class BeckonNamespaceImpl internal constructor(private val links: Links) : BeckonNamespace {
    /** Draw the others' attention to an annotation of a resource, or, with none, to the resource as a whole. */
    override suspend fun attention(resourceId: ResourceId, annotationId: AnnotationId?): Long? =
        links.drive(Channels.BECKON_FOCUS, BeckonFocusEvent(annotationId = annotationId, resourceId = resourceId))

    /** `attention`, for Java. */
    @JvmExposeBoxed
    override fun attentionFuture(resourceId: ResourceId, annotationId: AnnotationId?): CompletableFuture<Long?> = links.future { attention(resourceId, annotationId) }

    /** Open an annotation in the others' viewers. */
    override suspend fun click(annotationId: AnnotationId): Long? = links.drive(Channels.BROWSE_CLICK, BrowseClickEvent(annotationId = annotationId))

    /** `click`, for Java. */
    @JvmExposeBoxed
    override fun clickFuture(annotationId: AnnotationId): CompletableFuture<Long?> = links.future { click(annotationId) }

    /** Open a resource in the others' viewers. */
    override suspend fun openResource(resourceId: ResourceId): Long? = links.drive(Channels.BROWSE_RESOURCE_OPEN, BrowseResourceOpenEvent(resourceId = resourceId))

    /** `openResource`, for Java. */
    @JvmExposeBoxed
    override fun openResourceFuture(resourceId: ResourceId): CompletableFuture<Long?> = links.future { openResource(resourceId) }

    /** Make an annotation sparkle in the others' viewers. */
    override suspend fun sparkleAll(annotationId: AnnotationId): Long? = links.drive(Channels.BECKON_SPARKLE, BeckonSparkleEvent(annotationId = annotationId))

    /** `sparkleAll`, for Java. */
    @JvmExposeBoxed
    override fun sparkleAllFuture(annotationId: AnnotationId): CompletableFuture<Long?> = links.future { sparkleAll(annotationId) }

    /** Signal: an annotation is hovered in this viewer, or none is. */
    @JvmExposeBoxed
    override fun hover(annotationId: AnnotationId?): Unit = links.signal(Channels.BECKON_HOVER, BeckonHoverEvent(annotationId = annotationId))

    /** Signal: an annotation sparkles in this viewer. */
    @JvmExposeBoxed
    override fun sparkle(annotationId: AnnotationId): Unit = links.signal(Channels.BECKON_SPARKLE, BeckonSparkleEvent(annotationId = annotationId))
}
