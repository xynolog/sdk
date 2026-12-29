package xynolog

// What a client keeps of its queries and of its stream, against
// session/cache-cases.json. Each case runs through the client's own live
// queries, which keep their caches for one person over a storage in memory,
// under the keys session/stored.json gives: what a load keeps of a document
// stored there, what a save writes, what a save the storage refused leaves
// owed, and what a load of the places keeps.

import (
	"encoding/json"
	"errors"
	"maps"
	"reflect"
	"slices"
	"strconv"
	"sync/atomic"
	"testing"
	"testing/synctest"

	"github.com/xynolog/sdk/go/internal/protocolroot"
	"github.com/xynolog/sdk/go/protocoldata"
)

// casesKb is the knowledge base the cases' caches and places are kept for.
const casesKb = "kb"

// casesPerson is the key of the person the cases' caches and places are kept
// for.
var casesPerson = PersonKey("did:web:kb.example.org:users:jo%40example.org")

// storedBeforeLoad is what a row keeps under its key before the load: stored
// as its JSON text, or text as it is.
func storedBeforeLoad(t *testing.T, stored json.RawMessage, text *string) string {
	t.Helper()
	switch {
	case stored != nil && text == nil:
		return string(stored)
	case stored == nil && text != nil:
		return *text
	}
	t.Fatal("the case states not one of stored and storedText")
	return ""
}

// cacheEntry is an entry as the table states it: its key as the document
// writes it, and its value, each as JSON text.
type cacheEntry struct{ key, value string }

// cacheEntryOf is an entry of key and value, each as its JSON text.
func cacheEntryOf(t *testing.T, key string, value any) cacheEntry {
	t.Helper()
	return cacheEntry{textOf(t, key), textOf(t, value)}
}

// cacheCase is what a cases row states, whichever query's it is: what is
// kept under the query's key before the load (stored or storedText), and the
// entries the load keeps.
type cacheCase struct {
	name       string
	query      CacheQuery
	stored     json.RawMessage
	storedText *string
	kept       []cacheEntry
}

// cacheWrite is what a writes or refusedWrites row states, whichever query's
// it is: what the cache holds once its answers came, and the document the
// save writes, as the table states it and its entries.
type cacheWrite struct {
	name    string
	query   CacheQuery
	held    []cacheEntry
	written any
	entries []cacheEntry
}

// cacheCaseTable is what session/cache-cases.json states, its rows read as
// the tests ask them.
type cacheCaseTable struct {
	cases         []cacheCase
	writes        []cacheWrite
	refusedWrites []cacheWrite
	places        []protocoldata.SessionCacheCasesPlacesItem
}

func readCacheCases(t *testing.T) cacheCaseTable {
	t.Helper()
	table := protocoldata.LoadSessionCacheCases(protocolroot.Root)
	if len(table.Cases) == 0 || len(table.Writes) == 0 || len(table.RefusedWrites) == 0 || len(table.Places) == 0 {
		t.Fatal("the table states no cases, writes, refused writes or places: it was not read")
	}
	read := cacheCaseTable{places: table.Places}
	for _, item := range table.Cases {
		switch {
		case item.Resource != nil:
			row := item.Resource
			c := cacheCase{name: row.Name, query: CacheQuery(row.Query), stored: row.Stored, storedText: row.StoredText}
			for _, e := range row.Kept {
				c.kept = append(c.kept, cacheEntryOf(t, e.Key, e.Value))
			}
			read.cases = append(read.cases, c)
		case item.Annotations != nil:
			row := item.Annotations
			c := cacheCase{name: row.Name, query: CacheQuery(row.Query), stored: row.Stored, storedText: row.StoredText}
			for _, e := range row.Kept {
				c.kept = append(c.kept, cacheEntryOf(t, e.Key, e.Value))
			}
			read.cases = append(read.cases, c)
		case item.Annotation != nil:
			row := item.Annotation
			c := cacheCase{name: row.Name, query: CacheQuery(row.Query), stored: row.Stored, storedText: row.StoredText}
			for _, e := range row.Kept {
				c.kept = append(c.kept, cacheEntryOf(t, e.Key, e.Value))
			}
			read.cases = append(read.cases, c)
		case item.EntityTypes != nil:
			row := item.EntityTypes
			c := cacheCase{name: row.Name, query: CacheQuery(row.Query), stored: row.Stored, storedText: row.StoredText}
			for _, e := range row.Kept {
				c.kept = append(c.kept, cacheEntryOf(t, e.Key, e.Value))
			}
			read.cases = append(read.cases, c)
		case item.TagSchemas != nil:
			row := item.TagSchemas
			c := cacheCase{name: row.Name, query: CacheQuery(row.Query), stored: row.Stored, storedText: row.StoredText}
			for _, e := range row.Kept {
				c.kept = append(c.kept, cacheEntryOf(t, e.Key, e.Value))
			}
			read.cases = append(read.cases, c)
		default:
			t.Fatal("a cases row of no query the table's model states")
		}
	}
	for _, item := range table.Writes {
		switch {
		case item.Resource != nil:
			row := item.Resource
			w := cacheWrite{name: row.Name, query: CacheQuery(row.Query), written: row.Written}
			for _, e := range row.Held {
				w.held = append(w.held, cacheEntryOf(t, e.Key, e.Value))
			}
			for _, e := range row.Written.Entries {
				w.entries = append(w.entries, cacheEntryOf(t, e.Key, e.Value))
			}
			read.writes = append(read.writes, w)
		case item.Annotations != nil:
			row := item.Annotations
			w := cacheWrite{name: row.Name, query: CacheQuery(row.Query), written: row.Written}
			for _, e := range row.Held {
				w.held = append(w.held, cacheEntryOf(t, e.Key, e.Value))
			}
			for _, e := range row.Written.Entries {
				w.entries = append(w.entries, cacheEntryOf(t, e.Key, e.Value))
			}
			read.writes = append(read.writes, w)
		case item.Annotation != nil:
			row := item.Annotation
			w := cacheWrite{name: row.Name, query: CacheQuery(row.Query), written: row.Written}
			for _, e := range row.Held {
				w.held = append(w.held, cacheEntryOf(t, e.Key, e.Value))
			}
			for _, e := range row.Written.Entries {
				w.entries = append(w.entries, cacheEntryOf(t, e.Key, e.Value))
			}
			read.writes = append(read.writes, w)
		case item.EntityTypes != nil:
			row := item.EntityTypes
			w := cacheWrite{name: row.Name, query: CacheQuery(row.Query), written: row.Written}
			for _, e := range row.Held {
				w.held = append(w.held, cacheEntryOf(t, e.Key, e.Value))
			}
			for _, e := range row.Written.Entries {
				w.entries = append(w.entries, cacheEntryOf(t, e.Key, e.Value))
			}
			read.writes = append(read.writes, w)
		case item.TagSchemas != nil:
			row := item.TagSchemas
			w := cacheWrite{name: row.Name, query: CacheQuery(row.Query), written: row.Written}
			for _, e := range row.Held {
				w.held = append(w.held, cacheEntryOf(t, e.Key, e.Value))
			}
			for _, e := range row.Written.Entries {
				w.entries = append(w.entries, cacheEntryOf(t, e.Key, e.Value))
			}
			read.writes = append(read.writes, w)
		default:
			t.Fatal("a writes row of no query the table's model states")
		}
	}
	for _, item := range table.RefusedWrites {
		switch {
		case item.Resource != nil:
			row := item.Resource
			w := cacheWrite{name: row.Name, query: CacheQuery(row.Query), written: row.Written}
			for _, e := range row.Held {
				w.held = append(w.held, cacheEntryOf(t, e.Key, e.Value))
			}
			for _, e := range row.Written.Entries {
				w.entries = append(w.entries, cacheEntryOf(t, e.Key, e.Value))
			}
			read.refusedWrites = append(read.refusedWrites, w)
		case item.Annotations != nil:
			row := item.Annotations
			w := cacheWrite{name: row.Name, query: CacheQuery(row.Query), written: row.Written}
			for _, e := range row.Held {
				w.held = append(w.held, cacheEntryOf(t, e.Key, e.Value))
			}
			for _, e := range row.Written.Entries {
				w.entries = append(w.entries, cacheEntryOf(t, e.Key, e.Value))
			}
			read.refusedWrites = append(read.refusedWrites, w)
		case item.Annotation != nil:
			row := item.Annotation
			w := cacheWrite{name: row.Name, query: CacheQuery(row.Query), written: row.Written}
			for _, e := range row.Held {
				w.held = append(w.held, cacheEntryOf(t, e.Key, e.Value))
			}
			for _, e := range row.Written.Entries {
				w.entries = append(w.entries, cacheEntryOf(t, e.Key, e.Value))
			}
			read.refusedWrites = append(read.refusedWrites, w)
		case item.EntityTypes != nil:
			row := item.EntityTypes
			w := cacheWrite{name: row.Name, query: CacheQuery(row.Query), written: row.Written}
			for _, e := range row.Held {
				w.held = append(w.held, cacheEntryOf(t, e.Key, e.Value))
			}
			for _, e := range row.Written.Entries {
				w.entries = append(w.entries, cacheEntryOf(t, e.Key, e.Value))
			}
			read.refusedWrites = append(read.refusedWrites, w)
		case item.TagSchemas != nil:
			row := item.TagSchemas
			w := cacheWrite{name: row.Name, query: CacheQuery(row.Query), written: row.Written}
			for _, e := range row.Held {
				w.held = append(w.held, cacheEntryOf(t, e.Key, e.Value))
			}
			for _, e := range row.Written.Entries {
				w.entries = append(w.entries, cacheEntryOf(t, e.Key, e.Value))
			}
			read.refusedWrites = append(read.refusedWrites, w)
		default:
			t.Fatal("a refusedWrites row of no query the table's model states")
		}
	}
	return read
}

// queryCache is one live query's cache, its keys and values as JSON text.
type queryCache interface {
	// hold makes value key's, as an event that carries it does; each is JSON
	// text.
	hold(t *testing.T, key, value string)
	// held is every key's value, by the key's JSON text.
	held(t *testing.T) map[string]string
	// keyType is the type of the cache's keys.
	keyType() reflect.Type
}

type queryCacheOf[K comparable, V any] struct{ cache *Cache[K, V] }

// cacheOf is cache, whose values are a V: given the type refresh_gen.go
// generates from the query's `value`, a cache that holds another does not
// compile.
func cacheOf[V any, K comparable](cache *Cache[K, V]) queryCache { return queryCacheOf[K, V]{cache} }

func (c queryCacheOf[K, V]) hold(t *testing.T, key, value string) {
	t.Helper()
	if err := c.cache.Set(readJSON[K](t, key), readJSON[V](t, value)); err != nil {
		t.Fatal(err)
	}
}

func (c queryCacheOf[K, V]) held(t *testing.T) map[string]string {
	t.Helper()
	held := map[string]string{}
	for _, key := range c.cache.Keys() {
		value, ok := c.cache.Get(key)
		if !ok {
			t.Fatalf("%s is held with no value", textOf(t, key))
		}
		held[textOf(t, key)] = textOf(t, value)
	}
	return held
}

func (queryCacheOf[K, V]) keyType() reflect.Type { return reflect.TypeFor[K]() }

// queryCaches is the cache of each live query, as a client's live queries
// hold it, holding the value refresh_gen.go generates for the query.
// refresh_values_test.go holds it to every query of client/refresh.json.
var queryCaches = map[CacheQuery]func(v *live) queryCache{
	CacheQueryResource:         func(v *live) queryCache { return cacheOf[resourceValue](v.resource) },
	CacheQueryAnnotations:      func(v *live) queryCache { return cacheOf[annotationsValue](v.annotations) },
	CacheQueryAnnotation:       func(v *live) queryCache { return cacheOf[annotationValue](v.annotation) },
	CacheQueryEvents:           func(v *live) queryCache { return cacheOf[eventsValue](v.events) },
	CacheQueryReferencedBy:     func(v *live) queryCache { return cacheOf[referencedByValue](v.referencedBy) },
	CacheQueryConversations:    func(v *live) queryCache { return cacheOf[conversationsValue](v.conversations) },
	CacheQueryConversation:     func(v *live) queryCache { return cacheOf[conversationValue](v.conversation) },
	CacheQueryConversationRun:  func(v *live) queryCache { return cacheOf[conversationRunValue](v.conversationRun) },
	CacheQueryResources:        func(v *live) queryCache { return cacheOf[resourcesValue](v.resources) },
	CacheQueryMatchedResources: func(v *live) queryCache { return cacheOf[matchedResourcesValue](v.matchedResources) },
	CacheQueryEntityTypes:      func(v *live) queryCache { return cacheOf[entityTypesValue](v.entityTypes) },
	CacheQueryTagSchemas:       func(v *live) queryCache { return cacheOf[tagSchemasValue](v.tagSchemas) },
	CacheQueryEngines:          func(v *live) queryCache { return cacheOf[enginesValue](v.engines) },
}

// keptCacheFor is the cache of query, which the refresh table must persist.
func keptCacheFor(t *testing.T, query CacheQuery) func(v *live) queryCache {
	t.Helper()
	if !slices.Contains(PersistedCacheQueries, query) {
		t.Fatalf("the case names %s, which the refresh table does not persist", query)
	}
	cache, ok := queryCaches[query]
	if !ok {
		t.Fatalf("the case names %s, which is no live query", query)
	}
	return cache
}

// casesLive is a client's live queries, keeping their caches in storage for
// casesPerson on casesKb. Nothing they hold is fetched.
func casesLive(storage SessionStorage) *live {
	v := newLive(&links{timing: DefaultClientTiming()}, nil)
	v.attach(&CachePersistence{Storage: storage, KbID: casesKb, PersonKey: casesPerson, refused: unsaved})
	return v
}

// entriesAs is entries, each a key and a value, by the key's JSON text.
func entriesAs(entries []cacheEntry) map[string]string {
	read := map[string]string{}
	for _, entry := range entries {
		read[compact(json.RawMessage(entry.key))] = entry.value
	}
	return read
}

// sameEntries is whether got and want hold the same keys, each with one
// JSON value.
func sameEntries(t *testing.T, got, want map[string]string) bool {
	t.Helper()
	if !slices.Equal(slices.Sorted(maps.Keys(got)), slices.Sorted(maps.Keys(want))) {
		return false
	}
	for key, value := range want {
		if !sameJSON(t, got[key], value) {
			return false
		}
	}
	return true
}

func TestALoadKeepsWhatTheCaseTableSays(t *testing.T) {
	for _, c := range readCacheCases(t).cases {
		t.Run(c.name, func(t *testing.T) {
			cacheIn := keptCacheFor(t, c.query)
			storage := NewMemoryStorage()
			if err := storage.Set(CacheKey(casesKb, casesPerson, c.query), storedBeforeLoad(t, c.stored, c.storedText)); err != nil {
				t.Fatal(err)
			}
			v := casesLive(storage)
			defer v.dispose()
			if got, want := cacheIn(v).held(t), entriesAs(c.kept); !sameEntries(t, got, want) {
				t.Fatalf("kept %v, want %v", got, want)
			}
		})
	}
}

// writtenAsStated fails unless the document under key is the one stated: its
// members and version those of written, as the table states the document,
// its entries compared as a map with entries, and each entry's stamp an
// integer of at least 0.
func writtenAsStated(t *testing.T, storage SessionStorage, key string, written any, entries []cacheEntry) {
	t.Helper()
	text, ok := storage.Get(key)
	if !ok {
		t.Fatal("nothing was written under the query's key")
	}
	document := readJSON[map[string]json.RawMessage](t, text)
	stated := readJSON[map[string]json.RawMessage](t, textOf(t, written))
	if got, want := slices.Sorted(maps.Keys(document)), slices.Sorted(maps.Keys(stated)); !slices.Equal(got, want) {
		t.Fatalf("the document is written with %v, want %v", got, want)
	}
	if !sameJSON(t, string(document["version"]), string(stated["version"])) {
		t.Fatalf("the document is of version %s, want %s", document["version"], stated["version"])
	}
	var stamped []cacheEntry
	for _, entry := range readJSON[[][]json.RawMessage](t, string(document["entries"])) {
		if len(entry) != 3 {
			t.Fatalf("an entry is written as %s, not a key, a value and a stamp", entry)
		}
		if at, err := strconv.ParseInt(string(entry[2]), 10, 64); err != nil || at < 0 {
			t.Fatalf("an entry is stamped %s, not a whole number of at least 0", entry[2])
		}
		stamped = append(stamped, cacheEntry{string(entry[0]), string(entry[1])})
	}
	if got, want := entriesAs(stamped), entriesAs(entries); !sameEntries(t, got, want) {
		t.Fatalf("written %v, want %v", got, want)
	}
}

func TestASaveWritesWhatTheCaseTableSays(t *testing.T) {
	for _, c := range readCacheCases(t).writes {
		t.Run(c.name, func(t *testing.T) {
			cacheIn := keptCacheFor(t, c.query)
			storage := NewMemoryStorage()
			v := casesLive(storage)
			cache := cacheIn(v)
			for _, entry := range c.held {
				cache.hold(t, entry.key, entry.value)
			}
			// Disposing saves what is owed.
			v.dispose()
			writtenAsStated(t, storage, CacheKey(casesKb, casesPerson, c.query), c.written, c.entries)
		})
	}
}

// refusingFirst is a storage in memory that refuses the first write under
// key, and takes every write after it.
type refusingFirst struct {
	*MemoryStorage
	key     string
	refused atomic.Bool
}

// refuses is whether a write under key is the one refused.
func (s *refusingFirst) refuses(key string) bool {
	return key == s.key && s.refused.CompareAndSwap(false, true)
}

func (s *refusingFirst) Set(key, value string) error {
	if s.refuses(key) {
		return errors.New("the storage refuses the first write of the query's document")
	}
	return s.MemoryStorage.Set(key, value)
}

func (s *refusingFirst) Update(key string, change func(stored string, has bool) (string, bool)) error {
	if s.refuses(key) {
		return errors.New("the storage refuses the first write of the query's document")
	}
	return s.MemoryStorage.Update(key, change)
}

// A write the storage refuses leaves the save owed (B17): the cache is not
// settled after it, and disposal's flush writes what it holds.
func TestARefusedWriteStaysOwedAsTheCaseTableSays(t *testing.T) {
	for _, c := range readCacheCases(t).refusedWrites {
		t.Run(c.name, func(t *testing.T) {
			synctest.Test(t, func(t *testing.T) {
				cacheIn := keptCacheFor(t, c.query)
				key := CacheKey(casesKb, casesPerson, c.query)
				storage := &refusingFirst{MemoryStorage: NewMemoryStorage(), key: key}
				v := casesLive(storage)
				cache := cacheIn(v)
				for _, entry := range c.held {
					cache.hold(t, entry.key, entry.value)
				}
				// The save owed once the values stop changing is made, and refused.
				eventually(t, "the storage refused the save", storage.refused.Load)
				eventually(t, "the cache owes its save after the refusal", func() bool { return !v.persistenceSettled() })
				// Disposing makes the save owed, and the storage takes it.
				v.dispose()
				writtenAsStated(t, storage, key, c.written, c.entries)
			})
		})
	}
}

func TestALoadOfThePlacesKeepsWhatTheCaseTableSays(t *testing.T) {
	key := LastEventIDKey(casesKb, casesPerson)
	for _, c := range readCacheCases(t).places {
		t.Run(c.Name, func(t *testing.T) {
			storage := NewMemoryStorage()
			if err := storage.Set(key, storedBeforeLoad(t, c.Stored, c.StoredText)); err != nil {
				t.Fatal(err)
			}
			got := map[string]string{}
			for scope, place := range NewCoupledBookmarks(storage, key).Load() {
				got[scope.String()] = string(place)
			}
			if !maps.Equal(got, c.Kept) {
				t.Fatalf("kept %v, want %v", got, c.Kept)
			}
		})
	}
}
