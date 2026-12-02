// Code generated from protocol/specs/src/service-telemetry/log-lines.json — DO NOT EDIT.
//
// Regenerate: make generate (codegen/lib/bus/log_lines.ml)

package xynolog

// busOp: What a bus log line says was done: each of the table's ops.
type busOp string

const (
	busOpEmit   busOp = "EMIT"
	busOpRecv   busOp = "RECV"
	busOpSse    busOp = "SSE"
	busOpPut    busOp = "PUT"
	busOpGet    busOp = "GET"
	busOpLinger busOp = "LINGER"
)

// busPart: What may follow a bus log line's head, in the table's order: each
// part's placeholder, which the part's text holds in braces after its label.
type busPart string

const (
	busPartScope         busPart = "scope"
	busPartCorrelationId busPart = "correlationId"
	busPartTraceId       busPart = "traceId"
)

// busParts: every busPart, in the table's order.
var busParts = []busPart{busPartScope, busPartCorrelationId, busPartTraceId}
