//! The README's examples, compiled and run over the testing doubles. Each
//! fenced Rust block of README.md is one of the regions marked here, word
//! for word (`xynolog::testing::examples`).

mod protocol;

use bytes::Bytes;
use serde_json::{Map, Value, json};
use std::sync::{Arc, Mutex};
use std::time::Duration;
use tokio::sync::mpsc;
use xynolog::annotations::{annotation_of_span, reconcile};
use xynolog::bus::{operation, reply_names};
use xynolog::channels::BRIDGED_CHANNELS;
use xynolog::claims::{HeldJob, HeldMarkJob, JOB_CLAIM_CHANNELS, JOB_COMMIT_CHANNELS, Worker};
use xynolog::client::{ClientTiming, XynologClient};
use xynolog::errors::XynologError;
use xynolog::prelude::*;
use xynolog::session::{
    SessionFactory, SessionFactoryOptions, XynologBrowser, XynologBrowserConfig, XynologSession,
    save_knowledge_bases,
};
use xynolog::state::MarkStateUnit;
use xynolog::storage::SessionStorage;
use xynolog::testing::as_id;
use xynolog::testing::examples::assert_readme_shows;
use xynolog::testing::{
    ContentCall, FaultAction, FaultyTransport, RequestLogEntry, ScriptedSessions, SharedStorage,
    TestClientOptions, create_test_client,
};
use xynolog::timing::TransportTiming;
use xynolog::transport::{BoxFuture, Frame};
use xynolog::types::StoredSession;
use xynolog::types::{BusFrame, Envelope};
use xynolog::types::{
    ByteSource, ConversationId, GivenTextKind, PutBinaryRequest, PutGivenTextRequest,
    PutMessageRequest, RunId, TurnId, byte_source_of,
};
use xynolog::types::{
    GenerationJobParams, HighlightingJobParams, HttpEndpoint, HttpEndpointProtocol, Instrument,
    InvalidIdentifier, Job, JobComplete, JobMade, KbEndpoint, KnowledgeBase, LinkingJobParams,
    MarkJobDone, Motivation, PendingAnnotation, QuotedText, ResourceId, TextSpan,
};
use xynolog_protocol_data::AnnotationsBuilderCasesCasesItem;

// ── The examples ────────────────────────────────────────────────────────

fn ids() -> Result<ResourceId, InvalidIdentifier> {
    // <readme:ids>
    // An id is made from text by its kind's rule.
    let resource_id: ResourceId = "5bcd259ab1464cf68a556bbad21f513f".parse()?;
    // Text the rule refuses is refused here, before anything is sent.
    assert!(ResourceId::new("../another").is_err());
    // It reads as the text it is.
    println!("{resource_id}, {} characters", resource_id.len());
    // </readme:ids>
    Ok(resource_id)
}

async fn a_first_program(
    client: &XynologClient,
    paper: ByteSource,
) -> Result<Option<ResourceId>, XynologError> {
    // <readme:story>
    // Ingest: the paper's bytes become a resource.
    let created = client
        .yield_
        .resource(PutBinaryRequest::new(
            "Attention Is All You Need",
            paper,
            "application/pdf",
            "file://papers/attention-is-all-you-need.pdf",
        ))
        .await?;
    let paper_id = created.resource_id;

    // Annotate: a model reads it and marks each mention of a concept.
    client
        .mark
        .delegate(
            &paper_id,
            LinkingJobParams::new(vec!["Concept".to_owned()]).into(),
            None,
        )
        .await?;

    // Gather: the paper, its annotations, and what the knowledge base holds
    // around it.
    let context = client.gather.resource(&paper_id, None).await?;

    // Generate: a new resource, grounded in that context and linked to its
    // source.
    let done = client
        .yield_
        .delegate(
            GenerationJobParams {
                task: Some("summary".to_owned()),
                ..GenerationJobParams::new(
                    "Attention Is All You Need: a summary",
                    "file://generated/attention-summary.md",
                    context,
                )
            },
            None,
        )
        .await?;
    // The job says what was made for it, by the record: here, a resource.
    let summary = match done.made {
        Some(JobMade::ResourceMade(made)) => Some(made.resource_id),
        _ => None,
    };
    // </readme:story>
    Ok(summary)
}

async fn a_conversation(
    client: &XynologClient,
    (conversation_id, asked, run_id, answer_id): (ConversationId, TurnId, RunId, TurnId),
    (question, answer): (ByteSource, ByteSource),
) -> Result<(), XynologError> {
    // <readme:conversation>
    // A conversation begins with its first turn.
    let first = PutMessageRequest::new("Where does it begin?", question, "text/markdown");
    client
        .yield_
        .message(&conversation_id, &asked, first)
        .await?;

    // What a model is given is recorded before the model is asked.
    let given = client
        .yield_
        .given_text(PutGivenTextRequest {
            made_as: GivenTextKind::Instructions,
            file: byte_source_of("Answer in one sentence."),
        })
        .await?;
    let model = Some(vec![Instrument::new("gemma3:27b")]);
    client
        .conversation
        .start_run(
            &conversation_id,
            &run_id,
            &asked,
            &asked,
            vec![given.resource_id],
            None,
            model.clone(),
        )
        .await?;

    // Its answer is a turn after the question, and ends the run.
    let answered = PutMessageRequest {
        prior_turn_id: Some(asked),
        run_id: Some(run_id),
        instrument: model,
        ..PutMessageRequest::new("In the hills", answer, "text/markdown")
    };
    client
        .yield_
        .message(&conversation_id, &answer_id, answered)
        .await?;
    // </readme:conversation>
    Ok(())
}

async fn a_script(
    client: &XynologClient,
    resource_id: ResourceId,
) -> Result<JobComplete, Box<dyn std::error::Error + Send + Sync>> {
    // <readme:script>
    // Asked once, answered once.
    let about = client.browse.kb().await?;
    println!("{} at {}", about.name, about.domain);

    // A query, read once.
    let resource = client.browse.resource(&resource_id).fresh().await?;
    println!("{}", resource.name);

    // A job another party does, awaited for its completion.
    let done = client
        .mark
        .delegate(&resource_id, HighlightingJobParams::new().into(), None)
        .await?;
    // </readme:script>
    Ok(done)
}

async fn a_daemon(client: &XynologClient, mut done: impl FnMut(JobComplete)) {
    // <readme:daemon>
    // Every job that completes, from now on, until the client closes.
    let mut announced = client.job.announce();
    while let Some(event) = announced.next().await {
        match event {
            // An announcement has the job as it stands.
            Ok(said) => {
                if let Some(Job::JobComplete(job)) = said.payload.job {
                    done(job);
                }
            }
            // A reader that fell behind is told how far, and reads on.
            Err(behind) => eprintln!("{behind}"),
        }
    }
    // </readme:daemon>
}

async fn a_held_jobs_work(
    job: HeldMarkJob,
    text: &str,
    quoted: &[QuotedText],
) -> Result<(), Box<dyn std::error::Error>> {
    // <readme:worker>
    // What the work is done with: the model, and who provides it.
    let used = vec![Instrument {
        provider: Some("ollama".to_owned()),
        ..Instrument::new("gemma3:4b")
    }];
    let resource_id = job.resource_id().clone();

    // The words a model quoted are found in the text, or they are not in it:
    // only what is found is built. A span is the text's own, and its offsets
    // count code points.
    let mut highlights = Vec::new();
    for quote in quoted {
        let Some(found) = reconcile(text, quote) else {
            continue;
        };
        highlights.push(annotation_of_span(
            text,
            &TextSpan::from(found),
            &resource_id,
            Motivation::Highlighting,
            None,
        )?);
    }

    // The job commits what was built, and says what became of the work. Each
    // call says for itself what it was done with.
    job.commit(&resource_id, highlights, Some(used.clone()))
        .await?;
    let result = MarkJobDone::new(quoted.len() as u64);
    job.complete(result.into(), Some(used)).await?;
    // </readme:worker>
    Ok(())
}

async fn an_application(
    storage: Arc<dyn SessionStorage>,
    session_factory: Arc<dyn SessionFactory>,
    resource_id: ResourceId,
    mut render: impl FnMut(Option<&PendingAnnotation>),
) -> Result<(), Box<dyn std::error::Error + Send + Sync>> {
    // <readme:application>
    // What an application holds: its knowledge bases, which one is active,
    // and the active one's session.
    let browser = XynologBrowser::new(XynologBrowserConfig {
        storage,
        session_factory,
    })?;
    let mut live = browser.active_session();
    let session = live.wait_for(Option::is_some).await?.clone();

    // A flow, held as state over the session's client: here, the annotation
    // being composed on a resource.
    if let Some(session) = session {
        let marking = MarkStateUnit::new(session.client().clone(), &resource_id);
        let mut pending = marking.pending_annotation();
        while pending.changed().await.is_ok() {
            render(pending.borrow_and_update().as_ref());
        }
    }
    // </readme:application>
    Ok(())
}

async fn a_test() -> Result<(), XynologError> {
    // <readme:testing>
    // A real client over doubles: script the transport, observe the client.
    let test = create_test_client(TestClientOptions::new(ClientTiming::default()));
    test.transport.queue_reply(
        "browse:kb-requested",
        [Some(
            json!({ "name": "A knowledge base", "domain": "example.org" }),
        )],
    );
    assert_eq!(test.client.browse.kb().await?.name, "A knowledge base");

    // What nobody scripted is refused, naming the operation.
    let refused = test.client.browse.entity_types().fresh().await;
    assert!(refused.is_err());
    // </readme:testing>
    Ok(())
}

// ── Run ─────────────────────────────────────────────────────────────────

fn object(value: Value) -> Map<String, Value> {
    value.as_object().cloned().expect("an object")
}

async fn settle() {
    tokio::time::sleep(Duration::from_millis(1)).await;
}

fn a_knowledge_base(
    operation: &str,
    payload: &Map<String, Value>,
) -> Result<Option<Value>, String> {
    match operation {
        "browse:kb-requested" => Ok(Some(
            json!({ "name": "A knowledge base", "domain": "example.org" }),
        )),
        "browse:resource-requested" => {
            let id = payload["resourceId"].as_str().unwrap_or_default();
            Ok(Some(json!({
                "resource": {
                    "@context": "https://schema.org", "@id": id,
                    "name": format!("name-{id}"), "representations": [],
                },
                "lastSequence": 1,
            })))
        }
        "job:create" => Ok(Some(asked_for("job-1", "mark"))),
        other => Err(format!("{other} is not answered here")),
    }
}

/// The job `id` as the queue has it while nobody has taken it.
fn asked_for(id: &str, job_type: &str) -> Value {
    json!({
        "status": "pending",
        "metadata": {
            "id": id, "type": job_type, "userId": "did:web:kb.example:users:u",
            "created": "2026-01-01T00:00:00.000Z", "revision": 1, "retryCount": 0,
            "maxRetries": 1,
        },
        "params": { "resourceId": "res-1" },
    })
}

/// What is announced of the job `id` once it is complete, and what the record
/// has that was `made` for it.
fn completion(id: &str, job_type: &str, made: Value) -> Map<String, Value> {
    let mut job = asked_for(id, job_type);
    job["status"] = json!("complete");
    job["metadata"]["revision"] = json!(3);
    job.as_object_mut()
        .expect("an object")
        .extend(object(json!({
            "attempt": 1,
            "holder": "did:web:kb.example:agents:worker",
            "startedAt": "2026-01-01T00:00:01.000Z",
            "progress": {},
            "completedAt": "2026-01-01T00:00:02.000Z",
            "made": made,
        })));
    object(json!({ "jobId": id, "job": job }))
}

#[tokio::test(start_paused = true)]
async fn the_script_asks_reads_and_awaits_a_job_to_its_completion() {
    let test = create_test_client(TestClientOptions {
        transport: Some(FaultyTransport::answering(
            BRIDGED_CHANNELS,
            vec![],
            a_knowledge_base,
        )),
        ..TestClientOptions::new(ClientTiming::default())
    });
    let (client, script) = (test.client.clone(), test.client.clone());
    let running = tokio::spawn(async move { a_script(&script, as_id("res-1")).await });
    settle().await;

    client.bus().emit(
        "job:announce",
        completion("job-1", "mark", json!({ "annotations": 3 })),
        Envelope::default(),
    );

    let done = tokio::time::timeout(Duration::from_secs(60), running)
        .await
        .expect("the script ends")
        .expect("the script ran")
        .expect("nothing failed");
    assert_eq!(done.metadata.id, "job-1");
    let asked: Vec<String> = test
        .transport
        .request_log()
        .into_iter()
        .map(|entry| entry.channel)
        .collect();
    assert_eq!(
        asked,
        [
            "browse:kb-requested",
            "browse:resource-requested",
            "job:create"
        ]
    );
}

fn requests(transport: &FaultyTransport, channel: &str) -> Vec<RequestLogEntry> {
    transport
        .request_log()
        .into_iter()
        .filter(|entry| entry.channel == channel)
        .collect()
}

/// Answer the `nth` request sent on `request` with `response`, as the service
/// that answers its operation would: on its result channel, under the
/// request's own id, and naming what the request named.
fn answer(transport: &FaultyTransport, request: &str, nth: usize, response: Value) {
    let asked = requests(transport, request)
        .into_iter()
        .nth(nth)
        .unwrap_or_else(|| panic!("request #{nth} on {request} was not sent"));
    let mut payload = Map::new();
    for named in reply_names(request) {
        payload.insert((*named).to_owned(), asked.payload[*named].clone());
    }
    payload.insert("response".to_owned(), response);
    transport.deliver(Frame {
        bus_frame: BusFrame {
            channel: operation(request)
                .expect("a registry operation")
                .result
                .to_owned(),
            payload,
            correlation_id: asked.correlation_id,
            scope: None,
        },
        trace: None,
        stream_id: None,
    });
}

#[tokio::test(start_paused = true)]
async fn the_first_program_ingests_a_paper_has_it_annotated_gathers_its_context_and_generates_a_summary()
 {
    // Every request is heard and none is answered until the test answers it,
    // so the test says when each step may end.
    let test = create_test_client(TestClientOptions {
        transport: Some(FaultyTransport::answering(
            BRIDGED_CHANNELS,
            vec![FaultAction::DropReply],
            |_, _| Ok(None),
        )),
        ..TestClientOptions::new(ClientTiming::default())
    });
    let (client, program) = (test.client.clone(), test.client.clone());
    let paper = Bytes::from_static(b"%PDF-1.7 the paper");
    let sent = byte_source_of(paper.clone());
    let running = tokio::spawn(async move { a_first_program(&program, sent).await });
    settle().await;

    answer(&test.transport, "job:create", 0, asked_for("job-1", "mark"));
    settle().await;
    // Nothing is gathered until the model has finished marking.
    assert!(requests(&test.transport, "gather:resource-requested").is_empty());
    client.bus().emit(
        "job:announce",
        completion("job-1", "mark", json!({ "annotations": 3 })),
        Envelope::default(),
    );
    settle().await;

    let gathered = json!({
        "focus": { "kind": "resource", "resource": {
            "@context": "https://schema.org", "@id": "test-content-1",
            "name": "Attention Is All You Need",
            "representations": [{ "mediaType": "application/pdf", "checksum": "9f86d081884c7d659a2feaa0c55ad015a3bf4f1b2b0b822cd15d6c15b0f00a08", "rel": "display" }]
        } },
        "graph": { "nodes": [], "edges": [] },
        "metadata": {}
    });
    answer(
        &test.transport,
        "gather:resource-requested",
        0,
        gathered.clone(),
    );
    settle().await;
    answer(
        &test.transport,
        "job:create",
        1,
        asked_for("job-2", "yield"),
    );
    settle().await;
    client.bus().emit(
        "job:announce",
        completion(
            "job-2",
            "yield",
            json!({ "resourceId": "res-summary", "resourceName": "A summary" }),
        ),
        Envelope::default(),
    );

    let summary = tokio::time::timeout(Duration::from_secs(60), running)
        .await
        .expect("the program ends")
        .expect("the program ran")
        .expect("nothing failed");
    assert_eq!(summary, Some(as_id("res-summary")));

    // The paper was uploaded as it was given, under the name and the place
    // the program states.
    let uploads = test.content.calls();
    let [
        ContentCall::PutBinary {
            request: uploaded,
            bytes,
            representations,
        },
    ] = uploads.as_slice()
    else {
        panic!("one upload, and nothing else asked of the content: {uploads:?}");
    };
    assert_eq!(
        (bytes, uploaded.format.as_str()),
        (&paper, "application/pdf")
    );
    assert!(representations.is_empty(), "the paper is its only file");
    assert_eq!(
        uploaded.storage_uri,
        "file://papers/attention-is-all-you-need.pdf"
    );
    // It asked for concepts to be linked in that paper, gathered around it,
    // and asked for a summary of what it gathered.
    let asked: Vec<String> = test
        .transport
        .request_log()
        .into_iter()
        .map(|entry| entry.channel)
        .collect();
    assert_eq!(
        asked,
        ["job:create", "gather:resource-requested", "job:create"]
    );
    let jobs = requests(&test.transport, "job:create");
    assert_eq!(
        jobs[0].payload["job"],
        json!({
            "jobType": "mark", "resourceId": "test-content-1",
            "params": { "motivation": "linking", "entityTypes": ["Concept"] },
        })
    );
    assert_eq!(jobs[1].payload["job"]["jobType"], "yield");
    let params = &jobs[1].payload["job"]["params"];
    assert_eq!(params["title"], "Attention Is All You Need: a summary");
    assert_eq!(params["task"], "summary");
    assert_eq!(
        params["storageUri"],
        "file://generated/attention-summary.md"
    );
    assert_eq!(params["context"], gathered);
}

#[tokio::test(start_paused = true)]
async fn the_conversation_records_what_the_model_is_given_between_its_two_turns() {
    let test = create_test_client(TestClientOptions {
        transport: Some(FaultyTransport::answering(
            BRIDGED_CHANNELS,
            vec![FaultAction::DropReply],
            |_, _| Ok(None),
        )),
        ..TestClientOptions::new(ClientTiming::default())
    });
    let program = test.client.clone();
    let running = tokio::spawn(async move {
        a_conversation(
            &program,
            (as_id("c-1"), as_id("t-1"), as_id("run-1"), as_id("t-2")),
            (
                byte_source_of("Where does it begin?"),
                byte_source_of("In the hills."),
            ),
        )
        .await
    });
    settle().await;

    // The answer is not sent until the record has the run it is of.
    assert_eq!(test.content.calls().len(), 2);
    let started = requests(&test.transport, "conversation:start-run");
    assert_eq!(
        Value::Object(started[0].payload.clone()),
        json!({
            "conversationId": "c-1", "runId": "run-1", "answersTurnId": "t-1",
            "shownFromTurnId": "t-1", "givenResourceIds": ["test-content-2"],
            "instrument": [{ "name": "gemma3:27b" }],
        })
    );
    answer(&test.transport, "conversation:start-run", 0, json!({}));
    running
        .await
        .expect("the program ran to its end")
        .expect("each step was recorded");

    let calls = test.content.calls();
    let [
        ContentCall::PutMessage { turn_id: asked, .. },
        ContentCall::PutGivenText { .. },
        ContentCall::PutMessage {
            turn_id: answered,
            request,
            ..
        },
    ] = &calls[..]
    else {
        panic!("a question, its instructions and its answer were put: {calls:?}")
    };
    assert_eq!((asked.as_str(), answered.as_str()), ("t-1", "t-2"));
    assert_eq!(request.prior_turn_id.as_deref(), Some("t-1"));
    assert_eq!(request.run_id.as_deref(), Some("run-1"));
}

#[tokio::test(start_paused = true)]
async fn the_daemon_is_given_each_completion_until_the_client_closes() {
    let test = create_test_client(TestClientOptions::new(ClientTiming::default()));
    let (client, daemon) = (test.client.clone(), test.client.clone());
    let seen: Arc<Mutex<Vec<String>>> = Arc::default();
    let recording = seen.clone();
    let running = tokio::spawn(async move {
        a_daemon(&daemon, |job| {
            recording
                .lock()
                .expect("seen")
                .push(job.metadata.id.to_string());
        })
        .await;
    });
    settle().await;

    let waiting = object(json!({ "jobId": "job-3", "job": asked_for("job-3", "mark") }));
    let made = json!({ "annotations": 3 });
    for announced in [
        completion("job-1", "mark", made.clone()),
        waiting,
        completion("job-2", "mark", made),
        // A job the queue let go of.
        object(json!({ "jobId": "job-1" })),
    ] {
        client
            .bus()
            .emit("job:announce", announced, Envelope::default());
    }
    settle().await;
    assert_eq!(*seen.lock().expect("seen"), ["job-1", "job-2"]);

    client.close().await;
    tokio::time::timeout(Duration::from_secs(60), running)
        .await
        .expect("the daemon ends when its client closes")
        .expect("the daemon ran");
}

#[tokio::test(start_paused = true)]
async fn the_worker_builds_an_annotation_of_each_quote_the_text_has_and_its_job_commits_them() {
    // The first case of the table the builders are held by: its text, and
    // the highlight built of the words it marks.
    let table = xynolog_protocol_data::annotations_builder_cases(&protocol::root())
        .expect("the table reads as its type");
    let AnnotationsBuilderCasesCasesItem::TextBuilt(case) = &table.cases[0] else {
        panic!("the table's first case is a text's annotation, built");
    };
    let text = case.text.as_str();

    // A queue that holds one job on the case's resource, and a record that
    // acknowledges what is committed.
    let pending = Arc::new(Mutex::new(Some(json!({
        "status": "running",
        "metadata": {
            "id": "job-1", "type": "mark", "userId": "did:web:kb.example:users:u",
            "created": "2026-01-01T00:00:00.000Z", "revision": 2, "retryCount": 0,
            "maxRetries": 1,
        },
        "params": { "resourceId": case.resource_id, "motivation": "highlighting" },
        "attempt": 1,
        "holder": "did:web:kb.example:agents:worker",
        "startedAt": "2026-01-01T00:00:01.000Z",
        "progress": {},
        "heardAt": "2026-01-01T00:00:01.000Z",
    }))));
    let (queue, emptied) = (pending.clone(), pending);
    // The worker's stream names what it claims and commits by.
    let named: Vec<&str> = JOB_CLAIM_CHANNELS
        .into_iter()
        .chain(JOB_COMMIT_CHANNELS)
        .collect();
    let transport =
        FaultyTransport::answering(&named, vec![], move |operation, payload| match operation {
            "job:register-workers" => Ok(Some(json!({ "held": [] }))),
            "job:claim" => {
                let job = queue.lock().expect("the queue").take();
                Ok(job.map(|job| json!({ "job": job })))
            }
            "job:settle" => {
                let ended = completion("job-1", "mark", json!({ "annotations": 2 }));
                Ok(Some(json!({ "accepted": true, "job": ended["job"] })))
            }
            "mark:commit" => {
                let ids: Vec<Value> = payload["annotations"]
                    .as_array()
                    .expect("annotations")
                    .iter()
                    .map(|committed| committed["id"].clone())
                    .collect();
                Ok(Some(
                    json!({ "persisted": ids.len(), "annotationIds": ids }),
                ))
            }
            other => Err(format!("{other} is not answered here")),
        });
    transport.refuse_when(move |operation, _| {
        (operation == "job:claim" && emptied.lock().expect("the queue").is_none())
            .then(|| json!({ "message": "No pending job matches", "code": "none-pending" }))
    });
    let test = create_test_client(TestClientOptions {
        transport: Some(transport.clone()),
        ..TestClientOptions::new(ClientTiming::default())
    });
    let highlighting = serde_json::from_value(
        json!({ "jobType": "mark", "params": { "motivation": "highlighting" } }),
    )
    .expect("a filter");
    let worker = Worker::new(vec![highlighting], None, None);
    let claims = test.client.job.claim(&worker, None);
    let Some(Ok(HeldJob::Mark(job))) = claims.next().await else {
        panic!("the worker holds the mark job");
    };

    // The model quoted the case's words as the text has them, two more
    // without their capitals, and words that are not in the text.
    let quoted = [
        QuotedText::new(case.span["exact"].as_str().expect("what the case marks")),
        QuotedText::new("FIRST ALGORITHM"),
        QuotedText::new("Charles Babbage"),
    ];
    a_held_jobs_work(job, text, &quoted)
        .await
        .expect("the job is done");

    let said: Vec<Frame> = transport
        .emitted()
        .into_iter()
        .filter(|frame| ["mark:commit", "job:settle"].contains(&frame.bus_frame.channel.as_str()))
        .collect();
    let channels: Vec<&str> = said
        .iter()
        .map(|frame| frame.bus_frame.channel.as_str())
        .collect();
    assert_eq!(channels, ["mark:commit", "job:settle"]);
    // Each says what it was done with.
    for frame in &said {
        assert_eq!(
            frame.bus_frame.payload["instrument"],
            json!([{ "name": "gemma3:4b", "provider": "ollama" }]),
            "{}",
            frame.bus_frame.channel
        );
    }

    let commit = &said[0].bus_frame.payload;
    assert_eq!(
        (&commit["resourceId"], &commit["jobId"]),
        (&json!(case.resource_id), &json!("job-1"))
    );
    let committed = commit["annotations"].as_array().expect("annotations");
    assert_eq!(committed.len(), 2, "one for each quote the text has");
    // The first is the table's annotation of that span: its id and its
    // position. Its quote has the text's own words, and what the text has
    // after them, which is the rest of it.
    let exact = case.span["exact"].as_str().expect("exact");
    assert_eq!(committed[0]["id"], case.annotation["id"]);
    assert_eq!(
        committed[0]["target"]["selector"],
        json!([
            case.annotation["target"]["selector"][0],
            {
                "type": "TextQuoteSelector", "exact": exact,
                "suffix": text.strip_prefix(exact).expect("the text begins with them"),
            },
        ])
    );
    // The second quotes the text's own words, not the model's.
    assert_eq!(
        committed[1]["target"]["selector"][1]["exact"],
        "first algorithm"
    );
    assert_eq!(said[1].bus_frame.payload["result"], json!({ "found": 3 }));
}

/// Scripted sessions that keep each session's client, for a test that
/// speaks on it.
struct Keeping {
    sessions: ScriptedSessions,
    clients: Arc<Mutex<Vec<Arc<XynologClient>>>>,
}

impl SessionFactory for Keeping {
    fn session(
        &self,
        options: SessionFactoryOptions,
    ) -> Result<XynologSession, xynolog::errors::SessionError> {
        let session = self.sessions.session(options)?;
        self.clients
            .lock()
            .expect("clients")
            .push(session.client().clone());
        Ok(session)
    }

    fn revoke(&self, stored: StoredSession) -> BoxFuture<'static, ()> {
        self.sessions.revoke(stored)
    }
}

#[tokio::test(start_paused = true)]
async fn the_application_renders_the_annotation_being_composed_in_the_active_knowledge_base() {
    let storage = Arc::new(SharedStorage::new());
    let endpoint = HttpEndpoint::new("localhost", 4000, HttpEndpointProtocol::Http);
    save_knowledge_bases(
        storage.as_ref(),
        &[KnowledgeBase {
            id: "kb".to_owned(),
            label: "A knowledge base".to_owned(),
            did: as_id("did:web:example.org"),
            endpoint: KbEndpoint::HttpEndpoint(endpoint),
            last_read: None,
        }],
    )
    .expect("stored");
    let clients: Arc<Mutex<Vec<Arc<XynologClient>>>> = Arc::default();
    let factory = Keeping {
        sessions: ScriptedSessions::answering(
            |_, operation, payload| a_knowledge_base(operation, payload),
            None,
            ClientTiming::default(),
            TransportTiming::default(),
        ),
        clients: clients.clone(),
    };
    let (rendered, mut renders) = mpsc::unbounded_channel();
    let running = tokio::spawn(an_application(
        storage,
        Arc::new(factory),
        as_id("res-1"),
        move |pending| {
            let _ = rendered.send(pending.map(|pending| pending.motivation));
        },
    ));
    settle().await;

    let client = clients.lock().expect("clients")[0].clone();
    client
        .mark
        .request(
            &as_id("res-1"),
            serde_json::from_value(json!({ "type": "TextQuoteSelector", "exact": "hello" }))
                .expect("a selector"),
            Motivation::Highlighting,
        )
        .expect("a request is written");

    let shown = tokio::time::timeout(Duration::from_secs(60), renders.recv())
        .await
        .expect("it is rendered");
    assert_eq!(shown, Some(Some(Motivation::Highlighting)));
    running.abort();
}

#[test]
fn the_ids_example_makes_an_id_and_refuses_what_is_not_one() {
    assert_eq!(
        ids().expect("the text is an id"),
        "5bcd259ab1464cf68a556bbad21f513f"
    );
}

#[tokio::test(start_paused = true)]
async fn the_testing_example_passes() {
    a_test().await.expect("the scripted answer is given");
}

// ── The README shows these, and nothing else ────────────────────────────

#[test]
fn every_rust_block_of_the_readme_is_an_example_that_ran_here() {
    assert_readme_shows(include_str!("../README.md"), &[include_str!("readme.rs")])
        .unwrap_or_else(|odd| panic!("{odd}"));
}
