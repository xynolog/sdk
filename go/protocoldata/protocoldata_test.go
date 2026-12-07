package protocoldata_test

import (
	"encoding/json"
	"testing"

	"github.com/xynolog/sdk/go/internal/protocolroot"
	"github.com/xynolog/sdk/go/protocoldata"
)

// Every table reads, strictly, as its type: package api's or this package's,
// each written from Protocol's model.
func TestEveryTableReadsAsItsType(t *testing.T) {
	if len(protocoldata.Tables) == 0 {
		t.Fatal("protocoldata lists no table")
	}
	for _, table := range protocoldata.Tables {
		t.Run(table.Name, func(t *testing.T) {
			table.Load(protocolroot.Root)
		})
	}
}

// Every schema the catalog lists by its $id is JSON in the tree, and
// states that $id.
func TestEverySchemaIsWhereItsIdSays(t *testing.T) {
	if len(protocoldata.SchemaIDs) == 0 {
		t.Fatal("protocoldata lists no schema")
	}
	for _, id := range protocoldata.SchemaIDs {
		var stated struct {
			ID string `json:"$id"`
		}
		if err := json.Unmarshal(protocoldata.LoadSchema(protocolroot.Root, id), &stated); err != nil {
			t.Fatalf("%s: %v", id, err)
		}
		if stated.ID != id {
			t.Errorf("the schema of %s states the $id %s", id, stated.ID)
		}
	}
}

// Each OpenAPI document is JSON, and every case of each suite is.
func TestEachDocumentAndCaseIsJSON(t *testing.T) {
	for name, document := range map[string]json.RawMessage{
		"gateway":   protocoldata.LoadOpenapi(protocolroot.Root),
		"archivist": protocoldata.LoadArchivistOpenapi(protocolroot.Root),
	} {
		if !json.Valid(document) {
			t.Errorf("the %s's OpenAPI document is no JSON", name)
		}
	}
	for suite, cases := range map[string][]protocoldata.CorpusCase{
		"sdk":    protocoldata.LoadSdkSuite(protocolroot.Root),
		"worker": protocoldata.LoadWorkerSuite(protocolroot.Root),
	} {
		if len(cases) == 0 {
			t.Errorf("the %s suite has no case", suite)
		}
		for _, c := range cases {
			if !json.Valid(c.JSON) {
				t.Errorf("%s's case %s is no JSON", suite, c.Name)
			}
		}
	}
}
