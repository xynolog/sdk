// A span of a recording, written as a FragmentSelector, and the part of a recording read from one. A
// selector's value is a fragment of Media Fragments URI 1.0 (basic): a time, t, and a rectangle of a
// video's picture, xywh. How a value is written and read is Protocol's own rule:
// protocol/specs/src/annotations/media-fragment-cases.json holds it.

/// What the selector of a span of a recording conforms to.
private let mediaFragments = "http://www.w3.org/TR/media-frags/"

/// The greatest number of milliseconds, and of pixels, that a selector has.
private let greatest = 9_007_199_254_740_991

/// The part of a recording that a selector finds.
public struct MediaPart: Sendable, Hashable {
  /// The seconds into the recording at which the part starts, which is in it.
  public var start: Double
  /// The seconds into the recording at which the part ends, which is not in it; nil where the
  /// recording's end is its own.
  public var end: Double?
  /// The rectangle of a video's picture; nil for all of it.
  public var region: Region?

  /// A rectangle of a video's picture, from the picture's top left.
  public struct Region: Sendable, Hashable {
    /// What a rectangle's numbers count: the picture's pixels, or hundredths of its width and of its
    /// height.
    public enum Unit: String, Sendable, CaseIterable {
      case pixel
      case percent
    }
    public var unit: Unit
    public var x: Int
    public var y: Int
    public var width: Int
    public var height: Int
  }
}

/// A number of milliseconds in seconds, with no zero at the end of its fraction.
private func secondsText(_ milliseconds: Int) -> String {
  let (whole, left) = milliseconds.quotientAndRemainder(dividingBy: 1000)
  guard left > 0 else { return "\(whole)" }
  var fraction = String(1000 + left).dropFirst()
  while fraction.last == "0" { fraction.removeLast() }
  return "\(whole).\(fraction)"
}

/// The selector of a span of a recording, for an annotation of it: from `start` up to `end`, in
/// seconds, each rounded to the millisecond. ``mediaPart(_:)`` finds that span.
///
/// It is nil where there is no span to write: one that starts below 0, one whose start is not before
/// its end once both are rounded, or one that ends past 9007199254740991 milliseconds.
public func mediaFragment(start: Double, end: Double) -> FragmentSelector? {
  let first = (start * 1000).rounded()
  let last = (end * 1000).rounded()
  // A start a little below 0 rounds to 0, so it is held to 0 as it was given.
  guard start >= 0, first < last, last <= Double(greatest) else { return nil }
  return FragmentSelector(
    value: "t=\(secondsText(Int(first))),\(secondsText(Int(last)))", conformsTo: mediaFragments)
}

/// `text` with each `%` and the two hexadecimal digits after it replaced by the byte they stand for.
/// It is nil where a `%` has no two after it, or where the bytes are then no UTF-8.
private func percentDecoded(_ text: Substring.UTF8View) -> String? {
  var bytes: [UInt8] = []
  var rest = text
  while let byte = rest.popFirst() {
    guard byte == UInt8(ascii: "%") else {
      bytes.append(byte)
      continue
    }
    let digits = rest.prefix(2).compactMap { Character(Unicode.Scalar($0)).hexDigitValue }
    guard digits.count == 2 else { return nil }
    bytes.append(UInt8(digits[0] * 16 + digits[1]))
    rest = rest.dropFirst(2)
  }
  return String(validating: bytes, as: UTF8.self)
}

/// The seconds of a time: `s`, `mm:ss` or `h:mm:ss`, and after any of them a point and digits, a
/// point alone, or nothing. One too large to be a finite double is none.
private func timeOf(_ text: Substring.UTF8View) -> Double? {
  let parts = text.split(separator: UInt8(ascii: ":"), omittingEmptySubsequences: false)
  guard parts.count <= 3, let last = parts.last else { return nil }
  let seconds = last.split(
    separator: UInt8(ascii: "."), maxSplits: 1, omittingEmptySubsequences: false)
  let units = parts.dropLast() + seconds.prefix(1)
  guard units.allSatisfy(isDigits), seconds.dropFirst().allSatisfy({ $0.isEmpty || isDigits($0) })
  else { return nil }
  // Minutes, and the seconds after them, are two digits each, 00 to 59.
  if parts.count > 1 {
    guard units.suffix(2).allSatisfy({ $0.count == 2 && $0.lexicographicallyPrecedes("60".utf8) })
    else { return nil }
  }
  // A zero more gives a point alone the digit after it, and changes no fraction.
  let decimal = seconds.count == 2 ? "\(Substring(last))0" : "\(Substring(last))"
  var time = 0.0
  for unit in parts.dropLast().map({ "\(Substring($0))" }) + [decimal] {
    guard let number = Double(unit) else { return nil }
    time = time * 60 + number
  }
  return time.isFinite ? time : nil
}

/// The span a `t` is: a start, a start and an end, or an end whose start is 0. One whose start is not
/// before its end is none.
private func spanOf(_ text: Substring.UTF8View) -> MediaPart? {
  let normalPlayTime = "npt:".utf8
  let times = (text.starts(with: normalPlayTime) ? text.dropFirst(normalPlayTime.count) : text)
    .split(separator: UInt8(ascii: ","), omittingEmptySubsequences: false)
  switch times.count {
  case 1:
    guard let start = timeOf(times[0]) else { return nil }
    return MediaPart(start: start)
  case 2:
    guard let start = times[0].isEmpty ? 0 : timeOf(times[0]), let end = timeOf(times[1]),
      start < end
    else { return nil }
    return MediaPart(start: start, end: end)
  default: return nil
  }
}

/// The rectangle an `xywh` is, of pixels where it states no unit.
private func regionOf(_ text: Substring.UTF8View) -> MediaPart.Region? {
  let unit = MediaPart.Region.Unit.allCases.first { text.starts(with: "\($0.rawValue):".utf8) }
  let numbers = unit.map { text.dropFirst($0.rawValue.utf8.count + 1) } ?? text
  let texts = numbers.split(separator: UInt8(ascii: ","), omittingEmptySubsequences: false)
  let sides = texts.compactMap { isDigits($0) ? Int(Substring($0)) : nil }
  guard texts.count == 4, sides.count == 4, sides.allSatisfy({ $0 <= greatest }), sides[2] > 0,
    sides[3] > 0
  else { return nil }
  if unit == .percent {
    guard sides[0] + sides[2] <= 100, sides[1] + sides[3] <= 100 else { return nil }
  }
  return MediaPart.Region(
    unit: unit ?? .pixel, x: sides[0], y: sides[1], width: sides[2], height: sides[3])
}

/// The part of a recording that a selector finds: a span of it, a rectangle of its picture, or both.
/// It is nil where the selector finds none: a PDF's selector, or one whose value has no `t` and no
/// `xywh` that is one. What the selector conforms to is not read.
public func mediaPart(_ selector: FragmentSelector) -> MediaPart? {
  // The value is taken byte by byte: a character of a String takes in the marks that follow it.
  var span: MediaPart?
  var region: MediaPart.Region?
  for piece in selector.value.utf8.split(separator: UInt8(ascii: "&")) {
    guard let equals = piece.firstIndex(of: UInt8(ascii: "=")),
      let name = percentDecoded(piece[..<equals]),
      let value = percentDecoded(piece[piece.index(after: equals)...])
    else { continue }
    // The last of each that is one counts.
    switch name {
    case "t": span = spanOf(value[...].utf8) ?? span
    case "xywh": region = regionOf(value[...].utf8) ?? region
    default: continue
    }
  }
  guard span != nil || region != nil else { return nil }
  var part = span ?? MediaPart(start: 0)
  part.region = region
  return part
}
