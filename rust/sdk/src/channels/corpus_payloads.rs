//! A client hands on what it was sent: every payload Protocol's conformance
//! corpora state (protocol/conformance/sdk/wire, sdk/live and worker/cases),
//! read as its channel reads it and written back, is the JSON it was (a
//! member its schema says is an integer the same integer, never a float that
//! equals it), and every case is a `ConformanceCase`. A frame's payload is read as its channel's type, by the reader every typed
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
//! left out as it is read. A payload a client turns away is one an `emit`
//! step marks so (`turnedAway`, read off the generated `ConformanceStep`):
//! refused, or read without the members it names; every other is read whole.

use super::{Channel, Recorded};
use crate::types::{
    ConformanceCase, ConformanceStep, ConformanceStepBackendBackend,
    ConformanceStepBackendTurnedAway,
};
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

/// A channel a case names, the payload it states as resolved (`None` when
/// part of it is known only to a run), and what its step says a client does
/// with a payload it turns away.
type Stated = (
    String,
    Option<Value>,
    Option<ConformanceStepBackendTurnedAway>,
);

/// Each frame `case` states, onto `found`, in the case's order: `steps` is
/// the case as written, step by step. Each payload is resolved by the names
/// bound so far, the suite's and its `let` steps'. A frame a `carry` step
/// writes is passed over.
fn stated_frames(case: &ConformanceCase, steps: &[Value], found: &mut Vec<Stated>) {
    assert_eq!(
        case.steps.len(),
        steps.len(),
        "a case read is the case written"
    );
    let mut names = bound();
    for (step, written) in case.steps.iter().zip(steps) {
        let turned_away = match step {
            ConformanceStep::Let(bindings) => {
                for (name, value) in &bindings.r#let {
                    if let Some(value) = stated(&names, value) {
                        names.insert(name.clone(), value);
                    }
                }
                None
            }
            ConformanceStep::Backend(backend)
                if backend.backend == ConformanceStepBackendBackend::Carry =>
            {
                continue;
            }
            ConformanceStep::Backend(backend) => backend.turned_away.as_ref(),
            _ => None,
        };
        frames(written, &names, turned_away, found);
    }
}

/// Each frame `value` states, onto `found`, resolved by `names`, with
/// `turned_away`, what its step says of it. An object's members are walked
/// in the order of their names: only a list orders steps.
fn frames(
    value: &Value,
    names: &Map<String, Value>,
    turned_away: Option<&ConformanceStepBackendTurnedAway>,
    found: &mut Vec<Stated>,
) {
    match value {
        Value::Object(members) => {
            let channel = members.get("channel");
            let payload = members.get("payload");
            if let (Some(Value::String(channel)), Some(payload)) = (channel, payload) {
                found.push((
                    channel.clone(),
                    stated(names, payload),
                    turned_away.cloned(),
                ));
            }
            for key in keys(members) {
                frames(&members[key.as_str()], names, turned_away, found);
            }
        }
        Value::Array(items) => {
            for item in items {
                frames(item, names, turned_away, found);
            }
        }
        _ => {}
    }
}

/// Whether `written`, a payload written back, is the JSON value `stated`
/// was, each from `way`, a JSON pointer. A number written back as an integer
/// is the integer stated. One written back with a fraction is the number
/// stated however it was written, unless `integer` says the member at its way
/// is an integer: then the integer stated was written back as a float that
/// equals it, which is not the same JSON.
fn same(stated: &Value, written: &Value, way: &str, integer: &dyn Fn(&str) -> bool) -> bool {
    match (stated, written) {
        (Value::Number(stated), Value::Number(written)) if written.is_f64() => {
            stated.as_f64() == written.as_f64() && (stated.is_f64() || !integer(way))
        }
        (Value::Object(stated), Value::Object(written)) => {
            if stated.len() != written.len() {
                return false;
            }
            for (key, value) in stated {
                let way = format!("{way}/{}", key.replace('~', "~0").replace('/', "~1"));
                match written.get(key) {
                    Some(back) if same(value, back, &way, integer) => {}
                    _ => return false,
                }
            }
            true
        }
        (Value::Array(stated), Value::Array(written)) => {
            if stated.len() != written.len() {
                return false;
            }
            for (at, (stated, written)) in stated.iter().zip(written).enumerate() {
                if !same(stated, written, &format!("{way}/{at}"), integer) {
                    return false;
                }
            }
            true
        }
        (stated, written) => stated == written,
    }
}

/// Whether the member of `payload` at `way`, a JSON pointer to a number, is
/// one its channel's schema says is an integer: `read`, its channel's
/// reading, refuses the payload with half more and half less there.
fn integer_at(payload: &Value, read: fn(Value) -> Result<Value, String>, way: &str) -> bool {
    let Some(number) = payload.pointer(way).and_then(Value::as_f64) else {
        return false;
    };
    [number + 0.5, number - 0.5].into_iter().all(|fraction| {
        let mut probe = payload.clone();
        if let Some(member) = probe.pointer_mut(way) {
            *member = Value::from(fraction);
        }
        read(probe).is_err()
    })
}

/// The members of `read` that `written` leaves out, each its way and its
/// name, onto `left`. A way is the names of the members it is within and its
/// own, joined by dots, as a `turnedAway` names it; an item of a list is
/// named by its place.
fn left_out(path: &str, read: &Value, written: &Value, left: &mut Vec<(String, String)>) {
    match (read, written) {
        (Value::Object(read), Value::Object(written)) => {
            for key in keys(read) {
                let path = if path.is_empty() {
                    key.clone()
                } else {
                    format!("{path}.{key}")
                };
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
    left_out("", read, written, &mut left);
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
/// as it says, else the failure. `said` is what its step says a client does
/// with it, when it is turned away.
fn failure(
    payload: &Value,
    read: Result<Value, String>,
    said: Option<&ConformanceStepBackendTurnedAway>,
    integer: &dyn Fn(&str) -> bool,
) -> Option<String> {
    match (read, said) {
        (_, Some(ConformanceStepBackendTurnedAway::Text(word))) if word != "refused" => Some(
            format!("{payload} is said to be turned away as {word:?}, which no walk reads"),
        ),
        (Ok(back), Some(ConformanceStepBackendTurnedAway::Text(_))) => Some(format!(
            "{payload} is said to be refused, and was read as {back}"
        )),
        (Err(_), Some(ConformanceStepBackendTurnedAway::Text(_))) => None,
        (Ok(back), Some(ConformanceStepBackendTurnedAway::Object(unread))) => {
            let left = ways(payload, &back, true);
            if left == unread.read_without && same(&without(payload, &back), &back, "", integer) {
                return None;
            }
            Some(format!(
                "{payload} is said to be read without {:?}, and was written back as {back}",
                unread.read_without
            ))
        }
        (Err(why), Some(ConformanceStepBackendTurnedAway::Object(_))) => {
            Some(format!("{payload} is said to be read, and was not: {why}"))
        }
        (Err(why), None) => Some(format!("{payload} was not read: {why}")),
        (Ok(back), None) => {
            let lost = ways(payload, &back, false);
            if !lost.is_empty() {
                Some(format!("{payload} lost {lost:?}, written back as {back}"))
            } else if !same(&without(payload, &back), &back, "", integer) {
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
    let mut failed = Vec::new();
    let mut held = 0;
    let mut recorded = 0;
    let mut turned_away = 0;
    for path in corpus_files() {
        let shown = path.display();
        let text = std::fs::read_to_string(&path);
        let text = text.unwrap_or_else(|error| panic!("{shown}: {error}"));
        let written = serde_json::from_str::<Value>(&text);
        let written = written.unwrap_or_else(|error| panic!("{shown}: {error}"));
        let case = serde_json::from_value::<ConformanceCase>(written.clone());
        let case = case.unwrap_or_else(|error| panic!("{shown}: {error}"));
        let steps = written["steps"].as_array();
        let steps = steps.unwrap_or_else(|| panic!("{shown}: a case has steps"));
        let mut framed = Vec::new();
        stated_frames(&case, steps, &mut framed);
        for (channel, payload, said) in framed {
            let Some((_, reader)) = READERS.iter().find(|(name, _)| *name == channel) else {
                failed.push(format!("{shown}: {channel} is no channel of the registry"));
                continue;
            };
            let Some(payload) = payload else {
                continue;
            };
            let (Reader::Frame(read) | Reader::Event(read)) = reader;
            let outcome = read(payload.clone());
            if said.is_some() {
                turned_away += 1;
            } else if outcome.is_ok() {
                held += 1;
                if matches!(reader, Reader::Event(_)) {
                    recorded += 1;
                }
            }
            let integer = |way: &str| integer_at(&payload, *read, way);
            if let Some(failure) = failure(&payload, outcome, said.as_ref(), &integer) {
                failed.push(format!("{shown} {channel}: {failure}"));
            }
        }
    }
    assert_eq!(failed, Vec::<String>::new(), "every payload as it was read");
    assert!(
        held >= 150 && recorded > 0 && turned_away > 0,
        "the corpus gave {held} payloads, {recorded} recorded, {turned_away} turned away: \
         the walk reads the wrong thing"
    );
}

#[test]
fn a_number_written_back_as_an_integer_is_the_integer_stated_and_one_with_a_fraction_its_value() {
    use serde_json::json;
    let counts = |way: &str| way.ends_with("/total");
    let same = |stated: Value, written: Value| same(&stated, &written, "", &counts);
    assert!(same(json!({ "total": 2 }), json!({ "total": 2 })));
    assert!(!same(json!({ "total": 2 }), json!({ "total": 2.0 })));
    assert!(!same(json!([{ "total": 2 }]), json!([{ "total": 2.0 }])));
    assert!(!same(json!({ "total": 2.0 }), json!({ "total": 2 })));
    assert!(!same(json!({ "total": 2 }), json!({ "total": 3 })));
    assert!(same(
        json!({ "percentage": 50 }),
        json!({ "percentage": 50.0 })
    ));
    assert!(same(
        json!({ "percentage": 0.5 }),
        json!({ "percentage": 0.5 })
    ));
    assert!(!same(
        json!({ "percentage": 50 }),
        json!({ "percentage": 50.5 })
    ));
}

#[test]
fn a_member_is_an_integer_where_its_channels_reading_refuses_a_fraction_there() {
    use serde_json::json;
    let reading = |name: &str| match READERS.iter().find(|(named, _)| *named == name) {
        Some((_, Reader::Frame(read) | Reader::Event(read))) => *read,
        None => panic!("{name} is no channel of the registry"),
    };
    let events = json!({ "response": { "events": [], "total": 0, "resourceId": "r1" } });
    let read = reading("browse:events-result");
    assert!(read(events.clone()).is_ok(), "the events are read");
    assert!(integer_at(&events, read, "/response/total"));
    let progress = json!({
        "resourceId": "r1", "jobId": "job-1", "jobType": "mark", "attempt": 1,
        "percentage": 10, "progress": { "percentage": 10 },
    });
    let read = reading("job:report-progress");
    assert!(read(progress.clone()).is_ok(), "the progress is read");
    assert!(!integer_at(&progress, read, "/percentage"));
}
