/**
 * The arming logic of the generation reveal — a completion witnessed on the
 * source page opens the References tab at the new outgoing reference and
 * re-triggers its sparkle — pinned at the hook seam.
 *
 * A finished from-resource generation mints a provenance reference on the
 * source (motivation `linking`, resource-level target, body pointing at the
 * new resource). When the job completes while the page is mounted, the hook
 * finds that edge and calls `onReveal` with its id — exactly once per job. A
 * job already complete at mount (the user navigated away and back; the unit
 * holds its job after the end) must NOT fire: the arrival was not witnessed,
 * so nothing is announced.
 */
import { describe, it, expect, vi } from 'vitest';
import { renderHook } from '@testing-library/react';
import type { Annotation, AnnotationId, Job } from '@xynolog/core';
import { resourceId as makeResourceId } from '@xynolog/core';
import { A_SUMMARY, queuedJob } from '../../__tests__/queued-job';
import { useGenerationArrival } from '../useGenerationArrival';

const summary = queuedJob('job-1', A_SUMMARY);

/** The job `id` done, having made `target`. */
const madeBy = (id: string, target: string): Job =>
  queuedJob(id, A_SUMMARY).complete({
    made: {
      resourceId: makeResourceId(target),
      resourceName: 'Generated Doc',
    },
  });

/** The provenance edge the worker mints: linking, resource-level, resolved from birth. */
const provenanceRef = (id: string, newResourceId: string): Annotation => ({
  '@context': 'http://www.w3.org/ns/anno.jsonld',
  id: id as AnnotationId,
  type: 'Annotation',
  motivation: 'linking',
  created: '2026-08-21T12:00:00Z',
  modified: '2026-08-21T12:00:00Z',
  target: { source: makeResourceId('res-src') },
  body: {
    type: 'SpecificResource',
    source: makeResourceId(newResourceId),
    purpose: 'linking',
  },
});

type HookProps = { job: Job | null; annotations: Annotation[] };

const renderArrival = (initial: HookProps) => {
  const onReveal = vi.fn<(annotationId: string) => void>();
  const utils = renderHook(
    ({ job, annotations }: HookProps) =>
      useGenerationArrival(job, annotations, onReveal),
    { initialProps: initial },
  );
  return { ...utils, onReveal };
};

describe('useGenerationArrival', () => {
  it('a job that completes with its provenance edge present reveals once', () => {
    const { rerender, onReveal } = renderArrival({
      job: null,
      annotations: [],
    });
    rerender({
      job: madeBy('job-1', 'res-new'),
      annotations: [provenanceRef('ann-prov', 'res-new')],
    });
    expect(onReveal).toHaveBeenCalledTimes(1);
    expect(onReveal).toHaveBeenCalledWith('ann-prov');
  });

  it('a job complete already does not reveal again when it is said again', () => {
    const anns = [provenanceRef('ann-prov', 'res-new')];
    const { rerender, onReveal } = renderArrival({
      job: summary.running(),
      annotations: [],
    });
    rerender({ job: madeBy('job-1', 'res-new'), annotations: anns });
    // Each copy of a job is its own object: it is the job that is one.
    rerender({ job: madeBy('job-1', 'res-new'), annotations: anns });
    rerender({ job: madeBy('job-1', 'res-new'), annotations: [...anns] });
    expect(onReveal).toHaveBeenCalledTimes(1);
  });

  it('a job already complete at mount never reveals (the remount case)', () => {
    const anns = [provenanceRef('ann-prov', 'res-new')];
    const { rerender, onReveal } = renderArrival({
      job: madeBy('job-1', 'res-new'),
      annotations: anns,
    });
    rerender({ job: madeBy('job-1', 'res-new'), annotations: anns });
    rerender({ job: madeBy('job-1', 'res-new'), annotations: [...anns] });
    expect(onReveal).not.toHaveBeenCalled();
  });

  it('a job that goes on, or ended without a resource, reveals nothing', () => {
    const anns = [provenanceRef('ann-prov', 'res-new')];
    const { rerender, onReveal } = renderArrival({
      job: summary.pending(),
      annotations: anns,
    });
    for (const job of [
      summary.running(),
      summary.complete(),
      summary.failed(),
      summary.cancelled(),
    ])
      rerender({ job, annotations: anns });
    expect(onReveal).not.toHaveBeenCalled();
  });

  it('a job complete before its edge is here waits, then reveals when it lands', () => {
    // Whoever does the job writes the edge before they say it is done, so in
    // practice the edge is here already — this pin covers the ordering anyway.
    const { rerender, onReveal } = renderArrival({
      job: null,
      annotations: [],
    });
    rerender({ job: madeBy('job-1', 'res-new'), annotations: [] });
    expect(onReveal).not.toHaveBeenCalled();
    rerender({
      job: madeBy('job-1', 'res-new'),
      annotations: [provenanceRef('ann-prov', 'res-new')],
    });
    expect(onReveal).toHaveBeenCalledTimes(1);
    expect(onReveal).toHaveBeenCalledWith('ann-prov');
  });

  it('a second job reveals its own edge', () => {
    const { rerender, onReveal } = renderArrival({
      job: null,
      annotations: [],
    });
    rerender({
      job: madeBy('job-1', 'res-new-1'),
      annotations: [provenanceRef('ann-1', 'res-new-1')],
    });
    rerender({
      job: madeBy('job-2', 'res-new-2'),
      annotations: [
        provenanceRef('ann-1', 'res-new-1'),
        provenanceRef('ann-2', 'res-new-2'),
      ],
    });
    expect(onReveal).toHaveBeenCalledTimes(2);
    expect(onReveal).toHaveBeenLastCalledWith('ann-2');
  });

  it('an unrelated linking annotation is not the edge — no reveal without a match', () => {
    const { rerender, onReveal } = renderArrival({
      job: null,
      annotations: [],
    });
    rerender({
      job: madeBy('job-1', 'res-new'),
      annotations: [provenanceRef('ann-other', 'res-elsewhere')],
    });
    expect(onReveal).not.toHaveBeenCalled();
  });
});
