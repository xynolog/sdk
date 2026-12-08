import Foundation
import Testing

@testable import Xynolog

/// A JSON value that is not of the shape a test reads it as.
enum ShapeFailure: Error {
  case shape(String)
}

extension JSONValue {
  var object: [String: JSONValue] {
    get throws {
      guard case .object(let value) = self else { throw ShapeFailure.shape("expected object") }
      return value
    }
  }
  var array: [JSONValue] {
    get throws {
      guard case .array(let value) = self else { throw ShapeFailure.shape("expected array") }
      return value
    }
  }
  var text: String {
    get throws {
      guard case .string(let value) = self else { throw ShapeFailure.shape("expected text") }
      return value
    }
  }
}
func required(_ object: [String: JSONValue], _ key: String) throws -> JSONValue {
  guard let value = object[key] else { throw ShapeFailure.shape("missing \(key)") }
  return value
}

func decoded<Value: Decodable>(_ type: Value.Type, _ value: JSONValue) throws -> Value {
  try JSONDecoder().decode(type, from: JSONEncoder().encode(value))
}
/// `value` as the model of `schema` reads it and writes it back, read again as JSON.
func writtenBack(_ schema: String, _ value: JSONValue) throws -> JSONValue {
  try JSONDecoder().decode(JSONValue.self, from: roundTripModel(schema, value))
}
func encoded<Value: Encodable>(_ value: Value) throws -> JSONValue {
  try JSONDecoder().decode(JSONValue.self, from: JSONEncoder().encode(value))
}
func expanded(_ value: JSONValue, fixtures: [String: JSONValue]) throws -> JSONValue {
  switch value {
  case .object(let object):
    if let name = object["$fixture"] {
      return try expanded(required(fixtures, name.text), fixtures: fixtures)
    }
    return .object(try object.mapValues { try expanded($0, fixtures: fixtures) })
  case .array(let values): return .array(try values.map { try expanded($0, fixtures: fixtures) })
  default: return value
  }
}
