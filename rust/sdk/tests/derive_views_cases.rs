//! The views of a knowledge graph's main resource are one table,
//! protocol/specs/src/librarian/derive-views-cases.json, which every
//! implementation runs: `xynolog::knowledge_graph_views::derive_views` reads
//! each case's graph into the case's views, member for member.

use serde_json::Value;
use xynolog::knowledge_graph_views::derive_views;
use xynolog::types::{AnnotationId, KnowledgeGraph, ResourceId};

#[test]
fn every_case_reads_its_graph_into_its_views() {
    let table: Value =
        serde_json::from_str(include_str!("../specs/librarian/derive-views-cases.json"))
            .expect("the table is JSON");
    let cases = table["cases"].as_array().expect("the table has cases");
    assert!(!cases.is_empty(), "derive-views-cases.json states no case");
    let mut with_annotation = 0;
    for case in cases {
        let why = case["why"].as_str().expect("a case says why");
        let graph: KnowledgeGraph = serde_json::from_value(case["graph"].clone())
            .unwrap_or_else(|refused| panic!("{why}: its graph does not decode: {refused}"));
        let resource: ResourceId = serde_json::from_value(case["resource"].clone())
            .unwrap_or_else(|refused| panic!("{why}: its resource does not decode: {refused}"));
        let annotation: Option<AnnotationId> = case.get("annotation").map(|stated| {
            serde_json::from_value(stated.clone()).unwrap_or_else(|refused| {
                panic!("{why}: its annotation does not decode: {refused}")
            })
        });
        if annotation.is_some() {
            with_annotation += 1;
        }
        let views = derive_views(&graph, &resource, annotation.as_ref())
            .unwrap_or_else(|refused| panic!("{why}: its views are not read: {refused}"));
        assert_eq!(
            serde_json::to_value(&views).expect("the views are JSON"),
            case["views"],
            "{why}"
        );
    }
    assert!(with_annotation > 0, "no case states a focal annotation");
    assert!(
        with_annotation < cases.len(),
        "every case states a focal annotation"
    );
}
