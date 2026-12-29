/// Composing an annotation of one resource, and the delegated job that annotates it.
///
/// The delegated job is held as the queue has it, from its creation, and stays once it has ended,
/// until it is dismissed or the next is asked for. One asked for while another is under way takes its
/// place here, and the other goes on.
public final class MarkStateUnit: StateUnit {
  public let pendingAnnotation = Watched<PendingAnnotation?>(nil)
  /// The motivation of the delegated job that is under way, or nil.
  public var delegatingMotivation: Watched<Motivation?> { delegated.underWay }
  /// The job asked for last, as the queue has it and then as it ended. Nil before the queue has it,
  /// and once dismissed.
  public var job: Watched<Job?> { delegated.job }
  /// Why the last job ended without completing: it failed or was cancelled, or it could be followed
  /// no further. Nil while one is under way, after one that completed, and once dismissed.
  public var failure: Watched<(any Error)?> { delegated.failure }

  private let mark: any MarkNamespaceProtocol
  private let bus: EventBus
  private let resourceId: ResourceId
  private let life = Lifetime()
  private let delegated = Delegated<Motivation?>(idle: nil)

  public init(client: XynologClient, resourceId: ResourceId) {
    mark = client.mark
    bus = client.bus
    self.resourceId = resourceId
    let frames = bus.listen([Channels.markRequested.name, Channels.markSubmit.name])
    life.onEnd { frames.dispose() }
    life.start { [weak self] in
      do {
        for try await carried in frames { self?.hear(carried) }
      } catch {}
    }
  }

  public func cancelPending() { life.whileOpen { pendingAnnotation.set(nil) } }

  /// Shows the last job no more, nor why it ended.
  public func dismissJob() { delegated.dismiss() }

  /// Act on what was heard. A frame refused, or one whose payload is not its channel's, is nobody's
  /// to act on.
  private func hear(_ carried: Carried) {
    switch carried.channel {
    case Channels.markRequested.name:
      let channel = Channels.markRequested
      guard
        case .delivered(let requested) = heard(
          MarkRequestedEvent.self, on: channel.name, carried),
        requested.payload.source == resourceId
      else { return }
      let request = requested.payload
      life.whileOpen {
        pendingAnnotation.set(
          PendingAnnotation(selector: request.selector, motivation: request.motivation))
      }
    case Channels.markSubmit.name:
      let channel = Channels.markSubmit
      guard
        case .delivered(let submitted) = heard(
          MarkSubmitEvent.self, on: channel.name, carried),
        submitted.payload.source == resourceId
      else { return }
      let submission = submitted.payload
      let request = MarkAnnotationRequest(
        motivation: submission.motivation,
        target: AnnotationTarget(source: resourceId, selector: submission.selector),
        body: submission.body)
      life.start { [weak self, mark] in
        do {
          _ = try await mark.annotation(request)
          self?.cancelPending()
        } catch {
          self?.creationFailed(error)
        }
      }
    default: break
    }
  }

  private func creationFailed(_ error: any Error) {
    life.whileOpen {
      try? bus.emit(
        Channels.markCreateError,
        ResourceErrorEvent(resourceId: resourceId, message: String(describing: error)))
    }
  }

  /// Delegates the annotating of this unit's resource, as `client.mark.delegate` does.
  public func requestDelegate(_ params: MarkJobParams, askedOf: UserId? = nil) {
    delegated.show(params.motivation) { [mark, resourceId] in
      try mark.delegate(resourceId: resourceId, params: params, askedOf: askedOf)
    }
  }

  public func dispose() {
    life.end()
    pendingAnnotation.finish()
    delegated.end()
  }

  deinit { dispose() }
}

extension MarkJobParams {
  fileprivate var motivation: Motivation {
    switch self {
    case .highlightingJobParams: .highlighting
    case .commentingJobParams: .commenting
    case .assessingJobParams: .assessing
    case .linkingJobParams: .linking
    case .taggingJobParams: .tagging
    }
  }
}
