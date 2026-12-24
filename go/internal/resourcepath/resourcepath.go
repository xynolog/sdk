// Package resourcepath is where one of the gateway's routes is for one
// resource: the one way the SDK's transport and its test double both write it.
package resourcepath

import (
	"strings"

	"github.com/xynolog/sdk/go/api"
)

// Of is path, a route's, for resource. Its id is one segment of the path as it
// is: the rule a ResourceId is held to admits nothing a path reads as its own.
func Of(path string, resource api.ResourceId) string {
	return strings.Replace(path, "{id}", resource.String(), 1)
}
