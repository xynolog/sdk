//! The group each service role is in, as
//! protocol/specs/src/control/service-groups.json states it:
//! `control_service_groups()` reads the table as the generated
//! `crate::types::ControlServiceGroups`.

use crate::types;
use serde_json::Error;

include!("generated/service_groups.rs");
