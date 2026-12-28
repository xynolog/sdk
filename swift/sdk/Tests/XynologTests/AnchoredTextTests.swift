import Foundation
import Testing
import XynologProtocolData

@testable import Xynolog

// A resource's anchored text, chosen, read and unpacked: the two tables every SDK keeps to, and what
// a read does when the file a description names is not there, or holds other bytes.

/// Two anchored texts, each the smallest there is.
private let noTextLayer = #"{"declined":"no-text-layer"}"#
private let encrypted = #"{"declined":"encrypted"}"#

@Test func unpackingAnAnchoredTextRunsTheSharedCases() throws {
  var taken = 0
  var refused = 0
  for row in try ProtocolData.textUnpackCases(Checkout.tree).cases {
    switch row {
    case .unpacked(let row):
      taken += 1
      // What the file does not say is absent from what is written.
      #expect(
        try encoded(unpackAnchoredText(Data(row.packed.utf8))) == row.unpacked, "\(row.why)")
    case .refused(let row):
      refused += 1
      let error = #expect(throws: TransportError.self, "\(row.why)") {
        try unpackAnchoredText(Data(row.packed.utf8))
      }
      #expect(error?.reason == .error, "\(row.why)")
      #expect(
        error?.description.hasPrefix("The file is not an anchored text: ") == true, "\(row.why)")
    }
  }
  #expect(taken > 0 && refused > 0)
}

@Test func aRefusedAnchoredTextSaysWhatIsWrongWithIt() {
  let stray =
    #"{"text":"Ada","lines":[{"p":1,"y":0,"h":1,"words":[[0,1,0,3]]},"#
    + #"{"p":1,"y":0,"h":1,"words":[[0,1,0,3],[0,1,3,4]]}],"method":"ocr"}"#
  let faults: [(packed: Data, why: String)] = [
    (Data("no text at all".utf8), "it is no JSON"),
    // A byte that no UTF-8 has, inside a string of what is JSON otherwise.
    (Data(#"{"declined":""#.utf8) + Data([0xff]) + Data(#""}"#.utf8), "it is no JSON"),
    (Data(#"{"text":"Ada","lines":[]}"#.utf8), "it has no `method`"),
    (Data(stray.utf8), "its `lines[1].words[1]` is no stretch of its text"),
  ]
  for (packed, why) in faults {
    let error = #expect(throws: TransportError.self) { try unpackAnchoredText(packed) }
    #expect(error?.description == "The file is not an anchored text: \(why)")
  }
}

/// The text of a resource is the one the table says, and a read takes it by its checksum. Where there
/// is none to take, the answer says so, and no file is read.
@Test func choosingAnAnchoredTextRunsTheSharedCases() async throws {
  var taken = 0
  var absent = 0
  for row in try ProtocolData.textAnchoredTextCases(Checkout.tree).cases {
    switch row {
    case .taken(let row):
      taken += 1
      let resource = try decoded(ResourceDescriptor.self, row.resource)
      #expect(anchoredTextChecksum(resource) == .success(row.taken), "\(row.why)")
      let read = try await readingText([row.resource], [.failure(TransportError(.forbidden, "No"))])
      #expect(read == TextRead(answer: .failed(.forbidden), files: [row.taken]), "\(row.why)")
    case .absent(let row):
      absent += 1
      let resource = try decoded(ResourceDescriptor.self, row.resource)
      let none = AnchoredTextAbsent(
        kind: try decoded(AnchoredTextAbsentKind.self, encoded(row.absent)))
      #expect(anchoredTextChecksum(resource) == .failure(none), "\(row.why)")
      let read = try await readingText([row.resource], [])
      #expect(read == TextRead(answer: .read(.anchoredTextAbsent(none)), files: []), "\(row.why)")
    }
  }
  #expect(taken > 0 && absent > 0)
}

/// Why a read of an anchored text does not have the file its description names.
private enum Missed: CaseIterable {
  case gone, another
  var read: Result<Data, TransportError> {
    switch self {
    case .gone: .failure(TransportError(.notFound, "gone"))
    case .another: .success(Data(encrypted.utf8))
    }
  }
}

/// The file may be written over between the description and the read. What is there now is what a new
/// description names, so it is asked for once more.
@Test(arguments: Missed.allCases)
private func anAnchoredTextGoneOrAnotherIsReadAsANewDescriptionNamesIt(_ missed: Missed)
  async throws
{
  let read = try await readingText(
    [aPaper(noTextLayer), aPaper(encrypted)], [missed.read, .success(Data(encrypted.utf8))])
  let declined = AnchoredTextAnswer.extractionDeclined(ExtractionDeclined(declined: .encrypted))
  #expect(
    read
      == TextRead(
        answer: .read(declined), described: 2, files: [sum(noTextLayer), sum(encrypted)]))
}

@Test func aNewDescriptionThatNamesNoAnchoredTextIsTheAnswer() async throws {
  let read = try await readingText([aPaper(noTextLayer), aPaper(nil)], [Missed.gone.read])
  let absent = AnchoredTextAnswer.anchoredTextAbsent(AnchoredTextAbsent(kind: .notYet))
  #expect(read == TextRead(answer: .read(absent), described: 2, files: [sum(noTextLayer)]))
}

@Test(arguments: Missed.allCases, Missed.allCases)
private func anAnchoredTextGoneOrAnotherTwiceIsAFailureAndIsNotAskedForAgain(
  _ first: Missed, _ second: Missed
) async throws {
  let read = try await readingText(
    [aPaper(noTextLayer), aPaper(noTextLayer)], [first.read, second.read])
  let failure =
    switch second {
    case .gone: TextRead.Answer.failed(.notFound, "gone")
    case .another:
      TextRead.Answer.failed(
        .error,
        "The file read as res-1's anchored text is not the one of checksum \(sum(noTextLayer))")
    }
  #expect(
    read
      == TextRead(answer: failure, described: 2, files: [sum(noTextLayer), sum(noTextLayer)]))
}

/// A file with the checksum its description says is the file. That it is no anchored text is not put
/// right by reading it again, and nor is a refusal.
@Test func aFileThatIsNoAnchoredTextAndAReadThatIsRefusedFailAtOnce() async throws {
  let words = "no text at all"
  let none = try await readingText([aPaper(words)], [.success(Data(words.utf8))])
  #expect(
    none
      == TextRead(
        answer: .failed(.error, "The file is not an anchored text: it is no JSON"),
        files: [sum(words)]))
  let refused = try await readingText(
    [aPaper(noTextLayer)], [.failure(TransportError(.forbidden, "No"))])
  #expect(refused == TextRead(answer: .failed(.forbidden), files: [sum(noTextLayer)]))
}

private func sum(_ text: String) -> String { checksum(of: Data(text.utf8)) }

/// A PDF's description: its anchored text is `packed`, or it has none.
private func aPaper(_ packed: String?) -> JSONValue {
  let display = sum("a PDF")
  var files: [JSONValue] = [
    .object([
      "mediaType": .string("application/pdf"), "rel": .string("display"),
      "checksum": .string(display),
    ])
  ]
  if let packed {
    files.append(
      .object([
        "mediaType": .string("application/vnd.xynolog.anchored-text+json"),
        "rel": .string("anchored-text"), "checksum": .string(sum(packed)),
        "contentChecksum": .string(display),
      ]))
  }
  return .object([
    "@context": .string("https://schema.org/"), "@id": .string("res-1"),
    "name": .string("A paper"), "representations": .array(files),
  ])
}

/// What a read of res-1's anchored text gave, how often its description was asked for, and the
/// checksum of each file it read.
private struct TextRead: Equatable {
  enum Answer: Equatable {
    case read(AnchoredTextAnswer)
    case failed(TransportErrorCode, String = "No")
  }
  let answer: Answer
  var described = 1
  let files: [String]
}

/// Reads res-1's anchored text where its description is each of `described`, one each time it is asked
/// for, and its files are answered as `reads`.
private func readingText(_ described: [JSONValue], _ reads: [Result<Data, TransportError>])
  async throws -> TextRead
{
  let probe = ProbeTransport(channels: bridgedChannels)
  let asked = Watched(0)
  probe.handle { name, payload in
    #expect(name == Operations.browseResourceRequested.request.name)
    #expect(payload == ["resourceId": .string("res-1")])
    defer { asked.set(asked.value + 1) }
    return [
      "response": .object(["resource": described[asked.value], "lastSequence": .number(1)])
    ]
  }
  probe.answerReads(reads)
  let client = try await XynologClient(transport: probe, gateway: probe, timing: ClientTiming())
  defer { client.dispose() }
  let answer: TextRead.Answer
  do {
    answer = .read(try await client.browse.resourceAnchoredText(ResourceId("res-1")))
  } catch let failure as TransportError {
    answer = .failed(failure.reason, failure.description)
  }
  let files = try probe.calls.filter { $0.via == "content" }.map { call in
    #expect(call.name == "getBinary")
    return try required(call.payload, "checksum").text
  }
  return TextRead(answer: answer, described: asked.value, files: files)
}
