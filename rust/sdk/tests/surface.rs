//! The client's surface against protocol/specs/src/client/surface.json: every method
//! the table lists is called as each of its cases states, and what the call
//! did first is held to the row. A row with no call here fails. That the
//! client has each method the table lists, and no other, is the namespaces'
//! traits' to hold (`xynolog::prelude`), which the table generates.
//!
//! What a method does first is one of: a request of a bus operation, a frame
//! sent over the wire, a frame published on the client's own bus, a call of
//! the content transport, a call of the gateway, or reading a channel of the
//! client's own bus.

mod protocol;

use serde::de::DeserializeOwned;
use serde_json::{Map, Value, json};
use std::cell::RefCell;
use std::collections::{HashMap, HashSet};
use std::sync::Arc;
use std::time::Duration;
use xynolog::channels::BRIDGED_CHANNELS;
use xynolog::claims::{JOB_CLAIM_CHANNELS, Worker};
use xynolog::client::{ClientTiming, XynologClient};
use xynolog::prelude::*;
use xynolog::testing::as_id;
use xynolog::testing::{
    ContentCall, FaultyTransport, InMemoryContent, StubGateway, TestClientOptions,
    create_test_client,
};
use xynolog::transport::Frame;
use xynolog::types::{
    CreateFromTokenOptions, Envelope, GatherAnnotationOptions, Instrument, PutAnchoredTextRequest,
    PutBinaryRequest, PutGivenTextRequest, PutMessageRequest, PutRepresentationRequest, ResourceId,
    TurnId, UserId, byte_source_of,
};
use xynolog_protocol_data::{
    ClientSurfaceContent, ClientSurfaceEmit, ClientSurfaceFixtures, ClientSurfaceGateway,
    ClientSurfaceItemVia, ClientSurfaceLocal, ClientSurfaceObserves, ClientSurfaceRequest,
    ClientSurfaceThenItem, ClientSurfaceThenItemContent, ClientSurfaceThenItemRequest,
};

/// The table's fixtures, by name. Each is named here: a fixture the table
/// gains does not compile until it is listed.
type Fixtures<'a> = [(&'static str, &'a Value); 2];

fn fixtures(fixtures: &ClientSurfaceFixtures) -> Fixtures<'_> {
    let ClientSurfaceFixtures { context, selector } = fixtures;
    [("context", context), ("selector", selector)]
}

/// `value` with each `{"$fixture": name}` replaced by the table's fixture.
fn resolved(value: &Value, fixtures: &Fixtures) -> Value {
    match value {
        Value::Object(object) => match object.get("$fixture").and_then(Value::as_str) {
            Some(name) if object.len() == 1 => fixtures
                .iter()
                .find(|(named, _)| *named == name)
                .map(|(_, fixture)| (*fixture).clone())
                .unwrap_or_else(|| panic!("the table has no fixture {name}")),
            _ => Value::Object(
                object
                    .iter()
                    .map(|(key, value)| (key.clone(), resolved(value, fixtures)))
                    .collect(),
            ),
        },
        Value::Array(items) => {
            Value::Array(items.iter().map(|item| resolved(item, fixtures)).collect())
        }
        other => other.clone(),
    }
}

/// The values the client makes for itself, which a case states as
/// `{"$fresh": name}`: a name stands for one value in a case, and no two
/// cases, nor two names, are given the same.
#[derive(Default)]
struct Made {
    /// What each name of the case at hand stands for.
    in_this_case: RefCell<HashMap<String, String>>,
    /// Every value any case was given.
    ever: RefCell<HashSet<String>>,
}

impl Made {
    fn another_case(&self) {
        self.in_this_case.borrow_mut().clear();
    }

    /// `stated` with each fresh value of it replaced by the one `sent` has
    /// in its place, once that is held to be one.
    #[track_caller]
    fn read_in(&self, stated: &Value, sent: Option<&Value>, why: &str) -> Value {
        match stated {
            Value::Object(object) => match object.get("$fresh").and_then(Value::as_str) {
                Some(name) if object.len() == 1 => self.fresh(name, sent, why),
                _ => Value::Object(
                    object
                        .iter()
                        .map(|(key, value)| {
                            let sent = sent.and_then(|sent| sent.get(key));
                            (key.clone(), self.read_in(value, sent, why))
                        })
                        .collect(),
                ),
            },
            Value::Array(items) => Value::Array(
                items
                    .iter()
                    .enumerate()
                    .map(|(at, item)| self.read_in(item, sent.and_then(|sent| sent.get(at)), why))
                    .collect(),
            ),
            other => other.clone(),
        }
    }

    #[track_caller]
    fn fresh(&self, name: &str, sent: Option<&Value>, why: &str) -> Value {
        let sent = sent
            .and_then(Value::as_str)
            .filter(|made| !made.is_empty())
            .unwrap_or_else(|| panic!("{why}: no {name} was made: {sent:?}"));
        let mut names = self.in_this_case.borrow_mut();
        let made = names.entry(name.to_owned()).or_insert_with(|| {
            assert!(
                self.ever.borrow_mut().insert(sent.to_owned()),
                "{why}: the {name} {sent} was made before"
            );
            sent.to_owned()
        });
        json!(made)
    }

    /// Hold `sent` to what the case states.
    #[track_caller]
    fn same(&self, sent: &Value, stated: &Value, why: &str) {
        assert_eq!(sent, &self.read_in(stated, Some(sent), why), "{why}");
    }
}

fn object(value: &Value) -> Map<String, Value> {
    value
        .as_object()
        .cloned()
        .unwrap_or_else(|| panic!("an object was expected, not {value}"))
}

struct World {
    client: Arc<XynologClient>,
    transport: FaultyTransport,
    content: InMemoryContent,
    gateway: StubGateway,
}

/// What the stream names: what a full client's does, and what claiming reads,
/// so that every method can be called.
fn named() -> Vec<&'static str> {
    BRIDGED_CHANNELS
        .iter()
        .copied()
        .chain(JOB_CLAIM_CHANNELS)
        .collect()
}

fn world() -> World {
    let transport = FaultyTransport::new(&named(), vec![]);
    let content = InMemoryContent::new();
    let gateway = StubGateway::new();
    let client = create_test_client(TestClientOptions {
        transport: Some(transport.clone()),
        content: Some(content.clone()),
        gateway: Some(Arc::new(gateway.clone())),
        ..TestClientOptions::new(ClientTiming::default())
    })
    .client;
    World {
        client,
        transport,
        content,
        gateway,
    }
}

/// An argument of a case, by the name the table gives it.
struct Args(Map<String, Value>);

impl Args {
    fn text(&self, name: &str) -> String {
        self.0
            .get(name)
            .and_then(Value::as_str)
            .unwrap_or_else(|| panic!("the case states no {name}"))
            .to_owned()
    }

    fn optional_text(&self, name: &str) -> Option<String> {
        self.0.get(name).and_then(Value::as_str).map(str::to_owned)
    }

    /// An argument as the type the method takes.
    fn typed<T: DeserializeOwned>(&self, name: &str) -> T {
        let value = self
            .0
            .get(name)
            .unwrap_or_else(|| panic!("the case states no {name}"));
        serde_json::from_value(value.clone()).unwrap_or_else(|error| {
            panic!("the case's {name} is not what the method takes: {error}")
        })
    }

    /// An argument a method may be given, as the type the method takes:
    /// none when the case states none.
    fn given<T: DeserializeOwned>(&self, name: &str) -> Option<T> {
        self.0.contains_key(name).then(|| self.typed(name))
    }
}

/// A file of a resource beside its display, as a case states it.
fn representation(stated: &Value) -> PutRepresentationRequest {
    let stated = Args(object(stated));
    PutRepresentationRequest {
        file: byte_source_of(stated.text("file")),
        format: stated.text("format"),
        rel: stated.typed("rel"),
        storage_uri: stated.text("storageUri"),
        language: stated.optional_text("language"),
        instrument: stated.given("instrument"),
    }
}

/// Start `namespace.method` as the case states it. A call that is awaited is
/// driven on its own task, and what it resolves with is not this test's to
/// judge: the case holds what it did, not what it was answered.
fn call(world: &World, namespace: &str, method: &str, args: Args) {
    let client = world.client.clone();
    macro_rules! go {
        ($call:expr) => {{
            tokio::spawn(async move {
                let _ = $call.await;
            });
        }};
    }
    // A signal's payload is the case's, which is written.
    macro_rules! signal {
        ($call:expr) => {
            $call.unwrap_or_else(|error| panic!("{namespace}.{method}: {error}"))
        };
    }
    match (namespace, method) {
        ("frame", "addEntityType") => {
            let entity_type = args.text("type");
            go!(client
                .frame
                .add_entity_type(&entity_type, args.given("instrument")))
        }
        ("frame", "addEntityTypes") => {
            go!(client
                .frame
                .add_entity_types(args.typed("types"), args.given("instrument")))
        }
        ("frame", "addTagSchema") => {
            go!(client
                .frame
                .add_tag_schema(args.typed("schema"), args.given("instrument")))
        }

        ("browse", "resource") => go!(client
            .browse
            .resource(&as_id(&args.text("resourceId")))
            .fresh()),
        ("browse", "resources") => go!(client.browse.resources(args.given("filters")).fresh()),
        ("browse", "annotations") => {
            go!(client
                .browse
                .annotations(&as_id(&args.text("resourceId")))
                .fresh())
        }
        ("browse", "annotation") => go!(client
            .browse
            .annotation(
                &as_id(&args.text("resourceId")),
                &as_id(&args.text("annotationId"))
            )
            .fresh()),
        ("browse", "conversations") => {
            go!(client.browse.conversations(args.given("filters")).fresh())
        }
        ("browse", "conversation") => go!(client
            .browse
            .conversation(&args.typed("conversationId"))
            .fresh()),
        ("browse", "conversationRun") => go!(client
            .browse
            .conversation_run(&args.typed("conversationId"), &args.typed("runId"))
            .fresh()),
        ("browse", "entityTypes") => go!(client.browse.entity_types().fresh()),
        ("browse", "tagSchemas") => go!(client.browse.tag_schemas().fresh()),
        ("browse", "engines") => go!(client.browse.engines().fresh()),
        ("browse", "profiles") => go!(client.browse.profiles(args.given("dids"))),
        ("browse", "events") => go!(client
            .browse
            .events(&as_id(&args.text("resourceId")))
            .fresh()),
        ("browse", "resourceContent") => {
            let resource_id = args.text("resourceId");
            go!(client.browse.resource_content(&as_id(&resource_id)))
        }
        ("browse", "resourceGraph") => {
            let resource_id = args.text("resourceId");
            go!(client.browse.resource_graph(&as_id(&resource_id)))
        }
        ("browse", "resourceAnchoredText") => {
            let resource_id = args.text("resourceId");
            go!(client.browse.resource_anchored_text(&as_id(&resource_id)))
        }
        ("browse", "resourceRepresentation") => {
            let resource_id = args.text("resourceId");
            let checksum = args.optional_text("checksum");
            go!(client
                .browse
                .resource_representation(&as_id(&resource_id), checksum.as_deref()))
        }
        ("browse", "resourceRepresentationStream") => {
            let resource_id = args.text("resourceId");
            let checksum = args.optional_text("checksum");
            tokio::spawn(async move {
                let _ = client
                    .browse
                    .resource_representation_stream(&as_id(&resource_id), checksum.as_deref())
                    .await
                    .map(|_| ());
            });
        }
        ("browse", "resourceEvents") => {
            let resource_id = args.text("resourceId");
            go!(client.browse.resource_events(&as_id(&resource_id)))
        }
        ("browse", "annotationHistory") => {
            let (resource_id, annotation_id) = (args.text("resourceId"), args.text("annotationId"));
            go!(client
                .browse
                .annotation_history(&as_id(&resource_id), &as_id(&annotation_id)))
        }
        ("browse", "files") => {
            let dir_path = args.optional_text("dirPath");
            go!(client.browse.files(dir_path.as_deref(), args.given("sort")))
        }
        ("browse", "kb") => go!(client.browse.kb()),
        ("browse", "click") => signal!(
            client
                .browse
                .click(&as_id(&args.text("annotationId")), args.given("anchorRect"))
        ),
        ("browse", "openResource") => signal!(
            client
                .browse
                .open_resource(&as_id(&args.text("resourceId")))
        ),
        ("browse", "resourceViewed") => signal!(
            client
                .browse
                .resource_viewed(&as_id(&args.text("resourceId")))
        ),

        ("mark", "annotation") => {
            go!(client
                .mark
                .annotation(args.typed("input"), args.given("instrument")))
        }
        ("mark", "delete") => {
            let (resource_id, annotation_id) = (args.text("resourceId"), args.text("annotationId"));
            go!(client.mark.delete(
                &as_id(&resource_id),
                &as_id(&annotation_id),
                args.given("instrument")
            ))
        }
        ("mark", "archive") => {
            let resource_id = args.text("resourceId");
            go!(client
                .mark
                .archive(&as_id(&resource_id), args.given("instrument")))
        }
        ("mark", "unarchive") => {
            let resource_id = args.text("resourceId");
            go!(client
                .mark
                .unarchive(&as_id(&resource_id), args.given("instrument")))
        }
        ("mark", "updateEntityTypes") => {
            let resource_id = args.text("resourceId");
            go!(client.mark.update_entity_types(
                &as_id(&resource_id),
                args.typed("current"),
                args.typed("updated"),
                args.given("instrument")
            ))
        }
        ("mark", "nameConversation") => {
            let name = args.text("name");
            go!(client.mark.name_conversation(
                &args.typed("conversationId"),
                &name,
                args.given("instrument")
            ))
        }
        ("mark", "delegate") => {
            let params: xynolog::types::MarkJobParams = args.typed("params");
            let asked_of: Option<UserId> = args.given("askedOf");
            go!(client
                .mark
                .delegate(&as_id(&args.text("resourceId")), params, asked_of.as_ref())
                .into_future())
        }
        ("mark", "request") => signal!(client.mark.request(
            &as_id(&args.text("source")),
            args.typed("selector"),
            args.typed("motivation"),
        )),
        ("mark", "submit") => signal!(client.mark.submit(args.typed("input"))),
        ("mark", "reportDeleteError") => {
            signal!(client.mark.report_delete_error(args.typed("input")))
        }

        ("bind", "body") => {
            let (resource_id, annotation_id) = (args.text("resourceId"), args.text("annotationId"));
            go!(client.bind.body(
                &as_id(&resource_id),
                &as_id(&annotation_id),
                args.typed("operations"),
                args.given("instrument")
            ))
        }
        ("bind", "initiate") => signal!(client.bind.initiate(args.typed("input"))),
        ("bind", "reportBodyError") => signal!(client.bind.report_body_error(args.typed("input"))),

        ("gather", "annotation") => {
            let mut options = GatherAnnotationOptions::default();
            for (name, stated) in args.0.get("options").map(object).unwrap_or_default() {
                match name.as_str() {
                    "contextWindow" => {
                        options.context_window = stated
                            .as_u64()
                            .and_then(|window| u16::try_from(window).ok())
                    }
                    "includeSourceContext" => options.include_source_context = stated.as_bool(),
                    "includeTargetContext" => options.include_target_context = stated.as_bool(),
                    other => {
                        panic!("the case states {other}, which gather.annotation does not take")
                    }
                }
            }
            go!(client
                .gather
                .annotation(
                    &as_id(&args.text("resourceId")),
                    &as_id(&args.text("annotationId")),
                    Some(options)
                )
                .into_future())
        }
        ("gather", "resource") => {
            go!(client
                .gather
                .resource(&as_id(&args.text("resourceId")), args.given("options")))
        }
        ("gather", "referencedBy") => {
            go!(client
                .gather
                .referenced_by(&as_id(&args.text("resourceId")), args.given("filters"))
                .fresh())
        }

        ("match", "search") => {
            go!(client
                .match_
                .search(
                    &as_id(&args.text("resourceId")),
                    &as_id(&args.text("referenceId")),
                    args.typed("context"),
                    args.given("options"),
                )
                .into_future())
        }
        ("match", "requestSearch") => signal!(
            client
                .match_
                .request_search(args.typed("input"), &args.text("correlationId"))
        ),
        ("match", "resources") => go!(client
            .match_
            .resources(&args.text("search"), args.given("filters"))
            .fresh()),

        ("yield", "resource") => {
            let data = Args(object(&args.0["data"]));
            let representations: Option<Vec<Value>> = data.given("representations");
            let upload = client.yield_.resource(PutBinaryRequest {
                name: data.text("name"),
                file: byte_source_of(data.text("file")),
                format: data.text("format"),
                storage_uri: data.text("storageUri"),
                representations: representations
                    .map(|further| further.iter().map(representation).collect()),
                entity_types: None,
                language: None,
                source_annotation_id: None,
                source_resource_id: None,
                generation_prompt: None,
                originated_from: None,
                instrument: data.given("instrument"),
                job_id: None,
                attempt: None,
                is_draft: None,
                clone_token: None,
                archive_original: None,
            });
            go!(upload.into_future())
        }
        ("yield", "representation") => {
            let upload = client.yield_.representation(
                &as_id(&args.text("resourceId")),
                representation(&args.0["data"]),
            );
            go!(upload.into_future())
        }
        ("yield", "anchoredText") => {
            let data = Args(object(&args.0["data"]));
            let upload = client.yield_.anchored_text(
                &as_id(&args.text("resourceId")),
                PutAnchoredTextRequest {
                    replaces: data.optional_text("replaces"),
                    language: data.optional_text("language"),
                    job_id: data.given("jobId"),
                    attempt: data.given("attempt"),
                    instrument: data.given("instrument"),
                    ..PutAnchoredTextRequest::new(
                        byte_source_of(data.text("file")),
                        data.text("contentChecksum"),
                    )
                },
            );
            go!(upload.into_future())
        }
        ("yield", "message") => {
            let data = Args(object(&args.0["data"]));
            let upload = client.yield_.message(
                &args.typed("conversationId"),
                &args.typed("turnId"),
                PutMessageRequest {
                    prior_turn_id: data.given("priorTurnId"),
                    run_id: data.given("runId"),
                    instrument: data.given("instrument"),
                    ..PutMessageRequest::new(
                        data.text("name"),
                        byte_source_of(data.text("file")),
                        data.text("format"),
                    )
                },
            );
            go!(upload.into_future())
        }
        ("yield", "turn") => {
            let prior_turn_id: Option<TurnId> = args.given("priorTurnId");
            let run_id = args.given("runId");
            go!(client.yield_.turn(
                &args.typed("conversationId"),
                &args.typed("turnId"),
                &args.typed("resourceId"),
                prior_turn_id.as_ref(),
                run_id.as_ref(),
                args.given("instrument")
            ))
        }
        ("yield", "givenText") => {
            let data = Args(object(&args.0["data"]));
            let upload = client.yield_.given_text(PutGivenTextRequest {
                made_as: data.typed("madeAs"),
                file: byte_source_of(data.text("file")),
            });
            go!(upload.into_future())
        }
        ("yield", "delegate") => {
            let asked_of: Option<UserId> = args.given("askedOf");
            go!(client
                .yield_
                .delegate(args.typed("params"), asked_of.as_ref())
                .into_future())
        }
        ("yield", "delegateAnchoredText") => {
            let asked_of: Option<UserId> = args.given("askedOf");
            go!(client
                .yield_
                .delegate_anchored_text(
                    &as_id(&args.text("resourceId")),
                    args.typed("params"),
                    asked_of.as_ref()
                )
                .into_future())
        }
        ("yield", "cloneToken") => {
            let resource_id = args.text("resourceId");
            go!(client.yield_.clone_token(&as_id(&resource_id)))
        }
        ("yield", "fromToken") => {
            let token = args.text("token");
            go!(client.yield_.from_token(&token))
        }
        ("yield", "createFromToken") => {
            let options = Args(object(&args.0["options"]));
            let options = CreateFromTokenOptions {
                instrument: options.given("instrument"),
                ..CreateFromTokenOptions::new(
                    options.text("token"),
                    options.text("name"),
                    options.text("content"),
                    options.text("storageUri"),
                )
            };
            go!(client.yield_.create_from_token(options))
        }
        ("yield", "clone") => signal!(client.yield_.clone()),

        ("beckon", "attention") => {
            let resource_id = args.text("resourceId");
            let annotation_id = args.optional_text("annotationId").map(|id| as_id(&id));
            go!(client
                .beckon
                .attention(&as_id(&resource_id), annotation_id.as_ref()))
        }
        ("beckon", "click") => {
            let annotation_id = args.text("annotationId");
            go!(client.beckon.click(&as_id(&annotation_id)))
        }
        ("beckon", "openResource") => {
            let resource_id = args.text("resourceId");
            go!(client.beckon.open_resource(&as_id(&resource_id)))
        }
        ("beckon", "sparkleAll") => {
            let annotation_id = args.text("annotationId");
            go!(client.beckon.sparkle_all(&as_id(&annotation_id)))
        }
        ("beckon", "hover") => signal!(
            client.beckon.hover(
                args.optional_text("annotationId")
                    .map(|id| as_id(&id))
                    .as_ref(),
            )
        ),
        ("beckon", "sparkle") => signal!(client.beckon.sparkle(&as_id(&args.text("annotationId")))),

        ("job", "status") => {
            let job_id = args.text("jobId");
            go!(client.job.status(&as_id(&job_id)))
        }
        ("job", "list") => go!(client.job.list(args.typed("page"))),
        ("job", "create") => {
            let asked_of: Option<UserId> = args.given("askedOf");
            go!(client.job.create(args.typed("job"), asked_of.as_ref()))
        }
        ("job", "take") => go!(client.job.take(args.typed("job"), args.given("instrument"))),
        ("job", "complete") => go!(client.job.complete(
            args.typed("job"),
            args.given("result"),
            args.given("instrument")
        )),
        ("job", "release") => go!(client.job.release(
            args.typed("job"),
            args.given("reached"),
            args.given("instrument")
        )),
        ("job", "cancel") => {
            let job_id = args.text("jobId");
            go!(client.job.cancel(&as_id(&job_id), args.given("instrument")))
        }
        ("job", "workers") => go!(client.job.workers()),
        ("job", "claim") => {
            let stated = Args(object(&args.0["worker"]));
            let worker = Worker::new(
                stated.typed("accepts"),
                stated.given("engine"),
                stated.given("limits"),
            );
            // Claiming begins when the claims are first read.
            let claims = client.job.claim(&worker, args.given("options"));
            tokio::spawn(async move {
                let _ = claims.next().await;
            });
        }

        ("conversation", "startRun") => {
            let calls_shown_from: Option<TurnId> = args.given("callsShownFromTurnId");
            go!(client.conversation.start_run(
                &args.typed("conversationId"),
                &args.typed("runId"),
                &args.typed("answersTurnId"),
                &args.typed("shownFromTurnId"),
                args.typed("givenResourceIds"),
                calls_shown_from.as_ref(),
                args.given("instrument")
            ))
        }
        ("conversation", "callTools") => {
            let said = args.optional_text("said");
            go!(client.conversation.call_tools(
                &args.typed("conversationId"),
                &args.typed("runId"),
                args.typed("calls"),
                said.as_deref(),
                args.given("instrument")
            ))
        }
        ("conversation", "returnTool") => {
            let told = args.text("told");
            go!(client.conversation.return_tool(
                &args.typed("conversationId"),
                &args.typed("runId"),
                &args.typed("callId"),
                args.typed("outcome"),
                &told,
                args.given("instrument")
            ))
        }
        ("conversation", "endRun") => {
            let reason = args.optional_text("reason");
            go!(client.conversation.end_run(
                &args.typed("conversationId"),
                &args.typed("runId"),
                args.typed("outcome"),
                reason.as_deref(),
                args.given("instrument")
            ))
        }

        ("auth", "me") => go!(async move {
            match &client.auth {
                Some(auth) => auth.me().await.map(|_| ()),
                None => panic!("a client with a gateway has auth"),
            }
        }),
        ("auth", "mediaUrl") => {
            let resource_id = args.text("resourceId");
            let checksum = args.text("checksum");
            go!(async move {
                match &client.auth {
                    Some(auth) => auth
                        .media_url(&as_id(&resource_id), &checksum)
                        .await
                        .map(|_| ()),
                    None => panic!("a client with a gateway has auth"),
                }
            })
        }
        ("auth", "protectedResourceMetadata") => go!(async move {
            match &client.auth {
                Some(auth) => auth.protected_resource_metadata().await.map(|_| ()),
                None => panic!("a client with a gateway has auth"),
            }
        }),
        ("system", "healthCheck") => go!(async move {
            match &client.system {
                Some(system) => system.health_check().await.map(|_| ()),
                None => panic!("a client with a gateway has system"),
            }
        }),
        ("system", "status") => go!(async move {
            match &client.system {
                Some(system) => system.status().await.map(|_| ()),
                None => panic!("a client with a gateway has system"),
            }
        }),
        _ => panic!("this SDK's surface test has no call for {namespace}.{method}"),
    }
}

fn object_of(value: &mut Value) -> &mut Map<String, Value> {
    value.as_object_mut().expect("an object")
}

/// What `published` gives, when it gives it within a second: a signal that
/// was never published is a failure, not a wait.
async fn within_a_second<T>(why: &str, published: impl Future<Output = T>) -> T {
    tokio::time::timeout(Duration::from_secs(1), published)
        .await
        .unwrap_or_else(|_| panic!("{why}: nothing was published"))
}

/// Wait, a second at most, for `seen` to give something.
async fn eventually<T>(what: &str, mut seen: impl FnMut() -> Option<T>) -> T {
    for _ in 0..200 {
        if let Some(found) = seen() {
            return found;
        }
        tokio::time::sleep(Duration::from_millis(5)).await;
    }
    panic!("{what} did not happen");
}

/// What a read of a resource's bytes was given.
fn read_of(resource_id: &ResourceId, checksum: Option<&str>) -> Value {
    let mut given = json!({ "resourceId": resource_id });
    if let Some(checksum) = checksum {
        object_of(&mut given).insert("checksum".to_owned(), json!(checksum));
    }
    given
}

/// State in `given` what an upload says a file was made with, when it says.
fn state_instrument(given: &mut Value, instrument: &Option<Vec<Instrument>>) {
    if let Some(instrument) = instrument {
        object_of(given).insert("instrument".to_owned(), json!(instrument));
    }
}

/// What an upload of a file beside a resource's display was given.
fn sent_as(request: &PutRepresentationRequest, bytes: &[u8]) -> Value {
    let mut given = json!({
        "content": String::from_utf8_lossy(bytes),
        "format": request.format,
        "rel": request.rel,
        "storageUri": request.storage_uri,
    });
    if let Some(language) = &request.language {
        object_of(&mut given).insert("language".to_owned(), json!(language));
    }
    state_instrument(&mut given, &request.instrument);
    given
}

/// The content transport's name for a call, and what the call was given.
fn content_call(call: &ContentCall) -> (&'static str, Value) {
    match call {
        ContentCall::GetBinary {
            resource_id,
            checksum,
        } => ("getBinary", read_of(resource_id, checksum.as_deref())),
        ContentCall::GetBinaryStream {
            resource_id,
            checksum,
        } => ("getBinaryStream", read_of(resource_id, checksum.as_deref())),
        ContentCall::GetAnchoredText(id) => ("getAnchoredText", json!({ "resourceId": id })),
        ContentCall::GetResourceGraph(id) => ("getResourceGraph", json!({ "resourceId": id })),
        ContentCall::GetAnnotations(id) => ("getAnnotations", json!({ "resourceId": id })),
        ContentCall::GetConversation(id) => ("getConversation", json!({ "conversationId": id })),
        ContentCall::GetConversationRun(id, run) => (
            "getConversationRun",
            json!({ "conversationId": id, "runId": run }),
        ),
        ContentCall::PutMessage {
            conversation_id,
            turn_id,
            request,
            bytes,
        } => {
            let mut given = json!({
                "conversationId": conversation_id,
                "turnId": turn_id,
                "name": request.name,
                "content": String::from_utf8_lossy(bytes),
                "format": request.format,
            });
            if let Some(prior) = &request.prior_turn_id {
                object_of(&mut given).insert("priorTurnId".to_owned(), json!(prior));
            }
            if let Some(run) = &request.run_id {
                object_of(&mut given).insert("runId".to_owned(), json!(run));
            }
            state_instrument(&mut given, &request.instrument);
            ("putMessage", given)
        }
        ContentCall::PutGivenText { request, bytes } => (
            "putGivenText",
            json!({
                "madeAs": request.made_as,
                "content": String::from_utf8_lossy(bytes),
            }),
        ),
        ContentCall::PutRepresentation {
            resource_id,
            request,
            bytes,
        } => {
            let mut given = sent_as(request, bytes);
            object_of(&mut given).insert("resourceId".to_owned(), json!(resource_id));
            ("putRepresentation", given)
        }
        ContentCall::PutAnchoredText {
            resource_id,
            request,
            bytes,
        } => {
            let mut given = json!({
                "resourceId": resource_id,
                "content": String::from_utf8_lossy(bytes),
                "contentChecksum": request.content_checksum,
            });
            for (name, stated) in [
                ("replaces", &request.replaces),
                ("language", &request.language),
            ] {
                if let Some(stated) = stated {
                    object_of(&mut given).insert(name.to_owned(), json!(stated));
                }
            }
            if let Some(job) = &request.job_id {
                object_of(&mut given).insert("jobId".to_owned(), json!(job));
            }
            if let Some(attempt) = &request.attempt {
                object_of(&mut given).insert("attempt".to_owned(), json!(attempt));
            }
            state_instrument(&mut given, &request.instrument);
            ("putAnchoredText", given)
        }
        ContentCall::PutBinary {
            request,
            bytes,
            representations,
        } => {
            let mut given = json!({
                "name": request.name,
                "content": String::from_utf8_lossy(bytes),
                "format": request.format,
                "storageUri": request.storage_uri,
            });
            state_instrument(&mut given, &request.instrument);
            if let Some(token) = &request.clone_token {
                object_of(&mut given).insert("cloneToken".to_owned(), json!(token));
            }
            if let Some(further) = &request.representations {
                let further: Vec<Value> = further
                    .iter()
                    .zip(representations)
                    .map(|(further, bytes)| sent_as(further, bytes))
                    .collect();
                object_of(&mut given).insert("representations".to_owned(), json!(further));
            }
            ("putBinary", given)
        }
    }
}

/// The gateway double's record of a call, as the table names and states it.
fn gateway_call(call: &str) -> (&'static str, Value) {
    match call.split(' ').collect::<Vec<_>>()[..] {
        ["get_current_user"] => ("getCurrentUser", json!({})),
        ["get_media_url", resource_id, checksum] => (
            "getMediaUrl",
            json!({ "resourceId": resource_id, "checksum": checksum }),
        ),
        ["get_protected_resource_metadata"] => ("getProtectedResourceMetadata", json!({})),
        ["health_check"] => ("healthCheck", json!({})),
        ["get_status"] => ("getStatus", json!({})),
        _ => panic!("the gateway double recorded {call}, which the table does not name"),
    }
}

/// What a row goes through names: a channel, or a call.
fn named_by(via: &ClientSurfaceItemVia) -> &str {
    match via {
        ClientSurfaceItemVia::Request(ClientSurfaceRequest { request: named })
        | ClientSurfaceItemVia::Emit(ClientSurfaceEmit { emit: named })
        | ClientSurfaceItemVia::Local(ClientSurfaceLocal { local: named })
        | ClientSurfaceItemVia::Content(ClientSurfaceContent { content: named })
        | ClientSurfaceItemVia::Gateway(ClientSurfaceGateway { gateway: named })
        | ClientSurfaceItemVia::Observes(ClientSurfaceObserves { observes: named }) => named,
    }
}

/// A later step of a case: what it goes through, as a row states it, and
/// what it sends.
fn through(step: &ClientSurfaceThenItem) -> (ClientSurfaceItemVia, &Value) {
    match step {
        ClientSurfaceThenItem::Request(ClientSurfaceThenItemRequest { request, sends }) => (
            ClientSurfaceItemVia::Request(ClientSurfaceRequest {
                request: request.clone(),
            }),
            sends,
        ),
        ClientSurfaceThenItem::Content(ClientSurfaceThenItemContent { content, sends }) => (
            ClientSurfaceItemVia::Content(ClientSurfaceContent {
                content: content.clone(),
            }),
            sends,
        ),
    }
}

/// One step of a case: what was done, and what it was given.
async fn held_to(
    world: &World,
    made: &Made,
    at: usize,
    via: &ClientSurfaceItemVia,
    sends: &Value,
    why: &str,
) {
    let named = named_by(via);
    match via {
        ClientSurfaceItemVia::Request(_) | ClientSurfaceItemVia::Emit(_) => {
            let frame: Frame = eventually(&format!("{why}: a frame on {named}"), || {
                world.transport.emitted().get(at).cloned()
            })
            .await;
            assert_eq!(frame.bus_frame.channel, named, "{why}");
            made.same(
                &Value::Object(frame.bus_frame.payload),
                sends,
                &format!("{why}: what was sent"),
            );
            assert_eq!(frame.bus_frame.scope, None, "{why}: it is sent globally");
            assert_eq!(
                frame.bus_frame.correlation_id.is_some(),
                matches!(via, ClientSurfaceItemVia::Request(_)),
                "{why}: a request carries a key of the client's making, and a frame nobody answers carries none"
            );
        }
        ClientSurfaceItemVia::Content(_) => {
            let call = eventually(&format!("{why}: a call of the content transport"), || {
                world.content.calls().first().cloned()
            })
            .await;
            let (operation, given) = content_call(&call);
            assert_eq!(operation, named, "{why}");
            made.same(&given, sends, &format!("{why}: what it was given"));
        }
        ClientSurfaceItemVia::Gateway(_) => {
            let call = eventually(&format!("{why}: a call of the gateway"), || {
                world.gateway.calls().first().cloned()
            })
            .await;
            let (operation, given) = gateway_call(&call);
            assert_eq!(operation, named, "{why}");
            made.same(&given, sends, &format!("{why}: what it was given"));
        }
        ClientSurfaceItemVia::Local(_) | ClientSurfaceItemVia::Observes(_) => {
            panic!("{why}: a step through {via:?} is not one this runner holds")
        }
    }
}

// On a paused clock a second passes only once nothing is left to run, so a
// wait for what is published ends at what is published, however slow the
// host.
#[tokio::test(start_paused = true)]
async fn every_method_does_what_its_row_says() {
    let table = xynolog_protocol_data::client_surface(&protocol::root())
        .expect("the table reads as its type");
    let fixtures = &fixtures(&table.fixtures);
    let made = Made::default();

    for namespace in &table.namespaces {
        let name = namespace.namespace.as_str();
        for row in &namespace.methods {
            let method = row.method.as_str();
            let channel = named_by(&row.via);
            assert!(!row.cases.is_empty(), "{name}.{method} has no case");

            for case in &row.cases {
                let why = format!(
                    "{name}.{method} ({})",
                    case.why.as_deref().unwrap_or("as stated")
                );
                let world = world();
                made.another_case();
                let args = Args(object(&resolved(&case.args, fixtures)));
                let sends = resolved(&case.sends, fixtures);
                if let Some(answer) = &case.answers {
                    world.transport.queue_reply(
                        channel,
                        [(!answer.is_null()).then(|| resolved(answer, fixtures))],
                    );
                }

                match &row.via {
                    ClientSurfaceItemVia::Local(_) => {
                        let mut published = world.client.bus().frames(channel);
                        call(&world, name, method, args);
                        let frame = within_a_second(&why, published.next())
                            .await
                            .unwrap_or_else(|| panic!("{why}: the client's bus ended"))
                            .expect("not lagged")
                            .expect("not refused");
                        made.same(
                            &Value::Object(frame.bus_frame.payload),
                            &sends,
                            &format!("{why}: what was published"),
                        );
                        assert_eq!(
                            frame.bus_frame.correlation_id.as_deref(),
                            case.correlation_id.as_deref(),
                            "{why}: the key on its envelope"
                        );
                        tokio::time::sleep(Duration::from_millis(20)).await;
                        assert!(
                            world.transport.emitted().is_empty(),
                            "{why}: a signal never reaches the wire"
                        );
                    }
                    ClientSurfaceItemVia::Observes(_) => {
                        let payload = object(&sends);
                        macro_rules! heard {
                            ($events:expr) => {{
                                let mut events = $events;
                                world
                                    .client
                                    .bus()
                                    .emit(channel, payload, Envelope::default());
                                let event = within_a_second(&why, events.next())
                                    .await
                                    .unwrap_or_else(|| panic!("{why}: the client's bus ended"))
                                    .expect("it decodes");
                                serde_json::to_value(event.payload).expect("the event serializes")
                            }};
                        }
                        let heard = match (name, method) {
                            ("job", "announce") => heard!(world.client.job.announce()),
                            _ => panic!("this SDK's surface test has no call for {name}.{method}"),
                        };
                        made.same(&heard, &sends, &format!("{why}: what was heard"));
                    }
                    ClientSurfaceItemVia::Request(_)
                    | ClientSurfaceItemVia::Emit(_)
                    | ClientSurfaceItemVia::Content(_)
                    | ClientSurfaceItemVia::Gateway(_) => {
                        call(&world, name, method, args);
                        held_to(&world, &made, 0, &row.via, &sends, &why).await;
                        for (index, step) in case.then.iter().flatten().enumerate() {
                            let (via, sends) = through(step);
                            let sends = resolved(sends, fixtures);
                            held_to(&world, &made, index + 1, &via, &sends, &why).await;
                        }
                    }
                }
            }
        }
    }
}
