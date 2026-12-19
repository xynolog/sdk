// Generated from protocol/specs/src/client/fault-words.json; do not edit.
// Regenerate: make generate (codegen/lib/fault_words/kotlin.ml)

package xynolog.bus

import xynolog.types.Fault
import xynolog.types.FrameRefusalReason

/** What every SDK says of the fault, in the words of protocol/specs/src/client/fault-words.json. */
internal fun Fault.said(): String = when (reason) {
    FrameRefusalReason.Lacks -> "it has no `" + member + "`"
    FrameRefusalReason.Malformed -> if (member.isEmpty()) "it is malformed" else "its `" + member + "` is malformed"
}
