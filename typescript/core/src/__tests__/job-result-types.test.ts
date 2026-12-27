/**
 * Type-level guards for what a job is asked with and what is said of it once
 * it is done, held by `tsc --noEmit`.
 *
 * A1: what a job made is on the job (`made`), by the record: the resource, how
 * many annotations, or the anchored text. A result is its holder's word, and
 * says none of them.
 *
 * A2: a result has no discriminant of its own. Which job it answers is said by
 * the job beside it, and the four results are told apart by what each alone
 * carries: `declined`; how a generation went; what became of an anchored text;
 * the counts of a `mark` job. No member is shared, so the narrowing below
 * needs no cast and leaves nothing unhandled.
 *
 * A3: a `mark` job reports one shape whatever its motivation: `found`, never a
 * count named for the motivation.
 *
 * A4: `jobType` is the verb, and a job description is its `jobType` and enough
 * parameters to be well formed: a `mark` job names its resource and its
 * motivation and takes only what that motivation takes; a `yield` job that
 * makes a resource names none, because its context's focus does.
 *
 * A5: what a worker accepts is said in partial job descriptions, and a `mark`
 * one always states its motivation.
 */
import { describe, it, expect } from 'vitest';
import type {
  YieldJobDone,
  JobComplete,
  JobMade,
  JobResult,
  JobType,
  JobDescription,
  JobWorker,
  GenerationJobParams,
} from '../types';
import { JobAttempt } from '../held-kinds';
import { jobId, resourceId, userId } from '../identifiers';

function describeMade(made: JobMade): string {
  if ('resourceId' in made) return `${made.resourceName} → ${made.resourceId}`;
  if ('annotations' in made) return `${made.annotations} annotations`;
  return made.anchoredText;
}

describe('what a job made is on the job, by the record (A1)', () => {
  it('a job that is complete says what it made beside what its holder said of it', () => {
    const complete: JobComplete = {
      status: 'complete',
      metadata: {
        id: jobId('job-1'),
        type: 'yield',
        userId: userId('did:web:kb.example:users:ada'),
        created: '2026-01-01T00:00:00.000Z',
        revision: 3,
        retryCount: 0,
        maxRetries: 1,
      },
      params: { resourceId: resourceId('res-0') },
      attempt: JobAttempt(1),
      holder: userId('did:web:kb.example:users:bob'),
      startedAt: '2026-01-01T00:00:01.000Z',
      progress: {},
      completedAt: '2026-01-01T00:00:02.000Z',
      made: { resourceId: resourceId('res-1'), resourceName: 'Ouranos' },
      result: { truncated: false, citations: 0, citationsDropped: 0 },
    };
    expect(complete.made && describeMade(complete.made)).toBe(
      'Ouranos → res-1',
    );
    expect(describeMade({ annotations: 3 })).toBe('3 annotations');
    expect(describeMade({ anchoredText: 'sha256-0' })).toBe('sha256-0');
  });

  it('a result that names the resource made does not typecheck', () => {
    const naming: YieldJobDone = {
      // @ts-expect-error — the job says what it made, and its holder does not
      resourceId: resourceId('res-1'),
      truncated: false,
      citations: 0,
      citationsDropped: 0,
    };
    expect(naming).toBeDefined();
  });
});

function describeResult(r: JobResult): string {
  if ('declined' in r) return r.reason;
  if ('truncated' in r) return r.truncated ? 'cut off' : 'whole';
  if ('anchoredText' in r) return r.anchoredText;
  return String(r.found);
}

describe('JobResult — told apart by its own members, with no `kind` (A2, A3)', () => {
  it('narrows every member, castless', () => {
    expect(
      describeResult({ truncated: false, citations: 0, citationsDropped: 0 }),
    ).toBe('whole');
    expect(describeResult({ anchoredText: 'added' })).toBe('added');
    expect(describeResult({ found: 4, errors: 1 })).toBe('4');
    expect(describeResult({ found: 3, byCategory: { Issue: 3 } })).toBe('3');
    expect(describeResult({ declined: true, reason: 'encrypted' })).toBe(
      'encrypted',
    );
  });

  it('a result that states a `kind` does not typecheck', () => {
    const tagged: JobResult = {
      // @ts-expect-error — the job beside a result says which job it answers
      kind: 'highlight-annotation',
      found: 2,
    };
    expect(tagged).toBeDefined();
  });

  it('a count named for a motivation does not typecheck', () => {
    // @ts-expect-error — one shape for every motivation: `found`
    const prefixed: JobResult = { highlightsFound: 2 };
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
    // @ts-expect-error — a job type names no motivation
    const motivated: JobType = 'highlight-annotation';
    expect(motivated).toBeDefined();
  });

  it('a mark job names its resource and its motivation', () => {
    const highlight: JobDescription = {
      jobType: 'mark',
      resourceId: R,
      params: { motivation: 'highlighting', density: 3 },
    };
    const tag: JobDescription = {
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
    const nowhere: JobDescription = {
      jobType: 'mark',
      params: { motivation: 'highlighting' },
    };
    const aimless: JobDescription = {
      jobType: 'mark',
      resourceId: R,
      // @ts-expect-error — a mark job has a motivation
      params: {},
    };
    expect([nowhere, aimless]).toHaveLength(2);
  });

  it('a job takes only what its motivation takes', () => {
    const toned: JobDescription = {
      jobType: 'mark',
      resourceId: R,
      // @ts-expect-error — a highlight has no tone
      params: { motivation: 'highlighting', tone: 'scholarly' },
    };
    const instructed: JobDescription = {
      jobType: 'mark',
      resourceId: R,
      params: {
        motivation: 'linking',
        entityTypes: ['Person'],
        // @ts-expect-error — a link job takes no instructions
        instructions: 'find relationships',
      },
    };
    const schemaless: JobDescription = {
      jobType: 'mark',
      resourceId: R,
      // @ts-expect-error — a tag job names its schema and its categories
      params: { motivation: 'tagging' },
    };
    expect([toned, instructed, schemaless]).toHaveLength(3);
  });

  it('a yield job says what it yields, in its params', () => {
    const made: JobDescription = { jobType: 'yield', params: generation };
    const read: JobDescription = {
      jobType: 'yield',
      resourceId: R,
      params: { yields: 'anchored-text', mediaType: 'application/pdf' },
    };
    const { yields: _, ...unsaid } = generation;
    const silent: JobDescription = {
      jobType: 'yield',
      // @ts-expect-error — nothing says whether it yields a resource or a text
      params: unsaid,
    };
    expect([made, read, silent]).toHaveLength(3);
  });
});

describe('a worker says what it accepts in fields of the job description (A5)', () => {
  it('each entry is a partial description', () => {
    const worker: JobWorker = {
      accepts: [
        { jobType: 'mark', params: { motivation: 'tagging' } },
        { jobType: 'yield', params: { yields: 'resource' } },
      ],
    };
    expect(worker.accepts).toHaveLength(2);
  });

  it('a mark entry without its motivation does not typecheck', () => {
    // @ts-expect-error — a mark entry always has its motivation
    const unmotivated: JobWorker = { accepts: [{ jobType: 'mark' }] };
    expect(unmotivated).toBeDefined();
  });
});
