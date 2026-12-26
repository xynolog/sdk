//! The runner of protocol/specs/src/session/cache-cases.json: what a client
//! keeps of its queries and of its stream in a `SessionStorage`, held to the
//! queries protocol/specs/src/client/refresh.json marks `persisted`, and to
//! protocol/specs/src/session/stored.json's `wholeKey`, `cacheDocument` and
//! `lastEventIds`. A load goes through the persister a kept query's cache is
//! built with, under the key the table gives it, each entry's key read as
//! the query's `per` says; a write through a client, whose cache comes to
//! hold the values by asking for them, and which saves what it holds as it
//! closes; a refused write through such a client over a storage that
//! refuses the first write of the query's document. A query the table keeps
//! that this SDK does not fails here.

mod protocol;

use serde::Serialize;
use serde::de::DeserializeOwned;
use serde_json::{Value, json};
use std::collections::{BTreeMap, BTreeSet};
use std::hash::Hash;
use std::sync::Arc;
use std::sync::atomic::{AtomicBool, Ordering};
use std::time::Duration;
use xynolog::Held;
use xynolog::cache::{CachePersister, StoragePersister};
use xynolog::channels::BRIDGED_CHANNELS;
use xynolog::client::{CachePersistence, ClientOptions, ClientTiming, XynologClient};
use xynolog::namespaces::WholeKey;
use xynolog::prelude::*;
use xynolog::refresh::CacheQuery;
use xynolog::resume::CoupledBookmarks;
use xynolog::storage::{
    InMemorySessionStorage, SessionStorage, StorageChange, StorageSubscription,
};
use xynolog::testing::{FaultyTransport, InMemoryContent, TestClientOptions, create_test_client};
use xynolog::types::{
    Annotation, AnnotationId, ClientRefreshQueriesItem, GetAnnotationsResponse, ResourceDescriptor,
    ResourceId, TagSchema,
};
use xynolog_protocol_data::{
    SessionCacheCases, SessionCacheCasesCasesItem, SessionCacheCasesRefusedWritesItem,
    SessionCacheCasesWritesItem, SessionStored,
};

/// The knowledge base the runner's persistence keeps for, and the key of the
/// person it keeps for there.
const KB_ID: &str = "kb-cases";
const PERSON_KEY: &str = "a-person-key";

fn stored() -> SessionStored {
    xynolog_protocol_data::session_stored(&protocol::root()).expect("the table reads as its type")
}

fn cases() -> SessionCacheCases {
    xynolog_protocol_data::session_cache_cases(&protocol::root())
        .expect("the table reads as its type")
}

fn listed<'a>(of: &'a Value, member: &str) -> &'a Vec<Value> {
    of[member]
        .as_array()
        .unwrap_or_else(|| panic!("no list {member}: {of}"))
}

/// Where the runner's persistence keeps `query`: `cacheKeyPrefix`, the
/// knowledge base's id, a dot, the person's key, a dot and the query's name.
fn cache_key(query: CacheQuery) -> String {
    format!(
        "{}{KB_ID}.{PERSON_KEY}.{}",
        stored().cache_key_prefix.prefix,
        query.name()
    )
}

/// Where the runner's persistence keeps the stream's places:
/// `lastEventIdKeyPrefix`, the knowledge base's id, a dot and the person's
/// key.
fn places_key() -> String {
    format!(
        "{}{KB_ID}.{PERSON_KEY}",
        stored().last_event_id_key_prefix.prefix
    )
}

/// The query of protocol/specs/src/client/refresh.json named `name`.
fn query(name: &str) -> CacheQuery {
    *CacheQuery::ALL
        .iter()
        .find(|query| query.name() == name)
        .unwrap_or_else(|| panic!("{name} is no query of client/refresh.json"))
}

/// The queries client/refresh.json marks `persisted`, in its order, each
/// with what it is kept `per`: none for a query of the knowledge base as a
/// whole.
fn persisted() -> Vec<(String, Option<&'static str>)> {
    xynolog_protocol_data::client_refresh(&protocol::root())
        .expect("the table reads as its type")
        .queries
        .into_iter()
        .filter_map(|query| match query {
            ClientRefreshQueriesItem::Asks(query) => query
                .persisted
                .map(|_| (query.name, query.per.map(|per| per.as_str()))),
            ClientRefreshQueriesItem::Reads(query) => query
                .persisted
                .map(|_| (query.name, query.per.map(|per| per.as_str()))),
        })
        .collect()
}

/// What `query` is kept per, as client/refresh.json says.
fn per(query: CacheQuery) -> Option<&'static str> {
    let name = query.name();
    persisted()
        .into_iter()
        .find(|(persisted, _)| persisted == name)
        .unwrap_or_else(|| panic!("{name} is no query client/refresh.json marks persisted"))
        .1
}

/// What a case keeps under its key: `storedText` as it is, or `stored` as
/// its JSON text.
fn stored_text(name: &str, stored: Option<&Value>, stored_text: Option<&str>) -> String {
    match (stored_text, stored) {
        (Some(text), None) => text.to_owned(),
        (None, Some(stored)) => stored.to_string(),
        _ => panic!("{name}: a case states `stored` or `storedText`"),
    }
}

/// A value of the table's, as JSON, which is what the SDK stores it as.
fn json<V: Serialize>(value: &V) -> Value {
    serde_json::to_value(value).expect("the table's value is JSON")
}

/// An entry of the table's, by its key's JSON text, as `loaded` keys one.
fn entry<V: Serialize>(key: &str, value: &V) -> (String, Value) {
    (Value::from(key).to_string(), json(value))
}

/// `$body`, for the case of whichever query a union of the table holds,
/// with `$case` the variant's record and `$query` the query it is of.
macro_rules! of_query {
    ($union:ident, $item:expr, |$case:ident, $query:ident| $body:expr) => {
        match $item {
            $union::Resource($case) => {
                let $query = CacheQuery::Resource;
                $body
            }
            $union::Annotations($case) => {
                let $query = CacheQuery::Annotations;
                $body
            }
            $union::Annotation($case) => {
                let $query = CacheQuery::Annotation;
                $body
            }
            $union::EntityTypes($case) => {
                let $query = CacheQuery::EntityTypes;
                $body
            }
            $union::TagSchemas($case) => {
                let $query = CacheQuery::TagSchemas;
                $body
            }
        }
    };
}

/// A load of the table: what is stored under its query's key, and what the
/// query's cache keeps of it, by each key's JSON text.
struct Load<'a> {
    name: &'a str,
    query: CacheQuery,
    stored: Option<&'a Value>,
    stored_text: Option<&'a str>,
    kept: BTreeMap<String, Value>,
}

fn load(case: &SessionCacheCasesCasesItem) -> Load<'_> {
    of_query!(SessionCacheCasesCasesItem, case, |case, query| Load {
        name: &case.name,
        query,
        stored: case.stored.as_ref(),
        stored_text: case.stored_text.as_deref(),
        kept: case
            .kept
            .iter()
            .map(|kept| entry(&kept.key, &kept.value))
            .collect(),
    })
}

/// A write of the table: what its query's cache comes to hold, each key as
/// it is and in the table's order, and the document it writes: its version,
/// and its entries by each key's JSON text.
struct Write<'a> {
    name: &'a str,
    query: CacheQuery,
    held: Vec<(&'a str, Value)>,
    version: i64,
    entries: BTreeMap<String, Value>,
}

fn write(case: &SessionCacheCasesWritesItem) -> Write<'_> {
    of_query!(SessionCacheCasesWritesItem, case, |case, query| Write {
        name: &case.name,
        query,
        held: case
            .held
            .iter()
            .map(|held| (held.key.as_str(), json(&held.value)))
            .collect(),
        version: case.written.version,
        entries: case
            .written
            .entries
            .iter()
            .map(|written| entry(&written.key, &written.value))
            .collect(),
    })
}

fn refused_write(case: &SessionCacheCasesRefusedWritesItem) -> Write<'_> {
    of_query!(SessionCacheCasesRefusedWritesItem, case, |case, query| {
        Write {
            name: &case.name,
            query,
            held: case
                .held
                .iter()
                .map(|held| (held.key.as_str(), json(&held.value)))
                .collect(),
            version: case.written.version,
            entries: case
                .written
                .entries
                .iter()
                .map(|written| entry(&written.key, &written.value))
                .collect(),
        }
    })
}

/// The entries are the ones expected, compared as maps.
fn assert_entries(case: &str, got: &BTreeMap<String, Value>, expected: &BTreeMap<String, Value>) {
    assert_eq!(
        got.keys().collect::<Vec<_>>(),
        expected.keys().collect::<Vec<_>>(),
        "{case}: the keys"
    );
    for (key, value) in expected {
        assert!(
            got[key] == *value,
            "{case}: {key} is {} and not {value}",
            got[key]
        );
    }
}

/// What a persister of a cache of `V` by `K` keeps of what is stored under
/// `key`, each key and value as JSON.
fn loaded<K, V>(storage: &Arc<InMemorySessionStorage>, key: &str) -> BTreeMap<String, Value>
where
    K: Serialize + DeserializeOwned + Eq + Hash + 'static,
    V: Serialize + DeserializeOwned + Held + 'static,
{
    let persister: StoragePersister<K, V> = StoragePersister::new(storage.clone(), key);
    persister
        .load()
        .into_iter()
        .flatten()
        .map(|(key, value)| {
            (
                serde_json::to_value(key).expect("a key").to_string(),
                serde_json::to_value(value).expect("a value"),
            )
        })
        .collect()
}

/// What the cache of `query` keeps of what is stored under its key: by the
/// value the client's cache of it holds.
fn kept_of(query: CacheQuery, storage: &Arc<InMemorySessionStorage>) -> BTreeMap<String, Value> {
    match query {
        CacheQuery::Resource => keyed::<ResourceDescriptor>(query, storage),
        CacheQuery::Annotations => keyed::<GetAnnotationsResponse>(query, storage),
        CacheQuery::Annotation => keyed::<Annotation>(query, storage),
        CacheQuery::EntityTypes => keyed::<Vec<String>>(query, storage),
        CacheQuery::TagSchemas => keyed::<Vec<TagSchema>>(query, storage),
        other => panic!("{} is no query this SDK keeps", other.name()),
    }
}

/// What a persister of the kept `query`'s values of `V` keeps of what is
/// stored under its key, each entry's key read as client/refresh.json's
/// `per` says: a resource's id, an annotation's id, or `wholeKey` for a
/// query of the knowledge base as a whole.
fn keyed<V>(query: CacheQuery, storage: &Arc<InMemorySessionStorage>) -> BTreeMap<String, Value>
where
    V: Serialize + DeserializeOwned + Held + 'static,
{
    let key = cache_key(query);
    match per(query) {
        Some("resource") => loaded::<ResourceId, V>(storage, &key),
        Some("annotation") => loaded::<AnnotationId, V>(storage, &key),
        None => loaded::<WholeKey, V>(storage, &key),
        Some(other) => panic!(
            "{} is kept per {other}, which no kept query is",
            query.name()
        ),
    }
}

/// A value of the table's, as the type the client holds it as.
fn decoded<T: DeserializeOwned>(of: &Value) -> T {
    serde_json::from_value(of.clone()).unwrap_or_else(|refused| panic!("{of}: {refused}"))
}

/// A key of the table's, as the id the client asks by.
fn id<T: std::str::FromStr<Err: std::fmt::Display>>(key: &str) -> T {
    key.parse()
        .unwrap_or_else(|refused| panic!("{key}: {refused}"))
}

/// A client that keeps its caches in `storage` for `KB_ID` and
/// `PERSON_KEY`, with the stream's places coupled to it as a session's are,
/// and what it reads over.
struct Keeping {
    client: Arc<XynologClient>,
    transport: FaultyTransport,
    content: InMemoryContent,
}

fn keeping(storage: Arc<dyn SessionStorage>) -> Keeping {
    let places = CoupledBookmarks::new(storage, &places_key());
    let transport = FaultyTransport::new(BRIDGED_CHANNELS, vec![]);
    let content = InMemoryContent::new();
    let client = create_test_client(TestClientOptions {
        transport: Some(transport.clone()),
        content: Some(content.clone()),
        client: ClientOptions {
            cache_persistence: Some(CachePersistence {
                storage: places.storage(),
                kb_id: KB_ID.to_owned(),
                person_key: PERSON_KEY.to_owned(),
            }),
            timing: ClientTiming::default(),
        },
        ..TestClientOptions::new(ClientTiming::default())
    })
    .client;
    places.couple_to(&client);
    Keeping {
        client,
        transport,
        content,
    }
}

impl Keeping {
    /// Make the client's cache of `query` hold `held`, as a cache comes to
    /// hold anything: it asks, and the knowledge base answers.
    async fn hold(&self, query: CacheQuery, held: &[(&str, Value)]) {
        let whole_key = stored().whole_key.key;
        let Keeping {
            client,
            transport,
            content,
        } = self;
        for (key, value) in held {
            let key = *key;
            let per_nothing = || {
                assert_eq!(key, whole_key, "{} is per nothing", query.name());
            };
            match query {
                CacheQuery::Resource => {
                    transport.queue_reply(
                        "browse:resource-requested",
                        [Some(json!({ "resource": value, "lastSequence": 1 }))],
                    );
                    client
                        .browse
                        .resource(&id(key))
                        .fresh()
                        .await
                        .expect("answered");
                }
                CacheQuery::Annotations => {
                    let resource: ResourceId = id(key);
                    content.seed_annotations(&resource, decoded(value));
                    client
                        .browse
                        .annotations(&resource)
                        .fresh()
                        .await
                        .expect("answered");
                }
                CacheQuery::Annotation => {
                    let resource: ResourceId = match &value["target"] {
                        Value::String(_) => decoded(&value["target"]),
                        target => decoded(&target["source"]),
                    };
                    transport.queue_reply(
                        "browse:annotation-requested",
                        [Some(json!({
                            "annotation": value,
                            "resource": null,
                            "resolvedResource": null,
                        }))],
                    );
                    client
                        .browse
                        .annotation(&resource, &id(key))
                        .fresh()
                        .await
                        .expect("answered");
                }
                CacheQuery::EntityTypes => {
                    per_nothing();
                    transport.queue_reply(
                        "browse:entity-types-requested",
                        [Some(json!({ "entityTypes": value }))],
                    );
                    client
                        .browse
                        .entity_types()
                        .fresh()
                        .await
                        .expect("answered");
                }
                CacheQuery::TagSchemas => {
                    per_nothing();
                    transport.queue_reply(
                        "browse:tag-schemas-requested",
                        [Some(json!({ "tagSchemas": value }))],
                    );
                    client.browse.tag_schemas().fresh().await.expect("answered");
                }
                other => panic!("{} is no query this SDK keeps", other.name()),
            }
        }
    }
}

/// What was written under a query's key is the document `expected` states:
/// the members `cacheDocument` names, its version, and its entries,
/// compared as a map, each stamp a whole number of at least 0.
fn assert_written(case: &str, written: Option<String>, expected: &Write) {
    let stored = stored();
    let document = &stored.cache_document["properties"];
    let mut members: Vec<&String> = document
        .as_object()
        .expect("cacheDocument has properties")
        .keys()
        .collect();
    members.sort();
    let written: Value =
        serde_json::from_str(&written.unwrap_or_else(|| panic!("{case}: nothing was written")))
            .expect("the document is JSON");
    let mut written_members: Vec<&String> = written
        .as_object()
        .unwrap_or_else(|| panic!("{case}: the document is no object: {written}"))
        .keys()
        .collect();
    written_members.sort();
    assert_eq!(written_members, members, "{case}: the document's members");
    assert_eq!(written["version"], document["version"]["const"], "{case}");
    assert_eq!(written["version"], expected.version, "{case}");

    let entries: BTreeMap<String, Value> = listed(&written, "entries")
        .iter()
        .map(|entry| match entry.as_array().map(Vec::as_slice) {
            Some([key, value, stamp]) => {
                assert!(
                    stamp.as_u64().is_some(),
                    "{case}: a stamp is a whole number of at least 0: {stamp}"
                );
                (key.to_string(), value.clone())
            }
            _ => panic!("{case}: an entry is not a key, a value and a stamp: {entry}"),
        })
        .collect();
    assert_entries(case, &entries, &expected.entries);
}

#[test]
fn each_load_keeps_what_the_table_says() {
    let cases = cases().cases;
    assert!(!cases.is_empty(), "cache-cases.json has no load");
    for case in cases.iter().map(load) {
        let storage = Arc::new(InMemorySessionStorage::new());
        storage
            .set(
                &cache_key(case.query),
                &stored_text(case.name, case.stored, case.stored_text),
            )
            .expect("stored");
        assert_entries(case.name, &kept_of(case.query, &storage), &case.kept);
    }
}

#[tokio::test(start_paused = true)]
async fn each_write_is_the_document_the_table_says() {
    let cases = cases().writes;
    assert!(!cases.is_empty(), "cache-cases.json has no write");
    for case in cases.iter().map(write) {
        let storage = Arc::new(InMemorySessionStorage::new());
        let keeping = keeping(storage.clone());
        keeping.hold(case.query, &case.held).await;
        keeping.client.close().await;
        assert_written(case.name, storage.get(&cache_key(case.query)), &case);
    }
}

/// A storage that refuses the first write under `refused`, and takes every
/// other.
struct RefusingFirst {
    beneath: InMemorySessionStorage,
    refused: String,
    refusing: AtomicBool,
}

impl RefusingFirst {
    fn new(refused: String) -> RefusingFirst {
        RefusingFirst {
            beneath: InMemorySessionStorage::new(),
            refused,
            refusing: AtomicBool::new(true),
        }
    }

    /// Whether a write under `key` is the one refused.
    fn refuses(&self, key: &str) -> bool {
        key == self.refused && self.refusing.swap(false, Ordering::SeqCst)
    }

    /// Whether the write it refuses has been asked of it.
    fn has_refused(&self) -> bool {
        !self.refusing.load(Ordering::SeqCst)
    }
}

impl SessionStorage for RefusingFirst {
    fn get(&self, key: &str) -> Option<String> {
        self.beneath.get(key)
    }

    fn set(&self, key: &str, value: &str) -> Result<(), Box<dyn std::error::Error + Send + Sync>> {
        if self.refuses(key) {
            return Err(format!("{key}: the storage refuses this write").into());
        }
        self.beneath.set(key, value)
    }

    fn delete(&self, key: &str) -> Result<(), Box<dyn std::error::Error + Send + Sync>> {
        self.beneath.delete(key)
    }

    fn update(
        &self,
        key: &str,
        change: &mut dyn FnMut(Option<&str>) -> Option<String>,
    ) -> Result<(), Box<dyn std::error::Error + Send + Sync>> {
        if self.refuses(key) {
            return Err(format!("{key}: the storage refuses this write").into());
        }
        self.beneath.update(key, change)
    }

    fn subscribe(&self, on_change: StorageChange) -> Option<StorageSubscription> {
        self.beneath.subscribe(on_change)
    }
}

/// A write the storage refuses leaves the cache's save owed, so the client
/// is not at rest and nothing is written meanwhile; disposal's flush, which
/// the storage takes, writes the document the table says
/// (protocol/contract/CACHE-SEMANTICS.md B17).
#[tokio::test(start_paused = true)]
async fn each_refused_write_stays_owed_and_disposal_writes_the_document_the_table_says() {
    let cases = cases().refused_writes;
    assert!(!cases.is_empty(), "cache-cases.json has no refused write");
    for case in cases.iter().map(refused_write) {
        let name = case.name;
        let storage = Arc::new(RefusingFirst::new(cache_key(case.query)));
        let keeping = keeping(storage.clone());
        keeping.hold(case.query, &case.held).await;
        tokio::time::timeout(Duration::from_secs(3600), async {
            while !storage.has_refused() {
                tokio::time::sleep(Duration::from_millis(1)).await;
            }
        })
        .await
        .unwrap_or_else(|_| panic!("{name}: the cache never wrote its document"));
        assert!(
            !keeping.client.persistence_settled(),
            "{name}: the save is still owed after the storage refused its write"
        );
        assert_eq!(
            storage.get(&cache_key(case.query)),
            None,
            "{name}: nothing is written before disposal"
        );

        keeping.client.close().await;
        assert_written(name, storage.get(&cache_key(case.query)), &case);
    }
}

#[test]
fn each_load_of_the_places_keeps_what_the_table_says() {
    let key = places_key();
    let cases = cases().places;
    assert!(!cases.is_empty(), "cache-cases.json has no places");
    for case in &cases {
        let name = &case.name;
        let storage = Arc::new(InMemorySessionStorage::new());
        storage
            .set(
                &key,
                &stored_text(name, case.stored.as_ref(), case.stored_text.as_deref()),
            )
            .expect("stored");
        let kept: BTreeMap<String, String> = CoupledBookmarks::new(storage, &key)
            .load()
            .0
            .into_iter()
            .map(|(scope, id)| (scope.as_str().to_owned(), id.0))
            .collect();
        assert_eq!(kept, case.kept, "{name}");
    }
}

/// The queries client/refresh.json marks persisted, read here, are the ones
/// Rust keeps (`CacheQuery::PERSISTED`), each one `kept_of` reads, and the
/// ones the table writes: a query the refresh table comes to persist fails
/// here until Rust keeps it, and until the table writes it.
#[test]
fn every_kept_query_is_one_rust_keeps_and_one_the_table_writes() {
    let kept: Vec<String> = persisted().into_iter().map(|(name, _)| name).collect();
    assert!(!kept.is_empty(), "client/refresh.json persists no query");
    let rust: Vec<&str> = CacheQuery::PERSISTED
        .iter()
        .map(|query| query.name())
        .collect();
    assert_eq!(rust, kept, "the queries Rust keeps");

    let kept: BTreeSet<String> = kept.into_iter().collect();
    let cases = cases();
    let written: BTreeSet<String> = cases
        .writes
        .iter()
        .map(|case| write(case).query.name().to_owned())
        .collect();
    assert_eq!(written, kept, "the queries the table writes");
    for case in &cases.refused_writes {
        let query = refused_write(case).query.name();
        assert!(
            kept.contains(query),
            "a refused write of {query}, which is not kept"
        );
    }
    let storage = Arc::new(InMemorySessionStorage::new());
    for name in &kept {
        assert!(
            kept_of(query(name), &storage).is_empty(),
            "{name}: nothing stored"
        );
    }
}
