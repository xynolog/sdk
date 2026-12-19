// Generated from protocol/specs/src/client/fault-words.json; do not edit.
// Regenerate: make generate (codegen/lib/fault_words/kotlin.ml)

package xynolog.bus

import xynolog.types.Fault
import xynolog.types.FrameRefusalReason

/** Each kind of fault, its member the placeholder the table writes for one, with what the table says of it. */
internal val FAULT_SAID_ROWS: List<Pair<Fault, String>> = listOf(
    Fault("{member}", FrameRefusalReason.Lacks) to "it has no `{member}`",
    Fault("{member}", FrameRefusalReason.Malformed) to "its `{member}` is malformed",
    Fault("", FrameRefusalReason.Malformed) to "it is malformed",
)
