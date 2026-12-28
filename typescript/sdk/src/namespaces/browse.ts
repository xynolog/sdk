import { Observable, combineLatest, map } from 'rxjs';
import { CacheObservable } from '../awaitable';
import type {
  CacheState,
  GetResourceResponse,
  ListConversationsResponse,
  ListResourcesResponse,
  BrowseConversationsRequest,
  BrowseResourcesRequest,
  EngineLimits,
} from '@xynolog/core';
import {
  TransportError,
  decodeRepresentation,
  errorCodeOf,
  getAnchoredTextChecksum,
  unpackAnchoredText,
} from '@xynolog/core';
import type { AnchoredTextAnswer, TransportErrorCode } from '@xynolog/core';
import type {
  Agent,
  Annotation,
  Bus,
  EventBus,
  ResourceDescriptor,
  ResourceId,
  AnchorRect,
  AnnotationId,
  AttributedEvent,
  Conversation,
  ConversationId,
  ConversationRunDetail,
  RunId,
  TagSchema,
  UserId,
  EngineEntry,
  KbDescription,
  LimitsOperation,
  ClientTiming,
  components,
} from '@xynolog/core';
import type {
  ITransport,
  IContentTransport,
  ResourceRepresentation,
  ResourceRepresentationStream,
} from '@xynolog/core';
import {
  BusRequestError,
  LIMITS_OPERATIONS,
  EnginesWithLimits,
} from '@xynolog/core';
import {
  PERSISTED_QUERIES,
  WHOLE_KEY,
  type CacheQuery,
  type CacheRefresh,
  type CacheValues,
  type PersistedQuery,
} from '@xynolog/core';
import {
  CacheRefresher,
  ScopedSources,
  type QueryActs,
  type RefreshSubject,
} from '../cache-refresh';
import {
  createCache,
  createPersistableCache,
  type Cache,
  type PersistableCache,
} from '../cache';
import {
  keptPersister,
  refusedSaveOf,
  type CachePersistence,
  type KeptKey,
  type WholeKey,
} from '../cache-persister';
import { checksumOf } from '../checksum';
import { BROWSE_FILES_DIR_PATH, BROWSE_FILES_SORT } from '../option-defaults';
import { signal } from './signal';
import type { BrowseNamespace } from './surface';

/**
 * The live queries of protocol/specs/src/client/refresh.json this namespace answers.
 * `client.ts` holds the namespaces to answering every one between them.
 */
export const BROWSE_QUERIES = [
  'resource',
  'annotations',
  'annotation',
  'events',
  'resources',
  'conversations',
  'conversation',
  'conversationRun',
  'entityTypes',
  'tagSchemas',
  'engines',
] as const satisfies readonly CacheQuery[];
type BrowseQuery = (typeof BROWSE_QUERIES)[number];

/** The engines, each with the limits reported for it. */
function joinLimits(
  engines: EngineEntry[],
  reported: EngineLimits[],
): EnginesWithLimits {
  return EnginesWithLimits(
    engines.map((entry) => {
      const report = reported.find(
        (r) =>
          r.engine.provider === entry.engine.provider &&
          r.engine.model === entry.engine.model,
      );
      return report ? { ...entry, limits: report.limits } : entry;
    }),
  );
}

/** What a run is kept under: its conversation's id and its own, neither of which can hold a `/`. */
const runKey = (conversationId: ConversationId, runId: RunId): string =>
  `${conversationId}/${runId}`;

export class Browse implements BrowseNamespace {
  // ── Caches, backed by the RxJS-native `Cache<K, V>` primitive ───────────
  //
  // Each cache encapsulates the BehaviorSubject store, in-flight guard,
  // and per-key observable memoization. Behavioral contract:
  // `protocol/contract/CACHE-SEMANTICS.md`.
  //
  // The caches are an implementation detail of this namespace; the public
  // surface is `resource()`, `annotations()`, etc.

  private readonly resourceCache: Cache<ResourceId, CacheValues['resource']>;
  private readonly resourceListCache: Cache<string, CacheValues['resources']>;
  private readonly annotationListCache: Cache<
    ResourceId,
    CacheValues['annotations']
  >;
  /**
   * Annotation-detail cache keyed by `annotationId` only — the resourceId
   * is a routing hint for the gateway fetch, not an identity component.
   * The side-map holds the most recent resourceId per annotationId: the
   * fetch names it in its request, and an event that names only a resource
   * finds that resource's annotations through it.
   */
  private readonly annotationDetailCache: Cache<
    AnnotationId,
    CacheValues['annotation']
  >;
  private readonly annotationResources = new Map<AnnotationId, ResourceId>();
  private readonly entityTypesCache: Cache<
    WholeKey,
    CacheValues['entityTypes']
  >;
  private readonly tagSchemasCache: Cache<WholeKey, CacheValues['tagSchemas']>;
  private readonly enginesCache: Cache<WholeKey, CacheValues['engines']>;
  /** Each key holder's limits report, by the operation it answers. */
  private readonly limitsCache: Cache<LimitsOperation, EngineLimits[]>;
  /** The engines, joined with the limits reports as each arrives. */
  private readonly engines$: Observable<CacheState<EnginesWithLimits>>;
  private readonly resourceEventsCache: Cache<
    ResourceId,
    CacheValues['events']
  >;
  private readonly conversationListCache: Cache<
    string,
    CacheValues['conversations']
  >;
  private readonly conversationCache: Cache<
    ConversationId,
    CacheValues['conversation']
  >;
  private readonly conversationRunCache: Cache<
    string,
    CacheValues['conversationRun']
  >;

  /** Filter-blob memory so `invalidateResourceLists` can replay per-key. */
  private readonly resourceListFilters = new Map<
    string,
    BrowseResourcesRequest
  >();

  /** What each key of `conversationListCache` asks, so a refetch can ask it again. */
  private readonly conversationListFilters = new Map<
    string,
    BrowseConversationsRequest
  >();

  /** The run each key of `conversationRunCache` is, so a refetch can ask for it again, and an event can find its conversation's. */
  private readonly runsAsked = new Map<
    string,
    { conversationId: ConversationId; runId: RunId }
  >();

  /**
   * Per-key memo for `annotations()` observables. The cache stores the
   * full `GetAnnotationsResponse`; the public shape is just the inner
   * `Annotation[]`. Without this memo, every call to `annotations(rId)`
   * would produce a fresh `.pipe(map(...))` observable, violating B4
   * (per-key observable stability). Consumers that compare observable
   * identity — React hooks depending on the observable reference,
   * `distinctUntilChanged` at a higher level — would misbehave.
   */
  private readonly annotationListObs = new Map<
    ResourceId,
    Observable<CacheState<Annotation[]>>
  >();

  /** Subscribing to a resource-scoped query acquires the resource's scope. */
  private readonly scoped: ScopedSources;

  /** Applies the refresh table to this namespace's queries; B16 detaches it. */
  private readonly refresher: CacheRefresher<BrowseQuery>;

  /**
   * Ask again for one key, as a row of the refresh table says to. Only a key
   * the cache knows (B20): an event about a key nothing has asked for has
   * nothing to refresh, and refreshing it anyway costs every viewer a request
   * per resource another principal imports. Each goes through its key's
   * window (B19). The public `invalidate*` methods stay immediate, and fetch
   * whatever the key holds (B8), for direct callers.
   */
  private readonly refetchKey = {
    resource: (rId: ResourceId) =>
      this.refresher.held(this.resourceCache, rId, `resource/${rId}`, () =>
        this.invalidateResourceDetail(rId),
      ),
    annotations: (rId: ResourceId) =>
      this.refresher.held(
        this.annotationListCache,
        rId,
        `annotations/${rId}`,
        () => this.invalidateAnnotationList(rId),
      ),
    annotation: (aId: AnnotationId) =>
      this.refresher.held(
        this.annotationDetailCache,
        aId,
        `annotation/${aId}`,
        () => this.annotationDetailCache.invalidate(aId),
      ),
    events: (rId: ResourceId) =>
      this.refresher.held(this.resourceEventsCache, rId, `events/${rId}`, () =>
        this.invalidateResourceEvents(rId),
      ),
    conversation: (cId: ConversationId) =>
      this.refresher.held(
        this.conversationCache,
        cId,
        `conversation/${cId}`,
        () => this.conversationCache.invalidate(cId),
      ),
    conversationRun: (run: string) =>
      this.refresher.held(
        this.conversationRunCache,
        run,
        `conversation-run/${run}`,
        () => this.conversationRunCache.invalidate(run),
      ),
  };

  /**
   * B17-Q — the kept caches, registered when persistence attaches, for the
   * readings of whether what is kept is at rest, which the stream's places
   * are coupled to. Empty while persistence is off (both are then vacuously
   * true).
   */
  private readonly keptCaches: Array<{
    readonly cache: { persistencePending(): boolean };
    fetching(): boolean;
  }> = [];

  /**
   * B17 — what keeps each persisted query's values, by its name in
   * protocol/specs/src/client/refresh.json: given where, it starts keeping
   * them and hands back the kept cache.
   */
  private readonly keepers: {
    [Q in PersistedQuery]: (
      persistence: CachePersistence,
    ) => PersistableCache<KeptKey<Q>, CacheValues[Q]>;
  };

  constructor(
    private readonly transport: ITransport,
    private readonly wire: Bus,
    private readonly bus: EventBus,
    private readonly content: IContentTransport,
    options: {
      /** The client's timing: how long its invalidations fold together. */
      timing: ClientTiming;
      /**
       * B17 — keep the persisted queries' values from construction on, for
       * the person signed in. Omitted = in-memory only until
       * `attachPersistence`.
       */
      cachePersistence?: CachePersistence;
    },
  ) {
    const { invalidationWindowMs } = options.timing;
    this.scoped = new ScopedSources(this.transport);

    const resource = createPersistableCache<
      ResourceId,
      CacheValues['resource']
    >((id) => this.descriptionOf(id));
    this.resourceCache = resource.cache;

    this.resourceListCache = createCache<string, CacheValues['resources']>(
      async (key) => {
        const { response: result } = await this.wire.request(
          'browse:resources-requested',
          this.resourceListFilters.get(key) ?? {},
        );
        // Brand the wire type (unbranded @id: string) to the SDK's ResourceDescriptor
        // (@id: ResourceId) at the boundary — same as resourceCache above.
        return {
          ...result,
          resources: result.resources as ResourceDescriptor[],
        };
      },
    );

    const annotations = createPersistableCache<
      ResourceId,
      CacheValues['annotations']
    >((resourceId) => this.content.getAnnotations(resourceId));
    this.annotationListCache = annotations.cache;

    const annotation = createPersistableCache<
      AnnotationId,
      CacheValues['annotation']
    >(async (annotationId) => {
      const resourceId = this.annotationResources.get(annotationId);
      if (!resourceId) {
        throw new Error(
          `Cannot fetch annotation ${annotationId}: no resourceId known`,
        );
      }
      const { response: result } = await this.wire.request(
        'browse:annotation-requested',
        { resourceId, annotationId },
      );
      return result.annotation as Annotation;
    });
    this.annotationDetailCache = annotation.cache;

    const entityTypes = createPersistableCache<
      WholeKey,
      CacheValues['entityTypes']
    >(async () => {
      const { response: result } = await this.wire.request(
        'browse:entity-types-requested',
        {},
      );
      return result.entityTypes;
    });
    this.entityTypesCache = entityTypes.cache;

    const tagSchemas = createPersistableCache<
      WholeKey,
      CacheValues['tagSchemas']
    >(async () => {
      const { response: result } = await this.wire.request(
        'browse:tag-schemas-requested',
        {},
      );
      return result.tagSchemas;
    });
    this.tagSchemasCache = tagSchemas.cache;

    const keeping =
      <Q extends PersistedQuery>(
        query: Q,
        made: PersistableCache<KeptKey<Q>, CacheValues[Q]>,
      ) =>
      (
        persistence: CachePersistence,
      ): PersistableCache<KeptKey<Q>, CacheValues[Q]> => {
        made.attach(
          keptPersister(query, persistence),
          refusedSaveOf(persistence),
        );
        return made;
      };
    this.keepers = {
      resource: keeping('resource', resource),
      annotations: keeping('annotations', annotations),
      annotation: keeping('annotation', annotation),
      entityTypes: keeping('entityTypes', entityTypes),
      tagSchemas: keeping('tagSchemas', tagSchemas),
    };
    if (options.cachePersistence)
      this.attachPersistence(options.cachePersistence);

    this.enginesCache = createCache<WholeKey, CacheValues['engines']>(
      async () => {
        const { response: result } = await this.wire.request(
          'browse:engines-requested',
          {},
        );
        return result.engines;
      },
    );

    // The services holding the inference credentials report their models'
    // limits; nothing else can discover them. One that is down or silent
    // reports nothing, so its engines show no limits, and it delays only its
    // own report, never the engines.
    this.limitsCache = createCache<LimitsOperation, EngineLimits[]>(
      async (operation) =>
        this.wire.request(operation, {}).then(
          ({ response }) => response.limits,
          () => [],
        ),
    );

    this.engines$ = combineLatest([
      this.enginesCache.observe(WHOLE_KEY),
      ...LIMITS_OPERATIONS.map((operation) =>
        this.limitsCache.observe(operation),
      ),
    ]).pipe(
      map(([engines, ...reports]): CacheState<EnginesWithLimits> =>
        engines.status === 'ready'
          ? {
              status: 'ready',
              value: joinLimits(
                engines.value,
                reports.flatMap((r) => (r.status === 'ready' ? r.value : [])),
              ),
            }
          : engines,
      ),
    );

    this.resourceEventsCache = createCache<ResourceId, CacheValues['events']>(
      async (resourceId) => {
        const { response: result } = await this.wire.request(
          'browse:events-requested',
          { resourceId },
        );
        return result.events;
      },
    );

    this.conversationListCache = createCache<
      string,
      CacheValues['conversations']
    >(async (key) => {
      const filters = this.conversationListFilters.get(key);
      if (!filters)
        throw new Error(
          `Cannot list conversations for ${key}: nothing asked it`,
        );
      return (
        await this.wire.request('browse:conversations-requested', filters)
      ).response;
    });

    this.conversationCache = createCache<
      ConversationId,
      CacheValues['conversation']
    >((conversationId) => this.content.getConversation(conversationId));

    this.conversationRunCache = createCache<
      string,
      CacheValues['conversationRun']
    >(async (key) => {
      const asked = this.runsAsked.get(key);
      if (!asked)
        throw new Error(`Cannot fetch the run ${key}: nothing asked for it`);
      return this.content.getConversationRun(asked.conversationId, asked.runId);
    });

    this.refresher = new CacheRefresher<BrowseQuery>(
      this.transport,
      this.bus,
      this.refreshActs(),
      invalidationWindowMs,
    );
  }

  // ── Live queries ────────────────────────────────────────────────────────
  //
  // These return `CacheObservable<T>`: subscribers see `CacheState<T>`
  // (`pending` during initial load), and `.fresh()` is the one-shot read.

  resource(resourceId: ResourceId): CacheObservable<ResourceDescriptor> {
    return CacheObservable.from(
      this.scoped.of(resourceId, this.resourceCache.observe(resourceId)),
      () => this.resourceCache.fetch(resourceId),
      () => this.resourceCache.invalidate(resourceId),
    );
  }

  resources(
    filters?: BrowseResourcesRequest,
  ): CacheObservable<ListResourcesResponse> {
    const key = JSON.stringify(filters ?? {});
    // Remember the filter blob so `invalidateResourceLists` can drive
    // per-key SWR refetches without the caller re-passing filters.
    this.resourceListFilters.set(key, filters ?? {});
    return CacheObservable.from(
      this.resourceListCache.observe(key),
      () => this.resourceListCache.fetch(key),
      () => this.resourceListCache.invalidate(key),
    );
  }

  annotations(resourceId: ResourceId): CacheObservable<Annotation[]> {
    let obs = this.annotationListObs.get(resourceId);
    if (!obs) {
      obs = this.annotationListCache
        .observe(resourceId)
        .pipe(
          map((s): CacheState<Annotation[]> =>
            s.status === 'ready'
              ? { status: 'ready', value: s.value.annotations as Annotation[] }
              : s,
          ),
        );
      this.annotationListObs.set(resourceId, obs);
    }
    return CacheObservable.from(
      this.scoped.of(resourceId, obs),
      () =>
        this.annotationListCache
          .fetch(resourceId)
          .then((r) => r.annotations as Annotation[]),
      () => this.annotationListCache.invalidate(resourceId),
    );
  }

  annotation(
    resourceId: ResourceId,
    annotationId: AnnotationId,
  ): CacheObservable<Annotation> {
    // Record the routing hint so the cache's fetchFn (which only sees
    // the cache key, `annotationId`) can look up the resourceId it
    // needs for the bus request.
    this.annotationResources.set(annotationId, resourceId);
    return CacheObservable.from(
      this.scoped.of(
        resourceId,
        this.annotationDetailCache.observe(annotationId),
      ),
      () => this.annotationDetailCache.fetch(annotationId),
      () => this.annotationDetailCache.invalidate(annotationId),
    );
  }

  entityTypes(): CacheObservable<string[]> {
    return CacheObservable.from(
      this.entityTypesCache.observe(WHOLE_KEY),
      () => this.entityTypesCache.fetch(WHOLE_KEY),
      () => this.entityTypesCache.invalidate(WHOLE_KEY),
    );
  }

  tagSchemas(): CacheObservable<TagSchema[]> {
    return CacheObservable.from(
      this.tagSchemasCache.observe(WHOLE_KEY),
      () => this.tagSchemasCache.fetch(WHOLE_KEY),
      () => this.tagSchemasCache.invalidate(WHOLE_KEY),
    );
  }

  /**
   * The KB's engines: each a provider and a model its Inference document
   * names, with the jobs the document has it used for. An engine is not a
   * principal, and carries no identity. KB-wide singleton, cached for the
   * client's lifetime; no event says the engines changed, so the only refresh
   * triggers are the stream reopening after a drop (a gateway restart with
   * changed engines presents as one) and `.fresh()` (which always fetches).
   */
  engines(): CacheObservable<EnginesWithLimits> {
    return CacheObservable.from(
      this.engines$,
      async () => {
        const [engines, ...reports] = await Promise.all([
          this.enginesCache.fetch(WHOLE_KEY),
          ...LIMITS_OPERATIONS.map((operation) =>
            this.limitsCache.fetch(operation),
          ),
        ]);
        return joinLimits(engines, reports.flat());
      },
      () => this.invalidateEngines(),
    );
  }

  events(resourceId: ResourceId): CacheObservable<AttributedEvent[]> {
    return CacheObservable.from(
      this.scoped.of(resourceId, this.resourceEventsCache.observe(resourceId)),
      () => this.resourceEventsCache.fetch(resourceId),
      () => this.resourceEventsCache.invalidate(resourceId),
    );
  }

  /**
   * A page of the conversations the knowledge base holds, the one last added
   * to first, or of those the filters name. Asked of the bus: a list says
   * nothing of what was said.
   */
  conversations(
    filters: BrowseConversationsRequest = {},
  ): CacheObservable<ListConversationsResponse> {
    const key = JSON.stringify(filters);
    this.conversationListFilters.set(key, filters);
    return CacheObservable.from(
      this.conversationListCache.observe(key),
      () => this.conversationListCache.fetch(key),
      () => this.conversationListCache.invalidate(key),
    );
  }

  /**
   * A conversation: its turns, and the runs over it. It grows without a
   * bound, so it is a read of content and never a bus message. No resource's
   * scope feeds it, so watching it holds none.
   */
  conversation(conversationId: ConversationId): CacheObservable<Conversation> {
    return CacheObservable.from(
      this.conversationCache.observe(conversationId),
      () => this.conversationCache.fetch(conversationId),
      () => this.conversationCache.invalidate(conversationId),
    );
  }

  /** A run over a conversation, with each tool it called and what came of it: read as the conversation is, and kept fresh the same way. */
  conversationRun(
    conversationId: ConversationId,
    runId: RunId,
  ): CacheObservable<ConversationRunDetail> {
    const key = runKey(conversationId, runId);
    this.runsAsked.set(key, { conversationId, runId });
    return CacheObservable.from(
      this.conversationRunCache.observe(key),
      () => this.conversationRunCache.fetch(key),
      () => this.conversationRunCache.invalidate(key),
    );
  }

  // ── One-shot reads ──────────────────────────────────────────────────────

  async resourceContent(resourceId: ResourceId): Promise<string> {
    const result = await this.content.getBinary(resourceId);
    // The text the bytes are, as protocol/contract/W3C-SELECTORS.md states it: a byte-order mark decides, then the
    // charset the response states, then UTF-8. A media type whose text is not its bytes (a PDF, an image) is
    // refused: its bytes are read with `resourceRepresentation`, and a PDF's text with `resourceAnchoredText`.
    return decodeRepresentation(result.data, result.contentType);
  }

  /**
   * A resource's anchored text: the text of a file whose bytes are not its
   * text, such as a PDF, with the place of each word; a decline that says why
   * there is none to read; or why there is none yet. Never `null`.
   *
   * It is one of the resource's files. This asks for the resource's
   * description, takes the text that says it was read from the display's
   * present bytes (`getAnchoredTextChecksum`), reads it and unpacks it
   * (`unpackAnchoredText`). Another may be put in its place between the two
   * requests: a file that is gone, or that holds other bytes, is looked for
   * once more from the description, and a second time is a failure.
   *
   * An absence is an answer and no failure: `not-yet` where nobody has added a
   * text of these bytes, and `no-map` where the media type has none to add. It
   * never waits for one: `yield.delegateAnchoredText` asks a worker for it,
   * and its follower says when it is there. One-shot and uncached.
   */
  async resourceAnchoredText(
    resourceId: ResourceId,
  ): Promise<AnchoredTextAnswer> {
    const first = await this.describedText(resourceId);
    if (!('replaced' in first)) return first;
    const second = await this.describedText(resourceId);
    if ('replaced' in second) throw second.replaced;
    return second;
  }

  /** The anchored text a resource's description names, or how the read of it failed where it is no longer there. */
  private async describedText(
    resourceId: ResourceId,
  ): Promise<AnchoredTextAnswer | { readonly replaced: unknown }> {
    const checksum = getAnchoredTextChecksum(
      await this.descriptionOf(resourceId),
    );
    if (typeof checksum !== 'string') return checksum;
    let file: ResourceRepresentation;
    try {
      file = await this.content.getBinary(resourceId, { checksum });
    } catch (error) {
      if (errorCodeOf(error) !== ('not-found' satisfies TransportErrorCode))
        throw error;
      return { replaced: error };
    }
    if (checksumOf(file.data) !== checksum)
      return {
        replaced: new TransportError(
          `The file read as ${resourceId}'s anchored text is not the one of checksum ${checksum}`,
          'error' satisfies TransportErrorCode,
        ),
      };
    return unpackAnchoredText(file.data);
  }

  /** A resource's description as the knowledge base has it now, kept nowhere. */
  private async descriptionOf(
    resourceId: ResourceId,
  ): Promise<ResourceDescriptor> {
    const { response: result } = await this.wire.request(
      'browse:resource-requested',
      { resourceId },
    );
    return result.resource as ResourceDescriptor;
  }

  /**
   * Fetch the resource's JSON-LD metadata graph (descriptor + annotations).
   * One-shot, uncached, dereferenced via the transport's HTTP `/jsonld` face
   * (bus-free) — the LD view an external linked-data client gets.
   */
  async resourceGraph(resourceId: ResourceId): Promise<GetResourceResponse> {
    return this.content.getResourceGraph(resourceId);
  }

  /**
   * A resource's bytes, with their media type: its display's, or, given a
   * `checksum`, those of the representation of the resource that has it.
   */
  async resourceRepresentation(
    resourceId: ResourceId,
    checksum?: string,
  ): Promise<ResourceRepresentation> {
    return this.content.getBinary(resourceId, { checksum });
  }

  /** What `resourceRepresentation` reads, as it arrives. */
  async resourceRepresentationStream(
    resourceId: ResourceId,
    checksum?: string,
  ): Promise<ResourceRepresentationStream> {
    return this.content.getBinaryStream(resourceId, { checksum });
  }

  async resourceEvents(resourceId: ResourceId): Promise<AttributedEvent[]> {
    const { response: result } = await this.wire.request(
      'browse:events-requested',
      { resourceId },
    );
    return result.events;
  }

  async annotationHistory(
    resourceId: ResourceId,
    annotationId: AnnotationId,
  ): Promise<components['schemas']['GetAnnotationHistoryResponse']> {
    return (
      await this.wire.request('browse:annotation-history-requested', {
        resourceId,
        annotationId,
      })
    ).response;
  }

  async files(
    dirPath?: string,
    sort?: components['schemas']['BrowseDirectoryRequest']['sort'],
  ): Promise<components['schemas']['BrowseDirectoryResultResponse']> {
    return (
      await this.wire.request('browse:directory-requested', {
        path: dirPath ?? BROWSE_FILES_DIR_PATH,
        sort: sort ?? BROWSE_FILES_SORT,
      })
    ).response;
  }

  /**
   * Everybody the knowledge base knows by name, or those of `dids`: whom a job
   * can be asked of, and who somebody is that a job or an event names.
   */
  async profiles(dids?: UserId[]): Promise<Agent[]> {
    return (
      await this.wire.request('browse:profiles-requested', {
        ...(dids === undefined ? {} : { dids }),
      })
    ).response.profiles;
  }

  async kb(): Promise<KbDescription> {
    return (await this.wire.request('browse:kb-requested', {})).response;
  }

  // ── UI signals (local bus fan-out) ────────────────────────────────────

  /**
   * Open an annotation for THIS viewer (local: panel entry selected, relayed
   * to `beckon:focus` for the scroll). The wire counterpart is
   * `beckon.click()`: open it for everyone else.
   *
   * No `motivation` parameter — the id addresses exactly one annotation and
   * the viewer derives the motivation from it. `anchorRect` is viewport
   * geometry and stays a local-only extra; it never crosses a wire.
   */
  click(annotationId: AnnotationId, anchorRect?: AnchorRect): void {
    signal(this.bus, 'browse:click', {
      annotationId,
      ...(anchorRect ? { anchorRect } : {}),
    });
  }

  openResource(resourceId: ResourceId): void {
    signal(this.bus, 'browse:resource-open', { resourceId });
  }

  resourceViewed(resourceId: ResourceId): void {
    // REPORT, over the wire (the beckon:focus idiom): the viewer announces
    // arrival — however the user got here — so a remote listener (the tour
    // guide's `xynolog listen`) can branch on it. Deliberately a different
    // channel from the imperative `browse:resource-open`, so one viewer's
    // own navigation cannot drive another's page.
    // Best-effort: a refused/failed emit (transport rejects on non-2xx and on
    // network failure) must not surface as an unhandled rejection.
    this.wire.emit('browse:resource-viewed', { resourceId }).catch(() => {});
  }

  // ── Cache-mutation API (used by the bus-event subscribers below and by
  //    other namespaces that know about specific updates) ─────────────────
  //
  //  - `invalidate*`     — SWR refetch (B7). Keeps prior value visible.
  //  - `removeAnnotationDetail` — the annotation is gone: its key fails as
  //    `bus.not-found` (B13a).
  //  - `updateAnnotationInPlace` — write-through (B13b: new value known).

  invalidateAnnotationList(resourceId: ResourceId): void {
    this.annotationListCache.invalidate(resourceId);
  }

  removeAnnotationDetail(annotationId: AnnotationId): void {
    // The routing hint stays: an observer arriving at the failed key asks the
    // service (B15), and the request needs the annotation's resource.
    if (!this.annotationDetailCache.known(annotationId)) return;
    this.annotationDetailCache.remove(
      annotationId,
      new BusRequestError(
        `Annotation ${annotationId} was removed`,
        'bus.not-found',
        { annotationId },
      ),
    );
  }

  invalidateResourceDetail(id: ResourceId): void {
    this.resourceCache.invalidate(id);
  }

  invalidateResourceLists(): void {
    this.resourceListCache.invalidateAll();
  }

  invalidateEntityTypes(): void {
    this.entityTypesCache.invalidate(WHOLE_KEY);
  }

  invalidateTagSchemas(): void {
    this.tagSchemasCache.invalidate(WHOLE_KEY);
  }

  invalidateEngines(): void {
    this.enginesCache.invalidate(WHOLE_KEY);
    for (const operation of LIMITS_OPERATIONS)
      this.limitsCache.invalidate(operation);
  }

  /**
   * B17-Q (C1) — true when every kept cache is quiet (no fetch in flight, no
   * save owed) and the refresher owes no refetch (no B19 window holds an
   * invalidation it has not yet run). The stream's places coupled to the
   * client are written only while this holds, so the persisted bookmark
   * cannot lead the persisted content.
   */
  persistenceSettled(): boolean {
    return (
      !this.refresher.owesRefetch() &&
      this.keptCaches.every((kept) => !kept.cache.persistencePending())
    );
  }

  /**
   * B17-Q — true when the refresher owes no refetch and no kept cache has a
   * fetch in flight: what is kept is at rest but for the saves it owes. The
   * client's disposal reads this once, before anything is disposed, to seal
   * the places: disposal drops a fetch and a refetch owed, and makes every
   * save owed.
   */
  fetchesSettled(): boolean {
    return (
      !this.refresher.owesRefetch() &&
      this.keptCaches.every((kept) => !kept.fetching())
    );
  }

  /**
   * B17 — keep the persisted queries' values from now on, for the person
   * signed in: each query's kept values fill the keys its cache does not
   * know, as restored (B18), and every later change is saved. The session
   * factory attaches once the gateway names the person, which may be after
   * the client was made. Once per namespace: a second call throws.
   */
  attachPersistence(persistence: CachePersistence): void {
    for (const query of PERSISTED_QUERIES)
      this.keptCaches.push(this.keepers[query](persistence));
  }

  invalidateResourceEvents(resourceId: ResourceId): void {
    this.resourceEventsCache.invalidate(resourceId);
  }

  updateAnnotationInPlace(
    resourceId: ResourceId,
    annotation: Annotation,
  ): void {
    this.writeAnnotationIntoList(resourceId, annotation);
    this.writeAnnotationDetail(resourceId, annotation);
  }

  /**
   * Patch the annotation into the per-resource list (B13b): where it was, the
   * list's `total` as it was; or at the end, its `total` one more, so the
   * count the gateway answered with stays the list's (refresh.json). A list
   * being fetched has it patched into what the fetch answers, so neither the
   * event nor the answer is lost.
   */
  private writeAnnotationIntoList(
    resourceId: ResourceId,
    annotation: Annotation,
  ): void {
    this.annotationListCache.patch(resourceId, (list) => {
      const idx = list.annotations.findIndex((a) => a.id === annotation.id);
      return idx >= 0
        ? {
            ...list,
            annotations: list.annotations.map((a, i) =>
              i === idx ? annotation : a,
            ),
          }
        : {
            ...list,
            annotations: [...list.annotations, annotation],
            total: list.total + 1,
          };
    });
  }

  /** Write-through to the annotation's own key, so its observers see the new value without a refetch. */
  private writeAnnotationDetail(
    resourceId: ResourceId,
    annotation: Annotation,
  ): void {
    const aId = annotation.id;
    this.annotationResources.set(aId, resourceId);
    this.annotationDetailCache.set(aId, annotation);
  }

  /**
   * Dispose the namespace: detach every bus subscription and dispose all
   * owned caches (B16 — this namespace constructed them, so it disposes
   * them: the A7-owned rule). Every per-key observable completes, so
   * subscribers detach cleanly; a fetch/retry chain straddling disposal
   * dies quietly in the cache's own disposed guard. Idempotent. Called by
   * `XynologClient.dispose()`.
   *
   * A client that holds coupled places sealed them before this (B17-Q), so
   * the flushes write the places noted then, whatever the caches report now.
   * Once disposed, a cache is inert to anything the refresher does before
   * it goes (B16).
   */
  dispose(): void {
    this.resourceCache.dispose();
    this.resourceListCache.dispose();
    this.annotationListCache.dispose();
    this.annotationDetailCache.dispose();
    this.entityTypesCache.dispose();
    this.tagSchemasCache.dispose();
    this.enginesCache.dispose();
    this.limitsCache.dispose();
    this.resourceEventsCache.dispose();
    this.conversationListCache.dispose();
    this.conversationCache.dispose();
    this.conversationRunCache.dispose();
    this.refresher.dispose();
    this.annotationResources.clear();
    this.resourceListFilters.clear();
    this.conversationListFilters.clear();
    this.runsAsked.clear();
    this.annotationListObs.clear();
  }

  // ── What the bus, and the stream itself, do to the cache ────────────────
  //
  // protocol/specs/src/client/refresh.json says what each trigger does; the refresher
  // applies its rows to these.

  private refreshActs(): Record<BrowseQuery, QueryActs> {
    const resources = (
      cache: { keys(): ResourceId[] },
      subject: RefreshSubject,
      reach: CacheRefresh['reach'],
    ): ResourceId[] =>
      reach === 'held'
        ? cache.keys()
        : subject.resource
          ? [subject.resource]
          : [];
    // B13b: the event carries the value.
    const written = (
      query: BrowseQuery,
      { resource, written }: RefreshSubject,
    ): { resource: ResourceId; written: Annotation } => {
      if (!resource || !written)
        throw new Error(
          `An event that writes ${query} names a resource and carries the annotation`,
        );
      return { resource, written };
    };
    return {
      resource: {
        refetch: (subject, reach) =>
          resources(this.resourceCache, subject, reach).forEach(
            this.refetchKey.resource,
          ),
      },
      annotations: {
        refetch: (subject, reach) =>
          resources(this.annotationListCache, subject, reach).forEach(
            this.refetchKey.annotations,
          ),
        write: (subject) => {
          const { resource, written: annotation } = written(
            'annotations',
            subject,
          );
          this.writeAnnotationIntoList(resource, annotation);
        },
      },
      annotation: {
        refetch: (subject, reach) =>
          this.annotationsReached(subject, reach).forEach(
            this.refetchKey.annotation,
          ),
        write: (subject) => {
          const { resource, written: annotation } = written(
            'annotation',
            subject,
          );
          this.writeAnnotationDetail(resource, annotation);
        },
        // B13a: the event says the entity is gone.
        remove: ({ annotation }) => {
          if (!annotation)
            throw new Error('An event that removes an annotation names it');
          this.removeAnnotationDetail(annotation);
        },
      },
      events: {
        refetch: (subject, reach) =>
          resources(this.resourceEventsCache, subject, reach).forEach(
            this.refetchKey.events,
          ),
      },
      // Its keys are the lists the cache knows: `invalidateAll` reaches no other.
      resources: {
        refetch: () =>
          this.refresher.windowed('resource-lists', () =>
            this.invalidateResourceLists(),
          ),
      },
      // As `resources`.
      conversations: {
        refetch: () =>
          this.refresher.windowed('conversation-lists', () =>
            this.conversationListCache.invalidateAll(),
          ),
      },
      conversation: {
        refetch: ({ conversation }, reach) =>
          (reach === 'held'
            ? this.conversationCache.keys()
            : conversation
              ? [conversation]
              : []
          ).forEach(this.refetchKey.conversation),
      },
      conversationRun: {
        refetch: (subject, reach) =>
          this.runsReached(subject, reach).forEach(
            this.refetchKey.conversationRun,
          ),
      },
      entityTypes: {
        refetch: () =>
          this.refresher.held(
            this.entityTypesCache,
            WHOLE_KEY,
            'entityTypes',
            () => this.invalidateEntityTypes(),
          ),
      },
      tagSchemas: {
        refetch: () =>
          this.refresher.held(
            this.tagSchemasCache,
            WHOLE_KEY,
            'tagSchemas',
            () => this.invalidateTagSchemas(),
          ),
      },
      engines: {
        refetch: () =>
          this.refresher.held(this.enginesCache, WHOLE_KEY, 'engines', () =>
            this.invalidateEngines(),
          ),
      },
    };
  }

  /** The annotation the event names; when it names none, each one held of the resource it names. */
  private annotationsReached(
    { annotation, resource }: RefreshSubject,
    reach: CacheRefresh['reach'],
  ): AnnotationId[] {
    if (reach === 'held') return this.annotationDetailCache.keys();
    if (annotation) return [annotation];
    return [...this.annotationResources].flatMap(([held, of]) =>
      of === resource ? [held] : [],
    );
  }

  /** The key of the run the event names; when it names none, of each one held of the conversation it names. */
  private runsReached(
    { conversation, run }: RefreshSubject,
    reach: CacheRefresh['reach'],
  ): string[] {
    if (reach === 'held') return this.conversationRunCache.keys();
    if (!conversation) return [];
    if (run) return [runKey(conversation, run)];
    return [...this.runsAsked].flatMap(([key, asked]) =>
      asked.conversationId === conversation ? [key] : [],
    );
  }
}
