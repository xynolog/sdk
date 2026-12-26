//! The runners for the shared case tables: the same cases TypeScript and Go
//! run, against the Rust functions that name the knowledge base and its
//! principals. And what a registry keeps in its storage, held to
//! protocol/specs/src/session/stored.json.

mod protocol;

use serde_json::{Map, Value};
use xynolog::identity;
use xynolog::refresh::CacheQuery;
use xynolog::session::{cache_key, last_event_id_key, person_key, session_key};
use xynolog::testing::as_id;
use xynolog::types::{AccessToken, ClientRefreshQueriesItem, OpenResource, StoredSession};
use xynolog_protocol_data::{
    PrincipalsKindCasesKind, SessionStoredCacheKeyPrefixExample, SessionStoredExample,
};

/// The schema the table's `stated` names by its `$id` at `member`: `schema`,
/// the one of that `$id`.
fn referred<'a>(stated: &Value, member: &str, schema: &'a Value) -> &'a Value {
    assert_eq!(
        stated["$ref"], schema["$id"],
        "the table's {member} names the schema of its file"
    );
    schema
}

#[test]
fn kb_identity_cases() {
    let cases = xynolog_protocol_data::kb_identity_cases(&protocol::root())
        .expect("the table reads as its type")
        .cases;
    let mut checked = 0;
    for case in &cases {
        let Some(domain) = &case.domain else {
            continue;
        };
        assert_eq!(
            Some(identity::kb_resource(domain)),
            case.resource,
            "{}",
            case.why
        );
        assert_eq!(
            identity::kb_did(domain).ok().as_deref(),
            case.did.as_deref(),
            "{}",
            case.why
        );
        checked += 1;
    }
    assert!(checked > 0, "the table has no case with a domain");
}

#[test]
fn principal_cases() {
    let cases = xynolog_protocol_data::principals_cases(&protocol::root())
        .expect("the table reads as its type");
    assert!(
        !cases.people.is_empty() && !cases.agents.is_empty(),
        "the table needs people and agents"
    );
    for case in &cases.people {
        let why = &case.why;
        assert_eq!(
            identity::person_did(&case.domain, &case.subject),
            case.did,
            "{why}"
        );
        assert_eq!(
            identity::kind_of(&case.did),
            identity::Kind::Person,
            "{why}: a person's DID read as software"
        );
    }
    for case in &cases.agents {
        let why = &case.why;
        assert_eq!(
            identity::agent_did(&case.domain, &case.subject),
            case.did,
            "{why}"
        );
        assert_eq!(
            identity::kind_of(&case.did),
            identity::Kind::Software,
            "{why}: an agent's DID read as a person"
        );
    }
}

/// A kind, as the table names it.
fn kind(named: PrincipalsKindCasesKind) -> identity::Kind {
    match named {
        PrincipalsKindCasesKind::Person => identity::Kind::Person,
        PrincipalsKindCasesKind::Software => identity::Kind::Software,
    }
}

#[test]
fn kind_cases() {
    let cases = xynolog_protocol_data::principals_kind_cases(&protocol::root())
        .expect("the table reads as its type")
        .cases;
    assert!(!cases.is_empty(), "the table has no case");
    for case in &cases {
        assert_eq!(
            identity::kind_of(&case.did),
            kind(case.kind),
            "{}",
            case.why
        );
    }
}

/// A member the table gains fails here until Rust has it.
#[test]
fn what_a_registry_keeps_is_the_tables() {
    let root = protocol::root();
    let stored = xynolog_protocol_data::session_stored(&root).expect("the table reads as its type");
    assert_eq!(
        session_key("kb-a"),
        format!("{}kb-a", stored.session_key_prefix.prefix),
        "a knowledge base's session key"
    );
    let stored_session =
        xynolog_protocol_data::schema(&root, "https://xynolog.org/protocol/StoredSession.json")
            .expect("the schema reads");
    let schema = referred(&stored.stored_session, "storedSession", &stored_session);
    let members: Vec<String> = schema["properties"]
        .as_object()
        .expect("the stored session has properties")
        .keys()
        .cloned()
        .collect();
    let required: Vec<&str> = schema["required"]
        .as_array()
        .expect("the stored session requires members")
        .iter()
        .map(|member| member.as_str().expect("a required member is named"))
        .collect();

    let whole = StoredSession {
        access: AccessToken("a".to_owned()),
        refresh: "r".to_owned(),
        client_id: "xynolog-browser".to_owned(),
        token_endpoint: "https://issuer.test/token".to_owned(),
        revocation_endpoint: Some("https://issuer.test/revoke".to_owned()),
        person_key: Some("a-person-key".to_owned()),
    };
    let text = whole.written().expect("written");
    let written: Map<String, Value> =
        serde_json::from_str(&text).expect("a session writes an object");
    let mut written_members: Vec<&String> = written.keys().collect();
    let mut table_members: Vec<&String> = members.iter().collect();
    written_members.sort();
    table_members.sort();
    assert_eq!(written_members, table_members, "a stored session's members");

    for left in &members {
        let without: Map<String, Value> = members
            .iter()
            .filter(|member| *member != left)
            .map(|member| (member.clone(), Value::String(format!("the {member}"))))
            .collect();
        let read = StoredSession::read(&Value::Object(without).to_string());
        assert_eq!(
            read.is_none(),
            required.contains(&left.as_str()),
            "a stored value without {left}"
        );
    }
}

/// The query the table names, as this SDK names it.
fn query_named(name: &str) -> CacheQuery {
    *CacheQuery::ALL
        .iter()
        .find(|query| query.name() == name)
        .unwrap_or_else(|| panic!("no query of the refresh table is named {name}"))
}

/// What a session keeps of one person: each prefix the table states, and
/// the key its example works out, are the ones Rust makes, and each query
/// client/refresh.json marks `persisted` is kept under its prefix, the
/// knowledge base's id, the person's key and the query's name.
#[test]
fn what_is_kept_of_a_person_is_kept_under_the_tables_keys() {
    let root = protocol::root();
    let stored = xynolog_protocol_data::session_stored(&root).expect("the table reads as its type");
    let refresh =
        xynolog_protocol_data::client_refresh(&root).expect("the table reads as its type");

    let places = &stored.last_event_id_key_prefix;
    assert_eq!(
        last_event_id_key("kb-a", "a-person-key"),
        format!("{}kb-a.a-person-key", places.prefix),
        "a stream's places' key"
    );
    // Each member of an example, named: a member it gains does not compile
    // here until the example's key is worked out from it.
    let SessionStoredExample { kb_id, did, key } = &places.example;
    assert_eq!(
        last_event_id_key(kb_id, &person_key(did)),
        *key,
        "lastEventIdKeyPrefix's example"
    );

    let caches = &stored.cache_key_prefix;
    let kept: Vec<&str> = refresh
        .queries
        .iter()
        .filter_map(|row| match row {
            ClientRefreshQueriesItem::Asks(row) => row.persisted.map(|_| row.name.as_str()),
            ClientRefreshQueriesItem::Reads(row) => row.persisted.map(|_| row.name.as_str()),
        })
        .collect();
    assert!(!kept.is_empty(), "the refresh table persists no query");
    for name in kept {
        assert_eq!(
            cache_key("kb-a", "a-person-key", query_named(name)),
            format!("{}kb-a.a-person-key.{name}", caches.prefix),
            "a kept query's key"
        );
    }
    let SessionStoredCacheKeyPrefixExample {
        kb_id,
        did,
        query,
        key,
    } = &caches.example;
    assert_eq!(
        cache_key(kb_id, &person_key(did), query_named(query)),
        *key,
        "cacheKeyPrefix's example"
    );
}

/// The members of what `resource` is written as, in order.
fn written_members(resource: &OpenResource) -> Vec<String> {
    let written = serde_json::to_value(resource).expect("an open resource writes");
    let mut members: Vec<String> = written
        .as_object()
        .expect("an open resource writes an object")
        .keys()
        .cloned()
        .collect();
    members.sort();
    members
}

/// An open resource is written, as a registry writes the list it keeps
/// under `openResourcesByKbKey`, with every member the table names when all
/// of them are known, and with only the ones it requires when no more are;
/// and one stored without a member the table requires is none. A member the
/// table gains, or a change to what it requires, fails here until Rust has
/// it.
#[test]
fn an_open_resource_is_kept_as_the_table_states() {
    let root = protocol::root();
    let stored = xynolog_protocol_data::session_stored(&root).expect("the table reads as its type");
    let open_resource =
        xynolog_protocol_data::schema(&root, "https://xynolog.org/protocol/OpenResource.json")
            .expect("the schema reads");
    let schema = referred(&stored.open_resource, "openResource", &open_resource);
    let mut members: Vec<String> = schema["properties"]
        .as_object()
        .expect("an open resource has properties")
        .keys()
        .cloned()
        .collect();
    members.sort();
    let mut required: Vec<String> = schema["required"]
        .as_array()
        .expect("an open resource requires members")
        .iter()
        .map(|member| {
            member
                .as_str()
                .expect("a required member is named")
                .to_owned()
        })
        .collect();
    required.sort();

    let whole = OpenResource {
        id: as_id("r1"),
        name: "One".to_owned(),
        opened_at: 1,
        order: 0,
        media_type: Some("text/markdown".to_owned()),
        storage_uri: Some("file://docs/one.md".to_owned()),
    };
    let bare = OpenResource {
        media_type: None,
        storage_uri: None,
        ..whole.clone()
    };
    assert_eq!(
        written_members(&whole),
        members,
        "an open resource's members"
    );
    assert_eq!(
        written_members(&bare),
        required,
        "the members of an open resource of which no more is known"
    );

    let written = serde_json::to_value(&whole).expect("an open resource writes");
    for left in &members {
        let mut without = written.clone();
        without
            .as_object_mut()
            .expect("an open resource writes an object")
            .remove(left);
        let read = serde_json::from_value::<OpenResource>(without);
        assert_eq!(
            read.is_err(),
            required.contains(left),
            "an open resource stored without {left}"
        );
    }
}
