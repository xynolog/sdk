//! Beckon: attention. The drives go over the wire, to every other
//! participant, and resolve with how many the gateway reached, or with no
//! count when it kept none; the signals are this viewer's own and never
//! leave the client.

use crate::channels::{BeckonFocus, BeckonHover, BeckonSparkle, BrowseClick, BrowseResourceOpen};
use crate::client::Links;
use crate::errors::XynologError;
use crate::prelude::BeckonNamespace;
use crate::types::Envelope;
use crate::types::{AnnotationId, ResourceId};
use crate::types::{
    BeckonFocusEvent, BeckonHoverEvent, BeckonSparkleEvent, BrowseClickEvent,
    BrowseResourceOpenEvent,
};

pub struct Beckon {
    links: Links,
}

impl Beckon {
    pub(crate) fn new(links: Links) -> Beckon {
        Beckon { links }
    }
}

impl BeckonNamespace for Beckon {
    /// Point the other participants at an annotation, or, with none, at the
    /// resource as a whole.
    async fn attention(
        &self,
        resource_id: &ResourceId,
        annotation_id: Option<&AnnotationId>,
    ) -> Result<Option<u64>, XynologError> {
        self.links
            .drive::<BeckonFocus>(&BeckonFocusEvent {
                annotation_id: annotation_id.cloned(),
                resource_id: resource_id.clone(),
            })
            .await
    }

    /// Open an annotation on the other participants' screens.
    async fn click(&self, annotation_id: &AnnotationId) -> Result<Option<u64>, XynologError> {
        self.links
            .drive::<BrowseClick>(&BrowseClickEvent {
                // A viewer's own geometry: another participant's screen
                // receives none.
                anchor_rect: None,
                annotation_id: annotation_id.clone(),
            })
            .await
    }

    /// Open a resource on the other participants' screens.
    async fn open_resource(&self, resource_id: &ResourceId) -> Result<Option<u64>, XynologError> {
        self.links
            .drive::<BrowseResourceOpen>(&BrowseResourceOpenEvent {
                resource_id: resource_id.clone(),
            })
            .await
    }

    /// Sparkle an annotation on every participant's viewer.
    async fn sparkle_all(&self, annotation_id: &AnnotationId) -> Result<Option<u64>, XynologError> {
        self.links
            .drive::<BeckonSparkle>(&BeckonSparkleEvent {
                annotation_id: annotation_id.clone(),
            })
            .await
    }

    /// Signal: this viewer hovers an annotation, or none.
    fn hover(&self, annotation_id: Option<&AnnotationId>) -> Result<(), XynologError> {
        self.links.signal::<BeckonHover>(
            &BeckonHoverEvent {
                annotation_id: annotation_id.cloned(),
            },
            Envelope::default(),
        )
    }

    /// Signal: sparkle an annotation on this viewer alone.
    fn sparkle(&self, annotation_id: &AnnotationId) -> Result<(), XynologError> {
        self.links.signal::<BeckonSparkle>(
            &BeckonSparkleEvent {
                annotation_id: annotation_id.clone(),
            },
            Envelope::default(),
        )
    }
}
