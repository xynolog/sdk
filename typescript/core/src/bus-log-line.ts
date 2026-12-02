// ⚠ GENERATED FILE — do not edit.
//
// Authority:   protocol/specs/src/service-telemetry/log-lines.json
// Regenerate:  make generate  (codegen/lib/bus/log_lines.ml)

/** What may follow a bus log line's head, in the table's order: each part's placeholder, which the part's text holds in braces after its label. */
export const BUS_PARTS = ['scope', 'correlationId', 'traceId'] as const;

export type BusPart = (typeof BUS_PARTS)[number];
