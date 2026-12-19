// Generated from protocol/specs/src/client/fault-words.json; do not edit.
// Regenerate: make generate (codegen/lib/fault_words/swift.ml)
import Foundation

extension Fault {
  /// What every SDK says of the fault, in the words of protocol/specs/src/client/fault-words.json.
  public var said: String {
    switch reason {
    case .lacks: return ["it has no `", member, "`"].joined()
    case .malformed:
      return member.isEmpty ? "it is malformed" : ["its `", member, "` is malformed"].joined()
    }
  }
}
