package xynologtest

// A xynolog.GatewayOperations for tests that answers only what it was told
// to.
//
// An operation nobody scripted is refused, naming it: a double that answered
// it with a value of its own making would hand its caller a success nobody
// decided on. Every call is recorded, answered or not.

import (
	"context"
	"fmt"
	"slices"
	"sync"

	xynolog "github.com/xynolog/sdk/go"
	"github.com/xynolog/sdk/go/api"
)

// GatewayCall is one call of the gateway's own operations: its operation, as
// the surface table names it (getCurrentUser, getMediaUrl,
// getProtectedResourceMetadata, healthCheck, getStatus), and, of getMediaUrl,
// the resource it was called for and the checksum of its file.
type GatewayCall struct {
	Operation string
	Resource  api.ResourceId
	Checksum  string
}

// StubGateway is a gateway that answers only what it was told to (see the
// file's documentation). Its zero value has been told nothing.
type StubGateway struct {
	mu                        sync.Mutex
	currentUser               *api.UserResponse
	mediaUrl                  *api.MediaUrl
	protectedResourceMetadata *api.ProtectedResourceMetadata
	health                    *api.HealthResponse
	status                    *api.StatusResponse
	calls                     []GatewayCall
}

var _ xynolog.GatewayOperations = (*StubGateway)(nil)

// ── What a test says ────────────────────────────────────────────────────

// CurrentUser is what GetCurrentUser answers.
func (g *StubGateway) CurrentUser(answer api.UserResponse) {
	g.script(func() { g.currentUser = &answer })
}

// MediaUrl is what GetMediaUrl answers, of any file of any resource.
func (g *StubGateway) MediaUrl(answer api.MediaUrl) {
	g.script(func() { g.mediaUrl = &answer })
}

// ProtectedResourceMetadata is what GetProtectedResourceMetadata answers.
func (g *StubGateway) ProtectedResourceMetadata(answer api.ProtectedResourceMetadata) {
	g.script(func() { g.protectedResourceMetadata = &answer })
}

// Health is what HealthCheck answers.
func (g *StubGateway) Health(answer api.HealthResponse) { g.script(func() { g.health = &answer }) }

// Status is what GetStatus answers.
func (g *StubGateway) Status(answer api.StatusResponse) { g.script(func() { g.status = &answer }) }

func (g *StubGateway) script(say func()) {
	g.mu.Lock()
	defer g.mu.Unlock()
	say()
}

// Calls is every operation called, in order.
func (g *StubGateway) Calls() []GatewayCall {
	g.mu.Lock()
	defer g.mu.Unlock()
	return slices.Clone(g.calls)
}

// answered records a call and gives what was scripted for it, refusing one
// nobody scripted.
func answered[T any](g *StubGateway, call GatewayCall, scripted func() *T) (T, error) {
	g.mu.Lock()
	defer g.mu.Unlock()
	g.calls = append(g.calls, call)
	answer := scripted()
	if answer == nil {
		var none T
		return none, &xynolog.TransportError{Code: api.TransportErrorCodeError, Message: fmt.Sprintf("StubGateway: not scripted: %s", call.Operation)}
	}
	return *answer, nil
}

// ── The gateway's own operations ────────────────────────────────────────

func (g *StubGateway) GetCurrentUser(context.Context) (api.UserResponse, error) {
	return answered(g, GatewayCall{Operation: "getCurrentUser"}, func() *api.UserResponse { return g.currentUser })
}

func (g *StubGateway) GetMediaUrl(_ context.Context, resource api.ResourceId, checksum string) (api.MediaUrl, error) {
	return answered(g, GatewayCall{Operation: "getMediaUrl", Resource: resource, Checksum: checksum}, func() *api.MediaUrl { return g.mediaUrl })
}

func (g *StubGateway) GetProtectedResourceMetadata(context.Context) (api.ProtectedResourceMetadata, error) {
	return answered(g, GatewayCall{Operation: "getProtectedResourceMetadata"}, func() *api.ProtectedResourceMetadata { return g.protectedResourceMetadata })
}

func (g *StubGateway) HealthCheck(context.Context) (api.HealthResponse, bool, error) {
	report, err := answered(g, GatewayCall{Operation: "healthCheck"}, func() *api.HealthResponse { return g.health })
	return report, err == nil, err
}

func (g *StubGateway) GetStatus(context.Context) (api.StatusResponse, error) {
	return answered(g, GatewayCall{Operation: "getStatus"}, func() *api.StatusResponse { return g.status })
}
