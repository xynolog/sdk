// Code generated from protocol/specs/src/service-telemetry/log-lines.json — DO NOT EDIT.
//
// Regenerate: make generate (codegen/lib/bus/log_lines.ml)

package xynolog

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
