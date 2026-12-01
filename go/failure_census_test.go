package xynolog

// DelegationFailure and RequestFailure are sealed by hand, and the types that
// implement each restate the vocabularies Protocol's DelegationFailureCode and
// RequestFailureCode are made of (their x-xynolog-codes). This census holds
// each vocabulary of a union to exactly one type that carries its every code,
// and the types that implement the union to those, so a vocabulary either side
// gains or loses fails.

import (
	"encoding/json"
	"maps"
	"os"
	"reflect"
	"regexp"
	"slices"
	"strings"
	"testing"

	"github.com/xynolog/sdk/go/api"
)

var delegationFailureCarriers = map[string]func(code string) DelegationFailure{
	"job":        func(code string) DelegationFailure { return &JobError{Code: api.JobErrorCode(code)} },
	"busRequest": func(code string) DelegationFailure { return &BusRequestError{Code: api.BusRequestErrorCode(code)} },
	"transport":  func(code string) DelegationFailure { return &TransportError{Code: api.TransportErrorCode(code)} },
}

var requestFailureCarriers = map[string]func(code string) RequestFailure{
	"busRequest": func(code string) RequestFailure { return &BusRequestError{Code: api.BusRequestErrorCode(code)} },
	"transport":  func(code string) RequestFailure { return &TransportError{Code: api.TransportErrorCode(code)} },
}

func TestEachVocabularyOfAFailureUnionIsCarriedByExactlyOneOfItsTypes(t *testing.T) {
	implementers := implementersOf(t)
	heldToUnion(t, "DelegationFailureCode", delegationFailureCarriers,
		func(failure DelegationFailure) string { return string(failure.DelegationFailureCode()) },
		implementers["delegationFailure"])
	heldToUnion(t, "RequestFailureCode", requestFailureCarriers,
		func(failure RequestFailure) string { return string(failure.RequestFailureCode()) },
		implementers["RequestFailureCode"])
}

func heldToUnion[F any](t *testing.T, union string, carriers map[string]func(code string) F, code func(F) string, implementers []string) {
	t.Helper()
	vocabularies := readSpec[struct {
		Codes []string `json:"x-xynolog-codes"`
	}](t, "client", "types", union+".json").Codes
	slices.Sort(vocabularies)
	carried := slices.Sorted(maps.Keys(carriers))
	if !slices.Equal(vocabularies, carried) {
		t.Fatalf("%s is made of %v; its failures carry %v", union, vocabularies, carried)
	}

	tables := readSpec[map[string]json.RawMessage](t, "errors", "codes.json")
	var types []string
	for _, vocabulary := range vocabularies {
		var table struct {
			Codes []struct {
				Code string `json:"code"`
			} `json:"codes"`
		}
		if err := json.Unmarshal(tables[vocabulary], &table); err != nil {
			t.Fatalf("codes.json's %s: %v", vocabulary, err)
		}
		if len(table.Codes) == 0 {
			t.Fatalf("codes.json states no codes of %s", vocabulary)
		}
		for _, stated := range table.Codes {
			failure := carriers[vocabulary](stated.Code)
			if got := code(failure); got != stated.Code {
				t.Errorf("%s's %s carrier gives %q as %s %q", union, vocabulary, got, union, stated.Code)
			}
		}
		carrier := reflect.TypeOf(carriers[vocabulary]("")).Elem().Name()
		if slices.Contains(types, carrier) {
			t.Errorf("%s carries two of %s's vocabularies", carrier, union)
		}
		types = append(types, carrier)
	}
	slices.Sort(types)
	if !slices.Equal(types, implementers) {
		t.Fatalf("%s is implemented by %v; its vocabularies are carried by %v", union, implementers, types)
	}
}

// implementersOf is the types of this package's own source that declare each
// method that seals a failure union, by the method's name.
func implementersOf(t *testing.T) map[string][]string {
	t.Helper()
	declares := regexp.MustCompile(`(?m)^func \((?:\w+ )?\*(\w+)\) (delegationFailure|RequestFailureCode)\(\)`)
	entries, err := os.ReadDir(".")
	if err != nil {
		t.Fatal(err)
	}
	implementers := map[string][]string{}
	for _, entry := range entries {
		name := entry.Name()
		if entry.IsDir() || !strings.HasSuffix(name, ".go") || strings.HasSuffix(name, "_test.go") {
			continue
		}
		source, err := os.ReadFile(name)
		if err != nil {
			t.Fatal(err)
		}
		for _, match := range declares.FindAllStringSubmatch(string(source), -1) {
			implementers[match[2]] = append(implementers[match[2]], match[1])
		}
	}
	for _, types := range implementers {
		slices.Sort(types)
	}
	return implementers
}
