// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated

@Generated
@Serializable
public data class ClientOptionDefaultsDefaultsItemSchemaDecidedDecidedByByMember(
    /** A member beside the function, whose value is of an enum: the schema is what the function's `takes` names for it. */
    public val member: String,
) : ClientOptionDefaultsDefaultsItemSchemaDecidedDecidedBy {
    /** How Java makes a `ClientOptionDefaultsDefaultsItemSchemaDecidedDecidedByByMember`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val member: String,
    ) {
        public fun build(): ClientOptionDefaultsDefaultsItemSchemaDecidedDecidedByByMember = ClientOptionDefaultsDefaultsItemSchemaDecidedDecidedByByMember(member = member)
    }

    public companion object {
        /** A builder of a `ClientOptionDefaultsDefaultsItemSchemaDecidedDecidedByByMember` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(member: String): Builder = Builder(member)
    }
}
