package xynolog_test

// What text a resource's bytes are, and what the readers of a resource's
// description answer, held to the tables every SDK runs, read through
// protocoldata: text/decode-cases.json (written by hand: what is said of a
// content type, of a media type whose text is not its bytes, of a label, of a
// byte-order mark and of malformed UTF-8 and UTF-16), text/encoding-cases.json
// (generated: every label of the Encoding Standard, every byte of each of its
// single-byte encodings, and some bytes of each other) and
// resources/reader-cases.json. A text case is read through a client, from
// bytes its content transport serves with the case's content type, as the
// Python and Rust runners read it.

import (
	"context"
	"encoding/hex"
	"encoding/json"
	"errors"
	"reflect"
	"strings"
	"testing"

	xynolog "github.com/xynolog/sdk/go"
	"github.com/xynolog/sdk/go/api"
	"github.com/xynolog/sdk/go/internal/protocolroot"
	"github.com/xynolog/sdk/go/internal/required"
	"github.com/xynolog/sdk/go/mediatypes"
	"github.com/xynolog/sdk/go/protocoldata"
	"github.com/xynolog/sdk/go/xynologtest"
)

func bytesOf(t *testing.T, hexadecimal string) []byte {
	t.Helper()
	data, err := hex.DecodeString(strings.ReplaceAll(hexadecimal, " ", ""))
	if err != nil {
		t.Fatalf("%q is not bytes in hexadecimal: %v", hexadecimal, err)
	}
	return data
}

// refusedNaming holds that err is the reader's refusal, a *TransportError
// whose code is error, and that it names what it refuses.
func refusedNaming(t *testing.T, why string, err error, named string) {
	t.Helper()
	var refusal *xynolog.TransportError
	if !errors.As(err, &refusal) {
		t.Errorf("%s: read, or failed as %v, and the table says it is refused, naming %q", why, err, named)
		return
	}
	if refusal.Code != api.TransportErrorCodeError || !strings.Contains(refusal.Message, named) {
		t.Errorf("%s: refused as %s %q, and the table says the refusal is an error naming %q", why, refusal.Code, refusal.Message, named)
	}
}

// reading is what a client reads of some bytes served with a content type:
// the resource's text as Browse.ResourceContent gives it, as the Python and
// Rust runners read it, through the client's content transport.
func reading(t *testing.T) func(data []byte, contentType string) (string, error) {
	t.Helper()
	made := xynologtest.NewTestClient(xynologtest.TestClientConfig{Timing: xynolog.DefaultClientTiming()})
	t.Cleanup(func() {
		made.Client.Close()
		made.Transport.Close()
	})
	resource := resourceOf(t, "res-1")
	return func(data []byte, contentType string) (string, error) {
		made.Content.Seed(resource, api.ResourceRepresentation{Data: data, ContentType: contentType})
		return made.Client.Browse.ResourceContent(context.Background(), resource)
	}
}

func TestAResourcesBytesAreTheTextTheTableSays(t *testing.T) {
	cases := protocoldata.LoadTextDecodeCases(protocolroot.Root).Cases
	if len(cases) < 90 {
		t.Fatalf("the table has %d cases: it was not read", len(cases))
	}
	readText := reading(t)
	read, refusedOf := 0, map[mediatypes.TextSource]bool{}
	for _, item := range cases {
		switch {
		case item.Text != nil:
			stated := item.Text
			read++
			text, err := readText(bytesOf(t, stated.Bytes), stated.ContentType)
			if err != nil {
				t.Errorf("%s: refused as %v, and the table says the text is %q", stated.Why, err, stated.Text)
			} else if text != stated.Text {
				t.Errorf("%s: read %q, and the table says %q", stated.Why, text, stated.Text)
			}
		case item.Refused != nil:
			stated := item.Refused
			refusedOf[mediatypes.TextSourceOf(stated.ContentType)] = true
			_, err := readText(bytesOf(t, stated.Bytes), stated.ContentType)
			refusedNaming(t, stated.Why, err, stated.Refused)
		default:
			t.Fatal("a case of no kind the table's model states")
		}
	}
	if read == 0 {
		t.Error("no case is a text")
	}
	// A refusal is of a charset, where the type is one that is decoded, or of
	// the type itself: the table has one whose text is derived from its
	// bytes, and one with no text.
	if !reflect.DeepEqual(refusedOf, map[mediatypes.TextSource]bool{mediatypes.TextSourceDecode: true, mediatypes.TextSourcePdfTextLayer: true, mediatypes.TextSourceNone: true}) {
		t.Errorf("the refusals are of types whose text comes from %v, and must be of each", refusedOf)
	}
}

func TestEveryLabelOfTheStandardNamesItsEncodingAndEveryByteIsItsCharacter(t *testing.T) {
	cases := protocoldata.LoadTextEncodingCases(protocolroot.Root).Cases
	if len(cases) == 0 {
		t.Fatal("the table has no case")
	}
	readText := reading(t)
	everyByte := make([]byte, 256)
	for i := range everyByte {
		everyByte[i] = byte(i)
	}
	singleByte, probed, refused, labels := 0, 0, 0, 0
	eachLabel := func(encoding string, named []string, check func(why, label, contentType string)) {
		for _, label := range named {
			labels++
			check(encoding+": "+label, label, "text/plain; charset="+label)
		}
	}
	for _, item := range cases {
		switch {
		case item.EveryByte != nil:
			stated := item.EveryByte
			singleByte++
			eachLabel(stated.Encoding, stated.Labels, func(why, _, contentType string) {
				if text, err := readText(everyByte, contentType); err != nil || text != stated.EveryByte {
					t.Errorf("%s: read %q (%v), and the table says %q", why, text, err, stated.EveryByte)
				}
			})
		case item.Bytes != nil:
			stated := item.Bytes
			probed++
			eachLabel(stated.Encoding, stated.Labels, func(why, _, contentType string) {
				if text, err := readText(bytesOf(t, stated.Bytes), contentType); err != nil || text != stated.Text {
					t.Errorf("%s: read %q (%v), and the table says %q", why, text, err, stated.Text)
				}
			})
		case item.Refused != nil:
			stated := item.Refused
			refused++
			eachLabel(stated.Encoding, stated.Labels, func(why, label, contentType string) {
				_, err := readText(everyByte, contentType)
				refusedNaming(t, why, err, label)
			})
		default:
			t.Fatal("a case of no kind the table's model states")
		}
	}
	if singleByte < 29 || probed == 0 || refused == 0 || labels < 180 {
		t.Errorf("the table was not read: %d single-byte encodings, %d probed, %d refused, %d labels", singleByte, probed, refused, labels)
	}
}

func TestEveryReaderOfAResourceGivesWhatTheTableSays(t *testing.T) {
	cases := protocoldata.LoadResourcesReaderCases(protocolroot.Root).Cases
	if len(cases) == 0 {
		t.Fatal("the table has no case")
	}
	shapes := map[string]bool{}
	for _, item := range cases {
		switch {
		case item.Refused != nil:
			stated := item.Refused
			reason := api.FrameRefusalReason(stated.Reason)
			shapes["refused, "+string(reason)] = true
			// What the SDK holds a resource to before it decodes it.
			_, fault, faulty := required.Read(stated.Resource, reflect.TypeFor[api.ResourceDescriptor]())
			if want := (api.Fault{Member: stated.Member, Reason: reason}); !faulty || fault != want {
				t.Errorf("%s: has the fault %+v (%v), and the table says it is refused for %+v", stated.Why, fault, faulty, want)
			}
			if stated.Member == "representations" && reason == api.FrameRefusalReasonMalformed {
				// A resource no reply brought can reach the readers, which refuse it.
				var resource api.ResourceDescriptor
				if err := json.Unmarshal(stated.Resource, &resource); err != nil {
					t.Fatalf("%s: the resource does not decode: %v", stated.Why, err)
				}
				_, _, err := xynolog.PrimaryRepresentation(resource)
				refusedNaming(t, stated.Why+": PrimaryRepresentation", err, "representation")
				_, _, err = xynolog.PrimaryMediaType(resource)
				refusedNaming(t, stated.Why+": PrimaryMediaType", err, "representation")
			}
		case item.Read != nil:
			stated := item.Read
			if _, fault, faulty := required.Read(stated.Resource, reflect.TypeFor[api.ResourceDescriptor]()); faulty {
				t.Errorf("%s: has the fault %+v, and the table says it has none", stated.Why, fault)
			}
			var resource api.ResourceDescriptor
			if err := json.Unmarshal(stated.Resource, &resource); err != nil {
				t.Fatalf("%s: the resource does not decode: %v", stated.Why, err)
			}
			representation, ok, err := xynolog.PrimaryRepresentation(resource)
			if err != nil {
				t.Errorf("%s: refused as %v, and the table says the resource is one", stated.Why, err)
			}
			switch {
			case stated.PrimaryRepresentation == nil && ok:
				t.Errorf("%s: a primary representation, and the table says there is none", stated.Why)
			case stated.PrimaryRepresentation != nil && !ok:
				t.Errorf("%s: no primary representation, and the table says there is one", stated.Why)
			case ok:
				written, err := json.Marshal(representation)
				if err != nil {
					t.Fatal(err)
				}
				if !sameJSON(t, written, stated.PrimaryRepresentation) {
					t.Errorf("%s: the primary representation is %s, and the table says %s", stated.Why, written, stated.PrimaryRepresentation)
				}
			}
			mediaType, ok, err := xynolog.PrimaryMediaType(resource)
			if err != nil || (stated.PrimaryMediaType == nil) == ok || (ok && mediaType != *stated.PrimaryMediaType) {
				t.Errorf("%s: the primary media type is (%q, %v), and the table says %v", stated.Why, mediaType, ok, stated.PrimaryMediaType)
			}
			if got := xynolog.ResourceEntityTypes(resource); !reflect.DeepEqual(got, stated.EntityTypes) {
				t.Errorf("%s: the entity types are %q, and the table says %q", stated.Why, got, stated.EntityTypes)
			}
			// What the cases must tell apart: one representation from a list of
			// them, a display from what is none, in a list wherever it is, a
			// resource with none, and a resource that states entity types from one
			// that states none.
			var representations any
			if err := json.Unmarshal(mustField(t, stated.Resource, "representations"), &representations); err != nil {
				t.Fatal(err)
			}
			switch listed := representations.(type) {
			case map[string]any:
				shapes["one"] = shapes["one"] || listed["rel"] == "display"
				shapes["one that is not the display"] = shapes["one that is not the display"] || listed["rel"] != "display"
			case []any:
				shapes["none"] = shapes["none"] || len(listed) == 0
				shapes["list"] = shapes["list"] || len(listed) > 1
				if len(listed) > 0 && listed[0].(map[string]any)["rel"] != "display" {
					shapes["the display is not the first"] = shapes["the display is not the first"] || stated.PrimaryRepresentation != nil
					shapes["no display"] = shapes["no display"] || stated.PrimaryRepresentation == nil
				}
			}
			shapes["entity types"] = shapes["entity types"] || len(stated.EntityTypes) > 0
			shapes["no entity types"] = shapes["no entity types"] || len(stated.EntityTypes) == 0
		default:
			t.Fatal("a case of no kind the table's model states")
		}
	}
	for _, shape := range []string{"one", "one that is not the display", "list", "none", "the display is not the first", "no display", "entity types", "no entity types", "refused, lacks", "refused, malformed"} {
		if !shapes[shape] {
			t.Errorf("the table lacks a case of a resource: %s", shape)
		}
	}
}

func mustField(t *testing.T, object json.RawMessage, name string) json.RawMessage {
	t.Helper()
	var fields map[string]json.RawMessage
	if err := json.Unmarshal(object, &fields); err != nil {
		t.Fatal(err)
	}
	field, ok := fields[name]
	if !ok {
		t.Fatalf("%s states no %s", object, name)
	}
	return field
}

func sameJSON(t *testing.T, a, b []byte) bool {
	t.Helper()
	var left, right any
	if err := json.Unmarshal(a, &left); err != nil {
		t.Fatal(err)
	}
	if err := json.Unmarshal(b, &right); err != nil {
		t.Fatal(err)
	}
	return reflect.DeepEqual(left, right)
}
