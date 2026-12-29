import Foundation

// A resource's anchored text: the text of a PDF, or of another file whose text is not its bytes, with
// where each word is. It is one of the resource's files, which `browse.resourceAnchoredText` asks for
// and unpacks. This unpacks the bytes of one, as every SDK does
// (protocol/specs/src/text/unpack-cases.json).

/// The bytes of an anchored text unpacked: the text with an item for each word, in the file's order,
/// and what the file says of how it was read; or the decline that says why there is none. A file is
/// taken whole or refused whole.
///
/// One that is no JSON, that is not of the shape `PageAnchoredText`, or that has a word which is no
/// stretch of its text throws a ``TransportError`` (`error`).
public func unpackAnchoredText(_ data: Data) throws -> ExtractionOutcome {
  let value: JSONValue
  do { value = try readJSON(JSONValue.self, from: data) } catch {
    throw noAnchoredText("it is no JSON")
  }
  let packed: PageAnchoredText
  do throws(Fault) { packed = try readAs(PageAnchoredText.self, value) } catch {
    throw noAnchoredText(error.said)
  }
  switch packed {
  case .pageAnchoredTextDeclined(let declined):
    return .extractionDeclined(ExtractionDeclined(declined: declined.declined))
  case .pageAnchoredTextExtracted(let extracted):
    return .extractedText(
      ExtractedText(
        text: extracted.text, items: try items(of: extracted), method: extracted.method,
        pdfClass: extracted.pdfClass, ocrConfidence: extracted.ocrConfidence,
        unreadPages: extracted.unreadPages))
  }
}

private func items(of extracted: PageAnchoredTextExtracted) throws -> [PdfTextItem] {
  let length = Double(extracted.text.unicodeScalars.count)
  var items: [PdfTextItem] = []
  for (at, line) in extracted.lines.enumerated() {
    for (place, word) in line.words.enumerated() {
      // A word is [x, width, start, end].
      guard word.count == 4, word[2] == word[2].rounded(), word[3] == word[3].rounded(),
        0 <= word[2], word[2] < word[3], word[3] <= length
      else { throw noAnchoredText("its `lines[\(at)].words[\(place)]` is no stretch of its text") }
      items.append(
        PdfTextItem(
          start: Int(word[2]), end: Int(word[3]), page: line.p, x: word[0], y: line.y,
          width: word[1], height: line.h))
    }
  }
  return items
}

private func noAnchoredText(_ why: String) -> TransportError {
  TransportError(.error, "The file is not an anchored text: \(why)")
}
