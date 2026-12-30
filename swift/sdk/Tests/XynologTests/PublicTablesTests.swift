import Foundation
import Synchronization
import Testing
import Xynolog
import XynologProtocolData

// What Protocol states, reached as an application reaches it: through the public API alone. This
// file imports Xynolog without @testable, so a table that is not public fails to compile here.

@Test func anOperationNamesItsChannelsAndTheMembersItsRepliesCarry() {
  let browse = Operations.browseKbRequested
  #expect(browse.request.name == Channels.browseKbRequested.name)
  #expect(bridgedChannels.contains(browse.result.name))
  #expect(bridgedChannels.contains(browse.failure.name))
  #expect(browse.replyNames.allSatisfy { !$0.isEmpty })
}

@Test func everyPersistedEventIsAChannelAndEveryScopedChannelIsDeliveredByScope() {
  #expect(!persistedEventTypes.isEmpty)
  #expect(!resourceScopedChannels.isEmpty)
  #expect(resourceScopedChannels.allSatisfy { !bridgedChannels.contains($0) })
}

@Test func aChannelsFactsArePublic() throws {
  let reply = try #require(channelFacts[Operations.browseKbRequested.result.name])
  guard case .schema(let component) = reply.shape, case .role(let role) = reply.mayEmit else {
    Issue.record("The reply that describes a knowledge base is no schema's, or no role may emit it")
    return
  }
  #expect(reply.validate == component)
  #expect(!role.isEmpty)
  #expect(reply.delivery == .correlated)
  #expect(reply.kind == nil && reply.audience == nil && reply.effect == nil)
  #expect(!reply.inProcess && !reply.instrument && reply.stamps.isEmpty)
  let recorded = try #require(channelFacts[Channels.yieldCreated.name])
  guard case .storedEvent(let payload, let enriched, let stream) = recorded.shape else {
    Issue.record("A resource's creation is no stored event")
    return
  }
  #expect(!payload.isEmpty && !enriched)
  #expect(stream.kind == .resource && stream.namedBy == "/resourceId")
}

@Test func theTimingsAreProtocolsOwn() {
  #expect(Timings.maxReconnectMs > 0)
  #expect(Timings.refreshRetry.attempts > 0)
  #expect(Timings.refreshRetry.initialDelayMs <= Timings.refreshRetry.maxDelayMs)
}

@Test func theGatewaysRoutesAreItsMethodsAndPaths() {
  #expect(GatewayRoute.getHealth.method == "GET")
  #expect(GatewayRoute.getResourceRepresentation.path.contains("{id}"))
  #expect(GatewayMedia.subscribeToBusAnswers == "text/event-stream")
  #expect(!GatewayRequestHeader.idempotencyKey.isEmpty)
  #expect(ResourceUploadField.allCases.contains(.file))
  #expect(RepresentationUploadField.allCases.contains(.file))
  #expect(MessageUploadField.allCases.contains(.file))
  #expect(GivenTextUploadField.allCases.contains(.file))
  #expect(!GatewayQueryParameter.checksum.isEmpty)
  #expect(clientSecretForm(clientId: "a", clientSecret: "b").contains { $0.1 == "a" })
}

@Test func theControlApiNamesEachMethodAndNotificationByWhatItCarries() {
  let about: ControlMethod<AboutParams, AboutResult> = Control.launcherAbout
  #expect(about.name.hasPrefix("launcher."))
  #expect(!about.exclusive)
  #expect(Control.serviceRun.sends.contains(Control.notificationsServiceStarted.name))
  let cancelled: ControlNotification<Cancelled> = Control.notificationsCancelled
  #expect(cancelled.from == .client)
  #expect(Control.notificationsProgress.from == .launcher)
  #expect(!ControlErrorCode.allCases.isEmpty)
}

@Test func theSpecsTablesAndFieldsArePublic() {
  #expect(!telemetrySpans.isEmpty)
  #expect(!telemetryMetrics.isEmpty)
  #expect(!oauthClients.isEmpty)
  #expect(!mediaTypes.isEmpty)
  #expect(!encodings.isEmpty)
  #expect(!cacheQueries.isEmpty)
  #expect(!credentialNames.isEmpty)
  #expect(!extensionAliases.isEmpty)
  #expect(locales.allSatisfy { !$0.code.isEmpty && !$0.englishName.isEmpty })
  #expect(traceField.hasPrefix("_"))
  #expect(userField.hasPrefix("_"))
  #expect(!signInLockName.isEmpty)
  #expect(!attributeBusChannel.isEmpty)
  #expect(!serviceTables.isEmpty)
  _ = (signInScope, ownerOnlyDirectory, ownerOnlyFile, retryRules)
}

@Test func aResourcesReadersArePublic() throws {
  let resource = try ResourceDescriptor(
    context: .text("https://schema.org"), id: ResourceId("res-1"), name: "A picture",
    representations: .list([
      Representation(mediaType: "text/plain", checksum: "9f86d081", rel: .source),
      Representation(mediaType: "image/png", checksum: "9f86d081", rel: .display),
    ]), entityTypes: ["Person"])
  #expect(primaryRepresentation(resource)?.rel == .display)
  #expect(primaryMediaType(resource) == "image/png")
  #expect(resourceEntityTypes(resource) == ["Person"])
}

/// A transport that delivers what a test feeds it and keeps each emit's channel and correlation id.
private final class Answering: Transport {
  let baseUrl = "http://kb.test"
  let state = Watched<ConnectionState>(.open)
  private let events: Events<Carried>
  private let kept = Mutex<[[String?]]>([])
  init(_ events: Events<Carried>) { self.events = events }
  var emitted: [[String?]] { kept.withLock { $0 } }
  func frames(_ channels: [String]) async throws -> Events<Carried> { events }
  func bridgeInto(_ bus: EventBus) {}
  func subscribeToResource(_ resource: ResourceId) async -> ResourceHold { ResourceHold {} }
  func emit(
    channel: String, payload: [String: JSONValue], scope: ResourceId?, correlationId: String?,
    trace: TraceCarrier?
  ) async throws -> Int? {
    kept.withLock { $0.append([channel, correlationId]) }
    return 1
  }
  func request(
    operation: String, payload: [String: JSONValue], trace: TraceCarrier?,
    enqueued: (@Sendable () -> Void)?
  ) async throws -> ReceivedFrame {
    throw BusRequestError(.busRejected, "\(operation) is not asked here")
  }
  func tellFailures(to listener: @escaping @Sendable (TransportError) -> Void) {}
  func dispose() { events.dispose() }
}

@Test func aServiceAnswersAnOperationsRequestOnItsReplyChannelUnderItsCorrelationId() async throws {
  let operation = Operations.browseKbRequested
  let (stream, feed) = AsyncThrowingStream<Carried, any Error>.makeStream()
  let transport = Answering(Events(stream, stop: { feed.finish() }))
  let bus = Bus(transport, timing: ClientTiming())
  var requests = try await bus.frames(operation.request).makeAsyncIterator()
  feed.yield(
    .frame(ReceivedFrame(channel: operation.request.name, correlationId: "c-1", payload: [:])))
  guard case .delivered(let request) = try await requests.next() else {
    Issue.record("The request was not delivered")
    return
  }
  _ = try await bus.emit(
    operation.failure, CommandError(message: "Not served here"),
    correlationId: request.correlationId)
  #expect(transport.emitted == [[operation.failure.name, "c-1"]])
}

@Test func aValueIsHeldToASchemaByName() {
  let fault = faultOf("CommandError", .object([:]))
  #expect(fault?.member == "message")
  #expect(fault?.reason == .lacks)
  #expect(faultOf("CommandError", .object(["message": .string("No")])) == nil)
}

@Test func theJobRuleRetriesTheStatusItRetriesFrom() throws {
  let rules = try ProtocolData.retryRules(Checkout.tree)
  #expect(
    RetryContext.job.retryable(
      status: rules.job.statusFrom.value, method: nil, keyed: false, code: nil))
}

@Test func everyRetryRuleProtocolStatesIsAContext() throws {
  let rules = try encoded(ProtocolData.retryRules(Checkout.tree)).object.keys.filter {
    !$0.hasPrefix("$")
  }
  #expect(Set(RetryContext.allCases.map(\.rawValue)) == Set(rules))
}
