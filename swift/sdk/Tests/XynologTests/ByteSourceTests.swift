import Foundation
import Testing

@testable import Xynolog

/// Every byte `source` gives: a held file's contents, or what one opening of produced bytes gives,
/// the opening released once read.
func everyByte(of source: ByteSource) async throws -> Data {
  switch source {
  case .held(let url): return try Data(contentsOf: url)
  case .produced(let open, _):
    let opened = open()
    defer { opened.dispose() }
    var data = Data()
    for try await chunk in opened { data.append(chunk) }
    return data
  }
}

@Test func bytesHeldWholeStateTheirLengthAndGiveEveryOneOfThemAtEachOpening() async throws {
  let data = Data("every byte, at each opening".utf8)
  let source = byteSourceOf(data)
  guard case .produced(_, let length) = source else {
    throw ShapeFailure.shape("Bytes held whole are a produced source")
  }
  #expect(length == Int64(data.count))
  #expect(try await everyByte(of: source) == data)
  #expect(try await everyByte(of: source) == data)
  #expect(try await everyByte(of: byteSourceOf(Data())) == Data())
}
