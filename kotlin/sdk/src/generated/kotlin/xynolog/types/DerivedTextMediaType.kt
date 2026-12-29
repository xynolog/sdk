// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import xynolog.Generated

/** A media type whose text is derived: not its bytes decoded, but read from them and added to the resource as an anchored text. Each type whose `textSource` in definitions/tables/media_types/registry.ml is `derived`, and no other. */
@Generated
@Serializable
public enum class DerivedTextMediaType(
    /** The value as the wire spells it. */
    public val value: String,
) {
    @SerialName("application/pdf")
    ApplicationPdf("application/pdf"),
}
