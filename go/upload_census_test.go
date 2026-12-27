package xynolog

// Each upload's form is written member by member, by hand: resourceUploadSent,
// representationUploadSent, anchoredTextUploadSent, messageUploadSent and
// givenTextUploadSent. This census holds each to the members the generator
// states of its schema, ResourceUpload, RepresentationUpload,
// AnchoredTextUpload, MessageUpload and GivenTextUpload, and
// what is sent of a request that states everything, and of one that states
// only what it must, to the same, so a member either side gains or loses
// fails.

import (
	"bytes"
	"encoding/json"
	"io"
	"maps"
	"mime"
	"mime/multipart"
	"slices"
	"testing"

	"github.com/xynolog/sdk/go/api"
)

// aFile is a further file of a resource that states everything it can.
func aFile() api.PutRepresentationRequest {
	return api.PutRepresentationRequest{File: api.ByteSourceOf([]byte("strokes")), Format: "application/vnd.apple.drawing", Rel: api.AddedRepresentationRoleSource, StorageUri: "file://sketch.drawing", Language: new("es"), Instrument: &[]api.Instrument{{Name: "Apple Pencil"}}}
}

// formSent is each part of form, by its name, its files as they are sent.
func formSent(t *testing.T, form uploadForm, err error) map[string]string {
	t.Helper()
	if err != nil {
		t.Fatal(err)
	}
	_, stated, err := mime.ParseMediaType(form.contentType)
	if err != nil {
		t.Fatal(err)
	}
	body := bytes.Clone(form.around[0])
	for i, source := range form.files {
		opened, err := source.(api.ProducedBytes).Open()
		if err != nil {
			t.Fatal(err)
		}
		content, err := io.ReadAll(opened)
		if err != nil {
			t.Fatal(err)
		}
		body = append(append(body, content...), form.around[i+1]...)
	}
	sent := map[string]string{}
	reader := multipart.NewReader(bytes.NewReader(body), stated["boundary"])
	for {
		part, err := reader.NextPart()
		if err == io.EOF {
			return sent
		}
		if err != nil {
			t.Fatal(err)
		}
		content, err := io.ReadAll(part)
		if err != nil {
			t.Fatal(err)
		}
		sent[part.FormName()] = string(content)
	}
}

// namesOfParts is the name of each of fields, or of those every upload sends
// alone.
func namesOfParts(fields []uploadField, requiredAlone bool) []string {
	var names []string
	for _, field := range fields {
		if field.required || !requiredAlone {
			names = append(names, field.name)
		}
	}
	slices.Sort(names)
	return names
}

// namesAre fails t unless names, in any order, are want.
func namesAre[V any](t *testing.T, what string, names map[string]V, want []string) {
	t.Helper()
	if got := slices.Sorted(maps.Keys(names)); !slices.Equal(got, want) {
		t.Errorf("%s are %v; the schema's members are %v", what, got, want)
	}
}

func TestAResourceUploadSendsEveryMemberOfItsSchema(t *testing.T) {
	namesAre(t, "the members resourceUploadSent writes", resourceUploadSent, namesOfParts(resourceUploadFields, false))

	annotation, err := api.ParseAnnotationId("a-1")
	if err != nil {
		t.Fatal(err)
	}
	job, err := api.ParseJobId("job-1")
	if err != nil {
		t.Fatal(err)
	}
	least := api.PutBinaryRequest{Name: "A sketch", File: api.ByteSourceOf([]byte("picture")), Format: "image/png", StorageUri: "file://sketch.png"}
	whole := least
	whole.Language = new("en")
	whole.Representations = &[]api.PutRepresentationRequest{aFile()}
	whole.EntityTypes = &[]string{"Sketch"}
	whole.SourceAnnotationId = &annotation
	whole.SourceResourceId = new(mustResource(t, "res-0"))
	whole.GenerationPrompt = new("draw it")
	whole.OriginatedFrom = &api.ResourceOrigin{Address: "https://example.org/", Learned: api.OriginLearnedGiven}
	whole.Instrument = &[]api.Instrument{{Name: "gemma3:27b"}}
	whole.JobId = &job
	whole.Attempt = new(api.JobAttempt(2))
	whole.IsDraft = new(false)
	whole.CloneToken = new("a-token")
	whole.ArchiveOriginal = new(true)

	form, err := formOf(whole, routeUploadResourceSends, resourceUploadFields, resourceUploadSent)
	sent := formSent(t, form, err)
	namesAre(t, "the parts of an upload that states everything", sent, namesOfParts(resourceUploadFields, false))
	form, err = formOf(least, routeUploadResourceSends, resourceUploadFields, resourceUploadSent)
	namesAre(t, "the parts of an upload that states what it must", formSent(t, form, err), namesOfParts(resourceUploadFields, true))

	// What is stated of a further file is a RepresentationUpload, its file
	// aside.
	var stated []map[string]any
	if err := json.Unmarshal([]byte(sent[resourceUploadFieldRepresentationFields]), &stated); err != nil || len(stated) != 1 {
		t.Fatalf("the further files are stated as %s (%v)", sent[resourceUploadFieldRepresentationFields], err)
	}
	stated[0][representationUploadFieldFile] = nil
	namesAre(t, "the members stated of a further file, and its file,", stated[0], namesOfParts(representationUploadFields, false))
}

func TestARepresentationUploadSendsEveryMemberOfItsSchema(t *testing.T) {
	namesAre(t, "the members representationUploadSent writes", representationUploadSent, namesOfParts(representationUploadFields, false))

	whole := aFile()
	form, err := formOf(whole, routeUploadRepresentationSends, representationUploadFields, representationUploadSent)
	namesAre(t, "the parts of an upload that states everything", formSent(t, form, err), namesOfParts(representationUploadFields, false))
	least := whole
	least.Language, least.Instrument = nil, nil
	form, err = formOf(least, routeUploadRepresentationSends, representationUploadFields, representationUploadSent)
	namesAre(t, "the parts of an upload that states what it must", formSent(t, form, err), namesOfParts(representationUploadFields, true))
}

func TestAnAnchoredTextUploadSendsEveryMemberOfItsSchema(t *testing.T) {
	namesAre(t, "the members anchoredTextUploadSent writes", anchoredTextUploadSent, namesOfParts(anchoredTextUploadFields, false))

	job, err := api.ParseJobId("job-1")
	if err != nil {
		t.Fatal(err)
	}
	least := api.PutAnchoredTextRequest{File: api.ByteSourceOf([]byte(`{"declined":"encrypted"}`)), ContentChecksum: "cccc"}
	whole := least
	whole.Replaces, whole.JobId, whole.Attempt = new("aaaa"), &job, new(api.JobAttempt(2))
	whole.Language, whole.Instrument = new("en"), &[]api.Instrument{{Name: "gemma3:27b"}}
	form, err := formOf(whole, routeUploadRepresentationSends, anchoredTextUploadFields, anchoredTextUploadSent)
	namesAre(t, "the parts of an upload that states everything", formSent(t, form, err), namesOfParts(anchoredTextUploadFields, false))
	form, err = formOf(least, routeUploadRepresentationSends, anchoredTextUploadFields, anchoredTextUploadSent)
	namesAre(t, "the parts of an upload that states what it must", formSent(t, form, err), namesOfParts(anchoredTextUploadFields, true))
}

func TestAMessageUploadSendsEveryMemberOfItsSchema(t *testing.T) {
	namesAre(t, "the members messageUploadSent writes", messageUploadSent, namesOfParts(messageUploadFields, false))

	prior, err := api.ParseTurnId("t-1")
	if err != nil {
		t.Fatal(err)
	}
	run, err := api.ParseRunId("run-1")
	if err != nil {
		t.Fatal(err)
	}
	least := api.PutMessageRequest{Name: "In the hills", File: api.ByteSourceOf([]byte("It begins in the hills.")), Format: "text/markdown"}
	whole := least
	whole.PriorTurnId, whole.RunId, whole.Instrument = &prior, &run, &[]api.Instrument{{Name: "gemma3:27b"}}
	form, err := formOf(whole, routeUploadMessageSends, messageUploadFields, messageUploadSent)
	namesAre(t, "the parts of an upload that states everything", formSent(t, form, err), namesOfParts(messageUploadFields, false))
	form, err = formOf(least, routeUploadMessageSends, messageUploadFields, messageUploadSent)
	namesAre(t, "the parts of an upload that states what it must", formSent(t, form, err), namesOfParts(messageUploadFields, true))
}

func TestAGivenTextUploadSendsEveryMemberOfItsSchema(t *testing.T) {
	namesAre(t, "the members givenTextUploadSent writes", givenTextUploadSent, namesOfParts(givenTextUploadFields, false))

	given := api.PutGivenTextRequest{MadeAs: api.GivenTextKindInstructions, File: api.ByteSourceOf([]byte("Answer in one sentence."))}
	form, err := formOf(given, routeUploadGivenTextSends, givenTextUploadFields, givenTextUploadSent)
	sent := formSent(t, form, err)
	namesAre(t, "the parts of an upload", sent, namesOfParts(givenTextUploadFields, false))
	// It has no member it may leave out, so what it must state is all of it.
	namesAre(t, "the parts of an upload", sent, namesOfParts(givenTextUploadFields, true))
}
