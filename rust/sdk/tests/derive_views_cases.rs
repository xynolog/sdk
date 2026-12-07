//! The views of a knowledge graph's main resource are one table,
//! protocol/specs/src/librarian/derive-views-cases.json, which every
//! implementation runs: `xynolog::knowledge_graph_views::derive_views` reads
//! each case's graph into the case's views, member for member.

mod protocol;

use xynolog::knowledge_graph_views::derive_views;
use xynolog::protocol_data::{self, LibrarianDeriveViewsCasesKnowledgeGraphViews};
use xynolog::types::{AnnotationId, KnowledgeGraph, KnowledgeGraphViews, ResourceId};

/// A case's views, as the type `derive_views` gives them as.
fn stated(views: &LibrarianDeriveViewsCasesKnowledgeGraphViews) -> KnowledgeGraphViews {
    serde_json::from_value(serde_json::to_value(views).expect("the table's views are JSON"))
        .expect("the table's views are a knowledge graph's views")
}

#[test]
fn every_case_reads_its_graph_into_its_views() {
    let table = protocol_data::librarian_derive_views_cases(&protocol::root())
        .expect("the table reads as its type");
    let cases = &table.cases;
    assert!(!cases.is_empty(), "derive-views-cases.json states no case");
    let mut with_annotation = 0;
    for case in cases {
        let why = &case.why;
        let graph: KnowledgeGraph = serde_json::from_value(case.graph.clone())
            .unwrap_or_else(|refused| panic!("{why}: its graph does not decode: {refused}"));
        let resource: ResourceId = case
            .resource
            .parse()
            .unwrap_or_else(|refused| panic!("{why}: its resource does not decode: {refused}"));
        let annotation: Option<AnnotationId> = case.annotation.as_deref().map(|stated| {
            stated.parse().unwrap_or_else(|refused| {
                panic!("{why}: its annotation does not decode: {refused}")
            })
        });
        if annotation.is_some() {
            with_annotation += 1;
        }
        let views = derive_views(&graph, &resource, annotation.as_ref())
            .unwrap_or_else(|refused| panic!("{why}: its views are not read: {refused}"));
        assert_eq!(views, stated(&case.views), "{why}");
    }
    assert!(with_annotation > 0, "no case states a focal annotation");
    assert!(
        with_annotation < cases.len(),
        "every case states a focal annotation"
    );
}
