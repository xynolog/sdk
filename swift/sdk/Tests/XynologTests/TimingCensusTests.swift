import Foundation
import Testing

// The library builds no timing record of its own: every wait it keeps of a row with `override` is
// the record its caller gives, and only a caller builds one from the table's values.

@Test func theLibraryBuildsNoTimingRecordOfItsOwn() throws {
  let built = #/(ClientTiming|TransportTiming)\s*\(/#
  let library = Spec.repository.appendingPathComponent("swift/sdk/Sources/Xynolog")
  let generated = library.appendingPathComponent("Generated").standardizedFileURL.path + "/"
  let files = try #require(
    FileManager.default.enumerator(at: library, includingPropertiesForKeys: nil)
  ).compactMap { $0 as? URL }.filter {
    $0.pathExtension == "swift" && !$0.standardizedFileURL.path.hasPrefix(generated)
  }
  #expect(!files.isEmpty)
  #expect("timing: TransportTiming()".contains(built))
  for file in files {
    let lines = try String(contentsOf: file, encoding: .utf8).split(
      separator: "\n", omittingEmptySubsequences: false)
    for (number, line) in lines.enumerated() where line.contains(built) {
      Issue.record("\(file.lastPathComponent):\(number + 1) builds a timing record: \(line)")
    }
  }
}
