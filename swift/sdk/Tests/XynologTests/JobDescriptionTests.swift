import Testing

@testable import Xynolog

private let summary: [String: JSONValue] = [
  "yields": .string("resource"), "title": .string("A summary"),
  "storageUri": .string("file://a-summary.md"), "cite": .bool(true),
]

@Test func aJobSaysWhatItWasAskedToDoHoweverItStands() throws {
  let jobs: [Job] = [
    .jobPending(try jobPendingFixture()), .jobRunning(try jobRunningFixture()),
    .jobComplete(try jobCompleteFixture()),
    .jobFailed(try jobFailedFixture(error: "the model timed out")),
    .jobCancelled(try jobCancelledFixture()),
  ]
  let asked = JobRequest.mark(try decoded(MarkJobParams.self, .object(highlightingParams)))
  for job in jobs { #expect(try jobDescription(job) == asked) }
}

@Test func aYieldJobSaysWhichOfTheTwoItWasAskedFor() throws {
  let generation = try jobRunningFixture(type: .yield, params: summary)
  #expect(
    try jobDescription(.jobRunning(generation))
      == .yield(
        .generationJobRequest(
          GenerationJobRequest(
            title: "A summary", storageUri: "file://a-summary.md", cite: true))))
  let text = AnchoredTextJobParams(mediaType: .applicationPdf)
  let reading = try jobRunningFixture(type: .yield, params: wirePayload(text))
  #expect(
    try jobDescription(.jobRunning(reading)) == .yield(.anchoredTextJobParams(text)))
}

@Test func aJobWhoseParamsAreNotItsTypesDescribesNothing() throws {
  #expect(throws: Fault.self) {
    try jobDescription(.jobRunning(jobRunningFixture(params: summary)))
  }
  #expect(throws: Fault.self) {
    try jobDescription(.jobRunning(jobRunningFixture(type: .yield)))
  }
}
