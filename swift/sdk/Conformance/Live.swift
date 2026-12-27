import AsyncHTTPClient
import Foundation
import Xynolog

private struct Query: Sendable {
  let fresh: @Sendable () async throws -> JSONValue
  let invalidate: @Sendable () async -> Void
  let observe: @Sendable (String, Output, AsyncStream<Void>.Continuation) async -> Void

  init<Value: Encodable & Sendable>(_ cache: Cached<Value>) {
    fresh = { try await encoded(cache.fresh()) }
    invalidate = { await cache.invalidate() }
    observe = { name, output, first in
      defer { first.finish() }
      for await state in cache {
        let written: ConformanceDriverLineEmissionEmissionState
        switch state {
        case .pending: written = .pending(ConformanceDriverLineEmissionEmissionStatePending())
        case .ready(let value):
          do {
            written = .ready(
              ConformanceDriverLineEmissionEmissionStateReady(value: try encoded(value)))
          } catch {
            written = .failed(
              ConformanceDriverLineEmissionEmissionStateFailed(error: failure(error)))
          }
        case .failed(let error):
          written = .failed(ConformanceDriverLineEmissionEmissionStateFailed(error: failure(error)))
        }
        await output.emission(name, written)
        first.yield()
      }
      if !Task.isCancelled {
        await output.say(.completed(ConformanceDriverLineCompleted(completed: name)))
      }
    }
  }
}

extension Output {
  fileprivate func emission(
    _ observer: String, _ state: ConformanceDriverLineEmissionEmissionState
  ) {
    say(
      .emission(
        ConformanceDriverLineEmission(
          emission: ConformanceDriverLineEmissionEmission(observer: observer, state: state))))
  }
}

private func decode<Value: Decodable>(_ type: Value.Type, _ value: [String: JSONValue]) throws
  -> Value
{
  try JSONDecoder().decode(type, from: JSONEncoder().encode(value))
}

/// The query's `filters`, read as `Filters`; none when it names none.
private func filters<Filters: Decodable>(_ query: [String: JSONValue], as type: Filters.Type)
  throws -> Filters?
{
  guard query["filters"] != nil else { return nil }
  do {
    return try decode(type, query.object("filters"))
  } catch { throw Misuse(description: "The filters are invalid: \(error)") }
}

private func namedQuery(_ client: XynologClient, _ query: [String: JSONValue]) throws -> Query {
  switch try query.text("query") {
  case "resource": return try Query(client.browse.resource(ResourceId(query.text("resource"))))
  case "annotations":
    return try Query(client.browse.annotations(ResourceId(query.text("resource"))))
  case "annotation":
    return try Query(
      client.browse.annotation(
        resourceId: ResourceId(query.text("resource")),
        annotationId: AnnotationId(query.text("annotation"))))
  case "events": return try Query(client.browse.events(ResourceId(query.text("resource"))))
  case "referencedBy":
    return try Query(
      client.gather.referencedBy(
        ResourceId(query.text("resource")), filters: filters(query, as: ReferencedByFilters.self)))
  case "conversations":
    return try Query(
      client.browse.conversations(filters: filters(query, as: BrowseConversationsRequest.self)))
  case "conversation":
    return try Query(client.browse.conversation(ConversationId(query.text("conversation"))))
  case "conversationRun":
    return try Query(
      client.browse.conversationRun(
        conversationId: ConversationId(query.text("conversation")),
        runId: RunId(query.text("run"))))
  case "resources":
    return try Query(
      client.browse.resources(filters: filters(query, as: BrowseResourcesRequest.self)))
  case "matchedResources":
    return try Query(
      client.match.resources(
        query.text("search"), filters: filters(query, as: ResourceSearchFilters.self)))
  case "entityTypes": return Query(client.browse.entityTypes())
  case "tagSchemas": return Query(client.browse.tagSchemas())
  case "engines": return Query(client.browse.engines())
  case let name: throw Misuse(description: "No live query named \(name)")
  }
}

actor LiveDriver {
  static let operations: Set<String> = [
    "open", "close", "observe", "unobserve", "fresh", "invalidate", "delete", "addEntityType",
    "addEntityTypes", "addTagSchema", "markDelegate", "yieldDelegate", "anchoredText",
    "sync",
  ]
  static let immediate: Set<String> = [
    "observe", "unobserve", "invalidate", "markDelegate", "yieldDelegate",
  ]

  let output: Output
  let http: HTTPClient
  let storage = MemorySessionStorage()
  var client: XynologClient?
  /// Ends the failures the client's transport told, once it is disposed.
  var telling: AsyncStream<TransportError>.Continuation?
  var closed = true
  var observers: [String: Task<Void, Never>] = [:]
  var reporters: [Task<Void, Never>] = []

  init(output: Output, http: HTTPClient) {
    self.output = output
    self.http = http
  }

  private func current() throws -> XynologClient {
    guard let client else { throw Misuse(description: "No client is open") }
    return client
  }

  private func open(_ args: [String: JSONValue]) async throws {
    guard closed else { throw Misuse(description: "A client is already open") }
    let timing = try timings(args.timingRows())
    try refuseUnheld(timing.rest)
    let driver = try UserId("did:web:conformance.example:users:driver")
    let persistence =
      try args.optionalBool("persist") == true
      ? CachePersistence(storage: storage, kbId: "conformance", personKey: personKey(driver)) : nil
    let transport = HttpTransport(
      baseUrl: try args.text("baseUrl"), httpClient: http, token: try args.text("token"),
      channels: bridgedChannels, timing: timing.transport)
    let (failures, telling) = failuresTold(by: transport)
    do {
      client = try await XynologClient(
        transport: transport, gateway: transport, timing: timing.client, persistence: persistence)
    } catch {
      transport.dispose()
      throw error
    }
    self.telling = telling
    closed = false
    let output = output
    reporters = [
      Task {
        for await state in transport.state {
          await output.say(.state(ConformanceDriverLineState(state: state.rawValue)))
        }
      },
      Task {
        for await error in failures {
          await output.say(.errorStream(ConformanceDriverLineErrorStream(error: failure(error))))
        }
      },
    ]
  }

  private func free(_ args: [String: JSONValue]) throws -> String {
    let observer = try args.text("observer")
    guard observers[observer] == nil else { throw Misuse(description: "\(observer) is observing") }
    return observer
  }

  private func follow<Value: Encodable & Sendable>(
    _ observer: String, _ job: Delegation<Value>
  ) {
    let output = output
    observers[observer] = Task {
      do {
        for try await event in job {
          let kind: String
          let data: JSONValue
          switch event {
          case .created(let value):
            kind = "created"
            data = try encoded(value)
          case .progress(let value):
            kind = "progress"
            data = try encoded(value)
          case .failed(let value):
            kind = "failed"
            data = try encoded(value)
          case .refused(let value):
            kind = "refused"
            data = try encoded(value)
          case .complete(let value):
            kind = "complete"
            data = try encoded(value)
          }
          await output.emission(
            observer,
            .ready(
              ConformanceDriverLineEmissionEmissionStateReady(
                value: .object(["kind": .string(kind), "data": data]))))
        }
      } catch {
        if !Task.isCancelled {
          await output.emission(
            observer,
            .failed(ConformanceDriverLineEmissionEmissionStateFailed(error: failure(error))))
        }
      }
      if !Task.isCancelled {
        await output.say(.completed(ConformanceDriverLineCompleted(completed: observer)))
      }
    }
  }

  func run(_ op: String, args: [String: JSONValue]) async throws -> JSONValue {
    switch op {
    case "open": try await open(args)
    case "close":
      try current().dispose()
      telling?.finish()
      closed = true
      for reporter in reporters { await reporter.value }
      for observer in observers.values { await observer.value }
      reporters.removeAll()
      observers.removeAll()
    case "observe":
      let observer = try free(args)
      let query = try namedQuery(current(), args.object("query"))
      let (first, signal) = AsyncStream<Void>.makeStream(bufferingPolicy: .bufferingNewest(1))
      let output = output
      observers[observer] = Task { await query.observe(observer, output, signal) }
      var initial = first.makeAsyncIterator()
      _ = await initial.next()
    case "unobserve":
      let observer = try args.text("observer")
      guard let task = observers.removeValue(forKey: observer) else {
        throw Misuse(description: "\(observer) is not observing")
      }
      task.cancel()
      await task.value
    case "fresh":
      return try await .object(["value": namedQuery(current(), args.object("query")).fresh()])
    case "invalidate":
      try await namedQuery(current(), args.object("query")).invalidate()
    case "delete":
      try await current().mark.delete(
        resourceId: ResourceId(args.text("resource")),
        annotationId: AnnotationId(args.text("annotation")))
    case "addEntityType":
      return try await .object([
        "value": .bool(current().frame.addEntityType(args.text("type")))
      ])
    case "addEntityTypes":
      return try await .object([
        "value": .array(
          current().frame.addEntityTypes(args.texts("types")).map { .string($0) })
      ])
    case "addTagSchema":
      return try await .object([
        "value": .bool(
          current().frame.addTagSchema(decode(TagSchema.self, args.object("schema"))))
      ])
    case "markDelegate":
      let observer = try free(args)
      let job = try current().mark.delegate(
        resourceId: ResourceId(args.text("resource")),
        params: decode(MarkJobParams.self, args.object("params")))
      follow(observer, job)
    case "yieldDelegate":
      let observer = try free(args)
      let job = try current().yield.delegate(
        decode(GenerationJobParams.self, args.object("params")),
        stallDeadlineMs: args.integer("stallDeadlineMs"))
      follow(observer, job)
    case "anchoredText":
      return try await .object([
        "value": encoded(
          current().browse.resourceAnchoredText(ResourceId(args.text("resource"))))
      ])
    case "sync": break
    default: throw Misuse(description: "Unknown live operation \(op)")
    }
    return .null
  }

  func finish() async {
    client?.dispose()
    let tasks = Array(observers.values) + reporters
    for task in tasks { task.cancel() }
    for task in tasks { await task.value }
  }
}
