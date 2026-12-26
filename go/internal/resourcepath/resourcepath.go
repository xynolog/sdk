// Package resourcepath is where one of the gateway's routes is for what it
// names, a resource or a conversation, a turn or a run of one: the one way the
// SDK's transport and its test double both write it.
//
// An id is one segment of the path as it is: the rule each kind is held to
// admits nothing a path reads as its own.
package resourcepath

import (
	"strings"

	"github.com/xynolog/sdk/go/api"
)

// Of is path, a route's, for resource.
func Of(path string, resource api.ResourceId) string {
	return strings.Replace(path, "{id}", resource.String(), 1)
}

// OfConversation is path, a route's, for conversation.
func OfConversation(path string, conversation api.ConversationId) string {
	return strings.Replace(path, "{conversationId}", conversation.String(), 1)
}

// OfTurn is path, a route's, for turn of conversation.
func OfTurn(path string, conversation api.ConversationId, turn api.TurnId) string {
	return strings.Replace(OfConversation(path, conversation), "{turnId}", turn.String(), 1)
}

// OfRun is path, a route's, for run over conversation.
func OfRun(path string, conversation api.ConversationId, run api.RunId) string {
	return strings.Replace(OfConversation(path, conversation), "{runId}", run.String(), 1)
}
