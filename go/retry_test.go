package xynolog_test

// Trying again, held to the cases every SDK runs (retry/cases.json, read
// through protocoldata). retry_gen.go writes every rule of retry/rules.json,
// and the cases name each.

import (
	"sort"
	"testing"
	"time"

	xynolog "github.com/xynolog/sdk/go"
	"github.com/xynolog/sdk/go/api"
	"github.com/xynolog/sdk/go/internal/protocolroot"
	"github.com/xynolog/sdk/go/protocoldata"
)

// retryRow is what a rules row states, whichever rule's it is: the facts a
// rule is asked about, and whether it retries. A row that omits `keyed`
// states a request with no key; a follow row states the code the request
// failed with.
type retryRow struct {
	why, rule string
	facts     xynolog.RetryFacts
	retries   bool
}

func readRetryTable(t *testing.T) (rules []retryRow, waits []protocoldata.RetryCasesRetryAfterItem) {
	t.Helper()
	table := protocoldata.LoadRetryCases(protocolroot.Root)
	if len(table.Rules) == 0 || len(table.RetryAfter) == 0 {
		t.Fatal("the table states no rules or no waits: every test below would pass for the wrong reason")
	}
	for _, item := range table.Rules {
		switch {
		case item.Boot != nil:
			row := item.Boot
			rules = append(rules, retryRow{row.Why, row.Rule, xynolog.RetryFacts{Status: &row.Status}, row.Retries})
		case item.Job != nil:
			row := item.Job
			rules = append(rules, retryRow{row.Why, row.Rule, xynolog.RetryFacts{Status: &row.Status}, row.Retries})
		case item.Transport != nil:
			row := item.Transport
			keyed := row.Keyed != nil && *row.Keyed
			rules = append(rules, retryRow{row.Why, row.Rule, xynolog.RetryFacts{Status: row.Status, Method: row.Method, Keyed: keyed}, row.Retries})
		case item.Refresh != nil:
			row := item.Refresh
			rules = append(rules, retryRow{row.Why, row.Rule, xynolog.RetryFacts{Status: row.Status}, row.Retries})
		case item.Follow != nil:
			row := item.Follow
			code := api.RequestFailureCode(row.Code)
			rules = append(rules, retryRow{row.Why, row.Rule, xynolog.RetryFacts{Code: &code}, row.Retries})
		default:
			t.Fatal("a rules row of no rule the table's model states")
		}
	}
	return rules, table.RetryAfter
}

func keptRules() map[string]xynolog.RetryRule {
	kept := map[string]xynolog.RetryRule{}
	for _, rule := range xynolog.RetryRules() {
		kept[rule.Name] = rule
	}
	return kept
}

func TestTheCasesNameEveryRule(t *testing.T) {
	rows, _ := readRetryTable(t)
	stated := map[string]bool{}
	for _, row := range rows {
		stated[row.rule] = true
	}
	kept := keptRules()
	var missing []string
	for name := range stated {
		if _, isKept := kept[name]; !isKept {
			missing = append(missing, name)
		}
	}
	for name := range kept {
		if !stated[name] {
			missing = append(missing, name)
		}
	}
	sort.Strings(missing)
	if len(missing) > 0 {
		t.Fatalf("each rule is one the cases name and RetryRules keeps: %v", missing)
	}
}

func TestARuleAnswersAsTheTableDoes(t *testing.T) {
	rows, _ := readRetryTable(t)
	kept := keptRules()
	for _, row := range rows {
		rule := kept[row.rule]
		if got := rule.Retryable(row.facts); got != row.retries {
			t.Errorf("%s: %s retries %v; the table says %v", row.rule, row.why, got, row.retries)
		}
	}
}

func TestARetryAfterHeaderStatesTheWaitTheTableGives(t *testing.T) {
	_, waits := readRetryTable(t)
	for _, row := range waits {
		header := ""
		if row.Header != nil {
			header = *row.Header
		}
		wait, ok := xynolog.RetryAfter(header)
		switch {
		case row.Ms == nil && ok:
			t.Errorf("%s: %q states a wait of %v; the table says none", row.Why, header, wait)
		case row.Ms != nil && (!ok || wait != time.Duration(*row.Ms)*time.Millisecond):
			t.Errorf("%s: %q states %v (%v); the table says %d ms", row.Why, header, wait, ok, *row.Ms)
		}
	}
}

func TestJitterStaysBetweenHalfTheCapAndTheCap(t *testing.T) {
	for range 1000 {
		if wait := xynolog.EqualJitter(time.Second, nil); wait < 500*time.Millisecond || wait > time.Second {
			t.Fatalf("a jittered wait of %v, for a cap of 1s", wait)
		}
	}
}
