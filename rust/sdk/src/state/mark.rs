//! Marking, as one resource's state: the annotation being composed, and the
//! delegated job that is running.
//!
//! **The pending annotation.** A selection (`client.mark.request`) becomes
//! the annotation pending. Submitting it (`client.mark.submit`) creates it,
//! and it stops being pending when the knowledge base says it is recorded; a
//! creation that fails leaves it pending and says `mark:create-error` on the
//! client's own bus. `cancel_pending` drops it.
//!
//! A request and a submission are signals on the client's own bus that name
//! the resource they are for, and a unit acts only on its own. A delegation,
//! a cancel and a dismissal are asked of the unit itself. So several units
//! over one client, one per open resource, do not answer for each other.
//!
//! **The delegated job.** `request_delegate` asks for one: the `mark` job of
//! the parameters it is given, for this unit's resource. The motivation those
//! parameters state is held until the job ends. The job is held as the queue
//! has it, from its creation, and stays once it has ended, until it is
//! dismissed (`dismiss_job`) or the next is asked for. Why it ended without
//! completing is held with it.

use super::delegated::Delegated;
use super::{Held, Tasks, said, signal};
use crate::channels::{Channel, MarkCreateError, MarkRequested, MarkSubmit};
use crate::client::XynologClient;
use crate::errors::{DelegationFailure, XynologError};
use crate::event_bus::BusFrames;
use crate::prelude::MarkNamespace;
use crate::state_unit::StateUnit;
use crate::types::{
    AnnotationTarget, Envelope, Job, MarkAnnotationRequest, MarkJobParams, MarkSubmitEvent,
    Motivation, PendingAnnotation, ResourceErrorEvent, ResourceId, UserId,
};
use std::sync::Arc;
use tokio::sync::watch;

struct Shared {
    client: Arc<XynologClient>,
    resource_id: ResourceId,
    pending: Held<Option<PendingAnnotation>>,
    delegated: Arc<Delegated<Option<Motivation>>>,
    tasks: Tasks,
}

impl Shared {
    fn failed<C: Channel<Payload = ResourceErrorEvent>>(&self, error: &XynologError) {
        signal::<C>(
            &self.client,
            &ResourceErrorEvent {
                resource_id: self.resource_id.clone(),
                message: error.to_string(),
            },
            Envelope::default(),
        );
    }
}

/// See the module's documentation.
pub struct MarkStateUnit {
    shared: Arc<Shared>,
}

impl MarkStateUnit {
    /// The marking of `resource_id`.
    pub fn new(client: Arc<XynologClient>, resource_id: &ResourceId) -> MarkStateUnit {
        let heard = client
            .bus()
            .frames_among(&[MarkRequested::NAME, MarkSubmit::NAME]);
        let shared = Arc::new(Shared {
            client,
            resource_id: resource_id.clone(),
            pending: Held::new(None),
            delegated: Delegated::new(None),
            tasks: Tasks::new(),
        });
        shared.tasks.spawn(listen(shared.clone(), heard));
        MarkStateUnit { shared }
    }

    /// The annotation being composed, or none. Its selector is what
    /// `client.mark.submit` takes.
    pub fn pending_annotation(&self) -> watch::Receiver<Option<PendingAnnotation>> {
        self.shared.pending.read()
    }

    /// The motivation of the delegated job that is under way, or none.
    pub fn delegating_motivation(&self) -> watch::Receiver<Option<Motivation>> {
        self.shared.delegated.under_way()
    }

    /// The job asked for last, as the queue has it and then as it ended. None
    /// before the queue has it, and once dismissed.
    pub fn job(&self) -> watch::Receiver<Option<Job>> {
        self.shared.delegated.job()
    }

    /// Why the last job ended without completing: it failed or was cancelled,
    /// or it could be followed no further. None while one is under way, after
    /// one that completed, and once dismissed.
    pub fn failure(&self) -> watch::Receiver<Option<DelegationFailure>> {
        self.shared.delegated.failure()
    }

    /// Delegate the annotating of this unit's resource as a `mark` job of
    /// these parameters, as `client.mark.delegate` does.
    pub fn request_delegate(&self, params: impl Into<MarkJobParams>, asked_of: Option<&UserId>) {
        let params: MarkJobParams = params.into();
        let motivation = params.motivation();
        let shared = &self.shared;
        let delegation = shared
            .client
            .mark
            .delegate(&shared.resource_id, params, asked_of);
        shared
            .delegated
            .show(&shared.tasks, Some(motivation), delegation);
    }

    /// Drop the annotation that is pending.
    pub fn cancel_pending(&self) {
        self.shared.pending.set(None);
    }

    /// Show the last job no more, nor why it ended.
    pub fn dismiss_job(&self) {
        self.shared.delegated.dismiss();
    }
}

async fn listen(shared: Arc<Shared>, mut heard: BusFrames) {
    while let Some(frame) = heard.next().await {
        // A signal that was missed is not known, and one refused says nothing
        // to act on.
        let Ok(Ok(frame)) = frame else { continue };
        if let Some(request) = said::<MarkRequested>(&frame) {
            if request.source == shared.resource_id {
                shared.pending.set(Some(PendingAnnotation {
                    selector: request.selector,
                    motivation: request.motivation,
                }));
            }
        } else if let Some(submission) = said::<MarkSubmit>(&frame)
            && submission.source == shared.resource_id
        {
            shared.tasks.spawn(create(shared.clone(), submission));
        }
    }
}

/// The annotation stops being pending here, when its own creation is
/// recorded, and not on any creation's reply: a reply does not say which
/// resource it was for, so another viewer's would drop this one's selection.
async fn create(shared: Arc<Shared>, submission: MarkSubmitEvent) {
    let created = shared
        .client
        .mark
        .annotation(
            MarkAnnotationRequest {
                body: submission.body,
                ..MarkAnnotationRequest::new(
                    submission.motivation,
                    AnnotationTarget {
                        selector: Some(submission.selector),
                        ..AnnotationTarget::new(shared.resource_id.clone())
                    },
                )
            },
            None,
        )
        .await;
    match created {
        Ok(_) => shared.pending.set(None),
        Err(error) => shared.failed::<MarkCreateError>(&error),
    }
}

impl StateUnit for MarkStateUnit {
    fn dispose(&self) {
        self.shared.tasks.stop();
        self.shared.pending.end();
        self.shared.delegated.end();
    }
}

impl Drop for MarkStateUnit {
    fn drop(&mut self) {
        self.dispose();
    }
}
