import Foundation

/// `value` as the SDK writes it to the gateway: JSON, each number written as `numberText` writes
/// it.
func wireJSON<Value: Encodable>(_ value: Value) throws -> Data {
  let encoded = Array(try JSONEncoder().encode(value))
  var written = Data(capacity: encoded.count)
  var at = 0
  while at < encoded.count {
    let start = at
    switch encoded[at] {
    case UInt8(ascii: "\""):
      at += 1
      while encoded[at] != UInt8(ascii: "\"") {
        at += encoded[at] == UInt8(ascii: "\\") ? 2 : 1
      }
      at += 1
      written.append(contentsOf: encoded[start..<at])
    case UInt8(ascii: "-"), UInt8(ascii: "0")...UInt8(ascii: "9"):
      while at < encoded.count, numberBytes.contains(encoded[at]) { at += 1 }
      written.append(contentsOf: Data(numberToken(encoded[start..<at]).utf8))
    default:
      at += 1
      written.append(encoded[start])
    }
  }
  return written
}

private let numberBytes = Set("-+.eE0123456789".utf8)

/// A number JSONEncoder wrote, written as `numberText` writes it. Digits alone are written as they
/// came: an integer's, which `integer` members are written as, or a whole double's, which
/// JSONEncoder writes in the shortest digits that read back as it, as `numberText` does. Any other
/// number, `-0` among them, is a double's.
private func numberToken(_ token: ArraySlice<UInt8>) -> String {
  let text = String(decoding: token, as: UTF8.self)
  let digits = text.utf8.dropFirst(text.hasPrefix("-") ? 1 : 0)
  if text != "-0", digits.allSatisfy({ (UInt8(ascii: "0")...UInt8(ascii: "9")).contains($0) }) {
    return text
  }
  guard let value = Double(text) else {
    preconditionFailure("JSONEncoder wrote \(text) as a number")
  }
  return numberText(value)
}

/// The text a `number` member is written as: ECMA-262's Number::toString of `value`, as RFC 8785
/// writes a number (§ 3.2.2.3), in the fewest significant digits that read back as `value`.
func numberText(_ value: Double) -> String {
  precondition(value.isFinite, "JSON holds no \(value)")
  if value == 0 { return "0" }
  // Swift's description is the fewest digits that read back as the double, with a point, and an
  // exponent where it chooses one.
  let shortest = value.magnitude.description.split(separator: "e")
  let mantissa = shortest[0]
  guard let exponent = shortest.count == 2 ? Int(shortest[1]) : 0 else {
    preconditionFailure("\(value) is described with no exponent Swift reads")
  }
  var digits = Array(mantissa.filter { $0 != "." })
  // The value is 0.d1…dk × 10^point.
  let pointAt = mantissa.firstIndex(of: ".") ?? mantissa.endIndex
  var point = exponent + mantissa.distance(from: mantissa.startIndex, to: pointAt)
  while digits.first == "0" {
    digits.removeFirst()
    point -= 1
  }
  while digits.last == "0" { digits.removeLast() }
  let count = digits.count
  let text: String
  if count <= point && point <= 21 {
    text = String(digits) + String(repeating: "0", count: point - count)
  } else if 0 < point && point <= 21 {
    text = String(digits[..<point]) + "." + String(digits[point...])
  } else if -6 < point && point <= 0 {
    text = "0." + String(repeating: "0", count: -point) + String(digits)
  } else {
    let fraction = count > 1 ? "." + String(digits[1...]) : ""
    let shift = point - 1
    text = String(digits[0]) + fraction + "e" + (shift < 0 ? "-" : "+") + String(shift.magnitude)
  }
  return value < 0 ? "-" + text : text
}
