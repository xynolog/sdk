package xynolog

// Conversation: what is recorded of a model run over a conversation. Each
// write is confirmed: it returns when the knowledge base says it is recorded,
// and fails with the failure it answered. A run's answer is no write of these:
// it is the turn that names the run, which Yield.Message or Yield.Turn adds. A
// write's instrument, what its caller did it with, is sent as it is given, and
// nil is none stated.

import (
	"context"

	"github.com/xynolog/sdk/go/api"
	"github.com/xynolog/sdk/go/bus"
)

// conversationNamespace is what is recorded of a model run over a
// conversation.
type conversationNamespace struct {
	links *links
}

// StartRun records, before a model is asked, what it is given to answer the
// turn answersTurnID: each text it is given beside the conversation, in the
// order it is given them, and the messages from shownFromTurnID, the oldest
// it is shown, to that turn. callsShownFromTurnID is the oldest turn from
// which on it is also shown the tool calls of the runs that made them, nil
// when it is shown none.
func (n *conversationNamespace) StartRun(ctx context.Context, conversationID api.ConversationId, runID api.RunId, answersTurnID, shownFromTurnID api.TurnId, givenResourceIDs []api.ResourceId, callsShownFromTurnID *api.TurnId, instrument *[]api.Instrument) error {
	_, err := Request(ctx, n.links.wire, bus.ConversationStartRun, api.ConversationStartRunCommand{
		ConversationId: conversationID, RunId: runID, AnswersTurnId: answersTurnID, ShownFromTurnId: shownFromTurnID,
		GivenResourceIds: givenResourceIDs, CallsShownFromTurnId: callsShownFromTurnID, Instrument: instrument,
	})
	return err
}

// CallTools records the calls a model made at once, in the order it made
// them, before any of them is run: one whose recording is refused is not to
// be made. said is what the model said beside them, nil when it said nothing.
func (n *conversationNamespace) CallTools(ctx context.Context, conversationID api.ConversationId, runID api.RunId, calls []api.ToolCall, said *string, instrument *[]api.Instrument) error {
	_, err := Request(ctx, n.links.wire, bus.ConversationCallTools, api.ConversationCallToolsCommand{
		ConversationId: conversationID, RunId: runID, Calls: calls, Said: said, Instrument: instrument,
	})
	return err
}

// ReturnTool records what came of one tool call, and what the model is told
// of it, word for word.
func (n *conversationNamespace) ReturnTool(ctx context.Context, conversationID api.ConversationId, runID api.RunId, callID api.CallId, outcome api.ToolCallOutcome, told string, instrument *[]api.Instrument) error {
	_, err := Request(ctx, n.links.wire, bus.ConversationReturnTool, api.ConversationReturnToolCommand{
		ConversationId: conversationID, RunId: runID, CallId: callID, Outcome: outcome, Told: told, Instrument: instrument,
	})
	return err
}

// EndRun records that a run ended with no answer. reason is why, in words, nil
// when there is nothing to say.
func (n *conversationNamespace) EndRun(ctx context.Context, conversationID api.ConversationId, runID api.RunId, outcome api.RunEnd, reason *string, instrument *[]api.Instrument) error {
	_, err := Request(ctx, n.links.wire, bus.ConversationEndRun, api.ConversationEndRunCommand{
		ConversationId: conversationID, RunId: runID, Outcome: outcome, Reason: reason, Instrument: instrument,
	})
	return err
}
