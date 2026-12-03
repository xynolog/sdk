//! `XYNOLOG_BUS_LOG`: with any non-empty value, one line per frame a process
//! sends or receives, and per read or upload of content, grep-able alike across
//! processes: the head the table names (protocol/specs/src/service-telemetry/log-lines.json,
//! `bus.line`) with its op and channel, then each of the table's parts that has
//! a value, in the table's order and cut to its `characters`, then the payload.
//! On stderr, so the log lines on stdout stay one format.
//!
//! A line's trace is the one what it says travels in: for what is sent, the
//! trace its request is sent with; for a frame received, the trace it is
//! delivered in. What travels in no trace has no trace part.
//!
//! No line holds a credential. The value of a member whose whole name is one
//! a credential goes by (`token`, which is what a payload names the token a
//! resource is cloned by, and the rest of the generated `CREDENTIALS`) is written as
//! `[withheld]`, as every bus log writes it (protocol/specs/src/bus/log-cases.json).

use serde_json::Value;
use std::io::Write;
use std::sync::OnceLock;

use crate::json_number;
use crate::service_tables::service_telemetry_log_lines;
use crate::types::{
    ServiceTelemetryLogLinesBus, ServiceTelemetryLogLinesBusOpsItem,
    ServiceTelemetryLogLinesBusPartsItem, TraceCarrier,
};

static ENABLED: OnceLock<bool> = OnceLock::new();

include!("generated/bus_log_credentials.rs");
include!("generated/bus_log_line.rs");

/// What a line says in place of a credential.
const WITHHELD: &str = "[withheld]";

/// The lines a test asked to be given in place of stderr.
#[cfg(feature = "testing")]
static CAPTURED: std::sync::Mutex<Option<Vec<String>>> = std::sync::Mutex::new(None);

/// From now on the bus log is on, and its lines are kept for `captured`
/// rather than written: for a test that reads what was logged.
#[cfg(feature = "testing")]
pub fn capture() {
    *CAPTURED.lock().unwrap_or_else(|p| p.into_inner()) = Some(Vec::new());
}

/// The lines logged since `capture`.
#[cfg(feature = "testing")]
pub fn captured() -> Vec<String> {
    CAPTURED
        .lock()
        .unwrap_or_else(|p| p.into_inner())
        .clone()
        .unwrap_or_default()
}

/// Read once, on first use.
fn enabled() -> bool {
    #[cfg(feature = "testing")]
    if CAPTURED.lock().unwrap_or_else(|p| p.into_inner()).is_some() {
        return true;
    }
    *ENABLED.get_or_init(|| {
        std::env::var_os(crate::service_environment::XYNOLOG_BUS_LOG)
            .is_some_and(|value| !value.is_empty())
    })
}

fn write(line: String) {
    #[cfg(feature = "testing")]
    if let Some(lines) = CAPTURED.lock().unwrap_or_else(|p| p.into_inner()).as_mut() {
        lines.push(line);
        return;
    }
    let mut stderr = std::io::stderr().lock();
    let _ = writeln!(stderr, "{line}");
}

/// What the table says the bus log writes
/// (protocol/specs/src/service-telemetry/log-lines.json, `bus`). Its text is
/// the crate's own, so a table that does not read is a defect of the build.
fn bus_lines() -> &'static ServiceTelemetryLogLinesBus {
    static BUS: OnceLock<ServiceTelemetryLogLinesBus> = OnceLock::new();
    BUS.get_or_init(|| {
        service_telemetry_log_lines()
            .unwrap_or_else(|error| {
                panic!("service-telemetry/log-lines.json does not read as ServiceTelemetryLogLines: {error}")
            })
            .bus
    })
}

/// The second line of a frame a connection a handoff retired delivered, after
/// the line of its receipt: its channel and the table's `lingerNote`, and
/// nothing else.
pub fn bus_lingered(channel: &str) {
    if enabled() {
        write(format!(
            "{} {}",
            head(ServiceTelemetryLogLinesBusOpsItem::LINGER, channel),
            bus_lines().linger_note
        ));
    }
}

/// The table's head with `op` and `channel` in it. The channel goes in last,
/// so no text of its own is read as a placeholder.
fn head(op: ServiceTelemetryLogLinesBusOpsItem, channel: &str) -> String {
    bus_lines()
        .line
        .replace("{op}", op.as_str())
        .replace("{channel}", channel)
}

/// The placeholder a part's row holds its value in.
fn placeholder(part: BusPart) -> String {
    format!("{{{}}}", part.text())
}

/// The one part whose placeholder `row` holds.
fn part_of(row: &ServiceTelemetryLogLinesBusPartsItem) -> BusPart {
    BusPart::ALL
        .into_iter()
        .find(|part| row.text.contains(&placeholder(*part)))
        .unwrap_or_else(|| panic!("the bus part {:?} holds no BusPart's placeholder", row.text))
}

/// A payload as a line shows it: as it is, less the value of each credential.
fn shown(value: &Value) -> Value {
    match value {
        Value::Object(members) => Value::Object(
            members
                .iter()
                .map(|(name, member)| {
                    let member = if CREDENTIALS.contains(&name.as_str()) {
                        Value::from(WITHHELD)
                    } else {
                        shown(member)
                    };
                    (name.clone(), member)
                })
                .collect(),
        ),
        Value::Array(items) => Value::Array(items.iter().map(shown).collect()),
        other => other.clone(),
    }
}

/// Writes the line of one frame sent or received, or of one read or upload
/// of content, that travels in `trace`, when the bus log is written.
pub fn bus_log(
    op: ServiceTelemetryLogLinesBusOpsItem,
    channel: &str,
    payload: &Value,
    scope: Option<&str>,
    correlation_id: Option<&str>,
    trace: Option<&TraceCarrier>,
) {
    if !enabled() {
        return;
    }
    let mut line = head(op, channel);
    for row in &bus_lines().parts {
        let part = part_of(row);
        let value = match part {
            BusPart::Scope => scope.map(str::to_owned),
            BusPart::CorrelationId => correlation_id.map(str::to_owned),
            // A traceparent's second field is the trace's id.
            BusPart::TraceId => trace
                .and_then(|trace| trace.traceparent.split('-').nth(1))
                .map(str::to_owned),
        };
        let Some(value) = value.filter(|value| !value.is_empty()) else {
            continue;
        };
        let cut: String = match row.characters {
            Some(characters) => value
                .chars()
                .take(usize::try_from(characters).unwrap_or_else(|_| {
                    panic!(
                        "the bus part {:?} cuts to {characters} characters, more than a usize counts",
                        row.text
                    )
                }))
                .collect(),
            None => value,
        };
        line.push_str(&row.text.replace(&placeholder(part), &cut));
    }
    let written = match json_number::to_string(&shown(payload)) {
        Ok(written) => written,
        Err(refused) => unreachable!("a JSON value is written as JSON: {refused}"),
    };
    write(format!("{line} {written}"));
}

#[cfg(test)]
mod tests {
    use super::*;
    use serde_json::json;
    use std::sync::Once;

    /// The table's head with `op` and `channel` in it, read off the table.
    fn table_head(op: ServiceTelemetryLogLinesBusOpsItem, channel: &str) -> String {
        service_telemetry_log_lines()
            .expect("the table")
            .bus
            .line
            .replace("{op}", op.as_str())
            .replace("{channel}", channel)
    }

    /// The lines of this file's tests are kept, from the first of them on.
    fn capturing() {
        static ONCE: Once = Once::new();
        ONCE.call_once(capture);
    }

    /// The one line written under `tag`.
    fn line_under(tag: &str) -> String {
        let lines: Vec<String> = captured()
            .into_iter()
            .filter(|line| line.starts_with(tag))
            .collect();
        assert_eq!(lines.len(), 1, "the lines under {tag}: {lines:?}");
        lines.concat()
    }

    /// What the line `bus_log` writes on `channel` shows of `payload`.
    fn shown_of(channel: &str, payload: &Value) -> Value {
        capturing();
        bus_log(
            ServiceTelemetryLogLinesBusOpsItem::EMIT,
            channel,
            payload,
            None,
            None,
            None,
        );
        let tag = format!(
            "{} ",
            table_head(ServiceTelemetryLogLinesBusOpsItem::EMIT, channel)
        );
        let line = line_under(&tag);
        serde_json::from_str(&line[tag.len()..])
            .unwrap_or_else(|error| panic!("{line}: its payload is not JSON: {error}"))
    }

    /// What a bus log shows of a payload is one table,
    /// protocol/specs/src/bus/log-cases.json, which every bus log runs.
    fn table() -> Value {
        serde_json::from_str(include_str!("../specs/bus/log-cases.json"))
            .expect("the table is JSON")
    }

    /// The names the table lists.
    fn names(table: &Value) -> Vec<&str> {
        table["names"]
            .as_array()
            .expect("names")
            .iter()
            .map(|name| name.as_str().expect("a name"))
            .collect()
    }

    #[test]
    fn the_value_of_a_member_under_each_name_of_the_table_is_withheld() {
        let table = table();
        let mut shown = Vec::new();
        for (at, name) in names(&table).into_iter().enumerate() {
            let payload = json!({ (name): "a-credential", "beside": "shown" });
            let written = shown_of(&format!("name:{at}"), &payload);
            if written != json!({ (name): WITHHELD, "beside": "shown" }) {
                shown.push(format!("{name}: shown as {written}"));
            }
        }
        assert!(shown.is_empty(), "{shown:#?}");
    }

    #[test]
    fn every_payload_of_the_table_is_shown_as_the_table_says() {
        let table = table();
        let cases = table["cases"].as_array().expect("cases");
        assert!(!cases.is_empty());
        let mut carrying = 0;
        let mut wrong = Vec::new();
        for (at, case) in cases.iter().enumerate() {
            let why = case["why"].as_str().expect("why");
            let stated = |member: &str| {
                case.get(member)
                    .unwrap_or_else(|| panic!("{why}: no {member}"))
            };
            let (payload, shown) = (stated("payload"), stated("shown"));
            // The rule reads a name and no channel: a case's is its place in the table.
            let written = shown_of(&format!("case:{at}"), payload);
            if &written != shown {
                wrong.push(format!("{why}: shown as {written}"));
            }
            carrying += usize::from(payload != shown);
        }
        assert!(wrong.is_empty(), "{wrong:#?}");
        assert!(
            (1..cases.len()).contains(&carrying),
            "the table has no case that carries a credential, or none that carries none"
        );
    }

    // A frame's payload is an object, and so is every case's. This function
    // can be given any JSON.
    #[test]
    fn a_payload_that_is_an_array_is_read_by_the_same_rule_and_any_other_is_shown_as_it_is() {
        assert_eq!(
            shown_of(
                "no-frame:array",
                &json!([{ "token": "clone-token", "name": "first" }, "token", ["token"]])
            ),
            json!([{ "token": "[withheld]", "name": "first" }, "token", ["token"]])
        );
        assert_eq!(shown_of("no-frame:text", &json!("token")), json!("token"));
        assert_eq!(shown_of("no-frame:number", &json!(7)), json!(7));
        assert_eq!(shown_of("no-frame:null", &Value::Null), Value::Null);
    }

    #[test]
    fn a_frame_delivered_on_a_retired_connection_is_written_again_under_the_tables_op_and_note() {
        capturing();
        let bus = service_telemetry_log_lines().expect("the table").bus;
        bus_lingered("lingered:channel");
        let head = table_head(
            ServiceTelemetryLogLinesBusOpsItem::LINGER,
            "lingered:channel",
        );
        assert_eq!(line_under(&head), format!("{head} {}", bus.linger_note));
    }

    #[test]
    fn a_line_is_the_tables_head_then_each_part_cut_to_its_characters_then_the_payload() {
        capturing();
        let bus = service_telemetry_log_lines().expect("the table").bus;
        assert!(
            bus.parts.iter().any(|row| row.characters.is_some()),
            "no part of the table is cut, so this test proves no cut"
        );
        let (scope, correlation_id) = ("res-1", "a89a670a-1b2c-4d3e-8f90-123456789abc");
        let trace_id = "0af7651916cd43dd8448eb211c80319c";
        let trace = TraceCarrier {
            traceparent: format!("00-{trace_id}-b7ad6b7169203331-01"),
            tracestate: None,
        };
        bus_log(
            ServiceTelemetryLogLinesBusOpsItem::RECV,
            "yield:clone-token-generated",
            &json!({ "response": { "expiresAt": "2026-10-11T00:00:00.000Z", "token": "clone-token" } }),
            Some(scope),
            Some(correlation_id),
            Some(&trace),
        );
        let head = table_head(
            ServiceTelemetryLogLinesBusOpsItem::RECV,
            "yield:clone-token-generated",
        );
        let parts: String = bus
            .parts
            .iter()
            .map(|row| {
                let part = BusPart::ALL
                    .into_iter()
                    .find(|part| row.text.contains(&format!("{{{}}}", part.text())))
                    .expect("a row's part");
                let value = match part {
                    BusPart::Scope => scope,
                    BusPart::CorrelationId => correlation_id,
                    BusPart::TraceId => trace_id,
                };
                let cut: String = match row.characters {
                    Some(characters) => value
                        .chars()
                        .take(usize::try_from(characters).expect("a count"))
                        .collect(),
                    None => value.to_owned(),
                };
                row.text.replace(&format!("{{{}}}", part.text()), &cut)
            })
            .collect();
        // The members are given in the order of their names, so the line is
        // the same whether or not a build keeps a payload's own order.
        assert_eq!(
            line_under(&format!("{head} ")),
            format!(
                r#"{head}{parts} {{"response":{{"expiresAt":"2026-10-11T00:00:00.000Z","token":"[withheld]"}}}}"#
            )
        );
    }

    #[test]
    fn a_payloads_numbers_are_written_as_every_sdk_writes_one() {
        capturing();
        bus_log(
            ServiceTelemetryLogLinesBusOpsItem::EMIT,
            "numbers:written",
            &json!({ "large": 1e21, "small": 1e-6, "zero": -0.0 }),
            None,
            None,
            None,
        );
        let head = table_head(ServiceTelemetryLogLinesBusOpsItem::EMIT, "numbers:written");
        assert_eq!(
            line_under(&format!("{head} ")),
            format!(r#"{head} {{"large":1e+21,"small":0.000001,"zero":0}}"#)
        );
    }

    #[test]
    fn a_part_with_no_value_or_an_empty_one_is_left_out() {
        capturing();
        bus_log(
            ServiceTelemetryLogLinesBusOpsItem::GET,
            "content:bare",
            &json!({ "resourceId": "res-2" }),
            Some(""),
            None,
            None,
        );
        let head = table_head(ServiceTelemetryLogLinesBusOpsItem::GET, "content:bare");
        assert_eq!(
            line_under(&format!("{head} ")),
            format!(r#"{head} {{"resourceId":"res-2"}}"#)
        );
    }
}
