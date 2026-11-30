import Foundation
import Testing

@testable import Xynolog

/// Every byte one opening of `source` gives, the opening released once read.
func everyByte(of source: ByteSource) async throws -> Data {
  let opened = source.open()
  defer { opened.dispose() }
  var data = Data()
  for try await chunk in opened { data.append(chunk) }
  return data
}

@Test func bytesHeldWholeStateTheirLengthAndGiveEveryOneOfThemAtEachOpening() async throws {
  let data = Data("every byte, at each opening".utf8)
  let source = ByteSource.bytes(data)
  #expect(source.length == Int64(data.count))
  #expect(try await everyByte(of: source) == data)
  #expect(try await everyByte(of: source) == data)
  #expect(try await everyByte(of: .bytes(Data())) == Data())
}
