//! What each reader of a resource's description answers is one table,
//! protocol/specs/src/resources/reader-cases.json, which every SDK runs: this crate's
//! `xynolog::resources` gives, for each case's resource, what TypeScript's
//! and Python's readers give.

mod protocol;

use xynolog::resources::{primary_media_type, primary_representation, resource_entity_types};
use xynolog::types::{Representation, ResourceDescriptor, ResourceDescriptorRepresentations};
use xynolog_protocol_data::{
    ResourcesReaderCasesCasesItem, ResourcesReaderCasesRead, ResourcesReaderCasesReason,
    ResourcesReaderCasesRefused,
};

#[test]
fn every_reader_gives_what_the_table_says_for_every_resource() {
    let table = xynolog_protocol_data::resources_reader_cases(&protocol::root())
        .expect("the table reads as its type");
    let (mut one, mut listed, mut none) = (0, 0, 0);
    let (mut typed, mut untyped, mut lacking, mut malformed) = (0, 0, 0, 0);
    // Each member of a case is named where it is read: a case with any other
    // is not read as its type, and a member the table gains does not compile
    // here until this runner reads it.
    for case in &table.cases {
        match case {
            // A resource the schema does not allow is no ResourceDescriptor:
            // decoding it refuses it, before any reader could read it.
            ResourcesReaderCasesCasesItem::Refused(ResourcesReaderCasesRefused {
                why,
                resource,
                refused: _,
                member: _,
                reason,
            }) => {
                // Its first fault, as every SDK names it before it decodes the
                // resource: src/resources.rs holds the crate's walk to it.
                // Decoding refuses it here as it refuses every refused case.
                match reason {
                    ResourcesReaderCasesReason::Lacks => lacking += 1,
                    ResourcesReaderCasesReason::Malformed => malformed += 1,
                }
                assert!(
                    serde_json::from_value::<ResourceDescriptor>(resource.clone()).is_err(),
                    "{why}: its resource decodes, and the table says it is refused"
                );
            }
            ResourcesReaderCasesCasesItem::Read(ResourcesReaderCasesRead {
                why,
                resource,
                primary_representation: representation,
                primary_media_type: media_type,
                entity_types,
            }) => {
                let resource: ResourceDescriptor = serde_json::from_value(resource.clone())
                    .unwrap_or_else(|refused| {
                        panic!("{why}: its resource does not decode: {refused}")
                    });
                match &resource.representations {
                    ResourceDescriptorRepresentations::Representation(_) => one += 1,
                    ResourceDescriptorRepresentations::List(list) if list.is_empty() => none += 1,
                    ResourceDescriptorRepresentations::List(_) => listed += 1,
                }

                // The representation and its media type are stated only of a
                // resource that has one, and the entity types always.
                let representation: Option<Representation> =
                    representation.as_ref().map(|stated| {
                        serde_json::from_value(stated.clone()).unwrap_or_else(|refused| {
                            panic!("{why}: its primaryRepresentation does not decode: {refused}")
                        })
                    });
                assert_eq!(
                    primary_representation(&resource),
                    representation.as_ref(),
                    "{why}: primary_representation"
                );
                assert_eq!(
                    primary_media_type(&resource),
                    media_type.as_deref(),
                    "{why}: primary_media_type"
                );
                assert_eq!(
                    resource_entity_types(&resource),
                    entity_types.as_slice(),
                    "{why}: resource_entity_types"
                );
                if entity_types.is_empty() {
                    untyped += 1;
                } else {
                    typed += 1;
                }
            }
        }
    }
    assert!(
        one > 0 && listed > 0 && none > 0,
        "the table lacks a case of one representation, of a list of them, or of none"
    );
    assert!(
        typed > 0 && untyped > 0,
        "the table lacks a case of a resource with entity types, or of one with none"
    );
    assert!(
        lacking > 0 && malformed > 0,
        "the table lacks a refused case that lacks a member, or one that is malformed"
    );
}
