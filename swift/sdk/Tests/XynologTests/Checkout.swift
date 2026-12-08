import Foundation

/// This repository's checkout, found from this file, and where its Protocol's printed tree is laid:
/// over the protocol checkout, before any test runs (scripts/print-protocol.sh).
enum Checkout {
  static let repository = URL(fileURLWithPath: #filePath).deletingLastPathComponent()
    .appendingPathComponent("../../../..").standardizedFileURL
  static let tree = repository.appendingPathComponent("protocol")
}
