import Foundation

/// `data`, a JSON text, read as `type`: a number whose text rounds to zero is that zero, whatever
/// its exponent, and a text that holds a number no double holds, past the greatest double, is
/// refused. Every JSON text the SDK reads, from the gateway, an issuer, storage, a token's claims
/// or its own tables, is read so, but a stream's line, which readStreamLine reads, since a number
/// no double holds there is the frame's fault.
public func readJSON<Value: Decodable>(_ type: Value.Type, from data: Data) throws -> Value {
  let numbers = JSONNumbers(data)
  if let way = numbers.pastDouble.first {
    throw DecodingError.dataCorrupted(
      DecodingError.Context(
        codingPath: [], debugDescription: "The number at \"\(way)\" is past the greatest double"))
  }
  return try JSONDecoder().decode(type, from: numbers.readable)
}

/// `data`, a stream's `data` line, read as a value: a number whose text rounds to zero is that
/// zero, whatever its exponent, and a number no double holds, past the greatest double, is the
/// frame's fault rather than the line's, so the line is read with it as `0` and the way to it kept.
/// nil for a line that is no JSON.
func readStreamLine(_ data: Data) -> StreamLine? {
  let numbers = JSONNumbers(data)
  guard let value = try? JSONDecoder().decode(JSONValue.self, from: numbers.readable) else {
    return nil
  }
  return StreamLine(value: value, pastDouble: numbers.pastDouble, readable: numbers.readable)
}

/// A stream's `data` line, as readStreamLine reads it.
struct StreamLine {
  /// The line as a value, each number in it past the greatest double as `0`.
  let value: JSONValue
  /// The way to each number past the greatest double, in the order the line holds them: the names
  /// of the members it is within, and its own, joined by dots, an array adding no step.
  let pastDouble: [String]
  fileprivate let readable: Data

  /// Whether a number past the greatest double is within the line's `member`.
  func pastDouble(within member: String) -> Bool {
    pastDouble.contains { $0 == member || $0.hasPrefix(member + ".") }
  }

  /// The line read as `type`, each number in it past the greatest double as `0`.
  func read<Value: Decodable>(_ type: Value.Type) throws -> Value {
    try JSONDecoder().decode(type, from: readable)
  }
}

/// The numbers of a JSON text, read from the text in the order it holds them, since what
/// JSONDecoder reads keeps neither: it refuses the whole text for a number whose text IEEE 754's
/// rounding takes past the greatest finite double, to an infinity, which no double holds (I-JSON,
/// RFC 7493 § 2.2), and for a number whose text rounds to zero, which a double holds as zero.
private struct JSONNumbers {
  /// The text as JSONDecoder reads it: each number that rounds to zero written as that zero, and
  /// each that rounds to an infinity written as `0`, a number still, so the text's own faults are
  /// those it states.
  let readable: Data
  /// The way to each number that rounds to an infinity, in the order the text holds them: the
  /// names of the members it is within, and its own, joined by dots, an array adding no step.
  let pastDouble: [String]

  init(_ data: Data) {
    let bytes = Array(data)
    var readable = Data(capacity: bytes.count)
    var pastDouble: [String] = []
    // What the scan is within, outermost first: an object, with the name of the member whose value
    // is read once its name is, or an array, which names none.
    var within: [String?] = []
    var lastText: Range<Int>?
    var at = 0
    while at < bytes.count {
      let start = at
      switch bytes[at] {
      case UInt8(ascii: "\""):
        at += 1
        while at < bytes.count, bytes[at] != UInt8(ascii: "\"") {
          at += bytes[at] == UInt8(ascii: "\\") ? 2 : 1
        }
        at = min(at + 1, bytes.count)
        lastText = start..<at
        readable.append(contentsOf: bytes[start..<at])
      case UInt8(ascii: "-"), UInt8(ascii: "0")...UInt8(ascii: "9"):
        while at < bytes.count, numberBytes.contains(bytes[at]) { at += 1 }
        let token = bytes[start..<at]
        if isNumber(token), let value = Double(String(decoding: token, as: UTF8.self)) {
          if !value.isFinite {
            pastDouble.append(within.compactMap { $0 }.joined(separator: "."))
            readable.append(contentsOf: "0".utf8)
          } else if value == 0 {
            readable.append(contentsOf: (value.sign == .minus ? "-0" : "0").utf8)
          } else {
            readable.append(contentsOf: token)
          }
        } else {
          readable.append(contentsOf: token)
        }
      default:
        switch bytes[at] {
        case UInt8(ascii: "{"), UInt8(ascii: "["): within.append(nil)
        case UInt8(ascii: "}"), UInt8(ascii: "]"): _ = within.popLast()
        case UInt8(ascii: ":"):
          if !within.isEmpty {
            within[within.count - 1] = lastText.flatMap {
              try? JSONDecoder().decode(String.self, from: Data(bytes[$0]))
            }
          }
        case UInt8(ascii: ","): if !within.isEmpty { within[within.count - 1] = nil }
        default: break
        }
        at += 1
        readable.append(bytes[start])
      }
    }
    self.readable = readable
    self.pastDouble = pastDouble
  }
}

/// Whether `token` is a number as JSON writes one (RFC 8259 § 6).
private func isNumber(_ token: ArraySlice<UInt8>) -> Bool {
  var rest = token
  func skip(_ byte: UInt8) -> Bool {
    guard rest.first == byte else { return false }
    rest = rest.dropFirst()
    return true
  }
  func digits() -> Int {
    let count = rest.prefix(while: { (UInt8(ascii: "0")...UInt8(ascii: "9")).contains($0) }).count
    rest = rest.dropFirst(count)
    return count
  }
  _ = skip(UInt8(ascii: "-"))
  if !skip(UInt8(ascii: "0")), digits() == 0 { return false }
  if skip(UInt8(ascii: ".")), digits() == 0 { return false }
  if skip(UInt8(ascii: "e")) || skip(UInt8(ascii: "E")) {
    _ = skip(UInt8(ascii: "+")) || skip(UInt8(ascii: "-"))
    if digits() == 0 { return false }
  }
  return rest.isEmpty
}
