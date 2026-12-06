import Testing

@testable import Xynolog

// `deriveViews`, held to protocol/specs/src/librarian/derive-views-cases.json. What it reads is
// held to the case's `views` as JSON, so a view Protocol adds and the SDK lacks fails the case.

@Test func deriveViewsRunsEveryLibrarianCase() throws {
  let rows = try required(Spec.read("librarian/derive-views-cases.json").object, "cases").array
    .map { try $0.object }
  for row in rows {
    let why = try required(row, "why").text
    let views = try deriveViews(
      decoded(KnowledgeGraph.self, required(row, "graph")),
      resource: ResourceId(required(row, "resource").text),
      annotation: row["annotation"].map { try AnnotationId($0.text) })
    #expect(try encoded(views) == required(row, "views"), "\(why)")
  }
  #expect(rows.contains { $0["annotation"] != nil })
  #expect(rows.contains { $0["annotation"] == nil })
}
