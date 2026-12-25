// Package clienttiming is how the SDK's other packages read the timing a
// client was given, which a client does not show its callers.
package clienttiming

import "time"

// JobStatusPoll is the JobStatusPoll of the timing client was given. client is
// a *xynolog.Client: package xynolog, which sets this as it is loaded, imports
// this package, so this one cannot name it.
var JobStatusPoll func(client any) time.Duration
