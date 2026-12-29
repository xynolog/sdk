package xynolog

// The end of an attempt, said until it is answered (WORKER-CONTRACT L5, L6).

import (
	"context"
	"reflect"
	"sync"
	"time"

	"go.opentelemetry.io/otel/trace"

	"github.com/xynolog/sdk/go/api"
	"github.com/xynolog/sdk/go/bus"
	"github.com/xynolog/sdk/go/internal/required"
)

// jobError is text as a job's error, cut to the longest its schema allows.
func jobError(text string) api.JobError {
	if longest, bounded := required.LongestText(reflect.TypeFor[api.JobError]()); bounded {
		if characters := []rune(text); len(characters) > longest {
			text = string(characters[:longest])
		}
	}
	return api.JobError(text)
}

// follows is whether a request that failed with failure's code is made again.
func follows(failure RequestFailure) bool {
	code := failure.RequestFailureCode()
	return RetryRuleFollow.Retryable(RetryFacts{Code: &code})
}

// isCode is whether failure is a bus request's, of code.
func isCode(failure RequestFailure, code api.BusRequestErrorCode) bool {
	return failure.RequestFailureCode() == api.RequestFailureCodeOfBusRequest(code)
}

// claimRefusalOf is what a worker's code is told of a request that failed. A
// failure that no peer stated, of a reply that cannot be read among them, has
// no code.
func claimRefusalOf(failure RequestFailure) *api.ClaimRefusal {
	if refused, ok := failure.(*BusRequestError); ok {
		return &api.ClaimRefusal{Code: new(refused.Code), Message: refused.Message}
	}
	return &api.ClaimRefusal{Message: failure.Error()}
}

// jobEnd is how an attempt ended, as it is said. What is said is kept, so that
// a worker's next client says it on from there.
type jobEnd struct {
	jobID   api.JobId
	attempt api.JobAttempt
	// completes is whether it was ended as done.
	completes bool
	// span is the span it is said in: every sending of it is made there.
	span trace.SpanContext

	mu      sync.Mutex
	command api.JobSettleCommand
	// failed is the error the attempt ended with; empty for one that ended
	// with none.
	failed api.JobError
	// refused is why what was said first is not said any more: the queue
	// refused it.
	refused RequestFailure
}

// endOf is the end command says, in span. A command holding a union that is
// none of its members is refused.
func endOf(command api.JobSettleCommandMember, span trace.SpanContext) (*jobEnd, error) {
	end := &jobEnd{span: span}
	switch said := command.(type) {
	case api.CompletedJobSettleCommand:
		end.jobID, end.attempt, end.completes = said.JobId, said.Attempt, true
	case api.FailedJobSettleCommand:
		end.jobID, end.attempt, end.failed = said.JobId, said.Attempt, said.Error
	case api.ReleasedJobSettleCommand:
		end.jobID, end.attempt = said.JobId, said.Attempt
	}
	if err := end.command.From(command); err != nil {
		return nil, transportErrorWithoutResponse("the end of an attempt that does not encode: "+err.Error(), api.TransportErrorCodeError)
	}
	return end, nil
}

// endWaits is how long one saying of an end waits for its answer, and how long
// after one that failed the end is said again.
type endWaits struct {
	answer time.Duration
	again  time.Duration
}

// ended is what became of an end: what the queue answered, or why it refused
// what was said first.
type ended struct {
	reply   api.JobReply
	refused RequestFailure
}

// say says it over l until it is answered. False when it was not answered and
// is said here no more: ctx is done, the client closed, or its worker is
// stopping, which says each thing once more and no longer.
//
// An attempt of a job the queue does not have is over, and so is one whose end
// was refused twice.
func (e *jobEnd) say(ctx context.Context, l *links, waits endWaits, stopping <-chan struct{}) (ended, bool) {
	ctx = trace.ContextWithSpanContext(ctx, e.span)
	for {
		answer, err := e.sayOnce(ctx, l, waits.answer)
		if err == nil {
			e.mu.Lock()
			defer e.mu.Unlock()
			return ended{reply: answer, refused: e.refused}, true
		}
		failure, abandoned := requestFailed(ctx, err)
		if abandoned || isCode(failure, api.BusRequestErrorCodeClosed) {
			return ended{}, false
		}
		if follows(failure) {
			select {
			case <-stopping:
				return ended{}, false
			default:
			}
			select {
			case <-ctx.Done():
				return ended{}, false
			case <-stopping:
				// One who asks for a stop has it said once more, at once.
			case <-time.After(waits.again):
			}
			continue
		}
		if refusal := e.refusedAs(failure); refusal != nil {
			return ended{refused: refusal}, true
		}
	}
}

func (e *jobEnd) sayOnce(ctx context.Context, l *links, within time.Duration) (api.JobReply, error) {
	e.mu.Lock()
	command := e.command
	e.mu.Unlock()
	object, unwritten := payloadOf(command)
	if unwritten != nil {
		return api.JobReply{}, unwritten
	}
	answer, err := requestWithin(ctx, l.transport, bus.JobSettle, object, within, nil)
	return answer.Response, err
}

// refusedAs is what the end comes to where the queue refused what was said of
// it as failure: the first refusal, where that was the second or the queue has
// no such job; and otherwise nil, and the attempt is said once more, as failed
// with an error alone: its own where it had one, and otherwise the refusal's
// words.
func (e *jobEnd) refusedAs(failure RequestFailure) RequestFailure {
	e.mu.Lock()
	defer e.mu.Unlock()
	if e.refused != nil {
		return e.refused
	}
	if isCode(failure, api.BusRequestErrorCodeNotFound) {
		return failure
	}
	if e.failed == "" {
		e.failed = jobError(failure.Error())
	}
	failed := api.FailedJobSettleCommand{JobId: e.jobID, Attempt: e.attempt, Error: e.failed}
	if err := e.command.From(failed); err != nil {
		// Texts and a number, which always encode.
		panic("a failed end that does not encode: " + err.Error())
	}
	e.refused = failure
	return nil
}
