//! Gather: assembling the context a model is given, and what refers to a
//! resource. The second is a query (`Cached`): it answers from the client's
//! cache, and the client's refresher (`super::refresher`) keeps it true.

use crate::cache::Cache;
use crate::cached::{Cached, Keyed};
use crate::channels::{GatherReferencedByRequested, GatherRequested, GatherResourceRequested};
use crate::client::Links;
use crate::errors::XynologError;
use crate::option_defaults::{
    GATHER_RESOURCE_DEPTH, GATHER_RESOURCE_INCLUDE_CONTENT, GATHER_RESOURCE_INCLUDE_SUMMARY,
    GATHER_RESOURCE_MAX_RESOURCES,
};
use crate::prelude::GatherNamespace;
use crate::running::Running;
use crate::state_unit::StateUnit;
use crate::types::{AnnotationId, ResourceId};
use crate::types::{
    GatherAnnotationComplete, GatherAnnotationOptions, GatherAnnotationRequest,
    GatherReferencedByRequest, GatherResourceOptions, GatherResourceRequest,
    GatherResourceRequestOptions, GatheredContext, GetReferencedByResponse, ReferencedByFilters,
};

/// A page of what refers to a resource: the resource, and which page.
pub(super) type ReferringPage = (ResourceId, ReferencedByFilters);

pub struct Gather {
    links: Links,
    /// Each page asked for of what refers to a resource. Kept as long as the
    /// client is: an answer of the graph, asked for again by the next client.
    pub(super) referenced_by: Cache<ReferringPage, GetReferencedByResponse>,
}

impl Gather {
    pub(crate) fn new(links: Links) -> Gather {
        let referenced_by = Cache::new({
            let links = links.clone();
            move |(resource_id, filters): ReferringPage| {
                let links = links.clone();
                async move {
                    let answer = links
                        .request::<GatherReferencedByRequested>(&GatherReferencedByRequest {
                            resource_id,
                            motivation: filters.motivation,
                            offset: filters.offset,
                            limit: filters.limit,
                        })
                        .await?;
                    Ok(answer.response)
                }
            }
        });
        Gather {
            links,
            referenced_by,
        }
    }

    /// End the query: every watcher's stream ends.
    pub(crate) fn dispose(&self) {
        self.referenced_by.dispose();
    }
}

impl GatherNamespace for Gather {
    /// A page of the annotations elsewhere that refer to a resource, kept per
    /// resource and set of filters: the page they state, and the service's
    /// own when they state none. The answer's `total` counts them all.
    /// Watching it holds the resource's scope.
    fn referenced_by(
        &self,
        resource_id: &ResourceId,
        filters: Option<ReferencedByFilters>,
    ) -> Cached<GetReferencedByResponse> {
        Cached::of(Keyed {
            cache: self.referenced_by.clone(),
            key: (resource_id.clone(), filters.unwrap_or_default()),
            view: |value| value,
            scope: Some((self.links.transport.clone(), resource_id.clone())),
        })
    }

    /// The context around one annotation, as `options` say: its window of
    /// the source, and the source's context and the target's each included
    /// or left out, as stated, and as the gatherer decides when not. Options
    /// that state nothing are not sent.
    fn annotation(
        &self,
        resource_id: &ResourceId,
        annotation_id: &AnnotationId,
        options: Option<GatherAnnotationOptions>,
    ) -> Running<GatherAnnotationComplete, XynologError> {
        let links = self.links.clone();
        let request = GatherAnnotationRequest {
            annotation_id: annotation_id.clone(),
            resource_id: resource_id.clone(),
            options: options.filter(|options| *options != GatherAnnotationOptions::default()),
        };
        Running::new(|_| async move { links.request::<GatherRequested>(&request).await })
    }

    /// The context around a whole resource. An option left out is its
    /// default of `option_defaults`. An empty exclusion excludes nothing,
    /// and is not sent.
    async fn resource(
        &self,
        resource_id: &ResourceId,
        options: Option<GatherResourceOptions>,
    ) -> Result<GatheredContext, XynologError> {
        let GatherResourceOptions {
            depth,
            max_resources,
            include_content,
            include_summary,
            exclude_entity_types,
        } = options.unwrap_or_default();
        let gathered = self
            .links
            .request::<GatherResourceRequested>(&GatherResourceRequest {
                resource_id: resource_id.clone(),
                options: GatherResourceRequestOptions {
                    depth: depth.unwrap_or(GATHER_RESOURCE_DEPTH),
                    max_resources: max_resources.unwrap_or(GATHER_RESOURCE_MAX_RESOURCES),
                    include_content: include_content.unwrap_or(GATHER_RESOURCE_INCLUDE_CONTENT),
                    include_summary: include_summary.unwrap_or(GATHER_RESOURCE_INCLUDE_SUMMARY),
                    exclude_entity_types: exclude_entity_types.filter(|types| !types.is_empty()),
                },
            })
            .await?;
        Ok(gathered.response)
    }
}

impl Drop for Gather {
    fn drop(&mut self) {
        self.dispose();
    }
}
