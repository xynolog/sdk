//! A resource's anchored text, unpacked, quoted from, and read: the three
//! tables every SDK keeps to, and what a read does when the file a
//! description names is not there, or holds other bytes.

mod protocol;

use serde_json::{Value, json};
use std::collections::VecDeque;
use std::sync::{Arc, Mutex};
use xynolog::anchored_text::{anchored_text_checksum, text_under, unpack_anchored_text};
use xynolog::channels::BRIDGED_CHANNELS;
use xynolog::client::{ClientOptions, ClientTiming, XynologClient};
use xynolog::errors::{SpanRefusal, TransportError, TransportErrorCode, XynologError};
use xynolog::prelude::*;
use xynolog::testing::{ContentCall, FaultyTransport, InMemoryContent, as_id};
use xynolog::transport::{BoxFuture, ContentTransport, Upload};
use xynolog::types::{
    AddRepresentationResponse, AnchoredText, AnchoredTextAnswer, Binary, Conversation,
    ConversationId, ConversationRunDetail, CreateResourceResponse, GetAnnotationsResponse,
    GetResourceResponse, PdfCoordinate, PutAnchoredTextRequest, PutBinaryRequest,
    PutGivenTextRequest, PutMessageRequest, PutRepresentationRequest, ResourceDescriptor,
    ResourceId, ResourceRepresentation, ResourceRepresentationStream, RunId, TurnId,
};
use xynolog_protocol_data::{
    AnnotationsTextUnderCasesCasesItem, TextAnchoredTextCasesCasesItem, TextUnpackCasesCasesItem,
};

// ── The bytes, unpacked ─────────────────────────────────────────────────

#[test]
fn unpack_cases() {
    let table = xynolog_protocol_data::text_unpack_cases(&protocol::root())
        .expect("the table reads as its type");
    let (mut unpacked, mut refused) = (0, 0);
    for case in &table.cases {
        match case {
            TextUnpackCasesCasesItem::Unpacked(case) => {
                let read = unpack_anchored_text(case.packed.as_bytes())
                    .unwrap_or_else(|refused| panic!("{}: {refused}", case.why));
                let stated = serde_json::from_value(case.unpacked.clone())
                    .unwrap_or_else(|wrong| panic!("{}: {wrong}", case.why));
                assert_eq!(read, stated, "{}", case.why);
                // What the file does not say is absent from what is written.
                let written = serde_json::to_value(&read).expect("it is written");
                assert_eq!(members(&written), members(&case.unpacked), "{}", case.why);
                unpacked += 1;
            }
            TextUnpackCasesCasesItem::Refused(case) => {
                let refusal = unpack_anchored_text(case.packed.as_bytes())
                    .expect_err(&format!("{} is unpacked", case.why));
                assert_eq!(refusal.code, TransportErrorCode::Error, "{}", case.why);
                refused += 1;
            }
        }
    }
    assert!(
        unpacked > 0 && refused > 0,
        "the table has cases of one answer"
    );
}

/// The names of what an object states.
fn members(of: &Value) -> Vec<&String> {
    let mut names: Vec<&String> = of.as_object().expect("an object").keys().collect();
    names.sort();
    names
}

// ── The text under a rectangle ──────────────────────────────────────────

#[test]
fn text_under_cases() {
    let table = xynolog_protocol_data::annotations_text_under_cases(&protocol::root())
        .expect("the table reads as its type");
    let (mut answered, mut refused) = (0, 0);
    for case in &table.cases {
        let (why, anchored, rect) = match case {
            AnnotationsTextUnderCasesCasesItem::Answered(case) => {
                (&case.why, &case.anchored, &case.rect)
            }
            AnnotationsTextUnderCasesCasesItem::Refused(case) => {
                (&case.why, &case.anchored, &case.rect)
            }
        };
        let anchored: AnchoredText = serde_json::from_value(anchored.clone())
            .unwrap_or_else(|wrong| panic!("{why}: {wrong}"));
        let rectangle = PdfCoordinate {
            page: rect.page.try_into().expect("a page"),
            x: rect.x,
            y: rect.y,
            width: rect.width,
            height: rect.height,
        };
        let under = text_under(&anchored, &rectangle);
        match case {
            AnnotationsTextUnderCasesCasesItem::Answered(case) => {
                assert_eq!(under.as_ref(), Ok(&case.under), "{why}");
                answered += 1;
            }
            AnnotationsTextUnderCasesCasesItem::Refused(case) => {
                let named = under.expect_err(&format!("{why}: it is answered"));
                assert_eq!(named, SpanRefusal::ItemOutOfRange, "{why}");
                assert_eq!(named.as_str(), case.refused, "{why}");
                refused += 1;
            }
        }
    }
    assert!(
        answered > 0 && refused > 0,
        "the table has cases of one answer"
    );
}

// ── A read ──────────────────────────────────────────────────────────────

/// Content whose next reads give what a test queued for them, one each, and
/// which is the double it holds otherwise.
#[derive(Default)]
struct Scripted {
    content: InMemoryContent,
    reads: Mutex<VecDeque<Result<&'static str, TransportErrorCode>>>,
}

impl ContentTransport for Scripted {
    fn get_binary<'a>(
        &'a self,
        resource_id: &'a ResourceId,
        checksum: Option<&'a str>,
    ) -> BoxFuture<'a, Result<ResourceRepresentation, TransportError>> {
        Box::pin(async move {
            // The double notes that it was asked, whatever is answered.
            let held = self.content.get_binary(resource_id, checksum).await;
            match self.reads.lock().expect("no test panicked").pop_front() {
                Some(Ok(bytes)) => Ok(ResourceRepresentation {
                    data: Binary(bytes.into()),
                    content_type: PACKED.to_owned(),
                }),
                Some(Err(code)) => Err(TransportError::without_response("scripted", code)),
                None => held,
            }
        })
    }

    fn put_binary(&self, request: PutBinaryRequest) -> Upload<CreateResourceResponse> {
        self.content.put_binary(request)
    }

    fn put_representation(
        &self,
        resource_id: &ResourceId,
        request: PutRepresentationRequest,
    ) -> Upload<AddRepresentationResponse> {
        self.content.put_representation(resource_id, request)
    }

    fn put_anchored_text(
        &self,
        resource_id: &ResourceId,
        request: PutAnchoredTextRequest,
    ) -> Upload<AddRepresentationResponse> {
        self.content.put_anchored_text(resource_id, request)
    }

    fn put_message(
        &self,
        conversation_id: &ConversationId,
        turn_id: &TurnId,
        request: PutMessageRequest,
    ) -> Upload<CreateResourceResponse> {
        self.content.put_message(conversation_id, turn_id, request)
    }

    fn put_given_text(&self, request: PutGivenTextRequest) -> Upload<CreateResourceResponse> {
        self.content.put_given_text(request)
    }

    fn get_binary_stream<'a>(
        &'a self,
        resource_id: &'a ResourceId,
        checksum: Option<&'a str>,
    ) -> BoxFuture<'a, Result<ResourceRepresentationStream, TransportError>> {
        self.content.get_binary_stream(resource_id, checksum)
    }

    fn get_resource_graph<'a>(
        &'a self,
        resource_id: &'a ResourceId,
    ) -> BoxFuture<'a, Result<GetResourceResponse, TransportError>> {
        self.content.get_resource_graph(resource_id)
    }

    fn get_annotations<'a>(
        &'a self,
        resource_id: &'a ResourceId,
    ) -> BoxFuture<'a, Result<GetAnnotationsResponse, TransportError>> {
        self.content.get_annotations(resource_id)
    }

    fn get_conversation<'a>(
        &'a self,
        conversation_id: &'a ConversationId,
    ) -> BoxFuture<'a, Result<Conversation, TransportError>> {
        self.content.get_conversation(conversation_id)
    }

    fn get_conversation_run<'a>(
        &'a self,
        conversation_id: &'a ConversationId,
        run_id: &'a RunId,
    ) -> BoxFuture<'a, Result<ConversationRunDetail, TransportError>> {
        self.content.get_conversation_run(conversation_id, run_id)
    }
}

const PACKED: &str = "application/vnd.xynolog.anchored-text+json";

/// Two anchored texts, and the SHA-256 of each.
const DECLINED: &str = r#"{"declined":"no-text-layer"}"#;
const ENCRYPTED: &str = r#"{"declined":"encrypted"}"#;

/// The SHA-256 of `bytes`, as the double states it of a file it stores.
fn checksum(bytes: &str) -> String {
    let content = InMemoryContent::new();
    let resource = as_id("res-0");
    content.seed(
        &resource,
        ResourceRepresentation {
            data: Binary(bytes.to_owned().into()),
            content_type: PACKED.to_owned(),
        },
    );
    let held = content.representations(&resource).remove(0);
    held.checksum.expect("the double states each file's")
}

struct World {
    client: XynologClient,
    transport: FaultyTransport,
    content: Arc<Scripted>,
}

fn world(reads: impl IntoIterator<Item = Result<&'static str, TransportErrorCode>>) -> World {
    let transport = FaultyTransport::new(BRIDGED_CHANNELS, vec![]);
    let content = Arc::new(Scripted {
        reads: Mutex::new(reads.into_iter().collect()),
        ..Scripted::default()
    });
    World {
        client: XynologClient::new(
            Arc::new(transport.clone()),
            content.clone(),
            None,
            ClientOptions {
                timing: ClientTiming::default(),
                cache_persistence: None,
            },
        ),
        transport,
        content,
    }
}

/// A PDF whose anchored text is `packed`, or that has none.
fn paper(packed: Option<&str>) -> Value {
    let display = "9a51458454822acedb1b4876223373f5bd269e682b9d8353baa68aba3363535f";
    let mut representations =
        vec![json!({"mediaType": "application/pdf", "rel": "display", "checksum": display})];
    representations.extend(packed.map(|packed| {
        json!({
            "mediaType": PACKED, "rel": "anchored-text",
            "checksum": checksum(packed), "contentChecksum": display,
        })
    }));
    json!({
        "@context": "https://schema.org/", "@id": "res-1", "name": "A paper",
        "representations": representations,
    })
}

impl World {
    /// Read `res-1`'s anchored text where its description is `described`, one
    /// each time it is asked for.
    async fn read(
        &self,
        described: impl IntoIterator<Item = Value>,
    ) -> Result<AnchoredTextAnswer, XynologError> {
        let answers = described
            .into_iter()
            .map(|resource| Some(json!({ "resource": resource, "lastSequence": 1 })));
        self.transport
            .queue_reply("browse:resource-requested", answers);
        self.client
            .browse
            .resource_anchored_text(&as_id("res-1"))
            .await
    }

    /// How many times the description was asked for.
    fn described(&self) -> usize {
        self.transport.request_log().len()
    }

    /// The checksum of each file that was read, in order.
    fn files_read(&self) -> Vec<String> {
        let read = |call| match call {
            ContentCall::GetBinary { checksum, .. } => checksum.expect("a file is named"),
            other => panic!("a read of an anchored text did {other:?}"),
        };
        self.content.content.calls().into_iter().map(read).collect()
    }
}

fn answered(wire: Value) -> AnchoredTextAnswer {
    serde_json::from_value(wire).expect("an answer")
}

fn code(failed: XynologError) -> TransportErrorCode {
    match failed {
        XynologError::Transport(failed) => failed.code,
        other => panic!("a read of a file failed as {other}"),
    }
}

fn resource(described: &Value) -> ResourceDescriptor {
    serde_json::from_value(described.clone()).expect("a description")
}

/// The text of a resource is the one the table says, and a read takes it by
/// its checksum; where there is none to take, the answer says so, and no file
/// is read.
#[tokio::test(start_paused = true)]
async fn anchored_text_cases() {
    let table = xynolog_protocol_data::text_anchored_text_cases(&protocol::root())
        .expect("the table reads as its type");
    let (mut taken, mut absent) = (0, 0);
    for case in table.cases {
        match case {
            TextAnchoredTextCasesCasesItem::Taken(case) => {
                assert_eq!(
                    anchored_text_checksum(&resource(&case.resource)),
                    Ok(case.taken.as_str()),
                    "{}",
                    case.why
                );
                let world = world([Err(TransportErrorCode::Forbidden)]);
                let failed = world.read([case.resource]).await;
                assert_eq!(
                    code(failed.expect_err("it was not to be read")),
                    TransportErrorCode::Forbidden,
                    "{}",
                    case.why
                );
                assert_eq!(world.files_read(), [case.taken], "{}", case.why);
                assert_eq!(world.described(), 1, "{}", case.why);
                taken += 1;
            }
            TextAnchoredTextCasesCasesItem::Absent(case) => {
                let none = anchored_text_checksum(&resource(&case.resource))
                    .expect_err(&format!("{}: one is taken", case.why));
                assert_eq!(none.as_str(), case.absent.as_str(), "{}", case.why);
                let world = world([]);
                let answer = world.read([case.resource]).await;
                assert_eq!(
                    answer.unwrap_or_else(|failed| panic!("{}: {failed}", case.why)),
                    answered(json!({ "kind": case.absent.as_str() })),
                    "{}",
                    case.why
                );
                assert!(world.files_read().is_empty(), "{}", case.why);
                absent += 1;
            }
        }
    }
    assert!(taken > 0 && absent > 0, "the table has cases of one answer");
}

/// The file may be written over between the description and the read. What is
/// there now is what a new description names, so it is asked for once more.
#[tokio::test(start_paused = true)]
async fn a_file_that_is_gone_or_is_another_is_read_as_a_new_description_names_it() {
    for first in [Err(TransportErrorCode::NotFound), Ok(ENCRYPTED)] {
        let world = world([first, Ok(ENCRYPTED)]);
        let answer = world
            .read([paper(Some(DECLINED)), paper(Some(ENCRYPTED))])
            .await
            .expect("the second is as it was described");
        assert_eq!(
            answer,
            answered(json!({ "kind": "declined", "declined": "encrypted" }))
        );
        assert_eq!(world.described(), 2);
        assert_eq!(
            world.files_read(),
            [checksum(DECLINED), checksum(ENCRYPTED)]
        );
    }

    // The new description may name no text, and that is the answer.
    let world = world([Err(TransportErrorCode::NotFound)]);
    let answer = world.read([paper(Some(DECLINED)), paper(None)]).await;
    assert_eq!(
        answer.expect("it has none now"),
        answered(json!({ "kind": "not-yet" }))
    );
    assert_eq!(world.files_read().len(), 1);
}

#[tokio::test(start_paused = true)]
async fn a_file_gone_or_another_twice_is_a_failure_and_is_not_asked_for_again() {
    for (reads, failure) in [
        (
            [Err(TransportErrorCode::NotFound); 2],
            TransportErrorCode::NotFound,
        ),
        ([Ok(ENCRYPTED); 2], TransportErrorCode::Error),
        (
            [Err(TransportErrorCode::NotFound), Ok(ENCRYPTED)],
            TransportErrorCode::Error,
        ),
        (
            [Ok(ENCRYPTED), Err(TransportErrorCode::NotFound)],
            TransportErrorCode::NotFound,
        ),
    ] {
        let world = world(reads);
        let failed = world
            .read([paper(Some(DECLINED)), paper(Some(DECLINED))])
            .await
            .expect_err("neither read gave the file");
        assert_eq!(code(failed), failure);
        assert_eq!((world.described(), world.files_read().len()), (2, 2));
    }
}

/// A file with the checksum its description says is the file. That it is no
/// anchored text is not put right by reading it again, and nor is a refusal.
#[tokio::test(start_paused = true)]
async fn a_file_that_is_no_anchored_text_and_a_read_that_is_refused_fail_at_once() {
    let world_of = world([Ok("no text at all")]);
    let failed = world_of.read([paper(Some("no text at all"))]).await;
    let XynologError::Transport(failed) = failed.expect_err("it does not unpack") else {
        panic!("the file is what is wrong")
    };
    assert_eq!(failed.code, TransportErrorCode::Error);
    assert_eq!(
        failed.message,
        "The file is not an anchored text: it is no JSON"
    );
    assert_eq!((world_of.described(), world_of.files_read().len()), (1, 1));

    let world = world([Err(TransportErrorCode::Unauthorized)]);
    let failed = world.read([paper(Some(DECLINED))]).await;
    assert_eq!(
        code(failed.expect_err("it is refused")),
        TransportErrorCode::Unauthorized
    );
    assert_eq!((world.described(), world.files_read().len()), (1, 1));
}
