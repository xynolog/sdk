// Package control is the launcher's control API
// (protocol/contract/LAUNCHER-CONTROL.md): JSON-RPC 2.0, one message per line,
// over the standard input and output of `xynolog control`. Every method and
// notification of protocol/specs/src/control/methods.json is a value of
// methods_gen.go, typed by package api's types of its schemas, and a row of
// Methods or Notifications. A request states api.ApiVersion, and one that
// failed carries api.ErrorData, read against ErrorDataSchema, whose code is an
// api.ControlErrorCode.
package control

import "github.com/xynolog/sdk/go/api"

// MethodRow is what a method of the control API states besides the types of
// its params and result: what a side that serves the API reads by name.
type MethodRow struct {
	// Name is the method as a request names it.
	Name string
	// Exclusive is whether a request of it waits for every other exclusive
	// request to end, and holds the others off until it does.
	Exclusive bool
	// Sends is the notifications a request of it may send besides progress,
	// which any may.
	Sends []string
	// ParamsSchema is the $id of the schema a request's params are read
	// against: a key of schematexts.ControlSchemas.
	ParamsSchema string
	// ResultSchema is the $id of the schema its result is read against.
	ResultSchema string
}

// Method is a method of the control API: a request whose params are P,
// answered with a result R.
type Method[P, R any] struct {
	MethodRow
}

// NotificationRow is what a notification of the control API states besides
// the type of its params.
type NotificationRow struct {
	// Name is the notification as its message names it.
	Name string
	// From is who sends it.
	From api.ControlSender
	// ParamsSchema is the $id of the schema its params are read against: a
	// key of schematexts.ControlSchemas.
	ParamsSchema string
}

// Notification is a notification of the control API, whose params are P.
type Notification[P any] struct {
	NotificationRow
}
