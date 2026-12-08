import Foundation

/// The table `file` of protocol/specs/src, its text `json`, read as its schema's model. A table its
/// model refuses is one the generator wrote wrong: it traps.
func readTable<Table: Decodable>(file: String, _ json: String) -> Table {
  do {
    return try readJSON(Table.self, from: Data(json.utf8))
  } catch {
    preconditionFailure("protocol/specs/src/\(file) is not its schema's model: \(error)")
  }
}

/// The file `file` of Protocol's printed tree laid at `root`, read as `Value`: a table as its
/// schema's model, a schema, a document or a case of the corpus as its JSON (ProtocolData).
func readTable<Value: Decodable>(_ root: URL, _ file: String) throws -> Value {
  do {
    return try readJSON(Value.self, from: Data(contentsOf: root.appendingPathComponent(file)))
  } catch {
    throw ProtocolDataFault(file: file, fault: "\(error)")
  }
}

/// What ProtocolData could not read of Protocol's printed tree: the file, or the $id, and why.
public struct ProtocolDataFault: Error, CustomStringConvertible {
  public let file: String
  public let fault: String

  public var description: String { "\(file): \(fault)" }
}
