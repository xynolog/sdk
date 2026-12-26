import Foundation

@testable import Xynolog

/// The file `file` of Protocol's printed tree laid at `root`, read as `Value`: a table as its
/// schema's model, a schema, a document or a case of the corpus as its JSON (ProtocolData).
func readPrinted<Value: Decodable>(_ root: URL, _ file: String) throws -> Value {
  do {
    return try readJSON(Value.self, from: Data(contentsOf: root.appendingPathComponent(file)))
  } catch {
    throw ProtocolDataFault(file: file, fault: "\(error)")
  }
}

/// What ProtocolData could not read of Protocol's printed tree: the file, or the $id, and why.
struct ProtocolDataFault: Error, CustomStringConvertible {
  let file: String
  let fault: String

  var description: String { "\(file): \(fault)" }
}
