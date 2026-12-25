package xynolog_test

// Adding to the vocabulary, against a gateway that says what each request
// changed. What each method sends is held by the surface test.

import (
	"context"
	"encoding/json"
	"errors"
	"slices"
	"testing"

	xynolog "github.com/xynolog/sdk/go"
	"github.com/xynolog/sdk/go/api"
	"github.com/xynolog/sdk/go/bus"
	"github.com/xynolog/sdk/go/xynologtest"
)

var (
	addType   = bus.FrameAddEntityType.Request().Channel()
	addSchema = bus.FrameAddTagSchema.Request().Channel()
)

// vocabularySays is a client whose gateway says, of as many requests, whether
// each changed the vocabulary.
func vocabularySays(t *testing.T, operation bus.Channel, changed ...bool) (*xynolog.Client, *xynologtest.FaultyTransport) {
	t.Helper()
	transport := xynologtest.NewFaultyTransport(xynologtest.FaultyConfig{Channels: bus.BridgedChannels})
	for _, each := range changed {
		said, err := json.Marshal(api.FrameAddOkResponse{Changed: each})
		if err != nil {
			t.Fatal(err)
		}
		transport.QueueReply(operation, said)
	}
	return worldOver(t, transport, xynolog.DefaultClientTiming())
}

// typesAsked is the entity types asked for, in order.
func typesAsked(t *testing.T, transport *xynologtest.FaultyTransport) []string {
	t.Helper()
	var asked []string
	for _, entry := range transport.RequestLog() {
		var command api.FrameAddEntityTypeCommand
		if err := json.Unmarshal(entry.Payload, &command); err != nil {
			t.Fatal(err)
		}
		asked = append(asked, command.Tag)
	}
	return asked
}

func TestAddingAnEntityTypeGivesWhetherTheVocabularyChanged(t *testing.T) {
	client, _ := vocabularySays(t, addType, true, false)
	for _, want := range []bool{true, false} {
		if changed, err := client.Frame.AddEntityType(context.Background(), "Person", nil); err != nil || changed != want {
			t.Errorf("gave %v, %v, want %v", changed, err, want)
		}
	}
}

func TestAddingATagSchemaGivesWhetherTheVocabularyChanged(t *testing.T) {
	client, _ := vocabularySays(t, addSchema, true, false)
	schema := api.TagSchema{Id: "toulmin", Name: "Toulmin", Description: "The parts of an argument", Domain: "general", Tags: []api.TagCategory{}}
	for _, want := range []bool{true, false} {
		if changed, err := client.Frame.AddTagSchema(context.Background(), schema, nil); err != nil || changed != want {
			t.Errorf("gave %v, %v, want %v", changed, err, want)
		}
	}
}

func TestAddingSeveralEntityTypesGivesThoseThatWereNewInTheOrderGiven(t *testing.T) {
	client, transport := vocabularySays(t, addType, true, false, true, false)
	given := []string{"Place", "Person", "Event", "Place"}
	added, err := client.Frame.AddEntityTypes(context.Background(), given, nil)
	if want := []string{"Place", "Event"}; err != nil || !slices.Equal(added, want) {
		t.Errorf("gave %v, %v, want %v", added, err, want)
	}
	if asked := typesAsked(t, transport); !slices.Equal(asked, given) {
		t.Errorf("asked for %v, want %v", asked, given)
	}
}

func TestAddingSeveralEntityTypesEndsAtTheFirstThatFails(t *testing.T) {
	client, transport := vocabularySays(t, addType, true, true)
	transport.RefuseWhen(func(_ bus.Channel, payload json.RawMessage) json.RawMessage {
		var command api.FrameAddEntityTypeCommand
		if err := json.Unmarshal(payload, &command); err != nil || command.Tag != "Person" {
			return nil
		}
		return json.RawMessage(`{"message":"the vocabulary is closed"}`)
	})
	added, err := client.Frame.AddEntityTypes(context.Background(), []string{"Place", "Person", "Event"}, nil)
	var refused *xynolog.BusRequestError
	if !errors.As(err, &refused) {
		t.Errorf("failed with %v, want the gateway's refusal", err)
	}
	if want := []string{"Place"}; !slices.Equal(added, want) {
		t.Errorf("gave %v beside its error, want %v", added, want)
	}
	if asked, want := typesAsked(t, transport), []string{"Place", "Person"}; !slices.Equal(asked, want) {
		t.Errorf("asked for %v, want %v", asked, want)
	}
}
