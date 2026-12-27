//! The state units over a client: each held to the state-unit axioms, and
//! what the behaviour table (protocol/specs/src/client/state-units.json, run by
//! `state_cases.rs`) cannot state.
//!
//! A unit acts on what it hears a turn of the runtime later, so a test says
//! something, lets what is ready run (`settle`), and then reads. Every wait
//! here is bounded: a unit that never acts fails its test, and does not
//! hang it.

use serde_json::{Map, Value, json};
use std::sync::atomic::{AtomicUsize, Ordering};
use std::sync::{Arc, Mutex};
use std::time::Duration;
use tokio::sync::mpsc;
use tokio::time::Instant;
use tokio_stream::wrappers::UnboundedReceiverStream;
use xynolog::channels::{BRIDGED_CHANNELS, Channel, JobAnnounce};
use xynolog::client::{ClientTiming, XynologClient};
use xynolog::errors::{BusRequestErrorCode, XynologError};
use xynolog::prelude::*;
use xynolog::state::{
    BeckonStateUnit, GatherStateUnit, HoverDwell, JobsStateUnit, MarkStateUnit, MatchStateUnit,
    SearchPipeline, SearchPipelineOptions, YieldStateUnit,
};
use xynolog::testing::as_id;
use xynolog::testing::axioms::{AxiomSubject, Fresh, Surface, assert_state_unit_axioms};
use xynolog::testing::{FaultyTransport, TestClientOptions, create_test_client};
use xynolog::timing::HOVER_DELAY;
use xynolog::transport::STREAM_BACKLOG;
use xynolog::types::{
    AnnotationSelector, ConnectionState, Envelope, GatherAnnotationOptions, GatherResourceOptions,
    GenerationJobParams, MarkJobParams, Motivation, PendingAnnotation,
};

const RES: &str = "res-1";

fn object(value: Value) -> Map<String, Value> {
    value.as_object().cloned().expect("an object")
}

fn client_over(transport: &FaultyTransport) -> Arc<XynologClient> {
    create_test_client(TestClientOptions {
        transport: Some(transport.clone()),
        ..TestClientOptions::new(ClientTiming::default())
    })
    .client
}

/// A transport that answers nothing, and its client.
fn world() -> (Arc<XynologClient>, FaultyTransport) {
    let transport = FaultyTransport::new(BRIDGED_CHANNELS, vec![]);
    (client_over(&transport), transport)
}

/// Let what is ready run: signals are heard, requests are sent, and replies
/// already delivered are read.
async fn settle() {
    tokio::time::sleep(Duration::from_millis(1)).await;
}

fn context() -> Value {
    json!({
        "focus": { "kind": "resource", "resource": {
            "@context": "https://schema.org", "@id": RES, "name": "A resource",
            "representations": [{ "mediaType": "text/plain", "rel": "display" }]
        } },
        "graph": { "nodes": [], "edges": [] },
        "metadata": {}
    })
}

#[tokio::test(start_paused = true)]
async fn a_state_set_to_what_it_already_is_wakes_nobody() {
    let (client, _transport) = world();
    let unit = BeckonStateUnit::new(client.clone(), &as_id(RES));
    let mut hovered = unit.hovered_annotation_id();

    client
        .beckon
        .hover(Some(&as_id("ann-1")))
        .expect("a hover is written");
    settle().await;
    assert!(hovered.moved());

    client
        .beckon
        .hover(Some(&as_id("ann-1")))
        .expect("a hover is written");
    settle().await;
    assert!(!hovered.moved());
}

struct Beckons;

impl AxiomSubject for Beckons {
    type Unit = BeckonStateUnit;

    fn setup(&self) -> Fresh<BeckonStateUnit> {
        let (client, _transport) = world();
        Fresh::of(BeckonStateUnit::new(client.clone(), &as_id(RES))).given(client)
    }

    fn surfaces(&self, unit: &BeckonStateUnit) -> Vec<Box<dyn Surface>> {
        vec![Box::new(unit.hovered_annotation_id())]
    }

    fn invocations<'a>(&self, unit: &'a BeckonStateUnit) -> Vec<Box<dyn Fn() + 'a>> {
        vec![Box::new(|| unit.focus(&as_id("ann-1")))]
    }
}

#[test]
fn beckon_keeps_the_state_unit_axioms() {
    assert_eq!(assert_state_unit_axioms(&Beckons), Ok(()));
}

// ── The hover dwell ─────────────────────────────────────────────────────

type Said = Arc<Mutex<Vec<Option<String>>>>;

fn dwell(delay: Duration) -> (HoverDwell, Said) {
    let said: Said = Arc::default();
    let record = said.clone();
    let dwell = HoverDwell::new(
        move |hovered| {
            record
                .lock()
                .expect("said")
                .push(hovered.map(ToString::to_string))
        },
        delay,
    );
    (dwell, said)
}

struct Dwells;

impl AxiomSubject for Dwells {
    type Unit = HoverDwell;

    fn setup(&self) -> Fresh<HoverDwell> {
        Fresh::of(dwell(HOVER_DELAY).0)
    }

    fn invocations<'a>(&self, unit: &'a HoverDwell) -> Vec<Box<dyn Fn() + 'a>> {
        vec![
            Box::new(|| unit.enter(&as_id("ann-1"))),
            Box::new(|| unit.leave()),
        ]
    }
}

#[test]
fn the_dwell_keeps_the_state_unit_axioms() {
    assert_eq!(assert_state_unit_axioms(&Dwells), Ok(()));
}

struct Matches;

impl AxiomSubject for Matches {
    type Unit = MatchStateUnit;

    fn setup(&self) -> Fresh<MatchStateUnit> {
        let (client, _transport) = world();
        Fresh::of(MatchStateUnit::new(client.clone())).given(client)
    }
}

#[test]
fn match_keeps_the_state_unit_axioms() {
    assert_eq!(assert_state_unit_axioms(&Matches), Ok(()));
}

struct Gatherings;

impl AxiomSubject for Gatherings {
    type Unit = GatherStateUnit;

    fn setup(&self) -> Fresh<GatherStateUnit> {
        let (client, _transport) = world();
        Fresh::of(GatherStateUnit::new(client.clone(), &as_id(RES))).given(client)
    }

    fn surfaces(&self, unit: &GatherStateUnit) -> Vec<Box<dyn Surface>> {
        vec![
            Box::new(unit.context()),
            Box::new(unit.loading()),
            Box::new(unit.error()),
            Box::new(unit.annotation_id()),
            Box::new(unit.resource_context()),
            Box::new(unit.resource_loading()),
            Box::new(unit.resource_error()),
        ]
    }

    fn invocations<'a>(&self, unit: &'a GatherStateUnit) -> Vec<Box<dyn Fn() + 'a>> {
        vec![
            Box::new(|| {
                unit.gather_annotation(&as_id("ann-1"), GatherAnnotationOptions::default())
            }),
            Box::new(|| {
                unit.gather_resource(&as_id(RES), GatherResourceOptions::default());
            }),
        ]
    }
}

#[test]
fn gather_keeps_the_state_unit_axioms() {
    assert_eq!(assert_state_unit_axioms(&Gatherings), Ok(()));
}

// ── Yield ───────────────────────────────────────────────────────────────

fn generation(more: Value) -> GenerationJobParams {
    let mut params = object(json!({
        "yields": "resource",
        "title": "A title",
        "storageUri": "file://generated.md",
        "context": context(),
    }));
    params.extend(object(more));
    serde_json::from_value(Value::Object(params)).expect("generation params")
}

struct Yields;

impl AxiomSubject for Yields {
    type Unit = YieldStateUnit;

    fn setup(&self) -> Fresh<YieldStateUnit> {
        let (client, _transport) = world();
        Fresh::of(YieldStateUnit::new(client.clone(), "en")).given(client)
    }

    fn surfaces(&self, unit: &YieldStateUnit) -> Vec<Box<dyn Surface>> {
        vec![
            Box::new(unit.is_generating()),
            Box::new(unit.progress()),
            Box::new(unit.outcome()),
            Box::new(unit.failure()),
            Box::new(unit.job_id()),
        ]
    }

    fn invocations<'a>(&self, unit: &'a YieldStateUnit) -> Vec<Box<dyn Fn() + 'a>> {
        vec![
            Box::new(|| unit.generate(generation(json!({})), None)),
            Box::new(|| unit.dismiss_progress()),
        ]
    }
}

#[test]
fn yield_keeps_the_state_unit_axioms() {
    assert_eq!(assert_state_unit_axioms(&Yields), Ok(()));
}

// ── Mark ────────────────────────────────────────────────────────────────

fn quote(exact: &str) -> Value {
    json!({ "type": "TextQuoteSelector", "exact": exact })
}

fn requested_selector(exact: &str) -> AnnotationSelector {
    serde_json::from_value(quote(exact)).expect("a selector")
}

fn pending_of(selector: Value, motivation: Motivation) -> Option<PendingAnnotation> {
    Some(PendingAnnotation {
        selector: serde_json::from_value::<AnnotationSelector>(selector).expect("a selector"),
        motivation,
    })
}

#[tokio::test(flavor = "multi_thread", worker_threads = 4)]
async fn mark_acts_on_what_it_hears_in_the_order_it_was_said() {
    let (client, _transport) = world();
    let unit = MarkStateUnit::new(client.clone(), &as_id(RES));
    let mut pending = unit.pending_annotation();

    for round in 0..150 {
        let last = format!("round-{round}");
        client
            .mark
            .request(
                &as_id(RES),
                requested_selector("first"),
                Motivation::Highlighting,
            )
            .expect("a request is written");
        unit.cancel_pending();
        client
            .mark
            .request(
                &as_id(RES),
                requested_selector(&last),
                Motivation::Commenting,
            )
            .expect("a request is written");

        let wanted = pending_of(quote(&last), Motivation::Commenting);
        tokio::time::timeout(
            Duration::from_secs(10),
            pending.wait_for(|held| *held == wanted),
        )
        .await
        .expect("the last selection becomes the pending one")
        .expect("the unit lives");
        // The cancellation was asked before it, so nothing is left to undo it.
        tokio::time::sleep(Duration::from_millis(2)).await;
        assert_eq!(*pending.borrow(), wanted, "round {round}");
    }
}

fn highlighting() -> MarkJobParams {
    serde_json::from_value(json!({ "motivation": "highlighting" })).expect("mark params")
}

struct Marks;

impl AxiomSubject for Marks {
    type Unit = MarkStateUnit;

    fn setup(&self) -> Fresh<MarkStateUnit> {
        let (client, _transport) = world();
        Fresh::of(MarkStateUnit::new(client.clone(), &as_id(RES))).given(client)
    }

    fn surfaces(&self, unit: &MarkStateUnit) -> Vec<Box<dyn Surface>> {
        vec![
            Box::new(unit.pending_annotation()),
            Box::new(unit.delegating_motivation()),
            Box::new(unit.progress()),
            Box::new(unit.progress_motivation()),
            Box::new(unit.failure()),
            Box::new(unit.job_id()),
        ]
    }

    fn invocations<'a>(&self, unit: &'a MarkStateUnit) -> Vec<Box<dyn Fn() + 'a>> {
        vec![
            Box::new(|| unit.request_delegate(highlighting())),
            Box::new(|| unit.cancel_pending()),
            Box::new(|| unit.dismiss_progress()),
        ]
    }
}

#[test]
fn mark_keeps_the_state_unit_axioms() {
    assert_eq!(assert_state_unit_axioms(&Marks), Ok(()));
}

// ── The jobs ────────────────────────────────────────────────────────────

const LIST: &str = "job:list-requested";

/// How long a client here waits to list again: not the default, which a unit
/// that did not ask the client would wait.
const WAIT: Duration = Duration::from_secs(17);

/// A queue that has no job, and its client, which waits `WAIT`.
fn queue() -> (Arc<XynologClient>, FaultyTransport) {
    let transport =
        FaultyTransport::answering(BRIDGED_CHANNELS, vec![], |operation, _| match operation {
            LIST => Ok(Some(json!({ "jobs": [], "limit": 200, "total": 0 }))),
            other => Err(format!("{other} is refused here")),
        });
    let client = create_test_client(TestClientOptions {
        transport: Some(transport.clone()),
        ..TestClientOptions::new(ClientTiming {
            job_ask_again: WAIT,
            ..ClientTiming::default()
        })
    })
    .client;
    (client, transport)
}

/// Have the queue's `refused` first requests met by nobody there to answer
/// them, which may yet succeed.
fn nobody_answers_the_first(transport: &FaultyTransport, refused: usize) {
    let asked = AtomicUsize::new(0);
    transport.refuse_when(move |_, _| {
        (asked.fetch_add(1, Ordering::SeqCst) < refused)
            .then(|| json!({ "code": "peer-unavailable", "message": "no dispatcher is there" }))
    });
}

fn asked_to_list(transport: &FaultyTransport) -> usize {
    transport
        .request_log()
        .iter()
        .filter(|entry| entry.channel == LIST)
        .count()
}

struct Jobs;

impl AxiomSubject for Jobs {
    type Unit = JobsStateUnit;

    fn setup(&self) -> Fresh<JobsStateUnit> {
        let (client, _transport) = queue();
        Fresh::of(JobsStateUnit::new(client.clone(), None)).given(client)
    }

    fn surfaces(&self, unit: &JobsStateUnit) -> Vec<Box<dyn Surface>> {
        vec![Box::new(unit.state())]
    }
}

#[test]
fn jobs_keeps_the_state_unit_axioms() {
    assert_eq!(assert_state_unit_axioms(&Jobs), Ok(()));
}

#[tokio::test(start_paused = true)]
async fn jobs_made_while_the_stream_is_down_are_listed_once_it_opens() {
    let (client, transport) = queue();
    transport.set_state(ConnectionState::Reconnecting);
    let unit = JobsStateUnit::new(client, None);
    settle().await;
    assert_eq!(asked_to_list(&transport), 0);
    assert!(!unit.state().borrow().is_listed);

    transport.set_state(ConnectionState::Open);
    settle().await;
    assert_eq!(asked_to_list(&transport), 1);
    assert!(unit.state().borrow().is_listed);
}

#[tokio::test(start_paused = true)]
async fn jobs_are_listed_again_once_the_clients_own_wait_has_passed() {
    let (client, transport) = queue();
    nobody_answers_the_first(&transport, 1);
    let unit = JobsStateUnit::new(client, None);
    let mut state = unit.state();
    state.changed().await.expect("the listing fails");
    let failed = Instant::now();
    {
        let state = state.borrow_and_update();
        let failure = state.failure.as_ref().expect("a failure");
        assert!(matches!(
            failure.downcast_ref::<XynologError>(),
            Some(XynologError::Bus(refused))
                if refused.code == BusRequestErrorCode::PeerUnavailable
        ));
    }

    tokio::time::sleep_until(failed + WAIT - Duration::from_millis(1)).await;
    assert_eq!(asked_to_list(&transport), 1);

    state.changed().await.expect("the jobs are listed");
    assert_eq!(failed.elapsed(), WAIT);
    assert_eq!(asked_to_list(&transport), 2);
    let state = state.borrow();
    assert!(state.is_listed);
    assert!(state.failure.is_none());
}

#[tokio::test(start_paused = true)]
async fn a_stream_that_opens_again_ends_the_wait_and_nothing_is_listed_when_it_would_have_run_out()
{
    let (client, transport) = queue();
    nobody_answers_the_first(&transport, 1);
    let unit = JobsStateUnit::new(client, None);
    settle().await;
    assert_eq!(asked_to_list(&transport), 1);
    assert!(unit.state().borrow().failure.is_some());

    transport.set_state(ConnectionState::Reconnecting);
    settle().await;
    transport.set_state(ConnectionState::Open);
    settle().await;
    assert_eq!(asked_to_list(&transport), 2);
    assert!(unit.state().borrow().is_listed);

    tokio::time::sleep(WAIT * 2).await;
    assert_eq!(asked_to_list(&transport), 2);
}

#[tokio::test(start_paused = true)]
async fn jobs_are_listed_again_when_announcements_were_missed_by_falling_behind() {
    let (client, transport) = queue();
    let unit = JobsStateUnit::new(client.clone(), None);
    settle().await;
    assert_eq!(asked_to_list(&transport), 1);

    // More announcements than a reader may fall behind by, before it reads
    // any.
    for _ in 0..(STREAM_BACKLOG + 10) {
        client.bus().emit(
            JobAnnounce::NAME,
            object(json!({ "jobId": "job-1" })),
            Envelope::default(),
        );
    }
    settle().await;
    assert_eq!(asked_to_list(&transport), 2);
    assert!(unit.state().borrow().is_listed);
}

// ── The search pipeline ─────────────────────────────────────────────────

type Answers = mpsc::UnboundedSender<Option<Vec<String>>>;

/// What a pipeline searches with here: it records each query, and answers
/// when the test says so, through the sender it keeps for that search.
#[derive(Clone, Default)]
struct Searches {
    asked: Arc<Mutex<Vec<(String, Answers)>>>,
}

impl Searches {
    fn pipeline(&self, options: SearchPipelineOptions) -> SearchPipeline<String> {
        let asked = self.asked.clone();
        SearchPipeline::new(
            move |query: &str| {
                let (answers, stream) = mpsc::unbounded_channel();
                asked
                    .lock()
                    .expect("asked")
                    .push((query.to_owned(), answers));
                UnboundedReceiverStream::new(stream)
            },
            options,
        )
    }
}

struct Pipelines;

impl AxiomSubject for Pipelines {
    type Unit = SearchPipeline<String>;

    fn setup(&self) -> Fresh<SearchPipeline<String>> {
        Fresh::of(Searches::default().pipeline(SearchPipelineOptions::default()))
    }

    fn surfaces(&self, unit: &SearchPipeline<String>) -> Vec<Box<dyn Surface>> {
        vec![Box::new(unit.query()), Box::new(unit.state())]
    }

    fn invocations<'a>(&self, unit: &'a SearchPipeline<String>) -> Vec<Box<dyn Fn() + 'a>> {
        vec![
            Box::new(|| unit.set_query("paris")),
            Box::new(|| unit.set_query("rome")),
        ]
    }
}

#[test]
fn the_search_pipeline_keeps_the_state_unit_axioms() {
    assert_eq!(assert_state_unit_axioms(&Pipelines), Ok(()));
}
