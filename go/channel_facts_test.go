package xynolog

// What the SDK says of each channel, against
// protocol/specs/src/bus/registry.json: bus.ChannelFacts holds what the
// registry states of every channel, how each is delivered and the stamps its
// payload's schema declares; each set of channels names those the registry
// does; and a channel's typed value is one Emit takes exactly where the
// registry lets anyone emit it (protocol/contract/RBAC.md § Who may emit a
// channel).

import (
	"context"
	"encoding/json"
	"reflect"
	"slices"
	"strings"
	"testing"

	"github.com/xynolog/sdk/go/api"
	"github.com/xynolog/sdk/go/bus"
	"github.com/xynolog/sdk/go/internal/protocolroot"
	"github.com/xynolog/sdk/go/protocoldata"
	"github.com/xynolog/sdk/go/schematexts"
)

// declares is a schema of a component's: what of it says which stamps a
// payload declares.
type declares struct {
	Ref        string                     `json:"$ref"`
	Properties map[string]json.RawMessage `json:"properties"`
	AllOf      []declares                 `json:"allOf"`
	AnyOf      []declares                 `json:"anyOf"`
	OneOf      []declares                 `json:"oneOf"`
}

// stamps is the stamps s declares: its properties whose names begin with `_`,
// and those of each schema it refers to or is composed of.
func (s declares) stamps(t *testing.T, definitions map[string]declares) []string {
	t.Helper()
	if s.Ref != "" {
		name := strings.TrimPrefix(s.Ref, "#/definitions/")
		named, found := definitions[name]
		if !found {
			t.Fatalf("%s names no definition", s.Ref)
		}
		return named.stamps(t, definitions)
	}
	var stamps []string
	for name := range s.Properties {
		if strings.HasPrefix(name, "_") {
			stamps = append(stamps, name)
		}
	}
	for _, part := range slices.Concat(s.AllOf, s.AnyOf, s.OneOf) {
		stamps = append(stamps, part.stamps(t, definitions)...)
	}
	slices.Sort(stamps)
	return slices.Compact(stamps)
}

// placed is the value whose list names channel, or nil where none does.
func placed[V ~string](channel string, lists map[V][]string) *V {
	for value, channels := range lists {
		if slices.Contains(channels, channel) {
			return &value
		}
	}
	return nil
}

// repliesOf is the result and the failure of every operation registry states.
func repliesOf(registry protocoldata.BusRegistry) []string {
	var replies []string
	for _, operation := range registry.Operations {
		replies = append(replies, operation.Result, operation.Failure)
	}
	return replies
}

// emitterOf is who registry lets emit channel: whom mayEmit names, the role
// that answers for a reply no role lists, and nobody for one that never leaves
// a process.
func emitterOf(t *testing.T, registry protocoldata.BusRegistry, channel string) bus.MayEmit {
	t.Helper()
	stated := registry.MayEmit
	switch {
	case slices.Contains(stated.Anyone, channel):
		return bus.MayEmitAnyone{}
	case slices.Contains(stated.Nobody, channel):
		return bus.MayEmitNobody{}
	}
	for _, listed := range stated.Roles {
		if slices.Contains(listed.Channels, channel) {
			return bus.MayEmitRole{Role: listed.Role}
		}
	}
	if slices.Contains(repliesOf(registry), channel) {
		return bus.MayEmitRole{Role: stated.Replies}
	}
	if !slices.Contains(registry.InProcess.Channels, channel) {
		t.Fatalf("mayEmit says nothing of %s", channel)
	}
	return bus.MayEmitNobody{}
}

// carriedBy is the name of the channel item states, what its payload is, what
// an emit on it is validated against, and the component a frame of it is read
// as, where it is one.
func carriedBy(item protocoldata.BusRegistryChannelsItem) (channel string, shape bus.ChannelShape, validate *string, component string) {
	switch {
	case item.Schema != nil:
		of := item.Schema
		return of.Channel, bus.ChannelShapeSchema{Component: of.Schema}, of.Validate, of.Schema
	case item.Envelope != nil:
		of := item.Envelope
		return of.Channel, bus.ChannelShapeEnvelope{Component: of.Schema}, of.Validate, ""
	case item.StoredEvent != nil:
		of := item.StoredEvent
		component = "StoredEventResponse"
		if of.Enriched != nil {
			component = "EnrichedResourceEvent"
		}
		stream := bus.RecordStream{Kind: bus.RecordStreamKind(of.Stream.Kind), NamedBy: of.Stream.NamedBy}
		return of.Channel, bus.ChannelShapeStoredEvent{Payload: of.Payload, Enriched: of.Enriched != nil, Stream: stream}, of.Validate, component
	case item.Void != nil:
		return item.Void.Channel, bus.ChannelShapeVoid{}, item.Void.Validate, ""
	default:
		return item.Empty.Channel, bus.ChannelShapeEmpty{}, item.Empty.Validate, ""
	}
}

func TestEachChannelsFactsAreTheRegistrys(t *testing.T) {
	registry := protocoldata.LoadBusRegistry(protocolroot.Root)
	var texts struct {
		Definitions map[string]declares `json:"definitions"`
	}
	if err := json.Unmarshal([]byte(schematexts.ServiceSchemas), &texts); err != nil {
		t.Fatal(err)
	}
	if len(bus.ChannelFacts) != len(registry.Channels) {
		t.Errorf("%d channels have facts, and the registry states %d", len(bus.ChannelFacts), len(registry.Channels))
	}
	replies := repliesOf(registry)
	stamped := false
	for _, item := range registry.Channels {
		channel, shape, validate, component := carriedBy(item)
		want := bus.Facts{
			Shape:    shape,
			Validate: validate,
			Kind: placed(channel, map[bus.ChannelKind][]string{
				bus.ChannelKindCommand: registry.Kind.Command,
				bus.ChannelKindEvent:   registry.Kind.Event,
			}),
			Audience: placed(channel, map[bus.ChannelAudience][]string{
				bus.ChannelAudienceEveryone: registry.Audience.Everyone,
				bus.ChannelAudienceScoped:   registry.Audience.Scoped,
				bus.ChannelAudienceDeclared: registry.Audience.Declared,
			}),
			Effect: placed(channel, map[bus.ChannelEffect][]string{
				bus.ChannelEffectWrites: registry.Effect.Writes,
				bus.ChannelEffectReads:  registry.Effect.Reads,
			}),
			InProcess:  slices.Contains(registry.InProcess.Channels, channel),
			MayEmit:    emitterOf(t, registry, channel),
			Instrument: slices.Contains(registry.Instrument.Takes, channel),
		}
		switch {
		case want.InProcess:
		case slices.Contains(replies, channel):
			want.Delivery = new(bus.ChannelDeliveryCorrelated)
		case item.StoredEvent != nil && slices.Contains(registry.Audience.Scoped, channel):
			want.Delivery = new(bus.ChannelDeliveryPositioned)
		default:
			want.Delivery = new(bus.ChannelDeliveryPassing)
		}
		if component != "" {
			want.Stamps = declares{Ref: component}.stamps(t, texts.Definitions)
		}
		stamped = stamped || slices.Contains(want.Stamps, registry.Stamps.Emitter)
		if facts, named := bus.ChannelFacts[bus.Channel(channel)]; !named || !reflect.DeepEqual(facts, want) {
			t.Errorf("%s has the facts %s, and the registry states %s", channel, factsText(t, facts), factsText(t, want))
		}
	}
	if !stamped {
		t.Error("no channel's payload declares who emitted it: no schema was read")
	}
}

// factsText is v as JSON, for a failure's words: it follows each pointer.
func factsText(t *testing.T, v any) string {
	t.Helper()
	text, err := json.Marshal(v)
	if err != nil {
		t.Fatal(err)
	}
	return string(text)
}

func TestEachSetOfChannelsIsTheRegistrysInTheOrderOfItsEventMap(t *testing.T) {
	registry := protocoldata.LoadBusRegistry(protocolroot.Root)
	var recorded []string
	for _, item := range registry.Channels {
		if item.StoredEvent != nil {
			recorded = append(recorded, item.StoredEvent.Channel)
		}
	}
	for _, set := range []struct {
		name    string
		listed  []bus.Channel
		members []string
	}{
		{"BridgedBroadcasts", bus.BridgedBroadcasts, registry.Audience.Everyone},
		{"BridgedChannels", bus.BridgedChannels, slices.Concat(repliesOf(registry), registry.Audience.Everyone)},
		{"ResourceScopedChannels", bus.ResourceScopedChannels, registry.Audience.Scoped},
		{"PersistedEventTypes", bus.PersistedEventTypes, recorded},
	} {
		if len(set.members) == 0 {
			t.Errorf("%s: the registry names no channel of it", set.name)
		}
		var want []bus.Channel
		for _, channel := range registry.ChannelOrder.EventMap {
			if slices.Contains(set.members, channel) {
				want = append(want, bus.Channel(channel))
			}
		}
		if !slices.Equal(set.listed, want) {
			t.Errorf("%s is %v, want %v", set.name, set.listed, want)
		}
	}
}

// Each of these takes any channel somebody may emit, and no other: a function
// is assigned here only where its parameters are these.
var (
	_ func(context.Context, *Wire, bus.Sendable[api.BeckonFocusEvent], api.BeckonFocusEvent, api.Envelope) (int, bool, error) = Emit[api.BeckonFocusEvent]
	_ func(context.Context, *links, bus.Sendable[api.BeckonFocusEvent], api.BeckonFocusEvent) (*int64, error)                 = drive[api.BeckonFocusEvent]
	_ func(*links, bus.Sendable[api.BeckonFocusEvent], api.BeckonFocusEvent) error                                            = report[api.BeckonFocusEvent]
	_ func(context.Context, *heldJob, bus.Sendable[api.BeckonFocusEvent], api.BeckonFocusEvent) error                         = say[api.BeckonFocusEvent]

	_ bus.Sendable[bus.Empty]        = bus.MarkArchive.Result()
	_ bus.Sendable[api.CommandError] = bus.MarkArchive.Failure()
)

func TestAChannelIsSentExactlyWhereSomebodyMayEmitIt(t *testing.T) {
	if len(channelReaders) != len(bus.ChannelFacts) {
		t.Errorf("%d channels have a typed value, and %d have facts", len(channelReaders), len(bus.ChannelFacts))
	}
	for _, reader := range channelReaders {
		// The facts say who, and are held to the registry above.
		emitter := bus.ChannelFacts[reader.channel].MayEmit
		if somebody := emitter != (bus.MayEmitNobody{}); reader.sendable != somebody {
			t.Errorf("%s may be emitted by %#v, and that Emit takes it is %v", reader.channel, emitter, reader.sendable)
		}
	}
}
