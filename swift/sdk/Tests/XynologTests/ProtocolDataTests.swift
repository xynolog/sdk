import Foundation
import Testing
import XynologProtocolData

@testable import Xynolog

// ProtocolData, held to the printed tree it reads: every item it lists loads, and each table, read
// as its type and written back, is the JSON it was read from, so its type neither drops nor makes
// up a member. A file the tree lacks throws a fault naming it, and a member a schema fixes is
// refused stated as another value.

@Test func everyTableReadsAsItsTypeAndWritesBackAsItWasRead() throws {
  #expect(ProtocolData.tables.count == Set(ProtocolData.tables.map(\.file)).count)
  for table in ProtocolData.tables {
    let read = try table.load(Checkout.tree)
    let stated: JSONValue = try readPrinted(Checkout.tree, table.file)
    #expect(try encoded(read) == stated, "\(table.file)")
  }
}

@Test func everySchemaReadsByItsId() throws {
  #expect(ProtocolData.schemaIds.count == Set(ProtocolData.schemaIds).count)
  for id in ProtocolData.schemaIds {
    #expect(try required(ProtocolData.schema(Checkout.tree, id).object, "$id") == .string(id))
  }
  #expect(throws: ProtocolDataFault.self) { try ProtocolData.schema(Checkout.tree, "no-such-id") }
}

@Test func eachOpenAPIDocumentReadsBundled() throws {
  let documents = [
    try ProtocolData.openapi(Checkout.tree), try ProtocolData.archivistOpenapi(Checkout.tree),
  ]
  for document in documents {
    #expect(try required(document.object, "openapi").text.hasPrefix("3."))
  }
}

@Test func everyCaseOfEachSuiteReadsByADistinctName() throws {
  let suites = [
    try ProtocolData.sdkSuite(Checkout.tree), try ProtocolData.workerSuite(Checkout.tree),
  ]
  for suite in suites {
    #expect(!suite.isEmpty)
    #expect(suite.count == Set(suite.map(\.name)).count)
    for corpusCase in suite { #expect(try !corpusCase.json.object.isEmpty, "\(corpusCase.name)") }
  }
}

@Test func aTreeWithoutATablesFileThrowsAFaultNamingTheFile() {
  let absent = FileManager.default.temporaryDirectory.appendingPathComponent("no-protocol-tree")
  for table in ProtocolData.tables {
    let fault = #expect(throws: ProtocolDataFault.self) { try table.load(absent) }
    #expect(fault?.file == table.file)
  }
}

@Test func aMemberItsSchemaFixesIsRefusedStatedAsAnotherValue() throws {
  var refused = 0
  for case .refused(let row) in try ProtocolData.resourcesReaderCases(Checkout.tree).cases {
    var stated = try encoded(row).object
    #expect(stated["refused"] == .bool(true), "\(row.why)")
    stated["refused"] = .bool(false)
    #expect(throws: DecodingError.self, "\(row.why)") {
      try decoded(ProtocolData.ResourcesReaderCasesRefused.self, .object(stated))
    }
    refused += 1
  }
  #expect(refused > 0)
}
