import Foundation
import Testing

// The library builds no timing record of its own, and neither does its testing kit: every wait
// either keeps of a row with `override` is the record its caller gives, and only a caller builds
// one from the table's values.

@Test func theLibraryAndItsTestingKitBuildNoTimingRecordOfTheirOwn() throws {
  let built = #/(ClientTiming|TransportTiming)\s*\(/#
  let files = try ["Xynolog", "XynologTesting"].flatMap { module in
    let library = Checkout.repository.appendingPathComponent("swift/sdk/Sources/\(module)")
    let generated = library.appendingPathComponent("Generated").standardizedFileURL.path + "/"
    return try #require(
      FileManager.default.enumerator(at: library, includingPropertiesForKeys: nil)
    ).compactMap { $0 as? URL }.filter {
      $0.pathExtension == "swift" && !$0.standardizedFileURL.path.hasPrefix(generated)
    }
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
