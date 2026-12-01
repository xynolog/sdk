package xynolog

// Auth: the gateway's view of who is signed in.

import (
	"context"

	"github.com/xynolog/sdk/go/api"
)

// authNamespace is the gateway's view of who is signed in.
type authNamespace struct {
	gateway GatewayOperations
}

// Me is who the gateway takes the client's token to be.
func (n *authNamespace) Me(ctx context.Context) (api.UserResponse, error) {
	return n.gateway.GetCurrentUser(ctx)
}

// MediaToken is a short-lived token a browser element can fetch a resource's
// bytes with.
func (n *authNamespace) MediaToken(ctx context.Context, resourceID api.ResourceId) (api.MediaTokenResponse, error) {
	return n.gateway.GetMediaToken(ctx, resourceID)
}

// ProtectedResourceMetadata is what the gateway says of itself as an OAuth
// protected resource: which issuers it trusts, among it.
func (n *authNamespace) ProtectedResourceMetadata(ctx context.Context) (api.ProtectedResourceMetadata, error) {
	return n.gateway.GetProtectedResourceMetadata(ctx)
}
