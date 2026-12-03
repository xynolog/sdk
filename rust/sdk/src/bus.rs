//! A client of a knowledge base's bus, over any `Transport`: emit, observe,
//! and request.
//!
//! A request (protocol/contract/TRANSPORT-CONTRACT.md § Requests) is one emit
//! carrying a correlation id of this client's making on its envelope, answered
//! on its operation's result or failure channel (the registry's `operations`).
//! It is not sent before the stream that carries its reply is open; its id is
//! tracked until it settles, so a reply published while the stream was down
//! is sent again; and it settles once, with the response, with a failure
//! under this vocabulary's code, or as a timeout. A caller abandons a request
//! by dropping its future: what was sent stays sent, the reply stops being
//! tracked, and one that comes anyway reaches nobody.
//!
//! `Bus` is typed (`emit`, `frames`, `request`): the channel is a type of
//! `crate::channels` and the payload is that channel's own, so a wrong
//! payload for a channel does not compile:
//!
//! ```
//! # use xynolog::bus::Bus;
//! # use xynolog::channels::BeckonFocus;
//! # use xynolog::types::Envelope;
//! # use xynolog::types::BeckonFocusEvent;
//! # async fn focus(bus: &Bus, event: BeckonFocusEvent) {
//! let _ = bus.emit::<BeckonFocus>(&event, Envelope::default()).await;
//! # }
//! ```
//!
//! ```compile_fail
//! # use xynolog::bus::Bus;
//! # use xynolog::channels::JobCreate;
//! # use xynolog::types::Envelope;
//! # use xynolog::types::BeckonFocusEvent;
//! # async fn focus(bus: &Bus, event: BeckonFocusEvent) {
//! let _ = bus.emit::<JobCreate>(&event, Envelope::default()).await;
//! # }
//! ```
//!
//! By name, the channel is the registry's name and the payload a JSON
//! object: for what relays frames it does not read, or is told its channels
//! at run time. That is the transport's own `emit` and `frames`, and
//! `request` here, over a transport.
//!
//! A service holds the other side of an operation: `questions` gives each
//! request that reaches it, and `Question::answer` sends its reply.

use crate::channels::{
    Channel, Request, Scoped, USER_FIELD, Unscoped, payload_shape, payload_stamps,
};
use crate::errors::{
    BusRequestError, BusRequestErrorCode, RequestFailure, TransportError, TransportErrorCode,
};
use crate::required::fault_of;
use crate::timing::ClientTiming;
use crate::transport::{Frame, Frames, Lagged, ResourceHold, Transport};
use crate::types::Fault;
use crate::types::FrameRefusal;
use crate::types::{CommandError, Delivered, ResourceId};
use crate::types::{ConnectionState, Envelope};
use futures_core::Stream;
use serde::Serialize;
use serde_json::{Map, Value};
use std::fmt;
use std::marker::PhantomData;
use std::pin::Pin;
use std::sync::Arc;
use std::task::{Context, Poll};
use std::time::Duration;
use tokio::time::Instant;

/// A registry operation: the request, and the channels its reply and failure come on.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub struct Operation {
    pub request: &'static str,
    pub result: &'static str,
    pub failure: &'static str,
}

impl Operation {
    /// The operation `R` is the request of.
    pub(crate) const fn of<R: Request>() -> Operation {
        Operation {
            request: R::NAME,
            result: <R::Result as Channel>::NAME,
            failure: <R::Failure as Channel>::NAME,
        }
    }
}

include!("generated/operations.rs");

/// The operation `request` is the request of, as the registry declares it.
pub fn operation(request: &str) -> Option<&'static Operation> {
    OPERATIONS.iter().find(|op| op.request == request)
}

/// What the reply to `request` states beside its `response`: properties of the
/// request, which a gateway states again in its reply. Nothing, for most.
pub fn reply_names(request: &str) -> &'static [&'static str] {
    REPLY_NAMES
        .iter()
        .find(|(asked, _)| *asked == request)
        .map_or(&[][..], |(_, named)| *named)
}

/// The result and failure channels of every operation among `channels`, each
/// once: what a client that awaits only those operations names as its global
/// channels. A channel that is no operation's request contributes nothing.
pub fn reply_channels_for(channels: &[&str]) -> Vec<&'static str> {
    let mut replies = Vec::new();
    for op in channels.iter().filter_map(|channel| operation(channel)) {
        for reply in [op.result, op.failure] {
            if !replies.contains(&reply) {
                replies.push(reply);
            }
        }
    }
    replies
}

/// A payload as the bus carries it: a JSON object. One that holds a NaN or
/// an infinity does not serialize.
pub fn payload_of(payload: &impl Serialize) -> Result<Map<String, Value>, TransportError> {
    match crate::json_number::to_value(payload) {
        Ok(Value::Object(fields)) => Ok(fields),
        Ok(other) => Err(TransportError::without_response(
            format!("a payload is a JSON object, not {other}"),
            TransportErrorCode::Error,
        )),
        Err(error) => Err(TransportError::without_response(
            format!("a payload that does not serialize: {error}"),
            TransportErrorCode::Error,
        )),
    }
}

#[derive(Clone)]
pub struct Bus {
    transport: Arc<dyn Transport>,
    timing: ClientTiming,
}

/// Send `payload` as the request of `operation` over `transport` and wait for
/// its reply, all within `within` of the call: the reply's `response`, or
/// `None` when it carries none. The deadline covers the wait for the stream to
/// open, the emit with its retries and the waits between them, and the wait
/// for the reply; when it falls due, what is still in flight is given up. For
/// what relays requests it does not read; `Bus::request` types them.
pub async fn request(
    transport: &dyn Transport,
    operation: &Operation,
    payload: Map<String, Value>,
    within: Duration,
) -> Result<Option<Value>, RequestFailure> {
    let mut result = result_of(transport, operation, payload, within).await?;
    Ok(result.bus_frame.payload.remove("response"))
}

/// A request, as far as its result: the frame that answers it on its
/// operation's result channel. A failure is the request's error, and one
/// that is not its channel's is refused. Its one deadline, taken at the
/// call, is over all of it.
pub(crate) async fn result_of(
    transport: &dyn Transport,
    operation: &Operation,
    payload: Map<String, Value>,
    within: Duration,
) -> Result<Frame, RequestFailure> {
    let deadline = Instant::now() + within;
    for channel in [operation.result, operation.failure] {
        if !transport.is_subscribed(channel) {
            return Err(BusRequestError::new(
                BusRequestErrorCode::Unsubscribed,
                format!(
                    "Transport is not subscribed to reply channel {channel}: a reply to {} can never arrive. Add this operation's reply channels to the transport's channels.",
                    operation.request
                ),
            )
            .into());
        }
    }
    let timed_out = || {
        BusRequestError::new(
            BusRequestErrorCode::Timeout,
            format!(
                "Bus request timed out after {}ms on {}",
                within.as_millis(),
                operation.result
            ),
        )
    };

    let request = async {
        // No request before its reply can arrive: wait for the stream to
        // be open. Only `Open` delivers; a closed bus fails at once rather
        // than burning the deadline.
        let closed_before_emit = || {
            BusRequestError::new(
                BusRequestErrorCode::Closed,
                format!("Bus closed before emit on {}", operation.request),
            )
        };
        let mut state = transport.state();
        loop {
            match *state.borrow_and_update() {
                ConnectionState::Open => break,
                ConnectionState::Closed => return Err(closed_before_emit().into()),
                _ => {}
            }
            if state.changed().await.is_err() {
                return Err(closed_before_emit().into());
            }
        }

        // Tracked before the emit, so a stream opened while the emit is
        // in flight already names the reply.
        let correlation_id = uuid::Uuid::new_v4().to_string();
        let mut pending =
            transport.track_reply(&correlation_id, &[operation.result, operation.failure]);
        let envelope = Envelope {
            correlation_id: Some(correlation_id),
            scope: None,
        };
        transport.emit(operation.request, payload, envelope).await?;
        Ok::<_, RequestFailure>(pending.frame().await)
    };
    // The whole request is under its deadline: the wait for the stream,
    // the emit with its retries and the waits between them, and the wait
    // for the reply. Dropped when it falls due, what is in flight is
    // given up. A reply ready at that instant is still taken: the request
    // is polled before its deadline.
    let reply = match tokio::time::timeout_at(deadline, request).await {
        Ok(reply) => reply?,
        Err(_) => return Err(timed_out().into()),
    };
    let reply = match reply {
        Some(Ok(reply)) => reply,
        Some(Err(refusal)) => {
            return Err(TransportError::without_response(
                refusal.to_string(),
                TransportErrorCode::Error,
            )
            .into());
        }
        None => {
            return Err(BusRequestError::new(
                BusRequestErrorCode::Closed,
                format!("Bus closed before a reply on {}", operation.result),
            )
            .into());
        }
    };
    if reply.bus_frame.channel == operation.result {
        return Ok(reply);
    }
    Err(answered(operation.failure, reply.bus_frame.payload))
}

/// The failure a request was answered with on `channel`, its operation's
/// failure channel, as it is read (`held_to`): under the code its own code
/// becomes, in its own words. A failure with a fault as its channel's is
/// refused, as a result with one is.
fn answered(channel: &str, failure: Map<String, Value>) -> RequestFailure {
    let fault = match held_to(channel, failure) {
        Err(fault) => fault,
        Ok(read) => match serde_json::from_value::<CommandError>(read.clone()) {
            Ok(failed) => {
                return BusRequestError {
                    code: BusRequestErrorCode::of_wire(failed.code),
                    message: failed.message,
                    failure: read.as_object().cloned(),
                }
                .into();
            }
            Err(_) => Fault::undecoded(),
        },
    };
    TransportError::without_response(
        format!("a payload on {channel} is not that channel's: {fault}"),
        TransportErrorCode::Error,
    )
    .into()
}

// ── By type ─────────────────────────────────────────────────────────────

/// Why a typed stream could not give its next frame.
#[derive(Debug, Clone, PartialEq, Eq)]
pub enum StreamError {
    /// The reader fell behind and missed this many frames.
    Lagged(u64),
    /// A frame arrived that is not the channel's: one the transport refused,
    /// or one whose payload is not the channel's, its first fault named
    /// within `payload`.
    Refused(Box<FrameRefusal>),
}

impl fmt::Display for StreamError {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        match self {
            StreamError::Lagged(missed) => Lagged(*missed).fmt(f),
            StreamError::Refused(refusal) => refusal.fmt(f),
        }
    }
}

impl std::error::Error for StreamError {}

/// A payload held to the channel `channel`, as a reader reads it. A
/// gateway's stamps its type does not declare are the bus's, not the
/// payload's, and are left out, and so is each member the table reads as
/// absent: a failure's code none of CommandError's names. A payload with a
/// fault as the channel's is refused, for the fault.
pub(crate) fn held_to(channel: &str, mut payload: Map<String, Value>) -> Result<Value, Fault> {
    let stamps = payload_stamps(channel);
    payload.retain(|key, _| !key.starts_with('_') || stamps.contains(&key.as_str()));
    let mut payload = Value::Object(payload);
    match fault_of(payload_shape(channel), &mut payload) {
        Some(fault) => Err(fault),
        None => Ok(payload),
    }
}

/// A payload as the channel `C` types it: held to the channel (`held_to`),
/// and refused as malformed where serde refuses what has no fault the table
/// states.
pub(crate) fn decoded<C: Channel>(payload: Map<String, Value>) -> Result<C::Payload, Fault> {
    serde_json::from_value(held_to(C::NAME, payload)?).map_err(|_| Fault::undecoded())
}

/// A frame of the channel `C`, its payload decoded; or, refused, what
/// `refused` makes of its payload's fault and the frame as it came.
fn delivered<C: Channel, E>(
    frame: Frame,
    refused: impl FnOnce(Fault, Frame) -> E,
) -> Result<Delivered<C::Payload>, E> {
    let payload = match decoded::<C>(frame.bus_frame.payload.clone()) {
        Ok(payload) => payload,
        Err(fault) => return Err(refused(fault, frame)),
    };
    let user_id = frame
        .bus_frame
        .payload
        .get(USER_FIELD)
        .and_then(Value::as_str)
        .and_then(|user| user.parse().ok());
    Ok(Delivered {
        payload,
        correlation_id: frame.bus_frame.correlation_id,
        scope: frame.bus_frame.scope,
        user_id,
        trace: frame.trace,
    })
}

/// The refusal a typed read gives of `frame`, whose payload is not its
/// channel's for `fault`: the fault named within `payload`, and the payload
/// as it came.
fn not_the_channels(fault: Fault, frame: Frame) -> FrameRefusal {
    let Fault { member, reason } = fault.within("payload");
    FrameRefusal {
        channel: frame.bus_frame.channel,
        member,
        reason,
        payload: Some(Value::Object(frame.bus_frame.payload)),
        scope: frame.bus_frame.scope,
        correlation_id: frame.bus_frame.correlation_id,
    }
}

/// What a typed read of the channel `C` gives for `carried`, one thing its
/// transport carried: a frame, its payload decoded, or the refusal of one
/// whose payload is not the channel's; and a frame the transport refused, its
/// refusal as it came. A program that reads several channels as one stream,
/// in the order they were delivered, reads each frame as its channel's with
/// it.
///
/// # Errors
///
/// `TransportError` (`error`) for what was carried on another channel: a
/// typed read of `C` is never given it.
pub fn heard<C: Channel>(
    carried: Result<Frame, FrameRefusal>,
) -> Result<Result<Delivered<C::Payload>, FrameRefusal>, TransportError> {
    let channel = match &carried {
        Ok(frame) => &frame.bus_frame.channel,
        Err(refusal) => &refusal.channel,
    };
    if channel != C::NAME {
        return Err(TransportError::without_response(
            format!("a frame on {channel} read as one on {}", C::NAME),
            TransportErrorCode::Error,
        ));
    }
    Ok(match carried {
        Ok(frame) => delivered::<C, _>(frame, not_the_channels),
        Err(refusal) => Err(refusal),
    })
}

/// The frames of the channel `C`, each with its payload decoded, out of the
/// frames `F` gives: a transport's (`Frames`), or a client's own bus's
/// (`crate::event_bus::BusFrames`).
pub struct Typed<C: Channel, F = Frames> {
    frames: F,
    channel: PhantomData<fn() -> C>,
}

impl<C: Channel, F> Typed<C, F> {
    pub(crate) fn of(frames: F) -> Typed<C, F> {
        Typed {
            frames,
            channel: PhantomData,
        }
    }
}

impl<C: Channel, F: Stream<Item = Result<Result<Frame, FrameRefusal>, Lagged>> + Unpin>
    Typed<C, F>
{
    /// The next frame; `None` when the stream has ended.
    pub async fn next(&mut self) -> Option<Result<Delivered<C::Payload>, StreamError>> {
        std::future::poll_fn(|cx| Pin::new(&mut *self).poll_next(cx)).await
    }
}

impl<C: Channel, F: Stream<Item = Result<Result<Frame, FrameRefusal>, Lagged>> + Unpin> Stream
    for Typed<C, F>
{
    type Item = Result<Delivered<C::Payload>, StreamError>;

    fn poll_next(mut self: Pin<&mut Self>, cx: &mut Context<'_>) -> Poll<Option<Self::Item>> {
        Pin::new(&mut self.frames).poll_next(cx).map(|item| {
            item.map(|item| match item {
                Ok(Ok(frame)) => delivered::<C, _>(frame, |fault, frame| {
                    StreamError::Refused(Box::new(not_the_channels(fault, frame)))
                }),
                Ok(Err(refusal)) => Err(StreamError::Refused(Box::new(refusal))),
                Err(Lagged(missed)) => Err(StreamError::Lagged(missed)),
            })
        })
    }
}

/// One resource's frames out of a transport's: those of its scope, and the
/// refusals of its scope's frames, with the hold on that scope that brings
/// them. Dropped, it lets go of the scope.
pub struct ScopedFrames {
    frames: Frames,
    resource: ResourceId,
    _hold: ResourceHold,
}

impl Stream for ScopedFrames {
    type Item = Result<Result<Frame, FrameRefusal>, Lagged>;

    fn poll_next(mut self: Pin<&mut Self>, cx: &mut Context<'_>) -> Poll<Option<Self::Item>> {
        loop {
            match Pin::new(&mut self.frames).poll_next(cx) {
                // A stream carries every scope it holds on the one channel,
                // and another reader may hold another resource's.
                Poll::Ready(Some(Ok(Ok(frame))))
                    if frame.bus_frame.scope.as_ref() != Some(&self.resource) => {}
                Poll::Ready(Some(Ok(Err(refusal))))
                    if refusal.scope.as_ref() != Some(&self.resource) => {}
                other => return other,
            }
        }
    }
}

impl Bus {
    /// A bus over `transport` whose requests wait `timing`'s
    /// `bus_request_timeout` when the call states no deadline of its own.
    pub fn new(transport: Arc<dyn Transport>, timing: ClientTiming) -> Bus {
        Bus { transport, timing }
    }

    /// Send one frame on the channel `C`.
    pub async fn emit<C: Channel>(
        &self,
        payload: &C::Payload,
        envelope: Envelope,
    ) -> Result<Option<u64>, TransportError> {
        self.transport
            .emit(C::NAME, payload_of(payload)?, envelope)
            .await
    }

    /// The frames delivered on the channel `C` from now on.
    ///
    /// `C` is a channel of no resource's scope. One a resource's scope
    /// carries is read for a resource (`frames_of`), and does not compile
    /// here, where nothing would ever be delivered to it:
    ///
    /// ```compile_fail,E0277
    /// use xynolog::bus::Bus;
    /// use xynolog::channels::MarkAdded;
    ///
    /// fn read(bus: &Bus) {
    ///     let _ = bus.frames::<MarkAdded>();
    /// }
    /// ```
    pub fn frames<C: Unscoped>(&self) -> Result<Typed<C>, BusRequestError> {
        Ok(Typed::of(self.transport.frames(C::NAME)?))
    }

    /// The frames delivered on the channel `C` for `resource` from now on.
    ///
    /// `C` is a channel a resource's scope carries, and reaches only a
    /// client that holds that scope. So the read holds it, from this call
    /// until what it returns is dropped, and is given that resource's frames
    /// and no other's.
    ///
    /// ```
    /// use xynolog::bus::Bus;
    /// use xynolog::channels::MarkAdded;
    /// use xynolog::types::ResourceId;
    ///
    /// async fn follow(bus: &Bus, resource: &ResourceId) {
    ///     let Ok(mut added) = bus.frames_of::<MarkAdded>(resource) else {
    ///         return;
    ///     };
    ///     while let Some(Ok(frame)) = added.next().await {
    ///         println!("{}", frame.payload.id);
    ///     }
    /// }
    /// ```
    pub fn frames_of<C: Scoped>(
        &self,
        resource: &ResourceId,
    ) -> Result<Typed<C, ScopedFrames>, BusRequestError> {
        let frames = self.transport.frames(C::NAME)?;
        Ok(Typed::of(ScopedFrames {
            frames,
            resource: resource.clone(),
            _hold: self.transport.subscribe_to_resource(resource),
        }))
    }

    /// Send `payload` as the request of the operation `R` and wait up to
    /// `within` for its result: with none, the bus's `bus_request_timeout`.
    pub async fn request<R: Request>(
        &self,
        payload: &R::Payload,
        within: Option<Duration>,
    ) -> Result<<R::Result as Channel>::Payload, RequestFailure> {
        let within = within.unwrap_or(self.timing.bus_request_timeout);
        Ok(self.result::<R>(payload, within).await?.payload)
    }

    /// A request, as far as the frame that answers it on its result channel:
    /// its payload, and what came beside it, the trace it arrived in among
    /// it. It fails as `request` does. The crate's own: a worker's claim
    /// reads the trace its reply arrived in.
    pub(crate) async fn result<R: Request>(
        &self,
        payload: &R::Payload,
        within: Duration,
    ) -> Result<Delivered<<R::Result as Channel>::Payload>, RequestFailure> {
        let result = result_of(
            &*self.transport,
            &Operation::of::<R>(),
            payload_of(payload)?,
            within,
        )
        .await?;
        delivered::<R::Result, _>(result, |fault, _| {
            TransportError::without_response(
                format!(
                    "a payload on {} is not that channel's: {fault}",
                    <R::Result as Channel>::NAME
                ),
                TransportErrorCode::Error,
            )
            .into()
        })
    }
}

// ── Answering ───────────────────────────────────────────────────────────

/// A request of the operation `R` that reached this client: what was asked,
/// by whom, and in which trace. It is answered once, on `R`'s result or
/// failure channel, under the asker's correlation id.
pub struct Question<R: Request> {
    pub asked: Delivered<<R as Channel>::Payload>,
    bus: Bus,
}

impl<R: Request> Question<R> {
    /// Send `outcome`: a result on `R`'s result channel, a failure on its
    /// failure channel. The transport sends it in the trace current where
    /// this is called, so a service answers from inside the span it opened
    /// in `asked.trace`.
    pub async fn answer(
        self,
        outcome: Result<<R::Result as Channel>::Payload, <R::Failure as Channel>::Payload>,
    ) -> Result<(), TransportError> {
        let envelope = Envelope {
            correlation_id: self.asked.correlation_id,
            scope: None,
        };
        match outcome {
            Ok(result) => self.bus.emit::<R::Result>(&result, envelope).await,
            Err(failure) => self.bus.emit::<R::Failure>(&failure, envelope).await,
        }
        .map(|_| ())
    }
}

/// The requests of the operation `R` that reach this client, from the
/// moment it is asked for them.
pub struct Questions<R: Request> {
    frames: Typed<R>,
    bus: Bus,
}

impl<R: Request + Unscoped> Questions<R> {
    /// The next request; `None` when the stream has ended. A request whose
    /// payload is not `R`'s is refused, and its asker is told so on `R`'s
    /// failure channel when it can be: when the request names a correlation
    /// id, and states the members `R`'s failure carries beside the error.
    pub async fn next(&mut self) -> Option<Result<Question<R>, StreamError>> {
        match self.frames.next().await? {
            Ok(asked) => Some(Ok(Question {
                asked,
                bus: self.bus.clone(),
            })),
            Err(StreamError::Refused(refusal)) => {
                if let (Some(correlation_id), Some(failure)) =
                    (&refusal.correlation_id, refused_failure::<R>(&refusal))
                {
                    let envelope = Envelope {
                        correlation_id: Some(correlation_id.clone()),
                        scope: None,
                    };
                    // The asker waits until it stops waiting when this is
                    // not sent; the refusal is given to the reader either way.
                    let _ = self.bus.emit::<R::Failure>(&failure, envelope).await;
                }
                Some(Err(StreamError::Refused(refusal)))
            }
            Err(lagged) => Some(Err(lagged)),
        }
    }
}

/// The failure that tells the asker of a refused request why: the refusal,
/// beside the members of the request that `R`'s failure carries again, held
/// to the failure's channel (`decoded`). None when the request does not state
/// one the failure needs, or states one the channel refuses.
fn refused_failure<R: Request>(refusal: &FrameRefusal) -> Option<<R::Failure as Channel>::Payload> {
    let Some(Value::Object(asked)) = &refusal.payload else {
        return None;
    };
    let mut failure: Map<String, Value> = asked
        .iter()
        .filter(|(member, _)| !member.starts_with('_'))
        .map(|(member, value)| (member.clone(), value.clone()))
        .collect();
    let refused = payload_of(&CommandError::new(refusal.to_string())).ok()?;
    for member in ["code", "details"] {
        failure.remove(member);
    }
    failure.extend(refused);
    decoded::<R::Failure>(failure).ok()
}

impl Bus {
    /// The requests of the operation `R` that reach this client from now on,
    /// each to be answered (`Question::answer`): the side of an operation a
    /// service holds.
    pub fn questions<R: Request + Unscoped>(&self) -> Result<Questions<R>, BusRequestError> {
        Ok(Questions {
            frames: self.frames::<R>()?,
            bus: self.clone(),
        })
    }
}
