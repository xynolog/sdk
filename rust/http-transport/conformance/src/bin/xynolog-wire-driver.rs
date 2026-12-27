//! The Rust wire driver for the SDK conformance suite (protocol/conformance/sdk).
//! The suite starts it, sends it one operation per line on stdin and reads
//! what it did, and what it saw, one line at a time from stdout;
//! protocol/conformance/sdk/README.md is the protocol.
//!
//! It reaches the transport only as an application does, through what
//! `xynolog` and `xynolog-http-transport` export, so what the suite observes
//! is what a caller of the SDK gets.

use base64::Engine;
use base64::engine::general_purpose::STANDARD;
use bytes::Bytes;
use futures::StreamExt;
use serde_json::{Value, json};
use std::collections::{HashMap, VecDeque};
use std::path::{Component, Path, PathBuf};
use std::sync::{Arc, Mutex};
use std::time::Duration;
use tokio::sync::watch;
use tokio::task::JoinSet;
use xynolog::bus::{self, operation};
use xynolog::errors::XynologError;
use xynolog::transport::{BoxFuture, ContentTransport, GatewayOperations, ResourceHold, Transport};
use xynolog::types::{
    ByteSource, ConformanceDriverLine, ConformanceDriverLineErrorStream,
    ConformanceDriverLineFrame, ConformanceDriverLineFrameFrame, ConformanceDriverLineProgress,
    ConformanceDriverLineProgressProgress, ConformanceDriverLineState, PutAnchoredTextRequest,
    PutBinaryRequest, PutGivenTextRequest, PutMessageRequest, PutRepresentationRequest, ResourceId,
    UploadProgress, byte_source_of,
};
use xynolog::types::{ConnectionState, Envelope};
use xynolog_conformance_drivers::{
    Arguments, Driver, Ended, Running, continued, count, failure, flag, identifier, in_driver_span,
    locked, object, optional, optional_identifier, optional_text, read_timing, say, serve, text,
    texts, transport_row,
};
use xynolog_http_transport::content::HttpContentTransport;
use xynolog_http_transport::transport::{
    HttpTransport, HttpTransportConfig, TokenRefresher, TransportTiming,
};

struct Client {
    token: Arc<watch::Sender<Option<String>>>,
    transport: HttpTransport,
    content: HttpContentTransport,
}

/// The refresher a case's `renewals` give the client: each time it is asked,
/// the next of them, made the client's token as a session makes it; none
/// once they run out.
struct Renewals {
    tokens: Mutex<VecDeque<String>>,
    token: Arc<watch::Sender<Option<String>>>,
}

impl TokenRefresher for Renewals {
    fn refresh<'a>(&'a self, _: Option<&'a str>) -> BoxFuture<'a, Option<String>> {
        Box::pin(async move {
            let renewed = locked(&self.tokens).pop_front()?;
            self.token.send_replace(Some(renewed.clone()));
            Some(renewed)
        })
    }
}

#[derive(Default)]
struct Wire {
    client: Mutex<Option<Arc<Client>>>,
    /// The holds `subscribe-resource` took, per resource, newest last.
    held: Mutex<HashMap<String, Vec<ResourceHold>>>,
    /// The state last reported, and the tasks that report what the client
    /// observes.
    reported: Mutex<Option<ConnectionState>>,
    reporters: Mutex<JoinSet<()>>,
}

impl Wire {
    fn client(&self) -> Result<Arc<Client>, Ended> {
        locked(&self.client)
            .clone()
            .ok_or_else(|| Ended::Misuse("no transport is open".to_owned()))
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
        if locked(&self.client).is_some() {
            return Err(Ended::Misuse("a transport is already open".to_owned()));
        }
        let mut transport_timing = TransportTiming::default();
        read_timing(args, |stated, row| {
            transport_row(&mut transport_timing, stated, row)
        })?;
        let (token, tokens) = watch::channel(Some(text(args, "token")?.to_owned()));
        let token = Arc::new(token);
        let refresher: Option<Arc<dyn TokenRefresher>> = match args.get("renewals") {
            None => None,
            Some(_) => Some(Arc::new(Renewals {
                tokens: Mutex::new(texts(args, "renewals")?.into()),
                token: token.clone(),
            })),
        };
        let transport = HttpTransport::new(HttpTransportConfig {
            base_url: text(args, "baseUrl")?.to_owned(),
            token: tokens,
            refresher,
            channels: texts(args, "channels")?,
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

        *locked(&self.client) = Some(Arc::new(Client {
            token,
            content: HttpContentTransport::new(&transport),
            transport,
        }));
        Ok(Value::Null)
    }

    fn listen(&self, args: &Arguments) -> Result<Value, Ended> {
        let channel = text(args, "channel")?.to_owned();
        let mut frames = self
            .client()?
            .transport
            .frames(&channel)
            .map_err(XynologError::from)?;
        locked(&self.reporters).spawn(async move {
            while let Some(delivered) = frames.next().await {
                match delivered {
                    Ok(Ok(frame)) => {
                        say(ConformanceDriverLine::Frame(ConformanceDriverLineFrame {
                            frame: ConformanceDriverLineFrameFrame {
                                channel: channel.clone(),
                                payload: Some(Value::Object(frame.bus_frame.payload)),
                                correlation_id: frame.bus_frame.correlation_id,
                                scope: frame.bus_frame.scope,
                                trace: frame.trace,
                            },
                        }));
                    }
                    // The suite's backend sends only frames BusFrame allows, and the driver's
                    // lines have none for a refusal: a frame the transport refused is its bug,
                    // which ends the driver.
                    Ok(Err(refusal)) => {
                        eprintln!(
                            "the transport refused a frame on {channel}: {}, at its `{}`",
                            refusal.reason.as_str(),
                            refusal.member
                        );
                        std::process::exit(1);
                    }
                    Err(lagged) => eprintln!("listening to {channel}: {lagged}"),
                }
            }
        });
        Ok(Value::Null)
    }

    async fn operation(
        self: &Arc<Self>,
        running: &Running,
        id: u64,
        op: &str,
        args: Arguments,
    ) -> Result<Value, Ended> {
        match op {
            "open" => self.open(&args),
            "close" => match self.client() {
                Ok(client) => {
                    client.transport.close().await;
                    Ok(Value::Null)
                }
                Err(misuse) => Err(misuse),
            },
            "set-token" => self.client().and_then(|client| {
                client
                    .token
                    .send_replace(Some(text(&args, "token")?.to_owned()));
                Ok(Value::Null)
            }),
            "listen" => self.listen(&args),
            "subscribe-resource" => self.client().and_then(|client| {
                let resource: ResourceId = identifier(&args, "resource")?;
                locked(&self.held)
                    .entry(resource.to_string())
                    .or_default()
                    .push(client.transport.subscribe_to_resource(&resource));
                Ok(Value::Null)
            }),
            "release-resource" => text(&args, "resource").and_then(|resource| {
                locked(&self.held)
                    .get_mut(resource)
                    .and_then(Vec::pop)
                    .map(|_| Value::Null)
                    .ok_or_else(|| Ended::Misuse(format!("nothing holds {resource}")))
            }),
            "emit" => self.emit(&args).await,
            "request" => self.request(&args).await,
            "abandon" => count(&args, "request").and_then(|request| {
                if running.abandon(request) {
                    Ok(Value::Null)
                } else {
                    Err(Ended::Misuse("no such request is unsettled".to_owned()))
                }
            }),
            "put" => self.put(&args, None, Given::Stated).await,
            "upload" => self.put(&args, Some(id), Given::Stated).await,
            "upload-unsized" => self.put(&args, Some(id), Given::Unstated).await,
            "upload-held" => self.put(&args, Some(id), Given::Held).await,
            "resize-held" => resize_held(&args),
            "put-representation" => self.put_representation(&args).await,
            "put-anchored-text" => self.put_anchored_text(&args).await,
            "put-message" => self.put_message(&args).await,
            "put-given-text" => self.put_given_text(&args).await,
            "get" => self.get(&args, false).await,
            "get-stream" => self.get(&args, true).await,
            "graph" => self.graph(&args).await,
            "annotations" => self.annotations(&args).await,
            "conversation" => self.conversation(&args).await,
            "conversation-run" => self.conversation_run(&args).await,
            "health" | "status" | "current-user" | "media-url" | "protected-resource-metadata" => {
                self.gateway(op, &args).await
            }
            // Answers after everything the transport reported before it: the
            // suite's way to know it has read every state the connection was in.
            "sync" => {
                if let Ok(client) = self.client() {
                    self.report(*client.transport.state().borrow());
                }
                Ok(Value::Null)
            }
            other => Err(Ended::Misuse(format!(
                "{other} is not an operation of this driver"
            ))),
        }
    }

    async fn emit(&self, args: &Arguments) -> Result<Value, Ended> {
        let client = self.client()?;
        let envelope = Envelope {
            correlation_id: optional_text(args, "correlationId")?,
            scope: optional_identifier(args, "scope")?,
        };
        let emitted = client.transport.emit(
            text(args, "channel")?,
            object(args, "payload")?.clone(),
            envelope,
        );
        // Given `continuing`, the emit is made in a span `caller` of that
        // trace, and given `child` as well, in caller's child `callee`.
        let subscribers = match (optional_text(args, "continuing")?, flag(args, "child")?) {
            (None, false) => emitted.await,
            (None, true) => {
                return Err(Ended::Misuse(
                    "child is a child of the span continuing opens".to_owned(),
                ));
            }
            (Some(traceparent), false) => continued(&traceparent, "caller", emitted).await,
            (Some(traceparent), true) => {
                continued(&traceparent, "caller", in_driver_span("callee", emitted)).await
            }
        }?;
        Ok(match subscribers {
            Some(subscribers) => json!({ "subscribers": subscribers }),
            None => json!({}),
        })
    }

    async fn request(&self, args: &Arguments) -> Result<Value, Ended> {
        let client = self.client()?;
        let name = text(args, "operation")?;
        let operation = operation(name)
            .ok_or_else(|| Ended::Misuse(format!("{name} is not an operation of the registry")))?;
        let response = bus::request(
            &client.transport,
            operation,
            object(args, "payload")?.clone(),
            Duration::from_millis(count(args, "timeoutMs")?),
        )
        .await?;
        Ok(match response {
            Some(response) => json!({ "response": response }),
            None => json!({}),
        })
    }

    /// An upload, its bytes given as `given` says. With `reporting`, the id
    /// of its operation, its progress is reported as it is sent.
    async fn put(
        &self,
        args: &Arguments,
        reporting: Option<u64>,
        given: Given,
    ) -> Result<Value, Ended> {
        let client = self.client()?;
        let bytes = decoded(args)?;
        let request = PutBinaryRequest {
            name: text(args, "name")?.to_owned(),
            file: match given {
                Given::Stated => byte_source_of(bytes),
                Given::Held => {
                    let file = held_file(args)?;
                    write_held(&file, &bytes);
                    ByteSource::Held(file)
                }
                Given::Unstated => ByteSource::Produced {
                    open: Arc::new(move || {
                        Box::pin(futures::stream::once(std::future::ready(Ok(Bytes::from(
                            bytes.clone(),
                        )))))
                    }),
                    length: None,
                },
            },
            format: text(args, "format")?.to_owned(),
            storage_uri: text(args, "storageUri")?.to_owned(),
            entity_types: match args.get("entityTypes") {
                None => None,
                Some(_) => Some(texts(args, "entityTypes")?),
            },
            language: optional_text(args, "language")?,
            representations: match args.get("representations") {
                None => None,
                Some(_) => Some(representations(args)?),
            },
            source_annotation_id: optional_identifier(args, "sourceAnnotationId")?,
            source_resource_id: optional_identifier(args, "sourceResourceId")?,
            generation_prompt: optional_text(args, "generationPrompt")?,
            originated_from: optional(args, "originatedFrom")?,
            instrument: optional(args, "instrument")?,
            job_id: optional_identifier(args, "jobId")?,
            attempt: optional(args, "attempt")?,
            is_draft: args.get("isDraft").map(|value| value == &Value::Bool(true)),
            clone_token: None,
            archive_original: None,
        };
        let mut upload = client.content.put_binary(request);
        if let Some(id) = reporting {
            while let Some(report) = upload.next().await {
                // The driver protocol reports the bytes sent: the upload's
                // start and its end are its answer's.
                if let UploadProgress::Progress(progress) = report {
                    say(ConformanceDriverLine::Progress(
                        ConformanceDriverLineProgress {
                            progress: ConformanceDriverLineProgressProgress {
                                upload: id,
                                bytes_uploaded: progress.bytes_uploaded,
                                total_bytes: progress.total_bytes,
                            },
                        },
                    ));
                }
            }
        }
        let created = upload.await?;
        Ok(json!({ "resourceId": created.resource_id }))
    }

    async fn put_representation(&self, args: &Arguments) -> Result<Value, Ended> {
        let client = self.client()?;
        let added = client
            .content
            .put_representation(
                &identifier::<ResourceId>(args, "resource")?,
                representation(args)?,
            )
            .await?;
        serde_json::to_value(added)
            .map_err(|e| Ended::Misuse(format!("the representation does not serialize: {e}")))
    }

    async fn put_anchored_text(&self, args: &Arguments) -> Result<Value, Ended> {
        let client = self.client()?;
        let added = client
            .content
            .put_anchored_text(
                &identifier::<ResourceId>(args, "resource")?,
                PutAnchoredTextRequest {
                    replaces: optional_text(args, "replaces")?,
                    job_id: optional_identifier(args, "jobId")?,
                    attempt: optional(args, "attempt")?,
                    language: optional_text(args, "language")?,
                    instrument: optional(args, "instrument")?,
                    ..PutAnchoredTextRequest::new(
                        byte_source_of(decoded(args)?),
                        text(args, "contentChecksum")?,
                    )
                },
            )
            .await?;
        serde_json::to_value(added)
            .map_err(|e| Ended::Misuse(format!("the representation does not serialize: {e}")))
    }

    async fn put_message(&self, args: &Arguments) -> Result<Value, Ended> {
        let client = self.client()?;
        let request = PutMessageRequest {
            prior_turn_id: optional_identifier(args, "priorTurnId")?,
            run_id: optional_identifier(args, "runId")?,
            instrument: optional(args, "instrument")?,
            ..PutMessageRequest::new(
                text(args, "name")?,
                byte_source_of(decoded(args)?),
                text(args, "format")?,
            )
        };
        let created = client
            .content
            .put_message(
                &identifier(args, "conversation")?,
                &identifier(args, "turn")?,
                request,
            )
            .await?;
        Ok(json!({ "resourceId": created.resource_id }))
    }

    async fn put_given_text(&self, args: &Arguments) -> Result<Value, Ended> {
        let client = self.client()?;
        let created = client
            .content
            .put_given_text(PutGivenTextRequest {
                made_as: serde_json::from_value(Value::from(text(args, "madeAs")?))
                    .map_err(|e| Ended::Misuse(format!("madeAs: {e}")))?,
                file: byte_source_of(decoded(args)?),
            })
            .await?;
        Ok(json!({ "resourceId": created.resource_id }))
    }

    async fn conversation(&self, args: &Arguments) -> Result<Value, Ended> {
        let client = self.client()?;
        let conversation = client
            .content
            .get_conversation(&identifier(args, "conversation")?)
            .await?;
        serde_json::to_value(conversation)
            .map_err(|e| Ended::Misuse(format!("the conversation does not serialize: {e}")))
    }

    async fn conversation_run(&self, args: &Arguments) -> Result<Value, Ended> {
        let client = self.client()?;
        let run = client
            .content
            .get_conversation_run(
                &identifier(args, "conversation")?,
                &identifier(args, "run")?,
            )
            .await?;
        serde_json::to_value(run)
            .map_err(|e| Ended::Misuse(format!("the run does not serialize: {e}")))
    }

    async fn get(&self, args: &Arguments, as_stream: bool) -> Result<Value, Ended> {
        let client = self.client()?;
        let resource: ResourceId = identifier(args, "resource")?;
        let checksum = optional_text(args, "checksum")?;
        let checksum = checksum.as_deref();
        let (content_type, bytes) = if as_stream {
            let mut stream = client
                .content
                .get_binary_stream(&resource, checksum)
                .await?;
            let mut bytes = Vec::new();
            while let Some(read) = stream.stream.next().await {
                bytes.extend_from_slice(&read?);
            }
            (stream.content_type, bytes)
        } else {
            let content = client.content.get_binary(&resource, checksum).await?;
            (content.content_type, content.data.0.to_vec())
        };
        Ok(json!({ "contentType": content_type, "bytes": STANDARD.encode(bytes) }))
    }

    async fn graph(&self, args: &Arguments) -> Result<Value, Ended> {
        let client = self.client()?;
        let graph = client
            .content
            .get_resource_graph(&identifier::<ResourceId>(args, "resource")?)
            .await?;
        serde_json::to_value(graph)
            .map_err(|e| Ended::Misuse(format!("the description does not serialize: {e}")))
    }

    async fn annotations(&self, args: &Arguments) -> Result<Value, Ended> {
        let client = self.client()?;
        let annotations = client
            .content
            .get_annotations(&identifier::<ResourceId>(args, "resource")?)
            .await?;
        serde_json::to_value(annotations)
            .map_err(|e| Ended::Misuse(format!("the annotations do not serialize: {e}")))
    }

    async fn gateway(&self, op: &str, args: &Arguments) -> Result<Value, Ended> {
        let client = self.client()?;
        let gateway = &client.transport;
        let answered = match op {
            "health" => serde_json::to_value(gateway.health_check().await?),
            "status" => serde_json::to_value(gateway.get_status().await?),
            "current-user" => serde_json::to_value(gateway.get_current_user().await?),
            "media-url" => {
                let resource: ResourceId = identifier(args, "resource")?;
                let checksum = text(args, "checksum")?;
                serde_json::to_value(gateway.get_media_url(&resource, checksum).await?)
            }
            _ => serde_json::to_value(gateway.get_protected_resource_metadata().await?),
        };
        answered.map_err(|e| Ended::Misuse(format!("{op} answered what does not serialize: {e}")))
    }
}

/// How an upload's bytes are given: produced, their length stated or not,
/// or held, in a file the driver keeps.
enum Given {
    Stated,
    Unstated,
    Held,
}

/// The operation's `bytes`.
fn decoded(args: &Arguments) -> Result<Vec<u8>, Ended> {
    STANDARD
        .decode(text(args, "bytes")?)
        .map_err(|e| Ended::Misuse(format!("bytes is not base64: {e}")))
}

/// The operation's `representations`: a resource's further files.
fn representations(args: &Arguments) -> Result<Vec<PutRepresentationRequest>, Ended> {
    args.get("representations")
        .and_then(Value::as_array)
        .ok_or_else(|| Ended::Misuse("representations must be a list".to_owned()))?
        .iter()
        .map(|stated| {
            representation(
                stated.as_object().ok_or_else(|| {
                    Ended::Misuse("a representation must be an object".to_owned())
                })?,
            )
        })
        .collect()
}

/// The file beside a resource's display that `args` state, given as a source
/// that states its length.
fn representation(args: &Arguments) -> Result<PutRepresentationRequest, Ended> {
    Ok(PutRepresentationRequest {
        file: byte_source_of(decoded(args)?),
        format: text(args, "format")?.to_owned(),
        rel: serde_json::from_value(Value::from(text(args, "rel")?))
            .map_err(|e| Ended::Misuse(format!("rel: {e}")))?,
        storage_uri: text(args, "storageUri")?.to_owned(),
        language: optional_text(args, "language")?,
        instrument: optional(args, "instrument")?,
    })
}

/// The directory the driver keeps its held files in, its own by its
/// process's id.
fn held_directory() -> PathBuf {
    std::env::temp_dir().join(format!("xynolog-wire-driver-{}", std::process::id()))
}

/// The held file the operation's `file` names, in the driver's directory.
fn held_file(args: &Arguments) -> Result<PathBuf, Ended> {
    let name = text(args, "file")?;
    let mut components = Path::new(name).components();
    match (components.next(), components.next()) {
        (Some(Component::Normal(_)), None) => Ok(held_directory().join(name)),
        _ => Err(Ended::Misuse(format!("file {name:?} is not a file's name"))),
    }
}

/// Writes `bytes` in place of what the held file `file` holds. The driver
/// cannot go on without its own files: a write that fails ends it.
fn write_held(file: &Path, bytes: &[u8]) {
    if let Err(failed) =
        std::fs::create_dir_all(held_directory()).and_then(|()| std::fs::write(file, bytes))
    {
        eprintln!("the driver could not write {}: {failed}", file.display());
        std::process::exit(1);
    }
}

/// `resize-held`: the bytes of a file an `upload-held` wrote, in place of
/// what it holds.
fn resize_held(args: &Arguments) -> Result<Value, Ended> {
    let file = held_file(args)?;
    if !file.is_file() {
        return Err(Ended::Misuse(format!(
            "no upload-held wrote {}",
            text(args, "file")?
        )));
    }
    write_held(&file, &decoded(args)?);
    Ok(Value::Null)
}

impl Driver for Wire {
    const OPERATIONS: &'static [&'static str] = &[
        "open",
        "close",
        "set-token",
        "listen",
        "subscribe-resource",
        "release-resource",
        "emit",
        "request",
        "abandon",
        "put",
        "upload",
        "upload-unsized",
        "upload-held",
        "resize-held",
        "put-representation",
        "put-anchored-text",
        "put-message",
        "put-given-text",
        "get",
        "get-stream",
        "graph",
        "annotations",
        "conversation",
        "conversation-run",
        "health",
        "status",
        "current-user",
        "media-url",
        "protected-resource-metadata",
        "sync",
    ];

    async fn run(
        self: Arc<Self>,
        running: Arc<Running>,
        id: u64,
        op: String,
        args: Arguments,
    ) -> Result<Value, Ended> {
        self.operation(&running, id, &op, args).await
    }

    async fn finish(self: Arc<Self>) {
        let client = locked(&self.client).clone();
        if let Some(client) = client {
            client.transport.close().await;
        }
        let mut reporters = std::mem::take(&mut *locked(&self.reporters));
        while reporters.join_next().await.is_some() {}
        // Its held files are its own, and go with it; a directory never
        // made has nothing to remove.
        let _ = std::fs::remove_dir_all(held_directory());
    }
}

#[tokio::main]
async fn main() {
    serve(Wire::default()).await;
}
