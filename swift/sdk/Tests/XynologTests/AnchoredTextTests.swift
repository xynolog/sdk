import Foundation
import Synchronization
import Testing
import XynologProtocolData

@testable import Xynolog

// A resource's anchored text, unpacked, by the table every SDK keeps to, and what a read of it makes
// of each answer.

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

/// A read of res-1's anchored text, from a gateway in this process that answers `status` with `body`:
/// what it gave or failed with, what the gateway was asked and what it was to accept, and the failures
/// the transport told of.
private struct TextRead {
  let answer: Result<AnchoredTextAnswer, TransportError>
  let asked: [String]
  let told: [TransportErrorCode]

  init(_ status: Int, _ body: [String: JSONValue]) async throws {
    let asked = Mutex<[String]>([])
    let told = Mutex<[TransportErrorCode]>([])
    answer = try await httpServer(
      { path, headers, _ in
        asked.withLock { $0.append(path + " " + headers["accept"].joined(separator: ", ")) }
        return (status, body)
      },
      run: { base, http in
        let transport = HttpTransport(
          baseUrl: base, httpClient: http, token: "token", channels: [], timing: TransportTiming())
        defer { transport.dispose() }
        transport.tellFailures { failure in told.withLock { $0.append(failure.reason) } }
        do { return .success(try await transport.getAnchoredText(ResourceId("res-1"))) } catch let
          failure as TransportError
        { return .failure(failure) }
      })
    self.asked = asked.withLock { $0 }
    self.told = told.withLock { $0 }
  }
}

/// A resource's anchored text is one request, for its media type. Why there is none is an answer, and
/// no failure.
@Test func anAnchoredTextIsAskedForByItsMediaType() async throws {
  let answers: [(Int, [String: JSONValue], AnchoredTextAnswer)] = [
    (
      200, ["declined": .string("no-text-layer")],
      .extractionDeclined(ExtractionDeclined(declined: .noTextLayer))
    ),
    (
      406, ["error": .string("None yet"), "code": .string("not-yet")],
      .anchoredTextAbsent(AnchoredTextAbsent(kind: .notYet))
    ),
    (
      406, ["error": .string("An image"), "code": .string("no-such-type")],
      .anchoredTextAbsent(AnchoredTextAbsent(kind: .noMap))
    ),
    (
      404, ["error": .string("It shows nothing"), "code": .string("representation")],
      .anchoredTextAbsent(AnchoredTextAbsent(kind: .noMap))
    ),
  ]
  for (status, body, answer) in answers {
    let read = try await TextRead(status, body)
    #expect(try read.answer.get() == answer)
    #expect(read.asked == ["/resources/res-1 application/vnd.xynolog.anchored-text+json"])
    #expect(read.told == [], "\(body)")
  }
}

/// An answer that does not say there is no text is a failure of the read, and is told as one.
@Test func anAnswerThatDoesNotSayThereIsNoAnchoredTextIsAFailure() async throws {
  let error = JSONValue.string("No")
  let answers: [(Int, [String: JSONValue], TransportErrorCode)] = [
    (404, ["error": error, "code": .string("resource")], .notFound),
    (404, ["error": error], .notFound),
    (404, [:], .notFound),
    (404, ["error": error, "code": .string("not-yet")], .notFound),
    (406, ["error": error], .error),
    (403, ["error": error, "code": .string("representation")], .forbidden),
    (200, ["text": .string("Ada")], .error),
  ]
  for (status, body, reason) in answers {
    let read = try await TextRead(status, body)
    guard case .failure(let failure) = read.answer else {
      Issue.record("\(status) \(body) gave \(read.answer)")
      continue
    }
    #expect(failure.reason == reason, "\(status) \(body)")
    #expect(read.told == [reason], "\(status) \(body)")
  }
}

@Test func aDescriptionIsAskedForByItsMediaType() async throws {
  let asked = Mutex<[String]>([])
  try await httpServer(
    { path, headers, _ in
      asked.withLock { $0.append(path + " " + headers["accept"].joined(separator: ", ")) }
      return (404, ["error": .string("No")])
    },
    run: { base, http in
      let transport = HttpTransport(
        baseUrl: base, httpClient: http, token: "token", channels: [], timing: TransportTiming())
      defer { transport.dispose() }
      _ = try? await transport.getResourceGraph(ResourceId("res-1"))
    })
  #expect(asked.withLock { $0 } == ["/resources/res-1 application/ld+json"])
}
