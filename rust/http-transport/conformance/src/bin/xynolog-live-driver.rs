//! The Rust live driver for the SDK conformance suite (protocol/conformance/sdk):
//! the SDK's client, its live queries and their cache, driven one operation
//! per line on stdin, reporting each observer's states on stdout;
//! protocol/conformance/sdk/README.md is the protocol.
//!
//! It reaches the SDK only as an application does, through what `xynolog` and
//! `xynolog-http-transport` export.

use serde::Serialize;
use serde::de::DeserializeOwned;
use serde_json::{Value, json};
use std::collections::HashMap;
use std::sync::{Arc, Mutex};
use tokio::sync::watch;
use tokio::task::{AbortHandle, JoinSet};
use xynolog::cached::Observed;
use xynolog::channels::BRIDGED_CHANNELS;
use xynolog::client::{CachePersistence, ClientOptions, ClientTiming, XynologClient};
use xynolog::errors::XynologError;
use xynolog::namespaces::Delegation;
use xynolog::prelude::*;
use xynolog::refresh::CacheQuery;
use xynolog::resume::CoupledBookmarks;
use xynolog::session::{last_event_id_key, person_key};
use xynolog::storage::InMemorySessionStorage;
use xynolog::types::CacheState;
use xynolog::types::ConnectionState;
use xynolog::types::{
    AnnotationId, ConformanceDriverLine, ConformanceDriverLineCompleted,
    ConformanceDriverLineEmission, ConformanceDriverLineEmissionEmission,
    ConformanceDriverLineEmissionEmissionState, ConformanceDriverLineEmissionEmissionStateFailed,
    ConformanceDriverLineEmissionEmissionStateReady, ConformanceDriverLineErrorStream,
    ConformanceDriverLineState, ConversationId, GenerationJobParams, MarkJobParams, ResourceId,
    RunId, TagSchema,
};
use xynolog_conformance_drivers::{
    Arguments, Driver, Ended, Running, client_row, count, failed, failure, identifier, locked,
    object, read_timing, say, serve, text, texts, transport_row,
};
use xynolog_http_transport::client::client;
use xynolog_http_transport::transport::{HttpTransportConfig, TransportTiming};

/// The knowledge base and the person a persisting client keeps for: every
/// SDK's driver keeps for these, so the suite's `persist` cases rehydrate.
const CONFORMANCE_KB: &str = "conformance";
const CONFORMANCE_PERSON: &str = "did:web:conformance.example:users:driver";

/// The client, kept once closed: what a closed client does is part of what
/// the suite asks.
struct Open {
    client: Arc<XynologClient>,
    closed: bool,
    /// The credential the client uses, held so its source stays open.
    _token: watch::Sender<Option<String>>,
}

#[derive(Default)]
struct Live {
    /// What a cache persists to, kept across `close` and the next `open`: a
    /// reload, to the client.
    storage: Arc<InMemorySessionStorage>,
    open: Mutex<Option<Open>>,
    /// Each observer's task, by the name the suite gave it.
    observers: Mutex<HashMap<String, AbortHandle>>,
    /// The state last reported, and the tasks that report what the client
    /// observes.
    reported: Mutex<Option<ConnectionState>>,
    reporters: Mutex<JoinSet<()>>,
}

fn value<T: Serialize>(of: &T) -> Result<Value, Ended> {
    serde_json::to_value(of)
        .map_err(|e| Ended::Misuse(format!("a value that does not serialize: {e}")))
}

/// The filters a case states for a list of resources, for a search, or for
/// what refers to a resource, as the type the query takes: none stated when the case states none.
fn filters<T: DeserializeOwned + Default>(query: &Arguments) -> Result<T, Ended> {
    match query.get("filters") {
        None => Ok(T::default()),
        Some(stated) => serde_json::from_value(stated.clone())
            .map_err(|error| Ended::Misuse(format!("filters the query does not take: {error}"))),
    }
}

/// The live query of protocol/specs/src/client/refresh.json a case names.
fn named(query: &Arguments) -> Result<CacheQuery, Ended> {
    let name = text(query, "query")?;
    CacheQuery::ALL
        .iter()
        .copied()
        .find(|query| query.name() == name)
        .ok_or_else(|| Ended::Misuse(format!("no live query {name}")))
}

/// Do `$then` with the live query a case names, as `$cached`. A query of
/// the table with no arm does not compile.
macro_rules! with_query {
    ($client:expr, $query:expr, |$cached:ident| $then:expr) => {{
        let query: &Arguments = $query;
        let (browse, gather, match_) = (&$client.browse, &$client.gather, &$client.match_);
        let resource = || identifier::<ResourceId>(query, "resource");
        match named(query)? {
            CacheQuery::Resource => {
                let $cached = browse.resource(&resource()?);
                $then
            }
            CacheQuery::Annotations => {
                let $cached = browse.annotations(&resource()?);
                $then
            }
            CacheQuery::Annotation => {
                let $cached = browse.annotation(
                    &resource()?,
                    &identifier::<AnnotationId>(query, "annotation")?,
                );
                $then
            }
            CacheQuery::Events => {
                let $cached = browse.events(&resource()?);
                $then
            }
            CacheQuery::ReferencedBy => {
                let $cached = gather.referenced_by(&resource()?, filters(query)?);
                $then
            }
            CacheQuery::Conversations => {
                let $cached = browse.conversations(filters(query)?);
                $then
            }
            CacheQuery::Conversation => {
                let $cached =
                    browse.conversation(&identifier::<ConversationId>(query, "conversation")?);
                $then
            }
            CacheQuery::ConversationRun => {
                let $cached = browse.conversation_run(
                    &identifier::<ConversationId>(query, "conversation")?,
                    &identifier::<RunId>(query, "run")?,
                );
                $then
            }
            CacheQuery::Resources => {
                let $cached = browse.resources(filters(query)?);
                $then
            }
            CacheQuery::MatchedResources => {
                let $cached = match_.resources(text(query, "search")?, filters(query)?);
                $then
            }
            CacheQuery::EntityTypes => {
                let $cached = browse.entity_types();
                $then
            }
            CacheQuery::TagSchemas => {
                let $cached = browse.tag_schemas();
                $then
            }
            CacheQuery::Engines => {
                let $cached = browse.engines();
                $then
            }
        }
    }};
}

/// The line that says the observer `name` was given `state`.
fn emission<T: Serialize>(name: &str, state: CacheState<T>) -> ConformanceDriverLine {
    said(
        name,
        match state {
            CacheState::Pending => {
                ConformanceDriverLineEmissionEmissionState::Pending(Default::default())
            }
            CacheState::Ready { value } => ready(&value),
            CacheState::Failed { error } => failed_state(error.as_ref()),
        },
    )
}

/// An observer was given `state`.
fn said(
    observer: &str,
    state: ConformanceDriverLineEmissionEmissionState,
) -> ConformanceDriverLine {
    ConformanceDriverLine::Emission(ConformanceDriverLineEmission {
        emission: ConformanceDriverLineEmissionEmission {
            observer: observer.to_owned(),
            state,
        },
    })
}

fn ready<T: Serialize>(value: &T) -> ConformanceDriverLineEmissionEmissionState {
    ConformanceDriverLineEmissionEmissionState::Ready(
        ConformanceDriverLineEmissionEmissionStateReady::new(
            serde_json::to_value(value).expect("a value the SDK gave serializes"),
        ),
    )
}

fn failed_state(
    error: &(dyn std::error::Error + Send + Sync + 'static),
) -> ConformanceDriverLineEmissionEmissionState {
    ConformanceDriverLineEmissionEmissionState::Failed(
        ConformanceDriverLineEmissionEmissionStateFailed::new(failed(error)),
    )
}

fn completed(observer: String) -> ConformanceDriverLine {
    ConformanceDriverLine::Completed(ConformanceDriverLineCompleted {
        completed: observer,
    })
}

impl Live {
    fn client(&self) -> Result<Arc<XynologClient>, Ended> {
        locked(&self.open)
            .as_ref()
            .map(|open| open.client.clone())
            .ok_or_else(|| Ended::Misuse("no client is open".to_owned()))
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

    fn open(self: &Arc<Self>, args: &Arguments) -> Result<Value, Ended> {
        if locked(&self.open).as_ref().is_some_and(|open| !open.closed) {
            return Err(Ended::Misuse("a client is already open".to_owned()));
        }
        let mut transport_timing = TransportTiming::default();
        let mut client_timing = ClientTiming::default();
        read_timing(args, |stated, row| {
            Ok(transport_row(&mut transport_timing, stated, row)?
                || client_row(&mut client_timing, stated, row)?)
        })?;
        let (token, tokens) = watch::channel(Some(text(args, "token")?.to_owned()));
        let person = person_key(CONFORMANCE_PERSON);
        let places = (args.get("persist") == Some(&Value::Bool(true))).then(|| {
            CoupledBookmarks::new(
                self.storage.clone(),
                &last_event_id_key(CONFORMANCE_KB, &person),
            )
        });
        let client = Arc::new(client(
            HttpTransportConfig {
                base_url: text(args, "baseUrl")?.to_owned(),
                token: tokens,
                refresher: None,
                channels: BRIDGED_CHANNELS.iter().map(ToString::to_string).collect(),
                http: reqwest::Client::new(),
                timing: transport_timing,
                random: None,
            },
            ClientOptions {
                timing: client_timing,
                cache_persistence: places.as_ref().map(|places| CachePersistence {
                    storage: places.storage(),
                    kb_id: CONFORMANCE_KB.to_owned(),
                    person_key: person,
                }),
            },
        ));
        if let Some(places) = &places {
            places.couple_to(&client);
        }

        locked(&self.observers).clear();
        *locked(&self.reported) = None;
        let mut reporters = locked(&self.reporters);
        let mut state = client.state();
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
        let mut failures = client.transport().failures();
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

        *locked(&self.open) = Some(Open {
            client,
            closed: false,
            _token: token,
        });
        Ok(Value::Null)
    }

    async fn close(&self) -> Result<Value, Ended> {
        let client = self.client()?;
        client.close().await;
        if let Some(open) = locked(&self.open).as_mut() {
            open.closed = true;
        }
        Ok(Value::Null)
    }

    /// Report each state `observed` gives, as the observer `name`, and its end.
    ///
    /// The state a watcher is given at once, the query's state now, is said
    /// here, before this returns, and only the states after it from a task of
    /// their own. So it is written before the `observe` that began it is
    /// answered, and a case that reads what the observer holds straight after
    /// `observe` finds it there. Said from the task, it could be written
    /// after the answer: the two would be written from two tasks, in no order.
    async fn reporting<T: Serialize + Send + 'static>(
        &self,
        name: String,
        mut observed: Observed<T>,
    ) -> AbortHandle {
        let observing = match observed.next().await {
            Some(now) => {
                say(emission(&name, now));
                true
            }
            // The client is closed: the query completed before it gave a state.
            None => false,
        };
        locked(&self.reporters).spawn(async move {
            while observing && let Some(state) = observed.next().await {
                say(emission(&name, state));
            }
            say(completed(name));
        })
    }

    async fn observe(&self, args: &Arguments) -> Result<Value, Ended> {
        let client = self.client()?;
        let observer = text(args, "observer")?.to_owned();
        if locked(&self.observers).contains_key(&observer) {
            return Err(Ended::Misuse(format!("{observer} is already observing")));
        }
        let reporting = with_query!(client, object(args, "query")?, |cached| self
            .reporting(observer.clone(), cached.watch())
            .await);
        locked(&self.observers).insert(observer, reporting);
        Ok(Value::Null)
    }

    fn unobserve(&self, args: &Arguments) -> Result<Value, Ended> {
        let observer = text(args, "observer")?;
        match locked(&self.observers).remove(observer) {
            Some(reporting) => {
                reporting.abort();
                Ok(Value::Null)
            }
            None => Err(Ended::Misuse(format!("{observer} is not observing"))),
        }
    }

    /// A one-shot read of the live query a case names.
    async fn fresh(&self, query: &Arguments) -> Result<Value, Ended> {
        let client = self.client()?;
        let read = with_query!(client, query, |cached| value(&cached.fresh().await?)?);
        Ok(json!({ "value": read }))
    }

    fn invalidate(&self, query: &Arguments) -> Result<Value, Ended> {
        let client = self.client()?;
        with_query!(client, query, |cached| cached.invalidate());
        Ok(Value::Null)
    }

    /// A job followed to its end, observed as a live query is: each event it
    /// reports is a `ready` state, its failure a `failed` one, its end a
    /// completion. `job` gives the job to follow, once the observer's name
    /// is known to be free.
    fn follow<C: Serialize + Send + 'static>(
        &self,
        args: &Arguments,
        job: impl FnOnce() -> Result<Delegation<C>, Ended>,
    ) -> Result<Value, Ended> {
        let observer = text(args, "observer")?.to_owned();
        let mut observers = locked(&self.observers);
        if observers.contains_key(&observer) {
            return Err(Ended::Misuse(format!("{observer} is already observing")));
        }
        let mut following = job()?;
        let name = observer.clone();
        let task = locked(&self.reporters).spawn(async move {
            while let Some(reported) = following.next().await {
                let state = match reported {
                    Ok(event) => ready(&event),
                    Err(failure) => failed_state(&XynologError::from(failure)),
                };
                say(said(&name, state));
            }
            say(completed(name));
        });
        observers.insert(observer, task);
        Ok(Value::Null)
    }

    /// A `mark` job delegated for a resource. `params` is what the job is
    /// created with, its motivation among them.
    fn mark_delegate(&self, args: &Arguments) -> Result<Value, Ended> {
        let client = self.client()?;
        self.follow(args, || {
            let params: MarkJobParams =
                serde_json::from_value(Value::Object(object(args, "params")?.clone()))
                    .map_err(|e| Ended::Misuse(format!("params: {e}")))?;
            Ok(client
                .mark
                .delegate(&identifier::<ResourceId>(args, "resource")?, params))
        })
    }

    /// A `yield` job delegated, whose follower gives up on it once it has run
    /// for `stallDeadlineMs` and said nothing. `params` is what the job is
    /// created with, its context among them.
    fn yield_delegate(&self, args: &Arguments) -> Result<Value, Ended> {
        let client = self.client()?;
        self.follow(args, || {
            let params: GenerationJobParams =
                serde_json::from_value(Value::Object(object(args, "params")?.clone()))
                    .map_err(|e| Ended::Misuse(format!("params: {e}")))?;
            let stall_deadline_ms = count(args, "stallDeadlineMs")?;
            Ok(client.yield_.delegate(params, Some(stall_deadline_ms)))
        })
    }

    async fn operation(self: &Arc<Self>, op: &str, args: Arguments) -> Result<Value, Ended> {
        match op {
            "open" => self.open(&args),
            "close" => self.close().await,
            "observe" => self.observe(&args).await,
            "unobserve" => self.unobserve(&args),
            "fresh" => self.fresh(object(&args, "query")?).await,
            "invalidate" => self.invalidate(object(&args, "query")?),
            "markDelegate" => self.mark_delegate(&args),
            "yieldDelegate" => self.yield_delegate(&args),
            "anchoredText" => {
                let client = self.client()?;
                let resource: ResourceId = identifier(&args, "resource")?;
                let read = client.browse.resource_anchored_text(&resource).await?;
                Ok(json!({ "value": value(&read)? }))
            }
            "delete" => {
                let client = self.client()?;
                client
                    .mark
                    .delete(
                        &identifier::<ResourceId>(&args, "resource")?,
                        &identifier::<AnnotationId>(&args, "annotation")?,
                        None,
                    )
                    .await?;
                Ok(Value::Null)
            }
            "addEntityType" => {
                let client = self.client()?;
                let changed = client.frame.add_entity_type(text(&args, "type")?, None);
                Ok(json!({ "value": changed.await? }))
            }
            "addEntityTypes" => {
                let client = self.client()?;
                let types = texts(&args, "types")?;
                let added = client.frame.add_entity_types(types, None);
                Ok(json!({ "value": added.await? }))
            }
            "addTagSchema" => {
                let client = self.client()?;
                let schema: TagSchema =
                    serde_json::from_value(Value::Object(object(&args, "schema")?.clone()))
                        .map_err(|e| Ended::Misuse(format!("schema: {e}")))?;
                let changed = client.frame.add_tag_schema(schema, None);
                Ok(json!({ "value": changed.await? }))
            }
            // Answers after everything the client reported before it: the
            // suite's way to know it has read every state an observer was in.
            "sync" => Ok(Value::Null),
            other => Err(Ended::Misuse(format!(
                "{other} is not an operation of this driver"
            ))),
        }
    }
}

impl Driver for Live {
    const OPERATIONS: &'static [&'static str] = &[
        "open",
        "close",
        "observe",
        "unobserve",
        "fresh",
        "invalidate",
        "markDelegate",
        "yieldDelegate",
        "anchoredText",
        "delete",
        "addEntityType",
        "addEntityTypes",
        "addTagSchema",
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

    async fn finish(self: Arc<Self>) {
        if let Ok(client) = self.client() {
            client.close().await;
        }
        let mut reporters = std::mem::take(&mut *locked(&self.reporters));
        while reporters.join_next().await.is_some() {}
    }
}

#[tokio::main]
async fn main() {
    serve(Live::default()).await;
}
