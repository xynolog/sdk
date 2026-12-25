//! What the Rust drivers of the SDK conformance suite share
//! (protocol/conformance/sdk; its README.md is the protocol): a driver is a
//! process that reads one operation per line on stdin and writes what it did,
//! and what it saw, one line at a time on stdout.
//!
//! The two drivers are this crate's binaries: `xynolog-wire-driver` holds a
//! transport, and `xynolog-live-driver` the SDK's client over one.

use opentelemetry::context::FutureExt;
use opentelemetry::trace::{TraceContextExt, Tracer};
use opentelemetry::{Context, KeyValue, global};
use opentelemetry_sdk::Resource;
use opentelemetry_sdk::metrics::SdkMeterProvider;
use opentelemetry_sdk::trace::SdkTracerProvider;
use serde::de::DeserializeOwned;
use serde_json::{Map, Value};
use std::collections::HashMap;
use std::future::Future;
use std::io::Write;
use std::sync::{Arc, Mutex, MutexGuard};
use std::time::Duration;
use tokio::io::AsyncBufReadExt;
use tokio::task::{AbortHandle, JoinHandle, JoinSet};
use xynolog::errors::{JobError, RequestFailure, TransportError, XynologError};
use xynolog::json_number;
use xynolog::service_environment::OTEL_EXPORTER_OTLP_ENDPOINT;
use xynolog::timing::{ClientTiming, TransportTiming};
use xynolog::types::{
    ConformanceDriverLine, ConformanceDriverLineAbandoned, ConformanceDriverLineFailed,
    ConformanceDriverLineMisuse, ConformanceDriverLineOk, ConformanceDriverLineReady,
    ConformanceDriverLineUnsupported, ConformanceFailure, HttpStatus, InvalidIdentifier,
    RetryBudget,
};

pub type Arguments = Map<String, Value>;

/// How an operation ends, apart from succeeding.
pub enum Ended {
    /// The suite sent something this driver cannot act on: the suite's
    /// mistake, never the SDK's.
    Misuse(String),
    /// The SDK failed it: with a `XynologError`, or with whatever a query's
    /// fetch failed with.
    Failed(Arc<dyn std::error::Error + Send + Sync>),
}

impl From<XynologError> for Ended {
    fn from(error: XynologError) -> Ended {
        Ended::Failed(Arc::new(error))
    }
}

impl From<TransportError> for Ended {
    fn from(error: TransportError) -> Ended {
        Ended::Failed(Arc::new(XynologError::from(error)))
    }
}

impl From<RequestFailure> for Ended {
    fn from(failure: RequestFailure) -> Ended {
        Ended::Failed(Arc::new(XynologError::from(failure)))
    }
}

impl From<Arc<dyn std::error::Error + Send + Sync>> for Ended {
    fn from(error: Arc<dyn std::error::Error + Send + Sync>) -> Ended {
        Ended::Failed(error)
    }
}

pub fn locked<T>(mutex: &Mutex<T>) -> MutexGuard<'_, T> {
    mutex
        .lock()
        .unwrap_or_else(|poisoned| poisoned.into_inner())
}

/// Write one line of the protocol.
pub fn say(line: ConformanceDriverLine) {
    let mut out = std::io::stdout().lock();
    let _ = writeln!(out, "{}", said(&line));
}

/// The text of one line of the protocol, each number in it written as every
/// Xynolog SDK writes one.
fn said(line: &ConformanceDriverLine) -> String {
    json_number::to_string(line).expect("a driver line serializes")
}

/// A failure as the protocol carries it: the SDK's code, and the status when
/// a server stated one.
pub fn failure(code: &str, status: Option<u16>, detail: String) -> ConformanceFailure {
    ConformanceFailure {
        code: Some(code.to_owned()),
        status: status.map(HttpStatus),
        ..ConformanceFailure::new(detail)
    }
}

/// The same, of a failure the SDK reported, with a job failure's class when
/// it has one. A failure that has no code, being no `XynologError` or a
/// registry's refusal of a knowledge base it does not hold, says only what it
/// is, as Go's driver says it.
pub fn failed(error: &(dyn std::error::Error + Send + Sync + 'static)) -> ConformanceFailure {
    let Some(error) = error.downcast_ref::<XynologError>() else {
        return ConformanceFailure::new(error.to_string());
    };
    let (code, failure_class) = match error {
        XynologError::Bus(error) => (error.code.as_str(), None),
        XynologError::Transport(error) => (error.code.as_str(), None),
        XynologError::Job(JobError {
            code,
            failure_class,
            ..
        }) => (code.as_str(), *failure_class),
        XynologError::Session(error) => (error.code.as_str(), None),
        XynologError::UnknownKb(_) => return ConformanceFailure::new(error.to_string()),
    };
    ConformanceFailure {
        failure_class,
        ..failure(code, error.status(), error.to_string())
    }
}

pub fn text<'a>(args: &'a Arguments, name: &str) -> Result<&'a str, Ended> {
    args.get(name)
        .and_then(Value::as_str)
        .ok_or_else(|| Ended::Misuse(format!("{name} must be a string")))
}

pub fn optional_text(args: &Arguments, name: &str) -> Result<Option<String>, Ended> {
    match args.get(name) {
        None => Ok(None),
        Some(_) => text(args, name).map(|text| Some(text.to_owned())),
    }
}

/// The argument `name`, true or false, and false when it is not given.
pub fn flag(args: &Arguments, name: &str) -> Result<bool, Ended> {
    match args.get(name) {
        None => Ok(false),
        Some(value) => value
            .as_bool()
            .ok_or_else(|| Ended::Misuse(format!("{name} must be true or false"))),
    }
}

/// The tracer the drivers' own spans are begun by.
pub const DRIVER_TRACER: &str = "xynolog-conformance-driver";

/// Run `operation` as code serving something else runs it: in a span of the
/// driver's own, `name`, whose parent is the trace context `traceparent`, a
/// W3C `traceparent`, states, ended once it is done.
pub async fn continued<T>(
    traceparent: &str,
    name: &'static str,
    operation: impl Future<Output = T>,
) -> T {
    in_span(
        xynolog::trace::continued(Some(traceparent), None),
        name,
        operation,
    )
    .await
}

/// Run `operation` in a span of the driver's own, `name`, a child of the span
/// it is in, ended once it is done.
pub async fn in_driver_span<T>(name: &'static str, operation: impl Future<Output = T>) -> T {
    in_span(Context::current(), name, operation).await
}

async fn in_span<T>(within: Context, name: &'static str, operation: impl Future<Output = T>) -> T {
    let tracer = global::tracer(DRIVER_TRACER);
    let span = tracer
        .span_builder(name)
        .start_with_context(&tracer, &within);
    let within = within.with_span(span);
    let done = operation.with_context(within.clone()).await;
    within.span().end();
    done
}

/// An id the suite names, as the SDK's type for it. One the type refuses is
/// the suite's mistake: an application could not have made it.
pub fn identifier<T>(args: &Arguments, name: &str) -> Result<T, Ended>
where
    T: std::str::FromStr<Err = InvalidIdentifier>,
{
    text(args, name)?
        .parse()
        .map_err(|not_one: InvalidIdentifier| Ended::Misuse(format!("{name}: {not_one}")))
}

pub fn optional_identifier<T>(args: &Arguments, name: &str) -> Result<Option<T>, Ended>
where
    T: std::str::FromStr<Err = InvalidIdentifier>,
{
    match args.get(name) {
        None => Ok(None),
        Some(_) => identifier(args, name).map(Some),
    }
}

pub fn count(args: &Arguments, name: &str) -> Result<u64, Ended> {
    args.get(name)
        .and_then(Value::as_u64)
        .ok_or_else(|| Ended::Misuse(format!("{name} must be a whole number")))
}

pub fn object<'a>(args: &'a Arguments, name: &str) -> Result<&'a Arguments, Ended> {
    args.get(name)
        .and_then(Value::as_object)
        .ok_or_else(|| Ended::Misuse(format!("{name} must be an object")))
}

pub fn texts(args: &Arguments, name: &str) -> Result<Vec<String>, Ended> {
    args.get(name)
        .and_then(Value::as_array)
        .and_then(|items| {
            items
                .iter()
                .map(|item| item.as_str().map(str::to_owned))
                .collect()
        })
        .ok_or_else(|| Ended::Misuse(format!("{name} must be a list of strings")))
}

/// What a case states as the wire carries it, as the SDK's type for it. One
/// the type refuses is the suite's mistake.
pub fn typed<T: DeserializeOwned>(value: &Value, name: &str) -> Result<T, Ended> {
    serde_json::from_value(value.clone())
        .map_err(|error| Ended::Misuse(format!("{name} is not what the SDK takes: {error}")))
}

pub fn optional<T: DeserializeOwned>(args: &Arguments, name: &str) -> Result<Option<T>, Ended> {
    args.get(name).map(|value| typed(value, name)).transpose()
}

fn milliseconds(args: &Arguments, name: &str) -> Result<Duration, Ended> {
    count(args, name).map(Duration::from_millis)
}

/// Read a case's `timing`, when it states one, row by row of
/// protocol/specs/src/client/timing.json: `holds` reads a row into whichever
/// of the driver's records holds it, and says whether one does. A row none
/// holds is a misuse.
pub fn read_timing(
    args: &Arguments,
    mut holds: impl FnMut(&Arguments, &str) -> Result<bool, Ended>,
) -> Result<(), Ended> {
    if !args.contains_key("timing") {
        return Ok(());
    }
    let stated = object(args, "timing")?;
    for row in stated.keys() {
        if !holds(stated, row)? {
            return Err(Ended::Misuse(format!("this driver cannot override {row}")));
        }
    }
    Ok(())
}

/// Read the row `row` of a case's `timing` into `timing`, when it is one
/// `ClientTiming` holds.
pub fn client_row(timing: &mut ClientTiming, stated: &Arguments, row: &str) -> Result<bool, Ended> {
    let ClientTiming {
        bus_request_timeout,
        invalidation_window,
        job_silence,
        job_status_poll,
    } = timing;
    let member = match row {
        "busRequestTimeoutMs" => bus_request_timeout,
        "invalidationWindowMs" => invalidation_window,
        "jobSilenceMs" => job_silence,
        "jobStatusPollMs" => job_status_poll,
        _ => return Ok(false),
    };
    *member = milliseconds(stated, row)?;
    Ok(true)
}

/// Read the row `row` of a case's `timing` into `timing`, when it is one
/// `TransportTiming` holds.
pub fn transport_row(
    timing: &mut TransportTiming,
    stated: &Arguments,
    row: &str,
) -> Result<bool, Ended> {
    let TransportTiming {
        emit_retry,
        http_request_timeout,
        stream_open_timeout,
        reconnect,
        linger,
        seen_event_ids_count,
        lazy_remove,
    } = timing;
    match row {
        "emitRetry" => {
            let budget = object(stated, row)?;
            *emit_retry = RetryBudget {
                attempts: count(budget, "attempts")?,
                initial_delay_ms: count(budget, "initialDelayMs")?,
                max_delay_ms: count(budget, "maxDelayMs")?,
            };
        }
        "httpRequestTimeoutMs" => *http_request_timeout = milliseconds(stated, row)?,
        "streamOpenTimeoutMs" => *stream_open_timeout = milliseconds(stated, row)?,
        "reconnectMs" => *reconnect = milliseconds(stated, row)?,
        "lingerMs" => *linger = milliseconds(stated, row)?,
        "seenEventIdsCount" => {
            *seen_event_ids_count = usize::try_from(count(stated, row)?)
                .map_err(|_| Ended::Misuse(format!("{row} is too large")))?;
        }
        "lazyRemoveMs" => *lazy_remove = milliseconds(stated, row)?,
        _ => return Ok(false),
    }
    Ok(true)
}

/// The operations still running, each by the id the suite gave it: what a
/// driver whose caller can abandon an operation abandons it through.
#[derive(Default)]
pub struct Running {
    callers: Mutex<HashMap<u64, AbortHandle>>,
}

impl Running {
    /// Abandon the operation `id`, as its caller would. Whether one by that
    /// id was still unsettled.
    pub fn abandon(&self, id: u64) -> bool {
        match locked(&self.callers).get(&id) {
            Some(caller) => {
                caller.abort();
                true
            }
            None => false,
        }
    }
}

/// A driver: what it can be asked, and how it does each.
pub trait Driver: Send + Sync + 'static {
    /// The operations this driver has. Any other is answered `unsupported`.
    const OPERATIONS: &'static [&'static str];

    /// Run the operation `op`, which the suite numbered `id`.
    fn run(
        self: Arc<Self>,
        running: Arc<Running>,
        id: u64,
        op: String,
        args: Arguments,
    ) -> impl Future<Output = Result<Value, Ended>> + Send;

    /// The driver's input ended: dispose of what it holds, and wait for
    /// whatever is left to say to have been said.
    fn finish(self: Arc<Self>) -> impl Future<Output = ()> + Send;
}

/// Answer the operation `id` once it ends, once.
async fn answer(running: Arc<Running>, id: u64, operation: JoinHandle<Result<Value, Ended>>) {
    let outcome = operation.await;
    locked(&running.callers).remove(&id);
    say(match outcome {
        // The suite abandoned it, and the SDK reported nothing else.
        Err(_) => ConformanceDriverLine::Abandoned(ConformanceDriverLineAbandoned::new(id)),
        Ok(Ok(ok)) => ConformanceDriverLine::Ok(ConformanceDriverLineOk { id, ok }),
        Ok(Err(Ended::Misuse(misuse))) => {
            ConformanceDriverLine::Misuse(ConformanceDriverLineMisuse { id, misuse })
        }
        Ok(Err(Ended::Failed(error))) => {
            ConformanceDriverLine::Failed(ConformanceDriverLineFailed {
                id,
                error: failed(error.as_ref()),
            })
        }
    });
}

/// The telemetry a driver started with OTEL_EXPORTER_OTLP_ENDPOINT in its
/// environment exports there over OTLP/HTTP, all of it by the time it exits
/// (protocol/conformance/sdk/README.md). The exporters read the endpoint from
/// the environment themselves.
struct Exporting {
    tracers: SdkTracerProvider,
    meters: SdkMeterProvider,
}

impl Exporting {
    /// The process's telemetry, installed as an application turns tracing
    /// on: its providers. No propagator: the SDK carries a trace as W3C trace
    /// context whatever is installed. None when the suite names nowhere:
    /// nothing is installed.
    fn installed() -> Option<Exporting> {
        std::env::var_os(OTEL_EXPORTER_OTLP_ENDPOINT)?;
        let spans = opentelemetry_otlp::SpanExporter::builder()
            .with_http()
            .build()
            .unwrap_or_else(|error| {
                eprintln!("no span exporter: {error}");
                std::process::exit(2)
            });
        let counts = opentelemetry_otlp::MetricExporter::builder()
            .with_http()
            .build()
            .unwrap_or_else(|error| {
                eprintln!("no metric exporter: {error}");
                std::process::exit(2)
            });
        let described = Resource::builder_empty()
            .with_attribute(KeyValue::new("service.name", "xynolog-conformance-driver"))
            .build();
        let tracers = SdkTracerProvider::builder()
            .with_batch_exporter(spans)
            .with_resource(described.clone())
            .build();
        let meters = SdkMeterProvider::builder()
            .with_periodic_exporter(counts)
            .with_resource(described)
            .build();
        opentelemetry::global::set_tracer_provider(tracers.clone());
        opentelemetry::global::set_meter_provider(meters.clone());
        Some(Exporting { tracers, meters })
    }

    /// Send the last of it. What could not be sent is said, and the driver
    /// exits failing: the suite reads what arrived only from a driver that
    /// exited cleanly.
    fn sent(self) {
        let unsent: Vec<String> = [
            self.tracers.shutdown().err().map(|error| error.to_string()),
            self.meters.shutdown().err().map(|error| error.to_string()),
        ]
        .into_iter()
        .flatten()
        .collect();
        if !unsent.is_empty() {
            eprintln!("telemetry not all sent: {}", unsent.join("; "));
            std::process::exit(1);
        }
    }
}

/// Be `driver` until stdin ends: say it is ready, run each operation as it
/// arrives, and at the end have exported whatever telemetry the suite asked
/// for.
pub async fn serve<D: Driver>(driver: D) {
    let _ = rustls::crypto::aws_lc_rs::default_provider().install_default();
    // The exporters' HTTP client blocks, and runs threads of its own: it is
    // made, and the last of the telemetry sent, outside the runtime.
    let exporting = std::thread::spawn(Exporting::installed)
        .join()
        .expect("the telemetry is installed");
    let driver = Arc::new(driver);
    let running = Arc::new(Running::default());
    say(ConformanceDriverLine::Ready(
        ConformanceDriverLineReady::new(),
    ));

    let mut operations = JoinSet::new();
    let mut lines = tokio::io::BufReader::new(tokio::io::stdin()).lines();
    while let Ok(Some(line)) = lines.next_line().await {
        let Ok(Value::Object(mut args)) = serde_json::from_str::<Value>(&line) else {
            eprintln!("a line that is not an operation: {line}");
            continue;
        };
        let (Some(id), Some(Value::String(op))) = (
            args.remove("id").and_then(|id| id.as_u64()),
            args.remove("op"),
        ) else {
            eprintln!("an operation with no id or no op: {line}");
            continue;
        };
        if D::OPERATIONS.contains(&op.as_str()) {
            // Abandonable before the next line is read: an abandon that
            // follows it finds it, whatever order the runtime runs them in.
            let operation = tokio::spawn(driver.clone().run(running.clone(), id, op, args));
            locked(&running.callers).insert(id, operation.abort_handle());
            operations.spawn(answer(running.clone(), id, operation));
        } else {
            // Said at once, before the next operation is read.
            say(ConformanceDriverLine::Unsupported(
                ConformanceDriverLineUnsupported::new(id),
            ));
        }
    }

    driver.finish().await;
    while operations.join_next().await.is_some() {}
    if let Some(exporting) = exporting {
        std::thread::spawn(move || exporting.sent())
            .join()
            .expect("the telemetry is sent");
    }
    std::process::exit(0);
}

#[cfg(test)]
mod tests {
    use super::*;
    use serde_json::json;

    #[test]
    fn a_line_writes_each_number_as_every_sdk_writes_one() {
        let line = ConformanceDriverLine::Ok(ConformanceDriverLineOk {
            id: 1,
            ok: json!({ "large": 1e21, "small": 1e-6, "zero": -0.0 }),
        });
        assert_eq!(
            said(&line),
            r#"{"id":1,"ok":{"large":1e+21,"small":0.000001,"zero":0}}"#
        );
    }
}
