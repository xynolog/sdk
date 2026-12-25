package xynolog

// The failures the SDK reports, one type per vocabulary of
// protocol/specs/src/errors/codes.json, as the other SDKs have them: each a Go error,
// read with errors.As, and every one a CodedError.

import (
	"encoding/json"
	"time"

	"github.com/xynolog/sdk/go/api"
)

// Error is what every failure the SDK reports is: the status a server
// answered, when one did. Every one but a caller's mistake, such as a
// registry asked of a knowledge base it holds no entry of, is a CodedError.
type Error interface {
	error
	// Status is the HTTP status a server answered; ok is false when none did.
	Status() (status int, ok bool)
}

// CodedError is a failure under a code of one of the tables' vocabularies.
type CodedError interface {
	Error
	// ErrorCode is the failure's code, as its vocabulary spells it.
	ErrorCode() string
}

// RequestFailure is a request of a client that failed: a live query, a
// cache's load, or a read asked afresh. A request over the bus fails with a
// *BusRequestError; one its transport could not carry, or one over HTTP, with
// a *TransportError. Each carries its code as an api.RequestFailureCode too.
// A request of a delegated job's follower that failed ends the follower with
// it, so each is a DelegationFailure.
type RequestFailure interface {
	DelegationFailure
	// RequestFailureCode is the failure's code, among the codes a request
	// fails with.
	RequestFailureCode() api.RequestFailureCode
}

// DelegationFailure is why a delegated job's follower ended without its
// result: a *JobError, of how the job ended, or the *BusRequestError or
// *TransportError of a request of the follower that failed
// (protocol/contract/JOBS.md § Following a job). Each carries its code as an
// api.DelegationFailureCode too. No other type is one.
type DelegationFailure interface {
	CodedError
	// DelegationFailureCode is the failure's code, among the codes a
	// follower ends with.
	DelegationFailureCode() api.DelegationFailureCode
	delegationFailure()
}

// SessionSaid is what a session says on its errors (Session.Errors): one of
// its own, a *SessionError, or a failure of its transport, a *TransportError.
// No other type is one.
type SessionSaid interface {
	CodedError
	sessionSaid()
}

// TransportError is a request the gateway refused, or one it never answered.
type TransportError struct {
	Code    api.TransportErrorCode
	Message string

	status        int
	hasStatus     bool
	retryAfter    time.Duration
	hasRetryAfter bool
	// cause is the error of what the request was sending that failed: an
	// upload's source.
	cause error
}

var (
	_ RequestFailure    = (*TransportError)(nil)
	_ DelegationFailure = (*TransportError)(nil)
	_ SessionSaid       = (*TransportError)(nil)
)

func (*TransportError) sessionSaid()       {}
func (*TransportError) delegationFailure() {}

func (e *TransportError) Error() string     { return e.Message }
func (e *TransportError) ErrorCode() string { return string(e.Code) }

// Unwrap is the error of what the request was sending that failed, an
// upload's source, as it gave it; nil for any other failure.
func (e *TransportError) Unwrap() error { return e.cause }

func (e *TransportError) RequestFailureCode() api.RequestFailureCode {
	return api.RequestFailureCodeOfTransport(e.Code)
}

func (e *TransportError) DelegationFailureCode() api.DelegationFailureCode {
	return api.DelegationFailureCodeOfTransport(e.Code)
}

// Status is the status the gateway answered; ok is false when it answered
// nothing.
func (e *TransportError) Status() (int, bool) { return e.status, e.hasStatus }

// RetryAfter is the wait the refusal stated; ok is false when it stated none.
func (e *TransportError) RetryAfter() (time.Duration, bool) { return e.retryAfter, e.hasRetryAfter }

// TransportErrorOfStatus is a refusal, its code the one its status becomes. The
// SDK's content transports, over HTTP and its test double, refuse with it.
func TransportErrorOfStatus(message string, status int, retryAfter time.Duration, hasRetryAfter bool) *TransportError {
	return &TransportError{
		Code: api.TransportErrorCodeOfStatus(status), Message: message,
		status: status, hasStatus: true,
		retryAfter: retryAfter, hasRetryAfter: hasRetryAfter,
	}
}

// transportErrorWithoutResponse is a request no server answered.
func transportErrorWithoutResponse(message string, code api.TransportErrorCode) *TransportError {
	return &TransportError{Code: code, Message: message}
}

// BusRequestError is why a bus request did not resolve.
type BusRequestError struct {
	Code    api.BusRequestErrorCode
	Message string
	// Failure is the payload of the failure a peer answered with, as it is
	// read (without a code the wire does not list), when it answered one; nil
	// for a failure only this side knows.
	Failure json.RawMessage
}

var (
	_ RequestFailure    = (*BusRequestError)(nil)
	_ DelegationFailure = (*BusRequestError)(nil)
)

func (*BusRequestError) delegationFailure() {}

func (e *BusRequestError) Error() string     { return e.Message }
func (e *BusRequestError) ErrorCode() string { return string(e.Code) }

func (e *BusRequestError) RequestFailureCode() api.RequestFailureCode {
	return api.RequestFailureCodeOfBusRequest(e.Code)
}

func (e *BusRequestError) DelegationFailureCode() api.DelegationFailureCode {
	return api.DelegationFailureCodeOfBusRequest(e.Code)
}

// Status is never stated: a bus request's failure is a peer's, or this side's.
func (e *BusRequestError) Status() (int, bool) { return 0, false }

// SessionError is a failure that makes a session itself unusable, or that
// stops its client keeping what it holds (api.SessionErrorCodeKeepFailed). A
// request's own failure stays with its caller.
type SessionError struct {
	Code    api.SessionErrorCode
	Message string
	// KbID is the knowledge base the session was with.
	KbID string
}

var _ SessionSaid = (*SessionError)(nil)

func (*SessionError) sessionSaid() {}

func (e *SessionError) Error() string     { return e.Message }
func (e *SessionError) ErrorCode() string { return string(e.Code) }

// Status is never stated: a session's failure is the session's.
func (e *SessionError) Status() (int, bool) { return 0, false }

// SignInError is a sign-in at the issuer a knowledge base trusts, or a
// renewal there, that did not succeed. One that carries a status is the
// issuer's answer; one that carries none got no answer: a refusal and an
// outage are different events.
type SignInError struct {
	Code    api.SignInErrorCode
	Message string

	status    int
	hasStatus bool
}

var _ CodedError = (*SignInError)(nil)

func (e *SignInError) Error() string     { return e.Message }
func (e *SignInError) ErrorCode() string { return string(e.Code) }

// Status is the status the issuer answered; ok is false when it answered
// nothing.
func (e *SignInError) Status() (int, bool) { return e.status, e.hasStatus }

// NewSignInError is the issuer's answer, with the status it answered. One no
// issuer answered is a SignInError of its Code and Message alone.
func NewSignInError(code api.SignInErrorCode, message string, status int) *SignInError {
	return &SignInError{Code: code, Message: message, status: status, hasStatus: true}
}

// signInUnanswered is a sign-in step no issuer answered.
func signInUnanswered(code api.SignInErrorCode, message string) *SignInError {
	return &SignInError{Code: code, Message: message}
}

// IdentityUnverifiableError is a knowledge base whose identity a sign-in
// could not learn: it was not reached, or it answered that it cannot say what
// it is. Either way nothing is registered, and the sign-in stops there.
type IdentityUnverifiableError struct {
	Reason api.IdentityUnverifiableReason
	Detail string
}

var _ CodedError = (*IdentityUnverifiableError)(nil)

func (e *IdentityUnverifiableError) Error() string     { return e.Detail }
func (e *IdentityUnverifiableError) ErrorCode() string { return string(e.Reason) }

// Status is never stated: whether a knowledge base said who it is is not an
// HTTP status.
func (e *IdentityUnverifiableError) Status() (int, bool) { return 0, false }

// JobError is a job its follower saw end without completing: it failed for
// good, was cancelled, or said nothing for too long.
type JobError struct {
	Code    api.JobErrorCode
	Message string
	// JobID is the job, when its creation was answered: one that stalled
	// before that has none (the zero JobId).
	JobID api.JobId
	// FailureClass is the failure's class, for a job that failed and whose
	// failure has one: a caller tells "the provider would not answer"
	// (withheld) from "the job broke" (deterministic) by it, without reading
	// the message. A cancellation and a stall have none (nil).
	FailureClass *api.FailureClass
}

var _ DelegationFailure = (*JobError)(nil)

func (*JobError) delegationFailure() {}

func (e *JobError) Error() string     { return e.Message }
func (e *JobError) ErrorCode() string { return string(e.Code) }

func (e *JobError) DelegationFailureCode() api.DelegationFailureCode {
	return api.DelegationFailureCodeOfJob(e.Code)
}

// Status is never a server's: ok is false.
func (e *JobError) Status() (int, bool) { return 0, false }
