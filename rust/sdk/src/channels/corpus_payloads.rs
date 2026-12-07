//! A client hands on what it was sent: every payload Protocol's conformance
//! corpora state (protocol/conformance/sdk/wire, sdk/live and worker/cases),
//! read as its channel reads it and written back, is the JSON it was (a
//! number stated `3` is written back `3`, never `3.0`), and every case is a
//! `ConformanceCase`. A frame's payload is read as its channel's type, by the
//! reader every typed read of the channel uses (`crate::bus::decoded`); a
//! recorded event's payload, which a `record` step hands the backend to
//! record, as its event's own payload, as `Recorded::event` reads it. Which
//! channel reads as which is generated/channel_readers.rs's, from the
//! registry. What a payload states is resolved as the suite resolves it
//! (protocol/conformance/sdk/README.md, Values): `$var` is a value the suite
//! binds before a case begins or a `let` step binds, and `$join` the text its
//! parts make. A payload that captures what only a run tells (an unbound
//! `$var`, or `_`) states nothing to compare, and is passed over. So is one
//! that holds a `$number`, a number by the text it is written as: that text
//! is a read or a written text of json/number-cases.json, which
//! tests/number_cases.rs holds. So is a frame a `carry` step writes: one the gateway never sends, such as one
//! BusFrame refuses, or one it sends only when it exports, whose payload's
//! trace field carries the trace it was sent in; its case holds what the
//! client makes of it. A member that a gateway stamps (its name begins with
//! `_`) and the type does not name is left out as it is read. A payload a
//! client turns away is one an `emit` step marks so (`turnedAway`, read off
//! the generated `ConformanceStep`): refused, or read without the members it
//! names; every other is read whole.

use super::{Channel, Recorded};
use crate::required::read_as;
use crate::types::{
    AnchoredTextAnswer, ConformanceCase, ConformanceStep, ConformanceStepBackendBackend,
    ConformanceStepBackendTurnedAway, JobParams, MarkJobParams,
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
/// it is known only to a run, or is a `$number`.
fn stated(names: &Map<String, Value>, value: &Value) -> Option<Value> {
    match value {
        Value::Object(members) => {
            if members.contains_key("$number") {
                return None;
            }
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
) -> Option<String> {
    match (read, said) {
        (Ok(back), Some(ConformanceStepBackendTurnedAway::Refused(_))) => Some(format!(
            "{payload} is said to be refused, and was read as {back}"
        )),
        (Err(_), Some(ConformanceStepBackendTurnedAway::Refused(_))) => None,
        (Ok(back), Some(ConformanceStepBackendTurnedAway::Object(unread))) => {
            let left = ways(payload, &back, true);
            if left == unread.read_without && without(payload, &back) == back {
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
            } else if without(payload, &back) != back {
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
            if let Some(failure) = failure(&payload, outcome, said.as_ref()) {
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

/// The value `case`, a path under protocol/conformance, binds to `name` in
/// a `let` step, resolved as the suite resolves it.
fn let_bound(case: &str, name: &str) -> Value {
    let manifest = Path::new(env!("CARGO_MANIFEST_DIR"));
    let path = manifest.join("../../protocol/conformance").join(case);
    let text = std::fs::read_to_string(&path);
    let text = text.unwrap_or_else(|error| panic!("{}: {error}", path.display()));
    let written = serde_json::from_str::<Value>(&text);
    let written = written.unwrap_or_else(|error| panic!("{case}: {error}"));
    let steps = written["steps"].as_array();
    let steps = steps.unwrap_or_else(|| panic!("{case}: a case has steps"));
    let value = steps
        .iter()
        .find_map(|step| step.get("let").and_then(|bindings| bindings.get(name)));
    let value = value.unwrap_or_else(|| panic!("{case} binds no `{name}`"));
    let resolved = stated(&bound(), value);
    resolved.unwrap_or_else(|| panic!("{case}'s `{name}` is known only to a run"))
}

/// `value` as the SDK writes it (`json_number::to_string`), read back.
/// serde_json here keeps an object's members sorted, not in the order a case
/// states them, so what is written is held to what is stated as JSON values,
/// whose numbers tell `3` from `3.0`.
fn written_back(value: &impl Serialize) -> Value {
    let text = crate::json_number::to_string(value).expect("written");
    serde_json::from_str(&text).expect("written as JSON")
}

#[test]
fn a_claimed_jobs_params_are_written_back_as_the_record_states_them() {
    let job = let_bound("worker/cases/claim-on-start.json", "job");
    let params = serde_json::from_value::<JobParams>(job["params"].clone());
    let params = params.expect("a job's params");
    let sent = Value::Object(params.rest);
    let read: MarkJobParams = read_as(sent.clone()).expect("a mark job's params");
    assert!(
        matches!(read, MarkJobParams::HighlightingJobParams(_)),
        "the record states a highlighting job"
    );
    assert_eq!(written_back(&read), sent);
}

#[test]
fn anchored_text_is_written_back_as_the_gateway_answers_it() {
    let anchored = let_bound("sdk/wire/content-read.json", "anchored");
    let read: AnchoredTextAnswer = read_as(anchored.clone()).expect("anchored text");
    assert!(
        matches!(read, AnchoredTextAnswer::ExtractedText(_)),
        "the case states extracted text"
    );
    assert_eq!(written_back(&read), anchored);
}
