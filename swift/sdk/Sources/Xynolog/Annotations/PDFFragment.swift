// A rectangle on a page of a PDF, written as a FragmentSelector and read from one. A rectangle is in
// PDF points from the bottom-left corner of its page, y growing upward. A selector's value has the
// parameters of RFC 3778, page and viewrect, and not its rectangle, which the RFC measures from the
// page's top left corner. How a value is written and read is Protocol's own rule:
// protocol/specs/src/annotations/pdf-fragment-cases.json holds it, for this and for every other SDK.

/// What the selector of a rectangle on a page of a PDF conforms to.
private let pdfFragments = "http://tools.ietf.org/rfc/rfc3778"

/// The pages a `PdfCoordinate` has.
private let pages = 1...9_007_199_254_740_991

/// A rectangle that ``pdfFragment(_:)`` writes no selector of, since no reader would find it on a page
/// of a PDF: its page is not one from 1 to 9007199254740991, or one of its numbers is not finite.
public struct InvalidRectangle: Error, Sendable, Equatable {
  public let rectangle: PdfCoordinate
}

/// The selector of a rectangle on a page of a PDF, for an annotation drawn there.
/// ``pdfRectangle(_:)`` reads it back as the same rectangle.
///
/// A rectangle that no reader would find throws ``InvalidRectangle``: one on a page below 1 or above
/// 9007199254740991, or with a number that is not finite.
public func pdfFragment(_ rectangle: PdfCoordinate) throws -> FragmentSelector {
  let viewrect = [rectangle.x, rectangle.y, rectangle.width, rectangle.height]
  guard pages.contains(rectangle.page), viewrect.allSatisfy(\.isFinite) else {
    throw InvalidRectangle(rectangle: rectangle)
  }
  let numbers = viewrect.map(decimalText).joined(separator: ",")
  return FragmentSelector(
    value: "page=\(rectangle.page)&viewrect=\(numbers)", conformsTo: pdfFragments)
}

/// Whether `text` is digits, `0` to `9` alone, and has one.
private func isDigits(_ text: Substring.UTF8View) -> Bool {
  let digits = UInt8(ascii: "0")...UInt8(ascii: "9")
  return !text.isEmpty && text.allSatisfy(digits.contains)
}

/// The number of a `viewrect` that `text` is: a minus sign or not, digits, and a point and digits or
/// not. Swift reads more than that as a number (`+1`, `1e2`, `0x10`, `inf`), and one past the
/// greatest double as an infinity: each is none.
private func viewrectNumber(_ text: Substring.UTF8View) -> Double? {
  let magnitude = text.first == UInt8(ascii: "-") ? text.dropFirst() : text
  let parts = magnitude.split(
    separator: UInt8(ascii: "."), maxSplits: 1, omittingEmptySubsequences: false)
  guard parts.allSatisfy(isDigits), let number = Double(Substring(text)), number.isFinite else {
    return nil
  }
  return number
}

/// The rectangle on a page of a PDF that a selector finds. It is nil where the selector finds none: a
/// recording's selector, or one whose value lacks a `page` or a `viewrect` or has one that is none.
/// What the selector conforms to is not read.
public func pdfRectangle(_ selector: FragmentSelector) -> PdfCoordinate? {
  // The value is taken byte by byte: a character of a String takes in the marks that follow it.
  let pieces = selector.value.utf8.split(separator: UInt8(ascii: "&"))
  func parameter(_ name: String) -> Substring.UTF8View? {
    let name = "\(name)=".utf8
    return pieces.first { $0.starts(with: name) }?.dropFirst(name.count)
  }
  guard let digits = parameter("page"), isDigits(digits), let page = Int(Substring(digits)),
    pages.contains(page), let viewrect = parameter("viewrect")
  else { return nil }
  let texts = viewrect.split(separator: UInt8(ascii: ","), omittingEmptySubsequences: false)
  let numbers = texts.compactMap(viewrectNumber)
  guard texts.count == 4, numbers.count == 4 else { return nil }
  return PdfCoordinate(
    page: page, x: numbers[0], y: numbers[1], width: numbers[2], height: numbers[3])
}
