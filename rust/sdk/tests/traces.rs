//! What a caller's message leaves in: the trace of the span it was asked for
//! in (protocol/contract/EVENT-BUS.md § Trace context on a relayed frame,
//! *Emit*), though the SDK sends it from a task of its own. Each caller here
//! works in a trace of its own, so a message in another's, or in none, is
//! told from one in its caller's.

use opentelemetry::context::FutureExt;
use serde_json::{Map, Value, json};
use std::time::Duration;
use xynolog::channels::BRIDGED_CHANNELS;
use xynolog::client::ClientTiming;
use xynolog::prelude::*;
use xynolog::testing::{FaultyTransport, TestClient, TestClientOptions, as_id, create_test_client};
use xynolog::trace::continued;
use xynolog::types::{ConnectionState, MarkJobParams};

/// The traces two callers work in.
const ONE: &str = "00-0af7651916cd43dd8448eb211c80319c-b7ad6b7169203331-01";
const ANOTHER: &str = "00-4bf92f3577b34da6a3ce929d0e0e4736-00f067aa0ba902b7-01";

/// `job-1` in the state `status`, with what that state adds to it.
fn job(status: &str, more: Value) -> Value {
    let mut job = json!({
        "status": status,
        "metadata": {
            "id": "job-1",
            "type": "mark",
            "userId": "did:web:example.org:users:alice",
            "created": "2026-10-01T00:00:00.000Z",
            "revision": if status == "pending" { 1 } else { 3 },
            "retryCount": 0,
            "maxRetries": 1,
        },
        "params": { "resourceId": "res-1", "motivation": "highlighting" },
    });
    job.as_object_mut()
        .expect("an object")
        .extend(more.as_object().expect("an object").clone());
    job
}

/// A client of a knowledge base that has every resource asked for, makes
/// `job-1` of any job, and has it complete when it is asked how it stands.
fn client() -> TestClient {
    let answer = |operation: &str, asked: &Map<String, Value>| match operation {
        "browse:resource-requested" => Ok(Some(json!({
            "resource": {
                "@context": "https://schema.org",
                "@id": asked["resourceId"],
                "name": "A resource",
                "representations": [],
            },
            "lastSequence": 1,
        }))),
        "job:create" => Ok(Some(job("pending", json!({})))),
        "job:status-requested" => Ok(Some(job(
            "complete",
            json!({
                "attempt": 1,
                "holder": "did:web:example.org:users:bob",
                "startedAt": "2026-10-01T00:00:01.000Z",
                "progress": {},
                "completedAt": "2026-10-01T00:00:02.000Z",
            }),
        ))),
        _ => Err(format!("nothing is scripted to answer {operation}")),
    };
    create_test_client(TestClientOptions {
        transport: Some(FaultyTransport::answering(BRIDGED_CHANNELS, vec![], answer)),
        ..TestClientOptions::new(ClientTiming::default())
    })
}

/// The trace each message on `channel` left in, in order.
fn left_in(rig: &TestClient, channel: &str) -> Vec<Option<String>> {
    rig.transport
        .emitted()
        .into_iter()
        .filter(|frame| frame.bus_frame.channel == channel)
        .map(|frame| frame.trace.map(|trace| trace.traceparent))
        .collect()
}

/// Let the tasks that are ready run.
async fn settle() {
    tokio::time::sleep(Duration::from_millis(1)).await;
}

#[tokio::test(start_paused = true)]
async fn a_cached_read_is_asked_for_in_its_caller_s_trace() {
    let rig = client();
    for (resource, caller) in [
        ("res-1", Some(ONE)),
        ("res-2", Some(ANOTHER)),
        ("res-3", None),
    ] {
        rig.client
            .browse
            .resource(&as_id(resource))
            .fresh()
            .with_context(continued(caller, None))
            .await
            .expect("the resource is read");
    }
    assert_eq!(
        left_in(&rig, "browse:resource-requested"),
        [Some(ONE.to_owned()), Some(ANOTHER.to_owned()), None]
    );
}

#[tokio::test(start_paused = true)]
async fn a_report_nobody_awaits_is_sent_in_its_caller_s_trace() {
    let rig = client();
    for caller in [Some(ONE), None] {
        async { rig.client.browse.resource_viewed(&as_id("res-1")) }
            .with_context(continued(caller, None))
            .await
            .expect("the report is sent");
        settle().await;
    }
    assert_eq!(
        left_in(&rig, "browse:resource-viewed"),
        [Some(ONE.to_owned()), None]
    );
}

#[tokio::test(start_paused = true)]
async fn what_is_asked_of_a_followed_job_is_asked_in_the_trace_of_who_follows_it() {
    let rig = client();
    let params: MarkJobParams =
        serde_json::from_value(json!({ "motivation": "highlighting" })).expect("mark params");
    let followed = rig
        .client
        .mark
        .delegate(&as_id("res-1"), params, None)
        .into_future()
        .with_context(continued(Some(ONE), None));
    let (followed, ()) = tokio::join!(followed, async {
        settle().await;
        // What was announced while the stream was down is asked for.
        rig.transport.set_state(ConnectionState::Reconnecting);
        rig.transport.set_state(ConnectionState::Open);
    });
    followed.expect("the job is complete");
    for channel in ["job:create", "job:status-requested"] {
        assert_eq!(left_in(&rig, channel), [Some(ONE.to_owned())], "{channel}");
    }
}
