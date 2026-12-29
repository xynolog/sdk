//! What a consumer's tests are built on (`xynolog::testing`): a real client
//! and a real session over doubles, and a factory of scripted sessions for a
//! registry. A double answers what a test told it to and refuses the rest by
//! name. It never answers with a value of its own making.

mod protocol;

use base64::Engine;
use base64::engine::general_purpose::URL_SAFE_NO_PAD;
use futures_core::Stream;
use serde_json::{Value, json};
use std::pin::Pin;
use std::sync::{Arc, Mutex};
use std::task::{Context, Poll, Waker};
use std::time::Duration;
use xynolog::bus::{self, operation};
use xynolog::channels::BRIDGED_CHANNELS;
use xynolog::client::{ClientOptions, ClientTiming};
use xynolog::errors::{
    SessionError, SessionErrorCode, SessionSaid, TransportError, TransportErrorCode, XynologError,
};
use xynolog::event_bus::EventBus;
use xynolog::prelude::*;
use xynolog::service_texts::{
    archivist_messages_http_representation_text_not_derived,
    archivist_messages_http_representation_text_of_other_content,
    archivist_messages_http_representation_text_replaced,
};
use xynolog::session::{SessionFactory, SessionFactoryOptions, SessionSignals, store_session};
use xynolog::state_unit::StateUnit;
use xynolog::storage::InMemorySessionStorage;
use xynolog::testing::as_id;
use xynolog::testing::{
    ContentCall, FaultyTransport, InMemoryContent, ScriptedSessions, StubGateway,
    TestClientOptions, TestSessionOptions, create_test_client, create_test_session,
};
use xynolog::timing::{ERRORS_KEPT_FOR_FIRST_READER_COUNT, TransportTiming};
use xynolog::transport::{ContentTransport, Events, Failures, Frame, GatewayOperations, Transport};
use xynolog::types::ConnectionState;
use xynolog::types::{AccessToken, Binary, ResourceRepresentation, StoredSession};
use xynolog::types::{
    AddedRepresentationRole, AnchoredTextAnswer, BusFrame, ByteSource, Conversation,
    ConversationRunDetail, FrameRefusal, FrameRefusalReason, GivenTextKind, HttpEndpoint,
    HttpEndpointProtocol, Instrument, KbEndpoint, KbTarget, KnowledgeBase, MediaUrl,
    PutAnchoredTextRequest, PutBinaryRequest, PutGivenTextRequest, PutMessageRequest,
    PutRepresentationRequest, Representation, RepresentationRel, ResourceId, UploadProgress,
    UploadProgressFinished, UploadProgressProgress, UploadProgressStarted, UserResponse,
    byte_source_of,
};

fn message(error: XynologError) -> String {
    match error {
        XynologError::Bus(error) => error.message,
        XynologError::Transport(error) => error.message,
        XynologError::Job(error) => error.message,
        XynologError::Session(error) => error.message,
        XynologError::UnknownKb(error) => error.to_string(),
    }
}

// ── A client ────────────────────────────────────────────────────────────

#[tokio::test(start_paused = true)]
async fn a_test_client_given_nothing_refuses_every_request_by_name() {
    let test = create_test_client(TestClientOptions::new(ClientTiming::default()));

    let refused = test
        .client
        .browse
        .kb()
        .await
        .expect_err("nothing was scripted");
    assert!(
        message(refused).contains("No response scripted for bus operation \"browse:kb-requested\""),
    );
    // It was asked: the transport that came back is the client's.
    assert_eq!(test.transport.request_log().len(), 1);
    // A client over a transport with no gateway has neither namespace.
    assert!(test.client.auth.is_none() && test.client.system.is_none());
    // And nothing was stored for it to read.
    let unread = test
        .client
        .browse
        .resource_content(&as_id("res-1"))
        .await
        .expect_err("nothing was stored");
    assert!(message(unread).contains("res-1"));
}

#[tokio::test]
async fn a_stub_gateway_gives_the_address_it_was_told_and_records_which_file_each_call_is_for() {
    let gateway = StubGateway::new();
    let refused = gateway
        .get_media_url(&as_id("res-1"), "9f86")
        .await
        .expect_err("nothing was scripted");
    assert_eq!(refused.message, "StubGateway: not scripted: get_media_url");

    let address = MediaUrl {
        url: "https://kb.example/api/resources/res-1?checksum=d081&token=t".to_owned(),
        expires_in_seconds: 90,
    };
    gateway.media_url(address.clone());
    assert_eq!(
        gateway.get_media_url(&as_id("res-1"), "d081").await,
        Ok(address)
    );
    assert_eq!(
        gateway.calls(),
        ["get_media_url res-1 9f86", "get_media_url res-1 d081"]
    );
}

#[tokio::test(start_paused = true)]
async fn a_test_client_is_built_over_what_the_test_gives_it() {
    let transport = FaultyTransport::new(BRIDGED_CHANNELS, vec![]);
    transport.queue_reply(
        "browse:kb-requested",
        [Some(
            json!({ "name": "A knowledge base", "domain": "example.org" }),
        )],
    );
    let gateway = StubGateway::new();
    let content = InMemoryContent::new();
    let timing = ClientTiming {
        bus_request_timeout: Duration::from_secs(3),
        ..ClientTiming::default()
    };

    let test = create_test_client(TestClientOptions {
        transport: Some(transport.clone()),
        content: Some(content.clone()),
        gateway: Some(Arc::new(gateway.clone())),
        client: ClientOptions {
            timing,
            cache_persistence: None,
        },
    });

    let description = test.client.browse.kb().await.expect("it was scripted");
    assert_eq!(description.name, "A knowledge base");
    assert_eq!(transport.request_log().len(), 1);

    // The content is the one given: what the test stored in it is read.
    content.seed(
        &as_id("res-1"),
        ResourceRepresentation {
            data: Binary(bytes::Bytes::from_static(b"hello")),
            content_type: "text/plain".to_owned(),
        },
    );
    assert_eq!(
        test.client
            .browse
            .resource_content(&as_id("res-1"))
            .await
            .expect("it was stored"),
        "hello"
    );

    // The gateway is the one given, and it too answers only what it was told.
    let auth = test.client.auth.as_ref().expect("a gateway was given");
    let refused = auth.me().await.expect_err("nothing was scripted");
    assert!(message(refused).contains("not scripted: get_current_user"));
    assert_eq!(gateway.calls(), ["get_current_user"]);

    // The deadline is the one given: a request nobody answers is given up
    // on after three seconds, not the client's thirty.
    let silent = FaultyTransport::answering(
        BRIDGED_CHANNELS,
        vec![xynolog::testing::FaultAction::DropReply],
        |_, _| Ok(None),
    );
    let impatient = create_test_client(TestClientOptions {
        transport: Some(silent),
        client: ClientOptions {
            timing,
            cache_persistence: None,
        },
        ..TestClientOptions::new(ClientTiming::default())
    });
    let started = tokio::time::Instant::now();
    impatient.client.browse.kb().await.expect_err("no answer");
    assert_eq!(started.elapsed(), Duration::from_secs(3));
}

// ── A session ───────────────────────────────────────────────────────────

#[tokio::test(start_paused = true)]
async fn a_test_session_is_ready_at_once_and_signed_in_as_nobody() {
    let test = create_test_session(TestSessionOptions::new(
        ClientTiming::default(),
        TransportTiming::default(),
    ));

    tokio::time::timeout(Duration::from_millis(1), test.session.ready())
        .await
        .expect("it is ready at once");
    assert_eq!(*test.session.token().borrow(), None);
    assert_eq!(*test.session.user().borrow(), None);
    assert_eq!(
        *test.session.kb(),
        xynolog::option_defaults::testing_create_test_session_kb()
    );
    // Its client is the one that came back, over the transport that did.
    assert!(Arc::ptr_eq(test.session.client(), &test.client));
    test.client
        .browse
        .kb()
        .await
        .expect_err("nothing was scripted");
    assert_eq!(test.transport.request_log().len(), 1);
}

#[tokio::test(start_paused = true)]
async fn a_test_session_holds_the_token_its_storage_held_and_then_the_one_the_test_sends() {
    let kb = KbTarget::http(
        "mine",
        "Mine",
        "example.org",
        443,
        HttpEndpointProtocol::Https,
    );
    let storage = Arc::new(InMemorySessionStorage::new());
    let stored = token();
    store_session(
        storage.as_ref(),
        "mine",
        &StoredSession {
            access: AccessToken(stored.clone()),
            refresh: "r".to_owned(),
            client_id: "xynolog-cli".to_owned(),
            token_endpoint: "https://issuer.test/token".to_owned(),
            revocation_endpoint: None,
            person_key: None,
        },
    )
    .expect("stored");

    let test = create_test_session(TestSessionOptions {
        kb: Some(kb.clone()),
        storage: Some(storage.clone()),
        ..TestSessionOptions::new(ClientTiming::default(), TransportTiming::default())
    });
    test.session.ready().await;

    assert_eq!(*test.session.kb(), kb);
    assert!(Arc::ptr_eq(&test.storage, &storage));
    assert_eq!(*test.session.token().borrow(), Some(stored));
    // Nobody is asked who it is: no gateway was scripted to say.
    assert_eq!(*test.session.user().borrow(), None);

    test.token.send_replace(Some("another".to_owned()));
    assert_eq!(test.session.token().borrow().as_deref(), Some("another"));

    // The session only uses the client: the test, which built both, closes
    // the client and then ends the session.
    test.client.close().await;
    test.session.dispose();
    assert_eq!(*test.transport.state().borrow(), ConnectionState::Closed);
}

// ── Scripted sessions ───────────────────────────────────────────────────

fn alice() -> UserResponse {
    serde_json::from_value(json!({
        "did": "did:web:example.org:users:alice", "email": "alice@example.org",
        "name": "Alice", "image": null, "domain": "example.org",
    }))
    .expect("a user")
}

fn kb(id: &str) -> KnowledgeBase {
    let endpoint = HttpEndpoint::new("localhost", 4000, HttpEndpointProtocol::Http);
    KnowledgeBase {
        id: id.to_owned(),
        label: id.to_owned(),
        did: as_id(&format!("did:web:example.org:{id}")),
        endpoint: KbEndpoint::HttpEndpoint(endpoint),
        last_read: None,
    }
}

/// A token that is good for an hour.
fn token() -> String {
    let exp = std::time::SystemTime::now()
        .duration_since(std::time::UNIX_EPOCH)
        .expect("after 1970")
        .as_secs()
        + 3600;
    format!(
        "{}.{}.sig",
        URL_SAFE_NO_PAD.encode(r#"{"alg":"none"}"#),
        URL_SAFE_NO_PAD.encode(json!({ "exp": exp }).to_string())
    )
}

struct Asked {
    storage: Arc<InMemorySessionStorage>,
    signals: Arc<SessionSignals>,
}

impl Asked {
    fn new() -> Asked {
        Asked {
            storage: Arc::new(InMemorySessionStorage::new()),
            signals: Arc::new(SessionSignals::new()),
        }
    }

    /// What a registry asks a factory with.
    fn of(&self, kb_id: &str) -> SessionFactoryOptions {
        SessionFactoryOptions {
            kb: kb(kb_id),
            storage: self.storage.clone(),
            signals: self.signals.clone(),
        }
    }

    fn signed_in(&self, kb_id: &str) {
        store_session(
            self.storage.as_ref(),
            kb_id,
            &StoredSession {
                access: AccessToken(token()),
                refresh: "r".to_owned(),
                client_id: "xynolog-browser".to_owned(),
                token_endpoint: "https://issuer.test/token".to_owned(),
                revocation_endpoint: None,
                person_key: None,
            },
        )
        .expect("stored");
    }
}

/// What a session has said of its own on its errors so far, in order. A
/// stream that missed any of it fails the test.
fn said_so_far(errors: &mut Events<SessionSaid>) -> Vec<SessionError> {
    let mut said = Vec::new();
    while let Poll::Ready(Some(item)) =
        Pin::new(&mut *errors).poll_next(&mut Context::from_waker(Waker::noop()))
    {
        match item {
            Ok(SessionSaid::Session(error)) => said.push(error),
            Ok(SessionSaid::Transport(_)) => {}
            Err(missed) => panic!("the session's errors stream missed some: {missed}"),
        }
    }
    said
}

#[tokio::test(start_paused = true)]
async fn scripted_sessions_answer_what_each_knowledge_base_was_told_to_and_refuse_the_rest_by_name()
{
    let sessions = ScriptedSessions::answering(
        |kb_id, operation, _| match (kb_id, operation) {
            ("kb-a", "browse:kb-requested") => {
                Ok(Some(json!({ "name": "A", "domain": "a.example" })))
            }
            _ => Err(format!("{kb_id} does not answer {operation}")),
        },
        None,
        ClientTiming::default(),
        TransportTiming::default(),
    );
    let asked = Asked::new();
    let of_a = sessions.session(asked.of("kb-a")).expect("a session");
    let of_b = sessions.session(asked.of("kb-b")).expect("a session");
    of_a.ready().await;
    of_b.ready().await;

    assert_eq!(of_a.client().browse.kb().await.expect("scripted").name, "A");
    let refused = of_b.client().browse.kb().await.expect_err("not scripted");
    assert!(message(refused).contains("kb-b does not answer browse:kb-requested"));

    // Each session has a transport of its own, kept by knowledge base.
    assert_eq!(sessions.transports("kb-a").len(), 1);
    assert_eq!(sessions.transports("kb-b").len(), 1);
    assert_eq!(sessions.transports("kb-a")[0].request_log().len(), 1);
    assert_eq!(sessions.transports("kb-c").len(), 0);

    // One built with nothing to answer refuses everything, naming both.
    let silent = ScriptedSessions::new(None, ClientTiming::default(), TransportTiming::default());
    let of_c = silent.session(asked.of("kb-c")).expect("a session");
    let refused = of_c.client().browse.kb().await.expect_err("not scripted");
    assert!(
        message(refused).contains(
            "No response scripted for \"browse:kb-requested\" of knowledge base \"kb-c\""
        ),
    );

    // And a refusal a knowledge base was told to give is the one given.
    sessions.refuse_when(|kb_id, operation, _| {
        (kb_id == "kb-a" && operation == "browse:kb-requested")
            .then(|| json!({ "message": "it will not say" }))
    });
    let refused = of_a.client().browse.kb().await.expect_err("refused");
    assert!(message(refused).contains("it will not say"));
}

#[tokio::test(start_paused = true)]
async fn scripted_sessions_say_who_a_token_is_only_when_told_and_after_as_long_as_told() {
    let sessions = ScriptedSessions::new(None, ClientTiming::default(), TransportTiming::default());
    let asked = Asked::new();
    asked.signed_in("kb-a");

    // Nobody said who: the session is ready, knows nobody, and says why,
    // kept for the first reader of its errors.
    let unnamed = sessions.session(asked.of("kb-a")).expect("a session");
    unnamed.ready().await;
    assert_eq!(*unnamed.user().borrow(), None);
    let said = said_so_far(&mut unnamed.errors());
    assert_eq!(said.len(), 1, "{said:?}");
    assert!(
        said[0]
            .message
            .contains("ScriptedSessions: not scripted: who a token of \"kb-a\" is"),
        "{said:?}"
    );

    sessions.says_who(alice());
    sessions.answers_after(Duration::from_secs(2));
    let started = tokio::time::Instant::now();
    let named = sessions.session(asked.of("kb-a")).expect("a session");
    named.ready().await;
    assert_eq!(started.elapsed(), Duration::from_secs(2));
    assert_eq!(*named.user().borrow(), Some(alice()));
}

#[tokio::test(start_paused = true)]
async fn scripted_sessions_renew_as_told_in_order_and_refuse_a_renewal_nobody_scripted() {
    let sessions = ScriptedSessions::new(None, ClientTiming::default(), TransportTiming::default());
    sessions.says_who(alice());
    let asked = Asked::new();
    asked.signed_in("kb-a");
    let session = sessions.session(asked.of("kb-a")).expect("a session");
    let mut errors = session.errors();
    session.ready().await;
    sessions.queue_renewals([Ok(Some("renewed".to_owned()))]);

    let held = session.token().borrow().clone();
    assert_eq!(
        session.refresh(held.as_deref()).await.as_deref(),
        Some("renewed")
    );
    assert_eq!(sessions.renewed(), 1);
    assert!(asked.signals.session_ended().borrow().is_none());

    // A renewal nobody scripted is a renewal that failed, and says so: the
    // session holds no token, as when its issuer cannot be reached.
    let held = session.token().borrow().clone();
    assert_eq!(session.refresh(held.as_deref()).await, None);
    assert_eq!(sessions.renewed(), 2);
    let said = said_so_far(&mut errors);
    assert!(
        said.iter().any(|error| error
            .message
            .contains("ScriptedSessions: not scripted: a renewal of \"kb-a\"")),
        "{said:?}"
    );
    // Nobody refused it, so the session is not over.
    assert!(asked.signals.session_ended().borrow().is_none());
}

#[tokio::test(start_paused = true)]
async fn scripted_sessions_can_refuse_to_build_and_keep_what_was_revoked() {
    let sessions = ScriptedSessions::new(None, ClientTiming::default(), TransportTiming::default());
    let asked = Asked::new();

    sessions.refuse_to_build(Some("this knowledge base cannot be reached"));
    let refused = sessions
        .session(asked.of("kb-a"))
        .err()
        .expect("it refuses");
    assert_eq!(refused.code, SessionErrorCode::ConstructFailed);
    assert_eq!(refused.message, "this knowledge base cannot be reached");
    assert_eq!(refused.kb_id.as_deref(), Some("kb-a"));
    assert!(sessions.transports("kb-a").is_empty());

    sessions.refuse_to_build(None);
    sessions.session(asked.of("kb-a")).expect("a session");
    assert_eq!(sessions.transports("kb-a").len(), 1);

    let stored = StoredSession {
        access: AccessToken("a".to_owned()),
        refresh: "r".to_owned(),
        client_id: "xynolog-browser".to_owned(),
        token_endpoint: "https://issuer.test/token".to_owned(),
        revocation_endpoint: Some("https://issuer.test/revoke".to_owned()),
        person_key: None,
    };
    sessions.revoke(stored.clone()).await;
    assert_eq!(sessions.revoked(), [stored]);
}

// ── A reply that names what it answers for ──────────────────────────────

/// Three replies carry an id beside their response: the one their request
/// stated, as a gateway's do. So a test queues the response, and the reply is
/// whole.
#[tokio::test(start_paused = true)]
async fn a_reply_that_names_what_it_answers_for_names_what_its_request_named() {
    let test = create_test_client(TestClientOptions::new(ClientTiming::default()));
    let gathered = json!({
        "focus": { "kind": "resource", "resource": {
            "@context": "https://schema.org", "@id": "res-1",
            "name": "A resource", "representations": []
        } },
        "graph": { "nodes": [], "edges": [] },
        "metadata": {}
    });

    // A client's own call is answered by what the test queued, with nothing
    // delivered by hand.
    test.transport
        .queue_reply("gather:resource-requested", [Some(gathered.clone())]);
    let context = test
        .client
        .gather
        .resource(&as_id("res-1"), None)
        .await
        .expect("the queued reply answers it");
    assert_eq!(
        context,
        serde_json::from_value(gathered).expect("a gathered context")
    );

    let within = Duration::from_secs(5);
    let object = |value: Value| value.as_object().cloned().expect("an object");
    for (request, named, asked) in [
        (
            "gather:resource-requested",
            "resourceId",
            json!({ "resourceId": "res-1", "options": {} }),
        ),
        (
            "gather:requested",
            "annotationId",
            json!({ "annotationId": "ann-1", "resourceId": "res-1" }),
        ),
        (
            "match:search-requested",
            "referenceId",
            json!({ "resourceId": "res-1", "referenceId": "ann-1", "context": {} }),
        ),
    ] {
        let op = operation(request).expect("a registry operation");
        let mut replies = test.client.bus().frames(op.result);
        test.transport
            .queue_reply(request, [Some(json!("scripted"))]);
        bus::request(&test.transport, op, object(asked.clone()), within)
            .await
            .expect("it was scripted");
        let reply = tokio::time::timeout(Duration::from_millis(1), replies.next())
            .await
            .expect("the reply reached the client's bus")
            .expect("the bus is open")
            .expect("no frame was missed")
            .expect("it is no refusal");
        assert_eq!(
            Value::Object(reply.bus_frame.payload),
            json!({ named: asked[named], "response": "scripted" }),
            "the reply to {request}"
        );
    }

    // A reply that names nothing is its response and no more.
    let read = operation("browse:resource-requested").expect("a registry operation");
    let mut replies = test.client.bus().frames(read.result);
    test.transport
        .queue_reply(read.request, [Some(json!("scripted"))]);
    bus::request(
        &test.transport,
        read,
        object(json!({ "resourceId": "res-1" })),
        within,
    )
    .await
    .expect("it was scripted");
    let reply = tokio::time::timeout(Duration::from_millis(1), replies.next())
        .await
        .expect("the reply reached the client's bus")
        .expect("the bus is open")
        .expect("no frame was missed")
        .expect("it is no refusal");
    assert_eq!(
        Value::Object(reply.bus_frame.payload),
        json!({ "response": "scripted" })
    );

    // A request that does not state what its reply names cannot be answered,
    // and that is said.
    let gather = operation("gather:resource-requested").expect("a registry operation");
    test.transport
        .queue_reply(gather.request, [Some(json!("scripted"))]);
    let unanswerable = bus::request(
        &test.transport,
        gather,
        object(json!({ "options": {} })),
        within,
    )
    .await
    .expect_err("the request states no resourceId");
    assert!(
        message(unanswerable.into())
            .contains("the reply to gather:resource-requested names \"resourceId\""),
    );
}

/// An upload to the content double is kept under an id of the double's
/// making, and reports its size, that all of it was sent, and the resource
/// made.
#[tokio::test]
async fn an_upload_to_the_content_double_reports_its_size_its_bytes_and_the_resource_made() {
    use tokio_stream::StreamExt;

    let content = InMemoryContent::new();
    let mut upload = content.put_binary(PutBinaryRequest::new(
        "Notes",
        byte_source_of(bytes::Bytes::from_static(b"some notes")),
        "text/plain",
        "file://notes.txt",
    ));
    let mut reports = Vec::new();
    while let Some(report) = upload.next().await {
        reports.push(report);
    }
    let created = upload.await.expect("it was stored");

    assert_eq!(created.resource_id, "test-content-1");
    assert_eq!(reports, reports_of(10, &created.resource_id));
}

/// A message put to a turn twice is one resource, and so is a text a model is
/// given; another turn's is another. Each is read as any resource is.
#[tokio::test]
async fn a_turns_message_and_a_given_text_are_each_one_resource_however_often_they_are_sent() {
    let client = create_test_client(TestClientOptions::new(ClientTiming::default())).client;
    let conversation = "c-1".parse().expect("a conversation's id");
    let message = || {
        PutMessageRequest::new(
            "Asked",
            byte_source_of("Where does it begin?"),
            "text/plain",
        )
    };
    let mut asked = Vec::new();
    for turn in ["t-1", "t-1", "t-2"] {
        let turn = turn.parse().expect("a turn's id");
        let made = client.yield_.message(&conversation, &turn, message()).await;
        asked.push(made.expect("it was stored").resource_id);
    }
    assert_eq!(
        asked,
        ["test-content-1", "test-content-1", "test-content-2"]
    );

    let mut given = Vec::new();
    for (made_as, text) in [
        (GivenTextKind::Instructions, "Answer in one sentence."),
        (GivenTextKind::Instructions, "Answer in one sentence."),
        (GivenTextKind::ToolDefinitions, "[]"),
    ] {
        let file = byte_source_of(text);
        let kept = client
            .yield_
            .given_text(PutGivenTextRequest { made_as, file })
            .await;
        given.push(kept.expect("it was stored").resource_id);
    }
    assert_eq!(
        given,
        ["test-content-3", "test-content-3", "test-content-4"]
    );

    for (resource_id, text, content_type) in [
        (&asked[0], "Where does it begin?", "text/plain"),
        (&given[0], "Answer in one sentence.", "text/plain"),
        (&given[2], "[]", "application/json"),
    ] {
        let read = client
            .browse
            .resource_representation(resource_id, None)
            .await
            .expect("it is a resource");
        assert_eq!(
            (&read.data.0[..], read.content_type.as_str()),
            (text.as_bytes(), content_type)
        );
    }
}

/// A conversation and a run are read as the test seeded them, over no bus,
/// and one nobody seeded is refused by name.
#[tokio::test(start_paused = true)]
async fn a_conversation_and_a_run_are_read_as_the_test_seeded_them() {
    let test = create_test_client(TestClientOptions::new(ClientTiming::default()));
    let conversation_id = "c-1".parse().expect("a conversation's id");
    let run_id = "run-1".parse().expect("a run's id");
    let browse = &test.client.browse;

    let unread = browse.conversation(&conversation_id).fresh().await;
    assert!(
        unread
            .expect_err("nothing was seeded")
            .to_string()
            .contains("conversation stored for c-1")
    );
    let unread = browse
        .conversation_run(&conversation_id, &run_id)
        .fresh()
        .await;
    assert!(
        unread
            .expect_err("nothing was seeded")
            .to_string()
            .contains("run stored for c-1/run-1")
    );

    let conversation: Conversation = serde_json::from_value(json!({
        "conversationId": "c-1", "title": "Asked", "turns": [], "runs": [],
    }))
    .expect("a conversation");
    let run: ConversationRunDetail = serde_json::from_value(json!({
        "conversationId": "c-1",
        "run": {
            "runId": "run-1", "answersTurnId": "t-1", "given": [], "shownFromTurnId": "t-1",
            "by": { "@type": "Person", "@id": "did:web:example.org:users:ada" },
            "started": "2026-01-01T00:00:00.000Z", "state": "open",
        },
        "steps": [],
    }))
    .expect("a run");
    test.content.seed_conversation(conversation.clone());
    test.content.seed_conversation_run(run.clone());
    let read = browse.conversation(&conversation_id).fresh().await;
    assert_eq!(read.expect("it was seeded"), conversation);
    let read = browse
        .conversation_run(&conversation_id, &run_id)
        .fresh()
        .await;
    assert_eq!(read.expect("it was seeded"), run);
    assert!(test.transport.emitted().is_empty());
}

/// The SHA-256 of `test`, as a representation states it.
const CHECKSUM_OF_TEST: &str = "9f86d081884c7d659a2feaa0c55ad015a3bf4f1b2b0b822cd15d6c15b0f00a08";

/// A drawing whose bytes are `test`, made with a pen.
fn a_drawing() -> PutRepresentationRequest {
    PutRepresentationRequest {
        language: Some("es".to_owned()),
        instrument: Some(vec![Instrument::new("a pen")]),
        ..PutRepresentationRequest::new(
            byte_source_of("test"),
            "application/vnd.apple.drawing",
            AddedRepresentationRole::Source,
            "file://sketch.drawing",
        )
    }
}

/// What an upload reports of `size` bytes, of the resource `resource_id`.
fn reports_of(size: u64, resource_id: &ResourceId) -> [UploadProgress; 3] {
    [
        UploadProgress::Started(UploadProgressStarted {
            total_bytes: Some(size),
            ..UploadProgressStarted::new()
        }),
        UploadProgress::Progress(UploadProgressProgress {
            total_bytes: Some(size),
            ..UploadProgressProgress::new(size)
        }),
        UploadProgress::Finished(UploadProgressFinished::new(resource_id.clone())),
    ]
}

/// A resource's further files are kept beside its display and counted with
/// it, and each is read by its checksum; without one, the display is.
#[tokio::test]
async fn a_resource_uploaded_with_further_files_is_read_by_its_checksums() {
    use tokio_stream::StreamExt;

    let client = create_test_client(TestClientOptions::new(ClientTiming::default())).client;
    let mut upload = client.yield_.resource(PutBinaryRequest {
        representations: Some(vec![a_drawing()]),
        ..PutBinaryRequest::new(
            "Sketch",
            byte_source_of("picture"),
            "image/png",
            "file://sketch.png",
        )
    });
    let mut reports = Vec::new();
    while let Some(report) = upload.next().await {
        reports.push(report);
    }
    let resource_id = upload.await.expect("it was stored").resource_id;
    assert_eq!(reports, reports_of(11, &resource_id));

    let browse = &client.browse;
    for (checksum, bytes, content_type) in [
        (None, "picture", "image/png"),
        (
            Some(CHECKSUM_OF_TEST),
            "test",
            "application/vnd.apple.drawing",
        ),
    ] {
        let whole = browse
            .resource_representation(&resource_id, checksum)
            .await
            .expect("it is read whole");
        assert_eq!(whole.data.0, bytes);
        assert_eq!(whole.content_type, content_type);
        let mut streamed = browse
            .resource_representation_stream(&resource_id, checksum)
            .await
            .expect("it is read as a stream");
        assert_eq!(streamed.content_type, content_type);
        let first = streamed.stream.next().await.expect("its bytes");
        assert_eq!(first.expect("they are read"), bytes);
    }
    let unheld = browse
        .resource_representation(&resource_id, Some("9f86"))
        .await
        .expect_err("no file of it has that checksum");
    assert_eq!(unheld.status(), Some(404));
}

/// A file added to a resource reports its progress and that resource, gives
/// the representation the resource now holds, and leaves its display as it
/// was. A resource nobody stored takes none.
#[tokio::test]
async fn a_file_added_to_a_resource_reports_its_progress_then_gives_its_representation() {
    use tokio_stream::StreamExt;

    let test = create_test_client(TestClientOptions::new(ClientTiming::default()));
    let resource_id: ResourceId = as_id("res-1");
    test.content.seed(
        &resource_id,
        ResourceRepresentation {
            data: Binary("picture".into()),
            content_type: "image/png".to_owned(),
        },
    );

    let mut upload = test.client.yield_.representation(&resource_id, a_drawing());
    let mut reports = Vec::new();
    while let Some(report) = upload.next().await {
        reports.push(report);
    }
    let added = upload.await.expect("it was stored");

    assert_eq!(reports, reports_of(4, &resource_id));
    assert_eq!(
        added.representation,
        Representation {
            rel: Some(RepresentationRel::Source),
            storage_uri: Some("file://sketch.drawing".to_owned()),
            language: Some("es".to_owned()),
            instrument: Some(vec![Instrument::new("a pen")]),
            checksum: Some(CHECKSUM_OF_TEST.to_owned()),
            byte_size: Some(4),
            ..Representation::new("application/vnd.apple.drawing")
        }
    );
    let browse = &test.client.browse;
    for (checksum, bytes) in [(None, "picture"), (Some(CHECKSUM_OF_TEST), "test")] {
        let read = browse
            .resource_representation(&resource_id, checksum)
            .await
            .expect("it is read");
        assert_eq!(read.data.0, bytes);
    }

    let nowhere = test
        .client
        .yield_
        .representation(&as_id("res-2"), a_drawing())
        .await
        .expect_err("nobody stored it");
    assert_eq!(nowhere.status, Some(404));
}

/// A resource holds the same bytes once. A file added of bytes it holds
/// already, its display's or another's, stores nothing, and is answered with
/// the representation that holds them, whatever the upload stated.
#[tokio::test]
async fn a_file_of_bytes_a_resource_holds_is_answered_with_what_holds_them_and_not_stored() {
    let content = InMemoryContent::new();
    let seeded: ResourceId = as_id("res-1");
    content.seed(
        &seeded,
        ResourceRepresentation {
            data: Binary("test".into()),
            content_type: "image/png".to_owned(),
        },
    );
    let held = content
        .put_representation(&seeded, a_drawing())
        .await
        .expect("it holds them")
        .representation;
    // Nobody said where the display is stored, so nothing says it.
    assert_eq!(
        held,
        Representation {
            rel: Some(RepresentationRel::Display),
            checksum: Some(CHECKSUM_OF_TEST.to_owned()),
            byte_size: Some(4),
            ..Representation::new("image/png")
        }
    );
    let read = content
        .get_binary(&seeded, Some(CHECKSUM_OF_TEST))
        .await
        .expect("it is read");
    assert_eq!(read.content_type, "image/png");

    let again = |bytes: &'static str| {
        PutRepresentationRequest::new(
            byte_source_of(bytes),
            "text/plain",
            AddedRepresentationRole::Other,
            "file://again.txt",
        )
    };
    let made = content
        .put_binary(PutBinaryRequest {
            representations: Some(vec![a_drawing(), again("test")]),
            instrument: Some(vec![Instrument::new("a renderer")]),
            ..PutBinaryRequest::new(
                "Sketch",
                byte_source_of("picture"),
                "image/png",
                "file://sketch.png",
            )
        })
        .await
        .expect("it was stored")
        .resource_id;
    for (bytes, rel, storage_uri, media_type, instrument) in [
        (
            "test",
            RepresentationRel::Source,
            "file://sketch.drawing",
            "application/vnd.apple.drawing",
            "a pen",
        ),
        (
            "picture",
            RepresentationRel::Display,
            "file://sketch.png",
            "image/png",
            "a renderer",
        ),
    ] {
        let held = content
            .put_representation(&made, again(bytes))
            .await
            .expect("it holds them")
            .representation;
        assert_eq!(held.rel, Some(rel));
        assert_eq!(held.storage_uri.as_deref(), Some(storage_uri));
        assert_eq!(held.media_type, media_type);
        assert_eq!(held.instrument, Some(vec![Instrument::new(instrument)]));
        let read = content
            .get_binary(&made, held.checksum.as_deref())
            .await
            .expect("it is read");
        assert_eq!(read.content_type, media_type);
        assert_eq!(read.data.0, bytes);
    }
}

/// No file replaces one. Bytes a resource does not hold yet are refused at a
/// place where a file is already, another resource's, the resource's own or
/// one of the same upload, and nothing of that upload is stored.
#[tokio::test]
async fn a_file_at_a_place_another_has_is_refused_with_its_whole_upload() {
    let content = InMemoryContent::new();
    let beside = |bytes: &'static str, place: &str| {
        PutRepresentationRequest::new(
            byte_source_of(bytes),
            "text/plain",
            AddedRepresentationRole::Other,
            place,
        )
    };
    let put = |bytes: &'static str, place: &str, further: Vec<PutRepresentationRequest>| {
        PutBinaryRequest {
            representations: (!further.is_empty()).then_some(further),
            ..PutBinaryRequest::new("Notes", byte_source_of(bytes), "text/plain", place)
        }
    };
    let made = content
        .put_binary(put(
            "notes",
            "file://a.txt",
            vec![beside("outline", "file://a.md")],
        ))
        .await
        .expect("it was stored")
        .resource_id;

    let is_refused = |refused: TransportError, place: &str| {
        assert_eq!(refused.code, TransportErrorCode::Conflict);
        assert_eq!(refused.status, Some(409));
        assert_eq!(
            refused.message,
            format!("Another file is at this storage URI: {place}")
        );
    };
    for (request, place) in [
        // The bytes the other resource has there are no reason to share its
        // file.
        (put("notes", "file://a.txt", vec![]), "file://a.txt"),
        (put("other", "file://a.md", vec![]), "file://a.md"),
        (
            put("other", "file://b.txt", vec![beside("more", "file://a.md")]),
            "file://a.md",
        ),
        (
            put(
                "other",
                "file://b.txt",
                vec![beside("more", "file://b.txt")],
            ),
            "file://b.txt",
        ),
    ] {
        is_refused(
            content
                .put_binary(request)
                .await
                .expect_err("a file is there"),
            place,
        );
    }
    is_refused(
        content
            .put_representation(&made, beside("more", "file://a.txt"))
            .await
            .expect_err("a file is there"),
        "file://a.txt",
    );
    // Each was made, as a call that is answered is.
    assert_eq!(content.calls().len(), 6);

    // Nothing of a refused upload was stored: its own place is free, and its
    // id. Its further file has the display's bytes, which the resource holds
    // already.
    let next = content
        .put_binary(put(
            "other",
            "file://b.txt",
            vec![beside("other", "file://a.txt")],
        ))
        .await
        .expect("it was stored");
    assert_eq!(next.resource_id, "test-content-2");
    is_refused(
        content
            .put_representation(&made, beside("more", "file://b.txt"))
            .await
            .expect_err("a file is there"),
        "file://b.txt",
    );
    let held = content
        .put_representation(&made, beside("outline", "file://b.txt"))
        .await
        .expect("it holds them");
    assert_eq!(
        held.representation.storage_uri.as_deref(),
        Some("file://a.md")
    );
}

/// A file is added for one of the roles the protocol states, and its
/// representation says the same one.
#[tokio::test]
async fn a_file_added_for_any_role_is_a_representation_for_that_role() {
    let content = InMemoryContent::new();
    let resource_id: ResourceId = as_id("res-1");
    content.seed(
        &resource_id,
        ResourceRepresentation {
            data: Binary("picture".into()),
            content_type: "image/png".to_owned(),
        },
    );
    let stated = xynolog_protocol_data::schema(
        &protocol::root(),
        "https://xynolog.org/protocol/AddedRepresentationRole.json",
    )
    .expect("the schema is read");
    let roles: Vec<AddedRepresentationRole> =
        serde_json::from_value(stated["enum"].clone()).expect("each is a role");
    assert!(!roles.is_empty());
    for role in roles {
        let added = content
            .put_representation(
                &resource_id,
                PutRepresentationRequest::new(
                    byte_source_of(role.as_str()),
                    "text/plain",
                    role,
                    format!("file://{}.txt", role.as_str()),
                ),
            )
            .await
            .expect("it was stored");
        assert_eq!(
            added.representation.rel.map(|rel| rel.as_str()),
            Some(role.as_str())
        );
    }
}

/// A text of a PDF is one of the PDF's files, and the PDF's description names
/// it.
#[tokio::test(start_paused = true)]
async fn an_anchored_text_put_to_the_content_double_is_described() {
    let test = create_test_client(TestClientOptions::new(ClientTiming::default()));
    let resource_id: ResourceId = as_id("res-1");
    let display = seed_paper(&test.content, &resource_id);

    let added = test
        .client
        .yield_
        .anchored_text(
            &resource_id,
            PutAnchoredTextRequest {
                language: Some("en".to_owned()),
                instrument: Some(vec![Instrument::new("a reader")]),
                ..a_text(NO_TEXT, &display)
            },
        )
        .await
        .expect("it was stored")
        .representation;
    assert_eq!(added.rel, Some(RepresentationRel::AnchoredText));
    assert_eq!(added.content_checksum.as_ref(), Some(&display));
    assert_eq!(added.byte_size, Some(NO_TEXT.len() as u64));
    assert_eq!(added.language.as_deref(), Some("en"));
    assert_eq!(added.instrument, Some(vec![Instrument::new("a reader")]));
    // Nobody names where it is kept.
    assert_eq!(added.storage_uri, None);

    let held = test.content.representations(&resource_id);
    assert_eq!(held.len(), 2);
    assert_eq!(held[1], added);
}

/// A read of a text comes to what a test seeded, in the one call it makes.
#[tokio::test(start_paused = true)]
async fn the_content_double_gives_the_anchored_text_it_was_seeded_with() {
    let test = create_test_client(TestClientOptions::new(ClientTiming::default()));
    let resource_id: ResourceId = as_id("res-1");
    let refused = test
        .client
        .browse
        .resource_anchored_text(&resource_id)
        .await
        .expect_err("none was seeded");
    assert!(
        matches!(&refused, XynologError::Transport(refused) if refused.code == TransportErrorCode::NotFound),
        "{refused}"
    );
    let answer: AnchoredTextAnswer =
        serde_json::from_value(json!({ "kind": "declined", "declined": "no-text-layer" }))
            .expect("an answer");
    test.content
        .seed_anchored_text(&resource_id, answer.clone());
    let read = test
        .client
        .browse
        .resource_anchored_text(&resource_id)
        .await
        .expect("it is read");
    assert_eq!(read, answer);
    assert!(matches!(
        &test.content.calls()[..],
        [ContentCall::GetAnchoredText(first), ContentCall::GetAnchoredText(second)]
            if *first == resource_id && *second == resource_id
    ));
    assert!(test.transport.request_log().is_empty());
}

/// The bytes of a display have at most one text. Another takes its place
/// where the upload names the one that is there, and one sent again is there
/// already, whatever it names.
#[tokio::test]
async fn an_anchored_text_takes_the_place_of_the_one_it_names_alone() {
    let content = InMemoryContent::new();
    let resource_id: ResourceId = as_id("res-1");
    let display = seed_paper(&content, &resource_id);
    let first = content
        .put_anchored_text(&resource_id, a_text(NO_TEXT, &display))
        .await
        .expect("it has none")
        .representation;
    let of_first = first.checksum.clone().expect("the double states it");

    for replaces in [None, Some("a text that was never there".to_owned())] {
        let refused = content
            .put_anchored_text(
                &resource_id,
                PutAnchoredTextRequest {
                    replaces: replaces.clone(),
                    ..a_text(LOCKED, &display)
                },
            )
            .await
            .expect_err("it has another");
        assert_eq!(refused.status, Some(409));
        assert_eq!(
            refused.message,
            archivist_messages_http_representation_text_replaced(&of_first)
        );
        let again = content
            .put_anchored_text(
                &resource_id,
                PutAnchoredTextRequest {
                    replaces,
                    ..a_text(NO_TEXT, &display)
                },
            )
            .await
            .expect("it is there");
        assert_eq!(again.representation, first);
    }

    let second = content
        .put_anchored_text(
            &resource_id,
            PutAnchoredTextRequest {
                replaces: Some(of_first.clone()),
                ..a_text(LOCKED, &display)
            },
        )
        .await
        .expect("it names the one that is there")
        .representation;
    assert_eq!(content.representations(&resource_id)[1..], [second]);
    let gone = content.get_binary(&resource_id, Some(&of_first)).await;
    assert_eq!(gone.expect_err("it was replaced").status, Some(404));
}

/// Refused as a knowledge base refuses it, and nothing is stored.
#[tokio::test]
async fn an_anchored_text_that_is_none_or_is_of_another_content_is_refused() {
    let content = InMemoryContent::new();
    let (paper, picture): (ResourceId, ResourceId) = (as_id("res-1"), as_id("res-2"));
    let display = seed_paper(&content, &paper);
    content.seed(
        &picture,
        ResourceRepresentation {
            data: Binary("test".into()),
            content_type: "image/png".to_owned(),
        },
    );
    for (resource_id, text, status, says) in [
        (
            &paper,
            a_text("no text", &display),
            400,
            "The file is not an anchored text: it is no JSON".to_owned(),
        ),
        (
            &picture,
            a_text(NO_TEXT, CHECKSUM_OF_TEST),
            400,
            archivist_messages_http_representation_text_not_derived("image/png"),
        ),
        (
            &paper,
            a_text(NO_TEXT, CHECKSUM_OF_TEST),
            400,
            archivist_messages_http_representation_text_of_other_content(),
        ),
        (
            &paper,
            PutAnchoredTextRequest {
                replaces: Some(CHECKSUM_OF_TEST.to_owned()),
                ..a_text(NO_TEXT, &display)
            },
            409,
            archivist_messages_http_representation_text_replaced("none"),
        ),
        (
            &as_id("res-3"),
            a_text(NO_TEXT, &display),
            404,
            "InMemoryContent: no content stored for res-3".to_owned(),
        ),
    ] {
        let refused = content
            .put_anchored_text(resource_id, text)
            .await
            .expect_err(&says);
        assert_eq!((refused.status, refused.message), (Some(status), says));
        assert!(content.representations(resource_id).len() <= 1);
    }
}

/// Two anchored texts, each the smallest there is.
const NO_TEXT: &str = r#"{"declined":"no-text-layer"}"#;
const LOCKED: &str = r#"{"declined":"encrypted"}"#;

/// A PDF, and the checksum of its bytes.
fn seed_paper(content: &InMemoryContent, resource_id: &ResourceId) -> String {
    content.seed(
        resource_id,
        ResourceRepresentation {
            data: Binary("paper".into()),
            content_type: "application/pdf".to_owned(),
        },
    );
    let display = content.representations(resource_id).remove(0);
    display.checksum.expect("the double states it")
}

fn a_text(packed: &str, of: &str) -> PutAnchoredTextRequest {
    PutAnchoredTextRequest::new(byte_source_of(packed.to_owned()), of)
}

/// An upload sends no empty language, so a file added with one has none.
#[tokio::test]
async fn a_file_added_with_an_empty_language_has_none() {
    let content = InMemoryContent::new();
    let resource_id: ResourceId = as_id("res-1");
    content.seed(
        &resource_id,
        ResourceRepresentation {
            data: Binary("picture".into()),
            content_type: "image/png".to_owned(),
        },
    );
    let added = content
        .put_representation(
            &resource_id,
            PutRepresentationRequest {
                language: Some(String::new()),
                ..a_drawing()
            },
        )
        .await
        .expect("it was stored");
    assert_eq!(added.representation.language, None);
}

/// An opening of a source given `pieces`, counted released when it is
/// dropped.
struct Counted {
    pieces: std::vec::IntoIter<Result<bytes::Bytes, TransportError>>,
    released: Arc<std::sync::atomic::AtomicUsize>,
}

impl Stream for Counted {
    type Item = Result<bytes::Bytes, TransportError>;

    fn poll_next(mut self: Pin<&mut Self>, _: &mut Context<'_>) -> Poll<Option<Self::Item>> {
        Poll::Ready(self.pieces.next())
    }
}

impl Drop for Counted {
    fn drop(&mut self) {
        self.released
            .fetch_add(1, std::sync::atomic::Ordering::SeqCst);
    }
}

/// A source stating `length` whose every opening gives `pieces`, and how
/// many of its openings were released.
fn counted(
    length: Option<u64>,
    pieces: Vec<Result<bytes::Bytes, TransportError>>,
) -> (ByteSource, Arc<std::sync::atomic::AtomicUsize>) {
    let released = Arc::new(std::sync::atomic::AtomicUsize::new(0));
    let source = ByteSource::Produced {
        open: Arc::new({
            let released = released.clone();
            move || {
                Box::pin(Counted {
                    pieces: pieces.clone().into_iter(),
                    released: released.clone(),
                })
            }
        }),
        length,
    };
    (source, released)
}

/// An upload to the content double whose source cannot be opened or read,
/// or gives other than the length it states, fails as it does over the
/// wire: `error`, the source's own failure its cause, and nothing kept. What
/// it opened is released.
#[tokio::test]
async fn an_upload_to_the_content_double_fails_as_its_source_fails() {
    let piece = || Ok(bytes::Bytes::from_static(b"some notes"));
    let disk_failed =
        || TransportError::without_response("the disk failed", TransportErrorCode::Error);
    let failing = [
        (
            "read",
            counted(Some(10), vec![piece(), Err(disk_failed())]),
            Some("the disk failed"),
        ),
        ("short", counted(Some(11), vec![piece()]), None),
        ("long", counted(Some(9), vec![piece()]), None),
    ];
    for (case, (source, released), cause) in failing {
        let content = InMemoryContent::new();
        let failed = content
            .put_binary(PutBinaryRequest::new(
                "Notes",
                source,
                "text/plain",
                "file://notes.txt",
            ))
            .await
            .expect_err(case);

        assert_eq!(failed.code, TransportErrorCode::Error, "{case}");
        assert!(
            failed.message.starts_with("the upload's source failed: "),
            "{case}: {}",
            failed.message
        );
        assert_eq!(
            failed.cause.map(|cause| cause.to_string()).as_deref(),
            cause,
            "{case}"
        );
        assert_eq!(
            released.load(std::sync::atomic::Ordering::SeqCst),
            1,
            "{case}"
        );
        assert!(content.calls().is_empty(), "{case}");
    }

    // A file that is not there fails with its own error; a directory, which
    // is no regular file, with none.
    let missing = std::env::temp_dir().join("xynolog-no-such-file");
    for held in [missing.clone(), std::env::temp_dir()] {
        let content = InMemoryContent::new();
        let mut upload = content.put_binary(PutBinaryRequest::new(
            "Notes",
            ByteSource::Held(held.clone()),
            "text/plain",
            "file://notes.txt",
        ));
        let mut reports = Vec::new();
        while let Some(report) = tokio_stream::StreamExt::next(&mut upload).await {
            reports.push(report);
        }
        let unopened = upload.await.expect_err("the file cannot be opened");
        assert_eq!(
            reports,
            [UploadProgress::Started(UploadProgressStarted::new())],
            "{held:?} begins stating no length"
        );
        assert_eq!(unopened.code, TransportErrorCode::Error);
        if held == missing {
            assert!(
                unopened.cause.is_some_and(|cause| cause
                    .downcast_ref::<std::io::Error>()
                    .is_some_and(|cause| cause.kind() == std::io::ErrorKind::NotFound)),
                "the cause is the file's own failure"
            );
        } else {
            assert!(
                unopened
                    .message
                    .ends_with("could not be opened: it is not a regular file"),
                "{}",
                unopened.message
            );
            assert!(unopened.cause.is_none(), "{:?}", unopened.cause);
        }
        assert!(content.calls().is_empty());
    }
}

// ── A transport's replies ───────────────────────────────────────────────

/// The test's one thread runs its tasks in the order they were woken, so each
/// says when it was given what it waits for.
#[tokio::test]
async fn a_faulty_transport_gives_the_clients_bus_a_reply_or_its_refusal_before_the_request() {
    let on = "match:search-failed";
    let transport = FaultyTransport::new(&[on], vec![]);
    let own = Arc::new(EventBus::new());
    transport.bridge_into(own.clone());
    let reply = Frame {
        bus_frame: BusFrame {
            channel: on.to_owned(),
            payload: serde_json::Map::new(),
            correlation_id: Some("c-1".to_owned()),
            scope: None,
        },
        trace: None,
        stream_id: None,
    };
    let refusal = FrameRefusal {
        channel: on.to_owned(),
        member: "payload".to_owned(),
        reason: FrameRefusalReason::Malformed,
        payload: None,
        scope: None,
        correlation_id: Some("c-1".to_owned()),
    };
    for carried in [Ok(reply), Err(refusal)] {
        let order = Arc::new(Mutex::new(Vec::new()));
        let mut published = own.frames(on);
        let mut pending = transport.track_reply("c-1", &[on]);
        let (told, then) = (order.clone(), order.clone());
        let bus = tokio::spawn(async move {
            published.next().await;
            told.lock().expect("the order").push("the bus");
        });
        let request = tokio::spawn(async move {
            pending.frame().await;
            then.lock().expect("the order").push("the request");
        });
        tokio::task::yield_now().await;

        match carried {
            Ok(reply) => transport.deliver(reply),
            Err(refusal) => transport.deliver_refusal(refusal),
        }

        bus.await.expect("the bus is read");
        request.await.expect("the request is answered");
        assert_eq!(
            *order.lock().expect("the order"),
            ["the bus", "the request"]
        );
    }
}

// ── A transport's failures ──────────────────────────────────────────────

fn nth_failure(n: usize) -> TransportError {
    TransportError::of_status(format!("failure {n}"), 503, None)
}

/// Each failure `failures` reports, to its end.
async fn failures_to_the_end(mut failures: Failures) -> Vec<TransportError> {
    let mut heard = Vec::new();
    while let Some(failure) = failures.next().await {
        heard.push(failure.expect("no failure was missed"));
    }
    heard
}

#[tokio::test]
async fn a_faulty_transport_keeps_the_latest_failures_for_its_first_reader() {
    let transport = FaultyTransport::new(&[], vec![]);
    let beyond = 5;
    let before = ERRORS_KEPT_FOR_FIRST_READER_COUNT + beyond;
    let failed: Vec<TransportError> = (0..=before).map(nth_failure).collect();
    for failure in &failed[..before] {
        transport.fail(failure.clone());
    }

    let first = transport.failures();
    let later = transport.failures();
    transport.fail(failed[before].clone());
    transport.close().await;

    assert_eq!(failures_to_the_end(first).await, failed[beyond..]);
    assert_eq!(failures_to_the_end(later).await, failed[before..]);
}

#[tokio::test]
async fn a_faulty_transports_first_listener_is_told_at_once_the_latest_failures_before_it() {
    let transport = FaultyTransport::new(&[], vec![]);
    let beyond = 5;
    let before = ERRORS_KEPT_FOR_FIRST_READER_COUNT + beyond;
    let failed: Vec<TransportError> = (0..=before).map(nth_failure).collect();
    for failure in &failed[..before] {
        transport.fail(failure.clone());
    }

    let told = Arc::new(Mutex::new(Vec::new()));
    let telling = told.clone();
    transport.tell_failures_to(Box::new(move |failure: &TransportError| {
        telling.lock().expect("what was told").push(failure.clone());
    }));
    assert_eq!(*told.lock().expect("what was told"), failed[beyond..before]);

    // A reader taken after it hears only what follows.
    let later = transport.failures();
    transport.fail(failed[before].clone());
    transport.close().await;

    assert_eq!(*told.lock().expect("what was told"), failed[beyond..]);
    assert_eq!(failures_to_the_end(later).await, failed[before..]);
}

#[tokio::test]
async fn a_first_reader_who_comes_after_a_faulty_transport_closes_hears_nothing() {
    let transport = FaultyTransport::new(&[], vec![]);
    transport.fail(nth_failure(0));
    transport.close().await;

    assert_eq!(
        failures_to_the_end(transport.failures()).await,
        Vec::<TransportError>::new()
    );
}
