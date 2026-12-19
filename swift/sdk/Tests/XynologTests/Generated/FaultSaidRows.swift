// Generated from protocol/specs/src/client/fault-words.json; do not edit.
// Regenerate: make generate (codegen/lib/fault_words/swift.ml)
import Xynolog

/// Each kind of fault, its member the placeholder the table writes for one, with what the table
/// says of it.
let faultSaidRows: [(Fault, String)] = [
  (Fault(member: "{member}", reason: .lacks), "it has no `{member}`"),
  (Fault(member: "{member}", reason: .malformed), "its `{member}` is malformed"),
  (Fault(member: "", reason: .malformed), "it is malformed"),
]
