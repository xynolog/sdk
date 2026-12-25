package xynolog

// Frame: the knowledge base's vocabulary. Each write is confirmed: it returns
// when the knowledge base says it is recorded, and fails with the failure it
// answered. Its instrument, what its caller did it with, is sent as it is
// given, and nil is none stated.

import (
	"context"

	"github.com/xynolog/sdk/go/api"
	"github.com/xynolog/sdk/go/bus"
)

// frameNamespace is the vocabulary: what kinds of things exist.
type frameNamespace struct {
	links *links
}

// AddEntityType adds one entity type, and says whether the vocabulary changed:
// not by one that was there.
func (n *frameNamespace) AddEntityType(ctx context.Context, entityType string, instrument *[]api.Instrument) (bool, error) {
	added, err := Request(ctx, n.links.wire, bus.FrameAddEntityType, api.FrameAddEntityTypeCommand{Tag: entityType, Instrument: instrument})
	return added.Response.Changed, err
}

// AddEntityTypes adds several, one request each, in order, each with the same
// instrument, and gives those that were new. The first that fails ends it, and
// those that were new until then are given with its error.
func (n *frameNamespace) AddEntityTypes(ctx context.Context, entityTypes []string, instrument *[]api.Instrument) ([]string, error) {
	added := []string{}
	for _, entityType := range entityTypes {
		changed, err := n.AddEntityType(ctx, entityType, instrument)
		if err != nil {
			return added, err
		}
		if changed {
			added = append(added, entityType)
		}
	}
	return added, nil
}

// AddTagSchema adds a tag schema, and says whether the vocabulary changed: not
// by one equal to the one under its id. One that differs replaces it.
func (n *frameNamespace) AddTagSchema(ctx context.Context, schema api.TagSchema, instrument *[]api.Instrument) (bool, error) {
	added, err := Request(ctx, n.links.wire, bus.FrameAddTagSchema, api.FrameAddTagSchemaCommand{Schema: schema, Instrument: instrument})
	return added.Response.Changed, err
}
