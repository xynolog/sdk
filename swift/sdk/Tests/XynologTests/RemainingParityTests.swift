import Foundation
import Synchronization
import Testing
import XynologTesting

@testable import Xynolog

@Test func cacheStateUnitUsesTheSameQueriesAndDisposesOnlyItsOwnWork() async throws {
  let storage = MemorySessionStorage()
  let persisted = { StoragePersister<String, String>(storage: storage, storageKey: "parity-cache") }
  let calls = Mutex<[String]>([])
  let cache = Cache<String, String>(persister: persisted(), timing: ClientTiming()) { key in
    calls.withLock { $0.append(key) }
    return "value for \(key)"
  }
  let a = cache.observe("a")
  #expect(!(await cache.known("a")))
  #expect(try await cache.fetch("a") == "value for a")
  #expect(await cache.get("a") == "value for a")
  #expect(await cache.keys() == ["a"])
  try await cache.set("b", value: "written")
  #expect(cache.persistencePending())
  // A separate observer is held until disposal.
  let settled = Watched(false)
  let watched = Task {
    var reader = a.makeAsyncIterator()
    guard case .ready(value: "value for a")? = await reader.next() else {
      settled.set(true)
      return false
    }
    settled.set(true)
    if case .some = await reader.next() { return false }
    return true
  }
  try await withinTestDeadline { for await ready in settled where ready { break } }
  cache.dispose()
  cache.dispose()
  #expect(await watched.value)
  #expect(!(await cache.known("a")))
  #expect(!cache.persistencePending())
  let restored = Cache<String, String>(persister: persisted(), timing: ClientTiming()) { _ in
    "fresh"
  }
  defer { restored.dispose() }
  #expect(await restored.get("b") == "written")
  #expect(Set(await restored.keys()) == ["a", "b"])
  try await restored.remove("b", gone: BusRequestError(.busNotFound, "gone"))
  #expect(await restored.get("b") == nil)
  #expect(await restored.known("b"))
}

@Test func sessionStateUnitEndsItsReadoutsAndLeavesItsClientOpen() async throws {
  let test = try await createTestSession(
    TestSessionOptions(
      kb: KbTarget(id: "session", label: "KB", endpoint: registryEndpoint),
      clientTiming: ClientTiming(), transportTiming: TransportTiming()))
  let session = test.opened.session
  let transport = test.transport
  defer { test.opened.dispose() }
  try await session.ready()
  session.dispose()
  session.dispose()
  #expect(try await StateReading(session.token).ended())
  #expect(try await StateReading(session.user).ended())
  #expect(transport.state.value == .open)
  try session.client.bus.emit(Channels.yieldClone, BusEmptyPayload())
}

@Test func aTestSessionGivenNoKnowledgeBaseIsWithTheDefaultOne() async throws {
  let test = try await createTestSession(
    TestSessionOptions(clientTiming: ClientTiming(), transportTiming: TransportTiming()))
  defer { test.opened.dispose() }
  #expect(test.opened.session.kb == OptionDefaults.testingCreateTestSessionKb)
}

private var registryEndpoint: KbEndpoint {
  .httpEndpoint(HttpEndpoint(host: "localhost", port: 4000, protocol: .http))
}

@Test func registrySharesOpenResourcesAndDetectsAChangedKnowledgeBase() async throws {
  let storage = SharedStorage()
  let address = Mutex("example.org")
  let resource = try ResourceId("res-1")
  let description = try registryResource(resource)
  let factory = ScriptedSessions(clientTiming: ClientTiming(), transportTiming: TransportTiming()) {
    _, channel, _ in
    switch channel {
    case Channels.browseKbRequested.name:
      try wirePayload(
        BrowseKbResult(
          response: KbDescription(name: "KB", domain: address.withLock { $0 }, gitBranch: "main")))
    case Channels.browseResourceRequested.name:
      try wirePayload(
        BrowseResourceResult(
          response: BrowseResourceResultResponse(resource: description, lastSequence: 1)))
    default: throw BusRequestError(.busNotFound, "Gone")
    }
  }
  let browser = try await newXynologBrowser(
    XynologBrowserConfig(storage: storage, sessionFactory: factory))
  let peer = try await newXynologBrowser(
    XynologBrowserConfig(storage: storage.context(), sessionFactory: factory))
  let token = try jwt(.object(["exp": .number(Date().timeIntervalSince1970 + 3600)]))
  let session = StoredSession(
    access: AccessToken(token), refresh: "refresh", clientId: "browser", tokenEndpoint: "issuer")
  do {
    let first = try await browser.signedIn(
      SignedIn(
        endpoint: registryEndpoint,
        description: KbDescription(name: "First", domain: "example.org"),
        session: session))
    let id = first.kb.id
    #expect(browser.activeSession.value?.session.kb.id == id)
    try await withinTestDeadline {
      for await opened in browser.activeSession where opened?.session.kb.id == id { break }
      for await bases in peer.knowledgeBases where bases.contains(where: { $0.id == id }) { break }
    }
    // Which knowledge base is active is each registry's own: the peer holds the entry, and
    // activates it itself.
    try await peer.setActiveKb(id)
    try await withinTestDeadline {
      for await opened in peer.activeSession where opened?.session.kb.id == id { break }
    }
    #expect(try await browser.kbSessionStatus(id) == .authenticated)
    try await browser.addOpenResource(resource, name: "Opened")
    try await browser.setLastViewedResource(resource)
    try await withinTestDeadline {
      for await open in peer.openResources where open.first?.id == resource { break }
      for await viewed in peer.lastViewedResource where viewed == resource { break }
    }
    address.withLock { $0 = "elsewhere.example.org" }
    let check = try await browser.readActiveKb()
    if case .conflict = check {} else { Issue.record("Expected a conflict, read \(check)") }
    #expect(browser.openResources.value.map(\.id) == [resource])
    try await browser.signIn(id, session: session)
    let signals = try await withinTestDeadline {
      for await signals in browser.activeSignals {
        guard let signals else { continue }
        for await conflict in signals.kbIdentityConflict {
          if let conflict { return conflict }
        }
      }
      throw ShapeFailure.shape("No identity conflict")
    }
    #expect(signals.expectedDid.value == "did:web:example.org")
    #expect(signals.observedDid.value == "did:web:elsewhere.example.org")
    #expect(browser.openResources.value.isEmpty)
    #expect(browser.lastViewedResource.value == nil)
    let second = try await browser.signedIn(
      SignedIn(
        endpoint: registryEndpoint,
        description: KbDescription(name: "Other", domain: "elsewhere.example.org"),
        session: session, kbId: id))
    #expect(second.kb.id != id)
    #expect(second.expected?.did.value == "did:web:example.org")
    #expect(browser.knowledgeBases.value.count == 2)
    try await browser.signOut(id)
    #expect(try await browser.kbSessionStatus(id) == .signedOut)
    try await withinTestDeadline {
      while await factory.revoked.isEmpty { try await Task.sleep(for: .milliseconds(2)) }
    }
  } catch {
    try? await peer.close()
    try? await browser.close()
    throw error
  }
  try await peer.close()
  try await browser.close()
  #expect(await factory.revoked.count == 1)
}

private func registryResource(_ id: ResourceId) throws -> ResourceDescriptor {
  try decoded(
    ResourceDescriptor.self,
    .object([
      "@context": .string("https://schema.org"), "@id": .string(id.value),
      "name": .string("Resource"),
      "representations": .array([
        .object([
          "mediaType": .string("text/plain"), "checksum": .string("9f86d081"),
          "rel": .string("display"),
        ])
      ]),
    ]))
}

@Test func testingProductChecksLivenessAndDelivery() async throws {
  #expect(faultSchedules(8) == faultSchedules(8))
  let result = try wirePayload(
    BrowseKbResult(response: KbDescription(name: "KB", domain: "example.org")))
  let busRequestTimeoutMs = 500
  let clock = TestClock()
  let executor = CaseExecutor()
  defer { executor.stop() }
  let spec = LivenessSpec(
    setup: { transport in
      let client = try await XynologClient(
        transport: transport, timing: ClientTiming(busRequestTimeoutMs: busRequestTimeoutMs),
        clock: clock)
      let request = spawn { try await client.browse.kb() }
      return LivenessScenario(
        outputs: [{ _ = await request.result }], settlements: [{ _ = await request.result }],
        dispose: { client.dispose() })
    },
    timeout: .milliseconds(busRequestTimeoutMs), retryBudget: 0, cases: 0,
    schedules: [
      [.deliver], [.dropReply], [.delay(.milliseconds(5))], [.duplicateReply], [.rejectEmit],
    ],
    makeResponse: { _, _ in result }, clock: clock)
  try await executor.run {
    let checking = spawn { try await assertLivenessAxioms(spec) }
    // Time moves only once nothing is left to run, to the next instant something sleeps until, so a
    // case's bound falls due only when the case cannot settle before it, however busy the host. No
    // bound here is an hour long, and while the check waits its own deadline is among the sleepers.
    await executor.settle()
    while clock.wakeNext(through: clock.now.advanced(by: .seconds(3600))) {
      await executor.settle()
    }
    // With nothing left to run or wake, the check has ended, or waits on nothing that can end it.
    checking.cancel()
    try await checking.value
  }
  #expect(clock.strays == 0, "sleeps begun off the case's executor")
  let operations = deliveryOps(20, longest: 8)
  try await assertExactlyOnceDelivery(operations) { DeliveryProbe(losesOnTransition: false) }
  await #expect(throws: AxiomViolation.self) {
    try await assertExactlyOnceDelivery([[.write, .transition]]) {
      DeliveryProbe(losesOnTransition: true)
    }
  }
}

private actor DeliveryProbe: DeliverySubject {
  let losesOnTransition: Bool
  var ids: [String] = []

  init(losesOnTransition: Bool) { self.losesOnTransition = losesOnTransition }
  func write(_ eventId: String) { ids.append(eventId) }
  func transition() { if losesOnTransition { ids.removeAll() } }
  func delivered() -> [String] { ids }
}
