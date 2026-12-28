import type {
  Annotation,
  AnnotationId,
  Job,
  JobId,
  ResourceId,
} from '@xynolog/core';
import { useEffect, useRef } from 'react';
import { getBodySource } from '@xynolog/core';

/**
 * The reveal's arming logic.
 *
 * A finished from-resource generation mints a provenance reference on the
 * source: a linking annotation that points at the derived resource, the
 * durable edge worth announcing. When `job` completes while this page is
 * mounted, find that edge among the source's annotations and call `onReveal`
 * with its id, exactly once per job. The host decides what a reveal IS (open
 * the panel, scroll, sparkle); this hook only decides WHEN.
 *
 * A job already complete at mount never fires: the yield unit holds its job
 * after the end, so navigating away and back gives the old one again — an
 * arrival nobody witnessed is not an arrival.
 */
export function useGenerationArrival(
  job: Job | null,
  annotations: Annotation[],
  onReveal: (annotationId: AnnotationId) => void,
): void {
  const done =
    job?.status === 'complete' && job.made && 'resourceId' in job.made
      ? { id: job.metadata.id, made: job.made.resourceId }
      : null;
  const id = done?.id;
  const made = done?.made;

  // Pre-seed with the job complete at mount so a held one cannot fire.
  const seen = useRef<JobId | undefined>(id);
  // Armed between the job completing and its edge appearing — usually the same
  // render (whoever does the job writes the edge before they say it is done),
  // but the ordering is not this hook's to assume.
  const pending = useRef<ResourceId | null>(null);
  const onRevealRef = useRef(onReveal);
  useEffect(() => {
    onRevealRef.current = onReveal;
  });

  useEffect(() => {
    if (id !== undefined && made !== undefined && id !== seen.current) {
      seen.current = id;
      pending.current = made;
    }
    if (!pending.current) return;

    const target = String(pending.current);
    const edge = annotations.find(
      (a) =>
        a.motivation === 'linking' &&
        String(getBodySource(a.body) ?? '') === target,
    );
    if (edge) {
      pending.current = null;
      onRevealRef.current(edge.id);
    }
  }, [id, made, annotations]);
}
