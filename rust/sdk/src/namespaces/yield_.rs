//! Yield: creating resources, by upload, by a generation delegated as a
//! job, and by cloning.

use super::follow::{Delegation, Following, follow};
use crate::channels::{Empty, YieldClone, YieldCloneResourceRequested, YieldCloneTokenRequested};
use crate::client::Links;
use crate::errors::XynologError;
use crate::media_types::{clone_format, derive_storage_uri};
use crate::prelude::YieldNamespace;
use crate::resources::primary_media_type;
use crate::timing::{
    GENERATION_STALL_ASSUMED_TOKENS_COUNT, GENERATION_STALL_FLOOR, GENERATION_STALL_PER_TOKEN,
};
use crate::transport::{ContentTransport, Upload};
use crate::types::ResourceId;
use crate::types::{
    AddRepresentationResponse, CloneResourceWithTokenResponse, CreateFromTokenOptions,
    CreateResourceResponse, GenerationJobParams, ResourceDescriptor, YieldCloneResourceRequest,
    YieldCloneTokenRequest, YieldJobCompleteCommand, YieldJobCreateCommand,
};
use crate::types::{Envelope, PutBinaryRequest, PutRepresentationRequest, byte_source_of};
use std::sync::Arc;
use std::time::Duration;

/// How long a followed generation may say nothing before its follower gives
/// up on it: a floor, and a wait that grows with the length asked for. A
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

    /// Delegate the making of a resource from a gathered context as a `yield`
    /// job: its progress and its completion, whose result is a `yield` job's:
    /// the resource it made, or a decline. The context's focus says what
    /// the job is about, so the job names no resource. A follower that hears
    /// nothing for `stall_deadline_ms` milliseconds, or, when none is stated,
    /// for a floor or a wait that grows with `params.max_tokens`, whichever
    /// is longer, asks for that job to be cancelled and ends as stalled.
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
                create: YieldJobCreateCommand::new(params).into(),
                stall: Some(within),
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
    /// upload path, in the format its source's allows
    /// (`media_types::clone_format`) and under a name made from its own.
    async fn create_from_token(
        &self,
        options: CreateFromTokenOptions,
    ) -> Result<CreateResourceResponse, XynologError> {
        let source = self.from_token(&options.token).await?;
        let format = clone_format(primary_media_type(&source));
        let storage_uri = derive_storage_uri(&options.name, format);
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
                    storage_uri,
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
