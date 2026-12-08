// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated

@Generated
@Serializable
public data class ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecided(
    /** What a value decides: the schema a table names for it. */
    public val decided: ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecidedDecided,
) : ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValue {
    /** How Java makes a `ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecided`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val decided: ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecidedDecided,
    ) {
        public fun build(): ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecided = ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecided(decided = decided)
    }

    public companion object {
        /** A builder of a `ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecided` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(decided: ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecidedDecided): Builder = Builder(decided)
    }
}
