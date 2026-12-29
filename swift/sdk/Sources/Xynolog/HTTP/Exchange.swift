import AsyncHTTPClient
import Foundation
import OpenTelemetryApi

/// The one further sending the transport rule allows an HTTP request that is neither the stream
/// nor an emit, and the wait before it.
struct OneResend {
  let method: String
  let keyed: Bool
  let clock: any Clock<Duration>
  private var spent: Bool
  init(method: String, keyed: Bool, clock: any Clock<Duration>) {
    self.method = method
    self.keyed = keyed
    self.clock = clock
    spent = false
  }
  mutating func after(_ refusal: TransportError) async throws -> Bool {
    try await take(
      status: refusal.status, pauseMs: max(Timings.requestRetryPauseMs, refusal.retryAfterMs ?? 0))
  }
  /// An attempt that got no answer is asked about as a 503: the gateway may be recovering.
  mutating func afterNoAnswer() async throws -> Bool {
    try await take(status: 503, pauseMs: Timings.requestRetryPauseMs)
  }
  private mutating func take(status: Int?, pauseMs: Int) async throws -> Bool {
    guard !spent,
      RetryContext.transport.retryable(
        status: status, method: method, keyed: keyed, code: nil)
    else { return false }
    spent = true
    try await sleepMilliseconds(pauseMs, on: clock)
    return true
  }
}

extension HttpTransport {
  func owned<Value: Sendable>(
    _ operation: @escaping @Sendable (isolated HttpTransport) async throws -> Value
  ) async throws -> Value {
    let id = UUID()
    let task = spawn(on: self, operation)
    lifetime.keep(task, id: id)
    defer { lifetime.forget(id) }
    return try await withTaskCancellationHandler {
      try await task.value
    } onCancel: {
      task.cancel()
    }
  }
  struct Exchange: Sendable {
    let response: HTTPClientResponse
    /// What is left of the request's deadline, which the read of its body keeps.
    let remaining: @Sendable () -> Duration
  }
  /// A refusal of the gateway's: the failure it is, and its body, nil when it could not be read.
  struct Refused: Error {
    let failure: TransportError
    let body: Data?
  }
  static func refusal(
    _ response: HTTPClientResponse, path: String, deadlineMs: Int, clock: any Clock<Duration>
  ) async -> Refused {
    let data = try? await within(.milliseconds(deadlineMs), on: clock) {
      try await waitingOnNetwork(.body) {
        var data = Data()
        for try await chunk in response.body { data.append(contentsOf: chunk.readableBytesView) }
        return data
      }
    }
    let body = data.flatMap { try? readJSON(ErrorResponse.self, from: $0) }
    let status = Int(response.status.code)
    let code = transportErrorCode(for: status, limit: body?.code)
    let message = path + " \(status)" + (body.map { ": " + $0.error } ?? "")
    let failure = TransportError(
      code, message, status: status,
      retryAfterMs: retryAfterMs(response.headers.first(name: GatewayResponseHeader.retryAfter)))
    return Refused(failure: failure, body: data)
  }
  /// As ``begun(method:path:body:contentType:accept:authenticated:trace:)``, a refusal reported and
  /// thrown.
  func begin(
    method: String, path: String, body: Data? = nil, contentType: String? = nil,
    accept: String? = nil, authenticated: Bool = true, trace: [String: String]? = nil
  ) async throws -> Exchange {
    switch try await begun(
      method: method, path: path, body: body, contentType: contentType, accept: accept,
      authenticated: authenticated, trace: trace)
    {
    case .success(let exchange): return exchange
    case .failure(let refused):
      failureEvents.yield(refused.failure)
      throw refused.failure
    }
  }
  /// Sends a request, and gives its answer once it has begun, or the gateway's refusal of it. A
  /// refusal is not reported: some are answers, and the caller reports one that is none.
  func begun(
    method: String, path: String, body: Data? = nil, contentType: String? = nil,
    accept: String? = nil, authenticated: Bool = true, trace: [String: String]? = nil
  ) async throws -> Result<Exchange, Refused> {
    var credential = authenticated ? token : nil
    var renewed = false
    var resend = OneResend(method: method, keyed: false, clock: clock)
    while true {
      try Task.checkCancellation()
      if lifetime.ended { throw CancellationError() }
      let deadline = Duration.milliseconds(timing.httpRequestTimeoutMs)
      let elapsed = stopwatch(clock)
      var request = HTTPClientRequest(url: baseUrl + path)
      request.method = .RAW(value: method)
      let propagation =
        trace ?? OpenTelemetry.instance.contextProvider.activeSpan.map(traceCarrier) ?? [:]
      for (key, value) in propagation { request.headers.add(name: key, value: value) }
      if let credential {
        request.headers.add(name: "Authorization", value: "Bearer " + credential)
      }
      if let contentType { request.headers.add(name: "Content-Type", value: contentType) }
      if let accept { request.headers.add(name: "Accept", value: accept) }
      if let body { request.body = .bytes(body) }
      do {
        let http = self.http
        let response = try await within(deadline, on: clock) { [request] in
          try await waitingOnNetwork(.head) {
            try await http.execute(request, deadline: .distantFuture)
          }
        }
        if (200..<300).contains(Int(response.status.code)) {
          return .success(Exchange(response: response, remaining: { deadline - elapsed() }))
        }
        let refused = await Self.refusal(
          response, path: path, deadlineMs: timing.httpRequestTimeoutMs, clock: clock)
        if refused.failure.reason == .unauthorized {
          if authenticated, !renewed {
            renewed = true
            if let replacement = try await renew(refused: credential) {
              credential = replacement
              continue
            }
          }
        } else if try await resend.after(refused.failure) {
          continue
        }
        return .failure(refused)
      } catch is CancellationError { throw CancellationError() } catch let error as TransportError {
        failureEvents.yield(error)
        throw error
      } catch {
        if Task.isCancelled || lifetime.ended { throw CancellationError() }
        if !(error is RequestDeadline), try await resend.afterNoAnswer() { continue }
        let failure = TransportError(
          .unavailable,
          "\(method) \(path) got no answer"
            + unanswered(error, within: timing.httpRequestTimeoutMs))
        failureEvents.yield(failure)
        throw failure
      }
    }
  }
  func answer<Value: Decodable & Sendable>(
    _ type: Value.Type, method: String, path: String,
    body: Data? = nil, contentType: String? = nil, accept: String? = nil,
    authenticated: Bool = true, trace: [String: String]? = nil
  ) async throws -> Value {
    try await owned { owner in
      try await owner.decodeAnswer(
        type, method: method, path: path, body: body, contentType: contentType, accept: accept,
        authenticated: authenticated, trace: trace)
    }
  }
  private func decodeAnswer<Value: Decodable & Sendable>(
    _ type: Value.Type, method: String, path: String,
    body: Data?, contentType: String?, accept: String?, authenticated: Bool,
    trace: [String: String]?
  ) async throws -> Value {
    let exchange = try await begin(
      method: method, path: path, body: body, contentType: contentType, accept: accept,
      authenticated: authenticated, trace: trace)
    let response = exchange.response
    do {
      let read: @Sendable () async throws -> Data = {
        try await waitingOnNetwork(.body) {
          var data = Data()
          for try await chunk in response.body { data.append(contentsOf: chunk.readableBytesView) }
          return data
        }
      }
      let data = try await within(exchange.remaining(), on: clock, operation: read)
      return try readJSON(type, from: data)
    } catch {
      if Task.isCancelled || lifetime.ended { throw CancellationError() }
      let failure =
        error is RequestDeadline
        ? TransportError(
          .unavailable, "\(method) \(path) got no answer within \(timing.httpRequestTimeoutMs)ms")
        : TransportError(.error, "\(method) \(path) answered invalid \(type): \(error)")
      failureEvents.yield(failure)
      throw failure
    }
  }
  public func getCurrentUser() async throws -> UserResponse {
    try await answer(
      UserResponse.self, method: GatewayRoute.getCurrentUser.method,
      path: GatewayRoute.getCurrentUser.path)
  }
  public func getStatus() async throws -> StatusResponse {
    try await answer(
      StatusResponse.self, method: GatewayRoute.getStatus.method, path: GatewayRoute.getStatus.path)
  }
  public func healthCheck() async throws -> HealthResponse {
    try await answer(
      HealthResponse.self, method: GatewayRoute.getHealth.method, path: GatewayRoute.getHealth.path)
  }
  public func getProtectedResourceMetadata() async throws -> ProtectedResourceMetadata {
    try await answer(
      ProtectedResourceMetadata.self, method: GatewayRoute.getProtectedResourceMetadata.method,
      path: GatewayRoute.getProtectedResourceMetadata.path, authenticated: false)
  }
  public func getMediaUrl(_ resource: ResourceId, checksum: String) async throws -> MediaUrl {
    let minted = try await answer(
      MediaTokenResponse.self, method: GatewayRoute.createMediaToken.method,
      path: GatewayRoute.createMediaToken.path,
      body: wireJSON(MediaTokenRequest(resourceId: resource, checksum: checksum)),
      contentType: GatewayMedia.createMediaTokenSends)
    let path = GatewayRoute.getResourceRepresentationWithMediaToken.path(
      for: resource, checksum: checksum)
    let token = encodeUriComponent(minted.token)
    return MediaUrl(
      url: "\(baseUrl)\(path)&\(GatewayQueryParameter.mediaToken)=\(token)",
      expiresInSeconds: minted.expiresInSeconds)
  }

  public func emit(
    channel: String, payload: [String: JSONValue], scope: ResourceId?, correlationId: String?,
    trace: TraceCarrier?
  ) async throws -> Int? {
    try await awaitEmission(
      enqueueEmission(
        channel: channel, payload: payload, scope: scope, correlationId: correlationId,
        parent: trace.map(propagated) ?? [:]))
  }
  /// An emit that `awaitsReply` is a request's: it is sent once the stream its reply comes on is
  /// open, and no attempt of it is made after its reply has come.
  func enqueueEmission(
    channel: String, payload: [String: JSONValue], scope: ResourceId? = nil,
    correlationId: String?, awaitsReply: Bool = false, parent: [String: String]
  ) -> Task<Int?, any Error> {
    let previous = emitTail
    let id = UUID()
    let life = lifetime
    let task = spawn(on: self) { transport in
      defer { life.forget(id) }
      if let previous { await previous.value }
      try Task.checkCancellation()
      if awaitsReply { try await transport.waitUntilOpen() }
      return try await transport.send(
        channel: channel, payload: payload, scope: scope, correlationId: correlationId,
        awaitsReply: awaitsReply, parent: parent)
    }
    emitTail = spawn { _ = try? await task.value }
    life.keep(task, id: id)
    return task
  }
  func awaitEmission(_ task: Task<Int?, any Error>) async throws -> Int? {
    try await withTaskCancellationHandler {
      try await sharedValue(task, lifetime: lifetime)
    } onCancel: {
      task.cancel()
    }
  }
  func send(
    channel: String, payload: [String: JSONValue], scope: ResourceId?, correlationId: String?,
    awaitsReply: Bool, parent: [String: String]
  ) async throws -> Int? {
    let emission = transportSpan(.busEmitChannel, channel: channel, scope: scope, parent: parent)
    defer { emission.end() }
    sent(channel: channel, scope: scope)
    let trace = traceCarrier(emission)
    BusLog.line(
      .emit, channel: channel, payload: payload, scope: scope, correlationID: correlationId,
      traceparent: trace["traceparent"])
    let body = try wireJSON(
      BusEmitRequest(
        channel: channel, payload: payload, scope: scope, clientId: clientID,
        correlationId: correlationId))
    let idempotencyKey = UUID().uuidString
    var credential = token
    var renewed = false
    var attempts = 1
    var cap = timing.emitRetry.initialDelayMs
    let awaited = awaitsReply ? correlationId : nil
    defer { if let awaited { attempting.removeValue(forKey: awaited) } }
    while true {
      try Task.checkCancellation()
      if lifetime.ended { throw CancellationError() }
      var request = HTTPClientRequest(url: baseUrl + GatewayRoute.emitOnBus.path)
      request.method = .RAW(value: GatewayRoute.emitOnBus.method)
      request.headers.add(name: "Content-Type", value: GatewayMedia.emitOnBusSends)
      request.headers.add(name: GatewayRequestHeader.idempotencyKey, value: idempotencyKey)
      if let credential {
        request.headers.add(name: "Authorization", value: "Bearer " + credential)
      }
      for (key, value) in trace { request.headers.add(name: key, value: value) }
      request.body = .bytes(body)
      if let awaited { attempting[awaited] = false }
      let failure: TransportError
      do {
        let http = self.http
        let clock = self.clock
        let accepted = try await within(.milliseconds(Timings.emitTimeoutMs), on: clock) {
          [request] in
          let response = try await waitingOnNetwork(.head) {
            try await http.execute(request, deadline: .distantFuture)
          }
          if !(200..<300).contains(Int(response.status.code)) {
            throw await Self.refusal(
              response, path: GatewayRoute.emitOnBus.path,
              deadlineMs: self.timing.httpRequestTimeoutMs,
              clock: clock
            ).failure
          }
          let data = try await waitingOnNetwork(.body) {
            var data = Data()
            for try await chunk in response.body {
              data.append(contentsOf: chunk.readableBytesView)
            }
            return data
          }
          return try readJSON(BusEmitAccepted.self, from: data)
        }
        return accepted.subscribers
      } catch let error as TransportError { failure = error } catch {
        if Task.isCancelled || lifetime.ended { throw CancellationError() }
        failure = TransportError(
          .unavailable,
          "\(GatewayRoute.emitOnBus.path) got no answer"
            + unanswered(error, within: Timings.emitTimeoutMs))
      }
      let replied = awaited.flatMap { attempting.removeValue(forKey: $0) } ?? false
      if failure.reason == .unauthorized {
        if !renewed, !replied {
          renewed = true
          if let replacement = try await renew(refused: credential) {
            credential = replacement
            attempts = 1
            cap = timing.emitRetry.initialDelayMs
            continue
          }
        }
        failureEvents.yield(failure)
        throw failure
      }
      if replied || attempts >= timing.emitRetry.attempts
        || (failure.status != nil
          && !RetryContext.boot.retryable(
            status: failure.status, method: GatewayRoute.emitOnBus.method, keyed: true, code: nil))
      {
        failureEvents.yield(failure)
        throw failure
      }
      try await sleepMilliseconds(
        max(equalJitter(cap, from: random), failure.retryAfterMs ?? 0), on: clock)
      cap = min(cap * 2, timing.emitRetry.maxDelayMs)
      attempts += 1
    }
  }
}
