// Generated from protocol/specs/src/service-telemetry/log-lines.json; do not edit.
// Regenerate: make generate (codegen/lib/bus/log_lines.ml)
/// What a bus log line says was done: each of the table's ops.
#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash)]
pub enum BusOp {
    Emit,
    Recv,
    Sse,
    Put,
    Get,
    Linger,
}

impl BusOp {
    /// Its text, as the table writes it.
    pub const fn text(self) -> &'static str {
        match self {
            BusOp::Emit => "EMIT",
            BusOp::Recv => "RECV",
            BusOp::Sse => "SSE",
            BusOp::Put => "PUT",
            BusOp::Get => "GET",
            BusOp::Linger => "LINGER",
        }
    }
}

/// What may follow a bus log line's head, in the table's order: each part's placeholder, which the part's text holds in braces after its label.
#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash)]
pub enum BusPart {
    Scope,
    CorrelationId,
    TraceId,
}

impl BusPart {
    /// Every one, in the table's order.
    pub const ALL: [BusPart; 3] = [BusPart::Scope, BusPart::CorrelationId, BusPart::TraceId];

    /// Its text, as the table writes it.
    pub const fn text(self) -> &'static str {
        match self {
            BusPart::Scope => "scope",
            BusPart::CorrelationId => "correlationId",
            BusPart::TraceId => "traceId",
        }
    }
}
