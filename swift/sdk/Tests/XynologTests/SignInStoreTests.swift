import Foundation
import Synchronization
import Testing
import XynologProtocolData

@testable import Xynolog

#if canImport(Darwin)
  import Darwin
#else
  import Glibc
#endif

@Test func stateHomeRunsEverySharedCase() throws {
  for row in try ProtocolData.signInStoreCases(Checkout.tree).cases {
    let system = try decoded(System.self, encoded(row.os))
    let actual = stateDir(
      system: system, home: row.home, xdgStateHome: row.xdgStateHome,
      localAppData: row.localAppData)
    #expect(actual == row.dir, "\(row.why)")
  }
}
@Test func everyStoreRunsEveryRenewalRace() async throws {
  let rows = try ProtocolData.signInStoreCases(Checkout.tree).renewals
  for disk in [false, true] {
    for row in rows {
      let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
      defer { try? FileManager.default.removeItem(at: root) }
      let store: any SignInKept =
        disk
        ? SignInStore(path: root.appendingPathComponent(signInFileName)).entry("local:test")
        : MemorySignIn()
      let expired = Set(row.expired)
      let now = Date().timeIntervalSince1970
      func access(_ name: String) throws -> String {
        try jwt(
          .object([
            "iss": .string("https://issuer"), "email": .string("alice@test"), "name": .string(name),
            "exp": .number(now + (expired.contains(name) ? -3600 : 3600)),
          ]))
      }
      func held(_ entry: ProtocolData.SignInStoreCasesKept) throws -> StoredSession {
        try StoredSession(
          access: AccessToken(access(entry.token)), refresh: entry.refreshToken,
          clientId: scriptClientID, tokenEndpoint: "http://issuer/token")
      }
      let initial = try held(row.kept)
      try await store.keep(initial)
      let before = row.meanwhile?.when == .before
      let replacement = try row.meanwhile?.theirs.map(held)
      func alter() async throws {
        if let replacement { try await store.keep(replacement) } else { try await store.forget() }
      }
      if before { try await alter() }
      let nextAccess = try access(row.issues.token)
      let nextRefresh = row.issues.refreshToken
      let spent = Mutex<[String]>([])
      let holding = try row.holding.map(access)
      let during = row.meanwhile != nil && !before
      let given = try await renewKept(store, holding: holding) { read in
        spent.withLock { $0.append(read.refresh) }
        if during {
          if let replacement { try await store.keep(replacement) } else { try await store.forget() }
        }
        return IssuedTokens(access: nextAccess, refresh: nextRefresh ?? read.refresh)
      }
      let spends: [String] = if let spends = row.spends { [spends] } else { [] }
      #expect(spent.withLock { $0 } == spends)
      #expect(given == (try row.gives.map(access)))
      let left = try await store.held()
      if let leaves = row.leaves {
        let expected = try held(leaves)
        #expect(left?.access == expected.access)
        #expect(left?.refresh == expected.refresh)
      } else {
        #expect(left == nil)
      }
    }
  }
}
@Test func anEntryWhoseAccessTokenIsEmptyIsNoSignIn() async throws {
  let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
  defer { try? FileManager.default.removeItem(at: root) }
  let store = SignInStore(path: root.appendingPathComponent(signInFileName))
  func stored(_ token: String) -> JSONValue {
    .object([
      "token": .string(token), "refreshToken": .string("refresh-1"), "obtainedAt": .string("x"),
      "issuer": .string("https://issuer"), "tokenEndpoint": .string("http://issuer/token"),
    ])
  }
  try store.change { document in
    document["empty"] = stored("")
    document["held"] = stored("access-1")
    return ((), true)
  }
  #expect(try await store.entry("empty").held() == nil)
  #expect(try await store.entry("held").held()?.access == AccessToken("access-1"))
}
@Test func diskStoreKeepsUnknownMembersAndOwnerOnlyModes() async throws {
  let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
  defer { try? FileManager.default.removeItem(at: root) }
  let store = SignInStore(path: root.appendingPathComponent(signInFileName))
  try store.change { document in
    document["future"] = .array([.null, .bool(true)])
    return ((), true)
  }
  let entry = store.entry("local:test")
  let token = try jwt(.object(["iss": .string("https://issuer"), "exp": .number(1_900_000_000)]))
  try await entry.keep(
    StoredSession(
      access: AccessToken(token), refresh: "refresh", clientId: scriptClientID,
      tokenEndpoint: "http://issuer/token"))
  #expect(try store.read()["future"] == .array([.null, .bool(true)]))
  for (path, mode) in [
    (root, 0o700), (root.appendingPathComponent(signInFileName), 0o600),
    (root.appendingPathComponent(signInLockName), 0o600),
  ] {
    let attributes = try FileManager.default.attributesOfItem(atPath: path.path)
    #expect((attributes[.posixPermissions] as? NSNumber)?.intValue == mode)
  }
  try await entry.forget()
  #expect(try store.read()["future"] == .array([.null, .bool(true)]))
}
@Test func diskStoreRunsEveryLayoutRow() async throws {
  for row in try ProtocolData.signInStoreCases(Checkout.tree).layout {
    let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    defer { try? FileManager.default.removeItem(at: root) }
    try FileManager.default.createDirectory(
      at: root, withIntermediateDirectories: true, attributes: [.posixPermissions: 0o700])
    let path = root.appendingPathComponent(signInFileName)
    #expect(
      FileManager.default.createFile(
        atPath: path.path, contents: Data(row.read.utf8), attributes: [.posixPermissions: 0o600]))
    let entry = SignInStore(path: path).entry("local:gone")
    if let written = row.written {
      try await entry.forget()
      #expect(try Data(contentsOf: path) == Data(written.utf8), "\(row.why)")
    } else {
      await #expect(throws: (any Error).self, "\(row.why)") { try await entry.forget() }
      #expect(try Data(contentsOf: path) == Data(row.read.utf8), "\(row.why)")
      await #expect(throws: (any Error).self, "\(row.why)") { try await entry.held() }
    }
    #expect(
      try Set(FileManager.default.contentsOfDirectory(atPath: root.path))
        == [signInFileName, signInLockName], "\(row.why)")
  }
}
@Test func diskStoreRefusesAKeepOverEveryLayoutRowItCannotWrite() async throws {
  let token = try jwt(.object(["iss": .string("https://issuer"), "exp": .number(1_900_000_000)]))
  let signIn = StoredSession(
    access: AccessToken(token), refresh: "refresh", clientId: scriptClientID,
    tokenEndpoint: "http://issuer/token")
  for row in try ProtocolData.signInStoreCases(Checkout.tree).layout {
    guard row.written == nil else { continue }
    let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    defer { try? FileManager.default.removeItem(at: root) }
    try FileManager.default.createDirectory(
      at: root, withIntermediateDirectories: true, attributes: [.posixPermissions: 0o700])
    let path = root.appendingPathComponent(signInFileName)
    #expect(
      FileManager.default.createFile(
        atPath: path.path, contents: Data(row.read.utf8), attributes: [.posixPermissions: 0o600]))
    let entry = SignInStore(path: path).entry("local:test")
    await #expect(throws: (any Error).self, "\(row.why)") { try await entry.keep(signIn) }
    #expect(try Data(contentsOf: path) == Data(row.read.utf8), "\(row.why)")
    #expect(
      try Set(FileManager.default.contentsOfDirectory(atPath: root.path))
        == [signInFileName, signInLockName], "\(row.why)")
  }
}
#if os(Linux)
  @Test func diskStoreWaitsForAnotherProcessesFlock() async throws {
    let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
    defer { try? FileManager.default.removeItem(at: root) }
    let process = Process()
    let input = Pipe()
    let output = Pipe()
    process.executableURL = URL(fileURLWithPath: "/usr/bin/flock")
    process.arguments = [
      "-x", root.appendingPathComponent(signInLockName).path, "/bin/sh", "-c",
      "printf locked; read release",
    ]
    process.standardInput = input
    process.standardOutput = output
    try process.run()
    defer {
      if process.isRunning { process.terminate() }
      process.waitUntilExit()
    }
    let locked = output.fileHandleForReading.readData(ofLength: 6)
    #expect(String(decoding: locked, as: UTF8.self) == "locked")
    let completed = Mutex(false)
    let store = SignInStore(path: root.appendingPathComponent(signInFileName))
    let writing = Task.detached {
      try store.change { document in
        document["test"] = .bool(true)
        return ((), true)
      }
      completed.withLock { $0 = true }
    }
    try await Task.sleep(for: .milliseconds(30))
    #expect(!completed.withLock { $0 })
    try input.fileHandleForWriting.write(contentsOf: Data("release\n".utf8))
    try await withinTestDeadline { try await writing.value }
    #expect(completed.withLock { $0 })
  }
#endif
