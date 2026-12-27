package xynolog

// What of following a job an outside test cannot reach: the stall a
// generation is allowed, and each verb's result union.

import (
	"encoding/json"
	"path"
	"slices"
	"strings"
	"testing"

	"github.com/xynolog/sdk/go/api"
	"github.com/xynolog/sdk/go/internal/protocolroot"
	"github.com/xynolog/sdk/go/internal/required"
	"github.com/xynolog/sdk/go/internal/timing"
	"github.com/xynolog/sdk/go/protocoldata"
)

func TestHowLongAGenerationMayBeSilentGrowsWithWhatWasAskedOfIt(t *testing.T) {
	for _, c := range []struct {
		name      string
		maxTokens *int
		wantMs    int64
	}{
		{"nothing stated", nil, timing.GenerationStallFloor.Milliseconds()},
		{"a short length", new(100), timing.GenerationStallFloor.Milliseconds()},
		{"a long length", new(4000), 300_000},
		{"a length below nothing", new(-5), timing.GenerationStallFloor.Milliseconds()},
	} {
		if got := generationStallDeadline(c.maxTokens).Milliseconds(); got != c.wantMs {
			t.Errorf("%s: a generation may be silent for %dms, want %dms", c.name, got, c.wantMs)
		}
	}
}

// Each verb's members are its result union's in the spec, and every verb has
// them: a member or a verb the spec gains fails here until the follower reads
// it.
func TestEachVerbsResultMembersAreTheSpecsUnion(t *testing.T) {
	var jobType struct {
		Enum []string `json:"enum"`
	}
	if err := json.Unmarshal(protocoldata.LoadSchema(protocolroot.Root, "https://xynolog.org/protocol/JobType.json"), &jobType); err != nil {
		t.Fatal(err)
	}
	verbs := jobType.Enum
	var read []string
	for verb := range resultMembers {
		read = append(read, string(verb))
	}
	slices.Sort(verbs)
	slices.Sort(read)
	if !slices.Equal(read, verbs) {
		t.Fatalf("the follower reads the results of %v; a job's verbs are %v", read, verbs)
	}
	for verb, members := range resultMembers {
		union := strings.ToUpper(string(verb[:1])) + string(verb[1:]) + "JobResult"
		var schema struct {
			OneOf []struct {
				Ref string `json:"$ref"`
			} `json:"oneOf"`
		}
		if err := json.Unmarshal(protocoldata.LoadSchema(protocolroot.Root, "https://xynolog.org/protocol/"+union+".json"), &schema); err != nil {
			t.Fatal(err)
		}
		var stated, named []string
		for _, member := range schema.OneOf {
			stated = append(stated, strings.TrimSuffix(path.Base(member.Ref), ".json"))
		}
		for _, member := range members {
			named = append(named, member.Name())
		}
		slices.Sort(stated)
		slices.Sort(named)
		if len(stated) == 0 || !slices.Equal(named, stated) {
			t.Errorf("the follower reads a %s job's result as one of %v; the spec's %s is one of %v", verb, named, union, stated)
		}
	}
}

// A verb's result has no discriminant: each of its members is told from the
// others by the members it alone requires, and a result that is not
// exactly one of the verb's is none: the other verb's among them.
func TestAResultIsReadAsExactlyOneOfItsVerbsMembers(t *testing.T) {
	for _, c := range []struct {
		name, result string
		mark, yield  bool
	}{
		{"a mark job's counts", `{"found":4,"persisted":3}`, true, false},
		{"the resource a yield job made", `{"resourceId":"res-new","resourceName":"Generated","truncated":false,"citations":0,"citationsDropped":0}`, false, true},
		{"what became of the text a yield job was to add", `{"anchoredText":"already-there"}`, false, true},
		{"a decline", `{"declined":true,"reason":"encrypted"}`, true, true},
		{"no member's required members", `{}`, false, false},
		{"half of a member's required members", `{"found":4,"resourceId":"res-new"}`, false, false},
		{"both members' required members", `{"found":4,"persisted":3,"resourceId":"res-new","resourceName":"Generated","truncated":false,"citations":0,"citationsDropped":0,"declined":true,"reason":"empty"}`, false, false},
		{"not an object", `"done"`, false, false},
	} {
		for verb, want := range map[api.JobType]bool{api.JobTypeMark: c.mark, api.JobTypeYield: c.yield} {
			if got := isVerbsResult(verb, []byte(c.result)); got != want {
				t.Errorf("%s: a %s job's result %s is read as its verb's: %v, want %v", c.name, verb, c.result, got, want)
			}
		}
	}
}

// What a type requires is what its schema requires: a payload lacking one is
// not read as that type.
func TestAPayloadIsReadAsATypeOnlyWhenItCarriesWhatTheTypeRequires(t *testing.T) {
	if _, ok := required.ReadAs[api.JobReportProgressCommand]([]byte(`{"jobId":"job-1","jobType":"mark","resourceId":"res-1","percentage":10}`)); !ok {
		t.Fatal("a progress report with what it requires is not read")
	}
	if _, ok := required.ReadAs[api.JobReportProgressCommand]([]byte(`{"jobId":"job-1","jobType":"mark","percentage":10}`)); ok {
		t.Fatal("a progress report with no resource is read")
	}
}
