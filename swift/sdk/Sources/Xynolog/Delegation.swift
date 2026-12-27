/// A job delegated and followed (protocol/contract/JOBS.md, Following a job): the job as the queue
/// has it, at each change, and as it ended; or, with `completed()`, how it ended alone. It is asked
/// for as the following begins. A job that failed, or was cancelled, is given as it ended, and then
/// a ``DelegatedJobError`` is thrown.
///
/// Letting go of it, or disposing it, ends the following, and the job goes on.
public final class Delegation: AsyncSequence, Sendable {
  public typealias Element = Job
  public typealias AsyncIterator = Running<Job>.AsyncIterator
  private let following: Running<Job>
  init(_ following: Running<Job>) { self.following = following }
  public func makeAsyncIterator() -> AsyncIterator { following.makeAsyncIterator() }
  public func completed() async throws -> JobComplete {
    guard case .jobComplete(let job) = try await following.completed() else {
      throw TransportError(.error, "A delegated job ended without its completion")
    }
    return job
  }
  public func dispose() { following.dispose() }
}

/// How a delegated job ended that did not complete.
public struct DelegatedJobError: DelegationFailure, CustomStringConvertible {
  public let reason: JobErrorCode
  public let description: String
  public let jobId: JobId
  public let failureClass: FailureClass?
  public var code: String { reason.rawValue }
  public var delegationFailureCode: DelegationFailureCode { DelegationFailureCode(reason) }
}
