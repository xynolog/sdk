import Testing
import XynologProtocolData

@testable import Xynolog

// A rectangle on a page of a PDF as a FragmentSelector and back, held to
// protocol/specs/src/annotations/pdf-fragment-cases.json: the table every SDK's pair runs. No JSON
// text is a NaN or an infinity, so what the writer does with one is held here, with a negative zero
// and the round trip.

/// A rectangle around a line of text.
private let aLine = PdfCoordinate(page: 1, x: 72, y: 700, width: 240, height: 12)

/// A rectangle as the table states one.
private func rectangle(
  _ stated: ProtocolData.AnnotationsPdfFragmentCasesPdfCoordinate
) -> PdfCoordinate {
  PdfCoordinate(
    page: stated.page, x: stated.x, y: stated.y, width: stated.width, height: stated.height)
}

@Test func theFunctionsOfAPDFsRectangleAreTheOnesTheTableNames() throws {
  let table = try ProtocolData.annotationsPdfFragmentCases(Checkout.tree)
  #expect(table.functions == ["pdfRectangle", "pdfFragment"])
}

@Test func aSelectorFindsTheRectangleTheTableSays() throws {
  let rows = try ProtocolData.annotationsPdfFragmentCases(Checkout.tree).read
  #expect(rows.contains { $0.rectangle != nil })
  #expect(rows.contains { $0.rectangle == nil })
  for row in rows {
    let found = pdfRectangle(try decoded(FragmentSelector.self, row.selector))
    #expect(found == row.rectangle.map(rectangle), "\(row.why)")
  }
}

@Test func aRectangleIsWrittenOrRefusedAsTheTableSays() throws {
  var written = 0
  var refused = 0
  for row in try ProtocolData.annotationsPdfFragmentCases(Checkout.tree).written {
    switch row {
    case .written(let row):
      written += 1
      let selector = try pdfFragment(rectangle(row.rectangle))
      #expect(try encoded(selector) == row.selector, "\(row.why)")
    case .refused(let row):
      // A page that is not whole is refused where the rectangle is read, by its type, and the others
      // by the writer.
      guard let rectangle = try? decoded(PdfCoordinate.self, row.rectangle) else { continue }
      refused += 1
      #expect(throws: InvalidRectangle(rectangle: rectangle), "\(row.why)") {
        try pdfFragment(rectangle)
      }
    }
  }
  #expect(written > 0 && refused > 0)
}

@Test func aRectangleWithANumberThatIsNotFiniteIsRefused() {
  for none in [Double.nan, .infinity, -.infinity] {
    let rectangles = [\PdfCoordinate.x, \.y, \.width, \.height].map { member in
      var rectangle = aLine
      rectangle[keyPath: member] = none
      return rectangle
    }
    for rectangle in rectangles {
      #expect(throws: InvalidRectangle.self) { try pdfFragment(rectangle) }
    }
  }
}

@Test func aNegativeZeroIsWrittenAs0() throws {
  let rectangle = PdfCoordinate(page: 1, x: -0.0, y: 700, width: 240, height: 12)
  #expect(try pdfFragment(rectangle).value == "page=1&viewrect=0,700,240,12")
}

@Test func aSelectorFindsTheRectangleItWasWrittenOf() throws {
  // Every power of two there is, where the fewest digits that read back as a double are the hardest
  // to find.
  for exponent in -1074...1023 {
    let power = Double(sign: .plus, exponent: exponent, significand: 1)
    let rectangle = PdfCoordinate(
      page: 1, x: power, y: -power, width: power / 3, height: power * 1.1)
    #expect(try pdfRectangle(pdfFragment(rectangle)) == rectangle)
  }
}
