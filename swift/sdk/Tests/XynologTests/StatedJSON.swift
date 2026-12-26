import Foundation

@testable import Xynolog

/// A JSON text's value with each number as its text states it, which a JSONValue does not keep: it
/// holds the double nearest a number, so `9007199254740993` reads as `9007199254740992`. A table
/// read so through its loader (`readPrinted`) gives a runner each whole number at its exact value.
indirect enum StatedJSON: Decodable, Equatable {
  case null
  case bool(Bool)
  /// A number: the value its digits state, and the double nearest it, which a JSONValue holds.
  case number(stated: Decimal, double: Double)
  case string(String)
  case array([StatedJSON])
  case object([String: StatedJSON])

  init(from decoder: any Decoder) throws {
    let value = try decoder.singleValueContainer()
    if value.decodeNil() {
      self = .null
    } else if let decoded = try? value.decode(Bool.self) {
      self = .bool(decoded)
    } else if let double = try? value.decode(Double.self) {
      self = .number(stated: try value.decode(Decimal.self), double: double)
    } else if let decoded = try? value.decode(String.self) {
      self = .string(decoded)
    } else if let decoded = try? value.decode([StatedJSON].self) {
      self = .array(decoded)
    } else {
      self = .object(try value.decode([String: StatedJSON].self))
    }
  }

  /// The member `name` of an object, nil when it has none.
  func member(_ name: String) throws -> StatedJSON? {
    guard case .object(let members) = self else { throw ShapeFailure.shape("expected object") }
    return members[name]
  }

  var items: [StatedJSON] {
    get throws {
      guard case .array(let items) = self else { throw ShapeFailure.shape("expected array") }
      return items
    }
  }

  /// The value as a JSONValue holds it, each number its double. A number whose double is whole and
  /// is not the number its text states (`9007199254740993`, `9.007199254740993e15`) is one a
  /// JSONValue cannot hold: it is refused, never taken as its double.
  func held() throws -> JSONValue {
    switch self {
    case .null: return .null
    case .bool(let flag): return .bool(flag)
    case .number(let stated, let double):
      guard double.rounded(.towardZero) == double else { return .number(double) }
      guard let whole = Int128(exactly: double), Decimal(string: String(whole)) == stated else {
        throw UnheldNumber(stated: stated, double: double)
      }
      return .number(double)
    case .string(let text): return .string(text)
    case .array(let items): return .array(try items.map { try $0.held() })
    case .object(let members): return .object(try members.mapValues { try $0.held() })
    }
  }
}

/// A number its text states that StatedJSON.held cannot show is its double, a whole number.
struct UnheldNumber: Error {
  let stated: Decimal
  let double: Double
}
