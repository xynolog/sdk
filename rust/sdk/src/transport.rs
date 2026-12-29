//! The transport contract (protocol/contract/TRANSPORT-CONTRACT.md): what a
//! client needs of whatever carries the bus, the bytes and the gateway's own
//! answers. Three traits, each usable as a trait object, so a client holds
//! them without naming what carries them:
//!
//! - `Transport`: the bus. An emit out, frames in, the connection's state,
//!   the failures it met, the resource scopes it holds and the replies it
//!   awaits.
//! - `ContentTransport`: bytes, which never ride the bus, a resource's
//!   description, and a conversation and its runs.
//! - `GatewayOperations`: what a gateway answers for itself. A transport with
//!   no gateway behind it does not implement it.
//!
//! Two kinds of thing are observed here, and they behave differently for a
//! reader that falls behind. An **event stream** (`Frames`, `Failures`) is a
//! sequence: a reader is given every item, and one that fell too far behind
//! is told how many it missed (`Lagged`), never left with a silent gap. A
//! **state** (`state()`) is what is true now: a reader always holds the
//! current value, and may see a run of changes as the latest one.

use crate::errors::{BusRequestError, BusRequestErrorCode, TransportError};
use crate::event_bus::EventBus;
use crate::kept_for_first_reader::KeptForFirstReader;
use crate::locked;
use crate::required::{fault_of, schema};
use crate::types::ConnectionState;
use crate::types::ResourceRepresentationStream;
use crate::types::{
    AddRepresentationResponse, AnchoredTextAnswer, Conversation, ConversationRunDetail,
    CreateResourceResponse, GetAnnotationsResponse, GetResourceResponse, HealthResponse, MediaUrl,
    ProtectedResourceMetadata, PutAnchoredTextRequest, PutBinaryRequest, PutGivenTextRequest,
    PutMessageRequest, PutRepresentationRequest, ResourceRepresentation, StatusResponse,
    UploadProgress, UploadProgressFinished, UserResponse,
};
use crate::types::{BusFrame, Envelope, Fault, FrameRefusal, Schema, TraceCarrier};
use crate::types::{ConversationId, ResourceId, RunId, TurnId};
use futures_core::Stream;
use serde_json::{Map, Value};
use std::collections::HashMap;
use std::fmt;
use std::future::{Future, IntoFuture};
use std::pin::Pin;
use std::sync::{Arc, Mutex};
use std::task::{Context, Poll};
use tokio::sync::{broadcast, mpsc, oneshot, watch};
use tokio_stream::wrappers::BroadcastStream;
use tokio_stream::wrappers::errors::BroadcastStreamRecvError;

/// A future a trait object can return.
pub type BoxFuture<'a, T> = Pin<Box<dyn Future<Output = T> + Send + 'a>>;

/// How many items of one event stream a reader may fall behind before it
/// misses some.
pub const STREAM_BACKLOG: usize = 1024;

// ── The connection ──────────────────────────────────────────────────────

include!("generated/connection_states.rs");

// ── Frames ──────────────────────────────────────────────────────────────

/// Where on the stream a frame was delivered: the resource scope it came
/// on, and the id the stream gave it. An id `LastEventIds` holds in the
/// scope (`crate::resume::is_place`) is the scope's place, which a
/// client notes once it has taken the frame in (`crate::resume`).
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct StreamId {
    pub scope: ResourceId,
    pub event_id: String,
}

/// A frame as a transport delivers it: the frame as BusFrame states it, the
/// trace it is delivered in (Protocol's `Delivered.trace`: its recorded
/// `bus.recv` span's, else the one it carried, else none), and where on the
/// stream it was delivered, when the stream gave it an id on a resource's
/// scope. The
/// payload carries no routing and no trace. A frame a transport publishes
/// into a client's own bus keeps its `trace` and its `stream_id`, though it
/// is published there globally.
#[derive(Debug, Clone, PartialEq)]
pub struct Frame {
    pub bus_frame: BusFrame,
    pub trace: Option<TraceCarrier>,
    pub stream_id: Option<StreamId>,
}

/// Said as "a frame on" the channel " is not that channel's: " and the fault.
impl fmt::Display for FrameRefusal {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        let fault = Fault {
            member: self.member.clone(),
            reason: self.reason,
        };
        write!(
            f,
            "a frame on {} is not that channel's: {fault}",
            self.channel
        )
    }
}

impl FrameRefusal {
    /// The refusal of `frame`, which names its readers on `channel` in
    /// `scope`, for its first fault as BusFrame; `None` when the table of
    /// what BusFrame requires finds none, and `frame` is then what a reader
    /// reads of it (`fault_said`).
    pub fn of(
        frame: &mut Value,
        channel: String,
        scope: Option<ResourceId>,
    ) -> Option<FrameRefusal> {
        let fault = fault_of(schema(BusFrame::NAME), frame)?;
        Some(FrameRefusal {
            channel,
            member: fault.member,
            reason: fault.reason,
            payload: frame.get("payload").cloned(),
            scope,
            correlation_id: correlation_in(frame),
        })
    }
}

/// The correlation id `frame` carries, when it carries one BusFrame allows,
/// whatever else is wrong with it.
fn correlation_in(frame: &Value) -> Option<String> {
    let id = frame.get("correlationId")?;
    let Some((_, allowed)) = schema(BusFrame::NAME)
        .members
        .iter()
        .find(|(name, _)| *name == "correlationId")
    else {
        panic!("BusFrame names no correlationId");
    };
    match fault_of(allowed, &mut id.clone()) {
        None => id.as_str().map(str::to_owned),
        Some(_) => None,
    }
}

/// A reader of an event stream fell behind and missed this many items. On a
/// channel that carries events of the record this is a gap: an unknown set
/// of events was missed, and what was built from them is read again.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub struct Lagged(pub u64);

impl fmt::Display for Lagged {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        write!(f, "a reader fell behind and missed {} items", self.0)
    }
}

impl std::error::Error for Lagged {}

/// An event stream over a broadcast: every item sent after it was taken, in
/// order, a `Lagged` in place of the ones a slow reader missed, and its end
/// when the sender is gone.
pub struct Events<T> {
    inner: BroadcastStream<T>,
}

impl<T: Clone + Send + 'static> Events<T> {
    pub fn new(receiver: broadcast::Receiver<T>) -> Events<T> {
        Events {
            inner: BroadcastStream::new(receiver),
        }
    }

    /// The next item; `None` when the stream has ended.
    pub async fn next(&mut self) -> Option<Result<T, Lagged>> {
        std::future::poll_fn(|cx| Pin::new(&mut *self).poll_next(cx)).await
    }
}

impl<T: Clone + Send + 'static> Stream for Events<T> {
    type Item = Result<T, Lagged>;

    fn poll_next(mut self: Pin<&mut Self>, cx: &mut Context<'_>) -> Poll<Option<Self::Item>> {
        Pin::new(&mut self.inner).poll_next(cx).map(|item| {
            item.map(|received| {
                received.map_err(|BroadcastStreamRecvError::Lagged(missed)| Lagged(missed))
            })
        })
    }
}

/// The frames delivered on one channel, and in place of each frame refused
/// that names its readers there, its refusal.
pub type Frames = Events<Result<Frame, FrameRefusal>>;
/// The failures a transport met: what a server refused, what the gateway
/// never answered, and each line its stream carried that names no reader.
/// Each is reported here as it is returned to its caller.
pub type Failures = Events<TransportError>;
/// Told each failure a transport meets, within the transport's telling of it
/// (`Transport::tell_failures_to`).
pub type FailureListener = Box<dyn Fn(&TransportError) + Send + Sync>;

/// A transport's failures, from its making: each one reported is told to
/// each listener (`Transport::tell_failures_to`), then said to each reader
/// (`Transport::failures`). The first listener or reader taken hears the
/// latest `ERRORS_KEPT_FOR_FIRST_READER_COUNT` reported before it came, in
/// order, the oldest dropped beyond that; each later one, what is reported
/// from then on. Dropped, it ends each reader's stream, and what is still
/// kept is dropped with it.
pub struct FailureStream {
    said: KeptForFirstReader<TransportError>,
    listeners: Vec<FailureListener>,
}

impl Default for FailureStream {
    fn default() -> FailureStream {
        FailureStream {
            said: KeptForFirstReader::new(),
            listeners: Vec::new(),
        }
    }
}

impl FailureStream {
    pub fn new() -> FailureStream {
        FailureStream::default()
    }

    /// A reader: taken first, it hears what is kept, then each failure
    /// reported after; taken later, each reported from now on.
    pub fn listen(&self) -> Failures {
        self.said.read()
    }

    /// Tell `listener` each failure reported from now on, as it is reported.
    /// Taken first, it is told at once what is kept.
    pub fn tell_to(&mut self, listener: FailureListener) {
        for kept in self.said.take_kept() {
            listener(&kept);
        }
        self.listeners.push(listener);
    }

    /// Report `error`: to each listener, then to each reader.
    pub fn report(&self, error: &TransportError) {
        for listener in &self.listeners {
            listener(error);
        }
        self.said.say(error.clone());
    }
}

/// The sender of one channel's broadcast: its frames, and the refusals
/// delivered in their place.
pub(crate) type Broadcast = broadcast::Sender<Result<Frame, FrameRefusal>>;

/// Who a hub delivers to: the client's own buses, and each channel's readers.
struct Readers {
    buses: Vec<Arc<EventBus>>,
    channels: HashMap<String, Broadcast>,
}

/// The frames of every channel anybody listens to, a broadcast per channel:
/// a reader of one channel falls behind only on that channel's traffic; the
/// buses each frame is published into; and the requests that await a reply.
/// What a transport delivers goes through one of these.
///
/// A reply is given to the buses and the readers first, and then to the
/// request that awaits it. So what a request's caller publishes on its
/// client's bus, once it is answered, is heard after the reply it was
/// answered with.
pub struct FrameHub {
    router: Arc<ReplyRouter>,
    /// `None` once closed.
    readers: Mutex<Option<Readers>>,
}

impl FrameHub {
    /// A hub nobody reads yet, which hands `router` the replies its requests
    /// await.
    pub fn new(router: Arc<ReplyRouter>) -> FrameHub {
        FrameHub {
            router,
            readers: Mutex::new(Some(Readers {
                buses: Vec::new(),
                channels: HashMap::new(),
            })),
        }
    }

    /// Publish into `bus` every frame delivered from now on, and every
    /// refusal. A closed hub publishes nothing.
    pub fn bridge_into(&self, bus: Arc<EventBus>) {
        if let Some(readers) = locked(&self.readers).as_mut() {
            readers.buses.push(bus);
        }
    }

    /// The frames delivered on `channel` from now on. Of a closed hub, a
    /// stream that has ended.
    pub fn frames(&self, channel: &str) -> Frames {
        match locked(&self.readers).as_mut() {
            Some(readers) => Events::new(
                readers
                    .channels
                    .entry(channel.to_owned())
                    .or_insert_with(|| broadcast::channel(STREAM_BACKLOG).0)
                    .subscribe(),
            ),
            None => Events::new(broadcast::channel(1).1),
        }
    }

    /// Deliver a frame, or the refusal of one: to the buses, to its channel's
    /// readers, and then to the request that awaits it. How many readers its
    /// channel had.
    pub fn deliver(&self, carried: Result<Frame, FrameRefusal>) -> usize {
        let heard = match locked(&self.readers).as_mut() {
            Some(readers) => readers.give(&carried),
            None => return 0,
        };
        self.router.route(carried);
        heard
    }

    /// End every stream taken from this hub, and every one taken later.
    pub fn close(&self) {
        *locked(&self.readers) = None;
    }
}

impl Readers {
    fn give(&mut self, carried: &Result<Frame, FrameRefusal>) -> usize {
        for bus in &self.buses {
            publish(bus, carried);
        }
        let channel = match carried {
            Ok(frame) => &frame.bus_frame.channel,
            Err(refusal) => &refusal.channel,
        };
        let Some(sender) = self.channels.get(channel) else {
            return 0;
        };
        if sender.receiver_count() == 0 {
            self.channels.remove(channel);
            return 0;
        }
        sender.send(carried.clone()).unwrap_or(0)
    }
}

/// Publish into a client's own bus what its transport delivers: globally, a
/// frame in the trace it is delivered in and with where on the stream it was
/// delivered. Its client notes the place once it has taken the frame in
/// (`crate::resume`).
fn publish(bus: &EventBus, carried: &Result<Frame, FrameRefusal>) {
    match carried {
        Ok(frame) => bus.emit_frame(Frame {
            bus_frame: BusFrame {
                scope: None,
                ..frame.bus_frame.clone()
            },
            ..frame.clone()
        }),
        Err(refusal) => bus.emit_refusal(FrameRefusal {
            scope: None,
            ..refusal.clone()
        }),
    };
}

// ── Replies ─────────────────────────────────────────────────────────────

struct Awaited {
    channels: Vec<String>,
    reply: oneshot::Sender<Result<Frame, FrameRefusal>>,
}

/// The replies a transport's requests still await. A reply is routed here by
/// its correlation id to the one request that awaits it, on a channel of its
/// own, so no amount of other traffic can cost a request its reply; and the
/// ids here are what a wire transport names when it opens a stream, so a
/// reply published while the stream was down is sent again.
pub struct ReplyRouter {
    /// `None` once closed.
    awaited: Mutex<Option<HashMap<String, Awaited>>>,
}

impl ReplyRouter {
    pub fn new() -> Arc<ReplyRouter> {
        Arc::new(ReplyRouter {
            awaited: Mutex::new(Some(HashMap::new())),
        })
    }

    /// Await the reply to `correlation_id` on one of `reply_channels`, until
    /// the returned `PendingReply` is dropped.
    pub fn track(self: &Arc<Self>, correlation_id: &str, reply_channels: &[&str]) -> PendingReply {
        let (reply, receiver) = oneshot::channel();
        if let Some(awaited) = locked(&self.awaited).as_mut() {
            awaited.insert(
                correlation_id.to_owned(),
                Awaited {
                    channels: reply_channels.iter().map(|c| (*c).to_owned()).collect(),
                    reply,
                },
            );
        }
        PendingReply {
            router: self.clone(),
            correlation_id: correlation_id.to_owned(),
            receiver,
        }
    }

    /// Hand a frame, or the refusal of one, to the request that awaits it,
    /// if one does: the one its correlation id names, on a channel of its
    /// reply's.
    fn route(&self, carried: Result<Frame, FrameRefusal>) {
        let (correlation_id, channel) = match &carried {
            Ok(frame) => (&frame.bus_frame.correlation_id, &frame.bus_frame.channel),
            Err(refusal) => (&refusal.correlation_id, &refusal.channel),
        };
        let Some(correlation_id) = correlation_id else {
            return;
        };
        let mut awaited = locked(&self.awaited);
        let Some(awaited) = awaited.as_mut() else {
            return;
        };
        if awaited
            .get(correlation_id)
            .is_some_and(|a| a.channels.contains(channel))
            && let Some(request) = awaited.remove(correlation_id)
        {
            let _ = request.reply.send(carried);
        }
    }

    /// The correlation ids still awaited, in name order.
    pub fn awaited(&self) -> Vec<String> {
        let mut ids: Vec<String> = locked(&self.awaited)
            .as_ref()
            .map(|awaited| awaited.keys().cloned().collect())
            .unwrap_or_default();
        ids.sort();
        ids
    }

    /// End every wait: each request still pending learns no reply will come.
    pub fn close(&self) {
        *locked(&self.awaited) = None;
    }
}

/// A reply a request awaits. Dropping it stops the wait: the transport names
/// the reply no more, and one that comes anyway reaches nobody.
pub struct PendingReply {
    router: Arc<ReplyRouter>,
    correlation_id: String,
    receiver: oneshot::Receiver<Result<Frame, FrameRefusal>>,
}

impl PendingReply {
    /// The reply, or the refusal of the frame that carried it; `None` when
    /// the transport closed before either came.
    pub async fn frame(&mut self) -> Option<Result<Frame, FrameRefusal>> {
        (&mut self.receiver).await.ok()
    }
}

impl Drop for PendingReply {
    fn drop(&mut self) {
        if let Some(awaited) = locked(&self.router.awaited).as_mut() {
            awaited.remove(&self.correlation_id);
        }
    }
}

// ── Scopes ──────────────────────────────────────────────────────────────

/// One hold on a resource's scope (`Transport::subscribe_to_resource`),
/// let go when it is dropped.
pub struct ResourceHold {
    release: Option<Box<dyn FnOnce() + Send + Sync>>,
}

impl ResourceHold {
    pub fn new(release: impl FnOnce() + Send + Sync + 'static) -> ResourceHold {
        ResourceHold {
            release: Some(Box::new(release)),
        }
    }
}

impl Drop for ResourceHold {
    fn drop(&mut self) {
        if let Some(release) = self.release.take() {
            release();
        }
    }
}

// ── Transport ───────────────────────────────────────────────────────────

/// The bus, over whatever carries it.
pub trait Transport: Send + Sync + 'static {
    /// What the transport speaks to: an origin over HTTP, an opaque name for
    /// one with no wire.
    fn base_url(&self) -> &str;

    /// Send one frame. Resolves when it has been accepted, with the number of
    /// subscribers it reached, or with `None` when there is no count: an
    /// absent count is never a zero.
    fn emit<'a>(
        &'a self,
        channel: &'a str,
        payload: Map<String, Value>,
        envelope: Envelope,
    ) -> BoxFuture<'a, Result<Option<u64>, TransportError>>;

    /// The frames delivered on `channel` from now on, and the refusal of each
    /// frame refused that names its readers there. Refused, as
    /// `bus.unsubscribed`, for a channel this transport can never deliver.
    fn frames(&self, channel: &str) -> Result<Frames, BusRequestError>;

    /// Whether the transport's stream delivers `channel` globally: whether a
    /// reply published there can reach this client.
    fn is_subscribed(&self, channel: &str) -> bool;

    /// Take one hold on a resource's scope. The scope is on the stream from
    /// its first hold to its last release; holds are counted per resource.
    fn subscribe_to_resource(&self, resource_id: &ResourceId) -> ResourceHold;

    /// The connection's state: the current value, and each change after it.
    fn state(&self) -> watch::Receiver<ConnectionState>;

    /// The failures the transport meets, and each line its stream carried
    /// that names no reader. The first listener taken, here or by
    /// `tell_failures_to`, hears the latest
    /// `ERRORS_KEPT_FOR_FIRST_READER_COUNT` met before it came, in order;
    /// each later one, those met from then on. A `FailureStream` keeps them
    /// so.
    fn failures(&self) -> Failures;

    /// Tell `listener` each failure `failures` reports, within the telling:
    /// before the call that met it returns, so in the order they were met.
    /// Taken first, it is told at once the latest
    /// `ERRORS_KEPT_FOR_FIRST_READER_COUNT` met before it came. It is held
    /// until the transport closes, and told under the transport's own lock,
    /// so it must not call back into the transport.
    fn tell_failures_to(&self, listener: FailureListener);

    /// Await the reply to `correlation_id` on one of `reply_channels`. A
    /// request calls this before it emits, so its reply cannot arrive
    /// unawaited.
    fn track_reply(&self, correlation_id: &str, reply_channels: &[&str]) -> PendingReply;

    /// Publish into `bus` every frame this transport delivers, and the
    /// refusal of every frame it refuses that names its readers. The bus is
    /// its client's: a transport never constructs or replaces one.
    fn bridge_into(&self, bus: Arc<EventBus>);

    /// Stop: the state becomes `Closed`, every stream ends, and every request
    /// still pending fails as closed. Closing twice is closing once.
    fn close(&self) -> BoxFuture<'_, ()>;
}

/// The refusal a transport gives for a channel it can never deliver.
pub fn unsubscribed(channel: &str) -> BusRequestError {
    BusRequestError::new(
        BusRequestErrorCode::Unsubscribed,
        format!(
            "Transport is not subscribed to {channel}: a frame on it can never arrive on this connection. Add the channel to this client's channels."
        ),
    )
}

// ── Content ─────────────────────────────────────────────────────────────

/// An upload in flight. As a stream it gives what the upload reports as it
/// goes, and ends when the upload has; awaited, it gives `T`, what the
/// knowledge base answered. Dropped, it is cancelled: nothing more is sent.
///
/// As a stream, it reports `started` with the upload's size before any bytes
/// are sent, `progress` as they are sent, and `finished` with the resource
/// made or added to, once the knowledge base has answered. Its size is the
/// bytes of all its files together, never the body around them, and is stated
/// when the source of each states its own. An upload that fails ends its
/// stream without `finished`, and awaiting it gives the failure.
pub struct Upload<T> {
    reports: mpsc::UnboundedReceiver<UploadProgress>,
    sending: Option<BoxFuture<'static, Result<(ResourceId, T), TransportError>>>,
    outcome: Option<Result<(ResourceId, T), TransportError>>,
    /// Whether the stream has given its last report.
    ended: bool,
}

impl<T> Upload<T> {
    /// An upload `sending` performs. Its transport sends `started` and each
    /// `progress` to the sender `reports` is the other end of. `sending`
    /// gives the resource the upload is of, which `finished` reports, and
    /// what awaiting the upload gives.
    pub fn new(
        reports: mpsc::UnboundedReceiver<UploadProgress>,
        sending: BoxFuture<'static, Result<(ResourceId, T), TransportError>>,
    ) -> Upload<T> {
        Upload {
            reports,
            sending: Some(sending),
            outcome: None,
            ended: false,
        }
    }

    fn drive(&mut self, cx: &mut Context<'_>) {
        if let Some(sending) = self.sending.as_mut()
            && let Poll::Ready(outcome) = sending.as_mut().poll(cx)
        {
            self.outcome = Some(outcome);
            self.sending = None;
        }
    }
}

impl<T: Unpin> Stream for Upload<T> {
    type Item = UploadProgress;

    fn poll_next(mut self: Pin<&mut Self>, cx: &mut Context<'_>) -> Poll<Option<Self::Item>> {
        self.drive(cx);
        if let Poll::Ready(Some(report)) = self.reports.poll_recv(cx) {
            return Poll::Ready(Some(report));
        }
        // What `sending` reported is given before what it answered.
        if self.sending.is_some() {
            return Poll::Pending;
        }
        let finished = match &self.outcome {
            Some(Ok((resource_id, _))) if !self.ended => Some(UploadProgress::Finished(
                UploadProgressFinished::new(resource_id.clone()),
            )),
            _ => None,
        };
        self.ended = true;
        Poll::Ready(finished)
    }
}

impl<T: Send + 'static> IntoFuture for Upload<T> {
    type Output = Result<T, TransportError>;
    type IntoFuture = BoxFuture<'static, Self::Output>;

    fn into_future(mut self) -> Self::IntoFuture {
        Box::pin(async move {
            std::future::poll_fn(|cx| {
                self.drive(cx);
                match self.outcome.take() {
                    Some(outcome) => Poll::Ready(outcome.map(|(_, answer)| answer)),
                    None => Poll::Pending,
                }
            })
            .await
        })
    }
}

/// Bytes, which never ride the bus, a resource's description as linked data,
/// its annotations, and a conversation and its runs.
pub trait ContentTransport: Send + Sync + 'static {
    /// Upload `request`'s bytes as a new resource's display, and its further
    /// files with it.
    fn put_binary(&self, request: PutBinaryRequest) -> Upload<CreateResourceResponse>;

    /// Upload one more file of a resource, beside its display.
    fn put_representation(
        &self,
        resource_id: &ResourceId,
        request: PutRepresentationRequest,
    ) -> Upload<AddRepresentationResponse>;

    /// Upload the anchored text of a content the resource's display has or had.
    fn put_anchored_text(
        &self,
        resource_id: &ResourceId,
        request: PutAnchoredTextRequest,
    ) -> Upload<AddRepresentationResponse>;

    /// Upload a message as a turn of a conversation: the turn's ids name the
    /// upload, so one sent again is the same turn.
    fn put_message(
        &self,
        conversation_id: &ConversationId,
        turn_id: &TurnId,
        request: PutMessageRequest,
    ) -> Upload<CreateResourceResponse>;

    /// Upload a text a model is given beside a conversation. The same text is
    /// one resource, whoever sends it.
    fn put_given_text(&self, request: PutGivenTextRequest) -> Upload<CreateResourceResponse>;

    /// A resource's bytes, unchanged, with their media type: its display's,
    /// or, given a `checksum`, those of the representation that has it.
    fn get_binary<'a>(
        &'a self,
        resource_id: &'a ResourceId,
        checksum: Option<&'a str>,
    ) -> BoxFuture<'a, Result<ResourceRepresentation, TransportError>>;

    /// The same, as a stream.
    fn get_binary_stream<'a>(
        &'a self,
        resource_id: &'a ResourceId,
        checksum: Option<&'a str>,
    ) -> BoxFuture<'a, Result<ResourceRepresentationStream, TransportError>>;

    /// A resource's anchored text, unpacked: the one read from its display's
    /// present bytes, or why there is none.
    fn get_anchored_text<'a>(
        &'a self,
        resource_id: &'a ResourceId,
    ) -> BoxFuture<'a, Result<AnchoredTextAnswer, TransportError>>;

    /// A resource's description: itself and its annotations, as linked data.
    fn get_resource_graph<'a>(
        &'a self,
        resource_id: &'a ResourceId,
    ) -> BoxFuture<'a, Result<GetResourceResponse, TransportError>>;

    /// A resource's annotations, with the persons they mention named, and how
    /// many there are.
    fn get_annotations<'a>(
        &'a self,
        resource_id: &'a ResourceId,
    ) -> BoxFuture<'a, Result<GetAnnotationsResponse, TransportError>>;

    /// A conversation: its turns, and the runs of models over it.
    fn get_conversation<'a>(
        &'a self,
        conversation_id: &'a ConversationId,
    ) -> BoxFuture<'a, Result<Conversation, TransportError>>;

    /// One run over a conversation, with each tool it called and what came of
    /// the call.
    fn get_conversation_run<'a>(
        &'a self,
        conversation_id: &'a ConversationId,
        run_id: &'a RunId,
    ) -> BoxFuture<'a, Result<ConversationRunDetail, TransportError>>;
}

// ── The gateway's own operations ────────────────────────────────────────

/// What a gateway answers for itself.
pub trait GatewayOperations: Send + Sync + 'static {
    fn get_current_user(&self) -> BoxFuture<'_, Result<UserResponse, TransportError>>;

    /// The address that opens the one file of a resource that has `checksum`,
    /// for what is given an address and nothing else: an image, a media player,
    /// a download link. It is good for its `expires_in_seconds`, counted from
    /// the call. Each call asks the gateway for a new one.
    fn get_media_url<'a>(
        &'a self,
        resource_id: &'a ResourceId,
        checksum: &'a str,
    ) -> BoxFuture<'a, Result<MediaUrl, TransportError>>;

    /// Which issuer the knowledge base trusts (RFC 9728). Public: read before
    /// any token exists.
    fn get_protected_resource_metadata(
        &self,
    ) -> BoxFuture<'_, Result<ProtectedResourceMetadata, TransportError>>;

    fn health_check(&self) -> BoxFuture<'_, Result<HealthResponse, TransportError>>;

    fn get_status(&self) -> BoxFuture<'_, Result<StatusResponse, TransportError>>;
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::timing::ERRORS_KEPT_FOR_FIRST_READER_COUNT;
    use crate::types::FrameRefusalReason;

    #[test]
    fn the_first_listener_is_told_what_was_reported_before_it_and_each_what_comes_after() {
        let failure = |n: u16| TransportError::of_status(format!("HTTP {n}"), n, None);
        let told = |listener: &Arc<Mutex<Vec<String>>>| -> FailureListener {
            let telling = listener.clone();
            Box::new(move |failure| locked(&telling).push(failure.message.clone()))
        };
        let first = Arc::new(Mutex::new(Vec::new()));
        let later = Arc::new(Mutex::new(Vec::new()));
        let mut failures = FailureStream::new();

        failures.report(&failure(503));
        failures.tell_to(told(&first));
        failures.report(&failure(500));
        failures.tell_to(told(&later));
        failures.report(&failure(401));

        assert_eq!(*locked(&first), ["HTTP 503", "HTTP 500", "HTTP 401"]);
        assert_eq!(*locked(&later), ["HTTP 401"]);
    }

    #[test]
    fn the_first_listener_is_told_the_latest_reported_before_it() {
        let beyond = 5;
        let reported: Vec<String> = (0..ERRORS_KEPT_FOR_FIRST_READER_COUNT + beyond)
            .map(|n| format!("failure {n}"))
            .collect();
        let told = Arc::new(Mutex::new(Vec::new()));
        let telling = told.clone();
        let mut failures = FailureStream::new();

        for message in &reported {
            failures.report(&TransportError::of_status(message.clone(), 503, None));
        }
        failures.tell_to(Box::new(move |failure: &TransportError| {
            locked(&telling).push(failure.message.clone())
        }));

        assert_eq!(*locked(&told), reported[beyond..]);
    }

    fn frame(channel: &str, correlation_id: Option<&str>) -> Frame {
        Frame {
            bus_frame: BusFrame {
                channel: channel.to_owned(),
                payload: Map::new(),
                correlation_id: correlation_id.map(str::to_owned),
                scope: None,
            },
            trace: None,
            stream_id: None,
        }
    }

    #[tokio::test]
    async fn a_reader_of_one_channel_is_not_lagged_by_another() {
        let hub = FrameHub::new(ReplyRouter::new());
        let mut quiet = hub.frames("quiet");
        let _busy = hub.frames("busy");
        for _ in 0..(STREAM_BACKLOG * 3) {
            hub.deliver(Ok(frame("busy", None)));
        }
        hub.deliver(Ok(frame("quiet", None)));
        assert_eq!(quiet.next().await, Some(Ok(Ok(frame("quiet", None)))));
    }

    #[tokio::test]
    async fn a_reader_that_fell_behind_is_told_how_far() {
        let hub = FrameHub::new(ReplyRouter::new());
        let mut frames = hub.frames("busy");
        for _ in 0..(STREAM_BACKLOG + 5) {
            hub.deliver(Ok(frame("busy", None)));
        }
        assert_eq!(frames.next().await, Some(Err(Lagged(5))));
        assert!(matches!(frames.next().await, Some(Ok(_))));
    }

    #[tokio::test]
    async fn a_closed_hub_ends_every_stream() {
        let hub = FrameHub::new(ReplyRouter::new());
        let mut before = hub.frames("a");
        hub.close();
        assert_eq!(before.next().await, None);
        assert_eq!(hub.frames("a").next().await, None);
    }

    #[tokio::test]
    async fn a_reply_reaches_the_request_that_awaits_it_and_no_other() {
        let router = ReplyRouter::new();
        let mut mine = router.track("cid-1", &["result", "failure"]);
        let mut theirs = router.track("cid-2", &["result", "failure"]);
        assert_eq!(router.awaited(), ["cid-1", "cid-2"]);

        // The same id on a channel that is not its reply's settles nothing.
        router.route(Ok(frame("progress", Some("cid-1"))));
        router.route(Ok(frame("result", Some("cid-1"))));
        assert_eq!(mine.frame().await, Some(Ok(frame("result", Some("cid-1")))));
        assert_eq!(router.awaited(), ["cid-2"]);

        router.close();
        assert_eq!(theirs.frame().await, None);
    }

    fn refusal(channel: &str, correlation_id: Option<&str>) -> FrameRefusal {
        FrameRefusal {
            channel: channel.to_owned(),
            member: "addedByALaterGateway".to_owned(),
            reason: FrameRefusalReason::Malformed,
            payload: Some(serde_json::json!({ "response": {} })),
            scope: None,
            correlation_id: correlation_id.map(str::to_owned),
        }
    }

    #[tokio::test]
    async fn a_refused_reply_reaches_the_request_its_correlation_id_names_and_one_naming_none_reaches_none()
     {
        let router = ReplyRouter::new();
        let mut mine = router.track("cid-1", &["result", "failure"]);
        let _theirs = router.track("cid-2", &["result", "failure"]);

        router.route(Err(refusal("result", None)));
        router.route(Err(refusal("progress", Some("cid-1"))));
        assert_eq!(router.awaited(), ["cid-1", "cid-2"]);

        router.route(Err(refusal("result", Some("cid-1"))));
        assert_eq!(
            mine.frame().await,
            Some(Err(refusal("result", Some("cid-1"))))
        );
        assert_eq!(router.awaited(), ["cid-2"]);
    }

    #[tokio::test]
    async fn a_dropped_wait_is_named_no_more() {
        let router = ReplyRouter::new();
        let pending = router.track("cid-1", &["result"]);
        drop(pending);
        assert!(router.awaited().is_empty());
    }

    #[tokio::test]
    async fn a_hold_is_released_once_when_dropped() {
        let released = Arc::new(Mutex::new(0));
        let count = released.clone();
        let hold = ResourceHold::new(move || *locked(&count) += 1);
        drop(hold);
        assert_eq!(*locked(&released), 1);
    }
}
