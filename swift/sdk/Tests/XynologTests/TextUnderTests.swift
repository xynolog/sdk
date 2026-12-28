import Testing
import XynologProtocolData

@testable import Xynolog

/// The text under a rectangle on a page, held to protocol/specs/src/annotations/text-under-cases.json.
@Test func theTextUnderARectangleRunsTheSharedCases() throws {
  func rectangle(_ stated: ProtocolData.AnnotationsTextUnderCasesPdfCoordinate) -> PdfCoordinate {
    PdfCoordinate(
      page: stated.page, x: stated.x, y: stated.y, width: stated.width, height: stated.height)
  }
  var answered = 0
  var refused = 0
  for row in try ProtocolData.annotationsTextUnderCases(Checkout.tree).cases {
    switch row {
    case .answered(let row):
      answered += 1
      let under = try textUnder(decoded(AnchoredText.self, row.anchored), rectangle(row.rect))
      #expect(under == row.under, "\(row.why)")
    case .refused(let row):
      refused += 1
      let error = #expect(throws: SpanRefusedError.self, "\(row.why)") {
        try textUnder(decoded(AnchoredText.self, row.anchored), rectangle(row.rect))
      }
      #expect(error?.reason.rawValue == row.refused, "\(row.why)")
    }
  }
  #expect(answered > 0 && refused > 0)
}
