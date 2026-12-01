//! A client hands on what it was sent: every payload Protocol's conformance
//! corpora state (protocol/conformance/sdk/wire, sdk/live and worker/cases),
//! read as its channel reads it and written back, is the JSON it was, and
//! every case is a `ConformanceCase`. A frame's payload is read as its channel's type, by the reader every typed
//! read of the channel uses (`crate::bus::decoded`); a recorded event's
//! payload, which a `record` step hands the backend to record, as its
//! event's own payload, as `Recorded::event` reads it. Which channel reads
//! as which is generated/channel_readers.rs's, from the registry. What a
//! payload states is resolved as the suite resolves it
//! (protocol/conformance/sdk/README.md, Values): `$var` is a value the suite
//! binds before a case begins or a `let` step binds, and `$join` the text its
//! parts make. A payload that captures what only a run tells (an unbound
//! `$var`, or `_`) states nothing to compare, and is passed over. So is a
//! frame a `carry` step writes: the gateway never sends it, it is written for
//! a client to refuse, and its case holds the refusal. A member that a
//! gateway stamps (its name begins with `_`) and the type does not name is
//! left out as it is read.

use super::{Channel, Recorded};
use serde::Serialize;
use serde_json::{Map, Value};
use std::path::{Path, PathBuf};

/// A channel's payload read as the channel reads it and written back: the
/// JSON written, or why it is refused. A frame's payload is read as the
/// channel's type, and the payload of an event of the record as the event's
/// own.
enum Reader {
    Frame(fn(Value) -> Result<Value, String>),
    Event(fn(Value) -> Result<Value, String>),
}

include!("../generated/channel_readers.rs");

/// A frame's payload read as `C`'s type, as every typed read of `C` reads
/// it, and written back.
fn frame<C: Channel>(payload: Value) -> Result<Value, String> {
    let Value::Object(payload) = payload else {
        return Err(format!("{payload} is no frame's payload"));
    };
    let read = crate::bus::decoded::<C>(payload).map_err(|fault| fault.to_string())?;
    serde_json::to_value(read).map_err(|error| error.to_string())
}

/// An event's own payload read as `C` reads it out of a stored event of
/// its type that carries it, and written back.
fn event<C: Recorded>(payload: Value) -> Result<Value, String>
where
    C::Event: Serialize,
{
    let Value::Object(payload) = payload else {
        return Err(format!("{payload} is no event's payload"));
    };
    let read = super::own::<C::Event>(C::NAME, C::NAME, "recorded", &payload)
        .map_err(|error| error.to_string())?;
    serde_json::to_value(read).map_err(|error| error.to_string())
}

/// What a payload the corpus states to see a client turn it away is read
/// as: refused, or read and written back without the members at the ways
/// named, a code it does not recognize, which a reader leaves out
/// (`crate::bus::held_to`).
enum TurnedAway {
    Refused,
    ReadWithout(&'static [&'static str]),
}

/// Each payload the corpus states to see a client turn it away, in the file
/// it is in, with why: each must be found, and be read as it says.
const TURNED_AWAY: &[(&str, &str, TurnedAway, &str)] = &[
    (
        "failure-codes.json",
        r#"{"message":"a code from the future","code":"not-invented-yet"}"#,
        TurnedAway::ReadWithout(&["$.code"]),
        "a failure's code no client knows: the request is rejected (errors/codes.json, \
         busRequest's unrecognizedFailure), and the failure is its channel's",
    ),
    (
        "failure-codes.json",
        r#"{"code":"not-found"}"#,
        TurnedAway::Refused,
        "a failure with no words, which the case expects every client to refuse",
    ),
    (
        "malformed-reply.json",
        r#"{"response":{"status":"running","params":{"resourceId":"r1"}}}"#,
        TurnedAway::Refused,
        "a reply missing what its schema requires, which the case expects a client to refuse",
    ),
];

/// The values the suite binds before every case begins.
fn bound() -> Map<String, Value> {
    let mut names = Map::new();
    for name in ["r1", "r2", "r3", "a1", "a2"] {
        names.insert(name.to_owned(), Value::from(name));
    }
    for name in ["client", "participant"] {
        let did = format!("did:web:example.org:users:{name}");
        names.insert(name.to_owned(), Value::from(did));
    }
    names
}

/// The names of an object's members, in order.
fn keys(object: &Map<String, Value>) -> Vec<&String> {
    let mut keys: Vec<&String> = object.keys().collect();
    keys.sort();
    keys
}

/// The text a `$join` joins `parts` into, or `None` when part of it is
/// known only to a run.
fn joined(names: &Map<String, Value>, parts: &Value) -> Option<Value> {
    let Value::Array(parts) = parts else {
        panic!("a $join joins no list: {parts}");
    };
    let mut text = String::new();
    for part in parts {
        match stated(names, part)? {
            Value::String(part) => text.push_str(&part),
            Value::Number(part) => text.push_str(&part.to_string()),
            part => panic!("a $join joins a part that is no text: {part}"),
        }
    }
    Some(Value::String(text))
}

/// `value` with what it states resolved by `names`, or `None` when part of
/// it is known only to a run.
fn stated(names: &Map<String, Value>, value: &Value) -> Option<Value> {
    match value {
        Value::Object(members) => {
            if let Some(name) = members.get("$var") {
                let Value::String(name) = name else {
                    panic!("a $var names no value: {name}");
                };
                return names.get(name).cloned();
            }
            if let Some(parts) = members.get("$join") {
                return joined(names, parts);
            }
            let mut resolved = Map::new();
            for (key, member) in members {
                resolved.insert(key.clone(), stated(names, member)?);
            }
            Some(Value::Object(resolved))
        }
        Value::Array(items) => {
            let mut resolved = Vec::new();
            for item in items {
                resolved.push(stated(names, item)?);
            }
            Some(Value::Array(resolved))
        }
        Value::String(text) if text == "_" => None,
        value => Some(value.clone()),
    }
}

/// A channel a case names, and the payload it states as resolved: `None`
/// when part of it is known only to a run.
type Stated = (String, Option<Value>);

/// Each frame `value` states, onto `found`, with the names bound by its
/// `let` steps so far onto `names`, in the case's order. An object's
/// members are walked in the order of their names: only a list orders
/// steps.
fn frames(value: &Value, names: &mut Map<String, Value>, found: &mut Vec<Stated>) {
    match value {
        Value::Object(members) => {
            if members.get("backend") == Some(&Value::from("carry")) {
                return;
            }
            if let Some(Value::Object(bindings)) = members.get("let") {
                for name in keys(bindings) {
                    if let Some(value) = stated(names, &bindings[name.as_str()]) {
                        names.insert(name.clone(), value);
                    }
                }
            }
            let channel = members.get("channel");
            let payload = members.get("payload");
            if let (Some(Value::String(channel)), Some(payload)) = (channel, payload) {
                found.push((channel.clone(), stated(names, payload)));
            }
            for key in keys(members) {
                frames(&members[key.as_str()], names, found);
            }
        }
        Value::Array(items) => {
            for item in items {
                frames(item, names, found);
            }
        }
        _ => {}
    }
}

/// Whether `a` and `b` are one JSON value, each number compared by its
/// value.
fn same(a: &Value, b: &Value) -> bool {
    match (a, b) {
        (Value::Number(a), Value::Number(b)) => a.as_f64() == b.as_f64(),
        (Value::Object(a), Value::Object(b)) => {
            if a.len() != b.len() {
                return false;
            }
            for (key, value) in a {
                match b.get(key) {
                    Some(other) if same(value, other) => {}
                    _ => return false,
                }
            }
            true
        }
        (Value::Array(a), Value::Array(b)) => {
            if a.len() != b.len() {
                return false;
            }
            for (a, b) in a.iter().zip(b) {
                if !same(a, b) {
                    return false;
                }
            }
            true
        }
        (a, b) => a == b,
    }
}

/// The members of `read` that `written` leaves out, each its way and its
/// name, onto `left`.
fn left_out(path: &str, read: &Value, written: &Value, left: &mut Vec<(String, String)>) {
    match (read, written) {
        (Value::Object(read), Value::Object(written)) => {
            for key in keys(read) {
                let path = format!("{path}.{key}");
                match written.get(key) {
                    Some(back) => left_out(&path, &read[key.as_str()], back, left),
                    None => left.push((path, key.clone())),
                }
            }
        }
        (Value::Array(read), Value::Array(written)) if read.len() == written.len() => {
            for (i, (read, written)) in read.iter().zip(written).enumerate() {
                left_out(&format!("{path}[{i}]"), read, written, left);
            }
        }
        _ => {}
    }
}

/// The ways of the members of `read` that `written` leaves out; with
/// `stamps`, the stamps a gateway puts on a payload among them.
fn ways(read: &Value, written: &Value, stamps: bool) -> Vec<String> {
    let mut left = Vec::new();
    left_out("$", read, written, &mut left);
    let mut ways = Vec::new();
    for (way, name) in left {
        if stamps || !name.starts_with('_') {
            ways.push(way);
        }
    }
    ways
}

/// `value` without the members `written` leaves out.
fn without(value: &Value, written: &Value) -> Value {
    match (value, written) {
        (Value::Object(members), Value::Object(back)) => {
            let mut kept = Map::new();
            for (key, member) in members {
                if let Some(back) = back.get(key) {
                    kept.insert(key.clone(), without(member, back));
                }
            }
            Value::Object(kept)
        }
        (Value::Array(items), Value::Array(back)) if items.len() == back.len() => {
            let mut kept = Vec::new();
            for (item, back) in items.iter().zip(back) {
                kept.push(without(item, back));
            }
            Value::Array(kept)
        }
        (value, _) => value.clone(),
    }
}

/// Each JSON file under `directory`, in order, onto `found`.
fn files(directory: &Path, found: &mut Vec<PathBuf>) {
    let entries = std::fs::read_dir(directory);
    let entries = entries.unwrap_or_else(|error| panic!("{}: {error}", directory.display()));
    let mut paths = Vec::new();
    for entry in entries {
        paths.push(entry.expect("a directory entry").path());
    }
    paths.sort();
    for path in paths {
        if path.is_dir() {
            files(&path, found);
        } else if path
            .extension()
            .is_some_and(|extension| extension == "json")
        {
            found.push(path);
        }
    }
}

/// What reading a payload the corpus states shows: `None` when it was read
/// as it says, else the failure. `said` is what the corpus states the
/// payload to see a client do with it, when it is turned away.
fn failure(
    payload: &Value,
    read: Result<Value, String>,
    said: Option<&TurnedAway>,
) -> Option<String> {
    match (read, said) {
        (Ok(back), Some(TurnedAway::Refused)) => Some(format!(
            "{payload} is said to be refused, and was read as {back}"
        )),
        (Err(_), Some(TurnedAway::Refused)) => None,
        (Ok(back), Some(TurnedAway::ReadWithout(read_without))) => {
            let left = ways(payload, &back, true);
            if left == *read_without && same(&without(payload, &back), &back) {
                return None;
            }
            Some(format!(
                "{payload} is said to be read without {read_without:?}, \
                 and was written back as {back}"
            ))
        }
        (Err(why), Some(TurnedAway::ReadWithout(_))) => {
            Some(format!("{payload} is said to be read, and was not: {why}"))
        }
        (Err(why), None) => Some(format!("{payload} was not read: {why}")),
        (Ok(back), None) => {
            let lost = ways(payload, &back, false);
            if !lost.is_empty() {
                Some(format!("{payload} lost {lost:?}, written back as {back}"))
            } else if !same(&without(payload, &back), &back) {
                Some(format!("{payload} was written back as {back}"))
            } else {
                None
            }
        }
    }
}

/// Every case file of the corpora: each JSON file under one of
/// protocol/conformance's corpus directories.
fn corpus_files() -> Vec<PathBuf> {
    let manifest = Path::new(env!("CARGO_MANIFEST_DIR"));
    let conformance = manifest.join("../../protocol/conformance");
    let mut paths = Vec::new();
    for part in ["sdk/wire", "sdk/live", "worker/cases"] {
        files(&conformance.join(part), &mut paths);
    }
    paths
}

#[test]
fn every_case_the_corpora_state_is_a_conformance_case() {
    let paths = corpus_files();
    assert!(
        !paths.is_empty(),
        "the corpora hold no case: the walk reads the wrong place"
    );
    let mut failed = Vec::new();
    for path in paths {
        let shown = path.display();
        let text = std::fs::read_to_string(&path);
        let text = text.unwrap_or_else(|error| panic!("{shown}: {error}"));
        let case = serde_json::from_str::<Value>(&text);
        let case = case.unwrap_or_else(|error| panic!("{shown}: {error}"));
        if let Err(said) = crate::required::read_as::<crate::types::ConformanceCase>(case) {
            failed.push(format!("{shown} is no ConformanceCase: {said}"));
        }
    }
    assert_eq!(
        failed,
        Vec::<String>::new(),
        "every case is a ConformanceCase"
    );
}

#[test]
fn every_payload_the_corpora_state_is_written_back_as_it_was_read() {
    let mut said = Vec::new();
    for (_, payload, _, _) in TURNED_AWAY {
        let payload = serde_json::from_str::<Value>(payload);
        said.push(payload.expect("a payload said is JSON"));
    }
    let mut found = vec![false; TURNED_AWAY.len()];
    let mut failed = Vec::new();
    let mut held = 0;
    let mut recorded = 0;
    for path in corpus_files() {
        let shown = path.display();
        let text = std::fs::read_to_string(&path);
        let text = text.unwrap_or_else(|error| panic!("{shown}: {error}"));
        let case = serde_json::from_str::<Value>(&text);
        let case = case.unwrap_or_else(|error| panic!("{shown}: {error}"));
        let file = path.file_name().and_then(|name| name.to_str());
        let mut framed = Vec::new();
        frames(&case, &mut bound(), &mut framed);
        for (channel, payload) in framed {
            let Some((_, reader)) = READERS.iter().find(|(name, _)| *name == channel) else {
                failed.push(format!("{shown}: {channel} is no channel of the registry"));
                continue;
            };
            let Some(payload) = payload else {
                continue;
            };
            let mut away = None;
            for (i, (named, _, turned, _)) in TURNED_AWAY.iter().enumerate() {
                if file == Some(*named) && same(&said[i], &payload) {
                    found[i] = true;
                    away = Some(turned);
                }
            }
            let (Reader::Frame(read) | Reader::Event(read)) = reader;
            let outcome = read(payload.clone());
            if away.is_none() && outcome.is_ok() {
                held += 1;
                if matches!(reader, Reader::Event(_)) {
                    recorded += 1;
                }
            }
            if let Some(failure) = failure(&payload, outcome, away) {
                failed.push(format!("{shown} {channel}: {failure}"));
            }
        }
    }
    assert_eq!(failed, Vec::<String>::new(), "every payload as it was read");
    let mut missing = Vec::new();
    for (i, (_, _, _, why)) in TURNED_AWAY.iter().enumerate() {
        if !found[i] {
            missing.push(*why);
        }
    }
    assert_eq!(
        missing,
        Vec::<&str>::new(),
        "a payload said to be turned away is not in the corpus"
    );
    assert!(
        held >= 150 && recorded > 0,
        "the corpus gave {held} payloads, {recorded} recorded: the walk reads the wrong thing"
    );
}
