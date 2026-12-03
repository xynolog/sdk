// Generated from protocol/specs/src/control/service-groups.json; do not edit.
// Regenerate: make generate (codegen/lib/client_tables/rust.ml)
const CONTROL_SERVICE_GROUPS_TEXT: &str = "{\"$comment\":\"AUTHORITY for the group each service role is in (ServiceRole, ServiceGroup): what xynolog status shows together, and what --group starts or stops. Each group once, in ServiceGroup's order, and each role in exactly one group, in the order status reads them; read in order, the roles are ServiceRole's. A knowledge base is its record and its index. The issuer signs every knowledge base's accounts in. The knowledge workers are where people and agents work on it. The providers serve its models, and the telemetry watches them all.\",\"groups\":[{\"group\":\"record\",\"roles\":[\"gateway\",\"archivist\",\"dispatcher\",\"messaging\"]},{\"group\":\"index\",\"roles\":[\"librarian\",\"smelter\",\"weaver\",\"graph\",\"vectors\"]},{\"group\":\"issuer\",\"roles\":[\"identity\",\"identity-store\"]},{\"group\":\"knowledge-workers\",\"roles\":[\"browser\",\"worker\"]},{\"group\":\"providers\",\"roles\":[\"inference\",\"embedding\"]},{\"group\":\"telemetry\",\"roles\":[\"collector\",\"traces\",\"metrics\"]}]}";

/// protocol/specs/src/control/service-groups.json, read as `ControlServiceGroups`.
pub fn control_service_groups() -> Result<types::ControlServiceGroups, Error> {
    serde_json::from_str(CONTROL_SERVICE_GROUPS_TEXT)
}
