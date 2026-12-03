import Foundation
import Testing

@testable import Xynolog

// The text a Binary is held as in JSON, held to protocol/specs/src/json/binary-cases.json. Each
// case's text is the data of a ResourceRepresentation read as the SDK reads one: a case with bytes
// is read as them, and one without is refused, its data malformed. Each case's bytes are written
// by wireJSON as its text.

/// The bytes a case states in hexadecimal, two digits to a byte.
private func bytesOf(_ hexadecimal: String) throws -> Data {
  Data(
    try hexadecimal.split(separator: " ").map { digits in
      try #require(UInt8(digits, radix: 16), "\(digits) is no byte in hexadecimal")
    })
}

@Test func everyBinaryIsReadAndWrittenAsItsCaseStates() throws {
  let cases = try required(Spec.read("json/binary-cases.json").object, "cases").array
  #expect(!cases.isEmpty, "binary-cases.json states no case")
  for value in cases {
    let row = try value.object
    let why = try required(row, "why").text
    let text = try required(row, "text").text
    let representation: JSONValue = .object([
      "data": .string(text), "contentType": .string("application/octet-stream"),
    ])
    let stated = try required(row, "bytes")
    if stated == .null {
      #expect(
        throws: Fault(member: "data", reason: .malformed), "\(why)"
      ) { try readAs(ResourceRepresentation.self, representation) }
      continue
    }
    let bytes = try bytesOf(stated.text)
    let read = try readAs(ResourceRepresentation.self, representation)
    #expect(read.data.value == bytes, "\(why): \(text) is read as \(Array(read.data.value))")
    let written = try JSONDecoder().decode(
      JSONValue.self,
      from: wireJSON(
        ResourceRepresentation(data: Binary(bytes), contentType: "application/octet-stream")))
    #expect(
      try required(written.object, "data") == .string(text), "\(why): \(Array(bytes)) is written")
  }
}
