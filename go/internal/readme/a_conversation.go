package readme

import (
	"context"

	xynolog "github.com/xynolog/sdk/go"
	"github.com/xynolog/sdk/go/api"
)

// Converse keeps a question and a model's answer to it as the first two turns
// of a conversation, and what the model was given to answer it.
func Converse(ctx context.Context, client *xynolog.Client, conversation api.ConversationId, asked, answered api.TurnId, run api.RunId, question, answer []byte) error {
	// A conversation begins with its first turn.
	first := api.PutMessageRequest{Name: "Where does it begin?", File: api.ByteSourceOf(question), Format: "text/markdown"}
	if _, err := client.Yield.Message(ctx, conversation, asked, first).Wait(ctx); err != nil {
		return err
	}

	// What a model is given is recorded before the model is asked.
	given, err := client.Yield.GivenText(ctx, api.PutGivenTextRequest{
		MadeAs: api.GivenTextKindInstructions, File: api.ByteSourceOf([]byte("Answer in one sentence.")),
	}).Wait(ctx)
	if err != nil {
		return err
	}
	model := &[]api.Instrument{{Name: "gemma3:27b"}}
	if err := client.Conversation.StartRun(ctx, conversation, run, asked, asked, []api.ResourceId{given.ResourceId}, nil, model); err != nil {
		return err
	}

	// Its answer is a turn after the question, and ends the run.
	second := api.PutMessageRequest{
		Name: "In the hills", File: api.ByteSourceOf(answer), Format: "text/markdown",
		PriorTurnId: &asked, RunId: &run, Instrument: model,
	}
	_, err = client.Yield.Message(ctx, conversation, answered, second).Wait(ctx)
	return err
}
