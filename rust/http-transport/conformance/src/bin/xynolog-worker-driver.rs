//! The Rust worker driver for the worker conformance suite
//! (protocol/conformance/worker; its README.md is the protocol): a worker's
//! claims and the jobs it holds, driven one operation per line on stdin,
//! reporting what the worker claimed, was refused, and was told on stdout.
//!
//! It reaches the worker's surface only as a worker's author does: `job.claim`
//! on the SDK's client, the claims it returns, and the held jobs they hand
//! out.
//!
//! As a worker's code does, it runs each job it is handed in a span of its
//! own, `job:{jobType}` carrying the job's id as `job.id`: opened in the
//! trace the job states, where the job is handed to it, and ended once it has
//! settled the job. Everything it does for the job it does in that span,
//! but an operation given `continuing`, which it runs as a worker's code
//! serving something else does: in a span `elsewhere` of that trace.

use opentelemetry::context::FutureExt;
use opentelemetry::trace::{SpanKind, TraceContextExt, Tracer};
use opentelemetry::{Context, KeyValue, global};
use serde_json::Value;
use std::future::Future;
use std::sync::{Arc, Mutex};
use tokio::sync::watch;
use tokio::task::JoinSet;
use xynolog::claims::{Claims, HeldJob, JOB_CLAIM_CHANNELS, JOB_COMMIT_CHANNELS, Worker};
use xynolog::client::{ClientOptions, ClientTiming, XynologClient};
use xynolog::errors::XynologError;
use xynolog::prelude::*;
use xynolog::transport::{ResourceHold, Transport};
use xynolog::types::ConnectionState;
use xynolog::types::{
    Annotation, ClaimOptions, ConformanceDriverLine, ConformanceDriverLineClaimed,
    ConformanceDriverLineErrorStream, ConformanceDriverLineRefused, ConformanceDriverLineSignalled,
    ConformanceDriverLineStalled, ConformanceDriverLineState, ConformanceFailure,
    ConformanceHeldJob, ConformanceHeldJobDescription, JobCheckpoint, JobFailure, JobProgress,
    JobReached, JobReply, ResourceId,
};
use xynolog_conformance_drivers::{
    Arguments, DRIVER_TRACER, Driver, Ended, Running, client_row, continued, count, failure,
    identifier, locked, optional, optional_text, read_timing, say, serve, text, texts,
    transport_row, typed,
};
use xynolog_http_transport::content::HttpContentTransport;
use xynolog_http_transport::transport::{HttpTransport, HttpTransportConfig, TransportTiming};

struct Opened {
    transport: HttpTransport,
    client: XynologClient,
    /// The waits a worker's claiming is told, as `open` stated them.
    claiming: ClaimOptions,
    /// Kept so the token's sender outlives the transport that reads it.
    _token: watch::Sender<Option<String>>,
}

/// Read the row `row` of a case's `timing` into `claiming`, when it is a
/// wait `ClaimOptions` holds.
fn claim_row(claiming: &mut ClaimOptions, stated: &Arguments, row: &str) -> Result<bool, Ended> {
    let ClaimOptions {
        job_claim_timeout_ms,
        held_job_stall_ms,
        held_job_stall_check_ms,
        mark_commit_timeout_ms,
        mark_commit_again_ms,
    } = claiming;
    let wait = match row {
        "jobClaimTimeoutMs" => job_claim_timeout_ms,
        "heldJobStallMs" => held_job_stall_ms,
        "heldJobStallCheckMs" => held_job_stall_check_ms,
        "markCommitTimeoutMs" => mark_commit_timeout_ms,
        "markCommitAgainMs" => mark_commit_again_ms,
        _ => return Ok(false),
    };
    *wait = Some(count(stated, row)?);
    Ok(true)
}

/// Read the row `row` of a case's `timing`, when it is one a worker case may
/// override (protocol/specs/src/client/timing.json): a row of the transport's
/// record or of the client's, or a member of `ClaimOptions`.
fn worker_row(
    transport_timing: &mut TransportTiming,
    client_timing: &mut ClientTiming,
    claiming: &mut ClaimOptions,
    stated: &Arguments,
    row: &str,
) -> Result<bool, Ended> {
    Ok(transport_row(transport_timing, stated, row)?
        || client_row(client_timing, stated, row)?
        || claim_row(claiming, stated, row)?)
}

#[derive(Default)]
struct WorkerDriver {
    opened: Mutex<Option<Arc<Opened>>>,
    /// The worker, from the first `claim` on: a later client is given it too.
    worker: Mutex<Option<Worker>>,
    claims: Mutex<Option<Arc<Claims>>>,
    /// The job the worker holds, until an operation settles it, and the
    /// context in which the span it is run in is the current one.
    held: tokio::sync::Mutex<Option<(HeldJob, Context)>>,
    holds: Mutex<Vec<ResourceHold>>,
    /// The state last reported, and the tasks that report what the worker
    /// observes.
    reported: Mutex<Option<ConnectionState>>,
    reporters: Mutex<JoinSet<()>>,
}

/// `job` as a claimed line reports it: its record, and its description as
/// its verb's.
fn held_job_of(job: &HeldJob) -> ConformanceHeldJob {
    let record = job.record().clone();
    let description = match job {
        HeldJob::Mark(held) => {
            ConformanceHeldJobDescription::MarkJobParams(held.description().clone())
        }
        HeldJob::Yield(held) => {
            ConformanceHeldJobDescription::YieldJobParams(held.description().clone())
        }
    };
    ConformanceHeldJob {
        job_id: record.job_id,
        job_type: record.job_type,
        resource_id: record.resource_id,
        params: record.params,
        attempt: record.attempt,
        completed_units: record.completed_units,
        unit_cursors: record.unit_cursors,
        retry_count: record.retry_count,
        max_retries: record.max_retries,
        description,
    }
}

/// Open the span `job` is run in, in the trace the job states, and answer
/// the context in which it is the current span.
fn span_of(job: &HeldJob) -> Context {
    let trace = job.trace();
    let within = xynolog::trace::continued(
        Some(trace.traceparent.as_str()),
        trace.tracestate.as_deref(),
    );
    let tracer = global::tracer(DRIVER_TRACER);
    let span = tracer
        .span_builder(format!("job:{}", job.job_type().as_str()))
        .with_kind(SpanKind::Consumer)
        .with_attributes([KeyValue::new("job.id", job.job_id().to_string())])
        .start_with_context(&tracer, &within);
    within.with_span(span)
}

/// Run `operation` on a held job in the job's span `span`; or, given
/// `continuing`, a W3C `traceparent`, in a span `elsewhere` whose parent is
/// that trace context, ended once it is done. `elsewhere` carries no
/// `job.id`.
async fn run_in<T>(
    span: &Context,
    continuing: Option<&str>,
    operation: impl Future<Output = T>,
) -> T {
    match continuing {
        None => operation.with_context(span.clone()).await,
        Some(traceparent) => continued(traceparent, "elsewhere", operation).await,
    }
}

/// End a job as `settle` does, where `run_in` runs it, and end the job's span
/// once that is done, however it went: what the queue answered.
async fn settled(
    span: Context,
    continuing: Option<&str>,
    settle: impl Future<Output = Result<JobReply, XynologError>>,
) -> Result<Value, Ended> {
    let outcome = run_in(&span, continuing, settle).await;
    span.span().end();
    Ok(serde_json::to_value(outcome?).expect("a reply is JSON"))
}

impl WorkerDriver {
    fn opened(&self) -> Result<Arc<Opened>, Ended> {
        locked(&self.opened)
            .clone()
            .ok_or_else(|| Ended::Misuse("no transport is open".to_owned()))
    }

    fn claiming(&self) -> Result<Arc<Claims>, Ended> {
        locked(&self.claims)
            .clone()
            .ok_or_else(|| Ended::Misuse("the worker is not claiming".to_owned()))
    }

    fn worker(&self) -> Result<Worker, Ended> {
        locked(&self.worker)
            .clone()
            .ok_or_else(|| Ended::Misuse("no worker was made".to_owned()))
    }

    /// The held job and its span, taken to be ended.
    async fn settling(&self) -> Result<(HeldJob, Context), Ended> {
        self.held
            .lock()
            .await
            .take()
            .ok_or_else(|| Ended::Misuse("the worker holds no job".to_owned()))
    }

    /// Report the state the transport is in, unless it is the one last reported.
    fn report(&self, state: ConnectionState) {
        let mut reported = locked(&self.reported);
        if *reported != Some(state) {
            *reported = Some(state);
            say(ConformanceDriverLine::State(ConformanceDriverLineState {
                state: state.as_str().to_owned(),
            }));
        }
    }

    /// Open a client. One that was open is closed first, as the client of a
    /// worker whose token is gone: its claims go with it, and the worker, with
    /// the job it holds, does not.
    async fn open(self: &Arc<Self>, args: &Arguments) -> Result<Value, Ended> {
        locked(&self.claims).take();
        let before = locked(&self.opened).take();
        if let Some(before) = before {
            before.transport.close().await;
        }
        let mut transport_timing = TransportTiming::default();
        let mut client_timing = ClientTiming::default();
        let mut claiming = ClaimOptions::default();
        read_timing(args, |stated, row| {
            worker_row(
                &mut transport_timing,
                &mut client_timing,
                &mut claiming,
                stated,
                row,
            )
        })?;
        let commits = match args.get("commits") {
            None => false,
            Some(Value::Bool(commits)) => *commits,
            Some(_) => return Err(Ended::Misuse("commits must be a boolean".to_owned())),
        };
        // What a worker's stream names for its claims, and for its commits
        // when it will make any, and no more: this worker awaits nothing else.
        let mut channels = JOB_CLAIM_CHANNELS.map(str::to_owned).to_vec();
        if commits {
            channels.extend(JOB_COMMIT_CHANNELS.map(str::to_owned));
        }
        let (token, tokens) = watch::channel(Some(text(args, "token")?.to_owned()));
        let transport = HttpTransport::new(HttpTransportConfig {
            base_url: text(args, "baseUrl")?.to_owned(),
            token: tokens,
            refresher: None,
            channels,
            http: reqwest::Client::new(),
            timing: transport_timing,
            random: None,
        });

        let mut reporters = locked(&self.reporters);
        let mut state = transport.state();
        let driver = self.clone();
        reporters.spawn(async move {
            loop {
                let current = *state.borrow_and_update();
                driver.report(current);
                if state.changed().await.is_err() {
                    driver.report(*state.borrow());
                    return;
                }
            }
        });
        let mut failures = transport.failures();
        reporters.spawn(async move {
            while let Some(reported) = failures.next().await {
                match reported {
                    Ok(error) => say(ConformanceDriverLine::ErrorStream(
                        ConformanceDriverLineErrorStream {
                            error: failure(error.code.as_str(), error.status, error.message),
                        },
                    )),
                    Err(lagged) => eprintln!("the error stream: {lagged}"),
                }
            }
        });
        drop(reporters);

        let client = XynologClient::new(
            Arc::new(transport.clone()),
            Arc::new(HttpContentTransport::new(&transport)),
            None,
            ClientOptions {
                timing: client_timing,
                cache_persistence: None,
            },
        );
        *locked(&self.opened) = Some(Arc::new(Opened {
            transport,
            client,
            claiming,
            _token: token,
        }));
        Ok(Value::Null)
    }

    /// Begin claiming, and report what the claims hand out.
    fn claim(self: &Arc<Self>, args: &Arguments) -> Result<Value, Ended> {
        if locked(&self.claims).is_some() {
            return Err(Ended::Misuse("the worker is already claiming".to_owned()));
        }
        let opened = self.opened()?;
        let worker = match args.get("accepts") {
            Some(accepts) => {
                let worker = Worker::new(
                    typed(accepts, "accepts")?,
                    optional(args, "engine")?,
                    optional(args, "limits")?,
                );
                *locked(&self.worker) = Some(worker.clone());
                worker
            }
            None => self.worker()?,
        };
        let claims = Arc::new(
            opened
                .client
                .job
                .claim(&worker, Some(opened.claiming.clone())),
        );
        *locked(&self.claims) = Some(claims.clone());

        let mut reporters = locked(&self.reporters);
        let mut stalled = claims.stalled();
        reporters.spawn(async move {
            while let Some(stall) = stalled.next().await {
                if let Ok(stall) = stall {
                    say(ConformanceDriverLine::Stalled(
                        ConformanceDriverLineStalled {
                            stalled: stall.job_id.into(),
                        },
                    ));
                }
            }
        });
        let driver = self.clone();
        reporters.spawn(async move {
            while let Some(handed) = claims.next().await {
                match handed {
                    Ok(job) => {
                        let claimed = held_job_of(&job);
                        let (mut cancelled, job_id) = (job.cancelled(), job.job_id().clone());
                        tokio::spawn(async move {
                            if cancelled.wait_for(|cancelled| *cancelled).await.is_ok() {
                                say(ConformanceDriverLine::Signalled(
                                    ConformanceDriverLineSignalled {
                                        signalled: job_id.into(),
                                    },
                                ));
                            }
                        });
                        let span = span_of(&job);
                        *driver.held.lock().await = Some((job, span));
                        say(ConformanceDriverLine::Claimed(
                            ConformanceDriverLineClaimed { claimed },
                        ));
                    }
                    Err(refusal) => {
                        say(ConformanceDriverLine::Refused(
                            ConformanceDriverLineRefused {
                                refused: ConformanceFailure {
                                    code: refusal.code.map(|code| code.as_str().to_owned()),
                                    ..ConformanceFailure::new(refusal.message)
                                },
                            },
                        ));
                    }
                }
            }
        });
        Ok(Value::Null)
    }

    async fn operation(self: &Arc<Self>, op: &str, args: Arguments) -> Result<Value, Ended> {
        // Where an operation on the held job runs (`run_in`).
        let continuing = optional_text(&args, "continuing")?;
        let continuing = continuing.as_deref();
        match op {
            "open" => self.open(&args).await,
            // A worker that stops: what it still holds is let go of first.
            "close" => {
                let claims = locked(&self.claims).clone();
                if let Some(claims) = claims {
                    claims.stop().await;
                }
                self.opened()?.transport.close().await;
                Ok(Value::Null)
            }
            "subscribe-resource" => {
                let resource: ResourceId = identifier(&args, "resource")?;
                let hold = self.opened()?.transport.subscribe_to_resource(&resource);
                locked(&self.holds).push(hold);
                Ok(Value::Null)
            }
            "claim" => self.claim(&args),
            "limits" => {
                let limits = args
                    .get("limits")
                    .ok_or_else(|| Ended::Misuse("limits must be an object".to_owned()))?;
                self.worker()?.set_limits(typed(limits, "limits")?);
                Ok(Value::Null)
            }
            "progress" => {
                let percentage = args
                    .get("percentage")
                    .and_then(Value::as_f64)
                    .ok_or_else(|| Ended::Misuse("percentage must be a number".to_owned()))?;
                let progress = JobProgress {
                    message: optional(&args, "message")?,
                    ..JobProgress::new(percentage)
                };
                let held = self.held.lock().await;
                let (job, span) = held
                    .as_ref()
                    .ok_or_else(|| Ended::Misuse("the worker holds no job".to_owned()))?;
                run_in(span, continuing, job.progress(progress)).await?;
                Ok(Value::Null)
            }
            "checkpoint" => {
                let checkpoint = JobCheckpoint {
                    completed_units: texts(&args, "completedUnits")?,
                    unit_cursors: optional(&args, "unitCursors")?,
                };
                let held = self.held.lock().await;
                let (job, span) = held
                    .as_ref()
                    .ok_or_else(|| Ended::Misuse("the worker holds no job".to_owned()))?;
                run_in(span, continuing, job.checkpoint(checkpoint)).await?;
                Ok(Value::Null)
            }
            // The held job commits for itself: it cites its own id. A case
            // states an annotation as the wire carries one.
            "commit" => {
                let resource: ResourceId = identifier(&args, "resourceId")?;
                let annotations: Vec<Annotation> = typed(
                    args.get("annotations").ok_or_else(|| {
                        Ended::Misuse("annotations must be a list of annotations".to_owned())
                    })?,
                    "annotations",
                )?;
                let instrument = optional(&args, "instrument")?;
                let held = self.held.lock().await;
                let (job, span) = held
                    .as_ref()
                    .ok_or_else(|| Ended::Misuse("the worker holds no job".to_owned()))?;
                run_in(
                    span,
                    continuing,
                    job.commit(&resource, annotations, instrument),
                )
                .await?;
                Ok(Value::Null)
            }
            // A completion is its verb's, so the verb is matched before the
            // result is given. A case states a result as the wire carries
            // one, and the gateway refuses one that is the other verb's.
            "complete" => {
                let result = args
                    .get("result")
                    .ok_or_else(|| Ended::Misuse("result must be an object".to_owned()))?;
                let instrument = optional(&args, "instrument")?;
                let (job, span) = self.settling().await?;
                match job {
                    HeldJob::Mark(job) => {
                        let result = typed(result, "result")?;
                        settled(span, continuing, job.complete(result, instrument)).await
                    }
                    HeldJob::Yield(job) => {
                        let result = typed(result, "result")?;
                        settled(span, continuing, job.complete(result, instrument)).await
                    }
                }
            }
            "fail" => {
                let failure = JobFailure {
                    failure_class: optional(&args, "failureClass")?,
                    completed_units: optional(&args, "completedUnits")?,
                    unit_cursors: optional(&args, "unitCursors")?,
                };
                let error = text(&args, "error")?.to_owned();
                let instrument = optional(&args, "instrument")?;
                let (job, span) = self.settling().await?;
                settled(span, continuing, job.fail(error, failure, instrument)).await
            }
            "release" => {
                let reached = JobReached {
                    completed_units: optional(&args, "completedUnits")?,
                    unit_cursors: optional(&args, "unitCursors")?,
                };
                let instrument = optional(&args, "instrument")?;
                let (job, span) = self.settling().await?;
                settled(span, continuing, job.release(Some(reached), instrument)).await
            }
            "vitals" => {
                Ok(serde_json::to_value(self.claiming()?.vitals()).expect("vitals are JSON"))
            }
            // Answers after everything the worker reported before it.
            "sync" => Ok(Value::Null),
            other => Err(Ended::Misuse(format!("no operation {other}"))),
        }
    }
}

impl Driver for WorkerDriver {
    const OPERATIONS: &'static [&'static str] = &[
        "open",
        "close",
        "subscribe-resource",
        "claim",
        "limits",
        "progress",
        "checkpoint",
        "commit",
        "complete",
        "fail",
        "release",
        "vitals",
        "sync",
    ];

    async fn run(
        self: Arc<Self>,
        _running: Arc<Running>,
        _id: u64,
        op: String,
        args: Arguments,
    ) -> Result<Value, Ended> {
        self.operation(&op, args).await
    }

    /// The suite is done with this worker, and it ends as a worker that is
    /// killed ends: it says nothing more, of a job it holds or of anything
    /// else. A held job let go of here would be ended on its way out, which
    /// only `close` may do, so it is kept and never dropped; and neither is
    /// its span, which would end, and be exported, as it was let go of.
    async fn finish(self: Arc<Self>) {
        if let Some(held) = self.held.lock().await.take() {
            std::mem::forget(held);
        }
        let opened = locked(&self.opened).clone();
        if let Some(opened) = opened {
            opened.transport.close().await;
        }
        let mut reporters = std::mem::take(&mut *locked(&self.reporters));
        reporters.abort_all();
        while reporters.join_next().await.is_some() {}
    }
}

#[tokio::main]
async fn main() {
    serve(WorkerDriver::default()).await;
}

#[cfg(test)]
mod tests {
    use super::*;
    use std::path::PathBuf;
    use xynolog_protocol_data::ClientTimingRecord;

    /// The checkout's protocol directory, which the printed tree is laid over.
    fn root() -> PathBuf {
        PathBuf::from(concat!(env!("CARGO_MANIFEST_DIR"), "/../../../protocol"))
    }

    /// The rows a worker case may override are the table's to say: each row
    /// whose `record` is `transport` or `client`, and each whose `member` is one of
    /// `ClaimOptions`. The driver reads every one of them, and refuses every
    /// other, so a row the table adds or moves fails here.
    #[test]
    fn the_driver_reads_exactly_the_timing_rows_the_table_lets_a_worker_case_override() {
        let table = xynolog_protocol_data::client_timing(&root())
            .expect("the timing table reads as its type");
        let mut wrong = Vec::new();
        let mut overridable = 0;
        for row in &table.timing {
            let name = row.name.as_str();
            // As a case's `timing` states the row: its value, as JSON.
            let stated = Arguments::from_iter([(
                name.to_owned(),
                serde_json::to_value(&row.value).expect("a row's value is JSON"),
            )]);
            let may = matches!(
                row.record,
                Some(ClientTimingRecord::Transport | ClientTimingRecord::Client)
            ) || row
                .member
                .as_deref()
                .is_some_and(|member| member.starts_with("ClaimOptions."));
            let read = worker_row(
                &mut TransportTiming::default(),
                &mut ClientTiming::default(),
                &mut ClaimOptions::default(),
                &stated,
                name,
            )
            .unwrap_or_else(|_| panic!("{name}: its value is not what the driver reads"));
            if read != may {
                wrong.push(format!("{name}: read {read}, overridable {may}"));
            }
            overridable += usize::from(may);
        }
        assert!(wrong.is_empty(), "{wrong:#?}");
        assert!(overridable > 0);
    }
}
