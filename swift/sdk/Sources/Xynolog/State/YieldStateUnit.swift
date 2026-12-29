/// Generation, as state: whether a resource is being generated, the job, and why it ended without a
/// result.
///
/// A generation is under way from when it is asked for to when its job ends, a wait to be tried again
/// among it. The job is held as the queue has it, from its creation, and stays once it has ended,
/// until it is dismissed or the next is asked for: what it made is in the job that is complete, and
/// how far it came in the one that is not. One asked for while another is under way takes its place
/// here, and the other goes on.
public final class YieldStateUnit: StateUnit {
  /// Whether a generation is under way.
  public var isGenerating: Watched<Bool> { delegated.underWay }
  /// The job asked for last, as the queue has it and then as it ended. Nil before the queue has it,
  /// and once dismissed.
  public var job: Watched<Job?> { delegated.job }
  /// Why the last job ended without a result: it failed or was cancelled, or it could be followed no
  /// further. Nil while one is under way, after one that completed, and once dismissed.
  public var failure: Watched<(any Error)?> { delegated.failure }

  private let yield: any YieldNamespaceProtocol
  private let locale: String
  private let delegated = Delegated(idle: false)

  /// `locale` is the language a generation is written in when its request states none. BCP 47.
  public init(client: XynologClient, locale: String) {
    yield = client.yield
    self.locale = locale
  }

  /// Generates a resource from a gathered context, as `client.yield.delegate` does.
  public func generate(_ params: GenerationJobParams, askedOf: UserId? = nil) {
    var params = params
    if params.language?.isEmpty != false { params.language = locale }
    delegated.show(true) { [yield, params] in try yield.delegate(params, askedOf: askedOf) }
  }

  /// Shows the last job no more, nor why it ended.
  public func dismissJob() { delegated.dismiss() }

  public func dispose() { delegated.end() }

  deinit { dispose() }
}
