//! Yield: creating resources, by upload, by a generation delegated as a
//! job, and by cloning; and a conversation's turns, each with its message.

use super::follow::{Delegation, Following, follow};
use crate::channels::{
    Empty, YieldAddTurn, YieldClone, YieldCloneResourceRequested, YieldCloneTokenRequested,
};
use crate::client::Links;
use crate::errors::XynologError;
use crate::media_types::clone_format;
use crate::prelude::YieldNamespace;
use crate::resources::primary_media_type;
use crate::timing::{
    GENERATION_STALL_ASSUMED_TOKENS_COUNT, GENERATION_STALL_FLOOR, GENERATION_STALL_PER_TOKEN,
};
use crate::transport::{ContentTransport, Upload};
use crate::types::{
    AddRepresentationResponse, AnchoredTextJobParams, CloneResourceWithTokenResponse,
    CreateFromTokenOptions, CreateResourceResponse, GenerationJobParams, Instrument,
    ResourceDescriptor, YieldAddTurnCommand, YieldCloneResourceRequest, YieldCloneTokenRequest,
    YieldJobCompleteCommand, YieldJobCreateCommand, YieldJobParams,
};
use crate::types::{ConversationId, ResourceId, RunId, TurnId};
use crate::types::{
    Envelope, PutAnchoredTextRequest, PutBinaryRequest, PutGivenTextRequest, PutMessageRequest,
    PutRepresentationRequest, byte_source_of,
};
use std::sync::Arc;
use std::time::Duration;

/// How long a followed generation may run and say nothing before its follower
/// gives up on it: a floor, and a wait that grows with the length asked for. A
/// generation says nothing while its model writes, so the silence it is
/// allowed depends on how much it was asked to write.
pub(crate) fn stall_deadline(max_tokens: Option<u64>) -> Duration {
    let tokens = max_tokens.unwrap_or(GENERATION_STALL_ASSUMED_TOKENS_COUNT as u64);
    let per_token_ms = GENERATION_STALL_PER_TOKEN.as_millis() as u64;
    GENERATION_STALL_FLOOR.max(Duration::from_millis(per_token_ms.saturating_mul(tokens)))
}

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
    /// job: its progress and its completion, whose result says which resource it
    /// made, or is a decline. The context's focus says what
    /// the job is about, so the job names no resource. A follower whose job
    /// runs and says nothing for `stall_deadline_ms` milliseconds, or, when
    /// none is stated, for a floor or a wait that grows with
    /// `params.max_tokens`, whichever is longer, asks for that job to be
    /// cancelled and ends as stalled. A job that waits for a worker, the first
    /// time or to be tried again, is not given up on.
    fn delegate(
        &self,
        params: GenerationJobParams,
        stall_deadline_ms: Option<u64>,
    ) -> Delegation<YieldJobCompleteCommand> {
        let within = stall_deadline_ms
            .map_or_else(|| stall_deadline(params.max_tokens), Duration::from_millis);
        follow(
            self.links.clone(),
            Following {
                create: YieldJobCreateCommand::new(YieldJobParams::GenerationJobParams(params))
                    .into(),
                stall: Some(within),
            },
        )
    }

    /// Delegate the reading of a resource's text to a worker, as a `yield` job
    /// too: its progress and its completion, whose result says what became of
    /// the text, or a decline. The worker reads the bytes the display has by
    /// then. Where those have a text already, it leaves it, unless
    /// `params.replaces` names that text by its checksum. The follower waits
    /// for as long as the job runs.
    fn delegate_anchored_text(
        &self,
        resource_id: &ResourceId,
        params: AnchoredTextJobParams,
    ) -> Delegation<YieldJobCompleteCommand> {
        follow(
            self.links.clone(),
            Following {
                create: YieldJobCreateCommand {
                    resource_id: Some(resource_id.clone()),
                    ..YieldJobCreateCommand::new(YieldJobParams::AnchoredTextJobParams(params))
                }
                .into(),
                stall: None,
            },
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

#[cfg(test)]
mod tests {
    use super::stall_deadline;
    use crate::timing::GENERATION_STALL_FLOOR;
    use std::time::Duration;

    #[test]
    fn how_long_a_generation_may_be_silent_grows_with_what_was_asked_of_it() {
        // Unstated, and short: the floor decides.
        assert_eq!(stall_deadline(None), GENERATION_STALL_FLOOR);
        assert_eq!(stall_deadline(Some(100)), GENERATION_STALL_FLOOR);
        // Long: the length does.
        assert_eq!(stall_deadline(Some(4000)), Duration::from_secs(300));
        assert_eq!(stall_deadline(Some(16_000)), Duration::from_secs(1200));
        // The longest a schema allows is waited for exactly.
        assert_eq!(
            stall_deadline(Some(9_007_199_254_740_991)),
            Duration::from_millis(75 * 9_007_199_254_740_991)
        );
    }
}
