/// What a job was asked to do.
public enum JobRequest: Sendable, Hashable {
  case mark(MarkJobParams)
  case yield(YieldJobRequest)
}

/// What `job` was asked to do, by its type, whoever asked for it and however it stands. It reads the
/// job alone, so of a job that makes a resource it gives what was asked for without the `context` it
/// is made from, which only its holder is given. Throws the first fault of its params as its type's,
/// for a job whose params are another's.
public func jobDescription(_ job: Job) throws(Fault) -> JobRequest {
  let asked = JSONValue.object(job.params.rest)
  return switch job.metadata.type {
  case .mark: .mark(try readAs(MarkJobParams.self, asked))
  case .yield: .yield(try readAs(YieldJobRequest.self, asked))
  }
}

extension Job {
  /// What a job states of itself in every state.
  var metadata: JobMetadata {
    switch self {
    case .jobPending(let job): job.metadata
    case .jobRunning(let job): job.metadata
    case .jobComplete(let job): job.metadata
    case .jobFailed(let job): job.metadata
    case .jobCancelled(let job): job.metadata
    }
  }
  /// What a job was asked for with, in every state.
  var params: JobParams {
    switch self {
    case .jobPending(let job): job.params
    case .jobRunning(let job): job.params
    case .jobComplete(let job): job.params
    case .jobFailed(let job): job.params
    case .jobCancelled(let job): job.params
    }
  }
}
