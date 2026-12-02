//! A job whose claim's reply came in no trace, and in no span the transport
//! recorded, has a fresh trace of its own, unsampled, whatever tracer is
//! installed: the transport's `bus.recv:job:claimed` span is the only one a
//! reply is received in, and the SDK begins no other (WORKER-CONTRACT T1).
//! What a process installs is process-wide, so this binary holds the one
//! test that installs a tracer.

use opentelemetry::global;
use opentelemetry::trace::{SpanId, TraceId};
use opentelemetry_sdk::trace::{IdGenerator, InMemorySpanExporter, Sampler, SdkTracerProvider};
use serde_json::{Map, Value, json};
use std::collections::VecDeque;
use std::sync::{Arc, Mutex};
use xynolog::claims::{Claims, JOB_CLAIM_CHANNELS};
use xynolog::client::ClientTiming;
use xynolog::prelude::JobNamespace;
use xynolog::testing::{FaultyTransport, TestClientOptions, create_test_client};
use xynolog::types::{ClaimOptions, JobFilter};

const TRACE: &str = "4bf92f3577b34da6a3ce929d0e0e4736";
const SPAN: &str = "00f067aa0ba902b7";

/// The ids an installed tracer gives every span it begins: told from any
/// the SDK could draw itself.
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

/// Install a tracer that samples as `sampler` says, gives the stated ids,
/// and exports what it records to `spans`.
fn installed(sampler: Sampler, spans: &InMemorySpanExporter) {
    global::set_tracer_provider(
        SdkTracerProvider::builder()
            .with_sampler(sampler)
            .with_id_generator(Stated)
            .with_simple_exporter(spans.clone())
            .build(),
    );
}

/// Claims over a dispatcher that hands out each job offered, its reply in
/// no trace, and has nothing pending once they are gone.
fn claims(offered: Vec<Value>) -> Claims {
    let offered = Arc::new(Mutex::new(VecDeque::from(offered)));
    let handing = offered.clone();
    let answer = move |operation: &str, _: &Map<String, Value>| match operation {
        "job:claim" => Ok(handing.lock().expect("the offers").pop_front()),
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
    client.job.claim(ClaimOptions::new(vec![accepts]))
}

fn highlighting(id: &str) -> Value {
    json!({
        "status": "running",
        "metadata": {
            "id": id, "type": "mark", "userId": "did:web:kb.example:users:u",
            "created": "2026-01-01T00:00:00.000Z", "retryCount": 0, "maxRetries": 1,
        },
        "params": { "resourceId": "res-1", "motivation": "highlighting" },
        "startedAt": "2026-01-01T00:00:01.000Z",
        "progress": {},
    })
}

/// The traceparent of the job the claims hand out next.
async fn traceparent(claims: &Claims) -> String {
    match claims.next().await {
        Some(Ok(job)) => job.trace().traceparent.clone(),
        Some(Err(refusal)) => panic!("the claim was refused: {refusal:?}"),
        None => panic!("the claiming has ended"),
    }
}

#[tokio::test(start_paused = true)]
async fn a_job_whose_reply_came_in_no_recorded_span_has_a_fresh_unsampled_trace_and_no_span_is_begun_for_it()
 {
    let claims = claims(vec![highlighting("job-1"), highlighting("job-2")]);
    let fresh = |traceparent: &str| {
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
    };

    // No tracer installed.
    fresh(&traceparent(&claims).await);

    // A tracer installed, over a transport that recorded no span for the
    // reply: the SDK begins none of its own, the transport's being the only
    // `bus.recv` span there is.
    let spans = InMemorySpanExporter::default();
    installed(Sampler::AlwaysOn, &spans);
    fresh(&traceparent(&claims).await);
    let begun = spans.get_finished_spans().expect("the spans");
    assert!(begun.is_empty(), "no span is begun for the job: {begun:?}");
}
