import Foundation
import Testing

@testable import Xynolog

@Test func wireRoundTripPreservesSpelling() throws {
  let bytes = Data(#"{"type":"TextQuoteSelector","exact":"🦊é","prefix":"","suffix":""}"#.utf8)
  let value = try JSONDecoder().decode(TextQuoteSelector.self, from: bytes)
  let back = try JSONEncoder().encode(value)
  #expect(
    try JSONDecoder().decode(JSONValue.self, from: bytes)
      == JSONDecoder().decode(JSONValue.self, from: back))
}

@Test func checkedIdentifiersUseTheirRules() throws {
  #expect(try ResourceId("resource-one").value == "resource-one")
  #expect(ResourceId.parse("a/b") == nil)
  #expect(throws: (any Error).self) { try ResourceId("a/b") }
}

// A raw character below U+0020 in a string, a value or a member's name, makes a received text no
// JSON wherever it holds it, a member the type read never reads among them; so does a number no
// double holds. A raw U+007F and an escaped U+0001 are characters a string holds.
@Test func aRawControlOrANumberPastTheGreatestDoubleInAnUnreadMemberIsNoJSON() throws {
  let health = #""status":"ok","message":"m","version":"1","timestamp":"t""#
  for (unread, way) in [
    ("\"extra\":\"a\u{01}b\"", "extra"), ("\"extra\":{\"deep\":[\"a\u{1F}b\"]}", "extra.deep"),
    ("\"extra\":{\"a\u{00}b\":1}", "extra"), ("\"extra\":\"a\u{0A}b\"", "extra"),
  ] {
    do {
      _ = try readJSON(HealthResponse.self, from: Data("{\(health),\(unread)}".utf8))
      Issue.record("read: \(unread)")
    } catch DecodingError.dataCorrupted(let context) {
      #expect(
        context.debugDescription == "The string at \"\(way)\" holds a raw character below U+0020")
    }
  }
  #expect(throws: DecodingError.self) {
    try readJSON(HealthResponse.self, from: Data("{\(health),\"extra\":{\"n\":1e400}}".utf8))
  }
  for held in ["\"a\u{7F}b\"", #""a\u0001b""#] {
    let read = try readJSON(HealthResponse.self, from: Data("{\(health),\"extra\":\(held)}".utf8))
    #expect(read.message == "m")
  }
}
