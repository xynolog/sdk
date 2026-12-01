//! Auth: the gateway's view of who is signed in. Signing in happens at the
//! issuer; this only asks the gateway what it sees.

use crate::errors::XynologError;
use crate::prelude::AuthNamespace;
use crate::transport::GatewayOperations;
use crate::types::{MediaTokenResponse, ProtectedResourceMetadata, ResourceId, UserResponse};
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

    /// A token that lets a browser fetch one resource's bytes.
    async fn media_token(
        &self,
        resource_id: &ResourceId,
    ) -> Result<MediaTokenResponse, XynologError> {
        Ok(self.gateway.get_media_token(resource_id).await?)
    }

    /// Which issuer the knowledge base trusts: where to send someone to sign in.
    async fn protected_resource_metadata(&self) -> Result<ProtectedResourceMetadata, XynologError> {
        Ok(self.gateway.get_protected_resource_metadata().await?)
    }
}
