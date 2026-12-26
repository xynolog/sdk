import AsyncHTTPClient
import Foundation
import NIOCore
import NIOHTTP1
import NIOPosix
import Synchronization
import Testing

@testable import Xynolog

/// Answers each request as `respond` says, with a status and a JSON body, or, where it says none,
/// closes the connection before any response.
private final class AnsweringHandler: ChannelInboundHandler {
  typealias InboundIn = HTTPServerRequestPart
  typealias OutboundOut = HTTPServerResponsePart
  let respond: @Sendable (String, HTTPHeaders, Data) -> (Int, [String: JSONValue])?
  var head: HTTPRequestHead?
  var body = Data()
  init(_ respond: @escaping @Sendable (String, HTTPHeaders, Data) -> (Int, [String: JSONValue])?) {
    self.respond = respond
  }
  func channelRead(context: ChannelHandlerContext, data: NIOAny) {
    switch unwrapInboundIn(data) {
    case .head(let head):
      self.head = head
      body = Data()
    case .body(let chunk): body.append(contentsOf: chunk.readableBytesView)
    case .end:
      guard let head else { return }
      guard case (let status, let answer)? = respond(head.uri, head.headers, body),
        let encoded = try? JSONEncoder().encode(answer)
      else {
        context.close(promise: nil)
        return
      }
      let response = HTTPResponseHead(
        version: .http1_1, status: HTTPResponseStatus(statusCode: status),
        headers: HTTPHeaders([
          ("Content-Type", "application/json"), ("Content-Length", String(encoded.count)),
        ]))
      context.write(wrapOutboundOut(.head(response)), promise: nil)
      context.write(wrapOutboundOut(.body(.byteBuffer(ByteBuffer(bytes: encoded)))), promise: nil)
      context.writeAndFlush(wrapOutboundOut(.end(nil)), promise: nil)
    }
  }
}
/// Answers each request with a 200 whose head promises a longer body than it sends, then closes the
/// connection, telling `asked` of each request.
private final class BreakingOffHandler: ChannelInboundHandler {
  typealias InboundIn = HTTPServerRequestPart
  typealias OutboundOut = HTTPServerResponsePart
  let asked: @Sendable () -> Void
  init(_ asked: @escaping @Sendable () -> Void) { self.asked = asked }
  func channelRead(context: ChannelHandlerContext, data: NIOAny) {
    guard case .end = unwrapInboundIn(data) else { return }
    asked()
    let begun = ByteBuffer(string: "{\"did\":")
    let response = HTTPResponseHead(
      version: .http1_1, status: .ok,
      headers: HTTPHeaders([
        ("Content-Type", "application/json"), ("Content-Length", String(begun.readableBytes * 8)),
      ]))
    context.write(wrapOutboundOut(.head(response)), promise: nil)
    context.writeAndFlush(wrapOutboundOut(.body(.byteBuffer(begun))), promise: nil)
    context.close(promise: nil)
  }
}
/// A request a server was sent: its path, and the connection it came on, numbered from 0 in the
/// order the server took them.
struct Sent: Equatable, Sendable {
  let path: String
  let connection: Int
}
/// Tells `sent` of each request, and answers it with an empty 200 on its kept-open connection where
/// `sent` says it was the server's first, or else closes its connection before any response.
private final class FirstAnsweringHandler: ChannelInboundHandler {
  typealias InboundIn = HTTPServerRequestPart
  typealias OutboundOut = HTTPServerResponsePart
  let connection: Int
  let sent: @Sendable (Sent) -> Bool
  var head: HTTPRequestHead?
  init(connection: Int, sent: @escaping @Sendable (Sent) -> Bool) {
    self.connection = connection
    self.sent = sent
  }
  func channelRead(context: ChannelHandlerContext, data: NIOAny) {
    switch unwrapInboundIn(data) {
    case .head(let head): self.head = head
    case .body: break
    case .end: answer(context: context)
    }
  }
  private func answer(context: ChannelHandlerContext) {
    guard let head else { return }
    guard sent(Sent(path: head.uri, connection: connection)) else {
      context.close(promise: nil)
      return
    }
    let response = HTTPResponseHead(
      version: .http1_1, status: .ok, headers: HTTPHeaders([("Content-Length", "0")]))
    context.write(wrapOutboundOut(.head(response)), promise: nil)
    context.writeAndFlush(wrapOutboundOut(.end(nil)), promise: nil)
  }
}
/// `run` with the base URL of an HTTP server in this process and a client of it. The server
/// answers the first request it is sent with an empty 200 on a connection it keeps open, so the
/// client pools that connection and sends its next request on it; every later request it reads,
/// and closes its connection before any response. It tells `sent` of each request where it
/// arrives, so a request a library beneath the SDK sends again is told of too.
func firstAnsweringServer<Value: Sendable>(
  sent: @escaping @Sendable (Sent) -> Void,
  run: @Sendable (String, HTTPClient) async throws -> Value
) async throws -> Value {
  let connections = Mutex(0)
  let requests = Mutex(0)
  return try await serving(
    { channel in
      let connection = connections.withLock { taken in
        defer { taken += 1 }
        return taken
      }
      try channel.pipeline.syncOperations.configureHTTPServerPipeline()
      try channel.pipeline.syncOperations.addHandler(
        FirstAnsweringHandler(connection: connection) { request in
          sent(request)
          return requests.withLock { told in
            defer { told += 1 }
            return told == 0
          }
        })
    }, run: run)
}
/// `run` with the base URL of an HTTP server in this process that answers each request as
/// `respond` says (none, the connection closed before any response), and a client of it.
func httpServer<Value: Sendable>(
  _ respond: @escaping @Sendable (String, HTTPHeaders, Data) -> (Int, [String: JSONValue])?,
  run: @Sendable (String, HTTPClient) async throws -> Value
) async throws -> Value {
  try await serving(
    { channel in
      try channel.pipeline.syncOperations.configureHTTPServerPipeline()
      try channel.pipeline.syncOperations.addHandler(AnsweringHandler(respond))
    }, run: run)
}
/// `run` with the base URL of a server in this process that takes every connection, telling
/// `connected` of each, and answers nothing on any, and a client of it.
func silentServer<Value: Sendable>(
  connected: @escaping @Sendable () -> Void,
  run: @Sendable (String, HTTPClient) async throws -> Value
) async throws -> Value {
  try await serving({ _ in connected() }, run: run)
}
/// `run` with the base URL of an HTTP server in this process whose every response breaks off after
/// its status, telling `asked` of each request, and a client of it.
func breakingOffServer<Value: Sendable>(
  asked: @escaping @Sendable () -> Void,
  run: @Sendable (String, HTTPClient) async throws -> Value
) async throws -> Value {
  try await serving(
    { channel in
      try channel.pipeline.syncOperations.configureHTTPServerPipeline()
      try channel.pipeline.syncOperations.addHandler(BreakingOffHandler(asked))
    }, run: run)
}
/// A posted form's fields, by name.
func form(_ data: Data) -> [String: String] {
  Dictionary(
    uniqueKeysWithValues: String(decoding: data, as: UTF8.self).split(separator: "&").map { part in
      let pair = part.split(separator: "=", maxSplits: 1, omittingEmptySubsequences: false)
      return (String(pair[0]), String(pair[1]).removingPercentEncoding ?? String(pair[1]))
    })
}
/// `run` with the base URL of a server in this process whose every connection `pipeline` sets up, and
/// a client of it.
func serving<Value: Sendable>(
  _ pipeline: @escaping @Sendable (any NIOCore.Channel) throws -> Void,
  run: @Sendable (String, HTTPClient) async throws -> Value
) async throws -> Value {
  let channel = try await ServerBootstrap(group: MultiThreadedEventLoopGroup.singleton)
    .childChannelInitializer { channel in
      channel.eventLoop.makeCompletedFuture { try pipeline(channel) }
    }.bind(host: "127.0.0.1", port: 0).get()
  let port = try #require(channel.localAddress?.port)
  let http = HTTPClient(eventLoopGroupProvider: .singleton)
  do {
    let result = try await run("http://127.0.0.1:\(port)", http)
    try await http.shutdown()
    try await channel.close().get()
    return result
  } catch {
    try? await http.shutdown()
    try? await channel.close().get()
    throw error
  }
}
