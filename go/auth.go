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

// MediaUrl is an address that opens one file of a resource by itself, the one
// that has checksum, for what is given an address and nothing else: an image, a
// media player, a download link.
func (n *authNamespace) MediaUrl(ctx context.Context, resourceID api.ResourceId, checksum string) (api.MediaUrl, error) {
	return n.gateway.GetMediaUrl(ctx, resourceID, checksum)
}

// ProtectedResourceMetadata is what the gateway says of itself as an OAuth
// protected resource: which issuers it trusts, among it.
func (n *authNamespace) ProtectedResourceMetadata(ctx context.Context) (api.ProtectedResourceMetadata, error) {
	return n.gateway.GetProtectedResourceMetadata(ctx)
}
