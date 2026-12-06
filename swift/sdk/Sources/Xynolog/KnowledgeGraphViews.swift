/// The flat views of `resource` in `graph`, read for the focal `annotation` where there is one:
/// what it is connected to, which resources cite it, and the entity types of the other annotations
/// on it. They are read off a graph the Librarian has already built, never kept beside it, and
/// Protocol's `librarian/derive-views-cases.json` holds every SDK to the one reading.
///
/// A citation is its linking annotation: an annotation node with `annotation-of` to the citing
/// resource and `cites` to the main one, deduped per citing resource. A connection is any other
/// edge out of the main resource, whatever its type. Siblings are the annotations on the main
/// resource but the focal one. Edges name their ends as text, so a node is found by its id's text.
/// It throws `InvalidIdentifier` on a citer or a connection's target that is no `ResourceId`.
public func deriveViews(
  _ graph: KnowledgeGraph, resource: ResourceId, annotation: AnnotationId? = nil
) throws -> KnowledgeGraphViews {
  var nodeById: [String: (label: String, entityTypes: [String]?)] = [:]
  for node in graph.nodes {
    switch node {
    case .graphResourceNode(let node): nodeById[node.id.value] = (node.label, node.entityTypes)
    case .graphAnnotationNode(let node): nodeById[node.id.value] = (node.label, node.entityTypes)
    }
  }
  // annotation id → the resource it lives on. Both views resolve through it, which keeps them
  // structural: a peer connection whose type happens to be named `cites` has no entry here.
  var annotationOf: [String: String] = [:]
  for edge in graph.edges where edge.type == "annotation-of" {
    annotationOf[edge.source] = edge.target
  }

  var connections: [GraphConnection] = []
  var citedBy: [GraphCiter] = []
  var citingSeen: Set<String> = []
  for edge in graph.edges {
    if edge.type == "cites", edge.target == resource.value,
      let citing = annotationOf[edge.source]
    {
      if citingSeen.insert(citing).inserted {
        try citedBy.append(
          GraphCiter(
            resourceId: ResourceId(citing), resourceName: nodeById[citing]?.label ?? citing))
      }
    } else if edge.source == resource.value {
      let node = nodeById[edge.target]
      try connections.append(
        GraphConnection(
          resourceId: ResourceId(edge.target), resourceName: node?.label ?? edge.target,
          entityTypes: node?.entityTypes ?? [], bidirectional: edge.bidirectional ?? false))
    }
  }

  var siblingEntityTypes: [String] = []
  for case .graphAnnotationNode(let node) in graph.nodes
  where node.id != annotation && annotationOf[node.id.value] == resource.value {
    for entityType in node.entityTypes ?? [] where !siblingEntityTypes.contains(entityType) {
      siblingEntityTypes.append(entityType)
    }
  }

  return KnowledgeGraphViews(
    connections: connections, citedBy: citedBy, citedByCount: citedBy.count,
    siblingEntityTypes: siblingEntityTypes)
}
