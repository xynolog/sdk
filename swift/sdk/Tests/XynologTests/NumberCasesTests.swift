import Foundation
import Synchronization
import Testing

@testable import Xynolog
@testable import XynologTesting

// The writing of a `number` member, held to protocol/specs/src/json/number-cases.json, the table
// every SDK's writing of a number runs. Each case's `read` is read as a generated model's `number`
// member and written as the SDK writes to the gateway, read as a member an open extension carries
// without naming it, a software generator's, and written as the SDK writes to the gateway, and
// read as a `JSONValue` and written as the SDK writes a stored value and a bus log line, and is
// written as the case's `written`, byte for byte, each read as the SDK reads every JSON text it
// receives or stores. A NaN or an infinity, which JSON holds no text for (RFC 8785 § 3.2.2.3), is
// refused.

@Test func everyNumberIsWrittenAsItsCaseStates() throws {
  let cases = try required(Spec.read("json/number-cases.json").object, "cases").array
  #expect(!cases.isEmpty, "number-cases.json states no case")
  for value in cases {
    let row = try value.object
    let why = try required(row, "why").text
    let read = try required(row, "read").text
    let written = try required(row, "written").text
    let model = try readJSON(
      KnowledgeIndexSpecLibrarianSearch.self, from: Data("{\"semanticFloor\":\(read)}".utf8))
    #expect(
      String(decoding: try wireJSON(model), as: UTF8.self) == "{\"semanticFloor\":\(written)}",
      "\(why)")
  }
}

@Test func everyNumberAnOpenExtensionCarriesIsWrittenAsItsCaseStates() throws {
  let cases = try required(Spec.read("json/number-cases.json").object, "cases").array
  for value in cases {
    let row = try value.object
    let why = try required(row, "why").text
    let read = try required(row, "read").text
    let written = try required(row, "written").text
    let generator = try readJSON(
      AgentSoftware.self, from: Data("{\"@type\":\"Software\",\"carried\":\(read)}".utf8))
    let text = String(decoding: try wireJSON(generator), as: UTF8.self)
    #expect(memberText("carried", in: text) == written, "\(why)")
  }
}

/// The text `name`'s value is written as in `text`, an object whose members are scalars, in
/// whatever order JSONEncoder writes them.
private func memberText(_ name: String, in text: String) -> String? {
  guard let start = text.range(of: "\"\(name)\":")?.upperBound else { return nil }
  return String(text[start...].prefix { $0 != "," && $0 != "}" })
}

@Test func everyNumberAStoredValueOrABusLogLineHoldsIsWrittenAsItsCaseStates() throws {
  let cases = try required(Spec.read("json/number-cases.json").object, "cases").array
  for value in cases {
    let row = try value.object
    let why = try required(row, "why").text
    let read = try required(row, "read").text
    let written = try required(row, "written").text
    let held = try readJSON(JSONValue.self, from: Data("[\(read)]".utf8))
    #expect(try storedText(held) == "[\(written)]", "\(why)")
    #expect(
      BusLog.text(
        .emit, channel: "mark:create-request", payload: ["held": held], scope: nil,
        correlationID: nil, traceparent: nil)?.hasSuffix(" {\"held\":[\(written)]}") == true,
      "\(why)")
  }
}

// A text that rounds past the greatest finite double is read as no number wherever the SDK reads
// JSON text, and the text that holds it as no JSON, though JSONDecoder is given a `0` in its place.
@Test func aNumberPastTheGreatestDoubleIsRefusedWhereverTheSDKReadsJSON() {
  for past in ["1e400", "-1e400", "1e9223372036854775808", String(repeating: "9", count: 400)] {
    #expect(throws: DecodingError.self, "\(past)") {
      try readJSON(JSONValue.self, from: Data("{\"held\":[\(past)]}".utf8))
    }
  }
}

// JSONEncoder, which every JSON the SDK writes is encoded by, refuses a NaN or an infinity with an
// EncodingError: a `number` member's, on an emit and in a request's body, a double in an emit's
// open payload, before the gateway is sent anything, and a stored value's. A bus log line of one is
// not written.
@Test func aNumberWithNoFiniteValueIsRefusedWhereverTheSDKWritesJSON() async throws {
  let emitted = Mutex(0)
  for nonFinite in [Double.nan, .infinity, -.infinity] {
    let progress = JobReportProgressCommand(
      resourceId: try ResourceId("res-1"), jobId: try JobId("job-1"), jobType: .mark,
      percentage: nonFinite)
    let bus = Bus(
      ScriptedTransport(channels: [Channels.jobReportProgress.name]), timing: ClientTiming())
    await #expect(throws: EncodingError.self, "\(nonFinite)") {
      try await bus.emit(Channels.jobReportProgress, progress)
    }
    #expect(throws: EncodingError.self, "\(nonFinite)") {
      try wireJSON(JobProgress(percentage: nonFinite))
    }
    let open: [String: JSONValue] = ["held": .number(nonFinite)]
    try await httpServer(
      { path, _, _ in
        if path == GatewayRoute.emitOnBus.path { emitted.withLock { $0 += 1 } }
        return nil
      },
      run: { base, http in
        let transport = HttpTransport(
          baseUrl: base, httpClient: http, token: nil, channels: [], timing: TransportTiming())
        defer { transport.dispose() }
        await #expect(throws: EncodingError.self, "\(nonFinite)") {
          try await transport.emit(
            channel: Channels.jobReportProgress.name, payload: open, scope: nil,
            correlationId: nil, trace: nil)
        }
      })
    #expect(throws: EncodingError.self, "\(nonFinite)") { try storedText(JSONValue.object(open)) }
    #expect(
      BusLog.text(
        .emit, channel: Channels.jobReportProgress.name, payload: open, scope: nil,
        correlationID: nil, traceparent: nil) == nil, "\(nonFinite)")
  }
  #expect(emitted.withLock({ $0 }) == 0)
}

// A local signal returns nothing (client/surface.json), so one whose payload holds a NaN or an
// infinity fails in the caller's own call, with the writer's EncodingError, and publishes nothing:
// the first click a reader hears is the finite one made after it.
@Test func aSignalWhosePayloadHoldsANumberWithNoFiniteValueThrowsAndPublishesNothing()
  async throws
{
  let client = try await XynologClient(
    transport: ScriptedTransport(channels: bridgedChannels), timing: ClientTiming())
  defer { client.dispose() }
  let annotation = try AnnotationId("ann-1")
  func at(_ x: Double) -> AnchorRect {
    AnchorRect(x: x, y: 0, width: 1, height: 1, top: 0, right: 1, bottom: 1, left: 0)
  }
  for nonFinite in [Double.nan, .infinity, -.infinity] {
    var clicks = client.bus.frames(Channels.browseClick).makeAsyncIterator()
    #expect(throws: EncodingError.self, "\(nonFinite)") {
      try client.browse.click(annotation, anchorRect: at(nonFinite))
    }
    try client.browse.click(annotation, anchorRect: at(2))
    guard case .delivered(let first)? = try await clicks.next() else {
      Issue.record("The finite click was not heard after \(nonFinite)")
      continue
    }
    #expect(first.payload.anchorRect?.x == 2, "\(nonFinite)")
  }
}
