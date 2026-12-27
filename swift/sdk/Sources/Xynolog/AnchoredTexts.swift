import Crypto
import Foundation

// A resource's anchored text: the text of a PDF, or of another file whose text is not its bytes, with
// where each word is. It is one of the resource's files. These say which
// (protocol/specs/src/text/anchored-text-cases.json), and read that file's bytes
// (protocol/specs/src/text/unpack-cases.json), as every SDK does. `browse.resourceAnchoredText` finds
// the file, reads it and unpacks it.

/// Why there is no anchored text to take, as ``anchoredTextChecksum(_:)`` answers it.
extension AnchoredTextAbsent: Error {}

/// The checksum of the anchored text a reader of `resource` takes, or why there is none to take. The
/// one to take says it was read from the display's bytes, wherever it is among the representations.
/// One read from other bytes would put its words where they are not, and is passed over. There is
/// none to take of a display whose media type has no anchored text (`no-map`), nor where none was
/// read from its bytes (`not-yet`).
public func anchoredTextChecksum(_ resource: ResourceDescriptor)
  -> Result<String, AnchoredTextAbsent>
{
  guard let display = primaryRepresentation(resource), derivesTextOf(display.mediaType) else {
    return .failure(AnchoredTextAbsent(kind: .noMap))
  }
  guard let read = display.checksum,
    let taken = representations(of: resource).first(where: {
      $0.rel == .anchoredText && $0.contentChecksum == read && $0.checksum != nil
    })?.checksum
  else { return .failure(AnchoredTextAbsent(kind: .notYet)) }
  return .success(taken)
}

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

/// The checksum a representation of `data` states: its SHA-256, in lowercase hexadecimal.
func checksum(of data: Data) -> String {
  SHA256.hash(data: data).map { String(format: "%02x", $0) }.joined()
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
