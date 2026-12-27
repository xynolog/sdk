//! A client of one knowledge base: its eleven namespaces over a transport,
//! the bytes that never ride the bus, and the gateway's own answers.
//!
//! A client owns a bus of its own. Its transport publishes into that bus
//! every frame it delivers, and what the client's own parts say to each other
//! (a viewer's signals) goes through it and never reaches the wire. The
//! namespaces are fields: `client.browse`, `client.mark`, and so on, with
//! `yield_` and `match_` for the two whose names Rust keeps for itself.
//!
//! `auth` and `system` are there when the client was given a gateway: a
//! transport with no gateway behind it has neither.
//!
//! `close` is the graceful end: the queries end and save what they owed,
//! waited for, the transport stops, every stream ends and every request
//! still pending fails as closed. A client that is only dropped ends its queries and its own
//! bus; its transport stops when the last holder of it lets go.
//!
//! A client is built inside a Tokio runtime: it listens, from the moment it
//! exists, for the events that keep its queries true.

use crate::bus::{Bus, payload_of};
use crate::channels::{Channel, Request};
use crate::claims::Roster;
use crate::errors::{SessionErrorCode, XynologError};
use crate::event_bus::EventBus;
use crate::namespaces::{
    Auth, Beckon, Bind, Browse, Conversation, Frame, Gather, Job, Mark, Match, Refresher, System,
    Yield,
};
use crate::resume::CoupledBookmarks;
use crate::session::SignInKept;
use crate::storage::SessionStorage;
use crate::transport::{ContentTransport, GatewayOperations, Transport};
use crate::types::{ConnectionState, Envelope};
use opentelemetry::context::FutureExt;
use std::sync::Arc;
use tokio::sync::watch;

pub use crate::timing::ClientTiming;

/// Where a client keeps the queries protocol/specs/src/client/refresh.json
/// marks `persisted`, so the next client of the same person on the same
/// knowledge base shows them at once: the storage the caches are written
/// to, and the knowledge base's id and the person's key
/// (`crate::session::person_key`), under which each query is kept
/// (`crate::session::cache_key`). The storage of the stream's places coupled
/// to the client (`CoupledBookmarks::storage`, `CoupledBookmarks::couple_to`)
/// has the caches' writes carry the places.
#[derive(Clone)]
pub struct CachePersistence {
    pub storage: Arc<dyn SessionStorage>,
    pub kb_id: String,
    pub person_key: String,
}

/// The session a client is owned by (`XynologClient::owned_by`): the
/// sign-in what the client keeps is written for, and how the session says
/// what goes wrong with it.
pub(crate) struct Owner {
    pub(crate) kept: Arc<dyn SignInKept>,
    pub(crate) says: Arc<dyn Fn(SessionErrorCode, String) + Send + Sync>,
}

/// What a client is built with, beyond what it speaks through.
#[derive(Clone)]
pub struct ClientOptions {
    pub timing: ClientTiming,
    /// Absent, the client's caches live as long as it does, until it is
    /// given one (`XynologClient::attach_persistence`).
    pub cache_persistence: Option<CachePersistence>,
}

/// What every namespace reaches the knowledge base through.
#[derive(Clone)]
pub(crate) struct Links {
    /// The client's transport.
    pub transport: Arc<dyn Transport>,
    /// The bus over the transport.
    pub wire: Bus,
    /// The client's own bus.
    pub own: EventBus,
    pub timing: ClientTiming,
}

impl Links {
    /// A request of the operation `R`, within the wire's deadline, which is
    /// the client's.
    pub async fn request<R: Request>(
        &self,
        payload: &R::Payload,
    ) -> Result<<R::Result as Channel>::Payload, XynologError> {
        Ok(self.wire.request::<R>(payload, None).await?)
    }

    /// A drive at the other participants: one frame over the wire, and how
    /// many of them the gateway reached.
    pub async fn drive<C: Channel>(
        &self,
        payload: &C::Payload,
    ) -> Result<Option<u64>, XynologError> {
        Ok(self.wire.emit::<C>(payload, Envelope::default()).await?)
    }

    /// A signal to this client's own parts. A payload that does not
    /// serialize (`bus::payload_of`), one that holds a NaN or an infinity
    /// among them, is not published, and its refusal is returned.
    pub fn signal<C: Channel>(
        &self,
        payload: &C::Payload,
        envelope: Envelope,
    ) -> Result<(), XynologError> {
        self.own.publish::<C>(payload, envelope)?;
        Ok(())
    }

    /// A report over the wire that nobody awaits, sent in its caller's
    /// trace. A payload that does not serialize (`bus::payload_of`), one that
    /// holds a NaN or an infinity among them, is not sent, and its refusal is
    /// returned. The transport
    /// tells its failure stream of an emit it could not send, which is where
    /// a failure of the send is heard.
    pub fn report<C: Channel>(&self, payload: &C::Payload) -> Result<(), XynologError> {
        let payload = payload_of(payload)?;
        let transport = self.transport.clone();
        let sending = async move {
            let _ = transport.emit(C::NAME, payload, Envelope::default()).await;
        };
        tokio::spawn(sending.with_current_context());
        Ok(())
    }
}

/// See the module's documentation.
pub struct XynologClient {
    transport: Arc<dyn Transport>,
    /// The bus over the transport.
    wire: Bus,
    own: EventBus,
    timing: ClientTiming,
    /// What keeps the queries of `browse`, `gather` and `match_` true, and
    /// notes each place the stream reaches in the places coupled to the
    /// client.
    refresher: Arc<Refresher>,
    /// The vocabulary: what kinds of things exist.
    /// Its methods are [`FrameNamespace`](crate::prelude::FrameNamespace)'s.
    pub frame: Frame,
    /// Reads, and this viewer's own signals.
    /// Its methods are [`BrowseNamespace`](crate::prelude::BrowseNamespace)'s.
    pub browse: Browse,
    /// Annotations, a resource's own metadata, and the annotating of a
    /// resource delegated as a job.
    /// Its methods are [`MarkNamespace`](crate::prelude::MarkNamespace)'s.
    pub mark: Mark,
    /// Linking a reference to what it refers to.
    /// Its methods are [`BindNamespace`](crate::prelude::BindNamespace)'s.
    pub bind: Bind,
    /// Assembling the context a model is given, and what refers to a
    /// resource.
    /// Its methods are [`GatherNamespace`](crate::prelude::GatherNamespace)'s.
    pub gather: Gather,
    /// Searching: for what a reference could refer to, and for resources
    /// by text.
    /// Its methods are [`MatchNamespace`](crate::prelude::MatchNamespace)'s.
    pub match_: Match,
    /// Creating resources.
    /// Its methods are [`YieldNamespace`](crate::prelude::YieldNamespace)'s.
    pub yield_: Yield,
    /// Attention: driving the other participants' viewers.
    /// Its methods are [`BeckonNamespace`](crate::prelude::BeckonNamespace)'s.
    pub beckon: Beckon,
    /// Jobs: asking for one, how each stands, the list of those the queue has,
    /// taking one and ending it, asking for a stop, who works here, and a
    /// worker's claiming.
    /// Its methods are [`JobNamespace`](crate::prelude::JobNamespace)'s.
    pub job: Job,
    /// Running a model over a conversation: what is recorded of the run.
    /// Its methods are
    /// [`ConversationNamespace`](crate::prelude::ConversationNamespace)'s.
    pub conversation: Conversation,
    /// The gateway's view of who is signed in.
    /// Its methods are [`AuthNamespace`](crate::prelude::AuthNamespace)'s.
    pub auth: Option<Auth>,
    /// What the knowledge base says about itself.
    /// Its methods are [`SystemNamespace`](crate::prelude::SystemNamespace)'s.
    pub system: Option<System>,
}

impl XynologClient {
    /// A client over `transport` and `content`, with `auth` and `system`
    /// when there is a `gateway`.
    pub fn new(
        transport: Arc<dyn Transport>,
        content: Arc<dyn ContentTransport>,
        gateway: Option<Arc<dyn GatewayOperations>>,
        options: ClientOptions,
    ) -> XynologClient {
        let own = EventBus::new();
        transport.bridge_into(Arc::new(own.clone()));
        let wire = Bus::new(transport.clone(), options.timing);
        let links = Links {
            transport: transport.clone(),
            wire: wire.clone(),
            own: own.clone(),
            timing: options.timing,
        };
        let browse = Browse::new(
            links.clone(),
            content.clone(),
            options.cache_persistence.as_ref(),
        );
        let gather = Gather::new(links.clone());
        let match_ = Match::new(links.clone());
        let roster = Arc::new(Roster::new(
            transport.clone(),
            wire.clone(),
            options.timing.job_ask_again,
        ));
        XynologClient {
            transport,
            wire,
            own,
            timing: options.timing,
            refresher: Refresher::new(&links, &browse, &gather, &match_),
            frame: Frame::new(links.clone()),
            browse,
            mark: Mark::new(links.clone()),
            bind: Bind::new(links.clone()),
            gather,
            match_,
            yield_: Yield::new(links.clone(), content),
            beckon: Beckon::new(links.clone()),
            job: Job::new(links.clone(), roster),
            conversation: Conversation::new(links),
            auth: gateway.clone().map(Auth::new),
            system: gateway.map(System::new),
        }
    }

    /// The transport the client is over: its connection, and what it
    /// fails with.
    pub fn transport(&self) -> &Arc<dyn Transport> {
        &self.transport
    }

    /// The client's own bus: every frame the transport delivered, and every
    /// signal the client's parts gave each other.
    pub fn bus(&self) -> &EventBus {
        &self.own
    }

    /// The client's typed bus over its transport: what it emits goes over
    /// the wire, and what it reads is what the wire delivers. A channel of no
    /// scope is read with `frames`; a resource's channel with `frames_of`,
    /// which holds that resource's scope while it is read. The client's own
    /// in-process signals are on `bus()`, not here.
    pub fn wire(&self) -> &Bus {
        &self.wire
    }

    /// What the transport speaks to.
    pub fn base_url(&self) -> &str {
        self.transport.base_url()
    }

    /// The connection's state: the current value, and each change after it.
    pub fn state(&self) -> watch::Receiver<ConnectionState> {
        self.transport.state()
    }

    /// The timing the client was built with.
    pub(crate) fn timing(&self) -> &ClientTiming {
        &self.timing
    }

    /// Whether every cache the client's storage keeps is at rest: none is
    /// fetching, none owes a save, and the refresher owes no refetch (B19).
    /// What is kept of the stream's place is kept only then
    /// (`crate::resume`).
    pub fn persistence_settled(&self) -> bool {
        // The refresher first: a refetch it owed is under way in a cache by
        // the time it is no longer owed.
        !self.refresher.owes_a_refetch() && self.browse.persistence_settled()
    }

    /// Keep the persisted queries in `persistence` from now on, as a client
    /// built with it would have from its start: what is kept there is taken
    /// in for every key a cache holds no value for, shown at once and asked
    /// for again the first time it is observed, and each later change is
    /// saved there, carrying the stream's places as a write of a client
    /// built with it does. A client that keeps somewhere already is left as
    /// it is. What a session does once the gateway names the person its
    /// token is (protocol/contract/CACHE-SEMANTICS.md, B17).
    pub fn attach_persistence(&self, persistence: &CachePersistence) {
        self.browse.attach_persistence(persistence);
    }

    /// Note the stream's places in `places` from now on, each once the
    /// client has taken in the event that reached it, and have the client's
    /// close take them (`CoupledBookmarks::couple_to`). A client coupled to
    /// places already keeps them.
    pub(crate) fn couple(&self, places: CoupledBookmarks) {
        self.refresher.couple(places);
    }

    /// The client is owned by a session from now on: what it keeps is
    /// written only while the session's sign-in names the person it is kept
    /// for, and what goes wrong with it is said by the session. A client is
    /// owned once.
    pub(crate) fn owned_by(&self, owner: Owner) {
        self.browse.owned_by(owner);
    }

    /// Record on the sign-in of the session that owns the client that the
    /// gateway named the person whose key is `person_key` as who `access`
    /// is (`crate::session::SignInKept::record_person_key`). Whether the
    /// sign-in names them now: one that will not take the record does not,
    /// and nothing is kept of them. A sign-in that cannot record them is
    /// said by the session once, as `session.keep-failed`, and the client
    /// keeps nothing more for the rest of its life, whoever it kept for:
    /// nothing is written, or recorded, after it. A client no session owns
    /// records nothing.
    pub async fn record_person_key(&self, access: &str, person_key: &str) -> bool {
        self.browse.record_person_key(access, person_key).await
    }

    /// Write nothing more of what the client keeps, for the rest of its
    /// life: what its session does before it forgets its saved sign-in. It
    /// returns once a write under way has finished, its check of the
    /// sign-in included, so nothing the forget then deletes is written
    /// after it.
    pub(crate) async fn stop_persisting(&self) {
        self.browse.stop_persisting().await;
    }

    /// Stop. The queries end first, so nothing they had in flight asks
    /// again of a transport that is going, and the save each owed is made,
    /// and waited for: one its storage refuses is said, by a session that
    /// owns the client, before the session ends. Then the transport closes,
    /// so every stream ends and every request still pending fails as
    /// closed; then the client's own bus ends. Closing twice is closing
    /// once.
    ///
    /// Before anything is disposed, the places the closing flush may write
    /// are taken: those noted so far, when no fetch is in flight and no
    /// refetch is owed. A save then owed does not hold them back, because
    /// the flush is that save.
    pub async fn close(&self) {
        // Before anything is disposed: disposing the refresher clears what
        // it owed, and disposing a cache drops its fetch in flight.
        if let Some(places) = self.refresher.places() {
            places.close(|| !self.refresher.owes_a_refetch() && !self.browse.kept_fetching());
        }
        self.refresher.dispose();
        self.browse.dispose();
        self.gather.dispose();
        self.match_.dispose();
        self.browse.flushed().await;
        self.transport.close().await;
        self.own.destroy();
    }
}

impl Drop for XynologClient {
    fn drop(&mut self) {
        self.own.destroy();
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::channels::{BRIDGED_CHANNELS, BrowseClick};
    use crate::errors::TransportErrorCode;
    use crate::testing::{FaultyTransport, as_id};
    use crate::types::{AnchorRect, BrowseClickEvent};

    #[tokio::test]
    async fn a_report_holding_a_number_with_no_json_text_returns_the_refusal_and_sends_nothing() {
        let transport = FaultyTransport::new(BRIDGED_CHANNELS, vec![]);
        let wire: Arc<dyn Transport> = Arc::new(transport.clone());
        let timing = ClientTiming::default();
        let links = Links {
            transport: wire.clone(),
            wire: Bus::new(wire, timing),
            own: EventBus::new(),
            timing,
        };
        for number in [f64::NAN, f64::INFINITY, f64::NEG_INFINITY] {
            let click = BrowseClickEvent {
                anchor_rect: Some(AnchorRect {
                    x: number,
                    y: 0.0,
                    width: 1.0,
                    height: 1.0,
                    top: 0.0,
                    right: 1.0,
                    bottom: 1.0,
                    left: 0.0,
                }),
                annotation_id: as_id("ann-1"),
            };
            match links.report::<BrowseClick>(&click) {
                Err(XynologError::Transport(refusal)) => {
                    assert_eq!(refusal.code, TransportErrorCode::Error, "{number}");
                }
                reported => panic!("a report at {number} gave {reported:?}"),
            }
        }
        tokio::task::yield_now().await;
        let sent = transport.emitted();
        assert!(sent.is_empty(), "a refused report sent {sent:?}");
    }
}
