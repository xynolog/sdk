//! Mark: annotations, a resource's own metadata, a conversation's name, and
//! the annotating of a resource delegated as a job. Each write is confirmed: it resolves when the
//! knowledge base says it is recorded, and fails with the failure it
//! answered. Each takes an `instrument`, what the caller did it with, which
//! is recorded beside who did it. What changed then arrives on the `browse`
//! queries.

use super::follow::{Delegation, follow};
use crate::channels::{
    MarkArchive, MarkCreateRequest as CreateRequest, MarkDelete, MarkDeleteError,
    MarkNameConversation, MarkRequested, MarkSubmit, MarkUnarchive, MarkUpdateEntityTypes,
};
use crate::client::Links;
use crate::errors::XynologError;
use crate::prelude::MarkNamespace;
use crate::types::Envelope;
use crate::types::{AnnotationId, ConversationId, ResourceId, UserId};
use crate::types::{
    AnnotationSelector, CreateAnnotationRequest, Instrument, MarkAnnotationRequest,
    MarkArchiveCommand, MarkCreateOkResponse, MarkCreateRequest, MarkDeleteCommand,
    MarkJobDescription, MarkJobParams, MarkNameConversationCommand, MarkRequestedEvent,
    MarkSubmitEvent, MarkUnarchiveCommand, MarkUpdateEntityTypesCommand, Motivation,
    ResourceErrorEvent,
};

pub struct Mark {
    links: Links,
}

impl Mark {
    pub(crate) fn new(links: Links) -> Mark {
        Mark { links }
    }
}

impl MarkNamespace for Mark {
    /// Create an annotation on the resource its target names. The job it is
    /// for, where it is for one, goes beside the annotation.
    async fn annotation(
        &self,
        input: MarkAnnotationRequest,
        instrument: Option<Vec<Instrument>>,
    ) -> Result<MarkCreateOkResponse, XynologError> {
        let created = self
            .links
            .request::<CreateRequest>(&MarkCreateRequest {
                resource_id: input.target.source.clone(),
                request: CreateAnnotationRequest {
                    motivation: input.motivation,
                    target: input.target,
                    body: input.body,
                },
                instrument,
                job_id: input.job_id,
                attempt: input.attempt,
            })
            .await?;
        Ok(created.response)
    }

    async fn delete(
        &self,
        resource_id: &ResourceId,
        annotation_id: &AnnotationId,
        instrument: Option<Vec<Instrument>>,
    ) -> Result<(), XynologError> {
        self.links
            .request::<MarkDelete>(&MarkDeleteCommand {
                _user_id: None,
                instrument,
                annotation_id: annotation_id.clone(),
                resource_id: Some(resource_id.clone()),
            })
            .await?;
        Ok(())
    }

    async fn archive(
        &self,
        resource_id: &ResourceId,
        instrument: Option<Vec<Instrument>>,
    ) -> Result<(), XynologError> {
        self.links
            .request::<MarkArchive>(&MarkArchiveCommand {
                _user_id: None,
                instrument,
                resource_id: resource_id.clone(),
            })
            .await?;
        Ok(())
    }

    async fn unarchive(
        &self,
        resource_id: &ResourceId,
        instrument: Option<Vec<Instrument>>,
    ) -> Result<(), XynologError> {
        self.links
            .request::<MarkUnarchive>(&MarkUnarchiveCommand {
                _user_id: None,
                instrument,
                resource_id: resource_id.clone(),
            })
            .await?;
        Ok(())
    }

    /// Replace a resource's own entity types: `current` is what it has now,
    /// `updated` the whole set it is to have.
    async fn update_entity_types(
        &self,
        resource_id: &ResourceId,
        current: Vec<String>,
        updated: Vec<String>,
        instrument: Option<Vec<Instrument>>,
    ) -> Result<(), XynologError> {
        self.links
            .request::<MarkUpdateEntityTypes>(&MarkUpdateEntityTypesCommand {
                resource_id: resource_id.clone(),
                _user_id: None,
                instrument,
                current_entity_types: current,
                updated_entity_types: updated,
            })
            .await?;
        Ok(())
    }

    /// Name a conversation: its title from now on. The last name given it is
    /// its name.
    async fn name_conversation(
        &self,
        conversation_id: &ConversationId,
        name: &str,
        instrument: Option<Vec<Instrument>>,
    ) -> Result<(), XynologError> {
        self.links
            .request::<MarkNameConversation>(&MarkNameConversationCommand {
                conversation_id: conversation_id.clone(),
                name: name.to_owned(),
                _user_id: None,
                instrument,
            })
            .await?;
        Ok(())
    }

    /// Delegate the annotating of a resource as a `mark` job, asked of
    /// `asked_of` alone where somebody is named: the job at each change, and
    /// as it ended. The result of one that is complete is a `mark` job's: its
    /// counts, or a decline.
    /// `params` is the job's parameters, one of five by its motivation
    /// (`HighlightingJobParams`, `CommentingJobParams`, `AssessingJobParams`,
    /// `LinkingJobParams`, `TaggingJobParams`), and each takes its own and no
    /// others.
    ///
    /// ```
    /// use xynolog::types::{LinkingJobParams, MarkJobParams};
    ///
    /// let params: MarkJobParams = LinkingJobParams {
    ///     include_descriptive_references: Some(true),
    ///     ..LinkingJobParams::new(vec!["Person".to_owned()])
    /// }
    /// .into();
    /// # let _ = params;
    /// ```
    ///
    /// A parameter a job does not take is not one its type has: a linking
    /// job given instructions does not compile.
    ///
    /// ```compile_fail,E0560
    /// use xynolog::types::LinkingJobParams;
    ///
    /// let params = LinkingJobParams {
    ///     instructions: Some("who is related to whom".to_owned()),
    ///     ..LinkingJobParams::new(vec!["Person".to_owned()])
    /// };
    /// ```
    ///
    /// Nor does a job made without what it needs: a tagging job is made from
    /// its schema and its categories.
    ///
    /// ```compile_fail,E0061
    /// use xynolog::types::TaggingJobParams;
    ///
    /// let params = TaggingJobParams::new();
    /// ```
    fn delegate(
        &self,
        resource_id: &ResourceId,
        params: MarkJobParams,
        asked_of: Option<&UserId>,
    ) -> Delegation {
        follow(
            self.links.clone(),
            MarkJobDescription::new(resource_id.clone(), params),
            asked_of,
        )
    }

    /// Signal: a new annotation is wanted on `source`.
    fn request(
        &self,
        source: &ResourceId,
        selector: AnnotationSelector,
        motivation: Motivation,
    ) -> Result<(), XynologError> {
        self.links.signal::<MarkRequested>(
            &MarkRequestedEvent {
                source: source.clone(),
                selector,
                motivation,
            },
            Envelope::default(),
        )
    }

    /// Signal: submit the annotation that is pending.
    fn submit(&self, input: MarkSubmitEvent) -> Result<(), XynologError> {
        self.links.signal::<MarkSubmit>(&input, Envelope::default())
    }

    /// Signal: a delete failed where nothing could show it. Said by whoever
    /// awaited [`delete`](Self::delete), which knows the resource.
    fn report_delete_error(&self, input: ResourceErrorEvent) -> Result<(), XynologError> {
        self.links
            .signal::<MarkDeleteError>(&input, Envelope::default())
    }
}
