//! What an application holds beside its knowledge bases: the list of the
//! ones it has registered, which of them is active, the active one's session,
//! and what a person has open in each.
//!
//! **One session is live at a time**, the active knowledge base's. Making
//! another active closes it first: its readers see no session, then the new
//! one. Activations do not overlap, and one that was overtaken while it
//! waited does nothing. `session_activating` is true while one is under way,
//! which is what tells "a session is coming" from "there is none". It
//! activates only a knowledge base it holds an entry of: any other id is
//! refused (`XynologError::UnknownKb`), and nothing it holds or keeps
//! changes, since only a sign-in adds an entry.
//!
//! **It forgets what it holds, or what is stored.** Signing out of a
//! knowledge base, or removing one, acts on an id the registry holds an
//! entry of, or one a sign-in is stored for though it holds no entry of it,
//! as another context's removal or a write cut short can leave one: that
//! sign-in is forgotten as any is, so no credential stays stored for want of
//! an entry. Any other id names nothing, and is refused
//! (`XynologError::UnknownKb`), with nothing it holds or keeps changed.
//!
//! **Look up by address, verify by did.** A sign-in lands on the entry, among
//! those at the address, whose did is the one the knowledge base reported, or
//! on a new entry. The address, the entry a person re-authenticated and the
//! row they clicked say what they believed, and are reported back, never
//! acted on. So an entry's did never changes, and its label and last read are
//! written only from an answer that carried its did.
//!
//! **What is open is per knowledge base**, and shown only while that
//! knowledge base has a live session. When a session comes up, the knowledge
//! base is asked who it is and each open resource is checked against it:
//!
//! - a resource the knowledge base says does not exist is closed; one whose
//!   check failed any other way stays open;
//! - a different knowledge base answering voids what was open and where the
//!   person was, and raises the conflict for a host to show. The entry is
//!   left as it was written;
//! - no answer is no verdict, and changes nothing.
//!
//! **The browser is the one reader of each session's errors**, from the
//! first thing the session said until its errors end; the factory that
//! built it reads none of them. Each of the session's own errors is said on
//! the browser's (`errors`). A request refused for lack of permission is
//! said at once, through the session's signals. A refusal for want of a
//! valid token is renewed by the transport that met it, and the browser
//! does nothing with it, nor with any other failure of the transport.
//!
//! Every change to what is open is made against what the storage holds, as
//! one step, so two contexts that each open a resource both keep theirs. A
//! write the storage refuses changes nothing, there or here: a method that
//! writes returns the storage's error, and `close` returns one made in the
//! background.
//!
//! **What another context writes, it follows**, save which knowledge base
//! is active, which is each browser's own
//! (protocol/specs/src/session/registry-cases.json, `writtenElsewhere`). It
//! holds the knowledge bases the storage holds, and when the active one is
//! gone from them, makes the first left active, or none, as its own removal
//! does. When the active one's sign-in is deleted, its session ends and it
//! stays active with none, as its own sign-out leaves it; when one is stored
//! while it holds no session, it opens one over it. Another context's
//! `activeKey`, and the other knowledge bases' sign-ins, change nothing it
//! holds, and it writes nothing in answer to them.
//!
//! `close` is the graceful end. A browser is built inside a Tokio runtime.

use super::factory::{SessionFactory, SessionFactoryOptions};
use super::open_resource::{apply_tab_checks, sort_open_resources};
use super::signals::SessionSignals;
use super::stored::{
    forget_kept, is_token_expired, kb_of_session_key, load_knowledge_bases, replace_stored_session,
    save_knowledge_bases, session_key, store_session, stored_session,
};
use super::xynolog_session::XynologSession;
use super::{
    ACTIVE_KEY, KNOWLEDGE_BASES_KEY, LAST_VIEWED_RESOURCE_BY_KB_KEY, OPEN_RESOURCES_BY_KB_KEY,
};
use crate::errors::{
    BusRequestErrorCode, SessionError, SessionSaid, TransportErrorCode, UnknownKbError,
    XynologError,
};
use crate::event_bus::EventBus;
use crate::kept_for_first_reader::KeptForFirstReader;
use crate::locked;
use crate::prelude::BrowseNamespace;
use crate::required::read_as;
use crate::resources::primary_media_type;
use crate::state::{Held, Tasks};
use crate::storage::{SessionStorage, StorageSubscription};
use crate::timing::CHECKS_AT_ONCE_COUNT;
use crate::transport::Events;
use crate::types::OpenResource;
use crate::types::{
    Expected, KbEndpoint, KbIdentityConflict, KbRead, KbReadVerdict, KbReadVerdictConflict,
    KbReadVerdictNoVerdict, KbReadVerdictRecorded, KbSessionStatus, KnowledgeBase,
    NewKnowledgeBase, ResourceId, SignInOutcome, SignedIn, StoredSession, TabCheck, TabCheckGone,
    TabCheckReady, TabCheckUnknown,
};
use std::collections::{HashMap, VecDeque};
use std::sync::atomic::{AtomicBool, Ordering};
use std::sync::{Arc, Mutex};
use std::time::{SystemTime, UNIX_EPOCH};
use tokio::sync::watch;
use tokio::task::{JoinHandle, JoinSet};

pub struct XynologBrowserConfig {
    /// Where everything the browser keeps is kept.
    pub storage: Arc<dyn SessionStorage>,
    /// What builds a knowledge base's session.
    pub session_factory: Arc<dyn SessionFactory>,
}

/// What the browser keeps in memory of what its storage holds.
#[derive(Default)]
struct Kept {
    open_by_kb: HashMap<String, Vec<OpenResource>>,
    last_viewed_by_kb: HashMap<String, ResourceId>,
    /// How many activations are under way or waiting their turn.
    activations: usize,
}

struct Inner {
    storage: Arc<dyn SessionStorage>,
    factory: Arc<dyn SessionFactory>,
    kbs: Held<Vec<KnowledgeBase>>,
    active_kb_id: Held<Option<String>>,
    active_session: Held<Option<Arc<XynologSession>>>,
    active_signals: Held<Option<Arc<SessionSignals>>>,
    /// The reading of the live session's errors (`Inner::read`).
    active_reading: Mutex<Option<JoinHandle<()>>>,
    /// Sessions taken out in answer to another context, each closed in the
    /// background; `close` closes what is still here.
    closing: Mutex<Vec<Ended>>,
    session_activating: Held<bool>,
    open_resources: Held<Vec<OpenResource>>,
    last_viewed_resource: Held<Option<ResourceId>>,
    identity_token: Held<Option<String>>,
    errors: KeptForFirstReader<SessionError>,
    bus: EventBus,
    kept: Mutex<Kept>,
    /// One activation at a time.
    turn: tokio::sync::Mutex<()>,
    tasks: Tasks,
    /// The first failure of what it ran in the background: `close` returns it.
    task_failure: Mutex<Option<Box<dyn std::error::Error + Send + Sync>>>,
    storage_changes: Mutex<Option<StorageSubscription>>,
    closed: AtomicBool,
}

/// See the module's documentation.
pub struct XynologBrowser {
    inner: Arc<Inner>,
}

/// What is stored of each knowledge base's open resources, each entry held
/// to `OpenResource` by the table; none for what does not read as that.
fn open_by_kb_in(stored: &str) -> Option<HashMap<String, Vec<OpenResource>>> {
    let kept: HashMap<String, Vec<serde_json::Value>> = serde_json::from_str(stored).ok()?;
    kept.into_iter()
        .map(|(kb_id, entries)| {
            let open = entries
                .into_iter()
                .map(read_as)
                .collect::<Result<_, _>>()
                .ok()?;
            Some((kb_id, open))
        })
        .collect()
}

fn open_by_kb(stored: Option<&str>) -> HashMap<String, Vec<OpenResource>> {
    stored.and_then(open_by_kb_in).unwrap_or_default()
}

fn by_kb<T: serde::de::DeserializeOwned>(stored: Option<&str>) -> HashMap<String, T> {
    stored
        .and_then(|stored| serde_json::from_str(stored).ok())
        .unwrap_or_default()
}

fn milliseconds(at: SystemTime) -> u64 {
    at.duration_since(UNIX_EPOCH)
        .map_or(0, |since| since.as_millis() as u64)
}

impl XynologBrowser {
    /// A browser over what the storage holds. What was read is what is
    /// kept: an entry that did not read as a knowledge base is gone from the
    /// storage too. A storage that refuses those writes is the error, and no
    /// browser is made.
    pub fn new(
        config: XynologBrowserConfig,
    ) -> Result<XynologBrowser, Box<dyn std::error::Error + Send + Sync>> {
        let storage = config.storage;
        let kbs = load_knowledge_bases(storage.as_ref());
        let active = storage
            .get(ACTIVE_KEY)
            .filter(|stored| kbs.iter().any(|kb| kb.id == *stored))
            .or_else(|| kbs.first().map(|kb| kb.id.clone()));
        let inner = Arc::new(Inner {
            kept: Mutex::new(Kept {
                open_by_kb: open_by_kb(storage.get(OPEN_RESOURCES_BY_KB_KEY).as_deref()),
                last_viewed_by_kb: by_kb(storage.get(LAST_VIEWED_RESOURCE_BY_KB_KEY).as_deref()),
                ..Kept::default()
            }),
            storage,
            factory: config.session_factory,
            kbs: Held::new(Vec::new()),
            active_kb_id: Held::new(None),
            active_session: Held::new(None),
            active_signals: Held::new(None),
            active_reading: Mutex::new(None),
            closing: Mutex::new(Vec::new()),
            session_activating: Held::new(false),
            open_resources: Held::new(Vec::new()),
            last_viewed_resource: Held::new(None),
            identity_token: Held::new(None),
            errors: KeptForFirstReader::new(),
            bus: EventBus::new(),
            turn: tokio::sync::Mutex::new(()),
            tasks: Tasks::new(),
            task_failure: Mutex::new(None),
            storage_changes: Mutex::new(None),
            closed: AtomicBool::new(false),
        });
        inner.put_kbs(kbs)?;
        inner.put_active_id(active.clone())?;

        let heard = Arc::downgrade(&inner);
        // A storage may tell of a change on a thread of its own: what the
        // browser does in answer runs on the runtime it was built in.
        let runtime = tokio::runtime::Handle::current();
        *locked(&inner.storage_changes) = inner.storage.subscribe(Arc::new(move |key, value| {
            if let Some(inner) = heard.upgrade() {
                let _in_runtime = runtime.enter();
                inner.written_elsewhere(key, value);
            }
        }));

        if let Some(active) = active {
            let starting = inner.clone();
            inner.spawn(async move { starting.set_active_kb(Some(active)).await });
        }
        Ok(XynologBrowser { inner })
    }

    // ── What it holds ───────────────────────────────────────────────────

    /// The registered knowledge bases.
    pub fn kbs(&self) -> watch::Receiver<Vec<KnowledgeBase>> {
        self.inner.kbs.read()
    }

    /// The id of the active knowledge base. It names the one meant: its
    /// session may still be on its way, or there may be none.
    pub fn active_kb_id(&self) -> watch::Receiver<Option<String>> {
        self.inner.active_kb_id.read()
    }

    /// The active knowledge base's session, when it has one.
    pub fn active_session(&self) -> watch::Receiver<Option<Arc<XynologSession>>> {
        self.inner.active_session.read()
    }

    /// What a host shows about the active session. There exactly when the
    /// session is.
    pub fn active_signals(&self) -> watch::Receiver<Option<Arc<SessionSignals>>> {
        self.inner.active_signals.read()
    }

    /// Whether a session is being brought up.
    pub fn session_activating(&self) -> watch::Receiver<bool> {
        self.inner.session_activating.read()
    }

    /// What is open in the active knowledge base, in order. Empty while it
    /// has no live session.
    pub fn open_resources(&self) -> watch::Receiver<Vec<OpenResource>> {
        self.inner.open_resources.read()
    }

    /// The resource last viewed in the active knowledge base. None while it
    /// has no live session, and never another knowledge base's.
    pub fn last_viewed_resource(&self) -> watch::Receiver<Option<ResourceId>> {
        self.inner.last_viewed_resource.read()
    }

    /// What went wrong with a session: each of its own errors, as it said
    /// them, and a factory's refusal to build one. The first reader is given
    /// the latest `ERRORS_KEPT_FOR_FIRST_READER_COUNT` said since the browser
    /// was made, the oldest dropped beyond that; each later one, what is said
    /// from then on. It ends when the browser does, and a reader who comes
    /// after that, the first among them, is given nothing.
    pub fn errors(&self) -> Events<SessionError> {
        self.inner.errors.read()
    }

    /// The token of an identity the host's environment supplies.
    pub fn identity_token(&self) -> watch::Receiver<Option<String>> {
        self.inner.identity_token.read()
    }

    pub fn set_identity_token(&self, token: Option<&str>) {
        self.inner.identity_token.set(token.map(str::to_owned));
    }

    /// Where the browser keeps what it keeps: what a sign-in that is under
    /// way is remembered in, too.
    pub fn storage(&self) -> &Arc<dyn SessionStorage> {
        &self.inner.storage
    }

    /// The application's own bus: what its parts say to each other whether
    /// or not a knowledge base is active. Apart from a client's own bus,
    /// which carries what happens in one knowledge base.
    pub fn bus(&self) -> &EventBus {
        &self.inner.bus
    }

    // ── The knowledge bases ─────────────────────────────────────────────

    /// Register a knowledge base that a sign-in reached, keep its tokens,
    /// and make it the active one.
    pub async fn add_kb(
        &self,
        input: NewKnowledgeBase,
        session: &StoredSession,
    ) -> Result<KnowledgeBase, Box<dyn std::error::Error + Send + Sync>> {
        self.inner.add_kb(input, session).await
    }

    /// Forget a knowledge base: its entry, its saved sign-in, what was open
    /// in it and where the person was, and have the sign-in's issuer told so
    /// its refresh token is good for nothing, as a sign-out has it told. If
    /// it was active, the first of the others becomes active. Then what its
    /// client kept of the person the
    /// sign-in named goes, as forgetting a saved sign-in has it go: deleted
    /// once the client has closed, so nothing its closing saves is left
    /// (protocol/specs/src/session/persisted-cases.json, `forget`). An id
    /// the registry holds no entry of, and no sign-in is stored for, is
    /// refused (`XynologError::UnknownKb`), and nothing changes.
    pub async fn remove_kb(
        &self,
        id: &str,
    ) -> Result<(), Box<dyn std::error::Error + Send + Sync>> {
        let inner = &self.inner;
        inner.forgettable(id)?;
        let forgotten = replace_stored_session(inner.storage.as_ref(), id, None)?;
        inner.revoke(forgotten.as_ref());
        inner.forget_open_of(id)?;
        let rest: Vec<KnowledgeBase> = inner
            .kbs
            .now()
            .into_iter()
            .filter(|kb| kb.id != id)
            .collect();
        let next = rest.first().map(|kb| kb.id.clone());
        inner.put_kbs(rest)?;
        if inner.active_kb_id.now().as_deref() == Some(id) {
            inner.set_active_kb(next).await?;
        }
        forget_kept(inner.storage.as_ref(), id, forgotten.as_ref())
    }

    /// Write what a knowledge base last said of itself onto its entry. Its
    /// endpoint is not changed in place, and its did is never changed.
    pub fn update_kb(
        &self,
        id: &str,
        label: Option<&str>,
        last_read: Option<KbRead>,
    ) -> Result<(), Box<dyn std::error::Error + Send + Sync>> {
        self.inner.update_kb(id, label, last_read)
    }

    /// What the credential stored for a knowledge base says, read without
    /// asking anyone.
    pub fn kb_session_status(&self, kb_id: &str) -> KbSessionStatus {
        match stored_session(self.inner.storage.as_ref(), kb_id) {
            None => KbSessionStatus::SignedOut,
            Some(stored) if is_token_expired(&stored.access.0, SystemTime::now()) => {
                KbSessionStatus::Expired
            }
            Some(_) => KbSessionStatus::Authenticated,
        }
    }

    /// Make a knowledge base the active one, or none. Resolves when its
    /// session is up, or when it is known there will be none. An id the
    /// registry holds no entry of is refused (`XynologError::UnknownKb`),
    /// and nothing changes.
    pub async fn set_active_kb(
        &self,
        id: Option<&str>,
    ) -> Result<(), Box<dyn std::error::Error + Send + Sync>> {
        self.inner.set_active_kb(id.map(str::to_owned)).await
    }

    /// Keep new tokens for a registered knowledge base and bring its session
    /// up on them. A session it already had is closed and replaced. The
    /// saved sign-in they replace is forgotten: what its client kept of the
    /// person it named goes, deleted once that client has closed, even when
    /// the new sign-in turns out to be theirs, as a new sign-in names nobody
    /// until its gateway names them
    /// (protocol/specs/src/session/persisted-cases.json, `forget`). An id
    /// the registry holds no entry of is refused
    /// (`XynologError::UnknownKb`), and nothing is kept.
    pub async fn sign_in(
        &self,
        id: &str,
        session: &StoredSession,
    ) -> Result<(), Box<dyn std::error::Error + Send + Sync>> {
        self.inner.sign_in(id, session).await
    }

    /// The registry's half of a sign-in: land it on the entry for the
    /// knowledge base that answered. See the module's documentation.
    pub async fn signed_in(
        &self,
        signed_in: SignedIn,
    ) -> Result<SignInOutcome, Box<dyn std::error::Error + Send + Sync>> {
        let inner = &self.inner;
        let did = crate::identity::kb_did(&signed_in.description.domain);
        let label = signed_in.description.name.clone();
        let last_read = KbRead::of(&signed_in.description, SystemTime::now());
        let kbs = inner.kbs.now();
        let at_address: Vec<&KnowledgeBase> = kbs
            .iter()
            .filter(|kb| same_place(&kb.endpoint, &signed_in.endpoint))
            .collect();
        // An address with several entries singles out no belief of its own.
        let believed = match &signed_in.kb_id {
            Some(id) => kbs.iter().find(|kb| kb.id == *id),
            None if at_address.len() == 1 => Some(at_address[0]),
            None => None,
        };
        let expected = match (signed_in.expected_did, believed) {
            (Some(did), _) => Some(Expected {
                did,
                name: signed_in.expected_name,
            }),
            (None, Some(believed)) => Some(Expected {
                did: believed.did.clone(),
                name: Some(believed.label.clone()),
            }),
            (None, None) => None,
        };

        let kb = match at_address.iter().find(|kb| kb.did == did) {
            Some(answered) => {
                let id = answered.id.clone();
                let kb = KnowledgeBase {
                    label: label.clone(),
                    last_read: Some(last_read.clone()),
                    ..(*answered).clone()
                };
                inner.update_kb(&id, Some(&label), Some(last_read))?;
                inner.sign_in(&id, &signed_in.session).await?;
                kb
            }
            None => {
                inner
                    .add_kb(
                        NewKnowledgeBase {
                            label,
                            did,
                            endpoint: signed_in.endpoint,
                            last_read: Some(last_read),
                        },
                        &signed_in.session,
                    )
                    .await?
            }
        };
        Ok(SignInOutcome { kb, expected })
    }

    /// Sign out of a knowledge base: forget its saved sign-in, and have the
    /// issuer told so its refresh token is good for nothing. If it is
    /// active, its session is closed. Then what its client kept of the
    /// person the sign-in named goes, as forgetting a saved sign-in has it
    /// go: deleted once the client has closed, so nothing its closing saves
    /// is left (protocol/specs/src/session/persisted-cases.json, `forget`).
    /// A sign-in that named nobody leaves nothing known to be theirs. An id
    /// the registry holds no entry of, and no sign-in is stored for, is
    /// refused (`XynologError::UnknownKb`), and nothing changes.
    pub async fn sign_out(&self, id: &str) -> Result<(), Box<dyn std::error::Error + Send + Sync>> {
        let inner = &self.inner;
        if inner.closed() {
            return Ok(());
        }
        inner.forgettable(id)?;
        let forgotten = replace_stored_session(inner.storage.as_ref(), id, None)?;
        inner.revoke(forgotten.as_ref());
        // Said again, so whoever shows each knowledge base's status reads it anew.
        inner.kbs.raise(inner.kbs.now());
        inner.close_if_active(id).await;
        forget_kept(inner.storage.as_ref(), id, forgotten.as_ref())
    }

    // ── What is open ────────────────────────────────────────────────────

    /// Open a resource in the active knowledge base, or, when it is open
    /// already, take its name and what else is stated of it.
    pub fn add_open_resource(
        &self,
        id: &ResourceId,
        name: &str,
        media_type: Option<&str>,
        storage_uri: Option<&str>,
    ) -> Result<(), Box<dyn std::error::Error + Send + Sync>> {
        self.inner.mutate_open_resources(|mut open| {
            match open.iter_mut().find(|resource| &resource.id == id) {
                Some(resource) => {
                    resource.name = name.to_owned();
                    if let Some(media_type) = media_type {
                        resource.media_type = Some(media_type.to_owned());
                    }
                    if let Some(storage_uri) = storage_uri {
                        resource.storage_uri = Some(storage_uri.to_owned());
                    }
                }
                None => open.push(OpenResource {
                    id: id.clone(),
                    name: name.to_owned(),
                    opened_at: milliseconds(SystemTime::now()),
                    // After the last place taken, not the count: a place
                    // freed by a removal is not handed out twice.
                    order: open
                        .iter()
                        .map(|resource| resource.order + 1)
                        .max()
                        .unwrap_or(0),
                    media_type: media_type.map(str::to_owned),
                    storage_uri: storage_uri.map(str::to_owned),
                }),
            }
            open
        })
    }

    pub fn remove_open_resource(
        &self,
        id: &ResourceId,
    ) -> Result<(), Box<dyn std::error::Error + Send + Sync>> {
        self.inner.mutate_open_resources(|mut open| {
            open.retain(|resource| &resource.id != id);
            open
        })
    }

    pub fn update_open_resource_name(
        &self,
        id: &ResourceId,
        name: &str,
    ) -> Result<(), Box<dyn std::error::Error + Send + Sync>> {
        self.inner.mutate_open_resources(|mut open| {
            for resource in open.iter_mut().filter(|resource| &resource.id == id) {
                resource.name = name.to_owned();
            }
            open
        })
    }

    /// Move the open resource at one place in the visible list to another.
    /// A place that is not in the list moves nothing.
    pub fn reorder_open_resources(
        &self,
        from: usize,
        to: usize,
    ) -> Result<(), Box<dyn std::error::Error + Send + Sync>> {
        self.inner.mutate_open_resources(|open| {
            if from >= open.len() || to >= open.len() {
                return open;
            }
            let mut ordered = sort_open_resources(open);
            let moved = ordered.remove(from);
            ordered.insert(to, moved);
            for (place, resource) in ordered.iter_mut().enumerate() {
                resource.order = place as u64;
            }
            ordered
        })
    }

    /// The resource a person is looking at, in the active knowledge base.
    /// Nothing is recorded while it has no live session.
    pub fn set_last_viewed_resource(
        &self,
        resource_id: &ResourceId,
    ) -> Result<(), Box<dyn std::error::Error + Send + Sync>> {
        self.inner.set_last_viewed_resource(resource_id)
    }

    /// Ask the active knowledge base to describe itself again, and say what
    /// it answered. Asking is not activating: an answer as the entry is
    /// recorded on it, and a different knowledge base answering is reported.
    /// Nothing is voided and nothing raised.
    pub async fn read_active_kb(
        &self,
    ) -> Result<KbReadVerdict, Box<dyn std::error::Error + Send + Sync>> {
        let inner = &self.inner;
        match (inner.active_session.now(), inner.active_kb_id.now()) {
            (Some(session), Some(kb_id)) => inner.read_kb(&session, &kb_id).await,
            _ => Ok(KbReadVerdict::NoVerdict(KbReadVerdictNoVerdict::new())),
        }
    }

    /// End the browser: its session's client is closed, then the session
    /// ends, and what the session said is read to the end of its errors;
    /// then everything the browser holds ends. It returns once what it was
    /// running has stopped, and the first failure of any of it is the
    /// error. Closing twice is closing once.
    pub async fn close(&self) -> Result<(), Box<dyn std::error::Error + Send + Sync>> {
        let inner = &self.inner;
        if inner.closed.swap(true, Ordering::SeqCst) {
            return Ok(());
        }
        if let Some(ended) = inner.take_session() {
            ended.close().await;
        }
        let left = std::mem::take(&mut *locked(&inner.closing));
        for ended in left {
            ended.close().await;
        }
        // A close made from inside the browser's own work does not wait for
        // the task it runs in, and stops it last, after its own last wait.
        let own = inner.tasks.stop_and_wait().await;
        inner.end();
        if let Some(own) = own {
            own.abort();
        }
        locked(&inner.task_failure).take().map_or(Ok(()), Err)
    }
}

impl Drop for XynologBrowser {
    fn drop(&mut self) {
        self.inner.closed.store(true, Ordering::SeqCst);
        self.inner.end();
    }
}

/// Whether two endpoints are one place: for a gateway, its origin; for a
/// loaded knowledge base, its id.
fn same_place(one: &KbEndpoint, other: &KbEndpoint) -> bool {
    match (one, other) {
        (KbEndpoint::HttpEndpoint(one), KbEndpoint::HttpEndpoint(other)) => one.same_address(other),
        (KbEndpoint::LocalEndpoint(one), KbEndpoint::LocalEndpoint(other)) => {
            one.kb_id == other.kb_id
        }
        _ => false,
    }
}

/// A live session, what a host shows about it, and the browser's reading of
/// its errors, taken out of the browser to be closed.
struct Ended {
    session: Arc<XynologSession>,
    signals: Option<Arc<SessionSignals>>,
    reading: Option<JoinHandle<()>>,
}

impl Ended {
    /// The client the session was built with closes, which the session only
    /// used, and makes the saves its caches owe; then the session ends, so
    /// what those saves meet is said before its errors end, and a renewal
    /// it had under way finishes, keeping what it brings. The browser
    /// reads them to their end, and then the signals end, which that
    /// reading says a refusal through. The factory built the client and the
    /// session for this browser.
    async fn close(self) {
        self.session.client().close().await;
        crate::state_unit::StateUnit::dispose(self.session.as_ref());
        self.session.renewals_finished().await;
        if let Some(reading) = self.reading {
            // It ends with the session's errors; a panic in it is not the
            // close's to give.
            let _ = reading.await;
        }
        if let Some(signals) = self.signals {
            crate::state_unit::StateUnit::dispose(signals.as_ref());
        }
    }
}

impl Inner {
    fn closed(&self) -> bool {
        self.closed.load(Ordering::SeqCst)
    }

    /// End everything the browser holds. Its session is closed by whoever
    /// took it out first; one still in it, as a dropped browser leaves it,
    /// is read no more.
    fn end(&self) {
        self.tasks.stop();
        if let Some(reading) = locked(&self.active_reading).take() {
            reading.abort();
        }
        *locked(&self.storage_changes) = None;
        self.errors.end();
        self.kbs.end();
        self.active_kb_id.end();
        self.active_session.end();
        self.active_signals.end();
        self.session_activating.end();
        self.open_resources.end();
        self.last_viewed_resource.end();
        self.identity_token.end();
        self.bus.destroy();
    }

    fn failed(&self, error: SessionError) {
        self.errors.say(error);
    }

    /// Run `work` for as long as the browser lives: `close` returns the
    /// first failure of what it ran.
    /// Have the issuer of `forgotten`, a sign-in just forgotten, told so its
    /// refresh token is good for nothing (RFC 7009), in the background and
    /// as a best effort. Forgetting is the local act, and waits on no
    /// issuer: one that refuses or does not answer changes nothing held or
    /// kept, and keeps nobody in a session they asked to end.
    fn revoke(self: &Arc<Self>, forgotten: Option<&StoredSession>) {
        if let Some(stored) = forgotten {
            let revoking = self.factory.revoke(stored.clone());
            self.spawn(async move {
                revoking.await;
                Ok(())
            });
        }
    }

    fn spawn(
        self: &Arc<Self>,
        work: impl Future<Output = Result<(), Box<dyn std::error::Error + Send + Sync>>>
        + Send
        + 'static,
    ) {
        let failing = Arc::downgrade(self);
        self.tasks.spawn(async move {
            if let Err(failure) = work.await
                && let Some(inner) = failing.upgrade()
            {
                let mut first = locked(&inner.task_failure);
                if first.is_none() {
                    *first = Some(failure);
                }
            }
        });
    }

    fn put_kbs(
        &self,
        kbs: Vec<KnowledgeBase>,
    ) -> Result<(), Box<dyn std::error::Error + Send + Sync>> {
        if self.closed() {
            return Ok(());
        }
        save_knowledge_bases(self.storage.as_ref(), &kbs)?;
        self.kbs.raise(kbs);
        Ok(())
    }

    fn put_active_id(
        &self,
        id: Option<String>,
    ) -> Result<(), Box<dyn std::error::Error + Send + Sync>> {
        if self.closed() {
            return Ok(());
        }
        match &id {
            Some(id) => self.storage.set(ACTIVE_KEY, id),
            None => self.storage.delete(ACTIVE_KEY),
        }?;
        self.active_kb_id.set(id);
        Ok(())
    }

    fn update_kb(
        &self,
        id: &str,
        label: Option<&str>,
        last_read: Option<KbRead>,
    ) -> Result<(), Box<dyn std::error::Error + Send + Sync>> {
        let mut kbs = self.kbs.now();
        for kb in kbs.iter_mut().filter(|kb| kb.id == id) {
            if let Some(label) = label {
                kb.label = label.to_owned();
            }
            if let Some(last_read) = &last_read {
                kb.last_read = Some(last_read.clone());
            }
        }
        self.put_kbs(kbs)
    }

    async fn add_kb(
        self: &Arc<Self>,
        input: NewKnowledgeBase,
        session: &StoredSession,
    ) -> Result<KnowledgeBase, Box<dyn std::error::Error + Send + Sync>> {
        let kb = KnowledgeBase {
            id: uuid::Uuid::new_v4().to_string(),
            label: input.label,
            did: input.did,
            endpoint: input.endpoint,
            last_read: input.last_read,
        };
        store_session(self.storage.as_ref(), &kb.id, session)?;
        let mut kbs = self.kbs.now();
        kbs.push(kb.clone());
        self.put_kbs(kbs)?;
        self.set_active_kb(Some(kb.id.clone())).await?;
        Ok(kb)
    }

    async fn sign_in(
        self: &Arc<Self>,
        id: &str,
        session: &StoredSession,
    ) -> Result<(), Box<dyn std::error::Error + Send + Sync>> {
        if self.closed() {
            return Ok(());
        }
        self.held(id)?;
        let replaced = replace_stored_session(self.storage.as_ref(), id, Some(session))?;
        // A session it already has is on the old tokens: it is closed, and
        // the one built next reads the new ones.
        self.close_if_active(id).await;
        forget_kept(self.storage.as_ref(), id, replaced.as_ref())?;
        self.set_active_kb(Some(id.to_owned())).await
    }

    /// Refuse an id the registry holds no entry of.
    fn held(&self, id: &str) -> Result<(), XynologError> {
        if self.kbs.now().iter().any(|kb| kb.id == id) {
            Ok(())
        } else {
            Err(UnknownKbError {
                kb_id: id.to_owned(),
            }
            .into())
        }
    }

    /// Refuse to forget an id the registry holds no entry of and no sign-in
    /// is stored for.
    fn forgettable(&self, id: &str) -> Result<(), XynologError> {
        match self.storage.get(&session_key(id)) {
            Some(_) => Ok(()),
            None => self.held(id),
        }
    }

    /// Close the knowledge base's session, when it is the active one's.
    async fn close_if_active(&self, id: &str) {
        if self.active_kb_id.now().as_deref() == Some(id)
            && let Some(ended) = self.take_session()
        {
            ended.close().await;
        }
    }

    // ── The active session ──────────────────────────────────────────────

    /// Take the live session out: its readers see none, and what is open is
    /// shown no more. Whoever takes it closes it.
    fn take_session(&self) -> Option<Ended> {
        let session = self.active_session.now()?;
        let signals = self.active_signals.now();
        let reading = locked(&self.active_reading).take();
        self.active_session.raise(None);
        self.active_signals.raise(None);
        self.project();
        Some(Ended {
            session,
            signals,
            reading,
        })
    }

    /// The signals first: putting the session is what starts the checks of
    /// it, and a conflict they find is said through the signals. A session
    /// is put once, so what is open is checked once per session.
    fn put_session(
        self: &Arc<Self>,
        session: Arc<XynologSession>,
        signals: Arc<SessionSignals>,
        reading: JoinHandle<()>,
    ) {
        *locked(&self.active_reading) = Some(reading);
        self.active_signals.raise(Some(signals));
        self.active_session.raise(Some(session.clone()));
        self.project();
        let checking = self.clone();
        self.spawn(async move { checking.validate_open_resources(session).await });
    }

    async fn set_active_kb(
        self: &Arc<Self>,
        id: Option<String>,
    ) -> Result<(), Box<dyn std::error::Error + Send + Sync>> {
        if self.closed() {
            return Ok(());
        }
        if let Some(id) = &id {
            self.held(id)?;
        }
        let previous = self.active_kb_id.now();
        if id == previous && self.active_session.now().is_some() {
            return Ok(());
        }
        // Said at once: what is meant now is `id`, and no session is live.
        // An activation that waited reads this to learn it was overtaken.
        if previous != id {
            self.put_active_id(id.clone())?;
        }
        let ended = self.take_session();

        self.activating(1);
        {
            let _turn = self.turn.lock().await;
            if let Some(ended) = ended {
                ended.close().await;
            }
            if !self.closed() && self.active_kb_id.now() == id {
                // One left live by whoever had the turn before.
                if let Some(left) = self.take_session() {
                    left.close().await;
                }
                if let Some(id) = &id {
                    self.activate(id).await;
                }
            }
        }
        self.activating(-1);
        Ok(())
    }

    fn activating(&self, change: isize) {
        let mut kept = locked(&self.kept);
        kept.activations = kept.activations.saturating_add_signed(change);
        self.session_activating.set(kept.activations > 0);
    }

    async fn activate(self: &Arc<Self>, id: &str) {
        let Some(kb) = self.kbs.now().into_iter().find(|kb| kb.id == id) else {
            return;
        };
        // The signals exist before the session does: the session says it is
        // over through them, and may be over before it is ready.
        let signals = Arc::new(SessionSignals::new());
        let built = self.factory.session(SessionFactoryOptions {
            kb,
            storage: self.storage.clone(),
            signals: signals.clone(),
        });
        let session = match built {
            Ok(session) => Arc::new(session),
            Err(refused) => {
                self.failed(refused);
                return;
            }
        };
        // Read before anything is awaited, as the session's first reader:
        // what it said as it started is read too.
        let reading = self.read(&session, signals.clone());
        session.ready().await;
        if self.closed() || self.active_kb_id.now().as_deref() != Some(id) {
            Ended {
                session,
                signals: Some(signals),
                reading: Some(reading),
            }
            .close()
            .await;
            return;
        }
        self.put_session(session, signals, reading);
    }

    /// Read what `session` says, as the one reader of its errors, from the
    /// first thing it said until they end: each of its own errors is said on
    /// the browser's, and a refusal for lack of permission, which has no
    /// remedy, is said through `signals`. Any other failure of its transport,
    /// a refusal for want of a valid token among them, is not acted on. The
    /// reading holds neither the session nor the browser, so it never keeps
    /// either alive.
    fn read(
        self: &Arc<Self>,
        session: &XynologSession,
        signals: Arc<SessionSignals>,
    ) -> JoinHandle<()> {
        let mut errors = session.errors();
        let saying = Arc::downgrade(self);
        tokio::spawn(async move {
            while let Some(said) = errors.next().await {
                // What was missed is not known, and is not acted on.
                let Ok(said) = said else { continue };
                match said {
                    SessionSaid::Session(error) => {
                        if let Some(inner) = saying.upgrade() {
                            inner.failed(error);
                        }
                    }
                    SessionSaid::Transport(failure) => {
                        if failure.code == TransportErrorCode::Forbidden {
                            signals.notify_permission_denied(Some(&failure.message));
                        }
                    }
                }
            }
        })
    }

    // ── What is shown ───────────────────────────────────────────────────

    /// Show what is open, and where the person was, in the active knowledge
    /// base: only while it has a live session.
    fn project(&self) {
        let live = self
            .active_kb_id
            .now()
            .filter(|_| self.active_session.now().is_some());
        let (open, viewed) = {
            let kept = locked(&self.kept);
            match &live {
                Some(kb_id) => (
                    sort_open_resources(kept.open_by_kb.get(kb_id).cloned().unwrap_or_default()),
                    kept.last_viewed_by_kb.get(kb_id).cloned(),
                ),
                None => (Vec::new(), None),
            }
        };
        self.open_resources.set(open);
        self.last_viewed_resource.set(viewed);
    }

    /// The id of the active knowledge base, when it has a live session.
    fn live_kb_id(&self) -> Option<String> {
        self.active_kb_id
            .now()
            .filter(|_| self.active_session.now().is_some())
    }

    /// Change what is open in the active knowledge base, against what the
    /// storage holds, as one step.
    fn mutate_open_resources(
        &self,
        mutate: impl Fn(Vec<OpenResource>) -> Vec<OpenResource>,
    ) -> Result<(), Box<dyn std::error::Error + Send + Sync>> {
        let Some(kb_id) = self.live_kb_id() else {
            return Ok(());
        };
        let mut committed = None;
        self.storage
            .update(OPEN_RESOURCES_BY_KB_KEY, &mut |stored| {
                let mut open = open_by_kb(stored);
                let list = open.remove(&kb_id).unwrap_or_default();
                open.insert(kb_id.clone(), mutate(list));
                let (next, written) = match crate::json_number::to_string(&open) {
                    Ok(written) => (Some(written), Ok(open)),
                    Err(refused) => (stored.map(str::to_owned), Err(refused)),
                };
                committed = Some(written);
                next
            })?;
        if let Some(open) = committed.transpose()? {
            locked(&self.kept).open_by_kb = open;
        }
        self.project();
        Ok(())
    }

    fn set_last_viewed_resource(
        &self,
        resource_id: &ResourceId,
    ) -> Result<(), Box<dyn std::error::Error + Send + Sync>> {
        let Some(kb_id) = self.live_kb_id() else {
            return Ok(());
        };
        self.mutate_last_viewed(|viewed| {
            viewed.insert(kb_id.clone(), resource_id.clone());
        })
    }

    fn mutate_last_viewed(
        &self,
        mutate: impl Fn(&mut HashMap<String, ResourceId>),
    ) -> Result<(), Box<dyn std::error::Error + Send + Sync>> {
        let mut committed = None;
        self.storage
            .update(LAST_VIEWED_RESOURCE_BY_KB_KEY, &mut |stored| {
                let mut viewed: HashMap<String, ResourceId> = by_kb(stored);
                mutate(&mut viewed);
                let (next, written) = match serde_json::to_string(&viewed) {
                    Ok(written) => (Some(written), Ok(viewed)),
                    Err(refused) => (stored.map(str::to_owned), Err(refused)),
                };
                committed = Some(written);
                next
            })?;
        if let Some(viewed) = committed.transpose()? {
            locked(&self.kept).last_viewed_by_kb = viewed;
        }
        self.project();
        Ok(())
    }

    /// Forget what was open in a knowledge base and where the person was.
    fn forget_open_of(&self, kb_id: &str) -> Result<(), Box<dyn std::error::Error + Send + Sync>> {
        let mut open = None;
        self.storage
            .update(OPEN_RESOURCES_BY_KB_KEY, &mut |stored| {
                let mut by = open_by_kb(stored);
                by.remove(kb_id);
                let (next, written) = match crate::json_number::to_string(&by) {
                    Ok(written) => (Some(written), Ok(by)),
                    Err(refused) => (stored.map(str::to_owned), Err(refused)),
                };
                open = Some(written);
                next
            })?;
        if let Some(open) = open.transpose()? {
            locked(&self.kept).open_by_kb = open;
        }
        self.mutate_last_viewed(|viewed| {
            viewed.remove(kb_id);
        })
    }

    /// Another context wrote what the browser keeps. See the module's
    /// documentation.
    fn written_elsewhere(self: &Arc<Self>, key: &str, value: Option<&str>) {
        if self.closed() {
            return;
        }
        if key == KNOWLEDGE_BASES_KEY {
            self.knowledge_bases_written_elsewhere();
            return;
        }
        // A sign-in is the active one's when it is heard.
        if let Some(active) = self.active_kb_id.now()
            && kb_of_session_key(key) == Some(active.as_str())
        {
            self.active_sign_in_written_elsewhere(active, value.is_some());
            return;
        }
        // What does not read as what the key keeps, and a deletion, leave
        // what is held as it is.
        let Some(value) = value else { return };
        match key {
            OPEN_RESOURCES_BY_KB_KEY => {
                if let Some(open) = open_by_kb_in(value) {
                    locked(&self.kept).open_by_kb = open;
                }
            }
            LAST_VIEWED_RESOURCE_BY_KB_KEY => {
                if let Ok(viewed) = serde_json::from_str(value) {
                    locked(&self.kept).last_viewed_by_kb = viewed;
                }
            }
            _ => return,
        }
        self.project();
    }

    /// Another context wrote the list of knowledge bases: hold what it
    /// holds, writing nothing back. When the active one is gone from it, the
    /// first left is made active, or none, as a removal here does; its
    /// sign-in and what was open in it the other context forgot.
    fn knowledge_bases_written_elsewhere(self: &Arc<Self>) {
        let kbs = load_knowledge_bases(self.storage.as_ref());
        let gone = self
            .active_kb_id
            .now()
            .is_some_and(|active| kbs.iter().all(|kb| kb.id != active));
        self.kbs.raise(kbs);
        if gone {
            let activating = self.clone();
            // The first left when the activation runs: a later write may
            // have taken the first left now.
            self.spawn(async move {
                let next = activating.kbs.now().first().map(|kb| kb.id.clone());
                activating.set_active_kb(next).await
            });
        }
    }

    /// Another context wrote the active knowledge base's sign-in. Deleted,
    /// its session ends and it stays active with none, as a sign-out here
    /// leaves it; what was kept for its person the other context forgot.
    /// Stored while no session of it is held or being made, a session is
    /// opened over it. Written anew under a session, the session goes on:
    /// its client follows its own sign-in.
    fn active_sign_in_written_elsewhere(self: &Arc<Self>, id: String, stored: bool) {
        if !stored {
            if let Some(ended) = self.take_session() {
                locked(&self.closing).push(ended);
                let closing = self.clone();
                self.spawn(async move {
                    let ended = locked(&closing.closing).pop();
                    if let Some(ended) = ended {
                        ended.close().await;
                    }
                    Ok(())
                });
            }
        } else if self.active_session.now().is_none() && locked(&self.kept).activations == 0 {
            let activating = self.clone();
            self.spawn(async move { activating.set_active_kb(Some(id)).await });
        }
    }

    // ── The checks a session's arrival starts ───────────────────────────

    async fn validate_open_resources(
        self: &Arc<Self>,
        session: Arc<XynologSession>,
    ) -> Result<(), Box<dyn std::error::Error + Send + Sync>> {
        // The session's own knowledge base: by the time this runs, another
        // may be the active one.
        let kb_id = session.kb().id.clone();
        let is_live = |inner: &Inner| {
            !inner.closed()
                && inner
                    .active_session
                    .now()
                    .is_some_and(|live| live.id() == session.id())
        };

        // Who it is, first: if a different knowledge base is answering,
        // every answer about a resource would be an answer to a question
        // asked of the wrong one.
        if let KbReadVerdict::Conflict(KbReadVerdictConflict { observed_did, .. }) =
            self.read_kb(&session, &kb_id).await?
        {
            // The read was of this session's knowledge base: what it voids
            // is the active one's, so only while this is still the active one.
            if is_live(self) {
                return self.void_for_conflict(&kb_id, observed_did);
            }
            return Ok(());
        }

        // What the storage holds, not what is in memory: another context
        // may have opened a resource before this session came up.
        let ids: VecDeque<ResourceId> =
            by_kb::<Vec<OpenResource>>(self.storage.get(OPEN_RESOURCES_BY_KB_KEY).as_deref())
                .remove(&kb_id)
                .unwrap_or_default()
                .into_iter()
                .map(|resource| resource.id)
                .collect();
        if ids.is_empty() {
            return Ok(());
        }
        let waiting = Arc::new(Mutex::new(ids));
        let mut lanes = JoinSet::new();
        for _ in 0..CHECKS_AT_ONCE_COUNT {
            let (waiting, session) = (waiting.clone(), session.clone());
            lanes.spawn(async move {
                let mut checked = Vec::new();
                loop {
                    let Some(id) = locked(&waiting).pop_front() else {
                        return checked;
                    };
                    let check = check_open_resource(&session, &id).await;
                    checked.push((id, check));
                }
            });
        }
        let mut checks = HashMap::new();
        while let Some(lane) = lanes.join_next().await {
            checks.extend(lane.unwrap_or_default());
        }
        if !is_live(self) {
            return Ok(());
        }
        self.mutate_open_resources(|open| apply_tab_checks(open, &checks))
    }

    /// Ask the knowledge base to describe itself, against the entry it is
    /// asked as. If it is the one the entry says, its name and branch are
    /// recorded on the entry. Otherwise nothing is recorded.
    ///
    /// A did is read one way only. It is not unique, so one that differs
    /// says a different knowledge base answered, and one that matches says
    /// nothing about what is in it: that is each resource's own check.
    async fn read_kb(
        &self,
        session: &XynologSession,
        kb_id: &str,
    ) -> Result<KbReadVerdict, Box<dyn std::error::Error + Send + Sync>> {
        let Some(expected_did) = self
            .kbs
            .now()
            .into_iter()
            .find(|kb| kb.id == kb_id)
            .map(|kb| kb.did)
        else {
            return Ok(KbReadVerdict::NoVerdict(KbReadVerdictNoVerdict::new()));
        };
        let Ok(description) = session.client().browse.kb().await else {
            return Ok(KbReadVerdict::NoVerdict(KbReadVerdictNoVerdict::new()));
        };
        let observed_did = crate::identity::kb_did(&description.domain);
        if observed_did != expected_did {
            return Ok(KbReadVerdict::Conflict(KbReadVerdictConflict::new(
                observed_did,
                description.name,
            )));
        }
        if self.closed() {
            return Ok(KbReadVerdict::NoVerdict(KbReadVerdictNoVerdict::new()));
        }
        self.update_kb(
            kb_id,
            Some(&description.name),
            Some(KbRead::of(&description, SystemTime::now())),
        )?;
        Ok(KbReadVerdict::Recorded(KbReadVerdictRecorded::new()))
    }

    /// What an activation does when a different knowledge base answered for
    /// the active entry: void what claims to be about the entry's contents,
    /// both at once, and raise the conflict. Registering the knowledge base
    /// that answered is a person's act.
    fn void_for_conflict(
        &self,
        kb_id: &str,
        observed_did: String,
    ) -> Result<(), Box<dyn std::error::Error + Send + Sync>> {
        let Some(expected_did) = self
            .kbs
            .now()
            .into_iter()
            .find(|kb| kb.id == kb_id)
            .map(|kb| kb.did)
        else {
            return Ok(());
        };
        self.mutate_open_resources(|_| Vec::new())?;
        self.mutate_last_viewed(|viewed| {
            viewed.remove(kb_id);
        })?;
        if let Some(signals) = self.active_signals.now() {
            signals.notify_kb_identity_conflict(KbIdentityConflict {
                expected_did,
                observed_did,
            });
        }
        Ok(())
    }
}

/// One open resource's verdict. Asking for it freshly also puts what it
/// answered in the client's cache, where a viewer reads it.
async fn check_open_resource(session: &XynologSession, id: &ResourceId) -> TabCheck {
    match session.client().browse.resource(id).fresh().await {
        Ok(descriptor) => TabCheck::Ready(TabCheckReady {
            media_type: primary_media_type(&descriptor).map(str::to_owned),
            ..TabCheckReady::new(descriptor.name)
        }),
        Err(failure)
            if matches!(
                failure.downcast_ref::<XynologError>(),
                Some(XynologError::Bus(answer)) if answer.code == BusRequestErrorCode::NotFound
            ) =>
        {
            TabCheck::Gone(TabCheckGone::new())
        }
        // Anything else is a symptom, not a verdict.
        Err(_) => TabCheck::Unknown(TabCheckUnknown::new()),
    }
}

#[cfg(test)]
mod tests {
    //! What the checks of a session do once it is no longer the live one.
    //! A session is put and replaced by tasks that do not wait for each
    //! other, so its checks can end after another session took its place.
    //! No order of calls from outside makes that happen on one thread, so
    //! these call the checks themselves.

    use super::*;
    use crate::client::ClientTiming;
    use crate::identity::kb_did;
    use crate::testing::{ScriptedSessions, SharedStorage};
    use crate::timing::TransportTiming;
    use crate::types::{HttpEndpoint, HttpEndpointProtocol};
    use serde_json::{Value, json};
    use std::collections::HashSet;
    use std::time::Duration;

    const A: &str = "kb-a";
    const B: &str = "kb-b";

    /// What a knowledge base's gateway says: who it is, and which resources
    /// it does not have.
    struct Says {
        description: Value,
        gone: HashSet<String>,
    }

    /// Scripted sessions of knowledge bases that say what the test told
    /// them to, and every request one answered: the knowledge base's id
    /// and the operation.
    struct Gateways {
        sessions: ScriptedSessions,
        said: Arc<Mutex<HashMap<String, Says>>>,
        answered: Arc<Mutex<Vec<(String, String)>>>,
    }

    fn asked_about(payload: &serde_json::Map<String, Value>) -> String {
        payload
            .get("resourceId")
            .and_then(Value::as_str)
            .unwrap_or_default()
            .to_owned()
    }

    impl Gateways {
        fn new() -> Gateways {
            let said: Arc<Mutex<HashMap<String, Says>>> = Arc::default();
            let answered: Arc<Mutex<Vec<(String, String)>>> = Arc::default();
            let (answering, refusing, recording) = (said.clone(), said.clone(), answered.clone());
            let sessions = ScriptedSessions::answering(
                move |kb_id, operation, payload| {
                    locked(&recording).push((kb_id.to_owned(), operation.to_owned()));
                    match operation {
                        "browse:kb-requested" => locked(&answering)
                            .get(kb_id)
                            .map(|says| Some(says.description.clone()))
                            .ok_or_else(|| "the knowledge base does not answer".to_owned()),
                        "browse:resource-requested" => {
                            let id = asked_about(payload);
                            Ok(Some(json!({
                                "resource": {
                                    "@context": "https://schema.org", "@id": id,
                                    "name": format!("name-{id}"), "representations": [],
                                },
                                "lastSequence": 1,
                            })))
                        }
                        other => Err(format!("{other} is not answered here")),
                    }
                },
                None,
                ClientTiming::default(),
                TransportTiming::default(),
            );
            sessions.refuse_when(move |kb_id, operation, payload| {
                let gone = locked(&refusing)
                    .get(kb_id)
                    .is_some_and(|says| says.gone.contains(&asked_about(payload)));
                (operation == "browse:resource-requested" && gone)
                    .then(|| json!({ "code": "not-found", "message": "no such resource" }))
            });
            Gateways {
                sessions,
                said,
                answered,
            }
        }

        fn says(&self, kb_id: &str, description: Value, gone: &[&str]) {
            let gone = gone.iter().map(|id| (*id).to_owned()).collect();
            locked(&self.said).insert(kb_id.to_owned(), Says { description, gone });
        }
    }

    fn entry(id: &str, domain: &str, port: u16) -> KnowledgeBase {
        let endpoint = HttpEndpoint::new("localhost", port, HttpEndpointProtocol::Http);
        KnowledgeBase {
            id: id.to_owned(),
            label: id.to_owned(),
            did: kb_did(domain),
            endpoint: KbEndpoint::HttpEndpoint(endpoint),
            last_read: None,
        }
    }

    /// A browser whose live session is B's, with `r1` open and last viewed
    /// in both knowledge bases; and a session of A that is not the live one.
    async fn replaced(
        gateways: &Gateways,
        kbs: [KnowledgeBase; 2],
    ) -> (XynologBrowser, Arc<XynologSession>) {
        let storage = Arc::new(SharedStorage::new());
        save_knowledge_bases(storage.as_ref(), &kbs).expect("stored");
        storage.set(ACTIVE_KEY, B).expect("stored");
        let opened = json!([{ "id": "r1", "name": "R1", "openedAt": 1, "order": 0 }]);
        storage
            .set(
                OPEN_RESOURCES_BY_KB_KEY,
                &json!({ A: opened, B: opened }).to_string(),
            )
            .expect("stored");
        storage
            .set(
                LAST_VIEWED_RESOURCE_BY_KB_KEY,
                &json!({ A: "r1", B: "r1" }).to_string(),
            )
            .expect("stored");
        let browser = XynologBrowser::new(XynologBrowserConfig {
            storage: storage.clone(),
            session_factory: Arc::new(gateways.sessions.clone()),
        })
        .expect("a browser");
        let mut live = browser.active_session();
        tokio::time::timeout(Duration::from_secs(60), live.wait_for(Option::is_some))
            .await
            .expect("a session comes up")
            .expect("the browser lives");
        // The live session's own checks run.
        tokio::time::sleep(Duration::from_millis(1)).await;

        let [of_a, _] = kbs;
        let stale = gateways
            .sessions
            .session(SessionFactoryOptions {
                kb: of_a,
                storage,
                signals: Arc::new(SessionSignals::new()),
            })
            .expect("a session");
        stale.ready().await;
        (browser, Arc::new(stale))
    }

    fn shown(browser: &XynologBrowser) -> (Vec<String>, Option<String>) {
        (
            browser
                .open_resources()
                .borrow()
                .iter()
                .map(|resource| resource.id.to_string())
                .collect(),
            browser
                .last_viewed_resource()
                .borrow()
                .as_deref()
                .map(str::to_owned),
        )
    }

    #[tokio::test(start_paused = true)]
    async fn the_checks_of_a_replaced_session_are_of_its_own_knowledge_base_and_change_nothing_shown()
     {
        // One knowledge base in two places: one did, and each entry its own.
        let gateways = Gateways::new();
        let at = |name: &str, branch: &str| json!({ "name": name, "domain": "example.org", "gitBranch": branch });
        gateways.says(A, at("At A", "branch-a"), &["r1"]);
        gateways.says(B, at("At B", "branch-b"), &[]);
        let kbs = [entry(A, "example.org", 4000), entry(B, "example.org", 4001)];
        let (browser, stale) = replaced(&gateways, kbs).await;

        browser
            .inner
            .validate_open_resources(stale)
            .await
            .expect("the checks are kept");

        let said = |id: &str| {
            let kbs = browser.kbs().borrow().clone();
            let kb = kbs.into_iter().find(|kb| kb.id == id).expect("an entry");
            (kb.label, kb.last_read.and_then(|read| read.git_branch))
        };
        // What it said of itself is on its own entry, and not on the entry
        // of the knowledge base that is active.
        assert_eq!(said(A), ("At A".to_owned(), Some("branch-a".to_owned())));
        assert_eq!(said(B), ("At B".to_owned(), Some("branch-b".to_owned())));
        // It says `r1` is gone. That is not said of what is open now.
        assert_eq!(
            shown(&browser),
            (vec!["r1".to_owned()], Some("r1".to_owned()))
        );
    }

    #[tokio::test(start_paused = true)]
    async fn a_conflict_a_replaced_session_finds_voids_nothing_and_is_not_raised() {
        let gateways = Gateways::new();
        gateways.says(
            A,
            json!({ "name": "Another", "domain": "elsewhere.example" }),
            &[],
        );
        gateways.says(B, json!({ "name": "At B", "domain": "b.example" }), &[]);
        let kbs = [entry(A, "a.example", 4000), entry(B, "b.example", 4001)];
        let (browser, stale) = replaced(&gateways, kbs).await;

        browser
            .inner
            .validate_open_resources(stale)
            .await
            .expect("the checks are kept");

        // A knowledge base that turned out to be another is asked who it is
        // and nothing of any resource.
        let of_a: Vec<String> = locked(&gateways.answered)
            .iter()
            .filter(|(kb_id, _)| kb_id == A)
            .map(|(_, operation)| operation.clone())
            .collect();
        assert_eq!(of_a, ["browse:kb-requested"]);
        assert_eq!(
            shown(&browser),
            (vec!["r1".to_owned()], Some("r1".to_owned()))
        );
        let signals = browser.active_signals().borrow().clone().expect("signals");
        assert_eq!(*signals.kb_identity_conflict().borrow(), None);
        // Nor is where the person was in it forgotten.
        let viewed: HashMap<String, String> = by_kb(
            browser
                .storage()
                .get(LAST_VIEWED_RESOURCE_BY_KB_KEY)
                .as_deref(),
        );
        assert_eq!(viewed.get(A).map(String::as_str), Some("r1"));
    }
}

#[cfg(test)]
mod kept_for_first_reader {
    //! What a browser keeps of what it says before anyone reads its errors.
    //! Nothing from outside makes it say many of its own with nobody
    //! reading, so these say them themselves.

    use super::*;
    use crate::client::ClientTiming;
    use crate::errors::SessionErrorCode;
    use crate::testing::{ScriptedSessions, SharedStorage};
    use crate::timing::ERRORS_KEPT_FOR_FIRST_READER_COUNT;
    use crate::timing::TransportTiming;

    /// A browser with no knowledge bases, so it brings up no session.
    fn browser() -> XynologBrowser {
        XynologBrowser::new(XynologBrowserConfig {
            storage: Arc::new(SharedStorage::new()),
            session_factory: Arc::new(ScriptedSessions::new(
                None,
                ClientTiming::default(),
                TransportTiming::default(),
            )),
        })
        .expect("a browser")
    }

    fn failure(n: usize) -> SessionError {
        SessionError::new(
            SessionErrorCode::ConstructFailed,
            format!("failure {n}"),
            "kb-a",
        )
    }

    /// Everything `errors` says, to its end.
    async fn heard(mut errors: Events<SessionError>) -> Vec<SessionError> {
        let mut heard = Vec::new();
        while let Some(said) = errors.next().await {
            heard.push(said.expect("no error was missed"));
        }
        heard
    }

    #[tokio::test]
    async fn a_browser_nobody_has_read_keeps_the_latest_of_what_it_says_for_its_first_reader() {
        let browser = browser();
        let beyond = 5;
        let said: Vec<SessionError> = (0..ERRORS_KEPT_FOR_FIRST_READER_COUNT + beyond)
            .map(failure)
            .collect();
        for error in &said {
            browser.inner.failed(error.clone());
        }
        let errors = browser.errors();
        browser.close().await.expect("the browser closes");

        assert_eq!(heard(errors).await, said[beyond..].to_vec());
    }

    #[tokio::test]
    async fn a_first_reader_who_comes_after_the_browser_has_closed_hears_nothing() {
        let browser = browser();
        browser.inner.failed(failure(0));
        browser.close().await.expect("the browser closes");

        assert_eq!(heard(browser.errors()).await, Vec::<SessionError>::new());
    }
}

#[cfg(test)]
mod registry_cases {
    use super::*;
    use crate::client::ClientTiming;
    use crate::identity::kb_did;
    use crate::testing::{ScriptedSessions, SharedStorage};
    use crate::timing::TransportTiming;
    use crate::types::{AccessToken, HttpEndpoint, HttpEndpointProtocol};
    use serde_json::{Value, json};
    use std::collections::BTreeSet;
    use std::time::Duration;

    const A: &str = "kb-a";

    /// protocol/specs/src/session/registry-cases.json: when every SDK's
    /// registry takes two endpoints for one place, the order it shows the
    /// resources open in a knowledge base in, what activating one does, what
    /// signing out of one and removing one do, and what it does when another
    /// context writes what it keeps.
    const REGISTRY_CASES: &str = include_str!("../../specs/session/registry-cases.json");

    /// The ids a case lists under `name`.
    fn ids<'a>(case: &'a Value, name: &str) -> Vec<&'a str> {
        case[name]
            .as_array()
            .unwrap_or_else(|| panic!("a case lists its {name}"))
            .iter()
            .map(|id| id.as_str().expect("an id"))
            .collect()
    }

    /// The entry of a knowledge base, at an address of its own.
    fn entry(id: &str) -> KnowledgeBase {
        KnowledgeBase {
            id: id.to_owned(),
            label: id.to_owned(),
            did: kb_did(&format!("{id}.example.org")),
            endpoint: KbEndpoint::HttpEndpoint(HttpEndpoint::new(
                format!("{id}.localhost"),
                4000,
                HttpEndpointProtocol::Http,
            )),
            last_read: None,
        }
    }

    /// An entry of each id a case lists under `name`.
    fn entries(case: &Value, name: &str) -> Vec<KnowledgeBase> {
        ids(case, name).into_iter().map(entry).collect()
    }

    /// A sign-in stored for `id`, told apart from the others by its refresh
    /// token, its id.
    fn signed_in(id: &str) -> StoredSession {
        StoredSession::new(
            AccessToken(format!("access-{id}")),
            id,
            "a-client",
            "http://localhost:4000/token",
        )
    }

    /// A browser over `storage`, which holds `registered` and `active`,
    /// once the knowledge base it starts with is activated, as it is built:
    /// that comes first, or it would overtake what a case asks for.
    async fn opened(
        storage: Arc<SharedStorage>,
        sessions: Arc<ScriptedSessions>,
        registered: &[KnowledgeBase],
        active: Option<&str>,
    ) -> XynologBrowser {
        save_knowledge_bases(storage.as_ref(), registered).expect("stored");
        if let Some(active) = active {
            storage.set(ACTIVE_KEY, active).expect("stored");
        }
        let browser = XynologBrowser::new(XynologBrowserConfig {
            storage,
            session_factory: sessions,
        })
        .expect("a browser");
        if !registered.is_empty() {
            let mut live = browser.active_session();
            tokio::time::timeout(Duration::from_secs(60), live.wait_for(Option::is_some))
                .await
                .expect("the first session comes up in time")
                .expect("the browser is open");
        }
        if active.is_none() {
            browser
                .set_active_kb(None)
                .await
                .expect("none is made active");
        }
        browser
    }

    fn scripted() -> Arc<ScriptedSessions> {
        Arc::new(ScriptedSessions::new(
            None,
            ClientTiming::default(),
            TransportTiming::default(),
        ))
    }

    /// That `error` is the registry's refusal of `id`: the SDK's own error,
    /// naming it.
    fn refused_as_unknown(
        why: &str,
        error: &(dyn std::error::Error + Send + Sync + 'static),
        id: &str,
    ) {
        let Some(XynologError::UnknownKb(unknown)) = error.downcast_ref::<XynologError>() else {
            panic!("{why}: refused with another error: {error}");
        };
        assert_eq!(unknown.kb_id, id, "{why}");
        assert!(error.to_string().contains(id), "{why}: {error}");
    }

    #[tokio::test]
    async fn an_activation_is_as_the_shared_table_states() {
        let table: Value = serde_json::from_str(REGISTRY_CASES).expect("the table is JSON");
        let cases = table["activations"]
            .as_array()
            .expect("the table has activations");
        assert!(!cases.is_empty());
        for case in cases {
            let why = case["why"].as_str().expect("a case says why");
            let registered = entries(case, "registered");
            let active = case["active"].as_str();
            let activates = case["activates"]
                .as_str()
                .expect("a case says what it activates");
            let refused = case["refused"]
                .as_bool()
                .expect("a case says whether it is refused");
            let active_after = case["activeAfter"].as_str();

            let storage = Arc::new(SharedStorage::new());
            let browser = opened(storage.clone(), scripted(), &registered, active).await;
            assert_eq!(browser.active_kb_id().borrow().as_deref(), active, "{why}");

            match browser.set_active_kb(Some(activates)).await {
                Ok(()) => assert!(!refused, "{why}: it was not refused"),
                Err(error) => {
                    assert!(refused, "{why}: it was refused: {error}");
                    refused_as_unknown(why, error.as_ref(), activates);
                }
            }
            assert_eq!(
                browser.active_kb_id().borrow().as_deref(),
                active_after,
                "{why}: what it holds active"
            );
            assert_eq!(
                storage.get(ACTIVE_KEY).as_deref(),
                active_after,
                "{why}: what it keeps active"
            );
            assert_eq!(*browser.kbs().borrow(), registered, "{why}: what it holds");
            browser.close().await.expect("the browser closes");
        }
    }

    #[tokio::test]
    async fn forgetting_a_knowledge_base_is_as_the_shared_table_states() {
        let table: Value = serde_json::from_str(REGISTRY_CASES).expect("the table is JSON");
        let cases = table["forgets"].as_array().expect("the table has forgets");
        assert!(!cases.is_empty());
        for case in cases {
            let why = case["why"].as_str().expect("a case says why");
            let registered = entries(case, "registered");
            let stored = ids(case, "stored");
            let active = case["active"].as_str();
            let forgets = case["forgets"]
                .as_str()
                .expect("a case says what it forgets");
            let refused = case["refused"]
                .as_bool()
                .expect("a case says whether it is refused");
            let registered_after = ids(case, "registeredAfter");
            let stored_after = ids(case, "storedAfter");
            let active_after = case["activeAfter"].as_str();

            let storage = Arc::new(SharedStorage::new());
            for id in &stored {
                store_session(storage.as_ref(), id, &signed_in(id)).expect("stored");
            }
            let sessions = scripted();
            let browser = opened(storage.clone(), sessions.clone(), &registered, active).await;

            let forgotten = match case["by"].as_str().expect("a case says how it forgets") {
                "signOut" => browser.sign_out(forgets).await,
                "removal" => browser.remove_kb(forgets).await,
                other => panic!("{why}: a registry forgets by {other}"),
            };
            match forgotten {
                Ok(()) => assert!(!refused, "{why}: it was not refused"),
                Err(error) => {
                    assert!(refused, "{why}: it was refused: {error}");
                    refused_as_unknown(why, error.as_ref(), forgets);
                }
            }
            let held: Vec<String> = browser
                .kbs()
                .borrow()
                .iter()
                .map(|kb| kb.id.clone())
                .collect();
            assert_eq!(held, registered_after, "{why}: what it holds");
            let kept: Vec<String> = load_knowledge_bases(storage.as_ref())
                .into_iter()
                .map(|kb| kb.id)
                .collect();
            assert_eq!(kept, registered_after, "{why}: what it keeps");
            let named: BTreeSet<&str> = stored
                .iter()
                .copied()
                .chain(registered.iter().map(|kb| kb.id.as_str()))
                .chain([forgets])
                .collect();
            let stored_now: BTreeSet<&str> = named
                .into_iter()
                .filter(|id| storage.get(&session_key(id)).is_some())
                .collect();
            assert_eq!(
                stored_now,
                stored_after.iter().copied().collect(),
                "{why}: the sign-ins stored"
            );
            assert_eq!(
                browser.active_kb_id().borrow().as_deref(),
                active_after,
                "{why}: what it holds active"
            );
            assert_eq!(
                storage.get(ACTIVE_KEY).as_deref(),
                active_after,
                "{why}: what it keeps active"
            );
            // What it began in the background runs before it is closed.
            tokio::time::sleep(Duration::from_millis(1)).await;
            browser.close().await.expect("the browser closes");
            // Each sign-in it forgot, an id of `stored` not of
            // `storedAfter`, is revoked at its issuer, by a removal as by a
            // sign-out.
            let revoked: Vec<String> = sessions
                .revoked()
                .into_iter()
                .map(|revoked| revoked.refresh)
                .collect();
            let forgot: Vec<String> = stored
                .iter()
                .filter(|id| !stored_after.contains(*id))
                .map(|id| (*id).to_owned())
                .collect();
            assert_eq!(revoked, forgot, "{why}: each sign-in it forgot is revoked");
        }
    }

    /// Once what the browser does in answer to what it heard is done. On a
    /// paused clock time moves on only when every task waits, so a sleep
    /// lets what a write started run as far as it goes; an activation it
    /// started is then waited out, and what the session's arrival starts.
    async fn settled(browser: &XynologBrowser) {
        tokio::time::sleep(Duration::from_millis(1)).await;
        let mut activating = browser.session_activating();
        tokio::time::timeout(
            Duration::from_secs(60),
            activating.wait_for(|activating| !activating),
        )
        .await
        .expect("the activation ends in time")
        .expect("the browser is open");
        tokio::time::sleep(Duration::from_millis(1)).await;
    }

    /// The id of the knowledge base whose session the browser holds.
    fn session_of(browser: &XynologBrowser) -> Option<String> {
        browser
            .active_session()
            .borrow()
            .as_ref()
            .map(|session| session.kb().id.clone())
    }

    #[tokio::test(start_paused = true)]
    async fn what_another_context_writes_is_followed_as_the_shared_table_states() {
        let table: Value = serde_json::from_str(REGISTRY_CASES).expect("the table is JSON");
        let cases = table["writtenElsewhere"]
            .as_array()
            .expect("the table has writtenElsewhere");
        assert!(!cases.is_empty());
        for case in cases {
            let why = case["why"].as_str().expect("a case says why");
            let registered = ids(case, "registered");
            let stored = ids(case, "stored");
            let active = case["active"].as_str();
            let registered_then = ids(case, "registeredThen");
            let stored_then = ids(case, "storedThen");
            let active_then = case["activeThen"].as_str();
            let registered_after = ids(case, "registeredAfter");
            let active_after = case["activeAfter"].as_str();
            let session_after = case["sessionAfter"]
                .as_bool()
                .expect("a case says whether a session is held after");

            let storage = Arc::new(SharedStorage::new());
            let there = storage.context();
            for id in &stored {
                store_session(storage.as_ref(), id, &signed_in(id)).expect("stored");
            }
            let browser = opened(
                storage.clone(),
                scripted(),
                &entries(case, "registered"),
                active,
            )
            .await;
            // Its session of `active` is open when a sign-in is stored for
            // it: a browser opens one at its start whether or not, and its
            // own sign-out leaves it active with none.
            if let Some(active) = active
                && !stored.contains(&active)
            {
                browser.sign_out(active).await.expect("signed out");
            }
            settled(&browser).await;
            assert_eq!(
                browser.active_kb_id().borrow().as_deref(),
                active,
                "{why}: what it starts with active"
            );
            assert_eq!(
                session_of(&browser).as_deref(),
                active.filter(|active| stored.contains(active)),
                "{why}: the session it starts with"
            );

            for id in stored.iter().filter(|id| !stored_then.contains(id)) {
                there.delete(&session_key(id)).expect("deleted");
            }
            for id in stored_then.iter().filter(|id| !stored.contains(id)) {
                there
                    .set(&session_key(id), &signed_in(id).written().expect("written"))
                    .expect("stored");
            }
            if registered_then != registered {
                save_knowledge_bases(&there, &entries(case, "registeredThen")).expect("stored");
            }
            if active_then != active {
                match active_then {
                    Some(id) => there.set(ACTIVE_KEY, id),
                    None => there.delete(ACTIVE_KEY),
                }
                .expect("written");
            }
            for id in ids(case, "rewritten") {
                let anew = StoredSession {
                    access: AccessToken(format!("access-{id}-anew")),
                    ..signed_in(id)
                };
                there
                    .set(&session_key(id), &anew.written().expect("written"))
                    .expect("stored");
            }
            settled(&browser).await;

            let held: Vec<String> = browser
                .kbs()
                .borrow()
                .iter()
                .map(|kb| kb.id.clone())
                .collect();
            assert_eq!(held, registered_after, "{why}: what it holds");
            assert_eq!(
                browser.active_kb_id().borrow().as_deref(),
                active_after,
                "{why}: what it holds active"
            );
            assert_eq!(
                session_of(&browser).as_deref(),
                active_after.filter(|_| session_after),
                "{why}: the session it holds"
            );
            // It keeps under `activeKey` only an activation of its own:
            // another context's write of it stays.
            assert_eq!(
                storage.get(ACTIVE_KEY).as_deref(),
                if active_after != active {
                    active_after
                } else {
                    active_then
                },
                "{why}: what is kept active"
            );
            browser.close().await.expect("the browser closes");
        }
    }

    /// A browser over a storage that holds kb-a registered, signed in to
    /// and active, and `kept` for kb-a under `key`, once its session is open
    /// and what its arrival starts is done; and another context's handle on
    /// that storage.
    async fn signed_in_to(key: &str, kept: &Value) -> (XynologBrowser, SharedStorage) {
        let storage = Arc::new(SharedStorage::new());
        let there = storage.context();
        store_session(storage.as_ref(), A, &signed_in(A)).expect("stored");
        storage
            .set(key, &json!({ A: kept }).to_string())
            .expect("stored");
        let browser = opened(storage, scripted(), &[entry(A)], Some(A)).await;
        settled(&browser).await;
        (browser, there)
    }

    /// Another context writing `written` under `key`, or deleting it for
    /// null.
    fn write_elsewhere(there: &SharedStorage, key: &str, written: &Value) {
        match written {
            Value::String(written) => there.set(key, written),
            Value::Null => there.delete(key),
            other => panic!("what is written is text or null, not {other}"),
        }
        .expect("written");
    }

    fn shown(browser: &XynologBrowser) -> Vec<String> {
        browser
            .open_resources()
            .borrow()
            .iter()
            .map(|resource| resource.id.to_string())
            .collect()
    }

    #[tokio::test(start_paused = true)]
    async fn what_another_context_opens_is_shown_as_the_shared_table_states() {
        let table: Value = serde_json::from_str(REGISTRY_CASES).expect("the table is JSON");
        let cases = table["openWrittenElsewhere"]
            .as_array()
            .expect("the table has openWrittenElsewhere");
        assert!(!cases.is_empty());
        for case in cases {
            let why = case["why"].as_str().expect("a case says why");
            let open: Vec<&str> = case["open"]
                .as_array()
                .expect("a case says what is open")
                .iter()
                .map(|resource| resource["id"].as_str().expect("an id"))
                .collect();
            let (browser, there) = signed_in_to(OPEN_RESOURCES_BY_KB_KEY, &case["open"]).await;
            assert_eq!(shown(&browser), open, "{why}: what it shows at first");

            write_elsewhere(&there, OPEN_RESOURCES_BY_KB_KEY, &case["written"]);
            settled(&browser).await;

            assert_eq!(shown(&browser), ids(case, "shown"), "{why}");
            browser.close().await.expect("the browser closes");
        }
    }

    #[tokio::test(start_paused = true)]
    async fn what_another_context_views_is_held_as_the_shared_table_states() {
        let table: Value = serde_json::from_str(REGISTRY_CASES).expect("the table is JSON");
        let cases = table["viewedWrittenElsewhere"]
            .as_array()
            .expect("the table has viewedWrittenElsewhere");
        assert!(!cases.is_empty());
        for case in cases {
            let why = case["why"].as_str().expect("a case says why");
            let viewed = case["viewed"].as_str();
            let (browser, there) =
                signed_in_to(LAST_VIEWED_RESOURCE_BY_KB_KEY, &case["viewed"]).await;
            assert_eq!(
                browser.last_viewed_resource().borrow().as_deref(),
                viewed,
                "{why}: what it holds at first"
            );

            write_elsewhere(&there, LAST_VIEWED_RESOURCE_BY_KB_KEY, &case["written"]);
            settled(&browser).await;

            assert_eq!(
                browser.last_viewed_resource().borrow().as_deref(),
                case["viewedAfter"].as_str(),
                "{why}"
            );
            browser.close().await.expect("the browser closes");
        }
    }

    #[test]
    fn one_place_is_as_the_shared_table_states() {
        let table: Value = serde_json::from_str(REGISTRY_CASES).expect("the table is JSON");
        let cases = table["cases"].as_array().expect("the table has cases");
        assert!(!cases.is_empty());
        for case in cases {
            let why = case["why"].as_str().expect("a case says why");
            let one: KbEndpoint = serde_json::from_value(case["one"].clone()).expect("an endpoint");
            let other: KbEndpoint =
                serde_json::from_value(case["other"].clone()).expect("an endpoint");
            let same = case["samePlace"].as_bool().expect("a case says samePlace");
            assert_eq!(same_place(&one, &other), same, "{why}");
            assert_eq!(same_place(&other, &one), same, "{why}, the other way round");
        }
    }

    #[test]
    fn open_resources_are_shown_in_the_order_the_shared_table_states() {
        let table: Value = serde_json::from_str(REGISTRY_CASES).expect("the table is JSON");
        let cases = table["openResourceOrder"]
            .as_array()
            .expect("the table has an order of open resources");
        assert!(!cases.is_empty());
        for case in cases {
            let why = case["why"].as_str().expect("a case says why");
            let open: Vec<OpenResource> = match serde_json::from_value(case["open"].clone()) {
                Ok(open) => open,
                Err(error) => {
                    panic!(
                        "{why}: the open resources do not read as a registry keeps them: {error}"
                    )
                }
            };
            let shown: Vec<&str> = case["shown"]
                .as_array()
                .expect("a case says what is shown")
                .iter()
                .map(|id| id.as_str().expect("an id"))
                .collect();
            let sorted = sort_open_resources(open);
            let ids: Vec<&str> = sorted.iter().map(|resource| resource.id.as_str()).collect();
            assert_eq!(ids, shown, "{why}");
        }
    }
}
