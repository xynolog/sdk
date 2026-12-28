import Foundation

/// `value` as JSON text, each number written as protocol#153 rules: as ECMA-262's Number::toString
/// writes the double, which is RFC 8785's form (`3`, `0.000001`, `1e-7`, `1e+21`, and `0` for
/// negative zero). Every JSON the SDK writes, to the gateway, to storage or to a log, is written so.
public func wireJSON<Value: Encodable>(_ value: Value) throws -> Data {
  try numbersRuled(JSONEncoder().encode(value))
}

/// `encoded`, the JSON a JSONEncoder wrote, each number written as `numberText` writes it, and
/// everything else as it came, so the encoder's own formatting is kept.
func numbersRuled(_ encoded: Data) -> Data {
  let encoded = Array(encoded)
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

let numberBytes = Set("-+.eE0123456789".utf8)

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

/// `text` as JSON text, as JavaScript's JSON.stringify writes a string: `"`, `\`, and each control
/// character escaped, `\b`, `\t`, `\n`, `\f` and `\r` by name and the others as a lower-case
/// `\u00xx`, and every other character, `/`, DEL, U+2028 and all beyond ASCII among them, as it is.
func stringText(_ text: String) -> String {
  var escaped = "\""
  for point in text.unicodeScalars {
    switch point.value {
    case 8: escaped += "\\b"
    case 9: escaped += "\\t"
    case 10: escaped += "\\n"
    case 12: escaped += "\\f"
    case 13: escaped += "\\r"
    case 34: escaped += "\\\""
    case 92: escaped += "\\\\"
    case 0..<32: escaped += String(format: "\\u%04x", point.value)
    default: escaped.unicodeScalars.append(point)
    }
  }
  return escaped + "\""
}

/// The text a `number` member is written as: ECMA-262's Number::toString of `value`, as RFC 8785
/// writes a number (§ 3.2.2.3), in the fewest significant digits that read back as `value`.
func numberText(_ value: Double) -> String {
  precondition(value.isFinite, "JSON holds no \(value)")
  return laidOut(value) { digits, point in
    if -6 < point && point <= 21 { return withNoExponent(digits, point) }
    let fraction = digits.count > 1 ? "." + String(digits[1...]) : ""
    let shift = point - 1
    return String(digits[0]) + fraction + "e" + (shift < 0 ? "-" : "+") + String(shift.magnitude)
  }
}

/// `value`, which is finite, in the digits a payload writes it in, and never with an exponent: what a
/// fragment's `viewrect` holds, which has no form for one.
func decimalText(_ value: Double) -> String {
  laidOut(value, by: withNoExponent)
}

/// `value`, which is finite, as `layout` lays out the fewest digits d1…dk that read back as it and
/// the point that makes it 0.d1…dk × 10^point. Zero has none, and is `0`.
private func laidOut(_ value: Double, by layout: ([Character], Int) -> String) -> String {
  if value == 0 { return "0" }
  // Swift's description is the fewest digits that read back as the double, with a point, and an
  // exponent where it chooses one.
  let shortest = value.magnitude.description.split(separator: "e")
  let mantissa = shortest[0]
  guard let exponent = shortest.count == 2 ? Int(shortest[1]) : 0 else {
    preconditionFailure("\(value) is described with no exponent Swift reads")
  }
  var digits = Array(mantissa.filter { $0 != "." })
  let pointAt = mantissa.firstIndex(of: ".") ?? mantissa.endIndex
  var point = exponent + mantissa.distance(from: mantissa.startIndex, to: pointAt)
  while digits.first == "0" {
    digits.removeFirst()
    point -= 1
  }
  while digits.last == "0" { digits.removeLast() }
  return (value < 0 ? "-" : "") + layout(digits, point)
}

/// 0.d1…dk × 10^point as its digits, with zeros before them or after them as far as the point.
private func withNoExponent(_ digits: [Character], _ point: Int) -> String {
  if digits.count <= point {
    return String(digits) + String(repeating: "0", count: point - digits.count)
  }
  if 0 < point { return String(digits[..<point]) + "." + String(digits[point...]) }
  return "0." + String(repeating: "0", count: -point) + String(digits)
}
