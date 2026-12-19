package api

import "fmt"

// Error is what the refusal said: a ClaimRefusal is the error a worker's
// claims give where a job would have been.
func (r *ClaimRefusal) Error() string { return r.Message }

// Error is what every SDK says of a frame its channel's reader is given a
// refusal of: a FrameRefusal is the error a channel's readers are given in
// the refused frame's place.
func (r *FrameRefusal) Error() string {
	return fmt.Sprintf("a frame on %s is not that channel's: %s", r.Channel, Fault{Member: r.Member, Reason: r.Reason})
}

// Error is the failure's message: a CommandError is the error a request's
// handler fails with to have the request answered with it, as it is
// (xynolog.Answer).
func (e *CommandError) Error() string { return e.Message }
