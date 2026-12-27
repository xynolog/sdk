import Testing
import Xynolog

@Test func anAnchoredTextWithAnItemOutsideItIsRefusedWhereverTheRectangleIs() {
  let outside = PdfTextItem(start: 0, end: 6, page: 1, x: 72, y: 700, width: 30, height: 12)
  let elsewhere = PdfCoordinate(page: 2, x: 0, y: 0, width: 10, height: 10)
  let refused = #expect(throws: SpanRefusedError.self) {
    try textUnder(AnchoredText(text: "Hello", items: [outside]), elsewhere)
  }
  #expect(refused?.reason == .itemOutOfRange)
}
