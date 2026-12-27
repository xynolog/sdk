/// How much of an item's area a rectangle has to have for the item to be under it. A rectangle drawn
/// by hand runs over the edges of the lines beside the ones it is meant for, and clips a word it is
/// not meant for.
private let covered = 0.5

/// Whether an item is under a rectangle. An item of no area never is.
private func isUnder(_ rectangle: PdfCoordinate, _ item: PdfTextItem) -> Bool {
  let width = min(item.x + item.width, rectangle.x + rectangle.width) - max(item.x, rectangle.x)
  let height = min(item.y + item.height, rectangle.y + rectangle.height) - max(item.y, rectangle.y)
  return item.page == rectangle.page && width > 0 && height > 0
    && width * height >= covered * item.width * item.height
}

/// Refuses an anchored text that has an item which is no stretch of its text. The items are what say
/// where the text is on a page, by their own offsets, so one such item leaves none of them to be
/// believed.
func refuseStrays(_ anchored: AnchoredText, _ text: ScalarText) throws {
  for item in anchored.items where !validSpan(item.start, item.end, text.count) {
    throw refused(.itemOutOfRange)
  }
}

/// The text under a rectangle on a page of a PDF, for the quote of an annotation drawn there: the
/// items at least half of which it covers, in the text's order, each whole. Between two of them stands
/// the text's own white space, or one space for words the rectangle missed. It is empty where the
/// rectangle covers none, and then the annotation has no quote.
///
/// An anchored text that has an item which is no stretch of its text throws ``SpanRefusedError``
/// (`item-out-of-range`), as ``annotationOfSpan(_:)`` does.
public func textUnder(_ anchored: AnchoredText, _ rectangle: PdfCoordinate) throws -> String {
  let text = ScalarText(anchored.text)
  try refuseStrays(anchored, text)
  let under = anchored.items.filter { isUnder(rectangle, $0) }.sorted { $0.start < $1.start }
  var quoted = ""
  var quotedTo: Int?
  for item in under {
    if let end = quotedTo {
      let gap = text.text(min(end, item.start), item.start)
      quoted += trimmed(gap).isEmpty ? gap : " "
    }
    quoted += text.text(item.start, item.end)
    quotedTo = item.end
  }
  return trimmed(quoted)
}
