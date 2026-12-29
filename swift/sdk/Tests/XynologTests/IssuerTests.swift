import AsyncHTTPClient
import CryptoExtras
import Foundation
import NIOCore
import NIOHTTP1
import NIOPosix
import Synchronization
import Testing
import XynologProtocolData

@testable import Xynolog
@testable import XynologTesting

@Test func assertionsRunEverySharedCaseAndSignThePostedForm() async throws {
  let table = try ProtocolData.sessionClientAssertionCases(Checkout.tree)
  for row in table.thumbprints {
    let n = try #require(base64URLData(row.jwk.n))
    let e = try #require(base64URLData(row.jwk.e))
    #expect(thumbprint(modulus: n, publicExponent: e) == row.thumbprint)
  }
  for row in table.cases {
    let n = try #require(base64URLData(row.jwk.n))
    let e = try #require(base64URLData(row.jwk.e))
    #expect(
      try JSONValue.object(assertionHeader(modulus: n, publicExponent: e)) == encoded(row.header))
    let claims = assertionClaims(
      clientId: row.clientId, tokenEndpoint: row.tokenEndpoint, issuedAt: row.issuedAt,
      jti: row.jti)
    #expect(try JSONValue.object(claims) == encoded(row.claims))
  }
  let key = try _RSA.Signing.PrivateKey(keySize: .bits2048)
  let proof = try clientProof(
    .key(issuer: "issuer", clientId: "worker", privateKey: key), endpoint: "https://issuer/token")
  let posted = Dictionary(uniqueKeysWithValues: proof)
  #expect(Set(posted.keys) == Set(table.form))
  // The table's grantType is a constant its type checks as it reads it, and writes back.
  #expect(try posted["grant_type"] == required(encoded(table).object, "grantType").text)
  #expect(posted["client_assertion_type"] == table.assertionType)
  let assertion = try #require(posted["client_assertion"])
  let parts = assertion.split(separator: ".")
  let bytes = try #require(base64URLData(String(parts[2])))
  #expect(
    key.publicKey.isValidSignature(
      _RSA.Signing.RSASignature(rawRepresentation: bytes),
      for: Data(parts.prefix(2).joined(separator: ".").utf8), padding: .insecurePKCS1v1_5))
  let claims = try JSONDecoder().decode(
    [String: JSONValue].self, from: #require(base64URLData(String(parts[1]))))
  #expect(
    try number(required(claims, "exp")) - number(required(claims, "iat"))
      == Double(table.lifetimeSeconds))
  let second = try clientProof(
    .key(issuer: "issuer", clientId: "worker", privateKey: key), endpoint: "https://issuer/token")
  #expect(Dictionary(uniqueKeysWithValues: second)["client_assertion"] != assertion)
}
@Test func serviceTokenSerializesGrantsCachesThemAndNeverEchoesCredentials() async throws {
  let calls = Mutex(0)
  let origin = Mutex("")
  let token = try jwt(.object(["exp": .number(Date().timeIntervalSince1970 + 3600)]))
  try await httpServer(
    { path, _, body in
      if path.hasSuffix("openid-configuration") {
        return (200, ["token_endpoint": .string(origin.withLock { $0 } + "/token")])
      }
      #expect(form(body)["client_secret"] == "secret&=☃")
      calls.withLock { $0 += 1 }
      return (200, ["access_token": .string(token), "expires_in": .number(3600)])
    },
    run: { base, http in
      origin.withLock { $0 = base }
      let credential = Credential.secret(
        issuer: base, clientId: "worker", clientSecret: "secret&=☃")
      #expect(!credential.description.contains("secret&"))
      let source = ServiceToken(credential: credential, httpClient: http, timing: TransportTiming())
      try await withThrowingTaskGroup(of: String.self) { group in
        for _ in 0..<10 { group.addTask { try await source.authorization() } }
        for try await value in group { #expect(value == "Bearer " + token) }
      }
      #expect(calls.withLock { $0 } == 1)
    })
}
@Test func whoAmIUsesOneRequestAndClassifiesCredentialRefusalRate() async throws {
  let calls = Mutex<[String]>([])
  try await httpServer(
    { path, headers, _ in
      calls.withLock { $0.append(path) }
      #expect(headers.first(name: "Authorization") == "Bearer token")
      return (
        429, ["error": .string("refused"), "code": .string(LimitRefusalCode.refusalRate.rawValue)]
      )
    },
    run: { base, http in
      do {
        _ = try await whoAmI(
          baseUrl: base, token: "token", httpClient: http, timing: TransportTiming())
        Issue.record("Refusal succeeded")
      } catch let error as TransportError {
        #expect(error.reason == .unauthorized)
        #expect(error.status == 429)
      }
    })
  #expect(calls.withLock { $0 } == ["/api/users/me"])
}
/// What `whoAmI` comes to at a gateway that, to each ask in turn, closes the connection before any
/// response where `closes` says so and otherwise answers `status`, and how many asks it was sent.
private func askedWhoAmI(closes: [Bool], status: Int) async throws -> (
  Result<UserResponse, TransportError>, Int
) {
  let asks = Mutex(0)
  let user = try encoded(
    UserResponse(
      did: personDid("example.org", "alice"), email: nil, name: "alice", image: nil,
      domain: "example.org")
  ).object
  let outcome = try await httpServer(
    { _, _, _ in
      let ask = asks.withLock { asked in
        defer { asked += 1 }
        return asked
      }
      if ask < closes.count, closes[ask] { return nil }
      return (status, status == 200 ? user : ["error": .string("not now")])
    },
    run: { base, http in
      do {
        return Result<UserResponse, TransportError>.success(
          try await whoAmI(
            baseUrl: base, token: "token", httpClient: http, timing: TransportTiming()))
      } catch let error as TransportError { return .failure(error) }
    })
  return (outcome, asks.withLock { $0 })
}
// TRANSPORT-CONTRACT § Failures, session/cases.json startup: who a token is is asked by a read,
// sent once more when it got no answer, and never after an answer.
@Test func whoAmIUnansweredIsAskedOnceMoreAndTheTwoAreOneAsk() async throws {
  let (answered, asks) = try await askedWhoAmI(closes: [true], status: 200)
  #expect(asks == 2)
  #expect(try answered.get().name == "alice")
}
@Test func whoAmIUnansweredTwiceIsNotAskedAThirdTime() async throws {
  let (unanswered, asks) = try await askedWhoAmI(closes: [true, true, true], status: 200)
  #expect(asks == 2)
  guard case .failure(let error) = unanswered else {
    Issue.record("An ask unanswered twice was answered")
    return
  }
  #expect(error.reason == .unavailable)
  #expect(error.status == nil)
}
@Test func whoAmIAnsweredUnavailableIsNotAskedAgain() async throws {
  let (refused, asks) = try await askedWhoAmI(closes: [], status: 503)
  #expect(asks == 1)
  guard case .failure(let error) = refused else {
    Issue.record("A 503 was taken for who the token is")
    return
  }
  #expect(error.status == 503)
}
@Test func whoAmIWhoseResponseBrokeOffAfterItsStatusIsNotAskedAgain() async throws {
  let asks = Mutex(0)
  let broken = try await breakingOffServer(
    asked: { asks.withLock { $0 += 1 } },
    run: { base, http in
      do {
        _ = try await whoAmI(
          baseUrl: base, token: "token", httpClient: http, timing: TransportTiming())
        return TransportError?.none
      } catch let error as TransportError { return error }
    })
  #expect(asks.withLock { $0 } == 1)
  let error = try #require(broken, "A response broken off after its status was taken for a user")
  #expect(error.reason == .error)
  #expect(error.status == 200)
}
/// One read through `http` that the server answers, read to its end, so the connection it came on
/// is pooled for the next request.
private func warmed(_ base: String, _ http: HTTPClient) async throws {
  let response = try await http.execute(
    HTTPClientRequest(url: base + "/warm"), timeout: .seconds(10))
  #expect(response.status == .ok)
  _ = try await response.body.collect(upTo: 1024)
}
/// The connections the requests to `path` came on, in the order they came, once the first request
/// was the read that warmed connection 0.
private func sent(to path: String, of sent: [Sent]) -> [Int] {
  #expect(sent.first == Sent(path: "/warm", connection: 0))
  return sent.filter { $0.path == path }.map(\.connection)
}
// TRANSPORT-CONTRACT § Failures: a session's ask of who its token is, closed unanswered every time,
// is sent once more by the SDK and by nothing beneath it. The first ask goes out on a connection
// AsyncHTTPClient pooled, where a library that resends on a reused connection would send it again.
@Test func whoAmIClosedUnansweredEachTimeOnAPooledConnectionReachesTheGatewayTwice() async throws {
  let requests = Mutex<[Sent]>([])
  let unanswered = try await firstAnsweringServer(
    sent: { request in requests.withLock { $0.append(request) } },
    run: { base, http in
      try await warmed(base, http)
      do {
        _ = try await whoAmI(
          baseUrl: base, token: "token", httpClient: http, timing: TransportTiming())
        return TransportError?.none
      } catch let error as TransportError { return error }
    })
  let asks = sent(to: GatewayRoute.getCurrentUser.path, of: requests.withLock { $0 })
  #expect(asks.count == 2, "the ask is sent once, and once more")
  #expect(asks.first == 0, "the first ask is sent on the pooled connection")
  #expect(try #require(unanswered, "An ask nobody answered was answered").reason == .unavailable)
}
// TRANSPORT-CONTRACT § Failures: a read closed unanswered every time is sent once more by the SDK
// and by nothing beneath it, its first sending on a connection AsyncHTTPClient pooled.
@Test func aReadClosedUnansweredEachTimeOnAPooledConnectionReachesTheGatewayTwice() async throws {
  let requests = Mutex<[Sent]>([])
  let unanswered = try await firstAnsweringServer(
    sent: { request in requests.withLock { $0.append(request) } },
    run: { base, http in
      try await warmed(base, http)
      let transport = HttpTransport(
        baseUrl: base, httpClient: http, token: "token", channels: [], timing: TransportTiming())
      defer { transport.dispose() }
      do {
        _ = try await transport.getStatus()
        return TransportError?.none
      } catch let error as TransportError { return error }
    })
  let reads = sent(to: GatewayRoute.getStatus.path, of: requests.withLock { $0 })
  #expect(reads.count == 2, "the read is sent once, and once more")
  #expect(reads.first == 0, "the first read is sent on the pooled connection")
  #expect(try #require(unanswered, "A read nobody answered was answered").reason == .unavailable)
}
@Test func deviceSignInPollsThenKeepsRotatedTokensAndSignOutForgetsThem() async throws {
  let origin = Mutex("")
  let polls = Mutex(0)
  let requests = Mutex<[String]>([])
  let access = try jwt(
    .object(["iss": .string("https://issuer"), "exp": .number(Date().timeIntervalSince1970 + 3600)])
  )
  try await httpServer(
    { path, _, data in
      requests.withLock { $0.append(path) }
      let base = origin.withLock { $0 }
      switch path {
      case "/.well-known/oauth-protected-resource":
        return (
          200,
          [
            "authorization_servers": .array([.string(base)]),
            "bearer_methods_supported": .array([.string("header")]),
            "resource": .string("https://kb"),
          ]
        )
      case "/.well-known/openid-configuration":
        return (
          200,
          [
            "issuer": .string(base), "authorization_endpoint": .string(base + "/authorize"),
            "token_endpoint": .string(base + "/token"),
            "device_authorization_endpoint": .string(base + "/device"),
            "revocation_endpoint": .string(base + "/revoke"),
          ]
        )
      case "/device":
        #expect(form(data)["client_id"] == scriptClientID)
        #expect(form(data)["scope"] == signInScope.value)
        return (
          200,
          [
            "device_code": .string("device"), "user_code": .string("ABCD"),
            "verification_uri": .string("https://issuer/approve"), "expires_in": .number(30),
            "interval": .number(0),
          ]
        )
      case "/token":
        let count = polls.withLock { value in
          value += 1
          return value
        }
        #expect(form(data)["device_code"] == "device")
        return count == 1
          ? (400, ["error": .string("authorization_pending")])
          : (200, ["access_token": .string(access), "refresh_token": .string("refresh")])
      case "/revoke":
        #expect(form(data)["token"] == "refresh")
        return (503, ["error": .string("unavailable")])
      default: return (404, [:])
      }
    },
    run: { base, http in
      origin.withLock { $0 = base }
      let url = try #require(URLComponents(string: base))
      let target = KbTarget(
        id: "test",
        label: "test",
        endpoint: .httpEndpoint(
          HttpEndpoint(host: "127.0.0.1", port: try #require(url.port), protocol: .http)))
      let kept = MemorySignIn()
      let codes = Mutex<[String]>([])
      try await signInDevice(kb: target, kept: kept, httpClient: http, timing: TransportTiming()) {
        code in
        codes.withLock { $0.append(code.userCode) }
      }
      #expect(codes.withLock { $0 } == ["ABCD"])
      #expect(await kept.held()?.access == AccessToken(access))
      try await signOut(kept, httpClient: http, timing: TransportTiming())
      #expect(await kept.held() == nil)
    })
  #expect(polls.withLock { $0 } == 2)
  #expect(!requests.withLock { $0 }.contains("/bus/subscribe"))
}
@Test func aDeviceCodeWhoseLifetimeIsNoWholeNumberOfSecondsIsRefused() async throws {
  let origin = Mutex("")
  let requests = Mutex<[String]>([])
  try await httpServer(
    { path, _, _ in
      requests.withLock { $0.append(path) }
      let base = origin.withLock { $0 }
      switch path {
      case "/.well-known/oauth-protected-resource":
        return (
          200,
          [
            "authorization_servers": .array([.string(base)]),
            "bearer_methods_supported": .array([.string("header")]),
            "resource": .string("https://kb"),
          ]
        )
      case "/.well-known/openid-configuration":
        return (
          200,
          [
            "issuer": .string(base), "authorization_endpoint": .string(base + "/authorize"),
            "token_endpoint": .string(base + "/token"),
            "device_authorization_endpoint": .string(base + "/device"),
          ]
        )
      case "/device":
        // A code's lifetime is a whole number of seconds (DeviceCode.expiresIn).
        return (
          200,
          [
            "device_code": .string("device"), "user_code": .string("ABCD"),
            "verification_uri": .string("https://issuer/approve"), "expires_in": .number(599.5),
          ]
        )
      default: return (404, [:])
      }
    },
    run: { base, http in
      origin.withLock { $0 = base }
      let url = try #require(URLComponents(string: base))
      let target = KbTarget(
        id: "test",
        label: "test",
        endpoint: .httpEndpoint(
          HttpEndpoint(host: "127.0.0.1", port: try #require(url.port), protocol: .http)))
      let shown = Mutex<[DeviceCode]>([])
      do {
        try await signInDevice(
          kb: target, kept: MemorySignIn(), httpClient: http, timing: TransportTiming()
        ) { code in
          shown.withLock { $0.append(code) }
        }
        Issue.record("A lifetime in fractions of a second was accepted")
      } catch let refused as SignInError {
        #expect(refused.reason == .exchange)
        #expect(refused.status == 200)
      }
      #expect(shown.withLock { $0 }.isEmpty)
    })
  #expect(!requests.withLock { $0 }.contains("/token"))
}
@Test func anAgentKeepsItsTokenWhenRenewalIsRefused() async throws {
  let origin = Mutex("")
  let grants = Mutex(0)
  let asks = Mutex(0)
  let access = try jwt(
    .object(["iss": .string("issuer"), "exp": .number(Date().timeIntervalSince1970 + 3600)]))
  try await httpServer(
    { path, _, _ in
      if path.hasSuffix("openid-configuration") {
        return (200, ["token_endpoint": .string(origin.withLock { $0 } + "/token")])
      }
      if path == "/token" {
        let count = grants.withLock { value in
          value += 1
          return value
        }
        return count == 1
          ? (200, ["access_token": .string(access)])
          : (401, ["error": .string("secret echoed by issuer")])
      }
      asks.withLock { $0 += 1 }
      return (
        200,
        [
          "did": .string("did:web:kb:agents:worker"), "domain": .string("kb"), "email": .null,
          "name": .null, "image": .null,
        ]
      )
    },
    run: { base, http in
      origin.withLock { $0 = base }
      let service = ServiceToken(
        credential: .secret(issuer: base, clientId: "worker", clientSecret: "secret"),
        httpClient: http, timing: TransportTiming())
      let agent = AgentToken(
        gateway: base, service: service, httpClient: http, timing: TransportTiming())
      defer { agent.dispose() }
      try await agent.signIn()
      #expect(try await agent.did.value == "did:web:kb:agents:worker")
      #expect(try await agent.refresh(access) == nil)
      #expect(agent.token.value == access)
      #expect(asks.withLock { $0 } == 1)
      do {
        _ = try await service.renew(refused: access)
        Issue.record("Refused grant succeeded")
      } catch let error as SignInError { #expect(!error.description.contains("secret")) }
    })
}
// A wait is for the token it was counted from. The issuer answers an agent's renewal on its
// schedule "not now", so it is tried again on the refresh backoff; a refusal renews the token in
// between, and the attempt after it renews nothing.
@Test func anAgentsScheduledRenewalRenewsNothingOnceARefusalHasRenewedItsToken() async throws {
  let origin = Mutex("")
  let grants = Mutex(0)
  let now = Date().timeIntervalSince1970
  // It falls due minRefreshDelayMs after the agent signs in.
  let first = try jwt(.object(["exp": .number(now + 20), "iat": .number(now)]))
  let renewed = try jwt(.object(["exp": .number(now + 3600), "name": .string("renewed")]))
  let again = try jwt(.object(["exp": .number(now + 3600), "name": .string("again")]))
  try await httpServer(
    { path, _, _ in
      if path.hasSuffix("openid-configuration") {
        return (200, ["token_endpoint": .string(origin.withLock { $0 } + "/token")])
      }
      if path == "/token" {
        let count = grants.withLock { value in
          value += 1
          return value
        }
        switch count {
        case 1: return (200, ["access_token": .string(first)])
        case 2: return (503, [:])
        case 3: return (200, ["access_token": .string(renewed)])
        default: return (200, ["access_token": .string(again)])
        }
      }
      return (
        200,
        [
          "did": .string("did:web:kb:agents:worker"), "domain": .string("kb"), "email": .null,
          "name": .null, "image": .null,
        ]
      )
    },
    run: { base, http in
      origin.withLock { $0 = base }
      let clock = TestClock()
      let service = ServiceToken(
        credential: .secret(issuer: base, clientId: "worker", clientSecret: "secret"),
        httpClient: http, timing: TransportTiming(), clock: clock)
      let agent = AgentToken(
        gateway: base, service: service, httpClient: http, timing: TransportTiming())
      defer { agent.dispose() }
      try await agent.signIn()
      let due = clock.now.advanced(by: .milliseconds(Timings.minRefreshDelayMs))
      try await withinTestDeadline {
        while !clock.wakes.contains(where: { $0 <= due }) {
          try await Task.sleep(for: .milliseconds(1))
        }
      }
      clock.advance(by: .milliseconds(Timings.minRefreshDelayMs))
      let retried = clock.now.advanced(by: .milliseconds(Timings.refreshRetry.initialDelayMs))
      try await withinTestDeadline {
        while !clock.wakes.contains(where: { $0 <= retried }) {
          try await Task.sleep(for: .milliseconds(1))
        }
      }
      #expect(grants.withLock { $0 } == 2)
      #expect(try await agent.refresh(first) == renewed)
      clock.advance(by: .milliseconds(Timings.refreshRetry.initialDelayMs))
      // An attempt that renewed anyway would have reached the issuer by now.
      try await Task.sleep(for: .milliseconds(240))
      #expect(grants.withLock { $0 } == 3, "the scheduled renewal renewed the refusal's token")
      #expect(agent.token.value == renewed)
    })
}
// The issuer holds its answer to a refusal's grant, on the server's own thread, while the agent is
// disposed.
@Test func anAgentDisposedWhileItsTokenIsRenewedGivesTheRefusalNoTokenAndRenewsNothingAfter()
  async throws
{
  let origin = Mutex("")
  let grants = Mutex(0)
  let holding = Watched(false)
  let granting = DispatchSemaphore(value: 0)
  let now = Date().timeIntervalSince1970
  let first = try jwt(.object(["exp": .number(now + 3600), "name": .string("first")]))
  let second = try jwt(.object(["exp": .number(now + 3600), "name": .string("second")]))
  let late = try jwt(.object(["exp": .number(now + 3600), "name": .string("late")]))
  try await httpServer(
    { path, _, _ in
      if path.hasSuffix("openid-configuration") {
        return (200, ["token_endpoint": .string(origin.withLock { $0 } + "/token")])
      }
      if path == "/token" {
        let count = grants.withLock { value in
          value += 1
          return value
        }
        switch count {
        case 1: return (200, ["access_token": .string(first)])
        case 2: return (200, ["access_token": .string(second)])
        default: break
        }
        holding.set(true)
        _ = granting.wait(timeout: .now() + 10)
        return (200, ["access_token": .string(late)])
      }
      return (
        200,
        [
          "did": .string("did:web:kb:agents:worker"), "domain": .string("kb"), "email": .null,
          "name": .null, "image": .null,
        ]
      )
    },
    run: { base, http in
      defer { granting.signal() }
      origin.withLock { $0 = base }
      let service = ServiceToken(
        credential: .secret(issuer: base, clientId: "worker", clientSecret: "secret"),
        httpClient: http, timing: TransportTiming())
      let agent = AgentToken(
        gateway: base, service: service, httpClient: http, timing: TransportTiming())
      defer { agent.dispose() }
      try await agent.signIn()
      #expect(try await agent.refresh(first) == second)
      let refusing = Task { try await agent.refresh(second) }
      try await withinTestDeadline { for await held in holding where held { return } }
      agent.dispose()
      // The dispose ended the renewal: the refusal is given no token, rather than a cancellation
      // it never had.
      #expect(try await withinTestDeadline { try await refusing.value } == nil)
      // A disposed agent gives no token, whatever token was refused, and asks the issuer for
      // nothing.
      #expect(try await agent.refresh(second) == nil)
      #expect(try await agent.refresh(first) == nil)
      // The answer that comes later is not taken.
      granting.signal()
      #expect(try await withinTestDeadline { try await service.token() } == late)
      #expect(agent.token.value == second)
      #expect(grants.withLock { $0 } == 3)
    })
}
// An agent whose first grant failed holds no token. A refusal of a request that carried none
// renews it, as every SDK's agent does.
@Test func anAgentHoldingNoTokenRenewsWhenARefusalNamesNone() async throws {
  let origin = Mutex("")
  let grants = Mutex(0)
  let granted = try jwt(
    .object(["name": .string("granted"), "exp": .number(Date().timeIntervalSince1970 + 3600)]))
  try await httpServer(
    { path, _, _ in
      if path.hasSuffix("openid-configuration") {
        return (200, ["token_endpoint": .string(origin.withLock { $0 } + "/token")])
      }
      if path == "/token" {
        let count = grants.withLock { value in
          value += 1
          return value
        }
        return count == 1 ? (503, [:]) : (200, ["access_token": .string(granted)])
      }
      return (404, [:])
    },
    run: { base, http in
      origin.withLock { $0 = base }
      let service = ServiceToken(
        credential: .secret(issuer: base, clientId: "worker", clientSecret: "secret"),
        httpClient: http, timing: TransportTiming())
      let agent = AgentToken(
        gateway: base, service: service, httpClient: http, timing: TransportTiming())
      defer { agent.dispose() }
      do {
        try await agent.signIn()
        Issue.record("A sign-in whose grant failed succeeded")
      } catch is SignInError {}
      #expect(agent.token.value == nil)
      #expect(try await agent.refresh(nil) == granted)
      #expect(agent.token.value == granted)
      #expect(grants.withLock { $0 } == 2)
    })
}
@Test func immediateStreamAndStartupRefusalsShareTheSessionsRenewal() async throws {
  let grants = Mutex(0)
  let asks = Mutex(0)
  let old = try jwt(
    .object([
      "iss": .string("issuer"), "name": .string("old"),
      "exp": .number(Date().timeIntervalSince1970 + 3600),
    ]))
  let renewed = try jwt(
    .object([
      "iss": .string("issuer"), "name": .string("new"),
      "exp": .number(Date().timeIntervalSince1970 + 3600),
    ]))
  try await httpServer(
    { path, headers, _ in
      if path == "/token" {
        grants.withLock { $0 += 1 }
        return (200, ["access_token": .string(renewed)])
      }
      if headers.first(name: "Authorization") == "Bearer " + old {
        return (401, ["error": .string("refused")])
      }
      if path == "/api/users/me" {
        asks.withLock { $0 += 1 }
        return (
          200,
          [
            "did": .string("did:web:kb:users:alice"), "domain": .string("kb"), "email": .null,
            "name": .null, "image": .null,
          ]
        )
      }
      return (200, [:])
    },
    run: { origin, http in
      let port = try #require(URLComponents(string: origin)?.port)
      let target = KbTarget(
        id: "test", label: "test",
        endpoint: .httpEndpoint(HttpEndpoint(host: "127.0.0.1", port: port, protocol: .http)))
      let kept = MemorySignIn(
        StoredSession(
          access: AccessToken(old), refresh: "refresh", clientId: scriptClientID,
          tokenEndpoint: origin + "/token")
      )
      let opened = try await sessionFromKept(
        kb: target, kept: kept, httpClient: http, clientTiming: ClientTiming(),
        transportTiming: TransportTiming())
      defer { opened.dispose() }
      try await opened.session.ready()
      #expect(opened.session.token.value == renewed)
      #expect(opened.session.user.value?.did.value == "did:web:kb:users:alice")
      #expect(grants.withLock { $0 } == 1)
      #expect(asks.withLock { $0 } == 1)
      #expect(opened.client.baseUrl == origin)
      let auth = try #require(opened.client.auth)
      #expect(try await auth.me().did == opened.session.user.value?.did)
      #expect(asks.withLock { $0 } == 2)
      opened.dispose()
      #expect(opened.client.state.value == .closed)
    })
}

// A session opened over a kept sign-in asks the gateway who its token is unless it is told not
// to: leaving `validate` out asks once, and `validate: false` asks nobody.
@Test func aSessionOverAKeptSignInAsksWhoItsTokenIsUnlessToldNotTo() async throws {
  let access = try jwt(
    .object(["iss": .string("issuer"), "exp": .number(Date().timeIntervalSince1970 + 3600)]))
  for validate in [nil, false] as [Bool?] {
    let why = validate.map { "validate: \($0)" } ?? "validate left out"
    let asks = Mutex(0)
    try await httpServer(
      { path, _, _ in
        guard path == "/api/users/me" else { return (200, [:]) }
        asks.withLock { $0 += 1 }
        return (
          200,
          [
            "did": .string("did:web:kb:users:alice"), "domain": .string("kb"), "email": .null,
            "name": .null, "image": .null,
          ]
        )
      },
      run: { origin, http in
        let port = try #require(URLComponents(string: origin)?.port)
        let target = KbTarget(
          id: "test", label: "test",
          endpoint: .httpEndpoint(HttpEndpoint(host: "127.0.0.1", port: port, protocol: .http)))
        let kept = MemorySignIn(
          StoredSession(
            access: AccessToken(access), refresh: "refresh", clientId: scriptClientID,
            tokenEndpoint: origin + "/token"))
        let opened: OpenedSession
        if let validate {
          opened = try await sessionFromKept(
            kb: target, kept: kept, httpClient: http, validate: validate,
            clientTiming: ClientTiming(), transportTiming: TransportTiming())
        } else {
          opened = try await sessionFromKept(
            kb: target, kept: kept, httpClient: http, clientTiming: ClientTiming(),
            transportTiming: TransportTiming())
        }
        defer { opened.dispose() }
        try await withinTestDeadline { try await opened.session.ready() }
        #expect(opened.session.token.value == access, "\(why)")
        if validate == false {
          #expect(asks.withLock { $0 } == 0, "\(why)")
          #expect(opened.session.user.value == nil, "\(why)")
        } else {
          #expect(asks.withLock { $0 } == 1, "\(why)")
          #expect(opened.session.user.value?.did.value == "did:web:kb:users:alice", "\(why)")
        }
      })
  }
}

@Test func concurrentRedirectCallbacksExchangeTheCodeOnce() async throws {
  let origin = Mutex("")
  let verifier = Mutex("")
  let exchanges = Mutex(0)
  let redirect = "xynolog://sign-in?where=a+b"
  try await httpServer(
    { path, _, body in
      let base = origin.withLock { $0 }
      switch path {
      case "/.well-known/oauth-protected-resource":
        return (
          200,
          [
            "authorization_servers": .array([.string(base)]),
            "bearer_methods_supported": .array([.string("header")]),
            "resource": .string("https://kb"),
          ]
        )
      case "/.well-known/openid-configuration":
        return (
          200,
          [
            "issuer": .string(base),
            "authorization_endpoint": .string(base + "/authorize?keep=yes"),
            "token_endpoint": .string(base + "/token"),
          ]
        )
      case "/token":
        exchanges.withLock { $0 += 1 }
        let posted = form(body)
        #expect(posted["code"] == "one-use-code")
        #expect(posted["grant_type"] == "authorization_code")
        #expect(posted["redirect_uri"] == redirect)
        #expect(posted["code_verifier"] == verifier.withLock { $0 })
        return (200, ["access_token": .string("access"), "refresh_token": .string("refresh")])
      default: return (404, [:])
      }
    },
    run: { base, http in
      origin.withLock { $0 = base }
      let url = try #require(URLComponents(string: base))
      let target = HttpEndpoint(host: "127.0.0.1", port: try #require(url.port), protocol: .http)
      let storage = MemorySessionStorage()
      let address = try await beginAuthorization(
        BeginAuthorizationOptions(target: target, redirectUri: redirect), storage: storage,
        httpClient: http, timing: TransportTiming())
      let pending = try #require(
        decodedStorage(PendingAuthorization.self, storage.get(pendingAuthorizationKey)))
      verifier.withLock { $0 = pending.verifier }
      let components = try #require(URLComponents(string: address))
      let parameters = Dictionary(
        uniqueKeysWithValues: (components.queryItems ?? []).map { ($0.name, $0.value ?? "") })
      #expect(parameters["keep"] == "yes")
      #expect(parameters["code_challenge"] == codeChallenge(pending.verifier))
      #expect(parameters["code_challenge_method"] == "S256")
      #expect(parameters["state"] == pending.state)
      #expect(parameters["redirect_uri"] == redirect)
      #expect(address.contains("a%2Bb"))
      let callback = redirect + "&state=" + pending.state + "&code=one-use-code"
      let signedInCount = try await withThrowingTaskGroup(of: Bool.self) { group in
        for _ in 0..<2 {
          group.addTask {
            do {
              let (_, session) = try await completeAuthorization(
                callback, storage: storage, httpClient: http, timing: TransportTiming())
              #expect(session.access == AccessToken("access"))
              #expect(session.refresh == "refresh")
              return true
            } catch let error as SignInError where error.reason == .noPending {
              return false
            }
          }
        }
        var signedIn = 0
        for try await accepted in group where accepted { signedIn += 1 }
        return signedIn
      }
      #expect(signedInCount == 1)
      #expect(storage.get(pendingAuthorizationKey) == nil)
    })
  #expect(exchanges.withLock { $0 } == 1)
}
