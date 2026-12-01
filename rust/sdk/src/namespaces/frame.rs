//! Frame: the knowledge base's vocabulary. Each write is confirmed: it
//! resolves when the knowledge base says it is recorded, and fails with the
//! failure it answered.

use crate::channels::{FrameAddEntityType, FrameAddTagSchema};
use crate::client::Links;
use crate::errors::XynologError;
use crate::prelude::FrameNamespace;
use crate::types::{FrameAddEntityTypeCommand, FrameAddTagSchemaCommand, TagSchema};

pub struct Frame {
    links: Links,
}

impl Frame {
    pub(crate) fn new(links: Links) -> Frame {
        Frame { links }
    }
}

impl FrameNamespace for Frame {
    /// Add one entity type. Adding one that is there already changes nothing.
    async fn add_entity_type(&self, r#type: &str) -> Result<(), XynologError> {
        self.links
            .request::<FrameAddEntityType>(&FrameAddEntityTypeCommand {
                tag: r#type.to_owned(),
                _user_id: None,
            })
            .await?;
        Ok(())
    }

    /// Add several, one request each, in order; the first that fails ends it.
    async fn add_entity_types(&self, types: Vec<String>) -> Result<(), XynologError> {
        for entity_type in &types {
            self.add_entity_type(entity_type).await?;
        }
        Ok(())
    }

    /// Register a tag schema. The last registration under an id is the one
    /// that stands.
    async fn add_tag_schema(&self, schema: TagSchema) -> Result<(), XynologError> {
        self.links
            .request::<FrameAddTagSchema>(&FrameAddTagSchemaCommand {
                schema,
                _user_id: None,
            })
            .await?;
        Ok(())
    }
}
