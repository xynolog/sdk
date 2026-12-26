// Code generated from protocol/specs/src/identifiers/kinds.json and each kind's schema — DO NOT EDIT.
//
// Regenerate: make generate (codegen/lib/identifiers/go.ml)
// The TypeScript, Python and Rust kinds are generated from the same table.

package api

import "regexp"

// A resource's id: a name, never the resource's URI or a path. 1 to 128 of
// the letters `A`–`Z` and `a`–`z`, the digits, `_` and `-`. It is one segment
// of a URL and one name in a file system, and it is held to that wherever it
// enters: a gateway refuses a payload that carries anything else. How one is
// made is no part of the rule.
//
// It is made only by ParseResourceId, which holds text to the kind's rule, and
// by decoding, which goes through the same rule. Its zero value is no id: it
// is refused wherever an id is written, and IsZero names it.
type ResourceId struct{ text string }

const resourceIdPattern = "^[A-Za-z0-9_-]{1,128}$"

var resourceIdRule = regexp.MustCompile("^[A-Za-z0-9_-]{1,128}$")

// ParseResourceId is text as a ResourceId, or an *InvalidIdentifierError when the
// kind's rule refuses it.
func ParseResourceId(text string) (ResourceId, error) {
	if !resourceIdRule.MatchString(text) {
		return ResourceId{}, &InvalidIdentifierError{Kind: "ResourceId", Pattern: resourceIdPattern, Value: text}
	}
	return ResourceId{text: text}, nil
}

// String is the id's text.
func (id ResourceId) String() string { return id.text }

// IsZero reports whether id is the zero value, which is no id.
func (id ResourceId) IsZero() bool { return id.text == "" }

// MarshalText is the id's text. The zero value is refused, as the rule refuses
// empty text.
func (id ResourceId) MarshalText() ([]byte, error) {
	if id.text == "" {
		return nil, &InvalidIdentifierError{Kind: "ResourceId", Pattern: resourceIdPattern, Value: ""}
	}
	return []byte(id.text), nil
}

// UnmarshalText holds decoded text to the kind's rule.
func (id *ResourceId) UnmarshalText(text []byte) error {
	parsed, err := ParseResourceId(string(text))
	if err != nil {
		return err
	}
	*id = parsed
	return nil
}

// An annotation's id: a name, never the annotation's URI. 1 to 128 of the
// letters `A`–`Z` and `a`–`z`, the digits, `_` and `-`. It is one segment of
// a URL and one name in a file system, and it is held to that wherever it
// enters: a gateway refuses a payload that carries anything else. How one is
// made is no part of the rule.
//
// It is made only by ParseAnnotationId, which holds text to the kind's rule, and
// by decoding, which goes through the same rule. Its zero value is no id: it
// is refused wherever an id is written, and IsZero names it.
type AnnotationId struct{ text string }

const annotationIdPattern = "^[A-Za-z0-9_-]{1,128}$"

var annotationIdRule = regexp.MustCompile("^[A-Za-z0-9_-]{1,128}$")

// ParseAnnotationId is text as a AnnotationId, or an *InvalidIdentifierError when the
// kind's rule refuses it.
func ParseAnnotationId(text string) (AnnotationId, error) {
	if !annotationIdRule.MatchString(text) {
		return AnnotationId{}, &InvalidIdentifierError{Kind: "AnnotationId", Pattern: annotationIdPattern, Value: text}
	}
	return AnnotationId{text: text}, nil
}

// String is the id's text.
func (id AnnotationId) String() string { return id.text }

// IsZero reports whether id is the zero value, which is no id.
func (id AnnotationId) IsZero() bool { return id.text == "" }

// MarshalText is the id's text. The zero value is refused, as the rule refuses
// empty text.
func (id AnnotationId) MarshalText() ([]byte, error) {
	if id.text == "" {
		return nil, &InvalidIdentifierError{Kind: "AnnotationId", Pattern: annotationIdPattern, Value: ""}
	}
	return []byte(id.text), nil
}

// UnmarshalText holds decoded text to the kind's rule.
func (id *AnnotationId) UnmarshalText(text []byte) error {
	parsed, err := ParseAnnotationId(string(text))
	if err != nil {
		return err
	}
	*id = parsed
	return nil
}

// A job's id. 1 to 128 of the letters `A`–`Z` and `a`–`z`, the digits, `_`
// and `-`. It is one segment of a URL and one name in a file system, and it
// is held to that wherever it enters: a gateway refuses a payload that
// carries anything else. How one is made is no part of the rule.
//
// It is made only by ParseJobId, which holds text to the kind's rule, and
// by decoding, which goes through the same rule. Its zero value is no id: it
// is refused wherever an id is written, and IsZero names it.
type JobId struct{ text string }

const jobIdPattern = "^[A-Za-z0-9_-]{1,128}$"

var jobIdRule = regexp.MustCompile("^[A-Za-z0-9_-]{1,128}$")

// ParseJobId is text as a JobId, or an *InvalidIdentifierError when the
// kind's rule refuses it.
func ParseJobId(text string) (JobId, error) {
	if !jobIdRule.MatchString(text) {
		return JobId{}, &InvalidIdentifierError{Kind: "JobId", Pattern: jobIdPattern, Value: text}
	}
	return JobId{text: text}, nil
}

// String is the id's text.
func (id JobId) String() string { return id.text }

// IsZero reports whether id is the zero value, which is no id.
func (id JobId) IsZero() bool { return id.text == "" }

// MarshalText is the id's text. The zero value is refused, as the rule refuses
// empty text.
func (id JobId) MarshalText() ([]byte, error) {
	if id.text == "" {
		return nil, &InvalidIdentifierError{Kind: "JobId", Pattern: jobIdPattern, Value: ""}
	}
	return []byte(id.text), nil
}

// UnmarshalText holds decoded text to the kind's rule.
func (id *JobId) UnmarshalText(text []byte) error {
	parsed, err := ParseJobId(string(text))
	if err != nil {
		return err
	}
	*id = parsed
	return nil
}

// The identity of whoever did something, a person or a software agent alike:
// a DID (`did:web:<domain>:users:<subject>`,
// `did:web:<domain>:agents:<subject>`), with no whitespace in it. Never a
// name, an address, or a row in a table. What follows `did:` is not
// constrained further: a subject is the issuer's, percent-encoded, and that
// encoding leaves some punctuation as it is.
//
// It is made only by ParseUserId, which holds text to the kind's rule, and
// by decoding, which goes through the same rule. Its zero value is no id: it
// is refused wherever an id is written, and IsZero names it.
type UserId struct{ text string }

const userIdPattern = "^did:\\S+$"

var userIdRule = regexp.MustCompile("^did:[^\\x{9}-\\x{d}\\x{20}\\x{a0}\\x{1680}\\x{2000}-\\x{200a}\\x{2028}-\\x{2029}\\x{202f}\\x{205f}\\x{3000}\\x{feff}]+$")

// ParseUserId is text as a UserId, or an *InvalidIdentifierError when the
// kind's rule refuses it.
func ParseUserId(text string) (UserId, error) {
	if !userIdRule.MatchString(text) {
		return UserId{}, &InvalidIdentifierError{Kind: "UserId", Pattern: userIdPattern, Value: text}
	}
	return UserId{text: text}, nil
}

// String is the id's text.
func (id UserId) String() string { return id.text }

// IsZero reports whether id is the zero value, which is no id.
func (id UserId) IsZero() bool { return id.text == "" }

// MarshalText is the id's text. The zero value is refused, as the rule refuses
// empty text.
func (id UserId) MarshalText() ([]byte, error) {
	if id.text == "" {
		return nil, &InvalidIdentifierError{Kind: "UserId", Pattern: userIdPattern, Value: ""}
	}
	return []byte(id.text), nil
}

// UnmarshalText holds decoded text to the kind's rule.
func (id *UserId) UnmarshalText(text []byte) error {
	parsed, err := ParseUserId(string(text))
	if err != nil {
		return err
	}
	*id = parsed
	return nil
}

// A principal's DID, a person's or an agent's: `did:web:`, the domain of the
// knowledge base that named them, `:users:` or `:agents:`, and their subject,
// percent-encoded. It is as the gateway writes it
// (definitions/tables/principals/cases.ml), so it has one spelling, and a
// link that ends in one has one too. A `UserId` is any DID that did
// something, and a knowledge base's own is one of those; this is the DID of
// somebody it has a log of.
//
// It is made only by ParsePrincipalDid, which holds text to the kind's rule, and
// by decoding, which goes through the same rule. Its zero value is no id: it
// is refused wherever an id is written, and IsZero names it.
type PrincipalDid struct{ text string }

const principalDidPattern = "^did:web(:(\\.{0,2}([A-Za-z0-9_-]|%([0189A-F][0-9A-F]|2[0-9A-CF]|3[A-F]|40|5[B-E]|60|7[B-DF]))|\\.{3})[A-Za-z0-9._-]*(%([0189A-F][0-9A-F]|2[0-9A-CF]|3[A-F]|40|5[B-E]|60|7[B-DF])[A-Za-z0-9._-]*)*)+:(users|agents):([A-Za-z0-9._!~*'()-]|%([0189A-F][0-9A-F]|2[02-6BCF]|3[A-F]|40|5[B-E]|60|7[B-DF]))[A-Za-z0-9._!~*'()-]*(%([0189A-F][0-9A-F]|2[02-6BCF]|3[A-F]|40|5[B-E]|60|7[B-DF])[A-Za-z0-9._!~*'()-]*)*$"

var principalDidRule = regexp.MustCompile("^did:web(:(\\.{0,2}([A-Za-z0-9_-]|%([0189A-F][0-9A-F]|2[0-9A-CF]|3[A-F]|40|5[B-E]|60|7[B-DF]))|\\.{3})[A-Za-z0-9._-]*(%([0189A-F][0-9A-F]|2[0-9A-CF]|3[A-F]|40|5[B-E]|60|7[B-DF])[A-Za-z0-9._-]*)*)+:(users|agents):([A-Za-z0-9._!~*'()-]|%([0189A-F][0-9A-F]|2[02-6BCF]|3[A-F]|40|5[B-E]|60|7[B-DF]))[A-Za-z0-9._!~*'()-]*(%([0189A-F][0-9A-F]|2[02-6BCF]|3[A-F]|40|5[B-E]|60|7[B-DF])[A-Za-z0-9._!~*'()-]*)*$")

// ParsePrincipalDid is text as a PrincipalDid, or an *InvalidIdentifierError when the
// kind's rule refuses it.
func ParsePrincipalDid(text string) (PrincipalDid, error) {
	if !principalDidRule.MatchString(text) {
		return PrincipalDid{}, &InvalidIdentifierError{Kind: "PrincipalDid", Pattern: principalDidPattern, Value: text}
	}
	return PrincipalDid{text: text}, nil
}

// String is the id's text.
func (id PrincipalDid) String() string { return id.text }

// IsZero reports whether id is the zero value, which is no id.
func (id PrincipalDid) IsZero() bool { return id.text == "" }

// MarshalText is the id's text. The zero value is refused, as the rule refuses
// empty text.
func (id PrincipalDid) MarshalText() ([]byte, error) {
	if id.text == "" {
		return nil, &InvalidIdentifierError{Kind: "PrincipalDid", Pattern: principalDidPattern, Value: ""}
	}
	return []byte(id.text), nil
}

// UnmarshalText holds decoded text to the kind's rule.
func (id *PrincipalDid) UnmarshalText(text []byte) error {
	parsed, err := ParsePrincipalDid(string(text))
	if err != nil {
		return err
	}
	*id = parsed
	return nil
}

// A knowledge base's DID: `did:web:` and its domain, whose parts `:`
// separates. What a knowledge base reports of itself: the knowledge base a
// service's health names, and the one a client connected to. It has one
// spelling. A part is ASCII letters, digits, `.`, `-` and `_`, written as
// themselves, and any other code point percent-encoded in upper case, but for
// `~`, which no DID holds; and none is empty, `.` or `..`. So nothing that
// normalizes a URL changes one, and two are the same knowledge base's only
// when they are the same code points.
//
// It is made only by ParseKbDid, which holds text to the kind's rule, and
// by decoding, which goes through the same rule. Its zero value is no id: it
// is refused wherever an id is written, and IsZero names it.
type KbDid struct{ text string }

const kbDidPattern = "^did:web(:(\\.{0,2}([A-Za-z0-9_-]|%([0189A-F][0-9A-F]|2[0-9A-CF]|3[A-F]|40|5[B-E]|60|7[B-DF]))|\\.{3})[A-Za-z0-9._-]*(%([0189A-F][0-9A-F]|2[0-9A-CF]|3[A-F]|40|5[B-E]|60|7[B-DF])[A-Za-z0-9._-]*)*)+$"

var kbDidRule = regexp.MustCompile("^did:web(:(\\.{0,2}([A-Za-z0-9_-]|%([0189A-F][0-9A-F]|2[0-9A-CF]|3[A-F]|40|5[B-E]|60|7[B-DF]))|\\.{3})[A-Za-z0-9._-]*(%([0189A-F][0-9A-F]|2[0-9A-CF]|3[A-F]|40|5[B-E]|60|7[B-DF])[A-Za-z0-9._-]*)*)+$")

// ParseKbDid is text as a KbDid, or an *InvalidIdentifierError when the
// kind's rule refuses it.
func ParseKbDid(text string) (KbDid, error) {
	if !kbDidRule.MatchString(text) {
		return KbDid{}, &InvalidIdentifierError{Kind: "KbDid", Pattern: kbDidPattern, Value: text}
	}
	return KbDid{text: text}, nil
}

// String is the id's text.
func (id KbDid) String() string { return id.text }

// IsZero reports whether id is the zero value, which is no id.
func (id KbDid) IsZero() bool { return id.text == "" }

// MarshalText is the id's text. The zero value is refused, as the rule refuses
// empty text.
func (id KbDid) MarshalText() ([]byte, error) {
	if id.text == "" {
		return nil, &InvalidIdentifierError{Kind: "KbDid", Pattern: kbDidPattern, Value: ""}
	}
	return []byte(id.text), nil
}

// UnmarshalText holds decoded text to the kind's rule.
func (id *KbDid) UnmarshalText(text []byte) error {
	parsed, err := ParseKbDid(string(text))
	if err != nil {
		return err
	}
	*id = parsed
	return nil
}

// A conversation's id: a name, never a path. 1 to 128 of the letters `a`–`z`,
// the digits, `_` and `-`. It names the folder the conversation is kept in,
// and has no capital, since a file system may ignore case: two ids that
// differed in nothing else would name one folder. Nor is it `aux`, `con`,
// `nul`, `prn`, `com1` to `com9` or `lpt0` to `lpt9`: a knowledge base with a
// folder of such a name cannot be checked out on Windows. A longer id may
// begin with one. Whoever begins a conversation chooses its id, and another
// conversation of the knowledge base has another.
//
// It is made only by ParseConversationId, which holds text to the kind's rule, and
// by decoding, which goes through the same rule. Its zero value is no id: it
// is refused wherever an id is written, and IsZero names it.
type ConversationId struct{ text string }

const conversationIdPattern = "^([a-z0-9_-]{1,2}|([bd-moq-z0-9_-][a-z0-9_-]{2}|a([a-tv-z0-9_-][a-z0-9_-]|u[a-wy-z0-9_-])|c([a-np-z0-9_-][a-z0-9_-]|o[a-mo-z0-9_-])|n([a-tv-z0-9_-][a-z0-9_-]|u[a-km-z0-9_-])|p([a-qs-z0-9_-][a-z0-9_-]|r[a-mo-z0-9_-]))|([a-bd-km-z0-9_-][a-z0-9_-]{3}|c([a-np-z0-9_-][a-z0-9_-]{2}|o([a-ln-z0-9_-][a-z0-9_-]|m[a-z0_-]))|l([a-oq-z0-9_-][a-z0-9_-]{2}|p([a-su-z0-9_-][a-z0-9_-]|t[a-z_-])))|[a-z0-9_-]{5,128})$"

var conversationIdRule = regexp.MustCompile("^([a-z0-9_-]{1,2}|([bd-moq-z0-9_-][a-z0-9_-]{2}|a([a-tv-z0-9_-][a-z0-9_-]|u[a-wy-z0-9_-])|c([a-np-z0-9_-][a-z0-9_-]|o[a-mo-z0-9_-])|n([a-tv-z0-9_-][a-z0-9_-]|u[a-km-z0-9_-])|p([a-qs-z0-9_-][a-z0-9_-]|r[a-mo-z0-9_-]))|([a-bd-km-z0-9_-][a-z0-9_-]{3}|c([a-np-z0-9_-][a-z0-9_-]{2}|o([a-ln-z0-9_-][a-z0-9_-]|m[a-z0_-]))|l([a-oq-z0-9_-][a-z0-9_-]{2}|p([a-su-z0-9_-][a-z0-9_-]|t[a-z_-])))|[a-z0-9_-]{5,128})$")

// ParseConversationId is text as a ConversationId, or an *InvalidIdentifierError when the
// kind's rule refuses it.
func ParseConversationId(text string) (ConversationId, error) {
	if !conversationIdRule.MatchString(text) {
		return ConversationId{}, &InvalidIdentifierError{Kind: "ConversationId", Pattern: conversationIdPattern, Value: text}
	}
	return ConversationId{text: text}, nil
}

// String is the id's text.
func (id ConversationId) String() string { return id.text }

// IsZero reports whether id is the zero value, which is no id.
func (id ConversationId) IsZero() bool { return id.text == "" }

// MarshalText is the id's text. The zero value is refused, as the rule refuses
// empty text.
func (id ConversationId) MarshalText() ([]byte, error) {
	if id.text == "" {
		return nil, &InvalidIdentifierError{Kind: "ConversationId", Pattern: conversationIdPattern, Value: ""}
	}
	return []byte(id.text), nil
}

// UnmarshalText holds decoded text to the kind's rule.
func (id *ConversationId) UnmarshalText(text []byte) error {
	parsed, err := ParseConversationId(string(text))
	if err != nil {
		return err
	}
	*id = parsed
	return nil
}

// A turn's id, which is its own within its conversation. 1 to 128 of the
// letters `A`–`Z` and `a`–`z`, the digits, `_` and `-`. Whoever adds the turn
// chooses it, and sends it again with every attempt at that turn.
//
// It is made only by ParseTurnId, which holds text to the kind's rule, and
// by decoding, which goes through the same rule. Its zero value is no id: it
// is refused wherever an id is written, and IsZero names it.
type TurnId struct{ text string }

const turnIdPattern = "^[A-Za-z0-9_-]{1,128}$"

var turnIdRule = regexp.MustCompile("^[A-Za-z0-9_-]{1,128}$")

// ParseTurnId is text as a TurnId, or an *InvalidIdentifierError when the
// kind's rule refuses it.
func ParseTurnId(text string) (TurnId, error) {
	if !turnIdRule.MatchString(text) {
		return TurnId{}, &InvalidIdentifierError{Kind: "TurnId", Pattern: turnIdPattern, Value: text}
	}
	return TurnId{text: text}, nil
}

// String is the id's text.
func (id TurnId) String() string { return id.text }

// IsZero reports whether id is the zero value, which is no id.
func (id TurnId) IsZero() bool { return id.text == "" }

// MarshalText is the id's text. The zero value is refused, as the rule refuses
// empty text.
func (id TurnId) MarshalText() ([]byte, error) {
	if id.text == "" {
		return nil, &InvalidIdentifierError{Kind: "TurnId", Pattern: turnIdPattern, Value: ""}
	}
	return []byte(id.text), nil
}

// UnmarshalText holds decoded text to the kind's rule.
func (id *TurnId) UnmarshalText(text []byte) error {
	parsed, err := ParseTurnId(string(text))
	if err != nil {
		return err
	}
	*id = parsed
	return nil
}

// The id of a run of a model, which is its own within its conversation. 1 to
// 128 of the letters `A`–`Z` and `a`–`z`, the digits, `_` and `-`. Whoever
// starts the run chooses it.
//
// It is made only by ParseRunId, which holds text to the kind's rule, and
// by decoding, which goes through the same rule. Its zero value is no id: it
// is refused wherever an id is written, and IsZero names it.
type RunId struct{ text string }

const runIdPattern = "^[A-Za-z0-9_-]{1,128}$"

var runIdRule = regexp.MustCompile("^[A-Za-z0-9_-]{1,128}$")

// ParseRunId is text as a RunId, or an *InvalidIdentifierError when the
// kind's rule refuses it.
func ParseRunId(text string) (RunId, error) {
	if !runIdRule.MatchString(text) {
		return RunId{}, &InvalidIdentifierError{Kind: "RunId", Pattern: runIdPattern, Value: text}
	}
	return RunId{text: text}, nil
}

// String is the id's text.
func (id RunId) String() string { return id.text }

// IsZero reports whether id is the zero value, which is no id.
func (id RunId) IsZero() bool { return id.text == "" }

// MarshalText is the id's text. The zero value is refused, as the rule refuses
// empty text.
func (id RunId) MarshalText() ([]byte, error) {
	if id.text == "" {
		return nil, &InvalidIdentifierError{Kind: "RunId", Pattern: runIdPattern, Value: ""}
	}
	return []byte(id.text), nil
}

// UnmarshalText holds decoded text to the kind's rule.
func (id *RunId) UnmarshalText(text []byte) error {
	parsed, err := ParseRunId(string(text))
	if err != nil {
		return err
	}
	*id = parsed
	return nil
}

// The id of a tool call, which is its own within its run. 1 to 128 of the
// letters `A`–`Z` and `a`–`z`, the digits, `_` and `-`. Whoever records the
// call chooses it. A model's own id for a call may be one, where it is of
// this form.
//
// It is made only by ParseCallId, which holds text to the kind's rule, and
// by decoding, which goes through the same rule. Its zero value is no id: it
// is refused wherever an id is written, and IsZero names it.
type CallId struct{ text string }

const callIdPattern = "^[A-Za-z0-9_-]{1,128}$"

var callIdRule = regexp.MustCompile("^[A-Za-z0-9_-]{1,128}$")

// ParseCallId is text as a CallId, or an *InvalidIdentifierError when the
// kind's rule refuses it.
func ParseCallId(text string) (CallId, error) {
	if !callIdRule.MatchString(text) {
		return CallId{}, &InvalidIdentifierError{Kind: "CallId", Pattern: callIdPattern, Value: text}
	}
	return CallId{text: text}, nil
}

// String is the id's text.
func (id CallId) String() string { return id.text }

// IsZero reports whether id is the zero value, which is no id.
func (id CallId) IsZero() bool { return id.text == "" }

// MarshalText is the id's text. The zero value is refused, as the rule refuses
// empty text.
func (id CallId) MarshalText() ([]byte, error) {
	if id.text == "" {
		return nil, &InvalidIdentifierError{Kind: "CallId", Pattern: callIdPattern, Value: ""}
	}
	return []byte(id.text), nil
}

// UnmarshalText holds decoded text to the kind's rule.
func (id *CallId) UnmarshalText(text []byte) error {
	parsed, err := ParseCallId(string(text))
	if err != nil {
		return err
	}
	*id = parsed
	return nil
}
