import Foundation

// Foundation's localizedDescription says an error's own sentence only when the
// error is a LocalizedError; of any other it says "The operation couldn't be
// completed", naming the type and a number. Each error the SDK throws is one.

extension TransportError: LocalizedError {
  public var errorDescription: String? { description }
}

extension BusRequestError: LocalizedError {
  public var errorDescription: String? { description }
}

extension SignInError: LocalizedError {
  public var errorDescription: String? { description }
}

extension SessionError: LocalizedError {
  public var errorDescription: String? { description }
}

extension DelegatedJobError: LocalizedError {
  public var errorDescription: String? { description }
}

extension IdentityUnverifiableError: LocalizedError {
  public var errorDescription: String? { description }
}

extension UnknownKbError: LocalizedError {
  public var errorDescription: String? { description }
}

extension SpanRefusedError: LocalizedError {
  public var errorDescription: String? { message }
}

extension InvalidIdentifier: LocalizedError {
  /// As the TypeScript and Python SDKs say it.
  public var errorDescription: String? {
    "\(stringText(value)) is not a \(kind): it does not match \(pattern)"
  }
}

extension MultipleConsumers: LocalizedError {
  public var errorDescription: String? {
    "An event sequence has one listener: a second iterator is refused."
  }
}
