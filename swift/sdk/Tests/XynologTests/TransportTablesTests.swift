import Foundation
import Testing
import XynologProtocolData

@testable import Xynolog

/// The channel `declared` declares, whichever its shape.
private func channelOf(_ declared: ProtocolData.BusRegistryChannelsItem) -> String {
  switch declared {
  case .schema(let declared): declared.channel
  case .envelope(let declared): declared.channel
  case .storedEvent(let declared): declared.channel
  case .void(let declared): declared.channel
  case .empty(let declared): declared.channel
  }
}

@Test func busLogRunsEverySharedCase() throws {
  let table = try ProtocolData.busLogCases(Checkout.tree)
  let registry = try ProtocolData.busRegistry(Checkout.tree).channels
  for row in table.cases {
    let payload = JSONValue.object(row.payload)
    #expect(shownOnBus(payload) == .object(row.shown), "\(row.why)")
    if let channel = row.channel {
      let declared = try #require(registry.first { channelOf($0) == channel })
      switch declared {
      case .schema(let declared): _ = try roundTripModel(declared.schema, payload)
      case .envelope(let declared):
        _ = try roundTripModel(declared.schema, required(row.payload, "response"))
      case .storedEvent, .void, .empty:
        throw ShapeFailure.shape("\(channel) declares no schema: \(row.why)")
      }
    }
  }
  for value in [
    JSONValue.null, .number(1), .bool(true), .string("token"), .array([.object(["token": .null])]),
  ] {
    #expect(shownOnBus(shownOnBus(value)) == shownOnBus(value))
  }
}
/// A case of the retry table's `rules`, whichever its rule: what that rule is asked, and whether it
/// retries. What the case does not state is asked as nil, and `keyed` as false.
private struct RetryCase {
  let rule: RetryContext
  let why: String
  let status: Int?
  let method: String?
  let keyed: Bool
  let code: String?
  let retries: Bool
}

private func retryCase(_ row: ProtocolData.RetryCasesRulesItem) -> RetryCase {
  switch row {
  case .boot(let row):
    RetryCase(
      rule: .boot, why: row.why, status: row.status, method: nil, keyed: false, code: nil,
      retries: row.retries)
  case .job(let row):
    RetryCase(
      rule: .job, why: row.why, status: row.status, method: nil, keyed: false, code: nil,
      retries: row.retries)
  case .transport(let row):
    RetryCase(
      rule: .transport, why: row.why, status: row.status, method: row.method,
      keyed: row.keyed == true, code: nil, retries: row.retries)
  case .refresh(let row):
    RetryCase(
      rule: .refresh, why: row.why, status: row.status, method: nil, keyed: false, code: nil,
      retries: row.retries)
  case .follow(let row):
    RetryCase(
      rule: .follow, why: row.why, status: nil, method: nil, keyed: false, code: row.code,
      retries: row.retries)
  }
}

@Test func retryRunsEverySharedRuleAndHeader() throws {
  let table = try ProtocolData.retryCases(Checkout.tree)
  var covered: Set<RetryContext> = []
  for row in table.rules {
    let stated = retryCase(row)
    covered.insert(stated.rule)
    let code = try stated.code.map { try decoded(RequestFailureCode.self, .string($0)) }
    let retries = stated.rule.retryable(
      status: stated.status, method: stated.method, keyed: stated.keyed, code: code)
    #expect(retries == stated.retries, "\(stated.why)")
  }
  #expect(covered == Set(RetryContext.allCases))
  for row in table.retryAfter {
    #expect(retryAfterMs(row.header) == row.ms, "\(row.why)")
  }
}
// retry/cases.json states the job rows from 500 to 504; these are the edges past them.
// A code of several vocabularies is read and written as the code's text, made from a code of each
// of its vocabularies, and refuses a code of any other.
@Test func theFailureCodesAreEachOfTheirVocabulariesCodes() throws {
  func text<Code: Encodable>(_ code: Code) throws -> JSONValue { try encoded(code) }
  for code in BusRequestErrorCode.allCases {
    let request = RequestFailureCode(code)
    let delegation = DelegationFailureCode(code)
    #expect(try text(request) == .string(code.rawValue) && request.code == code.rawValue)
    #expect(try decoded(RequestFailureCode.self, .string(code.rawValue)) == request)
    #expect(try text(delegation) == .string(code.rawValue) && delegation.code == code.rawValue)
    #expect(try decoded(DelegationFailureCode.self, .string(code.rawValue)) == delegation)
  }
  for code in TransportErrorCode.allCases {
    let request = RequestFailureCode(code)
    let delegation = DelegationFailureCode(code)
    #expect(try text(request) == .string(code.rawValue) && request.code == code.rawValue)
    #expect(try decoded(RequestFailureCode.self, .string(code.rawValue)) == request)
    #expect(try text(delegation) == .string(code.rawValue) && delegation.code == code.rawValue)
    #expect(try decoded(DelegationFailureCode.self, .string(code.rawValue)) == delegation)
  }
  for code in JobErrorCode.allCases {
    let delegation = DelegationFailureCode(code)
    #expect(try text(delegation) == .string(code.rawValue) && delegation.code == code.rawValue)
    #expect(try decoded(DelegationFailureCode.self, .string(code.rawValue)) == delegation)
    #expect(throws: DecodingError.self) {
      try decoded(RequestFailureCode.self, .string(code.rawValue))
    }
  }
  #expect(throws: DecodingError.self) {
    try decoded(
      DelegationFailureCode.self, .string(SessionErrorCode.sessionConstructFailed.rawValue))
  }
}
@Test func jobRetriesEveryServerFault() {
  #expect(RetryContext.job.retryable(status: 599, method: nil, keyed: false, code: nil))
  #expect(!RetryContext.job.retryable(status: 499, method: nil, keyed: false, code: nil))
  #expect(!RetryContext.job.retryable(status: nil, method: nil, keyed: false, code: nil))
}
@Test func uploadMembersFollowTheMultipartSchema() throws {
  func members(of request: Any) -> Set<String> {
    Set(Mirror(reflecting: request).children.compactMap(\.label))
  }
  let resource = members(
    of: PutBinaryRequest(
      name: "name", file: byteSourceOf(Data()), format: "text/plain", storageUri: "file:///text"))
  let schema = try ProtocolData.schema(
    Checkout.tree, "https://xynolog.org/protocol/ResourceUpload.json")
  let form = Set(try required(schema.object, "properties").object.keys)
  // The one member that holds a resource's further files is two of the form's.
  let further: Set = ["representation", "representationFields"]
  #expect(further.isSubset(of: form))
  #expect(resource == form.subtracting(further).union(["representations"]))
  let representation = members(
    of: PutRepresentationRequest(
      file: byteSourceOf(Data()), format: "text/plain", rel: .source, storageUri: "file:///text"))
  #expect(representation == Set(RepresentationUploadField.allCases.map(\.rawValue)))
  let message = members(
    of: PutMessageRequest(name: "name", file: byteSourceOf(Data()), format: "text/plain"))
  #expect(message == Set(MessageUploadField.allCases.map(\.rawValue)))
  let givenText = members(
    of: PutGivenTextRequest(madeAs: .instructions, file: byteSourceOf(Data())))
  #expect(givenText == Set(GivenTextUploadField.allCases.map(\.rawValue)))
}
