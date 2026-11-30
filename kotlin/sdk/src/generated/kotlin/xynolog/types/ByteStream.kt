// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

/** Bytes read once, in order, as they arrive, released by whoever holds them. */
public typealias ByteStream = xynolog.transport.Events<ByteArray>
