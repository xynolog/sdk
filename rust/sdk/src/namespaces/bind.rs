//! Bind: linking a reference to what it refers to.

use crate::channels::{BindBodyError, BindInitiate, BindUpdateBody};
use crate::client::Links;
use crate::errors::XynologError;
use crate::prelude::BindNamespace;
use crate::types::Envelope;
use crate::types::{AnnotationId, ResourceId};
use crate::types::{
    BindBodyOperation, BindInitiateCommand, BindUpdateBodyCommand, Instrument, ResourceErrorEvent,
};

pub struct Bind {
    links: Links,
}

impl Bind {
    pub(crate) fn new(links: Links) -> Bind {
        Bind { links }
    }
}

impl BindNamespace for Bind {
    /// Change an annotation's body. Confirmed: it resolves when the change is
    /// recorded, and fails with the failure the knowledge base answered.
    /// `instrument` is what the caller did it with, which is recorded beside
    /// who did it.
    async fn body(
        &self,
        resource_id: &ResourceId,
        annotation_id: &AnnotationId,
        operations: Vec<BindBodyOperation>,
        instrument: Option<Vec<Instrument>>,
    ) -> Result<(), XynologError> {
        self.links
            .request::<BindUpdateBody>(&BindUpdateBodyCommand {
                _user_id: None,
                instrument,
                annotation_id: annotation_id.clone(),
                resource_id: resource_id.clone(),
                operations,
            })
            .await?;
        Ok(())
    }

    /// Signal: a binding is wanted for an annotation.
    fn initiate(&self, input: BindInitiateCommand) -> Result<(), XynologError> {
        self.links
            .signal::<BindInitiate>(&input, Envelope::default())
    }

    /// Signal: a body update failed where nothing could show it.
    fn report_body_error(&self, input: ResourceErrorEvent) -> Result<(), XynologError> {
        self.links
            .signal::<BindBodyError>(&input, Envelope::default())
    }
}
