//! System: what the knowledge base says about itself.

use crate::errors::XynologError;
use crate::prelude::SystemNamespace;
use crate::transport::GatewayOperations;
use crate::types::{HealthResponse, StatusResponse};
use std::sync::Arc;

pub struct System {
    gateway: Arc<dyn GatewayOperations>,
}

impl System {
    pub(crate) fn new(gateway: Arc<dyn GatewayOperations>) -> System {
        System { gateway }
    }
}

impl SystemNamespace for System {
    /// Whether the gateway is up.
    async fn health_check(&self) -> Result<HealthResponse, XynologError> {
        Ok(self.gateway.health_check().await?)
    }

    /// The knowledge base's version and features, and who the caller is to it.
    async fn status(&self) -> Result<StatusResponse, XynologError> {
        Ok(self.gateway.get_status().await?)
    }
}
