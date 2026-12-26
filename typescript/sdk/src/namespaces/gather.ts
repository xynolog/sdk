import type {
  Bus,
  AnnotationId,
  CacheQuery,
  CacheValues,
  ClientTiming,
  components,
  ResourceId,
  EventBus,
  GatheredContext,
} from '@xynolog/core';
import type {
  GatherResourceOptions,
  ITransport,
  ReferencedByFilters,
} from '@xynolog/core';
import { CacheObservable, StreamObservable } from '../awaitable';
import { createCache, type Cache } from '../cache';
import { CacheRefresher, ScopedSources } from '../cache-refresh';
import {
  GATHER_RESOURCE_DEPTH,
  GATHER_RESOURCE_INCLUDE_CONTENT,
  GATHER_RESOURCE_INCLUDE_SUMMARY,
  GATHER_RESOURCE_MAX_RESOURCES,
} from '../option-defaults';
import type { GatherNamespace } from './surface';

/**
 * The live queries of protocol/specs/src/client/refresh.json this namespace answers.
 * `client.ts` holds the namespaces to answering every one between them.
 */
export const GATHER_QUERIES = [
  'referencedBy',
] as const satisfies readonly CacheQuery[];
type GatherQuery = (typeof GATHER_QUERIES)[number];

export class Gather implements GatherNamespace {
  /** One per resource and set of filters asked for. In memory only: an answer of the graph, asked again on each session. */
  private readonly referencedByCache: Cache<
    string,
    CacheValues['referencedBy']
  >;
  /** What each key asks, so a refetch can ask it again, and an event can find its resource's. */
  private readonly referencedByAsked = new Map<
    string,
    { resourceId: ResourceId; filters: ReferencedByFilters }
  >();
  private readonly scoped: ScopedSources;
  private readonly refresher: CacheRefresher<GatherQuery>;

  constructor(
    private readonly transport: ITransport,
    private readonly wire: Bus,
    private readonly bus: EventBus,
    /** The client's timing: how long its invalidations fold together. */
    timing: ClientTiming,
  ) {
    const { invalidationWindowMs } = timing;
    this.scoped = new ScopedSources(this.transport);

    this.referencedByCache = createCache<string, CacheValues['referencedBy']>(
      async (key) => {
        const asked = this.referencedByAsked.get(key);
        if (!asked)
          throw new Error(
            `Cannot ask what refers to a resource for ${key}: nothing asked it`,
          );
        const { response } = await this.wire.request(
          'gather:referenced-by-requested',
          {
            resourceId: asked.resourceId,
            motivation: asked.filters.motivation,
            offset: asked.filters.offset,
            limit: asked.filters.limit,
          },
        );
        return response;
      },
    );

    this.refresher = new CacheRefresher<GatherQuery>(
      this.transport,
      this.bus,
      {
        referencedBy: {
          refetch: (subject, reach) => {
            const keys =
              reach === 'held'
                ? this.referencedByCache.keys()
                : subject.resource
                  ? this.pagesOf(subject.resource)
                  : [];
            for (const key of keys) {
              this.refresher.held(
                this.referencedByCache,
                key,
                `referenced-by/${key}`,
                () => this.referencedByCache.invalidate(key),
              );
            }
          },
        },
      },
      invalidationWindowMs,
    );
  }

  /**
   * A page of what refers to a resource, each an annotation elsewhere or a
   * conversation the resource is part of, as its `kind` says — a live query, kept per resource and set of filters: the page they state, and
   * the Librarian's own where they state none. The answer's `total` counts
   * them all. Subscribing acquires the resource's scope.
   */
  referencedBy(
    resourceId: ResourceId,
    filters: ReferencedByFilters = {},
  ): CacheObservable<components['schemas']['GetReferencedByResponse']> {
    const { motivation, offset, limit } = filters;
    const key = JSON.stringify({ resourceId, motivation, offset, limit });
    this.referencedByAsked.set(key, { resourceId, filters });
    return CacheObservable.from(
      this.scoped.of(resourceId, this.referencedByCache.observe(key)),
      () => this.referencedByCache.fetch(key),
      () => this.referencedByCache.invalidate(key),
    );
  }

  /** A direct caller says what refers to the resource is out of date: each page held of it is asked again at once (B8). */
  invalidateReferencedBy(resourceId: ResourceId): void {
    for (const key of this.pagesOf(resourceId))
      this.referencedByCache.invalidate(key);
  }

  /** The key of each page asked for of what refers to the resource. */
  private pagesOf(resourceId: ResourceId): string[] {
    return [...this.referencedByAsked]
      .filter(([, asked]) => asked.resourceId === resourceId)
      .map(([key]) => key);
  }

  /** B16: detach from the bus and dispose the cache this namespace built. Idempotent. */
  dispose(): void {
    this.refresher.dispose();
    this.referencedByCache.dispose();
    this.referencedByAsked.clear();
  }

  annotation(
    resourceId: ResourceId,
    annotationId: AnnotationId,
    options?: components['schemas']['GatherAnnotationOptions'],
  ): StreamObservable<components['schemas']['GatherAnnotationComplete']> {
    // Options none of which is stated are not sent: each is the gatherer's.
    const stated =
      options !== undefined &&
      Object.values(options).some((option) => option !== undefined);
    return new StreamObservable<
      components['schemas']['GatherAnnotationComplete']
    >((subscriber) => {
      const abandoned = new AbortController();
      this.wire
        .request(
          'gather:requested',
          { annotationId, resourceId, options: stated ? options : undefined },
          // The request's own deadline: the option above is the live query's.
          undefined,
          abandoned.signal,
        )
        .then(
          ({ response }) => {
            subscriber.next({ annotationId, response });
            subscriber.complete();
          },
          (error: unknown) => {
            // Abandoned by its reader, who is gone: there is nobody to tell.
            if (subscriber.closed) return;
            subscriber.error(error);
          },
        );
      return () => abandoned.abort();
    });
  }

  /**
   * Gather whole-resource LLM context — a request/reply over
   * `gather:resource-requested` → `gather:resource-complete`/`-failed`, shaped
   * as a `Promise` rather than the `StreamObservable` `annotation()` returns. Resolves to the unified `GatheredContext` (focus.kind:
   * 'resource') the gateway assembled — the resource focus plus the shared
   * knowledge graph; rejects with a `BusRequestError` on failure. An option left out
   * is its default of `option-defaults.ts`.
   */
  resource(
    resourceId: ResourceId,
    options?: GatherResourceOptions,
  ): Promise<GatheredContext> {
    return this.wire
      .request('gather:resource-requested', {
        resourceId,
        options: {
          depth: options?.depth ?? GATHER_RESOURCE_DEPTH,
          maxResources: options?.maxResources ?? GATHER_RESOURCE_MAX_RESOURCES,
          includeContent:
            options?.includeContent ?? GATHER_RESOURCE_INCLUDE_CONTENT,
          includeSummary:
            options?.includeSummary ?? GATHER_RESOURCE_INCLUDE_SUMMARY,
          ...(options?.excludeEntityTypes?.length
            ? { excludeEntityTypes: options.excludeEntityTypes }
            : {}),
        },
      })
      .then(({ response }) => response);
  }
}
