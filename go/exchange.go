package xynolog

// A plain request to the gateway and its answer, as the content transport and
// the gateway's own operations make them: the transport's token, its retry
// rule and its error stream, so a request here is refused, renewed and
// reported as any other.

import (
	"bytes"
	"context"
	"encoding/json"
	"errors"
	"fmt"
	"io"
	"net/http"
	"reflect"
	"sync/atomic"
	"time"

	"github.com/xynolog/sdk/go/api"
	"github.com/xynolog/sdk/go/internal/once"
	"github.com/xynolog/sdk/go/internal/opening"
	"github.com/xynolog/sdk/go/internal/required"
	"github.com/xynolog/sdk/go/internal/timing"
)

// request is what one request is made of.
type request struct {
	method string
	path   string
	// authenticated is whether the request carries the client's token.
	authenticated bool
	// body opens the request's body afresh for each attempt, with its length,
	// or -1 where that is not known; nil for none. The attempt closes it. A
	// body one of whose sources, an upload's, fails ends the request,
	// unretried.
	body        func() (io.ReadCloser, int64, *opening.Failure)
	contentType string
	// accept is the media type the request asks for; empty for one that asks
	// for none.
	accept string
	// idempotencyKey is the Idempotency-Key every attempt carries, made once
	// for a request whose route takes one; empty for any other.
	idempotencyKey string
	// deadline bounds the wait for the answer to begin; zero waits for as
	// long as it takes, as an upload does.
	deadline time.Duration
	// everyAnswerFinal is whether each answer, whatever its status, is the
	// gateway's word, as each answer to a session's ask of who its token is
	// is: the request is made again only when it got no answer.
	everyAnswerFinal bool
}

// answered is a response whose answer has begun, and what lets its body be
// read with no deadline on it any longer. done releases what the request
// holds once the body has been read.
type answered struct {
	response *http.Response
	done     func()
}

// unanswered is a request the gateway did not answer by its deadline.
func unanswered(method, path string, deadline time.Duration) *TransportError {
	return transportErrorWithoutResponse(fmt.Sprintf("%s %s got no answer within %s", method, path, deadline), api.TransportErrorCodeUnavailable)
}

// refusedWith is a refusal of the gateway's: the failure it is, and its body.
type refusedWith struct {
	failure *TransportError
	said    []byte
}

// exchange is the answer exchanged gets, a refusal among its failures, reported
// as they are.
func (s *transportShared) exchange(ctx context.Context, spec request) (answered, error) {
	got, refused, err := s.exchanged(ctx, spec)
	if refused != nil {
		return answered{}, s.failures.Report(refused.failure)
	}
	return got, err
}

// exchanged is one request and what the gateway answered it with: its answer,
// or its refusal. A request whose credential is
// refused is sent again once, at once, with a renewed token that is not the
// one refused, on any method; it is never retried. Any other request is made
// a second time when that is worth it and safe (RetryRuleTransport): a status
// that promises recovery, or no answer at all, on a method that cannot cause a
// second effect or a request that carries an Idempotency-Key, with the same
// key and a body made afresh; a request whose every answer is final is made
// again only for want of an answer. A request that got no answer is reported on
// the error stream as it is returned; a request its caller abandoned reports
// nothing. A refusal is not reported: some are answers, and the caller reports
// one that is none.
//
// An attempt whose answer has not begun by the deadline fails as one that got
// no answer, and is not made again: the gateway has the request, and may yet
// act on it.
func (s *transportShared) exchanged(ctx context.Context, spec request) (answered, *refusedWith, error) {
	unavailable := http.StatusServiceUnavailable
	keyed := spec.idempotencyKey != ""
	repeatable := RetryRuleTransport.Retryable(RetryFacts{Status: &unavailable, Method: &spec.method, Keyed: keyed})
	token := s.token.Value()
	retried, renewed := false, false
	for {
		attempt, cancel := context.WithCancel(ctx)
		var timedOut atomic.Bool
		var timer *time.Timer
		if spec.deadline > 0 {
			timer = time.AfterFunc(spec.deadline, func() {
				timedOut.Store(true)
				cancel()
			})
		}
		var body io.ReadCloser
		var length int64
		if spec.body != nil {
			var failed *opening.Failure
			if body, length, failed = spec.body(); failed != nil {
				cancel()
				return answered{}, nil, s.failures.Report(UploadSourceFailed(spec.method, spec.path, failed))
			}
		}
		made, err := http.NewRequestWithContext(attempt, spec.method, s.baseURL+spec.path, body)
		if err != nil {
			if body != nil {
				body.Close()
			}
			cancel()
			return answered{}, nil, s.failures.Report(transportErrorWithoutResponse(fmt.Sprintf("%s %s cannot be asked: %v", spec.method, spec.path, err), api.TransportErrorCodeError))
		}
		if spec.body != nil {
			made.ContentLength = length
		}
		if spec.contentType != "" {
			made.Header.Set("Content-Type", spec.contentType)
		}
		if spec.accept != "" {
			made.Header.Set("Accept", spec.accept)
		}
		if spec.idempotencyKey != "" {
			made.Header.Set(RequestHeaderIdempotencyKey, spec.idempotencyKey)
		}
		if spec.authenticated && token != "" {
			made.Header.Set("Authorization", "Bearer "+token)
		}
		carryTrace(ctx, made.Header)
		once.Request(made)
		response, err := s.http.Do(made)
		// The answer has begun, or there is none: the deadline is spent either
		// way, and must not cut a body being read.
		if timer != nil && !timer.Stop() && err == nil {
			// The deadline fired as the answer began; the context is
			// cancelled, so the answer cannot be read.
			response.Body.Close()
			err = context.DeadlineExceeded
		}
		if err != nil {
			cancel()
			var failed *opening.Failure
			switch {
			case ctx.Err() != nil:
				return answered{}, nil, ctx.Err()
			case errors.As(err, &failed):
				return answered{}, nil, s.failures.Report(UploadSourceFailed(spec.method, spec.path, failed))
			case timedOut.Load():
				return answered{}, nil, s.failures.Report(unanswered(spec.method, spec.path, spec.deadline))
			case !retried && repeatable:
				retried = true
				if !pause(ctx, timing.RequestRetryPause) {
					return answered{}, nil, ctx.Err()
				}
				continue
			}
			return answered{}, nil, s.failures.Report(transportErrorWithoutResponse(fmt.Sprintf("%s %s got no answer: %v", spec.method, spec.path, err), api.TransportErrorCodeUnavailable))
		}
		if response.StatusCode >= 200 && response.StatusCode <= 299 {
			return answered{response: response, done: func() { response.Body.Close(); cancel() }}, nil, nil
		}
		// A refusal's body is read within the deadline too: one not read by
		// then is a refusal that says nothing.
		if spec.deadline > 0 {
			timer = time.AfterFunc(spec.deadline, cancel)
		}
		said, err := io.ReadAll(io.LimitReader(response.Body, 1<<16))
		if timer != nil {
			timer.Stop()
		}
		if err != nil {
			said = nil
		}
		response.Body.Close()
		cancel()
		wait, hasWait := RetryAfter(response.Header.Get(ResponseHeaderRetryAfter))
		refused := refusal(refusalMessage(response, said), response.StatusCode, wait, hasWait, said)
		if refused.Code == api.TransportErrorCodeUnauthorized {
			if !renewed {
				if fresh, ok := s.renewal(ctx, token); ok {
					token, renewed = fresh, true
					continue
				}
			}
		} else if status := response.StatusCode; !retried && !spec.everyAnswerFinal && RetryRuleTransport.Retryable(RetryFacts{Status: &status, Method: &spec.method, Keyed: keyed}) {
			retried = true
			if !pause(ctx, max(timing.RequestRetryPause, wait)) {
				return answered{}, nil, ctx.Err()
			}
			continue
		}
		if ctx.Err() != nil {
			return answered{}, nil, ctx.Err()
		}
		return answered{}, &refusedWith{failure: refused, said: said}, nil
	}
}

// refusalMessage is what a refusal says: the gateway's words, or its status
// and its reason, worded as the TypeScript transport words it.
func refusalMessage(response *http.Response, said []byte) string {
	if refused, ok := required.ReadAs[api.ErrorResponse](said); ok {
		return refused.Error
	}
	return fmt.Sprintf("HTTP %d: %s", response.StatusCode, http.StatusText(response.StatusCode))
}

// pause waits for wait; false when ctx is done first.
func pause(ctx context.Context, wait time.Duration) bool {
	timer := time.NewTimer(wait)
	defer timer.Stop()
	select {
	case <-ctx.Done():
		return false
	case <-timer.C:
		return true
	}
}

// answer is exchange, its answer read as the JSON the operation answers, the
// reading bounded by the same deadline. An answer that is not that JSON, or
// lacks a member its schema requires, is refused.
func answer[T any](ctx context.Context, s *transportShared, spec request) (T, error) {
	var out T
	got, err := s.exchange(ctx, spec)
	if err != nil {
		return out, err
	}
	defer got.done()
	var read io.Reader = got.response.Body
	if spec.deadline > 0 {
		reading, cancel := context.WithTimeout(ctx, spec.deadline)
		defer cancel()
		read = readerWithContext(reading, got.response.Body)
	}
	raw, err := io.ReadAll(read)
	if err != nil {
		if ctx.Err() != nil {
			return out, ctx.Err()
		}
		return out, s.failures.Report(unanswered(spec.method, spec.path, spec.deadline))
	}
	notItsBody := func(fault api.Fault) error {
		failure := &TransportError{Code: api.TransportErrorCodeError, Message: fmt.Sprintf("%s %s answered what is not its declared body: %s", spec.method, spec.path, fault), status: got.response.StatusCode, hasStatus: true}
		return s.failures.Report(failure)
	}
	if required.NotJSON(raw) != nil {
		return out, notItsBody(required.Undecoded)
	}
	body, fault, faulty := required.Read(raw, reflect.TypeFor[T]())
	if faulty {
		return out, notItsBody(fault)
	}
	if json.Unmarshal(body, &out) != nil {
		return out, notItsBody(required.Undecoded)
	}
	return out, nil
}

// readerWithContext reads r until ctx is done, then fails.
func readerWithContext(ctx context.Context, r io.ReadCloser) io.Reader {
	return &contextReader{ctx: ctx, r: r}
}

type contextReader struct {
	ctx context.Context
	r   io.ReadCloser
}

func (c *contextReader) Read(p []byte) (int, error) {
	if err := c.ctx.Err(); err != nil {
		return 0, err
	}
	stop := context.AfterFunc(c.ctx, func() { c.r.Close() })
	defer stop()
	n, err := c.r.Read(p)
	if err != nil && c.ctx.Err() != nil {
		return n, errors.Join(err, c.ctx.Err())
	}
	return n, err
}

// jsonBody is a body that is v, written as JSON.
func jsonBody(v any) (func() (io.ReadCloser, int64, *opening.Failure), error) {
	encoded, err := WireJSON(v)
	if err != nil {
		return nil, err
	}
	return func() (io.ReadCloser, int64, *opening.Failure) {
		return io.NopCloser(bytes.NewReader(encoded)), int64(len(encoded)), nil
	}, nil
}
