import AsyncHTTPClient
import Foundation

struct IssuerAnswer: Sendable {
  let status: Int
  let body: [String: JSONValue]?
  init(_ response: HTTPClientResponse, _ data: Data) {
    status = Int(response.status.code)
    body = try? JSONDecoder().decode([String: JSONValue].self, from: data)
  }
  func text(_ key: String) -> String? {
    guard case .string(let value) = body?[key] else { return nil }
    return value
  }
  func seconds(_ key: String) -> Double? {
    guard case .number(let value) = body?[key], value >= 0 else { return nil }
    return value
  }
}
func issuerRequest(
  _ url: String, http: HTTPClient, timing: TransportTiming, clock: any Clock<Duration>,
  form: [(String, String)]? = nil, bearer: String? = nil
) async throws -> (HTTPClientResponse, Data) {
  let request = issuerHTTPRequest(url, form: form, bearer: bearer)
  return try await within(.milliseconds(timing.httpRequestTimeoutMs), on: clock) { [request] in
    let response = try await waitingOnNetwork(.head) {
      try await http.execute(request, deadline: .distantFuture)
    }
    let data = try await waitingOnNetwork(.body) {
      var data = Data()
      for try await chunk in response.body { data.append(contentsOf: chunk.readableBytesView) }
      return data
    }
    return (response, data)
  }
}
func issuerHTTPRequest(
  _ url: String, form: [(String, String)]? = nil, bearer: String? = nil
) -> HTTPClientRequest {
  var request = HTTPClientRequest(url: url)
  request.headers.add(name: "Accept", value: "application/json")
  if let bearer { request.headers.add(name: "Authorization", value: "Bearer " + bearer) }
  if let form {
    request.method = .POST
    request.headers.add(name: "Content-Type", value: "application/x-www-form-urlencoded")
    request.body = .bytes(
      Data(
        form.map { encodeUriComponent($0.0) + "=" + encodeUriComponent($0.1) }.joined(
          separator: "&"
        ).utf8))
  }
  return request
}
func issuerAnswer(
  _ url: String, http: HTTPClient, timing: TransportTiming, clock: any Clock<Duration>,
  form: [(String, String)]? = nil
) async throws -> IssuerAnswer {
  do {
    let (response, data) = try await issuerRequest(
      url, http: http, timing: timing, clock: clock, form: form)
    return IssuerAnswer(response, data)
  } catch {
    if Task.isCancelled { throw CancellationError() }
    throw SignInError(
      .exchange,
      "The issuer did not answer" + unanswered(error, within: timing.httpRequestTimeoutMs))
  }
}
func refreshAtIssuer(
  _ held: StoredSession, http: HTTPClient, timing: TransportTiming, clock: any Clock<Duration>
) async throws -> IssuedTokens {
  let answer = try await issuerAnswer(
    held.tokenEndpoint, http: http, timing: timing, clock: clock,
    form: [
      ("grant_type", "refresh_token"), ("refresh_token", held.refresh),
      ("client_id", held.clientId),
    ])
  guard answer.status == 200, let access = answer.text("access_token") else {
    throw SignInError(
      .exchange, "The issuer refused the refresh grant (HTTP \(answer.status))",
      status: answer.status)
  }
  return IssuedTokens(access: access, refresh: answer.text("refresh_token") ?? held.refresh)
}
func retryRenewal<Value: Sendable>(
  clock: any Clock<Duration>, random: any RandomNumberGenerator & Sendable,
  _ grant: @escaping @Sendable () async throws -> Value
) async throws -> Value {
  let budget = Timings.refreshRetry
  return try await retryWithBackoff(
    attempts: budget.attempts, initialDelayMs: budget.initialDelayMs,
    maxDelayMs: budget.maxDelayMs,
    retryable: {
      RetryContext.refresh.retryable(
        status: ($0 as? SignInError)?.status, method: "POST", keyed: false, code: nil)
    },
    clock: clock, random: random,
    operation: { attempt in
      do {
        return try await grant()
      } catch let failure as SignInError where attempt > 1 {
        throw SignInError(
          failure.reason, "Renewal failed after \(attempt) attempts: \(failure.description)",
          status: failure.status)
      }
    })
}
func renewKept(
  _ kept: any SignInKept, holding: String?,
  grant: @escaping @Sendable (StoredSession) async throws -> IssuedTokens
) async throws -> String? {
  guard let held = try await kept.held() else { return nil }
  if held.access.value != holding,
    !isTokenExpired(held.access.value, now: Date().timeIntervalSince1970)
  {
    return held.access.value
  }
  let tokens = try await grant(held)
  return try await kept.renewed(read: held, access: tokens.access, refresh: tokens.refresh)
}
public func renewKept(
  _ kept: any SignInKept, holding: String?, httpClient: HTTPClient, timing: TransportTiming,
  clock: any Clock<Duration> = ContinuousClock(),
  random: any RandomNumberGenerator & Sendable = SystemRandomNumberGenerator()
) async throws -> String? {
  try await renewKept(kept, holding: holding) { held in
    try await retryRenewal(clock: clock, random: random) {
      try await refreshAtIssuer(held, http: httpClient, timing: timing, clock: clock)
    }
  }
}
func oidcConfiguration(
  _ issuer: String, http: HTTPClient, timing: TransportTiming, clock: any Clock<Duration>
) async throws -> IssuerAnswer {
  do {
    let (response, data) = try await issuerRequest(
      issuer.trimmingCharacters(in: CharacterSet(charactersIn: "/"))
        + "/.well-known/openid-configuration", http: http, timing: timing, clock: clock)
    return IssuerAnswer(response, data)
  } catch {
    if Task.isCancelled { throw CancellationError() }
    throw SignInError(
      .discovery,
      "OIDC discovery did not answer" + unanswered(error, within: timing.httpRequestTimeoutMs))
  }
}
func discoverIssuer(
  _ gateway: String, http: HTTPClient, timing: TransportTiming, clock: any Clock<Duration>
) async throws -> PendingAuthorizationIssuer {
  let metadata: ProtectedResourceMetadata
  do {
    let (response, data) = try await issuerRequest(
      gateway + GatewayRoute.getProtectedResourceMetadata.path, http: http, timing: timing,
      clock: clock)
    if response.status.code == 404 {
      throw SignInError(.noIssuer, "The knowledge base trusts no external issuer")
    }
    guard (200..<300).contains(response.status.code) else {
      throw SignInError(
        .discovery, "The gateway refused metadata discovery", status: Int(response.status.code))
    }
    metadata = try JSONDecoder().decode(ProtectedResourceMetadata.self, from: data)
  } catch let failure as SignInError { throw failure } catch {
    if Task.isCancelled { throw CancellationError() }
    throw SignInError(
      .discovery,
      "The gateway did not answer resource metadata"
        + unanswered(error, within: timing.httpRequestTimeoutMs))
  }
  guard let issuer = metadata.authorizationServers.first else {
    throw SignInError(.noIssuer, "The knowledge base trusts no external issuer")
  }
  let document = try await oidcConfiguration(issuer, http: http, timing: timing, clock: clock)
  guard (200..<300).contains(document.status), document.text("issuer") == issuer,
    let authorization = document.text("authorization_endpoint"),
    let token = document.text("token_endpoint")
  else {
    throw SignInError(
      .discovery, "The issuer did not answer its OpenID configuration", status: document.status)
  }
  return PendingAuthorizationIssuer(
    issuer: issuer, authorization: authorization, token: token,
    device: document.text("device_authorization_endpoint"),
    revocation: document.text("revocation_endpoint"))
}
public func signInDevice(
  kb: KbTarget, kept: any SignInKept, httpClient: HTTPClient, timing: TransportTiming,
  clock: any Clock<Duration> = ContinuousClock(), onCode: @Sendable (DeviceCode) -> Void
) async throws {
  guard case .httpEndpoint(let endpoint) = kb.endpoint else {
    throw SignInError(.discovery, "The device grant needs an HTTP endpoint")
  }
  let issuer = try await discoverIssuer(
    gatewayUrl(endpoint), http: httpClient, timing: timing, clock: clock)
  guard let device = issuer.device else {
    throw SignInError(.discovery, "The issuer has no device authorization endpoint")
  }
  let answer = try await issuerAnswer(
    device, http: httpClient, timing: timing, clock: clock,
    form: [("client_id", scriptClientID), ("scope", signInScope.value)])
  guard answer.status == 200, let deviceCode = answer.text("device_code"),
    let userCode = answer.text("user_code"), let uri = answer.text("verification_uri"),
    let expires = answer.seconds("expires_in").flatMap({ Int(exactly: $0) })
  else {
    throw SignInError(.exchange, "The issuer refused device authorization", status: answer.status)
  }
  onCode(
    DeviceCode(
      userCode: userCode, verificationUri: uri,
      verificationUriComplete: answer.text("verification_uri_complete"), expiresIn: expires))
  var interval = max(
    answer.seconds("interval") ?? Double(Timings.devicePollMs) / 1000,
    Double(Timings.devicePollFloorMs) / 1000)
  let expiry = Duration.seconds(expires)
  let elapsed = stopwatch(clock)
  while true {
    guard interval < Double(Int.max / 1000) else {
      throw SignInError(.expired, "The device code expired")
    }
    try await clock.sleep(for: min(.milliseconds(Int(interval * 1000)), expiry - elapsed()))
    guard elapsed() < expiry else {
      throw SignInError(.expired, "The device code expired")
    }
    let polled = try await issuerAnswer(
      issuer.token, http: httpClient, timing: timing, clock: clock,
      form: [
        ("grant_type", "urn:ietf:params:oauth:grant-type:device_code"), ("device_code", deviceCode),
        ("client_id", scriptClientID),
      ])
    if polled.status == 200, let access = polled.text("access_token") {
      guard let refresh = polled.text("refresh_token") else {
        throw SignInError(.exchange, "The issuer returned no refresh token")
      }
      try await kept.keep(
        StoredSession(
          access: AccessToken(access), refresh: refresh, clientId: scriptClientID,
          tokenEndpoint: issuer.token, revocationEndpoint: issuer.revocation))
      return
    }
    switch polled.text("error") {
    case "authorization_pending": break
    case "slow_down": interval += Double(Timings.deviceSlowDownMs) / 1000
    case "access_denied":
      throw SignInError(.denied, "The sign-in was denied", status: polled.status)
    case "expired_token": throw SignInError(.expired, "The device code expired")
    default:
      throw SignInError(.exchange, "The issuer refused the device grant", status: polled.status)
    }
  }
}
public func signOut(
  _ kept: any SignInKept, httpClient: HTTPClient, timing: TransportTiming,
  clock: any Clock<Duration> = ContinuousClock()
) async throws {
  guard let held = try await kept.held() else { return }
  if let endpoint = held.revocationEndpoint {
    _ = try? await issuerAnswer(
      endpoint, http: httpClient, timing: timing, clock: clock,
      form: [
        ("token", held.refresh), ("token_type_hint", "refresh_token"), ("client_id", held.clientId),
      ])
  }
  try await kept.forget()
}
/// Who the gateway says `token` is: a session's ask, with no transport or automatic credential
/// renewal. It is a read: sent once more when it got no answer, its connection failed or closed
/// before any response, and never after a response, whatever its status and whether or not its body
/// arrived whole (TRANSPORT-CONTRACT § Failures; session/cases.json `startup`).
public func whoAmI(
  baseUrl: String, token: String, httpClient: HTTPClient, timing: TransportTiming,
  clock: any Clock<Duration> = ContinuousClock()
) async throws -> UserResponse {
  try await askWhoIs(
    token, baseUrl: baseUrl, http: httpClient, timing: timing, clock: clock,
    resend: OneResend(method: "GET", keyed: false, clock: clock))
}
/// Who the gateway says `token` is, asked once more after no answer where `resend` allows it.
func askWhoIs(
  _ token: String, baseUrl: String, http httpClient: HTTPClient, timing: TransportTiming,
  clock: any Clock<Duration>, resend: OneResend?
) async throws -> UserResponse {
  var resend = resend
  let request = issuerHTTPRequest(baseUrl + GatewayRoute.getCurrentUser.path, bearer: token)
  while true {
    let response: HTTPClientResponse
    let read: Result<Data, any Error>
    do {
      (response, read) = try await within(.milliseconds(timing.httpRequestTimeoutMs), on: clock) {
        [request] in
        let response = try await waitingOnNetwork(.head) {
          try await httpClient.execute(request, deadline: .distantFuture)
        }
        do {
          let data = try await waitingOnNetwork(.body) {
            var data = Data()
            for try await chunk in response.body {
              data.append(contentsOf: chunk.readableBytesView)
            }
            return data
          }
          return (response, .success(data))
        } catch { return (response, .failure(error)) }
      }
    } catch {
      if Task.isCancelled { throw CancellationError() }
      if !(error is RequestDeadline), try await resend?.afterNoAnswer() == true { continue }
      throw TransportError(
        .unavailable,
        "The gateway did not answer who the token is"
          + unanswered(error, within: timing.httpRequestTimeoutMs))
    }
    if Task.isCancelled { throw CancellationError() }
    let status = Int(response.status.code)
    guard (200..<300).contains(status) else {
      let body = (try? read.get()).flatMap {
        try? JSONDecoder().decode(ErrorResponse.self, from: $0)
      }
      throw TransportError(
        transportErrorCode(for: status, limit: body?.code), "The gateway refused the credential",
        status: status)
    }
    let data: Data
    do { data = try read.get() } catch {
      throw TransportError(
        .error, "The gateway's answer of who the token is broke off: \(error)", status: status)
    }
    do { return try JSONDecoder().decode(UserResponse.self, from: data) } catch {
      throw TransportError(.error, "The gateway answered an invalid user", status: status)
    }
  }
}
