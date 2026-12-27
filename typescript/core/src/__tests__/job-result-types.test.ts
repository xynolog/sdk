/**
 * Type-level guards for what a job is asked with and what it reports, held by
 * `tsc --noEmit`.
 *
 * A1: `YieldJobDone.resourceId` is REQUIRED. The worker awaits the
 * create round-trip (`yield.resource(...)`) and holds the id before it ever
 * emits `job:complete` — the id is always on the wire. A schema claiming the
 * opposite (optional) propagates: an SDK consumer designs around "the id may
 * be missing," and the launcher grows a `!= nil` pointer dance.
 *
 * A2: a result has no discriminant of its own. Which job it answers is said by
 * the job description beside it, and the three results are told apart by what
 * each alone carries: `declined`; the resource a `yield` job made; the counts
 * of a `mark` job. No member is shared, so the narrowing below needs no cast
 * and leaves nothing unhandled.
 *
 * A3: a `mark` job reports one shape whatever its motivation: `found` and
 * `persisted`, never a count named for the motivation.
 *
 * A4: `jobType` is the verb, and a job description is its `jobType` and enough
 * parameters to be well formed: a `mark` job names its resource and its
 * motivation and takes only what that motivation takes; a `yield` job names no
 * resource, because its context's focus does.
 *
 * A5: a claim's entries are partial job descriptions, and a `mark` entry
 * always states its motivation.
 */
import { describe, it, expect } from 'vitest';
import type {
  YieldJobDone,
  JobResult,
  JobType,
  JobCreateCommand,
  GenerationJobParams,
  JobClaimCommand,
} from '../types';
import { resourceId } from '../identifiers';

describe('YieldJobDone — the id is always there (A1)', () => {
  it('a result with every field is the wire shape', () => {
    const full: YieldJobDone = {
      resourceId: resourceId('res-1'),
      resourceName: 'Ouranos',
      truncated: false,
      citations: 0,
      citationsDropped: 0,
    };
    expect(full.resourceId).toBe('res-1');
  });

  it('a result missing resourceId does not typecheck', () => {
    // @ts-expect-error — resourceId is required: the worker always sends it
    const missing: YieldJobDone = {
      resourceName: 'Ouranos',
      truncated: false,
      citations: 0,
      citationsDropped: 0,
    };
    expect(missing).toBeDefined();
  });
});

function describeResult(r: JobResult): string {
  if ('declined' in r) return r.reason;
  if ('resourceId' in r) return `${r.resourceName} → ${r.resourceId}`;
  if ('anchoredText' in r) return r.anchoredText;
  return `${r.persisted}/${r.found}`;
}

describe('JobResult — told apart by its own members, with no `kind` (A2, A3)', () => {
  it('narrows every member, castless', () => {
    expect(
      describeResult({
        resourceId: resourceId('res-1'),
        resourceName: 'Ouranos',
        truncated: false,
        citations: 0,
        citationsDropped: 0,
      }),
    ).toBe('Ouranos → res-1');
    expect(describeResult({ anchoredText: 'added' })).toBe('added');
    expect(describeResult({ found: 4, persisted: 3, errors: 1 })).toBe('3/4');
    expect(
      describeResult({ found: 3, persisted: 3, byCategory: { Issue: 3 } }),
    ).toBe('3/3');
    expect(describeResult({ declined: true, reason: 'encrypted' })).toBe(
      'encrypted',
    );
  });

  it('a result that states a `kind` does not typecheck', () => {
    const tagged: JobResult = {
      // @ts-expect-error — the job description beside a result says which job it answers
      kind: 'highlight-annotation',
      found: 2,
      persisted: 2,
    };
    expect(tagged).toBeDefined();
  });

  it('a count named for a motivation does not typecheck', () => {
    // @ts-expect-error — one shape for every motivation: `found`, `persisted`
    const prefixed: JobResult = { highlightsFound: 2, highlightsCreated: 2 };
    expect(prefixed).toBeDefined();
  });
});

const R = resourceId('res-1');
const generation: GenerationJobParams = {
  yields: 'resource',
  title: 'Ouranos',
  storageUri: 'file://generated/ouranos.md',
  context: {
    focus: {
      kind: 'resource',
      resource: {
        '@context': 'https://xynolog.dev/context/v1',
        '@id': R,
        name: 'Source',
        representations: [],
      },
    },
    graph: { nodes: [], edges: [] },
    metadata: {},
  },
};

describe('a job description is its jobType and enough parameters (A4)', () => {
  it('jobType is the verb', () => {
    const verbs: JobType[] = ['mark', 'yield'];
    expect(verbs).toHaveLength(2);
    // @ts-expect-error — the six names made from a motivation are gone
    const old: JobType = 'highlight-annotation';
    expect(old).toBeDefined();
  });

  it('a mark job names its resource and its motivation', () => {
    const highlight: JobCreateCommand = {
      jobType: 'mark',
      resourceId: R,
      params: { motivation: 'highlighting', density: 3 },
    };
    const tag: JobCreateCommand = {
      jobType: 'mark',
      resourceId: R,
      params: {
        motivation: 'tagging',
        schemaId: 'irac',
        categories: ['Issue'],
      },
    };
    expect([highlight.jobType, tag.jobType]).toEqual(['mark', 'mark']);

    // @ts-expect-error — a mark job is about a resource
    const nowhere: JobCreateCommand = {
      jobType: 'mark',
      params: { motivation: 'highlighting' },
    };
    const aimless: JobCreateCommand = {
      jobType: 'mark',
      resourceId: R,
      // @ts-expect-error — a mark job has a motivation
      params: {},
    };
    expect([nowhere, aimless]).toHaveLength(2);
  });

  it('a job takes only what its motivation takes', () => {
    const toned: JobCreateCommand = {
      jobType: 'mark',
      resourceId: R,
      // @ts-expect-error — a highlight has no tone
      params: { motivation: 'highlighting', tone: 'scholarly' },
    };
    const instructed: JobCreateCommand = {
      jobType: 'mark',
      resourceId: R,
      params: {
        motivation: 'linking',
        entityTypes: ['Person'],
        // @ts-expect-error — a link job takes no instructions
        instructions: 'find relationships',
      },
    };
    const schemaless: JobCreateCommand = {
      jobType: 'mark',
      resourceId: R,
      // @ts-expect-error — a tag job names its schema and its categories
      params: { motivation: 'tagging' },
    };
    expect([toned, instructed, schemaless]).toHaveLength(3);
  });

  it('a yield job says what it yields, in its params', () => {
    const made: JobCreateCommand = { jobType: 'yield', params: generation };
    const read: JobCreateCommand = {
      jobType: 'yield',
      resourceId: R,
      params: { yields: 'anchored-text', mediaType: 'application/pdf' },
    };
    const { yields: _, ...unsaid } = generation;
    const silent: JobCreateCommand = {
      jobType: 'yield',
      // @ts-expect-error — nothing says whether it yields a resource or a text
      params: unsaid,
    };
    expect([made, read, silent]).toHaveLength(3);
  });
});

describe('a claim names fields of the job description (A5)', () => {
  it('each entry is a partial description', () => {
    const claim: JobClaimCommand = {
      accepts: [
        { jobType: 'mark', params: { motivation: 'tagging' } },
        { jobType: 'yield', params: { yields: 'resource' } },
      ],
    };
    expect(claim.accepts).toHaveLength(2);
  });

  it('a mark entry without its motivation does not typecheck', () => {
    // @ts-expect-error — a mark claim always has its motivation
    const unmotivated: JobClaimCommand = { accepts: [{ jobType: 'mark' }] };
    expect(unmotivated).toBeDefined();
  });
});
