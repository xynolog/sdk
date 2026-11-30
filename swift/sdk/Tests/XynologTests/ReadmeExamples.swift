// README examples begin
import AsyncHTTPClient
import Xynolog

func readFirstResource(
  _ resource: ResourceId, in kb: KbTarget,
  showCode: @Sendable (DeviceCode) -> Void
) async throws -> ResourceDescriptor {
  let http = HTTPClient(eventLoopGroupProvider: .singleton)
  let kept = MemorySignIn()
  let descriptor: ResourceDescriptor
  do {
    try await signInDevice(
      kb: kb, kept: kept, httpClient: http, timing: TransportTiming(), onCode: showCode)
    let opened = try await sessionFromKept(
      kb: kb, kept: kept, httpClient: http, clientTiming: ClientTiming(),
      transportTiming: TransportTiming())
    defer { opened.dispose() }
    try await opened.session.ready()
    descriptor = try await opened.client.browse.resource(resource).fresh()
  } catch {
    try? await http.shutdown()
    throw error
  }
  try await http.shutdown()
  return descriptor
}
// README examples end

// README examples begin
func generate(
  from resource: ResourceId, using client: XynologClient
) async throws -> YieldJobCompleteCommand {
  let context = try await client.gather.resource(resource)
  let run = try client.yield.delegate(
    params: GenerationJobParams(
      title: "Summary", storageUri: "file://summary.md", context: context))
  return try await run.completed()
}
// README examples end

// README examples begin
func watchResource(
  _ resource: ResourceId, using client: XynologClient,
  show: (CacheState<ResourceDescriptor>) -> Void
) async {
  for await state in client.browse.resource(resource) {
    switch state {
    case .pending: show(.pending)
    case .ready(let resource): show(.ready(value: resource))
    case .failed(let error): show(.failed(error: error))
    }
  }
}
// README examples end
