package xynolog_test

// How a knowledge base and its principals are named, held to the tables every
// implementation runs, read through protocoldata: principals/cases.json for a
// person and a software agent, and kb-identity/cases.json for the knowledge
// base itself, of which the SDK runs every case that states a domain: reading
// a knowledge base's own configuration is the launcher's and the gateway's.

import (
	"testing"

	xynolog "github.com/xynolog/sdk/go"
	"github.com/xynolog/sdk/go/internal/protocolroot"
	"github.com/xynolog/sdk/go/protocoldata"
)

func TestAPersonIsNamedAsTheTableNamesOne(t *testing.T) {
	people := protocoldata.LoadPrincipalsCases(protocolroot.Root).People
	if len(people) < 8 {
		t.Fatalf("the table names %d people: a runner that reads too few passes on silence", len(people))
	}
	for _, row := range people {
		did, err := xynolog.PersonDid(row.Domain, row.Subject)
		if err != nil || did.String() != row.Did {
			t.Errorf("%s: PersonDid(%q, %q) = %q, %v; want %q", row.Why, row.Domain, row.Subject, did, err, row.Did)
		}
	}
}

func TestAnAgentIsNamedAsTheTableNamesOne(t *testing.T) {
	agents := protocoldata.LoadPrincipalsCases(protocolroot.Root).Agents
	if len(agents) < 5 {
		t.Fatalf("the table names %d agents: a runner that reads too few passes on silence", len(agents))
	}
	for _, row := range agents {
		did, err := xynolog.AgentDid(row.Domain, row.Subject)
		if err != nil || did.String() != row.Did {
			t.Errorf("%s: AgentDid(%q, %q) = %q, %v; want %q", row.Why, row.Domain, row.Subject, did, err, row.Did)
		}
	}
}

func TestAKnowledgeBaseIsNamedByItsDomain(t *testing.T) {
	ran := 0
	for _, row := range protocoldata.LoadKbIdentityCases(protocolroot.Root).Cases {
		if row.Domain == nil {
			continue
		}
		ran++
		if row.Did == nil || row.Resource == nil {
			t.Fatalf("%s: states a domain and no did or resource", row.Why)
		}
		did, err := xynolog.KbDid(*row.Domain)
		if err != nil || did.String() != *row.Did {
			t.Errorf("%s: KbDid(%q) = %q, %v; want %q", row.Why, *row.Domain, did, err, *row.Did)
		}
		if resource := xynolog.KbResource(*row.Domain); resource != *row.Resource {
			t.Errorf("%s: KbResource(%q) = %q, want %q", row.Why, *row.Domain, resource, *row.Resource)
		}
	}
	if ran < 5 {
		t.Fatalf("the table states %d knowledge bases with a domain: a runner that reads too few passes on silence", ran)
	}
}
