package registry

// A registry's sign-in through the issuer, by a page redirect: the pending
// sign-in is remembered in the registry's storage, and its completion lands
// on the entry for the knowledge base that answered.

import (
	"context"

	xynolog "github.com/xynolog/sdk/go"
	"github.com/xynolog/sdk/go/api"
)

// BeginSignIn begins a sign-in for a registry: it finds the issuer the target
// trusts, remembers the pending sign-in in the registry's storage, and gives
// the URL to send the person to.
func BeginSignIn(ctx context.Context, browser *XynologBrowser, issuer xynolog.Issuer, options api.BeginAuthorizationOptions) (string, error) {
	return xynolog.BeginAuthorization(ctx, issuer, options, browser.Storage())
}

// CompleteSignIn finishes a sign-in from the URL the issuer sent the person
// back to: it exchanges the code, asks the knowledge base who it is, and has
// the registry land the sign-in on the entry for the knowledge base that
// answered (XynologBrowser.SignedIn). The knowledge base is asked by a client
// that keeps clientTiming, over a transport that keeps the issuer's Timing.
// The failure is a *xynolog.SignInError when the grant failed, and a
// *xynolog.IdentityUnverifiableError when it succeeded and the knowledge base
// could not say who it is; then nothing is registered, and nothing is stored.
func CompleteSignIn(ctx context.Context, browser *XynologBrowser, issuer xynolog.Issuer, callbackURL string, clientTiming xynolog.ClientTiming) (api.SignInOutcome, error) {
	pending, tokens, err := xynolog.CompleteAuthorization(ctx, issuer, callbackURL, browser.Storage())
	if err != nil {
		return api.SignInOutcome{}, err
	}
	identity, err := xynolog.DescribeConnection(ctx, pending.Target, tokens.Access, issuer.HTTP, clientTiming, issuer.Timing, issuer.Random)
	if err != nil {
		return api.SignInOutcome{}, err
	}
	var endpoint api.KbEndpoint
	if err := endpoint.From(pending.Target); err != nil {
		// An endpoint read back from the pending record writes as it was read.
		panic(err)
	}
	signedIn := api.SignedIn{
		Endpoint:     endpoint,
		Description:  identity.Description,
		KbId:         pending.KbId,
		ExpectedDid:  pending.ExpectedDid,
		ExpectedName: pending.ExpectedName,
		Session: api.StoredSession{
			Access:             api.AccessToken(tokens.Access),
			Refresh:            tokens.Refresh,
			ClientId:           xynolog.BrowserClientID,
			TokenEndpoint:      pending.Issuer.Token,
			RevocationEndpoint: pending.Issuer.Revocation,
		},
	}
	return browser.SignedIn(signedIn)
}
