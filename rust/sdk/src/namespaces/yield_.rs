//! Yield: creating resources, by upload, by a generation delegated as a
//! job, and by cloning; and a conversation's turns, each with its message.

use super::follow::{Delegation, follow};
use crate::channels::{
    Empty, YieldAddTurn, YieldClone, YieldCloneResourceRequested, YieldCloneTokenRequested,
};
use crate::client::Links;
use crate::errors::XynologError;
use crate::media_types::clone_format;
use crate::prelude::YieldNamespace;
use crate::resources::primary_media_type;
use crate::transport::{ContentTransport, Upload};
use crate::types::{
    AddRepresentationResponse, AnchoredTextJobParams, CloneResourceWithTokenResponse,
    CreateFromTokenOptions, CreateResourceResponse, GenerationJobParams, Instrument,
    ResourceDescriptor, YieldAddTurnCommand, YieldCloneResourceRequest, YieldCloneTokenRequest,
    YieldJobDescription, YieldJobParams,
};
use crate::types::{ConversationId, ResourceId, RunId, TurnId, UserId};
use crate::types::{
    Envelope, PutAnchoredTextRequest, PutBinaryRequest, PutGivenTextRequest, PutMessageRequest,
    PutRepresentationRequest, byte_source_of,
};
use std::sync::Arc;

pub struct Yield {
    links: Links,
    content: Arc<dyn ContentTransport>,
}

impl Yield {
    pub(crate) fn new(links: Links, content: Arc<dyn ContentTransport>) -> Yield {
        Yield { links, content }
    }
}

impl YieldNamespace for Yield {
    /// Upload bytes as a new resource, and its further files with it: the
    /// upload's progress, and the id of the resource created.
    fn resource(&self, data: PutBinaryRequest) -> Upload<CreateResourceResponse> {
        self.content.put_binary(data)
    }

    /// Upload one more file of a resource, beside its display: the upload's
    /// progress, and the representation as the resource now holds it.
    fn representation(
        &self,
        resource_id: &ResourceId,
        data: PutRepresentationRequest,
    ) -> Upload<AddRepresentationResponse> {
        self.content.put_representation(resource_id, data)
    }

    /// Upload the anchored text of a resource, whose text is not its bytes: the
    /// upload's progress, and the text as the resource now holds it. `data`
    /// says which bytes of the display it was read from, and, where those have
    /// a text, the one this is in place of: naming another fails as
    /// `conflict`. The knowledge base chooses its place.
    fn anchored_text(
        &self,
        resource_id: &ResourceId,
        data: PutAnchoredTextRequest,
    ) -> Upload<AddRepresentationResponse> {
        self.content.put_anchored_text(resource_id, data)
    }

    /// Upload a message and add it to a conversation as the turn `turn_id`:
    /// the upload's progress, and the id of the resource the message is. The
    /// caller makes the turn's id, and the conversation's before its first
    /// turn. An upload sent again under them is the same turn.
    fn message(
        &self,
        conversation_id: &ConversationId,
        turn_id: &TurnId,
        data: PutMessageRequest,
    ) -> Upload<CreateResourceResponse> {
        self.content.put_message(conversation_id, turn_id, data)
    }

    /// Add a resource the knowledge base has to a conversation as a turn: the
    /// resource is the turn's message.
    async fn turn(
        &self,
        conversation_id: &ConversationId,
        turn_id: &TurnId,
        resource_id: &ResourceId,
        prior_turn_id: Option<&TurnId>,
        run_id: Option<&RunId>,
        instrument: Option<Vec<Instrument>>,
    ) -> Result<(), XynologError> {
        self.links
            .request::<YieldAddTurn>(&YieldAddTurnCommand {
                conversation_id: conversation_id.clone(),
                turn_id: turn_id.clone(),
                prior_turn_id: prior_turn_id.cloned(),
                resource_id: resource_id.clone(),
                run_id: run_id.cloned(),
                _user_id: None,
                instrument,
            })
            .await?;
        Ok(())
    }

    /// Upload a text a model is given beside a conversation, its instructions
    /// or the definitions of its tools: the upload's progress, and the id of
    /// the resource that holds the text, which `conversation.start_run` takes.
    fn given_text(&self, data: PutGivenTextRequest) -> Upload<CreateResourceResponse> {
        self.content.put_given_text(data)
    }

    /// Delegate the making of a resource from a gathered context as a `yield`
    /// job, asked of `asked_of` alone where somebody is named: the job at each
    /// change, and as it ended. The result of one that is complete says which
    /// resource it made, or is a decline. The context's focus says what the
    /// job is about, so the job names no resource.
    fn delegate(&self, params: GenerationJobParams, asked_of: Option<&UserId>) -> Delegation {
        follow(
            self.links.clone(),
            YieldJobDescription::new(YieldJobParams::GenerationJobParams(params)),
            asked_of,
        )
    }

    /// Delegate the reading of a resource's text, as a `yield` job too: the
    /// job at each change, and as it ended. The result of one that is
    /// complete says what became of the text, or is a decline. Whoever does it
    /// reads the bytes the display has by then. Where those have a text
    /// already, they leave it, unless `params.replaces` names that text by its
    /// checksum.
    fn delegate_anchored_text(
        &self,
        resource_id: &ResourceId,
        params: AnchoredTextJobParams,
        asked_of: Option<&UserId>,
    ) -> Delegation {
        follow(
            self.links.clone(),
            YieldJobDescription {
                resource_id: Some(resource_id.clone()),
                ..YieldJobDescription::new(YieldJobParams::AnchoredTextJobParams(params))
            },
            asked_of,
        )
    }

    /// A token another resource can be created from: a clone of this one.
    async fn clone_token(
        &self,
        resource_id: &ResourceId,
    ) -> Result<CloneResourceWithTokenResponse, XynologError> {
        let answer = self
            .links
            .request::<YieldCloneTokenRequested>(&YieldCloneTokenRequest {
                resource_id: resource_id.clone(),
            })
            .await?;
        Ok(answer.response)
    }

    /// The resource a clone token was made from.
    async fn from_token(&self, token: &str) -> Result<ResourceDescriptor, XynologError> {
        let answer = self
            .links
            .request::<YieldCloneResourceRequested>(&YieldCloneResourceRequest {
                token: token.to_owned(),
            })
            .await?;
        Ok(answer.response.source_resource)
    }

    /// Create a resource as a clone of the one `options.token` was made
    /// from. The source is read first; the clone's content then goes by the
    /// upload path to `options.storage_uri`, in the format its source's allows
    /// (`media_types::clone_format`).
    async fn create_from_token(
        &self,
        options: CreateFromTokenOptions,
    ) -> Result<CreateResourceResponse, XynologError> {
        let source = self.from_token(&options.token).await?;
        let format = clone_format(primary_media_type(&source));
        let created = self
            .content
            .put_binary(PutBinaryRequest {
                instrument: options.instrument,
                clone_token: Some(options.token),
                archive_original: options.archive_original,
                ..PutBinaryRequest::new(
                    options.name,
                    byte_source_of(options.content),
                    format.media_type,
                    options.storage_uri,
                )
            })
            .await?;
        Ok(created)
    }

    /// Signal: a clone of the open resource is wanted.
    fn clone(&self) -> Result<(), XynologError> {
        self.links
            .signal::<YieldClone>(&Empty {}, Envelope::default())
    }
}
