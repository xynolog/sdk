import Foundation

public final class Delegation<Completion: Sendable>: AsyncSequence, Sendable {
  public typealias Element = JobEvent<Completion>
  public typealias AsyncIterator = Running<Element>.AsyncIterator
  private let following: Running<Element>
  init(_ following: Running<Element>) { self.following = following }
  public func makeAsyncIterator() -> AsyncIterator { following.makeAsyncIterator() }
  public func completed() async throws -> Completion {
    guard case .complete(let value) = try await following.completed() else {
      throw TransportError(.error, "A delegated job ended without its completion")
    }
    return value
  }
  public func dispose() { following.dispose() }
}
public struct JobError: DelegationFailure, CustomStringConvertible {
  public let reason: JobErrorCode
  public let description: String
  public let jobId: JobId
  public let failureClass: FailureClass?
  public var code: String { reason.rawValue }
  public var delegationFailureCode: DelegationFailureCode { DelegationFailureCode(reason) }
}
protocol FollowedCompletion: Codable, Sendable {
  static func matching(_ completion: JobCompleteCommand) throws -> Self
  static func learned(_ job: JobComplete) throws -> Self
}
private func wrongCompletion() -> TransportError {
  TransportError(.error, "The job's completion is not the delegated verb's")
}
extension MarkJobCompleteCommand: FollowedCompletion {
  static func matching(_ completion: JobCompleteCommand) throws -> Self {
    switch completion {
    case .markJobCompleteCommand(let value): return value
    case .yieldJobCompleteCommand: throw wrongCompletion()
    }
  }
  static func learned(_ job: JobComplete) throws -> Self {
    guard job.metadata.type == .mark else { throw wrongCompletion() }
    let result: MarkJobResult?
    switch job.result {
    case .empty: result = nil
    case .jobResult(.markJobDone(let value)): result = .markJobDone(value)
    case .jobResult(.jobDeclined(let value)): result = .jobDeclined(value)
    case .jobResult(.yieldJobDone), .jobResult(.anchoredTextJobDone): throw wrongCompletion()
    }
    return Self(resourceId: job.params.resourceId, jobId: job.metadata.id, result: result)
  }
}
extension YieldJobCompleteCommand: FollowedCompletion {
  static func matching(_ completion: JobCompleteCommand) throws -> Self {
    switch completion {
    case .yieldJobCompleteCommand(let value): return value
    case .markJobCompleteCommand: throw wrongCompletion()
    }
  }
  static func learned(_ job: JobComplete) throws -> Self {
    guard job.metadata.type == .yield else { throw wrongCompletion() }
    let result: YieldJobResult?
    switch job.result {
    case .empty: result = nil
    case .jobResult(.yieldJobDone(let value)): result = .yieldJobDone(value)
    case .jobResult(.anchoredTextJobDone(let value)): result = .anchoredTextJobDone(value)
    case .jobResult(.jobDeclined(let value)): result = .jobDeclined(value)
    case .jobResult(.markJobDone): throw wrongCompletion()
    }
    return Self(resourceId: job.params.resourceId, jobId: job.metadata.id, result: result)
  }
}
