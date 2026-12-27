package required

import (
	"encoding/json"
	"reflect"
	"strings"
	"testing"

	"github.com/xynolog/sdk/go/api"
)

// written is a struct of no schema, as the generator writes an object: an
// optional member with omitempty, a member that may be null as a pointer.
type written struct {
	Name     string          `json:"name"`
	Nickname *string         `json:"nickname"`
	Tags     []string        `json:"tags,omitempty"`
	Within   *nested         `json:"within,omitempty"`
	Skipped  string          `json:"-"`
	Items    []item          `json:"items,omitempty"`
	ByKey    map[string]item `json:"byKey,omitempty"`
}

type nested struct {
	Depth int `json:"depth"`
}

type item struct {
	Resource api.ResourceDescriptor `json:"resource"`
}

// lacks and malformed are the faults of each reason at member.
func lacks(member string) api.Fault {
	return api.Fault{Member: member, Reason: api.FrameRefusalReasonLacks}
}
func malformed(member string) api.Fault {
	return api.Fault{Member: member, Reason: api.FrameRefusalReasonMalformed}
}

// none is no fault.
var none = api.Fault{}

func faults(t *testing.T, generated reflect.Type, text string, want api.Fault) {
	t.Helper()
	_, fault, faulty := Read([]byte(text), generated)
	if faulty != (want != none) || fault != want {
		t.Errorf("%s has the fault %+v (%v), not %+v", text, fault, faulty, want)
	}
}

func TestWhatATypeOfNoSchemaRequiresIsReadFromTheType(t *testing.T) {
	generated := reflect.TypeFor[written]()
	for text, want := range map[string]api.Fault{
		`{"nickname":null}`:                                   lacks("name"),
		`{"name":null,"nickname":"n"}`:                        lacks("name"),
		`{"name":"a"}`:                                        lacks("nickname"),
		`{"name":"a","nickname":null}`:                        none,
		`{"name":"a","nickname":"n","tags":null}`:             malformed("tags"),
		`{"name":"a","nickname":null,"within":{}}`:            lacks("within.depth"),
		`{"name":7,"nickname":null}`:                          malformed("name"),
		`{"name":"a","nickname":7}`:                           malformed("nickname"),
		`{"name":"a","nickname":null,"tags":[1]}`:             malformed("tags"),
		`{"name":"a","nickname":null,"tags":[null]}`:          malformed("tags"),
		`{"name":"a","nickname":null,"within":{"depth":1.5}}`: malformed("within.depth"),
		`{"name":"a","nickname":null,"within":{"depth":2.0}}`: none,
		`"a"`: malformed(""),
		`{"name":"a","nickname":null,"items":[{"resource":{"@context":"c","@id":"r","name":"n"}}]}`:     lacks("items.resource.representations"),
		`{"name":"a","nickname":null,"byKey":{"k":{"resource":{"@context":"c","@id":"r","name":"n"}}}}`: lacks("byKey.resource.representations"),
		`{"name":"a","nickname":null,"byKey":{"k":null}}`:                                               malformed("byKey"),
	} {
		faults(t, generated, text, want)
	}
}

func TestWhatATypeOfASchemaRequiresIsItsSchemas(t *testing.T) {
	resource := reflect.TypeFor[api.ResourceDescriptor]()
	for text, want := range map[string]api.Fault{
		`{"@id":"r","name":"n","representations":[]}`:                                                                                      lacks("@context"),
		`{"@context":"c","@id":"r","name":"n","representations":[]}`:                                                                       none,
		`{"@context":"c","@id":"r","name":null,"representations":[]}`:                                                                      lacks("name"),
		`{"@context":"c","@id":"r","name":7,"representations":[]}`:                                                                         malformed("name"),
		`{"@context":"c","@id":"r","name":"n","representations":"text"}`:                                                                   malformed("representations"),
		`{"@context":"c","@id":"r","name":"n","representations":[null]}`:                                                                   malformed("representations"),
		`{"@context":"c","@id":"r","name":"n","representations":{}}`:                                                                       lacks("representations.mediaType"),
		`{"@context":"c","@id":"r","name":"n","representations":[{}]}`:                                                                     lacks("representations.mediaType"),
		`{"@context":"c","@id":"r","name":"n","representations":[{"mediaType":"text/plain","byteSize":1.5}]}`:                              malformed("representations.byteSize"),
		`{"@context":"c","@id":"r","name":"n","representations":[],"wasAttributedTo":{"@type":"Software"}}`:                                lacks("wasAttributedTo.@id"),
		`{"@context":"c","@id":"r","name":"n","representations":[],"wasAttributedTo":{"@type":"Software","@id":"s","model":"m"}}`:          malformed("wasAttributedTo.model"),
		`{"@context":"c","@id":"r","name":"n","representations":[],"wasAttributedTo":[{"@type":"Person","@id":"p"},{"@type":"Software"}]}`: lacks("wasAttributedTo.@id"),
		`{"@context":"c","@id":"r","name":"n","representations":[],"wasAttributedTo":{"@type":"Person","@id":"p"}}`:                        none,
		`{"@context":"c","@id":"r","name":"n","representations":[],"wasAttributedTo":"a person"}`:                                          malformed("wasAttributedTo"),
		`{"@context":1998,"@id":"r","representations":[]}`:                                                                                 lacks("name"),
		`"a resource"`: malformed(""),
	} {
		faults(t, resource, text, want)
	}
	// A member that may be null may hold null, and must still be stated.
	user := reflect.TypeFor[api.UserResponse]()
	faults(t, user, `{"did":"did:web:example.org:users:a","domain":"example.org","email":null,"name":null,"image":null}`, none)
	faults(t, user, `{"did":"did:web:example.org:users:a","domain":"example.org","email":null,"name":null}`, lacks("image"))
	faults(t, user, `{"did":"did:web:example.org:users:a","domain":"example.org","email":null,"name":null,"image":5}`, malformed("image"))
	// Each part of a composite requires what it requires.
	failed := reflect.TypeFor[api.GatherFailed]()
	faults(t, failed, `{"message":"no context"}`, lacks("annotationId"))
	// A map's values each carry what theirs requires.
	profiles := reflect.TypeFor[api.BrowseProfilesResult]()
	faults(t, profiles, `{"response":{"profiles":{"did:web:example.org:users:a":{}}}}`, lacks("response.profiles.name"))
}

// faultsAs holds the JSON text to the shape written as the table writes one.
func faultsAs(t *testing.T, written string, text string, want api.Fault) {
	t.Helper()
	var s shape
	var value any
	if err := json.Unmarshal([]byte(written), &s); err != nil {
		t.Fatalf("%s is no shape: %v", written, err)
	}
	if err := json.Unmarshal([]byte(text), &value); err != nil {
		t.Fatalf("%s is no JSON: %v", text, err)
	}
	fault, _, faulty := faultOf(&s, value, "")
	if faulty != (want != none) || fault != want {
		t.Errorf("%s as %s has the fault %+v (%v), not %+v", text, written, fault, faulty, want)
	}
}

func TestAValueIsOneOfItsValuesOfItsFormAndOfItsSize(t *testing.T) {
	values := `{"kinds":["string","integer"],"enum":["mark",2]}`
	faultsAs(t, values, `"mark"`, none)
	faultsAs(t, values, `2.0`, none)
	faultsAs(t, values, `"yield"`, malformed(""))
	faultsAs(t, values, `3`, malformed(""))

	anyThenDigits := `{"kinds":["string","null"],"pattern":[{"of":[[0,9],[11,12],[14,8231],[8234,1114111]],"min":1},{"of":[[45,45]],"min":1,"max":1},{"of":[[48,57]],"min":1}]}`
	faultsAs(t, anyThenDigits, `"p-a-1-2"`, none)
	faultsAs(t, anyThenDigits, `"\ud83d\ude00-1"`, none)
	faultsAs(t, anyThenDigits, `null`, none)
	faultsAs(t, anyThenDigits, `"p-"`, malformed(""))
	faultsAs(t, anyThenDigits, `"\n-1"`, malformed(""))

	twoOrThree := `{"kinds":["string"],"minLength":2,"maxLength":3}`
	faultsAs(t, twoOrThree, `"\ud83d\ude00\ud83d\ude00"`, none)
	faultsAs(t, twoOrThree, `"\ud83d\ude00"`, malformed(""))
	faultsAs(t, twoOrThree, `"abcd"`, malformed(""))

	unit := `{"kinds":["number"],"minimum":0,"maximum":1}`
	faultsAs(t, unit, `0`, none)
	faultsAs(t, unit, `1`, none)
	faultsAs(t, unit, `-0.5`, malformed(""))
	faultsAs(t, unit, `1.5`, malformed(""))

	oneOrTwo := `{"kinds":["array"],"minItems":1,"maxItems":2}`
	faultsAs(t, oneOrTwo, `[1]`, none)
	faultsAs(t, oneOrTwo, `[]`, malformed(""))
	faultsAs(t, oneOrTwo, `[1,2,3]`, malformed(""))
}

func TestAClosedObjectCarriesNoMemberItDoesNotName(t *testing.T) {
	closed := `{"kinds":["object"],"required":["a"],"members":{"a":{"kinds":["string"]}},"closed":["a"]}`
	faultsAs(t, closed, `{"a":"x"}`, none)
	faultsAs(t, closed, `{"b":1}`, lacks("a"))
	faultsAs(t, closed, `{"a":1,"b":1}`, malformed("a"))
	faultsAs(t, closed, `{"a":"x","z":1,"b":1}`, malformed("b"))
	faultsAs(t, closed, `{"a":"x","\ud83d\ude00":1,"\uff61":1}`, malformed("\uff61"))
	faultsAs(t, `{"kinds":["object"],"closed":[]}`, `{}`, none)
	faultsAs(t, `{"kinds":["object"],"closed":[]}`, `{"x":1}`, malformed("x"))
}

// A pattern's group is one of its alternatives, repeated as often as it
// says; a text is of the pattern when some reading of it takes all of it.
func TestAPatternsGroupIsOneOfItsAlternatives(t *testing.T) {
	letter := `{"of":[[97,122]],"min":1,"max":1}`
	anything := `{"of":[[0,1114111]],"min":0}`
	method := `{"kinds":["string"],"pattern":[{"either":[[{"of":[[71,71]],"min":1,"max":1},{"of":[[69,69]],"min":1,"max":1},{"of":[[84,84]],"min":1,"max":1}],[{"of":[[80,80]],"min":1,"max":1},{"of":[[79,79]],"min":1,"max":1},{"of":[[83,83]],"min":1,"max":1},{"of":[[84,84]],"min":1,"max":1}]],"min":1,"max":1},{"of":[[32,32]],"min":1,"max":1},{"of":[[47,47]],"min":1,"max":1},` + anything + `]}`
	faultsAs(t, method, `"GET /"`, none)
	faultsAs(t, method, `"POST /kb/x"`, none)
	faultsAs(t, method, `"PUT /"`, malformed(""))
	faultsAs(t, method, `"GET"`, malformed(""))

	kebab := `{"kinds":["string"],"pattern":[{"of":[[97,122]],"min":1},{"either":[[{"of":[[45,45]],"min":1,"max":1},{"of":[[97,122]],"min":1}]],"min":0}]}`
	faultsAs(t, kebab, `"a"`, none)
	faultsAs(t, kebab, `"one-two-three"`, none)
	faultsAs(t, kebab, `"one--two"`, malformed(""))
	faultsAs(t, kebab, `"one-"`, malformed(""))
	// Longer than a reader that calls itself for each repetition reads.
	faultsAs(t, kebab, `"a`+strings.Repeat("-b", 100_000)+`"`, none)
	faultsAs(t, kebab, `"a`+strings.Repeat("-b", 100_000)+`-"`, malformed(""))

	twoOrThreeLetters := `{"kinds":["string"],"pattern":[{"either":[[` + letter + `]],"min":2,"max":3}]}`
	faultsAs(t, twoOrThreeLetters, `"ab"`, none)
	faultsAs(t, twoOrThreeLetters, `"abc"`, none)
	faultsAs(t, twoOrThreeLetters, `"a"`, malformed(""))
	faultsAs(t, twoOrThreeLetters, `"abcd"`, malformed(""))

	var s shape
	if err := json.Unmarshal([]byte(`{"pattern":[{"of":[[97,97]],"either":[],"min":1}]}`), &s); err == nil {
		t.Error("a term that is both a step and a group was read")
	}
	if err := json.Unmarshal([]byte(`{"pattern":[{"of":[[97,97]],"min":1,"times":2}]}`), &s); err == nil {
		t.Error("a term with a part no reader knows was read")
	}
}

// An object carries no set of notAll whole, a member that holds null being
// carried; carries at least minMembers members and at most maxMembers; and
// names each of its members as names says.
func TestAnObjectsMembersAreHeldTogether(t *testing.T) {
	either := `{"kinds":["object"],"notAll":[["port","external"]]}`
	faultsAs(t, either, `{"port":1}`, none)
	faultsAs(t, either, `{"external":"x"}`, none)
	faultsAs(t, either, `{"port":1,"external":"x"}`, malformed(""))
	faultsAs(t, either, `{"port":1,"external":null}`, malformed(""))

	some := `{"kinds":["object"],"minMembers":1}`
	faultsAs(t, some, `{"a":1}`, none)
	faultsAs(t, some, `{}`, malformed(""))

	few := `{"kinds":["object"],"maxMembers":1}`
	faultsAs(t, few, `{}`, none)
	faultsAs(t, few, `{"a":1}`, none)
	faultsAs(t, few, `{"a":1,"b":null}`, malformed(""))

	lower := `{"kinds":["object"],"names":{"kinds":["string"],"pattern":[{"of":[[97,122]],"min":1}]}}`
	faultsAs(t, lower, `{"ab":1,"cd":2}`, none)
	faultsAs(t, lower, `{"ab":1,"Cd":2,"X":3}`, malformed("Cd"))

	ordered := `{"kinds":["object"],"required":["a"],"names":{"kinds":["string"],"pattern":[{"of":[[97,122]],"min":1}]},"notAll":[["a","b"]]}`
	faultsAs(t, ordered, `{"B":1}`, lacks("a"))
	faultsAs(t, ordered, `{"a":1,"B":1}`, malformed("B"))
	faultsAs(t, ordered, `{"a":1,"b":1}`, malformed(""))
}

// readsAs reads the JSON text as the shape written as the table writes one.
func readsAs(t *testing.T, written string, text string) (string, api.Fault, bool) {
	t.Helper()
	var s shape
	var value any
	if err := json.Unmarshal([]byte(written), &s); err != nil {
		t.Fatalf("%s is no shape: %v", written, err)
	}
	if err := json.Unmarshal([]byte(text), &value); err != nil {
		t.Fatalf("%s is no JSON: %v", text, err)
	}
	read, fault, faulty := readOf(&s, []byte(text), value)
	return string(read), fault, faulty
}

// A member that holds a text none of its recognized texts is left out of what
// is read, wherever it is, and the rest is read as it was written; one that
// holds no text is malformed.
func TestAMemberHoldingATextItDoesNotRecognizeIsLeftOutOfWhatIsRead(t *testing.T) {
	coded := `{"kinds":["object"],"members":{"code":{"kinds":["string"],"recognized":["not-found"]},"n":{"kinds":["number"]}}}`
	for _, c := range []struct{ why, shape, text, read string }{
		{"a text it does not recognize", coded, `{"code":"later","n":1.0}`, `{"n":1.0}`},
		{"a text it recognizes", coded, `{"code":"not-found","n":1.0}`, `{"code":"not-found","n":1.0}`},
		{"within each item of a list", `{"kinds":["array"],"items":` + coded + `}`, `[{"code":"not-found"},{"code":"later","n":2}]`, `[{"code":"not-found"},{"n":2}]`},
		{
			"read as a variant that has a fault, and kept by the variant that has none",
			`{"oneOf":[{"kinds":["object"],"members":{"code":{"kinds":["string"],"recognized":["not-found"]}},"closed":["code"]},{"kinds":["object"]}]}`,
			`{"code":"later","more":1}`, `{"code":"later","more":1}`,
		},
	} {
		read, fault, faulty := readsAs(t, c.shape, c.text)
		if faulty || read != c.read {
			t.Errorf("%s: %s is read as %s (%+v, %v), not %s", c.why, c.text, read, fault, faulty, c.read)
		}
	}
	if _, fault, _ := readsAs(t, coded, `{"code":7}`); fault != malformed("code") {
		t.Errorf("a code that is no text has the fault %+v", fault)
	}
}

func TestAFramePayloadIsHeldToItsShapeWithoutTheStampsItsChannelDoesNotDeclare(t *testing.T) {
	request := reflect.TypeFor[api.BrowseProfilesRequest]()
	stamped := []byte(`{"dids":["did:web:example.org:users:a"],"_userId":"did:web:example.org:users:b","_roles":["admin"]}`)
	if _, fault, faulty := ReadFramePayload(stamped, request, nil); faulty {
		t.Errorf("a payload with the gateway's stamps has the fault %+v", fault)
	}
	if _, fault, _ := Read(stamped, request); fault != malformed("_roles") {
		t.Errorf("a reply that carries what a closed object does not name has the fault %+v", fault)
	}
	more := []byte(`{"dids":["did:web:example.org:users:a"],"more":1}`)
	if _, fault, _ := ReadFramePayload(more, request, nil); fault != malformed("more") {
		t.Errorf("a payload that carries what a closed object does not name has the fault %+v", fault)
	}
	// A stamp its channel declares is the payload's, and held to its shape.
	checkpoint := reflect.TypeFor[api.JobCheckpointCommand]()
	emitted := []byte(`{"jobId":"job-1","completedUnits":[],"_userId":7,"_roles":["admin"]}`)
	if _, fault, _ := ReadFramePayload(emitted, checkpoint, []string{"_userId"}); fault != malformed("_userId") {
		t.Errorf("a payload whose declared stamp is no text has the fault %+v", fault)
	}
}

func TestATypeWrappingOneOfASchemaHoldsItToTheSchema(t *testing.T) {
	type response[T any] struct {
		Response T `json:"response"`
	}
	faults(t, reflect.TypeFor[response[api.JobCancelResult]](), `{}`, lacks("response"))
	faults(t, reflect.TypeFor[response[api.JobCancelResult]](), `{"response":{}}`, lacks("response.cancelled"))
	faults(t, reflect.TypeFor[response[api.JobCancelResult]](), `{"response":{"cancelled":"yes"}}`, malformed("response.cancelled"))
	faults(t, reflect.TypeFor[response[api.JobCancelResult]](), `{"response":{"cancelled":true}}`, none)
}

func TestAPayloadIsReadAsATypeOnlyWhenItHasNoFault(t *testing.T) {
	if read, ok := ReadAs[written]([]byte(`{"name":"a","nickname":null}`)); !ok || read.Name != "a" {
		t.Errorf("a payload with what written requires reads as %+v, %v", read, ok)
	}
	for _, text := range []string{`{"name":"a"}`, `"a"`, `null`, `[]`, `{"name":null,"nickname":null}`, `{"name":7,"nickname":null}`} {
		if _, ok := ReadAs[written]([]byte(text)); ok {
			t.Errorf("%s is read as a written", text)
		}
	}
}

// Every component a shape refers to is in the table, and every variant a
// discriminator names is among its union's.
func TestTheTableNamesNothingItLacks(t *testing.T) {
	var held func(name string, s *shape)
	held = func(name string, s *shape) {
		if s == nil {
			return
		}
		if s.Ref != "" && schemas()[s.Ref] == nil {
			t.Errorf("%s refers to %s, which the table lacks", name, s.Ref)
		}
		for _, member := range s.Members {
			held(name, member)
		}
		held(name, s.Items)
		held(name, s.Values)
		for _, one := range s.OneOf {
			held(name, one)
		}
		if s.Discriminator != nil {
			for value, at := range s.Discriminator.Mapping {
				if at < 0 || at >= len(s.OneOf) {
					t.Errorf("%s: its discriminator names %q a variant it does not have", name, value)
				}
			}
		}
		for _, part := range s.AllOf {
			held(name, part)
		}
	}
	if len(schemas()) == 0 {
		t.Fatal("the table holds no schema")
	}
	for name, s := range schemas() {
		held(name, s)
	}
}

func TestMalformedGeneratedSchemasFailLoudly(t *testing.T) {
	defer func() {
		failure := recover()
		message, ok := failure.(string)
		if !ok || !strings.Contains(message, "schemas_gen.json is not what codegen/lib/required writes:") {
			t.Fatalf("malformed generated table must identify its source, got %v", failure)
		}
	}()
	readSchemas([]byte(`{"schemas":`))
}

func TestReadingGeneratedSchemasPreservesRequiredMembers(t *testing.T) {
	table := readSchemas([]byte(`{"schemas":{"Example":{"required":["name"]}}}`))
	if len(table) != 1 || table["Example"] == nil || !reflect.DeepEqual(table["Example"].Required, []string{"name"}) {
		t.Fatalf("generated required members were not read: %#v", table)
	}
}

// Received or stored text is no JSON when it holds a number past the greatest
// double or a raw character below U+0020 in a string, wherever it holds it.
func TestTextHoldingANumberNoDoubleHoldsOrARawControlIsNoJSON(t *testing.T) {
	for _, text := range []string{
		`{"a":[1,{"b":1e400}]}`,
		`{"a":-1e400}`,
		`{"a":1` + strings.Repeat("0", 399) + `}`,
		`{"a":1e9223372036854775808}`,
		"{\"a\":\"x\x01y\"}",
		"{\"x\x1fy\":1}",
		"{\"a\":\"x\ny\"}",
		`{"a":`,
	} {
		if NotJSON([]byte(text)) == nil {
			t.Errorf("%q is read as JSON", text)
		}
	}
	for _, text := range []string{
		`{"a":1.7976931348623157e308}`,
		`{"a":1e-9223372036854775809}`,
		"{\"a\":\"x\x7fy\"}",
		`{"a":"x\u0001y"}`,
	} {
		if err := NotJSON([]byte(text)); err != nil {
			t.Errorf("%q is read as no JSON: %v", text, err)
		}
	}
	if _, read := ReadAs[map[string]any]([]byte(`{"a":1,"b":1e400}`)); read {
		t.Error("a value holding a number no double holds is read")
	}
}
