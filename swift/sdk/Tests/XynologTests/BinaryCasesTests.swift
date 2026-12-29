import Foundation
import Testing
import XynologProtocolData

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
  let cases = try ProtocolData.jsonBinaryCases(Checkout.tree).cases
  #expect(!cases.isEmpty, "the binary table states no case")
  for row in cases {
    let representation: JSONValue = .object([
      "data": .string(row.text), "contentType": .string("application/octet-stream"),
    ])
    if let stated = row.bytes {
      let bytes = try bytesOf(stated)
      let read = try readAs(ResourceRepresentation.self, representation)
      #expect(
        read.data.value == bytes, "\(row.why): \(row.text) is read as \(Array(read.data.value))")
      let written = try JSONDecoder().decode(
        JSONValue.self,
        from: wireJSON(
          ResourceRepresentation(data: Binary(bytes), contentType: "application/octet-stream")))
      #expect(
        try required(written.object, "data") == .string(row.text),
        "\(row.why): \(Array(bytes)) is written")
    } else {
      #expect(
        throws: Fault(member: "data", reason: .malformed), "\(row.why)"
      ) { try readAs(ResourceRepresentation.self, representation) }
    }
  }
}
