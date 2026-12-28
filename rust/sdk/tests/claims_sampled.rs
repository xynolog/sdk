//! A job whose claim's reply came in no trace, claimed over the testing
//! kit's transport, which marks a reply's arrival as the HTTP transport does:
//! in a `bus.recv:job:claimed` span of no parent, the only span a reply is
//! received in, and the SDK begins no other (WORKER-CONTRACT T1). Under a
//! parent-based sampler the job is in that span's trace, sampled, and what a
//! worker does for it is recorded in it; with no tracer, or one whose sampler
//! drops the span, the job has a fresh trace of its own, unsampled. What a
//! process installs is process-wide, so this binary holds the one test that
//! installs a tracer.

use opentelemetry::global;
use opentelemetry::trace::{SpanId, TraceId, Tracer};
use opentelemetry_sdk::trace::{IdGenerator, InMemorySpanExporter, Sampler, SdkTracerProvider};
use serde_json::{Map, Value, json};
use std::collections::VecDeque;
use std::sync::{Arc, Mutex};
use xynolog::claims::{Claims, JOB_CLAIM_CHANNELS, Worker};
use xynolog::client::ClientTiming;
use xynolog::prelude::JobNamespace;
use xynolog::testing::{FaultyTransport, TestClientOptions, create_test_client};
use xynolog::trace::continuing;
use xynolog::types::{JobFilter, TraceCarrier};

const TRACE: &str = "4bf92f3577b34da6a3ce929d0e0e4736";
const SPAN: &str = "00f067aa0ba902b7";

/// The ids a tracer gives every span it begins: told from any the SDK could
/// draw itself.
#[derive(Debug)]
struct Stated;

impl IdGenerator for Stated {
    fn new_trace_id(&self) -> TraceId {
        TraceId::from_hex(TRACE).expect("a trace id")
    }

    fn new_span_id(&self) -> SpanId {
        SpanId::from_hex(SPAN).expect("a span id")
    }
}

/// Claims over a dispatcher that hands out the job offered, its reply in no
/// trace, and has nothing pending once it is gone.
fn claims(offered: Value) -> Claims {
    let offered = Arc::new(Mutex::new(VecDeque::from([offered])));
    let handing = offered.clone();
    let answer = move |operation: &str, _: &Map<String, Value>| match operation {
        "job:register-workers" => Ok(Some(json!({ "held": [] }))),
        "job:claim" => {
            let job = handing.lock().expect("the offers").pop_front();
            Ok(job.map(|job| json!({ "job": job })))
        }
        _ => Err(format!("nothing is scripted to answer {operation}")),
    };
    let transport = FaultyTransport::answering(&JOB_CLAIM_CHANNELS, vec![], answer);
    transport.refuse_when(move |operation, _| {
        (operation == "job:claim" && offered.lock().expect("the offers").is_empty())
            .then(|| json!({ "message": "No pending job matches", "code": "none-pending" }))
    });
    let client = create_test_client(TestClientOptions {
        transport: Some(transport),
        ..TestClientOptions::new(ClientTiming::default())
    })
    .client;
    let accepts: JobFilter = serde_json::from_value(
        json!({ "jobType": "mark", "params": { "motivation": "highlighting" } }),
    )
    .expect("a filter");
    client
        .job
        .claim(&Worker::new(vec![accepts], None, None), None)
}

fn highlighting(id: &str) -> Value {
    json!({
        "status": "running",
        "metadata": {
            "id": id, "type": "mark", "userId": "did:web:kb.example:users:u",
            "created": "2026-01-01T00:00:00.000Z", "revision": 2, "retryCount": 0,
            "maxRetries": 1,
        },
        "params": { "resourceId": "res-1", "motivation": "highlighting" },
        "attempt": 1,
        "holder": "did:web:kb.example:users:w",
        "startedAt": "2026-01-01T00:00:01.000Z",
        "progress": {},
        "heardAt": "2026-01-01T00:00:01.000Z",
    })
}

/// The trace of the job the claims hand out, once a span has been begun in
/// it as a worker begins one for the job it holds.
async fn held_and_worked(id: &str) -> TraceCarrier {
    let claims = claims(highlighting(id));
    match claims.next().await {
        Some(Ok(job)) => {
            continuing(Some(job.trace()), async {
                global::tracer("worker").in_span("the worker's", |_| ());
            })
            .await;
            job.trace().clone()
        }
        Some(Err(refusal)) => panic!("the claim was refused: {refusal:?}"),
        None => panic!("the claiming has ended"),
    }
}

/// Install a tracer that samples as `sampler` says and exports what it
/// records to a store of its own, which is returned.
fn installed(sampler: Sampler, stated: bool) -> InMemorySpanExporter {
    let spans = InMemorySpanExporter::default();
    let provider = SdkTracerProvider::builder()
        .with_sampler(sampler)
        .with_simple_exporter(spans.clone());
    let provider = if stated {
        provider.with_id_generator(Stated)
    } else {
        provider
    };
    global::set_tracer_provider(provider.build());
    spans
}

/// Hold `traceparent` to a fresh trace the SDK drew: unsampled, of ids no
/// tracer gave.
fn fresh(traceparent: &str) {
    let parts: Vec<&str> = traceparent.split('-').collect();
    assert_eq!(parts.len(), 4, "a W3C traceparent: {traceparent}");
    assert_eq!(
        (parts[0], parts[3]),
        ("00", "00"),
        "unsampled: {traceparent}"
    );
    assert!(
        parts[1].len() == 32 && parts[2].len() == 16 && parts[1] != TRACE && parts[2] != SPAN,
        "a trace and a span the SDK drew: {traceparent}"
    );
}

#[tokio::test(start_paused = true)]
async fn a_job_whose_reply_came_in_no_trace_is_in_its_arrivals_trace_when_the_tracer_records_it_and_in_a_fresh_one_otherwise()
 {
    // No tracer installed: the arrival is recorded by nothing.
    fresh(&held_and_worked("job-1").await.traceparent);

    // A tracer whose sampler drops every span: the arrival is recorded by
    // nothing, and nothing is exported.
    let dropped = installed(Sampler::AlwaysOff, true);
    fresh(&held_and_worked("job-2").await.traceparent);
    let exported = dropped.get_finished_spans().expect("the spans");
    assert!(exported.is_empty(), "nothing is recorded: {exported:?}");

    // A parent-based sampler, as a deployment's is: the reply's arrival is
    // a span of no parent, sampled, the job is in its trace, and what the
    // worker does for the job is recorded as its child. The SDK begins no
    // span of its own for the job.
    let recorded = installed(Sampler::ParentBased(Box::new(Sampler::AlwaysOn)), false);
    let held_in = held_and_worked("job-3").await;
    let exported = recorded.get_finished_spans().expect("the spans");
    let arrivals: Vec<_> = exported
        .iter()
        .filter(|span| span.name == "bus.recv:job:claimed")
        .collect();
    let [arrival] = arrivals.as_slice() else {
        panic!("one arrival of the job's reply: {exported:?}");
    };
    assert_eq!(
        arrival.parent_span_id,
        SpanId::INVALID,
        "a reply of no trace continues another"
    );
    assert!(arrival.span_context.is_sampled());
    assert_eq!(
        held_in.traceparent,
        format!(
            "00-{}-{}-{:02x}",
            arrival.span_context.trace_id(),
            arrival.span_context.span_id(),
            arrival.span_context.trace_flags()
        )
    );
    let worked: Vec<_> = exported
        .iter()
        .filter(|span| span.name == "the worker's")
        .collect();
    let [worked] = worked.as_slice() else {
        panic!("what the worker did for the job is recorded once: {exported:?}");
    };
    assert_eq!(
        (worked.span_context.trace_id(), worked.parent_span_id),
        (
            arrival.span_context.trace_id(),
            arrival.span_context.span_id()
        ),
        "what the worker did for the job is in no trace of its"
    );
    let begun: Vec<_> = exported
        .iter()
        .filter(|span| !span.name.starts_with("bus.recv:") && span.name != "the worker's")
        .collect();
    assert!(begun.is_empty(), "no span is begun for the job: {begun:?}");
}
