// Code generated from the component schemas of protocol/specs/src/openapi.json and the client types of protocol/specs/src/client/types — DO NOT EDIT.
//
// Regenerate: make generate (codegen/lib/go_types/go_types.ml)

package api

import (
	"encoding/json"
	"io"
	"os"
)

// AboutParams launcher.about's params.
type AboutParams struct {
	// ApiVersion The version of the control API the request is written to.
	ApiVersion ApiVersion `json:"apiVersion"`
}

// AboutResult What the launcher is. A client asks this first, to learn
// whether it speaks to the launcher it found.
type AboutResult struct {
	// Version The version stamped into the launcher at build. Absent from a
	// development build, which states none.
	Version *string `json:"version,omitempty"`
	// Development Whether this is a development build: one with no version
	// stamped.
	Development bool `json:"development"`
	// Commit The commit it was built from, when stamped: its full object name.
	Commit *string `json:"commit,omitempty"`
	// Built When it was built, when stamped.
	Built *string `json:"built,omitempty"`
	// ApiVersions Each version of the control API it speaks. A client that
	// speaks none of them stops here.
	ApiVersions []string `json:"apiVersions"`
	// ImageRegistry The registry its catalog's images come from.
	ImageRegistry string `json:"imageRegistry"`
}

// MarshalJSON writes v, each list its schema requires that Go holds as nil
// written as the empty list.
func (v AboutResult) MarshalJSON() ([]byte, error) {
	type written AboutResult
	v.ApiVersions = listOf(v.ApiVersions)
	return json.Marshal(written(v))
}

// AccessToken An access token, as its issuer issued it: short-lived, and what
// a session's transport sends as a Bearer token. Opaque to a client, which
// reads nothing in it but its expiry.
type AccessToken string

// AddRepresentationResponse The representation an upload added, as the
// resource now holds it. Bytes the resource held already add nothing, and the
// answer is the representation that holds them: its `rel` and `storageUri`
// are its own, and may not be the upload's.
type AddRepresentationResponse struct {
	Representation Representation `json:"representation"`
}

// AddedRepresentationRole What a file added to a resource is for, as
// Representation's `rel` says it. Never `display`: a resource has one, the
// file it was created with. Never `anchored-text`: AnchoredTextFields is what
// an upload states of one.
type AddedRepresentationRole string

// The values of AddedRepresentationRole.
const (
	AddedRepresentationRoleSource    AddedRepresentationRole = "source"
	AddedRepresentationRoleThumbnail AddedRepresentationRole = "thumbnail"
	AddedRepresentationRolePreview   AddedRepresentationRole = "preview"
	AddedRepresentationRoleOptimized AddedRepresentationRole = "optimized"
	AddedRepresentationRoleOther     AddedRepresentationRole = "other"
)

// Valid is whether e is one of AddedRepresentationRole's values.
func (e AddedRepresentationRole) Valid() bool {
	switch e {
	case AddedRepresentationRoleSource, AddedRepresentationRoleThumbnail, AddedRepresentationRolePreview, AddedRepresentationRoleOptimized, AddedRepresentationRoleOther:
		return true
	}
	return false
}

// Agent Who did something, or asked for it: a Web Annotation / W3C PROV
// Agent, identified by its DID and nothing else. Discriminated by @type:
// Person or Software (named member schemas: AgentPerson, AgentSoftware). The
// two are peers, and are described alike. What an agent used is no part of
// who it is: an act says that in its `instrument`.
type Agent struct {
	union[AgentMember]
}

// AgentMember is a member of Agent: AgentPerson, AgentSoftware.
type AgentMember interface {
	memberOfAgent()
}

// Discriminator is the `@type` this value states.
func (u Agent) Discriminator() (string, error) { return u.stated("@type") }

// Member is the member this value is: the one whose schema admits it.
func (u Agent) Member() (any, error) { return u.member("Agent", agentMembers) }

// agentMembers is what each member of Agent admits, and how a value of it is
// read.
var agentMembers = []unionMember{
	{"AgentPerson", readAs[AgentPerson], []signature{{kind: objectKind, required: []string{"@type", "@id"}, allowed: []string{"@type", "@id", "name"}, fixed: []fixedValues{{"@type", []any{"Person"}}}}}},
	{"AgentSoftware", readAs[AgentSoftware], []signature{{kind: objectKind, required: []string{"@type", "@id"}, allowed: []string{"@type", "@id", "name"}, fixed: []fixedValues{{"@type", []any{"Software"}}}}}},
}

func (Agent) memberOfOneOrMoreAgents() {}

// AgentPerson A human participant, the Person branch of Agent: who they are,
// and nothing else.
type AgentPerson struct {
	Type AgentPersonType `json:"@type"`
	// Id DID-shaped identifier (e.g. did:web:host:users:email%40host)
	Id string `json:"@id"`
	// Name Display name. ABSENT until resolved: a Person is identified by `@id`
	// and nothing else, and what they are called is recorded once per change, in
	// a log of their own, and filled in when a record is read. An artifact
	// therefore never freezes a name, which is what lets a correction reach
	// every artifact its subject ever wrote. Absent also means genuinely unknown
	// — a DID this knowledge base has no profile for.
	Name *string `json:"name,omitempty"`
}

func (AgentPerson) memberOfAgent()         {}
func (AgentPerson) told() (string, string) { return "@type", "Person" }

type AgentPersonType string

// The values of AgentPersonType.
const (
	AgentPersonTypePerson AgentPersonType = "Person"
)

// Valid is whether e is one of AgentPersonType's values.
func (e AgentPersonType) Valid() bool {
	switch e {
	case AgentPersonTypePerson:
		return true
	}
	return false
}

// AgentSoftware A software peer, the Software branch of Agent: an agent,
// which is an account as a person is. It is who it is, and nothing else: the
// model it ran, and how that was set, are its act's `instrument`. Its `name`
// is no part of what the knowledge base writes: what its issuer calls it is
// its profile, and readers fill it in, as they do a person's.
type AgentSoftware struct {
	Type AgentSoftwareType `json:"@type"`
	// Id The agent's DID: did:web:<domain>:agents:<subject>, its account at the
	// knowledge base's issuer
	Id string `json:"@id"`
	// Name What the agent is called. ABSENT until resolved: filled in from its
	// profile when a record is read, as a Person's name is. Absent also where
	// its issuer has given it no name. Not parsed.
	Name *string `json:"name,omitempty"`
}

func (AgentSoftware) memberOfAgent()         {}
func (AgentSoftware) told() (string, string) { return "@type", "Software" }

type AgentSoftwareType string

// The values of AgentSoftwareType.
const (
	AgentSoftwareTypeSoftware AgentSoftwareType = "Software"
)

// Valid is whether e is one of AgentSoftwareType's values.
func (e AgentSoftwareType) Valid() bool {
	switch e {
	case AgentSoftwareTypeSoftware:
		return true
	}
	return false
}

// AnchorMethod How a quoted selection was found in a text. Which word a span
// is found by is reconcile's rule
// (definitions/tables/annotations/reconcile_cases.ml).
type AnchorMethod string

// The values of AnchorMethod.
const (
	AnchorMethodUniqueMatch      AnchorMethod = "unique-match"
	AnchorMethodContextRecovered AnchorMethod = "context-recovered"
	AnchorMethodFirstOfMany      AnchorMethod = "first-of-many"
	AnchorMethodFuzzyMatch       AnchorMethod = "fuzzy-match"
)

// Valid is whether e is one of AnchorMethod's values.
func (e AnchorMethod) Valid() bool {
	switch e {
	case AnchorMethodUniqueMatch, AnchorMethodContextRecovered, AnchorMethodFirstOfMany, AnchorMethodFuzzyMatch:
		return true
	}
	return false
}

// AnchorRect Where a clicked annotation's element is on the viewer's screen:
// its rectangle in viewport pixels, as a DOM rectangle states it. A viewer's
// own geometry: it rides a viewer's local frames, and a frame another
// participant's screen receives carries none.
type AnchorRect struct {
	// X The rectangle's horizontal origin.
	X float64 `json:"x"`
	// Y The rectangle's vertical origin.
	Y float64 `json:"y"`
	// Width The rectangle's width.
	Width float64 `json:"width"`
	// Height The rectangle's height.
	Height float64 `json:"height"`
	// Top The rectangle's top edge.
	Top float64 `json:"top"`
	// Right The rectangle's right edge.
	Right float64 `json:"right"`
	// Bottom The rectangle's bottom edge.
	Bottom float64 `json:"bottom"`
	// Left The rectangle's left edge.
	Left float64 `json:"left"`
}

// AnchoredText Text paired with the geometry that indexes it — the minimum
// needed to turn a range of the text, two offsets counted in Unicode code
// points, into a selection, or a rectangle into a quote. Whole-resource: a
// producer iterates page by page, but every consumer wants one map.
type AnchoredText struct {
	// Text Reading-order text of the whole resource.
	Text string `json:"text"`
	// Items Positioned runs indexing `text`, roughly one per word.
	Items []PdfTextItem `json:"items"`
}

// MarshalJSON writes v, each list its schema requires that Go holds as nil
// written as the empty list.
func (v AnchoredText) MarshalJSON() ([]byte, error) {
	type written AnchoredText
	v.Items = listOf(v.Items)
	return json.Marshal(written(v))
}

// AnchoredTextAbsent There is no coordinate map to serve, and WHY — the
// distinction a bare null could not carry. One member covers both absences
// because neither carries a payload; `kind` alone is the fact. Retryability
// is legible from the name, deliberately: a caller must not need a lookup
// table to decide whether to come back.
type AnchoredTextAbsent struct {
	// Kind Discriminant, sharing the `kind` field with the
	// ExtractedText/ExtractionDeclined members so the whole answer is one flat
	// union. `not-yet` — the resource's media type has text that is derived by
	// reading its content, and nobody has added a text read from the display's
	// present bytes. RETRY. `no-map` — the resource's media type has no derived
	// text, or the resource has no display, or none with stored bytes. TERMINAL,
	// until it has another display.
	Kind AnchoredTextAbsentKind `json:"kind"`
}

func (AnchoredTextAbsent) memberOfAnchoredTextAnswer() {}

// AnchoredTextAbsentKind Discriminant, sharing the `kind` field with the
// ExtractedText/ExtractionDeclined members so the whole answer is one flat
// union. `not-yet` — the resource's media type has text that is derived by
// reading its content, and nobody has added a text read from the display's
// present bytes. RETRY. `no-map` — the resource's media type has no derived
// text, or the resource has no display, or none with stored bytes. TERMINAL,
// until it has another display.
type AnchoredTextAbsentKind string

// The values of AnchoredTextAbsentKind.
const (
	AnchoredTextAbsentKindNotYet AnchoredTextAbsentKind = "not-yet"
	AnchoredTextAbsentKindNoMap  AnchoredTextAbsentKind = "no-map"
)

// Valid is whether e is one of AnchoredTextAbsentKind's values.
func (e AnchoredTextAbsentKind) Valid() bool {
	switch e {
	case AnchoredTextAbsentKindNotYet, AnchoredTextAbsentKindNoMap:
		return true
	}
	return false
}

// AnchoredTextAnswer What a reader gets when it asks for a resource's
// coordinate map: the map, a decline, or a named absence. Distinct from
// `ExtractionOutcome` on purpose. That type is what an extractor RETURNS,
// which can never be 'not yet'. This is the read answer, which can, so
// widening ExtractionOutcome itself would have put an impossible state into
// an extraction's own type. Flat, one discriminant: every member carries
// `kind`, rather than nesting an outcome inside a status envelope and giving
// the wire two `kind` fields at different depths.
type AnchoredTextAnswer struct {
	union[AnchoredTextAnswerMember]
}

// AnchoredTextAnswerMember is a member of AnchoredTextAnswer: ExtractedText,
// ExtractionDeclined, AnchoredTextAbsent.
type AnchoredTextAnswerMember interface {
	memberOfAnchoredTextAnswer()
}

// Discriminator is the `kind` this value states.
func (u AnchoredTextAnswer) Discriminator() (string, error) { return u.stated("kind") }

// Member is the member this value is: the one whose schema admits it.
func (u AnchoredTextAnswer) Member() (any, error) {
	return u.member("AnchoredTextAnswer", anchoredTextAnswerMembers)
}

// anchoredTextAnswerMembers is what each member of AnchoredTextAnswer admits,
// and how a value of it is read.
var anchoredTextAnswerMembers = []unionMember{
	{"ExtractedText", readAs[ExtractedText], []signature{{kind: objectKind, required: []string{"text", "items", "kind", "method"}, fixed: []fixedValues{{"kind", []any{"extracted"}}, {"method", []any{"pdf-text-layer", "table", "form", "ocr", "transcribed"}}, {"pdfClass", []any{"A", "B", "C", "D", "E", "F", "G"}}}}}},
	{"ExtractionDeclined", readAs[ExtractionDeclined], []signature{{kind: objectKind, required: []string{"kind", "declined"}, fixed: []fixedValues{{"kind", []any{"declined"}}, {"declined", []any{"no-text-layer", "encrypted", "corrupt", "too-large", "language-not-taken"}}}}}},
	{"AnchoredTextAbsent", readAs[AnchoredTextAbsent], []signature{{kind: objectKind, required: []string{"kind"}, fixed: []fixedValues{{"kind", []any{"not-yet", "no-map"}}}}}},
}

// AnchoredTextFields What an upload states of an anchored text it adds to a
// resource. It names no place: the Archivist chooses it. The text belongs to
// the content it was read from, which has at most one, so the one added takes
// the place of that content's. The resource shows the one of its display's
// present bytes.
type AnchoredTextFields struct {
	// Format The media type of an anchored text, which no upload gives a file of
	// another `rel`. The bytes are a PageAnchoredText.
	Format AnchoredTextFieldsFormat `json:"format"`
	Rel    AnchoredTextFieldsRel    `json:"rel"`
	// ContentChecksum The checksum of the bytes this text was read from: the
	// display's, or those of a content it had before, as when it was given new
	// content while the text was read. The upload is refused where the display
	// never had them.
	ContentChecksum string `json:"contentChecksum"`
	// Replaces The checksum of the anchored text this one takes the place of,
	// which is the one read from the same bytes. Absent where there is none. The
	// upload is refused where those bytes have another by now.
	Replaces *string `json:"replaces,omitempty"`
	// JobId The job this text is made for: one that yields it, or the one that
	// made the resource. The knowledge base takes it from the job's holder
	// alone. Absent when the uploader adds it on their own account.
	JobId *JobId `json:"jobId,omitempty"`
	// Attempt The attempt of that job in which this is written, which its sender
	// holds. With `jobId`, and never without. In decimal digits.
	Attempt *string `json:"attempt,omitempty"`
	// Language IETF BCP 47 language tag (e.g., en, es-ES).
	Language *string `json:"language,omitempty"`
	// Instrument What this file was made with, when the uploader says: a
	// JSON-stringified array of Instrument, never empty. The knowledge base
	// records it on the event that adds the file, as the uploader's own word,
	// and the representation shows it. The display, and each other file, says
	// its own.
	Instrument *string `json:"instrument,omitempty"`
}

// AnchoredTextFieldsFormat The media type of an anchored text, which no
// upload gives a file of another `rel`. The bytes are a PageAnchoredText.
type AnchoredTextFieldsFormat string

// The values of AnchoredTextFieldsFormat.
const (
	AnchoredTextFieldsFormatApplicationVndXynologAnchoredTextPlusJson AnchoredTextFieldsFormat = "application/vnd.xynolog.anchored-text+json"
)

// Valid is whether e is one of AnchoredTextFieldsFormat's values.
func (e AnchoredTextFieldsFormat) Valid() bool {
	switch e {
	case AnchoredTextFieldsFormatApplicationVndXynologAnchoredTextPlusJson:
		return true
	}
	return false
}

type AnchoredTextFieldsRel string

// The values of AnchoredTextFieldsRel.
const (
	AnchoredTextFieldsRelAnchoredText AnchoredTextFieldsRel = "anchored-text"
)

// Valid is whether e is one of AnchoredTextFieldsRel's values.
func (e AnchoredTextFieldsRel) Valid() bool {
	switch e {
	case AnchoredTextFieldsRelAnchoredText:
		return true
	}
	return false
}

// AnchoredTextJobDone What a `yield` job that yields an anchored text
// reports, where it read a text or added nothing. Where the resource has no
// text to read, that is added as a decline, and the job reports JobDeclined.
type AnchoredTextJobDone struct {
	// AnchoredText What became of the text. `added`: the content has it. The
	// rest say why nothing was added. `other-media-type`: the resource has no
	// display, or one that is not of the job's `mediaType`. `already-there`: the
	// content has an anchored text, and the job does not name it as the one to
	// replace. `content-unrecorded`: the display's file holds bytes the record
	// does not say it has, as when new content was saved there and is not
	// recorded yet.
	AnchoredText AnchoredTextJobDoneAnchoredText `json:"anchoredText"`
	// ContentChecksum The content this is about, on a job that was to add a
	// resource's anchored text: the checksum of the bytes the job read, or,
	// where it read none, of the display's by the record. Absent where the
	// record has none to name, since the resource has no display or its file
	// holds bytes the record does not say it has; and on any other job.
	ContentChecksum *string `json:"contentChecksum,omitempty"`
}

func (AnchoredTextJobDone) memberOfJobResult()      {}
func (AnchoredTextJobDone) memberOfYieldJobResult() {}

// AnchoredTextJobDoneAnchoredText What became of the text. `added`: the
// content has it. The rest say why nothing was added. `other-media-type`: the
// resource has no display, or one that is not of the job's `mediaType`.
// `already-there`: the content has an anchored text, and the job does not
// name it as the one to replace. `content-unrecorded`: the display's file
// holds bytes the record does not say it has, as when new content was saved
// there and is not recorded yet.
type AnchoredTextJobDoneAnchoredText string

// The values of AnchoredTextJobDoneAnchoredText.
const (
	AnchoredTextJobDoneAnchoredTextAdded             AnchoredTextJobDoneAnchoredText = "added"
	AnchoredTextJobDoneAnchoredTextOtherMediaType    AnchoredTextJobDoneAnchoredText = "other-media-type"
	AnchoredTextJobDoneAnchoredTextAlreadyThere      AnchoredTextJobDoneAnchoredText = "already-there"
	AnchoredTextJobDoneAnchoredTextContentUnrecorded AnchoredTextJobDoneAnchoredText = "content-unrecorded"
)

// Valid is whether e is one of AnchoredTextJobDoneAnchoredText's values.
func (e AnchoredTextJobDoneAnchoredText) Valid() bool {
	switch e {
	case AnchoredTextJobDoneAnchoredTextAdded, AnchoredTextJobDoneAnchoredTextOtherMediaType, AnchoredTextJobDoneAnchoredTextAlreadyThere, AnchoredTextJobDoneAnchoredTextContentUnrecorded:
		return true
	}
	return false
}

// AnchoredTextJobParams The parameters of a `yield` job that yields a
// resource's anchored text. The resource is the description's own
// `resourceId`. Whoever holds the job reads the bytes the resource's display
// has when it begins, and adds the text to the resource as theirs, or a
// decline that says why they have none.
type AnchoredTextJobParams struct {
	Yields AnchoredTextJobParamsYields `json:"yields"`
	// MediaType The media type of the resource's display, without its parameters
	// and in lower case: of the file the text is read from, which a worker says
	// it reads. Where the display is of another type, nothing is added.
	MediaType DerivedTextMediaType `json:"mediaType"`
	// Replaces The checksum of the anchored text this one is to take the place
	// of. Where the bytes the display has by then have a text that is not named
	// here, nothing is added. Where they have none, this says nothing.
	Replaces *string `json:"replaces,omitempty"`
}

func (AnchoredTextJobParams) memberOfYieldJobParams()  {}
func (AnchoredTextJobParams) memberOfYieldJobRequest() {}
func (AnchoredTextJobParams) told() (string, string)   { return "yields", "anchored-text" }

type AnchoredTextJobParamsYields string

// The values of AnchoredTextJobParamsYields.
const (
	AnchoredTextJobParamsYieldsAnchoredText AnchoredTextJobParamsYields = "anchored-text"
)

// Valid is whether e is one of AnchoredTextJobParamsYields's values.
func (e AnchoredTextJobParamsYields) Valid() bool {
	switch e {
	case AnchoredTextJobParamsYieldsAnchoredText:
		return true
	}
	return false
}

// AnchoredTextMade What a job made that makes a resource's anchored text.
type AnchoredTextMade struct {
	// AnchoredText The checksum of the text that was added for the job, or of
	// the decline that says there is none, whatever became of it since.
	AnchoredText string `json:"anchoredText"`
}

func (AnchoredTextMade) memberOfJobMade() {}

// AnchoredTextUpload The multipart upload that adds an anchored text to a
// resource: the file, and its AnchoredTextFields. It is sent and forwarded as
// a RepresentationUpload is, and by the same routes.
type AnchoredTextUpload struct {
	// Format The media type of an anchored text, which no upload gives a file of
	// another `rel`. The bytes are a PageAnchoredText.
	Format AnchoredTextFieldsFormat `json:"format"`
	Rel    AnchoredTextFieldsRel    `json:"rel"`
	// ContentChecksum The checksum of the bytes this text was read from: the
	// display's, or those of a content it had before, as when it was given new
	// content while the text was read. The upload is refused where the display
	// never had them.
	ContentChecksum string `json:"contentChecksum"`
	// Replaces The checksum of the anchored text this one takes the place of,
	// which is the one read from the same bytes. Absent where there is none. The
	// upload is refused where those bytes have another by now.
	Replaces *string `json:"replaces,omitempty"`
	// JobId The job this text is made for: one that yields it, or the one that
	// made the resource. The knowledge base takes it from the job's holder
	// alone. Absent when the uploader adds it on their own account.
	JobId *JobId `json:"jobId,omitempty"`
	// Attempt The attempt of that job in which this is written, which its sender
	// holds. With `jobId`, and never without. In decimal digits.
	Attempt *string `json:"attempt,omitempty"`
	// Language IETF BCP 47 language tag (e.g., en, es-ES).
	Language *string `json:"language,omitempty"`
	// Instrument What this file was made with, when the uploader says: a
	// JSON-stringified array of Instrument, never empty. The knowledge base
	// records it on the event that adds the file, as the uploader's own word,
	// and the representation shows it. The display, and each other file, says
	// its own.
	Instrument *string `json:"instrument,omitempty"`
	// File The bytes, as the part carries them.
	File Binary `json:"file"`
}

type Annotation struct {
	// Context W3C Web Annotation JSON-LD context
	Context AnnotationContext `json:"@context"`
	// Type W3C Annotation type
	Type       AnnotationType `json:"type"`
	Id         AnnotationId   `json:"id"`
	Motivation Motivation     `json:"motivation"`
	// Target W3C Web Annotation target: the id of the resource annotated, when
	// the whole of it is, or an object with source and optional selector
	// (fragment)
	Target AnnotationTargetValue `json:"target"`
	// Body W3C Web Annotation body. Optional per the W3C spec — annotations
	// whose motivation alone is meaningful (highlighting) legitimately omit it.
	// Present values are either a single body or a non-empty array of bodies;
	// there is no empty array.
	Body *AnnotationBodies `json:"body,omitempty"`
	// Creator Web Annotation creator — whom the annotation was made for. DERIVED
	// by the knowledge base at write time, never accepted from an emitter (a
	// payload carrying it is refused): the verified emitter of the write, or,
	// when the write cites a job, whoever that job was for. A Person for
	// human-requested work; a Software peer for autonomous-agent work.
	Creator *Agent `json:"creator,omitempty"`
	// Created When the annotation was MADE — the authoring moment, carried from
	// the event that created it. Not when a projection happened to write it: a
	// store that rebuilds from the log must preserve this value, never restamp
	// it.
	Created  string  `json:"created"`
	Modified *string `json:"modified,omitempty"`
	// Generator Web Annotation generator — who made the annotation: the verified
	// emitter of the write, a person or software alike. DERIVED by the knowledge
	// base at write time, never accepted from an emitter (a payload carrying it
	// is refused). It is the `creator` too, unless one agent asked for the work
	// and another did it. What the maker used is `instrument`.
	Generator *Agent `json:"generator,omitempty"`
	// WasAttributedTo PROV-O wasAttributedTo — every party responsible for this
	// annotation, DERIVED by the knowledge base from `creator` and `generator`:
	// `[creator, generator]` when one agent asked for the work and another did
	// it; collapsed to the one agent when they are the same. Never accepted from
	// an emitter.
	WasAttributedTo *OneOrMoreAgents `json:"wasAttributedTo,omitempty"`
	// Instrument What the annotation was made with, each thing by its name, as
	// the write that made it states: its maker's own word, which nothing checks.
	// What a later act was done with, an edit of the body among them, is on that
	// act's own event and never here. Set by the knowledge base from the event
	// that made the annotation: a write states it beside the annotation, and one
	// that carries it here is refused. Xynolog's own member: the Web Annotation
	// model has none for it.
	Instrument *[]Instrument `json:"instrument,omitempty"`
}

// AnnotationAddedPayload Payload for mark:added domain event
type AnnotationAddedPayload struct {
	Annotation Annotation `json:"annotation"`
	// ContentChecksum SHA-256 of resource content at annotation time
	ContentChecksum *string `json:"contentChecksum,omitempty"`
	// JobId The job this annotation was added for, as the command that carried
	// it cited it. Absent where it cited none.
	JobId *JobId `json:"jobId,omitempty"`
}

// AnnotationBodies What an annotation's `body` holds: one body, or a
// non-empty list of them. There is no empty list: an annotation with nothing
// to say has no `body`.
type AnnotationBodies struct {
	union[AnnotationBodiesMember]
}

// AnnotationBodiesMember is a member of AnnotationBodies: AnnotationBody,
// AnnotationBodiesList.
type AnnotationBodiesMember interface {
	memberOfAnnotationBodies()
}

// Member is the member this value is: the one whose schema admits it.
func (u AnnotationBodies) Member() (any, error) {
	return u.member("AnnotationBodies", annotationBodiesMembers)
}

// annotationBodiesMembers is what each member of AnnotationBodies admits, and
// how a value of it is read.
var annotationBodiesMembers = []unionMember{
	{"AnnotationBody", readAs[AnnotationBody], []signature{{kind: objectKind, required: []string{"type", "value"}, fixed: []fixedValues{{"type", []any{"TextualBody"}}, {"purpose", []any{"assessing", "bookmarking", "classifying", "commenting", "describing", "editing", "highlighting", "identifying", "linking", "moderating", "questioning", "replying", "tagging"}}}}, {kind: objectKind, required: []string{"type", "source"}, fixed: []fixedValues{{"type", []any{"SpecificResource"}}, {"purpose", []any{"assessing", "bookmarking", "classifying", "commenting", "describing", "editing", "highlighting", "identifying", "linking", "moderating", "questioning", "replying", "tagging"}}}}}},
	{"AnnotationBodiesList", readAs[AnnotationBodiesList], []signature{{kind: listKind}}},
}

// AnnotationBodiesList is a AnnotationBodies that is a list.
type AnnotationBodiesList []AnnotationBody

func (AnnotationBodiesList) memberOfAnnotationBodies() {}

// AnnotationBody An annotation's body: a TextualBody carries text the
// annotation states (entity tags, descriptions, comments), a SpecificResource
// points at what it links to. Tell them apart by `type`, which is required on
// both and single-valued — a consumer never has to probe for which fields
// happen to be present.
type AnnotationBody struct {
	union[AnnotationBodyMember]
}

// AnnotationBodyMember is a member of AnnotationBody: TextualBody,
// SpecificResource.
type AnnotationBodyMember interface {
	memberOfAnnotationBody()
}

// Discriminator is the `type` this value states.
func (u AnnotationBody) Discriminator() (string, error) { return u.stated("type") }

// Member is the member this value is: the one whose schema admits it.
func (u AnnotationBody) Member() (any, error) {
	return u.member("AnnotationBody", annotationBodyMembers)
}

// annotationBodyMembers is what each member of AnnotationBody admits, and how
// a value of it is read.
var annotationBodyMembers = []unionMember{
	{"TextualBody", readAs[TextualBody], []signature{{kind: objectKind, required: []string{"type", "value"}, fixed: []fixedValues{{"type", []any{"TextualBody"}}, {"purpose", []any{"assessing", "bookmarking", "classifying", "commenting", "describing", "editing", "highlighting", "identifying", "linking", "moderating", "questioning", "replying", "tagging"}}}}}},
	{"SpecificResource", readAs[SpecificResource], []signature{{kind: objectKind, required: []string{"type", "source"}, fixed: []fixedValues{{"type", []any{"SpecificResource"}}, {"purpose", []any{"assessing", "bookmarking", "classifying", "commenting", "describing", "editing", "highlighting", "identifying", "linking", "moderating", "questioning", "replying", "tagging"}}}}}},
}

func (AnnotationBody) memberOfAnnotationBodies() {}

// AnnotationBodyUpdatedPayload Payload for mark:body-updated domain event
type AnnotationBodyUpdatedPayload struct {
	AnnotationId AnnotationId    `json:"annotationId"`
	Operations   []BodyOperation `json:"operations"`
}

// MarshalJSON writes v, each list its schema requires that Go holds as nil
// written as the empty list.
func (v AnnotationBodyUpdatedPayload) MarshalJSON() ([]byte, error) {
	type written AnnotationBodyUpdatedPayload
	v.Operations = listOf(v.Operations)
	return json.Marshal(written(v))
}

// AnnotationContext W3C Web Annotation JSON-LD context
type AnnotationContext string

// The values of AnnotationContext.
const (
	AnnotationContextHttpWwwW3OrgNsAnnoJsonld AnnotationContext = "http://www.w3.org/ns/anno.jsonld"
)

// Valid is whether e is one of AnnotationContext's values.
func (e AnnotationContext) Valid() bool {
	switch e {
	case AnnotationContextHttpWwwW3OrgNsAnnoJsonld:
		return true
	}
	return false
}

// AnnotationReference An annotation elsewhere that refers to a resource.
type AnnotationReference struct {
	Kind AnnotationReferenceKind `json:"kind"`
	// Id Reference annotation ID
	Id AnnotationId `json:"id"`
	// ResourceName Name of the resource containing the reference. Absent where
	// no description of that resource is held, and where its name is empty.
	ResourceName *string                   `json:"resourceName,omitempty"`
	Target       AnnotationReferenceTarget `json:"target"`
}

func (AnnotationReference) memberOfIncomingReference() {}
func (AnnotationReference) told() (string, string)     { return "kind", "annotation" }

type AnnotationReferenceKind string

// The values of AnnotationReferenceKind.
const (
	AnnotationReferenceKindAnnotation AnnotationReferenceKind = "annotation"
)

// Valid is whether e is one of AnnotationReferenceKind's values.
func (e AnnotationReferenceKind) Valid() bool {
	switch e {
	case AnnotationReferenceKindAnnotation:
		return true
	}
	return false
}

type AnnotationReferenceTarget struct {
	// Source ID of resource containing the reference
	Source   ResourceId                        `json:"source"`
	Selector AnnotationReferenceTargetSelector `json:"selector"`
}

type AnnotationReferenceTargetSelector struct {
	// Exact The selected text that references this resource
	Exact string `json:"exact"`
}

// AnnotationRemovedPayload Payload for mark:removed domain event
type AnnotationRemovedPayload struct {
	AnnotationId AnnotationId `json:"annotationId"`
}

// AnnotationSelector What the `selector` of a target, or of a body that links
// to a passage, holds: one W3C selector, or several of the same segment.
type AnnotationSelector struct {
	union[AnnotationSelectorMember]
}

// AnnotationSelectorMember is a member of AnnotationSelector: Selector,
// AnnotationSelectorList.
type AnnotationSelectorMember interface {
	memberOfAnnotationSelector()
}

// Member is the member this value is: the one whose schema admits it.
func (u AnnotationSelector) Member() (any, error) {
	return u.member("AnnotationSelector", annotationSelectorMembers)
}

// annotationSelectorMembers is what each member of AnnotationSelector admits,
// and how a value of it is read.
var annotationSelectorMembers = []unionMember{
	{"Selector", readAs[Selector], []signature{{kind: objectKind, required: []string{"type", "start", "end"}, fixed: []fixedValues{{"type", []any{"TextPositionSelector"}}}}, {kind: objectKind, required: []string{"type", "exact"}, fixed: []fixedValues{{"type", []any{"TextQuoteSelector"}}}}, {kind: objectKind, required: []string{"type", "value"}, fixed: []fixedValues{{"type", []any{"SvgSelector"}}}}, {kind: objectKind, required: []string{"type", "value"}, fixed: []fixedValues{{"type", []any{"FragmentSelector"}}}}}},
	{"AnnotationSelectorList", readAs[AnnotationSelectorList], []signature{{kind: listKind}}},
}

// AnnotationSelectorList is a AnnotationSelector that is a list.
type AnnotationSelectorList []Selector

func (AnnotationSelectorList) memberOfAnnotationSelector() {}

// AnnotationTarget W3C Web Annotation target object - source is required,
// selector is optional
type AnnotationTarget struct {
	// Type Stated by the annotation of a span: the target is a part of its
	// source, which the selector picks out. An annotation of a resource as a
	// whole states none.
	Type *AnnotationTargetType `json:"type,omitempty"`
	// Source The id of the resource being annotated
	Source ResourceId `json:"source"`
	// Selector Optional selector to identify a specific segment of the source
	// resource
	Selector *AnnotationSelector `json:"selector,omitempty"`
}

func (AnnotationTarget) memberOfAnnotationTargetValue() {}

// AnnotationTargetType Stated by the annotation of a span: the target is a
// part of its source, which the selector picks out. An annotation of a
// resource as a whole states none.
type AnnotationTargetType string

// The values of AnnotationTargetType.
const (
	AnnotationTargetTypeSpecificResource AnnotationTargetType = "SpecificResource"
)

// Valid is whether e is one of AnnotationTargetType's values.
func (e AnnotationTargetType) Valid() bool {
	switch e {
	case AnnotationTargetTypeSpecificResource:
		return true
	}
	return false
}

// AnnotationTargetValue W3C Web Annotation target: the id of the resource
// annotated, when the whole of it is, or an object with source and optional
// selector (fragment)
type AnnotationTargetValue struct {
	union[AnnotationTargetValueMember]
}

// AnnotationTargetValueMember is a member of AnnotationTargetValue:
// ResourceId, AnnotationTarget.
type AnnotationTargetValueMember interface {
	memberOfAnnotationTargetValue()
}

// Member is the member this value is: the one whose schema admits it.
func (u AnnotationTargetValue) Member() (any, error) {
	return u.member("AnnotationTargetValue", annotationTargetValueMembers)
}

// annotationTargetValueMembers is what each member of AnnotationTargetValue
// admits, and how a value of it is read.
var annotationTargetValueMembers = []unionMember{
	{"ResourceId", readAs[ResourceId], []signature{{kind: textKind}}},
	{"AnnotationTarget", readAs[AnnotationTarget], []signature{{kind: objectKind, required: []string{"source"}, fixed: []fixedValues{{"type", []any{"SpecificResource"}}}}}},
}

// AnnotationType W3C Annotation type
type AnnotationType string

// The values of AnnotationType.
const (
	AnnotationTypeAnnotation AnnotationType = "Annotation"
)

// Valid is whether e is one of AnnotationType's values.
func (e AnnotationType) Valid() bool {
	switch e {
	case AnnotationTypeAnnotation:
		return true
	}
	return false
}

// AnnotationsMade What a job made that annotates a resource.
type AnnotationsMade struct {
	// Annotations How many annotations were added for the job and are still
	// there. One that was there already was not added for it, so a job asked for
	// twice makes none the second time.
	Annotations int `json:"annotations"`
}

func (AnnotationsMade) memberOfJobMade() {}

// ApiVersion The group and version of the control API. Every request's params
// state it; a launcher refuses a version it does not speak with
// control.unsupported-api-version, and names the ones it does.
type ApiVersion string

// The values of ApiVersion.
const (
	ApiVersionControlXynologOrgV1alpha1 ApiVersion = "control.xynolog.org/v1alpha1"
)

// Valid is whether e is one of ApiVersion's values.
func (e ApiVersion) Valid() bool {
	switch e {
	case ApiVersionControlXynologOrgV1alpha1:
		return true
	}
	return false
}

// ArchivistConfig Everything the Archivist reads at boot: nothing in it is
// defaulted by the Archivist. The launcher writes it for the Archivist it
// starts, from the knowledge base's stack documents, and the Archivist reads
// it from the path its `--config` flag names (its image passes
// `/etc/xynolog/archivist.json`). Started without `--config`, or with a path
// that names no file, the Archivist refuses to start and says which. No
// secret is a value here. What the knowledge base says of itself is not here
// either: its name, its `site.domain` and its `git.sync` are read from the
// committed project file of the tree at `root`. The Archivist's other inputs
// are the environment variables
// definitions/tables/service_environment/variables.ml lists for it. A
// document that is not this schema's is refused at boot, by its first fault
// (definitions/tables/service_environment/boot_refusals.ml's `invalid`).
type ArchivistConfig struct {
	// GatewayUrl The URL the Archivist reaches the gateway at: its only route to
	// the bus.
	GatewayUrl string `json:"gatewayUrl"`
	// Identity The issuer the Archivist's service account signs in at, and whose
	// tokens it admits callers of its HTTP surface by.
	Identity ServiceIdentity `json:"identity"`
	// Root The knowledge base's working tree: the directory holding its folder
	// (definitions/tables/archivist/layout.ml). The event log, the content and
	// the committed config are under it.
	Root string `json:"root"`
	// StateHome The state volume, this knowledge base's alone: the Archivist
	// keeps the knowledge base's views and projections in it, at its top.
	StateHome string           `json:"stateHome"`
	Engines   ArchivistEngines `json:"engines"`
	// Port The port the Archivist's HTTP surface answers on, `/health` included.
	Port int `json:"port"`
	// SkipRebuild Whether the Archivist serves the views it finds at boot
	// instead of rebuilding them from the event log first.
	SkipRebuild bool `json:"skipRebuild"`
	// Staging The bounds on how far the staging driver may run behind the
	// working tree, in milliseconds. A knowledge base that does not sync git
	// stages nothing, and reads neither.
	Staging   ArchivistConfigStaging `json:"staging"`
	LogLevel  LogLevel               `json:"logLevel"`
	LogFormat LogFormat              `json:"logFormat"`
}

// ArchivistConfigStaging The bounds on how far the staging driver may run
// behind the working tree, in milliseconds. A knowledge base that does not
// sync git stages nothing, and reads neither.
type ArchivistConfigStaging struct {
	// FlushMs The quiet period after the last change before pending changes are
	// staged.
	FlushMs int `json:"flushMs"`
	// MaxWaitMs The longest a change waits to be staged while others keep
	// arriving, measured from the oldest pending change.
	MaxWaitMs int `json:"maxWaitMs"`
}

// ArchivistDefaultEntityTypes
// definitions/tables/archivist/default_entity_types.ml: the entity types an
// Archivist seeds, in the order it seeds them.
type ArchivistDefaultEntityTypes struct {
	// Comment The rule the table states, in prose.
	Comment string `json:"$comment"`
	// EntityTypes The default entity types, in seed order.
	EntityTypes []string `json:"entityTypes"`
}

// MarshalJSON writes v, each list its schema requires that Go holds as nil
// written as the empty list.
func (v ArchivistDefaultEntityTypes) MarshalJSON() ([]byte, error) {
	type written ArchivistDefaultEntityTypes
	v.EntityTypes = listOf(v.EntityTypes)
	return json.Marshal(written(v))
}

// ArchivistDerived definitions/tables/archivist/derived.ml: each kind of file
// the Archivist makes of the record, in its state directory, and can make
// again.
type ArchivistDerived struct {
	// Comment The rule the table states, in prose.
	Comment string `json:"$comment"`
	// Files Each kind of derived file, by its name.
	Files ArchivistDerivedFiles `json:"files"`
	// Holes What fills each part of a path that is in braces.
	Holes []PathHole `json:"holes"`
}

// MarshalJSON writes v, each list its schema requires that Go holds as nil
// written as the empty list.
func (v ArchivistDerived) MarshalJSON() ([]byte, error) {
	type written ArchivistDerived
	v.Holes = listOf(v.Holes)
	return json.Marshal(written(v))
}

// ArchivistDerivedFiles Each kind of derived file, by its name.
type ArchivistDerivedFiles struct {
	View        DerivedFile `json:"view"`
	EntityTypes DerivedFile `json:"entityTypes"`
	TagSchemas  DerivedFile `json:"tagSchemas"`
	Profiles    DerivedFile `json:"profiles"`
	StorageUri  DerivedFile `json:"storageUri"`
}

// ArchivistEngines The engine for each job and each Librarian actor, behind
// `browse:engines`: a provider and a model, and no credential. It is the
// knowledge base's Inference document's `engines` as they stand, with no
// fallback, so a job or an actor absent here has no engine.
type ArchivistEngines struct {
	// Jobs The engine each job is done with when software does it, keyed as a
	// job description is: by `jobType`, for `mark` by motivation, and for
	// `yield` by what is yielded.
	Jobs ArchivistEnginesJobs `json:"jobs"`
	// Actors The engine each Librarian actor that calls a model asks.
	Actors ArchivistEnginesActors `json:"actors"`
}

// ArchivistEnginesActors The engine each Librarian actor that calls a model
// asks.
type ArchivistEnginesActors struct {
	Gatherer *Engine `json:"gatherer,omitempty"`
	Matcher  *Engine `json:"matcher,omitempty"`
}

// ArchivistEnginesJobs The engine each job is done with when software does
// it, keyed as a job description is: by `jobType`, for `mark` by motivation,
// and for `yield` by what is yielded.
type ArchivistEnginesJobs struct {
	// Mark The engine for `mark` jobs of each motivation.
	Mark *ArchivistEnginesJobsMark `json:"mark,omitempty"`
	// Yield The engine for `yield` jobs of each thing a model yields.
	Yield *ArchivistEnginesJobsYield `json:"yield,omitempty"`
}

// ArchivistEnginesJobsMark The engine for `mark` jobs of each motivation.
type ArchivistEnginesJobsMark struct {
	Highlighting *Engine `json:"highlighting,omitempty"`
	Commenting   *Engine `json:"commenting,omitempty"`
	Assessing    *Engine `json:"assessing,omitempty"`
	Linking      *Engine `json:"linking,omitempty"`
	Tagging      *Engine `json:"tagging,omitempty"`
}

// ArchivistEnginesJobsYield The engine for `yield` jobs of each thing a model
// yields.
type ArchivistEnginesJobsYield struct {
	Resource *Engine `json:"resource,omitempty"`
}

// ArchivistEventsResponse A page of one stream's events from one sequence
// number, inclusive, in log order, and the sequence number of the stream's
// last event: the Archivist's answer to `GET /events/` and a stream's name.
type ArchivistEventsResponse struct {
	Events []StoredEventResponse `json:"events"`
	// LastSequence The sequence number of the stream's last event when it was
	// read: 0 for a stream with none, and for one that is not there. More events
	// follow the page while its last event's number is below it.
	LastSequence int `json:"lastSequence"`
}

// MarshalJSON writes v, each list its schema requires that Go holds as nil
// written as the empty list.
func (v ArchivistEventsResponse) MarshalJSON() ([]byte, error) {
	type written ArchivistEventsResponse
	v.Events = listOf(v.Events)
	return json.Marshal(written(v))
}

// ArchivistHealth The Archivist's liveness answer: it serves, and the actors
// it hosts.
type ArchivistHealth struct {
	Status ArchivistHealthStatus `json:"status"`
	// Actors The record actors this process hosts: each of the enum's, once, in
	// the order the enum lists them.
	Actors []ArchivistHealthActorsItem `json:"actors"`
}

// MarshalJSON writes v, each list its schema requires that Go holds as nil
// written as the empty list.
func (v ArchivistHealth) MarshalJSON() ([]byte, error) {
	type written ArchivistHealth
	v.Actors = listOf(v.Actors)
	return json.Marshal(written(v))
}

type ArchivistHealthActorsItem string

// The values of ArchivistHealthActorsItem.
const (
	ArchivistHealthActorsItemStower            ArchivistHealthActorsItem = "stower"
	ArchivistHealthActorsItemBrowser           ArchivistHealthActorsItem = "browser"
	ArchivistHealthActorsItemCloneTokenManager ArchivistHealthActorsItem = "cloneTokenManager"
)

// Valid is whether e is one of ArchivistHealthActorsItem's values.
func (e ArchivistHealthActorsItem) Valid() bool {
	switch e {
	case ArchivistHealthActorsItemStower, ArchivistHealthActorsItemBrowser, ArchivistHealthActorsItemCloneTokenManager:
		return true
	}
	return false
}

type ArchivistHealthStatus string

// The values of ArchivistHealthStatus.
const (
	ArchivistHealthStatusOk ArchivistHealthStatus = "ok"
)

// Valid is whether e is one of ArchivistHealthStatus's values.
func (e ArchivistHealthStatus) Valid() bool {
	switch e {
	case ArchivistHealthStatusOk:
		return true
	}
	return false
}

// ArchivistLayout definitions/tables/archivist/layout.ml: what a knowledge
// base's folder is called, and every kind of file in it.
type ArchivistLayout struct {
	// Comment The rule the table states, in prose.
	Comment string `json:"$comment"`
	// Folder What a knowledge base's folder is called. It is at the top of the
	// working tree.
	Folder string `json:"folder"`
	// Files Every kind of file in the folder, by its name. A file there that is
	// of none of them is no part of a knowledge base.
	Files ArchivistLayoutFiles `json:"files"`
	// Holes What fills each part of a path that is in braces.
	Holes []PathHole `json:"holes"`
	// StackDirectory The directory the stack's documents are in, from the root
	// of the working tree. The launcher reads them, and the Archivist does not.
	StackDirectory string `json:"stackDirectory"`
	// Streams Each kind of stream the record has, as
	// definitions/tables/bus/registry.ml says which kind an event is in: what a
	// stream of it is called, and its directory.
	Streams ArchivistLayoutStreams `json:"streams"`
	// EventFile The files of a stream.
	EventFile ArchivistLayoutEventFile `json:"eventFile"`
}

// MarshalJSON writes v, each list its schema requires that Go holds as nil
// written as the empty list.
func (v ArchivistLayout) MarshalJSON() ([]byte, error) {
	type written ArchivistLayout
	v.Holes = listOf(v.Holes)
	return json.Marshal(written(v))
}

// ArchivistLayoutEventFile The files of a stream.
type ArchivistLayoutEventFile struct {
	// Name A file's name, `{number}` its number in `digits` decimal digits.
	Name string `json:"name"`
	// Digits How many decimal digits a file's number is written in, with leading
	// zeros.
	Digits int `json:"digits"`
	// First The first file's number. It is created, empty, with the stream's
	// directory.
	First int `json:"first"`
	// MaxEvents The most events a file holds.
	MaxEvents int `json:"maxEvents"`
}

// ArchivistLayoutFiles Every kind of file in the folder, by its name. A file
// there that is of none of them is no part of a knowledge base.
type ArchivistLayoutFiles struct {
	ProjectFile        KnowledgeBaseFile `json:"projectFile"`
	KnowledgeBase      KnowledgeBaseFile `json:"knowledgeBase"`
	KnowledgeIndex     KnowledgeBaseFile `json:"knowledgeIndex"`
	Inference          KnowledgeBaseFile `json:"inference"`
	ResourceEvents     KnowledgeBaseFile `json:"resourceEvents"`
	VocabularyEvents   KnowledgeBaseFile `json:"vocabularyEvents"`
	PrincipalEvents    KnowledgeBaseFile `json:"principalEvents"`
	ConversationEvents KnowledgeBaseFile `json:"conversationEvents"`
	Message            KnowledgeBaseFile `json:"message"`
	GivenText          KnowledgeBaseFile `json:"givenText"`
	AnchoredText       KnowledgeBaseFile `json:"anchoredText"`
}

// ArchivistLayoutStreams Each kind of stream the record has, as
// definitions/tables/bus/registry.ml says which kind an event is in: what a
// stream of it is called, and its directory.
type ArchivistLayoutStreams struct {
	// Resource A resource's stream.
	Resource ArchivistLayoutStreamsResource `json:"resource"`
	// Vocabulary The vocabulary's stream. There is one, so it is not sharded.
	Vocabulary ArchivistLayoutStreamsVocabulary `json:"vocabulary"`
	// Principal A person's stream, or an agent's.
	Principal ArchivistLayoutStreamsPrincipal `json:"principal"`
	// Conversation A conversation's stream. Its directory also holds the files
	// of the conversation's messages, each named by its resource's id, which is
	// no event file's name.
	Conversation ArchivistLayoutStreamsConversation `json:"conversation"`
}

// ArchivistLayoutStreamsConversation A conversation's stream. Its directory
// also holds the files of the conversation's messages, each named by its
// resource's id, which is no event file's name.
type ArchivistLayoutStreamsConversation struct {
	// Name The stream's name, as a resource's is.
	Name string `json:"name"`
	// Directory Its directory, from the root of the working tree.
	Directory string `json:"directory"`
}

// ArchivistLayoutStreamsPrincipal A person's stream, or an agent's.
type ArchivistLayoutStreamsPrincipal struct {
	// Name The stream's name, as a resource's is.
	Name string `json:"name"`
	// Directory Its directory, from the root of the working tree.
	Directory string `json:"directory"`
}

// ArchivistLayoutStreamsResource A resource's stream.
type ArchivistLayoutStreamsResource struct {
	// Name The stream's name: what follows the knowledge base's DID and a `/` in
	// a link to what it is of.
	Name string `json:"name"`
	// Directory Its directory, from the root of the working tree.
	Directory string `json:"directory"`
}

// ArchivistLayoutStreamsVocabulary The vocabulary's stream. There is one, so
// it is not sharded.
type ArchivistLayoutStreamsVocabulary struct {
	// Name The stream's name, as a resource's is.
	Name string `json:"name"`
	// Directory Its directory, from the root of the working tree.
	Directory string `json:"directory"`
}

// ArchivistMessages definitions/tables/archivist/messages.ml: the words of
// the Archivist's own refusals, and of the messages it logs that a reader
// relies on.
type ArchivistMessages struct {
	// Comment The rule the table states, in prose.
	Comment string `json:"$comment"`
	// Boot Each refusal to start of the Archivist's own, written in
	// definitions/tables/service_environment/boot_refusals.ml's `line`.
	Boot []ArchivistMessagesBootItem `json:"boot"`
	// Unsent The failure a reply that cannot be sent is answered with instead,
	// on the operation's failure channel.
	Unsent []ArchivistMessagesUnsentItem `json:"unsent"`
	// Refusals Each refusal of an operation, on the operation's failure channel.
	Refusals []ArchivistMessagesRefusalsItem `json:"refusals"`
	// Unauthorized The refusal of every route of the HTTP surface but `/health`:
	// a token that is missing, or not of the knowledge base's issuer and
	// audience, or without the service role.
	Unauthorized ArchivistMessagesUnauthorized `json:"unauthorized"`
	// Http Each other error a route of the HTTP surface answers with.
	Http []ArchivistMessagesHttpItem `json:"http"`
	// Logged Each message the Archivist logs that a reader of its output relies
	// on.
	Logged []ArchivistMessagesLoggedItem `json:"logged"`
}

// MarshalJSON writes v, each list its schema requires that Go holds as nil
// written as the empty list.
func (v ArchivistMessages) MarshalJSON() ([]byte, error) {
	type written ArchivistMessages
	v.Boot = listOf(v.Boot)
	v.Unsent = listOf(v.Unsent)
	v.Refusals = listOf(v.Refusals)
	v.Http = listOf(v.Http)
	v.Logged = listOf(v.Logged)
	return json.Marshal(written(v))
}

type ArchivistMessagesBootItem struct {
	// Name The situation's name.
	Name string `json:"name"`
	// Situation When it is written, and what fills each `{name}` of its text.
	Situation string `json:"situation"`
	// Refusal The refusal, in place of the line's `{refusal}`. A `{name}` in it
	// is filled with what the row's `situation` names, and nothing else in it
	// varies.
	Refusal string `json:"refusal"`
}

type ArchivistMessagesHttpItem struct {
	// Name The situation's name.
	Name string `json:"name"`
	// Method The route's method.
	Method ArchivistMessagesHttpItemMethod `json:"method"`
	// Route The route, as the Archivist's API names its path.
	Route  string     `json:"route"`
	Status HttpStatus `json:"status"`
	// Code The body's `code`, where it carries one.
	Code *string `json:"code,omitempty"`
	// Situation When it is written, and what fills each `{name}` of its text.
	Situation string `json:"situation"`
	// Error The body's `error`. A `{name}` in it is filled with what the row's
	// `situation` names, and nothing else in it varies.
	Error string `json:"error"`
}

// ArchivistMessagesHttpItemMethod The route's method.
type ArchivistMessagesHttpItemMethod string

// The values of ArchivistMessagesHttpItemMethod.
const (
	ArchivistMessagesHttpItemMethodGET  ArchivistMessagesHttpItemMethod = "GET"
	ArchivistMessagesHttpItemMethodPUT  ArchivistMessagesHttpItemMethod = "PUT"
	ArchivistMessagesHttpItemMethodPOST ArchivistMessagesHttpItemMethod = "POST"
)

// Valid is whether e is one of ArchivistMessagesHttpItemMethod's values.
func (e ArchivistMessagesHttpItemMethod) Valid() bool {
	switch e {
	case ArchivistMessagesHttpItemMethodGET, ArchivistMessagesHttpItemMethodPUT, ArchivistMessagesHttpItemMethodPOST:
		return true
	}
	return false
}

type ArchivistMessagesLoggedItem struct {
	// Name The situation's name.
	Name  string   `json:"name"`
	Level LogLevel `json:"level"`
	// Situation When it is written, and what fills each `{name}` of its text.
	Situation string `json:"situation"`
	// Message The line's message, word for word.
	Message string `json:"message"`
	// Fields The fields the line is logged with whose form is stated, by name:
	// each a text whose `{name}` is filled as the row's `situation` says. The
	// line may carry others.
	Fields map[string]string `json:"fields"`
}

type ArchivistMessagesRefusalsItem struct {
	// Name The situation's name.
	Name string `json:"name"`
	// Operations The operations it refuses: requests of
	// definitions/tables/bus/registry.ml's operations that the Archivist
	// answers. `{channel}` in the message is the one refused.
	Operations []string `json:"operations"`
	// Code Machine-readable failure class, for consumers that must BRANCH on why
	// a command failed rather than log it. Optional and deliberately sparse:
	// absent means 'no class declared', and every existing failure stays that
	// way. An enum rather than a free string so the vocabulary has an owner — an
	// unconstrained code is a mirror with no gate, and adding one should be a
	// deliberate spec change. `message` remains the human-readable text and is
	// unaffected. Members: `peer-unavailable` — the channel this command was
	// sent on has no subscriber, i.e. the service that answers it has not
	// connected yet, or it could not reach or write what it needs for an answer:
	// the record, or its own store. Transient by nature, which is what
	// distinguishes it from a refusal: retrying is the correct response.
	// `not-found` — what this command named is not here: a resource, or an
	// annotation on one, that this knowledge base as the Archivist holds it does
	// not have, or a job the queue has no record of. A verdict, not a symptom,
	// so unlike `peer-unavailable` retrying is pointless. Of
	// `browse:resource-requested` it is never the answer of a view that is
	// missing or behind, so a consumer may act destructively on that one (the
	// SDK deletes a restored tab). Absence is not denial: a future 'exists, but
	// not for you' must travel as its own code, never as this one.
	// `not-registered` — a `job:claim` for a worker that its account has not
	// registered, or no longer. Registering again mends it. `none-pending` — a
	// declined claim, not an error: the queue has no job that the worker takes.
	// Nothing went wrong; the one code a consumer PARKS on, meaning 'nothing to
	// do until a job is announced'. Emitted by `job:claim` only.
	Code *CommandErrorCode `json:"code,omitempty"`
	// Situation When it is written, and what fills each `{name}` of its text.
	Situation string `json:"situation"`
	// Message The failure's `message`. A `{name}` in it is filled with what the
	// row's `situation` names, and nothing else in it varies.
	Message string `json:"message"`
}

// MarshalJSON writes v, each list its schema requires that Go holds as nil
// written as the empty list.
func (v ArchivistMessagesRefusalsItem) MarshalJSON() ([]byte, error) {
	type written ArchivistMessagesRefusalsItem
	v.Operations = listOf(v.Operations)
	return json.Marshal(written(v))
}

// ArchivistMessagesUnauthorized The refusal of every route of the HTTP
// surface but `/health`: a token that is missing, or not of the knowledge
// base's issuer and audience, or without the service role.
type ArchivistMessagesUnauthorized struct {
	Status HttpStatus `json:"status"`
	// Error The body's `error`.
	Error string `json:"error"`
	// Presented The `WWW-Authenticate` header when a token was presented.
	Presented string `json:"presented"`
	// Absent The `WWW-Authenticate` header when none was.
	Absent string `json:"absent"`
}

type ArchivistMessagesUnsentItem struct {
	// Name The situation's name.
	Name string `json:"name"`
	// Situation When it is written, and what fills each `{name}` of its text.
	Situation string `json:"situation"`
	// Message The failure's `message`. A `{name}` in it is filled with what the
	// row's `situation` names, and nothing else in it varies.
	Message string `json:"message"`
}

// ArchivistStream One stream of the record, by its name, and where it stands:
// the sequence number of its last event.
type ArchivistStream struct {
	Name ArchivistStreamName `json:"name"`
	// LastSequence The sequence number of the stream's last event when it was
	// read.
	LastSequence int `json:"lastSequence"`
}

// ArchivistStreamName What a stream of the record is called, by what it is
// of: `resources/` and a resource's id, `vocabulary`, `principals/` and the
// DID of a person or an agent, as it is spelled, or `conversations/` and a
// conversation's id. `xyno:`, the knowledge base's DID, `/` and this name are
// the link to what the stream is of. Its pattern is `streams` in
// definitions/tables/archivist/layout.ml: each kind's `name`, its id's own
// pattern in place of the id.
type ArchivistStreamName string

// ArchivistStreamsResponse Every stream of the event log that holds an event,
// of whatever kind, each by its name with the sequence number of its last
// event, in no order: the Archivist's answer to `GET /events`.
type ArchivistStreamsResponse struct {
	Streams []ArchivistStream `json:"streams"`
}

// MarshalJSON writes v, each list its schema requires that Go holds as nil
// written as the empty list.
func (v ArchivistStreamsResponse) MarshalJSON() ([]byte, error) {
	type written ArchivistStreamsResponse
	v.Streams = listOf(v.Streams)
	return json.Marshal(written(v))
}

// AssessingJobParams What an assessing job takes: passages of the resource
// are marked, each with an assessment of it.
type AssessingJobParams struct {
	Motivation AssessingJobParamsMotivation `json:"motivation"`
	// Instructions What to look for, in the caller's words. Added to the prompt.
	Instructions *string `json:"instructions,omitempty"`
	// Tone The stance the assessments are written from.
	Tone *AssessingJobParamsTone `json:"tone,omitempty"`
	// Density How many annotations to aim for per 2000 words of the resource.
	Density *float64 `json:"density,omitempty"`
	// Language The language the annotations' own text is written in. BCP 47.
	Language *string `json:"language,omitempty"`
	// SourceLanguage The language of the resource being read. BCP 47.
	SourceLanguage *string `json:"sourceLanguage,omitempty"`
}

func (AssessingJobParams) memberOfMarkJobParams() {}
func (AssessingJobParams) told() (string, string) { return "motivation", "assessing" }

type AssessingJobParamsMotivation string

// The values of AssessingJobParamsMotivation.
const (
	AssessingJobParamsMotivationAssessing AssessingJobParamsMotivation = "assessing"
)

// Valid is whether e is one of AssessingJobParamsMotivation's values.
func (e AssessingJobParamsMotivation) Valid() bool {
	switch e {
	case AssessingJobParamsMotivationAssessing:
		return true
	}
	return false
}

// AssessingJobParamsTone The stance the assessments are written from.
type AssessingJobParamsTone string

// The values of AssessingJobParamsTone.
const (
	AssessingJobParamsToneAnalytical   AssessingJobParamsTone = "analytical"
	AssessingJobParamsToneCritical     AssessingJobParamsTone = "critical"
	AssessingJobParamsToneBalanced     AssessingJobParamsTone = "balanced"
	AssessingJobParamsToneConstructive AssessingJobParamsTone = "constructive"
)

// Valid is whether e is one of AssessingJobParamsTone's values.
func (e AssessingJobParamsTone) Valid() bool {
	switch e {
	case AssessingJobParamsToneAnalytical, AssessingJobParamsToneCritical, AssessingJobParamsToneBalanced, AssessingJobParamsToneConstructive:
		return true
	}
	return false
}

// AssignedJobAppend A `job:assigned` to append.
type AssignedJobAppend struct {
	Type    AssignedJobAppendType `json:"type"`
	Payload JobAssignedPayload    `json:"payload"`
}

func (AssignedJobAppend) memberOfJobAppendEvent() {}
func (AssignedJobAppend) told() (string, string)  { return "type", "job:assigned" }

type AssignedJobAppendType string

// The values of AssignedJobAppendType.
const (
	AssignedJobAppendTypeJobAssigned AssignedJobAppendType = "job:assigned"
)

// Valid is whether e is one of AssignedJobAppendType's values.
func (e AssignedJobAppendType) Valid() bool {
	switch e {
	case AssignedJobAppendTypeJobAssigned:
		return true
	}
	return false
}

// AttributedEvent A persisted event as a history reply carries it: the stored
// event, and the agent its `userId` identifies. The agent is derived when the
// reply is made — the DID read into a Person or a Software agent, and its
// `name` filled in from the knowledge base's profiles — and is stored
// nowhere. An agent with no profile carries no `name`.
type AttributedEvent struct {
	// Id Unique event ID (UUID)
	Id string `json:"id"`
	// Type Event type (flow verb name, e.g. mark:added)
	Type string `json:"type"`
	// Timestamp When the event occurred
	Timestamp string `json:"timestamp"`
	// UserId DID of the user who triggered the event
	UserId UserId `json:"userId"`
	// Instrument What the emitter did this with, each thing by its name, as the
	// command or upload that appended this event states it: their own word,
	// which nothing checks. Who they are, `userId`, is verified. Absent when
	// they stated nothing, and on an event no emitter's command appended.
	Instrument *[]Instrument `json:"instrument,omitempty"`
	// ResourceId The resource whose stream the event is in. Absent from an event
	// of any other stream.
	ResourceId *ResourceId `json:"resourceId,omitempty"`
	// Version Event schema version
	Version int `json:"version"`
	// Payload Event-type-specific payload
	Payload  map[string]any `json:"payload"`
	Metadata EventMetadata  `json:"metadata"`
	// Agent Who `userId` is.
	Agent Agent `json:"agent"`
}

// AuthLoginParams auth.login's params.
type AuthLoginParams struct {
	// ApiVersion The version of the control API the request is written to.
	ApiVersion ApiVersion `json:"apiVersion"`
	// Target Which knowledge base's stack. Absent: the one the command line
	// chooses, standing where the control server was started.
	Target *Target `json:"target,omitempty"`
	// Runtime Keep to the local stacks, as --runtime does.
	Runtime *Runtime `json:"runtime,omitempty"`
}

// AuthLoginResult A completed sign-in, kept in the launcher's sign-in store.
// No token is in it.
type AuthLoginResult struct {
	// Key The stack's key in the sign-in store.
	Key string `json:"key"`
	// Who Who the gateway says is signed in: their email, else their DID.
	Who string `json:"who"`
	// Issuer The issuer the knowledge base named, where the person signed in.
	Issuer string `json:"issuer"`
}

// AuthLogoutParams auth.logout's params.
type AuthLogoutParams struct {
	// ApiVersion The version of the control API the request is written to.
	ApiVersion ApiVersion `json:"apiVersion"`
	// Target Which knowledge base's stack. Absent: the one the command line
	// chooses, standing where the control server was started.
	Target *Target `json:"target,omitempty"`
	// Runtime Keep to the local stacks, as --runtime does.
	Runtime *Runtime `json:"runtime,omitempty"`
}

// AuthLogoutResult The launcher's session for a stack, ended. Desktop's own
// session is not touched.
type AuthLogoutResult struct {
	// Key The stack's key in the sign-in store. Absent when no stack is
	// recorded.
	Key *string `json:"key,omitempty"`
	// WasSignedIn Whether a session was stored. false: nothing was done.
	WasSignedIn bool `json:"wasSignedIn"`
	// Revoked Whether the issuer revoked the session's refresh token. false with
	// wasSignedIn: the local token is forgotten, and the refresh token stays
	// valid at the issuer until it expires.
	Revoked bool `json:"revoked"`
}

// BeckonFocusEvent Emitted to draw attention to a resource: to one of its
// annotations, or, with no annotation, to the resource as a whole. The
// resource is always named. A focus on an annotation scrolls a viewer showing
// that resource to it, and a viewer showing a different resource ignores it —
// a deliberate ignore rather than a silent no-op. A focus on the resource as
// a whole brings that resource forward, opened if it is not open, at its top.
type BeckonFocusEvent struct {
	AnnotationId *AnnotationId `json:"annotationId,omitempty"`
	// ResourceId The resource this focus applies to, always named. With an
	// annotation it is a guard: a viewer showing a different resource ignores
	// the event. With none it is the resource the focus brings forward.
	ResourceId ResourceId `json:"resourceId"`
}

// BeckonHoverEvent Emitted when an annotation is hovered over for beckoning
type BeckonHoverEvent struct {
	AnnotationId *AnnotationId `json:"annotationId"`
}

// BeckonSparkleEvent Emitted when a sparkle effect is triggered on an
// annotation
type BeckonSparkleEvent struct {
	AnnotationId AnnotationId `json:"annotationId"`
}

// BeginAuthorizationOptions What starting an authorization-code grant is
// told: the knowledge base to sign in to, where the issuer sends the person
// back, and, re-authenticating, which registered knowledge base it is and
// what the person believed they chose.
type BeginAuthorizationOptions struct {
	Target HttpEndpoint `json:"target"`
	// RedirectUri Where the issuer sends the person back to.
	RedirectUri string `json:"redirectUri"`
	// KbId The registered knowledge base being re-authenticated, rather than a
	// new address connected to.
	KbId *string `json:"kbId,omitempty"`
	// ExpectedDid The knowledge base's DID the person believed they chose:
	// verified after, never assumed.
	ExpectedDid *KbDid `json:"expectedDid,omitempty"`
	// ExpectedName The knowledge base's name the person believed they chose:
	// verified after, never assumed.
	ExpectedName *string `json:"expectedName,omitempty"`
}

// Binary Bytes held whole: all of them at once, read as often as wanted. In
// JSON, the standard base64 of the bytes, padded (RFC 4648 section 4), as
// definitions/tables/json/binary_cases.ml states it.
type Binary []byte

// BindBodyOperation One edit to a linking annotation's body list: add or
// remove a body item, or replace an existing one.
type BindBodyOperation struct {
	// Op The type of body operation
	Op BindBodyOperationOp `json:"op"`
	// Item Body item for add operations
	Item *AnnotationBody `json:"item,omitempty"`
	// OldItem Previous body item for replace operations
	OldItem *AnnotationBody `json:"oldItem,omitempty"`
	// NewItem Replacement body item for replace operations
	NewItem *AnnotationBody `json:"newItem,omitempty"`
}

// BindBodyOperationOp The type of body operation
type BindBodyOperationOp string

// The values of BindBodyOperationOp.
const (
	BindBodyOperationOpAdd     BindBodyOperationOp = "add"
	BindBodyOperationOpRemove  BindBodyOperationOp = "remove"
	BindBodyOperationOpReplace BindBodyOperationOp = "replace"
)

// Valid is whether e is one of BindBodyOperationOp's values.
func (e BindBodyOperationOp) Valid() bool {
	switch e {
	case BindBodyOperationOpAdd, BindBodyOperationOpRemove, BindBodyOperationOpReplace:
		return true
	}
	return false
}

// BindBodyUpdated Void success reply emitted on the bind:body-updated channel
// after bind:update-body has been applied, matched to the originating command
// by correlationId.
type BindBodyUpdated struct{}

// BindInitiateCommand Command payload sent on the bind:initiate bus channel
// to start a bind flow.
type BindInitiateCommand struct {
	// AnnotationId Branded AnnotationId of the annotation being bound
	AnnotationId AnnotationId `json:"annotationId"`
	// ResourceId Branded ResourceId of the resource being bound to
	ResourceId ResourceId `json:"resourceId"`
	// DefaultTitle Default title for the bound annotation
	DefaultTitle string `json:"defaultTitle"`
	// EntityTypes Entity types to associate with the annotation
	EntityTypes []string `json:"entityTypes"`
}

// MarshalJSON writes v, each list its schema requires that Go holds as nil
// written as the empty list.
func (v BindInitiateCommand) MarshalJSON() ([]byte, error) {
	type written BindInitiateCommand
	v.EntityTypes = listOf(v.EntityTypes)
	return json.Marshal(written(v))
}

// BindUpdateBodyCommand Command payload sent on the bind:update-body bus
// channel to modify annotation bodies.
type BindUpdateBodyCommand struct {
	// UserId Authenticated user's DID, injected by the /bus/emit gateway.
	// Clients do not set this.
	UserId *UserId `json:"_userId,omitempty"`
	// Instrument What the emitter does this with, each thing by its name, when
	// they say: a model, an application, a pen. The knowledge base records it on
	// each event this command appends, beside the emitter's DID, as their own
	// word. Unlike `_userId`, which the gateway sets, nothing checks it.
	Instrument *[]Instrument `json:"instrument,omitempty"`
	// AnnotationId Branded AnnotationId of the annotation whose body is being
	// updated
	AnnotationId AnnotationId `json:"annotationId"`
	// ResourceId Branded ResourceId of the resource the annotation belongs to
	ResourceId ResourceId `json:"resourceId"`
	// Operations Ordered body-list edits to apply.
	Operations []BindBodyOperation `json:"operations"`
}

// MarshalJSON writes v, each list its schema requires that Go holds as nil
// written as the empty list.
func (v BindUpdateBodyCommand) MarshalJSON() ([]byte, error) {
	type written BindUpdateBodyCommand
	v.Operations = listOf(v.Operations)
	return json.Marshal(written(v))
}

// BodyOperation One change to an annotation's bodies: a body added, a body
// removed, or one body replaced by another.
type BodyOperation struct {
	union[BodyOperationMember]
}

// BodyOperationMember is a member of BodyOperation: BodyOperationAdd,
// BodyOperationRemove, BodyOperationReplace.
type BodyOperationMember interface {
	memberOfBodyOperation()
}

// Member is the member this value is: the one whose schema admits it.
func (u BodyOperation) Member() (any, error) { return u.member("BodyOperation", bodyOperationMembers) }

// bodyOperationMembers is what each member of BodyOperation admits, and how a
// value of it is read.
var bodyOperationMembers = []unionMember{
	{"BodyOperationAdd", readAs[BodyOperationAdd], []signature{{kind: objectKind, required: []string{"op", "item"}, fixed: []fixedValues{{"op", []any{"add"}}}}}},
	{"BodyOperationRemove", readAs[BodyOperationRemove], []signature{{kind: objectKind, required: []string{"op", "item"}, fixed: []fixedValues{{"op", []any{"remove"}}}}}},
	{"BodyOperationReplace", readAs[BodyOperationReplace], []signature{{kind: objectKind, required: []string{"op", "oldItem", "newItem"}, fixed: []fixedValues{{"op", []any{"replace"}}}}}},
}

type BodyOperationAdd struct {
	Op   BodyOperationAddOp `json:"op"`
	Item AnnotationBody     `json:"item"`
}

func (BodyOperationAdd) memberOfBodyOperation() {}

type BodyOperationAddOp string

// The values of BodyOperationAddOp.
const (
	BodyOperationAddOpAdd BodyOperationAddOp = "add"
)

// Valid is whether e is one of BodyOperationAddOp's values.
func (e BodyOperationAddOp) Valid() bool {
	switch e {
	case BodyOperationAddOpAdd:
		return true
	}
	return false
}

type BodyOperationRemove struct {
	Op   BodyOperationRemoveOp `json:"op"`
	Item AnnotationBody        `json:"item"`
}

func (BodyOperationRemove) memberOfBodyOperation() {}

type BodyOperationRemoveOp string

// The values of BodyOperationRemoveOp.
const (
	BodyOperationRemoveOpRemove BodyOperationRemoveOp = "remove"
)

// Valid is whether e is one of BodyOperationRemoveOp's values.
func (e BodyOperationRemoveOp) Valid() bool {
	switch e {
	case BodyOperationRemoveOpRemove:
		return true
	}
	return false
}

type BodyOperationReplace struct {
	Op      BodyOperationReplaceOp `json:"op"`
	OldItem AnnotationBody         `json:"oldItem"`
	NewItem AnnotationBody         `json:"newItem"`
}

func (BodyOperationReplace) memberOfBodyOperation() {}

type BodyOperationReplaceOp string

// The values of BodyOperationReplaceOp.
const (
	BodyOperationReplaceOpReplace BodyOperationReplaceOp = "replace"
)

// Valid is whether e is one of BodyOperationReplaceOp's values.
func (e BodyOperationReplaceOp) Valid() bool {
	switch e {
	case BodyOperationReplaceOpReplace:
		return true
	}
	return false
}

// BodyPurpose W3C Web Annotation body purpose vocabulary -
// https://www.w3.org/TR/annotation-vocab/#motivation
type BodyPurpose string

// The values of BodyPurpose.
const (
	BodyPurposeAssessing    BodyPurpose = "assessing"
	BodyPurposeBookmarking  BodyPurpose = "bookmarking"
	BodyPurposeClassifying  BodyPurpose = "classifying"
	BodyPurposeCommenting   BodyPurpose = "commenting"
	BodyPurposeDescribing   BodyPurpose = "describing"
	BodyPurposeEditing      BodyPurpose = "editing"
	BodyPurposeHighlighting BodyPurpose = "highlighting"
	BodyPurposeIdentifying  BodyPurpose = "identifying"
	BodyPurposeLinking      BodyPurpose = "linking"
	BodyPurposeModerating   BodyPurpose = "moderating"
	BodyPurposeQuestioning  BodyPurpose = "questioning"
	BodyPurposeReplying     BodyPurpose = "replying"
	BodyPurposeTagging      BodyPurpose = "tagging"
)

// Valid is whether e is one of BodyPurpose's values.
func (e BodyPurpose) Valid() bool {
	switch e {
	case BodyPurposeAssessing, BodyPurposeBookmarking, BodyPurposeClassifying, BodyPurposeCommenting, BodyPurposeDescribing, BodyPurposeEditing, BodyPurposeHighlighting, BodyPurposeIdentifying, BodyPurposeLinking, BodyPurposeModerating, BodyPurposeQuestioning, BodyPurposeReplying, BodyPurposeTagging:
		return true
	}
	return false
}

// BrowseAnnotationHistoryRequest Request to browse the history of an
// annotation
type BrowseAnnotationHistoryRequest struct {
	ResourceId   ResourceId   `json:"resourceId"`
	AnnotationId AnnotationId `json:"annotationId"`
}

// BrowseAnnotationHistoryResult Result of browsing annotation history
type BrowseAnnotationHistoryResult struct {
	Response GetAnnotationHistoryResponse `json:"response"`
}

// BrowseAnnotationRequest Request to browse a single annotation
type BrowseAnnotationRequest struct {
	ResourceId   ResourceId   `json:"resourceId"`
	AnnotationId AnnotationId `json:"annotationId"`
}

// BrowseAnnotationResult Result of browsing a single annotation
type BrowseAnnotationResult struct {
	Response GetAnnotationResponse `json:"response"`
}

// BrowseClickEvent An annotation was clicked — open it: the viewer selects
// its entry in the annotations panel and relays a focus signal to scroll to
// it. The annotation id is the whole address; it identifies exactly one
// annotation on exactly one resource, so no resource field is carried and
// none is needed to scope the event. Motivation is NOT on the wire either:
// the viewer derives it from the annotation the id names, so the wire states
// the fact once. A viewer that has not loaded that annotation finds nothing
// and does nothing. Emitted locally by every clickable annotation surface,
// and over the wire by a driver opening an annotation on another
// participant's screen.
type BrowseClickEvent struct {
	AnnotationId AnnotationId `json:"annotationId"`
	AnchorRect   *AnchorRect  `json:"anchorRect,omitempty"`
}

// BrowseConversationsRequest Request for a page of the knowledge base's
// conversations, the one with the latest turn first.
type BrowseConversationsRequest struct {
	// ConversationIds Which conversations to list. Absent for all of them. One
	// the knowledge base does not hold is left out.
	ConversationIds *[]ConversationId `json:"conversationIds,omitempty"`
	// Offset How many of the conversations are passed over before the page
	// begins.
	Offset *int `json:"offset,omitempty"`
	// Limit The most conversations a page has.
	Limit *int `json:"limit,omitempty"`
}

// BrowseConversationsResult Result of browsing conversations
type BrowseConversationsResult struct {
	Response ListConversationsResponse `json:"response"`
}

// BrowseDirectoryFailed The payload of `browse:directory-failed`: a
// CommandError that names the directory that could not be read.
type BrowseDirectoryFailed struct {
	// Code Machine-readable failure class, for consumers that must BRANCH on why
	// a command failed rather than log it. Optional and deliberately sparse:
	// absent means 'no class declared', and every existing failure stays that
	// way. An enum rather than a free string so the vocabulary has an owner — an
	// unconstrained code is a mirror with no gate, and adding one should be a
	// deliberate spec change. `message` remains the human-readable text and is
	// unaffected. Members: `peer-unavailable` — the channel this command was
	// sent on has no subscriber, i.e. the service that answers it has not
	// connected yet, or it could not reach or write what it needs for an answer:
	// the record, or its own store. Transient by nature, which is what
	// distinguishes it from a refusal: retrying is the correct response.
	// `not-found` — what this command named is not here: a resource, or an
	// annotation on one, that this knowledge base as the Archivist holds it does
	// not have, or a job the queue has no record of. A verdict, not a symptom,
	// so unlike `peer-unavailable` retrying is pointless. Of
	// `browse:resource-requested` it is never the answer of a view that is
	// missing or behind, so a consumer may act destructively on that one (the
	// SDK deletes a restored tab). Absence is not denial: a future 'exists, but
	// not for you' must travel as its own code, never as this one.
	// `not-registered` — a `job:claim` for a worker that its account has not
	// registered, or no longer. Registering again mends it. `none-pending` — a
	// declined claim, not an error: the queue has no job that the worker takes.
	// Nothing went wrong; the one code a consumer PARKS on, meaning 'nothing to
	// do until a job is announced'. Emitted by `job:claim` only.
	Code *CommandErrorCode `json:"code,omitempty"`
	// Message Human-readable error message
	Message string `json:"message"`
	// Details Optional additional context (stack trace, field name, etc.)
	Details *string `json:"details,omitempty"`
	// Path The path the read was asked for.
	Path string `json:"path"`
}

// BrowseDirectoryRequest Request to browse a directory listing
type BrowseDirectoryRequest struct {
	Path string                      `json:"path"`
	Sort *BrowseDirectoryRequestSort `json:"sort,omitempty"`
}

type BrowseDirectoryRequestSort string

// The values of BrowseDirectoryRequestSort.
const (
	BrowseDirectoryRequestSortName            BrowseDirectoryRequestSort = "name"
	BrowseDirectoryRequestSortMtime           BrowseDirectoryRequestSort = "mtime"
	BrowseDirectoryRequestSortAnnotationCount BrowseDirectoryRequestSort = "annotationCount"
)

// Valid is whether e is one of BrowseDirectoryRequestSort's values.
func (e BrowseDirectoryRequestSort) Valid() bool {
	switch e {
	case BrowseDirectoryRequestSortName, BrowseDirectoryRequestSortMtime, BrowseDirectoryRequestSortAnnotationCount:
		return true
	}
	return false
}

// BrowseDirectoryResult Result of browsing a directory listing
type BrowseDirectoryResult struct {
	Response BrowseDirectoryResultResponse `json:"response"`
}

// BrowseDirectoryResultResponse A listing of a directory of the working tree,
// as the Archivist answers `browse:directory-requested` with it
// (contract/ARCHIVIST.md).
type BrowseDirectoryResultResponse struct {
	// Path The directory path that was listed, relative to project root
	Path    string           `json:"path"`
	Entries []DirectoryEntry `json:"entries"`
}

// MarshalJSON writes v, each list its schema requires that Go holds as nil
// written as the empty list.
func (v BrowseDirectoryResultResponse) MarshalJSON() ([]byte, error) {
	type written BrowseDirectoryResultResponse
	v.Entries = listOf(v.Entries)
	return json.Marshal(written(v))
}

// BrowseEnginesRequest Request for the knowledge base's engines: those its
// Inference document names
type BrowseEnginesRequest struct{}

// BrowseEnginesResult The knowledge base's engines: those its Inference
// document names.
type BrowseEnginesResult struct {
	Response BrowseEnginesResultResponse `json:"response"`
}

type BrowseEnginesResultResponse struct {
	Engines []EngineEntry `json:"engines"`
}

// MarshalJSON writes v, each list its schema requires that Go holds as nil
// written as the empty list.
func (v BrowseEnginesResultResponse) MarshalJSON() ([]byte, error) {
	type written BrowseEnginesResultResponse
	v.Engines = listOf(v.Engines)
	return json.Marshal(written(v))
}

// BrowseEntityTypeClickedEvent Emitted when an entity type is clicked in the
// browse panel
type BrowseEntityTypeClickedEvent struct {
	EntityType string `json:"entityType"`
}

// BrowseEntityTypesRequest Request to browse available entity types
type BrowseEntityTypesRequest struct{}

// BrowseEntityTypesResult Result of browsing entity types
type BrowseEntityTypesResult struct {
	Response GetEntityTypesResponse `json:"response"`
}

// BrowseEventsRequest Request to browse events for a resource
type BrowseEventsRequest struct {
	ResourceId ResourceId `json:"resourceId"`
	Type       *string    `json:"type,omitempty"`
	UserId     *UserId    `json:"userId,omitempty"`
	Limit      *int       `json:"limit,omitempty"`
}

// BrowseEventsResult Result of browsing events for a resource
type BrowseEventsResult struct {
	Response GetEventsResponse `json:"response"`
}

// BrowseExternalNavigateEvent Emitted when navigation to an external URL is
// requested
type BrowseExternalNavigateEvent struct {
	Url        string      `json:"url"`
	ResourceId *ResourceId `json:"resourceId,omitempty"`
}

// BrowseKbRequest Request for the knowledge base's description of itself
type BrowseKbRequest struct{}

// BrowseKbResult Result of browse:kb-requested
type BrowseKbResult struct {
	Response KbDescription `json:"response"`
}

// BrowseLinkClickedEvent Emitted when a link is clicked in the browse panel
type BrowseLinkClickedEvent struct {
	Href  string  `json:"href"`
	Label *string `json:"label,omitempty"`
}

// BrowsePanelOpenEvent Emitted when a browse panel is opened
type BrowsePanelOpenEvent struct {
	Panel                string        `json:"panel"`
	ScrollToAnnotationId *AnnotationId `json:"scrollToAnnotationId,omitempty"`
	Motivation           *Motivation   `json:"motivation,omitempty"`
	AnchorRect           *AnchorRect   `json:"anchorRect,omitempty"`
}

// BrowsePanelToggleEvent Emitted when a browse panel is toggled
type BrowsePanelToggleEvent struct {
	Panel string `json:"panel"`
}

// BrowseProfilesRequest Asks who some principals are, or who everybody is
// that the knowledge base knows by name.
type BrowseProfilesRequest struct {
	// Dids The principals asked after. A reader that has more asks in parts.
	// Absent: everybody.
	Dids *[]UserId `json:"dids,omitempty"`
}

// BrowseProfilesResult The principals asked after, or everybody, each with
// the name the knowledge base knows them by. One it knows no name of is
// absent.
type BrowseProfilesResult struct {
	Response BrowseProfilesResultResponse `json:"response"`
}

type BrowseProfilesResultResponse struct {
	// Profiles Each a person or a program, in the order of their DIDs' bytes.
	Profiles []Agent `json:"profiles"`
}

// MarshalJSON writes v, each list its schema requires that Go holds as nil
// written as the empty list.
func (v BrowseProfilesResultResponse) MarshalJSON() ([]byte, error) {
	type written BrowseProfilesResultResponse
	v.Profiles = listOf(v.Profiles)
	return json.Marshal(written(v))
}

// BrowseResourceCloseEvent Emitted when a resource is closed in the browse
// panel
type BrowseResourceCloseEvent struct {
	ResourceId ResourceId `json:"resourceId"`
}

// BrowseResourceOpenEvent Domain intent to open a resource in the viewer:
// emitted locally by in-app link handlers and remotely by another participant
// or a script; the viewer translates it to host routing (nav:push), which
// never crosses the wire. Deliberately not named 'navigate' — that word and
// the nav:* prefix belong to the host-local framework layer.
type BrowseResourceOpenEvent struct {
	ResourceId ResourceId `json:"resourceId"`
}

// BrowseResourceReorderEvent Emitted when resources are reordered in the
// browse panel
type BrowseResourceReorderEvent struct {
	OldIndex int `json:"oldIndex"`
	NewIndex int `json:"newIndex"`
}

// BrowseResourceRequest Request to browse a single resource
type BrowseResourceRequest struct {
	ResourceId ResourceId `json:"resourceId"`
}

// BrowseResourceResult A resource's descriptor, and the sequence number of
// the last of its events the descriptor reflects. Its annotations are not
// here: their number follows the document's, so they are read over HTTP (`GET
// /resources/{id}/annotations`).
type BrowseResourceResult struct {
	Response BrowseResourceResultResponse `json:"response"`
}

type BrowseResourceResultResponse struct {
	Resource ResourceDescriptor `json:"resource"`
	// LastSequence The sequence number of the resource's last event. A graph
	// read that follows a write waits for the graph projection to reach it.
	LastSequence int `json:"lastSequence"`
}

// BrowseResourceViewedEvent REPORT that a resource has loaded in a viewer —
// emitted on arrival by ANY means: a followed cue, an in-app link, the back
// button, a typed URL. Deliberately distinct from the imperative
// browse:resource-open: drive and report never share a channel, or the driver
// hears its own commands and one viewer's arrival steers another's page.
type BrowseResourceViewedEvent struct {
	ResourceId ResourceId `json:"resourceId"`
}

// BrowseResourcesRequest Request to browse resources with optional filtering
// and pagination
type BrowseResourcesRequest struct {
	Archived   *bool   `json:"archived,omitempty"`
	EntityType *string `json:"entityType,omitempty"`
	// MadeForConversation True for the resources that were made for a
	// conversation alone, its messages and the texts models were given, and
	// false for all the others. Absent for every resource.
	MadeForConversation *bool `json:"madeForConversation,omitempty"`
	// Offset How many of the resources the filters admit are passed over before
	// the page begins.
	Offset *int `json:"offset,omitempty"`
	// Limit The most resources a page has.
	Limit *int `json:"limit,omitempty"`
}

// BrowseResourcesResult Result of browsing resources
type BrowseResourcesResult struct {
	Response ListResourcesResponse `json:"response"`
}

// BrowseRouterPushEvent Emitted when the browse panel requests a router
// navigation
type BrowseRouterPushEvent struct {
	Path   string  `json:"path"`
	Reason *string `json:"reason,omitempty"`
}

// BrowseTagSchemasRequest Request to browse registered tag schemas
type BrowseTagSchemasRequest struct{}

// BrowseTagSchemasResult Result of browsing tag schemas
type BrowseTagSchemasResult struct {
	Response GetTagSchemasResponse `json:"response"`
}

// BusEmitAccepted Result of publishing one event. `subscribers` is the number
// of observers attached to the target subject at dispatch — the GLOBAL
// subject for an unscoped emit, the scoped one when `scope` is set. Zero
// means the signal reached nobody: /bus/subscribe enforces no channel
// allowlist and the emit handler publishes unconditionally, so a client can
// emit a channel no participant subscribes to and otherwise receive a clean
// 202 with no way to tell. Deliberately NOT named `delivered`: this is the
// count at dispatch, and a subscriber may still drop the frame downstream, so
// the field is named after what the server can actually observe.
type BusEmitAccepted struct {
	// Subscribers Observers on the target subject when the event was dispatched.
	// ABSENT means the gateway could not count: under a broker signal plane (the
	// KnowledgeBase document's `spec.messaging.signal.type: nats`) the event is
	// published to a fabric whose observers the gateway cannot see. The one zero
	// a broker plane states is a registry operation's request with a
	// `correlationId` that reached nobody, which the broker itself reports (no
	// responders). Never defaulted: a zero here is the claim that nobody was
	// listening, and a gateway that did not observe that never makes it.
	Subscribers *int `json:"subscribers,omitempty"`
}

// BusEmitRequest One event for the bus. `channel` names a channel of the bus
// registry (definitions/tables/bus/registry.ml) and `payload` must match the
// schema the registry's `validate` names for it. `scope` publishes a
// resource-bound broadcast to that resource's subscribers only; everything
// else is unscoped. `clientId` and `correlationId` are routing facts beside
// the payload, never inside it.
type BusEmitRequest struct {
	// Channel A channel of the bus registry.
	Channel string `json:"channel"`
	// Payload The channel's payload, validated against the schema its registry
	// entry names. `_userId` is the gateway's to write: whatever a caller puts
	// there is replaced.
	Payload map[string]any `json:"payload"`
	// Scope The resource scope of a resource-bound broadcast. Publishers of
	// those broadcasts only; a command or request never carries one.
	Scope *ResourceId `json:"scope,omitempty"`
	// ClientId The address this request's reply is delivered to: the emit claims
	// `correlationId` for this clientId and the verified principal. Required
	// when `channel` is a registry operation's request and a correlationId is
	// present; ignored otherwise. An empty string counts as absent.
	ClientId *string `json:"clientId,omitempty"`
	// CorrelationId Pairs a reply with its request. On a registry operation's
	// request it claims the id: a second claim of a live id is refused with 409.
	// Replies carry it back on the frame, never in the payload.
	CorrelationId *string `json:"correlationId,omitempty"`
}

// BusEventMessage A bus frame on the stream: `event: bus-event`, an `id:`
// line, and one `data:` line holding the JSON-serialised BusFrame. This
// schema describes the message with `data` already parsed.
type BusEventMessage struct {
	Event BusEventMessageEvent `json:"event"`
	Id    string               `json:"id"`
	Data  BusFrame             `json:"data"`
}

func (BusEventMessage) memberOfBusStreamMessage() {}

type BusEventMessageEvent string

// The values of BusEventMessageEvent.
const (
	BusEventMessageEventBusEvent BusEventMessageEvent = "bus-event"
)

// Valid is whether e is one of BusEventMessageEvent's values.
func (e BusEventMessageEvent) Valid() bool {
	switch e {
	case BusEventMessageEventBusEvent:
		return true
	}
	return false
}

// BusFrame One frame of the bus stream, as the `data` line of a `bus-event`
// message carries it (JSON-serialised on one line). `payload` is the
// channel's payload as its registry entry declares it. A frame on a scoped
// subscription carries the scope it was published on; a correlated reply
// carries the `correlationId` of the request it answers.
type BusFrame struct {
	// Channel A channel of the bus registry
	// (definitions/tables/bus/registry.ml).
	Channel string `json:"channel"`
	// CorrelationId The request this frame answers. Present on correlated
	// replies; absent otherwise.
	CorrelationId *string `json:"correlationId,omitempty"`
	// Payload The channel's payload. A replayed persisted event is the stored
	// event itself, whose `metadata.sequenceNumber` the message id carries.
	Payload map[string]any `json:"payload"`
	// Scope The resource scope the frame was published on. Present exactly when
	// it arrived through a `scoped` entry of the subscription.
	Scope *ResourceId `json:"scope,omitempty"`
}

// BusPingMessage The heartbeat: `event: ping` with an empty `data:` line. The
// first is written once the stream has caught up (after any replay), then one
// every `x-xynolog-limits.heartbeatSeconds`. It carries no id, so it never
// disturbs a client's last-seen ids.
type BusPingMessage struct {
	Event BusPingMessageEvent `json:"event"`
	Data  string              `json:"data"`
}

func (BusPingMessage) memberOfBusStreamMessage() {}

type BusPingMessageEvent string

// The values of BusPingMessageEvent.
const (
	BusPingMessageEventPing BusPingMessageEvent = "ping"
)

// Valid is whether e is one of BusPingMessageEvent's values.
func (e BusPingMessageEvent) Valid() bool {
	switch e {
	case BusPingMessageEventPing:
		return true
	}
	return false
}

// BusReplyBounds definitions/tables/bus/reply_bounds.ml: each list or map an
// operation's reply carries that its own schema does not bound, and what
// bounds it.
type BusReplyBounds struct {
	// Comment The rule the table states, in prose.
	Comment string `json:"$comment"`
	// Replies Each operation, by its request's channel.
	Replies map[string]map[string]BusReplyBoundsRepliesValueValue `json:"replies"`
}

type BusReplyBoundsRepliesValueValue struct {
	union[BusReplyBoundsRepliesValueValueMember]
}

// BusReplyBoundsRepliesValueValueMember is a member of
// BusReplyBoundsRepliesValueValue: BusReplyBoundsRepliesValueValueBy,
// BusReplyBoundsRepliesValueValueNever, BusReplyBoundsRepliesValueValueGrows.
type BusReplyBoundsRepliesValueValueMember interface {
	memberOfBusReplyBoundsRepliesValueValue()
}

// Member is the member this value is: the one whose schema admits it.
func (u BusReplyBoundsRepliesValueValue) Member() (any, error) {
	return u.member("BusReplyBoundsRepliesValueValue", busReplyBoundsRepliesValueValueMembers)
}

// busReplyBoundsRepliesValueValueMembers is what each member of
// BusReplyBoundsRepliesValueValue admits, and how a value of it is read.
var busReplyBoundsRepliesValueValueMembers = []unionMember{
	{"BusReplyBoundsRepliesValueValueBy", readAs[BusReplyBoundsRepliesValueValueBy], []signature{{kind: objectKind, required: []string{"by"}, allowed: []string{"by"}}}},
	{"BusReplyBoundsRepliesValueValueNever", readAs[BusReplyBoundsRepliesValueValueNever], []signature{{kind: objectKind, required: []string{"never"}, allowed: []string{"never"}}}},
	{"BusReplyBoundsRepliesValueValueGrows", readAs[BusReplyBoundsRepliesValueValueGrows], []signature{{kind: objectKind, required: []string{"grows"}, allowed: []string{"grows"}}}},
}

// BusReplyBoundsRepliesValueValueBy A list or map bounded by a member of the
// request.
type BusReplyBoundsRepliesValueValueBy struct {
	// By The way to the member of the request that bounds it, an array or an
	// integer with a maximum: the names of the members it is within and its own,
	// joined by dots.
	By string `json:"by"`
}

func (BusReplyBoundsRepliesValueValueBy) memberOfBusReplyBoundsRepliesValueValue() {}

// BusReplyBoundsRepliesValueValueGrows A list or map not yet bounded, which
// grows.
type BusReplyBoundsRepliesValueValueGrows struct {
	// Grows What it grows with.
	Grows string `json:"grows"`
}

func (BusReplyBoundsRepliesValueValueGrows) memberOfBusReplyBoundsRepliesValueValue() {}

// BusReplyBoundsRepliesValueValueNever A list or map of a schema the reply
// shares with another operation's, which this one never states.
type BusReplyBoundsRepliesValueValueNever struct {
	// Never Why it never states it.
	Never string `json:"never"`
}

func (BusReplyBoundsRepliesValueValueNever) memberOfBusReplyBoundsRepliesValueValue() {}

// BusResumeGap The payload of `bus:resume-gap`: the client cannot trust that
// it has every persisted event of a scope and must refetch what it caches for
// it. Either the scope's `lastEventId` could not be honoured, or its entry
// carried none, and events may have been recorded after the client last asked
// and before the stream carried the scope. Written by the gateway, never by a
// participant.
type BusResumeGap struct {
	// Scope The scope of the subscription entry it is about.
	Scope ResourceId `json:"scope"`
	// LastSeenId The watermark the entry carried. Absent when it carried none.
	LastSeenId *string `json:"lastSeenId,omitempty"`
	// Metadata Where the gap stands in the resource's record. Stated with
	// `no-last-event-id`, and with no other reason.
	Metadata *BusResumeGapMetadata `json:"metadata,omitempty"`
	// Reason `no-last-event-id`: the entry carried no watermark.
	// `unparseable-last-event-id`: the watermark is not a PersistedEventId.
	// `scope-mismatch`: it names another scope. `retention-exceeded`: the record
	// no longer holds the events after it (what it still holds is replayed
	// first). `query-error`: the record could not be read, for an entry with a
	// watermark or with none.
	Reason BusResumeGapReason `json:"reason"`
}

// BusResumeGapMetadata Where the gap stands in the resource's record. Stated
// with `no-last-event-id`, and with no other reason.
type BusResumeGapMetadata struct {
	// SequenceNumber The gap stands for every event up to this one, and those
	// after it follow on the stream. The message's id carries it
	// (PersistedEventId), so it is sent back as the scope's `lastEventId`. 0
	// when the gap stands before the first event.
	SequenceNumber int `json:"sequenceNumber"`
}

// BusResumeGapReason `no-last-event-id`: the entry carried no watermark.
// `unparseable-last-event-id`: the watermark is not a PersistedEventId.
// `scope-mismatch`: it names another scope. `retention-exceeded`: the record
// no longer holds the events after it (what it still holds is replayed
// first). `query-error`: the record could not be read, for an entry with a
// watermark or with none.
type BusResumeGapReason string

// The values of BusResumeGapReason.
const (
	BusResumeGapReasonNoLastEventId          BusResumeGapReason = "no-last-event-id"
	BusResumeGapReasonUnparseableLastEventId BusResumeGapReason = "unparseable-last-event-id"
	BusResumeGapReasonScopeMismatch          BusResumeGapReason = "scope-mismatch"
	BusResumeGapReasonRetentionExceeded      BusResumeGapReason = "retention-exceeded"
	BusResumeGapReasonQueryError             BusResumeGapReason = "query-error"
)

// Valid is whether e is one of BusResumeGapReason's values.
func (e BusResumeGapReason) Valid() bool {
	switch e {
	case BusResumeGapReasonNoLastEventId, BusResumeGapReasonUnparseableLastEventId, BusResumeGapReasonScopeMismatch, BusResumeGapReasonRetentionExceeded, BusResumeGapReasonQueryError:
		return true
	}
	return false
}

// BusStreamMessage Every message the bus stream carries. A client ignores an
// `event` it does not know; the gateway writes no other.
type BusStreamMessage struct {
	union[BusStreamMessageMember]
}

// BusStreamMessageMember is a member of BusStreamMessage: BusEventMessage,
// BusPingMessage.
type BusStreamMessageMember interface {
	memberOfBusStreamMessage()
}

// Member is the member this value is: the one whose schema admits it.
func (u BusStreamMessage) Member() (any, error) {
	return u.member("BusStreamMessage", busStreamMessageMembers)
}

// busStreamMessageMembers is what each member of BusStreamMessage admits, and
// how a value of it is read.
var busStreamMessageMembers = []unionMember{
	{"BusEventMessage", readAs[BusEventMessage], []signature{{kind: objectKind, required: []string{"event", "id", "data"}, allowed: []string{"event", "id", "data"}, fixed: []fixedValues{{"event", []any{"bus-event"}}}}}},
	{"BusPingMessage", readAs[BusPingMessage], []signature{{kind: objectKind, required: []string{"event", "data"}, allowed: []string{"event", "data"}, fixed: []fixedValues{{"event", []any{"ping"}}}}}},
}

// BusSubscribeRequest Subscription matrix for the bus stream. `global`
// channels are delivered unscoped; each `scoped` entry subscribes the
// connection to one resource scope's channels, optionally resuming from that
// scope's last-seen persisted event id. At least one global channel or one
// scoped entry is required, and no scope may appear in two entries.
type BusSubscribeRequest struct {
	// Global Unscoped channels to subscribe to.
	Global *[]string `json:"global,omitempty"`
	// PendingReplies Correlation ids of requests this client still awaits a
	// reply to. The gateway writes every reply it still retains for them (for
	// `x-xynolog-limits.replyRetentionSeconds` after it was published) as an
	// ordinary frame with its ReplyEventId, so a reply that also arrived live
	// dedups client-side. A client can have no more pending than it may have
	// unanswered requests, so this bound is also the number of unanswered
	// requests `POST /bus/emit` allows a client.
	PendingReplies *[]string `json:"pendingReplies,omitempty"`
	// Scoped Per-resource-scope subscriptions, at most 512 on one connection.
	// Scopes must be unique across entries.
	Scoped *[]BusSubscribeRequestScopedItem `json:"scoped,omitempty"`
	// ClientId Routing address for correlated replies: a UUID minted once per
	// bus-client lifetime — per actor, not per connection, so it survives a
	// reconnect and two overlapping connections share it. A correlated reply is
	// delivered to a connection only when its request was emitted under the same
	// clientId by the same principal. Not authentication — the bearer token
	// stays that — and never echoed into any payload or broadcast frame.
	ClientId string `json:"clientId"`
}

type BusSubscribeRequestScopedItem struct {
	// Scope Resource scope (a resourceId).
	Scope ResourceId `json:"scope"`
	// Channels Channels to subscribe within this scope.
	Channels []string `json:"channels"`
	// LastEventId This scope's last-seen PersistedEventId. The gateway replays
	// this scope's persisted events after it — those on the entry's channels —
	// before the live tail, and writes a scoped `bus:resume-gap` (BusResumeGap)
	// when it cannot cover the gap. Absent for a scope the client has been given
	// no such id on: the gateway then writes a `bus:resume-gap` whose id is one.
	LastEventId *string `json:"lastEventId,omitempty"`
}

// MarshalJSON writes v, each list its schema requires that Go holds as nil
// written as the empty list.
func (v BusSubscribeRequestScopedItem) MarshalJSON() ([]byte, error) {
	type written BusSubscribeRequestScopedItem
	v.Channels = listOf(v.Channels)
	return json.Marshal(written(v))
}

// ByteSource Bytes an upload sends: the same bytes each time it sends them,
// from the first, in order. Their length is stated when it is known and
// stated by nothing when it is not. Every SDK takes them in either of two
// kinds, told apart by who holds them. Produced bytes the caller gives as a
// way to open them: the SDK opens them afresh for each sending and reads them
// once, and whoever opened them releases what they opened, so a file larger
// than memory can be sent, which bytes kept whole in memory could not be, and
// an upload sent again has its bytes again, which a ByteStream, read once,
// would not. Held bytes are a handle the host holds, such as a file, and
// their length is the size it has when the upload begins: one upload has one
// length, which every sending of it states, so a sending that finds the
// handle another size fails the upload as bytes that give other than their
// length do. Where the host's own network stack sends such a handle with the
// rest of the body, as a browser's does, no code of the SDK reads it;
// elsewhere the SDK reads it through the host's own means of reading it, as
// it reads produced bytes.
//
// Its kinds are HeldBytes, ProducedBytes.
type ByteSource interface {
	memberOfByteSource()
}

// ByteStream Bytes read once, in order, as they arrive, released by whoever
// holds them.
type (
	ByteStream = io.ReadCloser
)

// CacheState Where a live query's key stands, told apart by `status`,
// CacheStatus's (contract/CACHE-SEMANTICS.md): pending, with no value yet;
// ready, with its value, a V; or failed, with the SDK's error. A V is what
// the query holds, the cache's.
//
// Its members are CacheStatePending, CacheStateReady, CacheStateFailed.
type CacheState[V any] interface {
	memberOfCacheState(V)
	// Discriminator is the `status` this value states.
	Discriminator() string
}

// CacheStateFailed The key holds no value, and its fetch failed.
type CacheStateFailed[V any] struct {
	// Error The failure: the SDK's own error.
	Error error
}

func (CacheStateFailed[V]) memberOfCacheState(V)  {}
func (CacheStateFailed[V]) Discriminator() string { return "failed" }

// CacheStatePending No value yet.
type CacheStatePending[V any] struct{}

func (CacheStatePending[V]) memberOfCacheState(V)  {}
func (CacheStatePending[V]) Discriminator() string { return "pending" }

// CacheStateReady The key holds a value.
type CacheStateReady[V any] struct {
	// Value The value the key holds.
	Value V
}

func (CacheStateReady[V]) memberOfCacheState(V)  {}
func (CacheStateReady[V]) Discriminator() string { return "ready" }

// CacheStatus Where a live query's key stands (contract/CACHE-SEMANTICS.md):
// pending, with no value yet; ready, with a stored value; or failed, a
// value-less key's failure, which is an emission and not the stream's end.
type CacheStatus string

// The values of CacheStatus.
const (
	CacheStatusPending CacheStatus = "pending"
	CacheStatusReady   CacheStatus = "ready"
	CacheStatusFailed  CacheStatus = "failed"
)

// Valid is whether e is one of CacheStatus's values.
func (e CacheStatus) Valid() bool {
	switch e {
	case CacheStatusPending, CacheStatusReady, CacheStatusFailed:
		return true
	}
	return false
}

// CancelAcceptedJobAppend A `job:cancel-accepted` to append.
type CancelAcceptedJobAppend struct {
	Type    CancelAcceptedJobAppendType `json:"type"`
	Payload JobCancelAcceptedPayload    `json:"payload"`
}

func (CancelAcceptedJobAppend) memberOfJobAppendEvent() {}
func (CancelAcceptedJobAppend) told() (string, string)  { return "type", "job:cancel-accepted" }

type CancelAcceptedJobAppendType string

// The values of CancelAcceptedJobAppendType.
const (
	CancelAcceptedJobAppendTypeJobCancelAccepted CancelAcceptedJobAppendType = "job:cancel-accepted"
)

// Valid is whether e is one of CancelAcceptedJobAppendType's values.
func (e CancelAcceptedJobAppendType) Valid() bool {
	switch e {
	case CancelAcceptedJobAppendTypeJobCancelAccepted:
		return true
	}
	return false
}

// Cancelled The client gives up on one of its requests. The launcher answers
// that request with control.cancelled, unless it has answered it already; a
// cancellation of a request it does not know is ignored.
type Cancelled struct {
	RequestId RequestId `json:"requestId"`
	// Reason Why, for the launcher's diagnostics.
	Reason *string `json:"reason,omitempty"`
}

// CancelledJobAppend A `job:cancelled` to append.
type CancelledJobAppend struct {
	Type    CancelledJobAppendType `json:"type"`
	Payload JobCancelledPayload    `json:"payload"`
}

func (CancelledJobAppend) memberOfJobAppendEvent() {}
func (CancelledJobAppend) told() (string, string)  { return "type", "job:cancelled" }

type CancelledJobAppendType string

// The values of CancelledJobAppendType.
const (
	CancelledJobAppendTypeJobCancelled CancelledJobAppendType = "job:cancelled"
)

// Valid is whether e is one of CancelledJobAppendType's values.
func (e CancelledJobAppendType) Valid() bool {
	switch e {
	case CancelledJobAppendTypeJobCancelled:
		return true
	}
	return false
}

// ChannelName A channel of the bus, by its name: each of
// definitions/tables/bus/registry.ml's channels, in its order. Which a
// channel is decides what it carries.
type ChannelName string

// The values of ChannelName.
const (
	ChannelNameYieldCreated                     ChannelName = "yield:created"
	ChannelNameYieldCloned                      ChannelName = "yield:cloned"
	ChannelNameYieldUpdated                     ChannelName = "yield:updated"
	ChannelNameYieldMoved                       ChannelName = "yield:moved"
	ChannelNameYieldRepresentationAdded         ChannelName = "yield:representation-added"
	ChannelNameYieldRepresentationRemoved       ChannelName = "yield:representation-removed"
	ChannelNameYieldTurnAdded                   ChannelName = "yield:turn-added"
	ChannelNameYieldCreate                      ChannelName = "yield:create"
	ChannelNameYieldClonePersist                ChannelName = "yield:clone-persist"
	ChannelNameYieldUpdate                      ChannelName = "yield:update"
	ChannelNameYieldClone                       ChannelName = "yield:clone"
	ChannelNameYieldCloneTokenRequested         ChannelName = "yield:clone-token-requested"
	ChannelNameYieldCloneResourceRequested      ChannelName = "yield:clone-resource-requested"
	ChannelNameYieldCloneCreate                 ChannelName = "yield:clone-create"
	ChannelNameYieldCreateOk                    ChannelName = "yield:create-ok"
	ChannelNameYieldCreateFailed                ChannelName = "yield:create-failed"
	ChannelNameYieldClonePersistOk              ChannelName = "yield:clone-persist-ok"
	ChannelNameYieldClonePersistFailed          ChannelName = "yield:clone-persist-failed"
	ChannelNameYieldUpdateOk                    ChannelName = "yield:update-ok"
	ChannelNameYieldUpdateFailed                ChannelName = "yield:update-failed"
	ChannelNameYieldCloneTokenGenerated         ChannelName = "yield:clone-token-generated"
	ChannelNameYieldCloneTokenFailed            ChannelName = "yield:clone-token-failed"
	ChannelNameYieldCloneResourceResult         ChannelName = "yield:clone-resource-result"
	ChannelNameYieldCloneResourceFailed         ChannelName = "yield:clone-resource-failed"
	ChannelNameYieldCloneCreated                ChannelName = "yield:clone-created"
	ChannelNameYieldCloneCreateFailed           ChannelName = "yield:clone-create-failed"
	ChannelNameYieldAddTurn                     ChannelName = "yield:add-turn"
	ChannelNameYieldAddTurnOk                   ChannelName = "yield:add-turn-ok"
	ChannelNameYieldAddTurnFailed               ChannelName = "yield:add-turn-failed"
	ChannelNameMarkAdded                        ChannelName = "mark:added"
	ChannelNameMarkRemoved                      ChannelName = "mark:removed"
	ChannelNameMarkBodyUpdated                  ChannelName = "mark:body-updated"
	ChannelNameMarkEntityTagAdded               ChannelName = "mark:entity-tag-added"
	ChannelNameMarkEntityTagRemoved             ChannelName = "mark:entity-tag-removed"
	ChannelNameMarkArchived                     ChannelName = "mark:archived"
	ChannelNameMarkUnarchived                   ChannelName = "mark:unarchived"
	ChannelNameMarkConversationNamed            ChannelName = "mark:conversation-named"
	ChannelNameMarkCreateRequest                ChannelName = "mark:create-request"
	ChannelNameMarkDelete                       ChannelName = "mark:delete"
	ChannelNameMarkUpdateBody                   ChannelName = "mark:update-body"
	ChannelNameMarkArchive                      ChannelName = "mark:archive"
	ChannelNameMarkUnarchive                    ChannelName = "mark:unarchive"
	ChannelNameMarkUpdateEntityTypes            ChannelName = "mark:update-entity-types"
	ChannelNameMarkCreateOk                     ChannelName = "mark:create-ok"
	ChannelNameMarkCreateFailed                 ChannelName = "mark:create-failed"
	ChannelNameMarkCommit                       ChannelName = "mark:commit"
	ChannelNameMarkCommitOk                     ChannelName = "mark:commit-ok"
	ChannelNameMarkCommitFailed                 ChannelName = "mark:commit-failed"
	ChannelNameMarkDeleteOk                     ChannelName = "mark:delete-ok"
	ChannelNameMarkDeleteFailed                 ChannelName = "mark:delete-failed"
	ChannelNameMarkArchiveOk                    ChannelName = "mark:archive-ok"
	ChannelNameMarkArchiveFailed                ChannelName = "mark:archive-failed"
	ChannelNameMarkUnarchiveOk                  ChannelName = "mark:unarchive-ok"
	ChannelNameMarkUnarchiveFailed              ChannelName = "mark:unarchive-failed"
	ChannelNameMarkUpdateEntityTypesOk          ChannelName = "mark:update-entity-types-ok"
	ChannelNameMarkUpdateEntityTypesFailed      ChannelName = "mark:update-entity-types-failed"
	ChannelNameMarkNameConversation             ChannelName = "mark:name-conversation"
	ChannelNameMarkNameConversationOk           ChannelName = "mark:name-conversation-ok"
	ChannelNameMarkNameConversationFailed       ChannelName = "mark:name-conversation-failed"
	ChannelNameMarkBodyUpdateFailed             ChannelName = "mark:body-update-failed"
	ChannelNameMarkRequested                    ChannelName = "mark:requested"
	ChannelNameMarkSubmit                       ChannelName = "mark:submit"
	ChannelNameMarkCreateError                  ChannelName = "mark:create-error"
	ChannelNameMarkDeleteError                  ChannelName = "mark:delete-error"
	ChannelNameBindBodyError                    ChannelName = "bind:body-error"
	ChannelNameFrameEntityTypeAdded             ChannelName = "frame:entity-type-added"
	ChannelNameFrameTagSchemaAdded              ChannelName = "frame:tag-schema-added"
	ChannelNameFrameAddEntityType               ChannelName = "frame:add-entity-type"
	ChannelNameFrameAddTagSchema                ChannelName = "frame:add-tag-schema"
	ChannelNameFrameEntityTypeAddOk             ChannelName = "frame:entity-type-add-ok"
	ChannelNameFrameEntityTypeAddFailed         ChannelName = "frame:entity-type-add-failed"
	ChannelNameFrameTagSchemaAddOk              ChannelName = "frame:tag-schema-add-ok"
	ChannelNameFrameTagSchemaAddFailed          ChannelName = "frame:tag-schema-add-failed"
	ChannelNamePrincipalProfiled                ChannelName = "principal:profiled"
	ChannelNamePrincipalProfile                 ChannelName = "principal:profile"
	ChannelNameBindInitiate                     ChannelName = "bind:initiate"
	ChannelNameBindUpdateBody                   ChannelName = "bind:update-body"
	ChannelNameBindBodyUpdated                  ChannelName = "bind:body-updated"
	ChannelNameBindBodyUpdateFailed             ChannelName = "bind:body-update-failed"
	ChannelNameMatchSearchRequested             ChannelName = "match:search-requested"
	ChannelNameMatchSearchResults               ChannelName = "match:search-results"
	ChannelNameMatchSearchFailed                ChannelName = "match:search-failed"
	ChannelNameMatchResourcesRequested          ChannelName = "match:resources-requested"
	ChannelNameMatchResourcesResult             ChannelName = "match:resources-result"
	ChannelNameMatchResourcesFailed             ChannelName = "match:resources-failed"
	ChannelNameMatchLimitsRequested             ChannelName = "match:limits-requested"
	ChannelNameMatchLimitsResult                ChannelName = "match:limits-result"
	ChannelNameMatchLimitsFailed                ChannelName = "match:limits-failed"
	ChannelNameGatherRequested                  ChannelName = "gather:requested"
	ChannelNameGatherComplete                   ChannelName = "gather:complete"
	ChannelNameGatherFailed                     ChannelName = "gather:failed"
	ChannelNameGatherResourceRequested          ChannelName = "gather:resource-requested"
	ChannelNameGatherResourceComplete           ChannelName = "gather:resource-complete"
	ChannelNameGatherResourceFailed             ChannelName = "gather:resource-failed"
	ChannelNameGatherSummaryRequested           ChannelName = "gather:summary-requested"
	ChannelNameGatherSummaryResult              ChannelName = "gather:summary-result"
	ChannelNameGatherSummaryFailed              ChannelName = "gather:summary-failed"
	ChannelNameGatherReferencedByRequested      ChannelName = "gather:referenced-by-requested"
	ChannelNameGatherReferencedByResult         ChannelName = "gather:referenced-by-result"
	ChannelNameGatherReferencedByFailed         ChannelName = "gather:referenced-by-failed"
	ChannelNameGatherLimitsRequested            ChannelName = "gather:limits-requested"
	ChannelNameGatherLimitsResult               ChannelName = "gather:limits-result"
	ChannelNameGatherLimitsFailed               ChannelName = "gather:limits-failed"
	ChannelNameBrowseResourceRequested          ChannelName = "browse:resource-requested"
	ChannelNameBrowseResourceResult             ChannelName = "browse:resource-result"
	ChannelNameBrowseResourceFailed             ChannelName = "browse:resource-failed"
	ChannelNameBrowseResourcesRequested         ChannelName = "browse:resources-requested"
	ChannelNameBrowseResourcesResult            ChannelName = "browse:resources-result"
	ChannelNameBrowseResourcesFailed            ChannelName = "browse:resources-failed"
	ChannelNameBrowseAnnotationRequested        ChannelName = "browse:annotation-requested"
	ChannelNameBrowseAnnotationResult           ChannelName = "browse:annotation-result"
	ChannelNameBrowseAnnotationFailed           ChannelName = "browse:annotation-failed"
	ChannelNameBrowseEventsRequested            ChannelName = "browse:events-requested"
	ChannelNameBrowseEventsResult               ChannelName = "browse:events-result"
	ChannelNameBrowseEventsFailed               ChannelName = "browse:events-failed"
	ChannelNameBrowseAnnotationHistoryRequested ChannelName = "browse:annotation-history-requested"
	ChannelNameBrowseAnnotationHistoryResult    ChannelName = "browse:annotation-history-result"
	ChannelNameBrowseAnnotationHistoryFailed    ChannelName = "browse:annotation-history-failed"
	ChannelNameBrowseEntityTypesRequested       ChannelName = "browse:entity-types-requested"
	ChannelNameBrowseEntityTypesResult          ChannelName = "browse:entity-types-result"
	ChannelNameBrowseEntityTypesFailed          ChannelName = "browse:entity-types-failed"
	ChannelNameBrowseTagSchemasRequested        ChannelName = "browse:tag-schemas-requested"
	ChannelNameBrowseTagSchemasResult           ChannelName = "browse:tag-schemas-result"
	ChannelNameBrowseTagSchemasFailed           ChannelName = "browse:tag-schemas-failed"
	ChannelNameBrowseEnginesRequested           ChannelName = "browse:engines-requested"
	ChannelNameBrowseEnginesResult              ChannelName = "browse:engines-result"
	ChannelNameBrowseEnginesFailed              ChannelName = "browse:engines-failed"
	ChannelNameBrowseProfilesRequested          ChannelName = "browse:profiles-requested"
	ChannelNameBrowseProfilesResult             ChannelName = "browse:profiles-result"
	ChannelNameBrowseProfilesFailed             ChannelName = "browse:profiles-failed"
	ChannelNameBrowseKbRequested                ChannelName = "browse:kb-requested"
	ChannelNameBrowseKbResult                   ChannelName = "browse:kb-result"
	ChannelNameBrowseKbFailed                   ChannelName = "browse:kb-failed"
	ChannelNameBrowseDirectoryRequested         ChannelName = "browse:directory-requested"
	ChannelNameBrowseDirectoryResult            ChannelName = "browse:directory-result"
	ChannelNameBrowseDirectoryFailed            ChannelName = "browse:directory-failed"
	ChannelNameBrowseConversationsRequested     ChannelName = "browse:conversations-requested"
	ChannelNameBrowseConversationsResult        ChannelName = "browse:conversations-result"
	ChannelNameBrowseConversationsFailed        ChannelName = "browse:conversations-failed"
	ChannelNameBrowseClick                      ChannelName = "browse:click"
	ChannelNameBrowseResourceOpen               ChannelName = "browse:resource-open"
	ChannelNameBrowseResourceViewed             ChannelName = "browse:resource-viewed"
	ChannelNameBrowseEntityTypeClicked          ChannelName = "browse:entity-type-clicked"
	ChannelNamePanelToggle                      ChannelName = "panel:toggle"
	ChannelNamePanelOpen                        ChannelName = "panel:open"
	ChannelNamePanelClose                       ChannelName = "panel:close"
	ChannelNameShellSidebarToggle               ChannelName = "shell:sidebar-toggle"
	ChannelNameTabsClose                        ChannelName = "tabs:close"
	ChannelNameTabsReorder                      ChannelName = "tabs:reorder"
	ChannelNameNavLinkClicked                   ChannelName = "nav:link-clicked"
	ChannelNameNavPush                          ChannelName = "nav:push"
	ChannelNameNavExternal                      ChannelName = "nav:external"
	ChannelNameBeckonHover                      ChannelName = "beckon:hover"
	ChannelNameBeckonFocus                      ChannelName = "beckon:focus"
	ChannelNameBeckonSparkle                    ChannelName = "beckon:sparkle"
	ChannelNameJobAssigned                      ChannelName = "job:assigned"
	ChannelNameJobCancelAccepted                ChannelName = "job:cancel-accepted"
	ChannelNameJobReleased                      ChannelName = "job:released"
	ChannelNameJobCompleted                     ChannelName = "job:completed"
	ChannelNameJobFailed                        ChannelName = "job:failed"
	ChannelNameJobCancelled                     ChannelName = "job:cancelled"
	ChannelNameJobAppend                        ChannelName = "job:append"
	ChannelNameJobAppendOk                      ChannelName = "job:append-ok"
	ChannelNameJobAppendFailed                  ChannelName = "job:append-failed"
	ChannelNameJobReportProgress                ChannelName = "job:report-progress"
	ChannelNameJobCheckpoint                    ChannelName = "job:checkpoint"
	ChannelNameJobAnnounce                      ChannelName = "job:announce"
	ChannelNameJobStatusRequested               ChannelName = "job:status-requested"
	ChannelNameJobListRequested                 ChannelName = "job:list-requested"
	ChannelNameJobCreate                        ChannelName = "job:create"
	ChannelNameJobAsk                           ChannelName = "job:ask"
	ChannelNameJobTake                          ChannelName = "job:take"
	ChannelNameJobClaim                         ChannelName = "job:claim"
	ChannelNameJobSettle                        ChannelName = "job:settle"
	ChannelNameJobCancelRequested               ChannelName = "job:cancel-requested"
	ChannelNameJobRegisterWorkers               ChannelName = "job:register-workers"
	ChannelNameJobWorkersRequested              ChannelName = "job:workers-requested"
	ChannelNameJobStatusResult                  ChannelName = "job:status-result"
	ChannelNameJobStatusFailed                  ChannelName = "job:status-failed"
	ChannelNameJobListResult                    ChannelName = "job:list-result"
	ChannelNameJobListFailed                    ChannelName = "job:list-failed"
	ChannelNameJobCreated                       ChannelName = "job:created"
	ChannelNameJobCreateFailed                  ChannelName = "job:create-failed"
	ChannelNameJobAskOk                         ChannelName = "job:ask-ok"
	ChannelNameJobAskFailed                     ChannelName = "job:ask-failed"
	ChannelNameJobTakeOk                        ChannelName = "job:take-ok"
	ChannelNameJobTakeFailed                    ChannelName = "job:take-failed"
	ChannelNameJobClaimed                       ChannelName = "job:claimed"
	ChannelNameJobClaimFailed                   ChannelName = "job:claim-failed"
	ChannelNameJobSettleOk                      ChannelName = "job:settle-ok"
	ChannelNameJobSettleFailed                  ChannelName = "job:settle-failed"
	ChannelNameJobCancelOk                      ChannelName = "job:cancel-ok"
	ChannelNameJobCancelFailed                  ChannelName = "job:cancel-failed"
	ChannelNameJobRegisterWorkersOk             ChannelName = "job:register-workers-ok"
	ChannelNameJobRegisterWorkersFailed         ChannelName = "job:register-workers-failed"
	ChannelNameJobWorkersResult                 ChannelName = "job:workers-result"
	ChannelNameJobWorkersFailed                 ChannelName = "job:workers-failed"
	ChannelNameConversationRunStarted           ChannelName = "conversation:run-started"
	ChannelNameConversationToolsCalled          ChannelName = "conversation:tools-called"
	ChannelNameConversationToolReturned         ChannelName = "conversation:tool-returned"
	ChannelNameConversationRunEnded             ChannelName = "conversation:run-ended"
	ChannelNameConversationStartRun             ChannelName = "conversation:start-run"
	ChannelNameConversationStartRunOk           ChannelName = "conversation:start-run-ok"
	ChannelNameConversationStartRunFailed       ChannelName = "conversation:start-run-failed"
	ChannelNameConversationCallTools            ChannelName = "conversation:call-tools"
	ChannelNameConversationCallToolsOk          ChannelName = "conversation:call-tools-ok"
	ChannelNameConversationCallToolsFailed      ChannelName = "conversation:call-tools-failed"
	ChannelNameConversationReturnTool           ChannelName = "conversation:return-tool"
	ChannelNameConversationReturnToolOk         ChannelName = "conversation:return-tool-ok"
	ChannelNameConversationReturnToolFailed     ChannelName = "conversation:return-tool-failed"
	ChannelNameConversationEndRun               ChannelName = "conversation:end-run"
	ChannelNameConversationEndRunOk             ChannelName = "conversation:end-run-ok"
	ChannelNameConversationEndRunFailed         ChannelName = "conversation:end-run-failed"
	ChannelNameWeaveApplied                     ChannelName = "weave:applied"
	ChannelNameSmeltSettled                     ChannelName = "smelt:settled"
	ChannelNameWeaveRebuild                     ChannelName = "weave:rebuild"
	ChannelNameWeaveRebuildOk                   ChannelName = "weave:rebuild-ok"
	ChannelNameWeaveRebuildFailed               ChannelName = "weave:rebuild-failed"
	ChannelNameSettingsThemeChanged             ChannelName = "settings:theme-changed"
	ChannelNameSettingsLineNumbersToggled       ChannelName = "settings:line-numbers-toggled"
	ChannelNameSettingsLocaleChanged            ChannelName = "settings:locale-changed"
	ChannelNameSettingsHoverDelayChanged        ChannelName = "settings:hover-delay-changed"
	ChannelNameBusResumeGap                     ChannelName = "bus:resume-gap"
	ChannelNameSessionJoined                    ChannelName = "session:joined"
	ChannelNameSessionLeft                      ChannelName = "session:left"
)

// Valid is whether e is one of ChannelName's values.
func (e ChannelName) Valid() bool {
	switch e {
	case ChannelNameYieldCreated, ChannelNameYieldCloned, ChannelNameYieldUpdated, ChannelNameYieldMoved, ChannelNameYieldRepresentationAdded, ChannelNameYieldRepresentationRemoved, ChannelNameYieldTurnAdded, ChannelNameYieldCreate, ChannelNameYieldClonePersist, ChannelNameYieldUpdate, ChannelNameYieldClone, ChannelNameYieldCloneTokenRequested, ChannelNameYieldCloneResourceRequested, ChannelNameYieldCloneCreate, ChannelNameYieldCreateOk, ChannelNameYieldCreateFailed, ChannelNameYieldClonePersistOk, ChannelNameYieldClonePersistFailed, ChannelNameYieldUpdateOk, ChannelNameYieldUpdateFailed, ChannelNameYieldCloneTokenGenerated, ChannelNameYieldCloneTokenFailed, ChannelNameYieldCloneResourceResult, ChannelNameYieldCloneResourceFailed, ChannelNameYieldCloneCreated, ChannelNameYieldCloneCreateFailed, ChannelNameYieldAddTurn, ChannelNameYieldAddTurnOk, ChannelNameYieldAddTurnFailed, ChannelNameMarkAdded, ChannelNameMarkRemoved, ChannelNameMarkBodyUpdated, ChannelNameMarkEntityTagAdded, ChannelNameMarkEntityTagRemoved, ChannelNameMarkArchived, ChannelNameMarkUnarchived, ChannelNameMarkConversationNamed, ChannelNameMarkCreateRequest, ChannelNameMarkDelete, ChannelNameMarkUpdateBody, ChannelNameMarkArchive, ChannelNameMarkUnarchive, ChannelNameMarkUpdateEntityTypes, ChannelNameMarkCreateOk, ChannelNameMarkCreateFailed, ChannelNameMarkCommit, ChannelNameMarkCommitOk, ChannelNameMarkCommitFailed, ChannelNameMarkDeleteOk, ChannelNameMarkDeleteFailed, ChannelNameMarkArchiveOk, ChannelNameMarkArchiveFailed, ChannelNameMarkUnarchiveOk, ChannelNameMarkUnarchiveFailed, ChannelNameMarkUpdateEntityTypesOk, ChannelNameMarkUpdateEntityTypesFailed, ChannelNameMarkNameConversation, ChannelNameMarkNameConversationOk, ChannelNameMarkNameConversationFailed, ChannelNameMarkBodyUpdateFailed, ChannelNameMarkRequested, ChannelNameMarkSubmit, ChannelNameMarkCreateError, ChannelNameMarkDeleteError, ChannelNameBindBodyError, ChannelNameFrameEntityTypeAdded, ChannelNameFrameTagSchemaAdded, ChannelNameFrameAddEntityType, ChannelNameFrameAddTagSchema, ChannelNameFrameEntityTypeAddOk, ChannelNameFrameEntityTypeAddFailed, ChannelNameFrameTagSchemaAddOk, ChannelNameFrameTagSchemaAddFailed, ChannelNamePrincipalProfiled, ChannelNamePrincipalProfile, ChannelNameBindInitiate, ChannelNameBindUpdateBody, ChannelNameBindBodyUpdated, ChannelNameBindBodyUpdateFailed, ChannelNameMatchSearchRequested, ChannelNameMatchSearchResults, ChannelNameMatchSearchFailed, ChannelNameMatchResourcesRequested, ChannelNameMatchResourcesResult, ChannelNameMatchResourcesFailed, ChannelNameMatchLimitsRequested, ChannelNameMatchLimitsResult, ChannelNameMatchLimitsFailed, ChannelNameGatherRequested, ChannelNameGatherComplete, ChannelNameGatherFailed, ChannelNameGatherResourceRequested, ChannelNameGatherResourceComplete, ChannelNameGatherResourceFailed, ChannelNameGatherSummaryRequested, ChannelNameGatherSummaryResult, ChannelNameGatherSummaryFailed, ChannelNameGatherReferencedByRequested, ChannelNameGatherReferencedByResult, ChannelNameGatherReferencedByFailed, ChannelNameGatherLimitsRequested, ChannelNameGatherLimitsResult, ChannelNameGatherLimitsFailed, ChannelNameBrowseResourceRequested, ChannelNameBrowseResourceResult, ChannelNameBrowseResourceFailed, ChannelNameBrowseResourcesRequested, ChannelNameBrowseResourcesResult, ChannelNameBrowseResourcesFailed, ChannelNameBrowseAnnotationRequested, ChannelNameBrowseAnnotationResult, ChannelNameBrowseAnnotationFailed, ChannelNameBrowseEventsRequested, ChannelNameBrowseEventsResult, ChannelNameBrowseEventsFailed, ChannelNameBrowseAnnotationHistoryRequested, ChannelNameBrowseAnnotationHistoryResult, ChannelNameBrowseAnnotationHistoryFailed, ChannelNameBrowseEntityTypesRequested, ChannelNameBrowseEntityTypesResult, ChannelNameBrowseEntityTypesFailed, ChannelNameBrowseTagSchemasRequested, ChannelNameBrowseTagSchemasResult, ChannelNameBrowseTagSchemasFailed, ChannelNameBrowseEnginesRequested, ChannelNameBrowseEnginesResult, ChannelNameBrowseEnginesFailed, ChannelNameBrowseProfilesRequested, ChannelNameBrowseProfilesResult, ChannelNameBrowseProfilesFailed, ChannelNameBrowseKbRequested, ChannelNameBrowseKbResult, ChannelNameBrowseKbFailed, ChannelNameBrowseDirectoryRequested, ChannelNameBrowseDirectoryResult, ChannelNameBrowseDirectoryFailed, ChannelNameBrowseConversationsRequested, ChannelNameBrowseConversationsResult, ChannelNameBrowseConversationsFailed, ChannelNameBrowseClick, ChannelNameBrowseResourceOpen, ChannelNameBrowseResourceViewed, ChannelNameBrowseEntityTypeClicked, ChannelNamePanelToggle, ChannelNamePanelOpen, ChannelNamePanelClose, ChannelNameShellSidebarToggle, ChannelNameTabsClose, ChannelNameTabsReorder, ChannelNameNavLinkClicked, ChannelNameNavPush, ChannelNameNavExternal, ChannelNameBeckonHover, ChannelNameBeckonFocus, ChannelNameBeckonSparkle, ChannelNameJobAssigned, ChannelNameJobCancelAccepted, ChannelNameJobReleased, ChannelNameJobCompleted, ChannelNameJobFailed, ChannelNameJobCancelled, ChannelNameJobAppend, ChannelNameJobAppendOk, ChannelNameJobAppendFailed, ChannelNameJobReportProgress, ChannelNameJobCheckpoint, ChannelNameJobAnnounce, ChannelNameJobStatusRequested, ChannelNameJobListRequested, ChannelNameJobCreate, ChannelNameJobAsk, ChannelNameJobTake, ChannelNameJobClaim, ChannelNameJobSettle, ChannelNameJobCancelRequested, ChannelNameJobRegisterWorkers, ChannelNameJobWorkersRequested, ChannelNameJobStatusResult, ChannelNameJobStatusFailed, ChannelNameJobListResult, ChannelNameJobListFailed, ChannelNameJobCreated, ChannelNameJobCreateFailed, ChannelNameJobAskOk, ChannelNameJobAskFailed, ChannelNameJobTakeOk, ChannelNameJobTakeFailed, ChannelNameJobClaimed, ChannelNameJobClaimFailed, ChannelNameJobSettleOk, ChannelNameJobSettleFailed, ChannelNameJobCancelOk, ChannelNameJobCancelFailed, ChannelNameJobRegisterWorkersOk, ChannelNameJobRegisterWorkersFailed, ChannelNameJobWorkersResult, ChannelNameJobWorkersFailed, ChannelNameConversationRunStarted, ChannelNameConversationToolsCalled, ChannelNameConversationToolReturned, ChannelNameConversationRunEnded, ChannelNameConversationStartRun, ChannelNameConversationStartRunOk, ChannelNameConversationStartRunFailed, ChannelNameConversationCallTools, ChannelNameConversationCallToolsOk, ChannelNameConversationCallToolsFailed, ChannelNameConversationReturnTool, ChannelNameConversationReturnToolOk, ChannelNameConversationReturnToolFailed, ChannelNameConversationEndRun, ChannelNameConversationEndRunOk, ChannelNameConversationEndRunFailed, ChannelNameWeaveApplied, ChannelNameSmeltSettled, ChannelNameWeaveRebuild, ChannelNameWeaveRebuildOk, ChannelNameWeaveRebuildFailed, ChannelNameSettingsThemeChanged, ChannelNameSettingsLineNumbersToggled, ChannelNameSettingsLocaleChanged, ChannelNameSettingsHoverDelayChanged, ChannelNameBusResumeGap, ChannelNameSessionJoined, ChannelNameSessionLeft:
		return true
	}
	return false
}

// ClaimOptions How long a worker's claims wait for what they wait on. A wait
// left out is definitions/tables/client/timing.ml's of the same name.
type ClaimOptions struct {
	// JobClaimTimeoutMs How long it waits for the dispatcher's answer to a
	// claim, a registration or an end, in milliseconds.
	JobClaimTimeoutMs *int `json:"jobClaimTimeoutMs,omitempty"`
	// HeldJobStallMs How long a held job may show no activity before it is
	// called stalled, in milliseconds.
	HeldJobStallMs *int `json:"heldJobStallMs,omitempty"`
	// HeldJobStallCheckMs How often it looks at how long a held job has shown no
	// activity, in milliseconds.
	HeldJobStallCheckMs *int `json:"heldJobStallCheckMs,omitempty"`
	// MarkCommitTimeoutMs How long it waits for the record to acknowledge a
	// commit of annotations before it sends the batch again, in milliseconds. A
	// commit has twice this in all.
	MarkCommitTimeoutMs *int `json:"markCommitTimeoutMs,omitempty"`
	// MarkCommitAgainMs How long it waits before it sends a batch of annotations
	// again, after a sending that failed otherwise than for want of time, in
	// milliseconds.
	MarkCommitAgainMs *int `json:"markCommitAgainMs,omitempty"`
}

// ClaimRefusal A claim refused for a reason other than that nothing is
// pending, which is no fault: what a worker's claims say on `refused`
// (contract/WORKER-CONTRACT.md § Claiming). A `bus.not-registered` is none of
// these either: the client registers its workers again, and claims again.
type ClaimRefusal struct {
	// Code The bus code the reply was read as, or null when the refusal was the
	// worker's own: a reply its schema does not allow. Never a code the reply
	// did not state, and never `bus.none-pending`.
	Code *BusRequestErrorCode `json:"code"`
	// Message What the refusal said.
	Message string `json:"message"`
}

// ClientConnectionStates definitions/tables/client/connection_states.ml:
// where a client's stream can be, and where it can move from each.
type ClientConnectionStates struct {
	// Comment The rule the table states, in prose.
	Comment string `json:"$comment"`
	// States Each state, in ConnectionState's order, what it means, and the
	// states it can move to.
	States []ClientConnectionStatesStatesItem `json:"states"`
}

// MarshalJSON writes v, each list its schema requires that Go holds as nil
// written as the empty list.
func (v ClientConnectionStates) MarshalJSON() ([]byte, error) {
	type written ClientConnectionStates
	v.States = listOf(v.States)
	return json.Marshal(written(v))
}

type ClientConnectionStatesStatesItem struct {
	State ConnectionState `json:"state"`
	// Meaning What the state is, in prose.
	Meaning string `json:"meaning"`
	// Moves The states it can move to, in ConnectionState's order; none for a
	// terminal state.
	Moves []ConnectionState `json:"moves"`
}

// MarshalJSON writes v, each list its schema requires that Go holds as nil
// written as the empty list.
func (v ClientConnectionStatesStatesItem) MarshalJSON() ([]byte, error) {
	type written ClientConnectionStatesStatesItem
	v.Moves = listOf(v.Moves)
	return json.Marshal(written(v))
}

// ClientOptionDefaults definitions/tables/client/option_defaults.ml: what a
// public option of a Xynolog client is when its caller leaves it out, where
// the client, not the service, decides.
type ClientOptionDefaults struct {
	// Comment The rule the table states, in prose.
	Comment string `json:"$comment"`
	// Defaults Each default, once.
	Defaults []ClientOptionDefaultsDefaultsItem `json:"defaults"`
}

// MarshalJSON writes v, each list its schema requires that Go holds as nil
// written as the empty list.
func (v ClientOptionDefaults) MarshalJSON() ([]byte, error) {
	type written ClientOptionDefaults
	v.Defaults = listOf(v.Defaults)
	return json.Marshal(written(v))
}

type ClientOptionDefaultsDefaultsItem struct {
	// Method What takes the option, as definitions/tables/client/surface.ml
	// names it: a namespace's method, or a module's function, the two joined by
	// a dot.
	Method string `json:"method"`
	// Parameter The parameter it is, or the parameter whose member it is.
	Parameter string `json:"parameter"`
	// Option The member of the parameter it is, where the parameter is an object
	// of options. Absent: the parameter itself.
	Option *string `json:"option,omitempty"`
	Value  any     `json:"value"`
	// Schema What the parameter is. Left out where it is the SDK's own: its
	// error, which no schema states.
	Schema *ClientOptionDefaultsDefaultsItemSchema `json:"schema,omitempty"`
	// Sends Where in the request the method sends it, as a JSON Pointer into a
	// case's `sends`. Absent: the option is not sent, and only changes what the
	// client does.
	Sends *string `json:"sends,omitempty"`
	// Docs What the option is, in prose.
	Docs string `json:"docs"`
}

// ClientOptionDefaultsDefaultsItemSchema What the parameter is. Left out
// where it is the SDK's own: its error, which no schema states.
type ClientOptionDefaultsDefaultsItemSchema struct {
	union[ClientOptionDefaultsDefaultsItemSchemaMember]
}

// ClientOptionDefaultsDefaultsItemSchemaMember is a member of
// ClientOptionDefaultsDefaultsItemSchema:
// ClientOptionDefaultsDefaultsItemSchemaReference,
// ClientOptionDefaultsDefaultsItemSchemaDateTime,
// ClientOptionDefaultsDefaultsItemSchemaTypeParameter,
// ClientOptionDefaultsDefaultsItemSchemaDecided.
type ClientOptionDefaultsDefaultsItemSchemaMember interface {
	memberOfClientOptionDefaultsDefaultsItemSchema()
}

// Member is the member this value is: the one whose schema admits it.
func (u ClientOptionDefaultsDefaultsItemSchema) Member() (any, error) {
	return u.member("ClientOptionDefaultsDefaultsItemSchema", clientOptionDefaultsDefaultsItemSchemaMembers)
}

// clientOptionDefaultsDefaultsItemSchemaMembers is what each member of
// ClientOptionDefaultsDefaultsItemSchema admits, and how a value of it is
// read.
var clientOptionDefaultsDefaultsItemSchemaMembers = []unionMember{
	{"ClientOptionDefaultsDefaultsItemSchemaReference", readAs[ClientOptionDefaultsDefaultsItemSchemaReference], []signature{{kind: objectKind, required: []string{"$ref"}, allowed: []string{"$ref", "typeArguments"}}}},
	{"ClientOptionDefaultsDefaultsItemSchemaDateTime", readAs[ClientOptionDefaultsDefaultsItemSchemaDateTime], []signature{{kind: objectKind, required: []string{"type", "description"}, allowed: []string{"type", "minimum", "maximum", "format", "description"}, fixed: []fixedValues{{"type", []any{"integer", "string", "boolean"}}, {"format", []any{"date-time"}}}}}},
	{"ClientOptionDefaultsDefaultsItemSchemaTypeParameter", readAs[ClientOptionDefaultsDefaultsItemSchemaTypeParameter], []signature{{kind: objectKind, required: []string{"typeParameter"}, allowed: []string{"typeParameter"}}}},
	{"ClientOptionDefaultsDefaultsItemSchemaDecided", readAs[ClientOptionDefaultsDefaultsItemSchemaDecided], []signature{{kind: objectKind, required: []string{"decided"}, allowed: []string{"decided"}}}},
}

type ClientOptionDefaultsDefaultsItemSchemaDateTime struct {
	// Type The value's type, where no component states one.
	Type ClientOptionDefaultsDefaultsItemSchemaDateTimeType `json:"type"`
	// Minimum The least an integer may be.
	Minimum *int `json:"minimum,omitempty"`
	// Maximum The most an integer may be.
	Maximum *int `json:"maximum,omitempty"`
	// Format The string's format, where it has one: `date-time` is an RFC 3339
	// time.
	Format *ClientOptionDefaultsDefaultsItemSchemaDateTimeFormat `json:"format,omitempty"`
	// Description What the value is.
	Description string `json:"description"`
}

func (ClientOptionDefaultsDefaultsItemSchemaDateTime) memberOfClientOptionDefaultsDefaultsItemSchema() {
}

// ClientOptionDefaultsDefaultsItemSchemaDateTimeFormat The string's format,
// where it has one: `date-time` is an RFC 3339 time.
type ClientOptionDefaultsDefaultsItemSchemaDateTimeFormat string

// The values of ClientOptionDefaultsDefaultsItemSchemaDateTimeFormat.
const (
	ClientOptionDefaultsDefaultsItemSchemaDateTimeFormatDateTime ClientOptionDefaultsDefaultsItemSchemaDateTimeFormat = "date-time"
)

// Valid is whether e is one of
// ClientOptionDefaultsDefaultsItemSchemaDateTimeFormat's values.
func (e ClientOptionDefaultsDefaultsItemSchemaDateTimeFormat) Valid() bool {
	switch e {
	case ClientOptionDefaultsDefaultsItemSchemaDateTimeFormatDateTime:
		return true
	}
	return false
}

// ClientOptionDefaultsDefaultsItemSchemaDateTimeType The value's type, where
// no component states one.
type ClientOptionDefaultsDefaultsItemSchemaDateTimeType string

// The values of ClientOptionDefaultsDefaultsItemSchemaDateTimeType.
const (
	ClientOptionDefaultsDefaultsItemSchemaDateTimeTypeInteger ClientOptionDefaultsDefaultsItemSchemaDateTimeType = "integer"
	ClientOptionDefaultsDefaultsItemSchemaDateTimeTypeString  ClientOptionDefaultsDefaultsItemSchemaDateTimeType = "string"
	ClientOptionDefaultsDefaultsItemSchemaDateTimeTypeBoolean ClientOptionDefaultsDefaultsItemSchemaDateTimeType = "boolean"
)

// Valid is whether e is one of
// ClientOptionDefaultsDefaultsItemSchemaDateTimeType's values.
func (e ClientOptionDefaultsDefaultsItemSchemaDateTimeType) Valid() bool {
	switch e {
	case ClientOptionDefaultsDefaultsItemSchemaDateTimeTypeInteger, ClientOptionDefaultsDefaultsItemSchemaDateTimeTypeString, ClientOptionDefaultsDefaultsItemSchemaDateTimeTypeBoolean:
		return true
	}
	return false
}

type ClientOptionDefaultsDefaultsItemSchemaDecided struct {
	// Decided What a value decides: the schema a table names for it.
	Decided ClientOptionDefaultsDefaultsItemSchemaDecidedDecided `json:"decided"`
}

func (ClientOptionDefaultsDefaultsItemSchemaDecided) memberOfClientOptionDefaultsDefaultsItemSchema() {
}

// ClientOptionDefaultsDefaultsItemSchemaDecidedDecided What a value decides:
// the schema a table names for it.
type ClientOptionDefaultsDefaultsItemSchemaDecidedDecided struct {
	// By What decides it.
	By ClientOptionDefaultsDefaultsItemSchemaDecidedDecidedBy `json:"by"`
	// In The table that names the schema: `takes`, the member's own, by each of
	// the enum's values in its order; `channels`, what
	// definitions/tables/bus/registry.ml states a channel carries; `request` and
	// `result`, what it states an operation's request or its result carries.
	In ClientOptionDefaultsDefaultsItemSchemaDecidedDecidedIn `json:"in"`
}

// ClientOptionDefaultsDefaultsItemSchemaDecidedDecidedBy What decides it.
type ClientOptionDefaultsDefaultsItemSchemaDecidedDecidedBy struct {
	union[ClientOptionDefaultsDefaultsItemSchemaDecidedDecidedByMember]
}

// ClientOptionDefaultsDefaultsItemSchemaDecidedDecidedByMember is a member of
// ClientOptionDefaultsDefaultsItemSchemaDecidedDecidedBy:
// ClientOptionDefaultsDefaultsItemSchemaDecidedDecidedByByMember,
// ClientOptionDefaultsDefaultsItemSchemaDecidedDecidedByByParameter.
type ClientOptionDefaultsDefaultsItemSchemaDecidedDecidedByMember interface {
	memberOfClientOptionDefaultsDefaultsItemSchemaDecidedDecidedBy()
}

// Member is the member this value is: the one whose schema admits it.
func (u ClientOptionDefaultsDefaultsItemSchemaDecidedDecidedBy) Member() (any, error) {
	return u.member("ClientOptionDefaultsDefaultsItemSchemaDecidedDecidedBy", clientOptionDefaultsDefaultsItemSchemaDecidedDecidedByMembers)
}

// clientOptionDefaultsDefaultsItemSchemaDecidedDecidedByMembers is what each
// member of ClientOptionDefaultsDefaultsItemSchemaDecidedDecidedBy admits,
// and how a value of it is read.
var clientOptionDefaultsDefaultsItemSchemaDecidedDecidedByMembers = []unionMember{
	{"ClientOptionDefaultsDefaultsItemSchemaDecidedDecidedByByMember", readAs[ClientOptionDefaultsDefaultsItemSchemaDecidedDecidedByByMember], []signature{{kind: objectKind, required: []string{"member"}, allowed: []string{"member"}}}},
	{"ClientOptionDefaultsDefaultsItemSchemaDecidedDecidedByByParameter", readAs[ClientOptionDefaultsDefaultsItemSchemaDecidedDecidedByByParameter], []signature{{kind: objectKind, required: []string{"parameter"}, allowed: []string{"parameter"}}}},
}

type ClientOptionDefaultsDefaultsItemSchemaDecidedDecidedByByMember struct {
	// Member A member beside the function, whose value is of an enum: the schema
	// is what the function's `takes` names for it.
	Member string `json:"member"`
}

func (ClientOptionDefaultsDefaultsItemSchemaDecidedDecidedByByMember) memberOfClientOptionDefaultsDefaultsItemSchemaDecidedDecidedBy() {
}

type ClientOptionDefaultsDefaultsItemSchemaDecidedDecidedByByParameter struct {
	// Parameter Another parameter of the function, whose value names a channel
	// or an operation of definitions/tables/bus/registry.ml: the schema is what
	// the registry states the channel, or the operation's request or result,
	// carries.
	Parameter string `json:"parameter"`
}

func (ClientOptionDefaultsDefaultsItemSchemaDecidedDecidedByByParameter) memberOfClientOptionDefaultsDefaultsItemSchemaDecidedDecidedBy() {
}

// ClientOptionDefaultsDefaultsItemSchemaDecidedDecidedIn The table that names
// the schema: `takes`, the member's own, by each of the enum's values in its
// order; `channels`, what definitions/tables/bus/registry.ml states a channel
// carries; `request` and `result`, what it states an operation's request or
// its result carries.
type ClientOptionDefaultsDefaultsItemSchemaDecidedDecidedIn string

// The values of ClientOptionDefaultsDefaultsItemSchemaDecidedDecidedIn.
const (
	ClientOptionDefaultsDefaultsItemSchemaDecidedDecidedInTakes    ClientOptionDefaultsDefaultsItemSchemaDecidedDecidedIn = "takes"
	ClientOptionDefaultsDefaultsItemSchemaDecidedDecidedInChannels ClientOptionDefaultsDefaultsItemSchemaDecidedDecidedIn = "channels"
	ClientOptionDefaultsDefaultsItemSchemaDecidedDecidedInRequest  ClientOptionDefaultsDefaultsItemSchemaDecidedDecidedIn = "request"
	ClientOptionDefaultsDefaultsItemSchemaDecidedDecidedInResult   ClientOptionDefaultsDefaultsItemSchemaDecidedDecidedIn = "result"
)

// Valid is whether e is one of
// ClientOptionDefaultsDefaultsItemSchemaDecidedDecidedIn's values.
func (e ClientOptionDefaultsDefaultsItemSchemaDecidedDecidedIn) Valid() bool {
	switch e {
	case ClientOptionDefaultsDefaultsItemSchemaDecidedDecidedInTakes, ClientOptionDefaultsDefaultsItemSchemaDecidedDecidedInChannels, ClientOptionDefaultsDefaultsItemSchemaDecidedDecidedInRequest, ClientOptionDefaultsDefaultsItemSchemaDecidedDecidedInResult:
		return true
	}
	return false
}

type ClientOptionDefaultsDefaultsItemSchemaReference struct {
	// Ref The $id of a component, a member within one, or a client type of
	// definitions/schemas/client/types: an object is always one of these, so
	// that it is named.
	Ref string `json:"$ref"`
	// TypeArguments What each of the client type's type parameters is here, by
	// its name: a type parameter of the unit it is given in, or a schema a value
	// decides; one for each the client type's x-xynolog-typeParameters states,
	// and only where it states any.
	TypeArguments *map[string]ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValue `json:"typeArguments,omitempty"`
}

func (ClientOptionDefaultsDefaultsItemSchemaReference) memberOfClientOptionDefaultsDefaultsItemSchema() {
}

type ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValue struct {
	union[ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueMember]
}

// ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueMember is
// a member of
// ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValue:
// ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueTypeParameter,
// ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecided.
type ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueMember interface {
	memberOfClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValue()
}

// Member is the member this value is: the one whose schema admits it.
func (u ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValue) Member() (any, error) {
	return u.member("ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValue", clientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueMembers)
}

// clientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueMembers is
// what each member of
// ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValue admits,
// and how a value of it is read.
var clientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueMembers = []unionMember{
	{"ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueTypeParameter", readAs[ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueTypeParameter], []signature{{kind: objectKind, required: []string{"typeParameter"}, allowed: []string{"typeParameter"}}}},
	{"ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecided", readAs[ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecided], []signature{{kind: objectKind, required: []string{"decided"}, allowed: []string{"decided"}}}},
}

type ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecided struct {
	// Decided What a value decides: the schema a table names for it.
	Decided ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecidedDecided `json:"decided"`
}

func (ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecided) memberOfClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValue() {
}

// ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecidedDecided
// What a value decides: the schema a table names for it.
type ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecidedDecided struct {
	// By What decides it.
	By ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecidedDecidedBy `json:"by"`
	// In The table that names the schema: `takes`, the member's own, by each of
	// the enum's values in its order; `channels`, what
	// definitions/tables/bus/registry.ml states a channel carries; `request` and
	// `result`, what it states an operation's request or its result carries.
	In ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecidedDecidedIn `json:"in"`
}

// ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecidedDecidedBy
// What decides it.
type ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecidedDecidedBy struct {
	union[ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecidedDecidedByMember]
}

// ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecidedDecidedByMember
// is a member of
// ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecidedDecidedBy:
// ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecidedDecidedByByMember,
// ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecidedDecidedByByParameter.
type ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecidedDecidedByMember interface {
	memberOfClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecidedDecidedBy()
}

// Member is the member this value is: the one whose schema admits it.
func (u ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecidedDecidedBy) Member() (any, error) {
	return u.member("ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecidedDecidedBy", clientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecidedDecidedByMembers)
}

// clientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecidedDecidedByMembers
// is what each member of
// ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecidedDecidedBy
// admits, and how a value of it is read.
var clientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecidedDecidedByMembers = []unionMember{
	{"ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecidedDecidedByByMember", readAs[ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecidedDecidedByByMember], []signature{{kind: objectKind, required: []string{"member"}, allowed: []string{"member"}}}},
	{"ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecidedDecidedByByParameter", readAs[ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecidedDecidedByByParameter], []signature{{kind: objectKind, required: []string{"parameter"}, allowed: []string{"parameter"}}}},
}

type ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecidedDecidedByByMember struct {
	// Member A member beside the function, whose value is of an enum: the schema
	// is what the function's `takes` names for it.
	Member string `json:"member"`
}

func (ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecidedDecidedByByMember) memberOfClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecidedDecidedBy() {
}

type ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecidedDecidedByByParameter struct {
	// Parameter Another parameter of the function, whose value names a channel
	// or an operation of definitions/tables/bus/registry.ml: the schema is what
	// the registry states the channel, or the operation's request or result,
	// carries.
	Parameter string `json:"parameter"`
}

func (ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecidedDecidedByByParameter) memberOfClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecidedDecidedBy() {
}

// ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecidedDecidedIn
// The table that names the schema: `takes`, the member's own, by each of the
// enum's values in its order; `channels`, what
// definitions/tables/bus/registry.ml states a channel carries; `request` and
// `result`, what it states an operation's request or its result carries.
type ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecidedDecidedIn string

// The values of
// ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecidedDecidedIn.
const (
	ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecidedDecidedInTakes    ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecidedDecidedIn = "takes"
	ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecidedDecidedInChannels ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecidedDecidedIn = "channels"
	ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecidedDecidedInRequest  ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecidedDecidedIn = "request"
	ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecidedDecidedInResult   ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecidedDecidedIn = "result"
)

// Valid is whether e is one of
// ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecidedDecidedIn's
// values.
func (e ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecidedDecidedIn) Valid() bool {
	switch e {
	case ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecidedDecidedInTakes, ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecidedDecidedInChannels, ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecidedDecidedInRequest, ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecidedDecidedInResult:
		return true
	}
	return false
}

type ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueTypeParameter struct {
	// TypeParameter A type parameter of the state unit the member is of, by its
	// name: what it is, the unit's maker says.
	TypeParameter string `json:"typeParameter"`
}

func (ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueTypeParameter) memberOfClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValue() {
}

type ClientOptionDefaultsDefaultsItemSchemaTypeParameter struct {
	// TypeParameter A type parameter of the state unit the member is of, by its
	// name: what it is, the unit's maker says.
	TypeParameter string `json:"typeParameter"`
}

func (ClientOptionDefaultsDefaultsItemSchemaTypeParameter) memberOfClientOptionDefaultsDefaultsItemSchema() {
}

// ClientRefresh definitions/tables/client/refresh.ml: what a Xynolog client
// asks again for, and when.
type ClientRefresh struct {
	// Comment The rule the table states, in prose.
	Comment string `json:"$comment"`
	// Queries The live queries.
	Queries []ClientRefreshQueriesItem `json:"queries"`
	// Refresh A row per trigger.
	Refresh []ClientRefreshRefreshItem `json:"refresh"`
}

// MarshalJSON writes v, each list its schema requires that Go holds as nil
// written as the empty list.
func (v ClientRefresh) MarshalJSON() ([]byte, error) {
	type written ClientRefresh
	v.Queries = listOf(v.Queries)
	v.Refresh = listOf(v.Refresh)
	return json.Marshal(written(v))
}

type ClientRefreshQueriesItem struct {
	union[ClientRefreshQueriesItemMember]
}

// ClientRefreshQueriesItemMember is a member of ClientRefreshQueriesItem:
// ClientRefreshQueriesItemAsks, ClientRefreshQueriesItemReads.
type ClientRefreshQueriesItemMember interface {
	memberOfClientRefreshQueriesItem()
}

// Member is the member this value is: the one whose schema admits it.
func (u ClientRefreshQueriesItem) Member() (any, error) {
	return u.member("ClientRefreshQueriesItem", clientRefreshQueriesItemMembers)
}

// clientRefreshQueriesItemMembers is what each member of
// ClientRefreshQueriesItem admits, and how a value of it is read.
var clientRefreshQueriesItemMembers = []unionMember{
	{"ClientRefreshQueriesItemAsks", readAs[ClientRefreshQueriesItemAsks], []signature{{kind: objectKind, required: []string{"name", "asks", "value", "docs"}, allowed: []string{"name", "per", "asks", "persisted", "value", "docs"}, fixed: []fixedValues{{"per", []any{"resource", "annotation", "filters", "resource-filters", "conversation", "conversation-run"}}, {"persisted", []any{true}}}}}},
	{"ClientRefreshQueriesItemReads", readAs[ClientRefreshQueriesItemReads], []signature{{kind: objectKind, required: []string{"name", "reads", "value", "docs"}, allowed: []string{"name", "per", "reads", "persisted", "value", "docs"}, fixed: []fixedValues{{"per", []any{"resource", "annotation", "filters", "resource-filters", "conversation", "conversation-run"}}, {"persisted", []any{true}}}}}},
}

// ClientRefreshQueriesItemAsks A live query that asks an operation of the
// registry, by its request's channel.
type ClientRefreshQueriesItemAsks struct {
	// Name A query, by its name.
	Name string `json:"name"`
	// Per What one is kept per; absent, the knowledge base has one.
	Per *ClientRefreshQueriesItemAsksPer `json:"per,omitempty"`
	// Asks The channel's name.
	Asks string `json:"asks"`
	// Persisted Its answers are kept across a client's lives.
	Persisted *ClientRefreshQueriesItemAsksPersisted `json:"persisted,omitempty"`
	// Value A reference to the schema of its value.
	Value ClientRefreshQueriesItemAsksValue `json:"value"`
	// Docs What it is, in prose.
	Docs string `json:"docs"`
}

func (ClientRefreshQueriesItemAsks) memberOfClientRefreshQueriesItem() {}

// ClientRefreshQueriesItemAsksPer What one is kept per; absent, the knowledge
// base has one.
type ClientRefreshQueriesItemAsksPer string

// The values of ClientRefreshQueriesItemAsksPer.
const (
	ClientRefreshQueriesItemAsksPerResource        ClientRefreshQueriesItemAsksPer = "resource"
	ClientRefreshQueriesItemAsksPerAnnotation      ClientRefreshQueriesItemAsksPer = "annotation"
	ClientRefreshQueriesItemAsksPerFilters         ClientRefreshQueriesItemAsksPer = "filters"
	ClientRefreshQueriesItemAsksPerResourceFilters ClientRefreshQueriesItemAsksPer = "resource-filters"
	ClientRefreshQueriesItemAsksPerConversation    ClientRefreshQueriesItemAsksPer = "conversation"
	ClientRefreshQueriesItemAsksPerConversationRun ClientRefreshQueriesItemAsksPer = "conversation-run"
)

// Valid is whether e is one of ClientRefreshQueriesItemAsksPer's values.
func (e ClientRefreshQueriesItemAsksPer) Valid() bool {
	switch e {
	case ClientRefreshQueriesItemAsksPerResource, ClientRefreshQueriesItemAsksPerAnnotation, ClientRefreshQueriesItemAsksPerFilters, ClientRefreshQueriesItemAsksPerResourceFilters, ClientRefreshQueriesItemAsksPerConversation, ClientRefreshQueriesItemAsksPerConversationRun:
		return true
	}
	return false
}

// ClientRefreshQueriesItemAsksPersisted Its answers are kept across a
// client's lives.
type ClientRefreshQueriesItemAsksPersisted bool

// The values of ClientRefreshQueriesItemAsksPersisted.
const (
	ClientRefreshQueriesItemAsksPersistedTrue ClientRefreshQueriesItemAsksPersisted = true
)

// Valid is whether e is one of ClientRefreshQueriesItemAsksPersisted's
// values.
func (e ClientRefreshQueriesItemAsksPersisted) Valid() bool {
	switch e {
	case ClientRefreshQueriesItemAsksPersistedTrue:
		return true
	}
	return false
}

// ClientRefreshQueriesItemAsksValue A reference to the schema of its value.
type ClientRefreshQueriesItemAsksValue struct {
	// Ref The $id of the schema of what its cache holds for a key: a component,
	// or a member within one.
	Ref string `json:"$ref"`
}

// ClientRefreshQueriesItemReads A live query that reads a GET of the
// gateway's API.
type ClientRefreshQueriesItemReads struct {
	// Name A query, by its name.
	Name string `json:"name"`
	// Per What one is kept per; absent, the knowledge base has one.
	Per *ClientRefreshQueriesItemReadsPer `json:"per,omitempty"`
	// Reads The GET of the gateway's API it reads.
	Reads string `json:"reads"`
	// Persisted Its answers are kept across a client's lives.
	Persisted *ClientRefreshQueriesItemReadsPersisted `json:"persisted,omitempty"`
	// Value A reference to the schema of its value.
	Value ClientRefreshQueriesItemReadsValue `json:"value"`
	// Docs What it is, in prose.
	Docs string `json:"docs"`
}

func (ClientRefreshQueriesItemReads) memberOfClientRefreshQueriesItem() {}

// ClientRefreshQueriesItemReadsPer What one is kept per; absent, the
// knowledge base has one.
type ClientRefreshQueriesItemReadsPer string

// The values of ClientRefreshQueriesItemReadsPer.
const (
	ClientRefreshQueriesItemReadsPerResource        ClientRefreshQueriesItemReadsPer = "resource"
	ClientRefreshQueriesItemReadsPerAnnotation      ClientRefreshQueriesItemReadsPer = "annotation"
	ClientRefreshQueriesItemReadsPerFilters         ClientRefreshQueriesItemReadsPer = "filters"
	ClientRefreshQueriesItemReadsPerResourceFilters ClientRefreshQueriesItemReadsPer = "resource-filters"
	ClientRefreshQueriesItemReadsPerConversation    ClientRefreshQueriesItemReadsPer = "conversation"
	ClientRefreshQueriesItemReadsPerConversationRun ClientRefreshQueriesItemReadsPer = "conversation-run"
)

// Valid is whether e is one of ClientRefreshQueriesItemReadsPer's values.
func (e ClientRefreshQueriesItemReadsPer) Valid() bool {
	switch e {
	case ClientRefreshQueriesItemReadsPerResource, ClientRefreshQueriesItemReadsPerAnnotation, ClientRefreshQueriesItemReadsPerFilters, ClientRefreshQueriesItemReadsPerResourceFilters, ClientRefreshQueriesItemReadsPerConversation, ClientRefreshQueriesItemReadsPerConversationRun:
		return true
	}
	return false
}

// ClientRefreshQueriesItemReadsPersisted Its answers are kept across a
// client's lives.
type ClientRefreshQueriesItemReadsPersisted bool

// The values of ClientRefreshQueriesItemReadsPersisted.
const (
	ClientRefreshQueriesItemReadsPersistedTrue ClientRefreshQueriesItemReadsPersisted = true
)

// Valid is whether e is one of ClientRefreshQueriesItemReadsPersisted's
// values.
func (e ClientRefreshQueriesItemReadsPersisted) Valid() bool {
	switch e {
	case ClientRefreshQueriesItemReadsPersistedTrue:
		return true
	}
	return false
}

// ClientRefreshQueriesItemReadsValue A reference to the schema of its value.
type ClientRefreshQueriesItemReadsValue struct {
	// Ref The $id of the schema of what its cache holds for a key: a component,
	// or a member within one.
	Ref string `json:"$ref"`
}

type ClientRefreshRefreshItem struct {
	union[ClientRefreshRefreshItemMember]
}

// ClientRefreshRefreshItemMember is a member of ClientRefreshRefreshItem:
// ClientRefreshRefreshItemOn, ClientRefreshRefreshItemStream.
type ClientRefreshRefreshItemMember interface {
	memberOfClientRefreshRefreshItem()
}

// Member is the member this value is: the one whose schema admits it.
func (u ClientRefreshRefreshItem) Member() (any, error) {
	return u.member("ClientRefreshRefreshItem", clientRefreshRefreshItemMembers)
}

// clientRefreshRefreshItemMembers is what each member of
// ClientRefreshRefreshItem admits, and how a value of it is read.
var clientRefreshRefreshItemMembers = []unionMember{
	{"ClientRefreshRefreshItemOn", readAs[ClientRefreshRefreshItemOn], []signature{{kind: objectKind, required: []string{"on", "docs"}, allowed: []string{"on", "when", "reach", "names", "carries", "refetches", "writes", "removes", "docs"}, fixed: []fixedValues{{"when", []any{"enriched", "unenriched"}}, {"reach", []any{"subject", "held"}}}}}},
	{"ClientRefreshRefreshItemStream", readAs[ClientRefreshRefreshItemStream], []signature{{kind: objectKind, required: []string{"stream", "docs"}, allowed: []string{"stream", "reach", "refetches", "docs"}, fixed: []fixedValues{{"stream", []any{"reopened", "unreadable"}}, {"reach", []any{"subject", "held"}}}}}},
}

// ClientRefreshRefreshItemOn A row for a channel's events.
type ClientRefreshRefreshItemOn struct {
	// On The channel's name.
	On string `json:"on"`
	// When Which of a channel's two ways of event the row is for.
	When *ClientRefreshRefreshItemOnWhen `json:"when,omitempty"`
	// Reach Which keys the row reaches: the event's subject, or every key held.
	Reach *ClientRefreshRefreshItemOnReach `json:"reach,omitempty"`
	// Names Where in the event a subject row finds what it names.
	Names *ClientRefreshRefreshItemOnNames `json:"names,omitempty"`
	// Carries A way into the event's payload: the names of the members it passes
	// through and of its own, joined by dots.
	Carries *string `json:"carries,omitempty"`
	// Refetches The queries asked again.
	Refetches *[]string `json:"refetches,omitempty"`
	// Writes The queries whose new value the event carries.
	Writes *[]string `json:"writes,omitempty"`
	// Removes The queries whose entity the event says is gone.
	Removes *[]string `json:"removes,omitempty"`
	// Docs What it is, in prose.
	Docs string `json:"docs"`
}

func (ClientRefreshRefreshItemOn) memberOfClientRefreshRefreshItem() {}

// ClientRefreshRefreshItemOnNames Where in the event a subject row finds what
// it names.
type ClientRefreshRefreshItemOnNames struct {
	// Resource A way into the event's payload: the names of the members it
	// passes through and of its own, joined by dots.
	Resource *string `json:"resource,omitempty"`
	// Annotation A way into the event's payload: the names of the members it
	// passes through and of its own, joined by dots.
	Annotation *string `json:"annotation,omitempty"`
	// Conversation A way into the event's payload: the names of the members it
	// passes through and of its own, joined by dots.
	Conversation *string `json:"conversation,omitempty"`
	// Run A way into the event's payload: the names of the members it passes
	// through and of its own, joined by dots.
	Run *string `json:"run,omitempty"`
}

// ClientRefreshRefreshItemOnReach Which keys the row reaches: the event's
// subject, or every key held.
type ClientRefreshRefreshItemOnReach string

// The values of ClientRefreshRefreshItemOnReach.
const (
	ClientRefreshRefreshItemOnReachSubject ClientRefreshRefreshItemOnReach = "subject"
	ClientRefreshRefreshItemOnReachHeld    ClientRefreshRefreshItemOnReach = "held"
)

// Valid is whether e is one of ClientRefreshRefreshItemOnReach's values.
func (e ClientRefreshRefreshItemOnReach) Valid() bool {
	switch e {
	case ClientRefreshRefreshItemOnReachSubject, ClientRefreshRefreshItemOnReachHeld:
		return true
	}
	return false
}

// ClientRefreshRefreshItemOnWhen Which of a channel's two ways of event the
// row is for.
type ClientRefreshRefreshItemOnWhen string

// The values of ClientRefreshRefreshItemOnWhen.
const (
	ClientRefreshRefreshItemOnWhenEnriched   ClientRefreshRefreshItemOnWhen = "enriched"
	ClientRefreshRefreshItemOnWhenUnenriched ClientRefreshRefreshItemOnWhen = "unenriched"
)

// Valid is whether e is one of ClientRefreshRefreshItemOnWhen's values.
func (e ClientRefreshRefreshItemOnWhen) Valid() bool {
	switch e {
	case ClientRefreshRefreshItemOnWhenEnriched, ClientRefreshRefreshItemOnWhenUnenriched:
		return true
	}
	return false
}

// ClientRefreshRefreshItemStream A row for what befalls the stream itself.
type ClientRefreshRefreshItemStream struct {
	// Stream `reopened`, the stream open again after a drop; or `unreadable`, an
	// event that cannot be read.
	Stream ClientRefreshRefreshItemStreamStream `json:"stream"`
	// Reach Which keys the row reaches: the event's subject, or every key held.
	Reach *ClientRefreshRefreshItemOnReach `json:"reach,omitempty"`
	// Refetches The queries asked again.
	Refetches *[]string `json:"refetches,omitempty"`
	// Docs What it is, in prose.
	Docs string `json:"docs"`
}

func (ClientRefreshRefreshItemStream) memberOfClientRefreshRefreshItem() {}

// ClientRefreshRefreshItemStreamStream `reopened`, the stream open again
// after a drop; or `unreadable`, an event that cannot be read.
type ClientRefreshRefreshItemStreamStream string

// The values of ClientRefreshRefreshItemStreamStream.
const (
	ClientRefreshRefreshItemStreamStreamReopened   ClientRefreshRefreshItemStreamStream = "reopened"
	ClientRefreshRefreshItemStreamStreamUnreadable ClientRefreshRefreshItemStreamStream = "unreadable"
)

// Valid is whether e is one of ClientRefreshRefreshItemStreamStream's values.
func (e ClientRefreshRefreshItemStreamStream) Valid() bool {
	switch e {
	case ClientRefreshRefreshItemStreamStreamReopened, ClientRefreshRefreshItemStreamStreamUnreadable:
		return true
	}
	return false
}

// ClientSecretForm The form a service account that holds a client secret
// posts to its issuer's token endpoint for a client-credentials grant: its
// client id and secret in the body (RFC 6749 §2.3.1). An account that holds a
// key proves itself by the client assertion of
// definitions/tables/session/client_assertion_cases.ml instead.
type ClientSecretForm struct {
	// GrantType The grant,
	// definitions/tables/session/client_assertion_cases.ml's grantType.
	GrantType ClientSecretFormGrantType `json:"grant_type"`
	// ClientId The account's client id.
	ClientId string `json:"client_id"`
	// ClientSecret The account's client secret.
	ClientSecret string `json:"client_secret"`
}

// ClientSecretFormGrantType The grant,
// definitions/tables/session/client_assertion_cases.ml's grantType.
type ClientSecretFormGrantType string

// The values of ClientSecretFormGrantType.
const (
	ClientSecretFormGrantTypeClientCredentials ClientSecretFormGrantType = "client_credentials"
)

// Valid is whether e is one of ClientSecretFormGrantType's values.
func (e ClientSecretFormGrantType) Valid() bool {
	switch e {
	case ClientSecretFormGrantTypeClientCredentials:
		return true
	}
	return false
}

// ClientTesting definitions/tables/client/testing.ml: the testing kit every
// SDK ships.
type ClientTesting struct {
	// Comment The rule the table states, in prose.
	Comment string `json:"$comment"`
	// FaultActions What a faulty transport does to a request.
	FaultActions   []ClientTestingFaultActionsItem `json:"faultActions"`
	DelayMs        ClientTestingDelayMs            `json:"delayMs"`
	ScheduleLength ClientTestingScheduleLength     `json:"scheduleLength"`
	Slack          ClientTestingSlack              `json:"slack"`
	DeliveryOps    ClientTestingDeliveryOps        `json:"deliveryOps"`
	// Records The kit's records.
	Records []ClientTestingRecordsItem `json:"records"`
}

// MarshalJSON writes v, each list its schema requires that Go holds as nil
// written as the empty list.
func (v ClientTesting) MarshalJSON() ([]byte, error) {
	type written ClientTesting
	v.FaultActions = listOf(v.FaultActions)
	v.Records = listOf(v.Records)
	return json.Marshal(written(v))
}

type ClientTestingDelayMs struct {
	// Docs What it is, in prose.
	Docs string `json:"docs"`
	// Minimum The fewest milliseconds a drawn delay is.
	Minimum int `json:"minimum"`
	// Maximum The most milliseconds a drawn delay is.
	Maximum int `json:"maximum"`
}

type ClientTestingDeliveryOps struct {
	// Docs What it is, in prose.
	Docs string `json:"docs"`
	// Ops The steps an interleaving is of.
	Ops []string `json:"ops"`
}

// MarshalJSON writes v, each list its schema requires that Go holds as nil
// written as the empty list.
func (v ClientTestingDeliveryOps) MarshalJSON() ([]byte, error) {
	type written ClientTestingDeliveryOps
	v.Ops = listOf(v.Ops)
	return json.Marshal(written(v))
}

type ClientTestingFaultActionsItem struct {
	// Name The fault's type's name.
	Name string `json:"name"`
	// Kind The word that names the fault in a request log.
	Kind string `json:"kind"`
	// Docs What it is, in prose.
	Docs string `json:"docs"`
	// Holds The whole numbers the fault carries, by name.
	Holds []string `json:"holds"`
}

// MarshalJSON writes v, each list its schema requires that Go holds as nil
// written as the empty list.
func (v ClientTestingFaultActionsItem) MarshalJSON() ([]byte, error) {
	type written ClientTestingFaultActionsItem
	v.Holds = listOf(v.Holds)
	return json.Marshal(written(v))
}

type ClientTestingRecordsItem struct {
	// Name The record's type's name.
	Name string `json:"name"`
	// Docs What it is, in prose.
	Docs string `json:"docs"`
	// Members The record's members, named as
	// definitions/tables/client/surface.ml names members.
	Members []string `json:"members"`
}

// MarshalJSON writes v, each list its schema requires that Go holds as nil
// written as the empty list.
func (v ClientTestingRecordsItem) MarshalJSON() ([]byte, error) {
	type written ClientTestingRecordsItem
	v.Members = listOf(v.Members)
	return json.Marshal(written(v))
}

type ClientTestingScheduleLength struct {
	// Docs What it is, in prose.
	Docs string `json:"docs"`
	// Minimum The fewest faults a drawn schedule is of.
	Minimum int `json:"minimum"`
	// Maximum The most faults a drawn schedule is of.
	Maximum int `json:"maximum"`
}

type ClientTestingSlack struct {
	// Docs What it is, in prose.
	Docs string `json:"docs"`
	// Times How many times its reckoned bound a case is given.
	Times int `json:"times"`
}

type CloneResourceWithTokenResponse struct {
	// Token Generated clone token
	Token string `json:"token"`
	// ExpiresAt ISO 8601 timestamp when token expires
	ExpiresAt string             `json:"expiresAt"`
	Resource  ResourceDescriptor `json:"resource"`
}

// CodespaceRoot A codespace root: a codespace stack recorded on this machine.
type CodespaceRoot struct {
	// Placement Its stack runs in a GitHub codespace whose knowledge base is
	// forwarded here.
	Placement CodespaceRootPlacement `json:"placement"`
	// Repo owner/name GitHub slug — present for codespace placements, where the
	// repo is the stack's identity
	Repo string `json:"repo"`
	// Codespace The codespace's name.
	Codespace string `json:"codespace"`
	// Registered Whether the registry (roots.json) records it.
	Registered bool `json:"registered"`
	// Did The KB's did:web identifier, from its committed project file —
	// "did:web:" + its site.domain, verbatim. REQUIRED: a KB that declares no
	// domain has no identity to publish, and the launcher refuses to start it
	// rather than inventing or defaulting one. NOT unique on a machine: a did
	// names the knowledge base, not a running copy of it, so a local clone and a
	// codespace of the same repo legitimately share one and both are listed.
	// host:port is the unique field (at most one entry per address), so
	// consumers look up by ADDRESS and use the did to VERIFY that the copy they
	// reached is the KB they meant — an address alone cannot say which KB is
	// which, and an identity alone cannot say which copy.
	Did *KbDid `json:"did,omitempty"`
	// SiteName Human-readable site name from the KB's project file
	// (site.siteName), for display
	SiteName *string `json:"siteName,omitempty"`
	// CodespaceState GitHub's word for the codespace's state (Available,
	// Shutdown), when gh answered.
	CodespaceState *string `json:"codespaceState,omitempty"`
	// ForwardPort The port on this machine its knowledge base is forwarded to,
	// when one is recorded.
	ForwardPort *int `json:"forwardPort,omitempty"`
	// Forwarded Whether the recorded forward is alive.
	Forwarded *bool `json:"forwarded,omitempty"`
	// Reachable Whether its knowledge base answers through the forward.
	Reachable *bool `json:"reachable,omitempty"`
}

func (CodespaceRoot) memberOfRoot()          {}
func (CodespaceRoot) told() (string, string) { return "placement", "codespace" }

// CodespaceRootPlacement Its stack runs in a GitHub codespace whose knowledge
// base is forwarded here.
type CodespaceRootPlacement string

// The values of CodespaceRootPlacement.
const (
	CodespaceRootPlacementCodespace CodespaceRootPlacement = "codespace"
)

// Valid is whether e is one of CodespaceRootPlacement's values.
func (e CodespaceRootPlacement) Valid() bool {
	switch e {
	case CodespaceRootPlacementCodespace:
		return true
	}
	return false
}

// CommandError Error response for failed bus commands. Replaces native Error
// objects on the EventBus so payloads are serializable and OpenAPI-typed.
type CommandError struct {
	// Code Machine-readable failure class, for consumers that must BRANCH on why
	// a command failed rather than log it. Optional and deliberately sparse:
	// absent means 'no class declared', and every existing failure stays that
	// way. An enum rather than a free string so the vocabulary has an owner — an
	// unconstrained code is a mirror with no gate, and adding one should be a
	// deliberate spec change. `message` remains the human-readable text and is
	// unaffected. Members: `peer-unavailable` — the channel this command was
	// sent on has no subscriber, i.e. the service that answers it has not
	// connected yet, or it could not reach or write what it needs for an answer:
	// the record, or its own store. Transient by nature, which is what
	// distinguishes it from a refusal: retrying is the correct response.
	// `not-found` — what this command named is not here: a resource, or an
	// annotation on one, that this knowledge base as the Archivist holds it does
	// not have, or a job the queue has no record of. A verdict, not a symptom,
	// so unlike `peer-unavailable` retrying is pointless. Of
	// `browse:resource-requested` it is never the answer of a view that is
	// missing or behind, so a consumer may act destructively on that one (the
	// SDK deletes a restored tab). Absence is not denial: a future 'exists, but
	// not for you' must travel as its own code, never as this one.
	// `not-registered` — a `job:claim` for a worker that its account has not
	// registered, or no longer. Registering again mends it. `none-pending` — a
	// declined claim, not an error: the queue has no job that the worker takes.
	// Nothing went wrong; the one code a consumer PARKS on, meaning 'nothing to
	// do until a job is announced'. Emitted by `job:claim` only.
	Code *CommandErrorCode `json:"code,omitempty"`
	// Message Human-readable error message
	Message string `json:"message"`
	// Details Optional additional context (stack trace, field name, etc.)
	Details *string `json:"details,omitempty"`
}

// CommandErrorCode Machine-readable failure class, for consumers that must
// BRANCH on why a command failed rather than log it. Optional and
// deliberately sparse: absent means 'no class declared', and every existing
// failure stays that way. An enum rather than a free string so the vocabulary
// has an owner — an unconstrained code is a mirror with no gate, and adding
// one should be a deliberate spec change. `message` remains the
// human-readable text and is unaffected. Members: `peer-unavailable` — the
// channel this command was sent on has no subscriber, i.e. the service that
// answers it has not connected yet, or it could not reach or write what it
// needs for an answer: the record, or its own store. Transient by nature,
// which is what distinguishes it from a refusal: retrying is the correct
// response. `not-found` — what this command named is not here: a resource, or
// an annotation on one, that this knowledge base as the Archivist holds it
// does not have, or a job the queue has no record of. A verdict, not a
// symptom, so unlike `peer-unavailable` retrying is pointless. Of
// `browse:resource-requested` it is never the answer of a view that is
// missing or behind, so a consumer may act destructively on that one (the SDK
// deletes a restored tab). Absence is not denial: a future 'exists, but not
// for you' must travel as its own code, never as this one. `not-registered` —
// a `job:claim` for a worker that its account has not registered, or no
// longer. Registering again mends it. `none-pending` — a declined claim, not
// an error: the queue has no job that the worker takes. Nothing went wrong;
// the one code a consumer PARKS on, meaning 'nothing to do until a job is
// announced'. Emitted by `job:claim` only.
type CommandErrorCode string

// The values of CommandErrorCode.
const (
	CommandErrorCodePeerUnavailable CommandErrorCode = "peer-unavailable"
	CommandErrorCodeNotFound        CommandErrorCode = "not-found"
	CommandErrorCodeNotRegistered   CommandErrorCode = "not-registered"
	CommandErrorCodeNonePending     CommandErrorCode = "none-pending"
)

// Valid is whether e is one of CommandErrorCode's values.
func (e CommandErrorCode) Valid() bool {
	switch e {
	case CommandErrorCodePeerUnavailable, CommandErrorCodeNotFound, CommandErrorCodeNotRegistered, CommandErrorCodeNonePending:
		return true
	}
	return false
}

// CommentingJobParams What a commenting job takes: passages of the resource
// are marked, each with a comment on it.
type CommentingJobParams struct {
	Motivation CommentingJobParamsMotivation `json:"motivation"`
	// Instructions What to look for, in the caller's words. Added to the prompt.
	Instructions *string `json:"instructions,omitempty"`
	// Tone The voice the comments are written in.
	Tone *CommentingJobParamsTone `json:"tone,omitempty"`
	// Density How many annotations to aim for per 2000 words of the resource.
	Density *float64 `json:"density,omitempty"`
	// Language The language the annotations' own text is written in. BCP 47.
	Language *string `json:"language,omitempty"`
	// SourceLanguage The language of the resource being read. BCP 47.
	SourceLanguage *string `json:"sourceLanguage,omitempty"`
}

func (CommentingJobParams) memberOfMarkJobParams() {}
func (CommentingJobParams) told() (string, string) { return "motivation", "commenting" }

type CommentingJobParamsMotivation string

// The values of CommentingJobParamsMotivation.
const (
	CommentingJobParamsMotivationCommenting CommentingJobParamsMotivation = "commenting"
)

// Valid is whether e is one of CommentingJobParamsMotivation's values.
func (e CommentingJobParamsMotivation) Valid() bool {
	switch e {
	case CommentingJobParamsMotivationCommenting:
		return true
	}
	return false
}

// CommentingJobParamsTone The voice the comments are written in.
type CommentingJobParamsTone string

// The values of CommentingJobParamsTone.
const (
	CommentingJobParamsToneScholarly      CommentingJobParamsTone = "scholarly"
	CommentingJobParamsToneExplanatory    CommentingJobParamsTone = "explanatory"
	CommentingJobParamsToneConversational CommentingJobParamsTone = "conversational"
	CommentingJobParamsToneTechnical      CommentingJobParamsTone = "technical"
)

// Valid is whether e is one of CommentingJobParamsTone's values.
func (e CommentingJobParamsTone) Valid() bool {
	switch e {
	case CommentingJobParamsToneScholarly, CommentingJobParamsToneExplanatory, CommentingJobParamsToneConversational, CommentingJobParamsToneTechnical:
		return true
	}
	return false
}

// CompletedJobAppend A `job:completed` to append.
type CompletedJobAppend struct {
	Type    CompletedJobAppendType `json:"type"`
	Payload JobCompletedPayload    `json:"payload"`
}

func (CompletedJobAppend) memberOfJobAppendEvent() {}
func (CompletedJobAppend) told() (string, string)  { return "type", "job:completed" }

type CompletedJobAppendType string

// The values of CompletedJobAppendType.
const (
	CompletedJobAppendTypeJobCompleted CompletedJobAppendType = "job:completed"
)

// Valid is whether e is one of CompletedJobAppendType's values.
func (e CompletedJobAppendType) Valid() bool {
	switch e {
	case CompletedJobAppendTypeJobCompleted:
		return true
	}
	return false
}

// CompletedJobSettleCommand Its holder says that a job is done.
type CompletedJobSettleCommand struct {
	// UserId The emitter's verified DID, injected by the gateway. Clients do not
	// set this.
	UserId *UserId `json:"_userId,omitempty"`
	// Instrument What the emitter does this with, each thing by its name, when
	// they say: a model, an application, a pen. The knowledge base records it on
	// each event this command appends, beside the emitter's DID, as their own
	// word. Unlike `_userId`, which the gateway sets, nothing checks it.
	Instrument *[]Instrument `json:"instrument,omitempty"`
	JobId      JobId         `json:"jobId"`
	// Attempt The sender's attempt, which this ends.
	Attempt JobAttempt                       `json:"attempt"`
	Outcome CompletedJobSettleCommandOutcome `json:"outcome"`
	// Result What the holder has to say of the work. A program states it, and a
	// person need not. One of another kind of job than this one is refused. What
	// was made is no part of it: the record says that.
	Result *JobResult `json:"result,omitempty"`
}

func (CompletedJobSettleCommand) memberOfJobSettleCommand() {}
func (CompletedJobSettleCommand) told() (string, string)    { return "outcome", "completed" }

type CompletedJobSettleCommandOutcome string

// The values of CompletedJobSettleCommandOutcome.
const (
	CompletedJobSettleCommandOutcomeCompleted CompletedJobSettleCommandOutcome = "completed"
)

// Valid is whether e is one of CompletedJobSettleCommandOutcome's values.
func (e CompletedJobSettleCommandOutcome) Valid() bool {
	switch e {
	case CompletedJobSettleCommandOutcomeCompleted:
		return true
	}
	return false
}

// ConformanceBusFetch A request on the bus a live case expects the client to
// make, on this channel; `as` names its correlation id, for the backend to
// answer.
type ConformanceBusFetch struct {
	// Fetch The request's channel, a request of
	// definitions/tables/bus/registry.ml.
	Fetch   string `json:"fetch"`
	Payload any    `json:"payload,omitempty"`
	// As The request's correlation id, for the backend's answer.
	As string `json:"as"`
}

func (ConformanceBusFetch) memberOfConformanceStepFetchesFetchesItem() {}
func (ConformanceBusFetch) memberOfConformanceStep()                   {}

// ConformanceCase One case of the conformance corpus: a scenario every SDK's
// driver is put through, a JSON file of conformance/sdk/wire,
// conformance/sdk/live or conformance/worker/cases named by the case. What
// the client is asked to do, what the backend does around it, and the
// transcript a conforming client produces. conformance/sdk/README.md explains
// each step; the compiler holds every case of the corpus to this schema.
type ConformanceCase struct {
	// About What the case holds a client to, in a sentence.
	About string `json:"about"`
	// Source Where the protocol or the spec states it.
	Source string `json:"source"`
	// Planes The signal planes the case runs on. Absent, it runs on both.
	Planes *[]GatewayConfigSignalType `json:"planes,omitempty"`
	// Tier A live case's tier: `fleet`, what every SDK with a live layer does,
	// or `parity`, what one that implements all of CACHE-SEMANTICS does.
	Tier *ConformanceCaseTier `json:"tier,omitempty"`
	// Telemetry Run the client exporting to an OTLP receiver, with an
	// OpenTelemetry tracer installed. `recorded`: its sampler records every
	// span, and once the client has exited what it exported is held to
	// definitions/tables/sdk_telemetry/telemetry.ml; a worker case also holds
	// the worker to a trace of its own for each job it ran
	// (conformance/worker/README.md). `dropped`: its sampler drops every span
	// (OTEL_TRACES_SAMPLER `always_off`), and once the client has exited it has
	// exported the table's metrics and no span. Absent, the client runs with no
	// tracer installed and exports nothing.
	Telemetry *ConformanceCaseTelemetry `json:"telemetry,omitempty"`
	// Steps The steps, run in order.
	Steps []ConformanceStep `json:"steps"`
}

// MarshalJSON writes v, each list its schema requires that Go holds as nil
// written as the empty list.
func (v ConformanceCase) MarshalJSON() ([]byte, error) {
	type written ConformanceCase
	v.Steps = listOf(v.Steps)
	return json.Marshal(written(v))
}

// ConformanceCaseTelemetry Run the client exporting to an OTLP receiver, with
// an OpenTelemetry tracer installed. `recorded`: its sampler records every
// span, and once the client has exited what it exported is held to
// definitions/tables/sdk_telemetry/telemetry.ml; a worker case also holds the
// worker to a trace of its own for each job it ran
// (conformance/worker/README.md). `dropped`: its sampler drops every span
// (OTEL_TRACES_SAMPLER `always_off`), and once the client has exited it has
// exported the table's metrics and no span. Absent, the client runs with no
// tracer installed and exports nothing.
type ConformanceCaseTelemetry string

// The values of ConformanceCaseTelemetry.
const (
	ConformanceCaseTelemetryRecorded ConformanceCaseTelemetry = "recorded"
	ConformanceCaseTelemetryDropped  ConformanceCaseTelemetry = "dropped"
)

// Valid is whether e is one of ConformanceCaseTelemetry's values.
func (e ConformanceCaseTelemetry) Valid() bool {
	switch e {
	case ConformanceCaseTelemetryRecorded, ConformanceCaseTelemetryDropped:
		return true
	}
	return false
}

// ConformanceCaseTier A live case's tier: `fleet`, what every SDK with a live
// layer does, or `parity`, what one that implements all of CACHE-SEMANTICS
// does.
type ConformanceCaseTier string

// The values of ConformanceCaseTier.
const (
	ConformanceCaseTierFleet  ConformanceCaseTier = "fleet"
	ConformanceCaseTierParity ConformanceCaseTier = "parity"
)

// Valid is whether e is one of ConformanceCaseTier's values.
func (e ConformanceCaseTier) Valid() bool {
	switch e {
	case ConformanceCaseTierFleet, ConformanceCaseTierParity:
		return true
	}
	return false
}

// ConformanceDriverLine A line a conformance driver writes on its standard
// output, one JSON object each (conformance/sdk/README.md, "The driver
// protocol"; conformance/worker/README.md, "The worker driver"): that it is
// ready, an operation's outcome, or what its client observed as it happened.
// The suite refuses any other line.
type ConformanceDriverLine struct {
	union[ConformanceDriverLineMember]
}

// ConformanceDriverLineMember is a member of ConformanceDriverLine:
// ConformanceDriverLineReady, ConformanceDriverLineOk,
// ConformanceDriverLineFailed, ConformanceDriverLineAbandoned,
// ConformanceDriverLineUnsupported, ConformanceDriverLineMisuse,
// ConformanceDriverLineState, ConformanceDriverLineFrame,
// ConformanceDriverLineErrorStream, ConformanceDriverLineProgress,
// ConformanceDriverLineEmission, ConformanceDriverLineCompleted,
// ConformanceDriverLineClaimed, ConformanceDriverLineRefused,
// ConformanceDriverLineSignalled, ConformanceDriverLineStalled.
type ConformanceDriverLineMember interface {
	memberOfConformanceDriverLine()
}

// Member is the member this value is: the one whose schema admits it.
func (u ConformanceDriverLine) Member() (any, error) {
	return u.member("ConformanceDriverLine", conformanceDriverLineMembers)
}

// conformanceDriverLineMembers is what each member of ConformanceDriverLine
// admits, and how a value of it is read.
var conformanceDriverLineMembers = []unionMember{
	{"ConformanceDriverLineReady", readAs[ConformanceDriverLineReady], []signature{{kind: objectKind, required: []string{"ready"}, allowed: []string{"ready"}, fixed: []fixedValues{{"ready", []any{true}}}}}},
	{"ConformanceDriverLineOk", readAs[ConformanceDriverLineOk], []signature{{kind: objectKind, required: []string{"id", "ok"}, allowed: []string{"id", "ok"}}}},
	{"ConformanceDriverLineFailed", readAs[ConformanceDriverLineFailed], []signature{{kind: objectKind, required: []string{"id", "error"}, allowed: []string{"id", "error"}}}},
	{"ConformanceDriverLineAbandoned", readAs[ConformanceDriverLineAbandoned], []signature{{kind: objectKind, required: []string{"id", "abandoned"}, allowed: []string{"id", "abandoned"}, fixed: []fixedValues{{"abandoned", []any{true}}}}}},
	{"ConformanceDriverLineUnsupported", readAs[ConformanceDriverLineUnsupported], []signature{{kind: objectKind, required: []string{"id", "unsupported"}, allowed: []string{"id", "unsupported"}, fixed: []fixedValues{{"unsupported", []any{true}}}}}},
	{"ConformanceDriverLineMisuse", readAs[ConformanceDriverLineMisuse], []signature{{kind: objectKind, required: []string{"id", "misuse"}, allowed: []string{"id", "misuse"}}}},
	{"ConformanceDriverLineState", readAs[ConformanceDriverLineState], []signature{{kind: objectKind, required: []string{"state"}, allowed: []string{"state"}}}},
	{"ConformanceDriverLineFrame", readAs[ConformanceDriverLineFrame], []signature{{kind: objectKind, required: []string{"frame"}, allowed: []string{"frame"}}}},
	{"ConformanceDriverLineErrorStream", readAs[ConformanceDriverLineErrorStream], []signature{{kind: objectKind, required: []string{"error"}, allowed: []string{"error"}}}},
	{"ConformanceDriverLineProgress", readAs[ConformanceDriverLineProgress], []signature{{kind: objectKind, required: []string{"progress"}, allowed: []string{"progress"}}}},
	{"ConformanceDriverLineEmission", readAs[ConformanceDriverLineEmission], []signature{{kind: objectKind, required: []string{"emission"}, allowed: []string{"emission"}}}},
	{"ConformanceDriverLineCompleted", readAs[ConformanceDriverLineCompleted], []signature{{kind: objectKind, required: []string{"completed"}, allowed: []string{"completed"}}}},
	{"ConformanceDriverLineClaimed", readAs[ConformanceDriverLineClaimed], []signature{{kind: objectKind, required: []string{"claimed"}, allowed: []string{"claimed"}}}},
	{"ConformanceDriverLineRefused", readAs[ConformanceDriverLineRefused], []signature{{kind: objectKind, required: []string{"refused"}, allowed: []string{"refused"}}}},
	{"ConformanceDriverLineSignalled", readAs[ConformanceDriverLineSignalled], []signature{{kind: objectKind, required: []string{"signalled"}, allowed: []string{"signalled"}}}},
	{"ConformanceDriverLineStalled", readAs[ConformanceDriverLineStalled], []signature{{kind: objectKind, required: []string{"stalled"}, allowed: []string{"stalled"}}}},
}

// ConformanceDriverLineAbandoned The suite abandoned the operation, and the
// SDK reported nothing else.
type ConformanceDriverLineAbandoned struct {
	// Id The operation's id.
	Id int `json:"id"`
	// Abandoned It was abandoned.
	Abandoned ConformanceDriverLineAbandonedAbandoned `json:"abandoned"`
}

func (ConformanceDriverLineAbandoned) memberOfConformanceDriverLine() {}

// ConformanceDriverLineAbandonedAbandoned It was abandoned.
type ConformanceDriverLineAbandonedAbandoned bool

// The values of ConformanceDriverLineAbandonedAbandoned.
const (
	ConformanceDriverLineAbandonedAbandonedTrue ConformanceDriverLineAbandonedAbandoned = true
)

// Valid is whether e is one of ConformanceDriverLineAbandonedAbandoned's
// values.
func (e ConformanceDriverLineAbandonedAbandoned) Valid() bool {
	switch e {
	case ConformanceDriverLineAbandonedAbandonedTrue:
		return true
	}
	return false
}

// ConformanceDriverLineClaimed A worker driver: its worker claimed a job.
type ConformanceDriverLineClaimed struct {
	// Claimed The job the worker holds.
	Claimed ConformanceHeldJob `json:"claimed"`
}

func (ConformanceDriverLineClaimed) memberOfConformanceDriverLine() {}

// ConformanceDriverLineCompleted The live driver: the observer's live query
// completed.
type ConformanceDriverLineCompleted struct {
	// Completed The observer.
	Completed string `json:"completed"`
}

func (ConformanceDriverLineCompleted) memberOfConformanceDriverLine() {}

// ConformanceDriverLineEmission The live driver: an observer was given a
// state.
type ConformanceDriverLineEmission struct {
	// Emission The emission.
	Emission ConformanceDriverLineEmissionEmission `json:"emission"`
}

func (ConformanceDriverLineEmission) memberOfConformanceDriverLine() {}

// ConformanceDriverLineEmissionEmission The emission.
type ConformanceDriverLineEmissionEmission struct {
	// Observer The observer.
	Observer string `json:"observer"`
	// State The state.
	State ConformanceDriverLineEmissionEmissionState `json:"state"`
}

// ConformanceDriverLineEmissionEmissionState The state.
type ConformanceDriverLineEmissionEmissionState struct {
	union[ConformanceDriverLineEmissionEmissionStateMember]
}

// ConformanceDriverLineEmissionEmissionStateMember is a member of
// ConformanceDriverLineEmissionEmissionState:
// ConformanceDriverLineEmissionEmissionStatePending,
// ConformanceDriverLineEmissionEmissionStateReady,
// ConformanceDriverLineEmissionEmissionStateFailed.
type ConformanceDriverLineEmissionEmissionStateMember interface {
	memberOfConformanceDriverLineEmissionEmissionState()
}

// Member is the member this value is: the one whose schema admits it.
func (u ConformanceDriverLineEmissionEmissionState) Member() (any, error) {
	return u.member("ConformanceDriverLineEmissionEmissionState", conformanceDriverLineEmissionEmissionStateMembers)
}

// conformanceDriverLineEmissionEmissionStateMembers is what each member of
// ConformanceDriverLineEmissionEmissionState admits, and how a value of it is
// read.
var conformanceDriverLineEmissionEmissionStateMembers = []unionMember{
	{"ConformanceDriverLineEmissionEmissionStatePending", readAs[ConformanceDriverLineEmissionEmissionStatePending], []signature{{kind: objectKind, required: []string{"status"}, allowed: []string{"status"}, fixed: []fixedValues{{"status", []any{"pending"}}}}}},
	{"ConformanceDriverLineEmissionEmissionStateReady", readAs[ConformanceDriverLineEmissionEmissionStateReady], []signature{{kind: objectKind, required: []string{"status", "value"}, allowed: []string{"status", "value"}, fixed: []fixedValues{{"status", []any{"ready"}}}}}},
	{"ConformanceDriverLineEmissionEmissionStateFailed", readAs[ConformanceDriverLineEmissionEmissionStateFailed], []signature{{kind: objectKind, required: []string{"status", "error"}, allowed: []string{"status", "error"}, fixed: []fixedValues{{"status", []any{"failed"}}}}}},
}

type ConformanceDriverLineEmissionEmissionStateFailed struct {
	// Status The query failed.
	Status ConformanceDriverLineEmissionEmissionStateFailedStatus `json:"status"`
	// Error The failure.
	Error ConformanceFailure `json:"error"`
}

func (ConformanceDriverLineEmissionEmissionStateFailed) memberOfConformanceDriverLineEmissionEmissionState() {
}

// ConformanceDriverLineEmissionEmissionStateFailedStatus The query failed.
type ConformanceDriverLineEmissionEmissionStateFailedStatus string

// The values of ConformanceDriverLineEmissionEmissionStateFailedStatus.
const (
	ConformanceDriverLineEmissionEmissionStateFailedStatusFailed ConformanceDriverLineEmissionEmissionStateFailedStatus = "failed"
)

// Valid is whether e is one of
// ConformanceDriverLineEmissionEmissionStateFailedStatus's values.
func (e ConformanceDriverLineEmissionEmissionStateFailedStatus) Valid() bool {
	switch e {
	case ConformanceDriverLineEmissionEmissionStateFailedStatusFailed:
		return true
	}
	return false
}

type ConformanceDriverLineEmissionEmissionStatePending struct {
	// Status Nothing to show yet.
	Status ConformanceDriverLineEmissionEmissionStatePendingStatus `json:"status"`
}

func (ConformanceDriverLineEmissionEmissionStatePending) memberOfConformanceDriverLineEmissionEmissionState() {
}

// ConformanceDriverLineEmissionEmissionStatePendingStatus Nothing to show
// yet.
type ConformanceDriverLineEmissionEmissionStatePendingStatus string

// The values of ConformanceDriverLineEmissionEmissionStatePendingStatus.
const (
	ConformanceDriverLineEmissionEmissionStatePendingStatusPending ConformanceDriverLineEmissionEmissionStatePendingStatus = "pending"
)

// Valid is whether e is one of
// ConformanceDriverLineEmissionEmissionStatePendingStatus's values.
func (e ConformanceDriverLineEmissionEmissionStatePendingStatus) Valid() bool {
	switch e {
	case ConformanceDriverLineEmissionEmissionStatePendingStatusPending:
		return true
	}
	return false
}

type ConformanceDriverLineEmissionEmissionStateReady struct {
	// Status A value to show.
	Status ConformanceDriverLineEmissionEmissionStateReadyStatus `json:"status"`
	Value  any                                                   `json:"value"`
}

func (ConformanceDriverLineEmissionEmissionStateReady) memberOfConformanceDriverLineEmissionEmissionState() {
}

// ConformanceDriverLineEmissionEmissionStateReadyStatus A value to show.
type ConformanceDriverLineEmissionEmissionStateReadyStatus string

// The values of ConformanceDriverLineEmissionEmissionStateReadyStatus.
const (
	ConformanceDriverLineEmissionEmissionStateReadyStatusReady ConformanceDriverLineEmissionEmissionStateReadyStatus = "ready"
)

// Valid is whether e is one of
// ConformanceDriverLineEmissionEmissionStateReadyStatus's values.
func (e ConformanceDriverLineEmissionEmissionStateReadyStatus) Valid() bool {
	switch e {
	case ConformanceDriverLineEmissionEmissionStateReadyStatusReady:
		return true
	}
	return false
}

// ConformanceDriverLineErrorStream The error stream carried a failure.
type ConformanceDriverLineErrorStream struct {
	// Error The failure.
	Error ConformanceFailure `json:"error"`
}

func (ConformanceDriverLineErrorStream) memberOfConformanceDriverLine() {}

// ConformanceDriverLineFailed The SDK failed the operation.
type ConformanceDriverLineFailed struct {
	// Id The operation's id.
	Id int `json:"id"`
	// Error The failure.
	Error ConformanceFailure `json:"error"`
}

func (ConformanceDriverLineFailed) memberOfConformanceDriverLine() {}

// ConformanceDriverLineFrame A frame was delivered on a channel the driver
// listens to.
type ConformanceDriverLineFrame struct {
	// Frame The frame.
	Frame ConformanceDriverLineFrameFrame `json:"frame"`
}

func (ConformanceDriverLineFrame) memberOfConformanceDriverLine() {}

// ConformanceDriverLineFrameFrame The frame.
type ConformanceDriverLineFrameFrame struct {
	// Channel The channel.
	Channel string `json:"channel"`
	Payload any    `json:"payload,omitempty"`
	// CorrelationId The frame's correlation id, when it has one.
	CorrelationId *string `json:"correlationId,omitempty"`
	// Scope The frame's scope, when it has one.
	Scope *ResourceId `json:"scope,omitempty"`
	// Trace The trace the frame was delivered in
	// (definitions/schemas/client/types/delivered.ml `trace`), when it was
	// delivered in one: absent when its subscriber was handed none.
	Trace *TraceCarrier `json:"trace,omitempty"`
}

// ConformanceDriverLineMisuse The suite's arguments made no sense: the
// suite's mistake, never the SDK's.
type ConformanceDriverLineMisuse struct {
	// Id The operation's id.
	Id int `json:"id"`
	// Misuse What made no sense.
	Misuse string `json:"misuse"`
}

func (ConformanceDriverLineMisuse) memberOfConformanceDriverLine() {}

// ConformanceDriverLineOk The operation succeeded.
type ConformanceDriverLineOk struct {
	// Id The operation's id.
	Id int `json:"id"`
	Ok any `json:"ok"`
}

func (ConformanceDriverLineOk) memberOfConformanceDriverLine() {}

// ConformanceDriverLineProgress An upload reported how much of it has been
// sent.
type ConformanceDriverLineProgress struct {
	// Progress The report.
	Progress ConformanceDriverLineProgressProgress `json:"progress"`
}

func (ConformanceDriverLineProgress) memberOfConformanceDriverLine() {}

// ConformanceDriverLineProgressProgress The report.
type ConformanceDriverLineProgressProgress struct {
	// Upload The `upload` operation's id.
	Upload int `json:"upload"`
	// BytesUploaded How many bytes it has sent.
	BytesUploaded int `json:"bytesUploaded"`
	// TotalBytes How many it will send. Absent for an upload whose source states
	// no length.
	TotalBytes *int `json:"totalBytes,omitempty"`
}

// ConformanceDriverLineReady The driver can take operations.
type ConformanceDriverLineReady struct {
	// Ready Written once.
	Ready ConformanceDriverLineReadyReady `json:"ready"`
}

func (ConformanceDriverLineReady) memberOfConformanceDriverLine() {}

// ConformanceDriverLineReadyReady Written once.
type ConformanceDriverLineReadyReady bool

// The values of ConformanceDriverLineReadyReady.
const (
	ConformanceDriverLineReadyReadyTrue ConformanceDriverLineReadyReady = true
)

// Valid is whether e is one of ConformanceDriverLineReadyReady's values.
func (e ConformanceDriverLineReadyReady) Valid() bool {
	switch e {
	case ConformanceDriverLineReadyReadyTrue:
		return true
	}
	return false
}

// ConformanceDriverLineRefused A worker driver: a claim was refused.
type ConformanceDriverLineRefused struct {
	// Refused The refusal: with a code when the bus refused it, with none when
	// the worker did.
	Refused ConformanceFailure `json:"refused"`
}

func (ConformanceDriverLineRefused) memberOfConformanceDriverLine() {}

// ConformanceDriverLineSignalled A worker driver: a held job's cancellation
// was signalled.
type ConformanceDriverLineSignalled struct {
	// Signalled The job's id.
	Signalled string `json:"signalled"`
}

func (ConformanceDriverLineSignalled) memberOfConformanceDriverLine() {}

// ConformanceDriverLineStalled A worker driver: a held job stalled.
type ConformanceDriverLineStalled struct {
	// Stalled The job's id.
	Stalled string `json:"stalled"`
}

func (ConformanceDriverLineStalled) memberOfConformanceDriverLine() {}

// ConformanceDriverLineState The transport's connection state changed.
type ConformanceDriverLineState struct {
	// State The state it is in now: one a case's `state` step names
	// (definitions/schemas/conformance/conformance_step.ml), or another the case
	// never waits for.
	State string `json:"state"`
}

func (ConformanceDriverLineState) memberOfConformanceDriverLine() {}

// ConformanceDriverLineUnsupported The driver has no such operation. It says
// so at once, before it reads its next operation.
type ConformanceDriverLineUnsupported struct {
	// Id The operation's id.
	Id int `json:"id"`
	// Unsupported It has none.
	Unsupported ConformanceDriverLineUnsupportedUnsupported `json:"unsupported"`
}

func (ConformanceDriverLineUnsupported) memberOfConformanceDriverLine() {}

// ConformanceDriverLineUnsupportedUnsupported It has none.
type ConformanceDriverLineUnsupportedUnsupported bool

// The values of ConformanceDriverLineUnsupportedUnsupported.
const (
	ConformanceDriverLineUnsupportedUnsupportedTrue ConformanceDriverLineUnsupportedUnsupported = true
)

// Valid is whether e is one of ConformanceDriverLineUnsupportedUnsupported's
// values.
func (e ConformanceDriverLineUnsupportedUnsupported) Valid() bool {
	switch e {
	case ConformanceDriverLineUnsupportedUnsupportedTrue:
		return true
	}
	return false
}

// ConformanceFailure A failure as an SDK reports it to the suite
// (conformance/sdk/README.md, "The driver protocol"): its code, the status
// when a server stated one, and a job failure's class when it has one; and
// the SDK's own words for it.
type ConformanceFailure struct {
	// Code The SDK's code for it, from definitions/tables/errors/codes.ml.
	Code *string `json:"code,omitempty"`
	// Status The HTTP status, when a server stated one.
	Status *HttpStatus `json:"status,omitempty"`
	// FailureClass A job failure's class, when it has one.
	FailureClass *FailureClass `json:"failureClass,omitempty"`
	// Detail The SDK's words, for a person; nothing compares it.
	Detail string `json:"detail"`
}

// ConformanceHeldJob A job a worker driver's worker holds, as its claimed
// line reports it (conformance/worker/README.md, "The worker driver"): every
// member of its HeldJobRecord, as the worker read the record, and the held
// job's `description`.
type ConformanceHeldJob struct {
	JobId      JobId      `json:"jobId"`
	JobType    JobType    `json:"jobType"`
	ResourceId ResourceId `json:"resourceId"`
	Params     JobParams  `json:"params"`
	// Attempt The attempt in which the worker holds it. Everything it says or
	// writes for the job names it.
	Attempt JobAttempt `json:"attempt"`
	// CompletedUnits The units a worker has finished, merged across checkpoints
	// and failures as a set.
	CompletedUnits []string `json:"completedUnits"`
	// UnitCursors The furthest each unit begun got, keyed by unit, with what it
	// had counted there. A finished unit keeps its cursor: where it ended, and
	// its final counts.
	UnitCursors map[string]UnitCursor `json:"unitCursors"`
	RetryCount  int                   `json:"retryCount"`
	// MaxRetries How many transient failures the queue retries, which
	// definitions/tables/jobs/budgets.ml states for each kind of job.
	MaxRetries int `json:"maxRetries"`
	// Description The params the worker hands out, as its verb's: a `mark` job's
	// MarkJobParams, a `yield` job's YieldJobParams, without what the dispatcher
	// adds (contract/WORKER-CONTRACT.md R3).
	Description ConformanceHeldJobDescription `json:"description"`
}

// MarshalJSON writes v, each list its schema requires that Go holds as nil
// written as the empty list.
func (v ConformanceHeldJob) MarshalJSON() ([]byte, error) {
	type written ConformanceHeldJob
	v.CompletedUnits = listOf(v.CompletedUnits)
	return json.Marshal(written(v))
}

// ConformanceHeldJobDescription The params the worker hands out, as its
// verb's: a `mark` job's MarkJobParams, a `yield` job's YieldJobParams,
// without what the dispatcher adds (contract/WORKER-CONTRACT.md R3).
type ConformanceHeldJobDescription struct {
	union[ConformanceHeldJobDescriptionMember]
}

// ConformanceHeldJobDescriptionMember is a member of
// ConformanceHeldJobDescription: MarkJobParams, YieldJobParams.
type ConformanceHeldJobDescriptionMember interface {
	memberOfConformanceHeldJobDescription()
}

// Member is the member this value is: the one whose schema admits it.
func (u ConformanceHeldJobDescription) Member() (any, error) {
	return u.member("ConformanceHeldJobDescription", conformanceHeldJobDescriptionMembers)
}

// conformanceHeldJobDescriptionMembers is what each member of
// ConformanceHeldJobDescription admits, and how a value of it is read.
var conformanceHeldJobDescriptionMembers = []unionMember{
	{"MarkJobParams", readAs[MarkJobParams], []signature{{kind: objectKind, required: []string{"motivation"}, allowed: []string{"motivation", "instructions", "density", "sourceLanguage"}, fixed: []fixedValues{{"motivation", []any{"highlighting"}}}}, {kind: objectKind, required: []string{"motivation"}, allowed: []string{"motivation", "instructions", "tone", "density", "language", "sourceLanguage"}, fixed: []fixedValues{{"motivation", []any{"commenting"}}, {"tone", []any{"scholarly", "explanatory", "conversational", "technical"}}}}, {kind: objectKind, required: []string{"motivation"}, allowed: []string{"motivation", "instructions", "tone", "density", "language", "sourceLanguage"}, fixed: []fixedValues{{"motivation", []any{"assessing"}}, {"tone", []any{"analytical", "critical", "balanced", "constructive"}}}}, {kind: objectKind, required: []string{"motivation", "entityTypes"}, allowed: []string{"motivation", "entityTypes", "includeDescriptiveReferences", "language", "sourceLanguage"}, fixed: []fixedValues{{"motivation", []any{"linking"}}}}, {kind: objectKind, required: []string{"motivation", "schemaId", "categories"}, allowed: []string{"motivation", "schemaId", "categories", "language", "sourceLanguage"}, fixed: []fixedValues{{"motivation", []any{"tagging"}}}}}},
	{"YieldJobParams", readAs[YieldJobParams], []signature{{kind: objectKind, required: []string{"yields", "title", "storageUri", "context"}, fixed: []fixedValues{{"yields", []any{"resource"}}, {"outputMediaType", []any{"text/plain", "text/markdown", "text/html", "text/css", "text/csv", "text/xml", "application/json", "application/xml", "application/yaml", "application/x-yaml", "application/pdf", "application/msword", "application/vnd.openxmlformats-officedocument.wordprocessingml.document", "application/vnd.ms-excel", "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet", "application/vnd.ms-powerpoint", "application/vnd.openxmlformats-officedocument.presentationml.presentation", "application/zip", "application/gzip", "application/x-tar", "application/x-7z-compressed", "application/octet-stream", "application/wasm", "image/png", "image/jpeg", "image/gif", "image/webp", "image/svg+xml", "image/bmp", "image/tiff", "image/x-icon", "application/vnd.apple.drawing", "application/vnd.xynolog.anchored-text+json", "video/mp4", "video/mpeg", "video/webm", "video/ogg", "video/quicktime", "video/x-msvideo", "audio/mpeg", "audio/wav", "audio/ogg", "audio/webm", "audio/aac", "audio/flac", "audio/mp4", "text/javascript", "application/javascript", "text/x-typescript", "application/typescript", "text/x-python", "text/x-java", "text/x-c", "text/x-c++", "text/x-csharp", "text/x-go", "text/x-rust", "text/x-ruby", "text/x-php", "text/x-swift", "text/x-kotlin", "text/x-shell", "font/woff", "font/woff2", "font/ttf", "font/otf"}}}}, {kind: objectKind, required: []string{"yields", "mediaType"}, allowed: []string{"yields", "mediaType", "replaces"}, fixed: []fixedValues{{"yields", []any{"anchored-text"}}, {"mediaType", []any{"application/pdf"}}}}}},
}

// ConformanceHttpFetch A read over HTTP a live case expects the client to
// make: an operation of the gateway's API by its method and path, with the
// values its path and its query carry. The stand-in Archivist answers it from
// what the case seeded.
type ConformanceHttpFetch struct {
	// Fetch The operation, by its method and path.
	Fetch  string `json:"fetch"`
	Params any    `json:"params,omitempty"`
	// Status The status it was answered: 200 where the case does not say.
	Status *int `json:"status,omitempty"`
}

func (ConformanceHttpFetch) memberOfConformanceStepFetchesFetchesItem() {}
func (ConformanceHttpFetch) memberOfConformanceStep()                   {}

// ConformanceImplementations The implementations manifest: the file a run of
// the conformance harness is given with --implementations, naming what the
// run holds to Protocol. Every service is run by the xynolog launcher, from
// the image the knowledge base's stack documents name
// (contract/LAUNCHER-CONTROL.md, service.run): an implementation is a
// knowledge base whose documents name its images, and another implementation
// is another manifest. Each SDK's drivers are programs the harness starts
// itself, since none is a service. There is no default manifest. The compiler
// reads this schema in the table dialect and derives its model
// (Tables.Conformance_implementations), for the harness to decode a manifest
// by.
type ConformanceImplementations struct {
	// Launcher How the launcher's control API is served: the xynolog command,
	// run with control. A command and its arguments, as the harness starts it.
	// An argument that starts with ./ or ../ is a path, resolved against the
	// manifest's own directory; every other is passed as written.
	Launcher []string `json:"launcher"`
	// Target The knowledge base whose stack documents name each service's image,
	// and whose stack runs the record and index the suites need. A relative root
	// is resolved against the manifest's own directory.
	Target LocalTarget `json:"target"`
	// Sdks Each SDK's drivers, by the SDK's name: the programs the SDK and
	// worker suites talk to in its place (conformance/sdk/README.md, "The driver
	// protocol").
	Sdks map[string]ConformanceImplementationsSdksValue `json:"sdks"`
	// ModelCatalogue The model catalogue the implementation supplies, by its
	// path; a relative one is resolved against the manifest's own directory. The
	// Librarian's and the worker service's documents name one, so a run of
	// either suite without it refuses to start.
	ModelCatalogue *string `json:"modelCatalogue,omitempty"`
}

// MarshalJSON writes v, each list its schema requires that Go holds as nil
// written as the empty list.
func (v ConformanceImplementations) MarshalJSON() ([]byte, error) {
	type written ConformanceImplementations
	v.Launcher = listOf(v.Launcher)
	return json.Marshal(written(v))
}

// ConformanceImplementationsSdksValue One SDK's drivers.
type ConformanceImplementationsSdksValue struct {
	// Wire How its wire driver is started. A command and its arguments, as the
	// harness starts it. An argument that starts with ./ or ../ is a path,
	// resolved against the manifest's own directory; every other is passed as
	// written.
	Wire *[]string `json:"wire,omitempty"`
	// Live How its live driver is started, and the tier of the live corpus the
	// SDK is held to.
	Live *ConformanceImplementationsSdksValueLive `json:"live,omitempty"`
	// Worker How its worker driver is started, when the SDK has a worker's
	// surface (conformance/worker/README.md). A command and its arguments, as
	// the harness starts it. An argument that starts with ./ or ../ is a path,
	// resolved against the manifest's own directory; every other is passed as
	// written.
	Worker *[]string `json:"worker,omitempty"`
	// Exempt The wire cases its driver cannot be put through, by the case's
	// name, each with why. The suite holds an exemption as it holds a case: the
	// driver must answer unsupported to what the case asks, or the exemption is
	// stale.
	Exempt *map[string]string `json:"exempt,omitempty"`
}

// ConformanceImplementationsSdksValueLive How its live driver is started, and
// the tier of the live corpus the SDK is held to.
type ConformanceImplementationsSdksValueLive struct {
	// Command How its live driver is started. A command and its arguments, as
	// the harness starts it. An argument that starts with ./ or ../ is a path,
	// resolved against the manifest's own directory; every other is passed as
	// written.
	Command []string `json:"command"`
	// Tier A live case's tier: `fleet`, what every SDK with a live layer does,
	// or `parity`, what one that implements all of CACHE-SEMANTICS does.
	Tier ConformanceCaseTier `json:"tier"`
}

// MarshalJSON writes v, each list its schema requires that Go holds as nil
// written as the empty list.
func (v ConformanceImplementationsSdksValueLive) MarshalJSON() ([]byte, error) {
	type written ConformanceImplementationsSdksValueLive
	v.Command = listOf(v.Command)
	return json.Marshal(written(v))
}

// ConformanceStep One step of a case of the conformance corpus
// (definitions/schemas/conformance/conformance_case.ml): each is told apart
// by the member only it requires. conformance/sdk/README.md, "A case", says
// what each does.
type ConformanceStep struct {
	union[ConformanceStepMember]
}

// ConformanceStepMember is a member of ConformanceStep: ConformanceStepLet,
// ConformanceStepDriver, ConformanceStepAbandon, ConformanceStepSettles,
// ConformanceStepWire, ConformanceStepCarried, ConformanceStepClosed,
// ConformanceStepProgress, ConformanceStepState, ConformanceStepStays,
// ConformanceStepFrame, ConformanceStepFrames, ConformanceStepError,
// ConformanceStepBackend, ConformanceStepQuiet, ConformanceStepObserve,
// ConformanceStepLeave, ConformanceStepReaches, ConformanceStepHolds,
// ConformanceStepCompletes, ConformanceBusFetch, ConformanceHttpFetch,
// ConformanceStepFetches, ConformanceStepScopes, ConformanceStepClaimed,
// ConformanceStepRefused, ConformanceStepSignalled, ConformanceStepStalled.
type ConformanceStepMember interface {
	memberOfConformanceStep()
}

// Member is the member this value is: the one whose schema admits it.
func (u ConformanceStep) Member() (any, error) {
	return u.member("ConformanceStep", conformanceStepMembers)
}

// conformanceStepMembers is what each member of ConformanceStep admits, and
// how a value of it is read.
var conformanceStepMembers = []unionMember{
	{"ConformanceStepLet", readAs[ConformanceStepLet], []signature{{kind: objectKind, required: []string{"let"}, allowed: []string{"let"}}}},
	{"ConformanceStepDriver", readAs[ConformanceStepDriver], []signature{{kind: objectKind, required: []string{"driver"}, allowed: []string{"driver", "with", "returns", "fails", "as"}}}},
	{"ConformanceStepAbandon", readAs[ConformanceStepAbandon], []signature{{kind: objectKind, required: []string{"abandon"}, allowed: []string{"abandon"}}}},
	{"ConformanceStepSettles", readAs[ConformanceStepSettles], []signature{{kind: objectKind, required: []string{"settles"}, allowed: []string{"settles", "returns", "fails", "abandoned"}, fixed: []fixedValues{{"abandoned", []any{true}}}}}},
	{"ConformanceStepWire", readAs[ConformanceStepWire], []signature{{kind: objectKind, required: []string{"wire"}, allowed: []string{"wire", "at", "status", "params", "body", "token", "headers", "answer", "as", "follows", "waited"}, fixed: []fixedValues{{"at", []any{"arrival", "answer", "live"}}}}}},
	{"ConformanceStepCarried", readAs[ConformanceStepCarried], []signature{{kind: objectKind, required: []string{"carried", "is"}, allowed: []string{"carried", "is"}}}},
	{"ConformanceStepClosed", readAs[ConformanceStepClosed], []signature{{kind: objectKind, required: []string{"closed"}, allowed: []string{"closed"}}}},
	{"ConformanceStepProgress", readAs[ConformanceStepProgress], []signature{{kind: objectKind, required: []string{"progress"}, allowed: []string{"progress"}}}},
	{"ConformanceStepState", readAs[ConformanceStepState], []signature{{kind: objectKind, required: []string{"state"}, allowed: []string{"state"}, fixed: []fixedValues{{"state", []any{"initial", "connecting", "open", "reconnecting", "degraded", "unauthenticated", "closed"}}}}}},
	{"ConformanceStepStays", readAs[ConformanceStepStays], []signature{{kind: objectKind, required: []string{"stays"}, allowed: []string{"stays"}, fixed: []fixedValues{{"stays", []any{"initial", "connecting", "open", "reconnecting", "degraded", "unauthenticated", "closed"}}}}}},
	{"ConformanceStepFrame", readAs[ConformanceStepFrame], []signature{{kind: objectKind, required: []string{"frame", "is"}, allowed: []string{"frame", "is"}}}},
	{"ConformanceStepFrames", readAs[ConformanceStepFrames], []signature{{kind: objectKind, required: []string{"frames", "count"}, allowed: []string{"frames", "count"}}}},
	{"ConformanceStepError", readAs[ConformanceStepError], []signature{{kind: objectKind, required: []string{"error"}, allowed: []string{"error"}}}},
	{"ConformanceStepBackend", readAs[ConformanceStepBackend], []signature{{kind: objectKind, required: []string{"backend"}, allowed: []string{"backend", "with", "turnedAway"}, fixed: []fixedValues{{"backend", []any{"listen", "emit", "record", "content", "description", "annotations", "representation", "conversation", "conversation-run", "uploaded", "added", "address-opened", "refuse", "unanswered", "answer-lost", "hold", "release", "rechunk", "carry", "cut", "down", "up", "archivist"}}}}}},
	{"ConformanceStepQuiet", readAs[ConformanceStepQuiet], []signature{{kind: objectKind, required: []string{"quiet"}, allowed: []string{"quiet"}}}},
	{"ConformanceStepObserve", readAs[ConformanceStepObserve], []signature{{kind: objectKind, required: []string{"observe", "as"}, allowed: []string{"observe", "as"}}}},
	{"ConformanceStepLeave", readAs[ConformanceStepLeave], []signature{{kind: objectKind, required: []string{"leave"}, allowed: []string{"leave"}}}},
	{"ConformanceStepReaches", readAs[ConformanceStepReaches], []signature{{kind: objectKind, required: []string{"reaches", "state"}, allowed: []string{"reaches", "state"}}}},
	{"ConformanceStepHolds", readAs[ConformanceStepHolds], []signature{{kind: objectKind, required: []string{"holds", "state"}, allowed: []string{"holds", "state"}}}},
	{"ConformanceStepCompletes", readAs[ConformanceStepCompletes], []signature{{kind: objectKind, required: []string{"completes"}, allowed: []string{"completes"}}}},
	{"ConformanceBusFetch", readAs[ConformanceBusFetch], []signature{{kind: objectKind, required: []string{"fetch", "as"}, allowed: []string{"fetch", "payload", "as"}}}},
	{"ConformanceHttpFetch", readAs[ConformanceHttpFetch], []signature{{kind: objectKind, required: []string{"fetch"}, allowed: []string{"fetch", "params", "status"}}}},
	{"ConformanceStepFetches", readAs[ConformanceStepFetches], []signature{{kind: objectKind, required: []string{"fetches"}, allowed: []string{"fetches"}}}},
	{"ConformanceStepScopes", readAs[ConformanceStepScopes], []signature{{kind: objectKind, required: []string{"scopes"}, allowed: []string{"scopes"}}}},
	{"ConformanceStepClaimed", readAs[ConformanceStepClaimed], []signature{{kind: objectKind, required: []string{"claimed"}, allowed: []string{"claimed"}}}},
	{"ConformanceStepRefused", readAs[ConformanceStepRefused], []signature{{kind: objectKind, required: []string{"refused"}, allowed: []string{"refused"}}}},
	{"ConformanceStepSignalled", readAs[ConformanceStepSignalled], []signature{{kind: objectKind, required: []string{"signalled"}, allowed: []string{"signalled"}}}},
	{"ConformanceStepStalled", readAs[ConformanceStepStalled], []signature{{kind: objectKind, required: []string{"stalled"}, allowed: []string{"stalled"}}}},
}

// ConformanceStepAbandon Abandon an operation started with `as`, as its
// caller would.
type ConformanceStepAbandon struct {
	// Abandon The operation.
	Abandon string `json:"abandon"`
}

func (ConformanceStepAbandon) memberOfConformanceStep() {}

// ConformanceStepBackend The backend does something
// (conformance/sdk/README.md, "Backend directives").
type ConformanceStepBackend struct {
	// Backend The directive.
	Backend ConformanceStepBackendBackend `json:"backend"`
	// With The directive's arguments.
	With *map[string]any `json:"with,omitempty"`
	// TurnedAway On an `emit` alone: its payload is one a client turns away, and
	// how (conformance/sdk/README.md, "Backend directives"). Every corpus walk
	// reads it, and reads every other payload whole.
	TurnedAway *ConformanceStepBackendTurnedAway `json:"turnedAway,omitempty"`
}

func (ConformanceStepBackend) memberOfConformanceStep() {}

// ConformanceStepBackendBackend The directive.
type ConformanceStepBackendBackend string

// The values of ConformanceStepBackendBackend.
const (
	ConformanceStepBackendBackendListen          ConformanceStepBackendBackend = "listen"
	ConformanceStepBackendBackendEmit            ConformanceStepBackendBackend = "emit"
	ConformanceStepBackendBackendRecord          ConformanceStepBackendBackend = "record"
	ConformanceStepBackendBackendContent         ConformanceStepBackendBackend = "content"
	ConformanceStepBackendBackendDescription     ConformanceStepBackendBackend = "description"
	ConformanceStepBackendBackendAnnotations     ConformanceStepBackendBackend = "annotations"
	ConformanceStepBackendBackendRepresentation  ConformanceStepBackendBackend = "representation"
	ConformanceStepBackendBackendConversation    ConformanceStepBackendBackend = "conversation"
	ConformanceStepBackendBackendConversationRun ConformanceStepBackendBackend = "conversation-run"
	ConformanceStepBackendBackendUploaded        ConformanceStepBackendBackend = "uploaded"
	ConformanceStepBackendBackendAdded           ConformanceStepBackendBackend = "added"
	ConformanceStepBackendBackendAddressOpened   ConformanceStepBackendBackend = "address-opened"
	ConformanceStepBackendBackendRefuse          ConformanceStepBackendBackend = "refuse"
	ConformanceStepBackendBackendUnanswered      ConformanceStepBackendBackend = "unanswered"
	ConformanceStepBackendBackendAnswerLost      ConformanceStepBackendBackend = "answer-lost"
	ConformanceStepBackendBackendHold            ConformanceStepBackendBackend = "hold"
	ConformanceStepBackendBackendRelease         ConformanceStepBackendBackend = "release"
	ConformanceStepBackendBackendRechunk         ConformanceStepBackendBackend = "rechunk"
	ConformanceStepBackendBackendCarry           ConformanceStepBackendBackend = "carry"
	ConformanceStepBackendBackendCut             ConformanceStepBackendBackend = "cut"
	ConformanceStepBackendBackendDown            ConformanceStepBackendBackend = "down"
	ConformanceStepBackendBackendUp              ConformanceStepBackendBackend = "up"
	ConformanceStepBackendBackendArchivist       ConformanceStepBackendBackend = "archivist"
)

// Valid is whether e is one of ConformanceStepBackendBackend's values.
func (e ConformanceStepBackendBackend) Valid() bool {
	switch e {
	case ConformanceStepBackendBackendListen, ConformanceStepBackendBackendEmit, ConformanceStepBackendBackendRecord, ConformanceStepBackendBackendContent, ConformanceStepBackendBackendDescription, ConformanceStepBackendBackendAnnotations, ConformanceStepBackendBackendRepresentation, ConformanceStepBackendBackendConversation, ConformanceStepBackendBackendConversationRun, ConformanceStepBackendBackendUploaded, ConformanceStepBackendBackendAdded, ConformanceStepBackendBackendAddressOpened, ConformanceStepBackendBackendRefuse, ConformanceStepBackendBackendUnanswered, ConformanceStepBackendBackendAnswerLost, ConformanceStepBackendBackendHold, ConformanceStepBackendBackendRelease, ConformanceStepBackendBackendRechunk, ConformanceStepBackendBackendCarry, ConformanceStepBackendBackendCut, ConformanceStepBackendBackendDown, ConformanceStepBackendBackendUp, ConformanceStepBackendBackendArchivist:
		return true
	}
	return false
}

// ConformanceStepBackendTurnedAway On an `emit` alone: its payload is one a
// client turns away, and how (conformance/sdk/README.md, "Backend
// directives"). Every corpus walk reads it, and reads every other payload
// whole.
type ConformanceStepBackendTurnedAway struct {
	union[ConformanceStepBackendTurnedAwayMember]
}

// ConformanceStepBackendTurnedAwayMember is a member of
// ConformanceStepBackendTurnedAway: ConformanceStepBackendTurnedAwayRefused,
// ConformanceStepBackendTurnedAwayObject.
type ConformanceStepBackendTurnedAwayMember interface {
	memberOfConformanceStepBackendTurnedAway()
}

// Member is the member this value is: the one whose schema admits it.
func (u ConformanceStepBackendTurnedAway) Member() (any, error) {
	return u.member("ConformanceStepBackendTurnedAway", conformanceStepBackendTurnedAwayMembers)
}

// conformanceStepBackendTurnedAwayMembers is what each member of
// ConformanceStepBackendTurnedAway admits, and how a value of it is read.
var conformanceStepBackendTurnedAwayMembers = []unionMember{
	{"ConformanceStepBackendTurnedAwayRefused", readAs[ConformanceStepBackendTurnedAwayRefused], []signature{{kind: textKind, values: []any{"refused"}}}},
	{"ConformanceStepBackendTurnedAwayObject", readAs[ConformanceStepBackendTurnedAwayObject], []signature{{kind: objectKind, required: []string{"readWithout"}, allowed: []string{"readWithout"}}}},
}

type ConformanceStepBackendTurnedAwayObject struct {
	// ReadWithout The members a client reads the payload without, each named by
	// the names of the members it is within and its own joined by dots: what it
	// holds there is no value it recognizes, which a reader leaves out.
	ReadWithout []string `json:"readWithout"`
}

func (ConformanceStepBackendTurnedAwayObject) memberOfConformanceStepBackendTurnedAway() {}

// MarshalJSON writes v, each list its schema requires that Go holds as nil
// written as the empty list.
func (v ConformanceStepBackendTurnedAwayObject) MarshalJSON() ([]byte, error) {
	type written ConformanceStepBackendTurnedAwayObject
	v.ReadWithout = listOf(v.ReadWithout)
	return json.Marshal(written(v))
}

// ConformanceStepBackendTurnedAwayRefused A client refuses the payload: it
// reads none of it.
type ConformanceStepBackendTurnedAwayRefused string

// The values of ConformanceStepBackendTurnedAwayRefused.
const (
	ConformanceStepBackendTurnedAwayRefusedRefused ConformanceStepBackendTurnedAwayRefused = "refused"
)

// Valid is whether e is one of ConformanceStepBackendTurnedAwayRefused's
// values.
func (e ConformanceStepBackendTurnedAwayRefused) Valid() bool {
	switch e {
	case ConformanceStepBackendTurnedAwayRefusedRefused:
		return true
	}
	return false
}

func (ConformanceStepBackendTurnedAwayRefused) memberOfConformanceStepBackendTurnedAway() {}

// ConformanceStepCarried The stream a wire step named has carried this frame
// to the client.
type ConformanceStepCarried struct {
	// Carried The stream.
	Carried string `json:"carried"`
	Is      any    `json:"is"`
}

func (ConformanceStepCarried) memberOfConformanceStep() {}

// ConformanceStepClaimed A worker case: the next job the worker reports as
// claimed, as it read the record.
type ConformanceStepClaimed struct {
	Claimed any `json:"claimed"`
}

func (ConformanceStepClaimed) memberOfConformanceStep() {}

// ConformanceStepClosed The request a `wire` step named has ended with no
// answer reaching the client: the client closed it, or the proxy kept the
// gateway's answer from it (`answer-lost`).
type ConformanceStepClosed struct {
	// Closed The request.
	Closed string `json:"closed"`
}

func (ConformanceStepClosed) memberOfConformanceStep() {}

// ConformanceStepCompletes Live: the observer's live query completes.
type ConformanceStepCompletes struct {
	// Completes The observer.
	Completes string `json:"completes"`
}

func (ConformanceStepCompletes) memberOfConformanceStep() {}

// ConformanceStepDriver Ask the driver for an operation. It must succeed,
// with `returns` when given, or fail with `fails`. With `as`, the step does
// not wait: a later `settles` step does.
type ConformanceStepDriver struct {
	// Driver The operation (conformance/sdk/README.md, "Operations").
	Driver string `json:"driver"`
	// With The operation's arguments.
	With    *map[string]any `json:"with,omitempty"`
	Returns any             `json:"returns,omitempty"`
	Fails   any             `json:"fails,omitempty"`
	// As The operation's name, for the `settles` or `abandon` step that ends it.
	As *string `json:"as,omitempty"`
}

func (ConformanceStepDriver) memberOfConformanceStep() {}

// ConformanceStepError The next failure on the client's error stream is this
// one.
type ConformanceStepError struct {
	Error any `json:"error"`
}

func (ConformanceStepError) memberOfConformanceStep() {}

// ConformanceStepFetches Live: the next requests the client makes of a
// service are these, in whatever order it makes them.
type ConformanceStepFetches struct {
	// Fetches The requests.
	Fetches []ConformanceStepFetchesFetchesItem `json:"fetches"`
}

func (ConformanceStepFetches) memberOfConformanceStep() {}

// MarshalJSON writes v, each list its schema requires that Go holds as nil
// written as the empty list.
func (v ConformanceStepFetches) MarshalJSON() ([]byte, error) {
	type written ConformanceStepFetches
	v.Fetches = listOf(v.Fetches)
	return json.Marshal(written(v))
}

type ConformanceStepFetchesFetchesItem struct {
	union[ConformanceStepFetchesFetchesItemMember]
}

// ConformanceStepFetchesFetchesItemMember is a member of
// ConformanceStepFetchesFetchesItem: ConformanceBusFetch,
// ConformanceHttpFetch.
type ConformanceStepFetchesFetchesItemMember interface {
	memberOfConformanceStepFetchesFetchesItem()
}

// Member is the member this value is: the one whose schema admits it.
func (u ConformanceStepFetchesFetchesItem) Member() (any, error) {
	return u.member("ConformanceStepFetchesFetchesItem", conformanceStepFetchesFetchesItemMembers)
}

// conformanceStepFetchesFetchesItemMembers is what each member of
// ConformanceStepFetchesFetchesItem admits, and how a value of it is read.
var conformanceStepFetchesFetchesItemMembers = []unionMember{
	{"ConformanceBusFetch", readAs[ConformanceBusFetch], []signature{{kind: objectKind, required: []string{"fetch", "as"}, allowed: []string{"fetch", "payload", "as"}}}},
	{"ConformanceHttpFetch", readAs[ConformanceHttpFetch], []signature{{kind: objectKind, required: []string{"fetch"}, allowed: []string{"fetch", "params", "status"}}}},
}

// ConformanceStepFrame The next frame the client delivers on this channel is
// this one.
type ConformanceStepFrame struct {
	// Frame The channel.
	Frame string `json:"frame"`
	Is    any    `json:"is"`
}

func (ConformanceStepFrame) memberOfConformanceStep() {}

// ConformanceStepFrames The client delivers this many more frames on this
// channel. What they are is held, as every frame is, to what the gateway
// sent.
type ConformanceStepFrames struct {
	// Frames The channel.
	Frames string `json:"frames"`
	// Count How many more.
	Count int `json:"count"`
}

func (ConformanceStepFrames) memberOfConformanceStep() {}

// ConformanceStepHolds Live: the state the observer holds now is this one.
type ConformanceStepHolds struct {
	// Holds The observer.
	Holds string `json:"holds"`
	State any    `json:"state"`
}

func (ConformanceStepHolds) memberOfConformanceStep() {}

// ConformanceStepLeave Live: the observer stops observing.
type ConformanceStepLeave struct {
	// Leave The observer.
	Leave string `json:"leave"`
}

func (ConformanceStepLeave) memberOfConformanceStep() {}

// ConformanceStepLet Name values for later steps.
type ConformanceStepLet struct {
	// Let Each name, and the value it takes.
	Let map[string]any `json:"let"`
}

func (ConformanceStepLet) memberOfConformanceStep() {}

// ConformanceStepObserve Live: an observer, named by `as`, begins observing a
// live query.
type ConformanceStepObserve struct {
	// Observe The live query.
	Observe ConformanceStepObserveObserve `json:"observe"`
	// As The observer.
	As string `json:"as"`
}

func (ConformanceStepObserve) memberOfConformanceStep() {}

// ConformanceStepObserveObserve The live query.
type ConformanceStepObserveObserve struct {
	// Query The live query, by its name in definitions/tables/client/refresh.ml.
	Query        string `json:"query"`
	Resource     any    `json:"resource,omitempty"`
	Annotation   any    `json:"annotation,omitempty"`
	Conversation any    `json:"conversation,omitempty"`
	Run          any    `json:"run,omitempty"`
	Search       any    `json:"search,omitempty"`
	Filters      any    `json:"filters,omitempty"`
}

// ConformanceStepProgress An upload started with `as`, and not yet settled,
// has reported all of it sent: every report states the same total, none
// states less than the one before, and the last states the total.
type ConformanceStepProgress struct {
	// Progress The upload.
	Progress string `json:"progress"`
}

func (ConformanceStepProgress) memberOfConformanceStep() {}

// ConformanceStepQuiet The client puts nothing more on the wire for this many
// milliseconds.
type ConformanceStepQuiet struct {
	// Quiet How long, in milliseconds.
	Quiet int `json:"quiet"`
}

func (ConformanceStepQuiet) memberOfConformanceStep() {}

// ConformanceStepReaches Live: the observer comes to hold this state.
type ConformanceStepReaches struct {
	// Reaches The observer.
	Reaches string `json:"reaches"`
	State   any    `json:"state"`
}

func (ConformanceStepReaches) memberOfConformanceStep() {}

// ConformanceStepRefused A worker case: the next refusal of a claim the
// worker reports.
type ConformanceStepRefused struct {
	Refused any `json:"refused"`
}

func (ConformanceStepRefused) memberOfConformanceStep() {}

// ConformanceStepScopes Live: the client's stream comes to name exactly these
// scopes.
type ConformanceStepScopes struct {
	// Scopes The scopes.
	Scopes []any `json:"scopes"`
}

func (ConformanceStepScopes) memberOfConformanceStep() {}

// MarshalJSON writes v, each list its schema requires that Go holds as nil
// written as the empty list.
func (v ConformanceStepScopes) MarshalJSON() ([]byte, error) {
	type written ConformanceStepScopes
	v.Scopes = listOf(v.Scopes)
	return json.Marshal(written(v))
}

// ConformanceStepSettles An operation started with `as` settles: it
// succeeded, with `returns` when given; or failed with `fails`; or,
// `abandoned`, it ended because the case abandoned it and reported nothing.
type ConformanceStepSettles struct {
	// Settles The operation.
	Settles string `json:"settles"`
	Returns any    `json:"returns,omitempty"`
	Fails   any    `json:"fails,omitempty"`
	// Abandoned It ended because the case abandoned it.
	Abandoned *ConformanceStepSettlesAbandoned `json:"abandoned,omitempty"`
}

func (ConformanceStepSettles) memberOfConformanceStep() {}

// ConformanceStepSettlesAbandoned It ended because the case abandoned it.
type ConformanceStepSettlesAbandoned bool

// The values of ConformanceStepSettlesAbandoned.
const (
	ConformanceStepSettlesAbandonedTrue ConformanceStepSettlesAbandoned = true
)

// Valid is whether e is one of ConformanceStepSettlesAbandoned's values.
func (e ConformanceStepSettlesAbandoned) Valid() bool {
	switch e {
	case ConformanceStepSettlesAbandonedTrue:
		return true
	}
	return false
}

// ConformanceStepSignalled A worker case: the next held job whose
// cancellation the worker says was signalled.
type ConformanceStepSignalled struct {
	Signalled any `json:"signalled"`
}

func (ConformanceStepSignalled) memberOfConformanceStep() {}

// ConformanceStepStalled A worker case: the next held job the worker says has
// stalled.
type ConformanceStepStalled struct {
	Stalled any `json:"stalled"`
}

func (ConformanceStepStalled) memberOfConformanceStep() {}

// ConformanceStepState The transport comes to report this state.
type ConformanceStepState struct {
	// State The state.
	State ConnectionState `json:"state"`
}

func (ConformanceStepState) memberOfConformanceStep() {}

// ConformanceStepStays The transport is in this state and has reported no
// other since the case last read its state.
type ConformanceStepStays struct {
	// Stays The state.
	Stays ConnectionState `json:"stays"`
}

func (ConformanceStepStays) memberOfConformanceStep() {}

// ConformanceStepWire The next request the client put on the wire is this
// operation, with each field given.
type ConformanceStepWire struct {
	// Wire The operation of the gateway's API, by its method and path.
	Wire string `json:"wire"`
	// At When it is read: on arrival, once answered (the default), or once its
	// stream has caught up.
	At *ConformanceStepWireAt `json:"at,omitempty"`
	// Status The status it was answered with.
	Status *HttpStatus `json:"status,omitempty"`
	Params any         `json:"params,omitempty"`
	Body   any         `json:"body,omitempty"`
	Token  any         `json:"token,omitempty"`
	// Headers The request's headers named here, each as a pattern; headers not
	// named are not compared.
	Headers *map[string]any `json:"headers,omitempty"`
	Answer  any             `json:"answer,omitempty"`
	// As The request's name, for a later step.
	As *string `json:"as,omitempty"`
	// Follows A request named earlier, which was answered before this one
	// arrived.
	Follows *string `json:"follows,omitempty"`
	// Waited A request named earlier, answered with a Retry-After, which this
	// one waited out.
	Waited *string `json:"waited,omitempty"`
}

func (ConformanceStepWire) memberOfConformanceStep() {}

// ConformanceStepWireAt When it is read: on arrival, once answered (the
// default), or once its stream has caught up.
type ConformanceStepWireAt string

// The values of ConformanceStepWireAt.
const (
	ConformanceStepWireAtArrival ConformanceStepWireAt = "arrival"
	ConformanceStepWireAtAnswer  ConformanceStepWireAt = "answer"
	ConformanceStepWireAtLive    ConformanceStepWireAt = "live"
)

// Valid is whether e is one of ConformanceStepWireAt's values.
func (e ConformanceStepWireAt) Valid() bool {
	switch e {
	case ConformanceStepWireAtArrival, ConformanceStepWireAtAnswer, ConformanceStepWireAtLive:
		return true
	}
	return false
}

// ConnectionIdentity Who the knowledge base at an address says it is, asked
// with a token just issued, before any entry is made for it.
type ConnectionIdentity struct {
	// Did The did it reports for itself.
	Did KbDid `json:"did"`
	// Description What it says of itself.
	Description KbDescription `json:"description"`
}

// ConnectionState Where a client's stream is: one of the states of
// definitions/tables/client/connection_states.ml, which says what each means
// and where it moves.
type ConnectionState string

// The values of ConnectionState.
const (
	ConnectionStateInitial         ConnectionState = "initial"
	ConnectionStateConnecting      ConnectionState = "connecting"
	ConnectionStateOpen            ConnectionState = "open"
	ConnectionStateReconnecting    ConnectionState = "reconnecting"
	ConnectionStateDegraded        ConnectionState = "degraded"
	ConnectionStateUnauthenticated ConnectionState = "unauthenticated"
	ConnectionStateClosed          ConnectionState = "closed"
)

// Valid is whether e is one of ConnectionState's values.
func (e ConnectionState) Valid() bool {
	switch e {
	case ConnectionStateInitial, ConnectionStateConnecting, ConnectionStateOpen, ConnectionStateReconnecting, ConnectionStateDegraded, ConnectionStateUnauthenticated, ConnectionStateClosed:
		return true
	}
	return false
}

// ContentFormat Content format as a MIME type, optionally with parameters.
// The base type (everything before the first ';') MUST be a
// SupportedMediaType; parameters such as charset are preserved as metadata.
// It holds no ASCII control code but a tab: a file is answered with it as its
// Content-Type, which carries none. Semantic validation happens in code at
// the create/yield boundary — there is deliberately no pattern here, the
// vocabulary lives in SupportedMediaType. Examples: text/plain, text/plain;
// charset=iso-8859-1, text/markdown; charset=windows-1252, image/png,
// application/pdf
type ContentFormat string

type ContextualSummaryResponse struct {
	Summary string `json:"summary"`
	// RelevantFields What the summary is of: the resource the annotation is on,
	// and the annotation's entity types.
	RelevantFields ContextualSummaryResponseRelevantFields `json:"relevantFields"`
	Context        ContextualSummaryResponseContext        `json:"context"`
}

type ContextualSummaryResponseContext struct {
	Before   *string `json:"before,omitempty"`
	Selected string  `json:"selected"`
	After    *string `json:"after,omitempty"`
}

// ContextualSummaryResponseRelevantFields What the summary is of: the
// resource the annotation is on, and the annotation's entity types.
type ContextualSummaryResponseRelevantFields struct {
	ResourceId   ResourceId `json:"resourceId"`
	ResourceName string     `json:"resourceName"`
	EntityTypes  []string   `json:"entityTypes"`
}

// MarshalJSON writes v, each list its schema requires that Go holds as nil
// written as the empty list.
func (v ContextualSummaryResponseRelevantFields) MarshalJSON() ([]byte, error) {
	type written ContextualSummaryResponseRelevantFields
	v.EntityTypes = listOf(v.EntityTypes)
	return json.Marshal(written(v))
}

// ControlCli definitions/tables/control/cli.ml: every option of the launcher
// commands the control API covers, and what it is in the API.
type ControlCli struct {
	// Comment The rule the table states, in prose.
	Comment string `json:"$comment"`
	// Commands Each command, by its name.
	Commands map[string]ControlCliCommandsValue `json:"commands"`
}

// ControlCliCommandsValue A command.
type ControlCliCommandsValue struct {
	// Parser The Go function in cli/internal/launcher whose switch reads the
	// command's options.
	Parser string `json:"parser"`
	// Method The method's name.
	Method string `json:"method"`
	// Positionals The command's operands, which no switch reads by name.
	Positionals *[]ControlCliCommandsValuePositionalsItem `json:"positionals,omitempty"`
	// Flags Each option, by its flag.
	Flags map[string]ControlCliCommandsValueFlagsValue `json:"flags"`
}

type ControlCliCommandsValueFlagsValue struct {
	union[ControlCliCommandsValueFlagsValueMember]
}

// ControlCliCommandsValueFlagsValueMember is a member of
// ControlCliCommandsValueFlagsValue: ControlCliCommandsValueFlagsValueFields,
// ControlCliCommandsValueFlagsValueMethod,
// ControlCliCommandsValueFlagsValueCliOnly.
type ControlCliCommandsValueFlagsValueMember interface {
	memberOfControlCliCommandsValueFlagsValue()
}

// Member is the member this value is: the one whose schema admits it.
func (u ControlCliCommandsValueFlagsValue) Member() (any, error) {
	return u.member("ControlCliCommandsValueFlagsValue", controlCliCommandsValueFlagsValueMembers)
}

// controlCliCommandsValueFlagsValueMembers is what each member of
// ControlCliCommandsValueFlagsValue admits, and how a value of it is read.
var controlCliCommandsValueFlagsValueMembers = []unionMember{
	{"ControlCliCommandsValueFlagsValueFields", readAs[ControlCliCommandsValueFlagsValueFields], []signature{{kind: objectKind, required: []string{"fields"}, allowed: []string{"fields", "notes"}}}},
	{"ControlCliCommandsValueFlagsValueMethod", readAs[ControlCliCommandsValueFlagsValueMethod], []signature{{kind: objectKind, required: []string{"method"}, allowed: []string{"method"}}}},
	{"ControlCliCommandsValueFlagsValueCliOnly", readAs[ControlCliCommandsValueFlagsValueCliOnly], []signature{{kind: objectKind, required: []string{"cliOnly"}, allowed: []string{"cliOnly"}}}},
}

// ControlCliCommandsValueFlagsValueCliOnly An option the API has no place
// for.
type ControlCliCommandsValueFlagsValueCliOnly struct {
	// CliOnly Why it has no place in the API.
	CliOnly string `json:"cliOnly"`
}

func (ControlCliCommandsValueFlagsValueCliOnly) memberOfControlCliCommandsValueFlagsValue() {}

// ControlCliCommandsValueFlagsValueFields An option that becomes params
// fields.
type ControlCliCommandsValueFlagsValueFields struct {
	// Fields The params fields it becomes, each `<method>.<field path>`.
	Fields []string `json:"fields"`
	// Notes What else a reader of the row must know.
	Notes *string `json:"notes,omitempty"`
}

func (ControlCliCommandsValueFlagsValueFields) memberOfControlCliCommandsValueFlagsValue() {}

// MarshalJSON writes v, each list its schema requires that Go holds as nil
// written as the empty list.
func (v ControlCliCommandsValueFlagsValueFields) MarshalJSON() ([]byte, error) {
	type written ControlCliCommandsValueFlagsValueFields
	v.Fields = listOf(v.Fields)
	return json.Marshal(written(v))
}

// ControlCliCommandsValueFlagsValueMethod An option that selects a method.
type ControlCliCommandsValueFlagsValueMethod struct {
	// Method The method's name.
	Method string `json:"method"`
}

func (ControlCliCommandsValueFlagsValueMethod) memberOfControlCliCommandsValueFlagsValue() {}

type ControlCliCommandsValuePositionalsItem struct {
	union[ControlCliCommandsValuePositionalsItemMember]
}

// ControlCliCommandsValuePositionalsItemMember is a member of
// ControlCliCommandsValuePositionalsItem:
// ControlCliCommandsValuePositionalsItemFields,
// ControlCliCommandsValuePositionalsItemCliOnly.
type ControlCliCommandsValuePositionalsItemMember interface {
	memberOfControlCliCommandsValuePositionalsItem()
}

// Member is the member this value is: the one whose schema admits it.
func (u ControlCliCommandsValuePositionalsItem) Member() (any, error) {
	return u.member("ControlCliCommandsValuePositionalsItem", controlCliCommandsValuePositionalsItemMembers)
}

// controlCliCommandsValuePositionalsItemMembers is what each member of
// ControlCliCommandsValuePositionalsItem admits, and how a value of it is
// read.
var controlCliCommandsValuePositionalsItemMembers = []unionMember{
	{"ControlCliCommandsValuePositionalsItemFields", readAs[ControlCliCommandsValuePositionalsItemFields], []signature{{kind: objectKind, required: []string{"name", "fields"}, allowed: []string{"name", "fields"}}}},
	{"ControlCliCommandsValuePositionalsItemCliOnly", readAs[ControlCliCommandsValuePositionalsItemCliOnly], []signature{{kind: objectKind, required: []string{"name", "cliOnly"}, allowed: []string{"name", "cliOnly"}}}},
}

// ControlCliCommandsValuePositionalsItemCliOnly An operand the API has no
// place for.
type ControlCliCommandsValuePositionalsItemCliOnly struct {
	// Name The operand, as its usage writes it.
	Name string `json:"name"`
	// CliOnly Why it has no place in the API.
	CliOnly string `json:"cliOnly"`
}

func (ControlCliCommandsValuePositionalsItemCliOnly) memberOfControlCliCommandsValuePositionalsItem() {
}

// ControlCliCommandsValuePositionalsItemFields An operand that becomes params
// fields.
type ControlCliCommandsValuePositionalsItemFields struct {
	// Name The operand, as its usage writes it.
	Name string `json:"name"`
	// Fields The params fields it becomes, each `<method>.<field path>`.
	Fields []string `json:"fields"`
}

func (ControlCliCommandsValuePositionalsItemFields) memberOfControlCliCommandsValuePositionalsItem() {
}

// MarshalJSON writes v, each list its schema requires that Go holds as nil
// written as the empty list.
func (v ControlCliCommandsValuePositionalsItemFields) MarshalJSON() ([]byte, error) {
	type written ControlCliCommandsValuePositionalsItemFields
	v.Fields = listOf(v.Fields)
	return json.Marshal(written(v))
}

// ControlRpcCodes definitions/tables/control/rpc_codes.ml: the JSON-RPC error
// codes the control API answers with.
type ControlRpcCodes struct {
	// Comment The rule the table states, in prose.
	Comment string                     `json:"$comment"`
	Codes   []ControlRpcCodesCodesItem `json:"codes"`
}

// MarshalJSON writes v, each list its schema requires that Go holds as nil
// written as the empty list.
func (v ControlRpcCodes) MarshalJSON() ([]byte, error) {
	type written ControlRpcCodes
	v.Codes = listOf(v.Codes)
	return json.Marshal(written(v))
}

type ControlRpcCodesCodesItem struct {
	// Number The JSON-RPC error's code.
	Number int `json:"number"`
	// Name Its name, as every SDK names it.
	Name string `json:"name"`
	// Docs When the launcher answers with it, in prose, by the contract's rules.
	Docs string `json:"docs"`
	// Data The data every answer under it carries, whatever failed.
	Data *ErrorData `json:"data,omitempty"`
}

// ControlSender Which side of the control API sends a message: the client,
// whose notifications arrive on the launcher's stdin, or the launcher, whose
// notifications leave on its stdout (LAUNCHER-CONTROL.md F1).
type ControlSender string

// The values of ControlSender.
const (
	ControlSenderClient   ControlSender = "client"
	ControlSenderLauncher ControlSender = "launcher"
)

// Valid is whether e is one of ControlSender's values.
func (e ControlSender) Valid() bool {
	switch e {
	case ControlSenderClient, ControlSenderLauncher:
		return true
	}
	return false
}

// ControlServiceGroups definitions/tables/control/service_groups.ml: each
// service group's roles.
type ControlServiceGroups struct {
	// Comment The rule the table states, in prose.
	Comment string                           `json:"$comment"`
	Groups  []ControlServiceGroupsGroupsItem `json:"groups"`
}

// MarshalJSON writes v, each list its schema requires that Go holds as nil
// written as the empty list.
func (v ControlServiceGroups) MarshalJSON() ([]byte, error) {
	type written ControlServiceGroups
	v.Groups = listOf(v.Groups)
	return json.Marshal(written(v))
}

type ControlServiceGroupsGroupsItem struct {
	// Group The group.
	Group ServiceGroup `json:"group"`
	// Roles Its roles, in the order status reads them.
	Roles []ServiceRole `json:"roles"`
}

// MarshalJSON writes v, each list its schema requires that Go holds as nil
// written as the empty list.
func (v ControlServiceGroupsGroupsItem) MarshalJSON() ([]byte, error) {
	type written ControlServiceGroupsGroupsItem
	v.Roles = listOf(v.Roles)
	return json.Marshal(written(v))
}

// Conversation A conversation, as its log adds it up: its turns, and the runs
// of a model over it with how each stands. The words of its messages are
// their resources', and what a run called is in ConversationRunDetail.
type Conversation struct {
	ConversationId ConversationId `json:"conversationId"`
	// Title What to call the conversation: the name it was given, or else the
	// name of its first turn's message.
	Title string `json:"title"`
	// Name The name it was given last. Absent when it was given none.
	Name *string `json:"name,omitempty"`
	// Turns Its turns, in the order they were recorded. Each says which it comes
	// after, so two that come after one turn are two branches.
	Turns []ConversationTurn `json:"turns"`
	// Runs Its runs, in the order they were started.
	Runs []ConversationRun `json:"runs"`
}

// MarshalJSON writes v, each list its schema requires that Go holds as nil
// written as the empty list.
func (v Conversation) MarshalJSON() ([]byte, error) {
	type written Conversation
	v.Turns = listOf(v.Turns)
	v.Runs = listOf(v.Runs)
	return json.Marshal(written(v))
}

// ConversationCallToolsCommand Bus command to record the tool calls a model
// made at once. It is sent before any of them is run, and a call whose
// recording is refused is not made.
type ConversationCallToolsCommand struct {
	ConversationId ConversationId `json:"conversationId"`
	RunId          RunId          `json:"runId"`
	// Said What the model said beside its calls, in its own words. Absent when
	// it said nothing.
	Said *string `json:"said,omitempty"`
	// Calls Each call, in the order the model made them.
	Calls []ToolCall `json:"calls"`
	// UserId Authenticated user's DID, injected by the /bus/emit gateway.
	// Clients do not set this.
	UserId *UserId `json:"_userId,omitempty"`
	// Instrument What the emitter does this with, each thing by its name, when
	// they say: a model, an application, a pen. The knowledge base records it on
	// each event this command appends, beside the emitter's DID, as their own
	// word. Unlike `_userId`, which the gateway sets, nothing checks it.
	Instrument *[]Instrument `json:"instrument,omitempty"`
}

// MarshalJSON writes v, each list its schema requires that Go holds as nil
// written as the empty list.
func (v ConversationCallToolsCommand) MarshalJSON() ([]byte, error) {
	type written ConversationCallToolsCommand
	v.Calls = listOf(v.Calls)
	return json.Marshal(written(v))
}

// ConversationEndRunCommand Bus command to record that a run ended without an
// answer. An application that starts again sends one for each run it left
// open.
type ConversationEndRunCommand struct {
	ConversationId ConversationId `json:"conversationId"`
	RunId          RunId          `json:"runId"`
	Outcome        RunEnd         `json:"outcome"`
	// Reason Why, in words: a failure's message, or what cut the run off. Absent
	// when there is nothing to say.
	Reason *string `json:"reason,omitempty"`
	// UserId Authenticated user's DID, injected by the /bus/emit gateway.
	// Clients do not set this.
	UserId *UserId `json:"_userId,omitempty"`
	// Instrument What the emitter does this with, each thing by its name, when
	// they say: a model, an application, a pen. The knowledge base records it on
	// each event this command appends, beside the emitter's DID, as their own
	// word. Unlike `_userId`, which the gateway sets, nothing checks it.
	Instrument *[]Instrument `json:"instrument,omitempty"`
}

// ConversationNamedPayload Payload for mark:conversation-named domain event:
// a conversation was given a name, in place of any it had.
type ConversationNamedPayload struct {
	ConversationId ConversationId `json:"conversationId"`
	// Name What the conversation is called.
	Name string `json:"name"`
}

// ConversationReference A conversation that refers to a resource: the
// resource is the message of one of its turns, or a text a model was given in
// it. It is one entry, however many of its turns and runs refer to the
// resource.
type ConversationReference struct {
	Kind           ConversationReferenceKind `json:"kind"`
	ConversationId ConversationId            `json:"conversationId"`
	// Title What to call the conversation, as Conversation's `title` is. Absent
	// where the Archivist did not say.
	Title *string `json:"title,omitempty"`
}

func (ConversationReference) memberOfIncomingReference() {}
func (ConversationReference) told() (string, string)     { return "kind", "conversation" }

type ConversationReferenceKind string

// The values of ConversationReferenceKind.
const (
	ConversationReferenceKindConversation ConversationReferenceKind = "conversation"
)

// Valid is whether e is one of ConversationReferenceKind's values.
func (e ConversationReferenceKind) Valid() bool {
	switch e {
	case ConversationReferenceKindConversation:
		return true
	}
	return false
}

// ConversationReturnToolCommand Bus command to record what became of one tool
// call, and what the model is told of it.
type ConversationReturnToolCommand struct {
	ConversationId ConversationId  `json:"conversationId"`
	RunId          RunId           `json:"runId"`
	CallId         CallId          `json:"callId"`
	Outcome        ToolCallOutcome `json:"outcome"`
	// Told What the model was told of it, word for word: the tool's result, its
	// failure, or that the person declined.
	Told string `json:"told"`
	// UserId Authenticated user's DID, injected by the /bus/emit gateway.
	// Clients do not set this.
	UserId *UserId `json:"_userId,omitempty"`
	// Instrument What the emitter does this with, each thing by its name, when
	// they say: a model, an application, a pen. The knowledge base records it on
	// each event this command appends, beside the emitter's DID, as their own
	// word. Unlike `_userId`, which the gateway sets, nothing checks it.
	Instrument *[]Instrument `json:"instrument,omitempty"`
}

// ConversationRun A run of a model over a conversation, as the conversation's
// log recorded it: what it was given, and how it stands. Its calls are in
// ConversationRunDetail.
type ConversationRun struct {
	RunId RunId `json:"runId"`
	// AnswersTurnId The turn the run answers.
	AnswersTurnId TurnId `json:"answersTurnId"`
	// Given Each text the model was given beside the conversation, its
	// instructions and its tool definitions, in the order it was given them.
	// Empty when it was given none.
	Given []ResourceAtChecksum `json:"given"`
	// ShownFromTurnId The oldest turn whose message the model was shown: a turn
	// on the way back from the one it answers, or that one.
	ShownFromTurnId TurnId `json:"shownFromTurnId"`
	// CallsShownFromTurnId The oldest turn from which on the model was also
	// shown the tool calls and results of the runs that made the messages it was
	// shown. Absent when it was shown none.
	CallsShownFromTurnId *TurnId `json:"callsShownFromTurnId,omitempty"`
	// By Who started the run: the event's `userId`.
	By Agent `json:"by"`
	// Instrument What they ran, by their own account: the model and its
	// settings, and the application. Absent when they said nothing.
	Instrument *[]Instrument `json:"instrument,omitempty"`
	// Started When the run's start was recorded.
	Started string               `json:"started"`
	State   ConversationRunState `json:"state"`
	// Ended When what ended the run was recorded: its turn, or its end. Absent
	// while it is open.
	Ended *string `json:"ended,omitempty"`
	// Reason Why, in words: a failure's message, or what cut the run off. Absent
	// when there is nothing to say.
	Reason *string `json:"reason,omitempty"`
}

// MarshalJSON writes v, each list its schema requires that Go holds as nil
// written as the empty list.
func (v ConversationRun) MarshalJSON() ([]byte, error) {
	type written ConversationRun
	v.Given = listOf(v.Given)
	return json.Marshal(written(v))
}

// ConversationRunDetail A run of a model over a conversation, with each tool
// it called.
type ConversationRunDetail struct {
	ConversationId ConversationId  `json:"conversationId"`
	Run            ConversationRun `json:"run"`
	// Steps Each time the model called tools, in order.
	Steps []ToolCallsMade `json:"steps"`
}

// MarshalJSON writes v, each list its schema requires that Go holds as nil
// written as the empty list.
func (v ConversationRunDetail) MarshalJSON() ([]byte, error) {
	type written ConversationRunDetail
	v.Steps = listOf(v.Steps)
	return json.Marshal(written(v))
}

// ConversationRunState How a run stands: `answered`, once a turn has its
// answer; `failed` or `stopped`, as it was ended; and `open` until then. An
// open run is under way, or was cut off, and nothing in the record tells the
// two apart.
type ConversationRunState string

// The values of ConversationRunState.
const (
	ConversationRunStateOpen     ConversationRunState = "open"
	ConversationRunStateAnswered ConversationRunState = "answered"
	ConversationRunStateFailed   ConversationRunState = "failed"
	ConversationRunStateStopped  ConversationRunState = "stopped"
)

// Valid is whether e is one of ConversationRunState's values.
func (e ConversationRunState) Valid() bool {
	switch e {
	case ConversationRunStateOpen, ConversationRunStateAnswered, ConversationRunStateFailed, ConversationRunStateStopped:
		return true
	}
	return false
}

// ConversationStartRunCommand Bus command to record that a model is being
// given a conversation to answer. It is sent before the model is asked.
type ConversationStartRunCommand struct {
	ConversationId ConversationId `json:"conversationId"`
	RunId          RunId          `json:"runId"`
	// AnswersTurnId The turn the run answers.
	AnswersTurnId TurnId `json:"answersTurnId"`
	// GivenResourceIds Each text the model is given beside the conversation, by
	// the resource that holds it, in the order it is given them: one that `POST
	// /given-texts` made. Empty when it is given none.
	GivenResourceIds []ResourceId `json:"givenResourceIds"`
	// ShownFromTurnId The oldest turn whose message the model was shown: a turn
	// on the way back from the one it answers, or that one.
	ShownFromTurnId TurnId `json:"shownFromTurnId"`
	// CallsShownFromTurnId The oldest turn from which on the model was also
	// shown the tool calls and results of the runs that made the messages it was
	// shown. Absent when it was shown none.
	CallsShownFromTurnId *TurnId `json:"callsShownFromTurnId,omitempty"`
	// UserId Authenticated user's DID, injected by the /bus/emit gateway.
	// Clients do not set this.
	UserId *UserId `json:"_userId,omitempty"`
	// Instrument What the emitter does this with, each thing by its name, when
	// they say: a model, an application, a pen. The knowledge base records it on
	// each event this command appends, beside the emitter's DID, as their own
	// word. Unlike `_userId`, which the gateway sets, nothing checks it.
	Instrument *[]Instrument `json:"instrument,omitempty"`
}

// MarshalJSON writes v, each list its schema requires that Go holds as nil
// written as the empty list.
func (v ConversationStartRunCommand) MarshalJSON() ([]byte, error) {
	type written ConversationStartRunCommand
	v.GivenResourceIds = listOf(v.GivenResourceIds)
	return json.Marshal(written(v))
}

// ConversationSummary A conversation, as a list of them shows it.
type ConversationSummary struct {
	ConversationId ConversationId `json:"conversationId"`
	// Title What to call the conversation: the name it was given, or else the
	// name of its first turn's message.
	Title string `json:"title"`
	// Began When its first turn was recorded.
	Began string `json:"began"`
	// LastAddedTo When its latest turn was recorded. Neither a run nor a new
	// name moves it.
	LastAddedTo string `json:"lastAddedTo"`
	// Writers Who has written in it: whoever added a turn, each once, in the
	// order of their first.
	Writers []Agent `json:"writers"`
}

// MarshalJSON writes v, each list its schema requires that Go holds as nil
// written as the empty list.
func (v ConversationSummary) MarshalJSON() ([]byte, error) {
	type written ConversationSummary
	v.Writers = listOf(v.Writers)
	return json.Marshal(written(v))
}

// ConversationTurn A turn of a conversation, as its log recorded it.
type ConversationTurn struct {
	TurnId TurnId `json:"turnId"`
	// PriorTurnId The turn this one comes after. Absent for a turn that comes
	// after none: the conversation's first, or a second beginning of it.
	PriorTurnId *TurnId `json:"priorTurnId,omitempty"`
	// Message The resource that is the turn's message, and the content it then
	// had.
	Message ResourceAtChecksum `json:"message"`
	// RunId The run of a model that made the message. The turn ends it. Absent
	// when no run did.
	RunId *RunId `json:"runId,omitempty"`
	// By Who added the turn: the event's `userId`.
	By Agent `json:"by"`
	// Instrument What they added it with, by their own account. Absent when they
	// said nothing.
	Instrument *[]Instrument `json:"instrument,omitempty"`
	// Added When the turn was recorded.
	Added string `json:"added"`
}

type CreateAnnotationRequest struct {
	Motivation Motivation       `json:"motivation"`
	Target     AnnotationTarget `json:"target"`
	// Body Optional body. Omit for annotations whose motivation alone is
	// meaningful (highlighting) or whose user-supplied content is empty. Shape
	// matches Annotation.body.
	Body *AnnotationBodies `json:"body,omitempty"`
}

// CreateFromTokenOptions What creating a resource from a clone token is told:
// the token, the clone's name and text, where its text goes, what it was made
// with, and whether the source is archived once the clone exists.
type CreateFromTokenOptions struct {
	Token string `json:"token"`
	// Name What the copy is called. Not empty, and at most 1024 code points.
	Name string `json:"name"`
	// Content The clone's text, uploaded as its content.
	Content string `json:"content"`
	// StorageUri Where the content lives (file://... for local). Required — the
	// client names the location; the server does not derive one. No part of its
	// path begins with a `.`, unless it is `.` alone. No other file is there,
	// and no resource holds one there, by whatever name of the place, though the
	// file be gone.
	StorageUri string `json:"storageUri"`
	// Instrument What the emitter does this with, each thing by its name, when
	// they say: a model, an application, a pen. The knowledge base records it on
	// each event this command appends, beside the emitter's DID, as their own
	// word. Unlike `_userId`, which the gateway sets, nothing checks it.
	Instrument      *[]Instrument `json:"instrument,omitempty"`
	ArchiveOriginal *bool         `json:"archiveOriginal,omitempty"`
}

// CreateResourceResponse The id of the resource an upload created. The
// Archivist answers it (200) once it has stored the bytes and recorded the
// resource, and the gateway forwards it (202), so the id is the one the
// record minted and its creation event is persisted. What remains
// asynchronous is downstream projection: graph, views and vectors settle
// afterwards.
type CreateResourceResponse struct {
	// ResourceId The id of the newly created resource, as the record minted it.
	ResourceId ResourceId `json:"resourceId"`
}

// CursorsPath The file a follower of the record keeps its cursors in: for
// each log of the record it follows, the sequence number of the last event of
// it taken (contract/TRANSPORT-CONTRACT.md § What repairs a passing frame). A
// file of the service's own disk, never of the knowledge base: a service that
// finds none starts each log as it starts one with no cursor, so losing it
// costs time and never correctness.
type CursorsPath string

// DelegationFailureCode Why a delegated job's follower ended without its
// result: how the job ended (`job`, contract/JOBS.md § Following a job), or
// why a request of the follower failed (`busRequest`, `transport`). Each
// SDK's errors of those vocabularies carry it, as each states them.
type DelegationFailureCode string

// DelegationFailureCodeOfJob is code, a code of job, as a
// DelegationFailureCode.
func DelegationFailureCodeOfJob(code JobErrorCode) DelegationFailureCode {
	return DelegationFailureCode(code)
}

// DelegationFailureCodeOfBusRequest is code, a code of busRequest, as a
// DelegationFailureCode.
func DelegationFailureCodeOfBusRequest(code BusRequestErrorCode) DelegationFailureCode {
	return DelegationFailureCode(code)
}

// DelegationFailureCodeOfTransport is code, a code of transport, as a
// DelegationFailureCode.
func DelegationFailureCodeOfTransport(code TransportErrorCode) DelegationFailureCode {
	return DelegationFailureCode(code)
}

// Delivered A frame delivered on a channel, its payload a P, what the channel
// carries: with its envelope, who emitted it and the trace its reader's work
// continues, each absent where there is none.
type Delivered[P any] struct {
	// Payload The frame's payload, as its channel's typed read gives it.
	Payload P `json:"payload"`
	// CorrelationId The request this frame answers. Present on correlated
	// replies; absent otherwise.
	CorrelationId *string `json:"correlationId,omitempty"`
	// Scope The resource scope it was published on; absent when it names none.
	Scope *ResourceId `json:"scope,omitempty"`
	// UserId Who emitted it: the user the gateway stamped on its payload
	// (definitions/tables/bus/registry.ml `stamps`).
	UserId *UserId `json:"userId,omitempty"`
	// Trace The trace its reader's work continues: the trace it was sent under
	// (definitions/tables/bus/registry.ml `trace`). A frame sent under no trace
	// is received in a `bus.recv:{channel}` span with no parent
	// (definitions/tables/sdk_telemetry/telemetry.ml), and its trace is that
	// span's when the installed OpenTelemetry tracer records it; it is absent
	// when no tracer is installed or the sampler drops the span, since a trace
	// nothing recorded has nothing to join. A held job is the exception: it
	// always states a trace (WORKER-CONTRACT T1).
	Trace *TraceCarrier `json:"trace,omitempty"`
}

// DerivedFile One kind of file the Archivist makes of the record and can make
// again, as definitions/tables/archivist/derived.ml lists them. Each is JSON
// indented by two spaces.
type DerivedFile struct {
	// What What a file of the kind is, in prose.
	What string `json:"what"`
	// Path Its whole path from the state directory, `/`-separated. What fills
	// each part in braces is in the table's `holes`.
	Path string `json:"path"`
	// ShardedBy The key whose shard is in the path: a resource's id, or a
	// storage-uri entry's `uri`. Absent where the path has no shard.
	ShardedBy *DerivedFileShardedBy `json:"shardedBy,omitempty"`
	// Schema The schema its value is.
	Schema any `json:"schema"`
}

// DerivedFileShardedBy The key whose shard is in the path: a resource's id,
// or a storage-uri entry's `uri`. Absent where the path has no shard.
type DerivedFileShardedBy string

// The values of DerivedFileShardedBy.
const (
	DerivedFileShardedByResourceId DerivedFileShardedBy = "resourceId"
	DerivedFileShardedByUri        DerivedFileShardedBy = "uri"
)

// Valid is whether e is one of DerivedFileShardedBy's values.
func (e DerivedFileShardedBy) Valid() bool {
	switch e {
	case DerivedFileShardedByResourceId, DerivedFileShardedByUri:
		return true
	}
	return false
}

// DerivedTextMediaType A media type whose text is derived: not its bytes
// decoded, but read from them and added to the resource as an anchored text.
// Each type whose `textSource` in definitions/tables/media_types/registry.ml
// is `derived`, and no other.
type DerivedTextMediaType string

// The values of DerivedTextMediaType.
const (
	DerivedTextMediaTypeApplicationPdf DerivedTextMediaType = "application/pdf"
)

// Valid is whether e is one of DerivedTextMediaType's values.
func (e DerivedTextMediaType) Valid() bool {
	switch e {
	case DerivedTextMediaTypeApplicationPdf:
		return true
	}
	return false
}

// DeviceCode What a device-authorization grant (RFC 8628) shows the person
// signing in: the code they enter, and where.
type DeviceCode struct {
	// UserCode The code the person enters at the issuer.
	UserCode string `json:"userCode"`
	// VerificationUri Where the person enters it.
	VerificationUri string `json:"verificationUri"`
	// VerificationUriComplete Where the person goes to sign in with the code
	// already entered, when the issuer gives one.
	VerificationUriComplete *string `json:"verificationUriComplete,omitempty"`
	// ExpiresIn How many seconds the code stays good for.
	ExpiresIn int `json:"expiresIn"`
}

type DirEntry struct {
	Type DirEntryType `json:"type"`
	// Name Entry name (basename)
	Name string `json:"name"`
	// Path Path relative to project root
	Path string `json:"path"`
	// Mtime Last modified time (ISO 8601)
	Mtime string `json:"mtime"`
}

func (DirEntry) memberOfDirectoryEntry() {}
func (DirEntry) told() (string, string)  { return "type", "dir" }

type DirEntryType string

// The values of DirEntryType.
const (
	DirEntryTypeDir DirEntryType = "dir"
)

// Valid is whether e is one of DirEntryType's values.
func (e DirEntryType) Valid() bool {
	switch e {
	case DirEntryTypeDir:
		return true
	}
	return false
}

// DirectoryEntry One entry in a directory listing: a file, which may carry
// the resource it was ingested as, or a subdirectory. Tell them apart by
// `type`, which is required on both and single-valued.
type DirectoryEntry struct {
	union[DirectoryEntryMember]
}

// DirectoryEntryMember is a member of DirectoryEntry: FileEntry, DirEntry.
type DirectoryEntryMember interface {
	memberOfDirectoryEntry()
}

// Discriminator is the `type` this value states.
func (u DirectoryEntry) Discriminator() (string, error) { return u.stated("type") }

// Member is the member this value is: the one whose schema admits it.
func (u DirectoryEntry) Member() (any, error) {
	return u.member("DirectoryEntry", directoryEntryMembers)
}

// directoryEntryMembers is what each member of DirectoryEntry admits, and how
// a value of it is read.
var directoryEntryMembers = []unionMember{
	{"FileEntry", readAs[FileEntry], []signature{{kind: objectKind, required: []string{"type", "name", "path", "size", "mtime", "tracked"}, allowed: []string{"type", "name", "path", "size", "mtime", "tracked", "resourceId", "entityTypes", "annotationCount", "creator"}, fixed: []fixedValues{{"type", []any{"file"}}}}}},
	{"DirEntry", readAs[DirEntry], []signature{{kind: objectKind, required: []string{"type", "name", "path", "mtime"}, allowed: []string{"type", "name", "path", "mtime"}, fixed: []fixedValues{{"type", []any{"dir"}}}}}},
}

// DiscoveredKB One knowledge base the Xynolog launcher manages on this
// machine: the address it is reached at, and which it is. Endpoints and
// identity only — never credentials; login remains the consumer's per-KB
// business.
type DiscoveredKB struct {
	// Host Hostname the KB is reachable on from this machine (always "localhost"
	// — local stacks bind locally and codespace KBs arrive through a local port
	// forward)
	Host string `json:"host"`
	// Port Local TCP port of the KB's API (the gateway port for a local stack;
	// the allocated forward port for a codespace stack)
	Port int `json:"port"`
	// Placement Where the stack actually runs. "local": containers on this
	// machine. "codespace": a GitHub-hosted VM whose KB is port-forwarded here.
	Placement KbPlacement `json:"placement"`
	// Repo owner/name GitHub slug — present for codespace placements, where the
	// repo is the stack's identity
	Repo *string `json:"repo,omitempty"`
	// Did The KB's did:web identifier, from its committed project file —
	// "did:web:" + its site.domain, verbatim. REQUIRED: a KB that declares no
	// domain has no identity to publish, and the launcher refuses to start it
	// rather than inventing or defaulting one. NOT unique on a machine: a did
	// names the knowledge base, not a running copy of it, so a local clone and a
	// codespace of the same repo legitimately share one and both are listed.
	// host:port is the unique field (at most one entry per address), so
	// consumers look up by ADDRESS and use the did to VERIFY that the copy they
	// reached is the KB they meant — an address alone cannot say which KB is
	// which, and an identity alone cannot say which copy.
	Did KbDid `json:"did"`
	// SiteName Human-readable site name from the KB's project file
	// (site.siteName), for display
	SiteName *string `json:"siteName,omitempty"`
	// ManagedBy The agent that owns this entry's lifecycle (the launcher writes
	// "xynolog-launcher").
	ManagedBy string `json:"managedBy"`
}

// DispatcherConfig Everything the dispatcher reads at boot: nothing in it is
// defaulted by the dispatcher. The launcher writes it for the dispatcher it
// starts, from the knowledge base's stack documents, and the dispatcher reads
// it from the path its `--config` flag names (its image passes
// `/etc/xynolog/dispatcher.json`). Started without `--config`, or with a path
// that names no file, the dispatcher refuses to start and says which. Secrets
// are never values here: a field that needs one names the environment
// variable holding it. The dispatcher's other inputs are the environment
// variables definitions/tables/service_environment/variables.ml lists for it,
// and the ones this document names. A document that is not this schema's is
// refused at boot, by its first fault
// (definitions/tables/service_environment/boot_refusals.ml's `invalid`).
type DispatcherConfig struct {
	Kb KbIdentity `json:"kb"`
	// GatewayUrl The URL the dispatcher reaches the gateway at: its only route
	// to the bus.
	GatewayUrl string `json:"gatewayUrl"`
	// Identity The issuer the dispatcher's service account signs in at.
	Identity ServiceIdentity `json:"identity"`
	// Queue The JetStream broker holding the job queue, whose layout is
	// definitions/tables/jobs/storage.ml.
	Queue DispatcherConfigQueue `json:"queue"`
	// Port The port the dispatcher answers `/health` on.
	Port int `json:"port"`
	// Timing The queue's clocks, in milliseconds. None of them is on how long a
	// job is held. The launcher writes the values a deployment runs with; a test
	// harness shrinks them.
	Timing    DispatcherConfigTiming `json:"timing"`
	LogLevel  LogLevel               `json:"logLevel"`
	LogFormat LogFormat              `json:"logFormat"`
}

// DispatcherConfigQueue The JetStream broker holding the job queue, whose
// layout is definitions/tables/jobs/storage.ml.
type DispatcherConfigQueue struct {
	// Servers The broker's address (`host:port`, or several, comma-separated).
	Servers string `json:"servers"`
	// UserEnv The environment variable holding the broker user, when the broker
	// requires one.
	UserEnv *string `json:"userEnv,omitempty"`
	// PasswordEnv The environment variable holding the broker password, when the
	// broker requires one.
	PasswordEnv *string `json:"passwordEnv,omitempty"`
}

// DispatcherConfigTiming The queue's clocks, in milliseconds. None of them is
// on how long a job is held. The launcher writes the values a deployment runs
// with; a test harness shrinks them.
type DispatcherConfigTiming struct {
	// AskAgainMs How soon the Steward asks again for what it could not read or
	// ask for.
	AskAgainMs int `json:"askAgainMs"`
	// AckWaitMs How long the broker waits, after this dispatcher stops renewing
	// a job's lease, before redelivering its message.
	AckWaitMs int `json:"ackWaitMs"`
	// RetentionMs How long the queue keeps a job once it has ended, and a job
	// record that does not decode after its last write. Past it no list and no
	// status gives the job.
	RetentionMs int `json:"retentionMs"`
	// RetentionSweepMs How often the jobs and records past `retentionMs` are
	// announced as let go of, and deleted, and how often the Steward looks at
	// every resource.
	RetentionSweepMs int `json:"retentionSweepMs"`
	// ProgressWriteIntervalMs The least time between two progress writes for one
	// job. A report that comes sooner waits, in place of any that waits already,
	// and is written when this has passed.
	ProgressWriteIntervalMs int `json:"progressWriteIntervalMs"`
	// BootDeadlineMs How long the dispatcher waits at boot for the broker before
	// it exits, so that a restart policy can retry.
	BootDeadlineMs int `json:"bootDeadlineMs"`
}

// DispatcherHealth The dispatcher's liveness answer. It answers only once its
// queue has connected and its bus pumps are attached, so a 200 means it can
// take work.
type DispatcherHealth struct {
	Status DispatcherHealthStatus `json:"status"`
	// Queue The queue it holds.
	Queue DispatcherHealthQueue `json:"queue"`
}

// DispatcherHealthQueue The queue it holds.
type DispatcherHealthQueue string

// The values of DispatcherHealthQueue.
const (
	DispatcherHealthQueueJetstream DispatcherHealthQueue = "jetstream"
)

// Valid is whether e is one of DispatcherHealthQueue's values.
func (e DispatcherHealthQueue) Valid() bool {
	switch e {
	case DispatcherHealthQueueJetstream:
		return true
	}
	return false
}

type DispatcherHealthStatus string

// The values of DispatcherHealthStatus.
const (
	DispatcherHealthStatusOk DispatcherHealthStatus = "ok"
)

// Valid is whether e is one of DispatcherHealthStatus's values.
func (e DispatcherHealthStatus) Valid() bool {
	switch e {
	case DispatcherHealthStatusOk:
		return true
	}
	return false
}

// DispatcherMessages definitions/tables/dispatcher/messages.ml: the words of
// the dispatcher's own refusals, and of the errors it writes into a job.
type DispatcherMessages struct {
	// Comment The rule the table states, in prose.
	Comment string `json:"$comment"`
	// Refusals Each refusal the dispatcher makes itself, on the operation's
	// failure channel.
	Refusals []DispatcherMessagesRefusalsItem `json:"refusals"`
	// Errors Each error the dispatcher ends a job with in words of its own.
	Errors []DispatcherMessagesErrorsItem `json:"errors"`
}

// MarshalJSON writes v, each list its schema requires that Go holds as nil
// written as the empty list.
func (v DispatcherMessages) MarshalJSON() ([]byte, error) {
	type written DispatcherMessages
	v.Refusals = listOf(v.Refusals)
	v.Errors = listOf(v.Errors)
	return json.Marshal(written(v))
}

type DispatcherMessagesErrorsItem struct {
	// Name The situation's name.
	Name string `json:"name"`
	// Situation When it is written, and what fills each `{name}` of its text.
	Situation string `json:"situation"`
	// Error The `error` it writes into the job. A `{name}` in it is filled with
	// what the row's `situation` names, and nothing else in it varies.
	Error        string       `json:"error"`
	FailureClass FailureClass `json:"failureClass"`
}

type DispatcherMessagesRefusalsItem struct {
	// Name The situation's name.
	Name string `json:"name"`
	// Operations The operations it refuses: requests of
	// definitions/tables/bus/registry.ml's operations that the dispatcher
	// answers.
	Operations []string `json:"operations"`
	// Code Machine-readable failure class, for consumers that must BRANCH on why
	// a command failed rather than log it. Optional and deliberately sparse:
	// absent means 'no class declared', and every existing failure stays that
	// way. An enum rather than a free string so the vocabulary has an owner — an
	// unconstrained code is a mirror with no gate, and adding one should be a
	// deliberate spec change. `message` remains the human-readable text and is
	// unaffected. Members: `peer-unavailable` — the channel this command was
	// sent on has no subscriber, i.e. the service that answers it has not
	// connected yet, or it could not reach or write what it needs for an answer:
	// the record, or its own store. Transient by nature, which is what
	// distinguishes it from a refusal: retrying is the correct response.
	// `not-found` — what this command named is not here: a resource, or an
	// annotation on one, that this knowledge base as the Archivist holds it does
	// not have, or a job the queue has no record of. A verdict, not a symptom,
	// so unlike `peer-unavailable` retrying is pointless. Of
	// `browse:resource-requested` it is never the answer of a view that is
	// missing or behind, so a consumer may act destructively on that one (the
	// SDK deletes a restored tab). Absence is not denial: a future 'exists, but
	// not for you' must travel as its own code, never as this one.
	// `not-registered` — a `job:claim` for a worker that its account has not
	// registered, or no longer. Registering again mends it. `none-pending` — a
	// declined claim, not an error: the queue has no job that the worker takes.
	// Nothing went wrong; the one code a consumer PARKS on, meaning 'nothing to
	// do until a job is announced'. Emitted by `job:claim` only.
	Code *CommandErrorCode `json:"code,omitempty"`
	// Situation When it is written, and what fills each `{name}` of its text.
	Situation string `json:"situation"`
	// Message The failure's `message`. A `{name}` in it is filled with what the
	// row's `situation` names, and nothing else in it varies.
	Message string `json:"message"`
}

// MarshalJSON writes v, each list its schema requires that Go holds as nil
// written as the empty list.
func (v DispatcherMessagesRefusalsItem) MarshalJSON() ([]byte, error) {
	type written DispatcherMessagesRefusalsItem
	v.Operations = listOf(v.Operations)
	return json.Marshal(written(v))
}

// EmbeddingConfig The embedding provider a service asks for vectors, and what
// that kind of provider needs to be asked: one of the providers
// `xynolog-vectors` has, told apart by `type`. Two services that share an
// index name the same provider and the same model: a vector is compared only
// with vectors of the model that made it. A secret is never a value here: a
// provider's key is named by the environment variable that holds it.
type EmbeddingConfig struct {
	union[EmbeddingConfigMember]
}

// EmbeddingConfigMember is a member of EmbeddingConfig:
// OllamaEmbeddingConfig, VoyageEmbeddingConfig.
type EmbeddingConfigMember interface {
	memberOfEmbeddingConfig()
}

// Discriminator is the `type` this value states.
func (u EmbeddingConfig) Discriminator() (string, error) { return u.stated("type") }

// Member is the member this value is: the one whose schema admits it.
func (u EmbeddingConfig) Member() (any, error) {
	return u.member("EmbeddingConfig", embeddingConfigMembers)
}

// embeddingConfigMembers is what each member of EmbeddingConfig admits, and
// how a value of it is read.
var embeddingConfigMembers = []unionMember{
	{"OllamaEmbeddingConfig", readAs[OllamaEmbeddingConfig], []signature{{kind: objectKind, required: []string{"type", "model", "baseUrl"}, allowed: []string{"type", "model", "baseUrl"}, fixed: []fixedValues{{"type", []any{"ollama"}}}}}},
	{"VoyageEmbeddingConfig", readAs[VoyageEmbeddingConfig], []signature{{kind: objectKind, required: []string{"type", "model", "endpoint", "apiKeyEnv"}, allowed: []string{"type", "model", "endpoint", "apiKeyEnv"}, fixed: []fixedValues{{"type", []any{"voyage"}}}}}},
}

// EmbeddingRequests definitions/tables/embedding/requests.ml: how a service
// asks its embedding provider for the vectors of many texts.
type EmbeddingRequests struct {
	// Comment The rule the table states, in prose.
	Comment string `json:"$comment"`
	// Providers How each kind of provider is asked, by its `type`
	// (EmbeddingConfig): every kind, and no other.
	Providers map[string]EmbeddingRequestsProvidersValue `json:"providers"`
	// RequestSeconds How long each request has, counted from when it is sent and
	// not from when its batch began. Asking a busy provider again is within it.
	RequestSeconds int `json:"requestSeconds"`
	// Busy A request for the vectors of documents that the provider answers busy
	// is asked again, after each wait in turn, while the request's own time
	// allows the wait. A provider busy at every asking fails the request with
	// that status. A query is asked once.
	Busy EmbeddingRequestsBusy `json:"busy"`
	// StartAgain How many times, at most, a starting service asks again a
	// provider that answered 404, taken to be still fetching the model, or could
	// not be reached, taken to be still starting: within the time the service
	// has to start.
	StartAgain int `json:"startAgain"`
}

// EmbeddingRequestsBusy A request for the vectors of documents that the
// provider answers busy is asked again, after each wait in turn, while the
// request's own time allows the wait. A provider busy at every asking fails
// the request with that status. A query is asked once.
type EmbeddingRequestsBusy struct {
	// Statuses The statuses by which a provider says it is busy.
	Statuses []int `json:"statuses"`
	// AgainAfterSeconds The wait before each asking again, in order.
	AgainAfterSeconds []int `json:"againAfterSeconds"`
}

// MarshalJSON writes v, each list its schema requires that Go holds as nil
// written as the empty list.
func (v EmbeddingRequestsBusy) MarshalJSON() ([]byte, error) {
	type written EmbeddingRequestsBusy
	v.Statuses = listOf(v.Statuses)
	v.AgainAfterSeconds = listOf(v.AgainAfterSeconds)
	return json.Marshal(written(v))
}

type EmbeddingRequestsProvidersValue struct {
	// TextsPerRequest How many texts one request carries, at most: a batch is
	// cut into slices of this many, each one request, in the order of the texts.
	TextsPerRequest int `json:"textsPerRequest"`
	// AtOnce How many requests are made of the provider at once, however many
	// resources are being indexed.
	AtOnce int `json:"atOnce"`
}

// EmptyObject is an object with no properties.
type EmptyObject struct{}

func (EmptyObject) memberOfJobStoredProgress() {}

// Engine An engine: an inference provider and a model, which software does a
// job or an actor's step with. An engine is not a principal: the principal
// that used one names it on each write it produced with it (`instrument`). A
// person who does a job uses none.
type Engine struct {
	Provider InferenceProvider `json:"provider"`
	// Model The model identifier, as the provider names it: at most 256 code
	// points.
	Model string `json:"model"`
}

// EngineEntry One of the knowledge base's engines: a provider and a model its
// Inference document names. An engine is not a principal: whoever takes a job
// does it, under their own account, and names on each write the engine they
// used, if any. Who takes which jobs, and with what engine, the dispatcher
// says (`job:workers-requested`).
type EngineEntry struct {
	Engine Engine `json:"engine"`
}

// EngineLimits The discovered limits of one engine.
type EngineLimits struct {
	Engine Engine          `json:"engine"`
	Limits InferenceLimits `json:"limits"`
}

// EngineWithLimits One of the knowledge base's engines as a client joins it:
// the entry `browse:engines-result` names, with the inference limits the
// service holding its credentials reported. A client asks each such service
// for its limits; an engine no service reported has no `limits`.
type EngineWithLimits struct {
	Engine Engine           `json:"engine"`
	Limits *InferenceLimits `json:"limits,omitempty"`
}

// EnginesWithLimits The knowledge base's engines, in the order
// `browse:engines-result` names them, each with the limits reported for it.
type EnginesWithLimits []EngineWithLimits

// EnrichedResourceEvent Wire format for persisted events delivered over the
// bus SSE stream (GET /bus/subscribe). Extends StoredEventResponse with
// optional enrichment fields the EventStore populates from the materialized
// view at publish time (persistence → view → enrich → notification).
// Subscribers read the enrichment fields directly to update local caches
// without an additional fetch.
type EnrichedResourceEvent struct {
	// Id Unique event ID (UUID)
	Id string `json:"id"`
	// Type Event type (flow verb name, e.g. mark:added)
	Type string `json:"type"`
	// Timestamp When the event occurred
	Timestamp string `json:"timestamp"`
	// UserId DID of the user who triggered the event
	UserId UserId `json:"userId"`
	// Instrument What the emitter did this with, each thing by its name, as the
	// command or upload that appended this event states it: their own word,
	// which nothing checks. Who they are, `userId`, is verified. Absent when
	// they stated nothing, and on an event no emitter's command appended.
	Instrument *[]Instrument `json:"instrument,omitempty"`
	// ResourceId The resource whose stream the event is in. Absent from an event
	// of any other stream.
	ResourceId *ResourceId `json:"resourceId,omitempty"`
	// Version Event schema version
	Version int `json:"version"`
	// Payload Event-type-specific payload
	Payload  map[string]any `json:"payload"`
	Metadata EventMetadata  `json:"metadata"`
	// Annotation Populated for events that mutate an annotation (mark:added,
	// mark:body-updated, mark:removed). Carries the post-materialization
	// annotation as it exists in the view, so subscribers can update local
	// caches in-place without refetching. Absent for events that don't touch
	// annotations.
	Annotation *Annotation `json:"annotation,omitempty"`
}

// EntityTagChangedPayload Payload for mark:entity-tag-added and
// mark:entity-tag-removed domain events
type EntityTagChangedPayload struct {
	EntityType string `json:"entityType"`
}

// EntityTypeAddedPayload Payload for frame:entity-type-added domain event, in
// the vocabulary's stream: no resourceId, and its fan-out is global to the
// KB.
type EntityTypeAddedPayload struct {
	EntityType string `json:"entityType"`
}

// EntityTypesProjection The knowledge base's entity-type vocabulary:
// `entityTypes` of definitions/tables/archivist/derived.ml, the sum of the
// `frame:entity-type-added` events. Written as JSON indented by two spaces.
type EntityTypesProjection struct {
	// EntityTypes Every entity type added, each once, sorted.
	EntityTypes []string `json:"entityTypes"`
}

// MarshalJSON writes v, each list its schema requires that Go holds as nil
// written as the empty list.
func (v EntityTypesProjection) MarshalJSON() ([]byte, error) {
	type written EntityTypesProjection
	v.EntityTypes = listOf(v.EntityTypes)
	return json.Marshal(written(v))
}

// Envelope What a frame carries beside its channel and its payload, as an
// emitter gives it: BusFrame's correlation id, and the scope it is published
// on, each absent when the frame carries none.
type Envelope struct {
	// CorrelationId The request this frame answers. Present on correlated
	// replies; absent otherwise.
	CorrelationId *string `json:"correlationId,omitempty"`
	// Scope The resource scope to publish the frame on; absent to publish on
	// none.
	Scope *ResourceId `json:"scope,omitempty"`
}

// EphemeralEventId `e-<publishId>` — the id of any other frame, given once
// when the frame is published: the same on every connection that carries it,
// through every replica, so a copy arriving on two connections (a reconnect
// overlap) dedups. Never a resumption watermark.
type EphemeralEventId string

// ErrorData The data of a control error: the launcher's code for the failure,
// one of definitions/tables/errors/codes.ml's control group, and what a
// client can act on. A request's failure is never only a message.
type ErrorData struct {
	// Code Why the request failed: a code of the control group of
	// definitions/tables/errors/codes.ml.
	Code ControlErrorCode `json:"code"`
	// Retryable Whether the same request can succeed sent again unchanged, once
	// something outside it changes: a start finishes, a runtime is installed, a
	// stack comes up.
	Retryable bool `json:"retryable"`
	// Fields For params the contract refuses: each fault, where it is.
	Fields *[]FieldFault `json:"fields,omitempty"`
	// Choices For control.target-required and control.target-ambiguous: each
	// target the request could have meant, to send again with one.
	Choices *[]Target `json:"choices,omitempty"`
	// Supported For control.unsupported-api-version: each version this launcher
	// speaks.
	Supported *[]string `json:"supported,omitempty"`
	// MayStillRun For control.cancelled, and always there: whether the operation
	// had begun, so that it, or what it started, may still be running. false: it
	// never ran, and never will.
	MayStillRun *bool `json:"mayStillRun,omitempty"`
}

// ErrorResponse The body of every error the gateway answers, whatever the
// status and whatever the route — including a path it does not serve.
type ErrorResponse struct {
	// Error What went wrong, in a sentence.
	Error string `json:"error"`
	// Code A machine-readable class, when the route defines one.
	Code *string `json:"code,omitempty"`
	// Hint What the caller can do about it, when there is something to say.
	Hint    *string `json:"hint,omitempty"`
	Details any     `json:"details,omitempty"`
}

// ErrorsCodes definitions/tables/errors/codes.ml: the error codes a Xynolog
// client reports, in one vocabulary for each kind of failure.
type ErrorsCodes struct {
	// Comment The rule the table states, in prose.
	Comment string `json:"$comment"`
	// BusRequest Why a bus request did not resolve.
	BusRequest ErrorsCodesBusRequest `json:"busRequest"`
	// Transport The transport-neutral failure vocabulary.
	Transport ErrorsCodesTransport `json:"transport"`
	// Job A vocabulary that states nothing of its codes but each one's docs:
	// here, why a job its client follows ended without a result.
	Job ErrorsCodesJob `json:"job"`
	// Session A vocabulary that states nothing of its codes but each one's docs:
	// here, why a job its client follows ended without a result.
	Session ErrorsCodesJob `json:"session"`
	// SignIn A vocabulary that states nothing of its codes but each one's docs:
	// here, why a job its client follows ended without a result.
	SignIn ErrorsCodesJob `json:"signIn"`
	// KbIdentity A vocabulary that states nothing of its codes but each one's
	// docs: here, why a job its client follows ended without a result.
	KbIdentity ErrorsCodesJob `json:"kbIdentity"`
	// SpanRefusal A vocabulary that states nothing of its codes but each one's
	// docs: here, why a job its client follows ended without a result.
	SpanRefusal ErrorsCodesJob `json:"spanRefusal"`
	// Control Why a request of the launcher's control API failed: each code, the
	// JSON-RPC code an answer carries it under, and whether a request that fails
	// with it is retryable.
	Control ErrorsCodesControl `json:"control"`
}

// ErrorsCodesBusRequest Why a bus request did not resolve.
type ErrorsCodesBusRequest struct {
	// Docs Its documentation, in prose: what a generated type or member says of
	// it.
	Docs string `json:"docs"`
	// UnrecognizedFailure The code, as every SDK names it.
	UnrecognizedFailure string `json:"unrecognizedFailure"`
	// Codes Each code, and the wire's `CommandError.code` it restates, where it
	// restates one.
	Codes []ErrorsCodesBusRequestCodesItem `json:"codes"`
}

// MarshalJSON writes v, each list its schema requires that Go holds as nil
// written as the empty list.
func (v ErrorsCodesBusRequest) MarshalJSON() ([]byte, error) {
	type written ErrorsCodesBusRequest
	v.Codes = listOf(v.Codes)
	return json.Marshal(written(v))
}

type ErrorsCodesBusRequestCodesItem struct {
	// Code The code, as every SDK names it.
	Code string `json:"code"`
	// Docs Its documentation, in prose: what a generated type or member says of
	// it.
	Docs string `json:"docs"`
	// Wire Machine-readable failure class, for consumers that must BRANCH on why
	// a command failed rather than log it. Optional and deliberately sparse:
	// absent means 'no class declared', and every existing failure stays that
	// way. An enum rather than a free string so the vocabulary has an owner — an
	// unconstrained code is a mirror with no gate, and adding one should be a
	// deliberate spec change. `message` remains the human-readable text and is
	// unaffected. Members: `peer-unavailable` — the channel this command was
	// sent on has no subscriber, i.e. the service that answers it has not
	// connected yet, or it could not reach or write what it needs for an answer:
	// the record, or its own store. Transient by nature, which is what
	// distinguishes it from a refusal: retrying is the correct response.
	// `not-found` — what this command named is not here: a resource, or an
	// annotation on one, that this knowledge base as the Archivist holds it does
	// not have, or a job the queue has no record of. A verdict, not a symptom,
	// so unlike `peer-unavailable` retrying is pointless. Of
	// `browse:resource-requested` it is never the answer of a view that is
	// missing or behind, so a consumer may act destructively on that one (the
	// SDK deletes a restored tab). Absence is not denial: a future 'exists, but
	// not for you' must travel as its own code, never as this one.
	// `not-registered` — a `job:claim` for a worker that its account has not
	// registered, or no longer. Registering again mends it. `none-pending` — a
	// declined claim, not an error: the queue has no job that the worker takes.
	// Nothing went wrong; the one code a consumer PARKS on, meaning 'nothing to
	// do until a job is announced'. Emitted by `job:claim` only.
	Wire *CommandErrorCode `json:"wire,omitempty"`
}

// ErrorsCodesControl Why a request of the launcher's control API failed: each
// code, the JSON-RPC code an answer carries it under, and whether a request
// that fails with it is retryable.
type ErrorsCodesControl struct {
	// Docs Its documentation, in prose: what a generated type or member says of
	// it.
	Docs  string                        `json:"docs"`
	Codes []ErrorsCodesControlCodesItem `json:"codes"`
}

// MarshalJSON writes v, each list its schema requires that Go holds as nil
// written as the empty list.
func (v ErrorsCodesControl) MarshalJSON() ([]byte, error) {
	type written ErrorsCodesControl
	v.Codes = listOf(v.Codes)
	return json.Marshal(written(v))
}

type ErrorsCodesControlCodesItem struct {
	// Code The code, as every SDK names it.
	Code string `json:"code"`
	// Docs Its documentation, in prose: what a generated type or member says of
	// it.
	Docs string `json:"docs"`
	// Rpc The JSON-RPC error's code an answer carries it under: a number of
	// definitions/tables/control/rpc_codes.ml.
	Rpc int `json:"rpc"`
	// Retryable Whether the same request can succeed sent again unchanged, once
	// something outside it changes (contract/LAUNCHER-CONTROL.md E3): what
	// ErrorData's retryable says of it when it is answered under its rpc. Under
	// a code of definitions/tables/control/rpc_codes.ml that states its data,
	// the data is that row's.
	Retryable bool `json:"retryable"`
}

// ErrorsCodesJob A vocabulary that states nothing of its codes but each one's
// docs: here, why a job its client follows ended without a result.
type ErrorsCodesJob struct {
	// Docs Its documentation, in prose: what a generated type or member says of
	// it.
	Docs  string                    `json:"docs"`
	Codes []ErrorsCodesJobCodesItem `json:"codes"`
}

// MarshalJSON writes v, each list its schema requires that Go holds as nil
// written as the empty list.
func (v ErrorsCodesJob) MarshalJSON() ([]byte, error) {
	type written ErrorsCodesJob
	v.Codes = listOf(v.Codes)
	return json.Marshal(written(v))
}

type ErrorsCodesJobCodesItem struct {
	// Code The code, as every SDK names it.
	Code string `json:"code"`
	// Docs Its documentation, in prose: what a generated type or member says of
	// it.
	Docs string `json:"docs"`
}

// ErrorsCodesTransport The transport-neutral failure vocabulary.
type ErrorsCodesTransport struct {
	// Docs Its documentation, in prose: what a generated type or member says of
	// it.
	Docs string `json:"docs"`
	// Unclassified The code, as every SDK names it.
	Unclassified string `json:"unclassified"`
	// Codes Each code, and the HTTP statuses it is read from.
	Codes []ErrorsCodesTransportCodesItem `json:"codes"`
}

// MarshalJSON writes v, each list its schema requires that Go holds as nil
// written as the empty list.
func (v ErrorsCodesTransport) MarshalJSON() ([]byte, error) {
	type written ErrorsCodesTransport
	v.Codes = listOf(v.Codes)
	return json.Marshal(written(v))
}

type ErrorsCodesTransportCodesItem struct {
	union[ErrorsCodesTransportCodesItemMember]
}

// ErrorsCodesTransportCodesItemMember is a member of
// ErrorsCodesTransportCodesItem: ErrorsCodesTransportCodesItemStatus,
// ErrorsCodesTransportCodesItemStatusFrom,
// ErrorsCodesTransportCodesItemNoStatus.
type ErrorsCodesTransportCodesItemMember interface {
	memberOfErrorsCodesTransportCodesItem()
}

// Member is the member this value is: the one whose schema admits it.
func (u ErrorsCodesTransportCodesItem) Member() (any, error) {
	return u.member("ErrorsCodesTransportCodesItem", errorsCodesTransportCodesItemMembers)
}

// errorsCodesTransportCodesItemMembers is what each member of
// ErrorsCodesTransportCodesItem admits, and how a value of it is read.
var errorsCodesTransportCodesItemMembers = []unionMember{
	{"ErrorsCodesTransportCodesItemStatus", readAs[ErrorsCodesTransportCodesItemStatus], []signature{{kind: objectKind, required: []string{"code", "docs", "status"}, allowed: []string{"code", "docs", "status", "limitRefusals"}}}},
	{"ErrorsCodesTransportCodesItemStatusFrom", readAs[ErrorsCodesTransportCodesItemStatusFrom], []signature{{kind: objectKind, required: []string{"code", "docs", "statusFrom"}, allowed: []string{"code", "docs", "statusFrom"}}}},
	{"ErrorsCodesTransportCodesItemNoStatus", readAs[ErrorsCodesTransportCodesItemNoStatus], []signature{{kind: objectKind, required: []string{"code", "docs"}, allowed: []string{"code", "docs"}}}},
}

// ErrorsCodesTransportCodesItemNoStatus A code no HTTP status is read as.
type ErrorsCodesTransportCodesItemNoStatus struct {
	// Code The code, as every SDK names it.
	Code string `json:"code"`
	// Docs Its documentation, in prose: what a generated type or member says of
	// it.
	Docs string `json:"docs"`
}

func (ErrorsCodesTransportCodesItemNoStatus) memberOfErrorsCodesTransportCodesItem() {}

// ErrorsCodesTransportCodesItemStatus A code read from one HTTP status.
type ErrorsCodesTransportCodesItemStatus struct {
	// Code The code, as every SDK names it.
	Code string `json:"code"`
	// Docs Its documentation, in prose: what a generated type or member says of
	// it.
	Docs   string     `json:"docs"`
	Status HttpStatus `json:"status"`
	// LimitRefusals The limit refusals read as this code and not as the code of
	// their status: each a status and the LimitRefusal `code` it carries, as a
	// row of definitions/tables/gateway/messages.ml states them.
	LimitRefusals *[]ErrorsCodesTransportCodesItemStatusLimitRefusalsItem `json:"limitRefusals,omitempty"`
}

func (ErrorsCodesTransportCodesItemStatus) memberOfErrorsCodesTransportCodesItem() {}

// ErrorsCodesTransportCodesItemStatusFrom A code read from every HTTP status
// at or above one.
type ErrorsCodesTransportCodesItemStatusFrom struct {
	// Code The code, as every SDK names it.
	Code string `json:"code"`
	// Docs Its documentation, in prose: what a generated type or member says of
	// it.
	Docs       string     `json:"docs"`
	StatusFrom HttpStatus `json:"statusFrom"`
}

func (ErrorsCodesTransportCodesItemStatusFrom) memberOfErrorsCodesTransportCodesItem() {}

type ErrorsCodesTransportCodesItemStatusLimitRefusalsItem struct {
	Status HttpStatus `json:"status"`
	// Code `streams`: the principal already holds as many streams as its
	// coefficient of `x-xynolog-limits.streamsPerPrincipal` allows. `emit-rate`:
	// the principal's emits have used its bucket, whose rate and burst are its
	// coefficient of `x-xynolog-limits.emitsPerPrincipal`, per gateway process.
	// `unanswered-requests`: the client already awaits as many replies as
	// `BusSubscribeRequest.pendingReplies` may name. `capacity`: the gateway
	// holds as many queued bytes as it can. `refusal-rate`: the request's
	// credential was refused, and the requests its holder has had refused have
	// used their allowance; it answers only a request whose token has already
	// failed verification, so it says what a 401 says, and a client that can
	// renew its token renews it and sends the request again rather than waiting
	// (contract/TRANSPORT-CONTRACT.md § A refused credential).
	Code LimitRefusalValueCode `json:"code"`
}

// EventMetadata Metadata added at persistence time. Part of every
// StoredEvent. Integrity is provided by git at the commit level (when gitSync
// is enabled), not by in-event metadata fields.
type EventMetadata struct {
	// SequenceNumber Monotonic position in the event log (ordering authority)
	SequenceNumber int `json:"sequenceNumber"`
}

// Expected What a person believed they were signing in to: the did and the
// name of the row they clicked, or of the entry they signed in to again.
type Expected struct {
	// Did The did they believed it has.
	Did KbDid `json:"did"`
	// Name The name they believed it has. Absent when they had none.
	Name *string `json:"name,omitempty"`
}

// ExtractedText A successful extraction: the anchored text plus its
// provenance. The 'extracted' member of ExtractionOutcome.
type ExtractedText struct {
	// Text Reading-order text of the whole resource.
	Text string `json:"text"`
	// Items Positioned runs indexing `text`, roughly one per word.
	Items []PdfTextItem `json:"items"`
	// Kind Discriminant — both ExtractionOutcome members carry `kind`,
	// single-valued: the category here, the detail in `method`.
	Kind ExtractedTextKind `json:"kind"`
	// Method How the text was extracted.
	Method ExtractionMethod `json:"method"`
	// PdfClass PDF classification, when the source was a PDF.
	PdfClass *PdfClass `json:"pdfClass,omitempty"`
	// OcrConfidence How well the engine read the pixels, when any of this text
	// came from OCR.
	OcrConfidence *OcrConfidence `json:"ocrConfidence,omitempty"`
	// UnreadPages 1-indexed pages this extraction could not read — present only
	// for partially covered documents (class C).
	UnreadPages *[]int `json:"unreadPages,omitempty"`
}

func (ExtractedText) memberOfAnchoredTextAnswer() {}
func (ExtractedText) memberOfExtractionOutcome()  {}
func (ExtractedText) told() (string, string)      { return "kind", "extracted" }

// MarshalJSON writes v, each list its schema requires that Go holds as nil
// written as the empty list.
func (v ExtractedText) MarshalJSON() ([]byte, error) {
	type written ExtractedText
	v.Items = listOf(v.Items)
	return json.Marshal(written(v))
}

// ExtractedTextKind Discriminant — both ExtractionOutcome members carry
// `kind`, single-valued: the category here, the detail in `method`.
type ExtractedTextKind string

// The values of ExtractedTextKind.
const (
	ExtractedTextKindExtracted ExtractedTextKind = "extracted"
)

// Valid is whether e is one of ExtractedTextKind's values.
func (e ExtractedTextKind) Valid() bool {
	switch e {
	case ExtractedTextKindExtracted:
		return true
	}
	return false
}

// ExtractionDeclined A named decline: extraction ran and yielded nothing, by
// class. A first-class, cacheable outcome — 'we ran and there was nothing'
// costs a full recognition pass to discover.
type ExtractionDeclined struct {
	// Kind Discriminant — both ExtractionOutcome members carry `kind`,
	// single-valued: the category here, the detail in `declined`.
	Kind ExtractionDeclinedKind `json:"kind"`
	// Declined Why extraction yielded nothing, by class.
	Declined ExtractionDeclinedReason `json:"declined"`
}

func (ExtractionDeclined) memberOfAnchoredTextAnswer() {}
func (ExtractionDeclined) memberOfExtractionOutcome()  {}
func (ExtractionDeclined) told() (string, string)      { return "kind", "declined" }

// ExtractionDeclinedKind Discriminant — both ExtractionOutcome members carry
// `kind`, single-valued: the category here, the detail in `declined`.
type ExtractionDeclinedKind string

// The values of ExtractionDeclinedKind.
const (
	ExtractionDeclinedKindDeclined ExtractionDeclinedKind = "declined"
)

// Valid is whether e is one of ExtractionDeclinedKind's values.
func (e ExtractionDeclinedKind) Valid() bool {
	switch e {
	case ExtractionDeclinedKindDeclined:
		return true
	}
	return false
}

// ExtractionDeclinedReason Why extraction yielded nothing, by class.
type ExtractionDeclinedReason string

// The values of ExtractionDeclinedReason.
const (
	ExtractionDeclinedReasonNoTextLayer      ExtractionDeclinedReason = "no-text-layer"
	ExtractionDeclinedReasonEncrypted        ExtractionDeclinedReason = "encrypted"
	ExtractionDeclinedReasonCorrupt          ExtractionDeclinedReason = "corrupt"
	ExtractionDeclinedReasonTooLarge         ExtractionDeclinedReason = "too-large"
	ExtractionDeclinedReasonLanguageNotTaken ExtractionDeclinedReason = "language-not-taken"
)

// Valid is whether e is one of ExtractionDeclinedReason's values.
func (e ExtractionDeclinedReason) Valid() bool {
	switch e {
	case ExtractionDeclinedReasonNoTextLayer, ExtractionDeclinedReasonEncrypted, ExtractionDeclinedReasonCorrupt, ExtractionDeclinedReasonTooLarge, ExtractionDeclinedReasonLanguageNotTaken:
		return true
	}
	return false
}

// ExtractionMethod How a text was read: a PDF's text layer
// (`pdf-text-layer`), a grid written as rows (`table`), a filled form's
// values (`form`), pixels by OCR (`ocr`), or by somebody who wrote it out or
// corrected it, a person or a model (`transcribed`).
type ExtractionMethod string

// The values of ExtractionMethod.
const (
	ExtractionMethodPdfTextLayer ExtractionMethod = "pdf-text-layer"
	ExtractionMethodTable        ExtractionMethod = "table"
	ExtractionMethodForm         ExtractionMethod = "form"
	ExtractionMethodOcr          ExtractionMethod = "ocr"
	ExtractionMethodTranscribed  ExtractionMethod = "transcribed"
)

// Valid is whether e is one of ExtractionMethod's values.
func (e ExtractionMethod) Valid() bool {
	switch e {
	case ExtractionMethodPdfTextLayer, ExtractionMethodTable, ExtractionMethodForm, ExtractionMethodOcr, ExtractionMethodTranscribed:
		return true
	}
	return false
}

// ExtractionOutcome The full outcome of text extraction for one
// representation. Discriminated on `kind`: 'extracted' — the anchored text
// with its provenance; 'declined' — a named decline. ocrConfidence is
// extraction quality for operators, deliberately not anchor confidence.
type ExtractionOutcome struct {
	union[ExtractionOutcomeMember]
}

// ExtractionOutcomeMember is a member of ExtractionOutcome: ExtractedText,
// ExtractionDeclined.
type ExtractionOutcomeMember interface {
	memberOfExtractionOutcome()
}

// Discriminator is the `kind` this value states.
func (u ExtractionOutcome) Discriminator() (string, error) { return u.stated("kind") }

// Member is the member this value is: the one whose schema admits it.
func (u ExtractionOutcome) Member() (any, error) {
	return u.member("ExtractionOutcome", extractionOutcomeMembers)
}

// extractionOutcomeMembers is what each member of ExtractionOutcome admits,
// and how a value of it is read.
var extractionOutcomeMembers = []unionMember{
	{"ExtractedText", readAs[ExtractedText], []signature{{kind: objectKind, required: []string{"text", "items", "kind", "method"}, fixed: []fixedValues{{"kind", []any{"extracted"}}, {"method", []any{"pdf-text-layer", "table", "form", "ocr", "transcribed"}}, {"pdfClass", []any{"A", "B", "C", "D", "E", "F", "G"}}}}}},
	{"ExtractionDeclined", readAs[ExtractionDeclined], []signature{{kind: objectKind, required: []string{"kind", "declined"}, fixed: []fixedValues{{"kind", []any{"declined"}}, {"declined", []any{"no-text-layer", "encrypted", "corrupt", "too-large", "language-not-taken"}}}}}},
}

// FailedJobAppend A `job:failed` to append.
type FailedJobAppend struct {
	Type    FailedJobAppendType `json:"type"`
	Payload JobFailedPayload    `json:"payload"`
}

func (FailedJobAppend) memberOfJobAppendEvent() {}
func (FailedJobAppend) told() (string, string)  { return "type", "job:failed" }

type FailedJobAppendType string

// The values of FailedJobAppendType.
const (
	FailedJobAppendTypeJobFailed FailedJobAppendType = "job:failed"
)

// Valid is whether e is one of FailedJobAppendType's values.
func (e FailedJobAppendType) Valid() bool {
	switch e {
	case FailedJobAppendTypeJobFailed:
		return true
	}
	return false
}

// FailedJobSettleCommand Its holder says that they could not do a job. The
// dispatcher decides whether it is tried again.
type FailedJobSettleCommand struct {
	// UserId The emitter's verified DID, injected by the gateway. Clients do not
	// set this.
	UserId *UserId `json:"_userId,omitempty"`
	// Instrument What the emitter does this with, each thing by its name, when
	// they say: a model, an application, a pen. The knowledge base records it on
	// each event this command appends, beside the emitter's DID, as their own
	// word. Unlike `_userId`, which the gateway sets, nothing checks it.
	Instrument *[]Instrument `json:"instrument,omitempty"`
	JobId      JobId         `json:"jobId"`
	// Attempt The sender's attempt, which this ends.
	Attempt      JobAttempt                    `json:"attempt"`
	Outcome      FailedJobSettleCommandOutcome `json:"outcome"`
	Error        JobError                      `json:"error"`
	FailureClass *FailureClass                 `json:"failureClass,omitempty"`
	// CompletedUnits The units whose annotations are all recorded. A later
	// attempt skips them. The queue adds them to those it has.
	CompletedUnits *[]string `json:"completedUnits,omitempty"`
	// UnitCursors The furthest each unit begun got, keyed by unit, with what it
	// had counted there. A unit named in `completedUnits` is stated here too, by
	// the cursor it ended at. A cursor never says a unit is finished; only
	// `completedUnits` does. The queue keeps the furthest of each unit, so one
	// that is said late moves none backward.
	UnitCursors *map[string]UnitCursor `json:"unitCursors,omitempty"`
}

func (FailedJobSettleCommand) memberOfJobSettleCommand() {}
func (FailedJobSettleCommand) told() (string, string)    { return "outcome", "failed" }

type FailedJobSettleCommandOutcome string

// The values of FailedJobSettleCommandOutcome.
const (
	FailedJobSettleCommandOutcomeFailed FailedJobSettleCommandOutcome = "failed"
)

// Valid is whether e is one of FailedJobSettleCommandOutcome's values.
func (e FailedJobSettleCommandOutcome) Valid() bool {
	switch e {
	case FailedJobSettleCommandOutcomeFailed:
		return true
	}
	return false
}

// FailureClass The class of a job's failure, stated by its holder, where the
// failure is still typed: at the gateway it is already text, and classing a
// failure by its text is what this exists to avoid. Each value is a claim.
// 'transient': nothing about the request was judged (the worker's own bound
// ran out, the provider said not now), so another attempt may succeed.
// 'deterministic': the same request cannot succeed on a second attempt.
// 'withheld': the model's provider had the request and withheld its answer,
// by a refusal or a content filter, and the same request is withheld again;
// nothing broke. A 'deterministic' or a 'withheld' failure is not retried,
// whatever retry budget is left. ABSENT means the failure was not classified,
// which is not the claim 'transient' makes; it is retried as a transient one
// is. Only a failure known to be deterministic or withheld is called so:
// calling a transient failure either one halves reliability, where the
// reverse costs one wasted attempt.
type FailureClass string

// The values of FailureClass.
const (
	FailureClassTransient     FailureClass = "transient"
	FailureClassDeterministic FailureClass = "deterministic"
	FailureClassWithheld      FailureClass = "withheld"
)

// Valid is whether e is one of FailureClass's values.
func (e FailureClass) Valid() bool {
	switch e {
	case FailureClassTransient, FailureClassDeterministic, FailureClassWithheld:
		return true
	}
	return false
}

// Fault The first fault a value has as its schema allows: where it is, and
// why (contract/TRANSPORT-CONTRACT.md § Identity). What a refusal of a frame,
// a payload or an answer names.
type Fault struct {
	// Member The way from the value to its first fault: the names of the members
	// it is within, and its own, joined by dots; empty for the value itself.
	Member string `json:"member"`
	// Reason Why it is at fault.
	Reason FrameRefusalReason `json:"reason"`
}

// FieldFault One fault in a request's params, named where it is.
type FieldFault struct {
	// Field Where in the params the fault is, as a JSON pointer (RFC 6901);
	// empty for the params as a whole.
	Field string `json:"field"`
	// Message What is wrong there.
	Message string `json:"message"`
}

type FileEntry struct {
	Type FileEntryType `json:"type"`
	// Name Entry name (basename)
	Name string `json:"name"`
	// Path Path relative to project root
	Path string `json:"path"`
	// Size File size in bytes
	Size int `json:"size"`
	// Mtime Last modified time (ISO 8601)
	Mtime string `json:"mtime"`
	// Tracked True if this file is a tracked resource in the Knowledge Base
	Tracked bool `json:"tracked"`
	// ResourceId Resource ID (only when tracked is true)
	ResourceId *ResourceId `json:"resourceId,omitempty"`
	// EntityTypes Entity types assigned to this resource (only when tracked is
	// true)
	EntityTypes *[]string `json:"entityTypes,omitempty"`
	// AnnotationCount Number of annotations on this resource (only when tracked
	// is true)
	AnnotationCount *int `json:"annotationCount,omitempty"`
	// Creator DID of the resource's creator — the first of its derived
	// `wasAttributedTo`, the requester as the knowledge base recorded it (only
	// when tracked is true)
	Creator *string `json:"creator,omitempty"`
}

func (FileEntry) memberOfDirectoryEntry() {}
func (FileEntry) told() (string, string)  { return "type", "file" }

type FileEntryType string

// The values of FileEntryType.
const (
	FileEntryTypeFile FileEntryType = "file"
)

// Valid is whether e is one of FileEntryType's values.
func (e FileEntryType) Valid() bool {
	switch e {
	case FileEntryTypeFile:
		return true
	}
	return false
}

// FollowerFollowing How far a follower of the record has followed it, as
// every follower says it at its health port (WEAVER.md § Health, SMELTER.md §
// Health).
type FollowerFollowing struct {
	// Sweep The latest sweep's phase: `pending` before its stream first opens,
	// `running`, `done`, or `due` where the record could not be listed and the
	// sweep is tried again.
	Sweep FollowerFollowingSweep `json:"sweep"`
	// Stopped How many resources' logs a failed taking has stopped until the
	// next sweep.
	Stopped int `json:"stopped"`
	// Refused How many events it refused as recorded since it started.
	Refused int `json:"refused"`
	// StreamDrops How many times its stream has dropped since it started.
	StreamDrops int `json:"streamDrops"`
}

// FollowerFollowingSweep The latest sweep's phase: `pending` before its
// stream first opens, `running`, `done`, or `due` where the record could not
// be listed and the sweep is tried again.
type FollowerFollowingSweep string

// The values of FollowerFollowingSweep.
const (
	FollowerFollowingSweepPending FollowerFollowingSweep = "pending"
	FollowerFollowingSweepRunning FollowerFollowingSweep = "running"
	FollowerFollowingSweepDone    FollowerFollowingSweep = "done"
	FollowerFollowingSweepDue     FollowerFollowingSweep = "due"
)

// Valid is whether e is one of FollowerFollowingSweep's values.
func (e FollowerFollowingSweep) Valid() bool {
	switch e {
	case FollowerFollowingSweepPending, FollowerFollowingSweepRunning, FollowerFollowingSweepDone, FollowerFollowingSweepDue:
		return true
	}
	return false
}

// FragmentSelector W3C Web Annotation FragmentSelector: a part of a PDF,
// named by RFC 3778's parameters `page` and `viewrect`, or of audio or video,
// named by a Media Fragments fragment. A `viewrect` here is measured from the
// page's bottom left corner, and not from the top left as in the RFC
// (contract/W3C-SELECTORS.md). The resource's media type says which of the
// two its value is read as, whether or not `conformsTo` does.
type FragmentSelector struct {
	Type FragmentSelectorType `json:"type"`
	// Value The fragment, without its '#' (e.g., 'page=1&viewrect=100,200,50,30'
	// of a PDF, 't=12.5,17' of audio or video)
	Value string `json:"value"`
	// ConformsTo URI identifying the fragment syntax specification
	ConformsTo *string `json:"conformsTo,omitempty"`
}

func (FragmentSelector) memberOfSelector()      {}
func (FragmentSelector) told() (string, string) { return "type", "FragmentSelector" }

type FragmentSelectorType string

// The values of FragmentSelectorType.
const (
	FragmentSelectorTypeFragmentSelector FragmentSelectorType = "FragmentSelector"
)

// Valid is whether e is one of FragmentSelectorType's values.
func (e FragmentSelectorType) Valid() bool {
	switch e {
	case FragmentSelectorTypeFragmentSelector:
		return true
	}
	return false
}

// FrameAddEntityTypeCommand Bus command to add a new entity type to the KB's
// vocabulary. Carried on the `frame:add-entity-type` channel — Frame is the
// schema-layer flow that owns vocabulary writes.
type FrameAddEntityTypeCommand struct {
	Tag string `json:"tag"`
	// UserId Authenticated user's DID, injected by the /bus/emit gateway.
	// Clients do not set this.
	UserId *UserId `json:"_userId,omitempty"`
	// Instrument What the emitter does this with, each thing by its name, when
	// they say: a model, an application, a pen. The knowledge base records it on
	// each event this command appends, beside the emitter's DID, as their own
	// word. Unlike `_userId`, which the gateway sets, nothing checks it.
	Instrument *[]Instrument `json:"instrument,omitempty"`
}

// FrameAddOk Success reply to a command that adds to the KB's vocabulary,
// matched to the originating command by correlationId.
type FrameAddOk struct {
	Response FrameAddOkResponse `json:"response"`
}

// FrameAddOkResponse What the command did to the KB's vocabulary.
type FrameAddOkResponse struct {
	// Changed Whether the vocabulary changed. False when it had the entity type,
	// or an equal tag schema under the same id: nothing was recorded, and no
	// event follows.
	Changed bool `json:"changed"`
}

// FrameAddTagSchemaCommand Bus command to register a tag schema with the KB's
// runtime registry. Carried on the `frame:add-tag-schema` channel — Frame is
// the schema-layer flow that owns vocabulary writes. Most-recent registration
// of a given `schema.id` wins; the projection reflects the latest content.
// Identical re-registrations are silent; differing content overwrites and
// logs a warning.
type FrameAddTagSchemaCommand struct {
	Schema TagSchema `json:"schema"`
	// UserId Authenticated user's DID, injected by the /bus/emit gateway.
	// Clients do not set this.
	UserId *UserId `json:"_userId,omitempty"`
	// Instrument What the emitter does this with, each thing by its name, when
	// they say: a model, an application, a pen. The knowledge base records it on
	// each event this command appends, beside the emitter's DID, as their own
	// word. Unlike `_userId`, which the gateway sets, nothing checks it.
	Instrument *[]Instrument `json:"instrument,omitempty"`
}

// FrameRefusal A frame refused, given to its readers in its place: by its
// transport, for its first fault as BusFrame, or by its channel's typed read,
// for its payload's first fault as its channel's
// (contract/TRANSPORT-CONTRACT.md § Frames). A transport's own, never on the
// wire.
type FrameRefusal struct {
	// Channel The channel the frame names.
	Channel string `json:"channel"`
	// Member The way from the frame to its first fault; a fault of its payload
	// is within `payload`.
	Member string `json:"member"`
	// Reason Why it is at fault.
	Reason  FrameRefusalReason `json:"reason"`
	Payload any                `json:"payload,omitempty"`
	// Scope The resource whose scope it was delivered on; absent when it names
	// none.
	Scope *ResourceId `json:"scope,omitempty"`
	// CorrelationId The frame's correlation id, when it carries one BusFrame
	// allows: a request awaiting the reply it names is told of the refusal at
	// once.
	CorrelationId *string `json:"correlationId,omitempty"`
}

// FrameRefusalReason Why a reader refused a frame, for its first fault:
// `lacks`, a member it lacks; `malformed`, a member that is not of its shape.
// A reader's rule (definitions/tables/bus/frame_cases.ml).
type FrameRefusalReason string

// The values of FrameRefusalReason.
const (
	FrameRefusalReasonLacks     FrameRefusalReason = "lacks"
	FrameRefusalReasonMalformed FrameRefusalReason = "malformed"
)

// Valid is whether e is one of FrameRefusalReason's values.
func (e FrameRefusalReason) Valid() bool {
	switch e {
	case FrameRefusalReasonLacks, FrameRefusalReasonMalformed:
		return true
	}
	return false
}

// GatewayConfig Everything the gateway reads at boot: nothing in it is
// defaulted by the gateway. The launcher writes it for the gateway it starts
// — from the knowledge base's committed identity and its stack documents —
// and a gateway started any other way is given the same document at the path
// its `--config` flag names (the image passes `/etc/xynolog/gateway.json`).
// Started without `--config`, or with a path that names no file, the gateway
// refuses to start and says which. Secrets are never values here: a field
// that needs one names the environment variable holding it. The gateway's
// other inputs are the environment variables
// definitions/tables/service_environment/variables.ml lists for it, and the
// ones this document names. A document that is not this schema's is refused
// at boot, by its first fault
// (definitions/tables/service_environment/boot_refusals.ml's `invalid`).
type GatewayConfig struct {
	Kb KbIdentity `json:"kb"`
	// Port The port the gateway listens on, on every address the host has: IPv4
	// and IPv6.
	Port int `json:"port"`
	// PublicUrl The URL clients reach this gateway at: the `servers` entry of
	// the OpenAPI document it serves.
	PublicUrl string `json:"publicUrl"`
	// Identity The issuer this knowledge base trusts.
	Identity GatewayConfigIdentity `json:"identity"`
	// Archivist Where the Archivist listens.
	Archivist ServiceAddress `json:"archivist"`
	// Signal The signal plane: `in-process`, one gateway on its own fabric; or
	// `nats`, the fabric every replica on one broker shares, which requires
	// `servers` and a broker with JetStream.
	Signal    GatewayConfigSignal `json:"signal"`
	LogLevel  LogLevel            `json:"logLevel"`
	LogFormat LogFormat           `json:"logFormat"`
	// Capacity What this gateway process can hold, from the memory its
	// deployment gives it. `queuedBytes`: the bytes queued for all its streams
	// together; at it, a new stream is refused with 503 (`AtCapacity`, code
	// `capacity`) until the queues drain — each stream's own bound is
	// `x-xynolog-limits.pendingWriteBytes`. `connections`: the connections it
	// holds open at once; one past it is closed unanswered. The launcher derives
	// both from the memory it gives the gateway's container.
	Capacity GatewayConfigCapacity `json:"capacity"`
}

// GatewayConfigCapacity What this gateway process can hold, from the memory
// its deployment gives it. `queuedBytes`: the bytes queued for all its
// streams together; at it, a new stream is refused with 503 (`AtCapacity`,
// code `capacity`) until the queues drain — each stream's own bound is
// `x-xynolog-limits.pendingWriteBytes`. `connections`: the connections it
// holds open at once; one past it is closed unanswered. The launcher derives
// both from the memory it gives the gateway's container.
type GatewayConfigCapacity struct {
	QueuedBytes int `json:"queuedBytes"`
	Connections int `json:"connections"`
}

// GatewayConfigIdentity The issuer this knowledge base trusts.
type GatewayConfigIdentity struct {
	// Issuer The issuer URL, exactly as tokens carry it in `iss`.
	Issuer string `json:"issuer"`
	// SubjectClaim The claim a person's DID is built from:
	// `did:web:<domain>:users:<its value>`.
	SubjectClaim string `json:"subjectClaim"`
}

// GatewayConfigSignal The signal plane: `in-process`, one gateway on its own
// fabric; or `nats`, the fabric every replica on one broker shares, which
// requires `servers` and a broker with JetStream.
type GatewayConfigSignal struct {
	Type GatewayConfigSignalType `json:"type"`
	// Servers The broker's address (`host:port`, or several, comma-separated).
	// Required for `nats`.
	Servers *string `json:"servers,omitempty"`
	// UserEnv The environment variable holding the broker user, when the broker
	// requires one.
	UserEnv *string `json:"userEnv,omitempty"`
	// PasswordEnv The environment variable holding the broker password, when the
	// broker requires one.
	PasswordEnv *string `json:"passwordEnv,omitempty"`
}

type GatewayConfigSignalType string

// The values of GatewayConfigSignalType.
const (
	GatewayConfigSignalTypeInProcess GatewayConfigSignalType = "in-process"
	GatewayConfigSignalTypeNats      GatewayConfigSignalType = "nats"
)

// Valid is whether e is one of GatewayConfigSignalType's values.
func (e GatewayConfigSignalType) Valid() bool {
	switch e {
	case GatewayConfigSignalTypeInProcess, GatewayConfigSignalTypeNats:
		return true
	}
	return false
}

// GatewayMediaToken definitions/tables/gateway/media_token.ml: what a media
// token is.
type GatewayMediaToken struct {
	// Comment The rule the table states, in prose.
	Comment string `json:"$comment"`
	// Header Its JOSE header, exactly.
	Header GatewayMediaTokenHeader `json:"header"`
	// Claims Its claims beside `iat` and `exp`, each filled as the table says.
	Claims GatewayMediaTokenClaims `json:"claims"`
	// LifetimeSeconds `exp` less `iat`.
	LifetimeSeconds int `json:"lifetimeSeconds"`
}

// GatewayMediaTokenClaims Its claims beside `iat` and `exp`, each filled as
// the table says.
type GatewayMediaTokenClaims struct {
	Purpose  GatewayMediaTokenClaimsPurpose  `json:"purpose"`
	Iss      GatewayMediaTokenClaimsIss      `json:"iss"`
	Sub      GatewayMediaTokenClaimsSub      `json:"sub"`
	Checksum GatewayMediaTokenClaimsChecksum `json:"checksum"`
}

type GatewayMediaTokenClaimsChecksum string

// The values of GatewayMediaTokenClaimsChecksum.
const (
	GatewayMediaTokenClaimsChecksumChecksum GatewayMediaTokenClaimsChecksum = "{checksum}"
)

// Valid is whether e is one of GatewayMediaTokenClaimsChecksum's values.
func (e GatewayMediaTokenClaimsChecksum) Valid() bool {
	switch e {
	case GatewayMediaTokenClaimsChecksumChecksum:
		return true
	}
	return false
}

type GatewayMediaTokenClaimsIss string

// The values of GatewayMediaTokenClaimsIss.
const (
	GatewayMediaTokenClaimsIssDomain GatewayMediaTokenClaimsIss = "{domain}"
)

// Valid is whether e is one of GatewayMediaTokenClaimsIss's values.
func (e GatewayMediaTokenClaimsIss) Valid() bool {
	switch e {
	case GatewayMediaTokenClaimsIssDomain:
		return true
	}
	return false
}

type GatewayMediaTokenClaimsPurpose string

// The values of GatewayMediaTokenClaimsPurpose.
const (
	GatewayMediaTokenClaimsPurposeMedia GatewayMediaTokenClaimsPurpose = "media"
)

// Valid is whether e is one of GatewayMediaTokenClaimsPurpose's values.
func (e GatewayMediaTokenClaimsPurpose) Valid() bool {
	switch e {
	case GatewayMediaTokenClaimsPurposeMedia:
		return true
	}
	return false
}

type GatewayMediaTokenClaimsSub string

// The values of GatewayMediaTokenClaimsSub.
const (
	GatewayMediaTokenClaimsSubResourceId GatewayMediaTokenClaimsSub = "{resourceId}"
)

// Valid is whether e is one of GatewayMediaTokenClaimsSub's values.
func (e GatewayMediaTokenClaimsSub) Valid() bool {
	switch e {
	case GatewayMediaTokenClaimsSubResourceId:
		return true
	}
	return false
}

// GatewayMediaTokenHeader Its JOSE header, exactly.
type GatewayMediaTokenHeader struct {
	Alg GatewayMediaTokenHeaderAlg `json:"alg"`
	Typ GatewayMediaTokenHeaderTyp `json:"typ"`
}

type GatewayMediaTokenHeaderAlg string

// The values of GatewayMediaTokenHeaderAlg.
const (
	GatewayMediaTokenHeaderAlgHS256 GatewayMediaTokenHeaderAlg = "HS256"
)

// Valid is whether e is one of GatewayMediaTokenHeaderAlg's values.
func (e GatewayMediaTokenHeaderAlg) Valid() bool {
	switch e {
	case GatewayMediaTokenHeaderAlgHS256:
		return true
	}
	return false
}

type GatewayMediaTokenHeaderTyp string

// The values of GatewayMediaTokenHeaderTyp.
const (
	GatewayMediaTokenHeaderTypJWT GatewayMediaTokenHeaderTyp = "JWT"
)

// Valid is whether e is one of GatewayMediaTokenHeaderTyp's values.
func (e GatewayMediaTokenHeaderTyp) Valid() bool {
	switch e {
	case GatewayMediaTokenHeaderTypJWT:
		return true
	}
	return false
}

// GatewayMessages definitions/tables/gateway/messages.ml: the words of the
// gateway's own refusals.
type GatewayMessages struct {
	// Comment The rule the table states, in prose.
	Comment string `json:"$comment"`
	// Messages Each refusal the gateway makes itself.
	Messages []GatewayMessagesMessagesItem `json:"messages"`
	// Failures Each failure frame the gateway delivers itself, on the stream of
	// the client whose request it answers.
	Failures []GatewayMessagesFailuresItem `json:"failures"`
	// Challenges The `WWW-Authenticate` of a 401.
	Challenges GatewayMessagesChallenges `json:"challenges"`
}

// MarshalJSON writes v, each list its schema requires that Go holds as nil
// written as the empty list.
func (v GatewayMessages) MarshalJSON() ([]byte, error) {
	type written GatewayMessages
	v.Messages = listOf(v.Messages)
	v.Failures = listOf(v.Failures)
	return json.Marshal(written(v))
}

// GatewayMessagesChallenges The `WWW-Authenticate` of a 401.
type GatewayMessagesChallenges struct {
	// NoCredential For a request that presents no credential. The challenge.
	// `{origin}` is the origin the Unauthorized response names: `http://` and
	// the request's `Host`, or, for a request that names none, the gateway's
	// `publicUrl`.
	NoCredential string `json:"noCredential"`
	// Refused For a request whose credential, a bearer token or a media token,
	// is refused. The challenge. `{origin}` is the origin the Unauthorized
	// response names: `http://` and the request's `Host`, or, for a request that
	// names none, the gateway's `publicUrl`.
	Refused string `json:"refused"`
}

type GatewayMessagesFailuresItem struct {
	// Name The situation's name.
	Name string `json:"name"`
	// Code Its `code`.
	Code string `json:"code"`
	// Situation When the gateway answers it, and what fills each `{name}` of its
	// texts.
	Situation string `json:"situation"`
	// Message Its text. A `{name}` in it is filled with what the row's
	// `situation` names, and nothing else in it varies.
	Message string `json:"message"`
}

type GatewayMessagesMessagesItem struct {
	// Name The situation's name.
	Name   string     `json:"name"`
	Status HttpStatus `json:"status"`
	// Code Its `code`, where it carries one: a LimitRefusal's, or the transport
	// code definitions/tables/errors/codes.ml names for its status.
	Code *string `json:"code,omitempty"`
	// Situation When the gateway answers it, and what fills each `{name}` of its
	// texts.
	Situation string `json:"situation"`
	// Error Its text. A `{name}` in it is filled with what the row's `situation`
	// names, and nothing else in it varies.
	Error string `json:"error"`
	// Hint Its `hint`, where it carries one.
	Hint *string `json:"hint,omitempty"`
}

// GatewayResponseHeaders definitions/tables/gateway/response_headers.ml: the
// headers on every response the gateway sends.
type GatewayResponseHeaders struct {
	// Comment The rule the table states, in prose.
	Comment string `json:"$comment"`
	// Every Each header every response carries, and its value.
	Every []GatewayResponseHeadersEveryItem `json:"every"`
	// RequestId The header that names the request.
	RequestId string `json:"requestId"`
	// Absent Each header no response carries.
	Absent []string `json:"absent"`
	// Preflight How the gateway answers an `OPTIONS` request.
	Preflight GatewayResponseHeadersPreflight `json:"preflight"`
}

// MarshalJSON writes v, each list its schema requires that Go holds as nil
// written as the empty list.
func (v GatewayResponseHeaders) MarshalJSON() ([]byte, error) {
	type written GatewayResponseHeaders
	v.Every = listOf(v.Every)
	v.Absent = listOf(v.Absent)
	return json.Marshal(written(v))
}

type GatewayResponseHeadersEveryItem struct {
	// Name A header's name, as HTTP spells it; a receiver reads it in any case.
	Name string `json:"name"`
	// Value Its value, exactly.
	Value string `json:"value"`
}

// GatewayResponseHeadersPreflight How the gateway answers an `OPTIONS`
// request.
type GatewayResponseHeadersPreflight struct {
	Status HttpStatus `json:"status"`
	// Headers Each header it carries beside those of `every`, and its value.
	Headers []GatewayResponseHeadersPreflightHeadersItem `json:"headers"`
	// Echoes Each header it carries when the request carries the header it
	// echoes, with that header's value.
	Echoes []GatewayResponseHeadersPreflightEchoesItem `json:"echoes"`
	// Vary The value of the `Vary` it carries when it echoes a header: the
	// request headers it echoes.
	Vary string `json:"vary"`
}

// MarshalJSON writes v, each list its schema requires that Go holds as nil
// written as the empty list.
func (v GatewayResponseHeadersPreflight) MarshalJSON() ([]byte, error) {
	type written GatewayResponseHeadersPreflight
	v.Headers = listOf(v.Headers)
	v.Echoes = listOf(v.Echoes)
	return json.Marshal(written(v))
}

type GatewayResponseHeadersPreflightEchoesItem struct {
	// Name A header's name, as HTTP spells it; a receiver reads it in any case.
	Name string `json:"name"`
	// Of The request's header whose value it carries.
	Of string `json:"of"`
}

type GatewayResponseHeadersPreflightHeadersItem struct {
	// Name A header's name, as HTTP spells it; a receiver reads it in any case.
	Name string `json:"name"`
	// Value Its value, exactly.
	Value string `json:"value"`
}

// GatherAnnotationComplete Completion payload emitted on the
// gather:annotation-complete bus channel when annotation context gathering
// finishes.
type GatherAnnotationComplete struct {
	// AnnotationId Branded AnnotationId of the annotation whose context was
	// gathered
	AnnotationId AnnotationId `json:"annotationId"`
	// Response The gathered annotation context (unified GatheredContext,
	// focus.kind:'annotation')
	Response GatheredContext `json:"response"`
}

// GatherAnnotationOptions Optional configuration for an annotation-focus
// gather, which windows text around a mark. Distinct from the resource-focus
// options (depth / maxResources / includeContent / includeSummary), which
// traverse the resource graph.
type GatherAnnotationOptions struct {
	// IncludeSourceContext Whether to include source context in the gathered
	// result
	IncludeSourceContext *bool `json:"includeSourceContext,omitempty"`
	// IncludeTargetContext Whether to include target context in the gathered
	// result
	IncludeTargetContext *bool `json:"includeTargetContext,omitempty"`
	// ContextWindow How much of the text on each side of the annotation to
	// include, counted in Unicode code points
	ContextWindow *int `json:"contextWindow,omitempty"`
}

// GatherAnnotationRequest Request payload sent on the gather:requested bus
// channel to gather context for an annotation.
type GatherAnnotationRequest struct {
	// AnnotationId Branded AnnotationId of the annotation to gather context for
	AnnotationId AnnotationId `json:"annotationId"`
	// ResourceId Branded ResourceId of the resource the annotation belongs to
	ResourceId ResourceId               `json:"resourceId"`
	Options    *GatherAnnotationOptions `json:"options,omitempty"`
}

// GatherFailed The payload of `gather:failed`: a CommandError that names the
// annotation whose context could not be gathered.
type GatherFailed struct {
	// Code Machine-readable failure class, for consumers that must BRANCH on why
	// a command failed rather than log it. Optional and deliberately sparse:
	// absent means 'no class declared', and every existing failure stays that
	// way. An enum rather than a free string so the vocabulary has an owner — an
	// unconstrained code is a mirror with no gate, and adding one should be a
	// deliberate spec change. `message` remains the human-readable text and is
	// unaffected. Members: `peer-unavailable` — the channel this command was
	// sent on has no subscriber, i.e. the service that answers it has not
	// connected yet, or it could not reach or write what it needs for an answer:
	// the record, or its own store. Transient by nature, which is what
	// distinguishes it from a refusal: retrying is the correct response.
	// `not-found` — what this command named is not here: a resource, or an
	// annotation on one, that this knowledge base as the Archivist holds it does
	// not have, or a job the queue has no record of. A verdict, not a symptom,
	// so unlike `peer-unavailable` retrying is pointless. Of
	// `browse:resource-requested` it is never the answer of a view that is
	// missing or behind, so a consumer may act destructively on that one (the
	// SDK deletes a restored tab). Absence is not denial: a future 'exists, but
	// not for you' must travel as its own code, never as this one.
	// `not-registered` — a `job:claim` for a worker that its account has not
	// registered, or no longer. Registering again mends it. `none-pending` — a
	// declined claim, not an error: the queue has no job that the worker takes.
	// Nothing went wrong; the one code a consumer PARKS on, meaning 'nothing to
	// do until a job is announced'. Emitted by `job:claim` only.
	Code *CommandErrorCode `json:"code,omitempty"`
	// Message Human-readable error message
	Message string `json:"message"`
	// Details Optional additional context (stack trace, field name, etc.)
	Details *string `json:"details,omitempty"`
	// AnnotationId The annotation the gather was asked for.
	AnnotationId AnnotationId `json:"annotationId"`
}

// GatherReferencedByRequest Request for a page of the annotations elsewhere,
// and the conversations, that refer to a resource. The Librarian answers from
// the graph.
type GatherReferencedByRequest struct {
	ResourceId ResourceId `json:"resourceId"`
	// Motivation The one motivation the annotations answered have. A
	// conversation has none, so where one is stated annotations alone are
	// answered. Where none is, every annotation and every conversation that
	// refers to the resource is.
	Motivation *Motivation `json:"motivation,omitempty"`
	// Offset How many of what refers to the resource are passed over before the
	// page begins.
	Offset *int `json:"offset,omitempty"`
	// Limit The most entries a page has.
	Limit *int `json:"limit,omitempty"`
}

// GatherReferencedByResult A page of the annotations elsewhere that refer to
// a resource
type GatherReferencedByResult struct {
	Response GetReferencedByResponse `json:"response"`
}

// GatherResourceComplete Completion payload emitted on the
// gather:resource-complete bus channel when resource context gathering
// finishes.
type GatherResourceComplete struct {
	// ResourceId Branded ResourceId of the resource whose context was gathered
	ResourceId ResourceId `json:"resourceId"`
	// Response The gathered resource context (unified GatheredContext,
	// focus.kind:'resource')
	Response GatheredContext `json:"response"`
}

// GatherResourceFailed The payload of `gather:resource-failed`: a
// CommandError that names the resource whose context could not be gathered.
type GatherResourceFailed struct {
	// Code Machine-readable failure class, for consumers that must BRANCH on why
	// a command failed rather than log it. Optional and deliberately sparse:
	// absent means 'no class declared', and every existing failure stays that
	// way. An enum rather than a free string so the vocabulary has an owner — an
	// unconstrained code is a mirror with no gate, and adding one should be a
	// deliberate spec change. `message` remains the human-readable text and is
	// unaffected. Members: `peer-unavailable` — the channel this command was
	// sent on has no subscriber, i.e. the service that answers it has not
	// connected yet, or it could not reach or write what it needs for an answer:
	// the record, or its own store. Transient by nature, which is what
	// distinguishes it from a refusal: retrying is the correct response.
	// `not-found` — what this command named is not here: a resource, or an
	// annotation on one, that this knowledge base as the Archivist holds it does
	// not have, or a job the queue has no record of. A verdict, not a symptom,
	// so unlike `peer-unavailable` retrying is pointless. Of
	// `browse:resource-requested` it is never the answer of a view that is
	// missing or behind, so a consumer may act destructively on that one (the
	// SDK deletes a restored tab). Absence is not denial: a future 'exists, but
	// not for you' must travel as its own code, never as this one.
	// `not-registered` — a `job:claim` for a worker that its account has not
	// registered, or no longer. Registering again mends it. `none-pending` — a
	// declined claim, not an error: the queue has no job that the worker takes.
	// Nothing went wrong; the one code a consumer PARKS on, meaning 'nothing to
	// do until a job is announced'. Emitted by `job:claim` only.
	Code *CommandErrorCode `json:"code,omitempty"`
	// Message Human-readable error message
	Message string `json:"message"`
	// Details Optional additional context (stack trace, field name, etc.)
	Details *string `json:"details,omitempty"`
	// ResourceId The resource the gather was asked for.
	ResourceId ResourceId `json:"resourceId"`
}

// GatherResourceOptions What gathering the context of a resource is told
// beside the resource: GatherResourceRequestOptions, each member of which a
// caller may leave out. definitions/tables/client/surface.ml's
// `gather.resource` cases state what is sent for one left out.
type GatherResourceOptions struct {
	// Depth How many links out from the resource the knowledge graph reaches,
	// nearest first: 1 is what the resource links to and what cites it, and each
	// further link out adds what those link to and what cites them
	Depth *int `json:"depth,omitempty"`
	// MaxResources The most resources the context takes, the resource it is
	// gathered around among them, and the most passages like it
	MaxResources *int `json:"maxResources,omitempty"`
	// IncludeContent Whether to include resource content in the gathered result
	IncludeContent *bool `json:"includeContent,omitempty"`
	// IncludeSummary Whether to include resource summaries in the gathered
	// result
	IncludeSummary *bool `json:"includeSummary,omitempty"`
	// ExcludeEntityTypes Entity types to exclude from the semantic recall built
	// into this context (caller-supplied; e.g. a chat consumer passes
	// ['Question'] so prior questions never ground answer generation). Optional;
	// default none.
	ExcludeEntityTypes *[]string `json:"excludeEntityTypes,omitempty"`
}

// GatherResourceRequest Request payload sent on the gather:resource-requested
// bus channel to gather context for a resource.
type GatherResourceRequest struct {
	// ResourceId Branded ResourceId of the resource to gather context for
	ResourceId ResourceId                   `json:"resourceId"`
	Options    GatherResourceRequestOptions `json:"options"`
}

// GatherResourceRequestOptions Gathering configuration
type GatherResourceRequestOptions struct {
	// Depth How many links out from the resource the knowledge graph reaches,
	// nearest first: 1 is what the resource links to and what cites it, and each
	// further link out adds what those link to and what cites them
	Depth int `json:"depth"`
	// MaxResources The most resources the context takes, the resource it is
	// gathered around among them, and the most passages like it
	MaxResources int `json:"maxResources"`
	// IncludeContent Whether to include resource content in the gathered result
	IncludeContent bool `json:"includeContent"`
	// IncludeSummary Whether to include resource summaries in the gathered
	// result
	IncludeSummary bool `json:"includeSummary"`
	// ExcludeEntityTypes Entity types to exclude from the semantic recall built
	// into this context (caller-supplied; e.g. a chat consumer passes
	// ['Question'] so prior questions never ground answer generation). Optional;
	// default none.
	ExcludeEntityTypes *[]string `json:"excludeEntityTypes,omitempty"`
}

// GatherSummaryRequest Request to generate an AI summary of an annotation
type GatherSummaryRequest struct {
	AnnotationId AnnotationId `json:"annotationId"`
	ResourceId   ResourceId   `json:"resourceId"`
}

// GatheredContext Context gathered for a gather.* call — consumed by yield.*
// (generation) and the matcher. A shared base (graph, semanticContext,
// metadata, inferredRelationshipSummary) plus a discriminated `focus` that
// names the anchor: an annotation or a whole resource.
type GatheredContext struct {
	// Focus The gather anchor. Discriminated on `kind`.
	Focus GatheredContextFocus `json:"focus"`
	// Graph Knowledge graph backbone — resources AND annotations as typed nodes.
	// The flattened views (connections, citedBy, siblings) are derived from
	// this.
	Graph KnowledgeGraph `json:"graph"`
	// SemanticContext Semantically similar passages from across the knowledge
	// base, found via vector search
	SemanticContext *GatheredContextSemanticContext `json:"semanticContext,omitempty"`
	// Metadata Context metadata about the focal anchor and its source
	Metadata GatheredContextMetadata `json:"metadata"`
	// InferredRelationshipSummary LLM-generated summary of the focal anchor's
	// relationships in the knowledge graph
	InferredRelationshipSummary *string `json:"inferredRelationshipSummary,omitempty"`
}

// GatheredContextFocus The gather anchor. Discriminated on `kind`.
type GatheredContextFocus struct {
	union[GatheredContextFocusMember]
}

// GatheredContextFocusMember is a member of GatheredContextFocus:
// GatheredContextFocusAnnotation, GatheredContextFocusResource.
type GatheredContextFocusMember interface {
	memberOfGatheredContextFocus()
}

// Member is the member this value is: the one whose schema admits it.
func (u GatheredContextFocus) Member() (any, error) {
	return u.member("GatheredContextFocus", gatheredContextFocusMembers)
}

// gatheredContextFocusMembers is what each member of GatheredContextFocus
// admits, and how a value of it is read.
var gatheredContextFocusMembers = []unionMember{
	{"GatheredContextFocusAnnotation", readAs[GatheredContextFocusAnnotation], []signature{{kind: objectKind, required: []string{"kind", "annotation", "sourceResource"}, fixed: []fixedValues{{"kind", []any{"annotation"}}}}}},
	{"GatheredContextFocusResource", readAs[GatheredContextFocusResource], []signature{{kind: objectKind, required: []string{"kind", "resource"}, fixed: []fixedValues{{"kind", []any{"resource"}}}}}},
}

// GatheredContextFocusAnnotation Annotation-anchored focus.
type GatheredContextFocusAnnotation struct {
	Kind GatheredContextFocusAnnotationKind `json:"kind"`
	// Annotation The annotation this context was gathered for
	Annotation Annotation `json:"annotation"`
	// SourceResource The resource containing the annotation
	SourceResource ResourceDescriptor `json:"sourceResource"`
	// Selected Text context around the annotation target
	Selected *GatheredContextFocusAnnotationSelected `json:"selected,omitempty"`
	// UserHint User-provided hint to supplement or replace the selected text for
	// search and generation
	UserHint *string `json:"userHint,omitempty"`
	// TargetResource The resource the annotation links to, if it is a resolved
	// reference. Dormant capability — produced/exposed but not yet consumed.
	TargetResource *ResourceDescriptor `json:"targetResource,omitempty"`
	// TargetContext Context about the annotation's link target. Dormant —
	// produced/exposed but not yet consumed.
	TargetContext *GatheredContextFocusAnnotationTargetContext `json:"targetContext,omitempty"`
}

func (GatheredContextFocusAnnotation) memberOfGatheredContextFocus() {}

type GatheredContextFocusAnnotationKind string

// The values of GatheredContextFocusAnnotationKind.
const (
	GatheredContextFocusAnnotationKindAnnotation GatheredContextFocusAnnotationKind = "annotation"
)

// Valid is whether e is one of GatheredContextFocusAnnotationKind's values.
func (e GatheredContextFocusAnnotationKind) Valid() bool {
	switch e {
	case GatheredContextFocusAnnotationKindAnnotation:
		return true
	}
	return false
}

// GatheredContextFocusAnnotationSelected Text context around the annotation
// target
type GatheredContextFocusAnnotationSelected struct {
	// Before Text appearing before the selected passage
	Before *string `json:"before,omitempty"`
	// Text The selected text passage (the annotation target)
	Text string `json:"text"`
	// After Text appearing after the selected passage
	After *string `json:"after,omitempty"`
}

// GatheredContextFocusAnnotationTargetContext Context about the annotation's
// link target. Dormant — produced/exposed but not yet consumed.
type GatheredContextFocusAnnotationTargetContext struct {
	Content string  `json:"content"`
	Summary *string `json:"summary,omitempty"`
}

// GatheredContextFocusResource Whole-resource focus.
type GatheredContextFocusResource struct {
	Kind GatheredContextFocusResourceKind `json:"kind"`
	// Resource The resource this context was gathered for
	Resource            ResourceDescriptor `json:"resource"`
	Summary             *string            `json:"summary,omitempty"`
	SuggestedReferences *[]string          `json:"suggestedReferences,omitempty"`
	// Content Resource content (included when requested)
	Content *GatheredContextFocusResourceContent `json:"content,omitempty"`
}

func (GatheredContextFocusResource) memberOfGatheredContextFocus() {}

// GatheredContextFocusResourceContent Resource content (included when
// requested)
type GatheredContextFocusResourceContent struct {
	// Main Content of the focal resource
	Main *string `json:"main,omitempty"`
	// Related Map of related resource IDs to their content
	Related *map[string]string `json:"related,omitempty"`
}

type GatheredContextFocusResourceKind string

// The values of GatheredContextFocusResourceKind.
const (
	GatheredContextFocusResourceKindResource GatheredContextFocusResourceKind = "resource"
)

// Valid is whether e is one of GatheredContextFocusResourceKind's values.
func (e GatheredContextFocusResourceKind) Valid() bool {
	switch e {
	case GatheredContextFocusResourceKindResource:
		return true
	}
	return false
}

// GatheredContextMetadata Context metadata about the focal anchor and its
// source
type GatheredContextMetadata struct {
	// ResourceType Type of source resource (e.g., 'document', 'image', 'video')
	ResourceType *string `json:"resourceType,omitempty"`
	// Language BCP 47 language tag of source content
	Language *string `json:"language,omitempty"`
	// EntityTypes Entity types associated with the focal anchor
	EntityTypes *[]string `json:"entityTypes,omitempty"`
	// EntityTypeFrequencies How many of the knowledge base's resources carry
	// each of `entityTypes` (for IDF-like weighting): one no resource carries is
	// not named. A KB-wide statistic, not a neighborhood property — kept here
	// rather than on the graph.
	EntityTypeFrequencies *map[string]int `json:"entityTypeFrequencies,omitempty"`
}

// GatheredContextSemanticContext Semantically similar passages from across
// the knowledge base, found via vector search
type GatheredContextSemanticContext struct {
	// Similar Passages ranked by cosine similarity to the focal text
	Similar []SemanticMatch `json:"similar"`
	// ExcludedEntityTypes Entity types excluded from this recall — a record of
	// how `similar` was filtered (e.g. ['Question'] so answer-generation never
	// surfaces prior questions). Absent when no exclusion was applied.
	ExcludedEntityTypes *[]string `json:"excludedEntityTypes,omitempty"`
}

// MarshalJSON writes v, each list its schema requires that Go holds as nil
// written as the empty list.
func (v GatheredContextSemanticContext) MarshalJSON() ([]byte, error) {
	type written GatheredContextSemanticContext
	v.Similar = listOf(v.Similar)
	return json.Marshal(written(v))
}

// GenerationJobParams The parameters of a `yield` job that yields a resource:
// what it is asked to make (GenerationJobRequest) and the gathered context it
// is made from. The job's resource is derived from `context.focus` by the
// dispatcher (resource focus → focus.resource; annotation focus →
// focus.sourceResource, with the worker binding to focus.annotation), and the
// dispatcher refuses a parameter this schema does not name.
type GenerationJobParams struct {
	// Yields What the job yields: a resource. A job that yields a resource's
	// anchored text takes other parameters.
	Yields GenerationJobRequestYields `json:"yields"`
	// Title What the resource it makes is called. Not empty, and at most 1024
	// code points.
	Title string `json:"title"`
	// StorageUri Storage URI for the generated resource's content —
	// AUTHORITATIVE: the worker writes exactly here and never derives a location
	// from the title. Not empty, and there is no fallback: the gateway refuses a
	// `job:create` whose storageUri is. No part of its path begins with a `.`,
	// unless it is `.` alone. No other file is there, and no resource holds one
	// there, by whatever name of the place, though the file be gone. The
	// Archivist refuses the content otherwise, once it is made.
	StorageUri string `json:"storageUri"`
	// Prompt Refining instruction, composed with `task` (task = what, prompt =
	// how).
	Prompt *string `json:"prompt,omitempty"`
	// EntityTypes Entity-type tags to stamp on the synthesized resource. Used
	// both as a prompt bias for the generation worker and as the `entityTypes`
	// set on the resulting resource.
	EntityTypes *[]string `json:"entityTypes,omitempty"`
	// Language Annotation/resource body locale — language the generated resource
	// is written in (typically the user's UI locale). BCP-47.
	Language *string `json:"language,omitempty"`
	// SourceLanguage Source-resource locale — language of the resource being
	// referenced, used in the prompt so the LLM understands embedded
	// source-context snippets when source ≠ target language. BCP-47.
	SourceLanguage *string `json:"sourceLanguage,omitempty"`
	// Temperature Sampling temperature for the generation, sent where the
	// engine's provider takes one (WORKER-SERVICE.md Y2). An Anthropic engine
	// sends none, whatever the job says (D20).
	Temperature *float64 `json:"temperature,omitempty"`
	// MaxTokens Output token budget forwarded to the model. Length never
	// determines structure.
	MaxTokens *int `json:"maxTokens,omitempty"`
	// OutputMediaType Requested media type of the generated resource's content.
	// Default `text/markdown` at the worker, which validates it against its
	// supported output set and FAILS the job for anything it can't write — not a
	// silent fallback.
	OutputMediaType *SupportedMediaType `json:"outputMediaType,omitempty"`
	// Task What the model is asked to produce — the prompt's framing verb. The
	// examples are the values the worker has tested framings for, the `tasks` of
	// definitions/tables/worker/generation_choices.ml; any other string is used
	// VERBATIM as the framing instruction (loud degrade: the worker warns, never
	// silently falls back). Unset ⇒ 'resource'.
	Task *string `json:"task,omitempty"`
	// Structure How the output is internally segmented — shape for text-bearing
	// media, subordinate to `outputMediaType` (never its peer). The examples are
	// the values the worker has directives of its own for, the `structures` of
	// definitions/tables/worker/generation_choices.ml; any other string becomes
	// a freeform "organize as: …" directive (loud degrade). Unset ⇒ NO structure
	// directive at all — the task framing and the model determine shape.
	Structure *string `json:"structure,omitempty"`
	// Cite Ask the model to cite its sources, by the ids the gathered context
	// labels its passages with. The model wraps the words a source supports as
	// `[[<id>: <claim>]]`, the ids of several sources separated by commas; a
	// bare `[[<id>]]` is replaced by the source's name. The worker checks every
	// id against the gathered context (an id it did not show is dropped, with a
	// warning), takes every token out of the stored content, and mints a W3C
	// linking annotation on the new resource over exactly the words each token
	// cites.
	Cite *bool `json:"cite,omitempty"`
	// Context The gathered context that grounds the generation. Its `focus`
	// names the anchor: the DISPATCHER derives the job's resourceId from it
	// (resource focus → focus.resource; annotation focus → focus.sourceResource,
	// with the worker auto-binding to focus.annotation) and REJECTS a
	// caller-supplied id — the context is authoritative. Under `cite`, the ids
	// its embedding carries are the only valid citation targets.
	Context GatheredContext `json:"context"`
}

func (GenerationJobParams) memberOfYieldJobParams() {}
func (GenerationJobParams) told() (string, string)  { return "yields", "resource" }

// GenerationJobRequest What a `yield` job that yields a resource is asked to
// make: every parameter of GenerationJobParams but its `context`, the input
// the resource is made from. It is what everybody is told of the job.
type GenerationJobRequest struct {
	// Yields What the job yields: a resource. A job that yields a resource's
	// anchored text takes other parameters.
	Yields GenerationJobRequestYields `json:"yields"`
	// Title What the resource it makes is called. Not empty, and at most 1024
	// code points.
	Title string `json:"title"`
	// StorageUri Storage URI for the generated resource's content —
	// AUTHORITATIVE: the worker writes exactly here and never derives a location
	// from the title. Not empty, and there is no fallback: the gateway refuses a
	// `job:create` whose storageUri is. No part of its path begins with a `.`,
	// unless it is `.` alone. No other file is there, and no resource holds one
	// there, by whatever name of the place, though the file be gone. The
	// Archivist refuses the content otherwise, once it is made.
	StorageUri string `json:"storageUri"`
	// Prompt Refining instruction, composed with `task` (task = what, prompt =
	// how).
	Prompt *string `json:"prompt,omitempty"`
	// EntityTypes Entity-type tags to stamp on the synthesized resource. Used
	// both as a prompt bias for the generation worker and as the `entityTypes`
	// set on the resulting resource.
	EntityTypes *[]string `json:"entityTypes,omitempty"`
	// Language Annotation/resource body locale — language the generated resource
	// is written in (typically the user's UI locale). BCP-47.
	Language *string `json:"language,omitempty"`
	// SourceLanguage Source-resource locale — language of the resource being
	// referenced, used in the prompt so the LLM understands embedded
	// source-context snippets when source ≠ target language. BCP-47.
	SourceLanguage *string `json:"sourceLanguage,omitempty"`
	// Temperature Sampling temperature for the generation, sent where the
	// engine's provider takes one (WORKER-SERVICE.md Y2). An Anthropic engine
	// sends none, whatever the job says (D20).
	Temperature *float64 `json:"temperature,omitempty"`
	// MaxTokens Output token budget forwarded to the model. Length never
	// determines structure.
	MaxTokens *int `json:"maxTokens,omitempty"`
	// OutputMediaType Requested media type of the generated resource's content.
	// Default `text/markdown` at the worker, which validates it against its
	// supported output set and FAILS the job for anything it can't write — not a
	// silent fallback.
	OutputMediaType *SupportedMediaType `json:"outputMediaType,omitempty"`
	// Task What the model is asked to produce — the prompt's framing verb. The
	// examples are the values the worker has tested framings for, the `tasks` of
	// definitions/tables/worker/generation_choices.ml; any other string is used
	// VERBATIM as the framing instruction (loud degrade: the worker warns, never
	// silently falls back). Unset ⇒ 'resource'.
	Task *string `json:"task,omitempty"`
	// Structure How the output is internally segmented — shape for text-bearing
	// media, subordinate to `outputMediaType` (never its peer). The examples are
	// the values the worker has directives of its own for, the `structures` of
	// definitions/tables/worker/generation_choices.ml; any other string becomes
	// a freeform "organize as: …" directive (loud degrade). Unset ⇒ NO structure
	// directive at all — the task framing and the model determine shape.
	Structure *string `json:"structure,omitempty"`
	// Cite Ask the model to cite its sources, by the ids the gathered context
	// labels its passages with. The model wraps the words a source supports as
	// `[[<id>: <claim>]]`, the ids of several sources separated by commas; a
	// bare `[[<id>]]` is replaced by the source's name. The worker checks every
	// id against the gathered context (an id it did not show is dropped, with a
	// warning), takes every token out of the stored content, and mints a W3C
	// linking annotation on the new resource over exactly the words each token
	// cites.
	Cite *bool `json:"cite,omitempty"`
}

func (GenerationJobRequest) memberOfYieldJobRequest() {}
func (GenerationJobRequest) told() (string, string)   { return "yields", "resource" }

// GenerationJobRequestYields What the job yields: a resource. A job that
// yields a resource's anchored text takes other parameters.
type GenerationJobRequestYields string

// The values of GenerationJobRequestYields.
const (
	GenerationJobRequestYieldsResource GenerationJobRequestYields = "resource"
)

// Valid is whether e is one of GenerationJobRequestYields's values.
func (e GenerationJobRequestYields) Valid() bool {
	switch e {
	case GenerationJobRequestYieldsResource:
		return true
	}
	return false
}

type GetAnnotationHistoryResponse struct {
	Events       []AttributedEvent `json:"events"`
	Total        int               `json:"total"`
	AnnotationId AnnotationId      `json:"annotationId"`
	ResourceId   ResourceId        `json:"resourceId"`
}

// MarshalJSON writes v, each list its schema requires that Go holds as nil
// written as the empty list.
func (v GetAnnotationHistoryResponse) MarshalJSON() ([]byte, error) {
	type written GetAnnotationHistoryResponse
	v.Events = listOf(v.Events)
	return json.Marshal(written(v))
}

type GetAnnotationResponse struct {
	Annotation       Annotation          `json:"annotation"`
	Resource         *ResourceDescriptor `json:"resource"`
	ResolvedResource *ResourceDescriptor `json:"resolvedResource"`
}

type GetAnnotationsResponse struct {
	Annotations []Annotation `json:"annotations"`
	// Total Total number of annotations
	Total int `json:"total"`
	// Motivation Motivation filter applied (if any)
	Motivation *Motivation `json:"motivation,omitempty"`
}

// MarshalJSON writes v, each list its schema requires that Go holds as nil
// written as the empty list.
func (v GetAnnotationsResponse) MarshalJSON() ([]byte, error) {
	type written GetAnnotationsResponse
	v.Annotations = listOf(v.Annotations)
	return json.Marshal(written(v))
}

type GetEntityTypesResponse struct {
	EntityTypes []string `json:"entityTypes"`
}

// MarshalJSON writes v, each list its schema requires that Go holds as nil
// written as the empty list.
func (v GetEntityTypesResponse) MarshalJSON() ([]byte, error) {
	type written GetEntityTypesResponse
	v.EntityTypes = listOf(v.EntityTypes)
	return json.Marshal(written(v))
}

type GetEventsResponse struct {
	Events     []AttributedEvent `json:"events"`
	Total      int               `json:"total"`
	ResourceId ResourceId        `json:"resourceId"`
}

// MarshalJSON writes v, each list its schema requires that Go holds as nil
// written as the empty list.
func (v GetEventsResponse) MarshalJSON() ([]byte, error) {
	type written GetEventsResponse
	v.Events = listOf(v.Events)
	return json.Marshal(written(v))
}

// GetReferencedByResponse One page of the annotations elsewhere, and the
// conversations, that refer to a resource.
type GetReferencedByResponse struct {
	ReferencedBy []IncomingReference `json:"referencedBy"`
	// Total How many annotations and conversations refer to the resource in all,
	// or annotations alone, of the motivation the request states, where it
	// states one, and not only on this page.
	Total int `json:"total"`
	// Offset How many of what refers to the resource were passed over before
	// this page, as the request stated.
	Offset int `json:"offset"`
	// Limit The limit the page was made with.
	Limit int `json:"limit"`
}

// MarshalJSON writes v, each list its schema requires that Go holds as nil
// written as the empty list.
func (v GetReferencedByResponse) MarshalJSON() ([]byte, error) {
	type written GetReferencedByResponse
	v.ReferencedBy = listOf(v.ReferencedBy)
	return json.Marshal(written(v))
}

type GetResourceByTokenResponse struct {
	SourceResource ResourceDescriptor `json:"sourceResource"`
	// ExpiresAt ISO 8601 timestamp when token expires
	ExpiresAt string `json:"expiresAt"`
}

// GetResourceResponse A resource's description, in JSON-LD: its descriptor,
// which lists its representations, and all its annotations.
type GetResourceResponse struct {
	Resource ResourceDescriptor `json:"resource"`
	// Annotations All annotations for the resource (highlights, references,
	// assessments, etc.)
	Annotations []Annotation `json:"annotations"`
}

// MarshalJSON writes v, each list its schema requires that Go holds as nil
// written as the empty list.
func (v GetResourceResponse) MarshalJSON() ([]byte, error) {
	type written GetResourceResponse
	v.Annotations = listOf(v.Annotations)
	return json.Marshal(written(v))
}

type GetTagSchemasResponse struct {
	TagSchemas []TagSchema `json:"tagSchemas"`
}

// MarshalJSON writes v, each list its schema requires that Go holds as nil
// written as the empty list.
func (v GetTagSchemasResponse) MarshalJSON() ([]byte, error) {
	type written GetTagSchemasResponse
	v.TagSchemas = listOf(v.TagSchemas)
	return json.Marshal(written(v))
}

// GivenTextKind Which text a model is given beside a conversation: its
// `instructions`, or its `tool-definitions`. Each is what the text's resource
// was made as.
type GivenTextKind string

// The values of GivenTextKind.
const (
	GivenTextKindInstructions    GivenTextKind = "instructions"
	GivenTextKindToolDefinitions GivenTextKind = "tool-definitions"
)

// Valid is whether e is one of GivenTextKind's values.
func (e GivenTextKind) Valid() bool {
	switch e {
	case GivenTextKindInstructions, GivenTextKindToolDefinitions:
		return true
	}
	return false
}

// GivenTextUpload The multipart upload of a text a model is given beside a
// conversation: its instructions, or the definitions of its tools. A client
// sends it to the gateway's `POST /given-texts`, which forwards it untouched
// to the Archivist's route of the same path. The same text is one resource,
// whoever sends it and for whichever conversation, so an upload says nothing
// else of it.
type GivenTextUpload struct {
	MadeAs GivenTextKind `json:"madeAs"`
	// File The text, in UTF-8. Tool definitions are JSON, spelled in any way:
	// the knowledge base keeps them as canonical JSON, so that the same tools
	// are the same text.
	File Binary `json:"file"`
}

// GraphAnnotationNode An annotation's graph presence. The node IS the
// annotation as the graph holds it, so the W3C object is required: its
// target's selectors are there, which is what lets a client place context
// annotations without a second fetch, and a link in its body is without the
// passage it names, which `browse:annotation-requested` gives. Citations ride
// here too: an inbound reference is its linking annotation, anchored by an
// `annotation-of` edge to the resource it lives on and a `cites` edge to the
// focal resource.
type GraphAnnotationNode struct {
	// Id The AnnotationId — the same value as annotation.id
	Id   AnnotationId            `json:"id"`
	Type GraphAnnotationNodeType `json:"type"`
	// Label The annotation's motivation, as a display label
	Label string `json:"label"`
	// EntityTypes Entity types carried by the annotation
	EntityTypes *[]string       `json:"entityTypes,omitempty"`
	Annotation  Annotation      `json:"annotation"`
	Metadata    *map[string]any `json:"metadata,omitempty"`
}

func (GraphAnnotationNode) memberOfKnowledgeGraphNodesItem() {}
func (GraphAnnotationNode) told() (string, string)           { return "type", "annotation" }

type GraphAnnotationNodeType string

// The values of GraphAnnotationNodeType.
const (
	GraphAnnotationNodeTypeAnnotation GraphAnnotationNodeType = "annotation"
)

// Valid is whether e is one of GraphAnnotationNodeType's values.
func (e GraphAnnotationNodeType) Valid() bool {
	switch e {
	case GraphAnnotationNodeTypeAnnotation:
		return true
	}
	return false
}

// GraphCiter A resource an annotation on which cites a knowledge graph's main
// resource.
type GraphCiter struct {
	ResourceId ResourceId `json:"resourceId"`
	// ResourceName Its node's label, or its id where the graph has no node for
	// it.
	ResourceName string `json:"resourceName"`
}

// GraphConfig The graph database a service writes or reads, and what that
// kind of database needs to be reached: one of the kinds `xynolog-graph` has
// a store for, told apart by `type`. A secret is never a value here: a
// database's password is named by the environment variable that holds it.
type GraphConfig struct {
	union[GraphConfigMember]
}

// GraphConfigMember is a member of GraphConfig: Neo4jGraphConfig,
// JanusGraphConfig, MemoryGraphConfig.
type GraphConfigMember interface {
	memberOfGraphConfig()
}

// Discriminator is the `type` this value states.
func (u GraphConfig) Discriminator() (string, error) { return u.stated("type") }

// Member is the member this value is: the one whose schema admits it.
func (u GraphConfig) Member() (any, error) { return u.member("GraphConfig", graphConfigMembers) }

// graphConfigMembers is what each member of GraphConfig admits, and how a
// value of it is read.
var graphConfigMembers = []unionMember{
	{"Neo4jGraphConfig", readAs[Neo4jGraphConfig], []signature{{kind: objectKind, required: []string{"type", "uri", "username", "passwordEnv", "database"}, allowed: []string{"type", "uri", "username", "passwordEnv", "database"}, fixed: []fixedValues{{"type", []any{"neo4j"}}}}}},
	{"JanusGraphConfig", readAs[JanusGraphConfig], []signature{{kind: objectKind, required: []string{"type", "host", "port"}, allowed: []string{"type", "host", "port"}, fixed: []fixedValues{{"type", []any{"janusgraph"}}}}}},
	{"MemoryGraphConfig", readAs[MemoryGraphConfig], []signature{{kind: objectKind, required: []string{"type"}, allowed: []string{"type"}, fixed: []fixedValues{{"type", []any{"memory"}}}}}},
}

// GraphConnection An edge out of a knowledge graph's main resource that is no
// citation, and the node at its other end.
type GraphConnection struct {
	ResourceId ResourceId `json:"resourceId"`
	// ResourceName The name of the edge's target: its node's label, or its id
	// where the graph has no node for it.
	ResourceName string `json:"resourceName"`
	// EntityTypes The entity types of the target's node, none where it has no
	// node or its node states none.
	EntityTypes []string `json:"entityTypes"`
	// Bidirectional The edge's flag, false where it states none.
	Bidirectional bool `json:"bidirectional"`
}

// MarshalJSON writes v, each list its schema requires that Go holds as nil
// written as the empty list.
func (v GraphConnection) MarshalJSON() ([]byte, error) {
	type written GraphConnection
	v.EntityTypes = listOf(v.EntityTypes)
	return json.Marshal(written(v))
}

// GraphResourceNode A resource's presence in the gathered knowledge graph.
type GraphResourceNode struct {
	// Id The resource's ResourceId
	Id   ResourceId            `json:"id"`
	Type GraphResourceNodeType `json:"type"`
	// Label The resource's display name — its raw id when the resource's view
	// was missing at build time
	Label string `json:"label"`
	// EntityTypes Entity types on the resource
	EntityTypes *[]string       `json:"entityTypes,omitempty"`
	Metadata    *map[string]any `json:"metadata,omitempty"`
}

func (GraphResourceNode) memberOfKnowledgeGraphNodesItem() {}
func (GraphResourceNode) told() (string, string)           { return "type", "resource" }

type GraphResourceNodeType string

// The values of GraphResourceNodeType.
const (
	GraphResourceNodeTypeResource GraphResourceNodeType = "resource"
)

// Valid is whether e is one of GraphResourceNodeType's values.
func (e GraphResourceNodeType) Valid() bool {
	switch e {
	case GraphResourceNodeTypeResource:
		return true
	}
	return false
}

// GraphSchema definitions/tables/graph/schema.ml: the shape of the graph a
// store keeps, as a reader of the store finds it.
type GraphSchema struct {
	// Comment The rule the table states, in prose.
	Comment string `json:"$comment"`
	// Nodes Each kind of node the graph holds.
	Nodes GraphSchemaNodes `json:"nodes"`
	// Relationships Each kind of relationship the graph holds.
	Relationships GraphSchemaRelationships `json:"relationships"`
	// Stub What a relationship goes to and the graph has not been given yet: a
	// node of its kind that holds its key and the marker, `true`, and nothing
	// else. A node without the marker is no stub.
	Stub GraphSchemaStub `json:"stub"`
}

// GraphSchemaNodes Each kind of node the graph holds.
type GraphSchemaNodes struct {
	// Resource A kind of node: its label, the codec row it holds, the property
	// it is one of its kind by, and the properties a reader finds one by.
	Resource GraphSchemaNodesResource `json:"resource"`
	// Annotation A kind of node: its label, the codec row it holds, the property
	// it is one of its kind by, and the properties a reader finds one by.
	Annotation GraphSchemaNodesResource `json:"annotation"`
	// EntityType A kind of node: its label, the codec row it holds, the property
	// it is one of its kind by, and the properties a reader finds one by.
	EntityType GraphSchemaNodesResource `json:"entityType"`
	// Conversation A kind of node: its label, the codec row it holds, the
	// property it is one of its kind by, and the properties a reader finds one
	// by.
	Conversation GraphSchemaNodesResource `json:"conversation"`
	// Turn A kind of node: its label, the codec row it holds, the property it is
	// one of its kind by, and the properties a reader finds one by.
	Turn GraphSchemaNodesResource `json:"turn"`
}

// GraphSchemaNodesResource A kind of node: its label, the codec row it holds,
// the property it is one of its kind by, and the properties a reader finds
// one by.
type GraphSchemaNodesResource struct {
	// Label Its label.
	Label string `json:"label"`
	// Row The part of definitions/tables/graph/codec_cases.ml whose `properties`
	// and `json` are the node's properties. A node without one holds its key
	// alone.
	Row *string `json:"row,omitempty"`
	// Key The property no two nodes of its kind share.
	Key string `json:"key"`
	// Lookups The properties other than its key that a reader finds a node of
	// its kind by.
	Lookups []string `json:"lookups"`
}

// MarshalJSON writes v, each list its schema requires that Go holds as nil
// written as the empty list.
func (v GraphSchemaNodesResource) MarshalJSON() ([]byte, error) {
	type written GraphSchemaNodesResource
	v.Lookups = listOf(v.Lookups)
	return json.Marshal(written(v))
}

// GraphSchemaRelationships Each kind of relationship the graph holds.
type GraphSchemaRelationships struct {
	// BelongsTo A kind of relationship: its type, the kind of node it goes from
	// and the kind it goes to, and what it says.
	BelongsTo GraphSchemaRelationshipsBelongsTo `json:"belongsTo"`
	// References A kind of relationship: its type, the kind of node it goes from
	// and the kind it goes to, and what it says.
	References GraphSchemaRelationshipsBelongsTo `json:"references"`
	// TaggedAs A kind of relationship: its type, the kind of node it goes from
	// and the kind it goes to, and what it says.
	TaggedAs GraphSchemaRelationshipsBelongsTo `json:"taggedAs"`
	// PartOf A kind of relationship: its type, the kind of node it goes from and
	// the kind it goes to, and what it says.
	PartOf GraphSchemaRelationshipsBelongsTo `json:"partOf"`
	// ComesAfter A kind of relationship: its type, the kind of node it goes from
	// and the kind it goes to, and what it says.
	ComesAfter GraphSchemaRelationshipsBelongsTo `json:"comesAfter"`
	// HasMessage A kind of relationship: its type, the kind of node it goes from
	// and the kind it goes to, and what it says.
	HasMessage GraphSchemaRelationshipsBelongsTo `json:"hasMessage"`
	// WasGiven A kind of relationship: its type, the kind of node it goes from
	// and the kind it goes to, and what it says.
	WasGiven GraphSchemaRelationshipsBelongsTo `json:"wasGiven"`
}

// GraphSchemaRelationshipsBelongsTo A kind of relationship: its type, the
// kind of node it goes from and the kind it goes to, and what it says.
type GraphSchemaRelationshipsBelongsTo struct {
	// Type Its type.
	Type string `json:"type"`
	// From The kind of node it goes from, by its name under `nodes`.
	From string `json:"from"`
	// To The kind of node it goes to, by its name under `nodes`.
	To string `json:"to"`
	// Says What one says.
	Says string `json:"says"`
}

// GraphSchemaStub What a relationship goes to and the graph has not been
// given yet: a node of its kind that holds its key and the marker, `true`,
// and nothing else. A node without the marker is no stub.
type GraphSchemaStub struct {
	// Node The kind of node a stub is, by its name under `nodes`.
	Node string `json:"node"`
	// Marker The property that marks a stub.
	Marker string `json:"marker"`
}

// HealthResponse Liveness: the process is up and serving. It asks nothing of
// the Archivist or the broker — a gateway that cannot reach them refuses to
// start, so one that answers here got past both at boot.
type HealthResponse struct {
	Status    string `json:"status"`
	Message   string `json:"message"`
	Version   string `json:"version"`
	Timestamp string `json:"timestamp"`
}

// HeldBytes are bytes the host holds, in a file its caller opened and closes.
// The SDK reads them from the first byte each time they are sent, at offsets
// of its own, so the file's own offset never moves, and never closes it.
// Their length is the file's size as the upload begins.
type HeldBytes struct {
	// File is the file the bytes are held in.
	File *os.File
}

func (HeldBytes) memberOfByteSource() {}

// HeldJobRecord The job a worker holds, as its claim hands it: read from the
// job that `job:claimed` carries, its attempt, its metadata's id, type,
// units, cursors and retries, and its params, with the resource they name and
// with the `context` that stands beside a job that yields a resource. A unit
// the job has not reached is no member of `completedUnits` and no key of
// `unitCursors`.
type HeldJobRecord struct {
	JobId      JobId      `json:"jobId"`
	JobType    JobType    `json:"jobType"`
	ResourceId ResourceId `json:"resourceId"`
	Params     JobParams  `json:"params"`
	// Attempt The attempt in which the worker holds it. Everything it says or
	// writes for the job names it.
	Attempt JobAttempt `json:"attempt"`
	// CompletedUnits The units a worker has finished, merged across checkpoints
	// and failures as a set.
	CompletedUnits []string `json:"completedUnits"`
	// UnitCursors The furthest each unit begun got, keyed by unit, with what it
	// had counted there. A finished unit keeps its cursor: where it ended, and
	// its final counts.
	UnitCursors map[string]UnitCursor `json:"unitCursors"`
	RetryCount  int                   `json:"retryCount"`
	// MaxRetries How many transient failures the queue retries, which
	// definitions/tables/jobs/budgets.ml states for each kind of job.
	MaxRetries int `json:"maxRetries"`
}

// MarshalJSON writes v, each list its schema requires that Go holds as nil
// written as the empty list.
func (v HeldJobRecord) MarshalJSON() ([]byte, error) {
	type written HeldJobRecord
	v.CompletedUnits = listOf(v.CompletedUnits)
	return json.Marshal(written(v))
}

// HeldJobStall A held job that showed no activity for `heldJobStallMs`
// (contract/WORKER-CONTRACT.md V2): what a worker's claims say on `stalled`.
// What its host does then is the host's.
type HeldJobStall struct {
	JobId   JobId   `json:"jobId"`
	JobType JobType `json:"jobType"`
	// HeldSince When the worker was handed the job.
	HeldSince string `json:"heldSince"`
	// LastActivityAt When the job last showed activity: its claim, a progress
	// report, a checkpoint or a commit.
	LastActivityAt string `json:"lastActivityAt"`
	// SilentForMs How long it has shown none, in milliseconds.
	SilentForMs int `json:"silentForMs"`
	// ThresholdMs The `heldJobStallMs` it was held to, in milliseconds.
	ThresholdMs int `json:"thresholdMs"`
}

// HighlightingJobParams What a highlighting job takes: passages of the
// resource worth a reader's attention are marked, with no text of the job's
// own.
type HighlightingJobParams struct {
	Motivation HighlightingJobParamsMotivation `json:"motivation"`
	// Instructions What to look for, in the caller's words. Added to the prompt.
	Instructions *string `json:"instructions,omitempty"`
	// Density How many annotations to aim for per 2000 words of the resource.
	Density *float64 `json:"density,omitempty"`
	// SourceLanguage The language of the resource being read. BCP 47.
	SourceLanguage *string `json:"sourceLanguage,omitempty"`
}

func (HighlightingJobParams) memberOfMarkJobParams() {}
func (HighlightingJobParams) told() (string, string) { return "motivation", "highlighting" }

type HighlightingJobParamsMotivation string

// The values of HighlightingJobParamsMotivation.
const (
	HighlightingJobParamsMotivationHighlighting HighlightingJobParamsMotivation = "highlighting"
)

// Valid is whether e is one of HighlightingJobParamsMotivation's values.
func (e HighlightingJobParamsMotivation) Valid() bool {
	switch e {
	case HighlightingJobParamsMotivationHighlighting:
		return true
	}
	return false
}

// HostPort Where somebody else's daemon listens.
type HostPort struct {
	// Host A host name or address the stack's containers can reach.
	Host string `json:"host"`
	// Port The port it listens on.
	Port int `json:"port"`
}

// HttpEndpoint A knowledge base reached through its gateway, over HTTP. The
// gateway's origin is the protocol, the host in lowercase and the port; a
// host that is not a host's name is refused before it is put into a URL
// (definitions/tables/session/gateway_url_cases.ml).
type HttpEndpoint struct {
	// Kind Discriminant: the endpoint is a gateway reached over HTTP.
	Kind HttpEndpointKind `json:"kind"`
	// Host The gateway's host, as a person or the launcher gave it.
	Host string `json:"host"`
	// Port The gateway's port.
	Port int `json:"port"`
	// Protocol What the gateway is reached over.
	Protocol HttpEndpointProtocol `json:"protocol"`
}

func (HttpEndpoint) memberOfKbEndpoint()    {}
func (HttpEndpoint) told() (string, string) { return "kind", "http" }

// HttpEndpointKind Discriminant: the endpoint is a gateway reached over HTTP.
type HttpEndpointKind string

// The values of HttpEndpointKind.
const (
	HttpEndpointKindHttp HttpEndpointKind = "http"
)

// Valid is whether e is one of HttpEndpointKind's values.
func (e HttpEndpointKind) Valid() bool {
	switch e {
	case HttpEndpointKindHttp:
		return true
	}
	return false
}

// HttpEndpointProtocol What the gateway is reached over.
type HttpEndpointProtocol string

// The values of HttpEndpointProtocol.
const (
	HttpEndpointProtocolHttp  HttpEndpointProtocol = "http"
	HttpEndpointProtocolHttps HttpEndpointProtocol = "https"
)

// Valid is whether e is one of HttpEndpointProtocol's values.
func (e HttpEndpointProtocol) Valid() bool {
	switch e {
	case HttpEndpointProtocolHttp, HttpEndpointProtocolHttps:
		return true
	}
	return false
}

// HttpStatus An HTTP response's status code, as the tables state one. No API
// states it, so it is no component.
type HttpStatus int

// IdentifiersKinds definitions/tables/identifiers/kinds.ml: the kinds of id
// the protocol names, the properties that carry each, and the properties
// named like an id that carry something else.
type IdentifiersKinds struct {
	// Comment The rule the table states, in prose.
	Comment string                       `json:"$comment"`
	Kinds   []IdentifiersKindsKindsItem  `json:"kinds"`
	Others  []IdentifiersKindsOthersItem `json:"others"`
}

// MarshalJSON writes v, each list its schema requires that Go holds as nil
// written as the empty list.
func (v IdentifiersKinds) MarshalJSON() ([]byte, error) {
	type written IdentifiersKinds
	v.Kinds = listOf(v.Kinds)
	v.Others = listOf(v.Others)
	return json.Marshal(written(v))
}

type IdentifiersKindsKindsItem struct {
	// Schema The component under components/schemas that states the kind, by
	// name.
	Schema string `json:"schema"`
	// Properties The property names that always carry the kind: none when every
	// name that carries it also carries something else.
	Properties []string `json:"properties"`
	// Accepts Strings the kind's rule takes.
	Accepts []IdentifiersKindsKindsItemAcceptsItem `json:"accepts"`
	// Refuses Strings the kind's rule does not take.
	Refuses []IdentifiersKindsKindsItemAcceptsItem `json:"refuses"`
}

// MarshalJSON writes v, each list its schema requires that Go holds as nil
// written as the empty list.
func (v IdentifiersKindsKindsItem) MarshalJSON() ([]byte, error) {
	type written IdentifiersKindsKindsItem
	v.Properties = listOf(v.Properties)
	v.Accepts = listOf(v.Accepts)
	v.Refuses = listOf(v.Refuses)
	return json.Marshal(written(v))
}

type IdentifiersKindsKindsItemAcceptsItem struct {
	// Id A string the kind's rule is asked about.
	Id string `json:"id"`
	// Why What the case shows, in prose.
	Why string `json:"why"`
}

type IdentifiersKindsOthersItem struct {
	// Property A property named like an id.
	Property string `json:"property"`
	// Docs What it carries instead.
	Docs string `json:"docs"`
}

// IdentityUser An account in a knowledge base's launcher-managed identity
// realm. Passwords and tokens are never included.
type IdentityUser struct {
	// Email The account's sign-in name, normally its email address.
	Email string `json:"email"`
	// Identity The identity the account acts under in Xynolog.
	Identity string `json:"identity"`
	// Enabled Whether the identity provider currently allows this account to
	// sign in.
	Enabled bool `json:"enabled"`
}

// IdentityUseraddParams Create one account in the launcher-managed Keycloak
// realm for a specific local knowledge base.
type IdentityUseraddParams struct {
	ApiVersion ApiVersion  `json:"apiVersion"`
	Target     LocalTarget `json:"target"`
	// Email The email address that will sign in to this knowledge base.
	Email string `json:"email"`
	// Password The user's password. Secret: carried only in this local control
	// request, never in progress, diagnostics, or persistent state.
	Password *string `json:"password,omitempty"`
	// GeneratePassword Generate a random password in the launcher and return it
	// once in the result.
	GeneratePassword bool `json:"generatePassword"`
}

// IdentityUseraddResult The created account's sign-in identity. A generated
// password is present only in this one answer and is not stored by the
// launcher.
type IdentityUseraddResult struct {
	// Email The account's email address.
	Email string `json:"email"`
	// Identity The identity the account acts under in Xynolog.
	Identity string `json:"identity"`
	// Created Whether a new account was created.
	Created bool `json:"created"`
	// GeneratedPassword The generated password, returned once so the operator
	// can share it with the user. Absent when the operator supplied the
	// password.
	GeneratedPassword *string `json:"generatedPassword,omitempty"`
}

// IdentityUsersListParams List accounts in one local knowledge base's
// launcher-managed Keycloak realm.
type IdentityUsersListParams struct {
	ApiVersion ApiVersion  `json:"apiVersion"`
	Target     LocalTarget `json:"target"`
}

// IdentityUsersListResult Accounts in the selected knowledge base's
// launcher-managed identity realm.
type IdentityUsersListResult struct {
	// Users Accounts, sorted by sign-in name.
	Users []IdentityUser `json:"users"`
}

// MarshalJSON writes v, each list its schema requires that Go holds as nil
// written as the empty list.
func (v IdentityUsersListResult) MarshalJSON() ([]byte, error) {
	type written IdentityUsersListResult
	v.Users = listOf(v.Users)
	return json.Marshal(written(v))
}

// IdentityWorker The account of a worker somebody else runs, in a knowledge
// base's launcher-managed identity realm. Its key is never included.
type IdentityWorker struct {
	Name WorkerName `json:"name"`
	// Identity The identity the account acts under in Xynolog.
	Identity string `json:"identity"`
	// Enabled Whether the identity provider currently allows this account to
	// sign in.
	Enabled bool `json:"enabled"`
}

// IdentityWorkersGrantParams Let a worker somebody else runs in to one local
// knowledge base's launcher-managed Keycloak realm, by the public half of its
// key.
type IdentityWorkersGrantParams struct {
	// ApiVersion The version of the control API the request is written to.
	ApiVersion ApiVersion  `json:"apiVersion"`
	Target     LocalTarget `json:"target"`
	// Name What the worker is called at this knowledge base. A name this
	// machine's own worker has there is refused.
	Name WorkerName `json:"name"`
	// Key The public half of the worker's key, as xynolog worker key prints it
	// on the machine that runs the worker: a JWK Set of one RSA key, or its PEM.
	// A private key is refused, and nothing is registered.
	Key string `json:"key"`
}

// IdentityWorkersGrantResult The account the worker was let in by, and what
// whoever runs it needs to have it serve this knowledge base: xynolog worker
// kb add takes the last three. None of it is secret.
type IdentityWorkersGrantResult struct {
	Worker IdentityWorker `json:"worker"`
	// Created Whether the account is new. false: the name had one, which now
	// holds this key, and the worker is the same one in the record.
	Created bool  `json:"created"`
	Did     KbDid `json:"did"`
	// Gateway The base URL the knowledge base's documents state for its gateway.
	Gateway string `json:"gateway"`
	// ClientId The client the worker signs in as there.
	ClientId string `json:"clientId"`
}

// IdentityWorkersListParams List the workers other people run that one local
// knowledge base's launcher-managed Keycloak realm lets in.
type IdentityWorkersListParams struct {
	// ApiVersion The version of the control API the request is written to.
	ApiVersion ApiVersion  `json:"apiVersion"`
	Target     LocalTarget `json:"target"`
}

// IdentityWorkersListResult The workers other people run that the selected
// knowledge base lets in. This machine's own are workers.list's.
type IdentityWorkersListResult struct {
	// Workers Their accounts, sorted by name.
	Workers []IdentityWorker `json:"workers"`
}

// MarshalJSON writes v, each list its schema requires that Go holds as nil
// written as the empty list.
func (v IdentityWorkersListResult) MarshalJSON() ([]byte, error) {
	type written IdentityWorkersListResult
	v.Workers = listOf(v.Workers)
	return json.Marshal(written(v))
}

// IdentityWorkersRevokeParams Take back what identity.workers.grant gave.
type IdentityWorkersRevokeParams struct {
	// ApiVersion The version of the control API the request is written to.
	ApiVersion ApiVersion  `json:"apiVersion"`
	Target     LocalTarget `json:"target"`
	// Name The worker, as this knowledge base calls it.
	Name WorkerName `json:"name"`
}

// Image The container image a service runs, as a registry names it:
// `ghcr.io/xynolog/xynolog-gateway:26.12.0`.
type Image string

// IncomingReference What refers to a resource from elsewhere: an annotation,
// or a conversation. Tell them apart by `kind`.
type IncomingReference struct {
	union[IncomingReferenceMember]
}

// IncomingReferenceMember is a member of IncomingReference:
// AnnotationReference, ConversationReference.
type IncomingReferenceMember interface {
	memberOfIncomingReference()
}

// Discriminator is the `kind` this value states.
func (u IncomingReference) Discriminator() (string, error) { return u.stated("kind") }

// Member is the member this value is: the one whose schema admits it.
func (u IncomingReference) Member() (any, error) {
	return u.member("IncomingReference", incomingReferenceMembers)
}

// incomingReferenceMembers is what each member of IncomingReference admits,
// and how a value of it is read.
var incomingReferenceMembers = []unionMember{
	{"AnnotationReference", readAs[AnnotationReference], []signature{{kind: objectKind, required: []string{"kind", "id", "target"}, fixed: []fixedValues{{"kind", []any{"annotation"}}}}}},
	{"ConversationReference", readAs[ConversationReference], []signature{{kind: objectKind, required: []string{"kind", "conversationId"}, fixed: []fixedValues{{"kind", []any{"conversation"}}}}}},
}

// Inference The engines a machine uses for a knowledge base: the providers it
// reaches, and the provider and model each job and each Librarian actor is
// done with. A knowledge base's repository may carry several, one for each
// provider, and a machine chooses one.
type Inference struct {
	ApiVersion StackApiVersion `json:"apiVersion"`
	Kind       InferenceKind   `json:"kind"`
	Metadata   Metadata        `json:"metadata"`
	// Spec The providers, and the engine for each job and each Librarian actor.
	Spec InferenceSpec `json:"spec"`
}

type InferenceKind string

// The values of InferenceKind.
const (
	InferenceKindInference InferenceKind = "Inference"
)

// Valid is whether e is one of InferenceKind's values.
func (e InferenceKind) Valid() bool {
	switch e {
	case InferenceKindInference:
		return true
	}
	return false
}

// InferenceLimits A model's ceilings as its engine has learned them: from the
// provider itself where the provider states them (WORKER-SERVICE.md: Ollama's
// /api/show, M2; Anthropic's Models API, M5; Google's models.get, M6; the
// window of Together's model list, M8), and otherwise from the model
// catalogue the service's document names (B4): all of an OpenAI model's (M7),
// and what a Together model writes and the most input it takes. contextTokens
// is the most input a model takes, and maxOutputTokens the most it writes.
// Ollama has one window for both and no separate ceiling on either, so it
// reports the window as both: maxOutputTokens === contextTokens is read as a
// shared window.
type InferenceLimits struct {
	// ContextTokens The most input the model takes, in tokens. Ollama: its
	// window, which what it writes shares. OpenAI and Together: the window too,
	// where nothing states that the model takes less input than that.
	ContextTokens int `json:"contextTokens"`
	// MaxOutputTokens Maximum output tokens per generation. Equal to
	// contextTokens when the provider has a single shared window.
	MaxOutputTokens int `json:"maxOutputTokens"`
	// AcceptsTemperature Whether this engine accepts a caller-supplied sampling
	// temperature (Anthropic: false, since under version 2026-10-21 of its API,
	// which every request of an Anthropic engine names, the provider refuses a
	// temperature on every model, WORKER-SERVICE.md M5; Ollama: always true, M2;
	// Google, OpenAI and Together: what the model catalogue says, M6 to M8).
	// Consumers treat only an explicit false as 'hide temperature controls' —
	// absence means no claim.
	AcceptsTemperature *bool `json:"acceptsTemperature,omitempty"`
}

// InferenceLimitsRequest Request for the inference limits of the engines the
// librarian holds a client for, on gather:limits-requested and
// match:limits-requested. Whoever runs a worker says the limits of its engine
// as it registers it (JobWorker).
type InferenceLimitsRequest struct{}

// InferenceLimitsResult The inference limits one service discovered for the
// engines it holds a client for. An engine whose discovery is currently
// unavailable is absent.
type InferenceLimitsResult struct {
	Response InferenceLimitsResultResponse `json:"response"`
}

type InferenceLimitsResultResponse struct {
	Limits []EngineLimits `json:"limits"`
}

// MarshalJSON writes v, each list its schema requires that Go holds as nil
// written as the empty list.
func (v InferenceLimitsResultResponse) MarshalJSON() ([]byte, error) {
	type written InferenceLimitsResultResponse
	v.Limits = listOf(v.Limits)
	return json.Marshal(written(v))
}

// InferenceProvider The inference provider: who serves the model.
// `anthropic`, `google`, `openai` and `together` are those companies' own
// APIs. `llamacpp`, `ollama` and `vllm` are servers a deployment runs or
// reaches, each named for the server's software. Which of them take a key,
// and what each is called, is definitions/tables/inference/provider_keys.ml's
// to say.
type InferenceProvider string

// The values of InferenceProvider.
const (
	InferenceProviderAnthropic InferenceProvider = "anthropic"
	InferenceProviderGoogle    InferenceProvider = "google"
	InferenceProviderLlamacpp  InferenceProvider = "llamacpp"
	InferenceProviderOllama    InferenceProvider = "ollama"
	InferenceProviderOpenai    InferenceProvider = "openai"
	InferenceProviderTogether  InferenceProvider = "together"
	InferenceProviderVllm      InferenceProvider = "vllm"
)

// Valid is whether e is one of InferenceProvider's values.
func (e InferenceProvider) Valid() bool {
	switch e {
	case InferenceProviderAnthropic, InferenceProviderGoogle, InferenceProviderLlamacpp, InferenceProviderOllama, InferenceProviderOpenai, InferenceProviderTogether, InferenceProviderVllm:
		return true
	}
	return false
}

// InferenceProviderKeys definitions/tables/inference/provider_keys.ml: which
// inference providers take a key, and what each is called.
type InferenceProviderKeys struct {
	// Comment The rule the table states, in prose.
	Comment string `json:"$comment"`
	// Providers Each provider, by its name (InferenceProvider): every provider,
	// and no other.
	Providers map[InferenceProvider]InferenceProviderKeysProvidersValue `json:"providers"`
}

type InferenceProviderKeysProvidersValue struct {
	// Key Whether it takes a key. `always`: it takes one, and a client of it is
	// not made without one. `where-set`: it takes one where whoever runs its
	// server set one, and a client of it is made with one or without. `never`:
	// it takes none, and a client of it is made without one.
	Key InferenceProviderKeysProvidersValueKey `json:"key"`
	// Called What the provider is called where a service's words name it, as its
	// makers write its name: no two providers are called one name.
	Called string `json:"called"`
}

// InferenceProviderKeysProvidersValueKey Whether it takes a key. `always`: it
// takes one, and a client of it is not made without one. `where-set`: it
// takes one where whoever runs its server set one, and a client of it is made
// with one or without. `never`: it takes none, and a client of it is made
// without one.
type InferenceProviderKeysProvidersValueKey string

// The values of InferenceProviderKeysProvidersValueKey.
const (
	InferenceProviderKeysProvidersValueKeyAlways   InferenceProviderKeysProvidersValueKey = "always"
	InferenceProviderKeysProvidersValueKeyWhereSet InferenceProviderKeysProvidersValueKey = "where-set"
	InferenceProviderKeysProvidersValueKeyNever    InferenceProviderKeysProvidersValueKey = "never"
)

// Valid is whether e is one of InferenceProviderKeysProvidersValueKey's
// values.
func (e InferenceProviderKeysProvidersValueKey) Valid() bool {
	switch e {
	case InferenceProviderKeysProvidersValueKeyAlways, InferenceProviderKeysProvidersValueKeyWhereSet, InferenceProviderKeysProvidersValueKeyNever:
		return true
	}
	return false
}

// InferenceSpec The providers, and the engine for each job and each Librarian
// actor.
type InferenceSpec struct {
	// Providers Each provider an engine names, and how it is reached.
	Providers map[InferenceProvider]Provider `json:"providers"`
	// Engines The engine each job is done with when software does it, and the
	// engine each Librarian actor asks.
	Engines ArchivistEngines `json:"engines"`
}

// Instrument One thing an act was done with: a model, a text extractor, an
// application, a pen. It is what the one who acted says, recorded as theirs
// and not checked. Who acted is never said here: that is the event's
// `userId`, which the gateway verified.
type Instrument struct {
	// Name What the thing is called. A model's is the identifier its provider
	// gives it (e.g. gemma2:27b, claude-sonnet-5). At most 256 code points.
	Name string `json:"name"`
	// Provider Who serves the thing, where somebody does (e.g. ollama,
	// anthropic). At most 256 code points.
	Provider *string `json:"provider,omitempty"`
	// Version Which version of the thing it was. At most 256 code points.
	Version *string `json:"version,omitempty"`
	// Settings How the thing was set (e.g. temperature, maxTokens): at most 64
	// settings, by names of the writer's choosing of at most 64 code points,
	// each a number, true or false, or a text of at most 256 code points. A name
	// a credential goes by is refused; a credential under any other name is
	// recorded as any setting is.
	Settings *map[string]InstrumentSettingsValue `json:"settings,omitempty"`
}

type InstrumentSettingsValue struct {
	union[InstrumentSettingsValueMember]
}

// InstrumentSettingsValueMember is a member of InstrumentSettingsValue:
// InstrumentSettingsValueNumber, InstrumentSettingsValueBoolean,
// InstrumentSettingsValueText.
type InstrumentSettingsValueMember interface {
	memberOfInstrumentSettingsValue()
}

// Member is the member this value is: the one whose schema admits it.
func (u InstrumentSettingsValue) Member() (any, error) {
	return u.member("InstrumentSettingsValue", instrumentSettingsValueMembers)
}

// instrumentSettingsValueMembers is what each member of
// InstrumentSettingsValue admits, and how a value of it is read.
var instrumentSettingsValueMembers = []unionMember{
	{"InstrumentSettingsValueNumber", readAs[InstrumentSettingsValueNumber], []signature{{kind: numberKind}}},
	{"InstrumentSettingsValueBoolean", readAs[InstrumentSettingsValueBoolean], []signature{{kind: booleanKind}}},
	{"InstrumentSettingsValueText", readAs[InstrumentSettingsValueText], []signature{{kind: textKind}}},
}

// InstrumentSettingsValueBoolean is a InstrumentSettingsValue that is
// boolean.
type InstrumentSettingsValueBoolean bool

func (InstrumentSettingsValueBoolean) memberOfInstrumentSettingsValue() {}

// InstrumentSettingsValueNumber is a InstrumentSettingsValue that is number.
type InstrumentSettingsValueNumber float64

func (InstrumentSettingsValueNumber) memberOfInstrumentSettingsValue() {}

// InstrumentSettingsValueText is a InstrumentSettingsValue that is text.
type InstrumentSettingsValueText string

func (InstrumentSettingsValueText) memberOfInstrumentSettingsValue() {}

// IssuedTokens The tokens an issuer issued at the end of a sign-in.
type IssuedTokens struct {
	// Access The access token: short-lived, sent as a Bearer token.
	Access string `json:"access"`
	// Refresh The refresh token: what renews the access token without another
	// sign-in.
	Refresh string `json:"refresh"`
}

// Issuer The issuer the launcher runs for the knowledge bases on a machine,
// with a realm for each, and the database it keeps their realms in. It
// belongs to no knowledge base, so its document is kept in the launcher's
// state home, in `stack/issuer.yaml`, not in a knowledge base's repository. A
// knowledge base trusts it by naming `shared`; one trusting somebody else's
// issuer names it at `external`.
type Issuer struct {
	ApiVersion StackApiVersion `json:"apiVersion"`
	Kind       IssuerKind      `json:"kind"`
	Metadata   Metadata        `json:"metadata"`
	// Spec The issuer, where it is published, and the database it keeps its
	// realms in.
	Spec IssuerSpec `json:"spec"`
}

type IssuerKind string

// The values of IssuerKind.
const (
	IssuerKindIssuer IssuerKind = "Issuer"
)

// Valid is whether e is one of IssuerKind's values.
func (e IssuerKind) Valid() bool {
	switch e {
	case IssuerKindIssuer:
		return true
	}
	return false
}

// IssuerSpec The issuer, where it is published, and the database it keeps its
// realms in.
type IssuerSpec struct {
	// Type The issuer's driver: `keycloak`.
	Type      string    `json:"type"`
	Image     Image     `json:"image"`
	Resources Resources `json:"resources"`
	// Port The port the issuer is published on, on this machine: the origin of
	// every realm's `iss`, so the one number wherever the issuer is reached.
	Port int `json:"port"`
	// Database The database the issuer keeps its realms in.
	Database IssuerSpecDatabase `json:"database"`
}

// IssuerSpecDatabase The database the issuer keeps its realms in.
type IssuerSpecDatabase struct {
	// Type The database's driver: `postgres`.
	Type string `json:"type"`
	// Name The database the issuer keeps its realms in: a lowercase PostgreSQL
	// identifier, as PostgreSQL itself names an unquoted one. On a PostgreSQL
	// the launcher runs, the launcher creates it; on one somebody else runs
	// (`external`), it must already exist there.
	Name string `json:"name"`
	// User The user the issuer signs in as.
	User      string     `json:"user"`
	Image     *Image     `json:"image,omitempty"`
	Resources *Resources `json:"resources,omitempty"`
	// Port The port a PostgreSQL the launcher runs is published on, on this
	// machine, where the issuer reaches it. One somebody else runs is reached at
	// `external`.
	Port *int `json:"port,omitempty"`
	// External A database somebody else runs.
	External *IssuerSpecDatabaseExternal `json:"external,omitempty"`
}

// IssuerSpecDatabaseExternal A database somebody else runs.
type IssuerSpecDatabaseExternal struct {
	// Host A host name or address the issuer can reach.
	Host string `json:"host"`
	// Port The port it listens on.
	Port     int       `json:"port"`
	Password SecretRef `json:"password"`
}

// JanusGraphConfig A graph kept in a JanusGraph server, asked in Gremlin over
// HTTP, so the server must serve HTTP. No service has been run against one.
type JanusGraphConfig struct {
	Type JanusGraphConfigType `json:"type"`
	// Host The server's host.
	Host string `json:"host"`
	// Port The port its Gremlin endpoint answers HTTP on.
	Port int `json:"port"`
}

func (JanusGraphConfig) memberOfGraphConfig()   {}
func (JanusGraphConfig) told() (string, string) { return "type", "janusgraph" }

type JanusGraphConfigType string

// The values of JanusGraphConfigType.
const (
	JanusGraphConfigTypeJanusgraph JanusGraphConfigType = "janusgraph"
)

// Valid is whether e is one of JanusGraphConfigType's values.
func (e JanusGraphConfigType) Valid() bool {
	switch e {
	case JanusGraphConfigTypeJanusgraph:
		return true
	}
	return false
}

// Job A job as the dispatcher holds it, and as everybody is given it: stored,
// answered, listed and announced alike, so that one `metadata.revision` is
// one job. Its `status` decides what else it says. What a job that yields a
// resource is to make it from, its `context`, is never in it: it stands
// beside the job where the queue stores it, in a JobRecord, and where whoever
// holds it is given it (`job:take-ok`, `job:claimed`).
type Job struct {
	union[JobMember]
}

// JobMember is a member of Job: JobPending, JobRunning, JobComplete,
// JobFailed, JobCancelled.
type JobMember interface {
	memberOfJob()
}

// Discriminator is the `status` this value states.
func (u Job) Discriminator() (string, error) { return u.stated("status") }

// Member is the member this value is: the one whose schema admits it.
func (u Job) Member() (any, error) { return u.member("Job", jobMembers) }

// jobMembers is what each member of Job admits, and how a value of it is
// read.
var jobMembers = []unionMember{
	{"JobPending", readAs[JobPending], []signature{{kind: objectKind, required: []string{"status", "metadata", "params"}, allowed: []string{"status", "metadata", "params", "lastAttempt"}, fixed: []fixedValues{{"status", []any{"pending"}}}}}},
	{"JobRunning", readAs[JobRunning], []signature{{kind: objectKind, required: []string{"status", "metadata", "params", "attempt", "holder", "startedAt", "progress", "heardAt"}, allowed: []string{"status", "metadata", "params", "attempt", "holder", "startedAt", "progress", "heardAt", "worker", "cancelRequested", "lastAttempt"}, fixed: []fixedValues{{"status", []any{"running"}}}}}},
	{"JobComplete", readAs[JobComplete], []signature{{kind: objectKind, required: []string{"status", "metadata", "params", "attempt", "holder", "startedAt", "progress", "completedAt"}, allowed: []string{"status", "metadata", "params", "attempt", "holder", "startedAt", "progress", "completedAt", "cancelRequested", "made", "result"}, fixed: []fixedValues{{"status", []any{"complete"}}}}}},
	{"JobFailed", readAs[JobFailed], []signature{{kind: objectKind, required: []string{"status", "metadata", "params", "completedAt", "error"}, allowed: []string{"status", "metadata", "params", "attempt", "holder", "startedAt", "progress", "completedAt", "cancelRequested", "made", "error", "failureClass"}, fixed: []fixedValues{{"status", []any{"failed"}}, {"failureClass", []any{"transient", "deterministic", "withheld"}}}}}},
	{"JobCancelled", readAs[JobCancelled], []signature{{kind: objectKind, required: []string{"status", "metadata", "params", "completedAt", "cancelRequested"}, allowed: []string{"status", "metadata", "params", "attempt", "holder", "startedAt", "progress", "completedAt", "cancelRequested", "made"}, fixed: []fixedValues{{"status", []any{"cancelled"}}}}}},
}

// JobAnnouncement How a job stands, which the dispatcher tells every client
// each time it has written a change of one: asked for, taken, its progress
// recorded, asked to stop, waiting again, or ended; when a job that waits may
// be claimed that was passed over; and when the queue lets go of one. It says
// what a status would. One may be said more than once, and two that carry a
// job may arrive in either order: the one whose job has the higher
// `metadata.revision` is the later. That the queue has let go of a job is the
// last said of it.
type JobAnnouncement struct {
	// UserId The dispatcher's service DID, injected by the /bus/emit gateway.
	// Clients do not set this.
	UserId *UserId `json:"_userId,omitempty"`
	// JobId The job's id, its `metadata.id`.
	JobId JobId `json:"jobId"`
	// Job The job. Absent: the queue has let go of it, or never had one of this
	// id, and has it no longer.
	Job *Job `json:"job,omitempty"`
}

// JobAppendCommand The dispatcher has the Archivist append one event of a job
// to the log of the job's resource, and is told how the job stands by that
// log. The event is appended only if the log has as many of the job's events
// as the dispatcher knew when it decided. Without an event it asks alone.
type JobAppendCommand struct {
	// UserId The dispatcher's service DID, injected by the /bus/emit gateway.
	// Clients do not set this.
	UserId *UserId `json:"_userId,omitempty"`
	// ResourceId The job's resource, whose log has the job's events: for a job
	// that makes a resource, the one it is made from.
	ResourceId ResourceId `json:"resourceId"`
	JobId      JobId      `json:"jobId"`
	// After How many of the job's events the dispatcher knows of: those that
	// this command appends, and the making of the job's resource, which counts
	// as one.
	After int             `json:"after"`
	Event *JobAppendEvent `json:"event,omitempty"`
}

// JobAppendEvent One event of a job, as the dispatcher has the Archivist
// append it.
type JobAppendEvent struct {
	union[JobAppendEventMember]
}

// JobAppendEventMember is a member of JobAppendEvent: AssignedJobAppend,
// CancelAcceptedJobAppend, ReleasedJobAppend, CompletedJobAppend,
// FailedJobAppend, CancelledJobAppend.
type JobAppendEventMember interface {
	memberOfJobAppendEvent()
}

// Discriminator is the `type` this value states.
func (u JobAppendEvent) Discriminator() (string, error) { return u.stated("type") }

// Member is the member this value is: the one whose schema admits it.
func (u JobAppendEvent) Member() (any, error) {
	return u.member("JobAppendEvent", jobAppendEventMembers)
}

// jobAppendEventMembers is what each member of JobAppendEvent admits, and how
// a value of it is read.
var jobAppendEventMembers = []unionMember{
	{"AssignedJobAppend", readAs[AssignedJobAppend], []signature{{kind: objectKind, required: []string{"type", "payload"}, allowed: []string{"type", "payload"}, fixed: []fixedValues{{"type", []any{"job:assigned"}}}}}},
	{"CancelAcceptedJobAppend", readAs[CancelAcceptedJobAppend], []signature{{kind: objectKind, required: []string{"type", "payload"}, allowed: []string{"type", "payload"}, fixed: []fixedValues{{"type", []any{"job:cancel-accepted"}}}}}},
	{"ReleasedJobAppend", readAs[ReleasedJobAppend], []signature{{kind: objectKind, required: []string{"type", "payload"}, allowed: []string{"type", "payload"}, fixed: []fixedValues{{"type", []any{"job:released"}}}}}},
	{"CompletedJobAppend", readAs[CompletedJobAppend], []signature{{kind: objectKind, required: []string{"type", "payload"}, allowed: []string{"type", "payload"}, fixed: []fixedValues{{"type", []any{"job:completed"}}}}}},
	{"FailedJobAppend", readAs[FailedJobAppend], []signature{{kind: objectKind, required: []string{"type", "payload"}, allowed: []string{"type", "payload"}, fixed: []fixedValues{{"type", []any{"job:failed"}}}}}},
	{"CancelledJobAppend", readAs[CancelledJobAppend], []signature{{kind: objectKind, required: []string{"type", "payload"}, allowed: []string{"type", "payload"}, fixed: []fixedValues{{"type", []any{"job:cancelled"}}}}}},
}

// JobAppendOk The Archivist's answer to `job:append`, matched to it by
// correlationId.
type JobAppendOk struct {
	Response JobAppendOkResponse `json:"response"`
}

// JobAppendOkResponse How a job stands by the log of its resource, with the
// command's event appended if it was. Whoever asked works out from this
// whether it was, and what they did not know.
type JobAppendOkResponse struct {
	// Count How many of the job's events the log has now, the making of the
	// job's resource counted as one.
	Count int `json:"count"`
	// Events The events of the job's last attempt, in the order of the log: its
	// `job:assigned`, and what came after it. Of a job that nobody has taken,
	// the one that says it was cancelled, if it was.
	Events []StoredEventResponse `json:"events"`
	// Made What was made for the job so far. Absent when nothing was made of a
	// job that makes a resource or a text.
	Made *JobMade `json:"made,omitempty"`
}

// MarshalJSON writes v, each list its schema requires that Go holds as nil
// written as the empty list.
func (v JobAppendOkResponse) MarshalJSON() ([]byte, error) {
	type written JobAppendOkResponse
	v.Events = listOf(v.Events)
	return json.Marshal(written(v))
}

// JobAskCommand Have the queue hold a job that a rule asks for. Only a
// service may send it. The job is not the sender's: `requester` is whom it is
// for, and `rule` says that they did not ask for it. The sender gives the job
// its id, so an ask that is sent twice is one job: where the queue has a job
// of that id, however it stands, nothing is changed.
type JobAskCommand struct {
	// UserId The emitter's verified DID, injected by the gateway. Clients do not
	// set this.
	UserId *UserId `json:"_userId,omitempty"`
	// JobId The id the job is to have, which its sender derives from what is
	// asked for (definitions/tables/steward/id_cases.ml).
	JobId JobId `json:"jobId"`
	// Requester The DID of whoever the job is for: the principal whose
	// `job:create` created it, or, where a `rule` asked for it, whom that rule
	// says it is for.
	Requester UserId `json:"requester"`
	// Rule The rule that asks for the job.
	Rule JobRule `json:"rule"`
	// Job What is asked for.
	Job JobDescription `json:"job"`
}

// JobAssignedPayload Payload for job:assigned: somebody took the job, by its
// id or by a claim, and holds it from here until an event says that this
// attempt is over. A write that cites the job is taken from its holder alone,
// and is attributed to its requester, by this event.
type JobAssignedPayload struct {
	JobId   JobId   `json:"jobId"`
	JobType JobType `json:"jobType"`
	// Yields What the job yields. On a `yield` job, and on no other.
	Yields *JobYield `json:"yields,omitempty"`
	// AnnotationId The annotation the job is about: that of a `yield` job whose
	// context is focused on one. Absent for any other.
	AnnotationId *AnnotationId `json:"annotationId,omitempty"`
	// Instrument What whoever sent the request this event records did that with,
	// each thing by its name: their own word, which nothing checks. It stands
	// here because the event's own `userId` is the dispatcher's. Absent when
	// they said nothing.
	Instrument *[]Instrument `json:"instrument,omitempty"`
	// Attempt The attempt that begins here.
	Attempt JobAttempt `json:"attempt"`
	// Holder The DID of whoever took the job.
	Holder UserId `json:"holder"`
	// Requester The DID of whoever the job is for: the principal whose
	// `job:create` created it, or, where a `rule` asked for it, whom that rule
	// says it is for.
	Requester UserId `json:"requester"`
	// Rule The rule that asked for the job. Absent where somebody asked for it.
	Rule *JobRule `json:"rule,omitempty"`
	// AskedOf The DID of the one principal the job was asked of by name. Absent,
	// anybody could take it.
	AskedOf *UserId `json:"askedOf,omitempty"`
}

// JobAttempt One time that somebody took a job, counted from 1 by the
// dispatcher. It is open from when they took it until they gave the job back
// or said how it ended. A job that is taken again is in a new attempt,
// whoever takes it.
type JobAttempt int

// JobCancelAcceptedPayload Payload for job:cancel-accepted: somebody asked
// for a stop of a job that is held. Its holder still holds it, and says how
// the attempt ended. Nothing is tried again after this.
type JobCancelAcceptedPayload struct {
	JobId   JobId   `json:"jobId"`
	JobType JobType `json:"jobType"`
	// Yields What the job yields. On a `yield` job, and on no other.
	Yields *JobYield `json:"yields,omitempty"`
	// AnnotationId The annotation the job is about: that of a `yield` job whose
	// context is focused on one. Absent for any other.
	AnnotationId *AnnotationId `json:"annotationId,omitempty"`
	// Instrument What whoever sent the request this event records did that with,
	// each thing by its name: their own word, which nothing checks. It stands
	// here because the event's own `userId` is the dispatcher's. Absent when
	// they said nothing.
	Instrument *[]Instrument `json:"instrument,omitempty"`
	// Attempt The attempt that was open.
	Attempt JobAttempt `json:"attempt"`
	// Holder The DID of whoever held the job.
	Holder UserId `json:"holder"`
	// CancelRequestedBy The DID of whoever asked for the stop.
	CancelRequestedBy UserId `json:"cancelRequestedBy"`
}

// JobCancelRequest Ask for one job to be stopped, by its id. One that waits
// is cancelled. One that is held stays with its holder, who is told of this
// and says how it ended.
type JobCancelRequest struct {
	// UserId The emitter's verified DID, injected by the gateway. Clients do not
	// set this.
	UserId *UserId `json:"_userId,omitempty"`
	// Instrument What the emitter does this with, each thing by its name, when
	// they say: a model, an application, a pen. The knowledge base records it on
	// each event this command appends, beside the emitter's DID, as their own
	// word. Unlike `_userId`, which the gateway sets, nothing checks it.
	Instrument *[]Instrument `json:"instrument,omitempty"`
	JobId      JobId         `json:"jobId"`
}

// JobCancelResult The reply to a `job:cancel-requested`.
type JobCancelResult struct {
	Response JobReply `json:"response"`
}

// JobCancelled A job that stopped because somebody asked: before anybody took
// it, or once its holder let go of it. Who stopped is its `holder`, and who
// asked is in `cancelRequested`.
type JobCancelled struct {
	Status   JobCancelledStatus `json:"status"`
	Metadata JobMetadata        `json:"metadata"`
	Params   JobParams          `json:"params"`
	// Attempt Which it is.
	Attempt *JobAttempt `json:"attempt,omitempty"`
	// Holder The DID of whoever took the job.
	Holder *UserId `json:"holder,omitempty"`
	// StartedAt When they took it, as an ISO 8601 timestamp.
	StartedAt *string            `json:"startedAt,omitempty"`
	Progress  *JobStoredProgress `json:"progress,omitempty"`
	// CompletedAt When it stopped, as an ISO 8601 timestamp.
	CompletedAt     string           `json:"completedAt"`
	CancelRequested JobStopRequested `json:"cancelRequested"`
	// Made What was made for the job, by the record. Absent when a job that
	// makes a resource or a text made none.
	Made *JobMade `json:"made,omitempty"`
}

func (JobCancelled) memberOfJob()           {}
func (JobCancelled) told() (string, string) { return "status", "cancelled" }

// JobCancelledPayload Payload for job:cancelled: the job stopped, because
// somebody asked. Its holder let go of it after that, or nobody held it and
// it ended at once, without `attempt` and `holder`.
type JobCancelledPayload struct {
	JobId   JobId   `json:"jobId"`
	JobType JobType `json:"jobType"`
	// Yields What the job yields. On a `yield` job, and on no other.
	Yields *JobYield `json:"yields,omitempty"`
	// AnnotationId The annotation the job is about: that of a `yield` job whose
	// context is focused on one. Absent for any other.
	AnnotationId *AnnotationId `json:"annotationId,omitempty"`
	// Instrument What whoever sent the request this event records did that with,
	// each thing by its name: their own word, which nothing checks. It stands
	// here because the event's own `userId` is the dispatcher's. Absent when
	// they said nothing.
	Instrument *[]Instrument `json:"instrument,omitempty"`
	// Attempt The attempt that is over, if one was open.
	Attempt *JobAttempt `json:"attempt,omitempty"`
	// Holder The DID of whoever let go of the job.
	Holder *UserId `json:"holder,omitempty"`
	// Requester The DID of whoever the job is for: the principal whose
	// `job:create` created it, or, where a `rule` asked for it, whom that rule
	// says it is for.
	Requester UserId `json:"requester"`
	// Rule The rule that asked for the job. Absent where somebody asked for it.
	Rule *JobRule `json:"rule,omitempty"`
	// AskedOf The DID of the one principal the job was asked of by name. Absent,
	// anybody could take it.
	AskedOf *UserId `json:"askedOf,omitempty"`
	// CancelRequestedBy The DID of whoever asked for the stop.
	CancelRequestedBy UserId `json:"cancelRequestedBy"`
	// Made What was made for the job by then. The Archivist fills it in from the
	// record, whatever the command said. Absent when a job that makes a resource
	// or a text made none.
	Made *JobMade `json:"made,omitempty"`
}

type JobCancelledStatus string

// The values of JobCancelledStatus.
const (
	JobCancelledStatusCancelled JobCancelledStatus = "cancelled"
)

// Valid is whether e is one of JobCancelledStatus's values.
func (e JobCancelledStatus) Valid() bool {
	switch e {
	case JobCancelledStatusCancelled:
		return true
	}
	return false
}

// JobCheckpoint What a held job states when it checkpoints (`job:checkpoint`,
// contract/JOBS.md § Checkpoints): the units finished, and the furthest each
// unit begun got.
type JobCheckpoint struct {
	// CompletedUnits The units whose annotations are all recorded. A later
	// attempt skips them. The queue adds them to those it has.
	CompletedUnits []string `json:"completedUnits"`
	// UnitCursors The furthest each unit begun got, keyed by unit, with what it
	// had counted there. A unit named in `completedUnits` is stated here too, by
	// the cursor it ended at. A cursor never says a unit is finished; only
	// `completedUnits` does. The queue keeps the furthest of each unit, so one
	// that is said late moves none backward.
	UnitCursors *map[string]UnitCursor `json:"unitCursors,omitempty"`
}

// MarshalJSON writes v, each list its schema requires that Go holds as nil
// written as the empty list.
func (v JobCheckpoint) MarshalJSON() ([]byte, error) {
	type written JobCheckpoint
	v.CompletedUnits = listOf(v.CompletedUnits)
	return json.Marshal(written(v))
}

// JobCheckpointCommand The holder of a job says what of it is done for good,
// so that a later attempt goes on from there. It is taken from the holder
// alone, for the attempt that is open, and is not answered.
type JobCheckpointCommand struct {
	// UserId The emitter's verified DID, injected by the gateway. Clients do not
	// set this.
	UserId *UserId `json:"_userId,omitempty"`
	JobId  JobId   `json:"jobId"`
	// Attempt The sender's attempt.
	Attempt JobAttempt `json:"attempt"`
	// CompletedUnits The units whose annotations are all recorded. A later
	// attempt skips them. The queue adds them to those it has.
	CompletedUnits []string `json:"completedUnits"`
	// UnitCursors The furthest each unit begun got, keyed by unit, with what it
	// had counted there. A unit named in `completedUnits` is stated here too, by
	// the cursor it ended at. A cursor never says a unit is finished; only
	// `completedUnits` does. The queue keeps the furthest of each unit, so one
	// that is said late moves none backward.
	UnitCursors *map[string]UnitCursor `json:"unitCursors,omitempty"`
}

// MarshalJSON writes v, each list its schema requires that Go holds as nil
// written as the empty list.
func (v JobCheckpointCommand) MarshalJSON() ([]byte, error) {
	type written JobCheckpointCommand
	v.CompletedUnits = listOf(v.CompletedUnits)
	return json.Marshal(written(v))
}

// JobClaimCommand One of the sender's workers asks for the next job it takes.
// What it takes is in the account's registration, and a worker that is not in
// it is given none. A worker that holds a job is given that one again.
type JobClaimCommand struct {
	// UserId The emitter's verified DID, injected by the gateway. Clients do not
	// set this.
	UserId *UserId `json:"_userId,omitempty"`
	// Instrument What the emitter does this with, each thing by its name, when
	// they say: a model, an application, a pen. The knowledge base records it on
	// each event this command appends, beside the emitter's DID, as their own
	// word. Unlike `_userId`, which the gateway sets, nothing checks it.
	Instrument *[]Instrument `json:"instrument,omitempty"`
	// Worker The worker's id, as the account registered it.
	Worker JobWorkerId `json:"worker"`
}

// JobClaimReply The answer to a claim: a job, which the worker holds from now
// on.
type JobClaimReply struct {
	Job JobRunning `json:"job"`
	// Context What a job that yields a resource is to make it from. On such a
	// job, and on no other.
	Context *GatheredContext `json:"context,omitempty"`
}

// JobClaimedResult The reply to a `job:claim` that was given a job.
type JobClaimedResult struct {
	Response JobClaimReply `json:"response"`
}

// JobComplete A job that is done, by its holder's word.
type JobComplete struct {
	Status   JobCompleteStatus `json:"status"`
	Metadata JobMetadata       `json:"metadata"`
	Params   JobParams         `json:"params"`
	// Attempt Which it is.
	Attempt JobAttempt `json:"attempt"`
	// Holder The DID of whoever took the job.
	Holder UserId `json:"holder"`
	// StartedAt When they took it, as an ISO 8601 timestamp.
	StartedAt string            `json:"startedAt"`
	Progress  JobStoredProgress `json:"progress"`
	// CompletedAt When it ended, as an ISO 8601 timestamp.
	CompletedAt     string            `json:"completedAt"`
	CancelRequested *JobStopRequested `json:"cancelRequested,omitempty"`
	// Made What was made for the job, by the record. Absent when a job that
	// makes a resource or a text made none.
	Made *JobMade `json:"made,omitempty"`
	// Result The holder's own account of the work. Absent when they gave none.
	Result *JobResult `json:"result,omitempty"`
}

func (JobComplete) memberOfJob()           {}
func (JobComplete) told() (string, string) { return "status", "complete" }

type JobCompleteStatus string

// The values of JobCompleteStatus.
const (
	JobCompleteStatusComplete JobCompleteStatus = "complete"
)

// Valid is whether e is one of JobCompleteStatus's values.
func (e JobCompleteStatus) Valid() bool {
	switch e {
	case JobCompleteStatusComplete:
		return true
	}
	return false
}

// JobCompletedPayload Payload for job:completed: its holder said that the job
// is done.
type JobCompletedPayload struct {
	JobId   JobId   `json:"jobId"`
	JobType JobType `json:"jobType"`
	// Yields What the job yields. On a `yield` job, and on no other.
	Yields *JobYield `json:"yields,omitempty"`
	// AnnotationId The annotation the job is about: that of a `yield` job whose
	// context is focused on one. Absent for any other.
	AnnotationId *AnnotationId `json:"annotationId,omitempty"`
	// Instrument What whoever sent the request this event records did that with,
	// each thing by its name: their own word, which nothing checks. It stands
	// here because the event's own `userId` is the dispatcher's. Absent when
	// they said nothing.
	Instrument *[]Instrument `json:"instrument,omitempty"`
	// Attempt The attempt that is over.
	Attempt JobAttempt `json:"attempt"`
	// Holder The DID of whoever did the job.
	Holder UserId `json:"holder"`
	// Made What was made for the job by then. The Archivist fills it in from the
	// record, whatever the command said. Absent when a job that makes a resource
	// or a text made none.
	Made *JobMade `json:"made,omitempty"`
	// Result The holder's own account of the work, when they gave one.
	Result *JobResult `json:"result,omitempty"`
}

// JobCreateCommand Ask for a job. It is for whoever sends this. Its id comes
// from them, the job's resource and `key`, so an ask that is sent twice is
// one job.
type JobCreateCommand struct {
	// UserId The emitter's verified DID, injected by the gateway. Clients do not
	// set this.
	UserId *UserId `json:"_userId,omitempty"`
	// Key What tells this ask from every other of the same person for the same
	// resource. Their client makes one for each ask, and sends the same one
	// again when it has no answer.
	Key string `json:"key"`
	// AskedOf The DID of the one principal who may take the job: it was asked of
	// them by name. Absent: anybody may.
	AskedOf *UserId `json:"askedOf,omitempty"`
	// Job What is asked for.
	Job JobDescription `json:"job"`
}

// JobCreatedResult The reply to a `job:create`, or to a `job:ask`: the job,
// which the queue has.
type JobCreatedResult struct {
	Response Job `json:"response"`
}

// JobDeclined Result of a job that completed without doing its work because
// the resource could not be read. Distinct from a failure: nothing went
// wrong, there was simply no text to work with — an encrypted or damaged PDF,
// a scan whose text could not be recognized, or a document that yielded
// nothing. A job that was to add a resource's anchored text completes so when
// there is none to add, and the decline is added in its place. The reasons
// are the extraction vocabulary the Smelter reports on `smelt:settled`, MINUS
// `no-extractor`: a media type that can never yield text (a zip, an image) is
// a bad request rather than a decline, so a worker asked to detect over one
// throws and the job fails. Everything here is a resource-specific outcome —
// the same media type would have succeeded on a different document.
type JobDeclined struct {
	// Declined Always true. It is what tells a decline from the result of a job
	// that did its work, which never carries it.
	Declined JobDeclinedDeclined `json:"declined"`
	// Reason Why the resource could not be read. A CODE, not a sentence: the
	// client owns the wording, so a browser renders it in the user's language
	// and the CLI renders English terminal copy from the same value. A prose
	// `message` composed server-side would be English everywhere.
	Reason JobDeclinedReason `json:"reason"`
	// ContentChecksum The content this is about, on a job that was to add a
	// resource's anchored text: the checksum of the bytes the job read, or,
	// where it read none, of the display's by the record. Absent where the
	// record has none to name, since the resource has no display or its file
	// holds bytes the record does not say it has; and on any other job.
	ContentChecksum *string `json:"contentChecksum,omitempty"`
}

func (JobDeclined) memberOfJobResult()      {}
func (JobDeclined) memberOfMarkJobResult()  {}
func (JobDeclined) memberOfYieldJobResult() {}

// JobDeclinedDeclined Always true. It is what tells a decline from the result
// of a job that did its work, which never carries it.
type JobDeclinedDeclined bool

// The values of JobDeclinedDeclined.
const (
	JobDeclinedDeclinedTrue JobDeclinedDeclined = true
)

// Valid is whether e is one of JobDeclinedDeclined's values.
func (e JobDeclinedDeclined) Valid() bool {
	switch e {
	case JobDeclinedDeclinedTrue:
		return true
	}
	return false
}

// JobDeclinedReason Why the resource could not be read. A CODE, not a
// sentence: the client owns the wording, so a browser renders it in the
// user's language and the CLI renders English terminal copy from the same
// value. A prose `message` composed server-side would be English everywhere.
type JobDeclinedReason string

// The values of JobDeclinedReason.
const (
	JobDeclinedReasonNoTextLayer      JobDeclinedReason = "no-text-layer"
	JobDeclinedReasonEncrypted        JobDeclinedReason = "encrypted"
	JobDeclinedReasonCorrupt          JobDeclinedReason = "corrupt"
	JobDeclinedReasonTooLarge         JobDeclinedReason = "too-large"
	JobDeclinedReasonLanguageNotTaken JobDeclinedReason = "language-not-taken"
	JobDeclinedReasonEmpty            JobDeclinedReason = "empty"
)

// Valid is whether e is one of JobDeclinedReason's values.
func (e JobDeclinedReason) Valid() bool {
	switch e {
	case JobDeclinedReasonNoTextLayer, JobDeclinedReasonEncrypted, JobDeclinedReasonCorrupt, JobDeclinedReasonTooLarge, JobDeclinedReasonLanguageNotTaken, JobDeclinedReasonEmpty:
		return true
	}
	return false
}

// JobDescription What a job is: its `jobType` and enough parameters to be
// well formed. A `mark` job names its resource and, in its parameters, its
// motivation. A `yield` job says what it yields, and names its context or its
// resource.
type JobDescription struct {
	union[JobDescriptionMember]
}

// JobDescriptionMember is a member of JobDescription: MarkJobDescription,
// YieldJobDescription.
type JobDescriptionMember interface {
	memberOfJobDescription()
}

// Discriminator is the `jobType` this value states.
func (u JobDescription) Discriminator() (string, error) { return u.stated("jobType") }

// Member is the member this value is: the one whose schema admits it.
func (u JobDescription) Member() (any, error) {
	return u.member("JobDescription", jobDescriptionMembers)
}

// jobDescriptionMembers is what each member of JobDescription admits, and how
// a value of it is read.
var jobDescriptionMembers = []unionMember{
	{"MarkJobDescription", readAs[MarkJobDescription], []signature{{kind: objectKind, required: []string{"jobType", "resourceId", "params"}, allowed: []string{"jobType", "resourceId", "params"}, fixed: []fixedValues{{"jobType", []any{"mark"}}}}}},
	{"YieldJobDescription", readAs[YieldJobDescription], []signature{{kind: objectKind, required: []string{"jobType", "params"}, allowed: []string{"jobType", "resourceId", "params"}, fixed: []fixedValues{{"jobType", []any{"yield"}}}}}},
}

// JobEngines The engine each job is done with when software does it, keyed as
// a job description is: by `jobType`, for `mark` by motivation, and for
// `yield` by what is yielded.
type JobEngines struct {
	// Mark The engine for `mark` jobs of each motivation.
	Mark *JobEnginesMark `json:"mark,omitempty"`
	// Yield The engine for `yield` jobs of each thing a model yields.
	Yield *JobEnginesYield `json:"yield,omitempty"`
}

// JobEnginesMark The engine for `mark` jobs of each motivation.
type JobEnginesMark struct {
	Highlighting *Engine `json:"highlighting,omitempty"`
	Commenting   *Engine `json:"commenting,omitempty"`
	Assessing    *Engine `json:"assessing,omitempty"`
	Linking      *Engine `json:"linking,omitempty"`
	Tagging      *Engine `json:"tagging,omitempty"`
}

// JobEnginesYield The engine for `yield` jobs of each thing a model yields.
type JobEnginesYield struct {
	Resource *Engine `json:"resource,omitempty"`
}

// JobError What went wrong with a job, in words, for whoever asked for it. A
// client that has more to say cuts it to this.
type JobError string

// JobFailed A job that failed and is not tried again. One that nobody took is
// one whose resource the knowledge base does not have.
type JobFailed struct {
	Status   JobFailedStatus `json:"status"`
	Metadata JobMetadata     `json:"metadata"`
	Params   JobParams       `json:"params"`
	// Attempt Which it is.
	Attempt *JobAttempt `json:"attempt,omitempty"`
	// Holder The DID of whoever took the job.
	Holder *UserId `json:"holder,omitempty"`
	// StartedAt When they took it, as an ISO 8601 timestamp.
	StartedAt *string            `json:"startedAt,omitempty"`
	Progress  *JobStoredProgress `json:"progress,omitempty"`
	// CompletedAt When it failed, as an ISO 8601 timestamp.
	CompletedAt     string            `json:"completedAt"`
	CancelRequested *JobStopRequested `json:"cancelRequested,omitempty"`
	// Made What was made for the job, by the record. Absent when a job that
	// makes a resource or a text made none.
	Made         *JobMade      `json:"made,omitempty"`
	Error        JobError      `json:"error"`
	FailureClass *FailureClass `json:"failureClass,omitempty"`
}

func (JobFailed) memberOfJob()           {}
func (JobFailed) told() (string, string) { return "status", "failed" }

// JobFailedPayload Payload for job:failed: an attempt ended without the work
// done, by its holder's word. The judgments are kept beside the words, since
// nobody can work them out of the words again.
type JobFailedPayload struct {
	JobId   JobId   `json:"jobId"`
	JobType JobType `json:"jobType"`
	// Yields What the job yields. On a `yield` job, and on no other.
	Yields *JobYield `json:"yields,omitempty"`
	// AnnotationId The annotation the job is about: that of a `yield` job whose
	// context is focused on one. Absent for any other.
	AnnotationId *AnnotationId `json:"annotationId,omitempty"`
	// Instrument What whoever sent the request this event records did that with,
	// each thing by its name: their own word, which nothing checks. It stands
	// here because the event's own `userId` is the dispatcher's. Absent when
	// they said nothing.
	Instrument *[]Instrument `json:"instrument,omitempty"`
	// Attempt The attempt that is over.
	Attempt JobAttempt `json:"attempt"`
	// Holder The DID of whoever held the job.
	Holder UserId `json:"holder"`
	// Error What went wrong, in words.
	Error        string        `json:"error"`
	FailureClass *FailureClass `json:"failureClass,omitempty"`
	// WillRetry Whether the job waits again, as the dispatcher decided. Without
	// it a reader of the log cannot tell one job that is tried several times
	// from several that failed.
	WillRetry bool `json:"willRetry"`
	// Made What was made for the job by then. The Archivist fills it in from the
	// record, whatever the command said. Absent when a job that makes a resource
	// or a text made none.
	Made *JobMade `json:"made,omitempty"`
}

type JobFailedStatus string

// The values of JobFailedStatus.
const (
	JobFailedStatusFailed JobFailedStatus = "failed"
)

// Valid is whether e is one of JobFailedStatus's values.
func (e JobFailedStatus) Valid() bool {
	switch e {
	case JobFailedStatusFailed:
		return true
	}
	return false
}

// JobFailure What an attempt that failed states beside its error: what it had
// reached, and the failure's class when its holder knows it.
type JobFailure struct {
	// CompletedUnits The units whose annotations are all recorded. A later
	// attempt skips them. The queue adds them to those it has.
	CompletedUnits *[]string `json:"completedUnits,omitempty"`
	// UnitCursors The furthest each unit begun got, keyed by unit, with what it
	// had counted there. A unit named in `completedUnits` is stated here too, by
	// the cursor it ended at. A cursor never says a unit is finished; only
	// `completedUnits` does. The queue keeps the furthest of each unit, so one
	// that is said late moves none backward.
	UnitCursors  *map[string]UnitCursor `json:"unitCursors,omitempty"`
	FailureClass *FailureClass          `json:"failureClass,omitempty"`
}

// JobFilter Some jobs, named by fields of the job description: a partial
// description, at the description's own paths. A job matches when every field
// stated here equals the job's. A `mark` filter always states its motivation.
type JobFilter struct {
	union[JobFilterMember]
}

// JobFilterMember is a member of JobFilter: MarkJobFilter, YieldJobFilter.
type JobFilterMember interface {
	memberOfJobFilter()
}

// Discriminator is the `jobType` this value states.
func (u JobFilter) Discriminator() (string, error) { return u.stated("jobType") }

// Member is the member this value is: the one whose schema admits it.
func (u JobFilter) Member() (any, error) { return u.member("JobFilter", jobFilterMembers) }

// jobFilterMembers is what each member of JobFilter admits, and how a value
// of it is read.
var jobFilterMembers = []unionMember{
	{"MarkJobFilter", readAs[MarkJobFilter], []signature{{kind: objectKind, required: []string{"jobType", "params"}, allowed: []string{"jobType", "params"}, fixed: []fixedValues{{"jobType", []any{"mark"}}}}}},
	{"YieldJobFilter", readAs[YieldJobFilter], []signature{{kind: objectKind, required: []string{"jobType", "params"}, allowed: []string{"jobType", "params"}, fixed: []fixedValues{{"jobType", []any{"yield"}}}}}},
}

// JobHeld That a worker of an account holds a job, which it claimed.
type JobHeld struct {
	JobId JobId `json:"jobId"`
	// Worker The worker that claimed it. One that its program does not know is
	// of an earlier run of it.
	Worker JobWorkerId `json:"worker"`
	// Attempt The attempt in which it holds the job.
	Attempt JobAttempt `json:"attempt"`
}

// JobLastAttempt The last time a job was taken that is over: why the job
// waits again, or is being done again. It was given back, or it failed and is
// to be tried once more, and then `error` says why.
type JobLastAttempt struct {
	// Attempt Which it was.
	Attempt JobAttempt `json:"attempt"`
	// Holder The DID of whoever held the job in it.
	Holder UserId `json:"holder"`
	// EndedAt When it ended, as an ISO 8601 timestamp.
	EndedAt string `json:"endedAt"`
	// Error What went wrong. Absent when the job was given back.
	Error        *JobError     `json:"error,omitempty"`
	FailureClass *FailureClass `json:"failureClass,omitempty"`
}

// JobListRequest Asks for one page of the jobs the queue has, oldest first:
// the open ones, and each that ended, for as long as the queue keeps it.
type JobListRequest struct {
	// ResourceId Only the jobs asked for of this resource, their
	// `params.resourceId`. Absent: the whole knowledge base's.
	ResourceId *ResourceId `json:"resourceId,omitempty"`
	// After Where the page begins: with the first job after this place, the
	// `next` of the page before. Absent: with the oldest job.
	After *JobPosition `json:"after,omitempty"`
	// Limit The most jobs the page has.
	Limit int `json:"limit"`
}

// JobListResponse One page of the jobs the queue has.
type JobListResponse struct {
	// Jobs The page: each job as `job:status-result` gives it, oldest
	// `metadata.created` first, and by id among equals.
	Jobs []Job `json:"jobs"`
	// Total How many jobs the queue had, of the resource the request names where
	// it names one, when the page was read.
	Total int `json:"total"`
	// Limit The request's.
	Limit int `json:"limit"`
	// Next Where the next page begins, for its request's `after`: the place of
	// the last job this page gives or passes over. Absent: no job comes after
	// it. A page with a `next` may have fewer jobs than its `limit`, or none.
	Next *JobPosition `json:"next,omitempty"`
}

// MarshalJSON writes v, each list its schema requires that Go holds as nil
// written as the empty list.
func (v JobListResponse) MarshalJSON() ([]byte, error) {
	type written JobListResponse
	v.Jobs = listOf(v.Jobs)
	return json.Marshal(written(v))
}

// JobListResult The reply to `job:list-requested`.
type JobListResult struct {
	Response JobListResponse `json:"response"`
}

// JobMade What was made for a job, by the record and by nobody's word. It has
// no discriminant of its own: the job beside it says what it makes, and the
// three share no member.
type JobMade struct {
	union[JobMadeMember]
}

// JobMadeMember is a member of JobMade: AnnotationsMade, ResourceMade,
// AnchoredTextMade.
type JobMadeMember interface {
	memberOfJobMade()
}

// Member is the member this value is: the one whose schema admits it.
func (u JobMade) Member() (any, error) { return u.member("JobMade", jobMadeMembers) }

// jobMadeMembers is what each member of JobMade admits, and how a value of it
// is read.
var jobMadeMembers = []unionMember{
	{"AnnotationsMade", readAs[AnnotationsMade], []signature{{kind: objectKind, required: []string{"annotations"}, allowed: []string{"annotations"}}}},
	{"ResourceMade", readAs[ResourceMade], []signature{{kind: objectKind, required: []string{"resourceId", "resourceName"}, allowed: []string{"resourceId", "resourceName"}}}},
	{"AnchoredTextMade", readAs[AnchoredTextMade], []signature{{kind: objectKind, required: []string{"anchoredText"}, allowed: []string{"anchoredText"}}}},
}

// JobMetadata What the dispatcher records about a job beside its parameters.
// `completedUnits` and `unitCursors` appear once a worker has checkpointed.
// `retryCount` counts the times the queue has put the job back to pending
// after a failure it classes as transient.
type JobMetadata struct {
	// Id The job's id: `job-` followed by 32 lowercase hex digits, which are
	// derived from what is asked for: by definitions/tables/jobs/id_cases.ml
	// where somebody asked for the job, and by
	// definitions/tables/steward/id_cases.ml where a `rule` did.
	Id   JobId   `json:"id"`
	Type JobType `json:"type"`
	// UserId The DID of whoever the job is for: the principal whose `job:create`
	// created it, or, where a `rule` asked for it, whom that rule says it is
	// for.
	UserId UserId `json:"userId"`
	// Rule The rule that asked for the job. Absent where somebody asked for it.
	Rule *JobRule `json:"rule,omitempty"`
	// AskedOf The DID of the one principal who may take the job: it was asked of
	// them by name. Absent: anybody may.
	AskedOf *UserId `json:"askedOf,omitempty"`
	// Created When the job was created, as an ISO 8601 timestamp.
	Created string `json:"created"`
	// Revision How many times the job has been written: 1 when it is created,
	// and one more at every write after. Of two copies of a job, the one with
	// the higher revision is the later, whichever arrived last.
	Revision   int `json:"revision"`
	RetryCount int `json:"retryCount"`
	// MaxRetries How many transient failures the queue retries, which
	// definitions/tables/jobs/budgets.ml states for each kind of job.
	MaxRetries int `json:"maxRetries"`
	// CompletedUnits The units a worker has finished, merged across checkpoints
	// and failures as a set.
	CompletedUnits *[]string `json:"completedUnits,omitempty"`
	// UnitCursors The furthest each unit begun got, keyed by unit, with what it
	// had counted there. A finished unit keeps its cursor: where it ended, and
	// its final counts.
	UnitCursors *map[string]UnitCursor `json:"unitCursors,omitempty"`
}

// JobParams A job's parameters, as everybody is told them: those of its
// JobDescription, but for the `context` a job makes a resource from, which
// its holder alone is given; and what the dispatcher adds. It adds
// `resourceId`, the resource the job is about: the one the description names,
// or, for a job that yields a resource, the one its context focuses on. For a
// `yield` job whose context focuses on an annotation it adds `annotationId`,
// that annotation's id. For a tagging job it adds `schema`, the tag schema
// its `schemaId` names, so that whoever holds the job needs no registry.
// Nothing else the asker sent is changed or removed.
type JobParams struct {
	ResourceId ResourceId `json:"resourceId"`
	// AnnotationId The annotation a `yield` job's context focuses on: the
	// reference the resource is generated for. Absent when the context focuses
	// on a resource, and from every job that has no context.
	AnnotationId *AnnotationId `json:"annotationId,omitempty"`
	// Schema The tag schema a tagging job's `schemaId` names, as the knowledge
	// base registered it when the job was created. On a tagging job, and on no
	// other.
	Schema *TagSchema `json:"schema,omitempty"`
	// AdditionalProperties is every member the schema does not name, as it came.
	AdditionalProperties map[string]any `json:"-"`
}

// MarshalJSON writes v with the members its schema does not name, and each
// list its schema requires that Go holds as nil as the empty list.
func (v JobParams) MarshalJSON() ([]byte, error) {
	type written JobParams
	return writeOpen(written(v), v.AdditionalProperties)
}

// UnmarshalJSON reads v, and each member its schema does not name into its
// AdditionalProperties.
func (v *JobParams) UnmarshalJSON(raw []byte) error {
	type read JobParams
	return readOpen(raw, (*read)(v), &v.AdditionalProperties)
}

// JobPending A job that waits for somebody to take it.
type JobPending struct {
	Status   JobPendingStatus `json:"status"`
	Metadata JobMetadata      `json:"metadata"`
	Params   JobParams        `json:"params"`
	// LastAttempt Absent while nobody has taken the job before.
	LastAttempt *JobLastAttempt `json:"lastAttempt,omitempty"`
}

func (JobPending) memberOfJob()           {}
func (JobPending) told() (string, string) { return "status", "pending" }

type JobPendingStatus string

// The values of JobPendingStatus.
const (
	JobPendingStatusPending JobPendingStatus = "pending"
)

// Valid is whether e is one of JobPendingStatus's values.
func (e JobPendingStatus) Valid() bool {
	switch e {
	case JobPendingStatusPending:
		return true
	}
	return false
}

// JobPosition A place in the order jobs are listed in, just after one job:
// oldest `metadata.created` first, and by id among equals. It stays where it
// is whatever becomes of that job.
type JobPosition struct {
	// Created The job's `metadata.created`.
	Created string `json:"created"`
	// Id The job's `metadata.id`.
	Id JobId `json:"id"`
}

// JobProgress Progress report from a running job. The required field is
// `percentage`; `message` carries the coded phase and the rest are optional
// job-shape fields. This is the single progress shape for every job type —
// annotation workers and generation alike. That the work is over is no
// progress: `job:settle` says that. A flow that iterates a user-chosen list
// (entity types for references, categories for tags) reports its position as
// one `current`/`processed`/`total` triple, the same shape for both, so a
// client never needs to know which flow it is drawing.
type JobProgress struct {
	// Percentage Completion percentage (0-100)
	Percentage float64 `json:"percentage"`
	// Message What the job is doing right now, as a code plus typed params; the
	// client renders the sentence. Optional: pure percentage heartbeats carry
	// none, and consumers render nothing message-shaped when it is absent.
	Message *JobProgressMessage `json:"message,omitempty"`
	// Current What the run is working on right now. `kind` is a CODE the client
	// renders a localized name for; `value` is KB data (an entity type, a tag
	// category) shown verbatim. Absent on flows that iterate nothing, such as
	// generation.
	Current *JobProgressCurrent `json:"current,omitempty"`
	// Processed Items completed so far, zero-based — the item in `current` is
	// the one after these. Paired with `total`.
	Processed *int `json:"processed,omitempty"`
	// Total Items this run will process in all.
	Total *int `json:"total,omitempty"`
	// EntitiesFound Entities found so far (a linking job)
	EntitiesFound *int `json:"entitiesFound,omitempty"`
	// EntitiesExpected Cumulative mentions the count-verifier priced across the
	// pieces accepted so far — the denominator for a real progress bar (found of
	// ~expected). Approximate by nature (the count saturates on very large
	// pieces) and monotonically growing within a run. ABSENT when the provider
	// does not verify detection yield, or before any piece has been priced: no
	// claim, never zero.
	EntitiesExpected *int `json:"entitiesExpected,omitempty"`
	// EntitiesEmitted Annotations emitted so far (a linking job)
	EntitiesEmitted *int `json:"entitiesEmitted,omitempty"`
	// CompletedItems Per-item results for the items already finished, for the
	// UI's completed log. Generic across flows for the same reason `current` is.
	CompletedItems *[]JobProgressCompletedItemsItem `json:"completedItems,omitempty"`
}

func (JobProgress) memberOfJobStoredProgress() {}

// JobProgressAnalyzing Analyzing the content.
type JobProgressAnalyzing struct {
	Code JobProgressAnalyzingCode `json:"code"`
}

func (JobProgressAnalyzing) memberOfJobProgressMessage() {}
func (JobProgressAnalyzing) told() (string, string)      { return "code", "analyzing" }

type JobProgressAnalyzingCode string

// The values of JobProgressAnalyzingCode.
const (
	JobProgressAnalyzingCodeAnalyzing JobProgressAnalyzingCode = "analyzing"
)

// Valid is whether e is one of JobProgressAnalyzingCode's values.
func (e JobProgressAnalyzingCode) Valid() bool {
	switch e {
	case JobProgressAnalyzingCodeAnalyzing:
		return true
	}
	return false
}

// JobProgressAnalyzingTags Analyzing the content against the tag schema.
type JobProgressAnalyzingTags struct {
	Code JobProgressAnalyzingTagsCode `json:"code"`
}

func (JobProgressAnalyzingTags) memberOfJobProgressMessage() {}
func (JobProgressAnalyzingTags) told() (string, string)      { return "code", "analyzing-tags" }

type JobProgressAnalyzingTagsCode string

// The values of JobProgressAnalyzingTagsCode.
const (
	JobProgressAnalyzingTagsCodeAnalyzingTags JobProgressAnalyzingTagsCode = "analyzing-tags"
)

// Valid is whether e is one of JobProgressAnalyzingTagsCode's values.
func (e JobProgressAnalyzingTagsCode) Valid() bool {
	switch e {
	case JobProgressAnalyzingTagsCodeAnalyzingTags:
		return true
	}
	return false
}

// JobProgressCompleteCreated Terminal success summary.
type JobProgressCompleteCreated struct {
	Code JobProgressCompleteCreatedCode `json:"code"`
	// Count How many annotations were created
	Count int `json:"count"`
	// Motivation The motivation of the job, and so of what it created. A client
	// words it in its own language.
	Motivation Motivation `json:"motivation"`
}

func (JobProgressCompleteCreated) memberOfJobProgressMessage() {}
func (JobProgressCompleteCreated) told() (string, string)      { return "code", "complete-created" }

type JobProgressCompleteCreatedCode string

// The values of JobProgressCompleteCreatedCode.
const (
	JobProgressCompleteCreatedCodeCompleteCreated JobProgressCompleteCreatedCode = "complete-created"
)

// Valid is whether e is one of JobProgressCompleteCreatedCode's values.
func (e JobProgressCompleteCreatedCode) Valid() bool {
	switch e {
	case JobProgressCompleteCreatedCodeCompleteCreated:
		return true
	}
	return false
}

// JobProgressCompleteGenerated That a generation is written. Which resource
// it is, the job says once it is complete. `truncated` is the same bit
// `YieldJobDone.truncated` carries.
type JobProgressCompleteGenerated struct {
	Code JobProgressCompleteGeneratedCode `json:"code"`
	// Truncated True when the work stopped at its length limit: the resource is
	// cut off, not complete.
	Truncated bool `json:"truncated"`
}

func (JobProgressCompleteGenerated) memberOfJobProgressMessage() {}
func (JobProgressCompleteGenerated) told() (string, string)      { return "code", "complete-generated" }

type JobProgressCompleteGeneratedCode string

// The values of JobProgressCompleteGeneratedCode.
const (
	JobProgressCompleteGeneratedCodeCompleteGenerated JobProgressCompleteGeneratedCode = "complete-generated"
)

// Valid is whether e is one of JobProgressCompleteGeneratedCode's values.
func (e JobProgressCompleteGeneratedCode) Valid() bool {
	switch e {
	case JobProgressCompleteGeneratedCodeCompleteGenerated:
		return true
	}
	return false
}

type JobProgressCompletedItemsItem struct {
	// Value The item, shown verbatim.
	Value string `json:"value"`
	// FoundCount Annotations found for it.
	FoundCount int `json:"foundCount"`
	// PersistedCount Annotations actually persisted for it — post-dedupe and
	// post-durability-acknowledgement, so it counts what the event log holds,
	// not what was proposed. Beside foundCount this is the per-unit yield the
	// sizing work is judged by. Present on flows whose units persist as they
	// complete (a linking job); the tagging flow reports the same fact as
	// byCategory on its result, because its annotations are built after the
	// per-category loop.
	PersistedCount *int `json:"persistedCount,omitempty"`
	// UnderReported Present only when pieces of this unit were accepted at the
	// subdivision floor while a count call said more was present. The unit
	// completed, but incompletely — this carries the EVIDENCE (found vs counted,
	// over how many pieces), never a judgment against any expected yield. Absent
	// means complete: genuinely absent, not defaulted.
	UnderReported *JobProgressCompletedItemsItemUnderReported `json:"underReported,omitempty"`
}

// JobProgressCompletedItemsItemUnderReported Present only when pieces of this
// unit were accepted at the subdivision floor while a count call said more
// was present. The unit completed, but incompletely — this carries the
// EVIDENCE (found vs counted, over how many pieces), never a judgment against
// any expected yield. Absent means complete: genuinely absent, not defaulted.
type JobProgressCompletedItemsItemUnderReported struct {
	// Pieces Floor-accepted pieces in this unit.
	Pieces int `json:"pieces"`
	// Found Annotations extraction did find on those pieces — every span
	// write-time-verified.
	Found int `json:"found"`
	// Counted Mentions the count calls reported across those pieces (approximate
	// by nature).
	Counted int `json:"counted"`
}

// JobProgressCreatingAnnotations Writing detected annotations back to the
// resource.
type JobProgressCreatingAnnotations struct {
	Code JobProgressCreatingAnnotationsCode `json:"code"`
	// Count How many annotations are being created
	Count int `json:"count"`
}

func (JobProgressCreatingAnnotations) memberOfJobProgressMessage() {}
func (JobProgressCreatingAnnotations) told() (string, string)      { return "code", "creating-annotations" }

type JobProgressCreatingAnnotationsCode string

// The values of JobProgressCreatingAnnotationsCode.
const (
	JobProgressCreatingAnnotationsCodeCreatingAnnotations JobProgressCreatingAnnotationsCode = "creating-annotations"
)

// Valid is whether e is one of JobProgressCreatingAnnotationsCode's values.
func (e JobProgressCreatingAnnotationsCode) Valid() bool {
	switch e {
	case JobProgressCreatingAnnotationsCodeCreatingAnnotations:
		return true
	}
	return false
}

// JobProgressCreatingResource Writing the generated resource.
type JobProgressCreatingResource struct {
	Code JobProgressCreatingResourceCode `json:"code"`
}

func (JobProgressCreatingResource) memberOfJobProgressMessage() {}
func (JobProgressCreatingResource) told() (string, string)      { return "code", "creating-resource" }

type JobProgressCreatingResourceCode string

// The values of JobProgressCreatingResourceCode.
const (
	JobProgressCreatingResourceCodeCreatingResource JobProgressCreatingResourceCode = "creating-resource"
)

// Valid is whether e is one of JobProgressCreatingResourceCode's values.
func (e JobProgressCreatingResourceCode) Valid() bool {
	switch e {
	case JobProgressCreatingResourceCodeCreatingResource:
		return true
	}
	return false
}

// JobProgressCreatingTagAnnotations Writing detected tag annotations back to
// the resource.
type JobProgressCreatingTagAnnotations struct {
	Code JobProgressCreatingTagAnnotationsCode `json:"code"`
	// Count How many annotations are being created
	Count int `json:"count"`
}

func (JobProgressCreatingTagAnnotations) memberOfJobProgressMessage() {}
func (JobProgressCreatingTagAnnotations) told() (string, string) {
	return "code", "creating-tag-annotations"
}

type JobProgressCreatingTagAnnotationsCode string

// The values of JobProgressCreatingTagAnnotationsCode.
const (
	JobProgressCreatingTagAnnotationsCodeCreatingTagAnnotations JobProgressCreatingTagAnnotationsCode = "creating-tag-annotations"
)

// Valid is whether e is one of JobProgressCreatingTagAnnotationsCode's
// values.
func (e JobProgressCreatingTagAnnotationsCode) Valid() bool {
	switch e {
	case JobProgressCreatingTagAnnotationsCodeCreatingTagAnnotations:
		return true
	}
	return false
}

// JobProgressCurrent What the run is working on right now. `kind` is a CODE
// the client renders a localized name for; `value` is KB data (an entity
// type, a tag category) shown verbatim. Absent on flows that iterate nothing,
// such as generation.
type JobProgressCurrent struct {
	// Kind What sort of thing `value` is. Adding a variant means adding client
	// copy for it in every locale.
	Kind JobProgressCurrentKind `json:"kind"`
	// Value The item itself, shown verbatim and never translated.
	Value string `json:"value"`
}

// JobProgressCurrentKind What sort of thing `value` is. Adding a variant
// means adding client copy for it in every locale.
type JobProgressCurrentKind string

// The values of JobProgressCurrentKind.
const (
	JobProgressCurrentKindEntityType JobProgressCurrentKind = "entity-type"
	JobProgressCurrentKindCategory   JobProgressCurrentKind = "category"
)

// Valid is whether e is one of JobProgressCurrentKind's values.
func (e JobProgressCurrentKind) Valid() bool {
	switch e {
	case JobProgressCurrentKindEntityType, JobProgressCurrentKindCategory:
		return true
	}
	return false
}

// JobProgressDetectingEntities Entity detection, one entity type at a time.
type JobProgressDetectingEntities struct {
	Code JobProgressDetectingEntitiesCode `json:"code"`
	// EntityType Entity type currently being detected
	EntityType string `json:"entityType"`
}

func (JobProgressDetectingEntities) memberOfJobProgressMessage() {}
func (JobProgressDetectingEntities) told() (string, string)      { return "code", "detecting-entities" }

type JobProgressDetectingEntitiesCode string

// The values of JobProgressDetectingEntitiesCode.
const (
	JobProgressDetectingEntitiesCodeDetectingEntities JobProgressDetectingEntitiesCode = "detecting-entities"
)

// Valid is whether e is one of JobProgressDetectingEntitiesCode's values.
func (e JobProgressDetectingEntitiesCode) Valid() bool {
	switch e {
	case JobProgressDetectingEntitiesCodeDetectingEntities:
		return true
	}
	return false
}

// JobProgressGeneratingResource The resource is being generated.
type JobProgressGeneratingResource struct {
	Code JobProgressGeneratingResourceCode `json:"code"`
}

func (JobProgressGeneratingResource) memberOfJobProgressMessage() {}
func (JobProgressGeneratingResource) told() (string, string)      { return "code", "generating-resource" }

type JobProgressGeneratingResourceCode string

// The values of JobProgressGeneratingResourceCode.
const (
	JobProgressGeneratingResourceCodeGeneratingResource JobProgressGeneratingResourceCode = "generating-resource"
)

// Valid is whether e is one of JobProgressGeneratingResourceCode's values.
func (e JobProgressGeneratingResourceCode) Valid() bool {
	switch e {
	case JobProgressGeneratingResourceCodeGeneratingResource:
		return true
	}
	return false
}

// JobProgressLoading Loading the resource content.
type JobProgressLoading struct {
	Code JobProgressLoadingCode `json:"code"`
}

func (JobProgressLoading) memberOfJobProgressMessage() {}
func (JobProgressLoading) told() (string, string)      { return "code", "loading" }

type JobProgressLoadingCode string

// The values of JobProgressLoadingCode.
const (
	JobProgressLoadingCodeLoading JobProgressLoadingCode = "loading"
)

// Valid is whether e is one of JobProgressLoadingCode's values.
func (e JobProgressLoadingCode) Valid() bool {
	switch e {
	case JobProgressLoadingCodeLoading:
		return true
	}
	return false
}

// JobProgressMessage What a running job is doing right now, as a code plus
// typed params — never a prose sentence. The producer reports what happened;
// each client renders it in the user's language (react-ui from its
// translations, the Go launcher from its English map). One named schema per
// code, discriminated on `code`, so generated clients get typed variants and
// copy-map completeness is statically checkable. The vocabulary is every
// report Xynolog's worker makes (contract/WORKER-SERVICE.md, D16 to D19, Y8
// and W11); extending it means adding a named variant here and copy in every
// client, gated by the locale-completeness check.
type JobProgressMessage struct {
	union[JobProgressMessageMember]
}

// JobProgressMessageMember is a member of JobProgressMessage:
// JobProgressLoading, JobProgressAnalyzing, JobProgressAnalyzingTags,
// JobProgressGeneratingResource, JobProgressCreatingResource,
// JobProgressCompleteGenerated, JobProgressDetectingEntities,
// JobProgressCreatingAnnotations, JobProgressCreatingTagAnnotations,
// JobProgressCompleteCreated.
type JobProgressMessageMember interface {
	memberOfJobProgressMessage()
}

// Discriminator is the `code` this value states.
func (u JobProgressMessage) Discriminator() (string, error) { return u.stated("code") }

// Member is the member this value is: the one whose schema admits it.
func (u JobProgressMessage) Member() (any, error) {
	return u.member("JobProgressMessage", jobProgressMessageMembers)
}

// jobProgressMessageMembers is what each member of JobProgressMessage admits,
// and how a value of it is read.
var jobProgressMessageMembers = []unionMember{
	{"JobProgressLoading", readAs[JobProgressLoading], []signature{{kind: objectKind, required: []string{"code"}, fixed: []fixedValues{{"code", []any{"loading"}}}}}},
	{"JobProgressAnalyzing", readAs[JobProgressAnalyzing], []signature{{kind: objectKind, required: []string{"code"}, fixed: []fixedValues{{"code", []any{"analyzing"}}}}}},
	{"JobProgressAnalyzingTags", readAs[JobProgressAnalyzingTags], []signature{{kind: objectKind, required: []string{"code"}, fixed: []fixedValues{{"code", []any{"analyzing-tags"}}}}}},
	{"JobProgressGeneratingResource", readAs[JobProgressGeneratingResource], []signature{{kind: objectKind, required: []string{"code"}, fixed: []fixedValues{{"code", []any{"generating-resource"}}}}}},
	{"JobProgressCreatingResource", readAs[JobProgressCreatingResource], []signature{{kind: objectKind, required: []string{"code"}, fixed: []fixedValues{{"code", []any{"creating-resource"}}}}}},
	{"JobProgressCompleteGenerated", readAs[JobProgressCompleteGenerated], []signature{{kind: objectKind, required: []string{"code", "truncated"}, fixed: []fixedValues{{"code", []any{"complete-generated"}}}}}},
	{"JobProgressDetectingEntities", readAs[JobProgressDetectingEntities], []signature{{kind: objectKind, required: []string{"code", "entityType"}, fixed: []fixedValues{{"code", []any{"detecting-entities"}}}}}},
	{"JobProgressCreatingAnnotations", readAs[JobProgressCreatingAnnotations], []signature{{kind: objectKind, required: []string{"code", "count"}, fixed: []fixedValues{{"code", []any{"creating-annotations"}}}}}},
	{"JobProgressCreatingTagAnnotations", readAs[JobProgressCreatingTagAnnotations], []signature{{kind: objectKind, required: []string{"code", "count"}, fixed: []fixedValues{{"code", []any{"creating-tag-annotations"}}}}}},
	{"JobProgressCompleteCreated", readAs[JobProgressCompleteCreated], []signature{{kind: objectKind, required: []string{"code", "count", "motivation"}, fixed: []fixedValues{{"code", []any{"complete-created"}}, {"motivation", []any{"assessing", "commenting", "highlighting", "linking", "tagging"}}}}}},
}

// JobReached What whoever gives a job back states they had reached: the units
// finished, and the furthest each unit begun got.
type JobReached struct {
	// CompletedUnits The units whose annotations are all recorded. A later
	// attempt skips them. The queue adds them to those it has.
	CompletedUnits *[]string `json:"completedUnits,omitempty"`
	// UnitCursors The furthest each unit begun got, keyed by unit, with what it
	// had counted there. A unit named in `completedUnits` is stated here too, by
	// the cursor it ended at. A cursor never says a unit is finished; only
	// `completedUnits` does. The queue keeps the furthest of each unit, so one
	// that is said late moves none backward.
	UnitCursors *map[string]UnitCursor `json:"unitCursors,omitempty"`
}

// JobRecord One job as the queue stores it: the job, and beside it what its
// holder alone is told and what the dispatcher knows of the record. Where the
// queue keeps these records is the job storage layout,
// definitions/tables/jobs/storage.ml.
type JobRecord struct {
	Job Job `json:"job"`
	// Context What a job that yields a resource makes it from: the `context` of
	// its `job:create`. On such a job, and on no other.
	Context *GatheredContext `json:"context,omitempty"`
	// Events How many of the job's events the log of its resource had when the
	// dispatcher was last told, the making of the job's resource counted as one.
	Events int `json:"events"`
	// Made What was made for the job, as the dispatcher was last told.
	Made *JobMade `json:"made,omitempty"`
}

// JobRegisterWorkersCommand An account says which workers it runs, all of
// them, in place of what it said last. It is answered with the jobs they
// hold.
type JobRegisterWorkersCommand struct {
	// UserId The emitter's verified DID, injected by the gateway. Clients do not
	// set this.
	UserId *UserId `json:"_userId,omitempty"`
	// Client The client that says it, by an id it makes when it begins. Its
	// numbers count from there.
	Client string `json:"client"`
	// Number Which of its client's registrations this is, counted from 1. One
	// with a lower number than the last of that client changes nothing.
	Number int `json:"number"`
	// Workers Every worker of the account. None: it runs none any more.
	Workers []JobWorker `json:"workers"`
}

// MarshalJSON writes v, each list its schema requires that Go holds as nil
// written as the empty list.
func (v JobRegisterWorkersCommand) MarshalJSON() ([]byte, error) {
	type written JobRegisterWorkersCommand
	v.Workers = listOf(v.Workers)
	return json.Marshal(written(v))
}

// JobRegisterWorkersResult The reply to `job:register-workers`: what the
// account's workers hold, whichever registration they claimed under. A job
// that the account took by its id is not among them.
type JobRegisterWorkersResult struct {
	Response JobRegisterWorkersResultResponse `json:"response"`
}

type JobRegisterWorkersResultResponse struct {
	Held []JobHeld `json:"held"`
}

// MarshalJSON writes v, each list its schema requires that Go holds as nil
// written as the empty list.
func (v JobRegisterWorkersResultResponse) MarshalJSON() ([]byte, error) {
	type written JobRegisterWorkersResultResponse
	v.Held = listOf(v.Held)
	return json.Marshal(written(v))
}

// JobReleasedPayload Payload for job:released: its holder gave the job back.
// It waits again, and no retry is spent.
type JobReleasedPayload struct {
	JobId   JobId   `json:"jobId"`
	JobType JobType `json:"jobType"`
	// Yields What the job yields. On a `yield` job, and on no other.
	Yields *JobYield `json:"yields,omitempty"`
	// AnnotationId The annotation the job is about: that of a `yield` job whose
	// context is focused on one. Absent for any other.
	AnnotationId *AnnotationId `json:"annotationId,omitempty"`
	// Instrument What whoever sent the request this event records did that with,
	// each thing by its name: their own word, which nothing checks. It stands
	// here because the event's own `userId` is the dispatcher's. Absent when
	// they said nothing.
	Instrument *[]Instrument `json:"instrument,omitempty"`
	// Attempt The attempt that is over.
	Attempt JobAttempt `json:"attempt"`
	// Holder The DID of whoever gave the job back.
	Holder UserId `json:"holder"`
}

// JobReply The answer to whoever ended their attempt at a job, or asked for a
// job to be stopped. Of an end, `accepted` says that the attempt is over as
// its holder said: done, failed or let go. Of a stop, that it is asked for,
// or that the job is cancelled.
type JobReply struct {
	// Accepted Whether what was asked is so now, by this request or already. If
	// it is not, the job beside it says why.
	Accepted bool `json:"accepted"`
	// Job The job as it stands.
	Job Job `json:"job"`
}

// JobReportProgressCommand The holder of a job says how far they are. It is
// taken from the holder alone, for the attempt that is open, and is not
// answered.
type JobReportProgressCommand struct {
	// UserId The emitter's verified DID, injected by the gateway. Clients do not
	// set this.
	UserId *UserId `json:"_userId,omitempty"`
	JobId  JobId   `json:"jobId"`
	// Attempt The sender's attempt.
	Attempt  JobAttempt  `json:"attempt"`
	Progress JobProgress `json:"progress"`
}

// JobResult What the holder of a job says of it once it is done: a `mark`
// job's counts, how a `yield` job's resource was written or what became of
// the anchored text it was to add, or a decline from any. A result has no
// discriminant of its own: the job says which it is, and the four share no
// member, so each is told from the others by what it alone carries. What was
// made is no part of it: the record says that (JobMade).
type JobResult struct {
	union[JobResultMember]
}

// JobResultMember is a member of JobResult: MarkJobDone, YieldJobDone,
// AnchoredTextJobDone, JobDeclined.
type JobResultMember interface {
	memberOfJobResult()
}

// Member is the member this value is: the one whose schema admits it.
func (u JobResult) Member() (any, error) { return u.member("JobResult", jobResultMembers) }

// jobResultMembers is what each member of JobResult admits, and how a value
// of it is read.
var jobResultMembers = []unionMember{
	{"MarkJobDone", readAs[MarkJobDone], []signature{{kind: objectKind, required: []string{"found"}, allowed: []string{"found", "errors", "byCategory", "underReportedPieces", "uncheckedPieces"}}}},
	{"YieldJobDone", readAs[YieldJobDone], []signature{{kind: objectKind, required: []string{"truncated", "citations", "citationsDropped"}, allowed: []string{"truncated", "citations", "citationsDropped"}}}},
	{"AnchoredTextJobDone", readAs[AnchoredTextJobDone], []signature{{kind: objectKind, required: []string{"anchoredText"}, allowed: []string{"anchoredText", "contentChecksum"}, fixed: []fixedValues{{"anchoredText", []any{"added", "other-media-type", "already-there", "content-unrecorded"}}}}}},
	{"JobDeclined", readAs[JobDeclined], []signature{{kind: objectKind, required: []string{"declined", "reason"}, allowed: []string{"declined", "reason", "contentChecksum"}, fixed: []fixedValues{{"declined", []any{true}}, {"reason", []any{"no-text-layer", "encrypted", "corrupt", "too-large", "language-not-taken", "empty"}}}}}},
}

// JobRule A rule by which the Steward asks for jobs, by its name in
// definitions/tables/steward/rules.ml. `resource-text`: every resource that
// is not archived has its text.
type JobRule string

// The values of JobRule.
const (
	JobRuleResourceText JobRule = "resource-text"
)

// Valid is whether e is one of JobRule's values.
func (e JobRule) Valid() bool {
	switch e {
	case JobRuleResourceText:
		return true
	}
	return false
}

// JobRunning A job that somebody holds. It is theirs until they say how it
// ended or give it back, however long that is.
type JobRunning struct {
	Status   JobRunningStatus `json:"status"`
	Metadata JobMetadata      `json:"metadata"`
	Params   JobParams        `json:"params"`
	// Attempt Which it is.
	Attempt JobAttempt `json:"attempt"`
	// Holder The DID of whoever took the job.
	Holder UserId `json:"holder"`
	// StartedAt When they took it, as an ISO 8601 timestamp.
	StartedAt string            `json:"startedAt"`
	Progress  JobStoredProgress `json:"progress"`
	// HeardAt When the dispatcher last heard of the work from the holder: a
	// report, a checkpoint, or their taking it. As an ISO 8601 timestamp.
	// Nothing goes by it: it is for whoever looks at the job.
	HeardAt string `json:"heardAt"`
	// Worker Which of the holder's workers claimed it. Absent when the holder
	// took it by its id.
	Worker          *JobWorkerId      `json:"worker,omitempty"`
	CancelRequested *JobStopRequested `json:"cancelRequested,omitempty"`
	// LastAttempt Absent while nobody has taken the job before.
	LastAttempt *JobLastAttempt `json:"lastAttempt,omitempty"`
}

func (JobRunning) memberOfJob()           {}
func (JobRunning) told() (string, string) { return "status", "running" }

type JobRunningStatus string

// The values of JobRunningStatus.
const (
	JobRunningStatusRunning JobRunningStatus = "running"
)

// Valid is whether e is one of JobRunningStatus's values.
func (e JobRunningStatus) Valid() bool {
	switch e {
	case JobRunningStatusRunning:
		return true
	}
	return false
}

// JobSettleCommand The holder of a job ends their attempt at it: it is done,
// it failed, or they give it back. It is taken from the holder alone, and for
// the attempt that is open.
type JobSettleCommand struct {
	union[JobSettleCommandMember]
}

// JobSettleCommandMember is a member of JobSettleCommand:
// CompletedJobSettleCommand, FailedJobSettleCommand,
// ReleasedJobSettleCommand.
type JobSettleCommandMember interface {
	memberOfJobSettleCommand()
}

// Discriminator is the `outcome` this value states.
func (u JobSettleCommand) Discriminator() (string, error) { return u.stated("outcome") }

// Member is the member this value is: the one whose schema admits it.
func (u JobSettleCommand) Member() (any, error) {
	return u.member("JobSettleCommand", jobSettleCommandMembers)
}

// jobSettleCommandMembers is what each member of JobSettleCommand admits, and
// how a value of it is read.
var jobSettleCommandMembers = []unionMember{
	{"CompletedJobSettleCommand", readAs[CompletedJobSettleCommand], []signature{{kind: objectKind, required: []string{"jobId", "attempt", "outcome"}, allowed: []string{"_userId", "instrument", "jobId", "attempt", "outcome", "result"}, fixed: []fixedValues{{"outcome", []any{"completed"}}}}}},
	{"FailedJobSettleCommand", readAs[FailedJobSettleCommand], []signature{{kind: objectKind, required: []string{"jobId", "attempt", "outcome", "error"}, allowed: []string{"_userId", "instrument", "jobId", "attempt", "outcome", "error", "failureClass", "completedUnits", "unitCursors"}, fixed: []fixedValues{{"outcome", []any{"failed"}}, {"failureClass", []any{"transient", "deterministic", "withheld"}}}}}},
	{"ReleasedJobSettleCommand", readAs[ReleasedJobSettleCommand], []signature{{kind: objectKind, required: []string{"jobId", "attempt", "outcome"}, allowed: []string{"_userId", "instrument", "jobId", "attempt", "outcome", "completedUnits", "unitCursors"}, fixed: []fixedValues{{"outcome", []any{"released"}}}}}},
}

// JobSettleResult The reply to a `job:settle`.
type JobSettleResult struct {
	Response JobReply `json:"response"`
}

// JobStatusRequest Request to check the status of a job
type JobStatusRequest struct {
	JobId JobId `json:"jobId"`
}

// JobStatusResult The reply to `job:status-requested`: the job as it stands.
type JobStatusResult struct {
	Response Job `json:"response"`
}

// JobStopRequested That somebody asked for a job to be stopped. Of a job that
// is held it is a request: its holder ends it. The first that asked is kept.
type JobStopRequested struct {
	// By The DID of whoever asked.
	By UserId `json:"by"`
	// At When, as an ISO 8601 timestamp.
	At string `json:"at"`
}

// JobStoredProgress How far an attempt at a job got: the last JobProgress its
// holder reported, or an empty object where they reported none.
type JobStoredProgress struct {
	union[JobStoredProgressMember]
}

// JobStoredProgressMember is a member of JobStoredProgress: JobProgress,
// EmptyObject.
type JobStoredProgressMember interface {
	memberOfJobStoredProgress()
}

// Member is the member this value is: the one whose schema admits it.
func (u JobStoredProgress) Member() (any, error) {
	return u.member("JobStoredProgress", jobStoredProgressMembers)
}

// jobStoredProgressMembers is what each member of JobStoredProgress admits,
// and how a value of it is read.
var jobStoredProgressMembers = []unionMember{
	{"JobProgress", readAs[JobProgress], []signature{{kind: objectKind, required: []string{"percentage"}}}},
	{"EmptyObject", readAs[EmptyObject], []signature{{kind: objectKind, allowed: []string{}}}},
}

// JobTakeCommand Take one job, by its id. It is the sender's from then on,
// for as long as they like. Taking a job that one holds gives it again.
type JobTakeCommand struct {
	// UserId The emitter's verified DID, injected by the gateway. Clients do not
	// set this.
	UserId *UserId `json:"_userId,omitempty"`
	// Instrument What the emitter does this with, each thing by its name, when
	// they say: a model, an application, a pen. The knowledge base records it on
	// each event this command appends, beside the emitter's DID, as their own
	// word. Unlike `_userId`, which the gateway sets, nothing checks it.
	Instrument *[]Instrument `json:"instrument,omitempty"`
	JobId      JobId         `json:"jobId"`
	// LastAttempt The last attempt at the job that is over, as the sender knows
	// the job: its `lastAttempt.attempt`, and 0 where it has none. A job that
	// waits is given only while that is so, so that a copy of this that comes
	// late takes nothing.
	LastAttempt int `json:"lastAttempt"`
}

// JobTakeReply The answer to whoever takes a job by its id. `accepted` says
// that they hold it. If they do not, the job says who does, whom it was asked
// of, or how it ended, and nothing stands beside it.
type JobTakeReply struct {
	// Accepted Whether what was asked is so now, by this request or already. If
	// it is not, the job beside it says why.
	Accepted bool `json:"accepted"`
	// Job The job as it stands.
	Job Job `json:"job"`
	// Context What a job that yields a resource is to make it from. On such a
	// job, and on no other.
	Context *GatheredContext `json:"context,omitempty"`
	// Made What was made for the job so far, for a holder who takes it again.
	// Absent when that is nothing.
	Made *JobMade `json:"made,omitempty"`
}

// JobTakeResult The reply to a `job:take`.
type JobTakeResult struct {
	Response JobTakeReply `json:"response"`
}

// JobType What a job does, as the verb that asks for it: `mark` annotates a
// resource, `yield` makes one, or makes the anchored text of one. A job
// description is its `jobType` and the parameters that verb takes; a `mark`
// job's parameters state its motivation, and a `yield` job's what it yields.
type JobType string

// The values of JobType.
const (
	JobTypeMark  JobType = "mark"
	JobTypeYield JobType = "yield"
)

// Valid is whether e is one of JobType's values.
func (e JobType) Valid() bool {
	switch e {
	case JobTypeMark, JobTypeYield:
		return true
	}
	return false
}

// JobWorker One of the things an account runs that take jobs: what it takes,
// and what it does them with.
type JobWorker struct {
	// Id By which it claims. Absent: it takes no job now, as when its program
	// has stopped, and what stands here is what it takes when it does.
	Id *JobWorkerId `json:"id,omitempty"`
	// Accepts The jobs it takes: each that matches any one of these.
	Accepts []JobFilter `json:"accepts"`
	// Engine The provider and the model it does them with. Absent for one that
	// uses no model.
	Engine *Engine `json:"engine,omitempty"`
	// Limits What that model takes and writes at most. Absent while its provider
	// has not said.
	Limits *InferenceLimits `json:"limits,omitempty"`
}

// MarshalJSON writes v, each list its schema requires that Go holds as nil
// written as the empty list.
func (v JobWorker) MarshalJSON() ([]byte, error) {
	type written JobWorker
	v.Accepts = listOf(v.Accepts)
	return json.Marshal(written(v))
}

// JobWorkerId The id of one worker of an account, which its program makes
// when it starts, anew each time. A worker is its account and its id
// together.
type JobWorkerId string

// JobWorkersOfAccount The workers one account runs, as it said last. It says
// what the account takes, and not that it is there now.
type JobWorkersOfAccount struct {
	// Account The account's DID, which holds what its workers claim.
	Account UserId `json:"account"`
	// RegisteredAt When it said so, as an ISO 8601 timestamp.
	RegisteredAt string      `json:"registeredAt"`
	Workers      []JobWorker `json:"workers"`
}

// MarshalJSON writes v, each list its schema requires that Go holds as nil
// written as the empty list.
func (v JobWorkersOfAccount) MarshalJSON() ([]byte, error) {
	type written JobWorkersOfAccount
	v.Workers = listOf(v.Workers)
	return json.Marshal(written(v))
}

// JobWorkersRecord What an account said last of its workers, as the queue
// stores it: with the client that said it and its number, by which a copy
// that comes late is told. Where the queue keeps these records is the job
// storage layout, definitions/tables/jobs/storage.ml.
type JobWorkersRecord struct {
	Said JobWorkersOfAccount `json:"said"`
	// Client The client that says it, by an id it makes when it begins. Its
	// numbers count from there.
	Client string `json:"client"`
	// Number Which of its client's registrations this is, counted from 1. One
	// with a lower number than the last of that client changes nothing.
	Number int `json:"number"`
}

// JobWorkersRequest Asks who takes jobs here, and which.
type JobWorkersRequest struct{}

// JobWorkersResult The reply to `job:workers-requested`: each account that
// has said what it takes.
type JobWorkersResult struct {
	Response JobWorkersResultResponse `json:"response"`
}

type JobWorkersResultResponse struct {
	Accounts []JobWorkersOfAccount `json:"accounts"`
}

// MarshalJSON writes v, each list its schema requires that Go holds as nil
// written as the empty list.
func (v JobWorkersResultResponse) MarshalJSON() ([]byte, error) {
	type written JobWorkersResultResponse
	v.Accounts = listOf(v.Accounts)
	return json.Marshal(written(v))
}

// JobYield What a `yield` job yields. `resource`: a new resource, made from a
// gathered context. `anchored-text`: the text of a resource that is there,
// with the place of each word, which is added to it.
type JobYield string

// The values of JobYield.
const (
	JobYieldResource     JobYield = "resource"
	JobYieldAnchoredText JobYield = "anchored-text"
)

// Valid is whether e is one of JobYield's values.
func (e JobYield) Valid() bool {
	switch e {
	case JobYieldResource, JobYieldAnchoredText:
		return true
	}
	return false
}

// JobsBudgets definitions/tables/jobs/budgets.ml: the retry budget of each
// kind of job.
type JobsBudgets struct {
	// Comment The rule the table states, in prose.
	Comment string `json:"$comment"`
	// Budgets One row for each kind of job.
	Budgets []JobsBudgetsBudgetsItem `json:"budgets"`
}

// MarshalJSON writes v, each list its schema requires that Go holds as nil
// written as the empty list.
func (v JobsBudgets) MarshalJSON() ([]byte, error) {
	type written JobsBudgets
	v.Budgets = listOf(v.Budgets)
	return json.Marshal(written(v))
}

type JobsBudgetsBudgetsItem struct {
	JobType JobType `json:"jobType"`
	// Yields What the job yields. On a `yield` job, and on no other.
	Yields *JobYield `json:"yields,omitempty"`
	// MaxRetries How many times a failed attempt of a job of this kind may be
	// retried: its record's `metadata.maxRetries`.
	MaxRetries int `json:"maxRetries"`
}

// JobsState The jobs of a knowledge base, or of one of its resources, as a
// client that follows them all knows them: every job the queue has, the open
// ones and each that ended, for as long as the queue keeps it.
type JobsState struct {
	// Jobs The jobs, whoever asked for them: oldest `metadata.created` first,
	// and by id among equals.
	Jobs []Job
	// IsListed Whether the jobs have been listed yet. Until they have, `jobs`
	// holds only what the client has learned of so far, and says nothing of the
	// rest. True once a first listing is whole, and from then on.
	IsListed bool
	// Failure Why the client last failed to list the jobs: the SDK's own error.
	// `jobs` may be out of date meanwhile. Absent once a listing is whole.
	Failure error
}

// JobsStorage definitions/tables/jobs/storage.ml: where the job queue keeps
// its state on the broker.
type JobsStorage struct {
	// Comment The rule the table states, in prose.
	Comment string `json:"$comment"`
	// Stream The work-queue stream every job is published into.
	Stream JobsStorageStream `json:"stream"`
	// Consumer The durable consumer that delivers each job to the dispatcher
	// holding its lease.
	Consumer JobsStorageConsumer `json:"consumer"`
	// Bucket The KV bucket that keeps one record per job, keyed by the job's id.
	Bucket JobsStorageBucket `json:"bucket"`
	// Workers The KV bucket that keeps what each account said last of its
	// workers, keyed by the SHA-256 of the account's DID.
	Workers JobsStorageWorkers `json:"workers"`
}

// JobsStorageBucket The KV bucket that keeps one record per job, keyed by the
// job's id.
type JobsStorageBucket struct {
	Name string `json:"name"`
	// Record The component schema each of the bucket's values is.
	Record string `json:"record"`
}

// JobsStorageConsumer The durable consumer that delivers each job to the
// dispatcher holding its lease.
type JobsStorageConsumer struct {
	DurableName string `json:"durableName"`
	// MaxAckPending How many messages the broker delivers before one of them is
	// acknowledged. `-1` is any number.
	MaxAckPending int `json:"maxAckPending"`
}

// JobsStorageStream The work-queue stream every job is published into.
type JobsStorageStream struct {
	Name string `json:"name"`
	// SubjectRoot The root of the subjects the stream captures: a job is
	// published on `<subjectRoot>.<jobType>`.
	SubjectRoot string `json:"subjectRoot"`
}

// JobsStorageWorkers The KV bucket that keeps what each account said last of
// its workers, keyed by the SHA-256 of the account's DID.
type JobsStorageWorkers struct {
	Name string `json:"name"`
	// Record The component schema each of the bucket's values is.
	Record string `json:"record"`
}

// KbDescription What a knowledge base says about itself, answered by the
// Archivist from its committed project file and the working tree it holds.
// The only source clients use for a knowledge base's name and domain.
type KbDescription struct {
	// Name The committed project.name, or the knowledge base directory's name
	// when it commits no project file.
	Name string `json:"name"`
	// Domain The committed site.domain: the knowledge base's permanent identity.
	// Its did is 'did:web:' + this domain (kbDid in @xynolog/core). It names
	// WHICH knowledge base this is, not which running copy: a local clone and a
	// codespace of one repo report the same domain, so use it to verify what you
	// connected to, never to select among copies. A knowledge base that commits
	// no project file declares none, and is refused with browse:kb-failed.
	Domain string `json:"domain"`
	// GitBranch The working tree's current git branch. Absent when the knowledge
	// base does not sync git (`git.sync` in its committed project file), and
	// when its tree is not a git checkout.
	GitBranch *string `json:"gitBranch,omitempty"`
}

// KbEndpoint How a knowledge base is reached: a gateway over HTTP, or a
// knowledge base the host process has loaded. Told apart by `kind`. Only what
// builds a transport, or signs in at an issuer, reads it.
type KbEndpoint struct {
	union[KbEndpointMember]
}

// KbEndpointMember is a member of KbEndpoint: HttpEndpoint, LocalEndpoint.
type KbEndpointMember interface {
	memberOfKbEndpoint()
}

// Discriminator is the `kind` this value states.
func (u KbEndpoint) Discriminator() (string, error) { return u.stated("kind") }

// Member is the member this value is: the one whose schema admits it.
func (u KbEndpoint) Member() (any, error) { return u.member("KbEndpoint", kbEndpointMembers) }

// kbEndpointMembers is what each member of KbEndpoint admits, and how a value
// of it is read.
var kbEndpointMembers = []unionMember{
	{"HttpEndpoint", readAs[HttpEndpoint], []signature{{kind: objectKind, required: []string{"kind", "host", "port", "protocol"}, fixed: []fixedValues{{"kind", []any{"http"}}, {"protocol", []any{"http", "https"}}}}}},
	{"LocalEndpoint", readAs[LocalEndpoint], []signature{{kind: objectKind, required: []string{"kind", "kbId"}, fixed: []fixedValues{{"kind", []any{"local"}}}}}},
}

// KbIdentity A knowledge base's committed identity (`project.name` and
// `site.domain` in its project file), as a service's document names the
// knowledge base it serves. Its telemetry names it by its DID (`xynolog.kb`,
// definitions/tables/service_telemetry/telemetry.ml).
type KbIdentity struct {
	// Name Its name. The gateway publishes it as its resource metadata's
	// `resource_name`.
	Name string `json:"name"`
	// Domain Its did:web domain: its permanent identity, the source of the
	// audience its tokens must carry, and the authority its people and agents
	// are named under.
	Domain string `json:"domain"`
}

// KbIdentityConflict A different knowledge base answers at a registered
// address. Both dids, because neither alone says what to do: a person has to
// recognise which knowledge base they registered and which one answers. What
// the session's signals raise (definitions/tables/client/surface.ml's
// `sessionSignals`).
type KbIdentityConflict struct {
	// ExpectedDid The did the entry records.
	ExpectedDid KbDid `json:"expectedDid"`
	// ObservedDid The did the knowledge base that answered reported.
	ObservedDid KbDid `json:"observedDid"`
}

// KbPlacement Where a knowledge base's stack runs: on this machine (local),
// or in a GitHub codespace whose knowledge base is forwarded here
// (codespace).
type KbPlacement string

// The values of KbPlacement.
const (
	KbPlacementLocal     KbPlacement = "local"
	KbPlacementCodespace KbPlacement = "codespace"
)

// Valid is whether e is one of KbPlacement's values.
func (e KbPlacement) Valid() bool {
	switch e {
	case KbPlacementLocal, KbPlacementCodespace:
		return true
	}
	return false
}

// KbRead When a knowledge base last described itself, and what it said beyond
// its name. A client shows it as current only while a session to the
// knowledge base is live, and as of `at` otherwise.
type KbRead struct {
	// At When the description arrived.
	At string `json:"at"`
	// GitBranch The branch of the knowledge base's working tree then. Absent
	// when the working tree was not a git checkout.
	GitBranch *string `json:"gitBranch,omitempty"`
}

// KbReadKind What reading the active knowledge base against its entry
// concluded.
type KbReadKind string

// The values of KbReadKind.
const (
	KbReadKindRecorded  KbReadKind = "recorded"
	KbReadKindConflict  KbReadKind = "conflict"
	KbReadKindNoVerdict KbReadKind = "no-verdict"
)

// Valid is whether e is one of KbReadKind's values.
func (e KbReadKind) Valid() bool {
	switch e {
	case KbReadKindRecorded, KbReadKindConflict, KbReadKindNoVerdict:
		return true
	}
	return false
}

// KbReadVerdict What a knowledge base said when it was asked to describe
// itself, read against the entry it was asked as.
type KbReadVerdict struct {
	union[KbReadVerdictMember]
}

// KbReadVerdictMember is a member of KbReadVerdict: KbReadVerdictRecorded,
// KbReadVerdictConflict, KbReadVerdictNoVerdict.
type KbReadVerdictMember interface {
	memberOfKbReadVerdict()
}

// Discriminator is the `kind` this value states.
func (u KbReadVerdict) Discriminator() (string, error) { return u.stated("kind") }

// Member is the member this value is: the one whose schema admits it.
func (u KbReadVerdict) Member() (any, error) { return u.member("KbReadVerdict", kbReadVerdictMembers) }

// kbReadVerdictMembers is what each member of KbReadVerdict admits, and how a
// value of it is read.
var kbReadVerdictMembers = []unionMember{
	{"KbReadVerdictRecorded", readAs[KbReadVerdictRecorded], []signature{{kind: objectKind, required: []string{"kind"}, allowed: []string{"kind"}, fixed: []fixedValues{{"kind", []any{"recorded"}}}}}},
	{"KbReadVerdictConflict", readAs[KbReadVerdictConflict], []signature{{kind: objectKind, required: []string{"kind", "observedDid", "observedName"}, allowed: []string{"kind", "observedDid", "observedName"}, fixed: []fixedValues{{"kind", []any{"conflict"}}}}}},
	{"KbReadVerdictNoVerdict", readAs[KbReadVerdictNoVerdict], []signature{{kind: objectKind, required: []string{"kind"}, allowed: []string{"kind"}, fixed: []fixedValues{{"kind", []any{"no-verdict"}}}}}},
}

// KbReadVerdictConflict A different knowledge base answered. Its did and the
// name it gave itself are here and nowhere else: the entry is as it was.
type KbReadVerdictConflict struct {
	// Kind What reading the active knowledge base against its entry concluded.
	Kind KbReadVerdictConflictKind `json:"kind"`
	// ObservedDid The did the knowledge base that answered reported.
	ObservedDid KbDid `json:"observedDid"`
	// ObservedName The name the knowledge base that answered gave itself.
	ObservedName string `json:"observedName"`
}

func (KbReadVerdictConflict) memberOfKbReadVerdict() {}
func (KbReadVerdictConflict) told() (string, string) { return "kind", "conflict" }

// KbReadVerdictConflictKind What reading the active knowledge base against
// its entry concluded.
type KbReadVerdictConflictKind string

// The values of KbReadVerdictConflictKind.
const (
	KbReadVerdictConflictKindConflict KbReadVerdictConflictKind = "conflict"
)

// Valid is whether e is one of KbReadVerdictConflictKind's values.
func (e KbReadVerdictConflictKind) Valid() bool {
	switch e {
	case KbReadVerdictConflictKindConflict:
		return true
	}
	return false
}

// KbReadVerdictNoVerdict It did not answer, or could not say who it is.
// Evidence of nothing.
type KbReadVerdictNoVerdict struct {
	// Kind What reading the active knowledge base against its entry concluded.
	Kind KbReadVerdictNoVerdictKind `json:"kind"`
}

func (KbReadVerdictNoVerdict) memberOfKbReadVerdict() {}
func (KbReadVerdictNoVerdict) told() (string, string) { return "kind", "no-verdict" }

// KbReadVerdictNoVerdictKind What reading the active knowledge base against
// its entry concluded.
type KbReadVerdictNoVerdictKind string

// The values of KbReadVerdictNoVerdictKind.
const (
	KbReadVerdictNoVerdictKindNoVerdict KbReadVerdictNoVerdictKind = "no-verdict"
)

// Valid is whether e is one of KbReadVerdictNoVerdictKind's values.
func (e KbReadVerdictNoVerdictKind) Valid() bool {
	switch e {
	case KbReadVerdictNoVerdictKindNoVerdict:
		return true
	}
	return false
}

// KbReadVerdictRecorded It answered as that entry, and its name and branch
// are on the entry now.
type KbReadVerdictRecorded struct {
	// Kind What reading the active knowledge base against its entry concluded.
	Kind KbReadVerdictRecordedKind `json:"kind"`
}

func (KbReadVerdictRecorded) memberOfKbReadVerdict() {}
func (KbReadVerdictRecorded) told() (string, string) { return "kind", "recorded" }

// KbReadVerdictRecordedKind What reading the active knowledge base against
// its entry concluded.
type KbReadVerdictRecordedKind string

// The values of KbReadVerdictRecordedKind.
const (
	KbReadVerdictRecordedKindRecorded KbReadVerdictRecordedKind = "recorded"
)

// Valid is whether e is one of KbReadVerdictRecordedKind's values.
func (e KbReadVerdictRecordedKind) Valid() bool {
	switch e {
	case KbReadVerdictRecordedKindRecorded:
		return true
	}
	return false
}

// KbSessionStatus What the credential stored for a knowledge base says, read
// without asking anyone: `authenticated`, a token is stored and has not
// expired; `expired`, a token is stored and has expired; `signed-out`,
// nothing is stored.
type KbSessionStatus string

// The values of KbSessionStatus.
const (
	KbSessionStatusAuthenticated KbSessionStatus = "authenticated"
	KbSessionStatusExpired       KbSessionStatus = "expired"
	KbSessionStatusSignedOut     KbSessionStatus = "signed-out"
)

// Valid is whether e is one of KbSessionStatus's values.
func (e KbSessionStatus) Valid() bool {
	switch e {
	case KbSessionStatusAuthenticated, KbSessionStatusExpired, KbSessionStatusSignedOut:
		return true
	}
	return false
}

// KbTarget Where to connect to a knowledge base: an endpoint, and the labels
// a client keeps of it. It carries no identity: which knowledge base answers
// at an address is known only once it has been reached with a token and
// asked, so a target is what every caller can build before then, and a
// session's whole input. A client keeps it locally; it is never sent.
type KbTarget struct {
	// Id The key the client stores a session's credentials under. Two sessions
	// that share one storage have two ids, or each overwrites the other's
	// tokens. Whoever builds the target chooses it; none is made up.
	Id string `json:"id"`
	// Label What a person reads the knowledge base as. Once the knowledge base
	// has described itself, its own name.
	Label    string     `json:"label"`
	Endpoint KbEndpoint `json:"endpoint"`
}

// KnowledgeBase A registered knowledge base: a target, and what registering
// it took, the identity the knowledge base reported of itself when it was
// reached (`did`) among it. What a client's list of knowledge bases holds. A
// did says which knowledge base, not which running copy: a clone and a
// codespace of one repository are one knowledge base at two addresses and
// report one did. So an entry is looked up by its endpoint, and its did is
// what an answer is verified against; nothing selects by did. Its `label` and
// `lastRead` are written only from an answer that carried its did.
type KnowledgeBase struct {
	// Id The key the client stores a session's credentials under. Two sessions
	// that share one storage have two ids, or each overwrites the other's
	// tokens. Whoever builds the target chooses it; none is made up.
	Id string `json:"id"`
	// Label What a person reads the knowledge base as. Once the knowledge base
	// has described itself, its own name.
	Label    string     `json:"label"`
	Endpoint KbEndpoint `json:"endpoint"`
	// Did The did the knowledge base reported of itself.
	Did KbDid `json:"did"`
	// LastRead The last time the knowledge base described itself. Absent until
	// it has, in an answer that carried this entry's did.
	LastRead *KbRead `json:"lastRead,omitempty"`
}

// KnowledgeBaseFile One kind of file in a knowledge base's folder, as `files`
// in definitions/tables/archivist/layout.ml lists them: where a file of the
// kind is, what it holds, who writes it, and whether it may change.
type KnowledgeBaseFile struct {
	// What What a file of the kind is, in prose.
	What string `json:"what"`
	// Path Its whole path from the root of the working tree, `/`-separated. What
	// fills each part in braces is in the table's `holes`.
	Path string `json:"path"`
	// ShardedBy The key whose shard is in the path: the id of the resource or of
	// the conversation it is filed by, or a principal's DID. Absent where the
	// path has no shard.
	ShardedBy *KnowledgeBaseFileShardedBy `json:"shardedBy,omitempty"`
	// Encoding How its bytes are read. `yaml` and `json`: one value.
	// `jsonLines`: one value to a line, compact JSON, each line ended by a
	// single newline. `text`: UTF-8. `bytes`: as the event that records the file
	// says, by its media type.
	Encoding KnowledgeBaseFileEncoding `json:"encoding"`
	// Schema The schema its value is, or each line's. Absent where it holds no
	// value: where it is `text` or `bytes`.
	Schema any `json:"schema,omitempty"`
	// WrittenBy `archivist`: the Archivist, and nobody else. `person`: a person,
	// by hand or with a tool of theirs.
	WrittenBy KnowledgeBaseFileWrittenBy `json:"writtenBy"`
	// Change Whether a file that is there may change. `appended`: it grows, and
	// what is in it stays. `writtenOver`: a later one takes its place. `never`:
	// what is recorded of it is so for good, and other bytes in its place are a
	// crash's or a hand's.
	Change KnowledgeBaseFileChange `json:"change"`
	// Required Whether a folder without one is no knowledge base's.
	Required bool `json:"required"`
}

// KnowledgeBaseFileChange Whether a file that is there may change.
// `appended`: it grows, and what is in it stays. `writtenOver`: a later one
// takes its place. `never`: what is recorded of it is so for good, and other
// bytes in its place are a crash's or a hand's.
type KnowledgeBaseFileChange string

// The values of KnowledgeBaseFileChange.
const (
	KnowledgeBaseFileChangeAppended    KnowledgeBaseFileChange = "appended"
	KnowledgeBaseFileChangeWrittenOver KnowledgeBaseFileChange = "writtenOver"
	KnowledgeBaseFileChangeNever       KnowledgeBaseFileChange = "never"
)

// Valid is whether e is one of KnowledgeBaseFileChange's values.
func (e KnowledgeBaseFileChange) Valid() bool {
	switch e {
	case KnowledgeBaseFileChangeAppended, KnowledgeBaseFileChangeWrittenOver, KnowledgeBaseFileChangeNever:
		return true
	}
	return false
}

// KnowledgeBaseFileEncoding How its bytes are read. `yaml` and `json`: one
// value. `jsonLines`: one value to a line, compact JSON, each line ended by a
// single newline. `text`: UTF-8. `bytes`: as the event that records the file
// says, by its media type.
type KnowledgeBaseFileEncoding string

// The values of KnowledgeBaseFileEncoding.
const (
	KnowledgeBaseFileEncodingYaml      KnowledgeBaseFileEncoding = "yaml"
	KnowledgeBaseFileEncodingJson      KnowledgeBaseFileEncoding = "json"
	KnowledgeBaseFileEncodingJsonLines KnowledgeBaseFileEncoding = "jsonLines"
	KnowledgeBaseFileEncodingText      KnowledgeBaseFileEncoding = "text"
	KnowledgeBaseFileEncodingBytes     KnowledgeBaseFileEncoding = "bytes"
)

// Valid is whether e is one of KnowledgeBaseFileEncoding's values.
func (e KnowledgeBaseFileEncoding) Valid() bool {
	switch e {
	case KnowledgeBaseFileEncodingYaml, KnowledgeBaseFileEncodingJson, KnowledgeBaseFileEncodingJsonLines, KnowledgeBaseFileEncodingText, KnowledgeBaseFileEncodingBytes:
		return true
	}
	return false
}

// KnowledgeBaseFileShardedBy The key whose shard is in the path: the id of
// the resource or of the conversation it is filed by, or a principal's DID.
// Absent where the path has no shard.
type KnowledgeBaseFileShardedBy string

// The values of KnowledgeBaseFileShardedBy.
const (
	KnowledgeBaseFileShardedByResourceId     KnowledgeBaseFileShardedBy = "resourceId"
	KnowledgeBaseFileShardedByConversationId KnowledgeBaseFileShardedBy = "conversationId"
	KnowledgeBaseFileShardedByPrincipalDid   KnowledgeBaseFileShardedBy = "principalDid"
)

// Valid is whether e is one of KnowledgeBaseFileShardedBy's values.
func (e KnowledgeBaseFileShardedBy) Valid() bool {
	switch e {
	case KnowledgeBaseFileShardedByResourceId, KnowledgeBaseFileShardedByConversationId, KnowledgeBaseFileShardedByPrincipalDid:
		return true
	}
	return false
}

// KnowledgeBaseFileWrittenBy `archivist`: the Archivist, and nobody else.
// `person`: a person, by hand or with a tool of theirs.
type KnowledgeBaseFileWrittenBy string

// The values of KnowledgeBaseFileWrittenBy.
const (
	KnowledgeBaseFileWrittenByArchivist KnowledgeBaseFileWrittenBy = "archivist"
	KnowledgeBaseFileWrittenByPerson    KnowledgeBaseFileWrittenBy = "person"
)

// Valid is whether e is one of KnowledgeBaseFileWrittenBy's values.
func (e KnowledgeBaseFileWrittenBy) Valid() bool {
	switch e {
	case KnowledgeBaseFileWrittenByArchivist, KnowledgeBaseFileWrittenByPerson:
		return true
	}
	return false
}

// KnowledgeBaseStatus One knowledge base's stack as xynolog status reads it:
// what it is, where it runs, and each of its own services. The services every
// knowledge base shares are reported once, in the snapshot's shared list.
type KnowledgeBaseStatus struct {
	// Name What the snapshot calls the knowledge base: the last segment of its
	// DID, or the whole DID where two would share one, or its key.
	Name string `json:"name"`
	// Key The knowledge base's key on this machine, which names its containers
	// and its state.
	Key string `json:"key"`
	// Recorded Whether a stack of it is recorded. When none is, its services are
	// found by name.
	Recorded  bool        `json:"recorded"`
	Placement KbPlacement `json:"placement"`
	// Root Its clone, for a local stack.
	Root *string `json:"root,omitempty"`
	// Repo owner/name GitHub slug — present for codespace placements, where the
	// repo is the stack's identity
	Repo *string `json:"repo,omitempty"`
	// Did The KB's did:web identifier, from its committed project file —
	// "did:web:" + its site.domain, verbatim. REQUIRED: a KB that declares no
	// domain has no identity to publish, and the launcher refuses to start it
	// rather than inventing or defaulting one. NOT unique on a machine: a did
	// names the knowledge base, not a running copy of it, so a local clone and a
	// codespace of the same repo legitimately share one and both are listed.
	// host:port is the unique field (at most one entry per address), so
	// consumers look up by ADDRESS and use the did to VERIFY that the copy they
	// reached is the KB they meant — an address alone cannot say which KB is
	// which, and an identity alone cannot say which copy.
	Did *KbDid `json:"did,omitempty"`
	// SiteName Human-readable site name from the KB's project file
	// (site.siteName), for display
	SiteName *string `json:"siteName,omitempty"`
	// IdentityError Why its identity could not be read from its clone, when it
	// could not.
	IdentityError *string `json:"identityError,omitempty"`
	// Kb The knowledge base at its address on this machine. Absent when no stack
	// of it is recorded, when it has no identity, when a codespace's is not
	// forwarded here, and when another stack holds the address.
	Kb *DiscoveredKB `json:"kb,omitempty"`
	// Runtime The runtime its record names.
	Runtime *Runtime `json:"runtime,omitempty"`
	// StartsUnder The runtime a start of it that names none would use: the one
	// its record names, else the machine's choice (runtimes.status's chosen).
	// Absent for a codespace's, and when there is none.
	StartsUnder *Runtime `json:"startsUnder,omitempty"`
	// Gateway The base URL of its gateway, from its record.
	Gateway *string `json:"gateway,omitempty"`
	// SecretStore Where the values the launcher generates for it are kept, as
	// xynolog settings secret-store describes it.
	SecretStore *string `json:"secretStore,omitempty"`
	// Lan This machine's address on the network, when the stack is started with
	// network lan.
	Lan *string `json:"lan,omitempty"`
	// Starting Whether a xynolog start of it holds its start lock: its services
	// are not ready, whatever they report.
	Starting bool     `json:"starting"`
	Session  *Session `json:"session,omitempty"`
	// Healthy Whether each of its counted services, and the issuer it signs in
	// at, answers.
	Healthy bool `json:"healthy"`
	// Services Its own services, group by group, then the issuer it signs in at.
	// Empty for a codespace's, whose services its own launcher reports.
	Services []ServiceStatus `json:"services"`
	// Workload The ledger and job queue readings the launcher can attribute to
	// this knowledge base. A missing reading means the Collector has not
	// reported that metric, not that its value is zero.
	Workload *WorkloadStatus `json:"workload,omitempty"`
}

// MarshalJSON writes v, each list its schema requires that Go holds as nil
// written as the empty list.
func (v KnowledgeBaseStatus) MarshalJSON() ([]byte, error) {
	type written KnowledgeBaseStatus
	v.Services = listOf(v.Services)
	return json.Marshal(written(v))
}

// KnowledgeGraph Knowledge graph gathered for an LLM context — a shared
// backbone in which resources AND annotations are typed nodes, connected by
// typed (optionally bidirectional) edges. The flat views the matcher and
// generation read, KnowledgeGraphViews, are derived from these nodes and
// edges.
type KnowledgeGraph struct {
	Nodes []KnowledgeGraphNodesItem `json:"nodes"`
	Edges []KnowledgeGraphEdgesItem `json:"edges"`
	// Truncated Whether one of the graph's bounds kept something within the
	// depth asked for out of it: the most nodes it holds, 500; the most edges,
	// 1000; or, beyond the first link out, the most resource nodes, 200.
	// Present, and true, only then
	Truncated *bool `json:"truncated,omitempty"`
}

// MarshalJSON writes v, each list its schema requires that Go holds as nil
// written as the empty list.
func (v KnowledgeGraph) MarshalJSON() ([]byte, error) {
	type written KnowledgeGraph
	v.Nodes = listOf(v.Nodes)
	v.Edges = listOf(v.Edges)
	return json.Marshal(written(v))
}

type KnowledgeGraphEdgesItem struct {
	Source string `json:"source"`
	Target string `json:"target"`
	// Type Edge kind: `annotation-of` (an annotation → the resource it lives
	// on), `cites` (a citing linking annotation → the focal resource), or `link`
	// (a resource → a resource it links to)
	Type string `json:"type"`
	// Bidirectional Whether the connection goes both ways. Absent on a `link`
	// edge found through what cites a resource, which says nothing of the way
	// back
	Bidirectional *bool           `json:"bidirectional,omitempty"`
	Metadata      *map[string]any `json:"metadata,omitempty"`
}

type KnowledgeGraphNodesItem struct {
	union[KnowledgeGraphNodesItemMember]
}

// KnowledgeGraphNodesItemMember is a member of KnowledgeGraphNodesItem:
// GraphResourceNode, GraphAnnotationNode.
type KnowledgeGraphNodesItemMember interface {
	memberOfKnowledgeGraphNodesItem()
}

// Discriminator is the `type` this value states.
func (u KnowledgeGraphNodesItem) Discriminator() (string, error) { return u.stated("type") }

// Member is the member this value is: the one whose schema admits it.
func (u KnowledgeGraphNodesItem) Member() (any, error) {
	return u.member("KnowledgeGraphNodesItem", knowledgeGraphNodesItemMembers)
}

// knowledgeGraphNodesItemMembers is what each member of
// KnowledgeGraphNodesItem admits, and how a value of it is read.
var knowledgeGraphNodesItemMembers = []unionMember{
	{"GraphResourceNode", readAs[GraphResourceNode], []signature{{kind: objectKind, required: []string{"id", "type", "label"}, fixed: []fixedValues{{"type", []any{"resource"}}}}}},
	{"GraphAnnotationNode", readAs[GraphAnnotationNode], []signature{{kind: objectKind, required: []string{"id", "type", "label", "annotation"}, fixed: []fixedValues{{"type", []any{"annotation"}}}}}},
}

// KnowledgeGraphViews The flat views of a knowledge graph's main resource:
// what it is connected to, which resources cite it, and the entity types of
// the other annotations on it. No message carries them: each reader derives
// them from the graph, as definitions/tables/librarian/derive_views_cases.ml
// states.
type KnowledgeGraphViews struct {
	// Connections One for each edge from the main resource that is no citation,
	// in the order of the edges.
	Connections []GraphConnection `json:"connections"`
	// CitedBy One for each resource that cites the main resource, in the order
	// of its first citation.
	CitedBy []GraphCiter `json:"citedBy"`
	// CitedByCount How many resources cite the main resource.
	CitedByCount int `json:"citedByCount"`
	// SiblingEntityTypes The entity types of the annotations on the main
	// resource but the focal one, each once, in the order they are first stated.
	SiblingEntityTypes []string `json:"siblingEntityTypes"`
}

// MarshalJSON writes v, each list its schema requires that Go holds as nil
// written as the empty list.
func (v KnowledgeGraphViews) MarshalJSON() ([]byte, error) {
	type written KnowledgeGraphViews
	v.Connections = listOf(v.Connections)
	v.CitedBy = listOf(v.CitedBy)
	v.SiblingEntityTypes = listOf(v.SiblingEntityTypes)
	return json.Marshal(written(v))
}

// KnowledgeIndex What a knowledge base's record is indexed into, and the
// services that keep and read the indexes: the Weaver's graph, the Smelter's
// vectors, and the Librarian that answers from them. Each can be rebuilt from
// the record.
type KnowledgeIndex struct {
	ApiVersion StackApiVersion    `json:"apiVersion"`
	Kind       KnowledgeIndexKind `json:"kind"`
	Metadata   Metadata           `json:"metadata"`
	// Spec The indexes, the services that keep and read them, and the knowledge
	// base they index.
	Spec KnowledgeIndexSpec `json:"spec"`
}

type KnowledgeIndexKind string

// The values of KnowledgeIndexKind.
const (
	KnowledgeIndexKindKnowledgeIndex KnowledgeIndexKind = "KnowledgeIndex"
)

// Valid is whether e is one of KnowledgeIndexKind's values.
func (e KnowledgeIndexKind) Valid() bool {
	switch e {
	case KnowledgeIndexKindKnowledgeIndex:
		return true
	}
	return false
}

// KnowledgeIndexSpec The indexes, the services that keep and read them, and
// the knowledge base they index.
type KnowledgeIndexSpec struct {
	// KnowledgeBase The name of the KnowledgeBase document whose record this
	// indexes.
	KnowledgeBase string   `json:"knowledgeBase"`
	LogLevel      LogLevel `json:"logLevel"`
	// Graph The graph store the Weaver writes and the Librarian reads. The
	// knowledge base's graph is in the database its DID names
	// (definitions/tables/graph/database_cases.ml): a Neo4j the launcher runs
	// makes it when it first starts, and one somebody else runs must already
	// hold it.
	Graph KnowledgeIndexSpecGraph `json:"graph"`
	// Vectors The vector store the Smelter writes and the Librarian reads: the
	// one the launcher runs for the knowledge bases on a machine, at `shared`;
	// one of the knowledge base's own the launcher runs, from `image` with
	// `resources`; or somebody else's, at `external`. Exactly one of the three.
	Vectors KnowledgeIndexSpecVectors `json:"vectors"`
	// Embedding The model that turns text into vectors. Vectors made by one
	// model are not comparable with another's, so the model is the index's.
	Embedding KnowledgeIndexSpecEmbedding `json:"embedding"`
	// Librarian The Librarian: it answers gathers and searches from the indexes.
	Librarian KnowledgeIndexSpecLibrarian `json:"librarian"`
	// Smelter The Smelter: it writes the vectors.
	Smelter KnowledgeIndexSpecSmelter `json:"smelter"`
	// Weaver The Weaver: it writes the graph.
	Weaver KnowledgeIndexSpecWeaver `json:"weaver"`
}

// KnowledgeIndexSpecEmbedding The model that turns text into vectors. Vectors
// made by one model are not comparable with another's, so the model is the
// index's.
type KnowledgeIndexSpecEmbedding struct {
	// Type Who serves the model: `ollama`, or `voyage`.
	Type string `json:"type"`
	// Model The model, as its provider names it.
	Model string `json:"model"`
	// Chunking How a text is cut before it is embedded.
	Chunking KnowledgeIndexSpecEmbeddingChunking `json:"chunking"`
	// Endpoint Where the provider's API is reached. The shared Ollama is stated
	// by no endpoint.
	Endpoint *string    `json:"endpoint,omitempty"`
	ApiKey   *SecretRef `json:"apiKey,omitempty"`
}

// KnowledgeIndexSpecEmbeddingChunking How a text is cut before it is
// embedded.
type KnowledgeIndexSpecEmbeddingChunking struct {
	// ChunkSize The size of a piece.
	ChunkSize int `json:"chunkSize"`
	// Overlap How much of one piece the next repeats.
	Overlap int `json:"overlap"`
}

// KnowledgeIndexSpecGraph The graph store the Weaver writes and the Librarian
// reads. The knowledge base's graph is in the database its DID names
// (definitions/tables/graph/database_cases.ml): a Neo4j the launcher runs
// makes it when it first starts, and one somebody else runs must already hold
// it.
type KnowledgeIndexSpecGraph struct {
	// Type The graph store's driver: `neo4j`.
	Type string `json:"type"`
	// Username The user the services sign in to the store as.
	Username  string     `json:"username"`
	Image     *Image     `json:"image,omitempty"`
	Resources *Resources `json:"resources,omitempty"`
	// External A graph store somebody else runs.
	External *KnowledgeIndexSpecGraphExternal `json:"external,omitempty"`
}

// KnowledgeIndexSpecGraphExternal A graph store somebody else runs.
type KnowledgeIndexSpecGraphExternal struct {
	Uri      Neo4jUri  `json:"uri"`
	Password SecretRef `json:"password"`
}

// KnowledgeIndexSpecLibrarian The Librarian: it answers gathers and searches
// from the indexes.
type KnowledgeIndexSpecLibrarian struct {
	Image     Image     `json:"image"`
	Resources Resources `json:"resources"`
	// Gather How a gather waits.
	Gather KnowledgeIndexSpecLibrarianGather `json:"gather"`
	// Search What a search by meaning keeps.
	Search KnowledgeIndexSpecLibrarianSearch `json:"search"`
}

// KnowledgeIndexSpecLibrarianGather How a gather waits.
type KnowledgeIndexSpecLibrarianGather struct {
	// SettleTimeoutMs How long a gather waits for the Smelter to settle a
	// resource, in milliseconds.
	SettleTimeoutMs int `json:"settleTimeoutMs"`
}

// KnowledgeIndexSpecLibrarianSearch What a search by meaning keeps.
type KnowledgeIndexSpecLibrarianSearch struct {
	// SemanticFloor The least similarity a hit by meaning must have.
	SemanticFloor float64 `json:"semanticFloor"`
}

// KnowledgeIndexSpecSmelter The Smelter: it writes the vectors.
type KnowledgeIndexSpecSmelter struct {
	Image     Image     `json:"image"`
	Resources Resources `json:"resources"`
}

// KnowledgeIndexSpecVectors The vector store the Smelter writes and the
// Librarian reads: the one the launcher runs for the knowledge bases on a
// machine, at `shared`; one of the knowledge base's own the launcher runs,
// from `image` with `resources`; or somebody else's, at `external`. Exactly
// one of the three.
type KnowledgeIndexSpecVectors struct {
	// Type The vector store's driver: `qdrant`.
	Type string `json:"type"`
	// Shared The vector store the launcher runs for the knowledge bases on a
	// machine (the state home's VectorStore document). Each knowledge base keeps
	// its index in collections of its own there, so nothing is said of it here.
	Shared    *EmptyObject `json:"shared,omitempty"`
	Image     *Image       `json:"image,omitempty"`
	Resources *Resources   `json:"resources,omitempty"`
	// External A vector store somebody else runs, with the token each service
	// presents to it: the Smelter's may make, write and delete this knowledge
	// base's collections, and the Librarian's may read them.
	External *KnowledgeIndexSpecVectorsExternal `json:"external,omitempty"`
}

// KnowledgeIndexSpecVectorsExternal A vector store somebody else runs, with
// the token each service presents to it: the Smelter's may make, write and
// delete this knowledge base's collections, and the Librarian's may read
// them.
type KnowledgeIndexSpecVectorsExternal struct {
	// Host A host name or address the stack's containers can reach.
	Host string `json:"host"`
	// Port The port its REST API listens on.
	Port           int       `json:"port"`
	SmelterToken   SecretRef `json:"smelterToken"`
	LibrarianToken SecretRef `json:"librarianToken"`
}

// KnowledgeIndexSpecWeaver The Weaver: it writes the graph.
type KnowledgeIndexSpecWeaver struct {
	Image     Image     `json:"image"`
	Resources Resources `json:"resources"`
}

// LastEventIds Where a knowledge base's stream was: for each scope, a
// resource's id, the id of the last recorded event delivered on it.
type LastEventIds map[ResourceId]PersistedEventId

// LeanAxioms What of Lean's a case that Lean writes is there for:
// declarations of lean/, by their names. An implementation that fails the
// case has one of these wrong. Each case of a table that Lean writes states
// them.
type LeanAxioms []string

// LibrarianAnswerFormats definitions/tables/librarian/answer_formats.ml: the
// element of the array each prompt that asks for elements asks a model for.
type LibrarianAnswerFormats struct {
	// Comment The rule the table states, in prose.
	Comment string                              `json:"$comment"`
	Formats []LibrarianAnswerFormatsFormatsItem `json:"formats"`
}

// MarshalJSON writes v, each list its schema requires that Go holds as nil
// written as the empty list.
func (v LibrarianAnswerFormats) MarshalJSON() ([]byte, error) {
	type written LibrarianAnswerFormats
	v.Formats = listOf(v.Formats)
	return json.Marshal(written(v))
}

type LibrarianAnswerFormatsFormatsItem struct {
	// Name A prompt that asks for elements, as
	// definitions/tables/librarian/prompt_cases.ml's `elements` names it.
	Name string `json:"name"`
	// About What an element is, in prose.
	About string `json:"about"`
	// Element The JSON Schema of one element of the answer.
	Element any `json:"element"`
}

// LibrarianConfig Everything a Librarian reads at boot: nothing in it is
// defaulted by the Librarian. Whoever starts a Librarian writes it, from the
// knowledge base's stack documents, and the Librarian reads it from the path
// its `--config` flag names. This schema is the contract, and a Librarian
// needs no launcher. Started without `--config`, or with a path that names no
// file, the Librarian refuses to start and says which. No secret is a value
// here: the graph database's password, an embedding provider's key and a
// model provider's key are each named by the environment variable that holds
// it, and the Librarian's own service account is `XYNOLOG_OIDC_CLIENT_ID` and
// `XYNOLOG_OIDC_CLIENT_SECRET` in its environment. A document that is not
// this schema's is refused at boot, by its first fault
// (definitions/tables/service_environment/boot_refusals.ml's `invalid`).
type LibrarianConfig struct {
	Kb KbIdentity `json:"kb"`
	// GatewayUrl The URL the Librarian reaches the gateway at: its route to the
	// bus.
	GatewayUrl string `json:"gatewayUrl"`
	// Identity The issuer the Librarian's service account signs in at.
	Identity ServiceIdentity `json:"identity"`
	// Archivist Where the Archivist listens. The Librarian reads a resource's
	// bytes from it, as its service account.
	Archivist ServiceAddress        `json:"archivist"`
	Graph     GraphConfig           `json:"graph"`
	Vectors   VectorsConfig         `json:"vectors"`
	Embedding EmbeddingConfig       `json:"embedding"`
	Matcher   LibrarianEngineConfig `json:"matcher"`
	Gatherer  LibrarianEngineConfig `json:"gatherer"`
	// ModelCatalogue The path of a model catalogue file: what each model of a
	// provider can take, for the providers whose own APIs do not say (`google`,
	// `openai`, `together`). A Librarian whose matcher or gatherer is of one of
	// those providers refuses to start where the file cannot be read, and where
	// it states nothing of that model. A Librarian with no such model does not
	// read it.
	ModelCatalogue string `json:"modelCatalogue"`
	// Gather The bound on a gather.
	Gather LibrarianConfigGather `json:"gather"`
	// Search The bound on a search by meaning.
	Search LibrarianConfigSearch `json:"search"`
	// Port The port the Librarian answers `/health` on.
	Port      int       `json:"port"`
	LogLevel  LogLevel  `json:"logLevel"`
	LogFormat LogFormat `json:"logFormat"`
}

// LibrarianConfigGather The bound on a gather.
type LibrarianConfigGather struct {
	// SettleTimeoutMs How long one request waits for the Smelter, in
	// milliseconds: for the text of a resource whose text is derived, and, in a
	// gather around a resource, for its decision on the resource, before the
	// request is answered without the text or the similar passages.
	SettleTimeoutMs int `json:"settleTimeoutMs"`
}

// LibrarianConfigSearch The bound on a search by meaning.
type LibrarianConfigSearch struct {
	// SemanticFloor The least similarity a hit by meaning must have.
	SemanticFloor float64 `json:"semanticFloor"`
}

// LibrarianEngineConfig The engine a Librarian actor asks: which it is, and
// where its provider is reached.
type LibrarianEngineConfig struct {
	Engine Engine `json:"engine"`
	// BaseUrl The address the provider's API is reached at.
	BaseUrl string `json:"baseUrl"`
	// ApiKeyEnv The environment variable holding the provider's API key, for a
	// provider that takes one (definitions/tables/inference/provider_keys.ml):
	// required for one that always does.
	ApiKeyEnv *string `json:"apiKeyEnv,omitempty"`
}

// LibrarianFollowed definitions/tables/librarian/followed.ml: the signals a
// Librarian follows.
type LibrarianFollowed struct {
	// Comment The rule the table states, in prose.
	Comment string `json:"$comment"`
	// Signals Each signal the Librarian follows.
	Signals []string `json:"signals"`
}

// MarshalJSON writes v, each list its schema requires that Go holds as nil
// written as the empty list.
func (v LibrarianFollowed) MarshalJSON() ([]byte, error) {
	type written LibrarianFollowed
	v.Signals = listOf(v.Signals)
	return json.Marshal(written(v))
}

// LibrarianHealth The Librarian's health answer (LIBRARIAN.md § Health): six
// members, each from what the Librarian holds, for it asks nothing of the
// gateway, its stores or its models to answer. `status` is `ok` whenever it
// answers, and says what else is so in the members beside it. Its port opens
// last, after it has begun to take requests from the bus, so a Librarian
// whose health answers has begun to answer.
type LibrarianHealth struct {
	Status LibrarianHealthStatus `json:"status"`
	// Kb The DID of the knowledge base it serves: the one its document names,
	// which that knowledge base said it is before the Librarian reached its
	// stores.
	Kb KbDid `json:"kb"`
	// Actors The two actors it runs, `matcher` and `gatherer`.
	Actors []LibrarianHealthActorsItem `json:"actors"`
	// Stream The state of its own stream of the bus, one of
	// definitions/tables/client/connection_states.ml's. Requests reach it while
	// it is `open`.
	Stream ConnectionState `json:"stream"`
	// Stores How the last thing it asked of each of its stores ended.
	Stores LibrarianHealthStores `json:"stores"`
	// Models How the last thing it asked of each of its models ended.
	Models LibrarianHealthModels `json:"models"`
}

// MarshalJSON writes v, each list its schema requires that Go holds as nil
// written as the empty list.
func (v LibrarianHealth) MarshalJSON() ([]byte, error) {
	type written LibrarianHealth
	v.Actors = listOf(v.Actors)
	return json.Marshal(written(v))
}

type LibrarianHealthActorsItem string

// The values of LibrarianHealthActorsItem.
const (
	LibrarianHealthActorsItemMatcher  LibrarianHealthActorsItem = "matcher"
	LibrarianHealthActorsItemGatherer LibrarianHealthActorsItem = "gatherer"
)

// Valid is whether e is one of LibrarianHealthActorsItem's values.
func (e LibrarianHealthActorsItem) Valid() bool {
	switch e {
	case LibrarianHealthActorsItemMatcher, LibrarianHealthActorsItemGatherer:
		return true
	}
	return false
}

// LibrarianHealthModels How the last thing it asked of each of its models
// ended.
type LibrarianHealthModels struct {
	// Embedding The model that makes the vector of a search's words, by its last
	// embedding.
	Embedding LibrarianModelAsked `json:"embedding"`
	// Matcher The model that scores the candidates of a reference, by its last
	// generation.
	Matcher LibrarianModelAsked `json:"matcher"`
	// Gatherer The model that writes what a gather and a summary carry, by its
	// last generation.
	Gatherer LibrarianModelAsked `json:"gatherer"`
}

type LibrarianHealthStatus string

// The values of LibrarianHealthStatus.
const (
	LibrarianHealthStatusOk LibrarianHealthStatus = "ok"
)

// Valid is whether e is one of LibrarianHealthStatus's values.
func (e LibrarianHealthStatus) Valid() bool {
	switch e {
	case LibrarianHealthStatusOk:
		return true
	}
	return false
}

// LibrarianHealthStores How the last thing it asked of each of its stores
// ended.
type LibrarianHealthStores struct {
	// Graph Its graph database.
	Graph LibrarianStoreAsked `json:"graph"`
	// Vectors Its vector index. One that says it has no such collection
	// answered.
	Vectors LibrarianStoreAsked `json:"vectors"`
}

// LibrarianMessages definitions/tables/librarian/messages.ml: the words of a
// Librarian's refusals to start on its document or its environment, of the
// failures it answers that are the Librarian's own, and of the messages it
// logs that a reader relies on.
type LibrarianMessages struct {
	// Comment The rule the table states, in prose.
	Comment string `json:"$comment"`
	// Boot Each refusal to start on its document or its environment, written in
	// definitions/tables/service_environment/boot_refusals.ml's `line`.
	Boot []WorkerMessagesBootItem `json:"boot"`
	// Failures Each failure of a request that is the Librarian's own, on the
	// request's failure channel.
	Failures []ArchivistMessagesUnsentItem `json:"failures"`
	// Logged Each message the Librarian logs that a reader of its output relies
	// on.
	Logged []SmelterMessagesLoggedItem `json:"logged"`
}

// MarshalJSON writes v, each list its schema requires that Go holds as nil
// written as the empty list.
func (v LibrarianMessages) MarshalJSON() ([]byte, error) {
	type written LibrarianMessages
	v.Boot = listOf(v.Boot)
	v.Failures = listOf(v.Failures)
	v.Logged = listOf(v.Logged)
	return json.Marshal(written(v))
}

// LibrarianModelAsked How the last thing a Librarian asked of one of its
// models ended (LIBRARIAN.md § Health): `unasked` of one it has asked nothing
// since it started.
type LibrarianModelAsked string

// The values of LibrarianModelAsked.
const (
	LibrarianModelAskedUnasked  LibrarianModelAsked = "unasked"
	LibrarianModelAskedAnswered LibrarianModelAsked = "answered"
	LibrarianModelAskedFailed   LibrarianModelAsked = "failed"
)

// Valid is whether e is one of LibrarianModelAsked's values.
func (e LibrarianModelAsked) Valid() bool {
	switch e {
	case LibrarianModelAskedUnasked, LibrarianModelAskedAnswered, LibrarianModelAskedFailed:
		return true
	}
	return false
}

// LibrarianPlaces definitions/tables/librarian/places.ml: how many requests
// of one channel a Librarian answers at once, and how many wait.
type LibrarianPlaces struct {
	// Comment The rule the table states, in prose.
	Comment string `json:"$comment"`
	// Requests Each request the two bounds are of: each has places of its own.
	Requests []string `json:"requests"`
	// AtOnce How many requests of one channel are answered at once, at most.
	AtOnce int `json:"atOnce"`
	// Waiting How many requests of one channel wait, at most, beside those being
	// answered.
	Waiting int `json:"waiting"`
}

// MarshalJSON writes v, each list its schema requires that Go holds as nil
// written as the empty list.
func (v LibrarianPlaces) MarshalJSON() ([]byte, error) {
	type written LibrarianPlaces
	v.Requests = listOf(v.Requests)
	return json.Marshal(written(v))
}

type LibrarianPromptScore struct {
	Candidate float64 `json:"candidate"`
	Score     float64 `json:"score"`
}

type LibrarianPromptSuggestion struct {
	Suggestion string `json:"suggestion"`
}

// LibrarianStoreAsked How the last thing a Librarian asked of one of its
// stores ended (LIBRARIAN.md § Health). Reaching a store at its start is such
// a thing, so none is ever unasked.
type LibrarianStoreAsked string

// The values of LibrarianStoreAsked.
const (
	LibrarianStoreAskedAnswered LibrarianStoreAsked = "answered"
	LibrarianStoreAskedFailed   LibrarianStoreAsked = "failed"
)

// Valid is whether e is one of LibrarianStoreAsked's values.
func (e LibrarianStoreAsked) Valid() bool {
	switch e {
	case LibrarianStoreAskedAnswered, LibrarianStoreAskedFailed:
		return true
	}
	return false
}

// LimitRefusal An ErrorResponse that names, in `code`, the limit the request
// met.
type LimitRefusal struct {
	// Error What went wrong, in a sentence.
	Error string `json:"error"`
	// Code `streams`: the principal already holds as many streams as its
	// coefficient of `x-xynolog-limits.streamsPerPrincipal` allows. `emit-rate`:
	// the principal's emits have used its bucket, whose rate and burst are its
	// coefficient of `x-xynolog-limits.emitsPerPrincipal`, per gateway process.
	// `unanswered-requests`: the client already awaits as many replies as
	// `BusSubscribeRequest.pendingReplies` may name. `capacity`: the gateway
	// holds as many queued bytes as it can. `refusal-rate`: the request's
	// credential was refused, and the requests its holder has had refused have
	// used their allowance; it answers only a request whose token has already
	// failed verification, so it says what a 401 says, and a client that can
	// renew its token renews it and sends the request again rather than waiting
	// (contract/TRANSPORT-CONTRACT.md § A refused credential).
	Code LimitRefusalCode `json:"code"`
	// Hint What the caller can do about it, when there is something to say.
	Hint    *string `json:"hint,omitempty"`
	Details any     `json:"details,omitempty"`
}

// LimitRefusalCode `streams`: the principal already holds as many streams as
// its coefficient of `x-xynolog-limits.streamsPerPrincipal` allows.
// `emit-rate`: the principal's emits have used its bucket, whose rate and
// burst are its coefficient of `x-xynolog-limits.emitsPerPrincipal`, per
// gateway process. `unanswered-requests`: the client already awaits as many
// replies as `BusSubscribeRequest.pendingReplies` may name. `capacity`: the
// gateway holds as many queued bytes as it can. `refusal-rate`: the request's
// credential was refused, and the requests its holder has had refused have
// used their allowance; it answers only a request whose token has already
// failed verification, so it says what a 401 says, and a client that can
// renew its token renews it and sends the request again rather than waiting
// (contract/TRANSPORT-CONTRACT.md § A refused credential).
type LimitRefusalCode string

// The values of LimitRefusalCode.
const (
	LimitRefusalCodeStreams            LimitRefusalCode = "streams"
	LimitRefusalCodeEmitRate           LimitRefusalCode = "emit-rate"
	LimitRefusalCodeUnansweredRequests LimitRefusalCode = "unanswered-requests"
	LimitRefusalCodeCapacity           LimitRefusalCode = "capacity"
	LimitRefusalCodeRefusalRate        LimitRefusalCode = "refusal-rate"
)

// Valid is whether e is one of LimitRefusalCode's values.
func (e LimitRefusalCode) Valid() bool {
	switch e {
	case LimitRefusalCodeStreams, LimitRefusalCodeEmitRate, LimitRefusalCodeUnansweredRequests, LimitRefusalCodeCapacity, LimitRefusalCodeRefusalRate:
		return true
	}
	return false
}

// LimitRefusalValueCode `streams`: the principal already holds as many
// streams as its coefficient of `x-xynolog-limits.streamsPerPrincipal`
// allows. `emit-rate`: the principal's emits have used its bucket, whose rate
// and burst are its coefficient of `x-xynolog-limits.emitsPerPrincipal`, per
// gateway process. `unanswered-requests`: the client already awaits as many
// replies as `BusSubscribeRequest.pendingReplies` may name. `capacity`: the
// gateway holds as many queued bytes as it can. `refusal-rate`: the request's
// credential was refused, and the requests its holder has had refused have
// used their allowance; it answers only a request whose token has already
// failed verification, so it says what a 401 says, and a client that can
// renew its token renews it and sends the request again rather than waiting
// (contract/TRANSPORT-CONTRACT.md § A refused credential).
type LimitRefusalValueCode string

// The values of LimitRefusalValueCode.
const (
	LimitRefusalValueCodeStreams            LimitRefusalValueCode = "streams"
	LimitRefusalValueCodeEmitRate           LimitRefusalValueCode = "emit-rate"
	LimitRefusalValueCodeUnansweredRequests LimitRefusalValueCode = "unanswered-requests"
	LimitRefusalValueCodeCapacity           LimitRefusalValueCode = "capacity"
	LimitRefusalValueCodeRefusalRate        LimitRefusalValueCode = "refusal-rate"
)

// Valid is whether e is one of LimitRefusalValueCode's values.
func (e LimitRefusalValueCode) Valid() bool {
	switch e {
	case LimitRefusalValueCodeStreams, LimitRefusalValueCodeEmitRate, LimitRefusalValueCodeUnansweredRequests, LimitRefusalValueCodeCapacity, LimitRefusalValueCodeRefusalRate:
		return true
	}
	return false
}

// LinkingJobParams What a linking job takes: mentions of the named entity
// types are marked as references, each unresolved until it is bound to a
// resource.
type LinkingJobParams struct {
	Motivation LinkingJobParamsMotivation `json:"motivation"`
	// EntityTypes The entity types to find mentions of. Each is one the
	// knowledge base registers.
	EntityTypes []string `json:"entityTypes"`
	// IncludeDescriptiveReferences Whether a description that stands for an
	// entity ("the wily hero") counts as a mention of it, beside its name.
	IncludeDescriptiveReferences *bool `json:"includeDescriptiveReferences,omitempty"`
	// Language The language the annotations' own text is written in. BCP 47.
	Language *string `json:"language,omitempty"`
	// SourceLanguage The language of the resource being read. BCP 47.
	SourceLanguage *string `json:"sourceLanguage,omitempty"`
}

func (LinkingJobParams) memberOfMarkJobParams() {}
func (LinkingJobParams) told() (string, string) { return "motivation", "linking" }

// MarshalJSON writes v, each list its schema requires that Go holds as nil
// written as the empty list.
func (v LinkingJobParams) MarshalJSON() ([]byte, error) {
	type written LinkingJobParams
	v.EntityTypes = listOf(v.EntityTypes)
	return json.Marshal(written(v))
}

type LinkingJobParamsMotivation string

// The values of LinkingJobParamsMotivation.
const (
	LinkingJobParamsMotivationLinking LinkingJobParamsMotivation = "linking"
)

// Valid is whether e is one of LinkingJobParamsMotivation's values.
func (e LinkingJobParamsMotivation) Valid() bool {
	switch e {
	case LinkingJobParamsMotivationLinking:
		return true
	}
	return false
}

// ListConversationsResponse One page of the knowledge base's conversations.
type ListConversationsResponse struct {
	// Conversations The conversation with the latest turn first, and by id where
	// two were added to at one moment.
	Conversations []ConversationSummary `json:"conversations"`
	// Total How many conversations the request asks for in all, and not only on
	// this page.
	Total int `json:"total"`
	// Offset How many were passed over before this page, as the request stated.
	Offset int `json:"offset"`
	// Limit The limit the page was made with.
	Limit int `json:"limit"`
}

// MarshalJSON writes v, each list its schema requires that Go holds as nil
// written as the empty list.
func (v ListConversationsResponse) MarshalJSON() ([]byte, error) {
	type written ListConversationsResponse
	v.Conversations = listOf(v.Conversations)
	return json.Marshal(written(v))
}

type ListResourcesResponse struct {
	Resources []ResourceDescriptor `json:"resources"`
	Total     int                  `json:"total"`
	Offset    int                  `json:"offset"`
	Limit     int                  `json:"limit"`
}

// MarshalJSON writes v, each list its schema requires that Go holds as nil
// written as the empty list.
func (v ListResourcesResponse) MarshalJSON() ([]byte, error) {
	type written ListResourcesResponse
	v.Resources = listOf(v.Resources)
	return json.Marshal(written(v))
}

// LocalEndpoint A knowledge base the host process has loaded and reaches
// through a transport with no wire.
type LocalEndpoint struct {
	// Kind Discriminant: the endpoint is in the host process.
	Kind LocalEndpointKind `json:"kind"`
	// KbId Which loaded knowledge base, named by an id that means something to
	// the host process alone.
	KbId string `json:"kbId"`
}

func (LocalEndpoint) memberOfKbEndpoint()    {}
func (LocalEndpoint) told() (string, string) { return "kind", "local" }

// LocalEndpointKind Discriminant: the endpoint is in the host process.
type LocalEndpointKind string

// The values of LocalEndpointKind.
const (
	LocalEndpointKindLocal LocalEndpointKind = "local"
)

// Valid is whether e is one of LocalEndpointKind's values.
func (e LocalEndpointKind) Valid() bool {
	switch e {
	case LocalEndpointKindLocal:
		return true
	}
	return false
}

// LocalRoot A local root: a clone of a knowledge base on this machine,
// registered, with a stack recorded, or both.
type LocalRoot struct {
	// Placement Its stack runs on this machine.
	Placement LocalRootPlacement `json:"placement"`
	// Path The clone's path.
	Path string `json:"path"`
	// Present Whether the directory exists. A registered root whose directory is
	// gone is kept, and says so.
	Present bool `json:"present"`
	// Current How the control server's own directory selects it, when it does —
	// standing in it (cwd), or XYNOLOG_ROOT.
	Current *LocalRootCurrent `json:"current,omitempty"`
	// Registered Whether the registry (roots.json) records it.
	Registered bool `json:"registered"`
	// Recorded Whether a stack of it is recorded on this machine, whether or not
	// any of its containers run. status.snapshot says whether it runs.
	Recorded bool `json:"recorded"`
	// LastUsed When a command last used it, in RFC 3339, as the registry records
	// it.
	LastUsed *string `json:"lastUsed,omitempty"`
	// Did The KB's did:web identifier, from its committed project file —
	// "did:web:" + its site.domain, verbatim. REQUIRED: a KB that declares no
	// domain has no identity to publish, and the launcher refuses to start it
	// rather than inventing or defaulting one. NOT unique on a machine: a did
	// names the knowledge base, not a running copy of it, so a local clone and a
	// codespace of the same repo legitimately share one and both are listed.
	// host:port is the unique field (at most one entry per address), so
	// consumers look up by ADDRESS and use the did to VERIFY that the copy they
	// reached is the KB they meant — an address alone cannot say which KB is
	// which, and an identity alone cannot say which copy.
	Did *KbDid `json:"did,omitempty"`
	// SiteName Human-readable site name from the KB's project file
	// (site.siteName), for display
	SiteName *string `json:"siteName,omitempty"`
	// IdentityError Why its identity could not be read from its clone, when it
	// could not.
	IdentityError *string `json:"identityError,omitempty"`
	// Config The Inference document a start of it runs, as the registry records
	// it.
	Config *string `json:"config,omitempty"`
	// Configs When its directory is present: the Inference documents its clone
	// has, as start --config names them.
	Configs *[]string `json:"configs,omitempty"`
}

func (LocalRoot) memberOfRoot()          {}
func (LocalRoot) told() (string, string) { return "placement", "local" }

// LocalRootCurrent How the control server's own directory selects it, when it
// does — standing in it (cwd), or XYNOLOG_ROOT.
type LocalRootCurrent string

// The values of LocalRootCurrent.
const (
	LocalRootCurrentCwd         LocalRootCurrent = "cwd"
	LocalRootCurrentXynologRoot LocalRootCurrent = "xynolog-root"
)

// Valid is whether e is one of LocalRootCurrent's values.
func (e LocalRootCurrent) Valid() bool {
	switch e {
	case LocalRootCurrentCwd, LocalRootCurrentXynologRoot:
		return true
	}
	return false
}

// LocalRootPlacement Its stack runs on this machine.
type LocalRootPlacement string

// The values of LocalRootPlacement.
const (
	LocalRootPlacementLocal LocalRootPlacement = "local"
)

// Valid is whether e is one of LocalRootPlacement's values.
func (e LocalRootPlacement) Valid() bool {
	switch e {
	case LocalRootPlacementLocal:
		return true
	}
	return false
}

// LocalTarget A local knowledge base, named explicitly: the operations that
// act on one local stack and never resolve one for the caller (identity
// administration, a service's run).
type LocalTarget struct {
	// Kind Only a local stack.
	Kind LocalTargetKind `json:"kind"`
	// Root The knowledge base's clone, by its path.
	Root string `json:"root"`
}

// LocalTargetKind Only a local stack.
type LocalTargetKind string

// The values of LocalTargetKind.
const (
	LocalTargetKindLocal LocalTargetKind = "local"
)

// Valid is whether e is one of LocalTargetKind's values.
func (e LocalTargetKind) Valid() bool {
	switch e {
	case LocalTargetKindLocal:
		return true
	}
	return false
}

// LogFormat How each log line is written to stdout
// (definitions/tables/service_telemetry/log_lines.ml): `json`, one JSON
// object per line; or `simple`, a line of words followed by any metadata as
// JSON.
type LogFormat string

// The values of LogFormat.
const (
	LogFormatJson   LogFormat = "json"
	LogFormatSimple LogFormat = "simple"
)

// Valid is whether e is one of LogFormat's values.
func (e LogFormat) Valid() bool {
	switch e {
	case LogFormatJson, LogFormatSimple:
		return true
	}
	return false
}

// LogLevel How much a service logs: the least severe level it writes, from
// error, the most severe, to debug.
type LogLevel string

// The values of LogLevel.
const (
	LogLevelError LogLevel = "error"
	LogLevelWarn  LogLevel = "warn"
	LogLevelInfo  LogLevel = "info"
	LogLevelHttp  LogLevel = "http"
	LogLevelDebug LogLevel = "debug"
)

// Valid is whether e is one of LogLevel's values.
func (e LogLevel) Valid() bool {
	switch e {
	case LogLevelError, LogLevelWarn, LogLevelInfo, LogLevelHttp, LogLevelDebug:
		return true
	}
	return false
}

// LogRecord One line one of a stack's services wrote. The launcher removes
// from it each secret value the launcher generated or read; anything else the
// service wrote is the client's to handle. The launcher keeps no copy.
type LogRecord struct {
	RequestId RequestId `json:"requestId"`
	// Service The role whose container wrote the line.
	Service ServiceRole `json:"service"`
	// Worker For the role worker: which of the machine's workers wrote the line.
	Worker *WorkerName `json:"worker,omitempty"`
	// Stream Which of the container's streams the line was on.
	Stream OutputStream `json:"stream"`
	// Line The line, without its newline.
	Line string `json:"line"`
	// ReceivedAt When the launcher read the line, in RFC 3339 with its fraction:
	// a container's own lines carry the time it wrote them, if any.
	ReceivedAt string `json:"receivedAt"`
}

// LogsFollowParams logs.follow's params.
type LogsFollowParams struct {
	// ApiVersion The version of the control API the request is written to.
	ApiVersion ApiVersion `json:"apiVersion"`
	// Target Which knowledge base's stack. Absent: the one the command line
	// chooses, standing where the control server was started.
	Target *Target `json:"target,omitempty"`
	// Runtime Keep to the local stacks, as --runtime does.
	Runtime *Runtime `json:"runtime,omitempty"`
	// Service Just this service's container, as --service names it. Absent: each
	// Xynolog service the stack runs.
	Service *string `json:"service,omitempty"`
	// Worker Just this one worker, as --worker names it. Refused beside service,
	// whose worker is every worker.
	Worker *WorkerName `json:"worker,omitempty"`
}

// LogsFollowResult A follow whose every source ended on its own. A follow the
// client cancels is answered with control.cancelled.
type LogsFollowResult struct {
	// Services The roles whose containers were followed.
	Services []ServiceRole `json:"services"`
}

// MarshalJSON writes v, each list its schema requires that Go holds as nil
// written as the empty list.
func (v LogsFollowResult) MarshalJSON() ([]byte, error) {
	type written LogsFollowResult
	v.Services = listOf(v.Services)
	return json.Marshal(written(v))
}

// MachineWorker One worker this machine can run, and the knowledge bases here
// it can serve. Whether it runs is its service's, in status.snapshot.
type MachineWorker struct {
	Name WorkerName `json:"name"`
	// DefinedBy Whose file states its models. machine: this machine's WorkerPool
	// document, which gives it the same models everywhere. knowledge-base: each
	// knowledge base's own Inference document. The worker local does a knowledge
	// base's jobs with the document its stack starts on, and any other with the
	// document of its own name, where the stack starts on another.
	DefinedBy MachineWorkerDefinedBy `json:"definedBy"`
	// KnowledgeBases Each knowledge base it serves or can be switched on for.
	// Empty: there is none.
	KnowledgeBases []WorkerKnowledgeBase `json:"knowledgeBases"`
}

// MarshalJSON writes v, each list its schema requires that Go holds as nil
// written as the empty list.
func (v MachineWorker) MarshalJSON() ([]byte, error) {
	type written MachineWorker
	v.KnowledgeBases = listOf(v.KnowledgeBases)
	return json.Marshal(written(v))
}

// MachineWorkerDefinedBy Whose file states its models. machine: this
// machine's WorkerPool document, which gives it the same models everywhere.
// knowledge-base: each knowledge base's own Inference document. The worker
// local does a knowledge base's jobs with the document its stack starts on,
// and any other with the document of its own name, where the stack starts on
// another.
type MachineWorkerDefinedBy string

// The values of MachineWorkerDefinedBy.
const (
	MachineWorkerDefinedByMachine       MachineWorkerDefinedBy = "machine"
	MachineWorkerDefinedByKnowledgeBase MachineWorkerDefinedBy = "knowledge-base"
)

// Valid is whether e is one of MachineWorkerDefinedBy's values.
func (e MachineWorkerDefinedBy) Valid() bool {
	switch e {
	case MachineWorkerDefinedByMachine, MachineWorkerDefinedByKnowledgeBase:
		return true
	}
	return false
}

// MadeAs What a resource was made as, when it was made for a conversation: a
// `message` of one, or a text a model was given, its `instructions` or its
// `tool-definitions`. It is the Archivist's word, written when the resource
// is made, and names no conversation: which one points to the resource is in
// the conversation's own log.
type MadeAs string

// The values of MadeAs.
const (
	MadeAsMessage         MadeAs = "message"
	MadeAsInstructions    MadeAs = "instructions"
	MadeAsToolDefinitions MadeAs = "tool-definitions"
)

// Valid is whether e is one of MadeAs's values.
func (e MadeAs) Valid() bool {
	switch e {
	case MadeAsMessage, MadeAsInstructions, MadeAsToolDefinitions:
		return true
	}
	return false
}

// MarkAnnotationRequest What writing an annotation is handed: the annotation,
// and the job it is for, where it is for one. MarkCreateRequest is the
// message that is sent of it, with the job beside the annotation and not in
// it.
type MarkAnnotationRequest struct {
	Motivation Motivation       `json:"motivation"`
	Target     AnnotationTarget `json:"target"`
	// Body Optional body. Omit for annotations whose motivation alone is
	// meaningful (highlighting) or whose user-supplied content is empty. Shape
	// matches Annotation.body.
	Body *AnnotationBodies `json:"body,omitempty"`
	// JobId The job this annotation is written for. Absent when it is written on
	// its writer's own account.
	JobId *JobId `json:"jobId,omitempty"`
	// Attempt The attempt of that job in which this is written, which its sender
	// holds. With `jobId`, and never without.
	Attempt *JobAttempt `json:"attempt,omitempty"`
}

// MarkArchiveCommand Bus command to archive a resource.
type MarkArchiveCommand struct {
	// UserId Authenticated user's DID, injected by the /bus/emit gateway.
	// Clients do not set this.
	UserId *UserId `json:"_userId,omitempty"`
	// Instrument What the emitter does this with, each thing by its name, when
	// they say: a model, an application, a pen. The knowledge base records it on
	// each event this command appends, beside the emitter's DID, as their own
	// word. Unlike `_userId`, which the gateway sets, nothing checks it.
	Instrument *[]Instrument `json:"instrument,omitempty"`
	ResourceId ResourceId    `json:"resourceId"`
}

// MarkCommitCommand Bus command to persist a detection unit's annotations as
// one acknowledged batch. It is answered only after every annotation is in
// the event log, so a worker can gate unit completion on durability rather
// than on emission. The batch is the unit: a partial commit is reported as a
// failure, and the worker retries the whole unit, which is safe because
// annotation ids are deterministic: content-addressed, so re-emitting one is
// a no-op.
type MarkCommitCommand struct {
	// UserId Authenticated user's DID, injected by the /bus/emit gateway.
	// Clients do not set this.
	UserId *UserId `json:"_userId,omitempty"`
	// Instrument What the emitter does this with, each thing by its name, when
	// they say: a model, an application, a pen. The knowledge base records it on
	// each event this command appends, beside the emitter's DID, as their own
	// word. Unlike `_userId`, which the gateway sets, nothing checks it.
	Instrument *[]Instrument `json:"instrument,omitempty"`
	// JobId The job this batch is written for. The knowledge base takes it from
	// the job's holder alone, and records whoever the job is for as who asked
	// for these annotations. Absent when the sender writes on their own account.
	JobId *JobId `json:"jobId,omitempty"`
	// Attempt The attempt of that job in which this is written, which its sender
	// holds. With `jobId`, and never without.
	Attempt *JobAttempt `json:"attempt,omitempty"`
	// ResourceId Resource every annotation in this batch targets.
	ResourceId ResourceId `json:"resourceId"`
	// Annotations The unit's annotations, already built with deterministic ids.
	// Re-committing an identical batch is a no-op rather than a duplicate.
	Annotations []Annotation `json:"annotations"`
}

// MarshalJSON writes v, each list its schema requires that Go holds as nil
// written as the empty list.
func (v MarkCommitCommand) MarshalJSON() ([]byte, error) {
	type written MarkCommitCommand
	v.Annotations = listOf(v.Annotations)
	return json.Marshal(written(v))
}

// MarkCommitOk Durability acknowledgement for a mark:commit batch: every
// annotation named by the command is in the event log at the moment this is
// emitted.
type MarkCommitOk struct {
	// Response What the commit persisted.
	Response MarkCommitOkResponse `json:"response"`
}

// MarkCommitOkResponse What the commit persisted.
type MarkCommitOkResponse struct {
	// Persisted Annotations the command named that are durable in the event log.
	// Equals the batch size on success, on a first commit and on a retry alike —
	// the commit appends only what the resource does not already hold and, of a
	// job's batch, what nobody has removed from it since the job was first
	// assigned, so a wholly-redundant retry has still succeeded and says so. Not
	// an append tally: a caller must never have to read a 0 as 'all good'.
	Persisted int `json:"persisted"`
	// AnnotationIds Ids the batch covers, whether appended now, already present,
	// or removed since the job was first assigned.
	AnnotationIds []AnnotationId `json:"annotationIds"`
}

// MarshalJSON writes v, each list its schema requires that Go holds as nil
// written as the empty list.
func (v MarkCommitOkResponse) MarshalJSON() ([]byte, error) {
	type written MarkCommitOkResponse
	v.AnnotationIds = listOf(v.AnnotationIds)
	return json.Marshal(written(v))
}

// MarkCreateOk Success reply after creating an annotation, matched to the
// originating command by correlationId.
type MarkCreateOk struct {
	Response MarkCreateOkResponse `json:"response"`
}

// MarkCreateOkResponse The created annotation's identity.
type MarkCreateOkResponse struct {
	AnnotationId AnnotationId `json:"annotationId"`
}

// MarkCreateRequest Raw annotation creation intent — bus handler assembles
// the W3C annotation
type MarkCreateRequest struct {
	ResourceId ResourceId              `json:"resourceId"`
	Request    CreateAnnotationRequest `json:"request"`
	// Instrument What the emitter does this with, each thing by its name, when
	// they say: a model, an application, a pen. The knowledge base records it on
	// each event this command appends, beside the emitter's DID, as their own
	// word. Unlike `_userId`, which the gateway sets, nothing checks it.
	Instrument *[]Instrument `json:"instrument,omitempty"`
	// JobId The job this annotation is written for. The knowledge base takes it
	// from the job's holder alone, and records whoever the job is for as who
	// asked for it. Absent when the sender writes on their own account.
	JobId *JobId `json:"jobId,omitempty"`
	// Attempt The attempt of that job in which this is written, which its sender
	// holds. With `jobId`, and never without.
	Attempt *JobAttempt `json:"attempt,omitempty"`
}

// MarkDeleteCommand Bus command to delete an annotation.
type MarkDeleteCommand struct {
	// UserId Authenticated user's DID, injected by the /bus/emit gateway.
	// Clients do not set this.
	UserId *UserId `json:"_userId,omitempty"`
	// Instrument What the emitter does this with, each thing by its name, when
	// they say: a model, an application, a pen. The knowledge base records it on
	// each event this command appends, beside the emitter's DID, as their own
	// word. Unlike `_userId`, which the gateway sets, nothing checks it.
	Instrument   *[]Instrument `json:"instrument,omitempty"`
	AnnotationId AnnotationId  `json:"annotationId"`
	ResourceId   *ResourceId   `json:"resourceId,omitempty"`
}

// MarkDeleteOk Success reply after deleting an annotation, matched to the
// originating command by correlationId.
type MarkDeleteOk struct {
	// Response The deleted annotation's identity.
	Response MarkDeleteOkResponse `json:"response"`
}

// MarkDeleteOkResponse The deleted annotation's identity.
type MarkDeleteOkResponse struct {
	AnnotationId AnnotationId `json:"annotationId"`
}

// MarkJobDescription A `mark` job: annotate one resource for one motivation.
type MarkJobDescription struct {
	JobType MarkJobDescriptionJobType `json:"jobType"`
	// ResourceId The resource to annotate.
	ResourceId ResourceId    `json:"resourceId"`
	Params     MarkJobParams `json:"params"`
}

func (MarkJobDescription) memberOfJobDescription() {}
func (MarkJobDescription) told() (string, string)  { return "jobType", "mark" }

type MarkJobDescriptionJobType string

// The values of MarkJobDescriptionJobType.
const (
	MarkJobDescriptionJobTypeMark MarkJobDescriptionJobType = "mark"
)

// Valid is whether e is one of MarkJobDescriptionJobType's values.
func (e MarkJobDescriptionJobType) Valid() bool {
	switch e {
	case MarkJobDescriptionJobTypeMark:
		return true
	}
	return false
}

// MarkJobDone What a `mark` job reports when it has done its work, whatever
// its motivation. How many annotations were made is no part of it: the record
// says that.
type MarkJobDone struct {
	// Found How many annotations were proposed, before any was checked against
	// the text.
	Found int `json:"found"`
	// Errors How many of the proposed could not be anchored in the text. Absent
	// means none.
	Errors *int `json:"errors,omitempty"`
	// ByCategory The annotations persisted per category. A tagging job's; absent
	// from every other.
	ByCategory *map[string]int `json:"byCategory,omitempty"`
	// UnderReportedPieces Total floor-accepted under-reported pieces across the
	// job's units. Absent means none — the per-unit evidence rides the terminal
	// progress frame's completedItems; this keeps the result self-describing
	// without the progress stream.
	UnderReportedPieces *int `json:"underReportedPieces,omitempty"`
	// UncheckedPieces Pieces whose yield was to be checked against a count and
	// was not: the count failed, was cut off, or answered no count. What they
	// found was kept unchecked. Absent means none: every piece that was to be
	// checked was. A job whose provider checks no yield has none.
	UncheckedPieces *int `json:"uncheckedPieces,omitempty"`
}

func (MarkJobDone) memberOfJobResult()     {}
func (MarkJobDone) memberOfMarkJobResult() {}

// MarkJobFilter `mark` jobs of one motivation.
type MarkJobFilter struct {
	JobType MarkJobFilterJobType `json:"jobType"`
	Params  MarkJobFilterParams  `json:"params"`
}

func (MarkJobFilter) memberOfJobFilter()     {}
func (MarkJobFilter) told() (string, string) { return "jobType", "mark" }

type MarkJobFilterJobType string

// The values of MarkJobFilterJobType.
const (
	MarkJobFilterJobTypeMark MarkJobFilterJobType = "mark"
)

// Valid is whether e is one of MarkJobFilterJobType's values.
func (e MarkJobFilterJobType) Valid() bool {
	switch e {
	case MarkJobFilterJobTypeMark:
		return true
	}
	return false
}

type MarkJobFilterParams struct {
	Motivation Motivation `json:"motivation"`
}

// MarkJobParams The parameters of a `mark` job, told apart by `motivation`.
// Each motivation takes its own parameters and no others: a parameter a job
// does not take is refused where the job is created.
type MarkJobParams struct {
	union[MarkJobParamsMember]
}

// MarkJobParamsMember is a member of MarkJobParams: HighlightingJobParams,
// CommentingJobParams, AssessingJobParams, LinkingJobParams,
// TaggingJobParams.
type MarkJobParamsMember interface {
	memberOfMarkJobParams()
}

// Discriminator is the `motivation` this value states.
func (u MarkJobParams) Discriminator() (string, error) { return u.stated("motivation") }

// Member is the member this value is: the one whose schema admits it.
func (u MarkJobParams) Member() (any, error) { return u.member("MarkJobParams", markJobParamsMembers) }

// markJobParamsMembers is what each member of MarkJobParams admits, and how a
// value of it is read.
var markJobParamsMembers = []unionMember{
	{"HighlightingJobParams", readAs[HighlightingJobParams], []signature{{kind: objectKind, required: []string{"motivation"}, allowed: []string{"motivation", "instructions", "density", "sourceLanguage"}, fixed: []fixedValues{{"motivation", []any{"highlighting"}}}}}},
	{"CommentingJobParams", readAs[CommentingJobParams], []signature{{kind: objectKind, required: []string{"motivation"}, allowed: []string{"motivation", "instructions", "tone", "density", "language", "sourceLanguage"}, fixed: []fixedValues{{"motivation", []any{"commenting"}}, {"tone", []any{"scholarly", "explanatory", "conversational", "technical"}}}}}},
	{"AssessingJobParams", readAs[AssessingJobParams], []signature{{kind: objectKind, required: []string{"motivation"}, allowed: []string{"motivation", "instructions", "tone", "density", "language", "sourceLanguage"}, fixed: []fixedValues{{"motivation", []any{"assessing"}}, {"tone", []any{"analytical", "critical", "balanced", "constructive"}}}}}},
	{"LinkingJobParams", readAs[LinkingJobParams], []signature{{kind: objectKind, required: []string{"motivation", "entityTypes"}, allowed: []string{"motivation", "entityTypes", "includeDescriptiveReferences", "language", "sourceLanguage"}, fixed: []fixedValues{{"motivation", []any{"linking"}}}}}},
	{"TaggingJobParams", readAs[TaggingJobParams], []signature{{kind: objectKind, required: []string{"motivation", "schemaId", "categories"}, allowed: []string{"motivation", "schemaId", "categories", "language", "sourceLanguage"}, fixed: []fixedValues{{"motivation", []any{"tagging"}}}}}},
}

func (MarkJobParams) memberOfConformanceHeldJobDescription() {}

// MarkJobResult What the holder of a `mark` job says of it once it is done:
// its counts, or a decline. Neither names its kind: a decline is the one with
// `declined`.
type MarkJobResult struct {
	union[MarkJobResultMember]
}

// MarkJobResultMember is a member of MarkJobResult: MarkJobDone, JobDeclined.
type MarkJobResultMember interface {
	memberOfMarkJobResult()
}

// Member is the member this value is: the one whose schema admits it.
func (u MarkJobResult) Member() (any, error) { return u.member("MarkJobResult", markJobResultMembers) }

// markJobResultMembers is what each member of MarkJobResult admits, and how a
// value of it is read.
var markJobResultMembers = []unionMember{
	{"MarkJobDone", readAs[MarkJobDone], []signature{{kind: objectKind, required: []string{"found"}, allowed: []string{"found", "errors", "byCategory", "underReportedPieces", "uncheckedPieces"}}}},
	{"JobDeclined", readAs[JobDeclined], []signature{{kind: objectKind, required: []string{"declined", "reason"}, allowed: []string{"declined", "reason", "contentChecksum"}, fixed: []fixedValues{{"declined", []any{true}}, {"reason", []any{"no-text-layer", "encrypted", "corrupt", "too-large", "language-not-taken", "empty"}}}}}},
}

// MarkNameConversationCommand Bus command to name a conversation, in place of
// any name it has.
type MarkNameConversationCommand struct {
	ConversationId ConversationId `json:"conversationId"`
	// Name What the conversation is called.
	Name string `json:"name"`
	// UserId Authenticated user's DID, injected by the /bus/emit gateway.
	// Clients do not set this.
	UserId *UserId `json:"_userId,omitempty"`
	// Instrument What the emitter does this with, each thing by its name, when
	// they say: a model, an application, a pen. The knowledge base records it on
	// each event this command appends, beside the emitter's DID, as their own
	// word. Unlike `_userId`, which the gateway sets, nothing checks it.
	Instrument *[]Instrument `json:"instrument,omitempty"`
}

// MarkRequestedEvent Emitted when the user requests a new mark (annotation)
// on a resource
type MarkRequestedEvent struct {
	// Source The '@id' of the resource the mark belongs to (W3C target.source).
	// Routes the event to the right viewer/state unit when a host mounts many
	// viewers on one session.
	Source ResourceId `json:"source"`
	// Selector One or more W3C selectors
	Selector   AnnotationSelector `json:"selector"`
	Motivation Motivation         `json:"motivation"`
}

// MarkSubmitEvent Emitted when a mark is submitted with its annotation body
type MarkSubmitEvent struct {
	// Source The '@id' of the resource the mark belongs to (W3C target.source).
	// Routes the submit to the state unit bound to that resource — without it, N
	// mounted units each create the annotation (N copies on N resources).
	Source     ResourceId `json:"source"`
	Motivation Motivation `json:"motivation"`
	// Selector One or more W3C selectors
	Selector AnnotationSelector `json:"selector"`
	// Body Optional body. Omit for annotations whose motivation alone is
	// meaningful (e.g. highlighting) or whose user-supplied content is empty
	// (e.g. an assessing annotation saved without comment text). Shape matches
	// Annotation.body.
	Body *AnnotationBodies `json:"body,omitempty"`
}

// MarkUnarchiveCommand Bus command to unarchive a previously archived
// resource.
type MarkUnarchiveCommand struct {
	// UserId Authenticated user's DID, injected by the /bus/emit gateway.
	// Clients do not set this.
	UserId *UserId `json:"_userId,omitempty"`
	// Instrument What the emitter does this with, each thing by its name, when
	// they say: a model, an application, a pen. The knowledge base records it on
	// each event this command appends, beside the emitter's DID, as their own
	// word. Unlike `_userId`, which the gateway sets, nothing checks it.
	Instrument *[]Instrument `json:"instrument,omitempty"`
	ResourceId ResourceId    `json:"resourceId"`
}

// MarkUpdateBodyCommand Bus command to update an annotation's body with patch
// operations.
type MarkUpdateBodyCommand struct {
	// UserId Authenticated user's DID, injected by the /bus/emit gateway.
	// Clients do not set this.
	UserId       *UserId         `json:"_userId,omitempty"`
	AnnotationId AnnotationId    `json:"annotationId"`
	ResourceId   ResourceId      `json:"resourceId"`
	Operations   []BodyOperation `json:"operations"`
}

// MarshalJSON writes v, each list its schema requires that Go holds as nil
// written as the empty list.
func (v MarkUpdateBodyCommand) MarshalJSON() ([]byte, error) {
	type written MarkUpdateBodyCommand
	v.Operations = listOf(v.Operations)
	return json.Marshal(written(v))
}

// MarkUpdateEntityTypesCommand Bus command to replace the entity types on a
// resource.
type MarkUpdateEntityTypesCommand struct {
	ResourceId ResourceId `json:"resourceId"`
	// UserId Authenticated user's DID, injected by the /bus/emit gateway.
	// Clients do not set this.
	UserId *UserId `json:"_userId,omitempty"`
	// Instrument What the emitter does this with, each thing by its name, when
	// they say: a model, an application, a pen. The knowledge base records it on
	// each event this command appends, beside the emitter's DID, as their own
	// word. Unlike `_userId`, which the gateway sets, nothing checks it.
	Instrument         *[]Instrument `json:"instrument,omitempty"`
	CurrentEntityTypes []string      `json:"currentEntityTypes"`
	UpdatedEntityTypes []string      `json:"updatedEntityTypes"`
}

// MarshalJSON writes v, each list its schema requires that Go holds as nil
// written as the empty list.
func (v MarkUpdateEntityTypesCommand) MarshalJSON() ([]byte, error) {
	type written MarkUpdateEntityTypesCommand
	v.CurrentEntityTypes = listOf(v.CurrentEntityTypes)
	v.UpdatedEntityTypes = listOf(v.UpdatedEntityTypes)
	return json.Marshal(written(v))
}

// MatchQuality Which looser search found a quoted selection, stated of a span
// whose `anchorMethod` is `fuzzy-match` and only then. Which search finds it
// is reconcile's rule (definitions/tables/annotations/reconcile_cases.ml).
type MatchQuality string

// The values of MatchQuality.
const (
	MatchQualityNormalized      MatchQuality = "normalized"
	MatchQualityCaseInsensitive MatchQuality = "case-insensitive"
	MatchQualityFuzzy           MatchQuality = "fuzzy"
)

// Valid is whether e is one of MatchQuality's values.
func (e MatchQuality) Valid() bool {
	switch e {
	case MatchQualityNormalized, MatchQualityCaseInsensitive, MatchQualityFuzzy:
		return true
	}
	return false
}

// MatchResourcesRequest Request to search the knowledge base's resources by
// text. The Librarian answers: it matches the text lexically, and when
// nothing matches, by meaning.
type MatchResourcesRequest struct {
	// Search The text to search for.
	Search     string  `json:"search"`
	Archived   *bool   `json:"archived,omitempty"`
	EntityType *string `json:"entityType,omitempty"`
	// Offset How many of the resources the search finds are passed over before
	// the page begins.
	Offset *int `json:"offset,omitempty"`
	// Limit The most resources a page has.
	Limit *int `json:"limit,omitempty"`
}

// MatchResourcesResponse One page of the resources a text search found, and
// which kind of answer it is.
type MatchResourcesResponse struct {
	Resources []ResourceDescriptor `json:"resources"`
	// Total How many resources the search found in all, and not only on this
	// page.
	Total int `json:"total"`
	// Offset How many of the resources the search found were passed over before
	// this page, as the request stated.
	Offset int `json:"offset"`
	// Limit The limit the search was made with.
	Limit int `json:"limit"`
	// MatchKind What kind of answer this is: 'lexical' — the resources matched
	// the query text; 'semantic' — no lexical match existed, and these resources
	// discuss the query per the vector index. Required so every producer labels
	// its answer; a UI can render semantic results as a different kind of page
	// ('no title matches, but these documents discuss it').
	MatchKind MatchResourcesResponseMatchKind `json:"matchKind"`
}

// MarshalJSON writes v, each list its schema requires that Go holds as nil
// written as the empty list.
func (v MatchResourcesResponse) MarshalJSON() ([]byte, error) {
	type written MatchResourcesResponse
	v.Resources = listOf(v.Resources)
	return json.Marshal(written(v))
}

// MatchResourcesResponseMatchKind What kind of answer this is: 'lexical' —
// the resources matched the query text; 'semantic' — no lexical match
// existed, and these resources discuss the query per the vector index.
// Required so every producer labels its answer; a UI can render semantic
// results as a different kind of page ('no title matches, but these documents
// discuss it').
type MatchResourcesResponseMatchKind string

// The values of MatchResourcesResponseMatchKind.
const (
	MatchResourcesResponseMatchKindLexical  MatchResourcesResponseMatchKind = "lexical"
	MatchResourcesResponseMatchKindSemantic MatchResourcesResponseMatchKind = "semantic"
)

// Valid is whether e is one of MatchResourcesResponseMatchKind's values.
func (e MatchResourcesResponseMatchKind) Valid() bool {
	switch e {
	case MatchResourcesResponseMatchKindLexical, MatchResourcesResponseMatchKindSemantic:
		return true
	}
	return false
}

// MatchResourcesResult Result of searching resources by text
type MatchResourcesResult struct {
	Response MatchResourcesResponse `json:"response"`
}

// MatchSearchFailed The payload of `match:search-failed`: a CommandError that
// names the reference whose candidates could not be searched for.
type MatchSearchFailed struct {
	// Code Machine-readable failure class, for consumers that must BRANCH on why
	// a command failed rather than log it. Optional and deliberately sparse:
	// absent means 'no class declared', and every existing failure stays that
	// way. An enum rather than a free string so the vocabulary has an owner — an
	// unconstrained code is a mirror with no gate, and adding one should be a
	// deliberate spec change. `message` remains the human-readable text and is
	// unaffected. Members: `peer-unavailable` — the channel this command was
	// sent on has no subscriber, i.e. the service that answers it has not
	// connected yet, or it could not reach or write what it needs for an answer:
	// the record, or its own store. Transient by nature, which is what
	// distinguishes it from a refusal: retrying is the correct response.
	// `not-found` — what this command named is not here: a resource, or an
	// annotation on one, that this knowledge base as the Archivist holds it does
	// not have, or a job the queue has no record of. A verdict, not a symptom,
	// so unlike `peer-unavailable` retrying is pointless. Of
	// `browse:resource-requested` it is never the answer of a view that is
	// missing or behind, so a consumer may act destructively on that one (the
	// SDK deletes a restored tab). Absence is not denial: a future 'exists, but
	// not for you' must travel as its own code, never as this one.
	// `not-registered` — a `job:claim` for a worker that its account has not
	// registered, or no longer. Registering again mends it. `none-pending` — a
	// declined claim, not an error: the queue has no job that the worker takes.
	// Nothing went wrong; the one code a consumer PARKS on, meaning 'nothing to
	// do until a job is announced'. Emitted by `job:claim` only.
	Code *CommandErrorCode `json:"code,omitempty"`
	// Message Human-readable error message
	Message string `json:"message"`
	// Details Optional additional context (stack trace, field name, etc.)
	Details *string `json:"details,omitempty"`
	// ReferenceId The reference the search was asked for.
	ReferenceId AnnotationId `json:"referenceId"`
}

// MatchSearchOptions What a search for what a reference could refer to is
// told beside the reference and its context: MatchSearchRequest's other
// members. definitions/tables/client/surface.ml's `match.search` cases state
// what is sent for one left out.
type MatchSearchOptions struct {
	// Limit Maximum number of candidate results to return
	Limit *int `json:"limit,omitempty"`
	// UseSemanticScoring Enable semantic similarity scoring in addition to
	// keyword matching
	UseSemanticScoring *bool `json:"useSemanticScoring,omitempty"`
}

// MatchSearchRequest Request payload sent on the match:search-request bus
// channel to find candidate matches.
type MatchSearchRequest struct {
	// ResourceId Resource ID the reference annotation belongs to. Used to scope
	// result events on the EventBus so the events-stream delivers them to
	// participants viewing this resource.
	ResourceId ResourceId `json:"resourceId"`
	// ReferenceId Annotation ID of the reference to search candidates for
	ReferenceId AnnotationId `json:"referenceId"`
	// Context Gathered context for the reference annotation
	Context GatheredContext `json:"context"`
	// Limit Maximum number of candidate results to return
	Limit *int `json:"limit,omitempty"`
	// UseSemanticScoring Enable semantic similarity scoring in addition to
	// keyword matching
	UseSemanticScoring *bool `json:"useSemanticScoring,omitempty"`
}

// MatchSearchResult Search results payload emitted on match:search-results
// SSE channel.
type MatchSearchResult struct {
	ReferenceId AnnotationId `json:"referenceId"`
	// Response The scored candidates, best first.
	Response []ScoredResource `json:"response"`
}

// MarshalJSON writes v, each list its schema requires that Go holds as nil
// written as the empty list.
func (v MatchSearchResult) MarshalJSON() ([]byte, error) {
	type written MatchSearchResult
	v.Response = listOf(v.Response)
	return json.Marshal(written(v))
}

// McpTools definitions/tables/mcp/tools.ml: the tools `xynolog mcp` serves,
// each with the client methods it calls and its arguments and result by where
// the spec states them, and every client method no tool calls.
type McpTools struct {
	// Comment The rule the table states, in prose.
	Comment string `json:"$comment"`
	// Kb The argument added to every tool that calls a client method: which
	// knowledge base the call is for.
	Kb any `json:"kb"`
	// Tools Each tool, in the order tools/list gives them.
	Tools []McpToolsToolsItem `json:"tools"`
	// LeftOut Every client method no tool calls, by <namespace>.<method>, with
	// why.
	LeftOut map[string]string `json:"leftOut"`
}

// MarshalJSON writes v, each list its schema requires that Go holds as nil
// written as the empty list.
func (v McpTools) MarshalJSON() ([]byte, error) {
	type written McpTools
	v.Tools = listOf(v.Tools)
	return json.Marshal(written(v))
}

type McpToolsToolsItem struct {
	// Name The tool's name, as tools/list gives it.
	Name string `json:"name"`
	// Title The tool's title, and its annotations' title.
	Title string `json:"title"`
	// Description What the tool does, for a model.
	Description string `json:"description"`
	// Calls The client methods the tool calls. A tool that calls none takes no
	// kb.
	Calls []string `json:"calls"`
	// ReadOnly The tool changes nothing: its readOnlyHint. Absent, it may.
	ReadOnly *McpToolsToolsItemReadOnly `json:"readOnly,omitempty"`
	// Destructive The tool may destroy what it changes: its destructiveHint.
	// Absent, it does not.
	Destructive *McpToolsToolsItemDestructive `json:"destructive,omitempty"`
	// Arguments The tool's arguments, besides kb.
	Arguments []McpToolsToolsItemArgumentsItem `json:"arguments"`
	// Result The tool's structured result. A tool with none answers in text
	// alone.
	Result *McpToolsToolsItemResult `json:"result,omitempty"`
}

// MarshalJSON writes v, each list its schema requires that Go holds as nil
// written as the empty list.
func (v McpToolsToolsItem) MarshalJSON() ([]byte, error) {
	type written McpToolsToolsItem
	v.Calls = listOf(v.Calls)
	v.Arguments = listOf(v.Arguments)
	return json.Marshal(written(v))
}

type McpToolsToolsItemArgumentsItem struct {
	union[McpToolsToolsItemArgumentsItemMember]
}

// McpToolsToolsItemArgumentsItemMember is a member of
// McpToolsToolsItemArgumentsItem:
// McpToolsToolsItemArgumentsItemArgumentMember,
// McpToolsToolsItemArgumentsItemComponent,
// McpToolsToolsItemArgumentsItemComponentList,
// McpToolsToolsItemArgumentsItemOwn.
type McpToolsToolsItemArgumentsItemMember interface {
	memberOfMcpToolsToolsItemArgumentsItem()
}

// Member is the member this value is: the one whose schema admits it.
func (u McpToolsToolsItemArgumentsItem) Member() (any, error) {
	return u.member("McpToolsToolsItemArgumentsItem", mcpToolsToolsItemArgumentsItemMembers)
}

// mcpToolsToolsItemArgumentsItemMembers is what each member of
// McpToolsToolsItemArgumentsItem admits, and how a value of it is read.
var mcpToolsToolsItemArgumentsItemMembers = []unionMember{
	{"McpToolsToolsItemArgumentsItemArgumentMember", readAs[McpToolsToolsItemArgumentsItemArgumentMember], []signature{{kind: objectKind, required: []string{"from", "member"}, allowed: []string{"from", "member", "optional"}}}},
	{"McpToolsToolsItemArgumentsItemComponent", readAs[McpToolsToolsItemArgumentsItemComponent], []signature{{kind: objectKind, required: []string{"name", "required", "schema"}, allowed: []string{"name", "required", "schema"}}}},
	{"McpToolsToolsItemArgumentsItemComponentList", readAs[McpToolsToolsItemArgumentsItemComponentList], []signature{{kind: objectKind, required: []string{"name", "required", "listOf"}, allowed: []string{"name", "required", "listOf"}}}},
	{"McpToolsToolsItemArgumentsItemOwn", readAs[McpToolsToolsItemArgumentsItemOwn], []signature{{kind: objectKind, required: []string{"name", "required", "own"}, allowed: []string{"name", "required", "own"}}}},
}

// McpToolsToolsItemArgumentsItemArgumentMember A member of a component,
// required when the component requires it, unless optional says why the tool
// leaves it out.
type McpToolsToolsItemArgumentsItemArgumentMember struct {
	// From The component.
	From string `json:"from"`
	// Member A property of the component, by its name.
	Member string `json:"member"`
	// Optional Why the tool leaves out a member the component requires.
	Optional *string `json:"optional,omitempty"`
}

func (McpToolsToolsItemArgumentsItemArgumentMember) memberOfMcpToolsToolsItemArgumentsItem() {}

// McpToolsToolsItemArgumentsItemComponent A whole component, by the
// argument's own name.
type McpToolsToolsItemArgumentsItemComponent struct {
	// Name The argument's name.
	Name string `json:"name"`
	// Required Whether the tool requires it.
	Required bool `json:"required"`
	// Schema The component.
	Schema string `json:"schema"`
}

func (McpToolsToolsItemArgumentsItemComponent) memberOfMcpToolsToolsItemArgumentsItem() {}

// McpToolsToolsItemArgumentsItemComponentList A list of a component, or of a
// member of one, by the argument's own name.
type McpToolsToolsItemArgumentsItemComponentList struct {
	// Name The argument's name.
	Name string `json:"name"`
	// Required Whether the tool requires it.
	Required bool `json:"required"`
	// ListOf A list of a component, or of a member of one.
	ListOf McpToolsToolsItemArgumentsItemComponentListListOf `json:"listOf"`
}

func (McpToolsToolsItemArgumentsItemComponentList) memberOfMcpToolsToolsItemArgumentsItem() {}

// McpToolsToolsItemArgumentsItemComponentListListOf A list of a component, or
// of a member of one.
type McpToolsToolsItemArgumentsItemComponentListListOf struct {
	union[McpToolsToolsItemArgumentsItemComponentListListOfMember]
}

// McpToolsToolsItemArgumentsItemComponentListListOfMember is a member of
// McpToolsToolsItemArgumentsItemComponentListListOf:
// McpToolsToolsItemArgumentsItemComponentListListOfText,
// McpToolsToolsItemArgumentsItemComponentListListOfListOfMember.
type McpToolsToolsItemArgumentsItemComponentListListOfMember interface {
	memberOfMcpToolsToolsItemArgumentsItemComponentListListOf()
}

// Member is the member this value is: the one whose schema admits it.
func (u McpToolsToolsItemArgumentsItemComponentListListOf) Member() (any, error) {
	return u.member("McpToolsToolsItemArgumentsItemComponentListListOf", mcpToolsToolsItemArgumentsItemComponentListListOfMembers)
}

// mcpToolsToolsItemArgumentsItemComponentListListOfMembers is what each
// member of McpToolsToolsItemArgumentsItemComponentListListOf admits, and how
// a value of it is read.
var mcpToolsToolsItemArgumentsItemComponentListListOfMembers = []unionMember{
	{"McpToolsToolsItemArgumentsItemComponentListListOfText", readAs[McpToolsToolsItemArgumentsItemComponentListListOfText], []signature{{kind: textKind}}},
	{"McpToolsToolsItemArgumentsItemComponentListListOfListOfMember", readAs[McpToolsToolsItemArgumentsItemComponentListListOfListOfMember], []signature{{kind: objectKind, required: []string{"from", "member"}, allowed: []string{"from", "member"}}}},
}

// McpToolsToolsItemArgumentsItemComponentListListOfListOfMember A member of a
// component.
type McpToolsToolsItemArgumentsItemComponentListListOfListOfMember struct {
	// From The component.
	From string `json:"from"`
	// Member A property of the component, by its name.
	Member string `json:"member"`
}

func (McpToolsToolsItemArgumentsItemComponentListListOfListOfMember) memberOfMcpToolsToolsItemArgumentsItemComponentListListOf() {
}

// McpToolsToolsItemArgumentsItemComponentListListOfText is a
// McpToolsToolsItemArgumentsItemComponentListListOf that is text.
type McpToolsToolsItemArgumentsItemComponentListListOfText string

func (McpToolsToolsItemArgumentsItemComponentListListOfText) memberOfMcpToolsToolsItemArgumentsItemComponentListListOf() {
}

// McpToolsToolsItemArgumentsItemOwn An argument of the tool's own, by its
// name.
type McpToolsToolsItemArgumentsItemOwn struct {
	// Name The argument's name.
	Name string `json:"name"`
	// Required Whether the tool requires it.
	Required bool `json:"required"`
	// Own The MCP layer's own schema, not the spec's.
	Own any `json:"own"`
}

func (McpToolsToolsItemArgumentsItemOwn) memberOfMcpToolsToolsItemArgumentsItem() {}

// McpToolsToolsItemDestructive The tool may destroy what it changes: its
// destructiveHint. Absent, it does not.
type McpToolsToolsItemDestructive bool

// The values of McpToolsToolsItemDestructive.
const (
	McpToolsToolsItemDestructiveTrue McpToolsToolsItemDestructive = true
)

// Valid is whether e is one of McpToolsToolsItemDestructive's values.
func (e McpToolsToolsItemDestructive) Valid() bool {
	switch e {
	case McpToolsToolsItemDestructiveTrue:
		return true
	}
	return false
}

// McpToolsToolsItemReadOnly The tool changes nothing: its readOnlyHint.
// Absent, it may.
type McpToolsToolsItemReadOnly bool

// The values of McpToolsToolsItemReadOnly.
const (
	McpToolsToolsItemReadOnlyTrue McpToolsToolsItemReadOnly = true
)

// Valid is whether e is one of McpToolsToolsItemReadOnly's values.
func (e McpToolsToolsItemReadOnly) Valid() bool {
	switch e {
	case McpToolsToolsItemReadOnlyTrue:
		return true
	}
	return false
}

// McpToolsToolsItemResult The tool's structured result. A tool with none
// answers in text alone.
type McpToolsToolsItemResult struct {
	union[McpToolsToolsItemResultMember]
}

// McpToolsToolsItemResultMember is a member of McpToolsToolsItemResult:
// McpToolsToolsItemResultWhole, McpToolsToolsItemResultMembers.
type McpToolsToolsItemResultMember interface {
	memberOfMcpToolsToolsItemResult()
}

// Member is the member this value is: the one whose schema admits it.
func (u McpToolsToolsItemResult) Member() (any, error) {
	return u.member("McpToolsToolsItemResult", mcpToolsToolsItemResultMembers)
}

// mcpToolsToolsItemResultMembers is what each member of
// McpToolsToolsItemResult admits, and how a value of it is read.
var mcpToolsToolsItemResultMembers = []unionMember{
	{"McpToolsToolsItemResultWhole", readAs[McpToolsToolsItemResultWhole], []signature{{kind: objectKind, required: []string{"component"}, allowed: []string{"component"}}}},
	{"McpToolsToolsItemResultMembers", readAs[McpToolsToolsItemResultMembers], []signature{{kind: objectKind, required: []string{"members"}, allowed: []string{"members"}}}},
}

// McpToolsToolsItemResultMembers An object of members, by name.
type McpToolsToolsItemResultMembers struct {
	// Members Each member, by its name.
	Members map[string]McpToolsToolsItemResultMembersMembersValue `json:"members"`
}

func (McpToolsToolsItemResultMembers) memberOfMcpToolsToolsItemResult() {}

type McpToolsToolsItemResultMembersMembersValue struct {
	union[McpToolsToolsItemResultMembersMembersValueMember]
}

// McpToolsToolsItemResultMembersMembersValueMember is a member of
// McpToolsToolsItemResultMembersMembersValue:
// McpToolsToolsItemResultMembersMembersValueResultMember,
// McpToolsToolsItemResultMembersMembersValueResultComponent,
// McpToolsToolsItemResultMembersMembersValueResultComponentList,
// McpToolsToolsItemResultMembersMembersValueResultOwn.
type McpToolsToolsItemResultMembersMembersValueMember interface {
	memberOfMcpToolsToolsItemResultMembersMembersValue()
}

// Member is the member this value is: the one whose schema admits it.
func (u McpToolsToolsItemResultMembersMembersValue) Member() (any, error) {
	return u.member("McpToolsToolsItemResultMembersMembersValue", mcpToolsToolsItemResultMembersMembersValueMembers)
}

// mcpToolsToolsItemResultMembersMembersValueMembers is what each member of
// McpToolsToolsItemResultMembersMembersValue admits, and how a value of it is
// read.
var mcpToolsToolsItemResultMembersMembersValueMembers = []unionMember{
	{"McpToolsToolsItemResultMembersMembersValueResultMember", readAs[McpToolsToolsItemResultMembersMembersValueResultMember], []signature{{kind: objectKind, required: []string{"from", "member", "required"}, allowed: []string{"from", "member", "required"}}}},
	{"McpToolsToolsItemResultMembersMembersValueResultComponent", readAs[McpToolsToolsItemResultMembersMembersValueResultComponent], []signature{{kind: objectKind, required: []string{"required", "schema"}, allowed: []string{"required", "schema"}}}},
	{"McpToolsToolsItemResultMembersMembersValueResultComponentList", readAs[McpToolsToolsItemResultMembersMembersValueResultComponentList], []signature{{kind: objectKind, required: []string{"required", "listOf"}, allowed: []string{"required", "listOf"}}}},
	{"McpToolsToolsItemResultMembersMembersValueResultOwn", readAs[McpToolsToolsItemResultMembersMembersValueResultOwn], []signature{{kind: objectKind, required: []string{"required", "own"}, allowed: []string{"required", "own"}}}},
}

// McpToolsToolsItemResultMembersMembersValueResultComponent A whole
// component.
type McpToolsToolsItemResultMembersMembersValueResultComponent struct {
	// Required Whether the tool requires it.
	Required bool `json:"required"`
	// Schema The component.
	Schema string `json:"schema"`
}

func (McpToolsToolsItemResultMembersMembersValueResultComponent) memberOfMcpToolsToolsItemResultMembersMembersValue() {
}

// McpToolsToolsItemResultMembersMembersValueResultComponentList A list of a
// component, or of a member of one.
type McpToolsToolsItemResultMembersMembersValueResultComponentList struct {
	// Required Whether the tool requires it.
	Required bool `json:"required"`
	// ListOf A list of a component, or of a member of one.
	ListOf McpToolsToolsItemResultMembersMembersValueResultComponentListListOf `json:"listOf"`
}

func (McpToolsToolsItemResultMembersMembersValueResultComponentList) memberOfMcpToolsToolsItemResultMembersMembersValue() {
}

// McpToolsToolsItemResultMembersMembersValueResultComponentListListOf A list
// of a component, or of a member of one.
type McpToolsToolsItemResultMembersMembersValueResultComponentListListOf struct {
	union[McpToolsToolsItemResultMembersMembersValueResultComponentListListOfMember]
}

// McpToolsToolsItemResultMembersMembersValueResultComponentListListOfMember
// is a member of
// McpToolsToolsItemResultMembersMembersValueResultComponentListListOf:
// McpToolsToolsItemResultMembersMembersValueResultComponentListListOfText,
// McpToolsToolsItemResultMembersMembersValueResultComponentListListOfListOfMember.
type McpToolsToolsItemResultMembersMembersValueResultComponentListListOfMember interface {
	memberOfMcpToolsToolsItemResultMembersMembersValueResultComponentListListOf()
}

// Member is the member this value is: the one whose schema admits it.
func (u McpToolsToolsItemResultMembersMembersValueResultComponentListListOf) Member() (any, error) {
	return u.member("McpToolsToolsItemResultMembersMembersValueResultComponentListListOf", mcpToolsToolsItemResultMembersMembersValueResultComponentListListOfMembers)
}

// mcpToolsToolsItemResultMembersMembersValueResultComponentListListOfMembers
// is what each member of
// McpToolsToolsItemResultMembersMembersValueResultComponentListListOf admits,
// and how a value of it is read.
var mcpToolsToolsItemResultMembersMembersValueResultComponentListListOfMembers = []unionMember{
	{"McpToolsToolsItemResultMembersMembersValueResultComponentListListOfText", readAs[McpToolsToolsItemResultMembersMembersValueResultComponentListListOfText], []signature{{kind: textKind}}},
	{"McpToolsToolsItemResultMembersMembersValueResultComponentListListOfListOfMember", readAs[McpToolsToolsItemResultMembersMembersValueResultComponentListListOfListOfMember], []signature{{kind: objectKind, required: []string{"from", "member"}, allowed: []string{"from", "member"}}}},
}

// McpToolsToolsItemResultMembersMembersValueResultComponentListListOfListOfMember
// A member of a component.
type McpToolsToolsItemResultMembersMembersValueResultComponentListListOfListOfMember struct {
	// From The component.
	From string `json:"from"`
	// Member A property of the component, by its name.
	Member string `json:"member"`
}

func (McpToolsToolsItemResultMembersMembersValueResultComponentListListOfListOfMember) memberOfMcpToolsToolsItemResultMembersMembersValueResultComponentListListOf() {
}

// McpToolsToolsItemResultMembersMembersValueResultComponentListListOfText is
// a McpToolsToolsItemResultMembersMembersValueResultComponentListListOf that
// is text.
type McpToolsToolsItemResultMembersMembersValueResultComponentListListOfText string

func (McpToolsToolsItemResultMembersMembersValueResultComponentListListOfText) memberOfMcpToolsToolsItemResultMembersMembersValueResultComponentListListOf() {
}

// McpToolsToolsItemResultMembersMembersValueResultMember A member of a
// component.
type McpToolsToolsItemResultMembersMembersValueResultMember struct {
	// From The component.
	From string `json:"from"`
	// Member A property of the component, by its name.
	Member string `json:"member"`
	// Required Whether the tool requires it.
	Required bool `json:"required"`
}

func (McpToolsToolsItemResultMembersMembersValueResultMember) memberOfMcpToolsToolsItemResultMembersMembersValue() {
}

// McpToolsToolsItemResultMembersMembersValueResultOwn A member of the tool's
// own.
type McpToolsToolsItemResultMembersMembersValueResultOwn struct {
	// Required Whether the tool requires it.
	Required bool `json:"required"`
	// Own The MCP layer's own schema, not the spec's.
	Own any `json:"own"`
}

func (McpToolsToolsItemResultMembersMembersValueResultOwn) memberOfMcpToolsToolsItemResultMembersMembersValue() {
}

// McpToolsToolsItemResultWhole A whole component.
type McpToolsToolsItemResultWhole struct {
	// Component The component.
	Component string `json:"component"`
}

func (McpToolsToolsItemResultWhole) memberOfMcpToolsToolsItemResult() {}

type MediaTokenRequest struct {
	// ResourceId The resource whose file the token opens.
	ResourceId ResourceId `json:"resourceId"`
	// Checksum The one file of it that the token opens: the `checksum` of its
	// Representation. Whether the resource has it is not looked up.
	Checksum string `json:"checksum"`
}

type MediaTokenResponse struct {
	// Token The media token, for the `token` query parameter of `GET
	// /api/resources/{id}`, beside the `checksum` it was asked for.
	Token string `json:"token"`
	// ExpiresInSeconds How long the token is good for, from when it was minted:
	// its `exp` less its `iat`.
	ExpiresInSeconds int `json:"expiresInSeconds"`
}

// MediaTypesRegistry definitions/tables/media_types/registry.ml: the media
// types a knowledge base admits, and what the system can do with each.
type MediaTypesRegistry struct {
	// Comment The rule the table states, in prose.
	Comment string `json:"$comment"`
	// Render The viewers a reader mounts.
	Render []string `json:"render"`
	// Anchoring The annotation models.
	Anchoring []string `json:"anchoring"`
	// TextSource Where a type's text comes from.
	TextSource []string `json:"textSource"`
	// ExtensionAliases Each extension another stands for, by the extension that
	// stands for it.
	ExtensionAliases map[string]string `json:"extensionAliases"`
	// MediaTypes One row for each member of SupportedMediaType.
	MediaTypes []MediaTypesRegistryMediaTypesItem `json:"mediaTypes"`
}

// MarshalJSON writes v, each list its schema requires that Go holds as nil
// written as the empty list.
func (v MediaTypesRegistry) MarshalJSON() ([]byte, error) {
	type written MediaTypesRegistry
	v.Render = listOf(v.Render)
	v.Anchoring = listOf(v.Anchoring)
	v.TextSource = listOf(v.TextSource)
	v.MediaTypes = listOf(v.MediaTypes)
	return json.Marshal(written(v))
}

type MediaTypesRegistryMediaTypesItem struct {
	MediaType SupportedMediaType `json:"mediaType"`
	// Extension A file extension, with its dot.
	Extension string `json:"extension"`
	// Label The name a person reads.
	Label string `json:"label"`
	// Render The viewer a reader mounts, one of `render`. It does not say that
	// every reader can show every file of the type: one that cannot show a file
	// says so, and offers its download.
	Render string `json:"render"`
	// Anchoring The annotation model, one of `anchoring`.
	Anchoring string `json:"anchoring"`
	// TextSource Where its text comes from, one of `textSource`.
	TextSource  string `json:"textSource"`
	Authorable  bool   `json:"authorable"`
	Uploadable  bool   `json:"uploadable"`
	Generatable bool   `json:"generatable"`
}

// MediaUrl An address that opens one file of a resource by itself, for what
// is given an address and nothing else: an image, a media player, a download
// link (contract/TRANSPORT-HTTP.md, An address that opens one file).
type MediaUrl struct {
	// Url The address, under the client's own base URL. Whoever holds it can
	// read the file until it ends.
	Url string `json:"url"`
	// ExpiresInSeconds How long the address is good for, from when the gateway
	// minted the token in it. A read begun by then is answered whole.
	ExpiresInSeconds int `json:"expiresInSeconds"`
}

// MemoryGraphConfig A graph held in the memory of the one process that is
// given it: for a test. It cannot be shared between processes, so a service
// that writes the graph for another to read, or reads what another wrote,
// refuses it.
type MemoryGraphConfig struct {
	Type MemoryGraphConfigType `json:"type"`
}

func (MemoryGraphConfig) memberOfGraphConfig()   {}
func (MemoryGraphConfig) told() (string, string) { return "type", "memory" }

type MemoryGraphConfigType string

// The values of MemoryGraphConfigType.
const (
	MemoryGraphConfigTypeMemory MemoryGraphConfigType = "memory"
)

// Valid is whether e is one of MemoryGraphConfigType's values.
func (e MemoryGraphConfigType) Valid() bool {
	switch e {
	case MemoryGraphConfigTypeMemory:
		return true
	}
	return false
}

// MemoryLimit The memory ceiling: a whole number of gigabytes or megabytes,
// `8G` or `512M`.
type MemoryLimit string

// MemoryVectorsConfig A vector index held in the memory of the one process
// that is given it: for a test. It cannot be shared between processes, so a
// service that writes the index for another to search, or searches what
// another wrote, refuses it.
type MemoryVectorsConfig struct {
	Type MemoryVectorsConfigType `json:"type"`
}

func (MemoryVectorsConfig) memberOfVectorsConfig() {}
func (MemoryVectorsConfig) told() (string, string) { return "type", "memory" }

type MemoryVectorsConfigType string

// The values of MemoryVectorsConfigType.
const (
	MemoryVectorsConfigTypeMemory MemoryVectorsConfigType = "memory"
)

// Valid is whether e is one of MemoryVectorsConfigType's values.
func (e MemoryVectorsConfigType) Valid() bool {
	switch e {
	case MemoryVectorsConfigTypeMemory:
		return true
	}
	return false
}

// MessageUpload The multipart upload of a turn with its message. A client
// sends it to the gateway's `PUT
// /conversations/{conversationId}/turns/{turnId}`, which forwards it
// untouched to the Archivist's route of the same path. The Archivist makes
// the message a resource, chooses where its file goes, and adds the turn. The
// two ids of the path name the turn, so an upload sent again under them is
// the same one.
type MessageUpload struct {
	// Name The message's name, as its resource has it. The first turn's is the
	// conversation's title until the conversation is named.
	Name string `json:"name"`
	// File The message's bytes, as the part carries them.
	File Binary `json:"file"`
	// Format Media type of the message (e.g. text/markdown)
	Format string `json:"format"`
	// PriorTurnId The turn this one comes after. Absent for a turn that comes
	// after none: the conversation's first, or a second beginning of it.
	PriorTurnId *TurnId `json:"priorTurnId,omitempty"`
	// RunId The run of a model that made the message. The turn ends it. Absent
	// when no run did.
	RunId *RunId `json:"runId,omitempty"`
	// Instrument What the message was written with, when the uploader says: a
	// JSON-stringified array of Instrument, never empty. The knowledge base
	// records it on the event that makes the resource and on the one that adds
	// the turn, as the uploader's own word.
	Instrument *string `json:"instrument,omitempty"`
}

// Metadata What names a document, as Kubernetes names an object. Documents
// refer to one another by `name`.
type Metadata struct {
	// Name The document's name: lower-case letters, digits and `-`, beginning
	// and ending with a letter or digit. It names the document, never the
	// knowledge base.
	Name string `json:"name"`
	// Namespace The Kubernetes namespace the document belongs in. The launcher
	// reads none.
	Namespace *string `json:"namespace,omitempty"`
	// Labels Kubernetes labels. The launcher reads none.
	Labels *map[string]string `json:"labels,omitempty"`
	// Annotations Kubernetes annotations. The launcher reads none.
	Annotations *map[string]string `json:"annotations,omitempty"`
}

// Motivation Xynolog-supported W3C Web Annotation motivations -
// https://www.w3.org/TR/annotation-vocab/#motivation
type Motivation string

// The values of Motivation.
const (
	MotivationAssessing    Motivation = "assessing"
	MotivationCommenting   Motivation = "commenting"
	MotivationHighlighting Motivation = "highlighting"
	MotivationLinking      Motivation = "linking"
	MotivationTagging      Motivation = "tagging"
)

// Valid is whether e is one of Motivation's values.
func (e Motivation) Valid() bool {
	switch e {
	case MotivationAssessing, MotivationCommenting, MotivationHighlighting, MotivationLinking, MotivationTagging:
		return true
	}
	return false
}

// Neo4jGraphConfig A graph kept in a Neo4j database.
type Neo4jGraphConfig struct {
	Type Neo4jGraphConfigType `json:"type"`
	Uri  Neo4jUri             `json:"uri"`
	// Username The user the service connects as.
	Username string `json:"username"`
	// PasswordEnv The environment variable holding that user's password. The
	// password is never a value here.
	PasswordEnv string `json:"passwordEnv"`
	// Database Which of the server's databases holds the graph.
	Database string `json:"database"`
}

func (Neo4jGraphConfig) memberOfGraphConfig()   {}
func (Neo4jGraphConfig) told() (string, string) { return "type", "neo4j" }

type Neo4jGraphConfigType string

// The values of Neo4jGraphConfigType.
const (
	Neo4jGraphConfigTypeNeo4j Neo4jGraphConfigType = "neo4j"
)

// Valid is whether e is one of Neo4jGraphConfigType's values.
func (e Neo4jGraphConfigType) Valid() bool {
	switch e {
	case Neo4jGraphConfigTypeNeo4j:
		return true
	}
	return false
}

// Neo4jUri Where a Neo4j listens, and how it is reached: the scheme picks the
// connection. `bolt://` is Bolt (`bolt://host:7687`); `bolt+s://` is Bolt
// encrypted, with the server's certificate verified. There is no
// `bolt+ssc://`: a server's certificate is verified or the connection is
// refused, since encryption to a server nobody verified proves nothing about
// who answers. A private certificate authority is trusted through the system
// certificates of the container that connects. `http://` or `https://` is the
// server's Query API (`http://host:7474`). A service that speaks Bolt only
// refuses an HTTP address when it starts.
type Neo4jUri string

// NewKnowledgeBase What registering a knowledge base takes: everything a
// registered one holds but its id, which the client's list makes. It has a
// did, because registering follows a sign-in: the knowledge base has already
// said what it is.
type NewKnowledgeBase struct {
	// Label What a person reads the knowledge base as. Once the knowledge base
	// has described itself, its own name.
	Label    string     `json:"label"`
	Endpoint KbEndpoint `json:"endpoint"`
	// Did The did the knowledge base reported of itself.
	Did KbDid `json:"did"`
	// LastRead The last time the knowledge base described itself. Absent until
	// it has, in an answer that carried this entry's did.
	LastRead *KbRead `json:"lastRead,omitempty"`
}

// OcrConfidence How well an OCR engine read the pixels.
type OcrConfidence struct {
	// Mean Mean per-word confidence, 0-100.
	Mean float64 `json:"mean"`
	// LowConfidenceWords Words the engine was unsure of.
	LowConfidenceWords int `json:"lowConfidenceWords"`
	TotalWords         int `json:"totalWords"`
}

// OllamaEmbeddingConfig An embedding model served by an Ollama.
type OllamaEmbeddingConfig struct {
	Type OllamaEmbeddingConfigType `json:"type"`
	// Model The model asked for, by the name the Ollama serves it under.
	Model string `json:"model"`
	// BaseUrl The address the Ollama's API is reached at (`http://host:11434`).
	BaseUrl string `json:"baseUrl"`
}

func (OllamaEmbeddingConfig) memberOfEmbeddingConfig() {}
func (OllamaEmbeddingConfig) told() (string, string)   { return "type", "ollama" }

type OllamaEmbeddingConfigType string

// The values of OllamaEmbeddingConfigType.
const (
	OllamaEmbeddingConfigTypeOllama OllamaEmbeddingConfigType = "ollama"
)

// Valid is whether e is one of OllamaEmbeddingConfigType's values.
func (e OllamaEmbeddingConfigType) Valid() bool {
	switch e {
	case OllamaEmbeddingConfigTypeOllama:
		return true
	}
	return false
}

// OneOrMoreAgents One Agent, or a non-empty list of them: the parties PROV-O
// and the Web Annotation model let a resource or an annotation name in one
// place, as one agent or several.
type OneOrMoreAgents struct {
	union[OneOrMoreAgentsMember]
}

// OneOrMoreAgentsMember is a member of OneOrMoreAgents: Agent,
// OneOrMoreAgentsList.
type OneOrMoreAgentsMember interface {
	memberOfOneOrMoreAgents()
}

// Member is the member this value is: the one whose schema admits it.
func (u OneOrMoreAgents) Member() (any, error) {
	return u.member("OneOrMoreAgents", oneOrMoreAgentsMembers)
}

// oneOrMoreAgentsMembers is what each member of OneOrMoreAgents admits, and
// how a value of it is read.
var oneOrMoreAgentsMembers = []unionMember{
	{"Agent", readAs[Agent], []signature{{kind: objectKind, required: []string{"@type", "@id"}, allowed: []string{"@type", "@id", "name"}, fixed: []fixedValues{{"@type", []any{"Person"}}}}, {kind: objectKind, required: []string{"@type", "@id"}, allowed: []string{"@type", "@id", "name"}, fixed: []fixedValues{{"@type", []any{"Software"}}}}}},
	{"OneOrMoreAgentsList", readAs[OneOrMoreAgentsList], []signature{{kind: listKind}}},
}

// OneOrMoreAgentsList is a OneOrMoreAgents that is a list.
type OneOrMoreAgentsList []Agent

func (OneOrMoreAgentsList) memberOfOneOrMoreAgents() {}

// OneOrMoreStrings One string, or a non-empty list of them: a JSON-LD term
// that may take one value or several.
type OneOrMoreStrings struct {
	union[OneOrMoreStringsMember]
}

// OneOrMoreStringsMember is a member of OneOrMoreStrings:
// OneOrMoreStringsText, OneOrMoreStringsList.
type OneOrMoreStringsMember interface {
	memberOfOneOrMoreStrings()
}

// Member is the member this value is: the one whose schema admits it.
func (u OneOrMoreStrings) Member() (any, error) {
	return u.member("OneOrMoreStrings", oneOrMoreStringsMembers)
}

// oneOrMoreStringsMembers is what each member of OneOrMoreStrings admits, and
// how a value of it is read.
var oneOrMoreStringsMembers = []unionMember{
	{"OneOrMoreStringsText", readAs[OneOrMoreStringsText], []signature{{kind: textKind}}},
	{"OneOrMoreStringsList", readAs[OneOrMoreStringsList], []signature{{kind: listKind}}},
}

// OneOrMoreStringsList is a OneOrMoreStrings that is a list.
type OneOrMoreStringsList []string

func (OneOrMoreStringsList) memberOfOneOrMoreStrings() {}

// OneOrMoreStringsText is a OneOrMoreStrings that is text.
type OneOrMoreStringsText string

func (OneOrMoreStringsText) memberOfOneOrMoreStrings() {}

// OneOrMoreUris One URI, or a non-empty list of them: a JSON-LD term that may
// name one resource or several.
type OneOrMoreUris struct {
	union[OneOrMoreUrisMember]
}

// OneOrMoreUrisMember is a member of OneOrMoreUris: OneOrMoreUrisText,
// OneOrMoreUrisList.
type OneOrMoreUrisMember interface {
	memberOfOneOrMoreUris()
}

// Member is the member this value is: the one whose schema admits it.
func (u OneOrMoreUris) Member() (any, error) { return u.member("OneOrMoreUris", oneOrMoreUrisMembers) }

// oneOrMoreUrisMembers is what each member of OneOrMoreUris admits, and how a
// value of it is read.
var oneOrMoreUrisMembers = []unionMember{
	{"OneOrMoreUrisText", readAs[OneOrMoreUrisText], []signature{{kind: textKind}}},
	{"OneOrMoreUrisList", readAs[OneOrMoreUrisList], []signature{{kind: listKind}}},
}

// OneOrMoreUrisList is a OneOrMoreUris that is a list.
type OneOrMoreUrisList []string

func (OneOrMoreUrisList) memberOfOneOrMoreUris() {}

// OneOrMoreUrisText is a OneOrMoreUris that is text.
type OneOrMoreUrisText string

func (OneOrMoreUrisText) memberOfOneOrMoreUris() {}

// OpenResource A resource open in a knowledge base: which resource, the name
// it is shown by, when it was opened and its place among the others open
// there. A registry shows them by their places, and two in one place by when
// each was opened, first first.
type OpenResource struct {
	// Id The resource.
	Id ResourceId `json:"id"`
	// Name The name the resource is shown by.
	Name string `json:"name"`
	// OpenedAt When the resource was opened, in milliseconds since the Unix
	// epoch. Opening it again while it is open changes neither this nor its
	// place.
	OpenedAt int `json:"openedAt"`
	// Order The resource's place among those open in the knowledge base. One
	// opened is given the place after the last taken, so a place freed by
	// closing one is not given twice; a move gives each its place in the new
	// order, counted from 0.
	Order int `json:"order"`
	// MediaType The resource's media type, which its icon is chosen by. Absent
	// when it is not known.
	MediaType *string `json:"mediaType,omitempty"`
	// StorageUri Where the resource is in the knowledge base's working tree, as
	// a URI (file://docs/overview.md). Absent when it is not known.
	StorageUri *string `json:"storageUri,omitempty"`
}

// OperationName A request/reply operation of the bus, by its request channel:
// each of definitions/tables/bus/registry.ml's operations, in its order.
// Which an operation is decides what its request, its result and its failure
// carry.
type OperationName string

// The values of OperationName.
const (
	OperationNameBindUpdateBody                   OperationName = "bind:update-body"
	OperationNameBrowseResourceRequested          OperationName = "browse:resource-requested"
	OperationNameBrowseResourcesRequested         OperationName = "browse:resources-requested"
	OperationNameBrowseAnnotationRequested        OperationName = "browse:annotation-requested"
	OperationNameBrowseAnnotationHistoryRequested OperationName = "browse:annotation-history-requested"
	OperationNameBrowseEventsRequested            OperationName = "browse:events-requested"
	OperationNameBrowseEntityTypesRequested       OperationName = "browse:entity-types-requested"
	OperationNameBrowseTagSchemasRequested        OperationName = "browse:tag-schemas-requested"
	OperationNameBrowseEnginesRequested           OperationName = "browse:engines-requested"
	OperationNameBrowseProfilesRequested          OperationName = "browse:profiles-requested"
	OperationNameBrowseKbRequested                OperationName = "browse:kb-requested"
	OperationNameBrowseDirectoryRequested         OperationName = "browse:directory-requested"
	OperationNameBrowseConversationsRequested     OperationName = "browse:conversations-requested"
	OperationNameFrameAddEntityType               OperationName = "frame:add-entity-type"
	OperationNameFrameAddTagSchema                OperationName = "frame:add-tag-schema"
	OperationNameGatherRequested                  OperationName = "gather:requested"
	OperationNameGatherResourceRequested          OperationName = "gather:resource-requested"
	OperationNameGatherSummaryRequested           OperationName = "gather:summary-requested"
	OperationNameGatherReferencedByRequested      OperationName = "gather:referenced-by-requested"
	OperationNameGatherLimitsRequested            OperationName = "gather:limits-requested"
	OperationNameJobCreate                        OperationName = "job:create"
	OperationNameJobAsk                           OperationName = "job:ask"
	OperationNameJobStatusRequested               OperationName = "job:status-requested"
	OperationNameJobListRequested                 OperationName = "job:list-requested"
	OperationNameJobTake                          OperationName = "job:take"
	OperationNameJobClaim                         OperationName = "job:claim"
	OperationNameJobSettle                        OperationName = "job:settle"
	OperationNameJobCancelRequested               OperationName = "job:cancel-requested"
	OperationNameJobRegisterWorkers               OperationName = "job:register-workers"
	OperationNameJobWorkersRequested              OperationName = "job:workers-requested"
	OperationNameJobAppend                        OperationName = "job:append"
	OperationNameConversationStartRun             OperationName = "conversation:start-run"
	OperationNameConversationCallTools            OperationName = "conversation:call-tools"
	OperationNameConversationReturnTool           OperationName = "conversation:return-tool"
	OperationNameConversationEndRun               OperationName = "conversation:end-run"
	OperationNameMarkCreateRequest                OperationName = "mark:create-request"
	OperationNameMarkCommit                       OperationName = "mark:commit"
	OperationNameMarkDelete                       OperationName = "mark:delete"
	OperationNameMarkArchive                      OperationName = "mark:archive"
	OperationNameMarkUnarchive                    OperationName = "mark:unarchive"
	OperationNameMarkUpdateEntityTypes            OperationName = "mark:update-entity-types"
	OperationNameMarkNameConversation             OperationName = "mark:name-conversation"
	OperationNameMatchSearchRequested             OperationName = "match:search-requested"
	OperationNameMatchResourcesRequested          OperationName = "match:resources-requested"
	OperationNameMatchLimitsRequested             OperationName = "match:limits-requested"
	OperationNameWeaveRebuild                     OperationName = "weave:rebuild"
	OperationNameYieldCreate                      OperationName = "yield:create"
	OperationNameYieldClonePersist                OperationName = "yield:clone-persist"
	OperationNameYieldUpdate                      OperationName = "yield:update"
	OperationNameYieldCloneCreate                 OperationName = "yield:clone-create"
	OperationNameYieldCloneResourceRequested      OperationName = "yield:clone-resource-requested"
	OperationNameYieldCloneTokenRequested         OperationName = "yield:clone-token-requested"
	OperationNameYieldAddTurn                     OperationName = "yield:add-turn"
)

// Valid is whether e is one of OperationName's values.
func (e OperationName) Valid() bool {
	switch e {
	case OperationNameBindUpdateBody, OperationNameBrowseResourceRequested, OperationNameBrowseResourcesRequested, OperationNameBrowseAnnotationRequested, OperationNameBrowseAnnotationHistoryRequested, OperationNameBrowseEventsRequested, OperationNameBrowseEntityTypesRequested, OperationNameBrowseTagSchemasRequested, OperationNameBrowseEnginesRequested, OperationNameBrowseProfilesRequested, OperationNameBrowseKbRequested, OperationNameBrowseDirectoryRequested, OperationNameBrowseConversationsRequested, OperationNameFrameAddEntityType, OperationNameFrameAddTagSchema, OperationNameGatherRequested, OperationNameGatherResourceRequested, OperationNameGatherSummaryRequested, OperationNameGatherReferencedByRequested, OperationNameGatherLimitsRequested, OperationNameJobCreate, OperationNameJobAsk, OperationNameJobStatusRequested, OperationNameJobListRequested, OperationNameJobTake, OperationNameJobClaim, OperationNameJobSettle, OperationNameJobCancelRequested, OperationNameJobRegisterWorkers, OperationNameJobWorkersRequested, OperationNameJobAppend, OperationNameConversationStartRun, OperationNameConversationCallTools, OperationNameConversationReturnTool, OperationNameConversationEndRun, OperationNameMarkCreateRequest, OperationNameMarkCommit, OperationNameMarkDelete, OperationNameMarkArchive, OperationNameMarkUnarchive, OperationNameMarkUpdateEntityTypes, OperationNameMarkNameConversation, OperationNameMatchSearchRequested, OperationNameMatchResourcesRequested, OperationNameMatchLimitsRequested, OperationNameWeaveRebuild, OperationNameYieldCreate, OperationNameYieldClonePersist, OperationNameYieldUpdate, OperationNameYieldCloneCreate, OperationNameYieldCloneResourceRequested, OperationNameYieldCloneTokenRequested, OperationNameYieldAddTurn:
		return true
	}
	return false
}

// OriginLearned How the address a resource came from was learned, in the word
// of whoever yielded the resource. 'given': the application the content was
// in handed the address over with it. 'read': the address was looked for, as
// in the page a browser had in front, so it may be the wrong one. 'stated': a
// person typed the address, or corrected it. Never defaulted: an address
// whose learning is not known is not recorded.
type OriginLearned string

// The values of OriginLearned.
const (
	OriginLearnedGiven  OriginLearned = "given"
	OriginLearnedRead   OriginLearned = "read"
	OriginLearnedStated OriginLearned = "stated"
)

// Valid is whether e is one of OriginLearned's values.
func (e OriginLearned) Valid() bool {
	switch e {
	case OriginLearnedGiven, OriginLearnedRead, OriginLearnedStated:
		return true
	}
	return false
}

// OutputStream Which of a container's streams a line was on.
type OutputStream string

// The values of OutputStream.
const (
	OutputStreamStdout OutputStream = "stdout"
	OutputStreamStderr OutputStream = "stderr"
)

// Valid is whether e is one of OutputStream's values.
func (e OutputStream) Valid() bool {
	switch e {
	case OutputStreamStdout, OutputStreamStderr:
		return true
	}
	return false
}

// PageAnchoredText What the bytes of an anchored text are, as JSON, where its
// words have places on pages: the text with each word's place, the words
// packed in lines, or a decline naming why there is no text.
// definitions/tables/text/unpack_cases.ml states the ExtractionOutcome each
// unpacks to, and what is refused that no schema can state.
type PageAnchoredText struct {
	union[PageAnchoredTextMember]
}

// PageAnchoredTextMember is a member of PageAnchoredText:
// PageAnchoredTextExtracted, PageAnchoredTextDeclined.
type PageAnchoredTextMember interface {
	memberOfPageAnchoredText()
}

// Member is the member this value is: the one whose schema admits it.
func (u PageAnchoredText) Member() (any, error) {
	return u.member("PageAnchoredText", pageAnchoredTextMembers)
}

// pageAnchoredTextMembers is what each member of PageAnchoredText admits, and
// how a value of it is read.
var pageAnchoredTextMembers = []unionMember{
	{"PageAnchoredTextExtracted", readAs[PageAnchoredTextExtracted], []signature{{kind: objectKind, required: []string{"text", "lines", "method"}, allowed: []string{"text", "lines", "method", "pdfClass", "ocrConfidence", "unreadPages"}, fixed: []fixedValues{{"method", []any{"pdf-text-layer", "table", "form", "ocr", "transcribed"}}, {"pdfClass", []any{"A", "B", "C", "D", "E", "F", "G"}}}}}},
	{"PageAnchoredTextDeclined", readAs[PageAnchoredTextDeclined], []signature{{kind: objectKind, required: []string{"declined"}, allowed: []string{"declined"}, fixed: []fixedValues{{"declined", []any{"no-text-layer", "encrypted", "corrupt", "too-large", "language-not-taken"}}}}}},
}

// PageAnchoredTextDeclined A decline: the content was read, and gave no text.
type PageAnchoredTextDeclined struct {
	// Declined Why extraction yielded nothing, by class.
	Declined ExtractionDeclinedReason `json:"declined"`
}

func (PageAnchoredTextDeclined) memberOfPageAnchoredText() {}

// PageAnchoredTextExtracted A text, where each of its words is on the pages,
// and how the text was read.
type PageAnchoredTextExtracted struct {
	// Text Reading-order text of the whole resource.
	Text string `json:"text"`
	// Lines Where each word of `text` is, line by line. The words of a line are
	// packed under what they share, and a line's place in the list says nothing
	// of its place in the text.
	Lines []PageAnchoredTextExtractedLinesItem `json:"lines"`
	// Method How the text was extracted.
	Method ExtractionMethod `json:"method"`
	// PdfClass PDF classification, when the source was a PDF.
	PdfClass *PdfClass `json:"pdfClass,omitempty"`
	// OcrConfidence How well the engine read the pixels, when any of this text
	// came from OCR.
	OcrConfidence *OcrConfidence `json:"ocrConfidence,omitempty"`
	// UnreadPages 1-indexed pages this extraction could not read — present only
	// for partially covered documents (class C).
	UnreadPages *[]int `json:"unreadPages,omitempty"`
}

func (PageAnchoredTextExtracted) memberOfPageAnchoredText() {}

// MarshalJSON writes v, each list its schema requires that Go holds as nil
// written as the empty list.
func (v PageAnchoredTextExtracted) MarshalJSON() ([]byte, error) {
	type written PageAnchoredTextExtracted
	v.Lines = listOf(v.Lines)
	return json.Marshal(written(v))
}

// PageAnchoredTextExtractedLinesItem Words that share a page, a baseline and
// a height.
type PageAnchoredTextExtractedLinesItem struct {
	// P The page, counted from 1.
	P int `json:"p"`
	// Y The words' vertical position in PDF points, from the bottom of the page.
	Y float64 `json:"y"`
	// H The words' height in PDF points.
	H float64 `json:"h"`
	// Words Each word as `[x, width, start, end]`: its horizontal position and
	// width in PDF points, and the offsets of its text in `text`, which are
	// whole numbers of Unicode code points from the start of `text`.
	Words [][]float64 `json:"words"`
}

// MarshalJSON writes v, each list its schema requires that Go holds as nil
// written as the empty list.
func (v PageAnchoredTextExtractedLinesItem) MarshalJSON() ([]byte, error) {
	type written PageAnchoredTextExtractedLinesItem
	v.Words = listOf(v.Words)
	return json.Marshal(written(v))
}

// PathHole A part of a path that a table writes in braces, by its name, and
// what fills it.
type PathHole struct {
	// Name Its name, as it is in the braces.
	Name string `json:"name"`
	// What What fills it, in prose.
	What string `json:"what"`
	// Schema The schema of the text that fills it.
	Schema any `json:"schema"`
}

// PdfClass The class a PDF is sorted into, which decides how its text is
// read. definitions/tables/worker/extraction_cases.ml states what each class
// is.
type PdfClass string

// The values of PdfClass.
const (
	PdfClassA PdfClass = "A"
	PdfClassB PdfClass = "B"
	PdfClassC PdfClass = "C"
	PdfClassD PdfClass = "D"
	PdfClassE PdfClass = "E"
	PdfClassF PdfClass = "F"
	PdfClassG PdfClass = "G"
)

// Valid is whether e is one of PdfClass's values.
func (e PdfClass) Valid() bool {
	switch e {
	case PdfClassA, PdfClassB, PdfClassC, PdfClassD, PdfClassE, PdfClassF, PdfClassG:
		return true
	}
	return false
}

// PdfCoordinate A rectangle on a page of a PDF, in PDF points from the page's
// bottom-left corner, y increasing upward: what the value of a PDF's
// FragmentSelector names. RFC 3778, whose parameters that value has, measures
// from the top left corner instead.
type PdfCoordinate struct {
	// Page The page the rectangle is on.
	Page int `json:"page"`
	// X The rectangle's left edge.
	X float64 `json:"x"`
	// Y The rectangle's bottom edge.
	Y float64 `json:"y"`
	// Width The rectangle's width.
	Width float64 `json:"width"`
	// Height The rectangle's height.
	Height float64 `json:"height"`
}

// PdfTextItem One positioned text run. Coordinates are PDF points with the
// origin at the bottom-left of the page, Y increasing upward; the flip to
// canvas pixels happens in the browser.
type PdfTextItem struct {
	// Start Offset into AnchoredText.text, in Unicode code points from its
	// start, inclusive.
	Start int `json:"start"`
	// End Offset into AnchoredText.text, in Unicode code points from its start,
	// exclusive.
	End int `json:"end"`
	// Page 1-indexed page number.
	Page   int     `json:"page"`
	X      float64 `json:"x"`
	Y      float64 `json:"y"`
	Width  float64 `json:"width"`
	Height float64 `json:"height"`
}

// PendingAnnotation The annotation a mark state unit is composing, from the
// selection a request asked for, until it is submitted or cancelled.
type PendingAnnotation struct {
	Selector   AnnotationSelector `json:"selector"`
	Motivation Motivation         `json:"motivation"`
}

// PendingAuthorization What a sign-in by a page redirect remembers across the
// trip to the issuer and back: the verifier and the state the issuer's
// response must match, where the person was connecting, what they believed
// they were connecting to, and the issuer's endpoints, so its completion asks
// nothing twice.
type PendingAuthorization struct {
	// State What the issuer's response must carry back to belong to this
	// sign-in: random, as base64url.
	State string `json:"state"`
	// Verifier The PKCE code verifier (RFC 7636) the authorization code is
	// exchanged with: random, as base64url.
	Verifier string `json:"verifier"`
	// RedirectUri Where the issuer sends the person back to, named again when
	// the code is exchanged.
	RedirectUri string `json:"redirectUri"`
	// Target Where the person was connecting.
	Target HttpEndpoint `json:"target"`
	// Issuer The issuer the knowledge base trusts, and the endpoints of it a
	// client uses.
	Issuer PendingAuthorizationIssuer `json:"issuer"`
	// KbId The registered knowledge base being signed in to again. Absent when
	// it is none.
	KbId *string `json:"kbId,omitempty"`
	// ExpectedDid The did of what the person believed they clicked, checked
	// against the answer and never assumed. Absent when they named nothing.
	ExpectedDid *KbDid `json:"expectedDid,omitempty"`
	// ExpectedName The name of what the person believed they clicked. Absent
	// when they named nothing.
	ExpectedName *string `json:"expectedName,omitempty"`
}

// PendingAuthorizationIssuer The issuer the knowledge base trusts, and the
// endpoints of it a client uses.
type PendingAuthorizationIssuer struct {
	// Issuer The issuer's identifier.
	Issuer string `json:"issuer"`
	// Authorization The issuer's authorization endpoint, where the person is
	// sent.
	Authorization string `json:"authorization"`
	// Token The issuer's token endpoint, where the code is exchanged.
	Token string `json:"token"`
	// Device The issuer's device authorization endpoint (RFC 8628). Absent when
	// the issuer has none.
	Device *string `json:"device,omitempty"`
	// Revocation The issuer's revocation endpoint (RFC 7009). Absent when the
	// issuer has none.
	Revocation *string `json:"revocation,omitempty"`
}

// PermissionDenied A request was refused for lack of permission. What the
// session's signals raise (definitions/tables/client/surface.ml's
// `sessionSignals`).
type PermissionDenied struct {
	// Detail The refusal's own message, untranslated; null when it gave none.
	Detail *string `json:"detail"`
}

// PersistedEventId `p-<scope>-<sequenceNumber>` — the id of a persisted event
// delivered on a scoped subscription, or of the `bus:resume-gap` that stands
// for every event up to that one. Resumable: send it back as that scope's
// `lastEventId`. Stable across connections, so a client dedups by it.
type PersistedEventId string

// PrincipalProfileCommand Bus command saying what a principal is called. The
// gateway publishes it when a principal ACTS, carrying the display name it
// just verified on its token, a person's or an agent's. Nobody else may emit
// it, so a profile is its issuer's word and never its owner's own. The Stower
// persists it as principal:profiled, and only when the name differs from the
// latest one recorded for that DID — so the log holds one line per name a
// principal has had, not one per act. A name is a fact ABOUT an identity,
// never part of the record of an act: no artifact carries it, and readers
// resolve it from the profiles projection. Published for a person and for an
// agent alike; never for a request that merely reads.
type PrincipalProfileCommand struct {
	// UserId The principal's DID, injected by the /bus/emit gateway from the
	// verified token. Clients do not set this.
	UserId *UserId `json:"_userId,omitempty"`
	// Name The display name: the issuer's `name` claim, as verified on the token
	// that carried an act. A token with no name produces no command: the issuer
	// is where a principal's name is set, and the name last recorded stays.
	Name string `json:"name"`
}

// PrincipalProfiledPayload Payload for principal:profiled — what this
// principal is called, as the issuer's verified `name` claim said, recorded
// once per change in that principal's own stream. The event's `userId` is the
// principal's DID; this payload is the fact about it. Provenance never reads
// it: every artifact joins on the DID alone, and this is projected into
// `profiles` of definitions/tables/archivist/derived.ml for readers to
// resolve against. Two lines for one DID mean the name changed, and the
// timestamps say when — which is why no artifact ever had to freeze a copy.
type PrincipalProfiledPayload struct {
	// Name The display name as of this event: the issuer's verified `name`
	// claim.
	Name string `json:"name"`
}

// PrincipalsRoles definitions/tables/principals/roles.ml: the claims a token
// carries for the gateway to read its holder's roles and kind by, and each
// role.
type PrincipalsRoles struct {
	// Comment The rule the table states, in prose.
	Comment string `json:"$comment"`
	// RolesClaim The claim whose value is a flat array of the account's roles.
	RolesClaim string `json:"rolesClaim"`
	// Roles Each role the gateway reads.
	Roles []PrincipalsRolesRolesItem `json:"roles"`
	// KindClaim The claim that says what kind of account the token's is.
	KindClaim string `json:"kindClaim"`
	// AgentKind What the kind claim holds on an agent's account. A person's
	// account carries any other value, or none.
	AgentKind string `json:"agentKind"`
}

// MarshalJSON writes v, each list its schema requires that Go holds as nil
// written as the empty list.
func (v PrincipalsRoles) MarshalJSON() ([]byte, error) {
	type written PrincipalsRoles
	v.Roles = listOf(v.Roles)
	return json.Marshal(written(v))
}

type PrincipalsRolesRolesItem struct {
	// Role The role, as the token carries it.
	Role string `json:"role"`
	// Docs What it grants, in prose.
	Docs string `json:"docs"`
}

// ProducedBytes are bytes the SDK opens and reads, from the first byte, each
// time they are sent.
type ProducedBytes struct {
	// Open opens the bytes afresh, from the first byte. Whoever opens them
	// closes what it opened.
	Open func() (io.ReadCloser, error)
	// Length is how many bytes every opening gives: nil when that is not known.
	Length *int64
}

func (ProducedBytes) memberOfByteSource() {}

// Profile What a principal is called, and since when: the profile its latest
// `principal:profiled` event gives.
type Profile struct {
	// Name The name its issuer last gave it.
	Name string `json:"name"`
	// Since The timestamp of the event that gave it.
	Since string `json:"since"`
}

// ProfilesProjection What the principals of a knowledge base are called:
// `profiles` of definitions/tables/archivist/derived.ml, the sum of the
// `principal:profiled` events. The Archivist writes it, and reads it to name
// the principals a reply mentions. Written as JSON indented by two spaces.
type ProfilesProjection struct {
	// Profiles Each principal's current profile, keyed by its DID, in the order
	// of the DIDs' bytes, whatever order their streams were read in.
	Profiles map[string]Profile `json:"profiles"`
}

// Progress One line of what an operation is doing, as the command line would
// tell a person, without colour. A secret value the launcher generated or
// read never appears in one.
type Progress struct {
	RequestId RequestId `json:"requestId"`
	// Kind What the line is: narration (log, note), an outcome (ok, warn, fail),
	// a heading (banner, section), a timestamp (stamp), a runtime command about
	// to run (command), or text the operation printed (output).
	Kind ProgressKind `json:"kind"`
	// Text The line.
	Text string `json:"text"`
}

// ProgressKind What the line is: narration (log, note), an outcome (ok, warn,
// fail), a heading (banner, section), a timestamp (stamp), a runtime command
// about to run (command), or text the operation printed (output).
type ProgressKind string

// The values of ProgressKind.
const (
	ProgressKindLog     ProgressKind = "log"
	ProgressKindNote    ProgressKind = "note"
	ProgressKindOk      ProgressKind = "ok"
	ProgressKindWarn    ProgressKind = "warn"
	ProgressKindFail    ProgressKind = "fail"
	ProgressKindBanner  ProgressKind = "banner"
	ProgressKindSection ProgressKind = "section"
	ProgressKindStamp   ProgressKind = "stamp"
	ProgressKindCommand ProgressKind = "command"
	ProgressKindOutput  ProgressKind = "output"
)

// Valid is whether e is one of ProgressKind's values.
func (e ProgressKind) Valid() bool {
	switch e {
	case ProgressKindLog, ProgressKindNote, ProgressKindOk, ProgressKindWarn, ProgressKindFail, ProgressKindBanner, ProgressKindSection, ProgressKindStamp, ProgressKindCommand, ProgressKindOutput:
		return true
	}
	return false
}

// ProjectConfig A knowledge base's committed project file, `projectFile` of
// definitions/tables/archivist/layout.ml: its name, whether its changes are
// staged in git, and its permanent identity. A deployment's documents never
// restate any of it.
type ProjectConfig struct {
	// Project The knowledge base's name.
	Project ProjectConfigProject `json:"project"`
	// Git How the knowledge base's changes reach git.
	Git ProjectConfigGit `json:"git"`
	// Site The knowledge base's identity.
	Site ProjectConfigSite `json:"site"`
}

// ProjectConfigGit How the knowledge base's changes reach git.
type ProjectConfigGit struct {
	// Sync Whether changes to the working tree and the event log are staged in
	// git as they are made.
	Sync bool `json:"sync"`
}

// ProjectConfigProject The knowledge base's name.
type ProjectConfigProject struct {
	// Name The knowledge base's name, which decides where its state is kept.
	Name string `json:"name"`
	// Version A version the knowledge base's author gives it. Nothing changes
	// it.
	Version *string `json:"version,omitempty"`
}

// ProjectConfigSite The knowledge base's identity.
type ProjectConfigSite struct {
	// Domain The knowledge base's permanent identity, in did:web's colon-path
	// form (`owner.github.io:repo`): stamped into every event it records, so
	// never a machine's address and never changed. Spelled as its DID spells it
	// (definitions/schemas/components/schemas/kb_did.ml).
	Domain string `json:"domain"`
	// SiteName The name people see for the knowledge base.
	SiteName string `json:"siteName"`
}

// ProtectedResourceMetadata OAuth 2.0 Protected Resource Metadata (RFC 9728):
// which authorization server this knowledge base trusts, served at
// /.well-known/oauth-protected-resource so a client — a desktop app, an MCP
// client — learns where to send a user to sign in without configuration. A
// 401 from any protected route points here in its WWW-Authenticate challenge.
type ProtectedResourceMetadata struct {
	// Resource This knowledge base's resource identifier: its did:web identity
	// resolved to an https URL (did:web:example.github.io:my-kb identifies
	// https://example.github.io/my-kb). This is the exact value a token's aud
	// claim must carry. It is an identifier, not an address — nothing
	// dereferences it, and a knowledge base reached over http in local
	// development still names itself by the https form, which is what makes the
	// value stable across every host, port and proxy it is reached through.
	Resource string `json:"resource"`
	// AuthorizationServers Issuer identifiers whose tokens this resource accepts
	// — the configured identity issuer.
	AuthorizationServers []string `json:"authorization_servers"`
	// BearerMethodsSupported How a bearer token reaches this resource: the
	// Authorization header only.
	BearerMethodsSupported []ProtectedResourceMetadataBearerMethodsSupportedItem `json:"bearer_methods_supported"`
	// ResourceName The knowledge base's name, for a client's sign-in prompt.
	ResourceName *string `json:"resource_name,omitempty"`
}

// MarshalJSON writes v, each list its schema requires that Go holds as nil
// written as the empty list.
func (v ProtectedResourceMetadata) MarshalJSON() ([]byte, error) {
	type written ProtectedResourceMetadata
	v.AuthorizationServers = listOf(v.AuthorizationServers)
	v.BearerMethodsSupported = listOf(v.BearerMethodsSupported)
	return json.Marshal(written(v))
}

type ProtectedResourceMetadataBearerMethodsSupportedItem string

// The values of ProtectedResourceMetadataBearerMethodsSupportedItem.
const (
	ProtectedResourceMetadataBearerMethodsSupportedItemHeader ProtectedResourceMetadataBearerMethodsSupportedItem = "header"
)

// Valid is whether e is one of
// ProtectedResourceMetadataBearerMethodsSupportedItem's values.
func (e ProtectedResourceMetadataBearerMethodsSupportedItem) Valid() bool {
	switch e {
	case ProtectedResourceMetadataBearerMethodsSupportedItemHeader:
		return true
	}
	return false
}

// Provider How an inference provider is reached.
type Provider struct {
	// BaseURL Where the provider's API is reached. Anthropic's own API, and the
	// shared Ollama, are stated by no baseURL.
	BaseURL *string    `json:"baseURL,omitempty"`
	ApiKey  *SecretRef `json:"apiKey,omitempty"`
}

// PutAnchoredTextRequest What uploading a resource's anchored text is handed:
// its bytes, a PageAnchoredText, and what the upload states of them. The
// transport states the rest of AnchoredTextFields, which is the same for
// every one: its `format` and its `rel`. AnchoredTextUpload is the multipart
// body the content transport sends of it.
type PutAnchoredTextRequest struct {
	// File The bytes, opened for each sending of the upload.
	File ByteSource
	// Instrument What this rendition was made with, each thing by its name, as
	// the upload or command that gave its bytes states: their own word, which
	// nothing checks. New bytes for a resource's display are a new rendition, so
	// the display carries what they were made with, or nothing where nothing was
	// stated. A rendition read from the graph, as a search's may be, does not
	// carry it.
	Instrument *[]Instrument
	// JobId The job this text is made for: one that yields it, or the one that
	// made the resource. Absent when it is added on its uploader's own account.
	JobId *JobId
	// Attempt The attempt of that job in which this is written, which its sender
	// holds. With `jobId`, and never without.
	Attempt *JobAttempt
	// ContentChecksum The checksum of the bytes this text was read from: the
	// display's, or those of a content it had before, as when it was given new
	// content while the text was read. The upload is refused where the display
	// never had them.
	ContentChecksum string
	// Replaces The checksum of the anchored text this one takes the place of,
	// which is the one read from the same bytes. Absent where there is none. The
	// upload is refused where those bytes have another by now.
	Replaces *string
	// Language IETF BCP 47 language tag (e.g., en, es-ES).
	Language *string
}

// PutBinaryRequest What uploading a resource is handed: its bytes, what the
// upload states of them, and, for a clone, its token. Each member is as a
// caller holds it; ResourceUpload is the multipart body the content transport
// sends of it.
type PutBinaryRequest struct {
	// Name What the resource is called, for people to read. Not empty, and at
	// most 1024 code points.
	Name string
	// File The bytes of the resource's display, opened for each sending of the
	// upload: the multipart body's `file` part each time.
	File ByteSource
	// Format Media type of the content (e.g. text/plain, text/markdown,
	// image/png)
	Format string
	// StorageUri Where the content lives (file://... for local). Required — the
	// client names the location; the server does not derive one. No part of its
	// path begins with a `.`, unless it is `.` alone. No other file is there,
	// and no resource holds one there, by whatever name of the place, though the
	// file be gone.
	StorageUri string
	// Language IETF BCP 47 language tag (e.g., en, es-ES).
	Language *string
	// Representations Further files of the resource, beside the display: the
	// multipart body's `representation` parts and its `representationFields`.
	Representations    *[]PutRepresentationRequest
	EntityTypes        *[]string
	SourceAnnotationId *AnnotationId
	SourceResourceId   *ResourceId
	// GenerationPrompt What whoever made the content was asked for, in the words
	// they were asked in.
	GenerationPrompt *string
	OriginatedFrom   *ResourceOrigin
	// Instrument What the emitter does this with, each thing by its name, when
	// they say: a model, an application, a pen. The knowledge base records it on
	// each event this command appends, beside the emitter's DID, as their own
	// word. Unlike `_userId`, which the gateway sets, nothing checks it.
	Instrument *[]Instrument
	// JobId The job this resource is made for. Absent when it is made on its
	// uploader's own account.
	JobId *JobId
	// Attempt The attempt of that job in which this is written, which its sender
	// holds. With `jobId`, and never without.
	Attempt *JobAttempt
	IsDraft *bool
	// CloneToken A clone token from `yield:clone-token-requested`. With it, the
	// resource is created as a clone of the token's source, inheriting its
	// entity types; `language`, `entityTypes`, `originatedFrom`,
	// `sourceAnnotationId`, `sourceResourceId` and `generationPrompt` are then
	// not read. `instrument` is: it says what the clone was made with.
	CloneToken      *string
	ArchiveOriginal *bool
}

// PutGivenTextRequest What uploading a text a model is given is handed: its
// bytes, and which text it is. GivenTextUpload is the multipart body the
// content transport sends of it.
type PutGivenTextRequest struct {
	MadeAs GivenTextKind
	// File The text's bytes, opened for each sending of the upload.
	File ByteSource
}

// PutMessageRequest What uploading a turn with its message is handed beside
// the conversation's id and the turn's: the message's bytes, and what the
// upload states of them and of the turn. Each member is as a caller holds it;
// MessageUpload is the multipart body the content transport sends of it.
type PutMessageRequest struct {
	// Name The message's name, as its resource has it. The first turn's is the
	// conversation's title until the conversation is named.
	Name string
	// File The message's bytes, opened for each sending of the upload: the
	// multipart body's `file` part each time.
	File ByteSource
	// Format Media type of the message (e.g. text/markdown)
	Format string
	// PriorTurnId The turn this one comes after. Absent for a turn that comes
	// after none: the conversation's first, or a second beginning of it.
	PriorTurnId *TurnId
	// RunId The run of a model that made the message. The turn ends it. Absent
	// when no run did.
	RunId *RunId
	// Instrument What the emitter does this with, each thing by its name, when
	// they say: a model, an application, a pen. The knowledge base records it on
	// each event this command appends, beside the emitter's DID, as their own
	// word. Unlike `_userId`, which the gateway sets, nothing checks it.
	Instrument *[]Instrument
}

// PutRepresentationRequest What uploading one more file of a resource is
// handed: its bytes, and what the upload states of them. RepresentationUpload
// is the multipart body the content transport sends of it.
type PutRepresentationRequest struct {
	// File The bytes, opened for each sending of the upload.
	File ByteSource
	// Format Media type of the file (e.g. application/pdf, image/png): one the
	// media-type registry has.
	Format string
	Rel    AddedRepresentationRole
	// StorageUri Where the file goes in the working tree (file://...). No part
	// of its path begins with a `.`, unless it is `.` alone. No other file is
	// there, and no resource holds one there, by whatever name of the place,
	// though the file be gone.
	StorageUri string
	// Language IETF BCP 47 language tag (e.g., en, es-ES).
	Language *string
	// Instrument What this rendition was made with, each thing by its name, as
	// the upload or command that gave its bytes states: their own word, which
	// nothing checks. New bytes for a resource's display are a new rendition, so
	// the display carries what they were made with, or nothing where nothing was
	// stated. A rendition read from the graph, as a search's may be, does not
	// carry it.
	Instrument *[]Instrument
}

// QdrantVectorsConfig A vector index kept in a Qdrant server, asked over its
// REST API with a token.
type QdrantVectorsConfig struct {
	Type QdrantVectorsConfigType `json:"type"`
	// Host The server's host.
	Host string `json:"host"`
	// Port The port its REST API listens on.
	Port int `json:"port"`
	// TokenEnv The environment variable holding the token the service presents
	// to the server on every request, which says what of the index it may read
	// and write. The token is never a value here.
	TokenEnv string `json:"tokenEnv"`
}

func (QdrantVectorsConfig) memberOfVectorsConfig() {}
func (QdrantVectorsConfig) told() (string, string) { return "type", "qdrant" }

type QdrantVectorsConfigType string

// The values of QdrantVectorsConfigType.
const (
	QdrantVectorsConfigTypeQdrant QdrantVectorsConfigType = "qdrant"
)

// Valid is whether e is one of QdrantVectorsConfigType's values.
func (e QdrantVectorsConfigType) Valid() bool {
	switch e {
	case QdrantVectorsConfigTypeQdrant:
		return true
	}
	return false
}

// QuotedText Words of a text, as a selection quotes them: the words
// themselves, and maybe the text just before and just after them, which tell
// apart the places they occur.
type QuotedText struct {
	// Exact The words quoted.
	Exact string `json:"exact"`
	// Prefix The text just before them.
	Prefix *string `json:"prefix,omitempty"`
	// Suffix The text just after them.
	Suffix *string `json:"suffix,omitempty"`
}

// ReconciledSpan Where a quoted selection was found in a text, and how it was
// found, told apart by `anchorMethod`, one of AnchorMethod's words: a fuzzy
// match also names its search, `matchQuality`, and no other states one.
type ReconciledSpan struct {
	union[ReconciledSpanMember]
}

// ReconciledSpanMember is a member of ReconciledSpan:
// ReconciledSpanUniqueMatch, ReconciledSpanContextRecovered,
// ReconciledSpanFirstOfMany, ReconciledSpanFuzzyMatch.
type ReconciledSpanMember interface {
	memberOfReconciledSpan()
}

// Discriminator is the `anchorMethod` this value states.
func (u ReconciledSpan) Discriminator() (string, error) { return u.stated("anchorMethod") }

// Member is the member this value is: the one whose schema admits it.
func (u ReconciledSpan) Member() (any, error) {
	return u.member("ReconciledSpan", reconciledSpanMembers)
}

// reconciledSpanMembers is what each member of ReconciledSpan admits, and how
// a value of it is read.
var reconciledSpanMembers = []unionMember{
	{"ReconciledSpanUniqueMatch", readAs[ReconciledSpanUniqueMatch], []signature{{kind: objectKind, required: []string{"start", "end", "exact", "anchorMethod"}, allowed: []string{"start", "end", "exact", "prefix", "suffix", "anchorMethod"}, fixed: []fixedValues{{"anchorMethod", []any{"unique-match"}}}}}},
	{"ReconciledSpanContextRecovered", readAs[ReconciledSpanContextRecovered], []signature{{kind: objectKind, required: []string{"start", "end", "exact", "anchorMethod"}, allowed: []string{"start", "end", "exact", "prefix", "suffix", "anchorMethod"}, fixed: []fixedValues{{"anchorMethod", []any{"context-recovered"}}}}}},
	{"ReconciledSpanFirstOfMany", readAs[ReconciledSpanFirstOfMany], []signature{{kind: objectKind, required: []string{"start", "end", "exact", "anchorMethod"}, allowed: []string{"start", "end", "exact", "prefix", "suffix", "anchorMethod"}, fixed: []fixedValues{{"anchorMethod", []any{"first-of-many"}}}}}},
	{"ReconciledSpanFuzzyMatch", readAs[ReconciledSpanFuzzyMatch], []signature{{kind: objectKind, required: []string{"start", "end", "exact", "anchorMethod", "matchQuality"}, allowed: []string{"start", "end", "exact", "prefix", "suffix", "anchorMethod", "matchQuality"}, fixed: []fixedValues{{"anchorMethod", []any{"fuzzy-match"}}, {"matchQuality", []any{"normalized", "case-insensitive", "fuzzy"}}}}}},
}

// ReconciledSpanContextRecovered The text has the words in more than one
// place, and the span is the first that fits every hint the quote gave.
type ReconciledSpanContextRecovered struct {
	// Start The offset the span starts at, in Unicode code points from the
	// text's start.
	Start int `json:"start"`
	// End The offset just past the span, in Unicode code points from the text's
	// start.
	End int `json:"end"`
	// Exact The words quoted.
	Exact string `json:"exact"`
	// Prefix The text just before them.
	Prefix *string `json:"prefix,omitempty"`
	// Suffix The text just after them.
	Suffix       *string                                    `json:"suffix,omitempty"`
	AnchorMethod ReconciledSpanContextRecoveredAnchorMethod `json:"anchorMethod"`
}

func (ReconciledSpanContextRecovered) memberOfReconciledSpan() {}
func (ReconciledSpanContextRecovered) told() (string, string) {
	return "anchorMethod", "context-recovered"
}

type ReconciledSpanContextRecoveredAnchorMethod string

// The values of ReconciledSpanContextRecoveredAnchorMethod.
const (
	ReconciledSpanContextRecoveredAnchorMethodContextRecovered ReconciledSpanContextRecoveredAnchorMethod = "context-recovered"
)

// Valid is whether e is one of ReconciledSpanContextRecoveredAnchorMethod's
// values.
func (e ReconciledSpanContextRecoveredAnchorMethod) Valid() bool {
	switch e {
	case ReconciledSpanContextRecoveredAnchorMethodContextRecovered:
		return true
	}
	return false
}

// ReconciledSpanFirstOfMany The text has the words in more than one place,
// and the span is the first, since the quote gave no hint or none fits.
type ReconciledSpanFirstOfMany struct {
	// Start The offset the span starts at, in Unicode code points from the
	// text's start.
	Start int `json:"start"`
	// End The offset just past the span, in Unicode code points from the text's
	// start.
	End int `json:"end"`
	// Exact The words quoted.
	Exact string `json:"exact"`
	// Prefix The text just before them.
	Prefix *string `json:"prefix,omitempty"`
	// Suffix The text just after them.
	Suffix       *string                               `json:"suffix,omitempty"`
	AnchorMethod ReconciledSpanFirstOfManyAnchorMethod `json:"anchorMethod"`
}

func (ReconciledSpanFirstOfMany) memberOfReconciledSpan() {}
func (ReconciledSpanFirstOfMany) told() (string, string)  { return "anchorMethod", "first-of-many" }

type ReconciledSpanFirstOfManyAnchorMethod string

// The values of ReconciledSpanFirstOfManyAnchorMethod.
const (
	ReconciledSpanFirstOfManyAnchorMethodFirstOfMany ReconciledSpanFirstOfManyAnchorMethod = "first-of-many"
)

// Valid is whether e is one of ReconciledSpanFirstOfManyAnchorMethod's
// values.
func (e ReconciledSpanFirstOfManyAnchorMethod) Valid() bool {
	switch e {
	case ReconciledSpanFirstOfManyAnchorMethodFirstOfMany:
		return true
	}
	return false
}

// ReconciledSpanFuzzyMatch The text has the words nowhere, and a looser
// search found the span: `matchQuality` names which.
type ReconciledSpanFuzzyMatch struct {
	// Start The offset the span starts at, in Unicode code points from the
	// text's start.
	Start int `json:"start"`
	// End The offset just past the span, in Unicode code points from the text's
	// start.
	End int `json:"end"`
	// Exact The words quoted.
	Exact string `json:"exact"`
	// Prefix The text just before them.
	Prefix *string `json:"prefix,omitempty"`
	// Suffix The text just after them.
	Suffix       *string                              `json:"suffix,omitempty"`
	AnchorMethod ReconciledSpanFuzzyMatchAnchorMethod `json:"anchorMethod"`
	MatchQuality MatchQuality                         `json:"matchQuality"`
}

func (ReconciledSpanFuzzyMatch) memberOfReconciledSpan() {}
func (ReconciledSpanFuzzyMatch) told() (string, string)  { return "anchorMethod", "fuzzy-match" }

type ReconciledSpanFuzzyMatchAnchorMethod string

// The values of ReconciledSpanFuzzyMatchAnchorMethod.
const (
	ReconciledSpanFuzzyMatchAnchorMethodFuzzyMatch ReconciledSpanFuzzyMatchAnchorMethod = "fuzzy-match"
)

// Valid is whether e is one of ReconciledSpanFuzzyMatchAnchorMethod's values.
func (e ReconciledSpanFuzzyMatchAnchorMethod) Valid() bool {
	switch e {
	case ReconciledSpanFuzzyMatchAnchorMethodFuzzyMatch:
		return true
	}
	return false
}

// ReconciledSpanUniqueMatch The text has the words in exactly one place.
type ReconciledSpanUniqueMatch struct {
	// Start The offset the span starts at, in Unicode code points from the
	// text's start.
	Start int `json:"start"`
	// End The offset just past the span, in Unicode code points from the text's
	// start.
	End int `json:"end"`
	// Exact The words quoted.
	Exact string `json:"exact"`
	// Prefix The text just before them.
	Prefix *string `json:"prefix,omitempty"`
	// Suffix The text just after them.
	Suffix       *string                               `json:"suffix,omitempty"`
	AnchorMethod ReconciledSpanUniqueMatchAnchorMethod `json:"anchorMethod"`
}

func (ReconciledSpanUniqueMatch) memberOfReconciledSpan() {}
func (ReconciledSpanUniqueMatch) told() (string, string)  { return "anchorMethod", "unique-match" }

type ReconciledSpanUniqueMatchAnchorMethod string

// The values of ReconciledSpanUniqueMatchAnchorMethod.
const (
	ReconciledSpanUniqueMatchAnchorMethodUniqueMatch ReconciledSpanUniqueMatchAnchorMethod = "unique-match"
)

// Valid is whether e is one of ReconciledSpanUniqueMatchAnchorMethod's
// values.
func (e ReconciledSpanUniqueMatchAnchorMethod) Valid() bool {
	switch e {
	case ReconciledSpanUniqueMatchAnchorMethodUniqueMatch:
		return true
	}
	return false
}

// ReferencedByFilters What a reading of what refers to a resource is told
// beside the resource: GatherReferencedByRequest's other members.
// definitions/tables/client/surface.ml's `gather.referencedBy` cases state
// what is sent for one left out.
type ReferencedByFilters struct {
	// Motivation The one motivation the annotations answered have. A
	// conversation has none, so where one is stated annotations alone are
	// answered. Where none is, every annotation and every conversation that
	// refers to the resource is.
	Motivation *Motivation `json:"motivation,omitempty"`
	// Offset How many of what refers to the resource are passed over before the
	// page begins.
	Offset *int `json:"offset,omitempty"`
	// Limit The most entries a page has.
	Limit *int `json:"limit,omitempty"`
}

// ReleasedJobAppend A `job:released` to append.
type ReleasedJobAppend struct {
	Type    ReleasedJobAppendType `json:"type"`
	Payload JobReleasedPayload    `json:"payload"`
}

func (ReleasedJobAppend) memberOfJobAppendEvent() {}
func (ReleasedJobAppend) told() (string, string)  { return "type", "job:released" }

type ReleasedJobAppendType string

// The values of ReleasedJobAppendType.
const (
	ReleasedJobAppendTypeJobReleased ReleasedJobAppendType = "job:released"
)

// Valid is whether e is one of ReleasedJobAppendType's values.
func (e ReleasedJobAppendType) Valid() bool {
	switch e {
	case ReleasedJobAppendTypeJobReleased:
		return true
	}
	return false
}

// ReleasedJobSettleCommand Its holder lets go of a job. It waits for somebody
// again, and has spent no retry. If a stop was asked for, it is cancelled.
type ReleasedJobSettleCommand struct {
	// UserId The emitter's verified DID, injected by the gateway. Clients do not
	// set this.
	UserId *UserId `json:"_userId,omitempty"`
	// Instrument What the emitter does this with, each thing by its name, when
	// they say: a model, an application, a pen. The knowledge base records it on
	// each event this command appends, beside the emitter's DID, as their own
	// word. Unlike `_userId`, which the gateway sets, nothing checks it.
	Instrument *[]Instrument `json:"instrument,omitempty"`
	JobId      JobId         `json:"jobId"`
	// Attempt The sender's attempt, which this ends.
	Attempt JobAttempt                      `json:"attempt"`
	Outcome ReleasedJobSettleCommandOutcome `json:"outcome"`
	// CompletedUnits The units whose annotations are all recorded. A later
	// attempt skips them. The queue adds them to those it has.
	CompletedUnits *[]string `json:"completedUnits,omitempty"`
	// UnitCursors The furthest each unit begun got, keyed by unit, with what it
	// had counted there. A unit named in `completedUnits` is stated here too, by
	// the cursor it ended at. A cursor never says a unit is finished; only
	// `completedUnits` does. The queue keeps the furthest of each unit, so one
	// that is said late moves none backward.
	UnitCursors *map[string]UnitCursor `json:"unitCursors,omitempty"`
}

func (ReleasedJobSettleCommand) memberOfJobSettleCommand() {}
func (ReleasedJobSettleCommand) told() (string, string)    { return "outcome", "released" }

type ReleasedJobSettleCommandOutcome string

// The values of ReleasedJobSettleCommandOutcome.
const (
	ReleasedJobSettleCommandOutcomeReleased ReleasedJobSettleCommandOutcome = "released"
)

// Valid is whether e is one of ReleasedJobSettleCommandOutcome's values.
func (e ReleasedJobSettleCommandOutcome) Valid() bool {
	switch e {
	case ReleasedJobSettleCommandOutcomeReleased:
		return true
	}
	return false
}

// ReplyEventId `e-<channel>:<correlationId>` — the id of a frame that carries
// a correlationId. Deterministic: the same reply has the same id on every
// connection, so a copy arriving on two connections (a reconnect overlap, or
// a replay of a retained reply) dedups. Never a resumption watermark.
type ReplyEventId string

// Representation A specific, byte-addressable rendition of a resource
// (file/asset/variant).
type Representation struct {
	// Id Stable ID for this representation.
	Id *string `json:"@id,omitempty"`
	// Type Type(s), e.g., schema:MediaObject.
	Type *OneOrMoreStrings `json:"@type,omitempty"`
	// MediaType MIME/media type (e.g., text/markdown, image/png).
	MediaType string `json:"mediaType"`
	// StorageUri Working-tree URI identifying where this rendition's bytes live.
	// Only file:// is supported (e.g. file://docs/overview.md). The single home
	// of the storage location: maintained across moves (yield:moved relocates
	// it), absent when the rendition has no stored bytes.
	StorageUri *string `json:"storageUri,omitempty"`
	Filename   *string `json:"filename,omitempty"`
	// ByteSize Size of the payload in bytes.
	ByteSize *int `json:"byteSize,omitempty"`
	// Checksum The SHA-256 of the bytes, as the Archivist computes it: 64
	// lower-case hexadecimal digits with nothing before them. Whatever compares
	// the checksums of two representations compares this text.
	Checksum string `json:"checksum"`
	// Encoding Compression/transfer encoding if applicable.
	Encoding *string `json:"encoding,omitempty"`
	// Language IETF BCP 47 language tag (e.g., en, es-ES).
	Language *string `json:"language,omitempty"`
	// Width Pixels (images/video).
	Width *int `json:"width,omitempty"`
	// Height Pixels (images/video).
	Height *int `json:"height,omitempty"`
	// Duration Seconds (audio/video).
	Duration *float64 `json:"duration,omitempty"`
	Created  *string  `json:"created,omitempty"`
	Modified *string  `json:"modified,omitempty"`
	// ConformsTo Profile/shape the bytes conform to (e.g., a JSON profile or SVG
	// profile).
	ConformsTo *OneOrMoreUris `json:"conformsTo,omitempty"`
	Tags       *[]string      `json:"tags,omitempty"`
	// Rel What this rendition is for. `display`: what a reader shows and
	// annotations attach to, the resource's content; a resource has one.
	// `source`: what the display was made from, in the form it is edited in (a
	// drawing beside its picture, Markdown beside its PDF). `thumbnail`,
	// `preview`, `optimized`: the display made smaller or quicker to show.
	// `anchored-text`: the content's words and where each is. `other`: none of
	// these. Where a rendition came from is not said here.
	Rel *RepresentationRel `json:"rel,omitempty"`
	// ContentChecksum The checksum of the content an anchored text was read
	// from, as its upload states. A resource shows the text of its display's
	// present bytes alone. An event that adds one may be of a text read from
	// content the resource had before: where this is not the display's
	// `checksum`, the text is not what the display says. No other rendition has
	// it.
	ContentChecksum *string `json:"contentChecksum,omitempty"`
	// Generator Who added this rendition to the resource: the verified sender of
	// the upload, a person or software alike. Never accepted from an uploader.
	// The display has none: the resource's `generator` made it. A rendition read
	// from the graph, as a search's may be, does not carry it.
	Generator *Agent `json:"generator,omitempty"`
	// Instrument What this rendition was made with, each thing by its name, as
	// the upload or command that gave its bytes states: their own word, which
	// nothing checks. New bytes for a resource's display are a new rendition, so
	// the display carries what they were made with, or nothing where nothing was
	// stated. A rendition read from the graph, as a search's may be, does not
	// carry it.
	Instrument *[]Instrument `json:"instrument,omitempty"`
	// AdditionalProperties is every member the schema does not name, as it came.
	AdditionalProperties map[string]any `json:"-"`
}

func (Representation) memberOfResourceDescriptorRepresentations() {}

// MarshalJSON writes v with the members its schema does not name, and each
// list its schema requires that Go holds as nil as the empty list.
func (v Representation) MarshalJSON() ([]byte, error) {
	type written Representation
	return writeOpen(written(v), v.AdditionalProperties)
}

// UnmarshalJSON reads v, and each member its schema does not name into its
// AdditionalProperties.
func (v *Representation) UnmarshalJSON(raw []byte) error {
	type read Representation
	return readOpen(raw, (*read)(v), &v.AdditionalProperties)
}

// RepresentationAddedPayload Payload for yield:representation-added domain
// event
type RepresentationAddedPayload struct {
	Representation Representation `json:"representation"`
	// JobId The job an anchored text was added for, as its upload cited it.
	// Absent where it cited none, and for any other file.
	JobId *JobId `json:"jobId,omitempty"`
}

// RepresentationFields What an upload states of a file it adds to a resource
// beside its display.
type RepresentationFields struct {
	// Format Media type of the file (e.g. application/pdf, image/png): one the
	// media-type registry has.
	Format string                  `json:"format"`
	Rel    AddedRepresentationRole `json:"rel"`
	// StorageUri Where the file goes in the working tree (file://...). No part
	// of its path begins with a `.`, unless it is `.` alone. No other file is
	// there, and no resource holds one there, by whatever name of the place,
	// though the file be gone.
	StorageUri string `json:"storageUri"`
	// Language IETF BCP 47 language tag (e.g., en, es-ES).
	Language *string `json:"language,omitempty"`
	// Instrument What this file was made with, when the uploader says: a
	// JSON-stringified array of Instrument, never empty. The knowledge base
	// records it on the event that adds the file, as the uploader's own word,
	// and the representation shows it. The display, and each other file, says
	// its own.
	Instrument *string `json:"instrument,omitempty"`
}

// RepresentationNotAcceptable The 406 of a read of a resource's bytes: an
// ErrorResponse whose `code` says why none of the resource's representations
// is of a media type the read's `Accept` allows, and so whether to come back.
// `not-yet` — an anchored text would do, the resource's display is of a type
// whose text is derived by reading it, and nobody has added a text read from
// its present bytes. The same read is answered once somebody has.
// `no-such-type` — the resource has nothing the read allows, and no text to
// wait for.
type RepresentationNotAcceptable struct {
	// Error What went wrong, in a sentence.
	Error string `json:"error"`
	// Code A machine-readable class, when the route defines one.
	Code RepresentationNotAcceptableCode `json:"code"`
	// Hint What the caller can do about it, when there is something to say.
	Hint    *string `json:"hint,omitempty"`
	Details any     `json:"details,omitempty"`
}

// RepresentationNotAcceptableCode A machine-readable class, when the route
// defines one.
type RepresentationNotAcceptableCode string

// The values of RepresentationNotAcceptableCode.
const (
	RepresentationNotAcceptableCodeNotYet     RepresentationNotAcceptableCode = "not-yet"
	RepresentationNotAcceptableCodeNoSuchType RepresentationNotAcceptableCode = "no-such-type"
)

// Valid is whether e is one of RepresentationNotAcceptableCode's values.
func (e RepresentationNotAcceptableCode) Valid() bool {
	switch e {
	case RepresentationNotAcceptableCodeNotYet, RepresentationNotAcceptableCodeNoSuchType:
		return true
	}
	return false
}

// RepresentationNotFound The 404 of a read of a resource's bytes: an
// ErrorResponse whose `code` says which half of the lookup failed —
// `resource` when the record holds no such resource, `representation` when it
// holds the resource but not its bytes, or no representation with the
// checksum asked for. Each reader answers the two differently.
type RepresentationNotFound struct {
	// Error What went wrong, in a sentence.
	Error string `json:"error"`
	// Code A machine-readable class, when the route defines one.
	Code RepresentationNotFoundCode `json:"code"`
	// Hint What the caller can do about it, when there is something to say.
	Hint    *string `json:"hint,omitempty"`
	Details any     `json:"details,omitempty"`
}

// RepresentationNotFoundCode A machine-readable class, when the route defines
// one.
type RepresentationNotFoundCode string

// The values of RepresentationNotFoundCode.
const (
	RepresentationNotFoundCodeResource       RepresentationNotFoundCode = "resource"
	RepresentationNotFoundCodeRepresentation RepresentationNotFoundCode = "representation"
)

// Valid is whether e is one of RepresentationNotFoundCode's values.
func (e RepresentationNotFoundCode) Valid() bool {
	switch e {
	case RepresentationNotFoundCodeResource, RepresentationNotFoundCodeRepresentation:
		return true
	}
	return false
}

// RepresentationRel What this rendition is for. `display`: what a reader
// shows and annotations attach to, the resource's content; a resource has
// one. `source`: what the display was made from, in the form it is edited in
// (a drawing beside its picture, Markdown beside its PDF). `thumbnail`,
// `preview`, `optimized`: the display made smaller or quicker to show.
// `anchored-text`: the content's words and where each is. `other`: none of
// these. Where a rendition came from is not said here.
type RepresentationRel string

// The values of RepresentationRel.
const (
	RepresentationRelDisplay      RepresentationRel = "display"
	RepresentationRelSource       RepresentationRel = "source"
	RepresentationRelThumbnail    RepresentationRel = "thumbnail"
	RepresentationRelPreview      RepresentationRel = "preview"
	RepresentationRelOptimized    RepresentationRel = "optimized"
	RepresentationRelAnchoredText RepresentationRel = "anchored-text"
	RepresentationRelOther        RepresentationRel = "other"
)

// Valid is whether e is one of RepresentationRel's values.
func (e RepresentationRel) Valid() bool {
	switch e {
	case RepresentationRelDisplay, RepresentationRelSource, RepresentationRelThumbnail, RepresentationRelPreview, RepresentationRelOptimized, RepresentationRelAnchoredText, RepresentationRelOther:
		return true
	}
	return false
}

// RepresentationRemovedPayload Payload for yield:representation-removed
// domain event
type RepresentationRemovedPayload struct {
	// Checksum Checksum of the representation to remove
	Checksum string `json:"checksum"`
}

// RepresentationUpload The multipart upload that adds a representation to a
// resource: the file, and its RepresentationFields. A client sends it to the
// gateway's `POST /resources/{id}/representations`; the gateway forwards it
// untouched to the Archivist's, which stores the bytes and records the
// representation.
type RepresentationUpload struct {
	// Format Media type of the file (e.g. application/pdf, image/png): one the
	// media-type registry has.
	Format string                  `json:"format"`
	Rel    AddedRepresentationRole `json:"rel"`
	// StorageUri Where the file goes in the working tree (file://...). No part
	// of its path begins with a `.`, unless it is `.` alone. No other file is
	// there, and no resource holds one there, by whatever name of the place,
	// though the file be gone.
	StorageUri string `json:"storageUri"`
	// Language IETF BCP 47 language tag (e.g., en, es-ES).
	Language *string `json:"language,omitempty"`
	// Instrument What this file was made with, when the uploader says: a
	// JSON-stringified array of Instrument, never empty. The knowledge base
	// records it on the event that adds the file, as the uploader's own word,
	// and the representation shows it. The display, and each other file, says
	// its own.
	Instrument *string `json:"instrument,omitempty"`
	// File The bytes, as the part carries them.
	File Binary `json:"file"`
}

// RequestFailureCode Why a request of a client failed: a live query, a
// cache's load, or a read asked afresh. A request over the bus fails with a
// code of `busRequest`; one its transport could not carry, or one over HTTP,
// with a code of `transport`. Each SDK's errors of those two vocabularies
// carry it, as each states them.
type RequestFailureCode string

// RequestFailureCodeOfBusRequest is code, a code of busRequest, as a
// RequestFailureCode.
func RequestFailureCodeOfBusRequest(code BusRequestErrorCode) RequestFailureCode {
	return RequestFailureCode(code)
}

// RequestFailureCodeOfTransport is code, a code of transport, as a
// RequestFailureCode.
func RequestFailureCodeOfTransport(code TransportErrorCode) RequestFailureCode {
	return RequestFailureCode(code)
}

// RequestId The request a notification is about: the JSON-RPC id its client
// gave it, as the client gave it.
type RequestId struct {
	union[RequestIdMember]
}

// RequestIdMember is a member of RequestId: RequestIdText, RequestIdInteger.
type RequestIdMember interface {
	memberOfRequestId()
}

// Member is the member this value is: the one whose schema admits it.
func (u RequestId) Member() (any, error) { return u.member("RequestId", requestIdMembers) }

// requestIdMembers is what each member of RequestId admits, and how a value
// of it is read.
var requestIdMembers = []unionMember{
	{"RequestIdText", readAs[RequestIdText], []signature{{kind: textKind}}},
	{"RequestIdInteger", readAs[RequestIdInteger], []signature{{kind: integerKind}}},
}

// RequestIdInteger is a RequestId that is integer.
type RequestIdInteger int

func (RequestIdInteger) memberOfRequestId() {}

// RequestIdText is a RequestId that is text.
type RequestIdText string

func (RequestIdText) memberOfRequestId() {}

// ResourceAnnotations The annotations on one resource, as its materialized
// view holds them.
type ResourceAnnotations struct {
	ResourceId ResourceId `json:"resourceId"`
	// Annotations Each annotation as the `mark:added` event that recorded it
	// carried it, with the body changes recorded since applied. In the order
	// they were first recorded.
	Annotations []Annotation `json:"annotations"`
	// Version How many of the resource's events the view has applied.
	Version int `json:"version"`
	// UpdatedAt The timestamp of the last event applied; the empty string before
	// any.
	UpdatedAt string `json:"updatedAt"`
}

// MarshalJSON writes v, each list its schema requires that Go holds as nil
// written as the empty list.
func (v ResourceAnnotations) MarshalJSON() ([]byte, error) {
	type written ResourceAnnotations
	v.Annotations = listOf(v.Annotations)
	return json.Marshal(written(v))
}

// ResourceArchivedPayload Payload for mark:archived domain event
type ResourceArchivedPayload struct {
	Reason *string `json:"reason,omitempty"`
}

// ResourceAtChecksum A resource, and the content it had when it was pointed
// to: the checksum of its display, as the Archivist read it from its record.
type ResourceAtChecksum struct {
	ResourceId ResourceId `json:"resourceId"`
	// ContentChecksum SHA-256 of the content
	ContentChecksum string `json:"contentChecksum"`
}

// ResourceClonedPayload Payload for yield:cloned domain event
type ResourceClonedPayload struct {
	Name            string        `json:"name"`
	Format          ContentFormat `json:"format"`
	ContentChecksum string        `json:"contentChecksum"`
	ContentByteSize *int          `json:"contentByteSize,omitempty"`
	// StorageUri Where the clone's bytes are, on the resource's display
	// Representation — the same single home `yield:created` writes to.
	StorageUri       *string    `json:"storageUri,omitempty"`
	ParentResourceId ResourceId `json:"parentResourceId"`
	EntityTypes      *[]string  `json:"entityTypes,omitempty"`
	Language         *string    `json:"language,omitempty"`
	// Generator Who made the clone: its verified emitter, a person or software
	// alike. Set by the knowledge base at write time, never sent by the emitter.
	Generator Agent `json:"generator"`
	// Creator Who asked for the clone. A clone fulfils no job, so this is its
	// emitter, as `generator` is. Set by the knowledge base at write time, never
	// sent by the emitter.
	Creator Agent `json:"creator"`
	// WasAttributedTo PROV-O wasAttributedTo, derived at write time: the cloner
	// alone. The value the resource view carries.
	WasAttributedTo OneOrMoreAgents `json:"wasAttributedTo"`
}

// ResourceCreatedPayload Payload for yield:created domain event
type ResourceCreatedPayload struct {
	Name   string        `json:"name"`
	Format ContentFormat `json:"format"`
	// ContentChecksum SHA-256 of content
	ContentChecksum string    `json:"contentChecksum"`
	ContentByteSize *int      `json:"contentByteSize,omitempty"`
	EntityTypes     *[]string `json:"entityTypes,omitempty"`
	// StorageUri The creating instruction's URI, recorded on the event.
	// Append-only, so this value never changes — the LOCATION the projection
	// serves is maintained across moves and lives on the resource's display,
	// relocated by yield:moved. Optional: a resource may have no bytes.
	// Working-tree URI, only file:// is supported (e.g.
	// file://docs/overview.md).
	StorageUri *string `json:"storageUri,omitempty"`
	Language   *string `json:"language,omitempty"`
	IsDraft    *bool   `json:"isDraft,omitempty"`
	// JobId The job this resource was made in fulfilment of, when its create
	// cited one. A write that cites the same job on this resource, by the one
	// who made it, is attributed to that job's requester: the `creator` here.
	JobId *JobId `json:"jobId,omitempty"`
	// GeneratedFrom What this resource was generated from: the resource, and the
	// annotation on it when the generation was for one. The resource's
	// descriptor names the resource as `wasDerivedFrom`.
	GeneratedFrom    *ResourceCreatedPayloadGeneratedFrom `json:"generatedFrom,omitempty"`
	GenerationPrompt *string                              `json:"generationPrompt,omitempty"`
	// OriginatedFrom The address this resource came from and how it was learned,
	// as the create stated them. The resource's descriptor carries the same.
	// Absent when the create stated none.
	OriginatedFrom *ResourceOrigin `json:"originatedFrom,omitempty"`
	// MadeAs What this resource was made as, when it was made for a
	// conversation. The Archivist's own word, of an upload that only it may make
	// one by: no other command or upload carries it. Absent for any other
	// resource.
	MadeAs *MadeAs `json:"madeAs,omitempty"`
	// Generator Who made this resource: the verified emitter of the create, a
	// person or software alike. Set by the knowledge base at write time, never
	// sent by the emitter.
	Generator Agent `json:"generator"`
	// Creator Who requested this resource — derived by the knowledge base at
	// write time, never sent by the emitter. For a resource created in
	// fulfilment of a job, the requester recorded on that job's job:assigned;
	// otherwise the emitter itself.
	Creator Agent `json:"creator"`
	// WasAttributedTo PROV-O wasAttributedTo, derived at write time from
	// `creator` and the executor: both parties when they differ, one when they
	// are the same. The value the resource view carries; readers do not
	// re-derive it.
	WasAttributedTo OneOrMoreAgents `json:"wasAttributedTo"`
}

// ResourceCreatedPayloadGeneratedFrom What this resource was generated from:
// the resource, and the annotation on it when the generation was for one. The
// resource's descriptor names the resource as `wasDerivedFrom`.
type ResourceCreatedPayloadGeneratedFrom struct {
	ResourceId   ResourceId    `json:"resourceId"`
	AnnotationId *AnnotationId `json:"annotationId,omitempty"`
}

// ResourceDescriptor Metadata about a resource (1:1 with its URI). JSON-LD
// subject is @id. Link to concrete bytes via representations.
type ResourceDescriptor struct {
	// Context JSON-LD context; URI, object, or array of these.
	Context ResourceDescriptorContext `json:"@context"`
	// Id The id of the resource being described.
	Id ResourceId `json:"@id"`
	// Type Type(s) of the resource (IRIs/CURIEs via @context).
	Type        *OneOrMoreStrings `json:"@type,omitempty"`
	Name        string            `json:"name"`
	Description *string           `json:"description,omitempty"`
	// Identifier Persistent identifiers (e.g., DOI, URN).
	Identifier *ResourceDescriptorIdentifier `json:"identifier,omitempty"`
	// About Topics (IRIs or strings).
	About *OneOrMoreStrings `json:"about,omitempty"`
	// SameAs Equivalent/authoritative references.
	SameAs       *[]string `json:"sameAs,omitempty"`
	IsPartOf     *[]string `json:"isPartOf,omitempty"`
	HasPart      *[]string `json:"hasPart,omitempty"`
	License      *string   `json:"license,omitempty"`
	Version      *string   `json:"version,omitempty"`
	DateCreated  *string   `json:"dateCreated,omitempty"`
	DateModified *string   `json:"dateModified,omitempty"`
	// WasDerivedFrom W3C PROV: the resource, or resources, this one was derived
	// from, each by its id
	WasDerivedFrom *ResourceDescriptorWasDerivedFrom `json:"wasDerivedFrom,omitempty"`
	// WasAttributedTo W3C PROV — every party responsible for this resource,
	// derived by the knowledge base at creation from verified identities:
	// `[requester, generator]` for a resource a job made, collapsed to the one
	// agent when the requester made it. Never accepted from an emitter.
	WasAttributedTo *OneOrMoreAgents `json:"wasAttributedTo,omitempty"`
	// Generator Who made this resource (W3C Web Annotation model): the verified
	// emitter of the write that created it, a person or software alike. Never
	// accepted from an emitter. What the maker used is `instrument`. A
	// descriptor read from the graph, as a search's may be, does not carry it.
	Generator *Agent `json:"generator,omitempty"`
	// Instrument What the resource was made with, each thing by its name, as the
	// upload or command that made it states: its maker's own word, which nothing
	// checks. It says how the resource came to be, so new content leaves it as
	// it is; what the new content was made with is on the resource's display. A
	// clone's is its own, and never its source's. A descriptor read from the
	// record carries it when one was stated. One read from the graph, as a
	// search's may be, does not carry it.
	Instrument *[]Instrument `json:"instrument,omitempty"`
	// ConformsTo Profile/shape URI this resource description conforms to.
	ConformsTo *OneOrMoreUris `json:"conformsTo,omitempty"`
	// AvailableFormats Convenience set summarizing media types across
	// representations.
	AvailableFormats *[]string `json:"availableFormats,omitempty"`
	// Representations Managed or referenced byte-level renditions of this
	// resource, each with its `rel`. The one whose `rel` is `display` is the
	// resource's content.
	Representations ResourceDescriptorRepresentations `json:"representations"`
	// Archived Application-specific: Whether this resource is archived
	Archived *bool `json:"archived,omitempty"`
	// EntityTypes Application-specific: Entity types for this resource
	EntityTypes *[]string `json:"entityTypes,omitempty"`
	// IsDraft Application-specific: Whether this resource is a draft
	IsDraft *bool `json:"isDraft,omitempty"`
	// MadeAs What the resource was made as, when it was made for a conversation,
	// as its `yield:created` records it. Absent for any other: a clone of a
	// message is a document of its own, and a document a turn points to stays
	// one.
	MadeAs *MadeAs `json:"madeAs,omitempty"`
	// SourceAnnotationId Application-specific: ID of annotation that triggered
	// generation
	SourceAnnotationId *AnnotationId `json:"sourceAnnotationId,omitempty"`
	// SourceResourceId Application-specific: ID of source resource for
	// clones/derivatives
	SourceResourceId *ResourceId `json:"sourceResourceId,omitempty"`
	// OriginatedFrom The address this resource came from and how it was learned,
	// as its `yield:created` records them. It says how the resource came to be,
	// so new content leaves it as it is. A descriptor read from the record
	// carries it when one was stated. One read from the graph, as a search's may
	// be, does not carry it. A clone has none of its own; its source,
	// `sourceResourceId`, may.
	OriginatedFrom *ResourceOrigin `json:"originatedFrom,omitempty"`
	// AdditionalProperties is every member the schema does not name, as it came.
	AdditionalProperties map[string]any `json:"-"`
}

// MarshalJSON writes v with the members its schema does not name, and each
// list its schema requires that Go holds as nil as the empty list.
func (v ResourceDescriptor) MarshalJSON() ([]byte, error) {
	type written ResourceDescriptor
	return writeOpen(written(v), v.AdditionalProperties)
}

// UnmarshalJSON reads v, and each member its schema does not name into its
// AdditionalProperties.
func (v *ResourceDescriptor) UnmarshalJSON(raw []byte) error {
	type read ResourceDescriptor
	return readOpen(raw, (*read)(v), &v.AdditionalProperties)
}

// ResourceDescriptorContext JSON-LD context; URI, object, or array of these.
type ResourceDescriptorContext struct {
	union[ResourceDescriptorContextMember]
}

// ResourceDescriptorContextMember is a member of ResourceDescriptorContext:
// ResourceDescriptorContextText, ResourceDescriptorContextObject,
// ResourceDescriptorContextList.
type ResourceDescriptorContextMember interface {
	memberOfResourceDescriptorContext()
}

// Member is the member this value is: the one whose schema admits it.
func (u ResourceDescriptorContext) Member() (any, error) {
	return u.member("ResourceDescriptorContext", resourceDescriptorContextMembers)
}

// resourceDescriptorContextMembers is what each member of
// ResourceDescriptorContext admits, and how a value of it is read.
var resourceDescriptorContextMembers = []unionMember{
	{"ResourceDescriptorContextText", readAs[ResourceDescriptorContextText], []signature{{kind: textKind}}},
	{"ResourceDescriptorContextObject", readAs[ResourceDescriptorContextObject], []signature{{kind: objectKind}}},
	{"ResourceDescriptorContextList", readAs[ResourceDescriptorContextList], []signature{{kind: listKind}}},
}

type ResourceDescriptorContextItem struct {
	union[ResourceDescriptorContextItemMember]
}

// ResourceDescriptorContextItemMember is a member of
// ResourceDescriptorContextItem: ResourceDescriptorContextItemText,
// ResourceDescriptorContextItemObject.
type ResourceDescriptorContextItemMember interface {
	memberOfResourceDescriptorContextItem()
}

// Member is the member this value is: the one whose schema admits it.
func (u ResourceDescriptorContextItem) Member() (any, error) {
	return u.member("ResourceDescriptorContextItem", resourceDescriptorContextItemMembers)
}

// resourceDescriptorContextItemMembers is what each member of
// ResourceDescriptorContextItem admits, and how a value of it is read.
var resourceDescriptorContextItemMembers = []unionMember{
	{"ResourceDescriptorContextItemText", readAs[ResourceDescriptorContextItemText], []signature{{kind: textKind}}},
	{"ResourceDescriptorContextItemObject", readAs[ResourceDescriptorContextItemObject], []signature{{kind: objectKind}}},
}

// ResourceDescriptorContextItemObject is a ResourceDescriptorContextItem that
// is an object.
type ResourceDescriptorContextItemObject map[string]any

func (ResourceDescriptorContextItemObject) memberOfResourceDescriptorContextItem() {}

// ResourceDescriptorContextItemText is a ResourceDescriptorContextItem that
// is text.
type ResourceDescriptorContextItemText string

func (ResourceDescriptorContextItemText) memberOfResourceDescriptorContextItem() {}

// ResourceDescriptorContextList is a ResourceDescriptorContext that is a
// list.
type ResourceDescriptorContextList []ResourceDescriptorContextItem

func (ResourceDescriptorContextList) memberOfResourceDescriptorContext() {}

// ResourceDescriptorContextObject is a ResourceDescriptorContext that is an
// object.
type ResourceDescriptorContextObject map[string]any

func (ResourceDescriptorContextObject) memberOfResourceDescriptorContext() {}

// ResourceDescriptorContextText is a ResourceDescriptorContext that is text.
type ResourceDescriptorContextText string

func (ResourceDescriptorContextText) memberOfResourceDescriptorContext() {}

// ResourceDescriptorIdentifier Persistent identifiers (e.g., DOI, URN).
type ResourceDescriptorIdentifier struct {
	union[ResourceDescriptorIdentifierMember]
}

// ResourceDescriptorIdentifierMember is a member of
// ResourceDescriptorIdentifier: ResourceDescriptorIdentifierText,
// ResourceDescriptorIdentifierList, ResourceDescriptorIdentifierObject.
type ResourceDescriptorIdentifierMember interface {
	memberOfResourceDescriptorIdentifier()
}

// Member is the member this value is: the one whose schema admits it.
func (u ResourceDescriptorIdentifier) Member() (any, error) {
	return u.member("ResourceDescriptorIdentifier", resourceDescriptorIdentifierMembers)
}

// resourceDescriptorIdentifierMembers is what each member of
// ResourceDescriptorIdentifier admits, and how a value of it is read.
var resourceDescriptorIdentifierMembers = []unionMember{
	{"ResourceDescriptorIdentifierText", readAs[ResourceDescriptorIdentifierText], []signature{{kind: textKind}}},
	{"ResourceDescriptorIdentifierList", readAs[ResourceDescriptorIdentifierList], []signature{{kind: listKind}}},
	{"ResourceDescriptorIdentifierObject", readAs[ResourceDescriptorIdentifierObject], []signature{{kind: objectKind}}},
}

// ResourceDescriptorIdentifierList is a ResourceDescriptorIdentifier that is
// a list.
type ResourceDescriptorIdentifierList []string

func (ResourceDescriptorIdentifierList) memberOfResourceDescriptorIdentifier() {}

type ResourceDescriptorIdentifierObject struct {
	Id     *string `json:"@id,omitempty"`
	Value  *string `json:"value,omitempty"`
	Scheme *string `json:"scheme,omitempty"`
	// AdditionalProperties is every member the schema does not name, as it came.
	AdditionalProperties map[string]any `json:"-"`
}

func (ResourceDescriptorIdentifierObject) memberOfResourceDescriptorIdentifier() {}

// MarshalJSON writes v with the members its schema does not name, and each
// list its schema requires that Go holds as nil as the empty list.
func (v ResourceDescriptorIdentifierObject) MarshalJSON() ([]byte, error) {
	type written ResourceDescriptorIdentifierObject
	return writeOpen(written(v), v.AdditionalProperties)
}

// UnmarshalJSON reads v, and each member its schema does not name into its
// AdditionalProperties.
func (v *ResourceDescriptorIdentifierObject) UnmarshalJSON(raw []byte) error {
	type read ResourceDescriptorIdentifierObject
	return readOpen(raw, (*read)(v), &v.AdditionalProperties)
}

// ResourceDescriptorIdentifierText is a ResourceDescriptorIdentifier that is
// text.
type ResourceDescriptorIdentifierText string

func (ResourceDescriptorIdentifierText) memberOfResourceDescriptorIdentifier() {}

// ResourceDescriptorRepresentations Managed or referenced byte-level
// renditions of this resource, each with its `rel`. The one whose `rel` is
// `display` is the resource's content.
type ResourceDescriptorRepresentations struct {
	union[ResourceDescriptorRepresentationsMember]
}

// ResourceDescriptorRepresentationsMember is a member of
// ResourceDescriptorRepresentations: Representation,
// ResourceDescriptorRepresentationsList.
type ResourceDescriptorRepresentationsMember interface {
	memberOfResourceDescriptorRepresentations()
}

// Member is the member this value is: the one whose schema admits it.
func (u ResourceDescriptorRepresentations) Member() (any, error) {
	return u.member("ResourceDescriptorRepresentations", resourceDescriptorRepresentationsMembers)
}

// resourceDescriptorRepresentationsMembers is what each member of
// ResourceDescriptorRepresentations admits, and how a value of it is read.
var resourceDescriptorRepresentationsMembers = []unionMember{
	{"Representation", readAs[Representation], []signature{{kind: objectKind, required: []string{"mediaType", "checksum"}, fixed: []fixedValues{{"rel", []any{"display", "source", "thumbnail", "preview", "optimized", "anchored-text", "other"}}}}}},
	{"ResourceDescriptorRepresentationsList", readAs[ResourceDescriptorRepresentationsList], []signature{{kind: listKind}}},
}

// ResourceDescriptorRepresentationsList is a
// ResourceDescriptorRepresentations that is a list.
type ResourceDescriptorRepresentationsList []Representation

func (ResourceDescriptorRepresentationsList) memberOfResourceDescriptorRepresentations() {}

// ResourceDescriptorWasDerivedFrom W3C PROV: the resource, or resources, this
// one was derived from, each by its id
type ResourceDescriptorWasDerivedFrom struct {
	union[ResourceDescriptorWasDerivedFromMember]
}

// ResourceDescriptorWasDerivedFromMember is a member of
// ResourceDescriptorWasDerivedFrom: ResourceId,
// ResourceDescriptorWasDerivedFromList.
type ResourceDescriptorWasDerivedFromMember interface {
	memberOfResourceDescriptorWasDerivedFrom()
}

// Member is the member this value is: the one whose schema admits it.
func (u ResourceDescriptorWasDerivedFrom) Member() (any, error) {
	return u.member("ResourceDescriptorWasDerivedFrom", resourceDescriptorWasDerivedFromMembers)
}

// resourceDescriptorWasDerivedFromMembers is what each member of
// ResourceDescriptorWasDerivedFrom admits, and how a value of it is read.
var resourceDescriptorWasDerivedFromMembers = []unionMember{
	{"ResourceId", readAs[ResourceId], []signature{{kind: textKind}}},
	{"ResourceDescriptorWasDerivedFromList", readAs[ResourceDescriptorWasDerivedFromList], []signature{{kind: listKind}}},
}

// ResourceDescriptorWasDerivedFromList is a ResourceDescriptorWasDerivedFrom
// that is a list.
type ResourceDescriptorWasDerivedFromList []ResourceId

func (ResourceDescriptorWasDerivedFromList) memberOfResourceDescriptorWasDerivedFrom() {}

// ResourceErrorEvent A client-local notice that a command on a resource
// failed, for a UI to show: the payload of `mark:create-error`,
// `mark:delete-error` and `bind:body-error`. Emitted by the caller that
// awaited the command, which knows whose command failed on which resource.
// The `*-failed` wire replies are correlation plumbing and are not for this.
type ResourceErrorEvent struct {
	// ResourceId The resource the command addressed.
	ResourceId ResourceId `json:"resourceId"`
	// Message Human-readable error message.
	Message string `json:"message"`
}

func (ResourceId) memberOfAnnotationTargetValue()            {}
func (ResourceId) memberOfResourceDescriptorWasDerivedFrom() {}

// ResourceMade What a job made that makes a resource.
type ResourceMade struct {
	// ResourceId The resource.
	ResourceId ResourceId `json:"resourceId"`
	// ResourceName What it is called.
	ResourceName string `json:"resourceName"`
}

func (ResourceMade) memberOfJobMade() {}

// ResourceMovedPayload Payload for yield:moved domain event
type ResourceMovedPayload struct {
	// FromUri Previous file:// URI: the `storageUri` of the representation that
	// moved.
	FromUri string `json:"fromUri"`
	// ToUri New file:// URI
	ToUri string `json:"toUri"`
}

// ResourceOrigin The address a resource came from, and how that address was
// learned. A whole page and a passage of it have the same one: nothing here
// says which the resource is. It is the word of whoever yielded the resource:
// the knowledge base records it and does not check it.
type ResourceOrigin struct {
	// Address Where the content was: any absolute URI, a web page's (`https:`)
	// or a mail message's (`message:`) among them. A reader makes a link of it
	// only when it knows the scheme to be safe to open.
	Address string        `json:"address"`
	Learned OriginLearned `json:"learned"`
}

// ResourceRepresentation A resource's bytes as the content transport answers
// them, whole, with the media type it answered with.
type ResourceRepresentation struct {
	// Data The bytes, whole.
	Data Binary `json:"data"`
	// ContentType The media type the content transport answered with.
	ContentType string `json:"contentType"`
}

// ResourceRepresentationStream A resource's bytes as the content transport
// answers them, read as they arrive, with the media type it answered with.
type ResourceRepresentationStream struct {
	// Stream The bytes, in order, as they arrive: read once.
	Stream ByteStream
	// ContentType The media type the content transport answered with.
	ContentType string
}

// ResourceSearchFilters What a text search for resources is told beside its
// text: MatchResourcesRequest's other members.
// definitions/tables/client/surface.ml's `match.resources` cases state what
// is sent for one left out.
type ResourceSearchFilters struct {
	Archived   *bool   `json:"archived,omitempty"`
	EntityType *string `json:"entityType,omitempty"`
	// Offset How many of the resources the search finds are passed over before
	// the page begins.
	Offset *int `json:"offset,omitempty"`
	// Limit The most resources a page has.
	Limit *int `json:"limit,omitempty"`
}

// ResourceUnarchivedPayload Payload for mark:unarchived domain event (empty
// payload)
type ResourceUnarchivedPayload struct{}

// ResourceUpdatedPayload Payload for yield:updated domain event
type ResourceUpdatedPayload struct {
	// ContentChecksum SHA-256 of new content
	ContentChecksum string `json:"contentChecksum"`
	ContentByteSize *int   `json:"contentByteSize,omitempty"`
}

// ResourceUpload The multipart upload that creates a resource. A client sends
// it to the gateway's `POST /resources`; the gateway forwards it untouched to
// the Archivist's `POST /resources`, which stores the bytes and records the
// resource. One body, two hops. Who made the resource and who asked for it
// are never sent: the knowledge base derives `generator`, `creator` and
// `wasAttributedTo` from the verified uploader and the cited job.
type ResourceUpload struct {
	// Name What the resource is called, for people to read. Not empty, and at
	// most 1024 code points.
	Name string `json:"name"`
	// File The bytes, as the part carries them: the resource's display.
	File Binary `json:"file"`
	// Representation Further files of the resource, a part each: its
	// representations beside the display. Each is stored and recorded as `POST
	// /resources/{id}/representations` does.
	Representation *[]Binary `json:"representation,omitempty"`
	// RepresentationFields What the `representation` parts are: a
	// JSON-stringified array of RepresentationFields, one for each part, in the
	// parts' order. Absent when there is none.
	RepresentationFields *string `json:"representationFields,omitempty"`
	// Format Media type of the content (e.g. text/plain, text/markdown,
	// image/png)
	Format string `json:"format"`
	// StorageUri Where the content lives (file://... for local). Required — the
	// client names the location; the server does not derive one. No part of its
	// path begins with a `.`, unless it is `.` alone. No other file is there,
	// and no resource holds one there, by whatever name of the place, though the
	// file be gone.
	StorageUri string `json:"storageUri"`
	// Language IETF BCP 47 language tag (e.g., en, es-ES).
	Language *string `json:"language,omitempty"`
	// EntityTypes JSON-stringified array of entity type names
	EntityTypes *string `json:"entityTypes,omitempty"`
	// SourceAnnotationId The annotation the content was made for, when it was
	// made for one. Nested into generatedFrom.annotationId on the persisted
	// event.
	SourceAnnotationId *AnnotationId `json:"sourceAnnotationId,omitempty"`
	// SourceResourceId The resource the content was made from, which that
	// annotation is on. Nested into generatedFrom.resourceId on the persisted
	// event.
	SourceResourceId *ResourceId `json:"sourceResourceId,omitempty"`
	// GenerationPrompt What whoever made the content was asked for, in the words
	// they were asked in.
	GenerationPrompt *string `json:"generationPrompt,omitempty"`
	// OriginatedFrom The address the content came from and how it was learned: a
	// JSON-stringified ResourceOrigin. Absent when the uploader knows none.
	OriginatedFrom *string `json:"originatedFrom,omitempty"`
	// Instrument What the content was made with, when the uploader says: a
	// JSON-stringified array of Instrument, never empty. The knowledge base
	// records it on the event that creates the resource, as the uploader's own
	// word. Each file of `representation` states its own in
	// `representationFields`.
	Instrument *string `json:"instrument,omitempty"`
	// JobId The job this resource is made for, of which it is the one resource.
	// The knowledge base takes it from the job's holder alone, and records
	// whoever the job is for as who asked for it. Absent when the uploader makes
	// it on their own account.
	JobId *JobId `json:"jobId,omitempty"`
	// Attempt The attempt of that job in which this is written, which its sender
	// holds. With `jobId`, and never without. In decimal digits.
	Attempt *string `json:"attempt,omitempty"`
	// IsDraft 'true' or 'false' — whether the resource is a draft
	IsDraft *string `json:"isDraft,omitempty"`
	// CloneToken A clone token from `yield:clone-token-requested`. With it, the
	// resource is created as a clone of the token's source, inheriting its
	// entity types; `language`, `entityTypes`, `originatedFrom`,
	// `sourceAnnotationId`, `sourceResourceId` and `generationPrompt` are then
	// not read. `instrument` is: it says what the clone was made with.
	CloneToken *string `json:"cloneToken,omitempty"`
	// ArchiveOriginal With `cloneToken`: 'true' archives the source once the
	// clone exists.
	ArchiveOriginal *string `json:"archiveOriginal,omitempty"`
}

// ResourceView A resource's materialized view: `view` of
// definitions/tables/archivist/derived.ml, which the Archivist writes and
// every reader of that file reads. It is what the resource's events add up
// to, and is rebuilt from the event log whenever it is missing. Written as
// JSON indented by two spaces, by writing a sibling temporary file and
// renaming it onto the path, so a reader sees a whole document or none.
type ResourceView struct {
	Resource    ResourceDescriptor  `json:"resource"`
	Annotations ResourceAnnotations `json:"annotations"`
	// LastSequence The sequence number of the last event applied. A graph read
	// that follows a write waits for the graph projection to reach it.
	LastSequence int `json:"lastSequence"`
}

// Resources What a container is given, in Kubernetes' spelling.
type Resources struct {
	// Limits The most a container may use.
	Limits ResourcesLimits `json:"limits"`
}

// ResourcesLimits The most a container may use.
type ResourcesLimits struct {
	Memory MemoryLimit `json:"memory"`
}

// RetryBudget A retry budget: how many `attempts` are allowed, with a backoff
// that starts at `initialDelayMs` and doubles to `maxDelayMs`.
type RetryBudget struct {
	// Attempts How many attempts the budget allows.
	Attempts int `json:"attempts"`
	// InitialDelayMs The delay before the second attempt, in milliseconds.
	InitialDelayMs int `json:"initialDelayMs"`
	// MaxDelayMs The longest delay between attempts, in milliseconds.
	MaxDelayMs int `json:"maxDelayMs"`
}

// RetryRules definitions/tables/retry/rules.ml: what each of the five retry
// rules retries, as sets. definitions/tables/retry/cases.ml's rows are
// examples of them.
type RetryRules struct {
	// Comment The rule the table states, in prose.
	Comment string `json:"$comment"`
	// Boot A boot pass or a bus request, asked about a response's status.
	Boot RetryRulesBoot `json:"boot"`
	// Job A job's retry budget, asked about a response's status.
	Job RetryRulesJob `json:"job"`
	// Transport An HTTP client's request, asked about a response's status, the
	// request's method, and whether it carries an `Idempotency-Key`. It is
	// retried at one of `statuses` when it carries a key or its method is one of
	// `idempotentMethods`, and at no other status.
	Transport RetryRulesTransport `json:"transport"`
	// Refresh Exchanging a refresh token at its issuer, asked about the issuer's
	// answer.
	Refresh RetryRulesRefresh `json:"refresh"`
	// Follow A request its sender sends again itself, asked about the code it
	// failed with: a job's follower's ask for the job's status
	// (`job:status-requested`, contract/JOBS.md § Following a job), and a held
	// job's commit (`mark:commit`, contract/WORKER-CONTRACT.md § Committing
	// annotations).
	Follow RetryRulesFollow `json:"follow"`
}

// RetryRulesBoot A boot pass or a bus request, asked about a response's
// status.
type RetryRulesBoot struct {
	// Statuses The statuses the rule retries, in ascending order.
	Statuses []HttpStatus `json:"statuses"`
}

// MarshalJSON writes v, each list its schema requires that Go holds as nil
// written as the empty list.
func (v RetryRulesBoot) MarshalJSON() ([]byte, error) {
	type written RetryRulesBoot
	v.Statuses = listOf(v.Statuses)
	return json.Marshal(written(v))
}

// RetryRulesFollow A request its sender sends again itself, asked about the
// code it failed with: a job's follower's ask for the job's status
// (`job:status-requested`, contract/JOBS.md § Following a job), and a held
// job's commit (`mark:commit`, contract/WORKER-CONTRACT.md § Committing
// annotations).
type RetryRulesFollow struct {
	// Codes The codes such a request is sent again at, in the order
	// definitions/tables/errors/codes.ml states them, its vocabularies in order.
	// Any other ends the follower with that code. A commit is also sent again,
	// once, after `error` (contract/WORKER-CONTRACT.md A5).
	Codes []RequestFailureCode `json:"codes"`
}

// MarshalJSON writes v, each list its schema requires that Go holds as nil
// written as the empty list.
func (v RetryRulesFollow) MarshalJSON() ([]byte, error) {
	type written RetryRulesFollow
	v.Codes = listOf(v.Codes)
	return json.Marshal(written(v))
}

// RetryRulesJob A job's retry budget, asked about a response's status.
type RetryRulesJob struct {
	// Statuses The statuses the rule retries, in ascending order.
	Statuses []HttpStatus `json:"statuses"`
	// StatusFrom Every status at or above this one is retried too. It is above
	// every status of `statuses`.
	StatusFrom HttpStatus `json:"statusFrom"`
}

// MarshalJSON writes v, each list its schema requires that Go holds as nil
// written as the empty list.
func (v RetryRulesJob) MarshalJSON() ([]byte, error) {
	type written RetryRulesJob
	v.Statuses = listOf(v.Statuses)
	return json.Marshal(written(v))
}

// RetryRulesRefresh Exchanging a refresh token at its issuer, asked about the
// issuer's answer.
type RetryRulesRefresh struct {
	// Statuses The statuses the rule retries, in ascending order.
	Statuses []HttpStatus `json:"statuses"`
	// StatusFrom Every status at or above this one is retried too. It is above
	// every status of `statuses`.
	StatusFrom HttpStatus `json:"statusFrom"`
	// NoResponse Whether the exchange is retried when the issuer gave no answer
	// at all.
	NoResponse bool `json:"noResponse"`
}

// MarshalJSON writes v, each list its schema requires that Go holds as nil
// written as the empty list.
func (v RetryRulesRefresh) MarshalJSON() ([]byte, error) {
	type written RetryRulesRefresh
	v.Statuses = listOf(v.Statuses)
	return json.Marshal(written(v))
}

// RetryRulesTransport An HTTP client's request, asked about a response's
// status, the request's method, and whether it carries an `Idempotency-Key`.
// It is retried at one of `statuses` when it carries a key or its method is
// one of `idempotentMethods`, and at no other status.
type RetryRulesTransport struct {
	// Statuses The statuses the rule retries, in ascending order.
	Statuses []HttpStatus `json:"statuses"`
	// IdempotentMethods The methods a repeat of which cannot cause a second
	// effect (RFC 9110 § 9.2.2), in capitals. A request's method is read in any
	// case.
	IdempotentMethods []string `json:"idempotentMethods"`
}

// MarshalJSON writes v, each list its schema requires that Go holds as nil
// written as the empty list.
func (v RetryRulesTransport) MarshalJSON() ([]byte, error) {
	type written RetryRulesTransport
	v.Statuses = listOf(v.Statuses)
	v.IdempotentMethods = listOf(v.IdempotentMethods)
	return json.Marshal(written(v))
}

// Root One knowledge base this machine knows: a local clone that is
// registered or has a stack recorded here, or a codespace stack recorded
// here. Registration, the directory, the stack and the forward are separate
// facts, each stated as it is. Told apart by `placement`, a KbPlacement: a
// local root names its clone's path, and a codespace root its repository and
// codespace.
type Root struct {
	union[RootMember]
}

// RootMember is a member of Root: LocalRoot, CodespaceRoot.
type RootMember interface {
	memberOfRoot()
}

// Discriminator is the `placement` this value states.
func (u Root) Discriminator() (string, error) { return u.stated("placement") }

// Member is the member this value is: the one whose schema admits it.
func (u Root) Member() (any, error) { return u.member("Root", rootMembers) }

// rootMembers is what each member of Root admits, and how a value of it is
// read.
var rootMembers = []unionMember{
	{"LocalRoot", readAs[LocalRoot], []signature{{kind: objectKind, required: []string{"placement", "path", "present", "registered", "recorded"}, allowed: []string{"placement", "path", "present", "current", "registered", "recorded", "lastUsed", "did", "siteName", "identityError", "config", "configs"}, fixed: []fixedValues{{"placement", []any{"local"}}, {"current", []any{"cwd", "xynolog-root"}}}}}},
	{"CodespaceRoot", readAs[CodespaceRoot], []signature{{kind: objectKind, required: []string{"placement", "repo", "codespace", "registered"}, allowed: []string{"placement", "repo", "codespace", "registered", "did", "siteName", "codespaceState", "forwardPort", "forwarded", "reachable"}, fixed: []fixedValues{{"placement", []any{"codespace"}}}}}},
}

// RootsForgetParams roots.forget's params.
type RootsForgetParams struct {
	// ApiVersion The version of the control API the request is written to.
	ApiVersion ApiVersion `json:"apiVersion"`
	// Root The registered root to forget: its path, or its basename when only
	// one registered root has it.
	Root string `json:"root"`
}

// RootsForgetResult A forgotten registry row. Only the row is removed: no
// file of the clone, and none of its persistent stack state.
type RootsForgetResult struct {
	// Path The forgotten root's path.
	Path string `json:"path"`
	// DirectoryMissing Whether its directory was already gone.
	DirectoryMissing bool `json:"directoryMissing"`
	// PersistentState The key whose persistent stack state remains, when some
	// does and no surviving root shares its DID: xynolog clean --root <key>
	// removes it.
	PersistentState *string `json:"persistentState,omitempty"`
}

// RootsInitParams roots.init's params: the local directory, permanent
// identity, and optional configuration inputs xynolog init takes.
type RootsInitParams struct {
	ApiVersion ApiVersion `json:"apiVersion"`
	// Path Existing local directory in which to create the knowledge base.
	Path string `json:"path"`
	// Domain The permanent did:web domain, in colon-path form, such as
	// owner.github.io:repo, spelled as its DID spells it
	// (definitions/schemas/components/schemas/kb_did.ml).
	Domain string `json:"domain"`
	// Name Project name. Absent: the directory basename.
	Name *string `json:"name,omitempty"`
	// SiteName Human-readable site name. Absent: the project name.
	SiteName *string `json:"siteName,omitempty"`
	// Inference Inference provider for the generated local stack documents.
	Inference *RootsInitParamsInference `json:"inference,omitempty"`
	// Model The primary model bound to roles and jobs.
	Model *string `json:"model,omitempty"`
	// ModelLight A light model example emitted in the generated config.
	ModelLight *string `json:"modelLight,omitempty"`
	// Embedding Ollama embedding model name, without the ollama: prefix.
	Embedding *string `json:"embedding,omitempty"`
	// ConfigName Inference document name. Absent: the provider name.
	ConfigName *string `json:"configName,omitempty"`
	// AnthropicEndpoint Anthropic API base URL.
	AnthropicEndpoint *string `json:"anthropicEndpoint,omitempty"`
	// OllamaBase Local Ollama API base URL.
	OllamaBase *string `json:"ollamaBase,omitempty"`
	// OllamaRegistry Ollama registry base URL.
	OllamaRegistry *string `json:"ollamaRegistry,omitempty"`
}

// RootsInitParamsInference Inference provider for the generated local stack
// documents.
type RootsInitParamsInference string

// The values of RootsInitParamsInference.
const (
	RootsInitParamsInferenceAnthropic RootsInitParamsInference = "anthropic"
	RootsInitParamsInferenceOllama    RootsInitParamsInference = "ollama"
)

// Valid is whether e is one of RootsInitParamsInference's values.
func (e RootsInitParamsInference) Valid() bool {
	switch e {
	case RootsInitParamsInferenceAnthropic, RootsInitParamsInferenceOllama:
		return true
	}
	return false
}

// RootsInitResult The local directory where xynolog init created and
// registered the knowledge base.
type RootsInitResult struct {
	Path string `json:"path"`
}

// RootsListParams roots.list's params.
type RootsListParams struct {
	// ApiVersion The version of the control API the request is written to.
	ApiVersion ApiVersion `json:"apiVersion"`
}

// RootsListResult Every knowledge base this machine knows, as xynolog roots
// lists them: the local roots first, then the codespace stacks.
type RootsListResult struct {
	// Roots Each root.
	Roots []Root `json:"roots"`
	// Warnings What xynolog roots warns of without failing: an invalid
	// XYNOLOG_ROOT, a clone whose project file is refused.
	Warnings *[]string `json:"warnings,omitempty"`
}

// MarshalJSON writes v, each list its schema requires that Go holds as nil
// written as the empty list.
func (v RootsListResult) MarshalJSON() ([]byte, error) {
	type written RootsListResult
	v.Roots = listOf(v.Roots)
	return json.Marshal(written(v))
}

// RunEnd How a run ended without an answer: it `failed`, or somebody
// `stopped` it. A run that answers is ended by its turn.
type RunEnd string

// The values of RunEnd.
const (
	RunEndFailed  RunEnd = "failed"
	RunEndStopped RunEnd = "stopped"
)

// Valid is whether e is one of RunEnd's values.
func (e RunEnd) Valid() bool {
	switch e {
	case RunEndFailed, RunEndStopped:
		return true
	}
	return false
}

// RunEndedPayload Payload for conversation:run-ended domain event: a run
// ended without an answer.
type RunEndedPayload struct {
	ConversationId ConversationId `json:"conversationId"`
	RunId          RunId          `json:"runId"`
	Outcome        RunEnd         `json:"outcome"`
	// Reason Why, in words: a failure's message, or what cut the run off. Absent
	// when there is nothing to say.
	Reason *string `json:"reason,omitempty"`
}

// RunInstance A run's instance, by the name its caller gave it: unique among
// the target's instances that run on this machine. A second dispatcher beside
// the first is another instance. The launcher names the instance's container
// from the target's key and this name.
type RunInstance string

// RunService One of a knowledge base's own services, which service.run runs:
// the seven Xynolog services, as
// definitions/tables/service_telemetry/telemetry.ml names them. The compiler
// holds the two lists to each other.
type RunService string

// The values of RunService.
const (
	RunServiceArchivist  RunService = "archivist"
	RunServiceDispatcher RunService = "dispatcher"
	RunServiceGateway    RunService = "gateway"
	RunServiceLibrarian  RunService = "librarian"
	RunServiceSmelter    RunService = "smelter"
	RunServiceWeaver     RunService = "weaver"
	RunServiceWorker     RunService = "worker"
)

// Valid is whether e is one of RunService's values.
func (e RunService) Valid() bool {
	switch e {
	case RunServiceArchivist, RunServiceDispatcher, RunServiceGateway, RunServiceLibrarian, RunServiceSmelter, RunServiceWeaver, RunServiceWorker:
		return true
	}
	return false
}

// RunStartedPayload Payload for conversation:run-started domain event: a
// model was given a conversation to answer. With the texts it was given, the
// turns from the oldest it was shown to the one it answers, and the calls and
// results of their runs, what it read can be put together again.
type RunStartedPayload struct {
	ConversationId ConversationId `json:"conversationId"`
	RunId          RunId          `json:"runId"`
	// AnswersTurnId The turn the run answers.
	AnswersTurnId TurnId `json:"answersTurnId"`
	// Given Each text the model was given beside the conversation, its
	// instructions and its tool definitions, in the order it was given them.
	// Empty when it was given none.
	Given []ResourceAtChecksum `json:"given"`
	// ShownFromTurnId The oldest turn whose message the model was shown: a turn
	// on the way back from the one it answers, or that one.
	ShownFromTurnId TurnId `json:"shownFromTurnId"`
	// CallsShownFromTurnId The oldest turn from which on the model was also
	// shown the tool calls and results of the runs that made the messages it was
	// shown. Absent when it was shown none.
	CallsShownFromTurnId *TurnId `json:"callsShownFromTurnId,omitempty"`
}

// MarshalJSON writes v, each list its schema requires that Go holds as nil
// written as the empty list.
func (v RunStartedPayload) MarshalJSON() ([]byte, error) {
	type written RunStartedPayload
	v.Given = listOf(v.Given)
	return json.Marshal(written(v))
}

// Runner Who runs a daemon: the launcher, from `image` with `resources`, or
// somebody else, reached at `external`. Exactly one of the two.
type Runner struct{}

// Runtime A container runtime the launcher drives, as --runtime names it:
// Apple container, Podman or Docker, listed in the order the launcher prefers
// them when nothing chooses one, which is the order runtimes.status answers
// them in.
type Runtime string

// The values of Runtime.
const (
	RuntimeContainer Runtime = "container"
	RuntimePodman    Runtime = "podman"
	RuntimeDocker    Runtime = "docker"
)

// Valid is whether e is one of Runtime's values.
func (e Runtime) Valid() bool {
	switch e {
	case RuntimeContainer, RuntimePodman, RuntimeDocker:
		return true
	}
	return false
}

// RuntimeStartParams runtime.start's params: what xynolog runtime start
// takes.
type RuntimeStartParams struct {
	// ApiVersion The version of the control API the request is written to.
	ApiVersion ApiVersion `json:"apiVersion"`
	// Runtime The container runtime to start.
	Runtime Runtime `json:"runtime"`
}

// RuntimeStartResult runtime.start's result: the runtime, which answers. A
// runtime that answered already is answered at once.
type RuntimeStartResult struct {
	Runtime Runtime `json:"runtime"`
}

// RuntimeState One container runtime the launcher drives: whether this
// machine has it, and whether it answers.
type RuntimeState struct {
	Name Runtime `json:"name"`
	// Found Whether it is on the launcher's PATH.
	Found   bool           `json:"found"`
	Verdict RuntimeVerdict `json:"verdict"`
}

// RuntimeVerdict Whether a container runtime answers the launcher's check of
// it: answers: the check succeeded. refuses: the check ran and failed: the
// runtime's service or daemon is not running. no-verdict: the check did not
// end within its bound, or could not be run, as for a runtime this machine
// does not have.
type RuntimeVerdict string

// The values of RuntimeVerdict.
const (
	RuntimeVerdictAnswers   RuntimeVerdict = "answers"
	RuntimeVerdictRefuses   RuntimeVerdict = "refuses"
	RuntimeVerdictNoVerdict RuntimeVerdict = "no-verdict"
)

// Valid is whether e is one of RuntimeVerdict's values.
func (e RuntimeVerdict) Valid() bool {
	switch e {
	case RuntimeVerdictAnswers, RuntimeVerdictRefuses, RuntimeVerdictNoVerdict:
		return true
	}
	return false
}

// RuntimesStatusParams runtimes.status's params.
type RuntimesStatusParams struct {
	// ApiVersion The version of the control API the request is written to.
	ApiVersion ApiVersion `json:"apiVersion"`
}

// RuntimesStatusResult The container runtimes the launcher drives, whether
// each answers, and which one a start that names none would use.
type RuntimesStatusResult struct {
	// Runtimes Each container runtime it drives, in the order it prefers them:
	// whether this machine has it, and whether it answers.
	Runtimes []RuntimeState `json:"runtimes"`
	// Preference The machine's saved choice: xynolog settings runtime. Absent
	// when none is saved.
	Preference *Runtime `json:"preference,omitempty"`
	// Chosen The runtime a start that names none uses for a knowledge base whose
	// record names none, and for a service several knowledge bases share when no
	// knowledge base's start starts it: the preference, else the first of
	// runtimes this machine has. Absent when there is none.
	Chosen *Runtime `json:"chosen,omitempty"`
}

// MarshalJSON writes v, each list its schema requires that Go holds as nil
// written as the empty list.
func (v RuntimesStatusResult) MarshalJSON() ([]byte, error) {
	type written RuntimesStatusResult
	v.Runtimes = listOf(v.Runtimes)
	return json.Marshal(written(v))
}

// ScopedChannelName A channel a resource's scope carries, by its name: each
// of definitions/tables/bus/registry.ml's channels that its `audience.scoped`
// lists, in the registry's order. One is read for a resource.
type ScopedChannelName string

// The values of ScopedChannelName.
const (
	ScopedChannelNameYieldRepresentationAdded   ScopedChannelName = "yield:representation-added"
	ScopedChannelNameYieldRepresentationRemoved ScopedChannelName = "yield:representation-removed"
	ScopedChannelNameMarkAdded                  ScopedChannelName = "mark:added"
	ScopedChannelNameMarkRemoved                ScopedChannelName = "mark:removed"
	ScopedChannelNameMarkBodyUpdated            ScopedChannelName = "mark:body-updated"
	ScopedChannelNameMarkEntityTagAdded         ScopedChannelName = "mark:entity-tag-added"
	ScopedChannelNameMarkEntityTagRemoved       ScopedChannelName = "mark:entity-tag-removed"
	ScopedChannelNameMarkArchived               ScopedChannelName = "mark:archived"
	ScopedChannelNameMarkUnarchived             ScopedChannelName = "mark:unarchived"
	ScopedChannelNameJobAssigned                ScopedChannelName = "job:assigned"
	ScopedChannelNameJobCancelAccepted          ScopedChannelName = "job:cancel-accepted"
	ScopedChannelNameJobReleased                ScopedChannelName = "job:released"
	ScopedChannelNameJobCompleted               ScopedChannelName = "job:completed"
	ScopedChannelNameJobFailed                  ScopedChannelName = "job:failed"
	ScopedChannelNameJobCancelled               ScopedChannelName = "job:cancelled"
)

// Valid is whether e is one of ScopedChannelName's values.
func (e ScopedChannelName) Valid() bool {
	switch e {
	case ScopedChannelNameYieldRepresentationAdded, ScopedChannelNameYieldRepresentationRemoved, ScopedChannelNameMarkAdded, ScopedChannelNameMarkRemoved, ScopedChannelNameMarkBodyUpdated, ScopedChannelNameMarkEntityTagAdded, ScopedChannelNameMarkEntityTagRemoved, ScopedChannelNameMarkArchived, ScopedChannelNameMarkUnarchived, ScopedChannelNameJobAssigned, ScopedChannelNameJobCancelAccepted, ScopedChannelNameJobReleased, ScopedChannelNameJobCompleted, ScopedChannelNameJobFailed, ScopedChannelNameJobCancelled:
		return true
	}
	return false
}

// ScoredResource A resource returned by a search, carrying its relevance
// score and the reason it matched.
type ScoredResource struct {
	// Context JSON-LD context; URI, object, or array of these.
	Context ResourceDescriptorContext `json:"@context"`
	// Id The id of the resource being described.
	Id ResourceId `json:"@id"`
	// Type Type(s) of the resource (IRIs/CURIEs via @context).
	Type        *OneOrMoreStrings `json:"@type,omitempty"`
	Name        string            `json:"name"`
	Description *string           `json:"description,omitempty"`
	// Identifier Persistent identifiers (e.g., DOI, URN).
	Identifier *ResourceDescriptorIdentifier `json:"identifier,omitempty"`
	// About Topics (IRIs or strings).
	About *OneOrMoreStrings `json:"about,omitempty"`
	// SameAs Equivalent/authoritative references.
	SameAs       *[]string `json:"sameAs,omitempty"`
	IsPartOf     *[]string `json:"isPartOf,omitempty"`
	HasPart      *[]string `json:"hasPart,omitempty"`
	License      *string   `json:"license,omitempty"`
	Version      *string   `json:"version,omitempty"`
	DateCreated  *string   `json:"dateCreated,omitempty"`
	DateModified *string   `json:"dateModified,omitempty"`
	// WasDerivedFrom W3C PROV: the resource, or resources, this one was derived
	// from, each by its id
	WasDerivedFrom *ResourceDescriptorWasDerivedFrom `json:"wasDerivedFrom,omitempty"`
	// WasAttributedTo W3C PROV — every party responsible for this resource,
	// derived by the knowledge base at creation from verified identities:
	// `[requester, generator]` for a resource a job made, collapsed to the one
	// agent when the requester made it. Never accepted from an emitter.
	WasAttributedTo *OneOrMoreAgents `json:"wasAttributedTo,omitempty"`
	// Generator Who made this resource (W3C Web Annotation model): the verified
	// emitter of the write that created it, a person or software alike. Never
	// accepted from an emitter. What the maker used is `instrument`. A
	// descriptor read from the graph, as a search's may be, does not carry it.
	Generator *Agent `json:"generator,omitempty"`
	// Instrument What the resource was made with, each thing by its name, as the
	// upload or command that made it states: its maker's own word, which nothing
	// checks. It says how the resource came to be, so new content leaves it as
	// it is; what the new content was made with is on the resource's display. A
	// clone's is its own, and never its source's. A descriptor read from the
	// record carries it when one was stated. One read from the graph, as a
	// search's may be, does not carry it.
	Instrument *[]Instrument `json:"instrument,omitempty"`
	// ConformsTo Profile/shape URI this resource description conforms to.
	ConformsTo *OneOrMoreUris `json:"conformsTo,omitempty"`
	// AvailableFormats Convenience set summarizing media types across
	// representations.
	AvailableFormats *[]string `json:"availableFormats,omitempty"`
	// Representations Managed or referenced byte-level renditions of this
	// resource, each with its `rel`. The one whose `rel` is `display` is the
	// resource's content.
	Representations ResourceDescriptorRepresentations `json:"representations"`
	// Archived Application-specific: Whether this resource is archived
	Archived *bool `json:"archived,omitempty"`
	// EntityTypes Application-specific: Entity types for this resource
	EntityTypes *[]string `json:"entityTypes,omitempty"`
	// IsDraft Application-specific: Whether this resource is a draft
	IsDraft *bool `json:"isDraft,omitempty"`
	// MadeAs What the resource was made as, when it was made for a conversation,
	// as its `yield:created` records it. Absent for any other: a clone of a
	// message is a document of its own, and a document a turn points to stays
	// one.
	MadeAs *MadeAs `json:"madeAs,omitempty"`
	// SourceAnnotationId Application-specific: ID of annotation that triggered
	// generation
	SourceAnnotationId *AnnotationId `json:"sourceAnnotationId,omitempty"`
	// SourceResourceId Application-specific: ID of source resource for
	// clones/derivatives
	SourceResourceId *ResourceId `json:"sourceResourceId,omitempty"`
	// OriginatedFrom The address this resource came from and how it was learned,
	// as its `yield:created` records them. It says how the resource came to be,
	// so new content leaves it as it is. A descriptor read from the record
	// carries it when one was stated. One read from the graph, as a search's may
	// be, does not carry it. A clone has none of its own; its source,
	// `sourceResourceId`, may.
	OriginatedFrom *ResourceOrigin `json:"originatedFrom,omitempty"`
	// Score Relevance score assigned by the matcher; higher is a better
	// candidate.
	Score *float64 `json:"score,omitempty"`
	// MatchReason Human-readable reason for the match.
	MatchReason *string `json:"matchReason,omitempty"`
	// AdditionalProperties is every member the schema does not name, as it came.
	AdditionalProperties map[string]any `json:"-"`
}

// MarshalJSON writes v with the members its schema does not name, and each
// list its schema requires that Go holds as nil as the empty list.
func (v ScoredResource) MarshalJSON() ([]byte, error) {
	type written ScoredResource
	return writeOpen(written(v), v.AdditionalProperties)
}

// UnmarshalJSON reads v, and each member its schema does not name into its
// AdditionalProperties.
func (v *ScoredResource) UnmarshalJSON(raw []byte) error {
	type read ScoredResource
	return readOpen(raw, (*read)(v), &v.AdditionalProperties)
}

// SdkTelemetryTelemetry definitions/tables/sdk_telemetry/telemetry.ml: the
// telemetry a Xynolog SDK's transports export over OTLP: its spans and
// metrics, the transport each comes from, and the attributes each carries.
type SdkTelemetryTelemetry struct {
	// Comment The rule the table states, in prose.
	Comment string                             `json:"$comment"`
	Spans   []SdkTelemetryTelemetrySpansItem   `json:"spans"`
	Metrics []SdkTelemetryTelemetryMetricsItem `json:"metrics"`
}

// MarshalJSON writes v, each list its schema requires that Go holds as nil
// written as the empty list.
func (v SdkTelemetryTelemetry) MarshalJSON() ([]byte, error) {
	type written SdkTelemetryTelemetry
	v.Spans = listOf(v.Spans)
	v.Metrics = listOf(v.Metrics)
	return json.Marshal(written(v))
}

type SdkTelemetryTelemetryMetricsItem struct {
	// Name The row's name; `{channel}` in it is the bus channel, and `{jobType}`
	// the job's type.
	Name string `json:"name"`
	// Transport The transport the row comes from: `bus`, the stream and emits;
	// `content`, uploads and reads.
	Transport SdkTelemetryTelemetrySpansItemTransport `json:"transport"`
	// Instrument The metric's instrument.
	Instrument ServiceTelemetryTelemetryMetricsItemInstrument `json:"instrument"`
	// Meaning What the row says.
	Meaning string `json:"meaning"`
	// Attributes The attributes the span carries.
	Attributes []SdkTelemetryTelemetryMetricsItemAttributesItem `json:"attributes"`
}

// MarshalJSON writes v, each list its schema requires that Go holds as nil
// written as the empty list.
func (v SdkTelemetryTelemetryMetricsItem) MarshalJSON() ([]byte, error) {
	type written SdkTelemetryTelemetryMetricsItem
	v.Attributes = listOf(v.Attributes)
	return json.Marshal(written(v))
}

// SdkTelemetryTelemetryMetricsItemAttributesItem An attribute a row carries.
type SdkTelemetryTelemetryMetricsItemAttributesItem struct {
	// Key The attribute's key.
	Key string `json:"key"`
	// Only When alone the attribute is carried: a row's attribute without it is
	// carried every time.
	Only *string `json:"only,omitempty"`
	// Values The only values it carries, each of the type it is carried as: a
	// string or a boolean.
	Values *[]SdkTelemetryTelemetryMetricsItemAttributesItemValuesItem `json:"values,omitempty"`
}

type SdkTelemetryTelemetryMetricsItemAttributesItemValuesItem struct {
	union[SdkTelemetryTelemetryMetricsItemAttributesItemValuesItemMember]
}

// SdkTelemetryTelemetryMetricsItemAttributesItemValuesItemMember is a member
// of SdkTelemetryTelemetryMetricsItemAttributesItemValuesItem:
// SdkTelemetryTelemetryMetricsItemAttributesItemValuesItemText,
// SdkTelemetryTelemetryMetricsItemAttributesItemValuesItemBoolean.
type SdkTelemetryTelemetryMetricsItemAttributesItemValuesItemMember interface {
	memberOfSdkTelemetryTelemetryMetricsItemAttributesItemValuesItem()
}

// Member is the member this value is: the one whose schema admits it.
func (u SdkTelemetryTelemetryMetricsItemAttributesItemValuesItem) Member() (any, error) {
	return u.member("SdkTelemetryTelemetryMetricsItemAttributesItemValuesItem", sdkTelemetryTelemetryMetricsItemAttributesItemValuesItemMembers)
}

// sdkTelemetryTelemetryMetricsItemAttributesItemValuesItemMembers is what
// each member of SdkTelemetryTelemetryMetricsItemAttributesItemValuesItem
// admits, and how a value of it is read.
var sdkTelemetryTelemetryMetricsItemAttributesItemValuesItemMembers = []unionMember{
	{"SdkTelemetryTelemetryMetricsItemAttributesItemValuesItemText", readAs[SdkTelemetryTelemetryMetricsItemAttributesItemValuesItemText], []signature{{kind: textKind}}},
	{"SdkTelemetryTelemetryMetricsItemAttributesItemValuesItemBoolean", readAs[SdkTelemetryTelemetryMetricsItemAttributesItemValuesItemBoolean], []signature{{kind: booleanKind}}},
}

// SdkTelemetryTelemetryMetricsItemAttributesItemValuesItemBoolean is a
// SdkTelemetryTelemetryMetricsItemAttributesItemValuesItem that is boolean.
type SdkTelemetryTelemetryMetricsItemAttributesItemValuesItemBoolean bool

func (SdkTelemetryTelemetryMetricsItemAttributesItemValuesItemBoolean) memberOfSdkTelemetryTelemetryMetricsItemAttributesItemValuesItem() {
}

// SdkTelemetryTelemetryMetricsItemAttributesItemValuesItemText is a
// SdkTelemetryTelemetryMetricsItemAttributesItemValuesItem that is text.
type SdkTelemetryTelemetryMetricsItemAttributesItemValuesItemText string

func (SdkTelemetryTelemetryMetricsItemAttributesItemValuesItemText) memberOfSdkTelemetryTelemetryMetricsItemAttributesItemValuesItem() {
}

type SdkTelemetryTelemetrySpansItem struct {
	// Name The row's name; `{channel}` in it is the bus channel, and `{jobType}`
	// the job's type.
	Name string `json:"name"`
	// Transport The transport the row comes from: `bus`, the stream and emits;
	// `content`, uploads and reads.
	Transport SdkTelemetryTelemetrySpansItemTransport `json:"transport"`
	// Kind The span's kind, in OTLP's words.
	Kind ServiceTelemetryTelemetrySpansItemKind `json:"kind"`
	// Meaning What the row says.
	Meaning string `json:"meaning"`
	// Attributes The attributes the span carries.
	Attributes []SdkTelemetryTelemetrySpansItemAttributesItem `json:"attributes"`
}

// MarshalJSON writes v, each list its schema requires that Go holds as nil
// written as the empty list.
func (v SdkTelemetryTelemetrySpansItem) MarshalJSON() ([]byte, error) {
	type written SdkTelemetryTelemetrySpansItem
	v.Attributes = listOf(v.Attributes)
	return json.Marshal(written(v))
}

// SdkTelemetryTelemetrySpansItemAttributesItem An attribute a row carries.
type SdkTelemetryTelemetrySpansItemAttributesItem struct {
	// Key The attribute's key.
	Key string `json:"key"`
	// Only When alone the attribute is carried: a row's attribute without it is
	// carried every time.
	Only *string `json:"only,omitempty"`
	// Values The only values it carries, each of the type it is carried as: a
	// string or a boolean.
	Values *[]SdkTelemetryTelemetrySpansItemAttributesItemValuesItem `json:"values,omitempty"`
}

type SdkTelemetryTelemetrySpansItemAttributesItemValuesItem struct {
	union[SdkTelemetryTelemetrySpansItemAttributesItemValuesItemMember]
}

// SdkTelemetryTelemetrySpansItemAttributesItemValuesItemMember is a member of
// SdkTelemetryTelemetrySpansItemAttributesItemValuesItem:
// SdkTelemetryTelemetrySpansItemAttributesItemValuesItemText,
// SdkTelemetryTelemetrySpansItemAttributesItemValuesItemBoolean.
type SdkTelemetryTelemetrySpansItemAttributesItemValuesItemMember interface {
	memberOfSdkTelemetryTelemetrySpansItemAttributesItemValuesItem()
}

// Member is the member this value is: the one whose schema admits it.
func (u SdkTelemetryTelemetrySpansItemAttributesItemValuesItem) Member() (any, error) {
	return u.member("SdkTelemetryTelemetrySpansItemAttributesItemValuesItem", sdkTelemetryTelemetrySpansItemAttributesItemValuesItemMembers)
}

// sdkTelemetryTelemetrySpansItemAttributesItemValuesItemMembers is what each
// member of SdkTelemetryTelemetrySpansItemAttributesItemValuesItem admits,
// and how a value of it is read.
var sdkTelemetryTelemetrySpansItemAttributesItemValuesItemMembers = []unionMember{
	{"SdkTelemetryTelemetrySpansItemAttributesItemValuesItemText", readAs[SdkTelemetryTelemetrySpansItemAttributesItemValuesItemText], []signature{{kind: textKind}}},
	{"SdkTelemetryTelemetrySpansItemAttributesItemValuesItemBoolean", readAs[SdkTelemetryTelemetrySpansItemAttributesItemValuesItemBoolean], []signature{{kind: booleanKind}}},
}

// SdkTelemetryTelemetrySpansItemAttributesItemValuesItemBoolean is a
// SdkTelemetryTelemetrySpansItemAttributesItemValuesItem that is boolean.
type SdkTelemetryTelemetrySpansItemAttributesItemValuesItemBoolean bool

func (SdkTelemetryTelemetrySpansItemAttributesItemValuesItemBoolean) memberOfSdkTelemetryTelemetrySpansItemAttributesItemValuesItem() {
}

// SdkTelemetryTelemetrySpansItemAttributesItemValuesItemText is a
// SdkTelemetryTelemetrySpansItemAttributesItemValuesItem that is text.
type SdkTelemetryTelemetrySpansItemAttributesItemValuesItemText string

func (SdkTelemetryTelemetrySpansItemAttributesItemValuesItemText) memberOfSdkTelemetryTelemetrySpansItemAttributesItemValuesItem() {
}

// SdkTelemetryTelemetrySpansItemTransport The transport the row comes from:
// `bus`, the stream and emits; `content`, uploads and reads.
type SdkTelemetryTelemetrySpansItemTransport string

// The values of SdkTelemetryTelemetrySpansItemTransport.
const (
	SdkTelemetryTelemetrySpansItemTransportBus     SdkTelemetryTelemetrySpansItemTransport = "bus"
	SdkTelemetryTelemetrySpansItemTransportContent SdkTelemetryTelemetrySpansItemTransport = "content"
)

// Valid is whether e is one of SdkTelemetryTelemetrySpansItemTransport's
// values.
func (e SdkTelemetryTelemetrySpansItemTransport) Valid() bool {
	switch e {
	case SdkTelemetryTelemetrySpansItemTransportBus, SdkTelemetryTelemetrySpansItemTransportContent:
		return true
	}
	return false
}

// SearchState A search pipeline's state: the results of the last query
// answered, and whether a query is still on its way. What a result is, R, is
// the search's source's.
type SearchState[R any] struct {
	// Results The last answered query's results, as its source gives them.
	Results []R `json:"results"`
	// IsSearching Whether a query is on its way.
	IsSearching bool `json:"isSearching"`
}

// MarshalJSON writes v, each list its schema requires that Go holds as nil
// written as the empty list.
func (v SearchState[R]) MarshalJSON() ([]byte, error) {
	type written SearchState[R]
	v.Results = listOf(v.Results)
	return json.Marshal(written(v))
}

// SecretRef A secret the document names and does not hold. The launcher hands
// it to the service that needs it, from where the reference says it is.
type SecretRef struct {
	// FromEnv The environment variable that holds the secret where the launcher
	// runs. Unset, the start that needs it is refused.
	FromEnv string `json:"fromEnv"`
}

// Selector One W3C selector: a way of finding a segment of a resource. Tell
// them apart by `type`, which is required on each and single-valued.
type Selector struct {
	union[SelectorMember]
}

// SelectorMember is a member of Selector: TextPositionSelector,
// TextQuoteSelector, SvgSelector, FragmentSelector.
type SelectorMember interface {
	memberOfSelector()
}

// Discriminator is the `type` this value states.
func (u Selector) Discriminator() (string, error) { return u.stated("type") }

// Member is the member this value is: the one whose schema admits it.
func (u Selector) Member() (any, error) { return u.member("Selector", selectorMembers) }

// selectorMembers is what each member of Selector admits, and how a value of
// it is read.
var selectorMembers = []unionMember{
	{"TextPositionSelector", readAs[TextPositionSelector], []signature{{kind: objectKind, required: []string{"type", "start", "end"}, fixed: []fixedValues{{"type", []any{"TextPositionSelector"}}}}}},
	{"TextQuoteSelector", readAs[TextQuoteSelector], []signature{{kind: objectKind, required: []string{"type", "exact"}, fixed: []fixedValues{{"type", []any{"TextQuoteSelector"}}}}}},
	{"SvgSelector", readAs[SvgSelector], []signature{{kind: objectKind, required: []string{"type", "value"}, fixed: []fixedValues{{"type", []any{"SvgSelector"}}}}}},
	{"FragmentSelector", readAs[FragmentSelector], []signature{{kind: objectKind, required: []string{"type", "value"}, fixed: []fixedValues{{"type", []any{"FragmentSelector"}}}}}},
}

func (Selector) memberOfAnnotationSelector() {}

type SemanticMatch struct {
	// Text The chunk text that matched
	Text string `json:"text"`
	// ResourceId Source resource ID
	ResourceId ResourceId `json:"resourceId"`
	// ResourceName The source resource's display name, resolved from its view at
	// gather time. Required: a match card must name its source, and corpus
	// matches routinely come from outside the graph neighborhood, so there is no
	// node to borrow a name from. A match whose source no longer resolves to a
	// view is dropped by the producer rather than served nameless.
	ResourceName string `json:"resourceName"`
	// AnnotationId Source annotation ID, if the match is from an annotation
	AnnotationId *AnnotationId `json:"annotationId,omitempty"`
	// Score Cosine similarity score (0-1)
	Score float64 `json:"score"`
	// EntityTypes Entity types on the matched passage
	EntityTypes *[]string `json:"entityTypes,omitempty"`
	// MachineRead True when this passage's text was recognized from pixels (OCR
	// of a scanned page) rather than read from the document. Absent means read
	// directly — the common case — so the flag is only present where it changes
	// how the text should be trusted. It travels with the passage because a
	// consumer receives the chunk with no document attached and cannot recompute
	// how the text was obtained.
	MachineRead *bool `json:"machineRead,omitempty"`
}

// ServiceAddress The host and port a service listens at.
type ServiceAddress struct {
	Host string `json:"host"`
	Port int    `json:"port"`
}

// ServiceContainer The container a service runs in, as the launcher recorded
// it when it started it: not as the stack's documents describe it now, which
// may have changed since. These four members are all that is said of it. The
// launcher passes secrets in a container's environment, so no answer holds
// its environment, its mounts or its arguments.
type ServiceContainer struct {
	// Name The container's name, as its runtime lists it.
	Name string `json:"name"`
	// Image The image it was started from, with its digest when the launcher was
	// given one or verified one.
	Image Image `json:"image"`
	// Memory The most memory it may use.
	Memory MemoryLimit `json:"memory"`
	// StartedAt When the launcher recorded its start.
	StartedAt string `json:"startedAt"`
}

// ServiceEnvironmentBootRefusals
// definitions/tables/service_environment/boot_refusals.ml: what a service
// writes when it refuses to start on its configuration document or its
// environment.
type ServiceEnvironmentBootRefusals struct {
	// Comment The rule the table states, in prose.
	Comment string `json:"$comment"`
	// Services The services that refuse to start so.
	Services []ServiceTelemetryTelemetrySpansItemServicesItem `json:"services"`
	// Line The one line the service writes to stderr, its refusal in place of
	// `{refusal}`, before it exits.
	Line string `json:"line"`
	// ExitCode The status it exits with.
	ExitCode int `json:"exitCode"`
	// Refusals Each refusal.
	Refusals []ServiceEnvironmentBootRefusalsRefusalsItem `json:"refusals"`
}

// MarshalJSON writes v, each list its schema requires that Go holds as nil
// written as the empty list.
func (v ServiceEnvironmentBootRefusals) MarshalJSON() ([]byte, error) {
	type written ServiceEnvironmentBootRefusals
	v.Services = listOf(v.Services)
	v.Refusals = listOf(v.Refusals)
	return json.Marshal(written(v))
}

type ServiceEnvironmentBootRefusalsRefusalsItem struct {
	// Name The situation's name.
	Name string `json:"name"`
	// Situation When it is written, and what fills each `{name}` of its text.
	Situation string `json:"situation"`
	// Refusal Its text. A `{name}` in it is filled with what the row's
	// `situation` names, and nothing else in it varies.
	Refusal string `json:"refusal"`
}

// ServiceEnvironmentVariables
// definitions/tables/service_environment/variables.ml: every environment
// variable a Xynolog service reads, beside its configuration document.
type ServiceEnvironmentVariables struct {
	// Comment The rule the table states, in prose.
	Comment   string                                     `json:"$comment"`
	Variables []ServiceEnvironmentVariablesVariablesItem `json:"variables"`
}

// MarshalJSON writes v, each list its schema requires that Go holds as nil
// written as the empty list.
func (v ServiceEnvironmentVariables) MarshalJSON() ([]byte, error) {
	type written ServiceEnvironmentVariables
	v.Variables = listOf(v.Variables)
	return json.Marshal(written(v))
}

type ServiceEnvironmentVariablesVariablesItem struct {
	// Name The variable's name.
	Name string `json:"name"`
	// Services The services that read it.
	Services []ServiceTelemetryTelemetrySpansItemServicesItem `json:"services"`
	// ReadBy What reads it: the service's own code, or the OpenTelemetry SDK.
	ReadBy ServiceEnvironmentVariablesVariablesItemReadBy `json:"readBy"`
	// Sdk Whether every Xynolog SDK reads it, in every process it runs in.
	Sdk bool `json:"sdk"`
	// ProvidedBy What sets it where the launcher runs the service.
	ProvidedBy ServiceEnvironmentVariablesVariablesItemProvidedBy `json:"providedBy"`
	// Required Whether the service refuses to start without it.
	Required bool `json:"required"`
	// Effect What it does.
	Effect string `json:"effect"`
}

// MarshalJSON writes v, each list its schema requires that Go holds as nil
// written as the empty list.
func (v ServiceEnvironmentVariablesVariablesItem) MarshalJSON() ([]byte, error) {
	type written ServiceEnvironmentVariablesVariablesItem
	v.Services = listOf(v.Services)
	return json.Marshal(written(v))
}

// ServiceEnvironmentVariablesVariablesItemProvidedBy What sets it where the
// launcher runs the service.
type ServiceEnvironmentVariablesVariablesItemProvidedBy string

// The values of ServiceEnvironmentVariablesVariablesItemProvidedBy.
const (
	ServiceEnvironmentVariablesVariablesItemProvidedByLauncher ServiceEnvironmentVariablesVariablesItemProvidedBy = "launcher"
	ServiceEnvironmentVariablesVariablesItemProvidedByImage    ServiceEnvironmentVariablesVariablesItemProvidedBy = "image"
	ServiceEnvironmentVariablesVariablesItemProvidedByOperator ServiceEnvironmentVariablesVariablesItemProvidedBy = "operator"
)

// Valid is whether e is one of
// ServiceEnvironmentVariablesVariablesItemProvidedBy's values.
func (e ServiceEnvironmentVariablesVariablesItemProvidedBy) Valid() bool {
	switch e {
	case ServiceEnvironmentVariablesVariablesItemProvidedByLauncher, ServiceEnvironmentVariablesVariablesItemProvidedByImage, ServiceEnvironmentVariablesVariablesItemProvidedByOperator:
		return true
	}
	return false
}

// ServiceEnvironmentVariablesVariablesItemReadBy What reads it: the service's
// own code, or the OpenTelemetry SDK.
type ServiceEnvironmentVariablesVariablesItemReadBy string

// The values of ServiceEnvironmentVariablesVariablesItemReadBy.
const (
	ServiceEnvironmentVariablesVariablesItemReadByService       ServiceEnvironmentVariablesVariablesItemReadBy = "service"
	ServiceEnvironmentVariablesVariablesItemReadByOpentelemetry ServiceEnvironmentVariablesVariablesItemReadBy = "opentelemetry"
)

// Valid is whether e is one of
// ServiceEnvironmentVariablesVariablesItemReadBy's values.
func (e ServiceEnvironmentVariablesVariablesItemReadBy) Valid() bool {
	switch e {
	case ServiceEnvironmentVariablesVariablesItemReadByService, ServiceEnvironmentVariablesVariablesItemReadByOpentelemetry:
		return true
	}
	return false
}

// ServiceGroup A group of services, as xynolog status reports them and
// --group names them: a knowledge base's record and its index, the issuer
// that signs its accounts in, the knowledge workers that do its jobs, the
// providers of its models, and the telemetry that watches them all.
type ServiceGroup string

// The values of ServiceGroup.
const (
	ServiceGroupRecord           ServiceGroup = "record"
	ServiceGroupIndex            ServiceGroup = "index"
	ServiceGroupIssuer           ServiceGroup = "issuer"
	ServiceGroupKnowledgeWorkers ServiceGroup = "knowledge-workers"
	ServiceGroupProviders        ServiceGroup = "providers"
	ServiceGroupTelemetry        ServiceGroup = "telemetry"
)

// Valid is whether e is one of ServiceGroup's values.
func (e ServiceGroup) Valid() bool {
	switch e {
	case ServiceGroupRecord, ServiceGroupIndex, ServiceGroupIssuer, ServiceGroupKnowledgeWorkers, ServiceGroupProviders, ServiceGroupTelemetry:
		return true
	}
	return false
}

// ServiceHostParams service.host's params.
type ServiceHostParams struct {
	// ApiVersion The version of the control API the request is written to.
	ApiVersion ApiVersion `json:"apiVersion"`
	// Runtime The container runtime to ask, as --runtime names it. Absent: the
	// machine's (runtimes.status's chosen).
	Runtime *Runtime `json:"runtime,omitempty"`
}

// ServiceHostResult Where this machine and a run's instance meet, under a
// runtime: the address the launcher publishes an instance's ports on, and the
// address the instance reaches this machine's listeners at. A caller writes
// it into a document before the run.
type ServiceHostResult struct {
	Runtime Runtime `json:"runtime"`
	// Address The host address: an IP address or a host name, as the launcher's
	// own stack dials it under this runtime.
	Address string `json:"address"`
}

// ServiceIdentity The identity provider a service's account signs in at, by
// its issuer.
type ServiceIdentity struct {
	// Issuer The issuer URL, exactly as tokens carry it in `iss`.
	Issuer string `json:"issuer"`
}

// ServiceOutput notifications/serviceOutput: one line a run's instance wrote,
// from its start, every line, in the order of its stream, as the instance
// wrote it. The launcher gives an instance none of its own secrets (R2), and
// keeps no copy.
type ServiceOutput struct {
	RequestId RequestId    `json:"requestId"`
	Instance  RunInstance  `json:"instance"`
	Stream    OutputStream `json:"stream"`
	// Line The line, without its newline.
	Line string `json:"line"`
}

// ServiceRole One service of a stack, as xynolog status names it: its role,
// whatever product fills it. Each is in one ServiceGroup, as
// definitions/tables/control/service_groups.ml states, and these are in that
// table's order. The compiler holds the two to each other, and RunService's
// to these.
type ServiceRole string

// The values of ServiceRole.
const (
	ServiceRoleGateway       ServiceRole = "gateway"
	ServiceRoleArchivist     ServiceRole = "archivist"
	ServiceRoleDispatcher    ServiceRole = "dispatcher"
	ServiceRoleMessaging     ServiceRole = "messaging"
	ServiceRoleLibrarian     ServiceRole = "librarian"
	ServiceRoleSmelter       ServiceRole = "smelter"
	ServiceRoleWeaver        ServiceRole = "weaver"
	ServiceRoleGraph         ServiceRole = "graph"
	ServiceRoleVectors       ServiceRole = "vectors"
	ServiceRoleIdentity      ServiceRole = "identity"
	ServiceRoleIdentityStore ServiceRole = "identity-store"
	ServiceRoleWorker        ServiceRole = "worker"
	ServiceRoleInference     ServiceRole = "inference"
	ServiceRoleEmbedding     ServiceRole = "embedding"
	ServiceRoleCollector     ServiceRole = "collector"
	ServiceRoleTraces        ServiceRole = "traces"
	ServiceRoleMetrics       ServiceRole = "metrics"
)

// Valid is whether e is one of ServiceRole's values.
func (e ServiceRole) Valid() bool {
	switch e {
	case ServiceRoleGateway, ServiceRoleArchivist, ServiceRoleDispatcher, ServiceRoleMessaging, ServiceRoleLibrarian, ServiceRoleSmelter, ServiceRoleWeaver, ServiceRoleGraph, ServiceRoleVectors, ServiceRoleIdentity, ServiceRoleIdentityStore, ServiceRoleWorker, ServiceRoleInference, ServiceRoleEmbedding, ServiceRoleCollector, ServiceRoleTraces, ServiceRoleMetrics:
		return true
	}
	return false
}

// ServiceRunParams service.run's params: one instance of one of a knowledge
// base's own services, run once from the image the target's stack documents
// name, unsupervised, on the caller's document, arguments and environment.
// contract/LAUNCHER-CONTROL.md, R1-R8.
type ServiceRunParams struct {
	// ApiVersion The version of the control API the request is written to.
	ApiVersion ApiVersion `json:"apiVersion"`
	// Target The knowledge base whose stack documents name the service's image,
	// and whose stack the instance belongs to: stack.stop of it removes the
	// instance too.
	Target LocalTarget `json:"target"`
	// Runtime The container runtime to ask, as --runtime names it. Absent: the
	// one the stack's record names, else the first installed one.
	Runtime *Runtime `json:"runtime,omitempty"`
	// Service The service whose image runs.
	Service  RunService  `json:"service"`
	Instance RunInstance `json:"instance"`
	// Document The configuration document's text, written as it is, at the path
	// the image's own arguments name: it need not be JSON. Absent: no file is at
	// that path.
	Document *string `json:"document,omitempty"`
	// Args The arguments the image's program is given in place of the image's
	// own (--config and the document's path). Absent: the image's own.
	Args *[]string `json:"args,omitempty"`
	// Environment Every variable the instance is given beside the image's own,
	// by name: nothing of the launcher's is added (R2). Empty: none.
	Environment map[string]string `json:"environment"`
	// Mounts Directories of this machine, each mounted read-write at its own
	// path, so that a path the document names is the same inside the instance
	// and out (R4). Empty: none.
	Mounts []string `json:"mounts"`
	// PathFirst Directories put before the image's PATH, in order, each mounted
	// at its own path. Empty: the image's PATH as it is.
	PathFirst []string `json:"pathFirst"`
	// Ports The ports the instance listens on, each published at the same number
	// on the host address (R3). Empty: none.
	Ports []int `json:"ports"`
}

// MarshalJSON writes v, each list its schema requires that Go holds as nil
// written as the empty list.
func (v ServiceRunParams) MarshalJSON() ([]byte, error) {
	type written ServiceRunParams
	v.Mounts = listOf(v.Mounts)
	v.PathFirst = listOf(v.PathFirst)
	v.Ports = listOf(v.Ports)
	return json.Marshal(written(v))
}

// ServiceRunResult A run that ended: its instance exited. Sent once the
// instance's container has exited, after all of its output.
type ServiceRunResult struct {
	Instance RunInstance `json:"instance"`
	// ExitCode The instance's exit status: the service's own, since nothing
	// supervises it (R1). An instance a signal ended exits with 128 and the
	// signal's number: 143 for SIGTERM, 137 for SIGKILL.
	ExitCode int `json:"exitCode"`
	// RanMs Milliseconds from its container's start to its exit.
	RanMs int `json:"ranMs"`
}

// ServiceSignalParams service.signal's params: a signal for a run's instance.
type ServiceSignalParams struct {
	// ApiVersion The version of the control API the request is written to.
	ApiVersion ApiVersion `json:"apiVersion"`
	// Target The knowledge base whose stack documents name the service's image,
	// and whose stack the instance belongs to: stack.stop of it removes the
	// instance too.
	Target LocalTarget `json:"target"`
	// Runtime The container runtime to ask, as --runtime names it. Absent: the
	// one the stack's record names, else the first installed one.
	Runtime  *Runtime    `json:"runtime,omitempty"`
	Instance RunInstance `json:"instance"`
	// Signal term: SIGTERM, and SIGKILL 30 seconds later if it has not exited.
	// kill: SIGKILL, so nothing it would settle on the way out is settled.
	Signal ServiceSignalParamsSignal `json:"signal"`
}

// ServiceSignalParamsSignal term: SIGTERM, and SIGKILL 30 seconds later if it
// has not exited. kill: SIGKILL, so nothing it would settle on the way out is
// settled.
type ServiceSignalParamsSignal string

// The values of ServiceSignalParamsSignal.
const (
	ServiceSignalParamsSignalTerm ServiceSignalParamsSignal = "term"
	ServiceSignalParamsSignalKill ServiceSignalParamsSignal = "kill"
)

// Valid is whether e is one of ServiceSignalParamsSignal's values.
func (e ServiceSignalParamsSignal) Valid() bool {
	switch e {
	case ServiceSignalParamsSignalTerm, ServiceSignalParamsSignalKill:
		return true
	}
	return false
}

// ServiceSignalResult A signal sent, or not needed. The instance's exit is
// its run's answer, not this one.
type ServiceSignalResult struct {
	// Delivered Whether the instance still ran when the signal came. false: it
	// has exited, and its run's answer is on its way; nothing was sent.
	Delivered bool `json:"delivered"`
}

// ServiceStarted notifications/serviceStarted: a run's instance is running.
// Sent once, before any of its output.
type ServiceStarted struct {
	RequestId RequestId   `json:"requestId"`
	Instance  RunInstance `json:"instance"`
	// Container The runtime's name for the instance's container.
	Container string `json:"container"`
	// DocumentPath Where the instance reads its document: the path the image's
	// own arguments name. Present when the run gave a document.
	DocumentPath *string `json:"documentPath,omitempty"`
	// Address The host address the instance's ports are published on, as
	// service.host names it for the run's runtime.
	Address string `json:"address"`
}

// ServiceStatus One service, as xynolog status reads it: where it runs, its
// state, and whether it answers. Nothing is reported that the launcher did
// not observe: an endpoint is named only when the stack's record or the
// descriptor names one, and a page to open only when the service answers.
type ServiceStatus struct {
	// Role The service, as xynolog status names it.
	Role ServiceRole `json:"role"`
	// Worker For the role worker: which of the machine's workers, each of which
	// is a service of its own here.
	Worker *WorkerName `json:"worker,omitempty"`
	// Group The group it belongs to: its role's, as
	// definitions/tables/control/service_groups.ml states it.
	Group ServiceGroup `json:"group"`
	// Product The product its driver names (Neo4j, Keycloak), when its record
	// names a driver.
	Product *string `json:"product,omitempty"`
	// RunsOn Where it runs: the runtime its container runs under, external
	// (somebody else runs it), or host (a process on this machine). Absent when
	// nothing runs it.
	RunsOn *string `json:"runsOn,omitempty"`
	// State running: its container runs. stopped: its container exists and does
	// not run (containerState says how). reachable, unreachable: somebody else
	// runs it, and its endpoint answers or does not. absent: there is no
	// container of it. not-configured: the stack's documents ask for none.
	// unknown: the runtime that would run it did not answer, so nothing of it
	// was inspected.
	State ServiceStatusState `json:"state"`
	// ContainerState The runtime's own word for a container that is not running
	// (exited, created).
	ContainerState *string `json:"containerState,omitempty"`
	// Container The container it runs in, when state is running or stopped and
	// the launcher recorded all of this when it started it. Absent where there
	// is no container to describe: somebody else runs the service, a process on
	// this machine does, its container is gone or was never asked for, or the
	// runtime did not answer.
	Container *ServiceContainer `json:"container,omitempty"`
	// Healthy Whether its health endpoint answers.
	Healthy bool `json:"healthy"`
	// Counted Whether its health counts toward its knowledge base's: a service
	// the documents ask for none of, and a telemetry backend --no-observe leaves
	// out, do not.
	Counted bool `json:"counted"`
	// Probe The endpoint the launcher asks its health of: an http URL, or
	// tcp://host:port.
	Probe *string `json:"probe,omitempty"`
	// Page The page a person opens: the interfaces of Neo4j, Qdrant, Jaeger and
	// Prometheus, the collector's metrics readout. Present only when the service
	// answers. The collector's OTLP receiver is never one. It carries no secret:
	// a page that asks for a password or a key asks the person.
	Page *string `json:"page,omitempty"`
	// Realm For the issuer the knowledge base signs in at, when it is the
	// machine's: its realm there.
	Realm *string `json:"realm,omitempty"`
	// Serves For a service several knowledge bases share: the name of each it
	// serves, as knowledgeBases names them.
	Serves *[]string `json:"serves,omitempty"`
}

// ServiceStatusState running: its container runs. stopped: its container
// exists and does not run (containerState says how). reachable, unreachable:
// somebody else runs it, and its endpoint answers or does not. absent: there
// is no container of it. not-configured: the stack's documents ask for none.
// unknown: the runtime that would run it did not answer, so nothing of it was
// inspected.
type ServiceStatusState string

// The values of ServiceStatusState.
const (
	ServiceStatusStateRunning       ServiceStatusState = "running"
	ServiceStatusStateStopped       ServiceStatusState = "stopped"
	ServiceStatusStateReachable     ServiceStatusState = "reachable"
	ServiceStatusStateUnreachable   ServiceStatusState = "unreachable"
	ServiceStatusStateAbsent        ServiceStatusState = "absent"
	ServiceStatusStateNotConfigured ServiceStatusState = "not-configured"
	ServiceStatusStateUnknown       ServiceStatusState = "unknown"
)

// Valid is whether e is one of ServiceStatusState's values.
func (e ServiceStatusState) Valid() bool {
	switch e {
	case ServiceStatusStateRunning, ServiceStatusStateStopped, ServiceStatusStateReachable, ServiceStatusStateUnreachable, ServiceStatusStateAbsent, ServiceStatusStateNotConfigured, ServiceStatusStateUnknown:
		return true
	}
	return false
}

// ServiceTelemetryLogLines definitions/tables/service_telemetry/log_lines.ml:
// the lines a service writes to its log, and the line of its supervisor it
// counts.
type ServiceTelemetryLogLines struct {
	// Comment The rule the table states, in prose.
	Comment string `json:"$comment"`
	// Logger The lines of a service's logger.
	Logger ServiceTelemetryLogLinesLogger `json:"logger"`
	// Bus A line of the bus log.
	Bus ServiceTelemetryLogLinesBus `json:"bus"`
	// Supervisor The line the supervisor writes when it starts a service.
	Supervisor ServiceTelemetryLogLinesSupervisor `json:"supervisor"`
}

// ServiceTelemetryLogLinesBus A line of the bus log.
type ServiceTelemetryLogLinesBus struct {
	// Line Its head.
	Line string `json:"line"`
	// Parts What follows the head, in order, each where there is one.
	Parts []ServiceTelemetryLogLinesBusPartsItem `json:"parts"`
	// Ops Each operation a line names.
	Ops []ServiceTelemetryLogLinesBusOpsItem `json:"ops"`
	// LingerNote What a LINGER line says after its channel.
	LingerNote string `json:"lingerNote"`
}

// MarshalJSON writes v, each list its schema requires that Go holds as nil
// written as the empty list.
func (v ServiceTelemetryLogLinesBus) MarshalJSON() ([]byte, error) {
	type written ServiceTelemetryLogLinesBus
	v.Parts = listOf(v.Parts)
	v.Ops = listOf(v.Ops)
	return json.Marshal(written(v))
}

type ServiceTelemetryLogLinesBusOpsItem string

// The values of ServiceTelemetryLogLinesBusOpsItem.
const (
	ServiceTelemetryLogLinesBusOpsItemEMIT   ServiceTelemetryLogLinesBusOpsItem = "EMIT"
	ServiceTelemetryLogLinesBusOpsItemRECV   ServiceTelemetryLogLinesBusOpsItem = "RECV"
	ServiceTelemetryLogLinesBusOpsItemSSE    ServiceTelemetryLogLinesBusOpsItem = "SSE"
	ServiceTelemetryLogLinesBusOpsItemPUT    ServiceTelemetryLogLinesBusOpsItem = "PUT"
	ServiceTelemetryLogLinesBusOpsItemGET    ServiceTelemetryLogLinesBusOpsItem = "GET"
	ServiceTelemetryLogLinesBusOpsItemLINGER ServiceTelemetryLogLinesBusOpsItem = "LINGER"
)

// Valid is whether e is one of ServiceTelemetryLogLinesBusOpsItem's values.
func (e ServiceTelemetryLogLinesBusOpsItem) Valid() bool {
	switch e {
	case ServiceTelemetryLogLinesBusOpsItemEMIT, ServiceTelemetryLogLinesBusOpsItemRECV, ServiceTelemetryLogLinesBusOpsItemSSE, ServiceTelemetryLogLinesBusOpsItemPUT, ServiceTelemetryLogLinesBusOpsItemGET, ServiceTelemetryLogLinesBusOpsItemLINGER:
		return true
	}
	return false
}

type ServiceTelemetryLogLinesBusPartsItem struct {
	// Part What it shows.
	Part string `json:"part"`
	// Text Its text.
	Text string `json:"text"`
	// Characters How many characters of it are shown, from its first.
	Characters *int `json:"characters,omitempty"`
}

// ServiceTelemetryLogLinesLogger The lines of a service's logger.
type ServiceTelemetryLogLinesLogger struct {
	// Services The services whose document names a LogFormat.
	Services []ServiceTelemetryLogLinesLoggerServicesItem `json:"services"`
	// Json A line of the `json` format.
	Json ServiceTelemetryLogLinesLoggerJson `json:"json"`
	// Simple A line of the `simple` format.
	Simple string `json:"simple"`
}

// MarshalJSON writes v, each list its schema requires that Go holds as nil
// written as the empty list.
func (v ServiceTelemetryLogLinesLogger) MarshalJSON() ([]byte, error) {
	type written ServiceTelemetryLogLinesLogger
	v.Services = listOf(v.Services)
	return json.Marshal(written(v))
}

// ServiceTelemetryLogLinesLoggerJson A line of the `json` format.
type ServiceTelemetryLogLinesLoggerJson struct {
	// First Its first members, in order.
	First []string `json:"first"`
	// RequestId The member that names the request a line was logged while
	// answering.
	RequestId string `json:"requestId"`
	// Trace The members that name the active trace and span, in that order.
	Trace []string `json:"trace"`
	// Last Its last member: the moment.
	Last string `json:"last"`
}

// MarshalJSON writes v, each list its schema requires that Go holds as nil
// written as the empty list.
func (v ServiceTelemetryLogLinesLoggerJson) MarshalJSON() ([]byte, error) {
	type written ServiceTelemetryLogLinesLoggerJson
	v.First = listOf(v.First)
	v.Trace = listOf(v.Trace)
	return json.Marshal(written(v))
}

type ServiceTelemetryLogLinesLoggerServicesItem string

// The values of ServiceTelemetryLogLinesLoggerServicesItem.
const (
	ServiceTelemetryLogLinesLoggerServicesItemArchivist  ServiceTelemetryLogLinesLoggerServicesItem = "archivist"
	ServiceTelemetryLogLinesLoggerServicesItemDispatcher ServiceTelemetryLogLinesLoggerServicesItem = "dispatcher"
	ServiceTelemetryLogLinesLoggerServicesItemGateway    ServiceTelemetryLogLinesLoggerServicesItem = "gateway"
)

// Valid is whether e is one of ServiceTelemetryLogLinesLoggerServicesItem's
// values.
func (e ServiceTelemetryLogLinesLoggerServicesItem) Valid() bool {
	switch e {
	case ServiceTelemetryLogLinesLoggerServicesItemArchivist, ServiceTelemetryLogLinesLoggerServicesItemDispatcher, ServiceTelemetryLogLinesLoggerServicesItemGateway:
		return true
	}
	return false
}

// ServiceTelemetryLogLinesSupervisor The line the supervisor writes when it
// starts a service.
type ServiceTelemetryLogLinesSupervisor struct {
	// Line The line.
	Line string `json:"line"`
	// Counted What a service counts the lines that hold of, for each of its
	// lives.
	Counted string `json:"counted"`
}

// ServiceTelemetryMessages definitions/tables/service_telemetry/messages.ml:
// the words of the messages more than one service logs that a reader relies
// on.
type ServiceTelemetryMessages struct {
	// Comment The rule the table states, in prose.
	Comment string `json:"$comment"`
	// Services The services that log every message of `logged`.
	Services []ServiceTelemetryTelemetrySpansItemServicesItem `json:"services"`
	// Logged Each message every one of `services` logs.
	Logged []SmelterMessagesLoggedItem `json:"logged"`
}

// MarshalJSON writes v, each list its schema requires that Go holds as nil
// written as the empty list.
func (v ServiceTelemetryMessages) MarshalJSON() ([]byte, error) {
	type written ServiceTelemetryMessages
	v.Services = listOf(v.Services)
	v.Logged = listOf(v.Logged)
	return json.Marshal(written(v))
}

// ServiceTelemetryTelemetry
// definitions/tables/service_telemetry/telemetry.ml: the telemetry each
// Xynolog service exports over OTLP: its spans and metrics, the services that
// export each, and the attributes each carries.
type ServiceTelemetryTelemetry struct {
	// Comment The rule the table states, in prose.
	Comment string `json:"$comment"`
	// Sdk The services that reach the bus through an SDK, and for each the SDK
	// transports it uses, or of a transport it uses part of, the rows it
	// exports.
	Sdk      map[ServiceTelemetryTelemetrySpansItemServicesItem][]string `json:"sdk"`
	Resource []ServiceTelemetryTelemetryResourceItem                     `json:"resource"`
	Spans    []ServiceTelemetryTelemetrySpansItem                        `json:"spans"`
	Metrics  []ServiceTelemetryTelemetryMetricsItem                      `json:"metrics"`
}

// MarshalJSON writes v, each list its schema requires that Go holds as nil
// written as the empty list.
func (v ServiceTelemetryTelemetry) MarshalJSON() ([]byte, error) {
	type written ServiceTelemetryTelemetry
	v.Resource = listOf(v.Resource)
	v.Spans = listOf(v.Spans)
	v.Metrics = listOf(v.Metrics)
	return json.Marshal(written(v))
}

type ServiceTelemetryTelemetryMetricsItem struct {
	// Name The row's name; `{channel}` in it is the bus channel, and `{jobType}`
	// the job's type.
	Name string `json:"name"`
	// Services The services that export the row.
	Services []ServiceTelemetryTelemetrySpansItemServicesItem `json:"services"`
	// Instrument The metric's instrument.
	Instrument ServiceTelemetryTelemetryMetricsItemInstrument `json:"instrument"`
	// Unit What its values are in, as UCUM writes it: the unit the metric is
	// exported with. Absent where its values count things, and it is exported
	// with none.
	Unit *ServiceTelemetryTelemetryMetricsItemUnit `json:"unit,omitempty"`
	// When When the row arrives.
	When ServiceTelemetryTelemetrySpansItemWhen `json:"when"`
	// Planes The only signal planes a gateway row arrives on.
	Planes *[]GatewayConfigSignalType `json:"planes,omitempty"`
	// Meaning What the row says.
	Meaning string `json:"meaning"`
	// Attributes The attributes the span carries.
	Attributes []ServiceTelemetryTelemetryMetricsItemAttributesItem `json:"attributes"`
}

// MarshalJSON writes v, each list its schema requires that Go holds as nil
// written as the empty list.
func (v ServiceTelemetryTelemetryMetricsItem) MarshalJSON() ([]byte, error) {
	type written ServiceTelemetryTelemetryMetricsItem
	v.Services = listOf(v.Services)
	v.Attributes = listOf(v.Attributes)
	return json.Marshal(written(v))
}

// ServiceTelemetryTelemetryMetricsItemAttributesItem An attribute a row
// carries.
type ServiceTelemetryTelemetryMetricsItemAttributesItem struct {
	// Key The attribute's key.
	Key string `json:"key"`
	// Only When alone the attribute is carried: a row's attribute without it is
	// carried every time.
	Only *string `json:"only,omitempty"`
	// Values The only values it carries, each of the type it is carried as: a
	// string or a boolean.
	Values *[]ServiceTelemetryTelemetryMetricsItemAttributesItemValuesItem `json:"values,omitempty"`
}

type ServiceTelemetryTelemetryMetricsItemAttributesItemValuesItem struct {
	union[ServiceTelemetryTelemetryMetricsItemAttributesItemValuesItemMember]
}

// ServiceTelemetryTelemetryMetricsItemAttributesItemValuesItemMember is a
// member of ServiceTelemetryTelemetryMetricsItemAttributesItemValuesItem:
// ServiceTelemetryTelemetryMetricsItemAttributesItemValuesItemText,
// ServiceTelemetryTelemetryMetricsItemAttributesItemValuesItemBoolean.
type ServiceTelemetryTelemetryMetricsItemAttributesItemValuesItemMember interface {
	memberOfServiceTelemetryTelemetryMetricsItemAttributesItemValuesItem()
}

// Member is the member this value is: the one whose schema admits it.
func (u ServiceTelemetryTelemetryMetricsItemAttributesItemValuesItem) Member() (any, error) {
	return u.member("ServiceTelemetryTelemetryMetricsItemAttributesItemValuesItem", serviceTelemetryTelemetryMetricsItemAttributesItemValuesItemMembers)
}

// serviceTelemetryTelemetryMetricsItemAttributesItemValuesItemMembers is what
// each member of ServiceTelemetryTelemetryMetricsItemAttributesItemValuesItem
// admits, and how a value of it is read.
var serviceTelemetryTelemetryMetricsItemAttributesItemValuesItemMembers = []unionMember{
	{"ServiceTelemetryTelemetryMetricsItemAttributesItemValuesItemText", readAs[ServiceTelemetryTelemetryMetricsItemAttributesItemValuesItemText], []signature{{kind: textKind}}},
	{"ServiceTelemetryTelemetryMetricsItemAttributesItemValuesItemBoolean", readAs[ServiceTelemetryTelemetryMetricsItemAttributesItemValuesItemBoolean], []signature{{kind: booleanKind}}},
}

// ServiceTelemetryTelemetryMetricsItemAttributesItemValuesItemBoolean is a
// ServiceTelemetryTelemetryMetricsItemAttributesItemValuesItem that is
// boolean.
type ServiceTelemetryTelemetryMetricsItemAttributesItemValuesItemBoolean bool

func (ServiceTelemetryTelemetryMetricsItemAttributesItemValuesItemBoolean) memberOfServiceTelemetryTelemetryMetricsItemAttributesItemValuesItem() {
}

// ServiceTelemetryTelemetryMetricsItemAttributesItemValuesItemText is a
// ServiceTelemetryTelemetryMetricsItemAttributesItemValuesItem that is text.
type ServiceTelemetryTelemetryMetricsItemAttributesItemValuesItemText string

func (ServiceTelemetryTelemetryMetricsItemAttributesItemValuesItemText) memberOfServiceTelemetryTelemetryMetricsItemAttributesItemValuesItem() {
}

// ServiceTelemetryTelemetryMetricsItemInstrument The metric's instrument.
type ServiceTelemetryTelemetryMetricsItemInstrument string

// The values of ServiceTelemetryTelemetryMetricsItemInstrument.
const (
	ServiceTelemetryTelemetryMetricsItemInstrumentCounter       ServiceTelemetryTelemetryMetricsItemInstrument = "counter"
	ServiceTelemetryTelemetryMetricsItemInstrumentUpDownCounter ServiceTelemetryTelemetryMetricsItemInstrument = "up-down counter"
	ServiceTelemetryTelemetryMetricsItemInstrumentGauge         ServiceTelemetryTelemetryMetricsItemInstrument = "gauge"
	ServiceTelemetryTelemetryMetricsItemInstrumentHistogram     ServiceTelemetryTelemetryMetricsItemInstrument = "histogram"
)

// Valid is whether e is one of
// ServiceTelemetryTelemetryMetricsItemInstrument's values.
func (e ServiceTelemetryTelemetryMetricsItemInstrument) Valid() bool {
	switch e {
	case ServiceTelemetryTelemetryMetricsItemInstrumentCounter, ServiceTelemetryTelemetryMetricsItemInstrumentUpDownCounter, ServiceTelemetryTelemetryMetricsItemInstrumentGauge, ServiceTelemetryTelemetryMetricsItemInstrumentHistogram:
		return true
	}
	return false
}

// ServiceTelemetryTelemetryMetricsItemUnit What its values are in, as UCUM
// writes it: the unit the metric is exported with. Absent where its values
// count things, and it is exported with none.
type ServiceTelemetryTelemetryMetricsItemUnit string

// The values of ServiceTelemetryTelemetryMetricsItemUnit.
const (
	ServiceTelemetryTelemetryMetricsItemUnitMs ServiceTelemetryTelemetryMetricsItemUnit = "ms"
	ServiceTelemetryTelemetryMetricsItemUnitS  ServiceTelemetryTelemetryMetricsItemUnit = "s"
	ServiceTelemetryTelemetryMetricsItemUnitBy ServiceTelemetryTelemetryMetricsItemUnit = "By"
)

// Valid is whether e is one of ServiceTelemetryTelemetryMetricsItemUnit's
// values.
func (e ServiceTelemetryTelemetryMetricsItemUnit) Valid() bool {
	switch e {
	case ServiceTelemetryTelemetryMetricsItemUnitMs, ServiceTelemetryTelemetryMetricsItemUnitS, ServiceTelemetryTelemetryMetricsItemUnitBy:
		return true
	}
	return false
}

// ServiceTelemetryTelemetryResourceItem An attribute of the resource the
// services' spans and metrics are exported under.
type ServiceTelemetryTelemetryResourceItem struct {
	// Key The attribute's key.
	Key string `json:"key"`
	// Services The services that export the row.
	Services []ServiceTelemetryTelemetrySpansItemServicesItem `json:"services"`
	// Meaning What the attribute says.
	Meaning string `json:"meaning"`
	// Default Its value when nothing says another, with `{service}` the
	// service's name.
	Default *string `json:"default,omitempty"`
}

// MarshalJSON writes v, each list its schema requires that Go holds as nil
// written as the empty list.
func (v ServiceTelemetryTelemetryResourceItem) MarshalJSON() ([]byte, error) {
	type written ServiceTelemetryTelemetryResourceItem
	v.Services = listOf(v.Services)
	return json.Marshal(written(v))
}

type ServiceTelemetryTelemetrySpansItem struct {
	// Name The row's name; `{channel}` in it is the bus channel, and `{jobType}`
	// the job's type.
	Name string `json:"name"`
	// Services The services that export the row.
	Services []ServiceTelemetryTelemetrySpansItemServicesItem `json:"services"`
	// Kind The span's kind, in OTLP's words.
	Kind ServiceTelemetryTelemetrySpansItemKind `json:"kind"`
	// When When the row arrives.
	When ServiceTelemetryTelemetrySpansItemWhen `json:"when"`
	// Meaning What the row says.
	Meaning string `json:"meaning"`
	// Attributes The attributes the span carries.
	Attributes []ServiceTelemetryTelemetrySpansItemAttributesItem `json:"attributes"`
}

// MarshalJSON writes v, each list its schema requires that Go holds as nil
// written as the empty list.
func (v ServiceTelemetryTelemetrySpansItem) MarshalJSON() ([]byte, error) {
	type written ServiceTelemetryTelemetrySpansItem
	v.Services = listOf(v.Services)
	v.Attributes = listOf(v.Attributes)
	return json.Marshal(written(v))
}

// ServiceTelemetryTelemetrySpansItemAttributesItem An attribute a row
// carries.
type ServiceTelemetryTelemetrySpansItemAttributesItem struct {
	// Key The attribute's key.
	Key string `json:"key"`
	// Only When alone the attribute is carried: a row's attribute without it is
	// carried every time.
	Only *string `json:"only,omitempty"`
	// Values The only values it carries, each of the type it is carried as: a
	// string or a boolean.
	Values *[]ServiceTelemetryTelemetrySpansItemAttributesItemValuesItem `json:"values,omitempty"`
}

type ServiceTelemetryTelemetrySpansItemAttributesItemValuesItem struct {
	union[ServiceTelemetryTelemetrySpansItemAttributesItemValuesItemMember]
}

// ServiceTelemetryTelemetrySpansItemAttributesItemValuesItemMember is a
// member of ServiceTelemetryTelemetrySpansItemAttributesItemValuesItem:
// ServiceTelemetryTelemetrySpansItemAttributesItemValuesItemText,
// ServiceTelemetryTelemetrySpansItemAttributesItemValuesItemBoolean.
type ServiceTelemetryTelemetrySpansItemAttributesItemValuesItemMember interface {
	memberOfServiceTelemetryTelemetrySpansItemAttributesItemValuesItem()
}

// Member is the member this value is: the one whose schema admits it.
func (u ServiceTelemetryTelemetrySpansItemAttributesItemValuesItem) Member() (any, error) {
	return u.member("ServiceTelemetryTelemetrySpansItemAttributesItemValuesItem", serviceTelemetryTelemetrySpansItemAttributesItemValuesItemMembers)
}

// serviceTelemetryTelemetrySpansItemAttributesItemValuesItemMembers is what
// each member of ServiceTelemetryTelemetrySpansItemAttributesItemValuesItem
// admits, and how a value of it is read.
var serviceTelemetryTelemetrySpansItemAttributesItemValuesItemMembers = []unionMember{
	{"ServiceTelemetryTelemetrySpansItemAttributesItemValuesItemText", readAs[ServiceTelemetryTelemetrySpansItemAttributesItemValuesItemText], []signature{{kind: textKind}}},
	{"ServiceTelemetryTelemetrySpansItemAttributesItemValuesItemBoolean", readAs[ServiceTelemetryTelemetrySpansItemAttributesItemValuesItemBoolean], []signature{{kind: booleanKind}}},
}

// ServiceTelemetryTelemetrySpansItemAttributesItemValuesItemBoolean is a
// ServiceTelemetryTelemetrySpansItemAttributesItemValuesItem that is boolean.
type ServiceTelemetryTelemetrySpansItemAttributesItemValuesItemBoolean bool

func (ServiceTelemetryTelemetrySpansItemAttributesItemValuesItemBoolean) memberOfServiceTelemetryTelemetrySpansItemAttributesItemValuesItem() {
}

// ServiceTelemetryTelemetrySpansItemAttributesItemValuesItemText is a
// ServiceTelemetryTelemetrySpansItemAttributesItemValuesItem that is text.
type ServiceTelemetryTelemetrySpansItemAttributesItemValuesItemText string

func (ServiceTelemetryTelemetrySpansItemAttributesItemValuesItemText) memberOfServiceTelemetryTelemetrySpansItemAttributesItemValuesItem() {
}

// ServiceTelemetryTelemetrySpansItemKind The span's kind, in OTLP's words.
type ServiceTelemetryTelemetrySpansItemKind string

// The values of ServiceTelemetryTelemetrySpansItemKind.
const (
	ServiceTelemetryTelemetrySpansItemKindClient   ServiceTelemetryTelemetrySpansItemKind = "client"
	ServiceTelemetryTelemetrySpansItemKindConsumer ServiceTelemetryTelemetrySpansItemKind = "consumer"
	ServiceTelemetryTelemetrySpansItemKindInternal ServiceTelemetryTelemetrySpansItemKind = "internal"
	ServiceTelemetryTelemetrySpansItemKindProducer ServiceTelemetryTelemetrySpansItemKind = "producer"
	ServiceTelemetryTelemetrySpansItemKindServer   ServiceTelemetryTelemetrySpansItemKind = "server"
)

// Valid is whether e is one of ServiceTelemetryTelemetrySpansItemKind's
// values.
func (e ServiceTelemetryTelemetrySpansItemKind) Valid() bool {
	switch e {
	case ServiceTelemetryTelemetrySpansItemKindClient, ServiceTelemetryTelemetrySpansItemKindConsumer, ServiceTelemetryTelemetrySpansItemKindInternal, ServiceTelemetryTelemetrySpansItemKindProducer, ServiceTelemetryTelemetrySpansItemKindServer:
		return true
	}
	return false
}

// ServiceTelemetryTelemetrySpansItemServicesItem A Xynolog service, by its
// name.
type ServiceTelemetryTelemetrySpansItemServicesItem string

// The values of ServiceTelemetryTelemetrySpansItemServicesItem.
const (
	ServiceTelemetryTelemetrySpansItemServicesItemArchivist  ServiceTelemetryTelemetrySpansItemServicesItem = "archivist"
	ServiceTelemetryTelemetrySpansItemServicesItemDispatcher ServiceTelemetryTelemetrySpansItemServicesItem = "dispatcher"
	ServiceTelemetryTelemetrySpansItemServicesItemGateway    ServiceTelemetryTelemetrySpansItemServicesItem = "gateway"
	ServiceTelemetryTelemetrySpansItemServicesItemLibrarian  ServiceTelemetryTelemetrySpansItemServicesItem = "librarian"
	ServiceTelemetryTelemetrySpansItemServicesItemSmelter    ServiceTelemetryTelemetrySpansItemServicesItem = "smelter"
	ServiceTelemetryTelemetrySpansItemServicesItemWeaver     ServiceTelemetryTelemetrySpansItemServicesItem = "weaver"
	ServiceTelemetryTelemetrySpansItemServicesItemWorker     ServiceTelemetryTelemetrySpansItemServicesItem = "worker"
)

// Valid is whether e is one of
// ServiceTelemetryTelemetrySpansItemServicesItem's values.
func (e ServiceTelemetryTelemetrySpansItemServicesItem) Valid() bool {
	switch e {
	case ServiceTelemetryTelemetrySpansItemServicesItemArchivist, ServiceTelemetryTelemetrySpansItemServicesItemDispatcher, ServiceTelemetryTelemetrySpansItemServicesItemGateway, ServiceTelemetryTelemetrySpansItemServicesItemLibrarian, ServiceTelemetryTelemetrySpansItemServicesItemSmelter, ServiceTelemetryTelemetrySpansItemServicesItemWeaver, ServiceTelemetryTelemetrySpansItemServicesItemWorker:
		return true
	}
	return false
}

// ServiceTelemetryTelemetrySpansItemWhen When the row arrives.
type ServiceTelemetryTelemetrySpansItemWhen string

// The values of ServiceTelemetryTelemetrySpansItemWhen.
const (
	ServiceTelemetryTelemetrySpansItemWhenExport     ServiceTelemetryTelemetrySpansItemWhen = "export"
	ServiceTelemetryTelemetrySpansItemWhenTraffic    ServiceTelemetryTelemetrySpansItemWhen = "traffic"
	ServiceTelemetryTelemetrySpansItemWhenSupervised ServiceTelemetryTelemetrySpansItemWhen = "supervised"
	ServiceTelemetryTelemetrySpansItemWhenFatal      ServiceTelemetryTelemetrySpansItemWhen = "fatal"
)

// Valid is whether e is one of ServiceTelemetryTelemetrySpansItemWhen's
// values.
func (e ServiceTelemetryTelemetrySpansItemWhen) Valid() bool {
	switch e {
	case ServiceTelemetryTelemetrySpansItemWhenExport, ServiceTelemetryTelemetrySpansItemWhenTraffic, ServiceTelemetryTelemetrySpansItemWhenSupervised, ServiceTelemetryTelemetrySpansItemWhenFatal:
		return true
	}
	return false
}

// Session The launcher's own stored sign-in for a stack (xynolog login),
// never Desktop's. No token is in it.
type Session struct {
	// State valid: the stack's gateway accepts the stored token. expired: it
	// refuses it (a refresh, or xynolog login, renews it). unverified: the stack
	// did not answer. none: nothing is stored.
	State SessionState `json:"state"`
	// Email The email the session was signed in as, when the store records one.
	Email *string `json:"email,omitempty"`
}

// SessionEndReason Why a session ended: `expired`, the issuer refused to
// renew its token; `refused`, the gateway refused a token its issuer had just
// issued.
type SessionEndReason string

// The values of SessionEndReason.
const (
	SessionEndReasonExpired SessionEndReason = "expired"
	SessionEndReasonRefused SessionEndReason = "refused"
)

// Valid is whether e is one of SessionEndReason's values.
func (e SessionEndReason) Valid() bool {
	switch e {
	case SessionEndReasonExpired, SessionEndReasonRefused:
		return true
	}
	return false
}

// SessionEnded A session ended, and why. What the session's signals raise
// (definitions/tables/client/surface.ml's `sessionSignals`).
type SessionEnded struct {
	// Reason Why it ended.
	Reason SessionEndReason `json:"reason"`
}

// SessionJoinedEvent A participant opened a live connection to this KB — an
// SSE stream on /bus/subscribe. Presence is CONNECTION lifecycle, not login:
// a token can be minted and sit unused, so what this reports is that someone
// is WATCHING. One person with two tabs produces two of these, which is why
// connectionId is required — the DID alone cannot tell two connections apart,
// and a consumer that counts DIDs will undercount viewers.
type SessionJoinedEvent struct {
	// Participant DID of the authenticated principal on that connection. A
	// person or a software agent — the bus does not distinguish.
	Participant UserId `json:"participant"`
	// ConnectionId Identifies this connection for its lifetime. The matching
	// session:left carries the same value.
	ConnectionId string `json:"connectionId"`
}

// SessionLeftEvent A participant's live connection to this KB ended — the SSE
// stream aborted. Carries the same connectionId as the session:joined that
// opened it, so a consumer tracking who is present can retire the right
// connection rather than assuming one per participant.
type SessionLeftEvent struct {
	// Participant DID of the authenticated principal on that connection.
	Participant UserId `json:"participant"`
	// ConnectionId The connectionId announced by the matching session:joined.
	ConnectionId string `json:"connectionId"`
}

// SessionOauth definitions/tables/session/oauth.ml: the clients a Xynolog
// client signs in to the issuer as, and the scope every sign-in asks for.
type SessionOauth struct {
	// Comment The rule the table states, in prose.
	Comment string `json:"$comment"`
	// Clients The clients the realm registers.
	Clients []SessionOauthClientsItem `json:"clients"`
	// Scopes What every sign-in asks for.
	Scopes SessionOauthScopes `json:"scopes"`
}

// MarshalJSON writes v, each list its schema requires that Go holds as nil
// written as the empty list.
func (v SessionOauth) MarshalJSON() ([]byte, error) {
	type written SessionOauth
	v.Clients = listOf(v.Clients)
	return json.Marshal(written(v))
}

type SessionOauthClientsItem struct {
	// Name What the client is named by in every SDK.
	Name string `json:"name"`
	// Id The client id the realm registers.
	Id string `json:"id"`
	// Docs Its documentation, in prose.
	Docs string `json:"docs"`
}

// SessionOauthScopes What every sign-in asks for.
type SessionOauthScopes struct {
	// Value The scopes, separated by a space.
	Value string `json:"value"`
	// Docs Its documentation, in prose.
	Docs string `json:"docs"`
}

// SessionState valid: the stack's gateway accepts the stored token. expired:
// it refuses it (a refresh, or xynolog login, renews it). unverified: the
// stack did not answer. none: nothing is stored.
type SessionState string

// The values of SessionState.
const (
	SessionStateValid      SessionState = "valid"
	SessionStateExpired    SessionState = "expired"
	SessionStateUnverified SessionState = "unverified"
	SessionStateNone       SessionState = "none"
)

// Valid is whether e is one of SessionState's values.
func (e SessionState) Valid() bool {
	switch e {
	case SessionStateValid, SessionStateExpired, SessionStateUnverified, SessionStateNone:
		return true
	}
	return false
}

// Setting One setting the launcher keeps, as xynolog settings shows it.
type Setting struct {
	// Name Its name, as xynolog settings takes it.
	Name string `json:"name"`
	// Default Whether this is the machine-wide form of a knowledge-base setting
	// (secret-store --default).
	Default bool `json:"default"`
	// AppliesTo What it applies to: every knowledge base on this machine, or
	// one.
	AppliesTo SettingAppliesTo `json:"appliesTo"`
	// Values The values in effect, one per line xynolog settings shows.
	Values []SettingLine `json:"values"`
	// Settable Whether settings.set and settings.unset change it.
	Settable bool `json:"settable"`
	// ChangedBy For one they do not: how it is changed instead.
	ChangedBy *string `json:"changedBy,omitempty"`
}

// MarshalJSON writes v, each list its schema requires that Go holds as nil
// written as the empty list.
func (v Setting) MarshalJSON() ([]byte, error) {
	type written Setting
	v.Values = listOf(v.Values)
	return json.Marshal(written(v))
}

// SettingAppliesTo What it applies to: every knowledge base on this machine,
// or one.
type SettingAppliesTo string

// The values of SettingAppliesTo.
const (
	SettingAppliesToMachine       SettingAppliesTo = "machine"
	SettingAppliesToKnowledgeBase SettingAppliesTo = "knowledge-base"
)

// Valid is whether e is one of SettingAppliesTo's values.
func (e SettingAppliesTo) Valid() bool {
	switch e {
	case SettingAppliesToMachine, SettingAppliesToKnowledgeBase:
		return true
	}
	return false
}

// SettingLine One value of a setting, and where it came from, as xynolog
// settings shows it. A secret's value is never one: a secret setting shows
// where the value is kept.
type SettingLine struct {
	// Value The value in effect.
	Value string `json:"value"`
	// Source Where it came from: a record, a document, the default.
	Source string `json:"source"`
}

// SettingsGetParams settings.get's params.
type SettingsGetParams struct {
	// ApiVersion The version of the control API the request is written to.
	ApiVersion ApiVersion `json:"apiVersion"`
	// Name The setting, as xynolog settings names it.
	Name string `json:"name"`
	// Default The machine-wide form of a knowledge-base setting: --default.
	Default *bool `json:"default,omitempty"`
	// Root A knowledge base's clone, by path or by the basename of a registered
	// root, as --root takes it. Absent: the clone the control server was started
	// in.
	Root *string `json:"root,omitempty"`
}

// SettingsHoverDelayChangedEvent Emitted when the hover delay setting changes
type SettingsHoverDelayChangedEvent struct {
	HoverDelayMs int `json:"hoverDelayMs"`
}

// SettingsListParams settings.list's params.
type SettingsListParams struct {
	// ApiVersion The version of the control API the request is written to.
	ApiVersion ApiVersion `json:"apiVersion"`
	// Root A knowledge base's clone, by path or by the basename of a registered
	// root, as --root takes it. Absent: the clone the control server was started
	// in.
	Root *string `json:"root,omitempty"`
}

// SettingsListResult Every setting the launcher keeps: the machine's, then
// the knowledge base's.
type SettingsListResult struct {
	// Root The knowledge base whose settings are listed, when one resolved.
	Root *string `json:"root,omitempty"`
	// Unresolved Why no knowledge base resolved, when none did: its settings are
	// not listed.
	Unresolved *string `json:"unresolved,omitempty"`
	// Settings Each setting.
	Settings []Setting `json:"settings"`
}

// MarshalJSON writes v, each list its schema requires that Go holds as nil
// written as the empty list.
func (v SettingsListResult) MarshalJSON() ([]byte, error) {
	type written SettingsListResult
	v.Settings = listOf(v.Settings)
	return json.Marshal(written(v))
}

// SettingsLocaleChangedEvent Emitted when the UI locale setting changes
type SettingsLocaleChangedEvent struct {
	Locale string `json:"locale"`
}

// SettingsPathParams settings.path's params.
type SettingsPathParams struct {
	// ApiVersion The version of the control API the request is written to.
	ApiVersion ApiVersion `json:"apiVersion"`
	// Document Whose document: the worker's, the issuer's or the vector store's.
	Document SettingsPathParamsDocument `json:"document"`
}

// SettingsPathParamsDocument Whose document: the worker's, the issuer's or
// the vector store's.
type SettingsPathParamsDocument string

// The values of SettingsPathParamsDocument.
const (
	SettingsPathParamsDocumentWorker  SettingsPathParamsDocument = "worker"
	SettingsPathParamsDocumentIssuer  SettingsPathParamsDocument = "issuer"
	SettingsPathParamsDocumentVectors SettingsPathParamsDocument = "vectors"
)

// Valid is whether e is one of SettingsPathParamsDocument's values.
func (e SettingsPathParamsDocument) Valid() bool {
	switch e {
	case SettingsPathParamsDocumentWorker, SettingsPathParamsDocumentIssuer, SettingsPathParamsDocumentVectors:
		return true
	}
	return false
}

// SettingsPathResult Where a machine document is. When there is none, it is
// written from the launcher's catalog first, as a start writes it; one that
// does not hold is refused, as a start refuses it.
type SettingsPathResult struct {
	// Path The document's path.
	Path string `json:"path"`
}

// SettingsSetParams settings.set's params.
type SettingsSetParams struct {
	// ApiVersion The version of the control API the request is written to.
	ApiVersion ApiVersion `json:"apiVersion"`
	// Name The setting, as xynolog settings names it.
	Name string `json:"name"`
	// Default The machine-wide form of a knowledge-base setting: --default.
	Default *bool `json:"default,omitempty"`
	// Root A knowledge base's clone, by path or by the basename of a registered
	// root, as --root takes it. Absent: the clone the control server was started
	// in.
	Root *string `json:"root,omitempty"`
	// Value The value, checked as a start would check it.
	Value string `json:"value"`
}

// SettingsThemeChangedEvent Emitted when the UI theme setting changes
type SettingsThemeChangedEvent struct {
	Theme SettingsThemeChangedEventTheme `json:"theme"`
}

type SettingsThemeChangedEventTheme string

// The values of SettingsThemeChangedEventTheme.
const (
	SettingsThemeChangedEventThemeLight  SettingsThemeChangedEventTheme = "light"
	SettingsThemeChangedEventThemeDark   SettingsThemeChangedEventTheme = "dark"
	SettingsThemeChangedEventThemeSystem SettingsThemeChangedEventTheme = "system"
)

// Valid is whether e is one of SettingsThemeChangedEventTheme's values.
func (e SettingsThemeChangedEventTheme) Valid() bool {
	switch e {
	case SettingsThemeChangedEventThemeLight, SettingsThemeChangedEventThemeDark, SettingsThemeChangedEventThemeSystem:
		return true
	}
	return false
}

// SettingsUnsetParams settings.unset's params.
type SettingsUnsetParams struct {
	// ApiVersion The version of the control API the request is written to.
	ApiVersion ApiVersion `json:"apiVersion"`
	// Name The setting, as xynolog settings names it.
	Name string `json:"name"`
	// Default The machine-wide form of a knowledge-base setting: --default.
	Default *bool `json:"default,omitempty"`
	// Root A knowledge base's clone, by path or by the basename of a registered
	// root, as --root takes it. Absent: the clone the control server was started
	// in.
	Root *string `json:"root,omitempty"`
}

// SignInOutcome The entry a sign-in landed on, and what the person believed,
// so a host can set the two against each other and say when they differ. The
// sign-in stands either way: the knowledge base that answered is the one
// reached.
type SignInOutcome struct {
	// Kb The entry the sign-in made or signed in to again.
	Kb KnowledgeBase `json:"kb"`
	// Expected What the person believed they were signing in to. Absent when
	// they named nothing.
	Expected *Expected `json:"expected,omitempty"`
}

// SignInStoreNames definitions/tables/sign_in_store/names.ml: the names of
// the store's files in the state home, and where on its lock a Windows writer
// locks.
type SignInStoreNames struct {
	// Comment The rule the table states, in prose.
	Comment string `json:"$comment"`
	// Document The store's name in the state home.
	Document SignInStoreNamesDocument `json:"document"`
	// Lock The lock's name in the state home.
	Lock SignInStoreNamesLock `json:"lock"`
	// WindowsLockOffsetHigh The high 32 bits of the offset of the first byte a
	// Windows writer locks (LockFileEx's OffsetHigh).
	WindowsLockOffsetHigh SignInStoreNamesWindowsLockOffsetHigh `json:"windowsLockOffsetHigh"`
	// WindowsLockLength How many bytes a Windows writer locks, from that offset.
	WindowsLockLength SignInStoreNamesWindowsLockLength `json:"windowsLockLength"`
}

// SignInStoreNamesDocument The store's name in the state home.
type SignInStoreNamesDocument struct {
	// Value The name: lowercase letters and hyphens, then `.json`.
	Value string `json:"value"`
	Docs  string `json:"docs"`
}

// SignInStoreNamesLock The lock's name in the state home.
type SignInStoreNamesLock struct {
	// Value The name: lowercase letters and hyphens, then `.lock`.
	Value string `json:"value"`
	Docs  string `json:"docs"`
}

// SignInStoreNamesWindowsLockLength How many bytes a Windows writer locks,
// from that offset.
type SignInStoreNamesWindowsLockLength struct {
	Value int    `json:"value"`
	Docs  string `json:"docs"`
}

// SignInStoreNamesWindowsLockOffsetHigh The high 32 bits of the offset of the
// first byte a Windows writer locks (LockFileEx's OffsetHigh).
type SignInStoreNamesWindowsLockOffsetHigh struct {
	Value int    `json:"value"`
	Docs  string `json:"docs"`
}

// SignInStoreOwnerOnly definitions/tables/sign_in_store/owner_only.ml: how a
// writer keeps a directory and a file to its owner.
type SignInStoreOwnerOnly struct {
	// Comment The rule the table states, in prose.
	Comment string `json:"$comment"`
	// DirectoryMode A mode, on a system that has modes.
	DirectoryMode SignInStoreOwnerOnlyDirectoryMode `json:"directoryMode"`
	// FileMode A mode, on a system that has modes.
	FileMode SignInStoreOwnerOnlyDirectoryMode `json:"fileMode"`
	// DirectoryAccessList An access list, on Windows.
	DirectoryAccessList SignInStoreOwnerOnlyDirectoryAccessList `json:"directoryAccessList"`
	// FileAccessList An access list, on Windows.
	FileAccessList SignInStoreOwnerOnlyDirectoryAccessList `json:"fileAccessList"`
}

// SignInStoreOwnerOnlyDirectoryAccessList An access list, on Windows.
type SignInStoreOwnerOnlyDirectoryAccessList struct {
	// Value The access list in SDDL, with `{owner}` where the owner's SID goes.
	Value string `json:"value"`
	Docs  string `json:"docs"`
}

// SignInStoreOwnerOnlyDirectoryMode A mode, on a system that has modes.
type SignInStoreOwnerOnlyDirectoryMode struct {
	// Value The mode, in octal.
	Value string `json:"value"`
	Docs  string `json:"docs"`
}

// SignedIn What a completed sign-in learned, as a registry is handed it to
// record: where it was, who the knowledge base there says it is, the tokens,
// and what the person believed they were signing in to.
type SignedIn struct {
	// Endpoint Where the sign-in was.
	Endpoint KbEndpoint `json:"endpoint"`
	// Description What the knowledge base said of itself, asked with the new
	// token.
	Description KbDescription `json:"description"`
	// Session The tokens, as a registry keeps them.
	Session StoredSession `json:"session"`
	// KbId The registered knowledge base the person signed in to again. Absent
	// when it is none.
	KbId *string `json:"kbId,omitempty"`
	// ExpectedDid The did of what the person believed they clicked. Absent when
	// they named nothing.
	ExpectedDid *KbDid `json:"expectedDid,omitempty"`
	// ExpectedName The name of what the person believed they clicked. Absent
	// when they named nothing.
	ExpectedName *string `json:"expectedName,omitempty"`
}

// SmeltSettled The payload of `smelt:settled`: the Smelter's decision for one
// resource's content, keyed by the checksum of the bytes it inspected.
// `indexed`: the content is in the vector index. `skipped`: it declined, and
// `reason` says why.
type SmeltSettled struct {
	// ResourceId The resource whose content was inspected.
	ResourceId ResourceId `json:"resourceId"`
	// ContentChecksum The checksum of the bytes inspected.
	ContentChecksum string              `json:"contentChecksum"`
	Outcome         SmeltSettledOutcome `json:"outcome"`
	// Reason Why the content was skipped.
	Reason *SmeltSettledReason `json:"reason,omitempty"`
}

type SmeltSettledOutcome string

// The values of SmeltSettledOutcome.
const (
	SmeltSettledOutcomeIndexed SmeltSettledOutcome = "indexed"
	SmeltSettledOutcomeSkipped SmeltSettledOutcome = "skipped"
)

// Valid is whether e is one of SmeltSettledOutcome's values.
func (e SmeltSettledOutcome) Valid() bool {
	switch e {
	case SmeltSettledOutcomeIndexed, SmeltSettledOutcomeSkipped:
		return true
	}
	return false
}

// SmeltSettledReason Why the content was skipped.
type SmeltSettledReason string

// The values of SmeltSettledReason.
const (
	SmeltSettledReasonNoExtractor      SmeltSettledReason = "no-extractor"
	SmeltSettledReasonEmpty            SmeltSettledReason = "empty"
	SmeltSettledReasonNoTextLayer      SmeltSettledReason = "no-text-layer"
	SmeltSettledReasonEncrypted        SmeltSettledReason = "encrypted"
	SmeltSettledReasonCorrupt          SmeltSettledReason = "corrupt"
	SmeltSettledReasonTooLarge         SmeltSettledReason = "too-large"
	SmeltSettledReasonLanguageNotTaken SmeltSettledReason = "language-not-taken"
)

// Valid is whether e is one of SmeltSettledReason's values.
func (e SmeltSettledReason) Valid() bool {
	switch e {
	case SmeltSettledReasonNoExtractor, SmeltSettledReasonEmpty, SmeltSettledReasonNoTextLayer, SmeltSettledReasonEncrypted, SmeltSettledReasonCorrupt, SmeltSettledReasonTooLarge, SmeltSettledReasonLanguageNotTaken:
		return true
	}
	return false
}

// SmelterApplied definitions/tables/smelter/applied.ml: the events of the
// record a Smelter applies.
type SmelterApplied struct {
	// Comment The rule the table states, in prose.
	Comment string `json:"$comment"`
	// Follows The streams of the record a Smelter follows, by what they are of:
	// every stream of each kind named.
	Follows []SmelterAppliedFollowsItem `json:"follows"`
	// Events Each event the Smelter applies.
	Events []string `json:"events"`
}

// MarshalJSON writes v, each list its schema requires that Go holds as nil
// written as the empty list.
func (v SmelterApplied) MarshalJSON() ([]byte, error) {
	type written SmelterApplied
	v.Follows = listOf(v.Follows)
	v.Events = listOf(v.Events)
	return json.Marshal(written(v))
}

// SmelterAppliedFollowsItem What the stream is of. `streams` in
// definitions/tables/archivist/layout.ml says what a stream of each kind is
// called and where it is kept.
type SmelterAppliedFollowsItem string

// The values of SmelterAppliedFollowsItem.
const (
	SmelterAppliedFollowsItemResource     SmelterAppliedFollowsItem = "resource"
	SmelterAppliedFollowsItemVocabulary   SmelterAppliedFollowsItem = "vocabulary"
	SmelterAppliedFollowsItemPrincipal    SmelterAppliedFollowsItem = "principal"
	SmelterAppliedFollowsItemConversation SmelterAppliedFollowsItem = "conversation"
)

// Valid is whether e is one of SmelterAppliedFollowsItem's values.
func (e SmelterAppliedFollowsItem) Valid() bool {
	switch e {
	case SmelterAppliedFollowsItemResource, SmelterAppliedFollowsItemVocabulary, SmelterAppliedFollowsItemPrincipal, SmelterAppliedFollowsItemConversation:
		return true
	}
	return false
}

// SmelterChunking The two numbers a text is cut by before it is embedded,
// both in tokens, a token being taken as four code points.
type SmelterChunking struct {
	// ChunkSize The size of a chunk.
	ChunkSize int `json:"chunkSize"`
	// Overlap How much of a chunk the next one repeats.
	Overlap int `json:"overlap"`
}

// SmelterConfig Everything a Smelter reads at boot: nothing in it is
// defaulted by the Smelter. Whoever starts a Smelter writes it, from the
// knowledge base's stack documents, and the Smelter reads it from the path
// its `--config` flag names. This schema is the contract, and a Smelter needs
// no launcher. Started without `--config`, or with a path that names no file,
// the Smelter refuses to start and says which. No secret is a value here: an
// embedding provider's key is named by the environment variable that holds
// it, and the Smelter's own service account is `XYNOLOG_OIDC_CLIENT_ID` and
// `XYNOLOG_OIDC_CLIENT_SECRET` in its environment. A document that is not
// this schema's is refused at boot, by its first fault
// (definitions/tables/service_environment/boot_refusals.ml's `invalid`).
type SmelterConfig struct {
	Kb KbIdentity `json:"kb"`
	// GatewayUrl The URL the Smelter reaches the gateway at: its route to the
	// bus.
	GatewayUrl string `json:"gatewayUrl"`
	// Identity The issuer the Smelter's service account signs in at.
	Identity ServiceIdentity `json:"identity"`
	// Archivist Where the Archivist listens. The Smelter reads a resource's
	// bytes from it, as its service account.
	Archivist   ServiceAddress  `json:"archivist"`
	Embedding   EmbeddingConfig `json:"embedding"`
	Vectors     VectorsConfig   `json:"vectors"`
	Chunking    SmelterChunking `json:"chunking"`
	CursorsPath CursorsPath     `json:"cursorsPath"`
	// Port The port the Smelter answers `/health` on.
	Port      int       `json:"port"`
	LogLevel  LogLevel  `json:"logLevel"`
	LogFormat LogFormat `json:"logFormat"`
}

// SmelterHealth The Smelter's health answer (SMELTER.md § Health): seven
// members, each from what the Smelter holds, for it asks nothing of the
// gateway, its embedding provider or its vector database to answer. `status`
// is `ok` whenever it answers, and says what else is so in the members beside
// it.
type SmelterHealth struct {
	Status SmelterHealthStatus `json:"status"`
	// Kb The DID of the knowledge base it serves: the one its settings name,
	// which that knowledge base said it is before the Smelter reached its index.
	Kb KbDid `json:"kb"`
	// Stream The state of its own stream of the record, one of
	// definitions/tables/client/connection_states.ml's. Events are delivered to
	// it while it is `open`.
	Stream ConnectionState `json:"stream"`
	// Following How far it has followed the record. Its sweep is also `due`
	// where its start's reconcile failed.
	Following FollowerFollowing `json:"following"`
	// EventsProcessed How many events it has applied since it started: events of
	// the kinds that do something, and not refused. Neither an event taken as
	// nothing nor the work of a reconcile or a rebuild is counted.
	EventsProcessed int `json:"eventsProcessed"`
	// Reconcile How far the latest reconcile has got: the pass's `summary` when
	// it is done, or its `error` when it failed.
	Reconcile SmelterHealthReconcile `json:"reconcile"`
	// Index What the Smelter holds its index to, and what this start did for
	// that.
	Index SmelterHealthIndex `json:"index"`
}

// SmelterHealthIndex What the Smelter holds its index to, and what this start
// did for that.
type SmelterHealthIndex struct {
	// Stamp The model and the cut it makes an index by.
	Stamp SmelterHealthIndexStamp `json:"stamp"`
	// MadeAnew Whether this start made the index again, as it does where the
	// index stated another stamp, or none.
	MadeAnew bool `json:"madeAnew"`
}

// SmelterHealthIndexStamp The model and the cut it makes an index by.
type SmelterHealthIndexStamp struct {
	// Embedding The embedding provider's kind and model.
	Embedding SmelterHealthIndexStampEmbedding `json:"embedding"`
	Chunking  SmelterChunking                  `json:"chunking"`
}

// SmelterHealthIndexStampEmbedding The embedding provider's kind and model.
type SmelterHealthIndexStampEmbedding struct {
	Type  string `json:"type"`
	Model string `json:"model"`
}

// SmelterHealthReconcile How far the latest reconcile has got: the pass's
// `summary` when it is done, or its `error` when it failed.
type SmelterHealthReconcile struct {
	Phase SmelterHealthReconcilePhase `json:"phase"`
	// Summary What the pass came to.
	Summary *SmelterReconcileSummary `json:"summary,omitempty"`
	// Error Why it failed.
	Error *string `json:"error,omitempty"`
}

type SmelterHealthReconcilePhase string

// The values of SmelterHealthReconcilePhase.
const (
	SmelterHealthReconcilePhasePending SmelterHealthReconcilePhase = "pending"
	SmelterHealthReconcilePhaseRunning SmelterHealthReconcilePhase = "running"
	SmelterHealthReconcilePhaseDone    SmelterHealthReconcilePhase = "done"
	SmelterHealthReconcilePhaseFailed  SmelterHealthReconcilePhase = "failed"
)

// Valid is whether e is one of SmelterHealthReconcilePhase's values.
func (e SmelterHealthReconcilePhase) Valid() bool {
	switch e {
	case SmelterHealthReconcilePhasePending, SmelterHealthReconcilePhaseRunning, SmelterHealthReconcilePhaseDone, SmelterHealthReconcilePhaseFailed:
		return true
	}
	return false
}

type SmelterHealthStatus string

// The values of SmelterHealthStatus.
const (
	SmelterHealthStatusOk SmelterHealthStatus = "ok"
)

// Valid is whether e is one of SmelterHealthStatus's values.
func (e SmelterHealthStatus) Valid() bool {
	switch e {
	case SmelterHealthStatusOk:
		return true
	}
	return false
}

// SmelterMessages definitions/tables/smelter/messages.ml: the words of the
// messages the Smelter logs that a reader relies on.
type SmelterMessages struct {
	// Comment The rule the table states, in prose.
	Comment string `json:"$comment"`
	// Logged Each message the Smelter logs that a reader of its output relies
	// on.
	Logged []SmelterMessagesLoggedItem `json:"logged"`
}

// MarshalJSON writes v, each list its schema requires that Go holds as nil
// written as the empty list.
func (v SmelterMessages) MarshalJSON() ([]byte, error) {
	type written SmelterMessages
	v.Logged = listOf(v.Logged)
	return json.Marshal(written(v))
}

type SmelterMessagesLoggedItem struct {
	// Name The situation's name.
	Name  string   `json:"name"`
	Level LogLevel `json:"level"`
	// Situation When it is written, what fills each `{name}` of its fields, and
	// what each fact it carries says.
	Situation string `json:"situation"`
	// Message The line's message, word for word.
	Message string `json:"message"`
	// Fields The facts the line is logged with whose form is stated, by name:
	// each a text whose `{name}` is filled as the row's `situation` says. A fact
	// that is a number is its decimal digits.
	Fields map[string]string `json:"fields"`
	// Carries The facts the line is logged with beside `fields`, whose value the
	// row's `situation` says and whose form is not stated. The line may carry
	// others.
	Carries []string `json:"carries"`
}

// MarshalJSON writes v, each list its schema requires that Go holds as nil
// written as the empty list.
func (v SmelterMessagesLoggedItem) MarshalJSON() ([]byte, error) {
	type written SmelterMessagesLoggedItem
	v.Carries = listOf(v.Carries)
	return json.Marshal(written(v))
}

// SmelterReconcileSummary What a Smelter's reconcile came to (SMELTER.md §
// Reconcile), as its health reports a pass that is done (SmelterHealth's
// `reconcile.summary`). The first four add up to how many resources it set
// out to index, less any whose indexing was no longer wanted when its turn
// came.
type SmelterReconcileSummary struct {
	// ResourcesEmbedded How many resources it set out to index were indexed.
	ResourcesEmbedded int `json:"resourcesEmbedded"`
	// ResourcesSkipped How many were skipped, by the reason each was skipped
	// for: a reason `smelt:settled` carries (SmeltSettled).
	ResourcesSkipped map[string]int `json:"resourcesSkipped"`
	// ResourcesUnavailable How many could not be read.
	ResourcesUnavailable int `json:"resourcesUnavailable"`
	// ResourcesFailed How many failed.
	ResourcesFailed int `json:"resourcesFailed"`
	// ResourcesRestamped How many resources it planned to rewrite the entity
	// types of.
	ResourcesRestamped int `json:"resourcesRestamped"`
	// ResourceVectorsDeleted How many resources it planned to take out of the
	// index.
	ResourceVectorsDeleted int `json:"resourceVectorsDeleted"`
	// AnnotationsEmbedded How many annotations it planned to index.
	AnnotationsEmbedded int `json:"annotationsEmbedded"`
	// AnnotationsRestamped How many annotations it planned to rewrite the entity
	// types of.
	AnnotationsRestamped int `json:"annotationsRestamped"`
	// AnnotationVectorsDeleted How many annotations it planned to take out of
	// the index.
	AnnotationVectorsDeleted int `json:"annotationVectorsDeleted"`
	// ResourcesEligible How many resources of the catalog are of a media type
	// that has text.
	ResourcesEligible int `json:"resourcesEligible"`
	// ResourcesIndexed How many resources have points when it ends.
	ResourcesIndexed int `json:"resourcesIndexed"`
}

type SpecificResource struct {
	Type SpecificResourceType `json:"type"`
	// Source The id of the resource this body leads to
	Source ResourceId `json:"source"`
	// Selector The part of `source` this body leads to, where it leads to a
	// part: a generated text's citation names the passage it cites so. Absent
	// where it leads to the resource as a whole.
	Selector *AnnotationSelector `json:"selector,omitempty"`
	// Purpose Why this body is included
	Purpose *BodyPurpose `json:"purpose,omitempty"`
}

func (SpecificResource) memberOfAnnotationBody() {}
func (SpecificResource) told() (string, string)  { return "type", "SpecificResource" }

type SpecificResourceType string

// The values of SpecificResourceType.
const (
	SpecificResourceTypeSpecificResource SpecificResourceType = "SpecificResource"
)

// Valid is whether e is one of SpecificResourceType's values.
func (e SpecificResourceType) Valid() bool {
	switch e {
	case SpecificResourceTypeSpecificResource:
		return true
	}
	return false
}

// StackApiVersion The group and version of Xynolog's kinds. The group names
// who defines a kind, under the domain the knowledge bases' DIDs use; which
// knowledge base a document is about is said inside it.
type StackApiVersion string

// The values of StackApiVersion.
const (
	StackApiVersionXynologOrgV1alpha1 StackApiVersion = "xynolog.org/v1alpha1"
)

// Valid is whether e is one of StackApiVersion's values.
func (e StackApiVersion) Valid() bool {
	switch e {
	case StackApiVersionXynologOrgV1alpha1:
		return true
	}
	return false
}

// StackKnowledgeBase A knowledge base's record and the services that keep it:
// the Gateway, the Dispatcher, the Archivist, and the broker between them.
// They live and die with the knowledge base.
type StackKnowledgeBase struct {
	ApiVersion StackApiVersion        `json:"apiVersion"`
	Kind       StackKnowledgeBaseKind `json:"kind"`
	Metadata   Metadata               `json:"metadata"`
	// Spec The knowledge base's services, and how each runs.
	Spec StackKnowledgeBaseSpec `json:"spec"`
}

type StackKnowledgeBaseKind string

// The values of StackKnowledgeBaseKind.
const (
	StackKnowledgeBaseKindKnowledgeBase StackKnowledgeBaseKind = "KnowledgeBase"
)

// Valid is whether e is one of StackKnowledgeBaseKind's values.
func (e StackKnowledgeBaseKind) Valid() bool {
	switch e {
	case StackKnowledgeBaseKindKnowledgeBase:
		return true
	}
	return false
}

// StackKnowledgeBaseSpec The knowledge base's services, and how each runs.
type StackKnowledgeBaseSpec struct {
	LogLevel LogLevel `json:"logLevel"`
	// Gateway The Gateway: where every client and every service reaches the
	// knowledge base.
	Gateway StackKnowledgeBaseSpecGateway `json:"gateway"`
	// Dispatcher The Dispatcher: it hands queued jobs to workers.
	Dispatcher StackKnowledgeBaseSpecDispatcher `json:"dispatcher"`
	// Archivist The Archivist: it keeps the knowledge base's record in its
	// working tree.
	Archivist StackKnowledgeBaseSpecArchivist `json:"archivist"`
	// Messaging The broker the job queue and the signal plane share: the
	// launcher's, run from `image`, or somebody else's, at `external`.
	Messaging StackKnowledgeBaseSpecMessaging `json:"messaging"`
	// Issuer The issuer the knowledge base trusts: the one the launcher runs for
	// the knowledge bases on a machine, at `shared`, with the knowledge base's
	// own realm in it, or somebody else's, at `external`.
	Issuer StackKnowledgeBaseSpecIssuer `json:"issuer"`
}

// StackKnowledgeBaseSpecArchivist The Archivist: it keeps the knowledge
// base's record in its working tree.
type StackKnowledgeBaseSpecArchivist struct {
	Image     Image     `json:"image"`
	Resources Resources `json:"resources"`
	// Address Where the stack's services reach the Archivist, when that is
	// somewhere the launcher cannot see. Absent, they reach it where the
	// launcher places it.
	Address *HostPort `json:"address,omitempty"`
}

// StackKnowledgeBaseSpecDispatcher The Dispatcher: it hands queued jobs to
// workers.
type StackKnowledgeBaseSpecDispatcher struct {
	Image     Image     `json:"image"`
	Resources Resources `json:"resources"`
}

// StackKnowledgeBaseSpecGateway The Gateway: where every client and every
// service reaches the knowledge base.
type StackKnowledgeBaseSpecGateway struct {
	Image     Image     `json:"image"`
	Resources Resources `json:"resources"`
	// Port The port the Gateway is published on.
	Port int `json:"port"`
	// PublicURL Where clients reach the Gateway: the server its API document
	// names. A service of the stack reaches it where the launcher places it, on
	// `port`.
	PublicURL string `json:"publicURL"`
}

// StackKnowledgeBaseSpecIssuer The issuer the knowledge base trusts: the one
// the launcher runs for the knowledge bases on a machine, at `shared`, with
// the knowledge base's own realm in it, or somebody else's, at `external`.
type StackKnowledgeBaseSpecIssuer struct {
	// Shared The issuer the launcher runs for the knowledge bases on a machine
	// (the state home's Issuer document). The launcher creates the knowledge
	// base's realm in it.
	Shared *StackKnowledgeBaseSpecIssuerShared `json:"shared,omitempty"`
	// External An issuer somebody else runs.
	External *StackKnowledgeBaseSpecIssuerExternal `json:"external,omitempty"`
	// SubjectClaim The claim a person's DID is built from: did:web:<site
	// domain>:users:<its value>.
	SubjectClaim string `json:"subjectClaim"`
}

// StackKnowledgeBaseSpecIssuerExternal An issuer somebody else runs.
type StackKnowledgeBaseSpecIssuerExternal struct {
	// Type `oidc`, or `keycloak`.
	Type string `json:"type"`
	// Url The URL in its tokens' `iss` claim.
	Url string `json:"url"`
}

// StackKnowledgeBaseSpecIssuerShared The issuer the launcher runs for the
// knowledge bases on a machine (the state home's Issuer document). The
// launcher creates the knowledge base's realm in it.
type StackKnowledgeBaseSpecIssuerShared struct {
	// AccessTokenLifespan How long a token the realm mints stays valid, in
	// seconds: the window in which a disabled account can still act.
	AccessTokenLifespan int `json:"accessTokenLifespan"`
}

// StackKnowledgeBaseSpecMessaging The broker the job queue and the signal
// plane share: the launcher's, run from `image`, or somebody else's, at
// `external`.
type StackKnowledgeBaseSpecMessaging struct {
	// Jobs The Dispatcher's queue.
	Jobs StackKnowledgeBaseSpecMessagingJobs `json:"jobs"`
	// Signal The Gateway's signal plane.
	Signal    StackKnowledgeBaseSpecMessagingSignal `json:"signal"`
	Image     *Image                                `json:"image,omitempty"`
	Resources *Resources                            `json:"resources,omitempty"`
	// External A broker somebody else runs, serving this knowledge base alone: a
	// second knowledge base on it would share the job queue and, on a `nats`
	// signal plane, the frames and the gateway's record of pending replies. The
	// launcher refuses to start a knowledge base whose `servers` another
	// knowledge base on its machine names.
	External *StackKnowledgeBaseSpecMessagingExternal `json:"external,omitempty"`
}

// StackKnowledgeBaseSpecMessagingExternal A broker somebody else runs,
// serving this knowledge base alone: a second knowledge base on it would
// share the job queue and, on a `nats` signal plane, the frames and the
// gateway's record of pending replies. The launcher refuses to start a
// knowledge base whose `servers` another knowledge base on its machine names.
type StackKnowledgeBaseSpecMessagingExternal struct {
	// Servers Where it listens: `host:port`.
	Servers  string    `json:"servers"`
	User     SecretRef `json:"user"`
	Password SecretRef `json:"password"`
}

// StackKnowledgeBaseSpecMessagingJobs The Dispatcher's queue.
type StackKnowledgeBaseSpecMessagingJobs struct {
	// Type The queue's driver: `jetstream`.
	Type string `json:"type"`
}

// StackKnowledgeBaseSpecMessagingSignal The Gateway's signal plane.
type StackKnowledgeBaseSpecMessagingSignal struct {
	// Type `in-process`, one Gateway on its own fabric, or `nats`, on the
	// broker.
	Type string `json:"type"`
}

// StackStartParams stack.start's params: what xynolog start takes, but its
// help and its narration switches.
type StackStartParams struct {
	// ApiVersion The version of the control API the request is written to.
	ApiVersion ApiVersion `json:"apiVersion"`
	// Target Which knowledge base's stack. Absent: the one the command line
	// chooses, standing where the control server was started.
	Target *Target `json:"target,omitempty"`
	// Runtime The container runtime to ask, as --runtime names it; a start that
	// succeeds saves it as the machine's choice. Absent: the one the stack's
	// record names, else runtimes.status's chosen.
	Runtime *Runtime `json:"runtime,omitempty"`
	// Config The Inference document to run, as --config names it. Absent: the
	// knowledge base's recorded preference, else the default.
	Config *string `json:"config,omitempty"`
	// Service Just this one service, as --service names it.
	Service *string `json:"service,omitempty"`
	// Group Just this one group of services, as --group names it.
	Group *ServiceGroup `json:"group,omitempty"`
	// Worker Just this one worker, as --worker names it. Refused beside service
	// or group, whose worker is every worker.
	Worker *WorkerName `json:"worker,omitempty"`
	// CodespaceName For a codespace target: which of the repository's
	// codespaces, as --codespace names it.
	CodespaceName *string `json:"codespaceName,omitempty"`
	// Machine For a codespace target being created: its VM class, as --machine
	// names it.
	Machine *string `json:"machine,omitempty"`
	// IdleTimeout For a codespace target being created: inactivity before it
	// stops, as --idle-timeout takes it.
	IdleTimeout *string `json:"idleTimeout,omitempty"`
	// RetentionPeriod For a codespace target being created: how long a stopped
	// codespace is kept, as --retention-period takes it.
	RetentionPeriod *string `json:"retentionPeriod,omitempty"`
	// Observe Whether to start the telemetry backends, Jaeger and Prometheus.
	// false is --no-observe. Absent: true.
	Observe *bool `json:"observe,omitempty"`
	// OllamaCache Where a started Ollama keeps its models, as --ollama-cache
	// names it. Absent: the host's ~/.ollama when there is one, else the named
	// volume — what the command line's prompt does when nobody answers it.
	OllamaCache *StackStartParamsOllamaCache `json:"ollamaCache,omitempty"`
	// DryRun Whether to run nothing, and report each runtime command a start
	// would run as a command progress line.
	DryRun *bool `json:"dryRun,omitempty"`
}

// StackStartParamsOllamaCache Where a started Ollama keeps its models, as
// --ollama-cache names it. Absent: the host's ~/.ollama when there is one,
// else the named volume — what the command line's prompt does when nobody
// answers it.
type StackStartParamsOllamaCache string

// The values of StackStartParamsOllamaCache.
const (
	StackStartParamsOllamaCacheHost   StackStartParamsOllamaCache = "host"
	StackStartParamsOllamaCacheVolume StackStartParamsOllamaCache = "volume"
)

// Valid is whether e is one of StackStartParamsOllamaCache's values.
func (e StackStartParamsOllamaCache) Valid() bool {
	switch e {
	case StackStartParamsOllamaCacheHost, StackStartParamsOllamaCacheVolume:
		return true
	}
	return false
}

// StackStartResult A start that ran to its end: the stack as status reads it
// afterwards. A start that failed is an error, whatever it started before it
// did; its progress lines say what it did.
type StackStartResult struct {
	// DryRun Whether the start ran nothing.
	DryRun bool `json:"dryRun"`
	// KnowledgeBase The started knowledge base's stack, as status reads it after
	// the start. Absent from a dry run, and from a start of services no
	// knowledge base owns.
	KnowledgeBase *KnowledgeBaseStatus `json:"knowledgeBase,omitempty"`
	// Shared The shared services, as status reads them after the start. Absent
	// from a dry run.
	Shared *[]ServiceStatus `json:"shared,omitempty"`
}

// StackStopParams stack.stop's params: what xynolog stop takes, but its help.
type StackStopParams struct {
	// ApiVersion The version of the control API the request is written to.
	ApiVersion ApiVersion `json:"apiVersion"`
	// Target Which knowledge base's stack. Absent: the one the command line
	// chooses, standing where the control server was started.
	Target *Target `json:"target,omitempty"`
	// Runtime The container runtime to ask, as --runtime names it. Absent: the
	// one the stack's record names, else every installed one.
	Runtime *Runtime `json:"runtime,omitempty"`
	// Service Just this one service, as --service names it.
	Service *string `json:"service,omitempty"`
	// Group Just this one group of services, as --group names it.
	Group *ServiceGroup `json:"group,omitempty"`
	// Worker Just this one worker, as --worker names it. Refused beside service
	// or group, whose worker is every worker.
	Worker *WorkerName `json:"worker,omitempty"`
	// Delete For a codespace target: destroy the codespace, state and all, and
	// forget its record. The command line's --delete. Refused without
	// deleteConfirmed.
	Delete *bool `json:"delete,omitempty"`
	// DeleteConfirmed That the person confirmed the deletion: delete is refused
	// with control.confirmation-required without it.
	DeleteConfirmed *bool `json:"deleteConfirmed,omitempty"`
	// DryRun Whether to stop nothing, and report each runtime command a stop
	// would run as a command progress line.
	DryRun *bool `json:"dryRun,omitempty"`
}

// StackStopResult A stop that ran to its end: what status reads afterwards. A
// stop that failed is an error.
type StackStopResult struct {
	// DryRun Whether the stop stopped nothing.
	DryRun bool `json:"dryRun"`
	// KnowledgeBases The knowledge bases still recorded, as status reads them
	// after the stop. Absent from a dry run.
	KnowledgeBases *[]KnowledgeBaseStatus `json:"knowledgeBases,omitempty"`
	// Shared The shared services, as status reads them after the stop. Absent
	// from a dry run.
	Shared *[]ServiceStatus `json:"shared,omitempty"`
}

type StatusResponse struct {
	Status          string                 `json:"status"`
	Version         string                 `json:"version"`
	Features        StatusResponseFeatures `json:"features"`
	Message         string                 `json:"message"`
	AuthenticatedAs *string                `json:"authenticatedAs,omitempty"`
}

type StatusResponseFeatures struct {
	SemanticContent string `json:"semanticContent"`
	Collaboration   string `json:"collaboration"`
}

// StatusSnapshotParams status.snapshot's params.
type StatusSnapshotParams struct {
	// ApiVersion The version of the control API the request is written to.
	ApiVersion ApiVersion `json:"apiVersion"`
	// Target Which knowledge base's stack. Absent: the one the command line
	// chooses, standing where the control server was started.
	Target *Target `json:"target,omitempty"`
	// Runtime The container runtime to ask, as --runtime names it. Absent: the
	// one the stack's record names, else every installed one.
	Runtime *Runtime `json:"runtime,omitempty"`
}

// StatusSnapshotResult What xynolog status reports: each knowledge base with
// its own services, and each service the knowledge bases share, once, with
// the knowledge bases it serves.
type StatusSnapshotResult struct {
	// KnowledgeBases The target's stack; with no target, the stack of the
	// knowledge base the control server stands in, else every recorded one.
	KnowledgeBases []KnowledgeBaseStatus `json:"knowledgeBases"`
	// Shared The services every knowledge base shares, group by group, and those
	// the machine serves for the knowledge bases that name them.
	Shared []ServiceStatus `json:"shared"`
}

// MarshalJSON writes v, each list its schema requires that Go holds as nil
// written as the empty list.
func (v StatusSnapshotResult) MarshalJSON() ([]byte, error) {
	type written StatusSnapshotResult
	v.KnowledgeBases = listOf(v.KnowledgeBases)
	v.Shared = listOf(v.Shared)
	return json.Marshal(written(v))
}

// StewardFollowed definitions/tables/steward/followed.ml: the events of the
// record that have the Steward look at a resource.
type StewardFollowed struct {
	// Comment The rule the table states, in prose.
	Comment string   `json:"$comment"`
	Events  []string `json:"events"`
}

// MarshalJSON writes v, each list its schema requires that Go holds as nil
// written as the empty list.
func (v StewardFollowed) MarshalJSON() ([]byte, error) {
	type written StewardFollowed
	v.Events = listOf(v.Events)
	return json.Marshal(written(v))
}

// StewardRulePart One part of the left side of a rule of the Steward's, or of
// a way for a word of the rules to be so: that a word is so of some
// variables, or that it is not.
type StewardRulePart struct {
	// Not Stated where the word must not be so.
	Not *StewardRulePartNot `json:"not,omitempty"`
	// Word A fact of definitions/tables/steward/words.ml, or a word that is
	// defined.
	Word string `json:"word"`
	// Of Its variables, in order.
	Of []string `json:"of"`
}

// MarshalJSON writes v, each list its schema requires that Go holds as nil
// written as the empty list.
func (v StewardRulePart) MarshalJSON() ([]byte, error) {
	type written StewardRulePart
	v.Of = listOf(v.Of)
	return json.Marshal(written(v))
}

// StewardRulePartNot Stated where the word must not be so.
type StewardRulePartNot bool

// The values of StewardRulePartNot.
const (
	StewardRulePartNotTrue StewardRulePartNot = true
)

// Valid is whether e is one of StewardRulePartNot's values.
func (e StewardRulePartNot) Valid() bool {
	switch e {
	case StewardRulePartNotTrue:
		return true
	}
	return false
}

// StewardRules definitions/tables/steward/rules.ml: the rules by which the
// Steward asks for jobs, and what the words of them say.
type StewardRules struct {
	// Comment The rule the table states, in prose.
	Comment string `json:"$comment"`
	// Definitions The words that the rules use and that are no facts, each after
	// those it is made of.
	Definitions []StewardRulesDefinitionsItem `json:"definitions"`
	Rules       []StewardRulesRulesItem       `json:"rules"`
	// PauseAfterCount After how many of a rule's jobs in a row have failed for a
	// passing reason, of whatever things, the rule pauses.
	PauseAfterCount int `json:"pauseAfterCount"`
}

// MarshalJSON writes v, each list its schema requires that Go holds as nil
// written as the empty list.
func (v StewardRules) MarshalJSON() ([]byte, error) {
	type written StewardRules
	v.Definitions = listOf(v.Definitions)
	v.Rules = listOf(v.Rules)
	return json.Marshal(written(v))
}

// StewardRulesDefinitionsItem One word that is no fact, and the ways for it
// to be so. It is made of facts, and of the words that are defined before it.
type StewardRulesDefinitionsItem struct {
	// Word What it is called. No fact and no other word is called so.
	Word string `json:"word"`
	// Of Its variables, in order.
	Of []string `json:"of"`
	// Ways It is so where all of `where` is so in one of these, of whatever its
	// variables stand for, and nowhere else.
	Ways []StewardRulesDefinitionsItemWaysItem `json:"ways"`
}

// MarshalJSON writes v, each list its schema requires that Go holds as nil
// written as the empty list.
func (v StewardRulesDefinitionsItem) MarshalJSON() ([]byte, error) {
	type written StewardRulesDefinitionsItem
	v.Of = listOf(v.Of)
	v.Ways = listOf(v.Ways)
	return json.Marshal(written(v))
}

type StewardRulesDefinitionsItemWaysItem struct {
	// Name What this way is called.
	Name string `json:"name"`
	// Where All of these are so. Each is of variables that the word is of.
	Where []StewardRulePart `json:"where"`
}

// MarshalJSON writes v, each list its schema requires that Go holds as nil
// written as the empty list.
func (v StewardRulesDefinitionsItemWaysItem) MarshalJSON() ([]byte, error) {
	type written StewardRulesDefinitionsItemWaysItem
	v.Where = listOf(v.Where)
	return json.Marshal(written(v))
}

// StewardRulesRulesItem One rule: for each way to give its variables values
// that makes all of `where` so, `holds` must be so. Where it is not, the
// Steward asks for `make`.
type StewardRulesRulesItem struct {
	// Name The rule's name, which each job it asks for carries as its `rule`.
	Name string `json:"name"`
	// Where Which cases it is about: all of these are so. Their order says
	// nothing.
	Where []StewardRulePart `json:"where"`
	// Holds What must be so in each case.
	Holds StewardRulesRulesItemHolds `json:"holds"`
	// Make The job that makes it so, of the values the variables have.
	Make StewardRulesRulesItemMake `json:"make"`
	// For Whom the job is for.
	For StewardRulesRulesItemFor `json:"for"`
	// Retry When the same thing is asked for again, after a job for it failed
	// for a passing reason.
	Retry StewardRulesRulesItemRetry `json:"retry"`
}

// MarshalJSON writes v, each list its schema requires that Go holds as nil
// written as the empty list.
func (v StewardRulesRulesItem) MarshalJSON() ([]byte, error) {
	type written StewardRulesRulesItem
	v.Where = listOf(v.Where)
	return json.Marshal(written(v))
}

// StewardRulesRulesItemFor Whom the job is for.
type StewardRulesRulesItemFor struct {
	Word StewardRulesRulesItemForWord `json:"word"`
	// Of Its variables, in order.
	Of []string `json:"of"`
}

// MarshalJSON writes v, each list its schema requires that Go holds as nil
// written as the empty list.
func (v StewardRulesRulesItemFor) MarshalJSON() ([]byte, error) {
	type written StewardRulesRulesItemFor
	v.Of = listOf(v.Of)
	return json.Marshal(written(v))
}

type StewardRulesRulesItemForWord string

// The values of StewardRulesRulesItemForWord.
const (
	StewardRulesRulesItemForWordCreator StewardRulesRulesItemForWord = "creator"
)

// Valid is whether e is one of StewardRulesRulesItemForWord's values.
func (e StewardRulesRulesItemForWord) Valid() bool {
	switch e {
	case StewardRulesRulesItemForWordCreator:
		return true
	}
	return false
}

// StewardRulesRulesItemHolds What must be so in each case.
type StewardRulesRulesItemHolds struct {
	// Word A fact of definitions/tables/steward/words.ml, or a word that is
	// defined.
	Word string `json:"word"`
	// Of Its variables, in order.
	Of []string `json:"of"`
}

// MarshalJSON writes v, each list its schema requires that Go holds as nil
// written as the empty list.
func (v StewardRulesRulesItemHolds) MarshalJSON() ([]byte, error) {
	type written StewardRulesRulesItemHolds
	v.Of = listOf(v.Of)
	return json.Marshal(written(v))
}

// StewardRulesRulesItemMake The job that makes it so, of the values the
// variables have.
type StewardRulesRulesItemMake struct {
	JobType JobType `json:"jobType"`
	// Yields What the job yields. On a `yield` job, and on no other.
	Yields *JobYield `json:"yields,omitempty"`
	// Of Its variables, in order.
	Of []string `json:"of"`
}

// MarshalJSON writes v, each list its schema requires that Go holds as nil
// written as the empty list.
func (v StewardRulesRulesItemMake) MarshalJSON() ([]byte, error) {
	type written StewardRulesRulesItemMake
	v.Of = listOf(v.Of)
	return json.Marshal(written(v))
}

// StewardRulesRulesItemRetry When the same thing is asked for again, after a
// job for it failed for a passing reason.
type StewardRulesRulesItemRetry struct {
	// Count How many of its jobs may fail so. After the last, the thing is not
	// asked for again.
	Count int `json:"count"`
	// EveryMs How long after each such failure.
	EveryMs int `json:"everyMs"`
}

// StewardWords definitions/tables/steward/words.ml: the words that the
// Steward's rules are made of in the end, and what each says.
type StewardWords struct {
	// Comment The rule the table states, in prose.
	Comment string `json:"$comment"`
	// Facts What a Steward reads, of the record or of the registry of media
	// types, and is so or not.
	Facts []StewardWordsFactsItem `json:"facts"`
	// People Who may be named by what they are to a resource.
	People []StewardWordsPeopleItem `json:"people"`
}

// MarshalJSON writes v, each list its schema requires that Go holds as nil
// written as the empty list.
func (v StewardWords) MarshalJSON() ([]byte, error) {
	type written StewardWords
	v.Facts = listOf(v.Facts)
	v.People = listOf(v.People)
	return json.Marshal(written(v))
}

type StewardWordsFactsItem struct {
	Word StewardWordsFactsItemWord `json:"word"`
	// Of What each of its variables stands for, in order.
	Of []StewardWordsFactsItemOfItem `json:"of"`
	// Means What it says, of the variables `r`, a resource, and `c`, a content.
	Means string `json:"means"`
	// MadeBy The kind of job that makes it so, of the same variables. Absent
	// where no job does.
	MadeBy *StewardWordsFactsItemMadeBy `json:"madeBy,omitempty"`
}

// MarshalJSON writes v, each list its schema requires that Go holds as nil
// written as the empty list.
func (v StewardWordsFactsItem) MarshalJSON() ([]byte, error) {
	type written StewardWordsFactsItem
	v.Of = listOf(v.Of)
	return json.Marshal(written(v))
}

// StewardWordsFactsItemMadeBy The kind of job that makes it so, of the same
// variables. Absent where no job does.
type StewardWordsFactsItemMadeBy struct {
	JobType JobType `json:"jobType"`
	// Yields What the job yields. On a `yield` job, and on no other.
	Yields *JobYield `json:"yields,omitempty"`
}

type StewardWordsFactsItemOfItem string

// The values of StewardWordsFactsItemOfItem.
const (
	StewardWordsFactsItemOfItemResource StewardWordsFactsItemOfItem = "resource"
	StewardWordsFactsItemOfItemContent  StewardWordsFactsItemOfItem = "content"
)

// Valid is whether e is one of StewardWordsFactsItemOfItem's values.
func (e StewardWordsFactsItemOfItem) Valid() bool {
	switch e {
	case StewardWordsFactsItemOfItemResource, StewardWordsFactsItemOfItemContent:
		return true
	}
	return false
}

type StewardWordsFactsItemWord string

// The values of StewardWordsFactsItemWord.
const (
	StewardWordsFactsItemWordResource StewardWordsFactsItemWord = "resource"
	StewardWordsFactsItemWordArchived StewardWordsFactsItemWord = "archived"
	StewardWordsFactsItemWordContent  StewardWordsFactsItemWord = "content"
	StewardWordsFactsItemWordDecoded  StewardWordsFactsItemWord = "decoded"
	StewardWordsFactsItemWordDerived  StewardWordsFactsItemWord = "derived"
	StewardWordsFactsItemWordAnchored StewardWordsFactsItemWord = "anchored"
)

// Valid is whether e is one of StewardWordsFactsItemWord's values.
func (e StewardWordsFactsItemWord) Valid() bool {
	switch e {
	case StewardWordsFactsItemWordResource, StewardWordsFactsItemWordArchived, StewardWordsFactsItemWordContent, StewardWordsFactsItemWordDecoded, StewardWordsFactsItemWordDerived, StewardWordsFactsItemWordAnchored:
		return true
	}
	return false
}

type StewardWordsPeopleItem struct {
	Word StewardWordsPeopleItemWord `json:"word"`
	// Of What each of its variables stands for, in order.
	Of []StewardWordsPeopleItemOfItem `json:"of"`
	// Means What it says, of the variables `r`, a resource, and `c`, a content.
	Means string `json:"means"`
}

// MarshalJSON writes v, each list its schema requires that Go holds as nil
// written as the empty list.
func (v StewardWordsPeopleItem) MarshalJSON() ([]byte, error) {
	type written StewardWordsPeopleItem
	v.Of = listOf(v.Of)
	return json.Marshal(written(v))
}

type StewardWordsPeopleItemOfItem string

// The values of StewardWordsPeopleItemOfItem.
const (
	StewardWordsPeopleItemOfItemResource StewardWordsPeopleItemOfItem = "resource"
	StewardWordsPeopleItemOfItemContent  StewardWordsPeopleItemOfItem = "content"
)

// Valid is whether e is one of StewardWordsPeopleItemOfItem's values.
func (e StewardWordsPeopleItemOfItem) Valid() bool {
	switch e {
	case StewardWordsPeopleItemOfItemResource, StewardWordsPeopleItemOfItemContent:
		return true
	}
	return false
}

type StewardWordsPeopleItemWord string

// The values of StewardWordsPeopleItemWord.
const (
	StewardWordsPeopleItemWordCreator StewardWordsPeopleItemWord = "creator"
)

// Valid is whether e is one of StewardWordsPeopleItemWord's values.
func (e StewardWordsPeopleItemWord) Valid() bool {
	switch e {
	case StewardWordsPeopleItemWordCreator:
		return true
	}
	return false
}

// StorageUriEntry One entry of the storage-uri index: `storageUri` of
// definitions/tables/archivist/derived.ml. It answers which resource holds
// the file at a place in the working tree, as its display or as another of
// its representations. Written as JSON indented by two spaces, `uri` first.
type StorageUriEntry struct {
	// Uri The one URI of a path in the working tree: `file://` and the path from
	// the knowledge base's root, with no `/` before it and no empty or `.` part,
	// however the record spells it.
	Uri        string     `json:"uri"`
	ResourceId ResourceId `json:"resourceId"`
}

// StoredEventResponse A persisted domain event with metadata. Flat shape —
// event fields and metadata are peers.
type StoredEventResponse struct {
	// Id Unique event ID (UUID)
	Id string `json:"id"`
	// Type Event type (flow verb name, e.g. mark:added)
	Type string `json:"type"`
	// Timestamp When the event occurred
	Timestamp string `json:"timestamp"`
	// UserId DID of the user who triggered the event
	UserId UserId `json:"userId"`
	// Instrument What the emitter did this with, each thing by its name, as the
	// command or upload that appended this event states it: their own word,
	// which nothing checks. Who they are, `userId`, is verified. Absent when
	// they stated nothing, and on an event no emitter's command appended.
	Instrument *[]Instrument `json:"instrument,omitempty"`
	// ResourceId The resource whose stream the event is in. Absent from an event
	// of any other stream.
	ResourceId *ResourceId `json:"resourceId,omitempty"`
	// Version Event schema version
	Version int `json:"version"`
	// Payload Event-type-specific payload
	Payload  map[string]any `json:"payload"`
	Metadata EventMetadata  `json:"metadata"`
}

// StoredSession What is kept of a sign-in: the tokens an issuer issued, the
// client they were issued to, and the issuer's endpoints a renewal and a
// sign-out need, learned once at sign-in so no session asks again. TOKENS,
// never a password. A stored value that lacks a member it requires is no
// session.
type StoredSession struct {
	// Access The access token: short-lived, sent as a Bearer token.
	Access AccessToken `json:"access"`
	// Refresh The refresh token: what renews the access token at the issuer
	// without another sign-in.
	Refresh string `json:"refresh"`
	// ClientId The client the tokens were issued to, which a renewal and a
	// revocation name.
	ClientId string `json:"clientId"`
	// TokenEndpoint The issuer's token endpoint, where the refresh grant is
	// made.
	TokenEndpoint string `json:"tokenEndpoint"`
	// RevocationEndpoint The issuer's revocation endpoint (RFC 7009), where a
	// sign-out tells it to forget the refresh token. Absent when the issuer has
	// none.
	RevocationEndpoint *string `json:"revocationEndpoint,omitempty"`
	// PersonKey Who the gateway said the sign-in's person is, as the key their
	// caches and stream position are kept under (`lastEventIdKeyPrefix`), never
	// the did itself. Written once the gateway names the person, on the sign-in
	// whose token it was asked about; a renewal keeps it, a new sign-in starts
	// without it, and forgetting the sign-in, however it is forgotten, reads it
	// first to delete what is kept under it. Absent for a sign-in whose gateway
	// has not yet named its person.
	PersonKey *string `json:"personKey,omitempty"`
}

// SupportedMediaType Base MIME types (no parameters) admitted by Xynolog.
// Membership is the create/yield gate — every member is storable, nameable,
// and uploadable. What more the system can do with a type (render, annotate,
// extract text, author) is curated per type in @xynolog/core's media-type
// registry, which is keyed by this enum.
type SupportedMediaType string

// The values of SupportedMediaType.
const (
	SupportedMediaTypeTextPlain                                                            SupportedMediaType = "text/plain"
	SupportedMediaTypeTextMarkdown                                                         SupportedMediaType = "text/markdown"
	SupportedMediaTypeTextHtml                                                             SupportedMediaType = "text/html"
	SupportedMediaTypeTextCss                                                              SupportedMediaType = "text/css"
	SupportedMediaTypeTextCsv                                                              SupportedMediaType = "text/csv"
	SupportedMediaTypeTextXml                                                              SupportedMediaType = "text/xml"
	SupportedMediaTypeApplicationJson                                                      SupportedMediaType = "application/json"
	SupportedMediaTypeApplicationXml                                                       SupportedMediaType = "application/xml"
	SupportedMediaTypeApplicationYaml                                                      SupportedMediaType = "application/yaml"
	SupportedMediaTypeApplicationXYaml                                                     SupportedMediaType = "application/x-yaml"
	SupportedMediaTypeApplicationPdf                                                       SupportedMediaType = "application/pdf"
	SupportedMediaTypeApplicationMsword                                                    SupportedMediaType = "application/msword"
	SupportedMediaTypeApplicationVndOpenxmlformatsOfficedocumentWordprocessingmlDocument   SupportedMediaType = "application/vnd.openxmlformats-officedocument.wordprocessingml.document"
	SupportedMediaTypeApplicationVndMsExcel                                                SupportedMediaType = "application/vnd.ms-excel"
	SupportedMediaTypeApplicationVndOpenxmlformatsOfficedocumentSpreadsheetmlSheet         SupportedMediaType = "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet"
	SupportedMediaTypeApplicationVndMsPowerpoint                                           SupportedMediaType = "application/vnd.ms-powerpoint"
	SupportedMediaTypeApplicationVndOpenxmlformatsOfficedocumentPresentationmlPresentation SupportedMediaType = "application/vnd.openxmlformats-officedocument.presentationml.presentation"
	SupportedMediaTypeApplicationZip                                                       SupportedMediaType = "application/zip"
	SupportedMediaTypeApplicationGzip                                                      SupportedMediaType = "application/gzip"
	SupportedMediaTypeApplicationXTar                                                      SupportedMediaType = "application/x-tar"
	SupportedMediaTypeApplicationX7zCompressed                                             SupportedMediaType = "application/x-7z-compressed"
	SupportedMediaTypeApplicationOctetStream                                               SupportedMediaType = "application/octet-stream"
	SupportedMediaTypeApplicationWasm                                                      SupportedMediaType = "application/wasm"
	SupportedMediaTypeImagePng                                                             SupportedMediaType = "image/png"
	SupportedMediaTypeImageJpeg                                                            SupportedMediaType = "image/jpeg"
	SupportedMediaTypeImageGif                                                             SupportedMediaType = "image/gif"
	SupportedMediaTypeImageWebp                                                            SupportedMediaType = "image/webp"
	SupportedMediaTypeImageSvgPlusXml                                                      SupportedMediaType = "image/svg+xml"
	SupportedMediaTypeImageBmp                                                             SupportedMediaType = "image/bmp"
	SupportedMediaTypeImageTiff                                                            SupportedMediaType = "image/tiff"
	SupportedMediaTypeImageXIcon                                                           SupportedMediaType = "image/x-icon"
	SupportedMediaTypeApplicationVndAppleDrawing                                           SupportedMediaType = "application/vnd.apple.drawing"
	SupportedMediaTypeApplicationVndXynologAnchoredTextPlusJson                            SupportedMediaType = "application/vnd.xynolog.anchored-text+json"
	SupportedMediaTypeVideoMp4                                                             SupportedMediaType = "video/mp4"
	SupportedMediaTypeVideoMpeg                                                            SupportedMediaType = "video/mpeg"
	SupportedMediaTypeVideoWebm                                                            SupportedMediaType = "video/webm"
	SupportedMediaTypeVideoOgg                                                             SupportedMediaType = "video/ogg"
	SupportedMediaTypeVideoQuicktime                                                       SupportedMediaType = "video/quicktime"
	SupportedMediaTypeVideoXMsvideo                                                        SupportedMediaType = "video/x-msvideo"
	SupportedMediaTypeAudioMpeg                                                            SupportedMediaType = "audio/mpeg"
	SupportedMediaTypeAudioWav                                                             SupportedMediaType = "audio/wav"
	SupportedMediaTypeAudioOgg                                                             SupportedMediaType = "audio/ogg"
	SupportedMediaTypeAudioWebm                                                            SupportedMediaType = "audio/webm"
	SupportedMediaTypeAudioAac                                                             SupportedMediaType = "audio/aac"
	SupportedMediaTypeAudioFlac                                                            SupportedMediaType = "audio/flac"
	SupportedMediaTypeAudioMp4                                                             SupportedMediaType = "audio/mp4"
	SupportedMediaTypeTextJavascript                                                       SupportedMediaType = "text/javascript"
	SupportedMediaTypeApplicationJavascript                                                SupportedMediaType = "application/javascript"
	SupportedMediaTypeTextXTypescript                                                      SupportedMediaType = "text/x-typescript"
	SupportedMediaTypeApplicationTypescript                                                SupportedMediaType = "application/typescript"
	SupportedMediaTypeTextXPython                                                          SupportedMediaType = "text/x-python"
	SupportedMediaTypeTextXJava                                                            SupportedMediaType = "text/x-java"
	SupportedMediaTypeTextXC                                                               SupportedMediaType = "text/x-c"
	SupportedMediaTypeTextXCPlusPlus                                                       SupportedMediaType = "text/x-c++"
	SupportedMediaTypeTextXCsharp                                                          SupportedMediaType = "text/x-csharp"
	SupportedMediaTypeTextXGo                                                              SupportedMediaType = "text/x-go"
	SupportedMediaTypeTextXRust                                                            SupportedMediaType = "text/x-rust"
	SupportedMediaTypeTextXRuby                                                            SupportedMediaType = "text/x-ruby"
	SupportedMediaTypeTextXPhp                                                             SupportedMediaType = "text/x-php"
	SupportedMediaTypeTextXSwift                                                           SupportedMediaType = "text/x-swift"
	SupportedMediaTypeTextXKotlin                                                          SupportedMediaType = "text/x-kotlin"
	SupportedMediaTypeTextXShell                                                           SupportedMediaType = "text/x-shell"
	SupportedMediaTypeFontWoff                                                             SupportedMediaType = "font/woff"
	SupportedMediaTypeFontWoff2                                                            SupportedMediaType = "font/woff2"
	SupportedMediaTypeFontTtf                                                              SupportedMediaType = "font/ttf"
	SupportedMediaTypeFontOtf                                                              SupportedMediaType = "font/otf"
)

// Valid is whether e is one of SupportedMediaType's values.
func (e SupportedMediaType) Valid() bool {
	switch e {
	case SupportedMediaTypeTextPlain, SupportedMediaTypeTextMarkdown, SupportedMediaTypeTextHtml, SupportedMediaTypeTextCss, SupportedMediaTypeTextCsv, SupportedMediaTypeTextXml, SupportedMediaTypeApplicationJson, SupportedMediaTypeApplicationXml, SupportedMediaTypeApplicationYaml, SupportedMediaTypeApplicationXYaml, SupportedMediaTypeApplicationPdf, SupportedMediaTypeApplicationMsword, SupportedMediaTypeApplicationVndOpenxmlformatsOfficedocumentWordprocessingmlDocument, SupportedMediaTypeApplicationVndMsExcel, SupportedMediaTypeApplicationVndOpenxmlformatsOfficedocumentSpreadsheetmlSheet, SupportedMediaTypeApplicationVndMsPowerpoint, SupportedMediaTypeApplicationVndOpenxmlformatsOfficedocumentPresentationmlPresentation, SupportedMediaTypeApplicationZip, SupportedMediaTypeApplicationGzip, SupportedMediaTypeApplicationXTar, SupportedMediaTypeApplicationX7zCompressed, SupportedMediaTypeApplicationOctetStream, SupportedMediaTypeApplicationWasm, SupportedMediaTypeImagePng, SupportedMediaTypeImageJpeg, SupportedMediaTypeImageGif, SupportedMediaTypeImageWebp, SupportedMediaTypeImageSvgPlusXml, SupportedMediaTypeImageBmp, SupportedMediaTypeImageTiff, SupportedMediaTypeImageXIcon, SupportedMediaTypeApplicationVndAppleDrawing, SupportedMediaTypeApplicationVndXynologAnchoredTextPlusJson, SupportedMediaTypeVideoMp4, SupportedMediaTypeVideoMpeg, SupportedMediaTypeVideoWebm, SupportedMediaTypeVideoOgg, SupportedMediaTypeVideoQuicktime, SupportedMediaTypeVideoXMsvideo, SupportedMediaTypeAudioMpeg, SupportedMediaTypeAudioWav, SupportedMediaTypeAudioOgg, SupportedMediaTypeAudioWebm, SupportedMediaTypeAudioAac, SupportedMediaTypeAudioFlac, SupportedMediaTypeAudioMp4, SupportedMediaTypeTextJavascript, SupportedMediaTypeApplicationJavascript, SupportedMediaTypeTextXTypescript, SupportedMediaTypeApplicationTypescript, SupportedMediaTypeTextXPython, SupportedMediaTypeTextXJava, SupportedMediaTypeTextXC, SupportedMediaTypeTextXCPlusPlus, SupportedMediaTypeTextXCsharp, SupportedMediaTypeTextXGo, SupportedMediaTypeTextXRust, SupportedMediaTypeTextXRuby, SupportedMediaTypeTextXPhp, SupportedMediaTypeTextXSwift, SupportedMediaTypeTextXKotlin, SupportedMediaTypeTextXShell, SupportedMediaTypeFontWoff, SupportedMediaTypeFontWoff2, SupportedMediaTypeFontTtf, SupportedMediaTypeFontOtf:
		return true
	}
	return false
}

type SvgSelector struct {
	Type SvgSelectorType `json:"type"`
	// Value SVG markup defining the region (must include xmlns attribute)
	Value string `json:"value"`
}

func (SvgSelector) memberOfSelector()      {}
func (SvgSelector) told() (string, string) { return "type", "SvgSelector" }

type SvgSelectorType string

// The values of SvgSelectorType.
const (
	SvgSelectorTypeSvgSelector SvgSelectorType = "SvgSelector"
)

// Valid is whether e is one of SvgSelectorType's values.
func (e SvgSelectorType) Valid() bool {
	switch e {
	case SvgSelectorTypeSvgSelector:
		return true
	}
	return false
}

// System What a state home differs by
// (definitions/schemas/sign_in_store/README.md): macOS, Windows, and every
// other system.
type System string

// The values of System.
const (
	SystemMacos   System = "macos"
	SystemWindows System = "windows"
	SystemOther   System = "other"
)

// Valid is whether e is one of System's values.
func (e System) Valid() bool {
	switch e {
	case SystemMacos, SystemWindows, SystemOther:
		return true
	}
	return false
}

// TabCheck What checking one open resource against its knowledge base
// concluded. `gone` is the only verdict that closes it, and it means the
// knowledge base said the resource does not exist, not that the check failed:
// a failed transport, a timeout and a peer that is down are each `unknown`,
// and an unknown resource stays open.
type TabCheck struct {
	union[TabCheckMember]
}

// TabCheckMember is a member of TabCheck: TabCheckGone, TabCheckReady,
// TabCheckUnknown.
type TabCheckMember interface {
	memberOfTabCheck()
}

// Discriminator is the `verdict` this value states.
func (u TabCheck) Discriminator() (string, error) { return u.stated("verdict") }

// Member is the member this value is: the one whose schema admits it.
func (u TabCheck) Member() (any, error) { return u.member("TabCheck", tabCheckMembers) }

// tabCheckMembers is what each member of TabCheck admits, and how a value of
// it is read.
var tabCheckMembers = []unionMember{
	{"TabCheckGone", readAs[TabCheckGone], []signature{{kind: objectKind, required: []string{"verdict"}, allowed: []string{"verdict"}, fixed: []fixedValues{{"verdict", []any{"gone"}}}}}},
	{"TabCheckReady", readAs[TabCheckReady], []signature{{kind: objectKind, required: []string{"verdict", "name"}, allowed: []string{"verdict", "name", "mediaType"}, fixed: []fixedValues{{"verdict", []any{"ready"}}}}}},
	{"TabCheckUnknown", readAs[TabCheckUnknown], []signature{{kind: objectKind, required: []string{"verdict"}, allowed: []string{"verdict"}, fixed: []fixedValues{{"verdict", []any{"unknown"}}}}}},
}

// TabCheckGone The knowledge base said the resource does not exist.
type TabCheckGone struct {
	// Verdict What checking an open resource against its knowledge base
	// concluded.
	Verdict TabCheckGoneVerdict `json:"verdict"`
}

func (TabCheckGone) memberOfTabCheck()      {}
func (TabCheckGone) told() (string, string) { return "verdict", "gone" }

// TabCheckGoneVerdict What checking an open resource against its knowledge
// base concluded.
type TabCheckGoneVerdict string

// The values of TabCheckGoneVerdict.
const (
	TabCheckGoneVerdictGone TabCheckGoneVerdict = "gone"
)

// Valid is whether e is one of TabCheckGoneVerdict's values.
func (e TabCheckGoneVerdict) Valid() bool {
	switch e {
	case TabCheckGoneVerdictGone:
		return true
	}
	return false
}

// TabCheckReady The knowledge base has the resource, and said what it is
// called now.
type TabCheckReady struct {
	// Verdict What checking an open resource against its knowledge base
	// concluded.
	Verdict TabCheckReadyVerdict `json:"verdict"`
	// Name The name the knowledge base gave the resource.
	Name string `json:"name"`
	// MediaType The media type of its display. Absent when it said none.
	MediaType *string `json:"mediaType,omitempty"`
}

func (TabCheckReady) memberOfTabCheck()      {}
func (TabCheckReady) told() (string, string) { return "verdict", "ready" }

// TabCheckReadyVerdict What checking an open resource against its knowledge
// base concluded.
type TabCheckReadyVerdict string

// The values of TabCheckReadyVerdict.
const (
	TabCheckReadyVerdictReady TabCheckReadyVerdict = "ready"
)

// Valid is whether e is one of TabCheckReadyVerdict's values.
func (e TabCheckReadyVerdict) Valid() bool {
	switch e {
	case TabCheckReadyVerdictReady:
		return true
	}
	return false
}

// TabCheckUnknown The check found out nothing.
type TabCheckUnknown struct {
	// Verdict What checking an open resource against its knowledge base
	// concluded.
	Verdict TabCheckUnknownVerdict `json:"verdict"`
}

func (TabCheckUnknown) memberOfTabCheck()      {}
func (TabCheckUnknown) told() (string, string) { return "verdict", "unknown" }

// TabCheckUnknownVerdict What checking an open resource against its knowledge
// base concluded.
type TabCheckUnknownVerdict string

// The values of TabCheckUnknownVerdict.
const (
	TabCheckUnknownVerdictUnknown TabCheckUnknownVerdict = "unknown"
)

// Valid is whether e is one of TabCheckUnknownVerdict's values.
func (e TabCheckUnknownVerdict) Valid() bool {
	switch e {
	case TabCheckUnknownVerdictUnknown:
		return true
	}
	return false
}

// TabVerdict What checking an open resource against its knowledge base
// concluded.
type TabVerdict string

// The values of TabVerdict.
const (
	TabVerdictGone    TabVerdict = "gone"
	TabVerdictReady   TabVerdict = "ready"
	TabVerdictUnknown TabVerdict = "unknown"
)

// Valid is whether e is one of TabVerdict's values.
func (e TabVerdict) Valid() bool {
	switch e {
	case TabVerdictGone, TabVerdictReady, TabVerdictUnknown:
		return true
	}
	return false
}

// TagCategory A single category within a tag schema (e.g. 'Issue' in IRAC,
// 'distinguished' in legal-citation-treatment). Each category carries
// methodology-bound semantics: a name, a description, and examples used in
// the LLM prompt.
type TagCategory struct {
	Name        string   `json:"name"`
	Description string   `json:"description"`
	Examples    []string `json:"examples"`
}

// MarshalJSON writes v, each list its schema requires that Go holds as nil
// written as the empty list.
func (v TagCategory) MarshalJSON() ([]byte, error) {
	type written TagCategory
	v.Examples = listOf(v.Examples)
	return json.Marshal(written(v))
}

// TagSchema A structural-analysis schema (e.g. legal-irac, scientific-imrad,
// argument-toulmin). Defines a methodology framework as an id, name,
// description, domain hint, and an ordered list of categories. KBs and their
// skills register schemas with the runtime registry via
// `frame.addTagSchema(...)` at session start.
type TagSchema struct {
	Id          string `json:"id"`
	Name        string `json:"name"`
	Description string `json:"description"`
	// Domain Free-form domain hint (e.g. 'legal', 'scientific', 'general'). Used
	// in the LLM prompt to tune the model's analysis voice. KB authors choose.
	Domain string        `json:"domain"`
	Tags   []TagCategory `json:"tags"`
}

// MarshalJSON writes v, each list its schema requires that Go holds as nil
// written as the empty list.
func (v TagSchema) MarshalJSON() ([]byte, error) {
	type written TagSchema
	v.Tags = listOf(v.Tags)
	return json.Marshal(written(v))
}

// TagSchemaAddedPayload Payload for frame:tag-schema-added domain event, in
// the vocabulary's stream: no resourceId, and its fan-out is global to the
// KB.
type TagSchemaAddedPayload struct {
	Schema TagSchema `json:"schema"`
}

// TagSchemasProjection The knowledge base's tag schemas: `tagSchemas` of
// definitions/tables/archivist/derived.ml, the sum of the
// `frame:tag-schema-added` events. Written as JSON indented by two spaces.
type TagSchemasProjection struct {
	// TagSchemas Every tag schema added, sorted by `id`. A schema added again
	// under an `id` replaces the one held.
	TagSchemas []TagSchema `json:"tagSchemas"`
}

// MarshalJSON writes v, each list its schema requires that Go holds as nil
// written as the empty list.
func (v TagSchemasProjection) MarshalJSON() ([]byte, error) {
	type written TagSchemasProjection
	v.TagSchemas = listOf(v.TagSchemas)
	return json.Marshal(written(v))
}

// TaggingJobParams What a tagging job takes: passages of the resource are
// marked with categories of one tag schema.
type TaggingJobParams struct {
	Motivation TaggingJobParamsMotivation `json:"motivation"`
	// SchemaId The tag schema to tag by. It is one the knowledge base registers.
	SchemaId string `json:"schemaId"`
	// Categories The categories of that schema to tag with.
	Categories []string `json:"categories"`
	// Language The language the annotations' own text is written in. BCP 47.
	Language *string `json:"language,omitempty"`
	// SourceLanguage The language of the resource being read. BCP 47.
	SourceLanguage *string `json:"sourceLanguage,omitempty"`
}

func (TaggingJobParams) memberOfMarkJobParams() {}
func (TaggingJobParams) told() (string, string) { return "motivation", "tagging" }

// MarshalJSON writes v, each list its schema requires that Go holds as nil
// written as the empty list.
func (v TaggingJobParams) MarshalJSON() ([]byte, error) {
	type written TaggingJobParams
	v.Categories = listOf(v.Categories)
	return json.Marshal(written(v))
}

type TaggingJobParamsMotivation string

// The values of TaggingJobParamsMotivation.
const (
	TaggingJobParamsMotivationTagging TaggingJobParamsMotivation = "tagging"
)

// Valid is whether e is one of TaggingJobParamsMotivation's values.
func (e TaggingJobParamsMotivation) Valid() bool {
	switch e {
	case TaggingJobParamsMotivationTagging:
		return true
	}
	return false
}

// Target Which knowledge base an operation acts on: a local clone's stack, or
// a codespace's. The launcher resolves it as the command line resolves --root
// and --repo, and refuses a choice it would have to guess.
type Target struct {
	// Kind Where the stack runs: on this machine (local), or on a GitHub
	// codespace whose knowledge base is forwarded here (codespace).
	Kind KbPlacement `json:"kind"`
	// Root For a local target: the knowledge base's clone, by path or by the
	// basename of a registered root, as --root takes it. Absent: the local stack
	// the command line chooses with --runtime, standing where the control server
	// was started.
	Root *string `json:"root,omitempty"`
	// Repo For a codespace target: the GitHub repository, as --repo takes it.
	Repo *string `json:"repo,omitempty"`
}

type TextPositionSelector struct {
	Type TextPositionSelectorType `json:"type"`
	// Start Offset into the resource's decoded text, exactly as decoded, in
	// Unicode code points from its start: where the selected text starts.
	Start int `json:"start"`
	// End Offset into the resource's decoded text, exactly as decoded, in
	// Unicode code points from its start: just past where the selected text
	// ends.
	End int `json:"end"`
}

func (TextPositionSelector) memberOfSelector()      {}
func (TextPositionSelector) told() (string, string) { return "type", "TextPositionSelector" }

type TextPositionSelectorType string

// The values of TextPositionSelectorType.
const (
	TextPositionSelectorTypeTextPositionSelector TextPositionSelectorType = "TextPositionSelector"
)

// Valid is whether e is one of TextPositionSelectorType's values.
func (e TextPositionSelectorType) Valid() bool {
	switch e {
	case TextPositionSelectorTypeTextPositionSelector:
		return true
	}
	return false
}

type TextQuoteSelector struct {
	Type   TextQuoteSelectorType `json:"type"`
	Exact  string                `json:"exact"`
	Prefix *string               `json:"prefix,omitempty"`
	Suffix *string               `json:"suffix,omitempty"`
}

func (TextQuoteSelector) memberOfSelector()      {}
func (TextQuoteSelector) told() (string, string) { return "type", "TextQuoteSelector" }

type TextQuoteSelectorType string

// The values of TextQuoteSelectorType.
const (
	TextQuoteSelectorTypeTextQuoteSelector TextQuoteSelectorType = "TextQuoteSelector"
)

// Valid is whether e is one of TextQuoteSelectorType's values.
func (e TextQuoteSelectorType) Valid() bool {
	switch e {
	case TextQuoteSelectorTypeTextQuoteSelector:
		return true
	}
	return false
}

// TextSpan A span of a text: the code points from `start` up to but not
// including `end`, the words they are, and maybe the text just before and
// just after them.
type TextSpan struct {
	// Start The offset the span starts at, in Unicode code points from the
	// text's start.
	Start int `json:"start"`
	// End The offset just past the span, in Unicode code points from the text's
	// start.
	End int `json:"end"`
	// Exact The words quoted.
	Exact string `json:"exact"`
	// Prefix The text just before them.
	Prefix *string `json:"prefix,omitempty"`
	// Suffix The text just after them.
	Suffix *string `json:"suffix,omitempty"`
}

type TextualBody struct {
	Type TextualBodyType `json:"type"`
	// Value The text content (e.g., entity type name)
	Value string `json:"value"`
	// Purpose Why this body is included
	Purpose *BodyPurpose `json:"purpose,omitempty"`
	// Format MIME type (defaults to text/plain)
	Format *string `json:"format,omitempty"`
	// Language BCP 47 language tag
	Language *string `json:"language,omitempty"`
}

func (TextualBody) memberOfAnnotationBody() {}
func (TextualBody) told() (string, string)  { return "type", "TextualBody" }

type TextualBodyType string

// The values of TextualBodyType.
const (
	TextualBodyTypeTextualBody TextualBodyType = "TextualBody"
)

// Valid is whether e is one of TextualBodyType's values.
func (e TextualBodyType) Valid() bool {
	switch e {
	case TextualBodyTypeTextualBody:
		return true
	}
	return false
}

// ToolArgument A value within a tool call's arguments: any JSON, with no
// member, at any depth, under a name a credential goes by.
type ToolArgument any

// ToolArguments A tool call's arguments, by name, as the model gave them, in
// no model API's shape. A member under a name a credential goes by is
// refused, however deep in them it is; a credential under any other name is
// recorded as any argument is.
type ToolArguments map[string]ToolArgument

// ToolCall A model's call of a tool: which tool, and with what.
type ToolCall struct {
	CallId CallId `json:"callId"`
	// Tool The tool's name, as the model was given it.
	Tool      string        `json:"tool"`
	Arguments ToolArguments `json:"arguments"`
}

// ToolCallMade A tool call of a run, with what became of it.
type ToolCallMade struct {
	CallId CallId `json:"callId"`
	// Tool The tool's name, as the model was given it.
	Tool      string        `json:"tool"`
	Arguments ToolArguments `json:"arguments"`
	// Result What became of it. Absent until that is recorded: the call was cut
	// off, or is under way.
	Result *ToolCallResult `json:"result,omitempty"`
}

// ToolCallOutcome What became of a tool call: the tool `returned`, it
// `failed`, or the person `declined` the call, so that it was never made.
type ToolCallOutcome string

// The values of ToolCallOutcome.
const (
	ToolCallOutcomeReturned ToolCallOutcome = "returned"
	ToolCallOutcomeFailed   ToolCallOutcome = "failed"
	ToolCallOutcomeDeclined ToolCallOutcome = "declined"
)

// Valid is whether e is one of ToolCallOutcome's values.
func (e ToolCallOutcome) Valid() bool {
	switch e {
	case ToolCallOutcomeReturned, ToolCallOutcomeFailed, ToolCallOutcomeDeclined:
		return true
	}
	return false
}

// ToolCallResult What became of a tool call, and what the model was told, as
// the conversation's log recorded it.
type ToolCallResult struct {
	Outcome ToolCallOutcome `json:"outcome"`
	// Told What the model was told of it, word for word: the tool's result, its
	// failure, or that the person declined.
	Told string `json:"told"`
	// By Who recorded it: the event's `userId`.
	By Agent `json:"by"`
	// Instrument What they recorded it with, by their own account: the
	// application, or the program that ran the tool. Absent when they said
	// nothing.
	Instrument *[]Instrument `json:"instrument,omitempty"`
	// Returned When it was recorded.
	Returned string `json:"returned"`
}

// ToolCallsMade The tools a model called at once in a run, and what it said
// beside them.
type ToolCallsMade struct {
	// Said What the model said beside its calls, in its own words. Absent when
	// it said nothing.
	Said *string `json:"said,omitempty"`
	// Calls Each call, in the order the model made them.
	Calls []ToolCallMade `json:"calls"`
	// By Who recorded the calls: the event's `userId`.
	By Agent `json:"by"`
	// Instrument What the calls were made with, by their own account. Absent
	// when they said nothing.
	Instrument *[]Instrument `json:"instrument,omitempty"`
	// Called When the calls were recorded, before any was run.
	Called string `json:"called"`
}

// MarshalJSON writes v, each list its schema requires that Go holds as nil
// written as the empty list.
func (v ToolCallsMade) MarshalJSON() ([]byte, error) {
	type written ToolCallsMade
	v.Calls = listOf(v.Calls)
	return json.Marshal(written(v))
}

// ToolReturnedPayload Payload for conversation:tool-returned domain event:
// what became of one tool call, and what the model was told.
type ToolReturnedPayload struct {
	ConversationId ConversationId  `json:"conversationId"`
	RunId          RunId           `json:"runId"`
	CallId         CallId          `json:"callId"`
	Outcome        ToolCallOutcome `json:"outcome"`
	// Told What the model was told of it, word for word: the tool's result, its
	// failure, or that the person declined.
	Told string `json:"told"`
}

// ToolsCalledPayload Payload for conversation:tools-called domain event: a
// model called tools, all at once. It is recorded before any of them is run.
type ToolsCalledPayload struct {
	ConversationId ConversationId `json:"conversationId"`
	RunId          RunId          `json:"runId"`
	// Said What the model said beside its calls, in its own words. Absent when
	// it said nothing.
	Said *string `json:"said,omitempty"`
	// Calls Each call, in the order the model made them.
	Calls []ToolCall `json:"calls"`
}

// MarshalJSON writes v, each list its schema requires that Go holds as nil
// written as the empty list.
func (v ToolsCalledPayload) MarshalJSON() ([]byte, error) {
	type written ToolsCalledPayload
	v.Calls = listOf(v.Calls)
	return json.Marshal(written(v))
}

// TraceCarrier A W3C trace context, as a relayed frame's trace field carries
// it (definitions/tables/bus/registry.ml `trace`) and a held job states it as
// its `trace`: the trace a frame was sent under, so its reader's work is
// recorded in the same trace.
type TraceCarrier struct {
	// Traceparent W3C `traceparent` (`00-<traceId>-<spanId>-<flags>`).
	Traceparent string `json:"traceparent"`
	// Tracestate W3C `tracestate`, when the trace has one.
	Tracestate *string `json:"tracestate,omitempty"`
}

// TurnAddedPayload Payload for yield:turn-added domain event: a message
// joined a conversation.
type TurnAddedPayload struct {
	ConversationId ConversationId `json:"conversationId"`
	TurnId         TurnId         `json:"turnId"`
	// PriorTurnId The turn this one comes after. Absent for a turn that comes
	// after none: the conversation's first, or a second beginning of it.
	PriorTurnId *TurnId `json:"priorTurnId,omitempty"`
	// Message The resource that is the turn's message, and the content it then
	// had.
	Message ResourceAtChecksum `json:"message"`
	// RunId The run of a model that made the message. The turn ends it. Absent
	// when no run did.
	RunId *RunId `json:"runId,omitempty"`
}

// UnitCursor The furthest a single unit got, and what it had counted when it
// got there. A unit left partway is resumed from its cursor rather than
// redone. A finished unit keeps its cursor: `next` at the length of the text,
// `size` the size its last piece was cut at, and its final `found`, `emitted`
// and `errors`, so that an attempt that skips the unit still counts it. A
// cursor never says a unit is finished, wherever it stands: `completedUnits`
// does. A unit is an entity type for a linking job, a category for a tagging
// job, and the job's own motivation for every other — which is why a
// unit-grain checkpoint alone is too coarse: those three have exactly one
// unit, so nothing could be recorded until the whole document was done. MERGE
// IS MONOTONE PER UNIT, not a union. `completedUnits` is a set and converges
// under concurrent snapshots because a set only grows; a cursor converges
// only if a stale snapshot can never move it backward. IT CARRIES THE UNIT'S
// RUNNING TALLIES TOO, and they are required. A resumed unit counts only the
// chunks it actually runs, so without them a retry's terminal record reports
// the remainder of the document as if it were the whole — measured at a
// `found` of 19 where the document yielded 25. The position and the tallies
// are ONE observation of the same committed chunk; splitting them would let a
// resume take the saving and still report a number nobody can trust.
type UnitCursor struct {
	// Next Unicode code points of the text consumed once the last COMMITTED
	// chunk completed — the resume position, and the length of the text for a
	// unit whose last chunk it was. Deliberately the chunk's `next`, never its
	// `at`: the checkpoint must not lead the log, so it records where a chunk
	// that is already durable ended, not where the in-flight one began.
	// Recording `at` would make a resume re-run the chunk it already paid for.
	Next int `json:"next"`
	// Size The token size that last committed chunk was cut at — the calibration
	// the attempt paid for over the chunks before it. A resume seeds from this
	// and then takes ONE adaptive step, as if the last outcome were a failure,
	// which it was: the job died. Seeding alone would re-cut the failing piece
	// identically; opening at the default would discard the calibration.
	Size int `json:"size"`
	// Found Items detection has returned for this unit through the last
	// committed chunk — the numerator a resumed attempt continues from rather
	// than restarting at zero. Counts what was proposed, before dedupe.
	Found int `json:"found"`
	// Emitted Annotations actually committed for this unit through the last
	// committed chunk, after dedupe. With `found` and `errors` it is what the
	// job's terminal result reports, so a resumed unit seeds all three and its
	// record describes the whole document rather than one attempt's share.
	Emitted int `json:"emitted"`
	// Errors Items detection returned for this unit through the last committed
	// chunk that could not be anchored in the text. Carried with the other two
	// tallies so that a resumed job reports the whole document's, and not only
	// its last attempt's.
	Errors int `json:"errors"`
}

// UnscopedChannelName A channel no resource's scope carries, by its name:
// each of definitions/tables/bus/registry.ml's channels that its
// `audience.scoped` does not list, in the registry's order. One is read for
// no resource.
type UnscopedChannelName string

// The values of UnscopedChannelName.
const (
	UnscopedChannelNameYieldCreated                     UnscopedChannelName = "yield:created"
	UnscopedChannelNameYieldCloned                      UnscopedChannelName = "yield:cloned"
	UnscopedChannelNameYieldUpdated                     UnscopedChannelName = "yield:updated"
	UnscopedChannelNameYieldMoved                       UnscopedChannelName = "yield:moved"
	UnscopedChannelNameYieldTurnAdded                   UnscopedChannelName = "yield:turn-added"
	UnscopedChannelNameYieldCreate                      UnscopedChannelName = "yield:create"
	UnscopedChannelNameYieldClonePersist                UnscopedChannelName = "yield:clone-persist"
	UnscopedChannelNameYieldUpdate                      UnscopedChannelName = "yield:update"
	UnscopedChannelNameYieldClone                       UnscopedChannelName = "yield:clone"
	UnscopedChannelNameYieldCloneTokenRequested         UnscopedChannelName = "yield:clone-token-requested"
	UnscopedChannelNameYieldCloneResourceRequested      UnscopedChannelName = "yield:clone-resource-requested"
	UnscopedChannelNameYieldCloneCreate                 UnscopedChannelName = "yield:clone-create"
	UnscopedChannelNameYieldCreateOk                    UnscopedChannelName = "yield:create-ok"
	UnscopedChannelNameYieldCreateFailed                UnscopedChannelName = "yield:create-failed"
	UnscopedChannelNameYieldClonePersistOk              UnscopedChannelName = "yield:clone-persist-ok"
	UnscopedChannelNameYieldClonePersistFailed          UnscopedChannelName = "yield:clone-persist-failed"
	UnscopedChannelNameYieldUpdateOk                    UnscopedChannelName = "yield:update-ok"
	UnscopedChannelNameYieldUpdateFailed                UnscopedChannelName = "yield:update-failed"
	UnscopedChannelNameYieldCloneTokenGenerated         UnscopedChannelName = "yield:clone-token-generated"
	UnscopedChannelNameYieldCloneTokenFailed            UnscopedChannelName = "yield:clone-token-failed"
	UnscopedChannelNameYieldCloneResourceResult         UnscopedChannelName = "yield:clone-resource-result"
	UnscopedChannelNameYieldCloneResourceFailed         UnscopedChannelName = "yield:clone-resource-failed"
	UnscopedChannelNameYieldCloneCreated                UnscopedChannelName = "yield:clone-created"
	UnscopedChannelNameYieldCloneCreateFailed           UnscopedChannelName = "yield:clone-create-failed"
	UnscopedChannelNameYieldAddTurn                     UnscopedChannelName = "yield:add-turn"
	UnscopedChannelNameYieldAddTurnOk                   UnscopedChannelName = "yield:add-turn-ok"
	UnscopedChannelNameYieldAddTurnFailed               UnscopedChannelName = "yield:add-turn-failed"
	UnscopedChannelNameMarkConversationNamed            UnscopedChannelName = "mark:conversation-named"
	UnscopedChannelNameMarkCreateRequest                UnscopedChannelName = "mark:create-request"
	UnscopedChannelNameMarkDelete                       UnscopedChannelName = "mark:delete"
	UnscopedChannelNameMarkUpdateBody                   UnscopedChannelName = "mark:update-body"
	UnscopedChannelNameMarkArchive                      UnscopedChannelName = "mark:archive"
	UnscopedChannelNameMarkUnarchive                    UnscopedChannelName = "mark:unarchive"
	UnscopedChannelNameMarkUpdateEntityTypes            UnscopedChannelName = "mark:update-entity-types"
	UnscopedChannelNameMarkCreateOk                     UnscopedChannelName = "mark:create-ok"
	UnscopedChannelNameMarkCreateFailed                 UnscopedChannelName = "mark:create-failed"
	UnscopedChannelNameMarkCommit                       UnscopedChannelName = "mark:commit"
	UnscopedChannelNameMarkCommitOk                     UnscopedChannelName = "mark:commit-ok"
	UnscopedChannelNameMarkCommitFailed                 UnscopedChannelName = "mark:commit-failed"
	UnscopedChannelNameMarkDeleteOk                     UnscopedChannelName = "mark:delete-ok"
	UnscopedChannelNameMarkDeleteFailed                 UnscopedChannelName = "mark:delete-failed"
	UnscopedChannelNameMarkArchiveOk                    UnscopedChannelName = "mark:archive-ok"
	UnscopedChannelNameMarkArchiveFailed                UnscopedChannelName = "mark:archive-failed"
	UnscopedChannelNameMarkUnarchiveOk                  UnscopedChannelName = "mark:unarchive-ok"
	UnscopedChannelNameMarkUnarchiveFailed              UnscopedChannelName = "mark:unarchive-failed"
	UnscopedChannelNameMarkUpdateEntityTypesOk          UnscopedChannelName = "mark:update-entity-types-ok"
	UnscopedChannelNameMarkUpdateEntityTypesFailed      UnscopedChannelName = "mark:update-entity-types-failed"
	UnscopedChannelNameMarkNameConversation             UnscopedChannelName = "mark:name-conversation"
	UnscopedChannelNameMarkNameConversationOk           UnscopedChannelName = "mark:name-conversation-ok"
	UnscopedChannelNameMarkNameConversationFailed       UnscopedChannelName = "mark:name-conversation-failed"
	UnscopedChannelNameMarkBodyUpdateFailed             UnscopedChannelName = "mark:body-update-failed"
	UnscopedChannelNameMarkRequested                    UnscopedChannelName = "mark:requested"
	UnscopedChannelNameMarkSubmit                       UnscopedChannelName = "mark:submit"
	UnscopedChannelNameMarkCreateError                  UnscopedChannelName = "mark:create-error"
	UnscopedChannelNameMarkDeleteError                  UnscopedChannelName = "mark:delete-error"
	UnscopedChannelNameBindBodyError                    UnscopedChannelName = "bind:body-error"
	UnscopedChannelNameFrameEntityTypeAdded             UnscopedChannelName = "frame:entity-type-added"
	UnscopedChannelNameFrameTagSchemaAdded              UnscopedChannelName = "frame:tag-schema-added"
	UnscopedChannelNameFrameAddEntityType               UnscopedChannelName = "frame:add-entity-type"
	UnscopedChannelNameFrameAddTagSchema                UnscopedChannelName = "frame:add-tag-schema"
	UnscopedChannelNameFrameEntityTypeAddOk             UnscopedChannelName = "frame:entity-type-add-ok"
	UnscopedChannelNameFrameEntityTypeAddFailed         UnscopedChannelName = "frame:entity-type-add-failed"
	UnscopedChannelNameFrameTagSchemaAddOk              UnscopedChannelName = "frame:tag-schema-add-ok"
	UnscopedChannelNameFrameTagSchemaAddFailed          UnscopedChannelName = "frame:tag-schema-add-failed"
	UnscopedChannelNamePrincipalProfiled                UnscopedChannelName = "principal:profiled"
	UnscopedChannelNamePrincipalProfile                 UnscopedChannelName = "principal:profile"
	UnscopedChannelNameBindInitiate                     UnscopedChannelName = "bind:initiate"
	UnscopedChannelNameBindUpdateBody                   UnscopedChannelName = "bind:update-body"
	UnscopedChannelNameBindBodyUpdated                  UnscopedChannelName = "bind:body-updated"
	UnscopedChannelNameBindBodyUpdateFailed             UnscopedChannelName = "bind:body-update-failed"
	UnscopedChannelNameMatchSearchRequested             UnscopedChannelName = "match:search-requested"
	UnscopedChannelNameMatchSearchResults               UnscopedChannelName = "match:search-results"
	UnscopedChannelNameMatchSearchFailed                UnscopedChannelName = "match:search-failed"
	UnscopedChannelNameMatchResourcesRequested          UnscopedChannelName = "match:resources-requested"
	UnscopedChannelNameMatchResourcesResult             UnscopedChannelName = "match:resources-result"
	UnscopedChannelNameMatchResourcesFailed             UnscopedChannelName = "match:resources-failed"
	UnscopedChannelNameMatchLimitsRequested             UnscopedChannelName = "match:limits-requested"
	UnscopedChannelNameMatchLimitsResult                UnscopedChannelName = "match:limits-result"
	UnscopedChannelNameMatchLimitsFailed                UnscopedChannelName = "match:limits-failed"
	UnscopedChannelNameGatherRequested                  UnscopedChannelName = "gather:requested"
	UnscopedChannelNameGatherComplete                   UnscopedChannelName = "gather:complete"
	UnscopedChannelNameGatherFailed                     UnscopedChannelName = "gather:failed"
	UnscopedChannelNameGatherResourceRequested          UnscopedChannelName = "gather:resource-requested"
	UnscopedChannelNameGatherResourceComplete           UnscopedChannelName = "gather:resource-complete"
	UnscopedChannelNameGatherResourceFailed             UnscopedChannelName = "gather:resource-failed"
	UnscopedChannelNameGatherSummaryRequested           UnscopedChannelName = "gather:summary-requested"
	UnscopedChannelNameGatherSummaryResult              UnscopedChannelName = "gather:summary-result"
	UnscopedChannelNameGatherSummaryFailed              UnscopedChannelName = "gather:summary-failed"
	UnscopedChannelNameGatherReferencedByRequested      UnscopedChannelName = "gather:referenced-by-requested"
	UnscopedChannelNameGatherReferencedByResult         UnscopedChannelName = "gather:referenced-by-result"
	UnscopedChannelNameGatherReferencedByFailed         UnscopedChannelName = "gather:referenced-by-failed"
	UnscopedChannelNameGatherLimitsRequested            UnscopedChannelName = "gather:limits-requested"
	UnscopedChannelNameGatherLimitsResult               UnscopedChannelName = "gather:limits-result"
	UnscopedChannelNameGatherLimitsFailed               UnscopedChannelName = "gather:limits-failed"
	UnscopedChannelNameBrowseResourceRequested          UnscopedChannelName = "browse:resource-requested"
	UnscopedChannelNameBrowseResourceResult             UnscopedChannelName = "browse:resource-result"
	UnscopedChannelNameBrowseResourceFailed             UnscopedChannelName = "browse:resource-failed"
	UnscopedChannelNameBrowseResourcesRequested         UnscopedChannelName = "browse:resources-requested"
	UnscopedChannelNameBrowseResourcesResult            UnscopedChannelName = "browse:resources-result"
	UnscopedChannelNameBrowseResourcesFailed            UnscopedChannelName = "browse:resources-failed"
	UnscopedChannelNameBrowseAnnotationRequested        UnscopedChannelName = "browse:annotation-requested"
	UnscopedChannelNameBrowseAnnotationResult           UnscopedChannelName = "browse:annotation-result"
	UnscopedChannelNameBrowseAnnotationFailed           UnscopedChannelName = "browse:annotation-failed"
	UnscopedChannelNameBrowseEventsRequested            UnscopedChannelName = "browse:events-requested"
	UnscopedChannelNameBrowseEventsResult               UnscopedChannelName = "browse:events-result"
	UnscopedChannelNameBrowseEventsFailed               UnscopedChannelName = "browse:events-failed"
	UnscopedChannelNameBrowseAnnotationHistoryRequested UnscopedChannelName = "browse:annotation-history-requested"
	UnscopedChannelNameBrowseAnnotationHistoryResult    UnscopedChannelName = "browse:annotation-history-result"
	UnscopedChannelNameBrowseAnnotationHistoryFailed    UnscopedChannelName = "browse:annotation-history-failed"
	UnscopedChannelNameBrowseEntityTypesRequested       UnscopedChannelName = "browse:entity-types-requested"
	UnscopedChannelNameBrowseEntityTypesResult          UnscopedChannelName = "browse:entity-types-result"
	UnscopedChannelNameBrowseEntityTypesFailed          UnscopedChannelName = "browse:entity-types-failed"
	UnscopedChannelNameBrowseTagSchemasRequested        UnscopedChannelName = "browse:tag-schemas-requested"
	UnscopedChannelNameBrowseTagSchemasResult           UnscopedChannelName = "browse:tag-schemas-result"
	UnscopedChannelNameBrowseTagSchemasFailed           UnscopedChannelName = "browse:tag-schemas-failed"
	UnscopedChannelNameBrowseEnginesRequested           UnscopedChannelName = "browse:engines-requested"
	UnscopedChannelNameBrowseEnginesResult              UnscopedChannelName = "browse:engines-result"
	UnscopedChannelNameBrowseEnginesFailed              UnscopedChannelName = "browse:engines-failed"
	UnscopedChannelNameBrowseProfilesRequested          UnscopedChannelName = "browse:profiles-requested"
	UnscopedChannelNameBrowseProfilesResult             UnscopedChannelName = "browse:profiles-result"
	UnscopedChannelNameBrowseProfilesFailed             UnscopedChannelName = "browse:profiles-failed"
	UnscopedChannelNameBrowseKbRequested                UnscopedChannelName = "browse:kb-requested"
	UnscopedChannelNameBrowseKbResult                   UnscopedChannelName = "browse:kb-result"
	UnscopedChannelNameBrowseKbFailed                   UnscopedChannelName = "browse:kb-failed"
	UnscopedChannelNameBrowseDirectoryRequested         UnscopedChannelName = "browse:directory-requested"
	UnscopedChannelNameBrowseDirectoryResult            UnscopedChannelName = "browse:directory-result"
	UnscopedChannelNameBrowseDirectoryFailed            UnscopedChannelName = "browse:directory-failed"
	UnscopedChannelNameBrowseConversationsRequested     UnscopedChannelName = "browse:conversations-requested"
	UnscopedChannelNameBrowseConversationsResult        UnscopedChannelName = "browse:conversations-result"
	UnscopedChannelNameBrowseConversationsFailed        UnscopedChannelName = "browse:conversations-failed"
	UnscopedChannelNameBrowseClick                      UnscopedChannelName = "browse:click"
	UnscopedChannelNameBrowseResourceOpen               UnscopedChannelName = "browse:resource-open"
	UnscopedChannelNameBrowseResourceViewed             UnscopedChannelName = "browse:resource-viewed"
	UnscopedChannelNameBrowseEntityTypeClicked          UnscopedChannelName = "browse:entity-type-clicked"
	UnscopedChannelNamePanelToggle                      UnscopedChannelName = "panel:toggle"
	UnscopedChannelNamePanelOpen                        UnscopedChannelName = "panel:open"
	UnscopedChannelNamePanelClose                       UnscopedChannelName = "panel:close"
	UnscopedChannelNameShellSidebarToggle               UnscopedChannelName = "shell:sidebar-toggle"
	UnscopedChannelNameTabsClose                        UnscopedChannelName = "tabs:close"
	UnscopedChannelNameTabsReorder                      UnscopedChannelName = "tabs:reorder"
	UnscopedChannelNameNavLinkClicked                   UnscopedChannelName = "nav:link-clicked"
	UnscopedChannelNameNavPush                          UnscopedChannelName = "nav:push"
	UnscopedChannelNameNavExternal                      UnscopedChannelName = "nav:external"
	UnscopedChannelNameBeckonHover                      UnscopedChannelName = "beckon:hover"
	UnscopedChannelNameBeckonFocus                      UnscopedChannelName = "beckon:focus"
	UnscopedChannelNameBeckonSparkle                    UnscopedChannelName = "beckon:sparkle"
	UnscopedChannelNameJobAppend                        UnscopedChannelName = "job:append"
	UnscopedChannelNameJobAppendOk                      UnscopedChannelName = "job:append-ok"
	UnscopedChannelNameJobAppendFailed                  UnscopedChannelName = "job:append-failed"
	UnscopedChannelNameJobReportProgress                UnscopedChannelName = "job:report-progress"
	UnscopedChannelNameJobCheckpoint                    UnscopedChannelName = "job:checkpoint"
	UnscopedChannelNameJobAnnounce                      UnscopedChannelName = "job:announce"
	UnscopedChannelNameJobStatusRequested               UnscopedChannelName = "job:status-requested"
	UnscopedChannelNameJobListRequested                 UnscopedChannelName = "job:list-requested"
	UnscopedChannelNameJobCreate                        UnscopedChannelName = "job:create"
	UnscopedChannelNameJobAsk                           UnscopedChannelName = "job:ask"
	UnscopedChannelNameJobTake                          UnscopedChannelName = "job:take"
	UnscopedChannelNameJobClaim                         UnscopedChannelName = "job:claim"
	UnscopedChannelNameJobSettle                        UnscopedChannelName = "job:settle"
	UnscopedChannelNameJobCancelRequested               UnscopedChannelName = "job:cancel-requested"
	UnscopedChannelNameJobRegisterWorkers               UnscopedChannelName = "job:register-workers"
	UnscopedChannelNameJobWorkersRequested              UnscopedChannelName = "job:workers-requested"
	UnscopedChannelNameJobStatusResult                  UnscopedChannelName = "job:status-result"
	UnscopedChannelNameJobStatusFailed                  UnscopedChannelName = "job:status-failed"
	UnscopedChannelNameJobListResult                    UnscopedChannelName = "job:list-result"
	UnscopedChannelNameJobListFailed                    UnscopedChannelName = "job:list-failed"
	UnscopedChannelNameJobCreated                       UnscopedChannelName = "job:created"
	UnscopedChannelNameJobCreateFailed                  UnscopedChannelName = "job:create-failed"
	UnscopedChannelNameJobAskOk                         UnscopedChannelName = "job:ask-ok"
	UnscopedChannelNameJobAskFailed                     UnscopedChannelName = "job:ask-failed"
	UnscopedChannelNameJobTakeOk                        UnscopedChannelName = "job:take-ok"
	UnscopedChannelNameJobTakeFailed                    UnscopedChannelName = "job:take-failed"
	UnscopedChannelNameJobClaimed                       UnscopedChannelName = "job:claimed"
	UnscopedChannelNameJobClaimFailed                   UnscopedChannelName = "job:claim-failed"
	UnscopedChannelNameJobSettleOk                      UnscopedChannelName = "job:settle-ok"
	UnscopedChannelNameJobSettleFailed                  UnscopedChannelName = "job:settle-failed"
	UnscopedChannelNameJobCancelOk                      UnscopedChannelName = "job:cancel-ok"
	UnscopedChannelNameJobCancelFailed                  UnscopedChannelName = "job:cancel-failed"
	UnscopedChannelNameJobRegisterWorkersOk             UnscopedChannelName = "job:register-workers-ok"
	UnscopedChannelNameJobRegisterWorkersFailed         UnscopedChannelName = "job:register-workers-failed"
	UnscopedChannelNameJobWorkersResult                 UnscopedChannelName = "job:workers-result"
	UnscopedChannelNameJobWorkersFailed                 UnscopedChannelName = "job:workers-failed"
	UnscopedChannelNameConversationRunStarted           UnscopedChannelName = "conversation:run-started"
	UnscopedChannelNameConversationToolsCalled          UnscopedChannelName = "conversation:tools-called"
	UnscopedChannelNameConversationToolReturned         UnscopedChannelName = "conversation:tool-returned"
	UnscopedChannelNameConversationRunEnded             UnscopedChannelName = "conversation:run-ended"
	UnscopedChannelNameConversationStartRun             UnscopedChannelName = "conversation:start-run"
	UnscopedChannelNameConversationStartRunOk           UnscopedChannelName = "conversation:start-run-ok"
	UnscopedChannelNameConversationStartRunFailed       UnscopedChannelName = "conversation:start-run-failed"
	UnscopedChannelNameConversationCallTools            UnscopedChannelName = "conversation:call-tools"
	UnscopedChannelNameConversationCallToolsOk          UnscopedChannelName = "conversation:call-tools-ok"
	UnscopedChannelNameConversationCallToolsFailed      UnscopedChannelName = "conversation:call-tools-failed"
	UnscopedChannelNameConversationReturnTool           UnscopedChannelName = "conversation:return-tool"
	UnscopedChannelNameConversationReturnToolOk         UnscopedChannelName = "conversation:return-tool-ok"
	UnscopedChannelNameConversationReturnToolFailed     UnscopedChannelName = "conversation:return-tool-failed"
	UnscopedChannelNameConversationEndRun               UnscopedChannelName = "conversation:end-run"
	UnscopedChannelNameConversationEndRunOk             UnscopedChannelName = "conversation:end-run-ok"
	UnscopedChannelNameConversationEndRunFailed         UnscopedChannelName = "conversation:end-run-failed"
	UnscopedChannelNameWeaveApplied                     UnscopedChannelName = "weave:applied"
	UnscopedChannelNameSmeltSettled                     UnscopedChannelName = "smelt:settled"
	UnscopedChannelNameWeaveRebuild                     UnscopedChannelName = "weave:rebuild"
	UnscopedChannelNameWeaveRebuildOk                   UnscopedChannelName = "weave:rebuild-ok"
	UnscopedChannelNameWeaveRebuildFailed               UnscopedChannelName = "weave:rebuild-failed"
	UnscopedChannelNameSettingsThemeChanged             UnscopedChannelName = "settings:theme-changed"
	UnscopedChannelNameSettingsLineNumbersToggled       UnscopedChannelName = "settings:line-numbers-toggled"
	UnscopedChannelNameSettingsLocaleChanged            UnscopedChannelName = "settings:locale-changed"
	UnscopedChannelNameSettingsHoverDelayChanged        UnscopedChannelName = "settings:hover-delay-changed"
	UnscopedChannelNameBusResumeGap                     UnscopedChannelName = "bus:resume-gap"
	UnscopedChannelNameSessionJoined                    UnscopedChannelName = "session:joined"
	UnscopedChannelNameSessionLeft                      UnscopedChannelName = "session:left"
)

// Valid is whether e is one of UnscopedChannelName's values.
func (e UnscopedChannelName) Valid() bool {
	switch e {
	case UnscopedChannelNameYieldCreated, UnscopedChannelNameYieldCloned, UnscopedChannelNameYieldUpdated, UnscopedChannelNameYieldMoved, UnscopedChannelNameYieldTurnAdded, UnscopedChannelNameYieldCreate, UnscopedChannelNameYieldClonePersist, UnscopedChannelNameYieldUpdate, UnscopedChannelNameYieldClone, UnscopedChannelNameYieldCloneTokenRequested, UnscopedChannelNameYieldCloneResourceRequested, UnscopedChannelNameYieldCloneCreate, UnscopedChannelNameYieldCreateOk, UnscopedChannelNameYieldCreateFailed, UnscopedChannelNameYieldClonePersistOk, UnscopedChannelNameYieldClonePersistFailed, UnscopedChannelNameYieldUpdateOk, UnscopedChannelNameYieldUpdateFailed, UnscopedChannelNameYieldCloneTokenGenerated, UnscopedChannelNameYieldCloneTokenFailed, UnscopedChannelNameYieldCloneResourceResult, UnscopedChannelNameYieldCloneResourceFailed, UnscopedChannelNameYieldCloneCreated, UnscopedChannelNameYieldCloneCreateFailed, UnscopedChannelNameYieldAddTurn, UnscopedChannelNameYieldAddTurnOk, UnscopedChannelNameYieldAddTurnFailed, UnscopedChannelNameMarkConversationNamed, UnscopedChannelNameMarkCreateRequest, UnscopedChannelNameMarkDelete, UnscopedChannelNameMarkUpdateBody, UnscopedChannelNameMarkArchive, UnscopedChannelNameMarkUnarchive, UnscopedChannelNameMarkUpdateEntityTypes, UnscopedChannelNameMarkCreateOk, UnscopedChannelNameMarkCreateFailed, UnscopedChannelNameMarkCommit, UnscopedChannelNameMarkCommitOk, UnscopedChannelNameMarkCommitFailed, UnscopedChannelNameMarkDeleteOk, UnscopedChannelNameMarkDeleteFailed, UnscopedChannelNameMarkArchiveOk, UnscopedChannelNameMarkArchiveFailed, UnscopedChannelNameMarkUnarchiveOk, UnscopedChannelNameMarkUnarchiveFailed, UnscopedChannelNameMarkUpdateEntityTypesOk, UnscopedChannelNameMarkUpdateEntityTypesFailed, UnscopedChannelNameMarkNameConversation, UnscopedChannelNameMarkNameConversationOk, UnscopedChannelNameMarkNameConversationFailed, UnscopedChannelNameMarkBodyUpdateFailed, UnscopedChannelNameMarkRequested, UnscopedChannelNameMarkSubmit, UnscopedChannelNameMarkCreateError, UnscopedChannelNameMarkDeleteError, UnscopedChannelNameBindBodyError, UnscopedChannelNameFrameEntityTypeAdded, UnscopedChannelNameFrameTagSchemaAdded, UnscopedChannelNameFrameAddEntityType, UnscopedChannelNameFrameAddTagSchema, UnscopedChannelNameFrameEntityTypeAddOk, UnscopedChannelNameFrameEntityTypeAddFailed, UnscopedChannelNameFrameTagSchemaAddOk, UnscopedChannelNameFrameTagSchemaAddFailed, UnscopedChannelNamePrincipalProfiled, UnscopedChannelNamePrincipalProfile, UnscopedChannelNameBindInitiate, UnscopedChannelNameBindUpdateBody, UnscopedChannelNameBindBodyUpdated, UnscopedChannelNameBindBodyUpdateFailed, UnscopedChannelNameMatchSearchRequested, UnscopedChannelNameMatchSearchResults, UnscopedChannelNameMatchSearchFailed, UnscopedChannelNameMatchResourcesRequested, UnscopedChannelNameMatchResourcesResult, UnscopedChannelNameMatchResourcesFailed, UnscopedChannelNameMatchLimitsRequested, UnscopedChannelNameMatchLimitsResult, UnscopedChannelNameMatchLimitsFailed, UnscopedChannelNameGatherRequested, UnscopedChannelNameGatherComplete, UnscopedChannelNameGatherFailed, UnscopedChannelNameGatherResourceRequested, UnscopedChannelNameGatherResourceComplete, UnscopedChannelNameGatherResourceFailed, UnscopedChannelNameGatherSummaryRequested, UnscopedChannelNameGatherSummaryResult, UnscopedChannelNameGatherSummaryFailed, UnscopedChannelNameGatherReferencedByRequested, UnscopedChannelNameGatherReferencedByResult, UnscopedChannelNameGatherReferencedByFailed, UnscopedChannelNameGatherLimitsRequested, UnscopedChannelNameGatherLimitsResult, UnscopedChannelNameGatherLimitsFailed, UnscopedChannelNameBrowseResourceRequested, UnscopedChannelNameBrowseResourceResult, UnscopedChannelNameBrowseResourceFailed, UnscopedChannelNameBrowseResourcesRequested, UnscopedChannelNameBrowseResourcesResult, UnscopedChannelNameBrowseResourcesFailed, UnscopedChannelNameBrowseAnnotationRequested, UnscopedChannelNameBrowseAnnotationResult, UnscopedChannelNameBrowseAnnotationFailed, UnscopedChannelNameBrowseEventsRequested, UnscopedChannelNameBrowseEventsResult, UnscopedChannelNameBrowseEventsFailed, UnscopedChannelNameBrowseAnnotationHistoryRequested, UnscopedChannelNameBrowseAnnotationHistoryResult, UnscopedChannelNameBrowseAnnotationHistoryFailed, UnscopedChannelNameBrowseEntityTypesRequested, UnscopedChannelNameBrowseEntityTypesResult, UnscopedChannelNameBrowseEntityTypesFailed, UnscopedChannelNameBrowseTagSchemasRequested, UnscopedChannelNameBrowseTagSchemasResult, UnscopedChannelNameBrowseTagSchemasFailed, UnscopedChannelNameBrowseEnginesRequested, UnscopedChannelNameBrowseEnginesResult, UnscopedChannelNameBrowseEnginesFailed, UnscopedChannelNameBrowseProfilesRequested, UnscopedChannelNameBrowseProfilesResult, UnscopedChannelNameBrowseProfilesFailed, UnscopedChannelNameBrowseKbRequested, UnscopedChannelNameBrowseKbResult, UnscopedChannelNameBrowseKbFailed, UnscopedChannelNameBrowseDirectoryRequested, UnscopedChannelNameBrowseDirectoryResult, UnscopedChannelNameBrowseDirectoryFailed, UnscopedChannelNameBrowseConversationsRequested, UnscopedChannelNameBrowseConversationsResult, UnscopedChannelNameBrowseConversationsFailed, UnscopedChannelNameBrowseClick, UnscopedChannelNameBrowseResourceOpen, UnscopedChannelNameBrowseResourceViewed, UnscopedChannelNameBrowseEntityTypeClicked, UnscopedChannelNamePanelToggle, UnscopedChannelNamePanelOpen, UnscopedChannelNamePanelClose, UnscopedChannelNameShellSidebarToggle, UnscopedChannelNameTabsClose, UnscopedChannelNameTabsReorder, UnscopedChannelNameNavLinkClicked, UnscopedChannelNameNavPush, UnscopedChannelNameNavExternal, UnscopedChannelNameBeckonHover, UnscopedChannelNameBeckonFocus, UnscopedChannelNameBeckonSparkle, UnscopedChannelNameJobAppend, UnscopedChannelNameJobAppendOk, UnscopedChannelNameJobAppendFailed, UnscopedChannelNameJobReportProgress, UnscopedChannelNameJobCheckpoint, UnscopedChannelNameJobAnnounce, UnscopedChannelNameJobStatusRequested, UnscopedChannelNameJobListRequested, UnscopedChannelNameJobCreate, UnscopedChannelNameJobAsk, UnscopedChannelNameJobTake, UnscopedChannelNameJobClaim, UnscopedChannelNameJobSettle, UnscopedChannelNameJobCancelRequested, UnscopedChannelNameJobRegisterWorkers, UnscopedChannelNameJobWorkersRequested, UnscopedChannelNameJobStatusResult, UnscopedChannelNameJobStatusFailed, UnscopedChannelNameJobListResult, UnscopedChannelNameJobListFailed, UnscopedChannelNameJobCreated, UnscopedChannelNameJobCreateFailed, UnscopedChannelNameJobAskOk, UnscopedChannelNameJobAskFailed, UnscopedChannelNameJobTakeOk, UnscopedChannelNameJobTakeFailed, UnscopedChannelNameJobClaimed, UnscopedChannelNameJobClaimFailed, UnscopedChannelNameJobSettleOk, UnscopedChannelNameJobSettleFailed, UnscopedChannelNameJobCancelOk, UnscopedChannelNameJobCancelFailed, UnscopedChannelNameJobRegisterWorkersOk, UnscopedChannelNameJobRegisterWorkersFailed, UnscopedChannelNameJobWorkersResult, UnscopedChannelNameJobWorkersFailed, UnscopedChannelNameConversationRunStarted, UnscopedChannelNameConversationToolsCalled, UnscopedChannelNameConversationToolReturned, UnscopedChannelNameConversationRunEnded, UnscopedChannelNameConversationStartRun, UnscopedChannelNameConversationStartRunOk, UnscopedChannelNameConversationStartRunFailed, UnscopedChannelNameConversationCallTools, UnscopedChannelNameConversationCallToolsOk, UnscopedChannelNameConversationCallToolsFailed, UnscopedChannelNameConversationReturnTool, UnscopedChannelNameConversationReturnToolOk, UnscopedChannelNameConversationReturnToolFailed, UnscopedChannelNameConversationEndRun, UnscopedChannelNameConversationEndRunOk, UnscopedChannelNameConversationEndRunFailed, UnscopedChannelNameWeaveApplied, UnscopedChannelNameSmeltSettled, UnscopedChannelNameWeaveRebuild, UnscopedChannelNameWeaveRebuildOk, UnscopedChannelNameWeaveRebuildFailed, UnscopedChannelNameSettingsThemeChanged, UnscopedChannelNameSettingsLineNumbersToggled, UnscopedChannelNameSettingsLocaleChanged, UnscopedChannelNameSettingsHoverDelayChanged, UnscopedChannelNameBusResumeGap, UnscopedChannelNameSessionJoined, UnscopedChannelNameSessionLeft:
		return true
	}
	return false
}

type UpdateAnnotationBodyRequest struct {
	// ResourceId Resource ID containing the annotation (required for O(1) Layer
	// 3 lookup)
	ResourceId ResourceId `json:"resourceId"`
	// Operations Array of body modification operations to apply
	Operations []BodyOperation `json:"operations"`
}

// MarshalJSON writes v, each list its schema requires that Go holds as nil
// written as the empty list.
func (v UpdateAnnotationBodyRequest) MarshalJSON() ([]byte, error) {
	type written UpdateAnnotationBodyRequest
	v.Operations = listOf(v.Operations)
	return json.Marshal(written(v))
}

// UploadProgress What an upload reports as it goes, told apart by `phase`:
// that it began, with its size when its ByteSource states one, then the bytes
// sent so far, then the resource they are of. An upload of several files
// reports them as one: its size is all of theirs, stated when every
// ByteSource states its own. An upload with a source that states no length
// reports none: a size it made up would be a size the caller could not tell
// from a true one.
type UploadProgress struct {
	union[UploadProgressMember]
}

// UploadProgressMember is a member of UploadProgress: UploadProgressStarted,
// UploadProgressProgress, UploadProgressFinished.
type UploadProgressMember interface {
	memberOfUploadProgress()
}

// Discriminator is the `phase` this value states.
func (u UploadProgress) Discriminator() (string, error) { return u.stated("phase") }

// Member is the member this value is: the one whose schema admits it.
func (u UploadProgress) Member() (any, error) {
	return u.member("UploadProgress", uploadProgressMembers)
}

// uploadProgressMembers is what each member of UploadProgress admits, and how
// a value of it is read.
var uploadProgressMembers = []unionMember{
	{"UploadProgressStarted", readAs[UploadProgressStarted], []signature{{kind: objectKind, required: []string{"phase"}, allowed: []string{"phase", "totalBytes"}, fixed: []fixedValues{{"phase", []any{"started"}}}}}},
	{"UploadProgressProgress", readAs[UploadProgressProgress], []signature{{kind: objectKind, required: []string{"phase", "bytesUploaded"}, allowed: []string{"phase", "bytesUploaded", "totalBytes"}, fixed: []fixedValues{{"phase", []any{"progress"}}}}}},
	{"UploadProgressFinished", readAs[UploadProgressFinished], []signature{{kind: objectKind, required: []string{"phase", "resourceId"}, allowed: []string{"phase", "resourceId"}, fixed: []fixedValues{{"phase", []any{"finished"}}}}}},
}

// UploadProgressFinished The upload ended: the resource it made, or added a
// representation to.
type UploadProgressFinished struct {
	Phase      UploadProgressFinishedPhase `json:"phase"`
	ResourceId ResourceId                  `json:"resourceId"`
}

func (UploadProgressFinished) memberOfUploadProgress() {}
func (UploadProgressFinished) told() (string, string)  { return "phase", "finished" }

type UploadProgressFinishedPhase string

// The values of UploadProgressFinishedPhase.
const (
	UploadProgressFinishedPhaseFinished UploadProgressFinishedPhase = "finished"
)

// Valid is whether e is one of UploadProgressFinishedPhase's values.
func (e UploadProgressFinishedPhase) Valid() bool {
	switch e {
	case UploadProgressFinishedPhaseFinished:
		return true
	}
	return false
}

// UploadProgressProgress Bytes were sent.
type UploadProgressProgress struct {
	Phase UploadProgressProgressPhase `json:"phase"`
	// BytesUploaded How many bytes are sent so far.
	BytesUploaded int `json:"bytesUploaded"`
	// TotalBytes How many bytes the upload is: the length of its ByteSource, or
	// of all of them together. Absent when one states none.
	TotalBytes *int `json:"totalBytes,omitempty"`
}

func (UploadProgressProgress) memberOfUploadProgress() {}
func (UploadProgressProgress) told() (string, string)  { return "phase", "progress" }

type UploadProgressProgressPhase string

// The values of UploadProgressProgressPhase.
const (
	UploadProgressProgressPhaseProgress UploadProgressProgressPhase = "progress"
)

// Valid is whether e is one of UploadProgressProgressPhase's values.
func (e UploadProgressProgressPhase) Valid() bool {
	switch e {
	case UploadProgressProgressPhaseProgress:
		return true
	}
	return false
}

// UploadProgressStarted The upload began.
type UploadProgressStarted struct {
	Phase UploadProgressStartedPhase `json:"phase"`
	// TotalBytes How many bytes the upload is: the length of its ByteSource, or
	// of all of them together. Absent when one states none.
	TotalBytes *int `json:"totalBytes,omitempty"`
}

func (UploadProgressStarted) memberOfUploadProgress() {}
func (UploadProgressStarted) told() (string, string)  { return "phase", "started" }

type UploadProgressStartedPhase string

// The values of UploadProgressStartedPhase.
const (
	UploadProgressStartedPhaseStarted UploadProgressStartedPhase = "started"
)

// Valid is whether e is one of UploadProgressStartedPhase's values.
func (e UploadProgressStartedPhase) Valid() bool {
	switch e {
	case UploadProgressStartedPhaseStarted:
		return true
	}
	return false
}

// UserAction A sign-in waits for a person: open the verification page and
// enter the code. The code is sent here and nowhere else — in no progress
// line, no log record and no diagnostic.
type UserAction struct {
	RequestId RequestId `json:"requestId"`
	// VerificationUri The page where the person enters the code.
	VerificationUri string `json:"verificationUri"`
	// VerificationUriComplete The page with the code already in it, when the
	// issuer offers one.
	VerificationUriComplete *string `json:"verificationUriComplete,omitempty"`
	// UserCode The code the person enters.
	UserCode string `json:"userCode"`
	// ExpiresInSeconds How long the code is good for, from when it was issued.
	ExpiresInSeconds int `json:"expiresInSeconds"`
}

// UserResponse The authenticated principal, as this knowledge base names it.
// The `did` is the identity: it is what the bus stamps on every event, what
// resource creation is attributed to, and what a client must compare against
// to recognise its own work in the data. It is the only identifier: a row id
// would appear nowhere else in the system and correlate with nothing. The
// remaining fields exist to be displayed, and all of them come from the
// token's own claims.
type UserResponse struct {
	// Did The authenticated principal's DID: `did:web:<domain>:agents:<subject>`
	// for an agent, whose token's `kind` claim is `agent`, and
	// `did:web:<domain>:users:<subject>` for a person, where the subject is the
	// issuer claim the knowledge base names its principals by
	// (`identity.subjectClaim`).
	Did UserId `json:"did"`
	// Email The address the token carries, when it carries one: an agent's
	// account need not have one.
	Email *string `json:"email"`
	Name  *string `json:"name"`
	Image *string `json:"image"`
	// Domain The knowledge base's domain: the authority the principal is named
	// under.
	Domain string `json:"domain"`
}

// VectorStore The vector store the launcher runs for the knowledge bases on a
// machine, each knowledge base's index in collections of its own. It belongs
// to no knowledge base, so its document is kept in the launcher's state home,
// in `stack/vectors.yaml`, not in a knowledge base's repository. A knowledge
// base keeps its index in it by naming `shared` at `spec.vectors`.
type VectorStore struct {
	ApiVersion StackApiVersion `json:"apiVersion"`
	Kind       VectorStoreKind `json:"kind"`
	Metadata   Metadata        `json:"metadata"`
	// Spec The vector store, and where it is published.
	Spec VectorStoreSpec `json:"spec"`
}

type VectorStoreKind string

// The values of VectorStoreKind.
const (
	VectorStoreKindVectorStore VectorStoreKind = "VectorStore"
)

// Valid is whether e is one of VectorStoreKind's values.
func (e VectorStoreKind) Valid() bool {
	switch e {
	case VectorStoreKindVectorStore:
		return true
	}
	return false
}

// VectorStoreSpec The vector store, and where it is published.
type VectorStoreSpec struct {
	// Type The vector store's driver: `qdrant`.
	Type      string    `json:"type"`
	Image     Image     `json:"image"`
	Resources Resources `json:"resources"`
	// Port The port the vector store is published on, on this machine, where
	// every knowledge base's Smelter and Librarian reach it.
	Port int `json:"port"`
}

// VectorsConfig The vector index a service writes or searches, and what that
// kind of index needs to be reached: one of the kinds `xynolog-vectors` has a
// store for, told apart by `type`.
type VectorsConfig struct {
	union[VectorsConfigMember]
}

// VectorsConfigMember is a member of VectorsConfig: QdrantVectorsConfig,
// MemoryVectorsConfig.
type VectorsConfigMember interface {
	memberOfVectorsConfig()
}

// Discriminator is the `type` this value states.
func (u VectorsConfig) Discriminator() (string, error) { return u.stated("type") }

// Member is the member this value is: the one whose schema admits it.
func (u VectorsConfig) Member() (any, error) { return u.member("VectorsConfig", vectorsConfigMembers) }

// vectorsConfigMembers is what each member of VectorsConfig admits, and how a
// value of it is read.
var vectorsConfigMembers = []unionMember{
	{"QdrantVectorsConfig", readAs[QdrantVectorsConfig], []signature{{kind: objectKind, required: []string{"type", "host", "port", "tokenEnv"}, allowed: []string{"type", "host", "port", "tokenEnv"}, fixed: []fixedValues{{"type", []any{"qdrant"}}}}}},
	{"MemoryVectorsConfig", readAs[MemoryVectorsConfig], []signature{{kind: objectKind, required: []string{"type"}, allowed: []string{"type"}, fixed: []fixedValues{{"type", []any{"memory"}}}}}},
}

// VoyageEmbeddingConfig An embedding model served by Voyage AI. No service
// has been run against Voyage itself.
type VoyageEmbeddingConfig struct {
	Type VoyageEmbeddingConfigType `json:"type"`
	// Model The model asked for, by Voyage's name for it.
	Model string `json:"model"`
	// Endpoint The whole address of Voyage's embeddings call
	// (`https://api.voyageai.com/v1/embeddings`).
	Endpoint string `json:"endpoint"`
	// ApiKeyEnv The environment variable holding the Voyage API key. The key is
	// never a value here.
	ApiKeyEnv string `json:"apiKeyEnv"`
}

func (VoyageEmbeddingConfig) memberOfEmbeddingConfig() {}
func (VoyageEmbeddingConfig) told() (string, string)   { return "type", "voyage" }

type VoyageEmbeddingConfigType string

// The values of VoyageEmbeddingConfigType.
const (
	VoyageEmbeddingConfigTypeVoyage VoyageEmbeddingConfigType = "voyage"
)

// Valid is whether e is one of VoyageEmbeddingConfigType's values.
func (e VoyageEmbeddingConfigType) Valid() bool {
	switch e {
	case VoyageEmbeddingConfigTypeVoyage:
		return true
	}
	return false
}

// WeaveApplied The payload of `weave:applied`: the Weaver has applied a
// resource's events to the graph up to this sequence number. Emitted after
// applying an event, or a batch's last event.
type WeaveApplied struct {
	// ResourceId The resource whose events were applied.
	ResourceId ResourceId `json:"resourceId"`
	// SequenceNumber The resource-stream sequence of the last applied event.
	SequenceNumber int `json:"sequenceNumber"`
}

// WeaveRebuildCommand Bus command to rebuild the graph projection from the
// event log — the whole graph when resourceId is absent, one resource when
// present. Served by the Weaver; replaces direct rebuild access, which does
// not survive the Weaver's container split.
type WeaveRebuildCommand struct {
	// ResourceId When present, rebuild only this resource; otherwise clear and
	// rebuild the entire graph.
	ResourceId *ResourceId `json:"resourceId,omitempty"`
	// UserId Authenticated user's DID, injected by the /bus/emit gateway.
	// Clients do not set this.
	UserId *UserId `json:"_userId,omitempty"`
}

// WeaverConfig Everything a Weaver reads at boot: nothing in it is defaulted
// by the Weaver. The launcher writes it for the Weaver it starts, from the
// knowledge base's stack documents, and the Weaver reads it from the path its
// `--config` flag names (its image passes `/etc/xynolog/weaver.json`).
// Whoever starts a Weaver another way writes the same document: this schema
// is the contract, and a Weaver needs no launcher. Started without
// `--config`, or with a path that names no file, the Weaver refuses to start
// and says which. No secret is a value here: the graph database's password is
// named by the environment variable that holds it, and the Weaver's own
// service account is `XYNOLOG_OIDC_CLIENT_ID` and
// `XYNOLOG_OIDC_CLIENT_SECRET` in its environment. A document that is not
// this schema's is refused at boot, by its first fault
// (definitions/tables/service_environment/boot_refusals.ml's `invalid`).
type WeaverConfig struct {
	Kb KbIdentity `json:"kb"`
	// GatewayUrl The URL the Weaver reaches the gateway at: its route to the
	// bus.
	GatewayUrl string `json:"gatewayUrl"`
	// Identity The issuer the Weaver's service account signs in at.
	Identity ServiceIdentity `json:"identity"`
	// Archivist Where the Archivist listens. The Weaver reads the record by
	// position from it, and a resource's annotations, as its service account.
	Archivist   ServiceAddress `json:"archivist"`
	Graph       GraphConfig    `json:"graph"`
	CursorsPath CursorsPath    `json:"cursorsPath"`
	// Port The port the Weaver answers `/health` on.
	Port      int       `json:"port"`
	LogLevel  LogLevel  `json:"logLevel"`
	LogFormat LogFormat `json:"logFormat"`
}

// WeaverFolded definitions/tables/weaver/folded.ml: the events of the record
// a Weaver's fold applies.
type WeaverFolded struct {
	// Comment The rule the table states, in prose.
	Comment string `json:"$comment"`
	// Follows The streams of the record a Weaver follows, by what they are of:
	// every stream of each kind named.
	Follows []WeaverFoldedFollowsItem `json:"follows"`
	// Events Each event the Weaver's fold applies.
	Events []string `json:"events"`
}

// MarshalJSON writes v, each list its schema requires that Go holds as nil
// written as the empty list.
func (v WeaverFolded) MarshalJSON() ([]byte, error) {
	type written WeaverFolded
	v.Follows = listOf(v.Follows)
	v.Events = listOf(v.Events)
	return json.Marshal(written(v))
}

// WeaverFoldedFollowsItem What the stream is of. `streams` in
// definitions/tables/archivist/layout.ml says what a stream of each kind is
// called and where it is kept.
type WeaverFoldedFollowsItem string

// The values of WeaverFoldedFollowsItem.
const (
	WeaverFoldedFollowsItemResource     WeaverFoldedFollowsItem = "resource"
	WeaverFoldedFollowsItemVocabulary   WeaverFoldedFollowsItem = "vocabulary"
	WeaverFoldedFollowsItemPrincipal    WeaverFoldedFollowsItem = "principal"
	WeaverFoldedFollowsItemConversation WeaverFoldedFollowsItem = "conversation"
)

// Valid is whether e is one of WeaverFoldedFollowsItem's values.
func (e WeaverFoldedFollowsItem) Valid() bool {
	switch e {
	case WeaverFoldedFollowsItemResource, WeaverFoldedFollowsItemVocabulary, WeaverFoldedFollowsItemPrincipal, WeaverFoldedFollowsItemConversation:
		return true
	}
	return false
}

// WeaverHealth The Weaver's health answer (WEAVER.md § Health). `status` is
// `ok` whenever the Weaver answers: it says nothing of whether the Weaver can
// reach the gateway or the graph.
type WeaverHealth struct {
	Status WeaverHealthStatus `json:"status"`
	// Kb The DID of the knowledge base it serves: the one its settings name,
	// which that knowledge base said it is before the Weaver connected to the
	// graph database.
	Kb        KbDid             `json:"kb"`
	Following FollowerFollowing `json:"following"`
	// Reconcile How far the reconcile its first sweep is followed by has got
	// (WEAVER.md § Reconcile): the pass's `summary` when it is done, or its
	// `error` when it failed.
	Reconcile WeaverHealthReconcile `json:"reconcile"`
}

// WeaverHealthReconcile How far the reconcile its first sweep is followed by
// has got (WEAVER.md § Reconcile): the pass's `summary` when it is done, or
// its `error` when it failed.
type WeaverHealthReconcile struct {
	Phase WeaverHealthReconcilePhase `json:"phase"`
	// Summary What the pass found and did.
	Summary *WeaverHealthReconcileSummary `json:"summary,omitempty"`
	// Error Why it failed.
	Error *string `json:"error,omitempty"`
}

type WeaverHealthReconcilePhase string

// The values of WeaverHealthReconcilePhase.
const (
	WeaverHealthReconcilePhasePending WeaverHealthReconcilePhase = "pending"
	WeaverHealthReconcilePhaseRunning WeaverHealthReconcilePhase = "running"
	WeaverHealthReconcilePhaseDone    WeaverHealthReconcilePhase = "done"
	WeaverHealthReconcilePhaseFailed  WeaverHealthReconcilePhase = "failed"
)

// Valid is whether e is one of WeaverHealthReconcilePhase's values.
func (e WeaverHealthReconcilePhase) Valid() bool {
	switch e {
	case WeaverHealthReconcilePhasePending, WeaverHealthReconcilePhaseRunning, WeaverHealthReconcilePhaseDone, WeaverHealthReconcilePhaseFailed:
		return true
	}
	return false
}

// WeaverHealthReconcileSummary What the pass found and did.
type WeaverHealthReconcileSummary struct {
	// ResourcesChecked How many resources it checked.
	ResourcesChecked int `json:"resourcesChecked"`
	// ConversationsChecked How many conversations it checked.
	ConversationsChecked int `json:"conversationsChecked"`
	// Divergent How many of either were divergent: the graph held them otherwise
	// than the record.
	Divergent int `json:"divergent"`
	// Healed How many of the divergent it rebuilt.
	Healed int `json:"healed"`
	// HealFailures How many it did not heal, because the rebuild stopped at an
	// event it could not apply.
	HealFailures int `json:"healFailures"`
	// Orphaned How many orphaned views it found: resources the catalog lists and
	// the record holds no events for. Each is counted, and not healed.
	Orphaned int `json:"orphaned"`
}

type WeaverHealthStatus string

// The values of WeaverHealthStatus.
const (
	WeaverHealthStatusOk WeaverHealthStatus = "ok"
)

// Valid is whether e is one of WeaverHealthStatus's values.
func (e WeaverHealthStatus) Valid() bool {
	switch e {
	case WeaverHealthStatusOk:
		return true
	}
	return false
}

// WeaverMessages definitions/tables/weaver/messages.ml: the words of the
// Weaver's refusals to start, and of the messages it logs that a reader
// relies on.
type WeaverMessages struct {
	// Comment The rule the table states, in prose.
	Comment string `json:"$comment"`
	// Boot Each refusal to start whose words are stated, written in
	// definitions/tables/service_environment/boot_refusals.ml's `line`.
	Boot []WorkerMessagesBootItem `json:"boot"`
	// Logged Each message the Weaver logs that a reader of its output relies on.
	Logged []SmelterMessagesLoggedItem `json:"logged"`
}

// MarshalJSON writes v, each list its schema requires that Go holds as nil
// written as the empty list.
func (v WeaverMessages) MarshalJSON() ([]byte, error) {
	type written WeaverMessages
	v.Boot = listOf(v.Boot)
	v.Logged = listOf(v.Logged)
	return json.Marshal(written(v))
}

// WorkerActiveJob The job an engine holds: which it is, of what type, and
// since when.
type WorkerActiveJob struct {
	JobId JobId   `json:"jobId"`
	Type  JobType `json:"type"`
	// Since When it was handed the job.
	Since string `json:"since"`
}

// WorkerAnswerFormats definitions/tables/worker/answer_formats.ml: the
// element of the array each kind of detection asks a model for.
type WorkerAnswerFormats struct {
	// Comment The rule the table states, in prose.
	Comment string                           `json:"$comment"`
	Formats []WorkerAnswerFormatsFormatsItem `json:"formats"`
}

// MarshalJSON writes v, each list its schema requires that Go holds as nil
// written as the empty list.
func (v WorkerAnswerFormats) MarshalJSON() ([]byte, error) {
	type written WorkerAnswerFormats
	v.Formats = listOf(v.Formats)
	return json.Marshal(written(v))
}

type WorkerAnswerFormatsFormatsItem struct {
	// Name A motivation a `mark` job takes, or `count`.
	Name string `json:"name"`
	// About What an element is, in prose.
	About string `json:"about"`
	// Element The JSON Schema of one element of the answer.
	Element any `json:"element"`
}

// WorkerConfig Everything a worker reads at boot: nothing in it is defaulted
// by the worker. The launcher writes one for each worker of the machine, from
// the knowledge bases that worker is switched on for: each local one as its
// start places it, from its stack documents, and each added by `xynolog
// worker kb add`. The models are the worker's own where the machine defines
// it, and the knowledge base's where that does. The worker reads it from the
// path its `--config` flag names (its image passes
// `/etc/xynolog/worker.json`). Whoever starts a worker another way writes the
// same document: this schema is the contract, and a worker needs no launcher.
// Started without `--config`, or with a path that names no file, the worker
// refuses to start and says which. No secret is a value here: a provider's
// key is named by the environment variable that holds it, and the key the
// worker signs in with at every knowledge base is `XYNOLOG_OIDC_CLIENT_KEY`
// in its environment, an RSA private key; each knowledge base names the
// client that holds its public half there. A document that is not this
// schema's is refused at boot, by its first fault
// (definitions/tables/service_environment/boot_refusals.ml's `invalid`).
type WorkerConfig struct {
	// KnowledgeBases The knowledge bases this worker does jobs for. At each it
	// signs in, confirms which knowledge base it reached and claims for its
	// engines, apart from every other: one knowledge base's trouble stops that
	// knowledge base's work alone (`contract/WORKER-SERVICE.md` § Knowledge
	// bases). No two name one `domain`, which the worker refuses at boot.
	KnowledgeBases []WorkerKnowledgeBaseConfig `json:"knowledgeBases"`
	// ModelCatalogue The path of a model catalogue file: what each model of a
	// provider can take, for the providers whose own APIs do not say (`google`,
	// `openai`, `together`). A worker with an engine of one of those providers
	// refuses to start where the file cannot be read, and where it states
	// nothing of that engine's model. A worker with no such engine does not read
	// it.
	ModelCatalogue string `json:"modelCatalogue"`
	// Port The port the worker answers `/health` on.
	Port      int       `json:"port"`
	LogLevel  LogLevel  `json:"logLevel"`
	LogFormat LogFormat `json:"logFormat"`
}

// MarshalJSON writes v, each list its schema requires that Go holds as nil
// written as the empty list.
func (v WorkerConfig) MarshalJSON() ([]byte, error) {
	type written WorkerConfig
	v.KnowledgeBases = listOf(v.KnowledgeBases)
	return json.Marshal(written(v))
}

// WorkerEngineConfig One engine a worker runs: a model, or the programs that
// read files for their text. The two share no member: an entry that states
// `reads` is one that reads files, and any other has a model.
type WorkerEngineConfig struct {
	union[WorkerEngineConfigMember]
}

// WorkerEngineConfigMember is a member of WorkerEngineConfig:
// WorkerModelEngineConfig, WorkerReaderEngineConfig.
type WorkerEngineConfigMember interface {
	memberOfWorkerEngineConfig()
}

// Member is the member this value is: the one whose schema admits it.
func (u WorkerEngineConfig) Member() (any, error) {
	return u.member("WorkerEngineConfig", workerEngineConfigMembers)
}

// workerEngineConfigMembers is what each member of WorkerEngineConfig admits,
// and how a value of it is read.
var workerEngineConfigMembers = []unionMember{
	{"WorkerModelEngineConfig", readAs[WorkerModelEngineConfig], []signature{{kind: objectKind, required: []string{"engine", "jobs", "baseUrl"}, allowed: []string{"engine", "jobs", "baseUrl", "apiKeyEnv"}}}},
	{"WorkerReaderEngineConfig", readAs[WorkerReaderEngineConfig], []signature{{kind: objectKind, required: []string{"reads"}, allowed: []string{"reads"}}}},
}

// WorkerEngineHealth One engine at one knowledge base: which it is, the jobs
// it claims, and what its claims can say of themselves (WORKER-CONTRACT V1).
type WorkerEngineHealth struct {
	// Engine The provider and model. Absent for one that reads files for their
	// text, which has none.
	Engine *Engine `json:"engine,omitempty"`
	// Jobs The jobs it takes, as it is listed with them where it claims.
	Jobs []JobFilter `json:"jobs"`
	// LastQueuedEventAt When it last heard of a job that waits, one it takes or
	// not, or null.
	LastQueuedEventAt *string `json:"lastQueuedEventAt"`
	// LastClaimAt When it was last given a job, or null. A claim answered with
	// none pending is not one.
	LastClaimAt *string `json:"lastClaimAt"`
	// LastFinishedAt When a job it held last settled, or null.
	LastFinishedAt *string `json:"lastFinishedAt"`
	// LastActivityAt When it was last active, or null.
	LastActivityAt *string          `json:"lastActivityAt"`
	ActiveJob      *WorkerActiveJob `json:"activeJob"`
	// JobsCompleted How many jobs it has completed since the service started.
	JobsCompleted int `json:"jobsCompleted"`
}

// MarshalJSON writes v, each list its schema requires that Go holds as nil
// written as the empty list.
func (v WorkerEngineHealth) MarshalJSON() ([]byte, error) {
	type written WorkerEngineHealth
	v.Jobs = listOf(v.Jobs)
	return json.Marshal(written(v))
}

// WorkerGenerationChoices definitions/tables/worker/generation_choices.ml:
// the values of a generation's `task` and `structure` a worker has words of
// its own for.
type WorkerGenerationChoices struct {
	// Comment The rule the table states, in prose.
	Comment string `json:"$comment"`
	// Tasks The values of GenerationJobRequest's `task`, in order.
	Tasks []WorkerGenerationChoicesTasksItem `json:"tasks"`
	// UnsetTask The one of `tasks` a job that states no `task` is given.
	UnsetTask string `json:"unsetTask"`
	// Structures The values of GenerationJobRequest's `structure`, in order. A
	// job that states none is asked for none.
	Structures []WorkerGenerationChoicesStructuresItem `json:"structures"`
}

// MarshalJSON writes v, each list its schema requires that Go holds as nil
// written as the empty list.
func (v WorkerGenerationChoices) MarshalJSON() ([]byte, error) {
	type written WorkerGenerationChoices
	v.Tasks = listOf(v.Tasks)
	v.Structures = listOf(v.Structures)
	return json.Marshal(written(v))
}

type WorkerGenerationChoicesStructuresItem struct {
	// Value What the job states.
	Value string `json:"value"`
	// Label What a client calls it, where it offers it.
	Label string `json:"label"`
	// Asks What the model is asked for, in prose.
	Asks string `json:"asks"`
}

type WorkerGenerationChoicesTasksItem struct {
	// Value What the job states.
	Value string `json:"value"`
	// Label What a client calls it, where it offers it.
	Label string `json:"label"`
	// Asks What the model is asked for, in prose.
	Asks string `json:"asks"`
}

// WorkerHealth The Worker service's health answer (WORKER-SERVICE H1). It
// answers only once a knowledge base of its document is confirmed, so a 200
// means it is working somewhere.
type WorkerHealth struct {
	Status WorkerHealthStatus `json:"status"`
	// KnowledgeBases One entry for each of the document's `knowledgeBases`, in
	// its order.
	KnowledgeBases []WorkerKnowledgeBaseHealth `json:"knowledgeBases"`
}

// MarshalJSON writes v, each list its schema requires that Go holds as nil
// written as the empty list.
func (v WorkerHealth) MarshalJSON() ([]byte, error) {
	type written WorkerHealth
	v.KnowledgeBases = listOf(v.KnowledgeBases)
	return json.Marshal(written(v))
}

type WorkerHealthStatus string

// The values of WorkerHealthStatus.
const (
	WorkerHealthStatusOk WorkerHealthStatus = "ok"
)

// Valid is whether e is one of WorkerHealthStatus's values.
func (e WorkerHealthStatus) Valid() bool {
	switch e {
	case WorkerHealthStatusOk:
		return true
	}
	return false
}

// WorkerKnowledgeBase What one worker of this machine is to one knowledge
// base: whether it is switched on there, and the models it does the jobs
// with.
type WorkerKnowledgeBase struct {
	Did KbDid `json:"did"`
	// Root Its clone on this machine. Absent for a knowledge base somebody else
	// runs, which xynolog worker kb add put on the worker's list.
	Root *string `json:"root,omitempty"`
	// On Whether the worker is switched on there. Where it is not, its account
	// there is locked, so it signs in to nothing and reads nothing; at an issuer
	// somebody else runs, that is theirs to do. For a knowledge base that has
	// never started, it is what its first start will do: local, and each worker
	// this machine provides whose every provider the knowledge base's own
	// document names, are on.
	On bool `json:"on"`
	// Jobs The model it does each job with there, of the jobs a model does. It
	// claims none of those that is absent here.
	Jobs JobEngines `json:"jobs"`
}

// WorkerKnowledgeBaseConfig One knowledge base a worker does jobs for: which
// it is, where its gateway is, the account the worker signs in as there, and
// the engines it offers it. The worker signs in, confirms the knowledge base
// and claims at each knowledge base apart from every other.
type WorkerKnowledgeBaseConfig struct {
	// Domain The knowledge base's did:web domain, as it answers
	// `browse:kb-requested`: which knowledge base this is. The worker confirms
	// it there before it claims, and refuses a knowledge base that answers
	// another domain, or none.
	Domain string `json:"domain"`
	// GatewayUrl The URL the worker reaches the knowledge base's gateway at: its
	// route to the bus and to a resource's bytes, and the only address of the
	// knowledge base it holds.
	GatewayUrl string `json:"gatewayUrl"`
	// Identity Where the worker signs in for this knowledge base, and as which
	// client.
	Identity WorkerKnowledgeBaseConfigIdentity `json:"identity"`
	// Engines The engines the worker offers this knowledge base, and the jobs it
	// does with each: its own choice, on its own providers' keys. It claims each
	// engine's jobs there for it, so a job no engine here is used for is not
	// claimed at this knowledge base.
	Engines []WorkerEngineConfig `json:"engines"`
}

// MarshalJSON writes v, each list its schema requires that Go holds as nil
// written as the empty list.
func (v WorkerKnowledgeBaseConfig) MarshalJSON() ([]byte, error) {
	type written WorkerKnowledgeBaseConfig
	v.Engines = listOf(v.Engines)
	return json.Marshal(written(v))
}

// WorkerKnowledgeBaseConfigIdentity Where the worker signs in for this
// knowledge base, and as which client.
type WorkerKnowledgeBaseConfigIdentity struct {
	// Issuer The issuer URL, exactly as tokens carry it in `iss`.
	Issuer string `json:"issuer"`
	// ClientId The client the issuer holds the public half of the worker's key
	// on: the worker's account at this knowledge base. What the worker is called
	// there is the `name` the issuer puts in that account's token.
	ClientId string `json:"clientId"`
}

// WorkerKnowledgeBaseHealth One knowledge base the worker serves, as its
// health says it. `did` and `engines` are there while it is `working`, and
// only then.
type WorkerKnowledgeBaseHealth struct {
	// Domain The entry's `domain`.
	Domain string `json:"domain"`
	// State `starting`: signing in, opening its stream, confirming it, or
	// waiting to start again. `working`: confirmed, its engines claiming.
	// `refused`: refused, until the service is started again.
	State WorkerKnowledgeBaseHealthState `json:"state"`
	// Did The agent's DID at this knowledge base, as its gateway named it.
	Did *string `json:"did,omitempty"`
	// Engines One entry for each of the entry's engines, in its order.
	Engines *[]WorkerEngineHealth `json:"engines,omitempty"`
}

// WorkerKnowledgeBaseHealthState `starting`: signing in, opening its stream,
// confirming it, or waiting to start again. `working`: confirmed, its engines
// claiming. `refused`: refused, until the service is started again.
type WorkerKnowledgeBaseHealthState string

// The values of WorkerKnowledgeBaseHealthState.
const (
	WorkerKnowledgeBaseHealthStateStarting WorkerKnowledgeBaseHealthState = "starting"
	WorkerKnowledgeBaseHealthStateWorking  WorkerKnowledgeBaseHealthState = "working"
	WorkerKnowledgeBaseHealthStateRefused  WorkerKnowledgeBaseHealthState = "refused"
)

// Valid is whether e is one of WorkerKnowledgeBaseHealthState's values.
func (e WorkerKnowledgeBaseHealthState) Valid() bool {
	switch e {
	case WorkerKnowledgeBaseHealthStateStarting, WorkerKnowledgeBaseHealthStateWorking, WorkerKnowledgeBaseHealthStateRefused:
		return true
	}
	return false
}

// WorkerMessages definitions/tables/worker/messages.ml: the words of a Worker
// service's refusals to start, of the errors it fails a job with, of the
// refusals of the factory that makes an engine's client, and of the messages
// it logs that a reader relies on.
type WorkerMessages struct {
	// Comment The rule the table states, in prose.
	Comment string `json:"$comment"`
	// Boot Each refusal to start, written in
	// definitions/tables/service_environment/boot_refusals.ml's `line`.
	Boot []WorkerMessagesBootItem `json:"boot"`
	// Job How an error names the job, by its type, as `{job}`: `{motivation}` is
	// a mark job's motivation, and `{yields}` what a yield job yields.
	Job WorkerMessagesJob `json:"job"`
	// Errors Each error a job is failed with that is the worker's own: the
	// `error` of its `job:settle`.
	Errors []WorkerMessagesErrorsItem `json:"errors"`
	// Factory Each refusal of the factory that makes an engine's client, which a
	// service's refusal to start carries as its `{refused}`.
	Factory []WorkerMessagesFactoryItem `json:"factory"`
	// Details Each `{detail}` of `unreadable`.
	Details []WorkerMessagesDetailsItem `json:"details"`
	// Waits Each `{said}` of `wait-stated`.
	Waits []WorkerMessagesWaitsItem `json:"waits"`
	// Said Each hole of an error that has words of its own: the `{source}` of an
	// error of learning a model's limits, by provider, and the `{said}` of
	// `pdf-cut-off` and `pdf-uncompiled`, where the compiler had none.
	Said []WorkerMessagesSaidItem `json:"said"`
	// StopDetails Each part of the `{why}` of `withheld` and of
	// `generation-failed`, in the order of its rows: a part is there where its
	// `situation` holds, and `{why}` is empty where none does.
	StopDetails []WorkerMessagesStopDetailsItem `json:"stopDetails"`
	// Logged Each message a Worker service logs that a reader of its output
	// relies on, among them what its inference drivers and its limits answers
	// log, which a Librarian logs too.
	Logged []SmelterMessagesLoggedItem `json:"logged"`
}

// MarshalJSON writes v, each list its schema requires that Go holds as nil
// written as the empty list.
func (v WorkerMessages) MarshalJSON() ([]byte, error) {
	type written WorkerMessages
	v.Boot = listOf(v.Boot)
	v.Errors = listOf(v.Errors)
	v.Factory = listOf(v.Factory)
	v.Details = listOf(v.Details)
	v.Waits = listOf(v.Waits)
	v.Said = listOf(v.Said)
	v.StopDetails = listOf(v.StopDetails)
	v.Logged = listOf(v.Logged)
	return json.Marshal(written(v))
}

type WorkerMessagesBootItem struct {
	union[WorkerMessagesBootItemMember]
}

// WorkerMessagesBootItemMember is a member of WorkerMessagesBootItem:
// WorkerMessagesBootItemOwnBootRefusal,
// WorkerMessagesBootItemSharedBootRefusal.
type WorkerMessagesBootItemMember interface {
	memberOfWorkerMessagesBootItem()
}

// Member is the member this value is: the one whose schema admits it.
func (u WorkerMessagesBootItem) Member() (any, error) {
	return u.member("WorkerMessagesBootItem", workerMessagesBootItemMembers)
}

// workerMessagesBootItemMembers is what each member of WorkerMessagesBootItem
// admits, and how a value of it is read.
var workerMessagesBootItemMembers = []unionMember{
	{"WorkerMessagesBootItemOwnBootRefusal", readAs[WorkerMessagesBootItemOwnBootRefusal], []signature{{kind: objectKind, required: []string{"name", "situation", "refusal"}, allowed: []string{"name", "situation", "refusal"}}}},
	{"WorkerMessagesBootItemSharedBootRefusal", readAs[WorkerMessagesBootItemSharedBootRefusal], []signature{{kind: objectKind, required: []string{"name", "situation", "bootRefusal"}, allowed: []string{"name", "situation", "bootRefusal"}}}},
}

type WorkerMessagesBootItemOwnBootRefusal struct {
	// Name The situation's name.
	Name string `json:"name"`
	// Situation When it is written, and what fills each `{name}` of its text.
	Situation string `json:"situation"`
	// Refusal The refusal, in place of the line's `{refusal}`. A `{name}` in it
	// is filled with what the row's `situation` names, and nothing else in it
	// varies.
	Refusal string `json:"refusal"`
}

func (WorkerMessagesBootItemOwnBootRefusal) memberOfWorkerMessagesBootItem() {}

type WorkerMessagesBootItemSharedBootRefusal struct {
	// Name The situation's name.
	Name string `json:"name"`
	// Situation When it is written. What fills its text is the shared row's.
	Situation string `json:"situation"`
	// BootRefusal The `name` of the row of
	// definitions/tables/service_environment/boot_refusals.ml's `refusals` that
	// is this refusal, with `{service}` and `{schema}` the service's and its
	// document's, as its table's `$comment` names them.
	BootRefusal string `json:"bootRefusal"`
}

func (WorkerMessagesBootItemSharedBootRefusal) memberOfWorkerMessagesBootItem() {}

type WorkerMessagesDetailsItem struct {
	// Name The situation's name.
	Name string `json:"name"`
	// Situation When it is written, and what fills each `{name}` of its text.
	Situation string `json:"situation"`
	// Detail The detail. A `{name}` in it is filled with what the row's
	// `situation` names, and nothing else in it varies.
	Detail string `json:"detail"`
}

type WorkerMessagesErrorsItem struct {
	// Name The situation's name.
	Name string `json:"name"`
	// Situation When it is written, and what fills each `{name}` of its text.
	Situation string `json:"situation"`
	// Error The error. `{job}` in it is the job, as `job` names it. A `{name}`
	// in it is filled with what the row's `situation` names, and nothing else in
	// it varies.
	Error string `json:"error"`
}

type WorkerMessagesFactoryItem struct {
	// Name The situation's name.
	Name string `json:"name"`
	// Situation When it is written, and what fills each `{name}` of its text.
	Situation string `json:"situation"`
	// Refused The refusal. A `{name}` in it is filled with what the row's
	// `situation` names, and nothing else in it varies.
	Refused string `json:"refused"`
}

// WorkerMessagesJob How an error names the job, by its type, as `{job}`:
// `{motivation}` is a mark job's motivation, and `{yields}` what a yield job
// yields.
type WorkerMessagesJob struct {
	Mark  string `json:"mark"`
	Yield string `json:"yield"`
}

type WorkerMessagesSaidItem struct {
	// Name The situation's name.
	Name string `json:"name"`
	// Situation When it is written, and what fills each `{name}` of its text.
	Situation string `json:"situation"`
	// Said The words. A `{name}` in it is filled with what the row's `situation`
	// names, and nothing else in it varies.
	Said string `json:"said"`
}

type WorkerMessagesStopDetailsItem struct {
	// Name The situation's name.
	Name string `json:"name"`
	// Situation When it is written, and what fills each `{name}` of its text.
	Situation string `json:"situation"`
	// Said The part. A `{name}` in it is filled with what the row's `situation`
	// names, and nothing else in it varies.
	Said string `json:"said"`
}

type WorkerMessagesWaitsItem struct {
	// Name The situation's name.
	Name string `json:"name"`
	// Situation When it is written, and what fills each `{name}` of its text.
	Situation string `json:"situation"`
	// Said The wait, as the refusal stated it. A `{name}` in it is filled with
	// what the row's `situation` names, and nothing else in it varies.
	Said string `json:"said"`
}

// WorkerModelEngineConfig An engine a worker runs that has a model: which it
// is, the jobs the worker claims to do with it, and where its provider is
// reached.
type WorkerModelEngineConfig struct {
	Engine Engine `json:"engine"`
	// Jobs The jobs the worker claims to do with this engine, as a claim names
	// them (`job:claim`'s `accepts`): it claims with these filters and no other.
	// None is for an anchored text, which the worker refuses at boot
	// (definitions/tables/worker/messages.ml's `text-by-a-model`).
	Jobs []JobFilter `json:"jobs"`
	// BaseUrl The address the provider's API is reached at.
	BaseUrl string `json:"baseUrl"`
	// ApiKeyEnv The environment variable holding the provider's API key, for a
	// provider that takes one (definitions/tables/inference/provider_keys.ml):
	// required for one that always does.
	ApiKeyEnv *string `json:"apiKeyEnv,omitempty"`
}

func (WorkerModelEngineConfig) memberOfWorkerEngineConfig() {}

// MarshalJSON writes v, each list its schema requires that Go holds as nil
// written as the empty list.
func (v WorkerModelEngineConfig) MarshalJSON() ([]byte, error) {
	type written WorkerModelEngineConfig
	v.Jobs = listOf(v.Jobs)
	return json.Marshal(written(v))
}

// WorkerName What a worker is called: one to forty lower-case letters, digits
// and inner hyphens. It names one worker of a machine, its container there,
// and its account at each knowledge base it serves, whose issuer calls it by
// this name.
type WorkerName string

// WorkerPool The workers that do knowledge bases' jobs on one machine: how
// each runs, and those the machine itself provides. They are shared, not any
// knowledge base's, so their document is kept in the launcher's state home,
// in `stack/workers.yaml`, not in a knowledge base's repository. A knowledge
// base's Inference documents define the others: `local`, which does its jobs
// with the one its stack starts on, and one for each other document that
// gives a job an engine and whose name a worker can have, called by that
// name. Each worker is a process and an account of its own, and serves the
// knowledge bases it is switched on for. A worker needs only the Gateway, and
// an account of its own at each knowledge base's issuer.
type WorkerPool struct {
	ApiVersion StackApiVersion `json:"apiVersion"`
	Kind       WorkerPoolKind  `json:"kind"`
	Metadata   Metadata        `json:"metadata"`
	// Spec How each worker runs, and the workers this machine provides.
	Spec WorkerPoolSpec `json:"spec"`
}

type WorkerPoolKind string

// The values of WorkerPoolKind.
const (
	WorkerPoolKindWorkerPool WorkerPoolKind = "WorkerPool"
)

// Valid is whether e is one of WorkerPoolKind's values.
func (e WorkerPoolKind) Valid() bool {
	switch e {
	case WorkerPoolKindWorkerPool:
		return true
	}
	return false
}

// WorkerPoolSpec How each worker runs, and the workers this machine provides.
type WorkerPoolSpec struct {
	LogLevel LogLevel `json:"logLevel"`
	// Worker What each worker of this machine runs, whoever defines it.
	Worker WorkerPoolSpecWorker `json:"worker"`
	// Workers The workers this machine provides, each with models of its own,
	// the same at every knowledge base. Absent: there are only those the
	// knowledge bases define. The launcher refuses a name stated twice here or
	// defined by a knowledge base on this machine, an engine whose provider the
	// worker states none of, and a worker with no engine.
	Workers *[]WorkerPoolSpecWorkersItem `json:"workers,omitempty"`
}

// WorkerPoolSpecWorker What each worker of this machine runs, whoever defines
// it.
type WorkerPoolSpecWorker struct {
	Image     Image     `json:"image"`
	Resources Resources `json:"resources"`
}

// WorkerPoolSpecWorkersItem A worker.
type WorkerPoolSpecWorkersItem struct {
	// Name What it is called. `local` is each knowledge base's own.
	Name WorkerName `json:"name"`
	// Providers Each provider an engine names, and how it is reached.
	Providers map[InferenceProvider]Provider `json:"providers"`
	Jobs      JobEngines                     `json:"jobs"`
}

// WorkerReaderEngineConfig An engine a worker runs that reads files for their
// text, with the programs its image carries. It has no model, and so no
// provider, address or key (`contract/WORKER-SERVICE.md` § Giving a resource
// its text).
type WorkerReaderEngineConfig struct {
	// Reads The types of file it reads. The worker claims, for each, the jobs
	// that yield the anchored text of a file of that type, and with this engine
	// no other job.
	Reads []DerivedTextMediaType `json:"reads"`
}

func (WorkerReaderEngineConfig) memberOfWorkerEngineConfig() {}

// MarshalJSON writes v, each list its schema requires that Go holds as nil
// written as the empty list.
func (v WorkerReaderEngineConfig) MarshalJSON() ([]byte, error) {
	type written WorkerReaderEngineConfig
	v.Reads = listOf(v.Reads)
	return json.Marshal(written(v))
}

// WorkerVitals What a worker can say of itself at any moment
// (contract/WORKER-CONTRACT.md V1): what a worker's claims hand it as
// `vitals`, and what the worker service answers of each engine beside the
// engine and its jobs (definitions/schemas/worker/worker_engine_health.ml).
type WorkerVitals struct {
	// LastQueuedEventAt When it last heard of a job that waits, one it takes or
	// not, or null.
	LastQueuedEventAt *string `json:"lastQueuedEventAt"`
	// LastClaimAt When it was last given a job, or null. A claim answered with
	// none pending is not one.
	LastClaimAt *string `json:"lastClaimAt"`
	// LastFinishedAt When a job it held last settled, or null.
	LastFinishedAt *string `json:"lastFinishedAt"`
	// LastActivityAt When it was last active, or null.
	LastActivityAt *string          `json:"lastActivityAt"`
	ActiveJob      *WorkerActiveJob `json:"activeJob"`
	// JobsCompleted How many jobs it has completed since the service started.
	JobsCompleted int `json:"jobsCompleted"`
}

// WorkersAddParams workers.add's params: a worker's name, and the models it
// is given. The launcher writes both into this machine's WorkerPool document,
// where a person can change them.
type WorkersAddParams struct {
	// ApiVersion The version of the control API the request is written to.
	ApiVersion ApiVersion `json:"apiVersion"`
	// Name What the new worker is called. A name that a worker of this machine
	// has, or one a knowledge base here defines, is refused.
	Name WorkerName `json:"name"`
	// Inference The provider of its models.
	Inference RootsInitParamsInference `json:"inference"`
	// Model The model it does each job with. Absent: the one roots.init binds
	// for the provider.
	Model *string `json:"model,omitempty"`
}

// WorkersGiveParams workers.give's params.
type WorkersGiveParams struct {
	// ApiVersion The version of the control API the request is written to.
	ApiVersion ApiVersion `json:"apiVersion"`
	// Name The worker to switch on.
	Name   WorkerName  `json:"name"`
	Target LocalTarget `json:"target"`
}

// WorkersListParams workers.list's params.
type WorkersListParams struct {
	// ApiVersion The version of the control API the request is written to.
	ApiVersion ApiVersion `json:"apiVersion"`
}

// WorkersListResult The workers this machine can run: those its WorkerPool
// document states, and those the knowledge bases registered here define.
type WorkersListResult struct {
	// Workers Each worker once: local first, then the others by name.
	Workers []MachineWorker `json:"workers"`
}

// MarshalJSON writes v, each list its schema requires that Go holds as nil
// written as the empty list.
func (v WorkersListResult) MarshalJSON() ([]byte, error) {
	type written WorkersListResult
	v.Workers = listOf(v.Workers)
	return json.Marshal(written(v))
}

// WorkersRemoveParams workers.remove's params.
type WorkersRemoveParams struct {
	// ApiVersion The version of the control API the request is written to.
	ApiVersion ApiVersion `json:"apiVersion"`
	// Name The worker to remove: one this machine's document states. One a
	// knowledge base defines is switched off with workers.withdraw.
	Name WorkerName `json:"name"`
}

// WorkersWithdrawParams workers.withdraw's params.
type WorkersWithdrawParams struct {
	// ApiVersion The version of the control API the request is written to.
	ApiVersion ApiVersion `json:"apiVersion"`
	// Name The worker to switch off.
	Name   WorkerName  `json:"name"`
	Target LocalTarget `json:"target"`
}

// WorkloadStatus A knowledge base's operational readings from Collector
// metrics. Request-tracking occupancy and queue depth are current gauges;
// completed and failed are the workers' counters, each since its own process
// started. Missing readings are unknown, never zero.
type WorkloadStatus struct {
	// Ledger The Gateway's request tracking: correlation IDs it currently holds
	// so replies can be routed to the app client that sent each request, and the
	// tracking capacity.
	Ledger *WorkloadStatusLedger `json:"ledger,omitempty"`
	// Queue Current Dispatcher depth and, when a worker has emitted counters,
	// the work completed and failed, summed over the workers of this machine.
	// These are different measurements and time windows.
	Queue *WorkloadStatusQueue `json:"queue,omitempty"`
}

// WorkloadStatusLedger The Gateway's request tracking: correlation IDs it
// currently holds so replies can be routed to the app client that sent each
// request, and the tracking capacity.
type WorkloadStatusLedger struct {
	// Claims Number of request IDs currently held to route replies to their
	// requesting app clients. Includes requests still waiting for a reply and
	// recently answered requests still within the tracking window.
	Claims int `json:"claims"`
	// Capacity The maximum number of IDs held in this Gateway's local tracking
	// projection.
	Capacity int `json:"capacity"`
}

// WorkloadStatusQueue Current Dispatcher depth and, when a worker has emitted
// counters, the work completed and failed, summed over the workers of this
// machine. These are different measurements and time windows.
type WorkloadStatusQueue struct {
	// Pending Jobs that nobody holds yet.
	Pending int `json:"pending"`
	// Running Jobs that somebody holds, a worker or a person.
	Running int `json:"running"`
	// Completed Jobs completed, by each worker since it started.
	Completed *int `json:"completed,omitempty"`
	// Failed Jobs finally failed, by each worker since it started.
	Failed *int `json:"failed,omitempty"`
}

// YieldAddTurnCommand Bus command to add a turn whose message is a resource
// the knowledge base already holds. A message that is not there yet is
// uploaded with its turn, at `PUT
// /conversations/{conversationId}/turns/{turnId}`.
type YieldAddTurnCommand struct {
	ConversationId ConversationId `json:"conversationId"`
	TurnId         TurnId         `json:"turnId"`
	// PriorTurnId The turn this one comes after. Absent for a turn that comes
	// after none: the conversation's first, or a second beginning of it.
	PriorTurnId *TurnId `json:"priorTurnId,omitempty"`
	// ResourceId The resource that is the turn's message.
	ResourceId ResourceId `json:"resourceId"`
	// RunId The run of a model that made the message. The turn ends it. Absent
	// when no run did.
	RunId *RunId `json:"runId,omitempty"`
	// UserId Authenticated user's DID, injected by the /bus/emit gateway.
	// Clients do not set this.
	UserId *UserId `json:"_userId,omitempty"`
	// Instrument What the emitter does this with, each thing by its name, when
	// they say: a model, an application, a pen. The knowledge base records it on
	// each event this command appends, beside the emitter's DID, as their own
	// word. Unlike `_userId`, which the gateway sets, nothing checks it.
	Instrument *[]Instrument `json:"instrument,omitempty"`
}

// YieldCloneCreateCommand Bus command to create a cloned resource from a
// clone token. The copy's bytes are a file of the working tree BEFORE this
// command is emitted, because bytes never travel over the bus — the command
// carries the storage coordinates, never content. A copy whose bytes are
// uploaded is made by the upload, which carries the token.
type YieldCloneCreateCommand struct {
	// UserId Authenticated user's DID, injected by the /bus/emit gateway.
	// Clients do not set this.
	UserId *UserId `json:"_userId,omitempty"`
	// Instrument What the emitter does this with, each thing by its name, when
	// they say: a model, an application, a pen. The knowledge base records it on
	// each event this command appends, beside the emitter's DID, as their own
	// word. Unlike `_userId`, which the gateway sets, nothing checks it.
	Instrument *[]Instrument `json:"instrument,omitempty"`
	Token      string        `json:"token"`
	// Name What the copy is called. Not empty, and at most 1024 code points.
	Name string `json:"name"`
	// StorageUri Where the caller already wrote the clone's bytes — an
	// instruction, not a copy of the stored fact (that lives on the clone's
	// display). It names a file that is there already and that no resource
	// holds, by whatever name of the place, though the file be gone.
	// Working-tree URI, only file:// is supported.
	StorageUri      string        `json:"storageUri"`
	ContentChecksum string        `json:"contentChecksum"`
	ByteSize        int           `json:"byteSize"`
	Format          ContentFormat `json:"format"`
	ArchiveOriginal *bool         `json:"archiveOriginal,omitempty"`
}

// YieldCloneCreated Success response after creating a cloned resource.
type YieldCloneCreated struct {
	Response YieldedResource `json:"response"`
}

// YieldClonePersistCommand Command: take a clone's file, which is in the
// working tree already, into the record and append `yield:cloned`. The INNER
// half of the clone flow. `yield:clone-create` reaches the CloneTokenManager,
// which alone can validate the token and read the source's entity types; it
// then emits this so the Stower — the only appendEvent caller — writes the
// domain event. Distinct from `yield:create` because a clone is a distinct
// operation, not a creation with an extra field. It REQUIRES a parent, and
// that requirement is what a separate command expresses: an optional
// `parentResourceId` on the create command could not say that a clone without
// a parent is not a clone. `ResourceClonedPayload` requires it for the same
// reason. Generated resources are NOT clones: they carry provenance in
// `generatedFrom` and stay on `yield:create`.
type YieldClonePersistCommand struct {
	// UserId Injected by the gateway from the authenticated principal; never
	// supplied by a wire caller.
	UserId *UserId `json:"_userId,omitempty"`
	// Instrument What the emitter does this with, each thing by its name, when
	// they say: a model, an application, a pen. The knowledge base records it on
	// each event this command appends, beside the emitter's DID, as their own
	// word. Unlike `_userId`, which the gateway sets, nothing checks it.
	Instrument *[]Instrument `json:"instrument,omitempty"`
	// Name What the copy is called. Not empty, and at most 1024 code points.
	Name string `json:"name"`
	// StorageUri The caller's instruction for WHERE the bytes are: a file that
	// is there already and that no resource holds, by whatever name of the
	// place, though the file be gone. The stored location lives on the clone's
	// display, the one home of a storage URI.
	StorageUri      string        `json:"storageUri"`
	ContentChecksum string        `json:"contentChecksum"`
	ByteSize        int           `json:"byteSize"`
	Format          ContentFormat `json:"format"`
	Language        *string       `json:"language,omitempty"`
	// EntityTypes Inherited from the source resource by the CloneTokenManager,
	// which is the only party that knows the token is valid.
	EntityTypes *[]string `json:"entityTypes,omitempty"`
	// ParentResourceId The resource this one is cloned FROM. Required: it is
	// what makes this a clone rather than a creation.
	ParentResourceId ResourceId `json:"parentResourceId"`
}

// YieldClonePersistOk Success reply after cloning a resource, matched to the
// originating command by correlationId.
type YieldClonePersistOk struct {
	// Response The clone's identity — a new resource, distinct from its parent.
	Response YieldedResource `json:"response"`
}

// YieldCloneResourceRequest Bus command to request cloning a resource using a
// clone token.
type YieldCloneResourceRequest struct {
	Token string `json:"token"`
}

// YieldCloneTokenRequest Bus command to request a clone token for a resource.
type YieldCloneTokenRequest struct {
	ResourceId ResourceId `json:"resourceId"`
}

// YieldCreateCommand Bus command to create a yielded resource in the
// knowledge base. Who made it and who asked for it are never sent: the
// knowledge base derives `generator`, `creator` and `wasAttributedTo` from
// the verified emitter and the cited job.
type YieldCreateCommand struct {
	// UserId Authenticated user's DID, injected by the /bus/emit gateway.
	// Clients do not set this.
	UserId *UserId `json:"_userId,omitempty"`
	// Instrument What the emitter does this with, each thing by its name, when
	// they say: a model, an application, a pen. The knowledge base records it on
	// each event this command appends, beside the emitter's DID, as their own
	// word. Unlike `_userId`, which the gateway sets, nothing checks it.
	Instrument *[]Instrument `json:"instrument,omitempty"`
	// JobId The job this resource is made for, of which it is the one resource.
	// The knowledge base takes it from the job's holder alone, and records
	// whoever the job is for as who asked for it. Absent when the sender makes
	// it on their own account.
	JobId *JobId `json:"jobId,omitempty"`
	// Attempt The attempt of that job in which this is written, which its sender
	// holds. With `jobId`, and never without.
	Attempt *JobAttempt `json:"attempt,omitempty"`
	// Name What the resource is called. Not empty, and at most 1024 code points.
	Name string `json:"name"`
	// StorageUri The caller's instruction for WHERE the bytes are — not a copy
	// of the stored fact. The stored location lives on the resource's display
	// (`Representation.storageUri`), which is its single home; this field is the
	// message that puts it there. It names a file that is there already and that
	// no resource holds, by whatever name of the place, though the file be gone.
	// Working-tree URI, only file:// is supported (e.g.
	// file://docs/overview.md).
	StorageUri       string                           `json:"storageUri"`
	ContentChecksum  string                           `json:"contentChecksum"`
	ByteSize         int                              `json:"byteSize"`
	Format           ContentFormat                    `json:"format"`
	Language         *string                          `json:"language,omitempty"`
	EntityTypes      *[]string                        `json:"entityTypes,omitempty"`
	IsDraft          *bool                            `json:"isDraft,omitempty"`
	GeneratedFrom    *YieldCreateCommandGeneratedFrom `json:"generatedFrom,omitempty"`
	GenerationPrompt *string                          `json:"generationPrompt,omitempty"`
	// OriginatedFrom The address the content came from and how it was learned.
	// Absent when the emitter knows none.
	OriginatedFrom *ResourceOrigin `json:"originatedFrom,omitempty"`
}

type YieldCreateCommandGeneratedFrom struct {
	ResourceId   *ResourceId   `json:"resourceId,omitempty"`
	AnnotationId *AnnotationId `json:"annotationId,omitempty"`
}

// YieldCreateOk Success reply after creating a yielded resource, matched to
// the originating command by correlationId.
type YieldCreateOk struct {
	// Response The created resource's identity.
	Response YieldedResource `json:"response"`
}

// YieldJobDescription A `yield` job, which makes what its `params` say it
// `yields`. One that yields an anchored text names the resource whose text it
// is, in `resourceId`. One that yields a resource names none: it is about the
// resource its context focuses on, which the Dispatcher reads from
// `params.context.focus`.
type YieldJobDescription struct {
	JobType YieldJobDescriptionJobType `json:"jobType"`
	// ResourceId The resource whose anchored text is yielded. On a job that
	// yields one, and on no other.
	ResourceId *ResourceId    `json:"resourceId,omitempty"`
	Params     YieldJobParams `json:"params"`
}

func (YieldJobDescription) memberOfJobDescription() {}
func (YieldJobDescription) told() (string, string)  { return "jobType", "yield" }

type YieldJobDescriptionJobType string

// The values of YieldJobDescriptionJobType.
const (
	YieldJobDescriptionJobTypeYield YieldJobDescriptionJobType = "yield"
)

// Valid is whether e is one of YieldJobDescriptionJobType's values.
func (e YieldJobDescriptionJobType) Valid() bool {
	switch e {
	case YieldJobDescriptionJobTypeYield:
		return true
	}
	return false
}

// YieldJobDone What a `yield` job that yields a resource reports when it has
// made it. Which resource that is, is no part of it: the record says that.
type YieldJobDone struct {
	// Truncated True when the work stopped at its length limit: the resource is
	// cut off, not complete. Required, because whoever made it always knows:
	// software that a model wrote it for, by the provider's stopReason
	// ('max_tokens' → true).
	Truncated bool `json:"truncated"`
	// Citations The citations made: the annotations committed on the generated
	// resource, each linking a claim to what it cites. 0 when the job did not
	// ask for `cite`.
	Citations int `json:"citations"`
	// CitationsDropped The citations written in the document uploaded that were
	// not made, whatever the reason: a source the context did not show, a claim
	// that could not be placed in the document, or a source the claim had named
	// already. 0 when the job did not ask for `cite`.
	CitationsDropped int `json:"citationsDropped"`
}

func (YieldJobDone) memberOfJobResult()      {}
func (YieldJobDone) memberOfYieldJobResult() {}

// YieldJobFilter `yield` jobs that yield one thing: a resource, or the
// anchored text of a file of one media type.
type YieldJobFilter struct {
	JobType YieldJobFilterJobType `json:"jobType"`
	Params  YieldJobFilterParams  `json:"params"`
}

func (YieldJobFilter) memberOfJobFilter()     {}
func (YieldJobFilter) told() (string, string) { return "jobType", "yield" }

type YieldJobFilterJobType string

// The values of YieldJobFilterJobType.
const (
	YieldJobFilterJobTypeYield YieldJobFilterJobType = "yield"
)

// Valid is whether e is one of YieldJobFilterJobType's values.
func (e YieldJobFilterJobType) Valid() bool {
	switch e {
	case YieldJobFilterJobTypeYield:
		return true
	}
	return false
}

type YieldJobFilterParams struct {
	Yields JobYield `json:"yields"`
	// MediaType The type of file whose text is yielded. Stated where that is
	// what is yielded, and nowhere else.
	MediaType *DerivedTextMediaType `json:"mediaType,omitempty"`
}

// YieldJobParams The parameters of a `yield` job, told apart by what it
// `yields`.
type YieldJobParams struct {
	union[YieldJobParamsMember]
}

// YieldJobParamsMember is a member of YieldJobParams: GenerationJobParams,
// AnchoredTextJobParams.
type YieldJobParamsMember interface {
	memberOfYieldJobParams()
}

// Discriminator is the `yields` this value states.
func (u YieldJobParams) Discriminator() (string, error) { return u.stated("yields") }

// Member is the member this value is: the one whose schema admits it.
func (u YieldJobParams) Member() (any, error) {
	return u.member("YieldJobParams", yieldJobParamsMembers)
}

// yieldJobParamsMembers is what each member of YieldJobParams admits, and how
// a value of it is read.
var yieldJobParamsMembers = []unionMember{
	{"GenerationJobParams", readAs[GenerationJobParams], []signature{{kind: objectKind, required: []string{"yields", "title", "storageUri", "context"}, fixed: []fixedValues{{"yields", []any{"resource"}}, {"outputMediaType", []any{"text/plain", "text/markdown", "text/html", "text/css", "text/csv", "text/xml", "application/json", "application/xml", "application/yaml", "application/x-yaml", "application/pdf", "application/msword", "application/vnd.openxmlformats-officedocument.wordprocessingml.document", "application/vnd.ms-excel", "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet", "application/vnd.ms-powerpoint", "application/vnd.openxmlformats-officedocument.presentationml.presentation", "application/zip", "application/gzip", "application/x-tar", "application/x-7z-compressed", "application/octet-stream", "application/wasm", "image/png", "image/jpeg", "image/gif", "image/webp", "image/svg+xml", "image/bmp", "image/tiff", "image/x-icon", "application/vnd.apple.drawing", "application/vnd.xynolog.anchored-text+json", "video/mp4", "video/mpeg", "video/webm", "video/ogg", "video/quicktime", "video/x-msvideo", "audio/mpeg", "audio/wav", "audio/ogg", "audio/webm", "audio/aac", "audio/flac", "audio/mp4", "text/javascript", "application/javascript", "text/x-typescript", "application/typescript", "text/x-python", "text/x-java", "text/x-c", "text/x-c++", "text/x-csharp", "text/x-go", "text/x-rust", "text/x-ruby", "text/x-php", "text/x-swift", "text/x-kotlin", "text/x-shell", "font/woff", "font/woff2", "font/ttf", "font/otf"}}}}}},
	{"AnchoredTextJobParams", readAs[AnchoredTextJobParams], []signature{{kind: objectKind, required: []string{"yields", "mediaType"}, allowed: []string{"yields", "mediaType", "replaces"}, fixed: []fixedValues{{"yields", []any{"anchored-text"}}, {"mediaType", []any{"application/pdf"}}}}}},
}

func (YieldJobParams) memberOfConformanceHeldJobDescription() {}

// YieldJobRequest What a `yield` job is asked to make, as everybody is told
// it, told apart by what it `yields`: all of its parameters but the `context`
// a resource is made from.
type YieldJobRequest struct {
	union[YieldJobRequestMember]
}

// YieldJobRequestMember is a member of YieldJobRequest: GenerationJobRequest,
// AnchoredTextJobParams.
type YieldJobRequestMember interface {
	memberOfYieldJobRequest()
}

// Discriminator is the `yields` this value states.
func (u YieldJobRequest) Discriminator() (string, error) { return u.stated("yields") }

// Member is the member this value is: the one whose schema admits it.
func (u YieldJobRequest) Member() (any, error) {
	return u.member("YieldJobRequest", yieldJobRequestMembers)
}

// yieldJobRequestMembers is what each member of YieldJobRequest admits, and
// how a value of it is read.
var yieldJobRequestMembers = []unionMember{
	{"GenerationJobRequest", readAs[GenerationJobRequest], []signature{{kind: objectKind, required: []string{"yields", "title", "storageUri"}, fixed: []fixedValues{{"yields", []any{"resource"}}, {"outputMediaType", []any{"text/plain", "text/markdown", "text/html", "text/css", "text/csv", "text/xml", "application/json", "application/xml", "application/yaml", "application/x-yaml", "application/pdf", "application/msword", "application/vnd.openxmlformats-officedocument.wordprocessingml.document", "application/vnd.ms-excel", "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet", "application/vnd.ms-powerpoint", "application/vnd.openxmlformats-officedocument.presentationml.presentation", "application/zip", "application/gzip", "application/x-tar", "application/x-7z-compressed", "application/octet-stream", "application/wasm", "image/png", "image/jpeg", "image/gif", "image/webp", "image/svg+xml", "image/bmp", "image/tiff", "image/x-icon", "application/vnd.apple.drawing", "application/vnd.xynolog.anchored-text+json", "video/mp4", "video/mpeg", "video/webm", "video/ogg", "video/quicktime", "video/x-msvideo", "audio/mpeg", "audio/wav", "audio/ogg", "audio/webm", "audio/aac", "audio/flac", "audio/mp4", "text/javascript", "application/javascript", "text/x-typescript", "application/typescript", "text/x-python", "text/x-java", "text/x-c", "text/x-c++", "text/x-csharp", "text/x-go", "text/x-rust", "text/x-ruby", "text/x-php", "text/x-swift", "text/x-kotlin", "text/x-shell", "font/woff", "font/woff2", "font/ttf", "font/otf"}}}}}},
	{"AnchoredTextJobParams", readAs[AnchoredTextJobParams], []signature{{kind: objectKind, required: []string{"yields", "mediaType"}, allowed: []string{"yields", "mediaType", "replaces"}, fixed: []fixedValues{{"yields", []any{"anchored-text"}}, {"mediaType", []any{"application/pdf"}}}}}},
}

// YieldJobResult What the holder of a `yield` job says of it once it is done:
// how its resource was written, what became of the anchored text it was to
// add, or a decline. None names its kind: each is told by what it alone
// carries, a decline by `declined`.
type YieldJobResult struct {
	union[YieldJobResultMember]
}

// YieldJobResultMember is a member of YieldJobResult: YieldJobDone,
// AnchoredTextJobDone, JobDeclined.
type YieldJobResultMember interface {
	memberOfYieldJobResult()
}

// Member is the member this value is: the one whose schema admits it.
func (u YieldJobResult) Member() (any, error) {
	return u.member("YieldJobResult", yieldJobResultMembers)
}

// yieldJobResultMembers is what each member of YieldJobResult admits, and how
// a value of it is read.
var yieldJobResultMembers = []unionMember{
	{"YieldJobDone", readAs[YieldJobDone], []signature{{kind: objectKind, required: []string{"truncated", "citations", "citationsDropped"}, allowed: []string{"truncated", "citations", "citationsDropped"}}}},
	{"AnchoredTextJobDone", readAs[AnchoredTextJobDone], []signature{{kind: objectKind, required: []string{"anchoredText"}, allowed: []string{"anchoredText", "contentChecksum"}, fixed: []fixedValues{{"anchoredText", []any{"added", "other-media-type", "already-there", "content-unrecorded"}}}}}},
	{"JobDeclined", readAs[JobDeclined], []signature{{kind: objectKind, required: []string{"declined", "reason"}, allowed: []string{"declined", "reason", "contentChecksum"}, fixed: []fixedValues{{"declined", []any{true}}, {"reason", []any{"no-text-layer", "encrypted", "corrupt", "too-large", "language-not-taken", "empty"}}}}}},
}

// YieldUpdateCommand Bus command to record new bytes of a resource's display.
type YieldUpdateCommand struct {
	// UserId Authenticated user's DID, injected by the /bus/emit gateway.
	// Clients do not set this.
	UserId *UserId `json:"_userId,omitempty"`
	// Instrument What the emitter does this with, each thing by its name, when
	// they say: a model, an application, a pen. The knowledge base records it on
	// each event this command appends, beside the emitter's DID, as their own
	// word. Unlike `_userId`, which the gateway sets, nothing checks it.
	Instrument *[]Instrument `json:"instrument,omitempty"`
	ResourceId ResourceId    `json:"resourceId"`
	// StorageUri Where the new bytes are: the place of the resource's display,
	// which an update leaves where it is. Any other is refused. Working-tree
	// URI, only file:// is supported (e.g. file://docs/overview.md).
	StorageUri      string `json:"storageUri"`
	ContentChecksum string `json:"contentChecksum"`
	ByteSize        int    `json:"byteSize"`
}

// YieldUpdateOk Success reply after updating a yielded resource, matched to
// the originating command by correlationId.
type YieldUpdateOk struct {
	// Response The updated resource's identity.
	Response YieldedResource `json:"response"`
}

// YieldedResource The resource a yield command wrote, by its id.
type YieldedResource struct {
	ResourceId ResourceId `json:"resourceId"`
}
