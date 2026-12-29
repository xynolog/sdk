import Foundation

/// An error a request of a client fails with (a live query, a cache's load, a read asked afresh),
/// read as Protocol's `RequestFailureCode`: a `BusRequestError` or a `TransportError`.
public protocol RequestFailure: Error, Sendable {
  var requestFailureCode: RequestFailureCode { get }
}
/// An error a delegated job's follower ends with, without its result, read as Protocol's
/// `DelegationFailureCode`: how the job ended (a `DelegatedJobError`), or why a request of the follower
/// failed (a `BusRequestError` or a `TransportError`).
public protocol DelegationFailure: Error, Sendable {
  var delegationFailureCode: DelegationFailureCode { get }
}
public struct TransportError: RequestFailure, DelegationFailure, CustomStringConvertible {
  public let reason: TransportErrorCode
  public let status: Int?
  public let description: String
  public let retryAfterMs: Int?
  /// The error it was caused by, where one caused it: an upload's source's own error.
  public let cause: (any Error)?
  public var code: String { reason.rawValue }
  public var requestFailureCode: RequestFailureCode { RequestFailureCode(reason) }
  public var delegationFailureCode: DelegationFailureCode { DelegationFailureCode(reason) }
  init(
    _ reason: TransportErrorCode, _ message: String, status: Int? = nil, retryAfterMs: Int? = nil,
    cause: (any Error)? = nil
  ) {
    self.reason = reason
    self.description = message
    self.status = status
    self.retryAfterMs = retryAfterMs
    self.cause = cause
  }
}
public struct BusRequestError: RequestFailure, DelegationFailure, CustomStringConvertible {
  public let reason: BusRequestErrorCode
  public let description: String
  public var code: String { reason.rawValue }
  public var requestFailureCode: RequestFailureCode { RequestFailureCode(reason) }
  public var delegationFailureCode: DelegationFailureCode { DelegationFailureCode(reason) }
  package init(_ reason: BusRequestErrorCode, _ message: String) {
    self.reason = reason
    self.description = message
  }
}
extension ConnectionState {
  func mayBecome(_ next: Self) -> Bool {
    guard let moves = connectionStateMoves[self] else {
      preconditionFailure("connectionStateMoves states no moves from \(self)")
    }
    return moves.contains(next)
  }
}

/// The five retry rules of `retryRules`, each asked whether it retries an answer: its status, or
/// nil when there was no answer; the request's method; whether it carries an `Idempotency-Key`; and
/// the code it failed with, or nil when it states none.
public enum RetryContext: String, CaseIterable, Sendable {
  case boot, transport, refresh, job, follow
  public func retryable(
    status: Int?, method: String?, keyed: Bool, code: RequestFailureCode?
  ) -> Bool {
    let status = status.map(HttpStatus.init)
    switch self {
    case .boot:
      return status.map(retryRules.boot.statuses.contains) == true
    case .transport:
      let rule = retryRules.transport
      return status.map(rule.statuses.contains) == true
        && (keyed || method.map { rule.idempotentMethods.contains($0.uppercased()) } == true)
    case .refresh:
      let rule = retryRules.refresh
      guard let status else { return rule.noResponse }
      return rule.statuses.contains(status) || status.value >= rule.statusFrom.value
    case .job:
      let rule = retryRules.job
      guard let status else { return false }
      return rule.statuses.contains(status) || status.value >= rule.statusFrom.value
    case .follow:
      return code.map(retryRules.follow.codes.contains) == true
    }
  }
}
func retryAfterMs(_ header: String?) -> Int? {
  guard let text = header?.trimmingCharacters(in: .whitespacesAndNewlines), !text.isEmpty,
    text.utf8.allSatisfy({ (48...57).contains($0) }), let seconds = Int(text),
    seconds <= Int.max / 1000
  else { return nil }
  return seconds * 1000
}

/// The code a refusal of `status` fails with: a gateway's refusal of a limit
/// whose status and `LimitRefusal` code are one of
/// `limitRefusalTransportCodes` is that transport code (a refused credential
/// whose holder has had its allowance of refusals is `unauthorized`); any
/// other is its status's.
func transportErrorCode(for status: Int, limit code: String?) -> TransportErrorCode {
  limitRefusalTransportCodes.first { $0.0 == status && $0.1 == code }?.2
    ?? transportErrorCode(for: status)
}
