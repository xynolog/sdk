import Foundation

extension ByteSource {
  /// Bytes held whole: each opening gives every one of them, and their length is stated.
  public static func bytes(_ data: Data) -> ByteSource {
    ByteSource(
      open: {
        let (stream, continuation) = AsyncThrowingStream<Data, any Error>.makeStream()
        if !data.isEmpty { continuation.yield(data) }
        continuation.finish()
        return Events(stream, stop: { continuation.finish() })
      }, length: Int64(data.count))
  }
}
