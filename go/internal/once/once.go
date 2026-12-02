// Package once keeps net/http from sending a request again by itself. The
// SDK decides every resend, so a request reaches its server only as often as
// the SDK sends it: to the gateway (TRANSPORT-CONTRACT § Failures), to an
// issuer, and to a launcher's discovery document alike.
//
// net/http sends a request again when a connection it reused closes before
// any answer, if the request is a GET, HEAD, OPTIONS or TRACE or carries an
// Idempotency-Key, and has no body or can make its body again (GetBody).
package once

import (
	"io"
	"net/http"
)

// Request keeps made from being sent again: it cannot make its body again,
// and one with no body has an empty one, which net/http sends a GET with as
// none. net/http then follows no 307 or 308 for it, so Request suits one
// whose answer is never a redirect to follow.
func Request(made *http.Request) {
	made.GetBody = nil
	if made.Body == nil {
		made.Body = emptyBody{}
	}
}

// Client is given, sharing its connections, its redirect policy and its
// cookies, sending each request it is asked as Request would. It follows a
// redirect as given does: what net/http decides a redirect by is the request
// asked, which stays as it was made, and what it decides a resend by is each
// sending, which Request has made.
func Client(given *http.Client) *http.Client {
	sending := *given
	sending.Transport = sendingOnce{given.Transport}
	return &sending
}

// sendingOnce sends each request its client asks through inner, as Request
// would; through http.DefaultTransport where inner is nil, as net/http does.
type sendingOnce struct{ inner http.RoundTripper }

func (s sendingOnce) RoundTrip(asked *http.Request) (*http.Response, error) {
	sent := asked.Clone(asked.Context())
	Request(sent)
	if s.inner == nil {
		return http.DefaultTransport.RoundTrip(sent)
	}
	return s.inner.RoundTrip(sent)
}

// emptyBody is a body with nothing in it, which net/http cannot make again.
type emptyBody struct{}

func (emptyBody) Read([]byte) (int, error) { return 0, io.EOF }

func (emptyBody) Close() error { return nil }
