@file:OptIn(kotlin.ExperimentalStdlibApi::class)

package xynolog.namespaces

import xynolog.bus.Operations
import xynolog.channels.Channels
import xynolog.identifiers.AnnotationId
import xynolog.identifiers.ResourceId
import xynolog.types.BindBodyOperation
import xynolog.types.BindInitiateCommand
import xynolog.types.BindUpdateBodyCommand
import xynolog.types.Instrument
import xynolog.types.ResourceErrorEvent
import java.util.concurrent.CompletableFuture

/** Linking a reference to what it refers to. */
public class BindNamespaceImpl internal constructor(private val links: Links) : BindNamespace {
    /**
     * Change an annotation's body: it resolves when the change is recorded, and
     * fails with the failure the knowledge base answered. The `instrument` it is
     * given, what the change was made with, is sent as it is given.
     */
    override suspend fun body(resourceId: ResourceId, annotationId: AnnotationId, operations: List<BindBodyOperation>, instrument: List<Instrument>?) {
        links.request(
            Operations.BIND_UPDATE_BODY,
            BindUpdateBodyCommand(annotationId = annotationId, resourceId = resourceId, operations = operations, instrument = instrument),
        )
    }

    /** `body`, for Java. */
    @JvmExposeBoxed
    override fun bodyFuture(resourceId: ResourceId, annotationId: AnnotationId, operations: List<BindBodyOperation>, instrument: List<Instrument>?): CompletableFuture<Unit> =
        links.future { body(resourceId, annotationId, operations, instrument) }

    /** Signal: a binding is begun in this viewer. */
    override fun initiate(input: BindInitiateCommand): Unit = links.signal(Channels.BIND_INITIATE, input)

    /** Signal: a body change failed, for this viewer to say. */
    override fun reportBodyError(input: ResourceErrorEvent): Unit = links.signal(Channels.BIND_BODY_ERROR, input)
}
