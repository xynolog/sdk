import Foundation
import Testing
import Xynolog

// A text of the services' tables, filled by its function: each placeholder is the argument of its
// label, and a number is written in the digits its table states. Every function, each placeholder
// given its own name, answers the text of its table as the SDK holds it.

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
    archivistLayoutStreamsResourcePath(shard: "2b/bb", resourceId: "res-1")
      == ".xynolog/events/2b/bb/res-1")
  #expect(archivistLayoutEventFileName(number: 7) == "events-000007.jsonl")
  #expect(archivistLayoutEventFileName(number: 1_234_567) == "events-1234567.jsonl")
}

@Test func everyTextGivenItsPlaceholdersNamesIsItsTablesText() throws {
  for row in serviceTextRows {
    let stated = try textAt(row.table, row.place)
    #expect(row.filled == stated, "\(row.function)")
  }
  for row in numberedServiceTextRows {
    let stated = try textAt(row.table, row.place)
      .replacingOccurrences(of: "{number}", with: row.number)
    #expect(row.filled == stated, "\(row.function)")
  }
}

/// The text at `place` in `table`, as the SDK holds the table.
private func textAt(_ table: String, _ place: [String]) throws -> String {
  let held = try #require(serviceTables[table])
  var value: Any = try JSONSerialization.jsonObject(with: JSONEncoder().encode(held))
  for step in place {
    if let rows = value as? [Any], let index = Int(step), rows.indices.contains(index) {
      value = rows[index]
    } else {
      let members = try #require(value as? [String: Any])
      value = try #require(members[step])
    }
  }
  return try #require(value as? String)
}
