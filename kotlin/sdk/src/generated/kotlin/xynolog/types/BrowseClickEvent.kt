// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)
@file:OptIn(kotlinx.serialization.ExperimentalSerializationApi::class, kotlin.ExperimentalStdlibApi::class)

package xynolog.types

import kotlinx.serialization.Serializable
import kotlinx.serialization.json.JsonIgnoreUnknownKeys
import xynolog.Generated
import xynolog.identifiers.AnnotationId

/** An annotation was clicked — open it: the viewer selects its entry in the annotations panel and relays a focus signal to scroll to it. The annotation id is the whole address; it identifies exactly one annotation on exactly one resource, so no resource field is carried and none is needed to scope the event. Motivation is NOT on the wire either: the viewer derives it from the annotation the id names, so the wire states the fact once. A viewer that has not loaded that annotation finds nothing and does nothing. Emitted locally by every clickable annotation surface, and over the wire by a driver opening an annotation on another participant's screen. */
@Generated
@Serializable
@JsonIgnoreUnknownKeys
public data class BrowseClickEvent(
    @get:JvmExposeBoxed
    public val annotationId: AnnotationId,
    public val anchorRect: AnchorRect? = null,
) {
    /** How Java makes a `BrowseClickEvent`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val annotationId: AnnotationId,
    ) {
        private var anchorRect: AnchorRect? = null

        public fun anchorRect(anchorRect: AnchorRect?): Builder = apply { this.anchorRect = anchorRect }

        public fun build(): BrowseClickEvent = BrowseClickEvent(annotationId = annotationId, anchorRect = anchorRect)
    }

    public companion object {
        /** A builder of a `BrowseClickEvent` that states these, and what its setters add. */
        @JvmStatic
        @JvmExposeBoxed
        public fun builder(annotationId: AnnotationId): Builder = Builder(annotationId)
    }
}
