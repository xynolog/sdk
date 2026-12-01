import Foundation
import Testing

@testable import Xynolog

@Test func busLogRunsEverySharedCase() throws {
  let table = try Spec.read("bus/log-cases.json").object
  for value in try required(table, "cases").array {
    let row = try value.object
    let payload = try required(row, "payload")
    #expect(shownOnBus(payload) == (try required(row, "shown")), "\(row["why"] ?? .null)")
    if let channel = row["channel"] {
      let registry = try required(Spec.read("bus/registry.json").object, "channels").array.map {
        try $0.object
      }
      let declared = try #require(registry.first { $0["channel"] == channel })
      var value = payload
      if declared["shape"] == .string("envelope") {
        value = try required(payload.object, "response")
      }
      _ = try roundTripModel(required(declared, "schema").text, value)
    }

  }
  for value in [
    JSONValue.null, .number(1), .bool(true), .string("token"), .array([.object(["token": .null])]),
  ] {
    #expect(shownOnBus(shownOnBus(value)) == shownOnBus(value))
  }
}
@Test func retryRunsEverySharedRuleAndHeader() throws {
  let table = try Spec.read("retry/cases.json").object
  var covered: Set<String> = []
  for value in try required(table, "rules").array {
    let row = try value.object
    let name = try required(row, "rule").text
    let rule = try #require(RetryContext(rawValue: name))
    covered.insert(name)
    let status: Int? = if case .number(let n) = row["status"] { Int(n) } else { nil }
    let method = try row["method"].map { try $0.text }
    let keyed: Bool =
      switch row["keyed"] {
      case nil: false
      case .bool(let stated): stated
      default: throw SpecFailure.shape("keyed is not a boolean")
      }
    let code = try row["code"].map { try decoded(RequestFailureCode.self, $0) }
    let retries = rule.retryable(status: status, method: method, keyed: keyed, code: code)
    #expect(.bool(retries) == (try required(row, "retries")), "\(row["why"] ?? .null)")
  }
  #expect(covered == Set(RetryContext.allCases.map(\.rawValue)))
  for value in try required(table, "retryAfter").array {
    let row = try value.object
    let header: String? = if case .string(let text) = row["header"] { text } else { nil }
    let actual = retryAfterMs(header).map { JSONValue.number(Double($0)) } ?? .null
    #expect(actual == (try required(row, "ms")), "\(row["why"] ?? .null)")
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
  let request = PutBinaryRequest(
    name: "name", file: byteSourceOf(Data()), format: "text/plain", storageUri: "file:///text")
  let members = Set(Mirror(reflecting: request).children.compactMap(\.label))
  let schema = try Spec.read("components/schemas/ResourceUpload.json").object
  #expect(members == Set(try required(schema, "properties").object.keys))
}
