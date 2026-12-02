import Foundation
import Testing

@testable import Xynolog

// The writing of a `number` member, held to protocol/specs/src/json/number-cases.json, the table
// every SDK's writing of a number runs. Each case's `read` is read as a generated model's `number`
// member and written as the SDK writes to the gateway, and is written as the case's `written`,
// byte for byte.

@Test func everyNumberIsWrittenAsItsCaseStates() throws {
  let cases = try required(Spec.read("json/number-cases.json").object, "cases").array
  #expect(!cases.isEmpty, "number-cases.json states no case")
  for value in cases {
    let row = try value.object
    let why = try required(row, "why").text
    let read = try required(row, "read").text
    let written = try required(row, "written").text
    let model = try JSONDecoder().decode(
      KnowledgeIndexSpecLibrarianSearch.self, from: Data("{\"semanticFloor\":\(read)}".utf8))
    #expect(
      String(decoding: try wireJSON(model), as: UTF8.self) == "{\"semanticFloor\":\(written)}",
      "\(why)")
  }
}
