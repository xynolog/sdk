import Foundation
import Testing

@testable import Xynolog

@Test func identifiersRunEveryKindCase() throws {
  let kinds = try required(Spec.read("identifiers/kinds.json").object, "kinds").array
  let names = try Set(kinds.map { try required($0.object, "schema").text })
  #expect(names == Set(identifierKinds.keys))
  for kind in kinds {
    let row = try kind.object
    let name = try required(row, "schema").text
    let (make, parse) = try #require(identifierKinds[name])
    for outcome in ["accepts", "refuses"] {
      for raw in try required(row, outcome).array {
        let text = try required(raw.object, "id").text
        if outcome == "accepts" {
          #expect(try make(text) == text)
          #expect(parse(text) == text)
          #expect(try roundTripModel(name, .string(text)) == .string(text))
        } else {
          #expect(throws: InvalidIdentifier.self) { try make(text) }
          #expect(parse(text) == nil)
          #expect(throws: DecodingError.self) { try roundTripModel(name, .string(text)) }
        }
      }
    }
  }
}

/// Every code point the spec's `\s` names: ECMA-262's white space and line terminators.
private let ecmaWhiteSpace: [UInt32] =
  Array(0x09...0x0D) + [0x20, 0xA0, 0x1680] + Array(0x2000...0x200A)
  + [0x2028, 0x2029, 0x202F, 0x205F, 0x3000, 0xFEFF]

@Test func identifierWhitespaceUsesECMAScriptRules() throws {
  func around(_ point: UInt32) -> String { "did:web:a" + String(UnicodeScalar(point)!) + "b" }
  for point in ecmaWhiteSpace { #expect(UserId.parse(around(point)) == nil) }
  for point: UInt32 in [0x1C, 0x1F, 0x85, 0x180E, 0x200B] {
    #expect(try UserId(around(point)).value == around(point))
  }
}

@Test func identifierPrefixAndLengthCountUnicodeScalars() throws {
  for suffix in ["\u{301}", "\u{200d}", "\u{fe0f}", "🦊"] {
    #expect(
      try UserId("did:" + suffix).value.unicodeScalars.elementsEqual(
        ("did:" + suffix).unicodeScalars))
  }
}

@Test func identifierEqualityKeepsTheIdentitySpelling() throws {
  let composed = try UserId("did:é")
  let decomposed = try UserId("did:e\u{301}")
  #expect(composed != decomposed)
  #expect(Set([composed, decomposed]).count == 2)
}

@Test func anIdentifierKeysAJSONObjectByItsText() throws {
  let places = LastEventIds([try ResourceId("res-1"): PersistedEventId("p-res-1-1")])
  let written = String(decoding: try JSONEncoder().encode(places), as: UTF8.self)
  #expect(written == #"{"res-1":"p-res-1-1"}"#)
  #expect(try JSONDecoder().decode(LastEventIds.self, from: Data(written.utf8)) == places)
  #expect(throws: DecodingError.self) {
    try JSONDecoder().decode(LastEventIds.self, from: Data(#"{"a/b":"p-a-1"}"#.utf8))
  }
}
