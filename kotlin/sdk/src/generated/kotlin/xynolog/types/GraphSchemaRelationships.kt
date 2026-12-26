// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated

/** Each kind of relationship the graph holds. */
@Generated
@Serializable
public data class GraphSchemaRelationships(
    /** A kind of relationship: its type, the kind of node it goes from and the kind it goes to, and what it says. */
    public val belongsTo: GraphSchemaRelationshipsBelongsTo,
    /** A kind of relationship: its type, the kind of node it goes from and the kind it goes to, and what it says. */
    public val references: GraphSchemaRelationshipsBelongsTo,
    /** A kind of relationship: its type, the kind of node it goes from and the kind it goes to, and what it says. */
    public val taggedAs: GraphSchemaRelationshipsBelongsTo,
    /** A kind of relationship: its type, the kind of node it goes from and the kind it goes to, and what it says. */
    public val partOf: GraphSchemaRelationshipsBelongsTo,
    /** A kind of relationship: its type, the kind of node it goes from and the kind it goes to, and what it says. */
    public val comesAfter: GraphSchemaRelationshipsBelongsTo,
    /** A kind of relationship: its type, the kind of node it goes from and the kind it goes to, and what it says. */
    public val hasMessage: GraphSchemaRelationshipsBelongsTo,
    /** A kind of relationship: its type, the kind of node it goes from and the kind it goes to, and what it says. */
    public val wasGiven: GraphSchemaRelationshipsBelongsTo,
) {
    /** How Java makes a `GraphSchemaRelationships`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val belongsTo: GraphSchemaRelationshipsBelongsTo,
        private val references: GraphSchemaRelationshipsBelongsTo,
        private val taggedAs: GraphSchemaRelationshipsBelongsTo,
        private val partOf: GraphSchemaRelationshipsBelongsTo,
        private val comesAfter: GraphSchemaRelationshipsBelongsTo,
        private val hasMessage: GraphSchemaRelationshipsBelongsTo,
        private val wasGiven: GraphSchemaRelationshipsBelongsTo,
    ) {
        public fun build(): GraphSchemaRelationships = GraphSchemaRelationships(belongsTo = belongsTo, references = references, taggedAs = taggedAs, partOf = partOf, comesAfter = comesAfter, hasMessage = hasMessage, wasGiven = wasGiven)
    }

    public companion object {
        /** A builder of a `GraphSchemaRelationships` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(belongsTo: GraphSchemaRelationshipsBelongsTo, references: GraphSchemaRelationshipsBelongsTo, taggedAs: GraphSchemaRelationshipsBelongsTo, partOf: GraphSchemaRelationshipsBelongsTo, comesAfter: GraphSchemaRelationshipsBelongsTo, hasMessage: GraphSchemaRelationshipsBelongsTo, wasGiven: GraphSchemaRelationshipsBelongsTo): Builder = Builder(belongsTo, references, taggedAs, partOf, comesAfter, hasMessage, wasGiven)
    }
}
