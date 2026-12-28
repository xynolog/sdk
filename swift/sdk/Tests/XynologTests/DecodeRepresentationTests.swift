import Foundation
import Testing
import XynologProtocolData

@testable import Xynolog

private func dataFromHex(_ hex: String) throws -> Data {
  try Data(hex.split(separator: " ").map { try #require(UInt8($0, radix: 16)) })
}

private func checkDecode(
  _ bytes: Data, contentType: String, expected: String?, refused: String?
) throws {
  do {
    let actual = try decodeRepresentation(bytes, contentType: contentType)
    #expect(refused == nil, "\(contentType)")
    #expect(
      actual.unicodeScalars.map(\.value) == expected?.unicodeScalars.map(\.value), "\(contentType)")
  } catch let error as TransportError {
    let name = try #require(refused, "\(contentType): \(error)")
    #expect(error.reason == .error)
    #expect(name.isEmpty || error.description.contains(name), "\(error)")
  }
}

@Test func decodesResourceBytesByTheSharedContentTypeAndBOMCases() throws {
  for row in try ProtocolData.textDecodeCases(Checkout.tree).cases {
    switch row {
    case .text(let row):
      try checkDecode(
        dataFromHex(row.bytes), contentType: row.contentType, expected: row.text, refused: nil)
    case .refused(let row):
      try checkDecode(
        dataFromHex(row.bytes), contentType: row.contentType, expected: nil, refused: row.refused)
    }
  }
}

@Test func decodesEverySharedEncodingLabelAndSingleByteMapping() throws {
  for row in try ProtocolData.textEncodingCases(Checkout.tree).cases {
    let labels: [String]
    let bytes: Data
    let expected: String?
    let refuses: Bool
    switch row {
    case .everyByte(let row):
      labels = row.labels
      bytes = Data(UInt8.min...UInt8.max)
      expected = row.everyByte
      refuses = false
    case .bytes(let row):
      labels = row.labels
      bytes = try dataFromHex(row.bytes)
      expected = row.text
      refuses = false
    case .refused(let row):
      labels = row.labels
      bytes = Data([0xEF, 0xBB, 0xBF, 0x61])
      expected = nil
      refuses = true
    }
    for label in labels {
      try checkDecode(
        bytes, contentType: "text/plain; charset=\" \(label.uppercased())\t\"",
        expected: expected, refused: refuses ? label.uppercased() : nil)
    }
  }
}
