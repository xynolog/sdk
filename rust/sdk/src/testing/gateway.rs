//! A `GatewayOperations` for tests that answers only what it was told to.
//! An operation nobody scripted is refused, naming it: a double that
//! answered it with a value of its own making would hand its caller a
//! success nobody decided on. Every call is recorded, answered or not.

use crate::errors::{TransportError, TransportErrorCode};
use crate::transport::{BoxFuture, GatewayOperations};
use crate::types::ResourceId;
use crate::types::{
    HealthResponse, MediaUrl, ProtectedResourceMetadata, StatusResponse, UserResponse,
};
use std::sync::{Arc, Mutex, MutexGuard};

#[derive(Default)]
struct Scripted {
    current_user: Option<UserResponse>,
    media_url: Option<MediaUrl>,
    protected_resource_metadata: Option<ProtectedResourceMetadata>,
    health: Option<HealthResponse>,
    status: Option<StatusResponse>,
    calls: Vec<String>,
}

/// See the module's documentation.
#[derive(Clone, Default)]
pub struct StubGateway {
    scripted: Arc<Mutex<Scripted>>,
}

impl StubGateway {
    pub fn new() -> StubGateway {
        StubGateway::default()
    }

    fn scripted(&self) -> MutexGuard<'_, Scripted> {
        self.scripted
            .lock()
            .unwrap_or_else(|poisoned| poisoned.into_inner())
    }

    pub fn current_user(&self, answer: UserResponse) {
        self.scripted().current_user = Some(answer);
    }

    pub fn media_url(&self, answer: MediaUrl) {
        self.scripted().media_url = Some(answer);
    }

    pub fn protected_resource_metadata(&self, answer: ProtectedResourceMetadata) {
        self.scripted().protected_resource_metadata = Some(answer);
    }

    pub fn health(&self, answer: HealthResponse) {
        self.scripted().health = Some(answer);
    }

    pub fn status(&self, answer: StatusResponse) {
        self.scripted().status = Some(answer);
    }

    /// Every operation called, in order, each as its name and, when it is of
    /// a file, the resource and the checksum it was asked for:
    /// `get_media_url res-1 9f86`.
    pub fn calls(&self) -> Vec<String> {
        self.scripted().calls.clone()
    }

    /// Record a call of `operation`, asked `of` each of these, and give what
    /// was scripted for it.
    fn answer<T: Clone>(
        &self,
        operation: &str,
        of: &[&str],
        scripted: impl FnOnce(&Scripted) -> &Option<T>,
    ) -> Result<T, TransportError> {
        let mut state = self.scripted();
        let mut call = vec![operation];
        call.extend(of);
        state.calls.push(call.join(" "));
        scripted(&state).clone().ok_or_else(|| {
            TransportError::without_response(
                format!("StubGateway: not scripted: {operation}"),
                TransportErrorCode::Error,
            )
        })
    }
}

impl GatewayOperations for StubGateway {
    fn get_current_user(&self) -> BoxFuture<'_, Result<UserResponse, TransportError>> {
        Box::pin(async move { self.answer("get_current_user", &[], |s| &s.current_user) })
    }

    fn get_media_url<'a>(
        &'a self,
        resource_id: &'a ResourceId,
        checksum: &'a str,
    ) -> BoxFuture<'a, Result<MediaUrl, TransportError>> {
        Box::pin(async move {
            self.answer("get_media_url", &[resource_id.as_str(), checksum], |s| {
                &s.media_url
            })
        })
    }

    fn get_protected_resource_metadata(
        &self,
    ) -> BoxFuture<'_, Result<ProtectedResourceMetadata, TransportError>> {
        Box::pin(async move {
            self.answer("get_protected_resource_metadata", &[], |s| {
                &s.protected_resource_metadata
            })
        })
    }

    fn health_check(&self) -> BoxFuture<'_, Result<HealthResponse, TransportError>> {
        Box::pin(async move { self.answer("health_check", &[], |s| &s.health) })
    }

    fn get_status(&self) -> BoxFuture<'_, Result<StatusResponse, TransportError>> {
        Box::pin(async move { self.answer("get_status", &[], |s| &s.status) })
    }
}
