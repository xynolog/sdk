import AsyncHTTPClient
import Foundation
import Synchronization
import Testing
import XynologTesting

@testable import Xynolog

@Test func registryStorageMatchesTheSharedSessionKeyAndShape() async throws {
  let table = try Spec.read("session/stored.json").object
  let prefix = try required(required(table, "sessionKeyPrefix").object, "prefix").text
  let id = "one"
  #expect(sessionKey(id) == prefix + id)
  #expect(kbOfSessionKey(sessionKey(id)) == id)
  #expect(kbOfSessionKey(activeKey) == nil)

  let storage = MemorySessionStorage()
  let schema = try referred(table, "storedSession", "session/StoredSession.json")
  let properties = try required(schema, "properties").object
  let members = try required(schema, "required").array.map { try $0.text }
  let values = properties.mapValues { _ in JSONValue.string("text") }
  for absent in members {
    try storage.set(sessionKey(id), storedText(values.filter { $0.key != absent }))
    #expect(try storedSession(storage, kbId: id) == nil)
  }
  let valid = values.filter { members.contains($0.key) }
  try storage.set(sessionKey(id), storedText(valid))
  let read = try #require(try storedSession(storage, kbId: id))
  #expect(try encoded(read) == .object(valid))
  let kept = keptIn(storage, kbId: id)
  #expect(
    try await kept.renewed(read: read, access: "new-access", refresh: "new-refresh") == "new-access"
  )
  #expect(try await kept.renewed(read: read, access: "stale", refresh: "stale") == "new-access")

  // Every member is read, and a renewal changes the tokens alone: the person a sign-in names stays.
  try storage.set(sessionKey(id), storedText(values))
  let full = try #require(try storedSession(storage, kbId: id))
  #expect(try encoded(full) == .object(values))
  #expect(
    try await kept.renewed(read: full, access: "renewed-access", refresh: "renewed-refresh")
      == "renewed-access")
  let renewed = try #require(try storedSession(storage, kbId: id))
  let tokens: [String: JSONValue] = [
    "access": .string("renewed-access"), "refresh": .string("renewed-refresh"),
  ]
  let renewedValues = values.merging(tokens) { _, new in new }
  #expect(try encoded(renewed) == .object(renewedValues))

  try clearStoredSession(storage, kbId: id)
  #expect(try await kept.renewed(read: read, access: "stale", refresh: "stale") == nil)
  #expect(try storedSession(storage, kbId: id) == nil)
}

@Test func everyKeyKeptForAPersonIsWorkedOutAsTheStoredTablesExample() throws {
  let table = try Spec.read("session/stored.json").object
  let stream = try required(table, "lastEventIdKeyPrefix").object
  let streamExample = try required(stream, "example").object
  let streamKey = lastEventIdKey(
    try required(streamExample, "kbId").text,
    personKey(try UserId(required(streamExample, "did").text)))
  let streamPrefix = try required(stream, "prefix").text
  #expect(streamKey == (try required(streamExample, "key").text))
  #expect(streamKey.hasPrefix(streamPrefix))

  let cache = try required(table, "cacheKeyPrefix").object
  let cacheExample = try required(cache, "example").object
  let query = try #require(KeptQuery(rawValue: try required(cacheExample, "query").text))
  let queryKey = cacheKey(
    try required(cacheExample, "kbId").text,
    personKey(try UserId(required(cacheExample, "did").text)), query)
  let cachePrefix = try required(cache, "prefix").text
  #expect(queryKey == (try required(cacheExample, "key").text))
  #expect(queryKey.hasPrefix(cachePrefix))
}

@Test func aSignInRecordsItsPersonOnceAndOnlyWhileItHoldsTheTokenAskedAbout() async throws {
  let hour = Date().timeIntervalSince1970 + 3600
  let first = try jwt(.object(["exp": .number(hour), "name": .string("first")]))
  let second = try jwt(.object(["exp": .number(hour), "name": .string("second")]))
  let jo = personKey(try UserId("did:web:kb.example.org:users:jo%40example.org"))
  let ann = personKey(try UserId("did:web:kb.example.org:users:ann%40example.org"))
  let signedIn = StoredSession(
    access: AccessToken(first), refresh: "refresh", clientId: scriptClientID,
    tokenEndpoint: "http://issuer.test/token")
  let storage = MemorySessionStorage()
  try storeSession(storage, kbId: "kb-a", session: signedIn)
  let keepers: [(String, any SignInKept)] = [
    ("the registry's", keptIn(storage, kbId: "kb-a")), ("one in memory", MemorySignIn(signedIn)),
  ]
  for (which, kept) in keepers {
    #expect(try await kept.recordPersonKey(holding: second, jo) == false, "\(which): moved on")
    #expect(try await kept.held()?.personKey == nil, "\(which)")
    #expect(try await kept.recordPersonKey(holding: first, jo), "\(which): recorded")
    #expect(try await kept.held()?.personKey == jo, "\(which)")
    #expect(try await kept.held()?.access == AccessToken(first), "\(which): the tokens stay")
    #expect(try await kept.recordPersonKey(holding: first, jo), "\(which): already recorded")
    #expect(try await kept.recordPersonKey(holding: first, ann) == false, "\(which): another")
    #expect(try await kept.held()?.personKey == jo, "\(which): never overwritten")
    let held = try #require(try await kept.held())
    #expect(try await kept.renewed(read: held, access: second, refresh: "renewed") == second)
    #expect(try await kept.held()?.personKey == jo, "\(which): a renewal keeps the person")
    #expect(try await kept.recordPersonKey(holding: second, jo), "\(which): after the renewal")
    try await kept.forget()
    #expect(try await kept.recordPersonKey(holding: second, jo) == false, "\(which): nothing kept")
  }
}

@Test func keepingANewSignInForgetsWhatWasKeptForThePersonTheOldOneNamed() async throws {
  let hour = Date().timeIntervalSince1970 + 3600
  let jo = personKey(try UserId("did:web:kb.example.org:users:jo%40example.org"))
  let ann = personKey(try UserId("did:web:kb.example.org:users:ann%40example.org"))
  func signIn(_ tokens: String, personKey: String?) throws -> StoredSession {
    StoredSession(
      access: AccessToken(try jwt(.object(["exp": .number(hour), "name": .string(tokens)]))),
      refresh: tokens + "-refresh", clientId: scriptClientID,
      tokenEndpoint: "http://issuer.test/token", personKey: personKey)
  }
  let joOnA = KeptQuery.allCases.map { cacheKey("kb-a", jo, $0) } + [lastEventIdKey("kb-a", jo)]
  let others = [
    cacheKey("kb-a", ann, .resource), lastEventIdKey("kb-a", ann), cacheKey("kb-b", jo, .resource),
    lastEventIdKey("kb-b", jo),
  ]
  // The sign-in kb-a holds before the new one is kept, and whether jo's keys there go.
  let befores: [(String, StoredSession?, Bool)] = try [
    ("over a sign-in naming jo", signIn("old", personKey: jo), true),
    ("over a sign-in naming nobody", signIn("old", personKey: nil), false),
    ("over nothing", nil, false),
  ]
  for (why, before, forgets) in befores {
    let storage = MemorySessionStorage()
    for key in joOnA + others { storage.set(key, "kept") }
    if let before { try storeSession(storage, kbId: "kb-a", session: before) }
    let kept = keptIn(storage, kbId: "kb-a")
    let next = try signIn("new", personKey: nil)
    try await kept.keep(next)
    let now = try storedSession(storage, kbId: "kb-a")
    #expect(now?.access == next.access, "\(why): the new sign-in is kept")
    #expect(now?.personKey == nil, "\(why): the new sign-in names nobody")
    for key in joOnA { #expect((storage.get(key) == nil) == forgets, "\(why): \(key)") }
    for key in others { #expect(storage.get(key) == "kept", "\(why): \(key) changed") }
  }

  // A renewal is no replacement: it keeps the person, and deletes nothing.
  let storage = MemorySessionStorage()
  for key in joOnA { storage.set(key, "kept") }
  let named = try signIn("old", personKey: jo)
  try storeSession(storage, kbId: "kb-a", session: named)
  let renewed = try signIn("renewed", personKey: nil).access.value
  #expect(
    try await keptIn(storage, kbId: "kb-a").renewed(
      read: named, access: renewed, refresh: "renewed-refresh") == renewed)
  #expect(try storedSession(storage, kbId: "kb-a")?.personKey == jo, "a renewal keeps the person")
  for key in joOnA { #expect(storage.get(key) == "kept", "a renewal deleted \(key)") }
}

/// Hold a value in `query`'s cache of a client's queries.
private func hold(_ query: CacheQuery, in live: LiveQueries) async throws {
  let resource = try ResourceId("res-1")
  let listed: JSONValue = .object([
    "resources": .array([]), "total": .number(0), "offset": .number(0), "limit": .number(10),
  ])
  switch query {
  case .resource: try await live.resources.set(resource, value: keptDescriptor("res-1"))
  case .annotations:
    try await live.annotations.set(
      resource,
      value: GetAnnotationsResponse(
        annotations: [try keptAnnotation("ann-1", of: "res-1")], total: 1))
  case .annotation:
    let annotation = try keptAnnotation("ann-1", of: "res-1")
    try await live.details.set(
      LiveQueries.AnnotationKey(resource: resource, annotation: annotation.id), value: annotation)
  case .events: try await live.events.set(resource, value: [])
  case .referencedBy: try await live.referencedBy.set(resource, value: [])
  case .resources:
    try await live.listedResources.set(
      BrowseResourcesRequest(), value: try decoded(ListResourcesResponse.self, listed))
  case .matchedResources:
    var matched = try listed.object
    matched["matchKind"] = .string("lexical")
    try await live.matchedResources.set(
      MatchResourcesRequest("one", filters: ResourceSearchFilters()),
      value: try decoded(MatchResourcesResponse.self, .object(matched)))
  case .entityTypes: try await live.entityTypes.replace(.ready(value: ["Person"]))
  case .tagSchemas: try await live.tagSchemas.replace(.ready(value: []))
  case .engines: try await live.engines.replace(.ready(value: []))
  }
}

@Test func aClientKeepsThePersistedQueriesUnderItsPrefix() async throws {
  let table = try Spec.read("session/stored.json").object
  let prefix = try required(required(table, "cacheKeyPrefix").object, "prefix").text
  let whole = try required(required(table, "wholeKey").object, "key").text
  let version = try required(
    required(required(required(table, "cacheDocument").object, "properties").object, "version")
      .object, "const")
  // Each query client/refresh.json marks persisted, and the key its entry is kept under, by the
  // query's `per`: the resource `hold` holds, the annotation it holds, or the whole key.
  var kept: [String: JSONValue] = [:]
  for row in try required(Spec.read("client/refresh.json").object, "queries").array {
    let row = try row.object
    guard row["persisted"] == .bool(true) else { continue }
    let name = try required(row, "name").text
    switch try row["per"]?.text {
    case nil: kept[name] = .string(whole)
    case "resource"?: kept[name] = .string("res-1")
    case "annotation"?: kept[name] = .string("ann-1")
    case .some(let per):
      throw SpecFailure.shape("\(name) is persisted per \(per), which keeps nothing")
    }
  }
  #expect(kept.values.contains(.string(whole)), "A query per nothing is kept")

  let storage = MemorySessionStorage()
  let jo = personKey(try UserId("did:web:kb.example.org:users:jo%40example.org"))
  let client = try await XynologClient(
    transport: ProbeTransport(channels: bridgedChannels),
    timing: ClientTiming(),
    persistence: CachePersistence(storage: storage, kbId: "kb-a", personKey: jo))
  for query in CacheQuery.allCases { try await hold(query, in: client.live) }
  client.dispose()
  for query in CacheQuery.allCases {
    let name = query.rawValue
    let text = storage.get(prefix + "kb-a." + jo + "." + name)
    #expect(
      (text != nil) == (kept[name] != nil), "\(name) is kept as client/refresh.json marks it")
    guard let text, let key = kept[name] else { continue }
    let document = try JSONDecoder().decode(JSONValue.self, from: Data(text.utf8)).object
    #expect(try required(document, "version") == version, "\(name)'s document's version")
    let keys = try required(document, "entries").array.map { try $0.array[0] }
    #expect(keys == [key], "\(name) keeps its one entry under the key its `per` gives")
  }
}

@Test func placesAreKeptAsTheStoredTablesLastEventIds() throws {
  let table = try Spec.read("session/stored.json").object
  let prefix = try required(required(table, "lastEventIdKeyPrefix").object, "prefix").text
  let places = try required(table, "lastEventIds").object
  let schema = { (member: String) throws -> String in
    URL(fileURLWithPath: try required(required(places, member).object, "$ref").text)
      .deletingPathExtension().lastPathComponent
  }
  let scope = try schema("propertyNames")
  let place = try schema("additionalProperties")

  let storage = MemorySessionStorage()
  let jo = personKey(try UserId("did:web:kb.example.org:users:jo%40example.org"))
  let keeping = KeptQueries(
    CachePersistence(storage: storage, kbId: "kb-a", personKey: jo), clock: ContinuousClock())
  #expect(keeping.attach(jo) == LastEventIds([:]))
  let resource = try ResourceId("res-1")
  keeping.heard("p-res-1-7", in: resource)
  try keeping.store(.resource, resource, keptDescriptor("res-1"))
  keeping.close()
  let written = try JSONDecoder().decode(
    JSONValue.self, from: Data(try #require(storage.get(prefix + "kb-a." + jo)).utf8)
  ).object
  #expect(written.count == 1)
  for (key, value) in written {
    #expect(faultOf(scope, .string(key)) == nil, "\(key) is a scope as \(scope) holds one")
    #expect(faultOf(place, value) == nil, "\(value) is a place as \(place) holds one")
  }
}

@Test func onePlaceRunsEverySharedCase() throws {
  for value in try required(Spec.read("session/registry-cases.json").object, "cases").array {
    let row = try value.object
    let why = try required(row, "why").text
    let one = try JSONDecoder().decode(
      KbEndpoint.self, from: JSONEncoder().encode(required(row, "one")))
    let other = try JSONDecoder().decode(
      KbEndpoint.self, from: JSONEncoder().encode(required(row, "other")))
    let same = try required(row, "samePlace")
    #expect(JSONValue.bool(samePlace(one, other)) == same, "\(why)")
    #expect(JSONValue.bool(samePlace(other, one)) == same, "\(why), the other way round")
  }
}

/// The entry a registry holds of the knowledge base `id`, at the gateway every row's is at.
private func registeredKb(_ id: String) -> KnowledgeBase {
  KnowledgeBase(
    id: id, label: id,
    endpoint: .httpEndpoint(HttpEndpoint(host: "localhost", port: 4000, protocol: .http)),
    did: "did:web:example.org")
}

/// A sign-in to `id` holding `token`, whose refresh token is `id`.
private func signInOf(_ id: String, token: String) -> StoredSession {
  StoredSession(
    access: AccessToken(token), refresh: id, clientId: "browser", tokenEndpoint: "issuer")
}

@Test func anActivationIsAsTheSharedTableStates() async throws {
  let rows = try required(Spec.read("session/registry-cases.json").object, "activations").array
  #expect(!rows.isEmpty, "session/registry-cases.json holds activations")
  let unasked = ScriptedSessions(clientTiming: ClientTiming(), transportTiming: TransportTiming()) {
    _, channel, _ in
    throw BusRequestError(.busRejected, "\(channel) is not scripted")
  }
  func id(_ value: JSONValue) throws -> String? { value == .null ? nil : try value.text }
  for value in rows {
    let row = try value.object
    let why = try required(row, "why").text
    let registered = try required(row, "registered").array.map { try $0.text }
    let active = try id(required(row, "active"))
    let activates = try required(row, "activates").text
    let refused = try required(row, "refused")
    let activeAfter = try id(required(row, "activeAfter"))
    let storage = MemorySessionStorage()
    let bases = registered.map(registeredKb)
    try saveKnowledgeBases(storage, knowledgeBases: bases)
    let browser = try await newXynologBrowser(
      XynologBrowserConfig(storage: storage, sessionFactory: unasked))
    do {
      try await browser.setActiveKb(active)
      let kept = storage.get(knowledgeBasesKey)
      do {
        try await browser.setActiveKb(activates)
        #expect(refused == .bool(false), "\(why): activated")
      } catch let error as UnknownKbError {
        #expect(refused == .bool(true), "\(why): refused")
        #expect(error.kbId == activates, "\(why): the refusal names the id")
      }
      // Signing in to it activates it too, so a sign-in is refused alike, and keeps no tokens.
      if refused == .bool(true) {
        await #expect(throws: UnknownKbError(kbId: activates), "\(why): a sign-in refused") {
          try await browser.signIn(
            activates,
            session: StoredSession(
              access: AccessToken("access"), refresh: "refresh", clientId: "browser",
              tokenEndpoint: "issuer"))
        }
        #expect(try storedSession(storage, kbId: activates) == nil, "\(why): no tokens kept")
      }
      #expect(browser.activeKbId.value == activeAfter, "\(why): held active after")
      #expect(storage.get(activeKey) == activeAfter, "\(why): kept active after")
      #expect(browser.knowledgeBases.value == bases, "\(why): the entries held")
      #expect(storage.get(knowledgeBasesKey) == kept, "\(why): the entries kept")
    } catch {
      try? await browser.close()
      throw error
    }
    try await browser.close()
  }
}

@Test func aForgettingIsAsTheSharedTableStates() async throws {
  let rows = try required(Spec.read("session/registry-cases.json").object, "forgets").array
  #expect(!rows.isEmpty, "session/registry-cases.json holds forgets")
  func id(_ value: JSONValue) throws -> String? { value == .null ? nil : try value.text }
  let token = try jwt(.object(["exp": .number(Date().timeIntervalSince1970 + 3600)]))
  for value in rows {
    let row = try value.object
    let why = try required(row, "why").text
    let by = try required(row, "by").text
    let registered = try required(row, "registered").array.map { try $0.text }
    let stored = try required(row, "stored").array.map { try $0.text }
    let active = try id(required(row, "active"))
    let forgets = try required(row, "forgets").text
    let refused = try required(row, "refused") == .bool(true)
    let registeredAfter = try required(row, "registeredAfter").array.map { try $0.text }
    let storedAfter = Set(try required(row, "storedAfter").array.map { try $0.text })
    let activeAfter = try id(required(row, "activeAfter"))
    let storage = MemorySessionStorage()
    try saveKnowledgeBases(storage, knowledgeBases: registered.map(registeredKb))
    // Each stored sign-in's refresh token is its id, so a revocation names whose it was.
    for id in stored { try storeSession(storage, kbId: id, session: signInOf(id, token: token)) }
    if let active { storage.set(activeKey, active) }
    let factory = ScriptedSessions(
      clientTiming: ClientTiming(), transportTiming: TransportTiming()
    ) { _, channel, _ in
      guard channel == Channels.browseKbRequested.name else {
        throw BusRequestError(.busRejected, "Unread")
      }
      return try wirePayload(
        BrowseKbResult(response: KbDescription(name: "KB", domain: "example.org")))
    }
    let browser = try await newXynologBrowser(
      XynologBrowserConfig(storage: storage, sessionFactory: factory))
    // Each sign-in the row forgets, by a sign-out as by a removal, is revoked at its issuer.
    let revoked = Set(stored).subtracting(storedAfter)
    do {
      if let active, stored.contains(active) {
        try await withinTestDeadline {
          for await opened in browser.activeSession where opened?.session.kb.id == active { break }
        }
      }
      let kept = storage.get(knowledgeBasesKey)
      do {
        switch by {
        case "signOut": try await browser.signOut(forgets)
        case "removal": try await browser.removeKb(forgets)
        case let other: throw SpecFailure.shape("by \(other)")
        }
        #expect(!refused, "\(why): forgotten")
      } catch let error as UnknownKbError {
        #expect(refused, "\(why): refused")
        #expect(error.kbId == forgets, "\(why): the refusal names the id")
      }
      if refused { #expect(storage.get(knowledgeBasesKey) == kept, "\(why): the entries kept") }
      #expect(browser.knowledgeBases.value.map(\.id) == registeredAfter, "\(why): entries held")
      #expect(
        try loadKnowledgeBases(storage).map(\.id) == registeredAfter, "\(why): entries kept")
      let ids = Set(registered + stored + [forgets])
      #expect(
        ids.filter { storage.get(sessionKey($0)) != nil } == storedAfter, "\(why): sign-ins kept")
      #expect(browser.activeKbId.value == activeAfter, "\(why): held active after")
      #expect(storage.get(activeKey) == activeAfter, "\(why): kept active after")
      try await withinTestDeadline {
        while await factory.revoked.count < revoked.count {
          try await Task.sleep(for: .milliseconds(2))
        }
      }
    } catch {
      try? await browser.close()
      throw error
    }
    try await browser.close()
    #expect(await factory.revoked.map(\.refresh).sorted() == revoked.sorted(), "\(why): revoked")
  }
}

/// Sessions of knowledge bases that answer as their entry, and hold every resource asked for, named
/// its id.
private func answeringAsTheirEntries() -> ScriptedSessions {
  ScriptedSessions(clientTiming: ClientTiming(), transportTiming: TransportTiming()) {
    _, channel, payload in
    switch channel {
    case Channels.browseKbRequested.name:
      return try wirePayload(
        BrowseKbResult(response: KbDescription(name: "KB", domain: "example.org")))
    case Channels.browseResourceRequested.name:
      let id = try required(payload, "resourceId").text
      return try wirePayload(
        BrowseResourceResult(
          response: BrowseResourceResultResponse(
            resource: try keptDescriptor(id), lastSequence: 1)))
    default: throw BusRequestError(.busRejected, "Unread")
    }
  }
}

/// Once each change `storage` heard is handled, and no activation is in flight.
private func settled(_ browser: XynologBrowser, over storage: SharedStorage) async throws {
  try await withinTestDeadline {
    try await storage.settled()
    for await activating in browser.sessionActivating where !activating { break }
  }
}

@Test func whatAnotherContextWritesIsFollowedAsTheSharedTableStates() async throws {
  let rows = try required(Spec.read("session/registry-cases.json").object, "writtenElsewhere")
    .array
  #expect(!rows.isEmpty, "session/registry-cases.json holds writtenElsewhere")
  func id(_ value: JSONValue) throws -> String? { value == .null ? nil : try value.text }
  func ids(_ value: JSONValue) throws -> [String] { try value.array.map { try $0.text } }
  let token = try jwt(.object(["exp": .number(Date().timeIntervalSince1970 + 3600)]))
  let anew = try jwt(.object(["exp": .number(Date().timeIntervalSince1970 + 7200)]))
  for value in rows {
    let row = try value.object
    let why = try required(row, "why").text
    let registered = try ids(required(row, "registered"))
    let stored = try ids(required(row, "stored"))
    let active = try id(required(row, "active"))
    let registeredThen = try ids(required(row, "registeredThen"))
    let storedThen = try ids(required(row, "storedThen"))
    let activeThen = try id(required(row, "activeThen"))
    let rewritten = try ids(required(row, "rewritten"))
    let registeredAfter = try ids(required(row, "registeredAfter"))
    let activeAfter = try id(required(row, "activeAfter"))
    let sessionAfter = try required(row, "sessionAfter") == .bool(true)
    let here = SharedStorage()
    let there = here.context()
    try saveKnowledgeBases(here, knowledgeBases: registered.map(registeredKb))
    for id in stored { try storeSession(here, kbId: id, session: signInOf(id, token: token)) }
    if let active { here.set(activeKey, active) }
    let browser = try await newXynologBrowser(
      XynologBrowserConfig(storage: here, sessionFactory: answeringAsTheirEntries()))
    do {
      try await settled(browser, over: here)
      // Its session of `active` is open when a sign-in is stored for it: its own sign-out leaves it
      // active with none.
      if let active, !stored.contains(active) { try await browser.signOut(active) }
      #expect(browser.activeKbId.value == active, "\(why): active before")
      let signedIn = active.map(stored.contains) == true
      #expect((browser.activeSession.value != nil) == signedIn, "\(why): a session before")

      for id in stored where !storedThen.contains(id) { there.delete(sessionKey(id)) }
      for id in storedThen where !stored.contains(id) {
        try storeSession(there, kbId: id, session: signInOf(id, token: token))
      }
      if registeredThen != registered {
        try saveKnowledgeBases(there, knowledgeBases: registeredThen.map(registeredKb))
      }
      if activeThen != active {
        if let activeThen { there.set(activeKey, activeThen) } else { there.delete(activeKey) }
      }
      for id in rewritten { try storeSession(there, kbId: id, session: signInOf(id, token: anew)) }

      try await settled(browser, over: here)
      #expect(browser.knowledgeBases.value.map(\.id) == registeredAfter, "\(why): entries held")
      #expect(browser.activeKbId.value == activeAfter, "\(why): held active after")
      #expect((browser.activeSession.value != nil) == sessionAfter, "\(why): a session after")
      // It keeps under `activeKey` only an activation of its own: another context's write of it
      // stays.
      #expect(
        here.get(activeKey) == (activeAfter != active ? activeAfter : activeThen),
        "\(why): kept active after")
    } catch {
      try? await browser.close()
      throw error
    }
    try await browser.close()
  }
}

/// Storage another context shares, holding kb-a registered, signed in to and active, and `kept` for
/// it under `key`; and a registry over it, once `ready` holds of it.
private func signedInToKbA(
  _ key: String, keeping kept: JSONValue,
  until ready: @escaping @Sendable (XynologBrowser) async -> Void
) async throws -> (XynologBrowser, here: SharedStorage, there: SharedStorage) {
  let here = SharedStorage()
  try saveKnowledgeBases(here, knowledgeBases: [registeredKb("kb-a")])
  let token = try jwt(.object(["exp": .number(Date().timeIntervalSince1970 + 3600)]))
  try storeSession(here, kbId: "kb-a", session: signInOf("kb-a", token: token))
  here.set(activeKey, "kb-a")
  here.set(key, try storedText(JSONValue.object(["kb-a": kept])))
  let browser = try await newXynologBrowser(
    XynologBrowserConfig(storage: here, sessionFactory: answeringAsTheirEntries()))
  do {
    try await withinTestDeadline { await ready(browser) }
  } catch {
    try? await browser.close()
    throw error
  }
  return (browser, here, here.context())
}

/// Another context writing `written` under `key`, or deleting it for null.
private func write(_ written: JSONValue, under key: String, in there: SharedStorage) throws {
  if written == .null { there.delete(key) } else { there.set(key, try written.text) }
}

@Test func whatIsShownOpenFollowsAnotherContextAsTheSharedTableStates() async throws {
  let rows = try required(Spec.read("session/registry-cases.json").object, "openWrittenElsewhere")
    .array
  #expect(!rows.isEmpty, "session/registry-cases.json holds openWrittenElsewhere")
  for value in rows {
    let row = try value.object
    let why = try required(row, "why").text
    let open = try required(row, "open")
    let shown = try required(row, "shown").array.map { try $0.text }
    let opened = try open.array.map { try required($0.object, "id").text }
    // The check of what is open, once its session is, names each resource its id: then it is done.
    let key = openResourcesByKbKey
    let (browser, here, there) = try await signedInToKbA(key, keeping: open) { browser in
      for await open in browser.openResources
      where open.map(\.id.value) == opened && open.allSatisfy({ $0.name == $0.id.value }) {
        break
      }
    }
    do {
      try write(required(row, "written"), under: key, in: there)
      try await settled(browser, over: here)
      #expect(browser.openResources.value.map(\.id.value) == shown, "\(why): shown after")
    } catch {
      try? await browser.close()
      throw error
    }
    try await browser.close()
  }
}

@Test func whatIsLastViewedFollowsAnotherContextAsTheSharedTableStates() async throws {
  let rows = try required(Spec.read("session/registry-cases.json").object, "viewedWrittenElsewhere")
    .array
  #expect(!rows.isEmpty, "session/registry-cases.json holds viewedWrittenElsewhere")
  for value in rows {
    let row = try value.object
    let why = try required(row, "why").text
    let viewed = try required(row, "viewed")
    let held = try viewed.text
    let after = try required(row, "viewedAfter")
    let viewedAfter = after == .null ? nil : try after.text
    let key = lastViewedResourceByKbKey
    let (browser, here, there) = try await signedInToKbA(key, keeping: viewed) { browser in
      for await shown in browser.lastViewedResource where shown?.value == held { break }
    }
    do {
      try write(required(row, "written"), under: key, in: there)
      try await settled(browser, over: here)
      #expect(browser.lastViewedResource.value?.value == viewedAfter, "\(why): viewed after")
    } catch {
      try? await browser.close()
      throw error
    }
    try await browser.close()
  }
}

@Test func openResourcesAreShownInTheSharedOrder() throws {
  let rows = try required(Spec.read("session/registry-cases.json").object, "openResourceOrder")
    .array
  #expect(!rows.isEmpty)
  for value in rows {
    let row = try value.object
    let why = try required(row, "why").text
    let open = try #require(
      try decodedStorage([OpenResource].self, storedText(required(row, "open"))), "\(why)")
    let shown = try required(row, "shown").array.map { try $0.text }
    #expect(sortOpenResources(open).map(\.id.value) == shown, "\(why)")
  }
}

@Test func anOpenResourceIsKeptAsTheStoredTableStatesIt() async throws {
  let schema = try referred(
    Spec.read("session/stored.json").object, "openResource", "session/OpenResource.json")
  let members = Set(try required(schema, "properties").object.keys)
  let requiredMembers = try required(schema, "required").array.map { try $0.text }
  let storage = MemorySessionStorage()
  let factory = ScriptedSessions(clientTiming: ClientTiming(), transportTiming: TransportTiming()) {
    _, channel, _ in
    guard channel == Channels.browseKbRequested.name else {
      throw BusRequestError(.busRejected, "Unread")
    }
    return try wirePayload(
      BrowseKbResult(response: KbDescription(name: "KB", domain: "example.org")))
  }
  let browser = try await newXynologBrowser(
    XynologBrowserConfig(storage: storage, sessionFactory: factory))
  do {
    let token = try jwt(.object(["exp": .number(Date().timeIntervalSince1970 + 3600)]))
    let signedIn = try await browser.signedIn(
      SignedIn(
        endpoint: .httpEndpoint(HttpEndpoint(host: "localhost", port: 4000, protocol: .http)),
        description: KbDescription(name: "KB", domain: "example.org"),
        session: StoredSession(
          access: AccessToken(token), refresh: "refresh", clientId: "browser",
          tokenEndpoint: "issuer")))
    let kbId = signedIn.kb.id
    try await withinTestDeadline {
      for await opened in browser.activeSession where opened?.session.kb.id == kbId { break }
    }
    try await browser.addOpenResource(
      try ResourceId("full"), name: "Full", mediaType: "text/markdown",
      storageUri: "file://docs/full.md")
    try await browser.addOpenResource(try ResourceId("bare"), name: "Bare")

    let text = try #require(storage.get(openResourcesByKbKey))
    let kept = try required(
      JSONDecoder().decode(JSONValue.self, from: Data(text.utf8)).object, kbId
    ).array.map { try $0.object }
    let full = try #require(kept.first { $0["id"] == JSONValue.string("full") })
    let bare = try #require(kept.first { $0["id"] == JSONValue.string("bare") })
    #expect(Set(full.keys) == members)
    #expect(Set(bare.keys) == Set(requiredMembers))
    #expect(try decodedStorage(OpenResource.self, storedText(full)) != nil)
    for absent in requiredMembers {
      #expect(
        try decodedStorage(OpenResource.self, storedText(full.filter { $0.key != absent })) == nil,
        "without \(absent)")
    }
  } catch {
    try? await browser.close()
    throw error
  }
  try await browser.close()
}

/// Opens `resources` in a knowledge base a registry over `storage` signs in to, then closes that
/// registry, so that the next one over `storage` activates a session with them open; gives the
/// knowledge base's id. The knowledge base answers as its entry, and nothing else.
private func openedBeforeActivation(
  _ resources: [ResourceId], in storage: MemorySessionStorage
) async throws -> String {
  let opening = ScriptedSessions(clientTiming: ClientTiming(), transportTiming: TransportTiming()) {
    _, channel, _ in
    guard channel == Channels.browseKbRequested.name else {
      throw BusRequestError(.busRejected, "Unread")
    }
    return try wirePayload(
      BrowseKbResult(response: KbDescription(name: "KB", domain: "example.org")))
  }
  let browser = try await newXynologBrowser(
    XynologBrowserConfig(storage: storage, sessionFactory: opening))
  do {
    let token = try jwt(.object(["exp": .number(Date().timeIntervalSince1970 + 3600)]))
    let signedIn = try await browser.signedIn(
      SignedIn(
        endpoint: .httpEndpoint(HttpEndpoint(host: "localhost", port: 4000, protocol: .http)),
        description: KbDescription(name: "KB", domain: "example.org"),
        session: StoredSession(
          access: AccessToken(token), refresh: "refresh", clientId: "browser",
          tokenEndpoint: "issuer")))
    let kbId = signedIn.kb.id
    try await withinTestDeadline {
      for await opened in browser.activeSession where opened?.session.kb.id == kbId { break }
    }
    for resource in resources { try await browser.addOpenResource(resource, name: resource.value) }
    try await browser.close()
    return kbId
  } catch {
    try? await browser.close()
    throw error
  }
}

@Test func activatingASessionChecksEveryOpenResourceAsTheOpenResourceCasesSay() async throws {
  let cases = try required(Spec.read("session/open-resource-cases.json").object, "cases").array
  #expect(!cases.isEmpty, "session/open-resource-cases.json holds cases")
  for value in cases {
    let row = try value.object
    let why = try required(row, "why").text
    let kb = try required(row, "kb").text
    let open = try required(row, "open").array.map { try ResourceId($0.text) }
    let answers = try required(row, "resources").object.mapValues { try $0.text }
    let asked = try Set(required(row, "asked").array.map { try $0.text })
    let stillOpen = try Set(required(row, "stillOpen").array.map { try $0.text })
    let storage = MemorySessionStorage()
    let kbId = try await openedBeforeActivation(open, in: storage)

    let requested = Mutex<Set<String>>([])
    let answering = ScriptedSessions(
      clientTiming: ClientTiming(), transportTiming: TransportTiming()
    ) { _, channel, payload in
      switch channel {
      case Channels.browseKbRequested.name:
        guard kb == "itself" else {
          throw BusRequestError(.busTimeout, "The knowledge base did not answer")
        }
        return try wirePayload(
          BrowseKbResult(response: KbDescription(name: "KB", domain: "example.org")))
      case Channels.browseResourceRequested.name:
        let id = try required(payload, "resourceId").text
        requested.withLock { _ = $0.insert(id) }
        switch answers[id] {
        case "ready"?:
          return try wirePayload(
            BrowseResourceResult(
              response: BrowseResourceResultResponse(
                resource: try keptDescriptor(id), lastSequence: 1)))
        case "gone"?: throw BusRequestError(.busNotFound, "Gone")
        case "unanswered"?:
          throw BusRequestError(.busTimeout, "The knowledge base did not answer")
        default: throw SpecFailure.shape("\(why): \(id) is no resource the case answers for")
        }
      default: throw BusRequestError(.busRejected, "Unread")
      }
    }
    // The checks' outcome is the first write of the open resources once the session activates.
    let written = try #require(storage.subscribe(openResourcesByKbKey))
    let browser = try await newXynologBrowser(
      XynologBrowserConfig(storage: storage, sessionFactory: answering))
    do {
      let checked = try await withinTestDeadline {
        for await text in written { return text }
        throw SpecFailure.shape("\(why): the open resources were never written")
      }
      let kept = try #require(
        decodedStorage([String: [OpenResource]].self, checked)?[kbId],
        "\(why): the knowledge base's open resources are written")
      #expect(Set(kept.map(\.id.value)) == stillOpen, "\(why): still open")
      #expect(requested.withLock { $0 } == asked, "\(why): asked for")
    } catch {
      try? await browser.close()
      throw error
    }
    try await browser.close()
  }
}

@Test func discoveryTellsWhyNoLauncherWasFoundAndRejectsAnInvalidMember() async throws {
  func absentReason(_ state: DiscoveryState) -> DiscoveryAbsentReason? {
    if case .discoveryAbsent(let absent) = state { return absent.reason }
    return nil
  }
  func absentReason(_ read: DiscoveryRead) -> DiscoveryAbsentReason? {
    if case .discoveryAbsent(let absent) = read { return absent.reason }
    return nil
  }
  #expect(absentReason(parseDiscoveryDocument("{")) == .notJson)
  #expect(absentReason(parseDiscoveryDocument(#"{"version":2,"kbs":[]}"#)) == .unsupportedVersion)
  #expect(absentReason(parseDiscoveryDocument(#"{"version":1,"kbs":[{}]}"#)) == .invalid)
  guard case .discoveryManaged(let empty) = parseDiscoveryDocument(#"{"version":1,"kbs":[]}"#)
  else {
    Issue.record(
      "A launcher with no knowledge bases must be distinguishable from an absent launcher")
    return
  }
  #expect(empty.kbs.isEmpty)

  let noFile = textDiscovery { throw CocoaError(.fileReadNoSuchFile) }
  let noAccess = textDiscovery { throw CocoaError(.fileReadNoPermission) }
  #expect(absentReason(await noFile.read()) == .notFound)
  #expect(absentReason(await noAccess.read()) == .unreadable)
}

@Test func redirectSignInUsesTheRFC7636ChallengeVector() {
  #expect(
    codeChallenge("dBjftJeZ4CVP-mB92K27uhbUJU1p1r_wW1gFWFOEjXk")
      == "E9Melhoa2OwvFrEMTJguCHaoeK1t8URWbuGJSstw-cM")
}

private actor DiscoveryScript: DiscoveryTransport {
  private var answers: [DiscoveryRead]

  init(_ answers: [DiscoveryRead]) { self.answers = answers }

  func read() -> DiscoveryRead {
    answers.isEmpty ? .discoveryUnchanged(DiscoveryUnchanged()) : answers.removeFirst()
  }
}

@Test func launcherDiscoveryReportsChangesAndSkipsUnchangedReads() async throws {
  let first = DiscoveredKB(
    host: "localhost", port: 4001, placement: .local,
    did: "did:web:one.test", siteName: "First", managedBy: "launcher")
  var renamed = first
  renamed.siteName = "Renamed"
  let second = DiscoveredKB(
    host: "localhost", port: 4002, placement: .local,
    did: "did:web:two.test", siteName: "Second", managedBy: "launcher")
  let script = DiscoveryScript([
    .discoveryManaged(DiscoveryManaged(kbs: [first])), .discoveryUnchanged(DiscoveryUnchanged()),
    .discoveryManaged(DiscoveryManaged(kbs: [first])),
    .discoveryManaged(DiscoveryManaged(kbs: [renamed, second, second])),
    .discoveryAbsent(DiscoveryAbsent(reason: .notFound)),
  ])
  try await withinTestDeadline {
    let updates = subscribeDiscovery(script, interval: .milliseconds(1))
    var iterator = updates.makeAsyncIterator()
    let initial = try #require(await iterator.next())
    #expect(initial.added.map(\.port) == [4001])
    let change = try #require(await iterator.next())
    #expect(change.added.map(\.port) == [4002, 4002])
    #expect(change.updated.map(\.siteName) == ["Renamed"])
    #expect(change.duplicated == ["localhost:4002"])
    let removed = try #require(await iterator.next())
    #expect(removed.removed.map(\.port) == [4001, 4002, 4002])
    guard case .discoveryAbsent(let absent) = removed.state else {
      Issue.record("Expected an absent launcher")
      return
    }
    #expect(absent.reason == .notFound)
  }
}

/// The schema `table` names by its `$id` at `member`: `file`'s, which states that `$id`.
private func referred(_ table: [String: JSONValue], _ member: String, _ file: String) throws
  -> [String: JSONValue]
{
  let schema = try Spec.read(file).object
  let named = try required(required(table, member).object, "$ref").text
  let stated = try required(schema, "$id").text
  #expect(named == stated, "the table's \(member) names \(named); \(file) states \(stated)")
  return schema
}

/// A registry made by `HttpSessionFactory` over `http`, its storage holding the entries kb-a and
/// kb-b, kb-b active and signed in to by nobody, so that no session opens, and a sign-in to kb-a
/// whose refresh token is `refresh-a` and whose issuer revokes at `revocation`, or states nowhere
/// to.
private func registryHoldingASignIn(_ revocation: String?, http: HTTPClient) async throws -> (
  XynologBrowser, MemorySessionStorage
) {
  let storage = MemorySessionStorage()
  try saveKnowledgeBases(storage, knowledgeBases: [registeredKb("kb-a"), registeredKb("kb-b")])
  storage.set(activeKey, "kb-b")
  let token = try jwt(.object(["exp": .number(Date().timeIntervalSince1970 + 3600)]))
  try storeSession(
    storage, kbId: "kb-a",
    session: StoredSession(
      access: AccessToken(token), refresh: "refresh-a", clientId: "browser",
      tokenEndpoint: "issuer", revocationEndpoint: revocation))
  let browser = try await newXynologBrowser(
    XynologBrowserConfig(
      storage: storage,
      sessionFactory: HttpSessionFactory(
        httpClient: http, clientTiming: ClientTiming(),
        transportTiming: TransportTiming(httpRequestTimeoutMs: testDeadlineMs * 4))))
  return (browser, storage)
}

/// Forgets kb-a `by` a sign-out or a removal, and checks it is forgotten as that forgetting
/// forgets: its sign-in gone, its entry kept by a sign-out and taken by a removal, and kb-b still
/// active.
private func forget(_ browser: XynologBrowser, _ storage: MemorySessionStorage, by: String)
  async throws
{
  switch by {
  case "signOut": try await browser.signOut("kb-a")
  case "removal": try await browser.removeKb("kb-a")
  case let other: throw SpecFailure.shape("by \(other)")
  }
  #expect(storage.get(sessionKey("kb-a")) == nil, "\(by): the sign-in kept")
  #expect(
    try loadKnowledgeBases(storage).map(\.id) == (by == "signOut" ? ["kb-a", "kb-b"] : ["kb-b"]),
    "\(by): the entries kept")
  #expect(browser.activeKbId.value == "kb-b", "\(by): held active")
}

@Test(arguments: ["signOut", "removal"])
func aForgottenSignInIsRevokedAtItsIssuerAndOneStatingNoIssuerIsNot(by: String) async throws {
  let asked = Mutex<[(String, [String: String])]>([])
  try await httpServer(
    { path, _, body in
      asked.withLock { $0.append((path, form(body))) }
      return (200, [:])
    },
    run: { base, http in
      let (browser, storage) = try await registryHoldingASignIn(base + "/revoke", http: http)
      do {
        try await forget(browser, storage, by: by)
        try await withinTestDeadline {
          while asked.withLock({ $0.isEmpty }) { try await Task.sleep(for: .milliseconds(2)) }
        }
      } catch {
        try? await browser.close()
        throw error
      }
      try await browser.close()
      let (unrevoked, unasked) = try await registryHoldingASignIn(nil, http: http)
      do { try await forget(unrevoked, unasked, by: by) } catch {
        try? await unrevoked.close()
        throw error
      }
      try await unrevoked.close()
    })
  let revocations = asked.withLock { $0 }
  #expect(revocations.map(\.0) == ["/revoke"], "\(by): one revocation, and none with no issuer")
  #expect(
    revocations.first?.1
      == ["token": "refresh-a", "token_type_hint": "refresh_token", "client_id": "browser"])
}

@Test(arguments: ["signOut", "removal"])
func anIssuerThatRefusesTheRevocationChangesNothingTheForgettingDid(by: String) async throws {
  let asked = Mutex(0)
  try await httpServer(
    { _, _, _ in
      asked.withLock { $0 += 1 }
      return (400, ["error": .string("invalid_request")])
    },
    run: { base, http in
      let (browser, storage) = try await registryHoldingASignIn(base + "/revoke", http: http)
      do {
        try await forget(browser, storage, by: by)
        try await withinTestDeadline {
          while asked.withLock({ $0 }) == 0 { try await Task.sleep(for: .milliseconds(2)) }
        }
        #expect(storage.get(sessionKey("kb-a")) == nil)
        #expect(
          browser.knowledgeBases.value.map(\.id) == (by == "signOut" ? ["kb-a", "kb-b"] : ["kb-b"]))
        #expect(browser.activeKbId.value == "kb-b")
      } catch {
        try? await browser.close()
        throw error
      }
      try await browser.close()
    })
}

@Test(arguments: ["signOut", "removal"])
func anIssuerThatNeverAnswersTheRevocationDelaysNoForgetting(by: String) async throws {
  let connected = Mutex(0)
  try await silentServer(
    connected: { connected.withLock { $0 += 1 } },
    run: { base, http in
      let (browser, storage) = try await registryHoldingASignIn(base + "/revoke", http: http)
      do {
        // The issuer is waited on for four test deadlines: a forgetting that waited on it would
        // be called hung.
        try await withinTestDeadline { try await forget(browser, storage, by: by) }
        try await withinTestDeadline {
          while connected.withLock({ $0 }) == 0 { try await Task.sleep(for: .milliseconds(2)) }
        }
        #expect(storage.get(sessionKey("kb-a")) == nil)
        #expect(
          browser.knowledgeBases.value.map(\.id) == (by == "signOut" ? ["kb-a", "kb-b"] : ["kb-b"]))
        #expect(browser.activeKbId.value == "kb-b")
      } catch {
        try? await browser.close()
        throw error
      }
      try await withinTestDeadline { try await browser.close() }
    })
}
