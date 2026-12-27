package bus

import "slices"

// Bridged reports whether a channel can be received over a transport at all.
// Subscribing to anything else delivers nothing, silently — the trap the bus
// docs warn about.
func Bridged(c Channel) bool { return slices.Contains(BridgedChannels, c) }
