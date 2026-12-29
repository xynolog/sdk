import Testing
import XynologProtocolData

@testable import Xynolog

// `deriveViews`, held to protocol/specs/src/librarian/derive-views-cases.json. What it reads is
// held to the case's `views` as JSON, so a view Protocol adds and the SDK lacks fails the case.

@Test func deriveViewsRunsEveryLibrarianCase() throws {
  let rows = try ProtocolData.librarianDeriveViewsCases(Checkout.tree).cases
  for row in rows {
    let views = try deriveViews(
      decoded(KnowledgeGraph.self, row.graph),
      resource: ResourceId(row.resource),
      annotation: row.annotation.map { try AnnotationId($0) })
    #expect(try encoded(views) == encoded(row.views), "\(row.why)")
  }
  #expect(rows.contains { $0.annotation != nil })
  #expect(rows.contains { $0.annotation == nil })
}
