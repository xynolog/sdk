//! The flat views of a knowledge graph's main resource: what it is connected
//! to, what cites it, and the entity types of the annotations on it. They
//! are read off the graph the Librarian built, never kept beside it.
//!
//! A citation is its linking annotation: an annotation node with an
//! `annotation-of` edge to the citing resource and a `cites` edge to the main
//! resource. A connection is any other edge out of the main resource,
//! whatever its type. Both are told apart by the edges' ends, never by a
//! match on a free-form relationship type.
//!
//! protocol/specs/src/librarian/derive-views-cases.json holds the rule in its
//! `cases`, for this and for every other implementation, and this crate's
//! tests run it.

use crate::types::{
    AnnotationId, GraphCiter, GraphConnection, InvalidIdentifier, KnowledgeGraph,
    KnowledgeGraphNodesItem, KnowledgeGraphViews, ResourceId,
};
use std::collections::{HashMap, HashSet};

fn id_of(node: &KnowledgeGraphNodesItem) -> &str {
    match node {
        KnowledgeGraphNodesItem::GraphResourceNode(resource) => resource.id.as_str(),
        KnowledgeGraphNodesItem::GraphAnnotationNode(annotation) => annotation.id.as_str(),
    }
}

fn label_of(node: &KnowledgeGraphNodesItem) -> &str {
    match node {
        KnowledgeGraphNodesItem::GraphResourceNode(resource) => &resource.label,
        KnowledgeGraphNodesItem::GraphAnnotationNode(annotation) => &annotation.label,
    }
}

fn entity_types_of(node: &KnowledgeGraphNodesItem) -> &[String] {
    let stated = match node {
        KnowledgeGraphNodesItem::GraphResourceNode(resource) => &resource.entity_types,
        KnowledgeGraphNodesItem::GraphAnnotationNode(annotation) => &annotation.entity_types,
    };
    stated.as_deref().unwrap_or_default()
}

/// The views of `resource`, the main resource of `graph`, read for
/// `annotation`, the focal annotation, where there is one. It fails on a
/// citer or a connection's target that is no `ResourceId`.
pub fn derive_views(
    graph: &KnowledgeGraph,
    resource: &ResourceId,
    annotation: Option<&AnnotationId>,
) -> Result<KnowledgeGraphViews, InvalidIdentifier> {
    let main = resource.as_str();
    // An edge names its ends as text, of either kind of node: the nodes are
    // looked up by that text.
    let node_by_id: HashMap<&str, &KnowledgeGraphNodesItem> =
        graph.nodes.iter().map(|node| (id_of(node), node)).collect();
    // Annotation id → the resource it is on, from every edge, before any is
    // read as a citation: a `cites` edge may precede its `annotation-of`.
    let annotation_of: HashMap<&str, &str> = graph
        .edges
        .iter()
        .filter(|edge| edge.r#type == "annotation-of")
        .map(|edge| (edge.source.as_str(), edge.target.as_str()))
        .collect();

    let mut connections = Vec::new();
    let mut cited_by = Vec::new();
    let mut citing_seen = HashSet::new();
    for edge in &graph.edges {
        let citing = if edge.r#type == "cites" && edge.target == main {
            annotation_of.get(edge.source.as_str()).copied()
        } else {
            None
        };
        if let Some(citing) = citing {
            if !citing_seen.insert(citing) {
                continue;
            }
            cited_by.push(GraphCiter {
                resource_id: ResourceId::new(citing)?,
                resource_name: node_by_id
                    .get(citing)
                    .copied()
                    .map_or(citing, label_of)
                    .to_owned(),
            });
        } else if edge.source == main {
            let target = node_by_id.get(edge.target.as_str()).copied();
            connections.push(GraphConnection {
                resource_id: ResourceId::new(edge.target.as_str())?,
                resource_name: target.map_or(edge.target.as_str(), label_of).to_owned(),
                entity_types: target.map(entity_types_of).unwrap_or_default().to_vec(),
                bidirectional: edge.bidirectional.unwrap_or(false),
            });
        }
    }

    let focal = annotation.map(AnnotationId::as_str);
    let mut sibling_entity_types = Vec::new();
    let mut sibling_seen = HashSet::new();
    for node in &graph.nodes {
        if let KnowledgeGraphNodesItem::GraphAnnotationNode(sibling) = node
            && Some(sibling.id.as_str()) != focal
            && annotation_of.get(sibling.id.as_str()) == Some(&main)
        {
            for entity_type in entity_types_of(node) {
                if sibling_seen.insert(entity_type.as_str()) {
                    sibling_entity_types.push(entity_type.clone());
                }
            }
        }
    }

    Ok(KnowledgeGraphViews {
        cited_by_count: cited_by.len() as u64,
        connections,
        cited_by,
        sibling_entity_types,
    })
}
