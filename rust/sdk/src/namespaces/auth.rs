//! Auth: the gateway's view of who is signed in. Signing in happens at the
//! issuer; this only asks the gateway what it sees.

use crate::errors::XynologError;
use crate::prelude::AuthNamespace;
use crate::transport::GatewayOperations;
use crate::types::{MediaUrl, ProtectedResourceMetadata, ResourceId, UserResponse};
use std::sync::Arc;

pub struct Auth {
    gateway: Arc<dyn GatewayOperations>,
}

impl Auth {
    pub(crate) fn new(gateway: Arc<dyn GatewayOperations>) -> Auth {
        Auth { gateway }
    }
}

impl AuthNamespace for Auth {
    /// The signed-in principal.
    async fn me(&self) -> Result<UserResponse, XynologError> {
        Ok(self.gateway.get_current_user().await?)
    }

    /// The address that opens the one file of a resource that has `checksum`,
    /// for what is given an address and nothing else: an image, a media player,
    /// a download link. It is good for its `expires_in_seconds`, counted from
    /// the call.
    async fn media_url(
        &self,
        resource_id: &ResourceId,
        checksum: &str,
    ) -> Result<MediaUrl, XynologError> {
        Ok(self.gateway.get_media_url(resource_id, checksum).await?)
    }

    /// Which issuer the knowledge base trusts: where to send someone to sign in.
    async fn protected_resource_metadata(&self) -> Result<ProtectedResourceMetadata, XynologError> {
        Ok(self.gateway.get_protected_resource_metadata().await?)
    }
}
