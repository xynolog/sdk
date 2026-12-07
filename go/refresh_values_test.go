package xynolog

// What each live query's cache holds, against client/refresh.json: every
// query of the table is a live query of the client's, whose cache holds the
// type refresh_gen.go generates from the query's `value` (queryCaches does not
// compile otherwise), and a persisted query's cache is keyed as its `per`
// says.

import (
	"maps"
	"reflect"
	"slices"
	"testing"

	"github.com/xynolog/sdk/go/api"
	"github.com/xynolog/sdk/go/internal/protocolroot"
	"github.com/xynolog/sdk/go/protocoldata"
)

// keptKeys is the type of a persisted query's keys, by what the refresh
// table says it is kept per; absent, the knowledge base has one.
var keptKeys = map[string]reflect.Type{
	"resource":   reflect.TypeFor[api.ResourceId](),
	"annotation": reflect.TypeFor[api.AnnotationId](),
	"":           reflect.TypeFor[whole](),
}

// refreshQuery is what a query of the refresh table states, whichever kind
// of live query it is: its name, what it is kept per ("" when it states
// none), and whether it is persisted.
type refreshQuery struct {
	name      CacheQuery
	per       string
	persisted bool
}

// refreshPer is what a query is kept per, or "" when it states none.
func refreshPer[P ~string](per *P) string {
	if per == nil {
		return ""
	}
	return string(*per)
}

func refreshTableQueries(t *testing.T) []refreshQuery {
	t.Helper()
	items := protocoldata.LoadClientRefresh(protocolroot.Root).Queries
	if len(items) == 0 {
		t.Fatal("the refresh table states no queries")
	}
	var queries []refreshQuery
	for _, item := range items {
		member, err := item.Member()
		if err != nil {
			t.Fatal(err)
		}
		switch query := member.(type) {
		case api.ClientRefreshQueriesItemAsks:
			queries = append(queries, refreshQuery{CacheQuery(query.Name), refreshPer(query.Per), query.Persisted != nil && bool(*query.Persisted)})
		case api.ClientRefreshQueriesItemReads:
			queries = append(queries, refreshQuery{CacheQuery(query.Name), refreshPer(query.Per), query.Persisted != nil && bool(*query.Persisted)})
		default:
			t.Fatalf("a query of no kind the table's model states: %T", member)
		}
	}
	return queries
}

func TestEachLiveQuerysCacheHoldsTheValueTheRefreshTableNames(t *testing.T) {
	queries := refreshTableQueries(t)
	var named []CacheQuery
	for _, query := range queries {
		named = append(named, query.name)
	}
	if got, want := slices.Sorted(maps.Keys(queryCaches)), slices.Sorted(slices.Values(named)); !slices.Equal(got, want) {
		t.Fatalf("Go's live queries are %v; the refresh table's are %v", got, want)
	}
	// Of a client that holds nothing: only the types of its caches are read.
	unheld := new(live)
	for _, query := range queries {
		if !query.persisted {
			continue
		}
		key, ok := keptKeys[query.per]
		if !ok {
			t.Errorf("%s is persisted, kept per %q, which no kept document's key is", query.name, query.per)
			continue
		}
		if got := queryCaches[query.name](unheld).keyType(); got != key {
			t.Errorf("%s's cache is keyed by %s; the table keeps it per %q, a %s", query.name, got, query.per, key)
		}
	}
}
