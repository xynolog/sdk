// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated

@Generated
@Serializable
public data class ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecidedDecidedByByParameter(
    /** Another parameter of the function, whose value names a channel or an operation of definitions/tables/bus/registry.ml: the schema is what the registry states the channel, or the operation's request or result, carries. */
    public val parameter: String,
) : ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecidedDecidedBy {
    /** How Java makes a `ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecidedDecidedByByParameter`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val parameter: String,
    ) {
        public fun build(): ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecidedDecidedByByParameter = ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecidedDecidedByByParameter(parameter = parameter)
    }

    public companion object {
        /** A builder of a `ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecidedDecidedByByParameter` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(parameter: String): Builder = Builder(parameter)
    }
}
