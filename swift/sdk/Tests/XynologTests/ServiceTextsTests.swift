import Testing
import Xynolog

// A text of the services' tables, filled by its function: each placeholder is the argument of its
// label, and a number is written in the digits its table states.

@Test func aRefusalIsItsTextWithEachPlaceholderFilled() {
  #expect(
    archivistMessagesRefusalsUnassignedJob(
      channel: "mark:commit", jobId: "job-1", resourceId: "res-1")
      == "mark:commit refused: cites job job-1, but the log of res-1 holds no assignment of it,"
      + " and the job did not make it")
}

@Test func aTextWithNoPlaceholderIsItsText() {
  #expect(gatewayMessagesMessagesNotFound() == "Not found")
}

@Test func aPathIsFilledAndAnEventFilesNumberIsWrittenInItsDigits() {
  #expect(
    archivistLayoutEventStreamPath(shard: "2b/bb", resourceId: "res-1")
      == ".xynolog/events/2b/bb/res-1")
  #expect(archivistLayoutEventFileName(number: 7) == "events-000007.jsonl")
  #expect(archivistLayoutEventFileName(number: 1_234_567) == "events-1234567.jsonl")
}
