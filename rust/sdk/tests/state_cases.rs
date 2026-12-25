//! The state units against `protocol/specs/src/client/state-units.json`.
//!
//! Each case is run as the table states it: its units are built over a
//! scripted transport, driven step by step, and held to what the case says
//! they hold and said. What the table may say is held
//! by `.github/scripts/checks/check-state-unit-cases.mjs`; what a case cannot say, the
//! axioms, each unit's own test holds.
//!
//! Every case runs on a runtime of its own, whose clock moves only when the
//! case moves it, and every case that fails is listed: one cannot hide
//! another. Rust calls no method and reads no member by its name, so each
//! method a case invokes and each member it reads has an adapter here, and a
//! census holds the adapters to the table both ways.

mod protocol;

use serde::Serialize;
use serde_json::{Map, Value, json};
use std::any::Any;
use std::collections::{BTreeMap, BTreeSet};
use std::fmt::Display;
use std::panic::{AssertUnwindSafe, catch_unwind};
use std::str::FromStr;
use std::sync::{Arc, LazyLock, Mutex, MutexGuard, PoisonError};
use std::time::Duration;
use tokio::sync::{mpsc, watch};
use tokio_stream::wrappers::UnboundedReceiverStream;
use xynolog::channels::BRIDGED_CHANNELS;
use xynolog::client::{ClientTiming, XynologClient};
use xynolog::errors::{DelegationFailure, XynologError};
use xynolog::prelude::*;
use xynolog::protocol_data::{
    self, ClientStateUnits, ClientStateUnitsAnswer, ClientStateUnitsAnswerSearch,
    ClientStateUnitsAnswers, ClientStateUnitsBusDestroyed, ClientStateUnitsCasesItem,
    ClientStateUnitsCorrelationId, ClientStateUnitsCorrelationIdObject, ClientStateUnitsDeliver,
    ClientStateUnitsDispose, ClientStateUnitsEnded, ClientStateUnitsExpect,
    ClientStateUnitsFixtures, ClientStateUnitsHeard, ClientStateUnitsHeardItem,
    ClientStateUnitsInvoke, ClientStateUnitsMadeValue, ClientStateUnitsObject,
    ClientStateUnitsPass, ClientStateUnitsQueueReply, ClientStateUnitsReopen, ClientStateUnitsSay,
    ClientStateUnitsSearched, ClientStateUnitsSentCount, ClientStateUnitsSentPayloads,
    ClientStateUnitsStepsItem, ClientStateUnitsStepsItemPass, ClientStateUnitsStepsItemString,
    ClientStateUnitsTransport, ClientSurface, ClientTimingItemValue,
};
use xynolog::session::SessionSignals;
use xynolog::state::{
    BeckonStateUnit, GatherStateUnit, HoverDwell, JobsStateUnit, MarkStateUnit, MatchStateUnit,
    SearchPipeline, SearchPipelineOptions, YieldStateUnit,
};
use xynolog::state_unit::StateUnit;
use xynolog::testing::{
    FaultAction, FaultyTransport, RequestLogEntry, TestClientOptions, create_test_client,
};
use xynolog::transport::{Frame, Lagged};
use xynolog::types::FrameRefusal;
use xynolog::types::{BusFrame, ConnectionState, Envelope};
use xynolog::types::{
    GatherAnnotationOptions, GatherResourceOptions, GenerationJobParams, JobsState, MarkJobParams,
};
use xynolog::types::{KbIdentityConflict, SessionEndReason};

/// How many turns of the runtime a settle lets pass: enough for what any case
/// sets going to run to its end, as a paused clock lets it.
const SETTLE_TURNS: usize = 200;

static TABLE: LazyLock<ClientStateUnits> = LazyLock::new(|| {
    protocol_data::client_state_units(&protocol::root())
        .expect("the state-unit table reads as its type")
});

static NAMES: LazyLock<ClientSurface> = LazyLock::new(|| {
    protocol_data::client_surface(&protocol::root()).expect("the names table reads as its type")
});

static TIMING: LazyLock<protocol_data::ClientTiming> = LazyLock::new(|| {
    protocol_data::client_timing(&protocol::root()).expect("the timing table reads as its type")
});

/// Let what is ready run, and what that makes ready, without moving the clock.
async fn settle() {
    for _ in 0..SETTLE_TURNS {
        tokio::task::yield_now().await;
    }
}

fn locked<T>(mutex: &Mutex<T>) -> MutexGuard<'_, T> {
    mutex.lock().unwrap_or_else(PoisonError::into_inner)
}

// ── Reading the table ───────────────────────────────────────────────────

fn text<'a>(value: &'a Value, what: &str) -> Result<&'a str, String> {
    value
        .as_str()
        .ok_or_else(|| format!("{what} is not text: {value}"))
}

fn object<'a>(value: &'a Value, what: &str) -> Result<&'a Map<String, Value>, String> {
    value
        .as_object()
        .ok_or_else(|| format!("{what} is not an object: {value}"))
}

fn field<'a>(members: &'a Map<String, Value>, name: &str) -> Result<&'a Value, String> {
    members
        .get(name)
        .ok_or_else(|| format!("no {name} is stated"))
}

fn index(stated: i64, what: &str) -> Result<usize, String> {
    usize::try_from(stated).map_err(|_| format!("{what} is not a whole number: {stated}"))
}

/// What a member the case may leave out states, where the unit needs it.
fn stated<'a>(member: &'a Option<String>, name: &str) -> Result<&'a str, String> {
    member
        .as_deref()
        .ok_or_else(|| format!("no {name} is stated"))
}

fn parsed<T>(text: &str, name: &str) -> Result<T, String>
where
    T: FromStr,
    T::Err: Display,
{
    text.parse()
        .map_err(|not_one: T::Err| format!("{name}: {not_one}"))
}

fn id<T>(given: &Map<String, Value>, name: &str) -> Result<T, String>
where
    T: FromStr,
    T::Err: Display,
{
    parsed(text(field(given, name)?, name)?, name)
}

fn cases() -> &'static [ClientStateUnitsCasesItem] {
    &TABLE.cases
}

/// The table's fixture `name`. Each fixture is named here: one the table
/// gains does not compile until it is listed.
fn fixture(name: &str) -> Result<&'static Value, String> {
    let ClientStateUnitsFixtures {
        context,
        generation,
    } = &TABLE.fixtures;
    [("context", context), ("generation", generation)]
        .into_iter()
        .find(|(named, _)| *named == name)
        .map(|(_, fixture)| fixture)
        .ok_or_else(|| format!("the table has no fixture {name}"))
}

/// `value` with each `{"$fixture": name}` replaced by the table's fixture.
fn resolved(value: &Value) -> Result<Value, String> {
    match value {
        Value::Array(items) => items
            .iter()
            .map(resolved)
            .collect::<Result<Vec<_>, _>>()
            .map(Value::Array),
        Value::Object(members) => match members.get("$fixture") {
            Some(name) if members.len() == 1 => resolved(fixture(text(name, "a fixture's name")?)?),
            _ => members
                .iter()
                .map(|(key, item)| Ok((key.clone(), resolved(item)?)))
                .collect::<Result<Map<_, _>, String>>()
                .map(Value::Object),
        },
        other => Ok(other.clone()),
    }
}

fn payload(value: &Value) -> Result<Map<String, Value>, String> {
    match resolved(value)? {
        Value::Object(members) => Ok(members),
        other => Err(format!("a payload is an object, not {other}")),
    }
}

/// A method's arguments, by name, each with its fixtures in place.
fn arguments(args: &BTreeMap<String, Value>) -> Result<Map<String, Value>, String> {
    args.iter()
        .map(|(name, value)| Ok((name.clone(), resolved(value)?)))
        .collect()
}

/// A duration's base, from the timing table that owns it.
fn timing_ms(name: &str) -> Result<f64, String> {
    match TIMING.timing.iter().find(|entry| entry.name == name) {
        Some(entry) => match entry.value {
            ClientTimingItemValue::Integer(ms) => Ok(ms as f64),
            ClientTimingItemValue::Object(_) => Err(format!("{name} is a budget, not a duration")),
        },
        None => Err(format!("{name} is no duration of the timing table")),
    }
}

/// A duration as the table states it, in milliseconds.
fn duration_ms(value: &ClientStateUnitsPass) -> Result<f64, String> {
    match value {
        ClientStateUnitsPass::Integer(ms) => Ok(*ms as f64),
        ClientStateUnitsPass::Object(ClientStateUnitsObject {
            timing,
            times,
            plus_ms,
        }) => {
            // A timing states no `times` where it is taken once, and no
            // `plusMs` where nothing is added.
            let base = timing_ms(timing)?;
            Ok(base * times.unwrap_or(1.0) + plus_ms.map_or(0.0, |plus| plus as f64))
        }
    }
}

/// A duration an argument states.
fn argued(value: &Value) -> Result<ClientStateUnitsPass, String> {
    serde_json::from_value(value.clone())
        .map_err(|wrong| format!("{value} is no duration: {wrong}"))
}

fn duration(value: &ClientStateUnitsPass) -> Result<Duration, String> {
    let ms = duration_ms(value)?;
    Duration::try_from_secs_f64(ms / 1000.0).map_err(|wrong| format!("{ms} ms: {wrong}"))
}

/// A whole number of milliseconds the table states.
fn milliseconds(ms: i64) -> Result<Duration, String> {
    u64::try_from(ms)
        .map(Duration::from_millis)
        .map_err(|_| format!("{ms} ms is no duration"))
}

/// A number of whole milliseconds a method takes.
fn ms(value: &ClientStateUnitsPass) -> Result<u64, String> {
    let ms = duration_ms(value)?.round();
    if (0.0..=u64::MAX as f64).contains(&ms) {
        Ok(ms as u64)
    } else {
        Err(format!(
            "{ms} ms is no number of milliseconds a method takes"
        ))
    }
}

/// A duration a unit is made with, which it takes in whole milliseconds.
fn whole_ms(value: &ClientStateUnitsPass) -> Result<Duration, String> {
    let ms = duration_ms(value)?.round();
    Duration::try_from_secs_f64(ms / 1000.0).map_err(|wrong| format!("{ms} ms: {wrong}"))
}

// ── The search a pipeline searches with ─────────────────────────────────

type Answer = Option<Vec<String>>;

type Asked = Arc<Mutex<Vec<(String, mpsc::UnboundedSender<Answer>)>>>;

/// What a case's search pipeline searches with: it records each query it is
/// asked, and gives each the answers a step gives it.
#[derive(Clone, Default)]
struct Searches {
    asked: Asked,
}

/// The search itself: each query it is asked goes into `asked`, with what
/// answers it.
fn searching(asked: Asked) -> impl Fn(&str) -> UnboundedReceiverStream<Answer> + Send + 'static {
    move |query: &str| {
        let (answers, given) = mpsc::unbounded_channel();
        locked(&asked).push((query.to_owned(), answers));
        UnboundedReceiverStream::new(given)
    }
}

impl Searches {
    /// Answer the `nth` query.
    fn answer(&self, nth: usize, results: Answer) -> Result<(), String> {
        let asked = locked(&self.asked);
        let (_, answers) = asked
            .get(nth)
            .ok_or_else(|| format!("query #{nth} was not asked"))?;
        // One that was abandoned has nobody to give it to.
        let _ = answers.send(results);
        Ok(())
    }

    fn queries(&self) -> Vec<String> {
        locked(&self.asked)
            .iter()
            .map(|(query, _)| query.clone())
            .collect()
    }
}

// ── The units, and how each is made ─────────────────────────────────────

enum Unit {
    Match(MatchStateUnit),
    Beckon(BeckonStateUnit),
    HoverDwell(HoverDwell),
    Gather(GatherStateUnit),
    Search(SearchPipeline<String>),
    Yield(YieldStateUnit),
    Mark(MarkStateUnit),
    Jobs(JobsStateUnit),
    SessionSignals(SessionSignals),
}

fn not_a(kind: &str) -> String {
    format!("the unit is no {kind}")
}

impl Unit {
    fn state_unit(&self) -> &dyn StateUnit {
        match self {
            Unit::Match(unit) => unit,
            Unit::Beckon(unit) => unit,
            Unit::HoverDwell(unit) => unit,
            Unit::Gather(unit) => unit,
            Unit::Search(unit) => unit,
            Unit::Yield(unit) => unit,
            Unit::Mark(unit) => unit,
            Unit::Jobs(unit) => unit,
            Unit::SessionSignals(unit) => unit,
        }
    }

    fn dispose(&self) {
        self.state_unit().dispose();
    }

    fn as_beckon(&self) -> Result<&BeckonStateUnit, String> {
        match self {
            Unit::Beckon(unit) => Ok(unit),
            _ => Err(not_a("beckon")),
        }
    }

    fn as_hover_dwell(&self) -> Result<&HoverDwell, String> {
        match self {
            Unit::HoverDwell(unit) => Ok(unit),
            _ => Err(not_a("hoverDwell")),
        }
    }

    fn as_gather(&self) -> Result<&GatherStateUnit, String> {
        match self {
            Unit::Gather(unit) => Ok(unit),
            _ => Err(not_a("gather")),
        }
    }

    fn as_search(&self) -> Result<&SearchPipeline<String>, String> {
        match self {
            Unit::Search(unit) => Ok(unit),
            _ => Err(not_a("search")),
        }
    }

    fn as_yield(&self) -> Result<&YieldStateUnit, String> {
        match self {
            Unit::Yield(unit) => Ok(unit),
            _ => Err(not_a("yield")),
        }
    }

    fn as_mark(&self) -> Result<&MarkStateUnit, String> {
        match self {
            Unit::Mark(unit) => Ok(unit),
            _ => Err(not_a("mark")),
        }
    }

    fn as_jobs(&self) -> Result<&JobsStateUnit, String> {
        match self {
            Unit::Jobs(unit) => Ok(unit),
            _ => Err(not_a("jobs")),
        }
    }

    fn as_session_signals(&self) -> Result<&SessionSignals, String> {
        match self {
            Unit::SessionSignals(unit) => Ok(unit),
            _ => Err(not_a("sessionSignals")),
        }
    }
}

type Make = fn(&Arc<XynologClient>, &Searches, &ClientStateUnitsMadeValue) -> Result<Unit, String>;

/// How this SDK makes a unit, from the client and what the case makes
/// it from.
struct Maker {
    unit: &'static str,
    make: Make,
}

fn search_pipeline(
    searches: &Searches,
    made: &ClientStateUnitsMadeValue,
) -> Result<SearchPipeline<String>, String> {
    // What a case leaves out is the pipeline's own.
    let mut options = SearchPipelineOptions::default();
    if let Some(debounce) = made.debounce_ms {
        options.debounce = milliseconds(debounce)?;
    }
    if let Some(query) = &made.initial_query {
        options.initial_query = query.clone();
    }
    Ok(SearchPipeline::new(
        searching(searches.asked.clone()),
        options,
    ))
}

fn makers() -> Vec<Maker> {
    vec![
        Maker {
            unit: "match",
            make: |client, _, _| Ok(Unit::Match(MatchStateUnit::new(client.clone()))),
        },
        Maker {
            unit: "beckon",
            make: |client, _, made| {
                Ok(Unit::Beckon(BeckonStateUnit::new(
                    client.clone(),
                    &parsed(stated(&made.resource_id, "resourceId")?, "resourceId")?,
                )))
            },
        },
        Maker {
            unit: "hoverDwell",
            make: |client, _, made| {
                let delay = whole_ms(made.delay_ms.as_ref().ok_or("no delayMs is stated")?)?;
                let client = client.clone();
                Ok(Unit::HoverDwell(HoverDwell::new(
                    move |annotation_id| {
                        client
                            .beckon
                            .hover(annotation_id)
                            .expect("a hover is written")
                    },
                    delay,
                )))
            },
        },
        Maker {
            unit: "gather",
            make: |client, _, made| {
                Ok(Unit::Gather(GatherStateUnit::new(
                    client.clone(),
                    &parsed(stated(&made.resource_id, "resourceId")?, "resourceId")?,
                )))
            },
        },
        Maker {
            unit: "search",
            make: |_, searches, made| search_pipeline(searches, made).map(Unit::Search),
        },
        Maker {
            unit: "yield",
            make: |client, _, made| {
                Ok(Unit::Yield(YieldStateUnit::new(
                    client.clone(),
                    stated(&made.locale, "locale")?,
                )))
            },
        },
        Maker {
            unit: "mark",
            make: |client, _, made| {
                Ok(Unit::Mark(MarkStateUnit::new(
                    client.clone(),
                    &parsed(stated(&made.resource_id, "resourceId")?, "resourceId")?,
                )))
            },
        },
        Maker {
            unit: "jobs",
            make: |client, _, made| {
                let resource_id = made
                    .resource_id
                    .as_deref()
                    .map(|given| parsed(given, "resourceId"))
                    .transpose()?;
                Ok(Unit::Jobs(JobsStateUnit::new(
                    client.clone(),
                    resource_id.as_ref(),
                )))
            },
        },
        Maker {
            unit: "sessionSignals",
            make: |_, _, _| Ok(Unit::SessionSignals(SessionSignals::new())),
        },
    ]
}

// ── The methods a case invokes ──────────────────────────────────────────

type Invoke = fn(&Unit, &Map<String, Value>) -> Result<(), String>;

/// A unit's method, as a case calls it: with its arguments by the names of
/// the parameters it takes.
struct Adapter {
    unit: &'static str,
    method: &'static str,
    parameters: &'static [&'static str],
    call: Invoke,
}

/// Every reason a session ends for. The match is the compiler's census: a
/// reason added to the enum does not compile here until it is listed.
fn session_end_reasons() -> [SessionEndReason; 2] {
    let every = [SessionEndReason::Expired, SessionEndReason::Refused];
    for reason in every {
        match reason {
            SessionEndReason::Expired | SessionEndReason::Refused => {}
        }
    }
    every
}

fn session_end_reason(value: &Value) -> Result<SessionEndReason, String> {
    let named = text(value, "a reason")?;
    session_end_reasons()
        .into_iter()
        .find(|reason| reason.as_str() == named)
        .ok_or_else(|| format!("no session ends for the reason {named}"))
}

fn adapters() -> Vec<Adapter> {
    vec![
        Adapter {
            unit: "beckon",
            method: "focus",
            parameters: &["annotationId"],
            call: |unit, args| {
                unit.as_beckon()?.focus(&id(args, "annotationId")?);
                Ok(())
            },
        },
        Adapter {
            unit: "gather",
            method: "gatherAnnotation",
            parameters: &["annotationId", "options"],
            call: |unit, args| {
                let options = args
                    .get("options")
                    .map(|stated| {
                        serde_json::from_value::<GatherAnnotationOptions>(stated.clone())
                            .map_err(|refused| format!("options are not options: {refused}"))
                    })
                    .transpose()?
                    .unwrap_or_default();
                unit.as_gather()?
                    .gather_annotation(&id(args, "annotationId")?, options);
                Ok(())
            },
        },
        Adapter {
            unit: "gather",
            method: "gatherResource",
            parameters: &["resourceId"],
            call: |unit, args| {
                unit.as_gather()?
                    .gather_resource(&id(args, "resourceId")?, GatherResourceOptions::default());
                Ok(())
            },
        },
        Adapter {
            unit: "hoverDwell",
            method: "enter",
            parameters: &["annotationId"],
            call: |unit, args| {
                unit.as_hover_dwell()?.enter(&id(args, "annotationId")?);
                Ok(())
            },
        },
        Adapter {
            unit: "hoverDwell",
            method: "leave",
            parameters: &[],
            call: |unit, _| {
                unit.as_hover_dwell()?.leave();
                Ok(())
            },
        },
        Adapter {
            unit: "search",
            method: "setQuery",
            parameters: &["value"],
            call: |unit, args| {
                unit.as_search()?
                    .set_query(text(field(args, "value")?, "a query")?);
                Ok(())
            },
        },
        Adapter {
            unit: "sessionSignals",
            method: "notifySessionEnded",
            parameters: &["reason"],
            call: |unit, args| {
                unit.as_session_signals()?
                    .notify_session_ended(session_end_reason(field(args, "reason")?)?);
                Ok(())
            },
        },
        Adapter {
            unit: "sessionSignals",
            method: "notifyPermissionDenied",
            parameters: &["detail"],
            call: |unit, args| {
                let detail = field(args, "detail")?;
                let detail = if detail.is_null() {
                    None
                } else {
                    Some(text(detail, "a detail")?)
                };
                unit.as_session_signals()?.notify_permission_denied(detail);
                Ok(())
            },
        },
        Adapter {
            unit: "sessionSignals",
            method: "notifyKbIdentityConflict",
            parameters: &["conflict"],
            call: |unit, args| {
                let conflict = object(field(args, "conflict")?, "a conflict")?;
                unit.as_session_signals()?
                    .notify_kb_identity_conflict(KbIdentityConflict {
                        expected_did: id(conflict, "expectedDid")?,
                        observed_did: id(conflict, "observedDid")?,
                    });
                Ok(())
            },
        },
        Adapter {
            unit: "sessionSignals",
            method: "acknowledgeSessionEnded",
            parameters: &[],
            call: |unit, _| {
                unit.as_session_signals()?.acknowledge_session_ended();
                Ok(())
            },
        },
        Adapter {
            unit: "sessionSignals",
            method: "acknowledgePermissionDenied",
            parameters: &[],
            call: |unit, _| {
                unit.as_session_signals()?.acknowledge_permission_denied();
                Ok(())
            },
        },
        Adapter {
            unit: "sessionSignals",
            method: "acknowledgeKbIdentityConflict",
            parameters: &[],
            call: |unit, _| {
                unit.as_session_signals()?
                    .acknowledge_kb_identity_conflict();
                Ok(())
            },
        },
        Adapter {
            unit: "yield",
            method: "generate",
            parameters: &["params", "stallDeadlineMs"],
            call: |unit, args| {
                let params: GenerationJobParams =
                    serde_json::from_value(field(args, "params")?.clone())
                        .map_err(|wrong| format!("params: {wrong}"))?;
                let stall_deadline_ms = args
                    .get("stallDeadlineMs")
                    .map(|stated| ms(&argued(stated)?))
                    .transpose()?;
                unit.as_yield()?.generate(params, stall_deadline_ms);
                Ok(())
            },
        },
        Adapter {
            unit: "yield",
            method: "dismissProgress",
            parameters: &[],
            call: |unit, _| {
                unit.as_yield()?.dismiss_progress();
                Ok(())
            },
        },
        Adapter {
            unit: "mark",
            method: "requestDelegate",
            parameters: &["params"],
            call: |unit, args| {
                let params: MarkJobParams = serde_json::from_value(field(args, "params")?.clone())
                    .map_err(|wrong| format!("params: {wrong}"))?;
                unit.as_mark()?.request_delegate(params);
                Ok(())
            },
        },
        Adapter {
            unit: "mark",
            method: "cancelPending",
            parameters: &[],
            call: |unit, _| {
                unit.as_mark()?.cancel_pending();
                Ok(())
            },
        },
        Adapter {
            unit: "mark",
            method: "dismissProgress",
            parameters: &[],
            call: |unit, _| {
                unit.as_mark()?.dismiss_progress();
                Ok(())
            },
        },
    ]
}

fn adapter(unit: &str, method: &str) -> Result<Adapter, String> {
    adapters()
        .into_iter()
        .find(|adapter| adapter.unit == unit && adapter.method == method)
        .ok_or_else(|| format!("no adapter calls {unit}.{method}"))
}

// ── The members a case reads, as the wire writes them ───────────────────

/// What a member holds: a value as the wire writes it, but that an error,
/// wherever in it one is, is known for one, by its code and its message.
enum Reading {
    /// Neither an object nor an array.
    Plain(Value),
    Items(Vec<Reading>),
    Members(BTreeMap<String, Reading>),
    Error {
        code: String,
        message: String,
    },
}

impl From<Value> for Reading {
    fn from(value: Value) -> Reading {
        match value {
            Value::Array(items) => Reading::Items(items.into_iter().map(Reading::from).collect()),
            Value::Object(members) => Reading::Members(
                members
                    .into_iter()
                    .map(|(name, member)| (name, Reading::from(member)))
                    .collect(),
            ),
            plain => Reading::Plain(plain),
        }
    }
}

impl Reading {
    fn written(&self) -> Value {
        match self {
            Reading::Plain(value) => value.clone(),
            Reading::Items(items) => items.iter().map(Reading::written).collect(),
            Reading::Members(members) => members
                .iter()
                .map(|(name, member)| (name.clone(), member.written()))
                .collect(),
            Reading::Error { code, message } => json!({ "code": code, "message": message }),
        }
    }
}

/// A member now: what it holds, and whether its readers have ended.
struct Member {
    reading: Reading,
    ended: bool,
}

fn member<T>(
    receiver: watch::Receiver<T>,
    write: impl FnOnce(&T) -> Result<Reading, String>,
) -> Result<Member, String> {
    let ended = receiver.has_changed().is_err();
    let reading = write(&receiver.borrow())?;
    Ok(Member { reading, ended })
}

fn model<T: Serialize>(held: &T) -> Result<Reading, String> {
    serde_json::to_value(held)
        .map(Reading::from)
        .map_err(|wrong| format!("it holds what the wire cannot write: {wrong}"))
}

/// A failure a unit holds, by its code and its message. A registry's refusal
/// of a knowledge base it does not hold is no unit's.
fn failure(error: &XynologError) -> Result<Reading, String> {
    let (code, message) = match error {
        XynologError::Bus(error) => (error.code.as_str(), &error.message),
        XynologError::Transport(error) => (error.code.as_str(), &error.message),
        XynologError::Job(error) => (error.code.as_str(), &error.message),
        XynologError::Session(error) => (error.code.as_str(), &error.message),
        XynologError::UnknownKb(refused) => {
            return Err(format!("a unit holds a registry's refusal: {refused}"));
        }
    };
    Ok(Reading::Error {
        code: code.to_owned(),
        message: message.clone(),
    })
}

/// A member that holds an error, or nothing.
fn maybe<E>(
    write: fn(&E) -> Result<Reading, String>,
) -> impl FnOnce(&Option<E>) -> Result<Reading, String> {
    move |held| held.as_ref().map_or(Ok(Reading::Plain(Value::Null)), write)
}

/// A delegated job's failure a unit holds, by its code and its message.
fn delegation_failure(failure: &DelegationFailure) -> Result<Reading, String> {
    let message = match failure {
        DelegationFailure::Job(error) => &error.message,
        DelegationFailure::Bus(error) => &error.message,
        DelegationFailure::Transport(error) => &error.message,
    };
    Ok(Reading::Error {
        code: failure.code().as_str().to_owned(),
        message: message.clone(),
    })
}

/// The jobs' state, which has no wire form: it holds an error. It is written
/// by its members, and one that holds nothing is left out.
fn jobs_state(held: &JobsState) -> Result<Reading, String> {
    let JobsState {
        jobs,
        is_listed,
        failure: failed,
    } = held;
    let mut members = BTreeMap::from([
        ("jobs".to_owned(), model(jobs)?),
        ("isListed".to_owned(), model(is_listed)?),
    ]);
    if let Some(failed) = failed {
        let error = failed
            .downcast_ref::<XynologError>()
            .ok_or_else(|| format!("its failure is no error of the SDK's: {failed}"))?;
        members.insert("failure".to_owned(), failure(error)?);
    }
    Ok(Reading::Members(members))
}

type Read = fn(&Unit) -> Result<Member, String>;

/// A unit's member, as a case reads it: by its name.
struct Reader {
    unit: &'static str,
    member: &'static str,
    read: Read,
}

fn readers() -> Vec<Reader> {
    vec![
        Reader {
            unit: "beckon",
            member: "hoveredAnnotationId",
            read: |unit| member(unit.as_beckon()?.hovered_annotation_id(), model),
        },
        Reader {
            unit: "gather",
            member: "context",
            read: |unit| member(unit.as_gather()?.context(), model),
        },
        Reader {
            unit: "gather",
            member: "loading",
            read: |unit| member(unit.as_gather()?.loading(), model),
        },
        Reader {
            unit: "gather",
            member: "error",
            read: |unit| member(unit.as_gather()?.error(), maybe(failure)),
        },
        Reader {
            unit: "gather",
            member: "annotationId",
            read: |unit| member(unit.as_gather()?.annotation_id(), model),
        },
        Reader {
            unit: "gather",
            member: "resourceContext",
            read: |unit| member(unit.as_gather()?.resource_context(), model),
        },
        Reader {
            unit: "gather",
            member: "resourceLoading",
            read: |unit| member(unit.as_gather()?.resource_loading(), model),
        },
        Reader {
            unit: "gather",
            member: "resourceError",
            read: |unit| member(unit.as_gather()?.resource_error(), maybe(failure)),
        },
        Reader {
            unit: "search",
            member: "query",
            read: |unit| member(unit.as_search()?.query(), model),
        },
        Reader {
            unit: "search",
            member: "state",
            read: |unit| member(unit.as_search()?.state(), model),
        },
        Reader {
            unit: "yield",
            member: "isGenerating",
            read: |unit| member(unit.as_yield()?.is_generating(), model),
        },
        Reader {
            unit: "yield",
            member: "progress",
            read: |unit| member(unit.as_yield()?.progress(), model),
        },
        Reader {
            unit: "yield",
            member: "outcome",
            read: |unit| member(unit.as_yield()?.outcome(), model),
        },
        Reader {
            unit: "yield",
            member: "failure",
            read: |unit| member(unit.as_yield()?.failure(), maybe(delegation_failure)),
        },
        Reader {
            unit: "yield",
            member: "jobId",
            read: |unit| member(unit.as_yield()?.job_id(), model),
        },
        Reader {
            unit: "mark",
            member: "pendingAnnotation",
            read: |unit| member(unit.as_mark()?.pending_annotation(), model),
        },
        Reader {
            unit: "mark",
            member: "delegatingMotivation",
            read: |unit| member(unit.as_mark()?.delegating_motivation(), model),
        },
        Reader {
            unit: "mark",
            member: "progress",
            read: |unit| member(unit.as_mark()?.progress(), model),
        },
        Reader {
            unit: "mark",
            member: "progressMotivation",
            read: |unit| member(unit.as_mark()?.progress_motivation(), model),
        },
        Reader {
            unit: "mark",
            member: "failure",
            read: |unit| member(unit.as_mark()?.failure(), maybe(delegation_failure)),
        },
        Reader {
            unit: "mark",
            member: "jobId",
            read: |unit| member(unit.as_mark()?.job_id(), model),
        },
        Reader {
            unit: "jobs",
            member: "state",
            read: |unit| member(unit.as_jobs()?.state(), jobs_state),
        },
        Reader {
            unit: "sessionSignals",
            member: "sessionEnded",
            read: |unit| member(unit.as_session_signals()?.session_ended(), model),
        },
        Reader {
            unit: "sessionSignals",
            member: "permissionDenied",
            read: |unit| member(unit.as_session_signals()?.permission_denied(), model),
        },
        Reader {
            unit: "sessionSignals",
            member: "kbIdentityConflict",
            read: |unit| member(unit.as_session_signals()?.kb_identity_conflict(), model),
        },
    ]
}

fn reader(unit: &str, member: &str) -> Result<Reader, String> {
    readers()
        .into_iter()
        .find(|reader| reader.unit == unit && reader.member == member)
        .ok_or_else(|| format!("no reader reads {unit}.{member}"))
}

/// Whether `actual` is what `expected` states: exactly, but where `$has` asks
/// only for some members, and of an error, wherever it is, only what is
/// stated.
fn matches(expected: &Value, actual: &Reading) -> bool {
    match (expected, actual) {
        (Value::Object(stated), Reading::Error { code, message }) => {
            stated.iter().all(|(name, value)| match name.as_str() {
                "code" => value == code,
                "message" => value == message,
                _ => false,
            })
        }
        (Value::Object(stated), Reading::Members(actual)) => {
            let holds = |stated: &Map<String, Value>| {
                stated
                    .iter()
                    .all(|(key, value)| actual.get(key).is_some_and(|other| matches(value, other)))
            };
            match stated.get("$has") {
                Some(Value::Object(some)) if stated.len() == 1 => holds(some),
                _ => stated.len() == actual.len() && holds(stated),
            }
        }
        (Value::Array(stated), Reading::Items(actual)) => {
            stated.len() == actual.len()
                && stated
                    .iter()
                    .zip(actual)
                    .all(|(one, other)| matches(one, other))
        }
        (_, Reading::Plain(actual)) => expected == actual,
        _ => false,
    }
}

// ── The transport ───────────────────────────────────────────────────────

fn jobs(operation: &str, _asked: &Map<String, Value>) -> Result<Option<Value>, String> {
    match operation {
        "job:create" => Ok(Some(json!({ "jobId": "job-1" }))),
        "job:status-requested" => Ok(Some(json!({
            "status": "running",
            "metadata": {
                "id": "job-1",
                "type": "mark",
                "userId": "did:web:example.org:users:alice",
                "created": "2026-10-01T00:00:00.000Z",
                "revision": 2,
                "retryCount": 0,
                "maxRetries": 1,
            },
            "params": { "resourceId": "res-1" },
            "startedAt": "2026-10-01T00:00:01.000Z",
            "progress": {},
        }))),
        other => Err(format!("{other} is refused here")),
    }
}

/// A queued response: one, or none for a reply that carries none.
fn response(value: &Value) -> Result<Option<Value>, String> {
    Ok(match resolved(value)? {
        Value::Null => None,
        given => Some(given),
    })
}

/// The transport a case states. Its stream carries what a client's does: the
/// replies and the broadcasts, never the requests.
fn transport_of(stated: &ClientStateUnitsTransport) -> Result<FaultyTransport, String> {
    let schedule = match stated.delay_ms {
        Some(delay) => vec![FaultAction::Delay(milliseconds(delay)?)],
        None => Vec::new(),
    };
    let transport = match stated.answers {
        ClientStateUnitsAnswers::Never => {
            if !schedule.is_empty() {
                return Err("a transport that never answers holds no reply".to_owned());
            }
            FaultyTransport::answering(BRIDGED_CHANNELS, vec![FaultAction::DropReply], |_, _| {
                Ok(None)
            })
        }
        ClientStateUnitsAnswers::Refuses => FaultyTransport::new(BRIDGED_CHANNELS, schedule),
        ClientStateUnitsAnswers::Jobs => {
            FaultyTransport::answering(BRIDGED_CHANNELS, schedule, jobs)
        }
    };
    for (operation, responses) in stated.replies.iter().flatten() {
        let responses = responses
            .iter()
            .map(response)
            .collect::<Result<Vec<_>, _>>()?;
        transport.queue_reply(operation, responses);
    }
    Ok(transport)
}

fn requests(transport: &FaultyTransport, channel: &str) -> Vec<RequestLogEntry> {
    transport
        .request_log()
        .into_iter()
        .filter(|entry| entry.channel == channel)
        .collect()
}

/// The correlation id the `nth` request sent on `channel` carried.
fn request_id(
    transport: &FaultyTransport,
    channel: &str,
    nth: usize,
) -> Result<Option<String>, String> {
    requests(transport, channel)
        .into_iter()
        .nth(nth)
        .map(|entry| entry.correlation_id)
        .ok_or_else(|| format!("request #{nth} on {channel} was not sent"))
}

// ── A case, played ──────────────────────────────────────────────────────

/// What the `listen` channels carried, in order.
type Heard = Arc<Mutex<Vec<Result<Result<Frame, FrameRefusal>, Lagged>>>>;

struct World {
    kind: String,
    client: Arc<XynologClient>,
    transport: FaultyTransport,
    searches: Searches,
    units: BTreeMap<String, Unit>,
    heard: Heard,
    /// How much of what was heard a `heard` step has checked.
    told: usize,
}

impl World {
    fn unit(&self, name: &str) -> Result<&Unit, String> {
        self.units
            .get(name)
            .ok_or_else(|| format!("no unit {name} was made"))
    }

    fn read(&self, name: &str, member: &str) -> Result<Member, String> {
        (reader(&self.kind, member)?.read)(self.unit(name)?)
    }

    async fn perform(&mut self, step: &ClientStateUnitsStepsItem) -> Result<(), String> {
        match step {
            ClientStateUnitsStepsItem::String(ClientStateUnitsStepsItemString::Value) => {
                settle().await;
            }
            ClientStateUnitsStepsItem::Say(ClientStateUnitsSay {
                say,
                correlation_id,
                payload: stated,
            }) => {
                self.client.bus().emit(
                    say,
                    payload(stated)?,
                    Envelope {
                        correlation_id: correlation_id.clone(),
                        scope: None,
                    },
                );
            }
            ClientStateUnitsStepsItem::Deliver(ClientStateUnitsDeliver {
                deliver,
                correlation_id,
                payload: stated,
            }) => {
                self.transport.deliver(Frame {
                    bus_frame: BusFrame {
                        channel: deliver.clone(),
                        payload: payload(stated)?,
                        correlation_id: correlation_id.clone(),
                        scope: None,
                    },
                    trace: None,
                    stream_id: None,
                });
            }
            ClientStateUnitsStepsItem::Answer(ClientStateUnitsAnswer {
                answer,
                nth,
                reply,
                payload: stated,
            }) => {
                let asked = request_id(&self.transport, answer, index(*nth, "a request's place")?)?;
                self.transport.deliver(Frame {
                    bus_frame: BusFrame {
                        channel: reply.clone(),
                        payload: payload(stated)?,
                        correlation_id: asked,
                        scope: None,
                    },
                    trace: None,
                    stream_id: None,
                });
            }
            ClientStateUnitsStepsItem::QueueReply(ClientStateUnitsQueueReply {
                queue_reply,
                response: stated,
            }) => {
                self.transport.queue_reply(queue_reply, [response(stated)?]);
            }
            ClientStateUnitsStepsItem::Invoke(ClientStateUnitsInvoke {
                invoke: method,
                of,
                args,
            }) => {
                let unit = self.unit(of)?;
                let args = arguments(args)?;
                let adapter = adapter(&self.kind, method)?;
                if let Some(unknown) = args
                    .keys()
                    .find(|name| !adapter.parameters.contains(&name.as_str()))
                {
                    return Err(format!("{}.{method} takes no {unknown}", self.kind));
                }
                (adapter.call)(unit, &args)?;
            }
            ClientStateUnitsStepsItem::Pass(ClientStateUnitsStepsItemPass { pass }) => {
                // What is ready runs at the time it became ready, before the clock
                // moves; what falls due runs to its end, each at its own time.
                let passed = duration(pass)?;
                settle().await;
                tokio::time::sleep(passed).await;
                settle().await;
            }
            ClientStateUnitsStepsItem::Dispose(ClientStateUnitsDispose { dispose }) => {
                self.unit(dispose)?.dispose();
            }
            ClientStateUnitsStepsItem::Reopen(ClientStateUnitsReopen { .. }) => {
                self.transport.set_state(ConnectionState::Reconnecting);
                self.transport.set_state(ConnectionState::Open);
            }
            ClientStateUnitsStepsItem::AnswerSearch(ClientStateUnitsAnswerSearch {
                answer_search,
                results,
            }) => {
                self.searches
                    .answer(index(*answer_search, "a query's place")?, results.clone())?;
            }
            ClientStateUnitsStepsItem::Searched(ClientStateUnitsSearched { searched }) => {
                let queries = self.searches.queries();
                if &queries != searched {
                    return Err(format!("the search was asked {queries:?}"));
                }
            }
            ClientStateUnitsStepsItem::Expect(ClientStateUnitsExpect { expect }) => {
                for (name, members) in expect {
                    for (member, value) in members {
                        let reading = self.read(name, member)?.reading;
                        if !matches(&resolved(value)?, &reading) {
                            return Err(format!(
                                "{name}.{member} holds {}, not {value}",
                                reading.written()
                            ));
                        }
                    }
                }
            }
            ClientStateUnitsStepsItem::SentCount(ClientStateUnitsSentCount { sent, count }) => {
                let held = requests(&self.transport, sent).len();
                let count = index(*count, "a count")?;
                if held != count {
                    return Err(format!("{held} requests were sent on {sent}, not {count}"));
                }
            }
            ClientStateUnitsStepsItem::SentPayloads(ClientStateUnitsSentPayloads {
                sent: channel,
                payloads,
            }) => {
                let sent = Value::Array(
                    requests(&self.transport, channel)
                        .into_iter()
                        .map(|entry| Value::Object(entry.payload))
                        .collect(),
                );
                let payloads = payloads
                    .iter()
                    .map(resolved)
                    .collect::<Result<Vec<_>, _>>()?;
                let sent = Reading::from(sent);
                if !matches(&Value::Array(payloads), &sent) {
                    return Err(format!("sent on {channel}: {}", sent.written()));
                }
            }
            ClientStateUnitsStepsItem::NothingSent(_) => {
                let sent: Vec<String> = self
                    .transport
                    .request_log()
                    .into_iter()
                    .map(|entry| entry.channel)
                    .collect();
                if !sent.is_empty() {
                    return Err(format!("requests were sent: {sent:?}"));
                }
            }
            ClientStateUnitsStepsItem::Heard(ClientStateUnitsHeard { heard: stated }) => {
                settle().await;
                let frames = locked(&self.heard)[self.told..]
                    .iter()
                    .cloned()
                    .map(|heard| match heard {
                        Ok(Ok(frame)) => Ok(frame),
                        Ok(Err(refusal)) => Err(format!(
                            "the listen channels' reader was given a refusal: {refusal:?}"
                        )),
                        Err(lagged) => Err(format!(
                            "the listen channels' reader fell behind by {}",
                            lagged.0
                        )),
                    })
                    .collect::<Result<Vec<Frame>, String>>()?;
                self.check_heard(stated, &frames)?;
                self.told += frames.len();
            }
            ClientStateUnitsStepsItem::Ended(ClientStateUnitsEnded { ended }) => {
                for (name, members) in ended {
                    for member in members {
                        if !self.read(name, member)?.ended {
                            return Err(format!("{name}.{member} has not ended"));
                        }
                    }
                }
            }
            ClientStateUnitsStepsItem::BusDestroyed(ClientStateUnitsBusDestroyed {
                bus_destroyed: stated,
            }) => {
                let destroyed = self.client.bus().destroyed();
                if destroyed != *stated {
                    let not = if destroyed { "" } else { " not" };
                    return Err(format!("the client's bus is{not} destroyed"));
                }
            }
        }
        Ok(())
    }

    fn check_heard(
        &self,
        stated: &[ClientStateUnitsHeardItem],
        frames: &[Frame],
    ) -> Result<(), String> {
        let got = Value::Array(
            frames
                .iter()
                .map(|frame| {
                    json!({
                        "channel": frame.bus_frame.channel,
                        "payload": frame.bus_frame.payload,
                        "correlationId": frame.bus_frame.correlation_id,
                    })
                })
                .collect(),
        );
        if stated.len() != frames.len() {
            return Err(format!("heard {got}"));
        }
        for (wanted, frame) in stated.iter().zip(frames) {
            let expected_id = match &wanted.correlation_id {
                None => None,
                Some(ClientStateUnitsCorrelationId::String(given)) => Some(given.clone()),
                Some(ClientStateUnitsCorrelationId::Object(
                    ClientStateUnitsCorrelationIdObject { sent, nth },
                )) => request_id(&self.transport, sent, index(*nth, "a request's place")?)?,
            };
            let payload = resolved(&wanted.payload)?;
            if frame.bus_frame.channel != wanted.channel
                || !matches(
                    &payload,
                    &Reading::from(Value::Object(frame.bus_frame.payload.clone())),
                )
                || frame.bus_frame.correlation_id != expected_id
            {
                return Err(format!("heard {got}"));
            }
        }
        Ok(())
    }
}

async fn play(case: &ClientStateUnitsCasesItem) -> Result<(), String> {
    let kind = case.unit.clone();
    let make = makers()
        .into_iter()
        .find(|maker| maker.unit == kind)
        .ok_or_else(|| format!("this runner makes no {kind}"))?
        .make;
    let transport = transport_of(&case.transport)?;
    let client = create_test_client(TestClientOptions {
        transport: Some(transport.clone()),
        ..TestClientOptions::new(ClientTiming::default())
    })
    .client;
    let searches = Searches::default();
    let mut units = BTreeMap::new();
    for (name, given) in &case.made {
        units.insert(name.clone(), make(&client, &searches, given)?);
    }
    let channels: Vec<&str> = case.listen.iter().flatten().map(String::as_str).collect();
    let heard = Heard::default();
    // Taken now, before anything runs, so what is said from the moment the
    // units are made is heard.
    let collector = (!channels.is_empty()).then(|| {
        let mut frames = client.bus().frames_among(&channels);
        let heard = heard.clone();
        tokio::spawn(async move {
            while let Some(frame) = frames.next().await {
                locked(&heard).push(frame);
            }
        })
    });
    let mut world = World {
        kind,
        client,
        transport,
        searches,
        units,
        heard,
        told: 0,
    };
    let mut outcome = Ok(());
    for (at, step) in case.steps.iter().enumerate() {
        if let Err(broken) = world.perform(step).await {
            outcome = Err(format!("steps[{at}] {step:?}: {broken}"));
            break;
        }
    }
    for unit in world.units.values() {
        unit.dispose();
    }
    if let Some(collector) = collector {
        collector.abort();
    }
    settle().await;
    outcome
}

fn panic_message(panic: &(dyn Any + Send)) -> String {
    panic
        .downcast_ref::<&str>()
        .map(|message| (*message).to_owned())
        .or_else(|| panic.downcast_ref::<String>().cloned())
        .unwrap_or_else(|| "a panic that says nothing".to_owned())
}

/// Play `case` on a runtime of its own, whose clock moves only when the case
/// moves it.
fn played(case: &ClientStateUnitsCasesItem) -> Result<(), String> {
    let runtime = tokio::runtime::Builder::new_current_thread()
        .enable_all()
        .start_paused(true)
        .build()
        .map_err(|wrong| format!("no runtime: {wrong}"))?;
    match catch_unwind(AssertUnwindSafe(|| runtime.block_on(play(case)))) {
        Ok(outcome) => outcome,
        Err(panic) => Err(format!("it panicked: {}", panic_message(&*panic))),
    }
}

// ── The census ──────────────────────────────────────────────────────────

/// Each step of each case this runner runs, with the unit its case is of.
fn steps_run() -> Vec<(&'static str, &'static ClientStateUnitsStepsItem)> {
    cases()
        .iter()
        .flat_map(|case| case.steps.iter().map(|step| (case.unit.as_str(), step)))
        .collect()
}

fn invoked() -> BTreeSet<(String, String)> {
    steps_run()
        .into_iter()
        .filter_map(|(unit, step)| match step {
            ClientStateUnitsStepsItem::Invoke(invoked) => {
                Some((unit.to_owned(), invoked.invoke.clone()))
            }
            _ => None,
        })
        .collect()
}

fn members_read() -> BTreeSet<(String, String)> {
    let mut read = BTreeSet::new();
    for (unit, step) in steps_run() {
        match step {
            ClientStateUnitsStepsItem::Expect(ClientStateUnitsExpect { expect }) => {
                for members in expect.values() {
                    read.extend(
                        members
                            .keys()
                            .map(|member| (unit.to_owned(), member.clone())),
                    );
                }
            }
            ClientStateUnitsStepsItem::Ended(ClientStateUnitsEnded { ended }) => {
                for members in ended.values() {
                    read.extend(
                        members
                            .iter()
                            .map(|member| (unit.to_owned(), member.clone())),
                    );
                }
            }
            _ => {}
        }
    }
    read
}

// ── The tests ───────────────────────────────────────────────────────────

#[test]
fn this_sdk_makes_each_unit_the_table_has_cases_of_and_no_other() {
    // A unit the table states no case of (the cache, whose behaviour its own
    // tables hold) needs no maker here.
    let made: BTreeSet<&str> = makers().iter().map(|maker| maker.unit).collect();
    let cased: BTreeSet<&str> = cases().iter().map(|case| case.unit.as_str()).collect();
    assert_eq!(made, cased);
}

#[test]
fn every_case_is_of_a_unit_the_names_table_has() {
    let named: BTreeSet<&str> = NAMES
        .state_units
        .iter()
        .map(|row| row.unit.as_str())
        .collect();
    let cased: BTreeSet<&str> = cases().iter().map(|case| case.unit.as_str()).collect();
    assert!(
        cased.is_subset(&named),
        "cases of units the names table has not: {:?}",
        cased.difference(&named).collect::<Vec<_>>()
    );
}

#[test]
fn every_method_a_case_invokes_has_an_adapter_and_every_adapter_is_invoked() {
    let adapted: BTreeSet<(String, String)> = adapters()
        .iter()
        .map(|adapter| (adapter.unit.to_owned(), adapter.method.to_owned()))
        .collect();
    assert_eq!(adapted, invoked());
}

#[test]
fn every_member_a_case_reads_has_a_reader_and_every_reader_is_read() {
    let readable: BTreeSet<(String, String)> = readers()
        .iter()
        .map(|reader| (reader.unit.to_owned(), reader.member.to_owned()))
        .collect();
    assert_eq!(readable, members_read());
}

#[test]
fn a_unit_does_what_its_case_says() {
    let failures: Vec<String> = cases()
        .iter()
        .filter_map(|case| {
            played(case)
                .err()
                .map(|broken| format!("{}: {}: {broken}", case.unit, case.case))
        })
        .collect();
    assert!(
        failures.is_empty(),
        "{} of {} cases failed:\n\n{}",
        failures.len(),
        cases().len(),
        failures.join("\n\n")
    );
}

#[test]
fn the_runner_fails_a_case_whose_check_is_wrong() {
    let mut told = cases()
        .iter()
        .find(|case| case.unit == "match")
        .expect("a case of the match unit")
        .clone();
    for step in &mut told.steps {
        if let ClientStateUnitsStepsItem::Heard(heard) = step {
            heard.heard = Vec::new();
        }
    }
    let broken = played(&told).expect_err("a case whose heard is wrong fails");
    assert!(
        broken.contains("heard"),
        "it failed for another reason: {broken}"
    );
}
