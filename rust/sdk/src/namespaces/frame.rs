//! Frame: the knowledge base's vocabulary. Each write is confirmed: it
//! resolves when the knowledge base says it is recorded, and fails with the
//! failure it answered. Each takes an `instrument`, what the caller did it
//! with, which is recorded beside who did it.

use crate::channels::{FrameAddEntityType, FrameAddTagSchema};
use crate::client::Links;
use crate::errors::XynologError;
use crate::prelude::FrameNamespace;
use crate::types::{FrameAddEntityTypeCommand, FrameAddTagSchemaCommand, Instrument, TagSchema};

pub struct Frame {
    links: Links,
}

impl Frame {
    pub(crate) fn new(links: Links) -> Frame {
        Frame { links }
    }
}

impl FrameNamespace for Frame {
    /// Add one entity type: whether the vocabulary changed, which one that was
    /// there does not do.
    async fn add_entity_type(
        &self,
        r#type: &str,
        instrument: Option<Vec<Instrument>>,
    ) -> Result<bool, XynologError> {
        let added = self
            .links
            .request::<FrameAddEntityType>(&FrameAddEntityTypeCommand {
                tag: r#type.to_owned(),
                _user_id: None,
                instrument,
            })
            .await?;
        Ok(added.response.changed)
    }

    /// Add several, one request each, in order, each saying the same
    /// `instrument`: those that were new, in that order. The first that fails
    /// ends it.
    async fn add_entity_types(
        &self,
        types: Vec<String>,
        instrument: Option<Vec<Instrument>>,
    ) -> Result<Vec<String>, XynologError> {
        let mut added = Vec::new();
        for entity_type in types {
            if self
                .add_entity_type(&entity_type, instrument.clone())
                .await?
            {
                added.push(entity_type);
            }
        }
        Ok(added)
    }

    /// Add a tag schema: whether the vocabulary changed, which one equal to
    /// the one under its id does not do. One that differs replaces it.
    async fn add_tag_schema(
        &self,
        schema: TagSchema,
        instrument: Option<Vec<Instrument>>,
    ) -> Result<bool, XynologError> {
        let added = self
            .links
            .request::<FrameAddTagSchema>(&FrameAddTagSchemaCommand {
                schema,
                _user_id: None,
                instrument,
            })
            .await?;
        Ok(added.response.changed)
    }
}
