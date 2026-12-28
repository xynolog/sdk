import Foundation
import Testing

@testable import Xynolog

/// What Foundation says of each error the SDK throws: its own sentence, never "The operation
/// couldn't be completed", which it says of an error that is no LocalizedError.
@Test func eachErrorSaysItsOwnSentenceAsItsLocalizedDescription() throws {
  let said: [(any Error, String)] = [
    (TransportError(.error, "The gateway closed the stream"), "The gateway closed the stream"),
    (BusRequestError(.busTimeout, "No answer in 30000 ms"), "No answer in 30000 ms"),
    (
      SignInError(.exchange, "The issuer refused the refresh grant (HTTP 400)", status: 400),
      "The issuer refused the refresh grant (HTTP 400)"
    ),
    (
      SessionError(
        .sessionAuthFailed, "The gateway did not confirm the credential", kbId: "local:example.org"),
      "The gateway did not confirm the credential"
    ),
    (
      DelegatedJobError(
        reason: .jobFailed, description: "The worker gave up", jobId: try JobId("job-1"),
        failureClass: nil),
      "The worker gave up"
    ),
    (
      IdentityUnverifiableError(reason: .unreachable, description: "The gateway did not answer"),
      "The gateway did not answer"
    ),
    (
      UnknownKbError(kbId: "local:example.org"),
      "The registry holds no knowledge base local:example.org"
    ),
    (
      SpanRefusedError(reason: .exactMismatch, message: "The span is not the text it quotes"),
      "The span is not the text it quotes"
    ),
    (
      InvalidRectangle(rectangle: PdfCoordinate(page: 0, x: 72, y: 700.5, width: 240, height: 12)),
      "[72.0, 700.5, 240.0, 12.0] on page 0 is no rectangle on a page of a PDF: a page is from 1 to 9007199254740991, and a rectangle's numbers are finite"
    ),
    (MultipleConsumers(), "An event sequence has one listener: a second iterator is refused."),
  ]
  for (error, sentence) in said { #expect(error.localizedDescription == sentence) }
}

/// An identifier's refusal, worded as the TypeScript and Python SDKs word it.
@Test func anInvalidIdentifierSaysTheValueKindAndPattern() {
  #expect {
    _ = try ResourceId("not an id")
  } throws: { error in
    error.localizedDescription
      == #""not an id" is not a ResourceId: it does not match ^[A-Za-z0-9_-]{1,128}$"#
  }
}
