import Synchronization

/// `text` as a job's error, cut to the longest its schema allows (WORKER-CONTRACT L4).
func jobError(_ text: String) -> JobError {
  guard let longest = longest(JobError.self) else { return JobError(text) }
  return JobError(String(String.UnicodeScalarView(text.unicodeScalars.prefix(longest))))
}

/// How long one saying of an end waits for its answer, and how long after one that failed the end
/// is said again.
struct EndWaits: Sendable {
  let answerMs: Int
  let againMs: Int
  let clock: any Clock<Duration>
}

/// What the end of an attempt came to: what the queue answered, or why it refused what was said
/// first.
typealias Ended = Result<JobReply, any Error>

/// How an attempt ended, said until it is answered (WORKER-CONTRACT L5, L6). Every saying of it is
/// sent in the trace it was given in.
final class End: Sendable {
  private struct Saying: Sendable {
    var command: JobSettleCommand
    var payload: [String: JSONValue]
    /// Why the queue refused what was said first.
    var refused: (any RequestFailure)?
  }
  private let saying: Mutex<Saying>
  private let trace: TraceCarrier
  /// Whether it says that the job is done.
  let completes: Bool

  init(_ command: JobSettleCommand, in trace: TraceCarrier) throws {
    saying = Mutex(Saying(command: command, payload: try wirePayload(command)))
    self.trace = trace
    completes = if case .completedJobSettleCommand = command { true } else { false }
  }

  /// Says it over `transport` until it is answered. Nil when it was not answered and is no longer
  /// said here: the client closed, or its worker is `stopping`, which says each thing once. What is
  /// said is kept, so that it can be said on from there.
  ///
  /// An attempt of a job the queue does not have is over, and so is one whose end was refused twice.
  func say(over transport: any Transport, _ waits: EndWaits, stopping: Watched<Bool>) async
    -> Ended?
  {
    let settle = Operations.jobSettle
    while !Task.isCancelled {
      let (payload, refused) = saying.withLock { ($0.payload, $0.refused) }
      let failure: any RequestFailure
      do {
        let answer = try await resultOf(
          settle.request.name, payload, over: transport, timeoutMs: waits.answerMs,
          clock: waits.clock, trace: trace, enqueued: nil)
        let reply = try readAnswer(answer, to: settle).response
        return refused.map(Ended.failure) ?? .success(reply)
      } catch let failed as any RequestFailure {
        failure = failed
      } catch { return nil }
      if failure.isOfBus(.busClosed) { return nil }
      if failure.isAskedAgain {
        if stopping.value { return nil }
        await waited(waits.againMs, on: waits.clock, orUntil: stopping)
        continue
      }
      if let refused { return .failure(refused) }
      if failure.isOfBus(.busNotFound) { return .failure(failure) }
      saying.withLock { saying in
        let again = withAnErrorAlone(saying.command, refusedFor: failure.words)
        saying.command = again
        saying.payload = written(again)
        saying.refused = failure
      }
    }
    return nil
  }
}

/// An end that carries nothing a worker's code gave but texts and numbers, in `trace`.
func unasked(_ command: JobSettleCommand, in trace: TraceCarrier) -> End {
  do {
    return try End(command, in: trace)
  } catch {
    preconditionFailure("An end of texts and numbers is written: \(error)")
  }
}

private func written(_ command: JobSettleCommand) -> [String: JSONValue] {
  do {
    return try wirePayload(command)
  } catch {
    preconditionFailure("An end of texts and numbers is written: \(error)")
  }
}

/// The attempt of `refused` said once more, as a failure with an error alone: its own where it had
/// one, and otherwise the refusal's words.
private func withAnErrorAlone(_ refused: JobSettleCommand, refusedFor words: String)
  -> JobSettleCommand
{
  let (jobId, attempt, error): (JobId, JobAttempt, JobError?) =
    switch refused {
    case .completedJobSettleCommand(let end): (end.jobId, end.attempt, nil)
    case .failedJobSettleCommand(let end):
      (end.jobId, end.attempt, end.error.value.isEmpty ? nil : end.error)
    case .releasedJobSettleCommand(let end): (end.jobId, end.attempt, nil)
    }
  return .failedJobSettleCommand(
    FailedJobSettleCommand(jobId: jobId, attempt: attempt, error: error ?? jobError(words)))
}

/// Waits `milliseconds` on `clock`, and no longer once `asked` is true.
private func waited(
  _ milliseconds: Int, on clock: any Clock<Duration>, orUntil asked: Watched<Bool>
) async {
  await withTaskGroup(of: Void.self) { group in
    group.addTask {
      do { try await sleepMilliseconds(milliseconds, on: clock) } catch {}
    }
    group.addTask {
      for await isAsked in asked where isAsked { break }
    }
    await group.next()
    group.cancelAll()
  }
}

extension RequestFailure {
  /// Whether it failed with `code`, one of the bus's.
  func isOfBus(_ code: BusRequestErrorCode) -> Bool {
    requestFailureCode == RequestFailureCode(code)
  }
  /// What it says.
  fileprivate var words: String { String(describing: self) }
}
