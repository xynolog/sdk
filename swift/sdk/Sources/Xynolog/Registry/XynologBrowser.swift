import AsyncHTTPClient
import Foundation
import Synchronization

public struct XynologBrowserConfig: Sendable {
  public let storage: any SessionStorage
  public let sessionFactory: any SessionFactory
  let clock: any Clock<Duration>
  let random: RandomSource

  public init(
    storage: any SessionStorage, sessionFactory: any SessionFactory,
    clock: any Clock<Duration> = ContinuousClock(),
    random: any RandomNumberGenerator & Sendable = SystemRandomNumberGenerator()
  ) {
    self.storage = storage
    self.sessionFactory = sessionFactory
    self.clock = clock
    self.random = RandomSource(random)
  }
}

private enum RegistryTask {
  @TaskLocal static var id: UUID?
}

public actor XynologBrowser {
  public nonisolated let storage: any SessionStorage
  public nonisolated let knowledgeBases: Watched<[KnowledgeBase]>
  public nonisolated let activeKbId: Watched<String?>
  public nonisolated let activeSession = Watched<OpenedSession?>(nil)
  public nonisolated let activeSignals = Watched<SessionSignals?>(nil)
  public nonisolated let sessionActivating = Watched(false)
  public nonisolated let openResources = Watched<[OpenResource]>([])
  public nonisolated let lastViewedResource = Watched<ResourceId?>(nil)
  public nonisolated let identityToken = Watched<String?>(nil)
  public nonisolated let bus = EventBus()

  private nonisolated let failures = Broadcast<SessionError>(keepingForFirst: true)
  nonisolated let clock: any Clock<Duration>
  nonisolated let random: RandomSource
  private let factory: any SessionFactory
  private var tasks: [UUID: Task<Void, Never>] = [:]
  private var abandonable: Set<UUID> = []
  private var activation: UUID?
  private var sessionWatch: UUID?
  private var firstFailure: (any Error)?
  /// The task reading each session's errors, by the session's id, while it reads them.
  private var readers: [String: UUID] = [:]
  /// Its errors' end, once it is closing: after its live session has closed, and that session's
  /// errors have been read to their end.
  private var errorsEnd: Task<Void, Never>?
  private var errorsEnded = false
  private var closed = false
  private var started = false
  /// The knowledge bases whose replaced or cleared sign-in's person is being forgotten: none gets a
  /// session until that is done.
  private var forgetting: Set<String> = []
  /// What is open, and last viewed, in each knowledge base, as storage last kept them readably.
  private var openByKb: [String: [OpenResource]] = [:]
  private var viewedByKb: [String: ResourceId] = [:]

  init(_ config: XynologBrowserConfig) throws {
    storage = config.storage
    clock = config.clock
    random = config.random
    factory = config.sessionFactory
    let stored = try loadKnowledgeBases(config.storage)
    knowledgeBases = Watched(stored)
    let active = try config.storage.get(activeKey)
    activeKbId = Watched(stored.first { $0.id == active }?.id ?? stored.first?.id)
  }

  deinit {
    for task in tasks.values { task.cancel() }
    activeSession.value?.dispose()
    activeSignals.value?.dispose()
    finishShown()
    failures.finish()
  }

  func start() throws {
    guard !started, !closed else { return }
    started = true
    try writeActive(activeKbId.value)
    for key in [knowledgeBasesKey, openResourcesByKbKey, lastViewedResourceByKbKey] { watch(key) }
    try readResources()
    activate()
  }

  /// What went wrong: each of its sessions' own errors, each session it could not build, and each
  /// change of its storage it could not read. The first listener is given first the latest
  /// `Timings.errorsKeptForFirstReaderCount` said before it listened; one who comes after they have
  /// ended, nothing.
  public nonisolated func errors() -> Events<SessionError> { failures.listen() }
  public nonisolated func setIdentityToken(_ value: String?) { identityToken.set(value) }

  private func requireOpen() throws {
    guard !closed else {
      throw BusRequestError(.busClosed, "The knowledge-base registry is closed")
    }
  }

  /// Starts `work` as one of the registry's tasks, kept until it ends; the id names it.
  private func registryTask(
    abandonOnClose: Bool = false, _ work: @escaping @Sendable () async -> Void
  ) -> UUID {
    let id = UUID()
    if abandonOnClose { abandonable.insert(id) }
    tasks[id] = spawn { [weak self] in
      await RegistryTask.$id.withValue(id) { await work() }
      await self?.forget(id)
    }
    return id
  }

  private func forget(_ id: UUID) {
    abandonable.remove(id)
    tasks.removeValue(forKey: id)
    readers = readers.filter { $0.value != id }
  }

  @discardableResult
  private func watch(_ key: String) -> UUID? {
    guard let changes = storage.subscribe(key) else { return nil }
    return registryTask { [weak self] in
      for await _ in changes {
        guard !Task.isCancelled else { break }
        await self?.storedChange(key)
      }
    }
  }

  /// Follows what another context writes to `key`, save which knowledge base is active, which is
  /// this registry's own (protocol/specs/src/session/registry-cases.json, WRITTEN ELSEWHERE). It
  /// reads storage, not the change heard, so the order the other context wrote its keys in leaves
  /// the same outcome.
  private func storedChange(_ key: String) {
    guard !closed else { return }
    do {
      switch key {
      case knowledgeBasesKey:
        // Holds what storage holds, writing nothing back. When the active one is gone, the first
        // left is activated, or none, as a removal here does; its sign-in and what was open in it
        // the other context forgot.
        knowledgeBases.set(try loadKnowledgeBases(storage))
        if let id = activeKbId.value, !knowledgeBases.value.contains(where: { $0.id == id }) {
          try chooseActiveKb(knowledgeBases.value.first?.id)
        }
      case openResourcesByKbKey, lastViewedResourceByKbKey: try readResources()
      default:
        // The active one's sign-in. Gone, its session ends and it stays active with none, as a
        // sign-out here leaves it: activating it again opens nothing without one, and watches for
        // the next. Stored while no session of it is held or being made, a session is opened over
        // it. Written anew under a session, the session goes on: its client follows its own.
        guard let id = activeKbId.value, key == sessionKey(id) else { return }
        let signedIn = try storedSession(storage, kbId: id) != nil
        if signedIn {
          if activeSession.value == nil, !sessionActivating.value { activate() }
        } else if activeSession.value != nil || sessionActivating.value {
          activate()
        }
      }
    } catch {
      record(
        SessionError(
          .sessionAuthFailed, "Could not read a storage change: \(error)",
          kbId: kbOfSessionKey(key)))
    }
  }

  private func record(_ error: SessionError) {
    workFailed(error)
    failures.yield(error)
  }

  /// Keeps `error`, which its own work failed with, for its close to raise when it is the first.
  private func workFailed(_ error: any Error) {
    if firstFailure == nil { firstFailure = error }
  }

  private func writeActive(_ id: String?) throws {
    if let id { try storage.set(activeKey, id) } else { try storage.delete(activeKey) }
  }

  private func changeKnowledgeBases(
    _ change: @escaping @Sendable (inout [KnowledgeBase]) throws -> Void
  ) throws {
    try storage.update(knowledgeBasesKey) { text in
      var bases = readKnowledgeBases(text)
      try change(&bases)
      return try storedText(bases)
    }
    knowledgeBases.set(try loadKnowledgeBases(storage))
  }

  public func addKb(
    _ input: NewKnowledgeBase, session: StoredSession
  ) async throws -> KnowledgeBase {
    try requireOpen()
    let kb = KnowledgeBase(
      id: UUID().uuidString, label: input.label, endpoint: input.endpoint, did: input.did,
      lastRead: input.lastRead)
    try storeSession(storage, kbId: kb.id, session: session)
    do {
      try changeKnowledgeBases { $0.append(kb) }
    } catch {
      try? clearStoredSession(storage, kbId: kb.id)
      throw error
    }
    try await setActiveKb(kb.id)
    return kb
  }

  public func removeKb(_ id: String) async throws {
    try requireOpen()
    try requireForgettable(id)
    let old = try swapStoredSession(storage, kbId: id, with: nil)
    revokeInTheBackground(old)
    try forgetResources(id)
    try changeKnowledgeBases { $0.removeAll { $0.id == id } }
    let active = activeKbId.value == id
    try await forgetAfterClosing(old, kbId: id)
    if active {
      try chooseActiveKb(knowledgeBases.value.first?.id)
      try await waitForActivation()
    }
  }

  public func updateKb(_ id: String, label: String? = nil, lastRead: KbRead? = nil) throws {
    try requireOpen()
    try changeKnowledgeBases { bases in
      guard let at = bases.firstIndex(where: { $0.id == id }) else { return }
      if let label { bases[at].label = label }
      if let lastRead { bases[at].lastRead = lastRead }
    }
  }

  public func kbSessionStatus(_ id: String) throws -> KbSessionStatus {
    guard let session = try storedSession(storage, kbId: id) else { return .signedOut }
    return isTokenExpired(session.access.value, now: Date().timeIntervalSince1970)
      ? .expired : .authenticated
  }

  public func setActiveKb(_ id: String?) async throws {
    try chooseActiveKb(id)
    try await waitForActivation()
  }

  private func chooseActiveKb(_ id: String?) throws {
    try requireOpen()
    if let id { try requireRegistered(id) }
    if activeKbId.value == id, activeSession.value != nil || sessionActivating.value { return }
    try writeActive(id)
    activeKbId.set(id)
    projectResources()
    activate()
  }

  private func requireRegistered(_ id: String) throws {
    guard knowledgeBases.value.contains(where: { $0.id == id }) else {
      throw UnknownKbError(kbId: id)
    }
  }

  /// Refuses an id that names nothing to forget: one it holds no entry of, and no sign-in is stored
  /// for. A sign-in stored for an id it holds no entry of, as another context's removal or a write
  /// cut short can leave one, is forgotten all the same.
  private func requireForgettable(_ id: String) throws {
    if knowledgeBases.value.contains(where: { $0.id == id }) { return }
    guard try storage.get(sessionKey(id)) != nil else { throw UnknownKbError(kbId: id) }
  }

  public func signIn(_ id: String, session: StoredSession) async throws {
    try requireOpen()
    try requireRegistered(id)
    let old = try swapStoredSession(storage, kbId: id, with: session)
    try await forgetAfterClosing(old, kbId: id)
    if activeKbId.value == id {
      activate()
    } else {
      try chooseActiveKb(id)
    }
    try await waitForActivation()
  }

  /// Forgets what was kept on the knowledge base `kbId` for the person `old`, the saved sign-in it
  /// just replaced or cleared, named: once kbId's session, when it is the active one, has closed,
  /// its client and then itself, so that nothing it was writing, or writes as it closes, is left.
  private func forgetAfterClosing(_ old: StoredSession?, kbId: String) async throws {
    forgetting.insert(kbId)
    defer { forgetting.remove(kbId) }
    if activeKbId.value == kbId { await deactivate()?.closed() }
    try forgetKept(storage, kbId: kbId, of: old)
  }

  private func waitForActivation() async throws {
    let starting = activation
    guard starting != nil, starting != RegistryTask.id else { return }
    for await running in sessionActivating {
      if !running || activation != starting { break }
    }
    try Task.checkCancellation()
  }

  public func signOut(_ id: String) async throws {
    try requireOpen()
    try requireForgettable(id)
    let old = try swapStoredSession(storage, kbId: id, with: nil)
    knowledgeBases.set(knowledgeBases.value)
    revokeInTheBackground(old)
    try await forgetAfterClosing(old, kbId: id)
    if activeKbId.value == id { activate() }
  }

  /// Revokes `forgotten`, a sign-in a sign-out or a removal just forgot, at its issuer, as a best
  /// effort that nothing waits on: an issuer that refuses or does not answer changes nothing.
  private func revokeInTheBackground(_ forgotten: StoredSession?) {
    guard let forgotten else { return }
    let factory = factory
    _ = registryTask(abandonOnClose: true) { await factory.revoke(forgotten) }
  }

  public func signedIn(_ signed: SignedIn) async throws -> SignInOutcome {
    try requireOpen()
    let did = try kbDid(signed.description.domain).value
    let result = Mutex<SignInOutcome?>(nil)
    let read = lastRead(signed.description)
    try changeKnowledgeBases { bases in
      let atAddress = bases.indices.filter { samePlace(bases[$0].endpoint, signed.endpoint) }
      let believed: KnowledgeBase?
      if let id = signed.kbId {
        believed = bases.first { $0.id == id }
      } else {
        believed = atAddress.count == 1 ? atAddress.first.map { bases[$0] } : nil
      }
      let expected =
        signed.expectedDid.map { Expected(did: $0, name: signed.expectedName) }
        ?? believed.map { Expected(did: $0.did, name: $0.label) }
      let kb: KnowledgeBase
      if let index = atAddress.first(where: { bases[$0].did == did }) {
        bases[index].label = signed.description.name
        bases[index].lastRead = read
        kb = bases[index]
      } else {
        kb = KnowledgeBase(
          id: UUID().uuidString, label: signed.description.name, endpoint: signed.endpoint,
          did: did, lastRead: read)
        bases.append(kb)
      }
      result.withLock { $0 = SignInOutcome(kb: kb, expected: expected) }
    }
    guard let outcome = result.withLock({ $0 }) else {
      throw BusRequestError(.busRejected, "Storage did not register the signed-in knowledge base")
    }
    try await signIn(outcome.kb.id, session: signed.session)
    return outcome
  }

  /// Closes the active knowledge base's session, and gives it.
  @discardableResult
  private func deactivate() -> OpenedSession? {
    if let activation { tasks[activation]?.cancel() }
    if let sessionWatch { tasks[sessionWatch]?.cancel() }
    sessionWatch = nil
    activation = nil
    let closing = activeSession.value
    closing?.dispose()
    activeSignals.value?.dispose()
    activeSession.set(nil)
    activeSignals.set(nil)
    openResources.set([])
    lastViewedResource.set(nil)
    sessionActivating.set(false)
    return closing
  }

  private func activate() {
    deactivate()
    guard !closed, let id = activeKbId.value, !forgetting.contains(id),
      let kb = knowledgeBases.value.first(where: { $0.id == id })
    else { return }
    sessionWatch = watch(sessionKey(id))
    do {
      guard try storedSession(storage, kbId: id) != nil else { return }
    } catch {
      record(SessionError(.sessionConstructFailed, String(describing: error), kbId: id))
      return
    }

    sessionActivating.set(true)
    let signals = SessionSignals()
    let options = SessionFactoryOptions(kb: kb, storage: storage, signals: signals)
    let factory = factory
    let idOfTask = registryTask(abandonOnClose: true) { [weak self] in
      do {
        let opened = try await factory.session(options)
        await self?.read(opened.session, signals: signals)
        if !Task.isCancelled { _ = try? await opened.session.ready() }
        if let self {
          await self.install(opened, signals: signals)
        } else {
          opened.dispose()
          signals.dispose()
        }
      } catch {
        signals.dispose()
        await self?.activationFailed(error, id: id)
      }
    }
    activation = idOfTask
  }

  /// Reads `session`'s errors as their one reader, and so from the first thing it said, until they
  /// end: each of its own it says on the registry's errors. A refusal for lack of permission has no
  /// remedy, and is said through `signals`; any other failure of its transport, a refusal for want
  /// of a valid token among them, is not acted on.
  private func read(_ session: XynologSession, signals: SessionSignals) {
    let errors = session.errors()
    readers[session.id] = registryTask { [weak self] in
      do {
        for try await error in errors {
          if let own = error as? SessionError {
            await self?.said(own)
            continue
          }
          if let failure = error as? TransportError, failure.reason == .forbidden {
            signals.notifyPermissionDenied(failure.description)
          }
        }
      } catch {
        preconditionFailure("A session's errors end without failing: \(error)")
      }
    }
  }

  /// Says `error`, which a session met, on the registry's errors until they end.
  private func said(_ error: SessionError) {
    guard !errorsEnded else { return }
    record(error)
  }

  private func activationFailed(_ error: any Error, id: String) {
    guard !closed, activation == RegistryTask.id else { return }
    sessionActivating.set(false)
    record(SessionError(.sessionConstructFailed, String(describing: error), kbId: id))
  }

  private func install(_ opened: OpenedSession, signals: SessionSignals) async {
    guard !closed, !Task.isCancelled, activation == RegistryTask.id else {
      opened.dispose()
      signals.dispose()
      return
    }
    if let task = RegistryTask.id { abandonable.remove(task) }
    activeSession.set(opened)
    activeSignals.set(signals)
    sessionActivating.set(false)
    projectResources()
    do {
      let read = try await readActiveKb()
      guard !closed, !Task.isCancelled, activeSession.value === opened else { return }
      if case .conflict(let conflict) = read,
        let expected = knowledgeBases.value.first(where: { $0.id == opened.session.kb.id })?.did
      {
        try forgetResources(opened.session.kb.id)
        signals.notifyKbIdentityConflict(
          KbIdentityConflict(expectedDid: expected, observedDid: conflict.observedDid))
      } else {
        try await checkResources(opened)
      }
    } catch {
      if !Task.isCancelled { workFailed(error) }
    }
  }

  public func readActiveKb() async throws -> KbReadVerdict {
    try requireOpen()
    guard let opened = activeSession.value,
      let kb = knowledgeBases.value.first(where: { $0.id == opened.session.kb.id })
    else { return .noVerdict(KbReadVerdictNoVerdict()) }
    let description = try? await opened.client.browse.kb()
    guard !closed, !Task.isCancelled, activeSession.value === opened,
      let description, let did = try? kbDid(description.domain).value
    else { return .noVerdict(KbReadVerdictNoVerdict()) }
    guard did == kb.did else {
      return .conflict(KbReadVerdictConflict(observedDid: did, observedName: description.name))
    }
    try updateKb(kb.id, label: description.name, lastRead: lastRead(description))
    return .recorded(KbReadVerdictRecorded())
  }

  private var liveKbId: String? { activeSession.value?.session.kb.id }

  /// Holds what storage keeps of what is open, and last viewed, in each knowledge base, and shows
  /// the live one's. Text that does not read as what its key keeps, and none, leave what is held as
  /// it is.
  private func readResources() throws {
    if let open = decodedStorage(
      [String: [OpenResource]].self, try storage.get(openResourcesByKbKey))
    {
      openByKb = open
    }
    if let viewed = decodedStorage(
      [String: ResourceId].self, try storage.get(lastViewedResourceByKbKey))
    {
      viewedByKb = viewed
    }
    projectResources()
  }

  private func projectResources() {
    openResources.set(sortOpenResources(liveKbId.flatMap { openByKb[$0] } ?? []))
    lastViewedResource.set(liveKbId.flatMap { viewedByKb[$0] })
  }

  private func mutateResources(_ change: @escaping @Sendable (inout [OpenResource]) -> Void) throws
  {
    try requireOpen()
    guard let id = liveKbId else { return }
    try storage.update(openResourcesByKbKey) { text in
      var open = decodedStorage([String: [OpenResource]].self, text) ?? [:]
      change(&open[id, default: []])
      return try storedText(open)
    }
    try readResources()
  }

  private func setLastViewed(_ resource: ResourceId?, kbId: String) throws {
    try storage.update(lastViewedResourceByKbKey) { text in
      var viewed = decodedStorage([String: ResourceId].self, text) ?? [:]
      viewed[kbId] = resource
      return try storedText(viewed)
    }
    try readResources()
  }

  private func forgetResources(_ kbId: String) throws {
    try storage.update(openResourcesByKbKey) { text in
      var open = decodedStorage([String: [OpenResource]].self, text) ?? [:]
      open.removeValue(forKey: kbId)
      return try storedText(open)
    }
    try setLastViewed(nil, kbId: kbId)
  }

  public func addOpenResource(
    _ id: ResourceId, name: String, mediaType: String? = nil, storageUri: String? = nil
  ) throws {
    try mutateResources { open in
      if let index = open.firstIndex(where: { $0.id == id }) {
        open[index].name = name
        if let mediaType, !mediaType.isEmpty { open[index].mediaType = mediaType }
        if let storageUri, !storageUri.isEmpty { open[index].storageUri = storageUri }
        return
      }
      let now = Int(Date().timeIntervalSince1970 * 1000)
      let lastOrder = max(-1, open.map(\.order).max() ?? -1)
      let order = lastOrder == Int.max ? lastOrder : lastOrder + 1
      open.append(
        OpenResource(
          id: id, name: name, openedAt: now, order: order, mediaType: mediaType,
          storageUri: storageUri))
    }
  }

  public func removeOpenResource(_ id: ResourceId) throws {
    try mutateResources { $0.removeAll { $0.id == id } }
  }

  public func updateOpenResourceName(_ id: ResourceId, name: String) throws {
    try mutateResources { open in
      if let index = open.firstIndex(where: { $0.id == id }) { open[index].name = name }
    }
  }

  public func reorderOpenResources(from: Int, to: Int) throws {
    try mutateResources { open in
      guard open.indices.contains(from), open.indices.contains(to) else { return }
      open = sortOpenResources(open)
      let resource = open.remove(at: from)
      open.insert(resource, at: to)
      for index in open.indices { open[index].order = index }
    }
  }

  public func setLastViewedResource(_ resource: ResourceId?) throws {
    try requireOpen()
    guard let id = liveKbId else { return }
    try setLastViewed(resource, kbId: id)
  }

  private func checkResources(_ opened: OpenedSession) async throws {
    let resources = openResources.value
    guard !resources.isEmpty else { return }
    let checks = await withTaskGroup(of: (ResourceId, TabCheck).self) { group in
      var pending = resources.makeIterator()
      var checks: [ResourceId: TabCheck] = [:]
      func startNext() {
        guard !Task.isCancelled, let resource = pending.next() else { return }
        group.addTask {
          (resource.id, await checkOpenResource(opened.client, id: resource.id))
        }
      }
      for _ in 0..<min(Timings.checksAtOnceCount, resources.count) { startNext() }
      for await (id, check) in group {
        checks[id] = check
        startNext()
      }
      return checks
    }
    guard !closed, !Task.isCancelled, activeSession.value === opened else { return }
    let incarnations = Dictionary(resources.map { ($0.id, $0.openedAt) }, uniquingKeysWith: max)
    try mutateResources { open in
      let current = open.filter { $0.openedAt == incarnations[$0.id] }.map(\.id)
      open = applyTabChecks(open, checks: checks.filter { current.contains($0.key) })
    }
  }

  /// Ends what it shows, and its bus: all but its errors.
  private nonisolated func finishShown() {
    knowledgeBases.finish()
    activeKbId.finish()
    activeSession.finish(with: nil)
    activeSignals.finish(with: nil)
    sessionActivating.finish(with: false)
    openResources.finish()
    lastViewedResource.finish()
    identityToken.finish()
    bus.dispose()
  }

  /// Ends its errors, and stops reading every session's still read.
  private func endErrors() {
    errorsEnded = true
    failures.finish()
    for id in readers.values { tasks[id]?.cancel() }
  }

  /// Ends its live session, its client first, and reads that session's errors to their end before
  /// it ends its own: what the client's closing flush meets is said on them. Every other session's
  /// errors are read until then.
  public func close() async throws {
    if !closed {
      closed = true
      let reading = Set(readers.values)
      for (id, task) in tasks where id != RegistryTask.id && !reading.contains(id) { task.cancel() }
      let live = activeSession.value
      live?.dispose()
      activeSignals.value?.dispose()
      finishShown()
      let reader = live.flatMap { readers[$0.session.id] }.flatMap { tasks[$0] }
      errorsEnd = spawn { [weak self] in
        await live?.closed()
        await reader?.value
        await self?.endErrors()
      }
    }
    if RegistryTask.id == nil {
      for (id, task) in tasks where !abandonable.contains(id) && !readers.values.contains(id) {
        await task.value
      }
    }
    await errorsEnd?.value
    if let firstFailure { throw firstFailure }
  }
}

/// Whether two endpoints are one place: for a gateway, its origin (the protocol, the host in
/// lowercase and the port); for a loaded knowledge base, its id.
func samePlace(_ lhs: KbEndpoint, _ rhs: KbEndpoint) -> Bool {
  switch (lhs, rhs) {
  case (.httpEndpoint(let a), .httpEndpoint(let b)):
    return a.protocol == b.protocol && a.host.lowercased() == b.host.lowercased()
      && a.port == b.port
  case (.localEndpoint(let a), .localEndpoint(let b)): return a.kbId == b.kbId
  default: return false
  }
}

private func lastRead(_ description: KbDescription) -> KbRead {
  KbRead(at: dateTime(Date()), gitBranch: description.gitBranch)
}

public func newXynologBrowser(_ config: XynologBrowserConfig) async throws -> XynologBrowser {
  let browser = try XynologBrowser(config)
  try await browser.start()
  return browser
}

public func beginSignIn(
  _ browser: XynologBrowser, options: BeginAuthorizationOptions, httpClient: HTTPClient,
  timing: TransportTiming
) async throws -> String {
  try await beginAuthorization(
    options, storage: browser.storage, httpClient: httpClient, timing: timing,
    clock: browser.clock)
}

public func completeSignIn(
  _ browser: XynologBrowser, callback: String, httpClient: HTTPClient,
  clientTiming: ClientTiming, transportTiming: TransportTiming
) async throws -> SignInOutcome {
  let (pending, session) = try await completeAuthorization(
    callback, storage: browser.storage, httpClient: httpClient, timing: transportTiming,
    clock: browser.clock)
  let identity = try await describeConnection(
    pending.target, access: session.access.value, httpClient: httpClient,
    clientTiming: clientTiming, transportTiming: transportTiming, clock: browser.clock,
    random: browser.random)
  return try await browser.signedIn(
    SignedIn(
      endpoint: .httpEndpoint(pending.target), description: identity.description,
      session: session, kbId: pending.kbId, expectedDid: pending.expectedDid,
      expectedName: pending.expectedName))
}
