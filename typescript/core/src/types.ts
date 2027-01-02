// Generated from the component schemas of protocol/specs/src/openapi.json, the records Protocol states in its tables (codegen/lib/table_records.ml), the client types it names, of protocol/specs/src/client/types, the schemas of the tables it carries as values (codegen/lib/typescript_types/table_modules.ml), and protocol/specs/src/identifiers/kinds.json, for the brands; do not edit.
// Regenerate: make generate (codegen/lib/typescript_types/typescript_types.ml)

import type {
  BusRequestErrorCode,
  ControlErrorCode,
  JobErrorCode,
  TransportErrorCode,
} from './error-codes';

export interface components {
  schemas: {
    /** launcher.about's params. */
    AboutParams: {
      /** The version of the control API the request is written to. */
      apiVersion: components['schemas']['ApiVersion'];
    };
    /**
     * What the launcher is. A client asks this first, to learn whether it
     * speaks to the launcher it found.
     */
    AboutResult: {
      /**
       * The version stamped into the launcher at build. Absent from a
       * development build, which states none.
       */
      version?: string;
      /** Whether this is a development build: one with no version stamped. */
      development: boolean;
      /** The commit it was built from, when stamped: its full object name. */
      commit?: string;
      /** When it was built, when stamped. */
      built?: string;
      /**
       * Each version of the control API it speaks. A client that speaks none of
       * them stops here.
       */
      apiVersions: string[];
      /** The registry its catalog's images come from. */
      imageRegistry: string;
    };
    /**
     * The representation an upload added, as the resource now holds it. Bytes
     * the resource held already add nothing, and the answer is the
     * representation that holds them: its `rel` and `storageUri` are its own,
     * and may not be the upload's.
     */
    AddRepresentationResponse: {
      representation: components['schemas']['Representation'];
    };
    /**
     * What a file added to a resource is for, as Representation's `rel` says
     * it. Never `display`: a resource has one, the file it was created with.
     * Never `anchored-text`: AnchoredTextFields is what an upload states of
     * one.
     */
    AddedRepresentationRole:
      'source' | 'thumbnail' | 'preview' | 'optimized' | 'other';
    /**
     * Who did something, or asked for it: a Web Annotation / W3C PROV Agent,
     * identified by its DID and nothing else. Discriminated by @type: Person or
     * Software (named member schemas: AgentPerson, AgentSoftware). The two are
     * peers, and are described alike. What an agent used is no part of who it
     * is: an act says that in its `instrument`.
     */
    Agent:
      | components['schemas']['AgentPerson']
      | components['schemas']['AgentSoftware'];
    /**
     * A human participant, the Person branch of Agent: who they are, and
     * nothing else.
     */
    AgentPerson: {
      '@type': 'Person';
      /** DID-shaped identifier (e.g. did:web:host:users:email%40host) */
      '@id': string;
      /**
       * Display name. ABSENT until resolved: a Person is identified by `@id`
       * and nothing else, and what they are called is recorded once per change,
       * in a log of their own, and filled in when a record is read. An artifact
       * therefore never freezes a name, which is what lets a correction reach
       * every artifact its subject ever wrote. Absent also means genuinely
       * unknown — a DID this knowledge base has no profile for.
       */
      name?: string;
    };
    /**
     * A software peer, the Software branch of Agent: an agent, which is an
     * account as a person is. It is who it is, and nothing else: the model it
     * ran, and how that was set, are its act's `instrument`. Its `name` is no
     * part of what the knowledge base writes: what its issuer calls it is its
     * profile, and readers fill it in, as they do a person's.
     */
    AgentSoftware: {
      '@type': 'Software';
      /**
       * The agent's DID: did:web:<domain>:agents:<subject>, its account at the
       * knowledge base's issuer
       */
      '@id': string;
      /**
       * What the agent is called. ABSENT until resolved: filled in from its
       * profile when a record is read, as a Person's name is. Absent also where
       * its issuer has given it no name. Not parsed.
       */
      name?: string;
    };
    /**
     * Where a clicked annotation's element is on the viewer's screen: its
     * rectangle in viewport pixels, as a DOM rectangle states it. A viewer's
     * own geometry: it rides a viewer's local frames, and a frame another
     * participant's screen receives carries none.
     */
    AnchorRect: {
      /** The rectangle's horizontal origin. */
      x: number;
      /** The rectangle's vertical origin. */
      y: number;
      /** The rectangle's width. */
      width: number;
      /** The rectangle's height. */
      height: number;
      /** The rectangle's top edge. */
      top: number;
      /** The rectangle's right edge. */
      right: number;
      /** The rectangle's bottom edge. */
      bottom: number;
      /** The rectangle's left edge. */
      left: number;
    };
    /**
     * Text paired with the geometry that indexes it — the minimum needed to
     * turn a range of the text, two offsets counted in Unicode code points,
     * into a selection, or a rectangle into a quote. Whole-resource: a producer
     * iterates page by page, but every consumer wants one map.
     */
    AnchoredText: {
      /** Reading-order text of the whole resource. */
      text: string;
      /** Positioned runs indexing `text`, roughly one per word. */
      items: components['schemas']['PdfTextItem'][];
    };
    /**
     * There is no coordinate map to serve, and WHY — the distinction a bare
     * null could not carry.
     *
     * One member covers both absences because neither carries a payload; `kind`
     * alone is the fact. Retryability is legible from the name, deliberately: a
     * caller must not need a lookup table to decide whether to come back.
     */
    AnchoredTextAbsent: {
      /**
       * Discriminant, sharing the `kind` field with the
       * ExtractedText/ExtractionDeclined members so the whole answer is one
       * flat union.
       *
       * `not-yet` — the resource's media type has text that is derived by
       * reading its content, and nobody has added a text read from the
       * display's present bytes. RETRY.
       *
       * `no-map` — the resource's media type has no derived text, or the
       * resource has no display, or none with stored bytes. TERMINAL, until it
       * has another display.
       */
      kind: AnchoredTextAbsentKind;
    };
    /**
     * What a reader gets when it asks for a resource's coordinate map: the map,
     * a decline, or a named absence.
     *
     * Distinct from `ExtractionOutcome` on purpose. That type is what an
     * extractor RETURNS, which can never be 'not yet'. This is the read answer,
     * which can, so widening ExtractionOutcome itself would have put an
     * impossible state into an extraction's own type.
     *
     * Flat, one discriminant: every member carries `kind`, rather than nesting
     * an outcome inside a status envelope and giving the wire two `kind` fields
     * at different depths.
     */
    AnchoredTextAnswer:
      | components['schemas']['ExtractedText']
      | components['schemas']['ExtractionDeclined']
      | components['schemas']['AnchoredTextAbsent'];
    /**
     * What an upload states of an anchored text it adds to a resource. It names
     * no place: the Archivist chooses it. The text belongs to the content it
     * was read from, which has at most one, so the one added takes the place of
     * that content's. The resource shows the one of its display's present
     * bytes.
     */
    AnchoredTextFields: {
      /**
       * The media type of an anchored text, which no upload gives a file of
       * another `rel`. The bytes are a PageAnchoredText.
       */
      format: 'application/vnd.xynolog.anchored-text+json';
      rel: 'anchored-text';
      /**
       * The checksum of the bytes this text was read from: the display's, or
       * those of a content it had before, as when it was given new content
       * while the text was read. The upload is refused where the display never
       * had them.
       */
      contentChecksum: string;
      /**
       * The checksum of the anchored text this one takes the place of, which is
       * the one read from the same bytes. Absent where there is none. The
       * upload is refused where those bytes have another by now.
       */
      replaces?: string;
      /**
       * The job this text is made for: one that yields it, or the one that made
       * the resource. The knowledge base takes it from the job's holder alone.
       * Absent when the uploader adds it on their own account.
       */
      jobId?: components['schemas']['JobId'];
      /**
       * The attempt of that job in which this is written, which its sender
       * holds. With `jobId`, and never without. In decimal digits.
       */
      attempt?: string;
      /** IETF BCP 47 language tag (e.g., en, es-ES). */
      language?: string;
      /**
       * What this file was made with, when the uploader says: a
       * JSON-stringified array of Instrument, never empty. The knowledge base
       * records it on the event that adds the file, as the uploader's own word,
       * and the representation shows it. The display, and each other file, says
       * its own.
       */
      instrument?: string;
    };
    /**
     * What a `yield` job that yields an anchored text reports, where it read a
     * text or added nothing. Where the resource has no text to read, that is
     * added as a decline, and the job reports JobDeclined.
     */
    AnchoredTextJobDone: {
      /**
       * What became of the text. `added`: the content has it. The rest say why
       * nothing was added. `other-media-type`: the resource has no display, or
       * one that is not of the job's `mediaType`. `already-there`: the content
       * has an anchored text, and the job does not name it as the one to
       * replace. `content-unrecorded`: the display's file holds bytes the
       * record does not say it has, as when new content was saved there and is
       * not recorded yet.
       */
      anchoredText: AnchoredTextJobDoneAnchoredText;
      /**
       * The content this is about, on a job that was to add a resource's
       * anchored text: the checksum of the bytes the job read, or, where it
       * read none, of the display's by the record. Absent where the record has
       * none to name, since the resource has no display or its file holds bytes
       * the record does not say it has; and on any other job.
       */
      contentChecksum?: string;
    };
    /**
     * The parameters of a `yield` job that yields a resource's anchored text.
     * The resource is the description's own `resourceId`. Whoever holds the job
     * reads the bytes the resource's display has when it begins, and adds the
     * text to the resource as theirs, or a decline that says why they have
     * none.
     */
    AnchoredTextJobParams: {
      yields: 'anchored-text';
      /**
       * The media type of the resource's display, without its parameters and in
       * lower case: of the file the text is read from, which a worker says it
       * reads. Where the display is of another type, nothing is added.
       */
      mediaType: components['schemas']['DerivedTextMediaType'];
      /**
       * The checksum of the anchored text this one is to take the place of.
       * Where the bytes the display has by then have a text that is not named
       * here, nothing is added. Where they have none, this says nothing.
       */
      replaces?: string;
    };
    /** What a job made that makes a resource's anchored text. */
    AnchoredTextMade: {
      /**
       * The checksum of the text that was added for the job, or of the decline
       * that says there is none, whatever became of it since.
       */
      anchoredText: string;
    };
    /**
     * The multipart upload that adds an anchored text to a resource: the file,
     * and its AnchoredTextFields. It is sent and forwarded as a
     * RepresentationUpload is, and by the same routes.
     */
    AnchoredTextUpload: components['schemas']['AnchoredTextFields'] &
      AnchoredTextUploadValue;
    Annotation: {
      /** W3C Web Annotation JSON-LD context */
      '@context': 'http://www.w3.org/ns/anno.jsonld';
      /** W3C Annotation type */
      type: 'Annotation';
      id: components['schemas']['AnnotationId'];
      motivation: components['schemas']['Motivation'];
      /**
       * W3C Web Annotation target: the id of the resource annotated, when the
       * whole of it is, or an object with source and optional selector
       * (fragment)
       */
      target: AnnotationTargetValue;
      /**
       * W3C Web Annotation body. Optional per the W3C spec — annotations whose
       * motivation alone is meaningful (highlighting) legitimately omit it.
       * Present values are either a single body or a non-empty array of bodies;
       * there is no empty array.
       */
      body?: components['schemas']['AnnotationBodies'];
      /**
       * Web Annotation creator — whom the annotation was made for. DERIVED by
       * the knowledge base at write time, never accepted from an emitter (a
       * payload carrying it is refused): the verified emitter of the write, or,
       * when the write cites a job, whoever that job was for. A Person for
       * human-requested work; a Software peer for autonomous-agent work.
       */
      creator?: components['schemas']['Agent'];
      /**
       * When the annotation was MADE — the authoring moment, carried from the
       * event that created it. Not when a projection happened to write it: a
       * store that rebuilds from the log must preserve this value, never
       * restamp it.
       */
      created: string;
      modified?: string;
      /**
       * Web Annotation generator — who made the annotation: the verified
       * emitter of the write, a person or software alike. DERIVED by the
       * knowledge base at write time, never accepted from an emitter (a payload
       * carrying it is refused). It is the `creator` too, unless one agent
       * asked for the work and another did it. What the maker used is
       * `instrument`.
       */
      generator?: components['schemas']['Agent'];
      /**
       * PROV-O wasAttributedTo — every party responsible for this annotation,
       * DERIVED by the knowledge base from `creator` and `generator`:
       * `[creator, generator]` when one agent asked for the work and another
       * did it; collapsed to the one agent when they are the same. Never
       * accepted from an emitter.
       */
      wasAttributedTo?: components['schemas']['OneOrMoreAgents'];
      /**
       * What the annotation was made with, each thing by its name, as the write
       * that made it states: its maker's own word, which nothing checks. What a
       * later act was done with, an edit of the body among them, is on that
       * act's own event and never here. Set by the knowledge base from the
       * event that made the annotation: a write states it beside the
       * annotation, and one that carries it here is refused. Xynolog's own
       * member: the Web Annotation model has none for it.
       */
      instrument?: components['schemas']['Instrument'][];
    };
    /** Payload for mark:added domain event */
    AnnotationAddedPayload: {
      annotation: components['schemas']['Annotation'];
      /** SHA-256 of resource content at annotation time */
      contentChecksum?: string;
      /**
       * The job this annotation was added for, as the command that carried it
       * cited it. Absent where it cited none.
       */
      jobId?: components['schemas']['JobId'];
    };
    /**
     * What an annotation's `body` holds: one body, or a non-empty list of them.
     * There is no empty list: an annotation with nothing to say has no `body`.
     */
    AnnotationBodies:
      | components['schemas']['AnnotationBody']
      | components['schemas']['AnnotationBody'][];
    /**
     * An annotation's body: a TextualBody carries text the annotation states
     * (entity tags, descriptions, comments), a SpecificResource points at what
     * it links to. Tell them apart by `type`, which is required on both and
     * single-valued — a consumer never has to probe for which fields happen to
     * be present.
     */
    AnnotationBody:
      | components['schemas']['TextualBody']
      | components['schemas']['SpecificResource'];
    /** Payload for mark:body-updated domain event */
    AnnotationBodyUpdatedPayload: {
      annotationId: components['schemas']['AnnotationId'];
      operations: components['schemas']['BodyOperation'][];
    };
    /**
     * An annotation's id: a name, never the annotation's URI. 1 to 128 of the
     * letters `A`–`Z` and `a`–`z`, the digits, `_` and `-`. It is one segment
     * of a URL and one name in a file system, and it is held to that wherever
     * it enters: a gateway refuses a payload that carries anything else. How
     * one is made is no part of the rule.
     */
    AnnotationId: string & { readonly __brand: 'AnnotationId' };
    /** An annotation elsewhere that refers to a resource. */
    AnnotationReference: {
      kind: 'annotation';
      /** Reference annotation ID */
      id: components['schemas']['AnnotationId'];
      /**
       * Name of the resource containing the reference. Absent where no
       * description of that resource is held, and where its name is empty.
       */
      resourceName?: string;
      target: AnnotationReferenceTarget;
    };
    /** Payload for mark:removed domain event */
    AnnotationRemovedPayload: {
      annotationId: components['schemas']['AnnotationId'];
    };
    /**
     * What the `selector` of a target, or of a body that links to a passage,
     * holds: one W3C selector, or several of the same segment.
     */
    AnnotationSelector:
      components['schemas']['Selector'] | components['schemas']['Selector'][];
    /**
     * W3C Web Annotation target object - source is required, selector is
     * optional
     */
    AnnotationTarget: {
      /**
       * Stated by the annotation of a span: the target is a part of its source,
       * which the selector picks out. An annotation of a resource as a whole
       * states none.
       */
      type?: 'SpecificResource';
      /** The id of the resource being annotated */
      source: components['schemas']['ResourceId'];
      /**
       * Optional selector to identify a specific segment of the source resource
       */
      selector?: components['schemas']['AnnotationSelector'];
    };
    /** What a job made that annotates a resource. */
    AnnotationsMade: {
      /**
       * How many annotations were added for the job and are still there. One
       * that was there already was not added for it, so a job asked for twice
       * makes none the second time.
       */
      annotations: number;
    };
    /**
     * The group and version of the control API. Every request's params state
     * it; a launcher refuses a version it does not speak with
     * control.unsupported-api-version, and names the ones it does.
     */
    ApiVersion: 'control.xynolog.org/v1alpha1';
    /**
     * Everything the Archivist reads at boot: nothing in it is defaulted by the
     * Archivist. The launcher writes it for the Archivist it starts, from the
     * knowledge base's stack documents, and the Archivist reads it from the
     * path its `--config` flag names (its image passes
     * `/etc/xynolog/archivist.json`). Started without `--config`, or with a
     * path that names no file, the Archivist refuses to start and says which.
     * No secret is a value here. What the knowledge base says of itself is not
     * here either: its name, its `site.domain` and its `git.sync` are read from
     * the committed project file of the tree at `root`. The Archivist's other
     * inputs are the environment variables
     * definitions/tables/service_environment/variables.ml lists for it. A
     * document that is not this schema's is refused at boot, by its first fault
     * (definitions/tables/service_environment/boot_refusals.ml's `invalid`).
     */
    ArchivistConfig: {
      /**
       * The URL the Archivist reaches the gateway at: its only route to the
       * bus.
       */
      gatewayUrl: string;
      /**
       * The issuer the Archivist's service account signs in at, and whose
       * tokens it admits callers of its HTTP surface by.
       */
      identity: components['schemas']['ServiceIdentity'];
      /**
       * The knowledge base's working tree: the directory holding its folder
       * (definitions/tables/archivist/layout.ml). The event log, the content
       * and the committed config are under it.
       */
      root: string;
      /**
       * The state volume, this knowledge base's alone: the Archivist keeps the
       * knowledge base's views and projections in it, at its top.
       */
      stateHome: string;
      engines: components['schemas']['ArchivistEngines'];
      /**
       * The port the Archivist's HTTP surface answers on, `/health` included.
       */
      port: number;
      /**
       * Whether the Archivist serves the views it finds at boot instead of
       * rebuilding them from the event log first.
       */
      skipRebuild: boolean;
      /**
       * The bounds on how far the staging driver may run behind the working
       * tree, in milliseconds. A knowledge base that does not sync git stages
       * nothing, and reads neither.
       */
      staging: ArchivistConfigStaging;
      logLevel: components['schemas']['LogLevel'];
      logFormat: components['schemas']['LogFormat'];
    };
    /**
     * The engine for each job and each Librarian actor, behind
     * `browse:engines`: a provider and a model, and no credential. It is the
     * knowledge base's Inference document's `engines` as they stand, with no
     * fallback, so a job or an actor absent here has no engine.
     */
    ArchivistEngines: {
      /**
       * The engine each job is done with when software does it, keyed as a job
       * description is: by `jobType`, for `mark` by motivation, and for `yield`
       * by what is yielded.
       */
      jobs: ArchivistEnginesJobs;
      /** The engine each Librarian actor that calls a model asks. */
      actors: ArchivistEnginesActors;
    };
    /**
     * A page of one stream's events from one sequence number, inclusive, in log
     * order, and the sequence number of the stream's last event: the
     * Archivist's answer to `GET /events/` and a stream's name.
     */
    ArchivistEventsResponse: {
      events: components['schemas']['StoredEventResponse'][];
      /**
       * The sequence number of the stream's last event when it was read: 0 for
       * a stream with none, and for one that is not there. More events follow
       * the page while its last event's number is below it.
       */
      lastSequence: number;
    };
    /** The Archivist's liveness answer: it serves, and the actors it hosts. */
    ArchivistHealth: {
      status: 'ok';
      /**
       * The record actors this process hosts: each of the enum's, once, in the
       * order the enum lists them.
       */
      actors: ArchivistHealthActorsItem[];
    };
    /**
     * One stream of the record, by its name, and where it stands: the sequence
     * number of its last event.
     */
    ArchivistStream: {
      name: components['schemas']['ArchivistStreamName'];
      /** The sequence number of the stream's last event when it was read. */
      lastSequence: number;
    };
    /**
     * What a stream of the record is called, by what it is of: `resources/` and
     * a resource's id, `vocabulary`, `principals/` and the DID of a person or
     * an agent, as it is spelled, or `conversations/` and a conversation's id.
     * `xyno:`, the knowledge base's DID, `/` and this name are the link to what
     * the stream is of. Its pattern is `streams` in
     * definitions/tables/archivist/layout.ml: each kind's `name`, its id's own
     * pattern in place of the id.
     */
    ArchivistStreamName: string & { readonly __brand: 'ArchivistStreamName' };
    /**
     * Every stream of the event log that holds an event, of whatever kind, each
     * by its name with the sequence number of its last event, in no order: the
     * Archivist's answer to `GET /events`.
     */
    ArchivistStreamsResponse: {
      streams: components['schemas']['ArchivistStream'][];
    };
    /**
     * What an assessing job takes: passages of the resource are marked, each
     * with an assessment of it.
     */
    AssessingJobParams: {
      motivation: 'assessing';
      /** What to look for, in the caller's words. Added to the prompt. */
      instructions?: string;
      /** The stance the assessments are written from. */
      tone?: AssessingJobParamsTone;
      /** How many annotations to aim for per 2000 words of the resource. */
      density?: number;
      /** The language the annotations' own text is written in. BCP 47. */
      language?: string;
      /** The language of the resource being read. BCP 47. */
      sourceLanguage?: string;
    };
    /** A `job:assigned` to append. */
    AssignedJobAppend: {
      type: 'job:assigned';
      payload: components['schemas']['JobAssignedPayload'];
    };
    /**
     * A persisted event as a history reply carries it: the stored event, and
     * the agent its `userId` identifies. The agent is derived when the reply is
     * made — the DID read into a Person or a Software agent, and its `name`
     * filled in from the knowledge base's profiles — and is stored nowhere. An
     * agent with no profile carries no `name`.
     */
    AttributedEvent: components['schemas']['StoredEventResponse'] &
      AttributedEventValue;
    /** auth.login's params. */
    AuthLoginParams: {
      /** The version of the control API the request is written to. */
      apiVersion: components['schemas']['ApiVersion'];
      /**
       * Which knowledge base's stack. Absent: the one the command line chooses,
       * standing where the control server was started.
       */
      target?: components['schemas']['Target'];
      /** Keep to the local stacks, as --runtime does. */
      runtime?: components['schemas']['Runtime'];
    };
    /**
     * A completed sign-in, kept in the launcher's sign-in store. No token is in
     * it.
     */
    AuthLoginResult: {
      /** The stack's key in the sign-in store. */
      key: string;
      /** Who the gateway says is signed in: their email, else their DID. */
      who: string;
      /** The issuer the knowledge base named, where the person signed in. */
      issuer: string;
    };
    /** auth.logout's params. */
    AuthLogoutParams: {
      /** The version of the control API the request is written to. */
      apiVersion: components['schemas']['ApiVersion'];
      /**
       * Which knowledge base's stack. Absent: the one the command line chooses,
       * standing where the control server was started.
       */
      target?: components['schemas']['Target'];
      /** Keep to the local stacks, as --runtime does. */
      runtime?: components['schemas']['Runtime'];
    };
    /**
     * The launcher's session for a stack, ended. Desktop's own session is not
     * touched.
     */
    AuthLogoutResult: {
      /**
       * The stack's key in the sign-in store. Absent when no stack is recorded.
       */
      key?: string;
      /** Whether a session was stored. false: nothing was done. */
      wasSignedIn: boolean;
      /**
       * Whether the issuer revoked the session's refresh token. false with
       * wasSignedIn: the local token is forgotten, and the refresh token stays
       * valid at the issuer until it expires.
       */
      revoked: boolean;
    };
    /**
     * Emitted to draw attention to a resource: to one of its annotations, or,
     * with no annotation, to the resource as a whole. The resource is always
     * named. A focus on an annotation scrolls a viewer showing that resource to
     * it, and a viewer showing a different resource ignores it — a deliberate
     * ignore rather than a silent no-op. A focus on the resource as a whole
     * brings that resource forward, opened if it is not open, at its top.
     */
    BeckonFocusEvent: {
      annotationId?: components['schemas']['AnnotationId'];
      /**
       * The resource this focus applies to, always named. With an annotation it
       * is a guard: a viewer showing a different resource ignores the event.
       * With none it is the resource the focus brings forward.
       */
      resourceId: components['schemas']['ResourceId'];
    };
    /** Emitted when an annotation is hovered over for beckoning */
    BeckonHoverEvent: {
      annotationId: components['schemas']['AnnotationId'] | null;
    };
    /** Emitted when a sparkle effect is triggered on an annotation */
    BeckonSparkleEvent: {
      annotationId: components['schemas']['AnnotationId'];
    };
    /**
     * Bytes held whole: all of them at once, read as often as wanted. In JSON,
     * the standard base64 of the bytes, padded (RFC 4648 section 4), as
     * definitions/tables/json/binary_cases.ml states it.
     */
    Binary: Uint8Array & { readonly __brand: 'Binary' };
    /**
     * One edit to a linking annotation's body list: add or remove a body item,
     * or replace an existing one.
     */
    BindBodyOperation: {
      /** The type of body operation */
      op: BindBodyOperationOp;
      /** Body item for add operations */
      item?: components['schemas']['AnnotationBody'];
      /** Previous body item for replace operations */
      oldItem?: components['schemas']['AnnotationBody'];
      /** Replacement body item for replace operations */
      newItem?: components['schemas']['AnnotationBody'];
    };
    /**
     * Void success reply emitted on the bind:body-updated channel after
     * bind:update-body has been applied, matched to the originating command by
     * correlationId.
     */
    BindBodyUpdated: Record<string, never>;
    /**
     * Command payload sent on the bind:initiate bus channel to start a bind
     * flow.
     */
    BindInitiateCommand: {
      /** Branded AnnotationId of the annotation being bound */
      annotationId: components['schemas']['AnnotationId'];
      /** Branded ResourceId of the resource being bound to */
      resourceId: components['schemas']['ResourceId'];
      /** Default title for the bound annotation */
      defaultTitle: string;
      /** Entity types to associate with the annotation */
      entityTypes: string[];
    };
    /**
     * Command payload sent on the bind:update-body bus channel to modify
     * annotation bodies.
     */
    BindUpdateBodyCommand: {
      /**
       * Authenticated user's DID, injected by the /bus/emit gateway. Clients do
       * not set this.
       */
      _userId?: components['schemas']['UserId'];
      /**
       * What the emitter does this with, each thing by its name, when they say:
       * a model, an application, a pen. The knowledge base records it on each
       * event this command appends, beside the emitter's DID, as their own
       * word. Unlike `_userId`, which the gateway sets, nothing checks it.
       */
      instrument?: components['schemas']['Instrument'][];
      /** Branded AnnotationId of the annotation whose body is being updated */
      annotationId: components['schemas']['AnnotationId'];
      /** Branded ResourceId of the resource the annotation belongs to */
      resourceId: components['schemas']['ResourceId'];
      /** Ordered body-list edits to apply. */
      operations: components['schemas']['BindBodyOperation'][];
    };
    /**
     * One change to an annotation's bodies: a body added, a body removed, or
     * one body replaced by another.
     */
    BodyOperation:
      | components['schemas']['BodyOperationAdd']
      | components['schemas']['BodyOperationRemove']
      | components['schemas']['BodyOperationReplace'];
    BodyOperationAdd: {
      op: 'add';
      item: components['schemas']['AnnotationBody'];
    };
    BodyOperationRemove: {
      op: 'remove';
      item: components['schemas']['AnnotationBody'];
    };
    BodyOperationReplace: {
      op: 'replace';
      oldItem: components['schemas']['AnnotationBody'];
      newItem: components['schemas']['AnnotationBody'];
    };
    /**
     * W3C Web Annotation body purpose vocabulary -
     * https://www.w3.org/TR/annotation-vocab/#motivation
     */
    BodyPurpose:
      | 'assessing'
      | 'bookmarking'
      | 'classifying'
      | 'commenting'
      | 'describing'
      | 'editing'
      | 'highlighting'
      | 'identifying'
      | 'linking'
      | 'moderating'
      | 'questioning'
      | 'replying'
      | 'tagging';
    /** Request to browse the history of an annotation */
    BrowseAnnotationHistoryRequest: {
      resourceId: components['schemas']['ResourceId'];
      annotationId: components['schemas']['AnnotationId'];
    };
    /** Result of browsing annotation history */
    BrowseAnnotationHistoryResult: {
      response: components['schemas']['GetAnnotationHistoryResponse'];
    };
    /** Request to browse a single annotation */
    BrowseAnnotationRequest: {
      resourceId: components['schemas']['ResourceId'];
      annotationId: components['schemas']['AnnotationId'];
    };
    /** Result of browsing a single annotation */
    BrowseAnnotationResult: {
      response: components['schemas']['GetAnnotationResponse'];
    };
    /**
     * An annotation was clicked — open it: the viewer selects its entry in the
     * annotations panel and relays a focus signal to scroll to it. The
     * annotation id is the whole address; it identifies exactly one annotation
     * on exactly one resource, so no resource field is carried and none is
     * needed to scope the event. Motivation is NOT on the wire either: the
     * viewer derives it from the annotation the id names, so the wire states
     * the fact once. A viewer that has not loaded that annotation finds nothing
     * and does nothing. Emitted locally by every clickable annotation surface,
     * and over the wire by a driver opening an annotation on another
     * participant's screen.
     */
    BrowseClickEvent: {
      annotationId: components['schemas']['AnnotationId'];
      anchorRect?: components['schemas']['AnchorRect'];
    };
    /**
     * Request for a page of the knowledge base's conversations, the one with
     * the latest turn first.
     */
    BrowseConversationsRequest: {
      /**
       * Which conversations to list. Absent for all of them. One the knowledge
       * base does not hold is left out.
       */
      conversationIds?: components['schemas']['ConversationId'][];
      /**
       * How many of the conversations are passed over before the page begins.
       */
      offset?: number;
      /** The most conversations a page has. */
      limit?: number;
    };
    /** Result of browsing conversations */
    BrowseConversationsResult: {
      response: components['schemas']['ListConversationsResponse'];
    };
    /**
     * The payload of `browse:directory-failed`: a CommandError that names the
     * directory that could not be read.
     */
    BrowseDirectoryFailed: components['schemas']['CommandError'] &
      BrowseDirectoryFailedValue;
    /** Request to browse a directory listing */
    BrowseDirectoryRequest: {
      path: string;
      sort?: BrowseDirectoryRequestSort;
    };
    /** Result of browsing a directory listing */
    BrowseDirectoryResult: {
      response: components['schemas']['BrowseDirectoryResultResponse'];
    };
    /**
     * A listing of a directory of the working tree, as the Archivist answers
     * `browse:directory-requested` with it (contract/ARCHIVIST.md).
     */
    BrowseDirectoryResultResponse: {
      /** The directory path that was listed, relative to project root */
      path: string;
      entries: components['schemas']['DirectoryEntry'][];
    };
    /**
     * Request for the knowledge base's engines: those its Inference document
     * names
     */
    BrowseEnginesRequest: Record<string, never>;
    /** The knowledge base's engines: those its Inference document names. */
    BrowseEnginesResult: {
      response: BrowseEnginesResultResponse;
    };
    /** Emitted when an entity type is clicked in the browse panel */
    BrowseEntityTypeClickedEvent: {
      entityType: string;
    };
    /** Request to browse available entity types */
    BrowseEntityTypesRequest: Record<string, never>;
    /** Result of browsing entity types */
    BrowseEntityTypesResult: {
      response: components['schemas']['GetEntityTypesResponse'];
    };
    /** Request to browse events for a resource */
    BrowseEventsRequest: {
      resourceId: components['schemas']['ResourceId'];
      type?: string;
      userId?: components['schemas']['UserId'];
      limit?: number;
    };
    /** Result of browsing events for a resource */
    BrowseEventsResult: {
      response: components['schemas']['GetEventsResponse'];
    };
    /** Emitted when navigation to an external URL is requested */
    BrowseExternalNavigateEvent: {
      url: string;
      resourceId?: components['schemas']['ResourceId'];
    };
    /** Request for the knowledge base's description of itself */
    BrowseKbRequest: Record<string, never>;
    /** Result of browse:kb-requested */
    BrowseKbResult: {
      response: components['schemas']['KbDescription'];
    };
    /** Emitted when a link is clicked in the browse panel */
    BrowseLinkClickedEvent: {
      href: string;
      label?: string;
    };
    /** Emitted when a browse panel is opened */
    BrowsePanelOpenEvent: {
      panel: string;
      scrollToAnnotationId?: components['schemas']['AnnotationId'];
      motivation?: components['schemas']['Motivation'];
      anchorRect?: components['schemas']['AnchorRect'];
    };
    /** Emitted when a browse panel is toggled */
    BrowsePanelToggleEvent: {
      panel: string;
    };
    /**
     * Asks who some principals are, or who everybody is that the knowledge base
     * knows by name.
     */
    BrowseProfilesRequest: {
      /**
       * The principals asked after. A reader that has more asks in parts.
       * Absent: everybody.
       */
      dids?: components['schemas']['UserId'][];
    };
    /**
     * The principals asked after, or everybody, each with the name the
     * knowledge base knows them by. One it knows no name of is absent.
     */
    BrowseProfilesResult: {
      response: BrowseProfilesResultResponse;
    };
    /** Emitted when a resource is closed in the browse panel */
    BrowseResourceCloseEvent: {
      resourceId: components['schemas']['ResourceId'];
    };
    /**
     * Domain intent to open a resource in the viewer: emitted locally by in-app
     * link handlers and remotely by another participant or a script; the viewer
     * translates it to host routing (nav:push), which never crosses the wire.
     * Deliberately not named 'navigate' — that word and the nav:* prefix belong
     * to the host-local framework layer.
     */
    BrowseResourceOpenEvent: {
      resourceId: components['schemas']['ResourceId'];
    };
    /** Emitted when resources are reordered in the browse panel */
    BrowseResourceReorderEvent: {
      oldIndex: number;
      newIndex: number;
    };
    /** Request to browse a single resource */
    BrowseResourceRequest: {
      resourceId: components['schemas']['ResourceId'];
    };
    /**
     * A resource's descriptor, and the sequence number of the last of its
     * events the descriptor reflects. Its annotations are not here: their
     * number follows the document's, so they are read over HTTP (`GET
     * /resources/{id}/annotations`).
     */
    BrowseResourceResult: {
      response: BrowseResourceResultResponse;
    };
    /**
     * REPORT that a resource has loaded in a viewer — emitted on arrival by ANY
     * means: a followed cue, an in-app link, the back button, a typed URL.
     * Deliberately distinct from the imperative browse:resource-open: drive and
     * report never share a channel, or the driver hears its own commands and
     * one viewer's arrival steers another's page.
     */
    BrowseResourceViewedEvent: {
      resourceId: components['schemas']['ResourceId'];
    };
    /** Request to browse resources with optional filtering and pagination */
    BrowseResourcesRequest: {
      archived?: boolean;
      entityType?: string;
      /**
       * True for the resources that were made for a conversation alone, its
       * messages and the texts models were given, and false for all the others.
       * Absent for every resource.
       */
      madeForConversation?: boolean;
      /**
       * How many of the resources the filters admit are passed over before the
       * page begins.
       */
      offset?: number;
      /** The most resources a page has. */
      limit?: number;
    };
    /** Result of browsing resources */
    BrowseResourcesResult: {
      response: components['schemas']['ListResourcesResponse'];
    };
    /** Emitted when the browse panel requests a router navigation */
    BrowseRouterPushEvent: {
      path: string;
      reason?: string;
    };
    /** Request to browse registered tag schemas */
    BrowseTagSchemasRequest: Record<string, never>;
    /** Result of browsing tag schemas */
    BrowseTagSchemasResult: {
      response: components['schemas']['GetTagSchemasResponse'];
    };
    /**
     * Result of publishing one event. `subscribers` is the number of observers
     * attached to the target subject at dispatch — the GLOBAL subject for an
     * unscoped emit, the scoped one when `scope` is set. Zero means the signal
     * reached nobody: /bus/subscribe enforces no channel allowlist and the emit
     * handler publishes unconditionally, so a client can emit a channel no
     * participant subscribes to and otherwise receive a clean 202 with no way
     * to tell. Deliberately NOT named `delivered`: this is the count at
     * dispatch, and a subscriber may still drop the frame downstream, so the
     * field is named after what the server can actually observe.
     */
    BusEmitAccepted: {
      /**
       * Observers on the target subject when the event was dispatched. ABSENT
       * means the gateway could not count: under a broker signal plane (the
       * KnowledgeBase document's `spec.messaging.signal.type: nats`) the event
       * is published to a fabric whose observers the gateway cannot see. The
       * one zero a broker plane states is a registry operation's request with a
       * `correlationId` that reached nobody, which the broker itself reports
       * (no responders). Never defaulted: a zero here is the claim that nobody
       * was listening, and a gateway that did not observe that never makes it.
       */
      subscribers?: number;
    };
    /**
     * One event for the bus. `channel` names a channel of the bus registry
     * (definitions/tables/bus/registry.ml) and `payload` must match the schema
     * the registry's `validate` names for it. `scope` publishes a
     * resource-bound broadcast to that resource's subscribers only; everything
     * else is unscoped. `clientId` and `correlationId` are routing facts beside
     * the payload, never inside it.
     */
    BusEmitRequest: {
      /** A channel of the bus registry. */
      channel: string;
      /**
       * The channel's payload, validated against the schema its registry entry
       * names. `_userId` is the gateway's to write: whatever a caller puts
       * there is replaced.
       */
      payload: { [key: string]: unknown };
      /**
       * The resource scope of a resource-bound broadcast. Publishers of those
       * broadcasts only; a command or request never carries one.
       */
      scope?: components['schemas']['ResourceId'];
      /**
       * The address this request's reply is delivered to: the emit claims
       * `correlationId` for this clientId and the verified principal. Required
       * when `channel` is a registry operation's request and a correlationId is
       * present; ignored otherwise. An empty string counts as absent.
       */
      clientId?: string;
      /**
       * Pairs a reply with its request. On a registry operation's request it
       * claims the id: a second claim of a live id is refused with 409. Replies
       * carry it back on the frame, never in the payload.
       */
      correlationId?: string;
    };
    /**
     * A bus frame on the stream: `event: bus-event`, an `id:` line, and one
     * `data:` line holding the JSON-serialised BusFrame. This schema describes
     * the message with `data` already parsed.
     */
    BusEventMessage: {
      event: 'bus-event';
      id: BusEventMessageId;
      data: components['schemas']['BusFrame'];
    };
    /**
     * One frame of the bus stream, as the `data` line of a `bus-event` message
     * carries it (JSON-serialised on one line). `payload` is the channel's
     * payload as its registry entry declares it. A frame on a scoped
     * subscription carries the scope it was published on; a correlated reply
     * carries the `correlationId` of the request it answers.
     */
    BusFrame: {
      /** A channel of the bus registry (definitions/tables/bus/registry.ml). */
      channel: string;
      /**
       * The request this frame answers. Present on correlated replies; absent
       * otherwise.
       */
      correlationId?: string;
      /**
       * The channel's payload. A replayed persisted event is the stored event
       * itself, whose `metadata.sequenceNumber` the message id carries.
       */
      payload: { [key: string]: unknown };
      /**
       * The resource scope the frame was published on. Present exactly when it
       * arrived through a `scoped` entry of the subscription.
       */
      scope?: components['schemas']['ResourceId'];
    };
    /**
     * The heartbeat: `event: ping` with an empty `data:` line. The first is
     * written once the stream has caught up (after any replay), then one every
     * `x-xynolog-limits.heartbeatSeconds`. It carries no id, so it never
     * disturbs a client's last-seen ids.
     */
    BusPingMessage: {
      event: 'ping';
      data: string;
    };
    /**
     * The payload of `bus:resume-gap`: the client cannot trust that it has
     * every persisted event of a scope and must refetch what it caches for it.
     * Either the scope's `lastEventId` could not be honoured, or its entry
     * carried none, and events may have been recorded after the client last
     * asked and before the stream carried the scope. Written by the gateway,
     * never by a participant.
     */
    BusResumeGap: {
      /** The scope of the subscription entry it is about. */
      scope: components['schemas']['ResourceId'];
      /** The watermark the entry carried. Absent when it carried none. */
      lastSeenId?: string;
      /**
       * Where the gap stands in the resource's record. Stated with
       * `no-last-event-id`, and with no other reason.
       */
      metadata?: BusResumeGapMetadata;
      /**
       * `no-last-event-id`: the entry carried no watermark.
       * `unparseable-last-event-id`: the watermark is not a PersistedEventId.
       * `scope-mismatch`: it names another scope. `retention-exceeded`: the
       * record no longer holds the events after it (what it still holds is
       * replayed first). `query-error`: the record could not be read, for an
       * entry with a watermark or with none.
       */
      reason: BusResumeGapReason;
    };
    /**
     * Every message the bus stream carries. A client ignores an `event` it does
     * not know; the gateway writes no other.
     */
    BusStreamMessage:
      | components['schemas']['BusEventMessage']
      | components['schemas']['BusPingMessage'];
    /**
     * Subscription matrix for the bus stream. `global` channels are delivered
     * unscoped; each `scoped` entry subscribes the connection to one resource
     * scope's channels, optionally resuming from that scope's last-seen
     * persisted event id. At least one global channel or one scoped entry is
     * required, and no scope may appear in two entries.
     */
    BusSubscribeRequest: {
      /** Unscoped channels to subscribe to. */
      global?: string[];
      /**
       * Correlation ids of requests this client still awaits a reply to. The
       * gateway writes every reply it still retains for them (for
       * `x-xynolog-limits.replyRetentionSeconds` after it was published) as an
       * ordinary frame with its ReplyEventId, so a reply that also arrived live
       * dedups client-side. A client can have no more pending than it may have
       * unanswered requests, so this bound is also the number of unanswered
       * requests `POST /bus/emit` allows a client.
       */
      pendingReplies?: string[];
      /**
       * Per-resource-scope subscriptions, at most 512 on one connection. Scopes
       * must be unique across entries.
       */
      scoped?: BusSubscribeRequestScopedItem[];
      /**
       * Routing address for correlated replies: a UUID minted once per
       * bus-client lifetime — per actor, not per connection, so it survives a
       * reconnect and two overlapping connections share it. A correlated reply
       * is delivered to a connection only when its request was emitted under
       * the same clientId by the same principal. Not authentication — the
       * bearer token stays that — and never echoed into any payload or
       * broadcast frame.
       */
      clientId: string;
    };
    /**
     * The id of a tool call, which is its own within its run. 1 to 128 of the
     * letters `A`–`Z` and `a`–`z`, the digits, `_` and `-`. Whoever records the
     * call chooses it. A model's own id for a call may be one, where it is of
     * this form.
     */
    CallId: string & { readonly __brand: 'CallId' };
    /** A `job:cancel-accepted` to append. */
    CancelAcceptedJobAppend: {
      type: 'job:cancel-accepted';
      payload: components['schemas']['JobCancelAcceptedPayload'];
    };
    /**
     * The client gives up on one of its requests. The launcher answers that
     * request with control.cancelled, unless it has answered it already; a
     * cancellation of a request it does not know is ignored.
     */
    Cancelled: {
      requestId: components['schemas']['RequestId'];
      /** Why, for the launcher's diagnostics. */
      reason?: string;
    };
    /** A `job:cancelled` to append. */
    CancelledJobAppend: {
      type: 'job:cancelled';
      payload: components['schemas']['JobCancelledPayload'];
    };
    /**
     * definitions/tables/client/connection_states.ml: where a client's stream
     * can be, and where it can move from each.
     */
    ClientConnectionStates: {
      /** The rule the table states, in prose. */
      $comment: string;
      /**
       * Each state, in ConnectionState's order, what it means, and the states
       * it can move to.
       */
      states: ClientConnectionStatesStatesItem[];
    };
    /**
     * definitions/tables/client/option_defaults.ml: what a public option of a
     * Xynolog client is when its caller leaves it out, where the client, not
     * the service, decides.
     */
    ClientOptionDefaults: {
      /** The rule the table states, in prose. */
      $comment: string;
      /** Each default, once. */
      defaults: ClientOptionDefaultsDefaultsItem[];
    };
    /**
     * definitions/tables/client/refresh.ml: what a Xynolog client asks again
     * for, and when.
     */
    ClientRefresh: {
      /** The rule the table states, in prose. */
      $comment: string;
      /** The live queries. */
      queries: ClientRefreshQueriesItem[];
      /** A row per trigger. */
      refresh: ClientRefreshRefreshItem[];
    };
    /**
     * The form a service account that holds a client secret posts to its
     * issuer's token endpoint for a client-credentials grant: its client id and
     * secret in the body (RFC 6749 §2.3.1). An account that holds a key proves
     * itself by the client assertion of
     * definitions/tables/session/client_assertion_cases.ml instead.
     */
    ClientSecretForm: {
      /**
       * The grant, definitions/tables/session/client_assertion_cases.ml's
       * grantType.
       */
      grant_type: 'client_credentials';
      /** The account's client id. */
      client_id: string;
      /** The account's client secret. */
      client_secret: string;
    };
    /**
     * definitions/tables/client/testing.ml: the testing kit every SDK ships.
     */
    ClientTesting: {
      /** The rule the table states, in prose. */
      $comment: string;
      /** What a faulty transport does to a request. */
      faultActions: ClientTestingFaultActionsItem[];
      delayMs: ClientTestingDelayMs;
      scheduleLength: ClientTestingScheduleLength;
      slack: ClientTestingSlack;
      deliveryOps: ClientTestingDeliveryOps;
      /** The kit's records. */
      records: ClientTestingRecordsItem[];
    };
    CloneResourceWithTokenResponse: {
      /** Generated clone token */
      token: string;
      /** ISO 8601 timestamp when token expires */
      expiresAt: string;
      resource: components['schemas']['ResourceDescriptor'];
    };
    /** A codespace root: a codespace stack recorded on this machine. */
    CodespaceRoot: {
      /**
       * Its stack runs in a GitHub codespace whose knowledge base is forwarded
       * here.
       */
      placement: 'codespace';
      /**
       * owner/name GitHub slug — present for codespace placements, where the
       * repo is the stack's identity
       */
      repo: string;
      /** The codespace's name. */
      codespace: string;
      /** Whether the registry (roots.json) records it. */
      registered: boolean;
      /**
       * The KB's did:web identifier, from its committed project file —
       * "did:web:" + its site.domain, verbatim. REQUIRED: a KB that declares no
       * domain has no identity to publish, and the launcher refuses to start it
       * rather than inventing or defaulting one. NOT unique on a machine: a did
       * names the knowledge base, not a running copy of it, so a local clone
       * and a codespace of the same repo legitimately share one and both are
       * listed. host:port is the unique field (at most one entry per address),
       * so consumers look up by ADDRESS and use the did to VERIFY that the copy
       * they reached is the KB they meant — an address alone cannot say which
       * KB is which, and an identity alone cannot say which copy.
       */
      did?: components['schemas']['KbDid'];
      /**
       * Human-readable site name from the KB's project file (site.siteName),
       * for display
       */
      siteName?: string;
      /**
       * GitHub's word for the codespace's state (Available, Shutdown), when gh
       * answered.
       */
      codespaceState?: string;
      /**
       * The port on this machine its knowledge base is forwarded to, when one
       * is recorded.
       */
      forwardPort?: number;
      /** Whether the recorded forward is alive. */
      forwarded?: boolean;
      /** Whether its knowledge base answers through the forward. */
      reachable?: boolean;
    };
    /**
     * Error response for failed bus commands. Replaces native Error objects on
     * the EventBus so payloads are serializable and OpenAPI-typed.
     */
    CommandError: {
      /**
       * Machine-readable failure class, for consumers that must BRANCH on why a
       * command failed rather than log it. Optional and deliberately sparse:
       * absent means 'no class declared', and every existing failure stays that
       * way. An enum rather than a free string so the vocabulary has an owner —
       * an unconstrained code is a mirror with no gate, and adding one should
       * be a deliberate spec change. `message` remains the human-readable text
       * and is unaffected. Members: `peer-unavailable` — the channel this
       * command was sent on has no subscriber, i.e. the service that answers it
       * has not connected yet, or it could not reach or write what it needs for
       * an answer: the record, or its own store. Transient by nature, which is
       * what distinguishes it from a refusal: retrying is the correct response.
       * `not-found` — what this command named is not here: a resource, or an
       * annotation on one, that this knowledge base as the Archivist holds it
       * does not have, or a job the queue has no record of. A verdict, not a
       * symptom, so unlike `peer-unavailable` retrying is pointless. Of
       * `browse:resource-requested` it is never the answer of a view that is
       * missing or behind, so a consumer may act destructively on that one (the
       * SDK deletes a restored tab). Absence is not denial: a future 'exists,
       * but not for you' must travel as its own code, never as this one.
       * `not-registered` — a `job:claim` for a worker that its account has not
       * registered, or no longer. Registering again mends it. `none-pending` —
       * a declined claim, not an error: the queue has no job that the worker
       * takes. Nothing went wrong; the one code a consumer PARKS on, meaning
       * 'nothing to do until a job is announced'. Emitted by `job:claim` only.
       */
      code?: CommandErrorCode;
      /** Human-readable error message */
      message: string;
      /** Optional additional context (stack trace, field name, etc.) */
      details?: string;
    };
    /**
     * What a commenting job takes: passages of the resource are marked, each
     * with a comment on it.
     */
    CommentingJobParams: {
      motivation: 'commenting';
      /** What to look for, in the caller's words. Added to the prompt. */
      instructions?: string;
      /** The voice the comments are written in. */
      tone?: CommentingJobParamsTone;
      /** How many annotations to aim for per 2000 words of the resource. */
      density?: number;
      /** The language the annotations' own text is written in. BCP 47. */
      language?: string;
      /** The language of the resource being read. BCP 47. */
      sourceLanguage?: string;
    };
    /** A `job:completed` to append. */
    CompletedJobAppend: {
      type: 'job:completed';
      payload: components['schemas']['JobCompletedPayload'];
    };
    /** Its holder says that a job is done. */
    CompletedJobSettleCommand: {
      /**
       * The emitter's verified DID, injected by the gateway. Clients do not set
       * this.
       */
      _userId?: components['schemas']['UserId'];
      /**
       * What the emitter does this with, each thing by its name, when they say:
       * a model, an application, a pen. The knowledge base records it on each
       * event this command appends, beside the emitter's DID, as their own
       * word. Unlike `_userId`, which the gateway sets, nothing checks it.
       */
      instrument?: components['schemas']['Instrument'][];
      jobId: components['schemas']['JobId'];
      /** The sender's attempt, which this ends. */
      attempt: components['schemas']['JobAttempt'];
      outcome: 'completed';
      /**
       * What the holder has to say of the work. A program states it, and a
       * person need not. One of another kind of job than this one is refused.
       * What was made is no part of it: the record says that.
       */
      result?: components['schemas']['JobResult'];
    };
    /**
     * A request on the bus a live case expects the client to make, on this
     * channel; `as` names its correlation id, for the backend to answer.
     */
    ConformanceBusFetch: {
      /**
       * The request's channel, a request of definitions/tables/bus/registry.ml.
       */
      fetch: string;
      payload?: unknown;
      /** The request's correlation id, for the backend's answer. */
      as: string;
    };
    /**
     * One case of the conformance corpus: a scenario every SDK's driver is put
     * through, a JSON file of conformance/sdk/wire, conformance/sdk/live or
     * conformance/worker/cases named by the case. What the client is asked to
     * do, what the backend does around it, and the transcript a conforming
     * client produces. conformance/sdk/README.md explains each step; the
     * compiler holds every case of the corpus to this schema.
     */
    ConformanceCase: {
      /** What the case holds a client to, in a sentence. */
      about: string;
      /** Where the protocol or the spec states it. */
      source: string;
      /** The signal planes the case runs on. Absent, it runs on both. */
      planes?: GatewayConfigSignalType[];
      /**
       * A live case's tier: `fleet`, what every SDK with a live layer does, or
       * `parity`, what one that implements all of CACHE-SEMANTICS does.
       */
      tier?: ConformanceCaseTier;
      /**
       * Run the client exporting to an OTLP receiver, with an OpenTelemetry
       * tracer installed. `recorded`: its sampler records every span, and once
       * the client has exited what it exported is held to
       * definitions/tables/sdk_telemetry/telemetry.ml; a worker case also holds
       * the worker to a trace of its own for each job it ran
       * (conformance/worker/README.md). `dropped`: its sampler drops every span
       * (OTEL_TRACES_SAMPLER `always_off`), and once the client has exited it
       * has exported the table's metrics and no span. Absent, the client runs
       * with no tracer installed and exports nothing.
       */
      telemetry?: ConformanceCaseTelemetry;
      /** The steps, run in order. */
      steps: components['schemas']['ConformanceStep'][];
    };
    /**
     * A line a conformance driver writes on its standard output, one JSON
     * object each (conformance/sdk/README.md, "The driver protocol";
     * conformance/worker/README.md, "The worker driver"): that it is ready, an
     * operation's outcome, or what its client observed as it happened. The
     * suite refuses any other line.
     */
    ConformanceDriverLine:
      | ConformanceDriverLineReady
      | ConformanceDriverLineOk
      | ConformanceDriverLineFailed
      | ConformanceDriverLineAbandoned
      | ConformanceDriverLineUnsupported
      | ConformanceDriverLineMisuse
      | ConformanceDriverLineState
      | ConformanceDriverLineFrame
      | ConformanceDriverLineErrorStream
      | ConformanceDriverLineProgress
      | ConformanceDriverLineEmission
      | ConformanceDriverLineCompleted
      | ConformanceDriverLineClaimed
      | ConformanceDriverLineRefused
      | ConformanceDriverLineSignalled
      | ConformanceDriverLineStalled;
    /**
     * A failure as an SDK reports it to the suite (conformance/sdk/README.md,
     * "The driver protocol"): its code, the status when a server stated one,
     * and a job failure's class when it has one; and the SDK's own words for
     * it.
     */
    ConformanceFailure: {
      /** The SDK's code for it, from definitions/tables/errors/codes.ml. */
      code?: string;
      /** The HTTP status, when a server stated one. */
      status?: components['schemas']['HttpStatus'];
      /** A job failure's class, when it has one. */
      failureClass?: components['schemas']['FailureClass'];
      /** The SDK's words, for a person; nothing compares it. */
      detail: string;
    };
    /**
     * A job a worker driver's worker holds, as its claimed line reports it
     * (conformance/worker/README.md, "The worker driver"): every member of its
     * HeldJobRecord, as the worker read the record, and the held job's
     * `description`.
     */
    ConformanceHeldJob: {
      jobId: components['schemas']['JobId'];
      jobType: components['schemas']['JobType'];
      resourceId: components['schemas']['ResourceId'];
      params: components['schemas']['JobParams'];
      /**
       * The attempt in which the worker holds it. Everything it says or writes
       * for the job names it.
       */
      attempt: components['schemas']['JobAttempt'];
      /**
       * The units a worker has finished, merged across checkpoints and failures
       * as a set.
       */
      completedUnits: string[];
      /**
       * The furthest each unit begun got, keyed by unit, with what it had
       * counted there. A finished unit keeps its cursor: where it ended, and
       * its final counts.
       */
      unitCursors: { [key: string]: components['schemas']['UnitCursor'] };
      retryCount: number;
      /**
       * How many transient failures the queue retries, which
       * definitions/tables/jobs/budgets.ml states for each kind of job.
       */
      maxRetries: number;
      /**
       * The params the worker hands out, as its verb's: a `mark` job's
       * MarkJobParams, a `yield` job's YieldJobParams, without what the
       * dispatcher adds (contract/WORKER-CONTRACT.md R3).
       */
      description: ConformanceHeldJobDescription;
    };
    /**
     * A read over HTTP a live case expects the client to make: an operation of
     * the gateway's API by its method and path, with the values its path and
     * its query carry. The stand-in Archivist answers it from what the case
     * seeded.
     */
    ConformanceHttpFetch: {
      /** The operation, by its method and path. */
      fetch: string;
      params?: unknown;
      /** The status it was answered: 200 where the case does not say. */
      status?: number;
    };
    /**
     * The implementations manifest: the file a run of the conformance harness
     * is given with --implementations, naming what the run holds to Protocol.
     * Every service is run by the xynolog launcher, from the image the
     * knowledge base's stack documents name (contract/LAUNCHER-CONTROL.md,
     * service.run): an implementation is a knowledge base whose documents name
     * its images, and another implementation is another manifest. Each SDK's
     * drivers are programs the harness starts itself, since none is a service.
     * There is no default manifest. The compiler reads this schema in the table
     * dialect and derives its model (Tables.Conformance_implementations), for
     * the harness to decode a manifest by.
     */
    ConformanceImplementations: {
      /**
       * How the launcher's control API is served: the xynolog command, run with
       * control. A command and its arguments, as the harness starts it. An
       * argument that starts with ./ or ../ is a path, resolved against the
       * manifest's own directory; every other is passed as written.
       */
      launcher: string[];
      /**
       * The knowledge base whose stack documents name each service's image, and
       * whose stack runs the record and index the suites need. A relative root
       * is resolved against the manifest's own directory.
       */
      target: components['schemas']['LocalTarget'];
      /**
       * Each SDK's drivers, by the SDK's name: the programs the SDK and worker
       * suites talk to in its place (conformance/sdk/README.md, "The driver
       * protocol").
       */
      sdks: { [key: string]: ConformanceImplementationsSdksValue };
      /**
       * The model catalogue the implementation supplies, by its path; a
       * relative one is resolved against the manifest's own directory. The
       * Librarian's and the worker service's documents name one, so a run of
       * either suite without it refuses to start.
       */
      modelCatalogue?: string;
    };
    /**
     * One step of a case of the conformance corpus
     * (definitions/schemas/conformance/conformance_case.ml): each is told apart
     * by the member only it requires. conformance/sdk/README.md, "A case", says
     * what each does.
     */
    ConformanceStep:
      | ConformanceStepLet
      | ConformanceStepDriver
      | ConformanceStepAbandon
      | ConformanceStepSettles
      | ConformanceStepWire
      | ConformanceStepCarried
      | ConformanceStepClosed
      | ConformanceStepProgress
      | ConformanceStepState
      | ConformanceStepStays
      | ConformanceStepFrame
      | ConformanceStepFrames
      | ConformanceStepError
      | ConformanceStepBackend
      | ConformanceStepQuiet
      | ConformanceStepObserve
      | ConformanceStepLeave
      | ConformanceStepReaches
      | ConformanceStepHolds
      | ConformanceStepCompletes
      | components['schemas']['ConformanceBusFetch']
      | components['schemas']['ConformanceHttpFetch']
      | ConformanceStepFetches
      | ConformanceStepScopes
      | ConformanceStepClaimed
      | ConformanceStepRefused
      | ConformanceStepSignalled
      | ConformanceStepStalled;
    /**
     * Where a client's stream is: one of the states of
     * definitions/tables/client/connection_states.ml, which says what each
     * means and where it moves.
     */
    ConnectionState:
      | 'initial'
      | 'connecting'
      | 'open'
      | 'reconnecting'
      | 'degraded'
      | 'unauthenticated'
      | 'closed';
    /**
     * Content format as a MIME type, optionally with parameters. The base type
     * (everything before the first ';') MUST be a SupportedMediaType;
     * parameters such as charset are preserved as metadata. It holds no ASCII
     * control code but a tab: a file is answered with it as its Content-Type,
     * which carries none. Semantic validation happens in code at the
     * create/yield boundary — there is deliberately no pattern here, the
     * vocabulary lives in SupportedMediaType. Examples: text/plain, text/plain;
     * charset=iso-8859-1, text/markdown; charset=windows-1252, image/png,
     * application/pdf
     */
    ContentFormat: string & { readonly __brand: 'ContentFormat' };
    ContextualSummaryResponse: {
      summary: string;
      /**
       * What the summary is of: the resource the annotation is on, and the
       * annotation's entity types.
       */
      relevantFields: ContextualSummaryResponseRelevantFields;
      context: ContextualSummaryResponseContext;
    };
    /**
     * definitions/tables/control/cli.ml: every option of the launcher commands
     * the control API covers, and what it is in the API.
     */
    ControlCli: {
      /** The rule the table states, in prose. */
      $comment: string;
      /** Each command, by its name. */
      commands: { [key: string]: ControlCliCommandsValue };
    };
    /**
     * definitions/tables/control/rpc_codes.ml: the JSON-RPC error codes the
     * control API answers with.
     */
    ControlRpcCodes: {
      /** The rule the table states, in prose. */
      $comment: string;
      codes: ControlRpcCodesCodesItem[];
    };
    /**
     * Which side of the control API sends a message: the client, whose
     * notifications arrive on the launcher's stdin, or the launcher, whose
     * notifications leave on its stdout (LAUNCHER-CONTROL.md F1).
     */
    ControlSender: 'client' | 'launcher';
    /**
     * A conversation, as its log adds it up: its turns, and the runs of a model
     * over it with how each stands. The words of its messages are their
     * resources', and what a run called is in ConversationRunDetail.
     */
    Conversation: {
      conversationId: components['schemas']['ConversationId'];
      /**
       * What to call the conversation: the name it was given, or else the name
       * of its first turn's message.
       */
      title: string;
      /** The name it was given last. Absent when it was given none. */
      name?: string;
      /**
       * Its turns, in the order they were recorded. Each says which it comes
       * after, so two that come after one turn are two branches.
       */
      turns: components['schemas']['ConversationTurn'][];
      /** Its runs, in the order they were started. */
      runs: components['schemas']['ConversationRun'][];
    };
    /**
     * Bus command to record the tool calls a model made at once. It is sent
     * before any of them is run, and a call whose recording is refused is not
     * made.
     */
    ConversationCallToolsCommand: {
      conversationId: components['schemas']['ConversationId'];
      runId: components['schemas']['RunId'];
      /**
       * What the model said beside its calls, in its own words. Absent when it
       * said nothing.
       */
      said?: string;
      /** Each call, in the order the model made them. */
      calls: components['schemas']['ToolCall'][];
      /**
       * Authenticated user's DID, injected by the /bus/emit gateway. Clients do
       * not set this.
       */
      _userId?: components['schemas']['UserId'];
      /**
       * What the emitter does this with, each thing by its name, when they say:
       * a model, an application, a pen. The knowledge base records it on each
       * event this command appends, beside the emitter's DID, as their own
       * word. Unlike `_userId`, which the gateway sets, nothing checks it.
       */
      instrument?: components['schemas']['Instrument'][];
    };
    /**
     * Bus command to record that a run ended without an answer. An application
     * that starts again sends one for each run it left open.
     */
    ConversationEndRunCommand: {
      conversationId: components['schemas']['ConversationId'];
      runId: components['schemas']['RunId'];
      outcome: components['schemas']['RunEnd'];
      /**
       * Why, in words: a failure's message, or what cut the run off. Absent
       * when there is nothing to say.
       */
      reason?: string;
      /**
       * Authenticated user's DID, injected by the /bus/emit gateway. Clients do
       * not set this.
       */
      _userId?: components['schemas']['UserId'];
      /**
       * What the emitter does this with, each thing by its name, when they say:
       * a model, an application, a pen. The knowledge base records it on each
       * event this command appends, beside the emitter's DID, as their own
       * word. Unlike `_userId`, which the gateway sets, nothing checks it.
       */
      instrument?: components['schemas']['Instrument'][];
    };
    /**
     * A conversation's id: a name, never a path. 1 to 128 of the letters
     * `a`–`z`, the digits, `_` and `-`. It names the folder the conversation is
     * kept in, and has no capital, since a file system may ignore case: two ids
     * that differed in nothing else would name one folder. Nor is it `aux`,
     * `con`, `nul`, `prn`, `com1` to `com9` or `lpt0` to `lpt9`: a knowledge
     * base with a folder of such a name cannot be checked out on Windows. A
     * longer id may begin with one. Whoever begins a conversation chooses its
     * id, and another conversation of the knowledge base has another.
     */
    ConversationId: string & { readonly __brand: 'ConversationId' };
    /**
     * Payload for mark:conversation-named domain event: a conversation was
     * given a name, in place of any it had.
     */
    ConversationNamedPayload: {
      conversationId: components['schemas']['ConversationId'];
      /** What the conversation is called. */
      name: string;
    };
    /**
     * A conversation that refers to a resource: the resource is the message of
     * one of its turns, or a text a model was given in it. It is one entry,
     * however many of its turns and runs refer to the resource.
     */
    ConversationReference: {
      kind: 'conversation';
      conversationId: components['schemas']['ConversationId'];
      /**
       * What to call the conversation, as Conversation's `title` is. Absent
       * where the Archivist did not say.
       */
      title?: string;
    };
    /**
     * Bus command to record what became of one tool call, and what the model is
     * told of it.
     */
    ConversationReturnToolCommand: {
      conversationId: components['schemas']['ConversationId'];
      runId: components['schemas']['RunId'];
      callId: components['schemas']['CallId'];
      outcome: components['schemas']['ToolCallOutcome'];
      /**
       * What the model was told of it, word for word: the tool's result, its
       * failure, or that the person declined.
       */
      told: string;
      /**
       * Authenticated user's DID, injected by the /bus/emit gateway. Clients do
       * not set this.
       */
      _userId?: components['schemas']['UserId'];
      /**
       * What the emitter does this with, each thing by its name, when they say:
       * a model, an application, a pen. The knowledge base records it on each
       * event this command appends, beside the emitter's DID, as their own
       * word. Unlike `_userId`, which the gateway sets, nothing checks it.
       */
      instrument?: components['schemas']['Instrument'][];
    };
    /**
     * A run of a model over a conversation, as the conversation's log recorded
     * it: what it was given, and how it stands. Its calls are in
     * ConversationRunDetail.
     */
    ConversationRun: {
      runId: components['schemas']['RunId'];
      /** The turn the run answers. */
      answersTurnId: components['schemas']['TurnId'];
      /**
       * Each text the model was given beside the conversation, its instructions
       * and its tool definitions, in the order it was given them. Empty when it
       * was given none.
       */
      given: components['schemas']['ResourceAtChecksum'][];
      /**
       * The oldest turn whose message the model was shown: a turn on the way
       * back from the one it answers, or that one.
       */
      shownFromTurnId: components['schemas']['TurnId'];
      /**
       * The oldest turn from which on the model was also shown the tool calls
       * and results of the runs that made the messages it was shown. Absent
       * when it was shown none.
       */
      callsShownFromTurnId?: components['schemas']['TurnId'];
      /** Who started the run: the event's `userId`. */
      by: components['schemas']['Agent'];
      /**
       * What they ran, by their own account: the model and its settings, and
       * the application. Absent when they said nothing.
       */
      instrument?: components['schemas']['Instrument'][];
      /** When the run's start was recorded. */
      started: string;
      state: components['schemas']['ConversationRunState'];
      /**
       * When what ended the run was recorded: its turn, or its end. Absent
       * while it is open.
       */
      ended?: string;
      /**
       * Why, in words: a failure's message, or what cut the run off. Absent
       * when there is nothing to say.
       */
      reason?: string;
    };
    /** A run of a model over a conversation, with each tool it called. */
    ConversationRunDetail: {
      conversationId: components['schemas']['ConversationId'];
      run: components['schemas']['ConversationRun'];
      /** Each time the model called tools, in order. */
      steps: components['schemas']['ToolCallsMade'][];
    };
    /**
     * How a run stands: `answered`, once a turn has its answer; `failed` or
     * `stopped`, as it was ended; and `open` until then. An open run is under
     * way, or was cut off, and nothing in the record tells the two apart.
     */
    ConversationRunState: 'open' | 'answered' | 'failed' | 'stopped';
    /**
     * Bus command to record that a model is being given a conversation to
     * answer. It is sent before the model is asked.
     */
    ConversationStartRunCommand: {
      conversationId: components['schemas']['ConversationId'];
      runId: components['schemas']['RunId'];
      /** The turn the run answers. */
      answersTurnId: components['schemas']['TurnId'];
      /**
       * Each text the model is given beside the conversation, by the resource
       * that holds it, in the order it is given them: one that `POST
       * /given-texts` made. Empty when it is given none.
       */
      givenResourceIds: components['schemas']['ResourceId'][];
      /**
       * The oldest turn whose message the model was shown: a turn on the way
       * back from the one it answers, or that one.
       */
      shownFromTurnId: components['schemas']['TurnId'];
      /**
       * The oldest turn from which on the model was also shown the tool calls
       * and results of the runs that made the messages it was shown. Absent
       * when it was shown none.
       */
      callsShownFromTurnId?: components['schemas']['TurnId'];
      /**
       * Authenticated user's DID, injected by the /bus/emit gateway. Clients do
       * not set this.
       */
      _userId?: components['schemas']['UserId'];
      /**
       * What the emitter does this with, each thing by its name, when they say:
       * a model, an application, a pen. The knowledge base records it on each
       * event this command appends, beside the emitter's DID, as their own
       * word. Unlike `_userId`, which the gateway sets, nothing checks it.
       */
      instrument?: components['schemas']['Instrument'][];
    };
    /** A conversation, as a list of them shows it. */
    ConversationSummary: {
      conversationId: components['schemas']['ConversationId'];
      /**
       * What to call the conversation: the name it was given, or else the name
       * of its first turn's message.
       */
      title: string;
      /** When its first turn was recorded. */
      began: string;
      /**
       * When its latest turn was recorded. Neither a run nor a new name moves
       * it.
       */
      lastAddedTo: string;
      /**
       * Who has written in it: whoever added a turn, each once, in the order of
       * their first.
       */
      writers: components['schemas']['Agent'][];
    };
    /** A turn of a conversation, as its log recorded it. */
    ConversationTurn: {
      turnId: components['schemas']['TurnId'];
      /**
       * The turn this one comes after. Absent for a turn that comes after none:
       * the conversation's first, or a second beginning of it.
       */
      priorTurnId?: components['schemas']['TurnId'];
      /**
       * The resource that is the turn's message, and the content it then had.
       */
      message: components['schemas']['ResourceAtChecksum'];
      /**
       * The run of a model that made the message. The turn ends it. Absent when
       * no run did.
       */
      runId?: components['schemas']['RunId'];
      /** Who added the turn: the event's `userId`. */
      by: components['schemas']['Agent'];
      /**
       * What they added it with, by their own account. Absent when they said
       * nothing.
       */
      instrument?: components['schemas']['Instrument'][];
      /** When the turn was recorded. */
      added: string;
    };
    CreateAnnotationRequest: {
      motivation: components['schemas']['Motivation'];
      target: components['schemas']['AnnotationTarget'];
      /**
       * Optional body. Omit for annotations whose motivation alone is
       * meaningful (highlighting) or whose user-supplied content is empty.
       * Shape matches Annotation.body.
       */
      body?: components['schemas']['AnnotationBodies'];
    };
    /**
     * The id of the resource an upload created. The Archivist answers it (200)
     * once it has stored the bytes and recorded the resource, and the gateway
     * forwards it (202), so the id is the one the record minted and its
     * creation event is persisted. What remains asynchronous is downstream
     * projection: graph, views and vectors settle afterwards.
     */
    CreateResourceResponse: {
      /** The id of the newly created resource, as the record minted it. */
      resourceId: components['schemas']['ResourceId'];
    };
    /**
     * The file a follower of the record keeps its cursors in: for each log of
     * the record it follows, the sequence number of the last event of it taken
     * (contract/TRANSPORT-CONTRACT.md § What repairs a passing frame). A file
     * of the service's own disk, never of the knowledge base: a service that
     * finds none starts each log as it starts one with no cursor, so losing it
     * costs time and never correctness.
     */
    CursorsPath: string & { readonly __brand: 'CursorsPath' };
    /**
     * One kind of file the Archivist makes of the record and can make again, as
     * definitions/tables/archivist/derived.ml lists them. Each is JSON indented
     * by two spaces.
     */
    DerivedFile: {
      /** What a file of the kind is, in prose. */
      what: string;
      /**
       * Its whole path from the state directory, `/`-separated. What fills each
       * part in braces is in the table's `holes`.
       */
      path: string;
      /**
       * The key whose shard is in the path: a resource's id, or a storage-uri
       * entry's `uri`. Absent where the path has no shard.
       */
      shardedBy?: DerivedFileShardedBy;
      /** The schema its value is. */
      schema: unknown;
    };
    /**
     * A media type whose text is derived: not its bytes decoded, but read from
     * them and added to the resource as an anchored text. Each type whose
     * `textSource` in definitions/tables/media_types/registry.ml is `derived`,
     * and no other.
     */
    DerivedTextMediaType: 'application/pdf';
    DirEntry: {
      type: 'dir';
      /** Entry name (basename) */
      name: string;
      /** Path relative to project root */
      path: string;
      /** Last modified time (ISO 8601) */
      mtime: string;
    };
    /**
     * One entry in a directory listing: a file, which may carry the resource it
     * was ingested as, or a subdirectory. Tell them apart by `type`, which is
     * required on both and single-valued.
     */
    DirectoryEntry:
      components['schemas']['FileEntry'] | components['schemas']['DirEntry'];
    /**
     * One knowledge base the Xynolog launcher manages on this machine: the
     * address it is reached at, and which it is. Endpoints and identity only —
     * never credentials; login remains the consumer's per-KB business.
     */
    DiscoveredKB: {
      /**
       * Hostname the KB is reachable on from this machine (always "localhost" —
       * local stacks bind locally and codespace KBs arrive through a local port
       * forward)
       */
      host: string;
      /**
       * Local TCP port of the KB's API (the gateway port for a local stack; the
       * allocated forward port for a codespace stack)
       */
      port: number;
      /**
       * Where the stack actually runs. "local": containers on this machine.
       * "codespace": a GitHub-hosted VM whose KB is port-forwarded here.
       */
      placement: components['schemas']['KbPlacement'];
      /**
       * owner/name GitHub slug — present for codespace placements, where the
       * repo is the stack's identity
       */
      repo?: string;
      /**
       * The KB's did:web identifier, from its committed project file —
       * "did:web:" + its site.domain, verbatim. REQUIRED: a KB that declares no
       * domain has no identity to publish, and the launcher refuses to start it
       * rather than inventing or defaulting one. NOT unique on a machine: a did
       * names the knowledge base, not a running copy of it, so a local clone
       * and a codespace of the same repo legitimately share one and both are
       * listed. host:port is the unique field (at most one entry per address),
       * so consumers look up by ADDRESS and use the did to VERIFY that the copy
       * they reached is the KB they meant — an address alone cannot say which
       * KB is which, and an identity alone cannot say which copy.
       */
      did: components['schemas']['KbDid'];
      /**
       * Human-readable site name from the KB's project file (site.siteName),
       * for display
       */
      siteName?: string;
      /**
       * The agent that owns this entry's lifecycle (the launcher writes
       * "xynolog-launcher").
       */
      managedBy: string;
    };
    /**
     * Everything the dispatcher reads at boot: nothing in it is defaulted by
     * the dispatcher. The launcher writes it for the dispatcher it starts, from
     * the knowledge base's stack documents, and the dispatcher reads it from
     * the path its `--config` flag names (its image passes
     * `/etc/xynolog/dispatcher.json`). Started without `--config`, or with a
     * path that names no file, the dispatcher refuses to start and says which.
     * Secrets are never values here: a field that needs one names the
     * environment variable holding it. The dispatcher's other inputs are the
     * environment variables definitions/tables/service_environment/variables.ml
     * lists for it, and the ones this document names. A document that is not
     * this schema's is refused at boot, by its first fault
     * (definitions/tables/service_environment/boot_refusals.ml's `invalid`).
     */
    DispatcherConfig: {
      kb: components['schemas']['KbIdentity'];
      /**
       * The URL the dispatcher reaches the gateway at: its only route to the
       * bus.
       */
      gatewayUrl: string;
      /** The issuer the dispatcher's service account signs in at. */
      identity: components['schemas']['ServiceIdentity'];
      /**
       * The JetStream broker holding the job queue, whose layout is
       * definitions/tables/jobs/storage.ml.
       */
      queue: DispatcherConfigQueue;
      /** The port the dispatcher answers `/health` on. */
      port: number;
      /**
       * The queue's clocks, in milliseconds. None of them is on how long a job
       * is held. The launcher writes the values a deployment runs with; a test
       * harness shrinks them.
       */
      timing: DispatcherConfigTiming;
      logLevel: components['schemas']['LogLevel'];
      logFormat: components['schemas']['LogFormat'];
    };
    /**
     * The dispatcher's liveness answer. It answers only once its queue has
     * connected and its bus pumps are attached, so a 200 means it can take
     * work.
     */
    DispatcherHealth: {
      status: 'ok';
      /** The queue it holds. */
      queue: 'jetstream';
    };
    /**
     * The embedding provider a service asks for vectors, and what that kind of
     * provider needs to be asked: one of the providers `xynolog-vectors` has,
     * told apart by `type`. Two services that share an index name the same
     * provider and the same model: a vector is compared only with vectors of
     * the model that made it. A secret is never a value here: a provider's key
     * is named by the environment variable that holds it.
     */
    EmbeddingConfig:
      | components['schemas']['OllamaEmbeddingConfig']
      | components['schemas']['VoyageEmbeddingConfig'];
    /**
     * An engine: an inference provider and a model, which software does a job
     * or an actor's step with. An engine is not a principal: the principal that
     * used one names it on each write it produced with it (`instrument`). A
     * person who does a job uses none.
     */
    Engine: {
      provider: components['schemas']['InferenceProvider'];
      /**
       * The model identifier, as the provider names it: at most 256 code
       * points.
       */
      model: string;
    };
    /**
     * One of the knowledge base's engines: a provider and a model its Inference
     * document names. An engine is not a principal: whoever takes a job does
     * it, under their own account, and names on each write the engine they
     * used, if any. Who takes which jobs, and with what engine, the dispatcher
     * says (`job:workers-requested`).
     */
    EngineEntry: {
      engine: components['schemas']['Engine'];
    };
    /** The discovered limits of one engine. */
    EngineLimits: {
      engine: components['schemas']['Engine'];
      limits: components['schemas']['InferenceLimits'];
    };
    /**
     * Wire format for persisted events delivered over the bus SSE stream (GET
     * /bus/subscribe). Extends StoredEventResponse with optional enrichment
     * fields the EventStore populates from the materialized view at publish
     * time (persistence → view → enrich → notification). Subscribers read the
     * enrichment fields directly to update local caches without an additional
     * fetch.
     */
    EnrichedResourceEvent: components['schemas']['StoredEventResponse'] &
      EnrichedResourceEventValue;
    /**
     * Payload for mark:entity-tag-added and mark:entity-tag-removed domain
     * events
     */
    EntityTagChangedPayload: {
      entityType: string;
    };
    /**
     * Payload for frame:entity-type-added domain event, in the vocabulary's
     * stream: no resourceId, and its fan-out is global to the KB.
     */
    EntityTypeAddedPayload: {
      entityType: string;
    };
    /**
     * The knowledge base's entity-type vocabulary: `entityTypes` of
     * definitions/tables/archivist/derived.ml, the sum of the
     * `frame:entity-type-added` events. Written as JSON indented by two spaces.
     */
    EntityTypesProjection: {
      /** Every entity type added, each once, sorted. */
      entityTypes: string[];
    };
    /**
     * `e-<publishId>` — the id of any other frame, given once when the frame is
     * published: the same on every connection that carries it, through every
     * replica, so a copy arriving on two connections (a reconnect overlap)
     * dedups. Never a resumption watermark.
     */
    EphemeralEventId: string & { readonly __brand: 'EphemeralEventId' };
    /**
     * The data of a control error: the launcher's code for the failure, one of
     * definitions/tables/errors/codes.ml's control group, and what a client can
     * act on. A request's failure is never only a message.
     */
    ErrorData: {
      /**
       * Why the request failed: a code of the control group of
       * definitions/tables/errors/codes.ml.
       */
      code: ControlErrorCode;
      /**
       * Whether the same request can succeed sent again unchanged, once
       * something outside it changes: a start finishes, a runtime is installed,
       * a stack comes up.
       */
      retryable: boolean;
      /** For params the contract refuses: each fault, where it is. */
      fields?: components['schemas']['FieldFault'][];
      /**
       * For control.target-required and control.target-ambiguous: each target
       * the request could have meant, to send again with one.
       */
      choices?: components['schemas']['Target'][];
      /**
       * For control.unsupported-api-version: each version this launcher speaks.
       */
      supported?: string[];
      /**
       * For control.cancelled, and always there: whether the operation had
       * begun, so that it, or what it started, may still be running. false: it
       * never ran, and never will.
       */
      mayStillRun?: boolean;
    };
    /**
     * The body of every error the gateway answers, whatever the status and
     * whatever the route — including a path it does not serve.
     */
    ErrorResponse: {
      /** What went wrong, in a sentence. */
      error: string;
      /** A machine-readable class, when the route defines one. */
      code?: string;
      /** What the caller can do about it, when there is something to say. */
      hint?: string;
      details?: unknown;
    };
    /**
     * definitions/tables/errors/codes.ml: the error codes a Xynolog client
     * reports, in one vocabulary for each kind of failure.
     */
    ErrorsCodes: {
      /** The rule the table states, in prose. */
      $comment: string;
      /** Why a bus request did not resolve. */
      busRequest: ErrorsCodesBusRequest;
      /** The transport-neutral failure vocabulary. */
      transport: ErrorsCodesTransport;
      /**
       * A vocabulary that states nothing of its codes but each one's docs:
       * here, why a job its client follows ended without a result.
       */
      job: ErrorsCodesJob;
      /**
       * A vocabulary that states nothing of its codes but each one's docs:
       * here, why a job its client follows ended without a result.
       */
      session: ErrorsCodesJob;
      /**
       * A vocabulary that states nothing of its codes but each one's docs:
       * here, why a job its client follows ended without a result.
       */
      signIn: ErrorsCodesJob;
      /**
       * A vocabulary that states nothing of its codes but each one's docs:
       * here, why a job its client follows ended without a result.
       */
      kbIdentity: ErrorsCodesJob;
      /**
       * A vocabulary that states nothing of its codes but each one's docs:
       * here, why a job its client follows ended without a result.
       */
      spanRefusal: ErrorsCodesJob;
      /**
       * Why a request of the launcher's control API failed: each code, the
       * JSON-RPC code an answer carries it under, and whether a request that
       * fails with it is retryable.
       */
      control: ErrorsCodesControl;
    };
    /**
     * Metadata added at persistence time. Part of every StoredEvent. Integrity
     * is provided by git at the commit level (when gitSync is enabled), not by
     * in-event metadata fields.
     */
    EventMetadata: {
      /** Monotonic position in the event log (ordering authority) */
      sequenceNumber: number;
    };
    /**
     * A successful extraction: the anchored text plus its provenance. The
     * 'extracted' member of ExtractionOutcome.
     */
    ExtractedText: components['schemas']['AnchoredText'] & ExtractedTextValue;
    /**
     * A named decline: extraction ran and yielded nothing, by class. A
     * first-class, cacheable outcome — 'we ran and there was nothing' costs a
     * full recognition pass to discover.
     */
    ExtractionDeclined: {
      /**
       * Discriminant — both ExtractionOutcome members carry `kind`,
       * single-valued: the category here, the detail in `declined`.
       */
      kind: 'declined';
      /** Why extraction yielded nothing, by class. */
      declined: components['schemas']['ExtractionDeclinedReason'];
    };
    /** Why extraction yielded nothing, by class. */
    ExtractionDeclinedReason:
      | 'no-text-layer'
      | 'encrypted'
      | 'corrupt'
      | 'too-large'
      | 'language-not-taken';
    /**
     * How a text was read: a PDF's text layer (`pdf-text-layer`), a grid
     * written as rows (`table`), a filled form's values (`form`), pixels by OCR
     * (`ocr`), or by somebody who wrote it out or corrected it, a person or a
     * model (`transcribed`).
     */
    ExtractionMethod:
      'pdf-text-layer' | 'table' | 'form' | 'ocr' | 'transcribed';
    /**
     * The full outcome of text extraction for one representation. Discriminated
     * on `kind`: 'extracted' — the anchored text with its provenance;
     * 'declined' — a named decline. ocrConfidence is extraction quality for
     * operators, deliberately not anchor confidence.
     */
    ExtractionOutcome:
      | components['schemas']['ExtractedText']
      | components['schemas']['ExtractionDeclined'];
    /** A `job:failed` to append. */
    FailedJobAppend: {
      type: 'job:failed';
      payload: components['schemas']['JobFailedPayload'];
    };
    /**
     * Its holder says that they could not do a job. The dispatcher decides
     * whether it is tried again.
     */
    FailedJobSettleCommand: {
      /**
       * The emitter's verified DID, injected by the gateway. Clients do not set
       * this.
       */
      _userId?: components['schemas']['UserId'];
      /**
       * What the emitter does this with, each thing by its name, when they say:
       * a model, an application, a pen. The knowledge base records it on each
       * event this command appends, beside the emitter's DID, as their own
       * word. Unlike `_userId`, which the gateway sets, nothing checks it.
       */
      instrument?: components['schemas']['Instrument'][];
      jobId: components['schemas']['JobId'];
      /** The sender's attempt, which this ends. */
      attempt: components['schemas']['JobAttempt'];
      outcome: 'failed';
      error: components['schemas']['JobError'];
      failureClass?: components['schemas']['FailureClass'];
      /**
       * The units whose annotations are all recorded. A later attempt skips
       * them. The queue adds them to those it has.
       */
      completedUnits?: string[];
      /**
       * The furthest each unit begun got, keyed by unit, with what it had
       * counted there. A unit named in `completedUnits` is stated here too, by
       * the cursor it ended at. A cursor never says a unit is finished; only
       * `completedUnits` does. The queue keeps the furthest of each unit, so
       * one that is said late moves none backward.
       */
      unitCursors?: { [key: string]: components['schemas']['UnitCursor'] };
    };
    /**
     * The class of a job's failure, stated by its holder, where the failure is
     * still typed: at the gateway it is already text, and classing a failure by
     * its text is what this exists to avoid. Each value is a claim.
     * 'transient': nothing about the request was judged (the worker's own bound
     * ran out, the provider said not now), so another attempt may succeed.
     * 'deterministic': the same request cannot succeed on a second attempt.
     * 'withheld': the model's provider had the request and withheld its answer,
     * by a refusal or a content filter, and the same request is withheld again;
     * nothing broke. A 'deterministic' or a 'withheld' failure is not retried,
     * whatever retry budget is left. ABSENT means the failure was not
     * classified, which is not the claim 'transient' makes; it is retried as a
     * transient one is. Only a failure known to be deterministic or withheld is
     * called so: calling a transient failure either one halves reliability,
     * where the reverse costs one wasted attempt.
     */
    FailureClass: 'transient' | 'deterministic' | 'withheld';
    /** One fault in a request's params, named where it is. */
    FieldFault: {
      /**
       * Where in the params the fault is, as a JSON pointer (RFC 6901); empty
       * for the params as a whole.
       */
      field: string;
      /** What is wrong there. */
      message: string;
    };
    FileEntry: {
      type: 'file';
      /** Entry name (basename) */
      name: string;
      /** Path relative to project root */
      path: string;
      /** File size in bytes */
      size: number;
      /** Last modified time (ISO 8601) */
      mtime: string;
      /** True if this file is a tracked resource in the Knowledge Base */
      tracked: boolean;
      /** Resource ID (only when tracked is true) */
      resourceId?: components['schemas']['ResourceId'];
      /** Entity types assigned to this resource (only when tracked is true) */
      entityTypes?: string[];
      /** Number of annotations on this resource (only when tracked is true) */
      annotationCount?: number;
      /**
       * DID of the resource's creator — the first of its derived
       * `wasAttributedTo`, the requester as the knowledge base recorded it
       * (only when tracked is true)
       */
      creator?: string;
    };
    /**
     * How far a follower of the record has followed it, as every follower says
     * it at its health port (WEAVER.md § Health, SMELTER.md § Health).
     */
    FollowerFollowing: {
      /**
       * The latest sweep's phase: `pending` before its stream first opens,
       * `running`, `done`, or `due` where the record could not be listed and
       * the sweep is tried again.
       */
      sweep: FollowerFollowingSweep;
      /**
       * How many resources' logs a failed taking has stopped until the next
       * sweep.
       */
      stopped: number;
      /** How many events it refused as recorded since it started. */
      refused: number;
      /** How many times its stream has dropped since it started. */
      streamDrops: number;
    };
    /**
     * W3C Web Annotation FragmentSelector: a part of a PDF, named by RFC 3778's
     * parameters `page` and `viewrect`, or of audio or video, named by a Media
     * Fragments fragment. A `viewrect` here is measured from the page's bottom
     * left corner, and not from the top left as in the RFC
     * (contract/W3C-SELECTORS.md). The resource's media type says which of the
     * two its value is read as, whether or not `conformsTo` does.
     */
    FragmentSelector: {
      type: 'FragmentSelector';
      /**
       * The fragment, without its '#' (e.g., 'page=1&viewrect=100,200,50,30' of
       * a PDF, 't=12.5,17' of audio or video)
       */
      value: string;
      /** URI identifying the fragment syntax specification */
      conformsTo?: string;
    };
    /**
     * Bus command to add a new entity type to the KB's vocabulary. Carried on
     * the `frame:add-entity-type` channel — Frame is the schema-layer flow that
     * owns vocabulary writes.
     */
    FrameAddEntityTypeCommand: {
      tag: string;
      /**
       * Authenticated user's DID, injected by the /bus/emit gateway. Clients do
       * not set this.
       */
      _userId?: components['schemas']['UserId'];
      /**
       * What the emitter does this with, each thing by its name, when they say:
       * a model, an application, a pen. The knowledge base records it on each
       * event this command appends, beside the emitter's DID, as their own
       * word. Unlike `_userId`, which the gateway sets, nothing checks it.
       */
      instrument?: components['schemas']['Instrument'][];
    };
    /**
     * Success reply to a command that adds to the KB's vocabulary, matched to
     * the originating command by correlationId.
     */
    FrameAddOk: {
      response: components['schemas']['FrameAddOkResponse'];
    };
    /** What the command did to the KB's vocabulary. */
    FrameAddOkResponse: {
      /**
       * Whether the vocabulary changed. False when it had the entity type, or
       * an equal tag schema under the same id: nothing was recorded, and no
       * event follows.
       */
      changed: boolean;
    };
    /**
     * Bus command to register a tag schema with the KB's runtime registry.
     * Carried on the `frame:add-tag-schema` channel — Frame is the schema-layer
     * flow that owns vocabulary writes. Most-recent registration of a given
     * `schema.id` wins; the projection reflects the latest content. Identical
     * re-registrations are silent; differing content overwrites and logs a
     * warning.
     */
    FrameAddTagSchemaCommand: {
      schema: components['schemas']['TagSchema'];
      /**
       * Authenticated user's DID, injected by the /bus/emit gateway. Clients do
       * not set this.
       */
      _userId?: components['schemas']['UserId'];
      /**
       * What the emitter does this with, each thing by its name, when they say:
       * a model, an application, a pen. The knowledge base records it on each
       * event this command appends, beside the emitter's DID, as their own
       * word. Unlike `_userId`, which the gateway sets, nothing checks it.
       */
      instrument?: components['schemas']['Instrument'][];
    };
    /**
     * Everything the gateway reads at boot: nothing in it is defaulted by the
     * gateway. The launcher writes it for the gateway it starts — from the
     * knowledge base's committed identity and its stack documents — and a
     * gateway started any other way is given the same document at the path its
     * `--config` flag names (the image passes `/etc/xynolog/gateway.json`).
     * Started without `--config`, or with a path that names no file, the
     * gateway refuses to start and says which. Secrets are never values here: a
     * field that needs one names the environment variable holding it. The
     * gateway's other inputs are the environment variables
     * definitions/tables/service_environment/variables.ml lists for it, and the
     * ones this document names. A document that is not this schema's is refused
     * at boot, by its first fault
     * (definitions/tables/service_environment/boot_refusals.ml's `invalid`).
     */
    GatewayConfig: {
      kb: components['schemas']['KbIdentity'];
      /**
       * The port the gateway listens on, on every address the host has: IPv4
       * and IPv6.
       */
      port: number;
      /**
       * The URL clients reach this gateway at: the `servers` entry of the
       * OpenAPI document it serves.
       */
      publicUrl: string;
      /** The issuer this knowledge base trusts. */
      identity: GatewayConfigIdentity;
      /** Where the Archivist listens. */
      archivist: components['schemas']['ServiceAddress'];
      /**
       * The signal plane: `in-process`, one gateway on its own fabric; or
       * `nats`, the fabric every replica on one broker shares, which requires
       * `servers` and a broker with JetStream.
       */
      signal: GatewayConfigSignal;
      logLevel: components['schemas']['LogLevel'];
      logFormat: components['schemas']['LogFormat'];
      /**
       * What this gateway process can hold, from the memory its deployment
       * gives it. `queuedBytes`: the bytes queued for all its streams together;
       * at it, a new stream is refused with 503 (`AtCapacity`, code `capacity`)
       * until the queues drain — each stream's own bound is
       * `x-xynolog-limits.pendingWriteBytes`. `connections`: the connections it
       * holds open at once; one past it is closed unanswered. The launcher
       * derives both from the memory it gives the gateway's container.
       */
      capacity: GatewayConfigCapacity;
    };
    /**
     * Completion payload emitted on the gather:annotation-complete bus channel
     * when annotation context gathering finishes.
     */
    GatherAnnotationComplete: {
      /** Branded AnnotationId of the annotation whose context was gathered */
      annotationId: components['schemas']['AnnotationId'];
      /**
       * The gathered annotation context (unified GatheredContext,
       * focus.kind:'annotation')
       */
      response: components['schemas']['GatheredContext'];
    };
    /**
     * Optional configuration for an annotation-focus gather, which windows text
     * around a mark. Distinct from the resource-focus options (depth /
     * maxResources / includeContent / includeSummary), which traverse the
     * resource graph.
     */
    GatherAnnotationOptions: {
      /** Whether to include source context in the gathered result */
      includeSourceContext?: boolean;
      /** Whether to include target context in the gathered result */
      includeTargetContext?: boolean;
      /**
       * How much of the text on each side of the annotation to include, counted
       * in Unicode code points
       */
      contextWindow?: number;
    };
    /**
     * Request payload sent on the gather:requested bus channel to gather
     * context for an annotation.
     */
    GatherAnnotationRequest: {
      /** Branded AnnotationId of the annotation to gather context for */
      annotationId: components['schemas']['AnnotationId'];
      /** Branded ResourceId of the resource the annotation belongs to */
      resourceId: components['schemas']['ResourceId'];
      options?: components['schemas']['GatherAnnotationOptions'];
    };
    /**
     * The payload of `gather:failed`: a CommandError that names the annotation
     * whose context could not be gathered.
     */
    GatherFailed: components['schemas']['CommandError'] & GatherFailedValue;
    /**
     * Request for a page of the annotations elsewhere, and the conversations,
     * that refer to a resource. The Librarian answers from the graph.
     */
    GatherReferencedByRequest: {
      resourceId: components['schemas']['ResourceId'];
      /**
       * The one motivation the annotations answered have. A conversation has
       * none, so where one is stated annotations alone are answered. Where none
       * is, every annotation and every conversation that refers to the resource
       * is.
       */
      motivation?: components['schemas']['Motivation'];
      /**
       * How many of what refers to the resource are passed over before the page
       * begins.
       */
      offset?: number;
      /** The most entries a page has. */
      limit?: number;
    };
    /** A page of the annotations elsewhere that refer to a resource */
    GatherReferencedByResult: {
      response: components['schemas']['GetReferencedByResponse'];
    };
    /**
     * Completion payload emitted on the gather:resource-complete bus channel
     * when resource context gathering finishes.
     */
    GatherResourceComplete: {
      /** Branded ResourceId of the resource whose context was gathered */
      resourceId: components['schemas']['ResourceId'];
      /**
       * The gathered resource context (unified GatheredContext,
       * focus.kind:'resource')
       */
      response: components['schemas']['GatheredContext'];
    };
    /**
     * The payload of `gather:resource-failed`: a CommandError that names the
     * resource whose context could not be gathered.
     */
    GatherResourceFailed: components['schemas']['CommandError'] &
      GatherResourceFailedValue;
    /**
     * Request payload sent on the gather:resource-requested bus channel to
     * gather context for a resource.
     */
    GatherResourceRequest: {
      /** Branded ResourceId of the resource to gather context for */
      resourceId: components['schemas']['ResourceId'];
      options: components['schemas']['GatherResourceRequestOptions'];
    };
    /** Gathering configuration */
    GatherResourceRequestOptions: {
      /**
       * How many links out from the resource the knowledge graph reaches,
       * nearest first: 1 is what the resource links to and what cites it, and
       * each further link out adds what those link to and what cites them
       */
      depth: number;
      /**
       * The most resources the context takes, the resource it is gathered
       * around among them, and the most passages like it
       */
      maxResources: number;
      /** Whether to include resource content in the gathered result */
      includeContent: boolean;
      /** Whether to include resource summaries in the gathered result */
      includeSummary: boolean;
      /**
       * Entity types to exclude from the semantic recall built into this
       * context (caller-supplied; e.g. a chat consumer passes ['Question'] so
       * prior questions never ground answer generation). Optional; default
       * none.
       */
      excludeEntityTypes?: string[];
    };
    /** Request to generate an AI summary of an annotation */
    GatherSummaryRequest: {
      annotationId: components['schemas']['AnnotationId'];
      resourceId: components['schemas']['ResourceId'];
    };
    /**
     * Context gathered for a gather.* call — consumed by yield.* (generation)
     * and the matcher. A shared base (graph, semanticContext, metadata,
     * inferredRelationshipSummary) plus a discriminated `focus` that names the
     * anchor: an annotation or a whole resource.
     */
    GatheredContext: {
      /** The gather anchor. Discriminated on `kind`. */
      focus: GatheredContextFocus;
      /**
       * Knowledge graph backbone — resources AND annotations as typed nodes.
       * The flattened views (connections, citedBy, siblings) are derived from
       * this.
       */
      graph: components['schemas']['KnowledgeGraph'];
      /**
       * Semantically similar passages from across the knowledge base, found via
       * vector search
       */
      semanticContext?: GatheredContextSemanticContext;
      /** Context metadata about the focal anchor and its source */
      metadata: GatheredContextMetadata;
      /**
       * LLM-generated summary of the focal anchor's relationships in the
       * knowledge graph
       */
      inferredRelationshipSummary?: string;
    };
    /**
     * The parameters of a `yield` job that yields a resource: what it is asked
     * to make (GenerationJobRequest) and the gathered context it is made from.
     * The job's resource is derived from `context.focus` by the dispatcher
     * (resource focus → focus.resource; annotation focus →
     * focus.sourceResource, with the worker binding to focus.annotation), and
     * the dispatcher refuses a parameter this schema does not name.
     */
    GenerationJobParams: components['schemas']['GenerationJobRequest'] &
      GenerationJobParamsValue;
    /**
     * What a `yield` job that yields a resource is asked to make: every
     * parameter of GenerationJobParams but its `context`, the input the
     * resource is made from. It is what everybody is told of the job.
     */
    GenerationJobRequest: {
      /**
       * What the job yields: a resource. A job that yields a resource's
       * anchored text takes other parameters.
       */
      yields: 'resource';
      /**
       * What the resource it makes is called. Not empty, and at most 1024 code
       * points.
       */
      title: string;
      /**
       * Storage URI for the generated resource's content — AUTHORITATIVE: the
       * worker writes exactly here and never derives a location from the title.
       * Not empty, and there is no fallback: the gateway refuses a `job:create`
       * whose storageUri is. No part of its path begins with a `.`, unless it
       * is `.` alone. No other file is there, and no resource holds one there,
       * by whatever name of the place, though the file be gone. The Archivist
       * refuses the content otherwise, once it is made.
       */
      storageUri: string;
      /**
       * Refining instruction, composed with `task` (task = what, prompt = how).
       */
      prompt?: string;
      /**
       * Entity-type tags to stamp on the synthesized resource. Used both as a
       * prompt bias for the generation worker and as the `entityTypes` set on
       * the resulting resource.
       */
      entityTypes?: string[];
      /**
       * Annotation/resource body locale — language the generated resource is
       * written in (typically the user's UI locale). BCP-47.
       */
      language?: string;
      /**
       * Source-resource locale — language of the resource being referenced,
       * used in the prompt so the LLM understands embedded source-context
       * snippets when source ≠ target language. BCP-47.
       */
      sourceLanguage?: string;
      /**
       * Sampling temperature for the generation, sent where the engine's
       * provider takes one (WORKER-SERVICE.md Y2). An Anthropic engine sends
       * none, whatever the job says (D20).
       */
      temperature?: number;
      /**
       * Output token budget forwarded to the model. Length never determines
       * structure.
       */
      maxTokens?: number;
      /**
       * Requested media type of the generated resource's content. Default
       * `text/markdown` at the worker, which validates it against its supported
       * output set and FAILS the job for anything it can't write — not a silent
       * fallback.
       */
      outputMediaType?: components['schemas']['SupportedMediaType'];
      /**
       * What the model is asked to produce — the prompt's framing verb. The
       * examples are the values the worker has tested framings for, the `tasks`
       * of definitions/tables/worker/generation_choices.ml; any other string is
       * used VERBATIM as the framing instruction (loud degrade: the worker
       * warns, never silently falls back). Unset ⇒ 'resource'.
       */
      task?: string;
      /**
       * How the output is internally segmented — shape for text-bearing media,
       * subordinate to `outputMediaType` (never its peer). The examples are the
       * values the worker has directives of its own for, the `structures` of
       * definitions/tables/worker/generation_choices.ml; any other string
       * becomes a freeform "organize as: …" directive (loud degrade). Unset ⇒
       * NO structure directive at all — the task framing and the model
       * determine shape.
       */
      structure?: string;
      /**
       * Ask the model to cite its sources, by the ids the gathered context
       * labels its passages with. The model wraps the words a source supports
       * as `[[<id>: <claim>]]`, the ids of several sources separated by commas;
       * a bare `[[<id>]]` is replaced by the source's name. The worker checks
       * every id against the gathered context (an id it did not show is
       * dropped, with a warning), takes every token out of the stored content,
       * and mints a W3C linking annotation on the new resource over exactly the
       * words each token cites.
       */
      cite?: boolean;
    };
    GetAnnotationHistoryResponse: {
      events: components['schemas']['AttributedEvent'][];
      total: number;
      annotationId: components['schemas']['AnnotationId'];
      resourceId: components['schemas']['ResourceId'];
    };
    GetAnnotationResponse: {
      annotation: components['schemas']['Annotation'];
      resource: components['schemas']['ResourceDescriptor'] | null;
      resolvedResource: components['schemas']['ResourceDescriptor'] | null;
    };
    GetAnnotationsResponse: {
      annotations: components['schemas']['Annotation'][];
      /** Total number of annotations */
      total: number;
      /** Motivation filter applied (if any) */
      motivation?: components['schemas']['Motivation'];
    };
    GetEntityTypesResponse: {
      entityTypes: string[];
    };
    GetEventsResponse: {
      events: components['schemas']['AttributedEvent'][];
      total: number;
      resourceId: components['schemas']['ResourceId'];
    };
    /**
     * One page of the annotations elsewhere, and the conversations, that refer
     * to a resource.
     */
    GetReferencedByResponse: {
      referencedBy: components['schemas']['IncomingReference'][];
      /**
       * How many annotations and conversations refer to the resource in all, or
       * annotations alone, of the motivation the request states, where it
       * states one, and not only on this page.
       */
      total: number;
      /**
       * How many of what refers to the resource were passed over before this
       * page, as the request stated.
       */
      offset: number;
      /** The limit the page was made with. */
      limit: number;
    };
    GetResourceByTokenResponse: {
      sourceResource: components['schemas']['ResourceDescriptor'];
      /** ISO 8601 timestamp when token expires */
      expiresAt: string;
    };
    /**
     * A resource's description, in JSON-LD: its descriptor, which lists its
     * representations, and all its annotations.
     */
    GetResourceResponse: {
      resource: components['schemas']['ResourceDescriptor'];
      /**
       * All annotations for the resource (highlights, references, assessments,
       * etc.)
       */
      annotations: components['schemas']['Annotation'][];
    };
    GetTagSchemasResponse: {
      tagSchemas: components['schemas']['TagSchema'][];
    };
    /**
     * Which text a model is given beside a conversation: its `instructions`, or
     * its `tool-definitions`. Each is what the text's resource was made as.
     */
    GivenTextKind: 'instructions' | 'tool-definitions';
    /**
     * The multipart upload of a text a model is given beside a conversation:
     * its instructions, or the definitions of its tools. A client sends it to
     * the gateway's `POST /given-texts`, which forwards it untouched to the
     * Archivist's route of the same path. The same text is one resource,
     * whoever sends it and for whichever conversation, so an upload says
     * nothing else of it.
     */
    GivenTextUpload: {
      madeAs: components['schemas']['GivenTextKind'];
      /**
       * The text, in UTF-8. Tool definitions are JSON, spelled in any way: the
       * knowledge base keeps them as canonical JSON, so that the same tools are
       * the same text.
       */
      file: components['schemas']['Binary'];
    };
    /**
     * An annotation's graph presence. The node IS the annotation as the graph
     * holds it, so the W3C object is required: its target's selectors are
     * there, which is what lets a client place context annotations without a
     * second fetch, and a link in its body is without the passage it names,
     * which `browse:annotation-requested` gives. Citations ride here too: an
     * inbound reference is its linking annotation, anchored by an
     * `annotation-of` edge to the resource it lives on and a `cites` edge to
     * the focal resource.
     */
    GraphAnnotationNode: {
      /** The AnnotationId — the same value as annotation.id */
      id: components['schemas']['AnnotationId'];
      type: 'annotation';
      /** The annotation's motivation, as a display label */
      label: string;
      /** Entity types carried by the annotation */
      entityTypes?: string[];
      annotation: components['schemas']['Annotation'];
      metadata?: { [key: string]: unknown };
    };
    /**
     * A resource an annotation on which cites a knowledge graph's main
     * resource.
     */
    GraphCiter: {
      resourceId: components['schemas']['ResourceId'];
      /** Its node's label, or its id where the graph has no node for it. */
      resourceName: string;
    };
    /**
     * The graph database a service writes or reads, and what that kind of
     * database needs to be reached: one of the kinds `xynolog-graph` has a
     * store for, told apart by `type`. A secret is never a value here: a
     * database's password is named by the environment variable that holds it.
     */
    GraphConfig:
      | components['schemas']['Neo4jGraphConfig']
      | components['schemas']['JanusGraphConfig']
      | components['schemas']['MemoryGraphConfig'];
    /**
     * An edge out of a knowledge graph's main resource that is no citation, and
     * the node at its other end.
     */
    GraphConnection: {
      resourceId: components['schemas']['ResourceId'];
      /**
       * The name of the edge's target: its node's label, or its id where the
       * graph has no node for it.
       */
      resourceName: string;
      /**
       * The entity types of the target's node, none where it has no node or its
       * node states none.
       */
      entityTypes: string[];
      /** The edge's flag, false where it states none. */
      bidirectional: boolean;
    };
    /** A resource's presence in the gathered knowledge graph. */
    GraphResourceNode: {
      /** The resource's ResourceId */
      id: components['schemas']['ResourceId'];
      type: 'resource';
      /**
       * The resource's display name — its raw id when the resource's view was
       * missing at build time
       */
      label: string;
      /** Entity types on the resource */
      entityTypes?: string[];
      metadata?: { [key: string]: unknown };
    };
    /**
     * Liveness: the process is up and serving. It asks nothing of the Archivist
     * or the broker — a gateway that cannot reach them refuses to start, so one
     * that answers here got past both at boot.
     */
    HealthResponse: {
      status: string;
      message: string;
      version: string;
      timestamp: string;
    };
    /**
     * What a highlighting job takes: passages of the resource worth a reader's
     * attention are marked, with no text of the job's own.
     */
    HighlightingJobParams: {
      motivation: 'highlighting';
      /** What to look for, in the caller's words. Added to the prompt. */
      instructions?: string;
      /** How many annotations to aim for per 2000 words of the resource. */
      density?: number;
      /** The language of the resource being read. BCP 47. */
      sourceLanguage?: string;
    };
    /** Where somebody else's daemon listens. */
    HostPort: {
      /** A host name or address the stack's containers can reach. */
      host: string;
      /** The port it listens on. */
      port: number;
    };
    /**
     * A knowledge base reached through its gateway, over HTTP. The gateway's
     * origin is the protocol, the host in lowercase and the port; a host that
     * is not a host's name is refused before it is put into a URL
     * (definitions/tables/session/gateway_url_cases.ml).
     */
    HttpEndpoint: {
      /** Discriminant: the endpoint is a gateway reached over HTTP. */
      kind: 'http';
      /** The gateway's host, as a person or the launcher gave it. */
      host: string;
      /** The gateway's port. */
      port: number;
      /** What the gateway is reached over. */
      protocol: HttpEndpointProtocol;
    };
    /**
     * An HTTP response's status code, as the tables state one. No API states
     * it, so it is no component.
     */
    HttpStatus: number & { readonly __brand: 'HttpStatus' };
    /**
     * definitions/tables/identifiers/kinds.ml: the kinds of id the protocol
     * names, the properties that carry each, and the properties named like an
     * id that carry something else.
     */
    IdentifiersKinds: {
      /** The rule the table states, in prose. */
      $comment: string;
      kinds: IdentifiersKindsKindsItem[];
      others: IdentifiersKindsOthersItem[];
    };
    /**
     * An account in a knowledge base's launcher-managed identity realm.
     * Passwords and tokens are never included.
     */
    IdentityUser: {
      /** The account's sign-in name, normally its email address. */
      email: string;
      /** The identity the account acts under in Xynolog. */
      identity: string;
      /**
       * Whether the identity provider currently allows this account to sign in.
       */
      enabled: boolean;
    };
    /**
     * Create one account in the launcher-managed Keycloak realm for a specific
     * local knowledge base.
     */
    IdentityUseraddParams: {
      apiVersion: components['schemas']['ApiVersion'];
      target: components['schemas']['LocalTarget'];
      /** The email address that will sign in to this knowledge base. */
      email: string;
      /**
       * The user's password. Secret: carried only in this local control
       * request, never in progress, diagnostics, or persistent state.
       */
      password?: string;
      /**
       * Generate a random password in the launcher and return it once in the
       * result.
       */
      generatePassword: boolean;
    };
    /**
     * The created account's sign-in identity. A generated password is present
     * only in this one answer and is not stored by the launcher.
     */
    IdentityUseraddResult: {
      /** The account's email address. */
      email: string;
      /** The identity the account acts under in Xynolog. */
      identity: string;
      /** Whether a new account was created. */
      created: boolean;
      /**
       * The generated password, returned once so the operator can share it with
       * the user. Absent when the operator supplied the password.
       */
      generatedPassword?: string;
    };
    /**
     * List accounts in one local knowledge base's launcher-managed Keycloak
     * realm.
     */
    IdentityUsersListParams: {
      apiVersion: components['schemas']['ApiVersion'];
      target: components['schemas']['LocalTarget'];
    };
    /**
     * Accounts in the selected knowledge base's launcher-managed identity
     * realm.
     */
    IdentityUsersListResult: {
      /** Accounts, sorted by sign-in name. */
      users: components['schemas']['IdentityUser'][];
    };
    /**
     * The account of a worker somebody else runs, in a knowledge base's
     * launcher-managed identity realm. Its key is never included.
     */
    IdentityWorker: {
      name: components['schemas']['WorkerName'];
      /** The identity the account acts under in Xynolog. */
      identity: string;
      /**
       * Whether the identity provider currently allows this account to sign in.
       */
      enabled: boolean;
    };
    /**
     * Let a worker somebody else runs in to one local knowledge base's
     * launcher-managed Keycloak realm, by the public half of its key.
     */
    IdentityWorkersGrantParams: {
      /** The version of the control API the request is written to. */
      apiVersion: components['schemas']['ApiVersion'];
      target: components['schemas']['LocalTarget'];
      /**
       * What the worker is called at this knowledge base. A name this machine's
       * own worker has there is refused.
       */
      name: components['schemas']['WorkerName'];
      /**
       * The public half of the worker's key, as xynolog worker key prints it on
       * the machine that runs the worker: a JWK Set of one RSA key, or its PEM.
       * A private key is refused, and nothing is registered.
       */
      key: string;
    };
    /**
     * The account the worker was let in by, and what whoever runs it needs to
     * have it serve this knowledge base: xynolog worker kb add takes the last
     * three. None of it is secret.
     */
    IdentityWorkersGrantResult: {
      worker: components['schemas']['IdentityWorker'];
      /**
       * Whether the account is new. false: the name had one, which now holds
       * this key, and the worker is the same one in the record.
       */
      created: boolean;
      did: components['schemas']['KbDid'];
      /** The base URL the knowledge base's documents state for its gateway. */
      gateway: string;
      /** The client the worker signs in as there. */
      clientId: string;
    };
    /**
     * List the workers other people run that one local knowledge base's
     * launcher-managed Keycloak realm lets in.
     */
    IdentityWorkersListParams: {
      /** The version of the control API the request is written to. */
      apiVersion: components['schemas']['ApiVersion'];
      target: components['schemas']['LocalTarget'];
    };
    /**
     * The workers other people run that the selected knowledge base lets in.
     * This machine's own are workers.list's.
     */
    IdentityWorkersListResult: {
      /** Their accounts, sorted by name. */
      workers: components['schemas']['IdentityWorker'][];
    };
    /** Take back what identity.workers.grant gave. */
    IdentityWorkersRevokeParams: {
      /** The version of the control API the request is written to. */
      apiVersion: components['schemas']['ApiVersion'];
      target: components['schemas']['LocalTarget'];
      /** The worker, as this knowledge base calls it. */
      name: components['schemas']['WorkerName'];
    };
    /**
     * The container image a service runs, as a registry names it:
     * `ghcr.io/xynolog/xynolog-gateway:26.12.0`.
     */
    Image: string & { readonly __brand: 'Image' };
    /**
     * What refers to a resource from elsewhere: an annotation, or a
     * conversation. Tell them apart by `kind`.
     */
    IncomingReference:
      | components['schemas']['AnnotationReference']
      | components['schemas']['ConversationReference'];
    /**
     * The engines a machine uses for a knowledge base: the providers it
     * reaches, and the provider and model each job and each Librarian actor is
     * done with. A knowledge base's repository may carry several, one for each
     * provider, and a machine chooses one.
     */
    Inference: {
      apiVersion: components['schemas']['StackApiVersion'];
      kind: 'Inference';
      metadata: components['schemas']['Metadata'];
      /**
       * The providers, and the engine for each job and each Librarian actor.
       */
      spec: InferenceSpec;
    };
    /**
     * A model's ceilings as its engine has learned them: from the provider
     * itself where the provider states them (WORKER-SERVICE.md: Ollama's
     * /api/show, M2; Anthropic's Models API, M5; Google's models.get, M6; the
     * window of Together's model list, M8), and otherwise from the model
     * catalogue the service's document names (B4): all of an OpenAI model's
     * (M7), and what a Together model writes and the most input it takes.
     * contextTokens is the most input a model takes, and maxOutputTokens the
     * most it writes. Ollama has one window for both and no separate ceiling on
     * either, so it reports the window as both: maxOutputTokens ===
     * contextTokens is read as a shared window.
     */
    InferenceLimits: {
      /**
       * The most input the model takes, in tokens. Ollama: its window, which
       * what it writes shares. OpenAI and Together: the window too, where
       * nothing states that the model takes less input than that.
       */
      contextTokens: number;
      /**
       * Maximum output tokens per generation. Equal to contextTokens when the
       * provider has a single shared window.
       */
      maxOutputTokens: number;
      /**
       * Whether this engine accepts a caller-supplied sampling temperature
       * (Anthropic: false, since under version 2026-10-21 of its API, which
       * every request of an Anthropic engine names, the provider refuses a
       * temperature on every model, WORKER-SERVICE.md M5; Ollama: always true,
       * M2; Google, OpenAI and Together: what the model catalogue says, M6 to
       * M8). Consumers treat only an explicit false as 'hide temperature
       * controls' — absence means no claim.
       */
      acceptsTemperature?: boolean;
    };
    /**
     * Request for the inference limits of the engines the librarian holds a
     * client for, on gather:limits-requested and match:limits-requested.
     * Whoever runs a worker says the limits of its engine as it registers it
     * (JobWorker).
     */
    InferenceLimitsRequest: Record<string, never>;
    /**
     * The inference limits one service discovered for the engines it holds a
     * client for. An engine whose discovery is currently unavailable is absent.
     */
    InferenceLimitsResult: {
      response: InferenceLimitsResultResponse;
    };
    /**
     * The inference provider: who serves the model. `anthropic`, `google`,
     * `openai` and `together` are those companies' own APIs. `llamacpp`,
     * `ollama` and `vllm` are servers a deployment runs or reaches, each named
     * for the server's software. Which of them take a key, and what each is
     * called, is definitions/tables/inference/provider_keys.ml's to say.
     */
    InferenceProvider:
      | 'anthropic'
      | 'google'
      | 'llamacpp'
      | 'ollama'
      | 'openai'
      | 'together'
      | 'vllm';
    /**
     * One thing an act was done with: a model, a text extractor, an
     * application, a pen. It is what the one who acted says, recorded as theirs
     * and not checked. Who acted is never said here: that is the event's
     * `userId`, which the gateway verified.
     */
    Instrument: {
      /**
       * What the thing is called. A model's is the identifier its provider
       * gives it (e.g. gemma2:27b, claude-sonnet-5). At most 256 code points.
       */
      name: string;
      /**
       * Who serves the thing, where somebody does (e.g. ollama, anthropic). At
       * most 256 code points.
       */
      provider?: string;
      /** Which version of the thing it was. At most 256 code points. */
      version?: string;
      /**
       * How the thing was set (e.g. temperature, maxTokens): at most 64
       * settings, by names of the writer's choosing of at most 64 code points,
       * each a number, true or false, or a text of at most 256 code points. A
       * name a credential goes by is refused; a credential under any other name
       * is recorded as any setting is.
       */
      settings?: { [key: string]: InstrumentSettingsValue };
    };
    /**
     * The issuer the launcher runs for the knowledge bases on a machine, with a
     * realm for each, and the database it keeps their realms in. It belongs to
     * no knowledge base, so its document is kept in the launcher's state home,
     * in `stack/issuer.yaml`, not in a knowledge base's repository. A knowledge
     * base trusts it by naming `shared`; one trusting somebody else's issuer
     * names it at `external`.
     */
    Issuer: {
      apiVersion: components['schemas']['StackApiVersion'];
      kind: 'Issuer';
      metadata: components['schemas']['Metadata'];
      /**
       * The issuer, where it is published, and the database it keeps its realms
       * in.
       */
      spec: IssuerSpec;
    };
    /**
     * A graph kept in a JanusGraph server, asked in Gremlin over HTTP, so the
     * server must serve HTTP. No service has been run against one.
     */
    JanusGraphConfig: {
      type: 'janusgraph';
      /** The server's host. */
      host: string;
      /** The port its Gremlin endpoint answers HTTP on. */
      port: number;
    };
    /**
     * A job as the dispatcher holds it, and as everybody is given it: stored,
     * answered, listed and announced alike, so that one `metadata.revision` is
     * one job. Its `status` decides what else it says. What a job that yields a
     * resource is to make it from, its `context`, is never in it: it stands
     * beside the job where the queue stores it, in a JobRecord, and where
     * whoever holds it is given it (`job:take-ok`, `job:claimed`).
     */
    Job:
      | components['schemas']['JobPending']
      | components['schemas']['JobRunning']
      | components['schemas']['JobComplete']
      | components['schemas']['JobFailed']
      | components['schemas']['JobCancelled'];
    /**
     * How a job stands, which the dispatcher tells every client each time it
     * has written a change of one: asked for, taken, its progress recorded,
     * asked to stop, waiting again, or ended; when a job that waits may be
     * claimed that was passed over; and when the queue lets go of one. It says
     * what a status would. One may be said more than once, and two that carry a
     * job may arrive in either order: the one whose job has the higher
     * `metadata.revision` is the later. That the queue has let go of a job is
     * the last said of it.
     */
    JobAnnouncement: {
      /**
       * The dispatcher's service DID, injected by the /bus/emit gateway.
       * Clients do not set this.
       */
      _userId?: components['schemas']['UserId'];
      /** The job's id, its `metadata.id`. */
      jobId: components['schemas']['JobId'];
      /**
       * The job. Absent: the queue has let go of it, or never had one of this
       * id, and has it no longer.
       */
      job?: components['schemas']['Job'];
    };
    /**
     * The dispatcher has the Archivist append one event of a job to the log of
     * the job's resource, and is told how the job stands by that log. The event
     * is appended only if the log has as many of the job's events as the
     * dispatcher knew when it decided. Without an event it asks alone.
     */
    JobAppendCommand: {
      /**
       * The dispatcher's service DID, injected by the /bus/emit gateway.
       * Clients do not set this.
       */
      _userId?: components['schemas']['UserId'];
      /**
       * The job's resource, whose log has the job's events: for a job that
       * makes a resource, the one it is made from.
       */
      resourceId: components['schemas']['ResourceId'];
      jobId: components['schemas']['JobId'];
      /**
       * How many of the job's events the dispatcher knows of: those that this
       * command appends, and the making of the job's resource, which counts as
       * one.
       */
      after: number;
      event?: components['schemas']['JobAppendEvent'];
    };
    /** One event of a job, as the dispatcher has the Archivist append it. */
    JobAppendEvent:
      | components['schemas']['AssignedJobAppend']
      | components['schemas']['CancelAcceptedJobAppend']
      | components['schemas']['ReleasedJobAppend']
      | components['schemas']['CompletedJobAppend']
      | components['schemas']['FailedJobAppend']
      | components['schemas']['CancelledJobAppend'];
    /**
     * The Archivist's answer to `job:append`, matched to it by correlationId.
     */
    JobAppendOk: {
      response: components['schemas']['JobAppendOkResponse'];
    };
    /**
     * How a job stands by the log of its resource, with the command's event
     * appended if it was. Whoever asked works out from this whether it was, and
     * what they did not know.
     */
    JobAppendOkResponse: {
      /**
       * How many of the job's events the log has now, the making of the job's
       * resource counted as one.
       */
      count: number;
      /**
       * The events of the job's last attempt, in the order of the log: its
       * `job:assigned`, and what came after it. Of a job that nobody has taken,
       * the one that says it was cancelled, if it was.
       */
      events: components['schemas']['StoredEventResponse'][];
      /**
       * What was made for the job so far. Absent when nothing was made of a job
       * that makes a resource or a text.
       */
      made?: components['schemas']['JobMade'];
    };
    /**
     * Have the queue hold a job that a rule asks for. Only a service may send
     * it. The job is not the sender's: `requester` is whom it is for, and
     * `rule` says that they did not ask for it. The sender gives the job its
     * id, so an ask that is sent twice is one job: where the queue has a job of
     * that id, however it stands, nothing is changed.
     */
    JobAskCommand: {
      /**
       * The emitter's verified DID, injected by the gateway. Clients do not set
       * this.
       */
      _userId?: components['schemas']['UserId'];
      /**
       * The id the job is to have, which its sender derives from what is asked
       * for (definitions/tables/steward/id_cases.ml).
       */
      jobId: components['schemas']['JobId'];
      /**
       * The DID of whoever the job is for: the principal whose `job:create`
       * created it, or, where a `rule` asked for it, whom that rule says it is
       * for.
       */
      requester: components['schemas']['UserId'];
      /** The rule that asks for the job. */
      rule: components['schemas']['JobRule'];
      /** What is asked for. */
      job: components['schemas']['JobDescription'];
    };
    /**
     * Payload for job:assigned: somebody took the job, by its id or by a claim,
     * and holds it from here until an event says that this attempt is over. A
     * write that cites the job is taken from its holder alone, and is
     * attributed to its requester, by this event.
     */
    JobAssignedPayload: {
      jobId: components['schemas']['JobId'];
      jobType: components['schemas']['JobType'];
      /** What the job yields. On a `yield` job, and on no other. */
      yields?: components['schemas']['JobYield'];
      /**
       * The annotation the job is about: that of a `yield` job whose context is
       * focused on one. Absent for any other.
       */
      annotationId?: components['schemas']['AnnotationId'];
      /**
       * What whoever sent the request this event records did that with, each
       * thing by its name: their own word, which nothing checks. It stands here
       * because the event's own `userId` is the dispatcher's. Absent when they
       * said nothing.
       */
      instrument?: components['schemas']['Instrument'][];
      /** The attempt that begins here. */
      attempt: components['schemas']['JobAttempt'];
      /** The DID of whoever took the job. */
      holder: components['schemas']['UserId'];
      /**
       * The DID of whoever the job is for: the principal whose `job:create`
       * created it, or, where a `rule` asked for it, whom that rule says it is
       * for.
       */
      requester: components['schemas']['UserId'];
      /**
       * The rule that asked for the job. Absent where somebody asked for it.
       */
      rule?: components['schemas']['JobRule'];
      /**
       * The DID of the one principal the job was asked of by name. Absent,
       * anybody could take it.
       */
      askedOf?: components['schemas']['UserId'];
    };
    /**
     * One time that somebody took a job, counted from 1 by the dispatcher. It
     * is open from when they took it until they gave the job back or said how
     * it ended. A job that is taken again is in a new attempt, whoever takes
     * it.
     */
    JobAttempt: number & { readonly __brand: 'JobAttempt' };
    /**
     * Payload for job:cancel-accepted: somebody asked for a stop of a job that
     * is held. Its holder still holds it, and says how the attempt ended.
     * Nothing is tried again after this.
     */
    JobCancelAcceptedPayload: {
      jobId: components['schemas']['JobId'];
      jobType: components['schemas']['JobType'];
      /** What the job yields. On a `yield` job, and on no other. */
      yields?: components['schemas']['JobYield'];
      /**
       * The annotation the job is about: that of a `yield` job whose context is
       * focused on one. Absent for any other.
       */
      annotationId?: components['schemas']['AnnotationId'];
      /**
       * What whoever sent the request this event records did that with, each
       * thing by its name: their own word, which nothing checks. It stands here
       * because the event's own `userId` is the dispatcher's. Absent when they
       * said nothing.
       */
      instrument?: components['schemas']['Instrument'][];
      /** The attempt that was open. */
      attempt: components['schemas']['JobAttempt'];
      /** The DID of whoever held the job. */
      holder: components['schemas']['UserId'];
      /** The DID of whoever asked for the stop. */
      cancelRequestedBy: components['schemas']['UserId'];
    };
    /**
     * Ask for one job to be stopped, by its id. One that waits is cancelled.
     * One that is held stays with its holder, who is told of this and says how
     * it ended.
     */
    JobCancelRequest: {
      /**
       * The emitter's verified DID, injected by the gateway. Clients do not set
       * this.
       */
      _userId?: components['schemas']['UserId'];
      /**
       * What the emitter does this with, each thing by its name, when they say:
       * a model, an application, a pen. The knowledge base records it on each
       * event this command appends, beside the emitter's DID, as their own
       * word. Unlike `_userId`, which the gateway sets, nothing checks it.
       */
      instrument?: components['schemas']['Instrument'][];
      jobId: components['schemas']['JobId'];
    };
    /** The reply to a `job:cancel-requested`. */
    JobCancelResult: {
      response: components['schemas']['JobReply'];
    };
    /**
     * A job that stopped because somebody asked: before anybody took it, or
     * once its holder let go of it. Who stopped is its `holder`, and who asked
     * is in `cancelRequested`.
     */
    JobCancelled: {
      status: 'cancelled';
      metadata: components['schemas']['JobMetadata'];
      params: components['schemas']['JobParams'];
      /** Which it is. */
      attempt?: components['schemas']['JobAttempt'];
      /** The DID of whoever took the job. */
      holder?: components['schemas']['UserId'];
      /** When they took it, as an ISO 8601 timestamp. */
      startedAt?: string;
      progress?: components['schemas']['JobStoredProgress'];
      /** When it stopped, as an ISO 8601 timestamp. */
      completedAt: string;
      cancelRequested: components['schemas']['JobStopRequested'];
      /**
       * What was made for the job, by the record. Absent when a job that makes
       * a resource or a text made none.
       */
      made?: components['schemas']['JobMade'];
    };
    /**
     * Payload for job:cancelled: the job stopped, because somebody asked. Its
     * holder let go of it after that, or nobody held it and it ended at once,
     * without `attempt` and `holder`.
     */
    JobCancelledPayload: {
      jobId: components['schemas']['JobId'];
      jobType: components['schemas']['JobType'];
      /** What the job yields. On a `yield` job, and on no other. */
      yields?: components['schemas']['JobYield'];
      /**
       * The annotation the job is about: that of a `yield` job whose context is
       * focused on one. Absent for any other.
       */
      annotationId?: components['schemas']['AnnotationId'];
      /**
       * What whoever sent the request this event records did that with, each
       * thing by its name: their own word, which nothing checks. It stands here
       * because the event's own `userId` is the dispatcher's. Absent when they
       * said nothing.
       */
      instrument?: components['schemas']['Instrument'][];
      /** The attempt that is over, if one was open. */
      attempt?: components['schemas']['JobAttempt'];
      /** The DID of whoever let go of the job. */
      holder?: components['schemas']['UserId'];
      /**
       * The DID of whoever the job is for: the principal whose `job:create`
       * created it, or, where a `rule` asked for it, whom that rule says it is
       * for.
       */
      requester: components['schemas']['UserId'];
      /**
       * The rule that asked for the job. Absent where somebody asked for it.
       */
      rule?: components['schemas']['JobRule'];
      /**
       * The DID of the one principal the job was asked of by name. Absent,
       * anybody could take it.
       */
      askedOf?: components['schemas']['UserId'];
      /** The DID of whoever asked for the stop. */
      cancelRequestedBy: components['schemas']['UserId'];
      /**
       * What was made for the job by then. The Archivist fills it in from the
       * record, whatever the command said. Absent when a job that makes a
       * resource or a text made none.
       */
      made?: components['schemas']['JobMade'];
    };
    /**
     * The holder of a job says what of it is done for good, so that a later
     * attempt goes on from there. It is taken from the holder alone, for the
     * attempt that is open, and is not answered.
     */
    JobCheckpointCommand: {
      /**
       * The emitter's verified DID, injected by the gateway. Clients do not set
       * this.
       */
      _userId?: components['schemas']['UserId'];
      jobId: components['schemas']['JobId'];
      /** The sender's attempt. */
      attempt: components['schemas']['JobAttempt'];
      /**
       * The units whose annotations are all recorded. A later attempt skips
       * them. The queue adds them to those it has.
       */
      completedUnits: string[];
      /**
       * The furthest each unit begun got, keyed by unit, with what it had
       * counted there. A unit named in `completedUnits` is stated here too, by
       * the cursor it ended at. A cursor never says a unit is finished; only
       * `completedUnits` does. The queue keeps the furthest of each unit, so
       * one that is said late moves none backward.
       */
      unitCursors?: { [key: string]: components['schemas']['UnitCursor'] };
    };
    /**
     * One of the sender's workers asks for the next job it takes. What it takes
     * is in the account's registration, and a worker that is not in it is given
     * none. A worker that holds a job is given that one again.
     */
    JobClaimCommand: {
      /**
       * The emitter's verified DID, injected by the gateway. Clients do not set
       * this.
       */
      _userId?: components['schemas']['UserId'];
      /**
       * What the emitter does this with, each thing by its name, when they say:
       * a model, an application, a pen. The knowledge base records it on each
       * event this command appends, beside the emitter's DID, as their own
       * word. Unlike `_userId`, which the gateway sets, nothing checks it.
       */
      instrument?: components['schemas']['Instrument'][];
      /** The worker's id, as the account registered it. */
      worker: components['schemas']['JobWorkerId'];
    };
    /** The answer to a claim: a job, which the worker holds from now on. */
    JobClaimReply: {
      job: components['schemas']['JobRunning'];
      /**
       * What a job that yields a resource is to make it from. On such a job,
       * and on no other.
       */
      context?: components['schemas']['GatheredContext'];
    };
    /** The reply to a `job:claim` that was given a job. */
    JobClaimedResult: {
      response: components['schemas']['JobClaimReply'];
    };
    /** A job that is done, by its holder's word. */
    JobComplete: {
      status: 'complete';
      metadata: components['schemas']['JobMetadata'];
      params: components['schemas']['JobParams'];
      /** Which it is. */
      attempt: components['schemas']['JobAttempt'];
      /** The DID of whoever took the job. */
      holder: components['schemas']['UserId'];
      /** When they took it, as an ISO 8601 timestamp. */
      startedAt: string;
      progress: components['schemas']['JobStoredProgress'];
      /** When it ended, as an ISO 8601 timestamp. */
      completedAt: string;
      cancelRequested?: components['schemas']['JobStopRequested'];
      /**
       * What was made for the job, by the record. Absent when a job that makes
       * a resource or a text made none.
       */
      made?: components['schemas']['JobMade'];
      /** The holder's own account of the work. Absent when they gave none. */
      result?: components['schemas']['JobResult'];
    };
    /** Payload for job:completed: its holder said that the job is done. */
    JobCompletedPayload: {
      jobId: components['schemas']['JobId'];
      jobType: components['schemas']['JobType'];
      /** What the job yields. On a `yield` job, and on no other. */
      yields?: components['schemas']['JobYield'];
      /**
       * The annotation the job is about: that of a `yield` job whose context is
       * focused on one. Absent for any other.
       */
      annotationId?: components['schemas']['AnnotationId'];
      /**
       * What whoever sent the request this event records did that with, each
       * thing by its name: their own word, which nothing checks. It stands here
       * because the event's own `userId` is the dispatcher's. Absent when they
       * said nothing.
       */
      instrument?: components['schemas']['Instrument'][];
      /** The attempt that is over. */
      attempt: components['schemas']['JobAttempt'];
      /** The DID of whoever did the job. */
      holder: components['schemas']['UserId'];
      /**
       * What was made for the job by then. The Archivist fills it in from the
       * record, whatever the command said. Absent when a job that makes a
       * resource or a text made none.
       */
      made?: components['schemas']['JobMade'];
      /** The holder's own account of the work, when they gave one. */
      result?: components['schemas']['JobResult'];
    };
    /**
     * Ask for a job. It is for whoever sends this. Its id comes from them, the
     * job's resource and `key`, so an ask that is sent twice is one job.
     */
    JobCreateCommand: {
      /**
       * The emitter's verified DID, injected by the gateway. Clients do not set
       * this.
       */
      _userId?: components['schemas']['UserId'];
      /**
       * What tells this ask from every other of the same person for the same
       * resource. Their client makes one for each ask, and sends the same one
       * again when it has no answer.
       */
      key: string;
      /**
       * The DID of the one principal who may take the job: it was asked of them
       * by name. Absent: anybody may.
       */
      askedOf?: components['schemas']['UserId'];
      /** What is asked for. */
      job: components['schemas']['JobDescription'];
    };
    /**
     * The reply to a `job:create`, or to a `job:ask`: the job, which the queue
     * has.
     */
    JobCreatedResult: {
      response: components['schemas']['Job'];
    };
    /**
     * Result of a job that completed without doing its work because the
     * resource could not be read. Distinct from a failure: nothing went wrong,
     * there was simply no text to work with — an encrypted or damaged PDF, a
     * scan whose text could not be recognized, or a document that yielded
     * nothing. A job that was to add a resource's anchored text completes so
     * when there is none to add, and the decline is added in its place. The
     * reasons are the extraction vocabulary the Smelter reports on
     * `smelt:settled`, MINUS `no-extractor`: a media type that can never yield
     * text (a zip, an image) is a bad request rather than a decline, so a
     * worker asked to detect over one throws and the job fails. Everything here
     * is a resource-specific outcome — the same media type would have succeeded
     * on a different document.
     */
    JobDeclined: {
      /**
       * Always true. It is what tells a decline from the result of a job that
       * did its work, which never carries it.
       */
      declined: true;
      /**
       * Why the resource could not be read. A CODE, not a sentence: the client
       * owns the wording, so a browser renders it in the user's language and
       * the CLI renders English terminal copy from the same value. A prose
       * `message` composed server-side would be English everywhere.
       */
      reason: JobDeclinedReason;
      /**
       * The content this is about, on a job that was to add a resource's
       * anchored text: the checksum of the bytes the job read, or, where it
       * read none, of the display's by the record. Absent where the record has
       * none to name, since the resource has no display or its file holds bytes
       * the record does not say it has; and on any other job.
       */
      contentChecksum?: string;
    };
    /**
     * What a job is: its `jobType` and enough parameters to be well formed. A
     * `mark` job names its resource and, in its parameters, its motivation. A
     * `yield` job says what it yields, and names its context or its resource.
     */
    JobDescription:
      | components['schemas']['MarkJobDescription']
      | components['schemas']['YieldJobDescription'];
    /**
     * The engine each job is done with when software does it, keyed as a job
     * description is: by `jobType`, for `mark` by motivation, and for `yield`
     * by what is yielded.
     */
    JobEngines: {
      /** The engine for `mark` jobs of each motivation. */
      mark?: JobEnginesMark;
      /** The engine for `yield` jobs of each thing a model yields. */
      yield?: JobEnginesYield;
    };
    /**
     * What went wrong with a job, in words, for whoever asked for it. A client
     * that has more to say cuts it to this.
     */
    JobError: string & { readonly __brand: 'JobError' };
    /**
     * A job that failed and is not tried again. One that nobody took is one
     * whose resource the knowledge base does not have.
     */
    JobFailed: {
      status: 'failed';
      metadata: components['schemas']['JobMetadata'];
      params: components['schemas']['JobParams'];
      /** Which it is. */
      attempt?: components['schemas']['JobAttempt'];
      /** The DID of whoever took the job. */
      holder?: components['schemas']['UserId'];
      /** When they took it, as an ISO 8601 timestamp. */
      startedAt?: string;
      progress?: components['schemas']['JobStoredProgress'];
      /** When it failed, as an ISO 8601 timestamp. */
      completedAt: string;
      cancelRequested?: components['schemas']['JobStopRequested'];
      /**
       * What was made for the job, by the record. Absent when a job that makes
       * a resource or a text made none.
       */
      made?: components['schemas']['JobMade'];
      error: components['schemas']['JobError'];
      failureClass?: components['schemas']['FailureClass'];
    };
    /**
     * Payload for job:failed: an attempt ended without the work done, by its
     * holder's word. The judgments are kept beside the words, since nobody can
     * work them out of the words again.
     */
    JobFailedPayload: {
      jobId: components['schemas']['JobId'];
      jobType: components['schemas']['JobType'];
      /** What the job yields. On a `yield` job, and on no other. */
      yields?: components['schemas']['JobYield'];
      /**
       * The annotation the job is about: that of a `yield` job whose context is
       * focused on one. Absent for any other.
       */
      annotationId?: components['schemas']['AnnotationId'];
      /**
       * What whoever sent the request this event records did that with, each
       * thing by its name: their own word, which nothing checks. It stands here
       * because the event's own `userId` is the dispatcher's. Absent when they
       * said nothing.
       */
      instrument?: components['schemas']['Instrument'][];
      /** The attempt that is over. */
      attempt: components['schemas']['JobAttempt'];
      /** The DID of whoever held the job. */
      holder: components['schemas']['UserId'];
      /** What went wrong, in words. */
      error: string;
      failureClass?: components['schemas']['FailureClass'];
      /**
       * Whether the job waits again, as the dispatcher decided. Without it a
       * reader of the log cannot tell one job that is tried several times from
       * several that failed.
       */
      willRetry: boolean;
      /**
       * What was made for the job by then. The Archivist fills it in from the
       * record, whatever the command said. Absent when a job that makes a
       * resource or a text made none.
       */
      made?: components['schemas']['JobMade'];
    };
    /**
     * Some jobs, named by fields of the job description: a partial description,
     * at the description's own paths. A job matches when every field stated
     * here equals the job's. A `mark` filter always states its motivation.
     */
    JobFilter:
      | components['schemas']['MarkJobFilter']
      | components['schemas']['YieldJobFilter'];
    /** That a worker of an account holds a job, which it claimed. */
    JobHeld: {
      jobId: components['schemas']['JobId'];
      /**
       * The worker that claimed it. One that its program does not know is of an
       * earlier run of it.
       */
      worker: components['schemas']['JobWorkerId'];
      /** The attempt in which it holds the job. */
      attempt: components['schemas']['JobAttempt'];
    };
    /**
     * A job's id. 1 to 128 of the letters `A`–`Z` and `a`–`z`, the digits, `_`
     * and `-`. It is one segment of a URL and one name in a file system, and it
     * is held to that wherever it enters: a gateway refuses a payload that
     * carries anything else. How one is made is no part of the rule.
     */
    JobId: string & { readonly __brand: 'JobId' };
    /**
     * The last time a job was taken that is over: why the job waits again, or
     * is being done again. It was given back, or it failed and is to be tried
     * once more, and then `error` says why.
     */
    JobLastAttempt: {
      /** Which it was. */
      attempt: components['schemas']['JobAttempt'];
      /** The DID of whoever held the job in it. */
      holder: components['schemas']['UserId'];
      /** When it ended, as an ISO 8601 timestamp. */
      endedAt: string;
      /** What went wrong. Absent when the job was given back. */
      error?: components['schemas']['JobError'];
      failureClass?: components['schemas']['FailureClass'];
    };
    /**
     * Asks for one page of the jobs the queue has, oldest first: the open ones,
     * and each that ended, for as long as the queue keeps it.
     */
    JobListRequest: {
      /**
       * Only the jobs asked for of this resource, their `params.resourceId`.
       * Absent: the whole knowledge base's.
       */
      resourceId?: components['schemas']['ResourceId'];
      /**
       * Where the page begins: with the first job after this place, the `next`
       * of the page before. Absent: with the oldest job.
       */
      after?: components['schemas']['JobPosition'];
      /** The most jobs the page has. */
      limit: number;
    };
    /** One page of the jobs the queue has. */
    JobListResponse: {
      /**
       * The page: each job as `job:status-result` gives it, oldest
       * `metadata.created` first, and by id among equals.
       */
      jobs: components['schemas']['Job'][];
      /**
       * How many jobs the queue had, of the resource the request names where it
       * names one, when the page was read.
       */
      total: number;
      /** The request's. */
      limit: number;
      /**
       * Where the next page begins, for its request's `after`: the place of the
       * last job this page gives or passes over. Absent: no job comes after it.
       * A page with a `next` may have fewer jobs than its `limit`, or none.
       */
      next?: components['schemas']['JobPosition'];
    };
    /** The reply to `job:list-requested`. */
    JobListResult: {
      response: components['schemas']['JobListResponse'];
    };
    /**
     * What was made for a job, by the record and by nobody's word. It has no
     * discriminant of its own: the job beside it says what it makes, and the
     * three share no member.
     */
    JobMade:
      | components['schemas']['AnnotationsMade']
      | components['schemas']['ResourceMade']
      | components['schemas']['AnchoredTextMade'];
    /**
     * What the dispatcher records about a job beside its parameters.
     * `completedUnits` and `unitCursors` appear once a worker has checkpointed.
     * `retryCount` counts the times the queue has put the job back to pending
     * after a failure it classes as transient.
     */
    JobMetadata: {
      /**
       * The job's id: `job-` followed by 32 lowercase hex digits, which are
       * derived from what is asked for: by definitions/tables/jobs/id_cases.ml
       * where somebody asked for the job, and by
       * definitions/tables/steward/id_cases.ml where a `rule` did.
       */
      id: components['schemas']['JobId'];
      type: components['schemas']['JobType'];
      /**
       * The DID of whoever the job is for: the principal whose `job:create`
       * created it, or, where a `rule` asked for it, whom that rule says it is
       * for.
       */
      userId: components['schemas']['UserId'];
      /**
       * The rule that asked for the job. Absent where somebody asked for it.
       */
      rule?: components['schemas']['JobRule'];
      /**
       * The DID of the one principal who may take the job: it was asked of them
       * by name. Absent: anybody may.
       */
      askedOf?: components['schemas']['UserId'];
      /** When the job was created, as an ISO 8601 timestamp. */
      created: string;
      /**
       * How many times the job has been written: 1 when it is created, and one
       * more at every write after. Of two copies of a job, the one with the
       * higher revision is the later, whichever arrived last.
       */
      revision: number;
      retryCount: number;
      /**
       * How many transient failures the queue retries, which
       * definitions/tables/jobs/budgets.ml states for each kind of job.
       */
      maxRetries: number;
      /**
       * The units a worker has finished, merged across checkpoints and failures
       * as a set.
       */
      completedUnits?: string[];
      /**
       * The furthest each unit begun got, keyed by unit, with what it had
       * counted there. A finished unit keeps its cursor: where it ended, and
       * its final counts.
       */
      unitCursors?: { [key: string]: components['schemas']['UnitCursor'] };
    };
    /**
     * A job's parameters, as everybody is told them: those of its
     * JobDescription, but for the `context` a job makes a resource from, which
     * its holder alone is given; and what the dispatcher adds. It adds
     * `resourceId`, the resource the job is about: the one the description
     * names, or, for a job that yields a resource, the one its context focuses
     * on. For a `yield` job whose context focuses on an annotation it adds
     * `annotationId`, that annotation's id. For a tagging job it adds `schema`,
     * the tag schema its `schemaId` names, so that whoever holds the job needs
     * no registry. Nothing else the asker sent is changed or removed.
     */
    JobParams: {
      resourceId: components['schemas']['ResourceId'];
      /**
       * The annotation a `yield` job's context focuses on: the reference the
       * resource is generated for. Absent when the context focuses on a
       * resource, and from every job that has no context.
       */
      annotationId?: components['schemas']['AnnotationId'];
      /**
       * The tag schema a tagging job's `schemaId` names, as the knowledge base
       * registered it when the job was created. On a tagging job, and on no
       * other.
       */
      schema?: components['schemas']['TagSchema'];
    } & { [key: string]: unknown };
    /** A job that waits for somebody to take it. */
    JobPending: {
      status: 'pending';
      metadata: components['schemas']['JobMetadata'];
      params: components['schemas']['JobParams'];
      /** Absent while nobody has taken the job before. */
      lastAttempt?: components['schemas']['JobLastAttempt'];
    };
    /**
     * A place in the order jobs are listed in, just after one job: oldest
     * `metadata.created` first, and by id among equals. It stays where it is
     * whatever becomes of that job.
     */
    JobPosition: {
      /** The job's `metadata.created`. */
      created: string;
      /** The job's `metadata.id`. */
      id: components['schemas']['JobId'];
    };
    /**
     * Progress report from a running job. The required field is `percentage`;
     * `message` carries the coded phase and the rest are optional job-shape
     * fields. This is the single progress shape for every job type — annotation
     * workers and generation alike. That the work is over is no progress:
     * `job:settle` says that. A flow that iterates a user-chosen list (entity
     * types for references, categories for tags) reports its position as one
     * `current`/`processed`/`total` triple, the same shape for both, so a
     * client never needs to know which flow it is drawing.
     */
    JobProgress: {
      /** Completion percentage (0-100) */
      percentage: number;
      /**
       * What the job is doing right now, as a code plus typed params; the
       * client renders the sentence. Optional: pure percentage heartbeats carry
       * none, and consumers render nothing message-shaped when it is absent.
       */
      message?: components['schemas']['JobProgressMessage'];
      /**
       * What the run is working on right now. `kind` is a CODE the client
       * renders a localized name for; `value` is KB data (an entity type, a tag
       * category) shown verbatim. Absent on flows that iterate nothing, such as
       * generation.
       */
      current?: JobProgressCurrent;
      /**
       * Items completed so far, zero-based — the item in `current` is the one
       * after these. Paired with `total`.
       */
      processed?: number;
      /** Items this run will process in all. */
      total?: number;
      /** Entities found so far (a linking job) */
      entitiesFound?: number;
      /**
       * Cumulative mentions the count-verifier priced across the pieces
       * accepted so far — the denominator for a real progress bar (found of
       * ~expected). Approximate by nature (the count saturates on very large
       * pieces) and monotonically growing within a run. ABSENT when the
       * provider does not verify detection yield, or before any piece has been
       * priced: no claim, never zero.
       */
      entitiesExpected?: number;
      /** Annotations emitted so far (a linking job) */
      entitiesEmitted?: number;
      /**
       * Per-item results for the items already finished, for the UI's completed
       * log. Generic across flows for the same reason `current` is.
       */
      completedItems?: JobProgressCompletedItemsItem[];
    };
    /** Analyzing the content. */
    JobProgressAnalyzing: {
      code: 'analyzing';
    };
    /** Analyzing the content against the tag schema. */
    JobProgressAnalyzingTags: {
      code: 'analyzing-tags';
    };
    /** Terminal success summary. */
    JobProgressCompleteCreated: {
      code: 'complete-created';
      /** How many annotations were created */
      count: number;
      /**
       * The motivation of the job, and so of what it created. A client words it
       * in its own language.
       */
      motivation: components['schemas']['Motivation'];
    };
    /**
     * That a generation is written. Which resource it is, the job says once it
     * is complete. `truncated` is the same bit `YieldJobDone.truncated`
     * carries.
     */
    JobProgressCompleteGenerated: {
      code: 'complete-generated';
      /**
       * True when the work stopped at its length limit: the resource is cut
       * off, not complete.
       */
      truncated: boolean;
    };
    /** Writing detected annotations back to the resource. */
    JobProgressCreatingAnnotations: {
      code: 'creating-annotations';
      /** How many annotations are being created */
      count: number;
    };
    /** Writing the generated resource. */
    JobProgressCreatingResource: {
      code: 'creating-resource';
    };
    /** Writing detected tag annotations back to the resource. */
    JobProgressCreatingTagAnnotations: {
      code: 'creating-tag-annotations';
      /** How many annotations are being created */
      count: number;
    };
    /** Entity detection, one entity type at a time. */
    JobProgressDetectingEntities: {
      code: 'detecting-entities';
      /** Entity type currently being detected */
      entityType: string;
    };
    /** The resource is being generated. */
    JobProgressGeneratingResource: {
      code: 'generating-resource';
    };
    /** Loading the resource content. */
    JobProgressLoading: {
      code: 'loading';
    };
    /**
     * What a running job is doing right now, as a code plus typed params —
     * never a prose sentence. The producer reports what happened; each client
     * renders it in the user's language (react-ui from its translations, the Go
     * launcher from its English map). One named schema per code, discriminated
     * on `code`, so generated clients get typed variants and copy-map
     * completeness is statically checkable. The vocabulary is every report
     * Xynolog's worker makes (contract/WORKER-SERVICE.md, D16 to D19, Y8 and
     * W11); extending it means adding a named variant here and copy in every
     * client, gated by the locale-completeness check.
     */
    JobProgressMessage:
      | components['schemas']['JobProgressLoading']
      | components['schemas']['JobProgressAnalyzing']
      | components['schemas']['JobProgressAnalyzingTags']
      | components['schemas']['JobProgressGeneratingResource']
      | components['schemas']['JobProgressCreatingResource']
      | components['schemas']['JobProgressCompleteGenerated']
      | components['schemas']['JobProgressDetectingEntities']
      | components['schemas']['JobProgressCreatingAnnotations']
      | components['schemas']['JobProgressCreatingTagAnnotations']
      | components['schemas']['JobProgressCompleteCreated'];
    /**
     * One job as the queue stores it: the job, and beside it what its holder
     * alone is told and what the dispatcher knows of the record. Where the
     * queue keeps these records is the job storage layout,
     * definitions/tables/jobs/storage.ml.
     */
    JobRecord: {
      job: components['schemas']['Job'];
      /**
       * What a job that yields a resource makes it from: the `context` of its
       * `job:create`. On such a job, and on no other.
       */
      context?: components['schemas']['GatheredContext'];
      /**
       * How many of the job's events the log of its resource had when the
       * dispatcher was last told, the making of the job's resource counted as
       * one.
       */
      events: number;
      /** What was made for the job, as the dispatcher was last told. */
      made?: components['schemas']['JobMade'];
    };
    /**
     * An account says which workers it runs, all of them, in place of what it
     * said last. It is answered with the jobs they hold.
     */
    JobRegisterWorkersCommand: {
      /**
       * The emitter's verified DID, injected by the gateway. Clients do not set
       * this.
       */
      _userId?: components['schemas']['UserId'];
      /**
       * The client that says it, by an id it makes when it begins. Its numbers
       * count from there.
       */
      client: string;
      /**
       * Which of its client's registrations this is, counted from 1. One with a
       * lower number than the last of that client changes nothing.
       */
      number: number;
      /** Every worker of the account. None: it runs none any more. */
      workers: components['schemas']['JobWorker'][];
    };
    /**
     * The reply to `job:register-workers`: what the account's workers hold,
     * whichever registration they claimed under. A job that the account took by
     * its id is not among them.
     */
    JobRegisterWorkersResult: {
      response: JobRegisterWorkersResultResponse;
    };
    /**
     * Payload for job:released: its holder gave the job back. It waits again,
     * and no retry is spent.
     */
    JobReleasedPayload: {
      jobId: components['schemas']['JobId'];
      jobType: components['schemas']['JobType'];
      /** What the job yields. On a `yield` job, and on no other. */
      yields?: components['schemas']['JobYield'];
      /**
       * The annotation the job is about: that of a `yield` job whose context is
       * focused on one. Absent for any other.
       */
      annotationId?: components['schemas']['AnnotationId'];
      /**
       * What whoever sent the request this event records did that with, each
       * thing by its name: their own word, which nothing checks. It stands here
       * because the event's own `userId` is the dispatcher's. Absent when they
       * said nothing.
       */
      instrument?: components['schemas']['Instrument'][];
      /** The attempt that is over. */
      attempt: components['schemas']['JobAttempt'];
      /** The DID of whoever gave the job back. */
      holder: components['schemas']['UserId'];
    };
    /**
     * The answer to whoever ended their attempt at a job, or asked for a job to
     * be stopped. Of an end, `accepted` says that the attempt is over as its
     * holder said: done, failed or let go. Of a stop, that it is asked for, or
     * that the job is cancelled.
     */
    JobReply: {
      /**
       * Whether what was asked is so now, by this request or already. If it is
       * not, the job beside it says why.
       */
      accepted: boolean;
      /** The job as it stands. */
      job: components['schemas']['Job'];
    };
    /**
     * The holder of a job says how far they are. It is taken from the holder
     * alone, for the attempt that is open, and is not answered.
     */
    JobReportProgressCommand: {
      /**
       * The emitter's verified DID, injected by the gateway. Clients do not set
       * this.
       */
      _userId?: components['schemas']['UserId'];
      jobId: components['schemas']['JobId'];
      /** The sender's attempt. */
      attempt: components['schemas']['JobAttempt'];
      progress: components['schemas']['JobProgress'];
    };
    /**
     * What the holder of a job says of it once it is done: a `mark` job's
     * counts, how a `yield` job's resource was written or what became of the
     * anchored text it was to add, or a decline from any. A result has no
     * discriminant of its own: the job says which it is, and the four share no
     * member, so each is told from the others by what it alone carries. What
     * was made is no part of it: the record says that (JobMade).
     */
    JobResult:
      | components['schemas']['MarkJobDone']
      | components['schemas']['YieldJobDone']
      | components['schemas']['AnchoredTextJobDone']
      | components['schemas']['JobDeclined'];
    /**
     * A rule by which the Steward asks for jobs, by its name in
     * definitions/tables/steward/rules.ml. `resource-text`: every resource that
     * is not archived has its text.
     */
    JobRule: 'resource-text';
    /**
     * A job that somebody holds. It is theirs until they say how it ended or
     * give it back, however long that is.
     */
    JobRunning: {
      status: 'running';
      metadata: components['schemas']['JobMetadata'];
      params: components['schemas']['JobParams'];
      /** Which it is. */
      attempt: components['schemas']['JobAttempt'];
      /** The DID of whoever took the job. */
      holder: components['schemas']['UserId'];
      /** When they took it, as an ISO 8601 timestamp. */
      startedAt: string;
      progress: components['schemas']['JobStoredProgress'];
      /**
       * When the dispatcher last heard of the work from the holder: a report, a
       * checkpoint, or their taking it. As an ISO 8601 timestamp. Nothing goes
       * by it: it is for whoever looks at the job.
       */
      heardAt: string;
      /**
       * Which of the holder's workers claimed it. Absent when the holder took
       * it by its id.
       */
      worker?: components['schemas']['JobWorkerId'];
      cancelRequested?: components['schemas']['JobStopRequested'];
      /** Absent while nobody has taken the job before. */
      lastAttempt?: components['schemas']['JobLastAttempt'];
    };
    /**
     * The holder of a job ends their attempt at it: it is done, it failed, or
     * they give it back. It is taken from the holder alone, and for the attempt
     * that is open.
     */
    JobSettleCommand:
      | components['schemas']['CompletedJobSettleCommand']
      | components['schemas']['FailedJobSettleCommand']
      | components['schemas']['ReleasedJobSettleCommand'];
    /** The reply to a `job:settle`. */
    JobSettleResult: {
      response: components['schemas']['JobReply'];
    };
    /** Request to check the status of a job */
    JobStatusRequest: {
      jobId: components['schemas']['JobId'];
    };
    /** The reply to `job:status-requested`: the job as it stands. */
    JobStatusResult: {
      response: components['schemas']['Job'];
    };
    /**
     * That somebody asked for a job to be stopped. Of a job that is held it is
     * a request: its holder ends it. The first that asked is kept.
     */
    JobStopRequested: {
      /** The DID of whoever asked. */
      by: components['schemas']['UserId'];
      /** When, as an ISO 8601 timestamp. */
      at: string;
    };
    /**
     * How far an attempt at a job got: the last JobProgress its holder
     * reported, or an empty object where they reported none.
     */
    JobStoredProgress:
      components['schemas']['JobProgress'] | Record<string, never>;
    /**
     * Take one job, by its id. It is the sender's from then on, for as long as
     * they like. Taking a job that one holds gives it again.
     */
    JobTakeCommand: {
      /**
       * The emitter's verified DID, injected by the gateway. Clients do not set
       * this.
       */
      _userId?: components['schemas']['UserId'];
      /**
       * What the emitter does this with, each thing by its name, when they say:
       * a model, an application, a pen. The knowledge base records it on each
       * event this command appends, beside the emitter's DID, as their own
       * word. Unlike `_userId`, which the gateway sets, nothing checks it.
       */
      instrument?: components['schemas']['Instrument'][];
      jobId: components['schemas']['JobId'];
      /**
       * The last attempt at the job that is over, as the sender knows the job:
       * its `lastAttempt.attempt`, and 0 where it has none. A job that waits is
       * given only while that is so, so that a copy of this that comes late
       * takes nothing.
       */
      lastAttempt: number;
    };
    /**
     * The answer to whoever takes a job by its id. `accepted` says that they
     * hold it. If they do not, the job says who does, whom it was asked of, or
     * how it ended, and nothing stands beside it.
     */
    JobTakeReply: {
      /**
       * Whether what was asked is so now, by this request or already. If it is
       * not, the job beside it says why.
       */
      accepted: boolean;
      /** The job as it stands. */
      job: components['schemas']['Job'];
      /**
       * What a job that yields a resource is to make it from. On such a job,
       * and on no other.
       */
      context?: components['schemas']['GatheredContext'];
      /**
       * What was made for the job so far, for a holder who takes it again.
       * Absent when that is nothing.
       */
      made?: components['schemas']['JobMade'];
    };
    /** The reply to a `job:take`. */
    JobTakeResult: {
      response: components['schemas']['JobTakeReply'];
    };
    /**
     * What a job does, as the verb that asks for it: `mark` annotates a
     * resource, `yield` makes one, or makes the anchored text of one. A job
     * description is its `jobType` and the parameters that verb takes; a `mark`
     * job's parameters state its motivation, and a `yield` job's what it
     * yields.
     */
    JobType: 'mark' | 'yield';
    /**
     * One of the things an account runs that take jobs: what it takes, and what
     * it does them with.
     */
    JobWorker: {
      /**
       * By which it claims. Absent: it takes no job now, as when its program
       * has stopped, and what stands here is what it takes when it does.
       */
      id?: components['schemas']['JobWorkerId'];
      /** The jobs it takes: each that matches any one of these. */
      accepts: components['schemas']['JobFilter'][];
      /**
       * The provider and the model it does them with. Absent for one that uses
       * no model.
       */
      engine?: components['schemas']['Engine'];
      /**
       * What that model takes and writes at most. Absent while its provider has
       * not said.
       */
      limits?: components['schemas']['InferenceLimits'];
    };
    /**
     * The id of one worker of an account, which its program makes when it
     * starts, anew each time. A worker is its account and its id together.
     */
    JobWorkerId: string & { readonly __brand: 'JobWorkerId' };
    /**
     * The workers one account runs, as it said last. It says what the account
     * takes, and not that it is there now.
     */
    JobWorkersOfAccount: {
      /** The account's DID, which holds what its workers claim. */
      account: components['schemas']['UserId'];
      /** When it said so, as an ISO 8601 timestamp. */
      registeredAt: string;
      workers: components['schemas']['JobWorker'][];
    };
    /**
     * What an account said last of its workers, as the queue stores it: with
     * the client that said it and its number, by which a copy that comes late
     * is told. Where the queue keeps these records is the job storage layout,
     * definitions/tables/jobs/storage.ml.
     */
    JobWorkersRecord: {
      said: components['schemas']['JobWorkersOfAccount'];
      /**
       * The client that says it, by an id it makes when it begins. Its numbers
       * count from there.
       */
      client: string;
      /**
       * Which of its client's registrations this is, counted from 1. One with a
       * lower number than the last of that client changes nothing.
       */
      number: number;
    };
    /** Asks who takes jobs here, and which. */
    JobWorkersRequest: Record<string, never>;
    /**
     * The reply to `job:workers-requested`: each account that has said what it
     * takes.
     */
    JobWorkersResult: {
      response: JobWorkersResultResponse;
    };
    /**
     * What a `yield` job yields. `resource`: a new resource, made from a
     * gathered context. `anchored-text`: the text of a resource that is there,
     * with the place of each word, which is added to it.
     */
    JobYield: 'resource' | 'anchored-text';
    /**
     * What a knowledge base says about itself, answered by the Archivist from
     * its committed project file and the working tree it holds. The only source
     * clients use for a knowledge base's name and domain.
     */
    KbDescription: {
      /**
       * The committed project.name, or the knowledge base directory's name when
       * it commits no project file.
       */
      name: string;
      /**
       * The committed site.domain: the knowledge base's permanent identity. Its
       * did is 'did:web:' + this domain (kbDid in @xynolog/core). It names
       * WHICH knowledge base this is, not which running copy: a local clone and
       * a codespace of one repo report the same domain, so use it to verify
       * what you connected to, never to select among copies. A knowledge base
       * that commits no project file declares none, and is refused with
       * browse:kb-failed.
       */
      domain: string;
      /**
       * The working tree's current git branch. Absent when the knowledge base
       * does not sync git (`git.sync` in its committed project file), and when
       * its tree is not a git checkout.
       */
      gitBranch?: string;
    };
    /**
     * A knowledge base's DID: `did:web:` and its domain, whose parts `:`
     * separates. What a knowledge base reports of itself: the knowledge base a
     * service's health names, and the one a client connected to. It has one
     * spelling. A part is ASCII letters, digits, `.`, `-` and `_`, written as
     * themselves, and any other code point percent-encoded in upper case, but
     * for `~`, which no DID holds; and none is empty, `.` or `..`. So nothing
     * that normalizes a URL changes one, and two are the same knowledge base's
     * only when they are the same code points.
     */
    KbDid: string & { readonly __brand: 'KbDid' };
    /**
     * How a knowledge base is reached: a gateway over HTTP, or a knowledge base
     * the host process has loaded. Told apart by `kind`. Only what builds a
     * transport, or signs in at an issuer, reads it.
     */
    KbEndpoint:
      | components['schemas']['HttpEndpoint']
      | components['schemas']['LocalEndpoint'];
    /**
     * A knowledge base's committed identity (`project.name` and `site.domain`
     * in its project file), as a service's document names the knowledge base it
     * serves. Its telemetry names it by its DID (`xynolog.kb`,
     * definitions/tables/service_telemetry/telemetry.ml).
     */
    KbIdentity: {
      /**
       * Its name. The gateway publishes it as its resource metadata's
       * `resource_name`.
       */
      name: string;
      /**
       * Its did:web domain: its permanent identity, the source of the audience
       * its tokens must carry, and the authority its people and agents are
       * named under.
       */
      domain: string;
    };
    /**
     * Where a knowledge base's stack runs: on this machine (local), or in a
     * GitHub codespace whose knowledge base is forwarded here (codespace).
     */
    KbPlacement: 'local' | 'codespace';
    /**
     * When a knowledge base last described itself, and what it said beyond its
     * name. A client shows it as current only while a session to the knowledge
     * base is live, and as of `at` otherwise.
     */
    KbRead: {
      /** When the description arrived. */
      at: string;
      /**
       * The branch of the knowledge base's working tree then. Absent when the
       * working tree was not a git checkout.
       */
      gitBranch?: string;
    };
    /**
     * Where to connect to a knowledge base: an endpoint, and the labels a
     * client keeps of it. It carries no identity: which knowledge base answers
     * at an address is known only once it has been reached with a token and
     * asked, so a target is what every caller can build before then, and a
     * session's whole input. A client keeps it locally; it is never sent.
     */
    KbTarget: {
      /**
       * The key the client stores a session's credentials under. Two sessions
       * that share one storage have two ids, or each overwrites the other's
       * tokens. Whoever builds the target chooses it; none is made up.
       */
      id: string;
      /**
       * What a person reads the knowledge base as. Once the knowledge base has
       * described itself, its own name.
       */
      label: string;
      endpoint: components['schemas']['KbEndpoint'];
    };
    /**
     * A registered knowledge base: a target, and what registering it took, the
     * identity the knowledge base reported of itself when it was reached
     * (`did`) among it. What a client's list of knowledge bases holds. A did
     * says which knowledge base, not which running copy: a clone and a
     * codespace of one repository are one knowledge base at two addresses and
     * report one did. So an entry is looked up by its endpoint, and its did is
     * what an answer is verified against; nothing selects by did. Its `label`
     * and `lastRead` are written only from an answer that carried its did.
     */
    KnowledgeBase: components['schemas']['KbTarget'] &
      components['schemas']['NewKnowledgeBase'];
    /**
     * One kind of file in a knowledge base's folder, as `files` in
     * definitions/tables/archivist/layout.ml lists them: where a file of the
     * kind is, what it holds, who writes it, and whether it may change.
     */
    KnowledgeBaseFile: {
      /** What a file of the kind is, in prose. */
      what: string;
      /**
       * Its whole path from the root of the working tree, `/`-separated. What
       * fills each part in braces is in the table's `holes`.
       */
      path: string;
      /**
       * The key whose shard is in the path: the id of the resource or of the
       * conversation it is filed by, or a principal's DID. Absent where the
       * path has no shard.
       */
      shardedBy?: KnowledgeBaseFileShardedBy;
      /**
       * How its bytes are read. `yaml` and `json`: one value. `jsonLines`: one
       * value to a line, compact JSON, each line ended by a single newline.
       * `text`: UTF-8. `bytes`: as the event that records the file says, by its
       * media type.
       */
      encoding: KnowledgeBaseFileEncoding;
      /**
       * The schema its value is, or each line's. Absent where it holds no
       * value: where it is `text` or `bytes`.
       */
      schema?: unknown;
      /**
       * `archivist`: the Archivist, and nobody else. `person`: a person, by
       * hand or with a tool of theirs.
       */
      writtenBy: KnowledgeBaseFileWrittenBy;
      /**
       * Whether a file that is there may change. `appended`: it grows, and what
       * is in it stays. `writtenOver`: a later one takes its place. `never`:
       * what is recorded of it is so for good, and other bytes in its place are
       * a crash's or a hand's.
       */
      change: KnowledgeBaseFileChange;
      /** Whether a folder without one is no knowledge base's. */
      required: boolean;
    };
    /**
     * One knowledge base's stack as xynolog status reads it: what it is, where
     * it runs, and each of its own services. The services every knowledge base
     * shares are reported once, in the snapshot's shared list.
     */
    KnowledgeBaseStatus: {
      /**
       * What the snapshot calls the knowledge base: the last segment of its
       * DID, or the whole DID where two would share one, or its key.
       */
      name: string;
      /**
       * The knowledge base's key on this machine, which names its containers
       * and its state.
       */
      key: string;
      /**
       * Whether a stack of it is recorded. When none is, its services are found
       * by name.
       */
      recorded: boolean;
      placement: components['schemas']['KbPlacement'];
      /** Its clone, for a local stack. */
      root?: string;
      /**
       * owner/name GitHub slug — present for codespace placements, where the
       * repo is the stack's identity
       */
      repo?: string;
      /**
       * The KB's did:web identifier, from its committed project file —
       * "did:web:" + its site.domain, verbatim. REQUIRED: a KB that declares no
       * domain has no identity to publish, and the launcher refuses to start it
       * rather than inventing or defaulting one. NOT unique on a machine: a did
       * names the knowledge base, not a running copy of it, so a local clone
       * and a codespace of the same repo legitimately share one and both are
       * listed. host:port is the unique field (at most one entry per address),
       * so consumers look up by ADDRESS and use the did to VERIFY that the copy
       * they reached is the KB they meant — an address alone cannot say which
       * KB is which, and an identity alone cannot say which copy.
       */
      did?: components['schemas']['KbDid'];
      /**
       * Human-readable site name from the KB's project file (site.siteName),
       * for display
       */
      siteName?: string;
      /**
       * Why its identity could not be read from its clone, when it could not.
       */
      identityError?: string;
      /**
       * The knowledge base at its address on this machine. Absent when no stack
       * of it is recorded, when it has no identity, when a codespace's is not
       * forwarded here, and when another stack holds the address.
       */
      kb?: components['schemas']['DiscoveredKB'];
      /** The runtime its record names. */
      runtime?: components['schemas']['Runtime'];
      /**
       * The runtime a start of it that names none would use: the one its record
       * names, else the machine's choice (runtimes.status's chosen). Absent for
       * a codespace's, and when there is none.
       */
      startsUnder?: components['schemas']['Runtime'];
      /** The base URL of its gateway, from its record. */
      gateway?: string;
      /**
       * Where the values the launcher generates for it are kept, as xynolog
       * settings secret-store describes it.
       */
      secretStore?: string;
      /**
       * This machine's address on the network, when the stack is started with
       * network lan.
       */
      lan?: string;
      /**
       * Whether a xynolog start of it holds its start lock: its services are
       * not ready, whatever they report.
       */
      starting: boolean;
      session?: components['schemas']['Session'];
      /**
       * Whether each of its counted services, and the issuer it signs in at,
       * answers.
       */
      healthy: boolean;
      /**
       * Its own services, group by group, then the issuer it signs in at. Empty
       * for a codespace's, whose services its own launcher reports.
       */
      services: components['schemas']['ServiceStatus'][];
      /**
       * The ledger and job queue readings the launcher can attribute to this
       * knowledge base. A missing reading means the Collector has not reported
       * that metric, not that its value is zero.
       */
      workload?: components['schemas']['WorkloadStatus'];
    };
    /**
     * Knowledge graph gathered for an LLM context — a shared backbone in which
     * resources AND annotations are typed nodes, connected by typed (optionally
     * bidirectional) edges. The flat views the matcher and generation read,
     * KnowledgeGraphViews, are derived from these nodes and edges.
     */
    KnowledgeGraph: {
      nodes: KnowledgeGraphNodesItem[];
      edges: KnowledgeGraphEdgesItem[];
      /**
       * Whether one of the graph's bounds kept something within the depth asked
       * for out of it: the most nodes it holds, 500; the most edges, 1000; or,
       * beyond the first link out, the most resource nodes, 200. Present, and
       * true, only then
       */
      truncated?: boolean;
    };
    /**
     * The flat views of a knowledge graph's main resource: what it is connected
     * to, which resources cite it, and the entity types of the other
     * annotations on it. No message carries them: each reader derives them from
     * the graph, as definitions/tables/librarian/derive_views_cases.ml states.
     */
    KnowledgeGraphViews: {
      /**
       * One for each edge from the main resource that is no citation, in the
       * order of the edges.
       */
      connections: components['schemas']['GraphConnection'][];
      /**
       * One for each resource that cites the main resource, in the order of its
       * first citation.
       */
      citedBy: components['schemas']['GraphCiter'][];
      /** How many resources cite the main resource. */
      citedByCount: number;
      /**
       * The entity types of the annotations on the main resource but the focal
       * one, each once, in the order they are first stated.
       */
      siblingEntityTypes: string[];
    };
    /**
     * What a knowledge base's record is indexed into, and the services that
     * keep and read the indexes: the Weaver's graph, the Smelter's vectors, and
     * the Librarian that answers from them. Each can be rebuilt from the
     * record.
     */
    KnowledgeIndex: {
      apiVersion: components['schemas']['StackApiVersion'];
      kind: 'KnowledgeIndex';
      metadata: components['schemas']['Metadata'];
      /**
       * The indexes, the services that keep and read them, and the knowledge
       * base they index.
       */
      spec: KnowledgeIndexSpec;
    };
    /**
     * What of Lean's a case that Lean writes is there for: declarations of
     * lean/, by their names. An implementation that fails the case has one of
     * these wrong. Each case of a table that Lean writes states them.
     */
    LeanAxioms: string[] & { readonly __brand: 'LeanAxioms' };
    /**
     * Everything a Librarian reads at boot: nothing in it is defaulted by the
     * Librarian. Whoever starts a Librarian writes it, from the knowledge
     * base's stack documents, and the Librarian reads it from the path its
     * `--config` flag names. This schema is the contract, and a Librarian needs
     * no launcher. Started without `--config`, or with a path that names no
     * file, the Librarian refuses to start and says which. No secret is a value
     * here: the graph database's password, an embedding provider's key and a
     * model provider's key are each named by the environment variable that
     * holds it, and the Librarian's own service account is
     * `XYNOLOG_OIDC_CLIENT_ID` and `XYNOLOG_OIDC_CLIENT_SECRET` in its
     * environment. A document that is not this schema's is refused at boot, by
     * its first fault
     * (definitions/tables/service_environment/boot_refusals.ml's `invalid`).
     */
    LibrarianConfig: {
      kb: components['schemas']['KbIdentity'];
      /** The URL the Librarian reaches the gateway at: its route to the bus. */
      gatewayUrl: string;
      /** The issuer the Librarian's service account signs in at. */
      identity: components['schemas']['ServiceIdentity'];
      /**
       * Where the Archivist listens. The Librarian reads a resource's bytes
       * from it, as its service account.
       */
      archivist: components['schemas']['ServiceAddress'];
      graph: components['schemas']['GraphConfig'];
      vectors: components['schemas']['VectorsConfig'];
      embedding: components['schemas']['EmbeddingConfig'];
      matcher: components['schemas']['LibrarianEngineConfig'];
      gatherer: components['schemas']['LibrarianEngineConfig'];
      /**
       * The path of a model catalogue file: what each model of a provider can
       * take, for the providers whose own APIs do not say (`google`, `openai`,
       * `together`). A Librarian whose matcher or gatherer is of one of those
       * providers refuses to start where the file cannot be read, and where it
       * states nothing of that model. A Librarian with no such model does not
       * read it.
       */
      modelCatalogue: string;
      /** The bound on a gather. */
      gather: LibrarianConfigGather;
      /** The bound on a search by meaning. */
      search: LibrarianConfigSearch;
      /** The port the Librarian answers `/health` on. */
      port: number;
      logLevel: components['schemas']['LogLevel'];
      logFormat: components['schemas']['LogFormat'];
    };
    /**
     * The engine a Librarian actor asks: which it is, and where its provider is
     * reached.
     */
    LibrarianEngineConfig: {
      engine: components['schemas']['Engine'];
      /** The address the provider's API is reached at. */
      baseUrl: string;
      /**
       * The environment variable holding the provider's API key, for a provider
       * that takes one (definitions/tables/inference/provider_keys.ml):
       * required for one that always does.
       */
      apiKeyEnv?: string;
    };
    /**
     * The Librarian's health answer (LIBRARIAN.md § Health): six members, each
     * from what the Librarian holds, for it asks nothing of the gateway, its
     * stores or its models to answer. `status` is `ok` whenever it answers, and
     * says what else is so in the members beside it. Its port opens last, after
     * it has begun to take requests from the bus, so a Librarian whose health
     * answers has begun to answer.
     */
    LibrarianHealth: {
      status: 'ok';
      /**
       * The DID of the knowledge base it serves: the one its document names,
       * which that knowledge base said it is before the Librarian reached its
       * stores.
       */
      kb: components['schemas']['KbDid'];
      /** The two actors it runs, `matcher` and `gatherer`. */
      actors: LibrarianHealthActorsItem[];
      /**
       * The state of its own stream of the bus, one of
       * definitions/tables/client/connection_states.ml's. Requests reach it
       * while it is `open`.
       */
      stream: components['schemas']['ConnectionState'];
      /** How the last thing it asked of each of its stores ended. */
      stores: LibrarianHealthStores;
      /** How the last thing it asked of each of its models ended. */
      models: LibrarianHealthModels;
    };
    /**
     * How the last thing a Librarian asked of one of its models ended
     * (LIBRARIAN.md § Health): `unasked` of one it has asked nothing since it
     * started.
     */
    LibrarianModelAsked: 'unasked' | 'answered' | 'failed';
    LibrarianPromptScore: {
      candidate: number;
      score: number;
    };
    LibrarianPromptSuggestion: {
      suggestion: string;
    };
    /**
     * How the last thing a Librarian asked of one of its stores ended
     * (LIBRARIAN.md § Health). Reaching a store at its start is such a thing,
     * so none is ever unasked.
     */
    LibrarianStoreAsked: 'answered' | 'failed';
    /** An ErrorResponse that names, in `code`, the limit the request met. */
    LimitRefusal: components['schemas']['ErrorResponse'] & LimitRefusalValue;
    /**
     * What a linking job takes: mentions of the named entity types are marked
     * as references, each unresolved until it is bound to a resource.
     */
    LinkingJobParams: {
      motivation: 'linking';
      /**
       * The entity types to find mentions of. Each is one the knowledge base
       * registers.
       */
      entityTypes: string[];
      /**
       * Whether a description that stands for an entity ("the wily hero")
       * counts as a mention of it, beside its name.
       */
      includeDescriptiveReferences?: boolean;
      /** The language the annotations' own text is written in. BCP 47. */
      language?: string;
      /** The language of the resource being read. BCP 47. */
      sourceLanguage?: string;
    };
    /** One page of the knowledge base's conversations. */
    ListConversationsResponse: {
      /**
       * The conversation with the latest turn first, and by id where two were
       * added to at one moment.
       */
      conversations: components['schemas']['ConversationSummary'][];
      /**
       * How many conversations the request asks for in all, and not only on
       * this page.
       */
      total: number;
      /** How many were passed over before this page, as the request stated. */
      offset: number;
      /** The limit the page was made with. */
      limit: number;
    };
    ListResourcesResponse: {
      resources: components['schemas']['ResourceDescriptor'][];
      total: number;
      offset: number;
      limit: number;
    };
    /**
     * A knowledge base the host process has loaded and reaches through a
     * transport with no wire.
     */
    LocalEndpoint: {
      /** Discriminant: the endpoint is in the host process. */
      kind: 'local';
      /**
       * Which loaded knowledge base, named by an id that means something to the
       * host process alone.
       */
      kbId: string;
    };
    /**
     * A local root: a clone of a knowledge base on this machine, registered,
     * with a stack recorded, or both.
     */
    LocalRoot: {
      /** Its stack runs on this machine. */
      placement: 'local';
      /** The clone's path. */
      path: string;
      /**
       * Whether the directory exists. A registered root whose directory is gone
       * is kept, and says so.
       */
      present: boolean;
      /**
       * How the control server's own directory selects it, when it does —
       * standing in it (cwd), or XYNOLOG_ROOT.
       */
      current?: LocalRootCurrent;
      /** Whether the registry (roots.json) records it. */
      registered: boolean;
      /**
       * Whether a stack of it is recorded on this machine, whether or not any
       * of its containers run. status.snapshot says whether it runs.
       */
      recorded: boolean;
      /**
       * When a command last used it, in RFC 3339, as the registry records it.
       */
      lastUsed?: string;
      /**
       * The KB's did:web identifier, from its committed project file —
       * "did:web:" + its site.domain, verbatim. REQUIRED: a KB that declares no
       * domain has no identity to publish, and the launcher refuses to start it
       * rather than inventing or defaulting one. NOT unique on a machine: a did
       * names the knowledge base, not a running copy of it, so a local clone
       * and a codespace of the same repo legitimately share one and both are
       * listed. host:port is the unique field (at most one entry per address),
       * so consumers look up by ADDRESS and use the did to VERIFY that the copy
       * they reached is the KB they meant — an address alone cannot say which
       * KB is which, and an identity alone cannot say which copy.
       */
      did?: components['schemas']['KbDid'];
      /**
       * Human-readable site name from the KB's project file (site.siteName),
       * for display
       */
      siteName?: string;
      /**
       * Why its identity could not be read from its clone, when it could not.
       */
      identityError?: string;
      /**
       * The Inference document a start of it runs, as the registry records it.
       */
      config?: string;
      /**
       * When its directory is present: the Inference documents its clone has,
       * as start --config names them.
       */
      configs?: string[];
    };
    /**
     * A local knowledge base, named explicitly: the operations that act on one
     * local stack and never resolve one for the caller (identity
     * administration, a service's run).
     */
    LocalTarget: {
      /** Only a local stack. */
      kind: 'local';
      /** The knowledge base's clone, by its path. */
      root: string;
    };
    /**
     * How each log line is written to stdout
     * (definitions/tables/service_telemetry/log_lines.ml): `json`, one JSON
     * object per line; or `simple`, a line of words followed by any metadata as
     * JSON.
     */
    LogFormat: 'json' | 'simple';
    /**
     * How much a service logs: the least severe level it writes, from error,
     * the most severe, to debug.
     */
    LogLevel: 'error' | 'warn' | 'info' | 'http' | 'debug';
    /**
     * One line one of a stack's services wrote. The launcher removes from it
     * each secret value the launcher generated or read; anything else the
     * service wrote is the client's to handle. The launcher keeps no copy.
     */
    LogRecord: {
      requestId: components['schemas']['RequestId'];
      /** The role whose container wrote the line. */
      service: components['schemas']['ServiceRole'];
      /** For the role worker: which of the machine's workers wrote the line. */
      worker?: components['schemas']['WorkerName'];
      /** Which of the container's streams the line was on. */
      stream: components['schemas']['OutputStream'];
      /** The line, without its newline. */
      line: string;
      /**
       * When the launcher read the line, in RFC 3339 with its fraction: a
       * container's own lines carry the time it wrote them, if any.
       */
      receivedAt: string;
    };
    /** logs.follow's params. */
    LogsFollowParams: {
      /** The version of the control API the request is written to. */
      apiVersion: components['schemas']['ApiVersion'];
      /**
       * Which knowledge base's stack. Absent: the one the command line chooses,
       * standing where the control server was started.
       */
      target?: components['schemas']['Target'];
      /** Keep to the local stacks, as --runtime does. */
      runtime?: components['schemas']['Runtime'];
      /**
       * Just this service's container, as --service names it. Absent: each
       * Xynolog service the stack runs.
       */
      service?: string;
      /**
       * Just this one worker, as --worker names it. Refused beside service,
       * whose worker is every worker.
       */
      worker?: components['schemas']['WorkerName'];
    };
    /**
     * A follow whose every source ended on its own. A follow the client cancels
     * is answered with control.cancelled.
     */
    LogsFollowResult: {
      /** The roles whose containers were followed. */
      services: components['schemas']['ServiceRole'][];
    };
    /**
     * One worker this machine can run, and the knowledge bases here it can
     * serve. Whether it runs is its service's, in status.snapshot.
     */
    MachineWorker: {
      name: components['schemas']['WorkerName'];
      /**
       * Whose file states its models. machine: this machine's WorkerPool
       * document, which gives it the same models everywhere. knowledge-base:
       * each knowledge base's own Inference document. The worker local does a
       * knowledge base's jobs with the document its stack starts on, and any
       * other with the document of its own name, where the stack starts on
       * another.
       */
      definedBy: MachineWorkerDefinedBy;
      /**
       * Each knowledge base it serves or can be switched on for. Empty: there
       * is none.
       */
      knowledgeBases: components['schemas']['WorkerKnowledgeBase'][];
    };
    /**
     * What a resource was made as, when it was made for a conversation: a
     * `message` of one, or a text a model was given, its `instructions` or its
     * `tool-definitions`. It is the Archivist's word, written when the resource
     * is made, and names no conversation: which one points to the resource is
     * in the conversation's own log.
     */
    MadeAs: 'message' | 'instructions' | 'tool-definitions';
    /** Bus command to archive a resource. */
    MarkArchiveCommand: {
      /**
       * Authenticated user's DID, injected by the /bus/emit gateway. Clients do
       * not set this.
       */
      _userId?: components['schemas']['UserId'];
      /**
       * What the emitter does this with, each thing by its name, when they say:
       * a model, an application, a pen. The knowledge base records it on each
       * event this command appends, beside the emitter's DID, as their own
       * word. Unlike `_userId`, which the gateway sets, nothing checks it.
       */
      instrument?: components['schemas']['Instrument'][];
      resourceId: components['schemas']['ResourceId'];
    };
    /**
     * Bus command to persist a detection unit's annotations as one acknowledged
     * batch. It is answered only after every annotation is in the event log, so
     * a worker can gate unit completion on durability rather than on emission.
     * The batch is the unit: a partial commit is reported as a failure, and the
     * worker retries the whole unit, which is safe because annotation ids are
     * deterministic: content-addressed, so re-emitting one is a no-op.
     */
    MarkCommitCommand: {
      /**
       * Authenticated user's DID, injected by the /bus/emit gateway. Clients do
       * not set this.
       */
      _userId?: components['schemas']['UserId'];
      /**
       * What the emitter does this with, each thing by its name, when they say:
       * a model, an application, a pen. The knowledge base records it on each
       * event this command appends, beside the emitter's DID, as their own
       * word. Unlike `_userId`, which the gateway sets, nothing checks it.
       */
      instrument?: components['schemas']['Instrument'][];
      /**
       * The job this batch is written for. The knowledge base takes it from the
       * job's holder alone, and records whoever the job is for as who asked for
       * these annotations. Absent when the sender writes on their own account.
       */
      jobId?: components['schemas']['JobId'];
      /**
       * The attempt of that job in which this is written, which its sender
       * holds. With `jobId`, and never without.
       */
      attempt?: components['schemas']['JobAttempt'];
      /** Resource every annotation in this batch targets. */
      resourceId: components['schemas']['ResourceId'];
      /**
       * The unit's annotations, already built with deterministic ids.
       * Re-committing an identical batch is a no-op rather than a duplicate.
       */
      annotations: components['schemas']['Annotation'][];
    };
    /**
     * Durability acknowledgement for a mark:commit batch: every annotation
     * named by the command is in the event log at the moment this is emitted.
     */
    MarkCommitOk: {
      /** What the commit persisted. */
      response: MarkCommitOkResponse;
    };
    /**
     * Success reply after creating an annotation, matched to the originating
     * command by correlationId.
     */
    MarkCreateOk: {
      response: components['schemas']['MarkCreateOkResponse'];
    };
    /** The created annotation's identity. */
    MarkCreateOkResponse: {
      annotationId: components['schemas']['AnnotationId'];
    };
    /**
     * Raw annotation creation intent — bus handler assembles the W3C annotation
     */
    MarkCreateRequest: {
      resourceId: components['schemas']['ResourceId'];
      request: components['schemas']['CreateAnnotationRequest'];
      /**
       * What the emitter does this with, each thing by its name, when they say:
       * a model, an application, a pen. The knowledge base records it on each
       * event this command appends, beside the emitter's DID, as their own
       * word. Unlike `_userId`, which the gateway sets, nothing checks it.
       */
      instrument?: components['schemas']['Instrument'][];
      /**
       * The job this annotation is written for. The knowledge base takes it
       * from the job's holder alone, and records whoever the job is for as who
       * asked for it. Absent when the sender writes on their own account.
       */
      jobId?: components['schemas']['JobId'];
      /**
       * The attempt of that job in which this is written, which its sender
       * holds. With `jobId`, and never without.
       */
      attempt?: components['schemas']['JobAttempt'];
    };
    /** Bus command to delete an annotation. */
    MarkDeleteCommand: {
      /**
       * Authenticated user's DID, injected by the /bus/emit gateway. Clients do
       * not set this.
       */
      _userId?: components['schemas']['UserId'];
      /**
       * What the emitter does this with, each thing by its name, when they say:
       * a model, an application, a pen. The knowledge base records it on each
       * event this command appends, beside the emitter's DID, as their own
       * word. Unlike `_userId`, which the gateway sets, nothing checks it.
       */
      instrument?: components['schemas']['Instrument'][];
      annotationId: components['schemas']['AnnotationId'];
      resourceId?: components['schemas']['ResourceId'];
    };
    /**
     * Success reply after deleting an annotation, matched to the originating
     * command by correlationId.
     */
    MarkDeleteOk: {
      /** The deleted annotation's identity. */
      response: MarkDeleteOkResponse;
    };
    /** A `mark` job: annotate one resource for one motivation. */
    MarkJobDescription: {
      jobType: 'mark';
      /** The resource to annotate. */
      resourceId: components['schemas']['ResourceId'];
      params: components['schemas']['MarkJobParams'];
    };
    /**
     * What a `mark` job reports when it has done its work, whatever its
     * motivation. How many annotations were made is no part of it: the record
     * says that.
     */
    MarkJobDone: {
      /**
       * How many annotations were proposed, before any was checked against the
       * text.
       */
      found: number;
      /**
       * How many of the proposed could not be anchored in the text. Absent
       * means none.
       */
      errors?: number;
      /**
       * The annotations persisted per category. A tagging job's; absent from
       * every other.
       */
      byCategory?: { [key: string]: number };
      /**
       * Total floor-accepted under-reported pieces across the job's units.
       * Absent means none — the per-unit evidence rides the terminal progress
       * frame's completedItems; this keeps the result self-describing without
       * the progress stream.
       */
      underReportedPieces?: number;
      /**
       * Pieces whose yield was to be checked against a count and was not: the
       * count failed, was cut off, or answered no count. What they found was
       * kept unchecked. Absent means none: every piece that was to be checked
       * was. A job whose provider checks no yield has none.
       */
      uncheckedPieces?: number;
    };
    /** `mark` jobs of one motivation. */
    MarkJobFilter: {
      jobType: 'mark';
      params: MarkJobFilterParams;
    };
    /**
     * The parameters of a `mark` job, told apart by `motivation`. Each
     * motivation takes its own parameters and no others: a parameter a job does
     * not take is refused where the job is created.
     */
    MarkJobParams:
      | components['schemas']['HighlightingJobParams']
      | components['schemas']['CommentingJobParams']
      | components['schemas']['AssessingJobParams']
      | components['schemas']['LinkingJobParams']
      | components['schemas']['TaggingJobParams'];
    /**
     * What the holder of a `mark` job says of it once it is done: its counts,
     * or a decline. Neither names its kind: a decline is the one with
     * `declined`.
     */
    MarkJobResult:
      | components['schemas']['MarkJobDone']
      | components['schemas']['JobDeclined'];
    /** Bus command to name a conversation, in place of any name it has. */
    MarkNameConversationCommand: {
      conversationId: components['schemas']['ConversationId'];
      /** What the conversation is called. */
      name: string;
      /**
       * Authenticated user's DID, injected by the /bus/emit gateway. Clients do
       * not set this.
       */
      _userId?: components['schemas']['UserId'];
      /**
       * What the emitter does this with, each thing by its name, when they say:
       * a model, an application, a pen. The knowledge base records it on each
       * event this command appends, beside the emitter's DID, as their own
       * word. Unlike `_userId`, which the gateway sets, nothing checks it.
       */
      instrument?: components['schemas']['Instrument'][];
    };
    /** Emitted when the user requests a new mark (annotation) on a resource */
    MarkRequestedEvent: {
      /**
       * The '@id' of the resource the mark belongs to (W3C target.source).
       * Routes the event to the right viewer/state unit when a host mounts many
       * viewers on one session.
       */
      source: components['schemas']['ResourceId'];
      /** One or more W3C selectors */
      selector: components['schemas']['AnnotationSelector'];
      motivation: components['schemas']['Motivation'];
    };
    /** Emitted when a mark is submitted with its annotation body */
    MarkSubmitEvent: {
      /**
       * The '@id' of the resource the mark belongs to (W3C target.source).
       * Routes the submit to the state unit bound to that resource — without
       * it, N mounted units each create the annotation (N copies on N
       * resources).
       */
      source: components['schemas']['ResourceId'];
      motivation: components['schemas']['Motivation'];
      /** One or more W3C selectors */
      selector: components['schemas']['AnnotationSelector'];
      /**
       * Optional body. Omit for annotations whose motivation alone is
       * meaningful (e.g. highlighting) or whose user-supplied content is empty
       * (e.g. an assessing annotation saved without comment text). Shape
       * matches Annotation.body.
       */
      body?: components['schemas']['AnnotationBodies'];
    };
    /** Bus command to unarchive a previously archived resource. */
    MarkUnarchiveCommand: {
      /**
       * Authenticated user's DID, injected by the /bus/emit gateway. Clients do
       * not set this.
       */
      _userId?: components['schemas']['UserId'];
      /**
       * What the emitter does this with, each thing by its name, when they say:
       * a model, an application, a pen. The knowledge base records it on each
       * event this command appends, beside the emitter's DID, as their own
       * word. Unlike `_userId`, which the gateway sets, nothing checks it.
       */
      instrument?: components['schemas']['Instrument'][];
      resourceId: components['schemas']['ResourceId'];
    };
    /** Bus command to update an annotation's body with patch operations. */
    MarkUpdateBodyCommand: {
      /**
       * Authenticated user's DID, injected by the /bus/emit gateway. Clients do
       * not set this.
       */
      _userId?: components['schemas']['UserId'];
      annotationId: components['schemas']['AnnotationId'];
      resourceId: components['schemas']['ResourceId'];
      operations: components['schemas']['BodyOperation'][];
    };
    /** Bus command to replace the entity types on a resource. */
    MarkUpdateEntityTypesCommand: {
      resourceId: components['schemas']['ResourceId'];
      /**
       * Authenticated user's DID, injected by the /bus/emit gateway. Clients do
       * not set this.
       */
      _userId?: components['schemas']['UserId'];
      /**
       * What the emitter does this with, each thing by its name, when they say:
       * a model, an application, a pen. The knowledge base records it on each
       * event this command appends, beside the emitter's DID, as their own
       * word. Unlike `_userId`, which the gateway sets, nothing checks it.
       */
      instrument?: components['schemas']['Instrument'][];
      currentEntityTypes: string[];
      updatedEntityTypes: string[];
    };
    /**
     * Request to search the knowledge base's resources by text. The Librarian
     * answers: it matches the text lexically, and when nothing matches, by
     * meaning.
     */
    MatchResourcesRequest: {
      /** The text to search for. */
      search: string;
      archived?: boolean;
      entityType?: string;
      /**
       * How many of the resources the search finds are passed over before the
       * page begins.
       */
      offset?: number;
      /** The most resources a page has. */
      limit?: number;
    };
    /**
     * One page of the resources a text search found, and which kind of answer
     * it is.
     */
    MatchResourcesResponse: {
      resources: components['schemas']['ResourceDescriptor'][];
      /**
       * How many resources the search found in all, and not only on this page.
       */
      total: number;
      /**
       * How many of the resources the search found were passed over before this
       * page, as the request stated.
       */
      offset: number;
      /** The limit the search was made with. */
      limit: number;
      /**
       * What kind of answer this is: 'lexical' — the resources matched the
       * query text; 'semantic' — no lexical match existed, and these resources
       * discuss the query per the vector index. Required so every producer
       * labels its answer; a UI can render semantic results as a different kind
       * of page ('no title matches, but these documents discuss it').
       */
      matchKind: MatchResourcesResponseMatchKind;
    };
    /** Result of searching resources by text */
    MatchResourcesResult: {
      response: components['schemas']['MatchResourcesResponse'];
    };
    /**
     * The payload of `match:search-failed`: a CommandError that names the
     * reference whose candidates could not be searched for.
     */
    MatchSearchFailed: components['schemas']['CommandError'] &
      MatchSearchFailedValue;
    /**
     * Request payload sent on the match:search-request bus channel to find
     * candidate matches.
     */
    MatchSearchRequest: {
      /**
       * Resource ID the reference annotation belongs to. Used to scope result
       * events on the EventBus so the events-stream delivers them to
       * participants viewing this resource.
       */
      resourceId: components['schemas']['ResourceId'];
      /** Annotation ID of the reference to search candidates for */
      referenceId: components['schemas']['AnnotationId'];
      /** Gathered context for the reference annotation */
      context: components['schemas']['GatheredContext'];
      /** Maximum number of candidate results to return */
      limit?: number;
      /** Enable semantic similarity scoring in addition to keyword matching */
      useSemanticScoring?: boolean;
    };
    /** Search results payload emitted on match:search-results SSE channel. */
    MatchSearchResult: {
      referenceId: components['schemas']['AnnotationId'];
      /** The scored candidates, best first. */
      response: components['schemas']['ScoredResource'][];
    };
    /**
     * definitions/tables/mcp/tools.ml: the tools `xynolog mcp` serves, each
     * with the client methods it calls and its arguments and result by where
     * the spec states them, and every client method no tool calls.
     */
    McpTools: {
      /** The rule the table states, in prose. */
      $comment: string;
      /**
       * The argument added to every tool that calls a client method: which
       * knowledge base the call is for.
       */
      kb: unknown;
      /** Each tool, in the order tools/list gives them. */
      tools: McpToolsToolsItem[];
      /**
       * Every client method no tool calls, by <namespace>.<method>, with why.
       */
      leftOut: { [key: string]: string };
    };
    MediaTokenRequest: {
      /** The resource whose file the token opens. */
      resourceId: components['schemas']['ResourceId'];
      /**
       * The one file of it that the token opens: the `checksum` of its
       * Representation. Whether the resource has it is not looked up.
       */
      checksum: string;
    };
    MediaTokenResponse: {
      /**
       * The media token, for the `token` query parameter of `GET
       * /api/resources/{id}`, beside the `checksum` it was asked for.
       */
      token: string;
      /**
       * How long the token is good for, from when it was minted: its `exp` less
       * its `iat`.
       */
      expiresInSeconds: number;
    };
    /**
     * definitions/tables/media_types/registry.ml: the media types a knowledge
     * base admits, and what the system can do with each.
     */
    MediaTypesRegistry: {
      /** The rule the table states, in prose. */
      $comment: string;
      /** The viewers a reader mounts. */
      render: string[];
      /** The annotation models. */
      anchoring: string[];
      /** Where a type's text comes from. */
      textSource: string[];
      /**
       * Each extension another stands for, by the extension that stands for it.
       */
      extensionAliases: { [key: string]: string };
      /** One row for each member of SupportedMediaType. */
      mediaTypes: MediaTypesRegistryMediaTypesItem[];
    };
    /**
     * A graph held in the memory of the one process that is given it: for a
     * test. It cannot be shared between processes, so a service that writes the
     * graph for another to read, or reads what another wrote, refuses it.
     */
    MemoryGraphConfig: {
      type: 'memory';
    };
    /**
     * The memory ceiling: a whole number of gigabytes or megabytes, `8G` or
     * `512M`.
     */
    MemoryLimit: string & { readonly __brand: 'MemoryLimit' };
    /**
     * A vector index held in the memory of the one process that is given it:
     * for a test. It cannot be shared between processes, so a service that
     * writes the index for another to search, or searches what another wrote,
     * refuses it.
     */
    MemoryVectorsConfig: {
      type: 'memory';
    };
    /**
     * The multipart upload of a turn with its message. A client sends it to the
     * gateway's `PUT /conversations/{conversationId}/turns/{turnId}`, which
     * forwards it untouched to the Archivist's route of the same path. The
     * Archivist makes the message a resource, chooses where its file goes, and
     * adds the turn. The two ids of the path name the turn, so an upload sent
     * again under them is the same one.
     */
    MessageUpload: {
      /**
       * The message's name, as its resource has it. The first turn's is the
       * conversation's title until the conversation is named.
       */
      name: string;
      /** The message's bytes, as the part carries them. */
      file: components['schemas']['Binary'];
      /** Media type of the message (e.g. text/markdown) */
      format: string;
      /**
       * The turn this one comes after. Absent for a turn that comes after none:
       * the conversation's first, or a second beginning of it.
       */
      priorTurnId?: components['schemas']['TurnId'];
      /**
       * The run of a model that made the message. The turn ends it. Absent when
       * no run did.
       */
      runId?: components['schemas']['RunId'];
      /**
       * What the message was written with, when the uploader says: a
       * JSON-stringified array of Instrument, never empty. The knowledge base
       * records it on the event that makes the resource and on the one that
       * adds the turn, as the uploader's own word.
       */
      instrument?: string;
    };
    /**
     * What names a document, as Kubernetes names an object. Documents refer to
     * one another by `name`.
     */
    Metadata: {
      /**
       * The document's name: lower-case letters, digits and `-`, beginning and
       * ending with a letter or digit. It names the document, never the
       * knowledge base.
       */
      name: string;
      /**
       * The Kubernetes namespace the document belongs in. The launcher reads
       * none.
       */
      namespace?: string;
      /** Kubernetes labels. The launcher reads none. */
      labels?: { [key: string]: string };
      /** Kubernetes annotations. The launcher reads none. */
      annotations?: { [key: string]: string };
    };
    /**
     * Xynolog-supported W3C Web Annotation motivations -
     * https://www.w3.org/TR/annotation-vocab/#motivation
     */
    Motivation:
      'assessing' | 'commenting' | 'highlighting' | 'linking' | 'tagging';
    /** A graph kept in a Neo4j database. */
    Neo4jGraphConfig: {
      type: 'neo4j';
      uri: components['schemas']['Neo4jUri'];
      /** The user the service connects as. */
      username: string;
      /**
       * The environment variable holding that user's password. The password is
       * never a value here.
       */
      passwordEnv: string;
      /** Which of the server's databases holds the graph. */
      database: string;
    };
    /**
     * Where a Neo4j listens, and how it is reached: the scheme picks the
     * connection. `bolt://` is Bolt (`bolt://host:7687`); `bolt+s://` is Bolt
     * encrypted, with the server's certificate verified. There is no
     * `bolt+ssc://`: a server's certificate is verified or the connection is
     * refused, since encryption to a server nobody verified proves nothing
     * about who answers. A private certificate authority is trusted through the
     * system certificates of the container that connects. `http://` or
     * `https://` is the server's Query API (`http://host:7474`). A service that
     * speaks Bolt only refuses an HTTP address when it starts.
     */
    Neo4jUri: string & { readonly __brand: 'Neo4jUri' };
    /**
     * What registering a knowledge base takes: everything a registered one
     * holds but its id, which the client's list makes. It has a did, because
     * registering follows a sign-in: the knowledge base has already said what
     * it is.
     */
    NewKnowledgeBase: {
      /**
       * What a person reads the knowledge base as. Once the knowledge base has
       * described itself, its own name.
       */
      label: string;
      endpoint: components['schemas']['KbEndpoint'];
      /** The did the knowledge base reported of itself. */
      did: components['schemas']['KbDid'];
      /**
       * The last time the knowledge base described itself. Absent until it has,
       * in an answer that carried this entry's did.
       */
      lastRead?: components['schemas']['KbRead'];
    };
    /** How well an OCR engine read the pixels. */
    OcrConfidence: {
      /** Mean per-word confidence, 0-100. */
      mean: number;
      /** Words the engine was unsure of. */
      lowConfidenceWords: number;
      totalWords: number;
    };
    /** An embedding model served by an Ollama. */
    OllamaEmbeddingConfig: {
      type: 'ollama';
      /** The model asked for, by the name the Ollama serves it under. */
      model: string;
      /** The address the Ollama's API is reached at (`http://host:11434`). */
      baseUrl: string;
    };
    /**
     * One Agent, or a non-empty list of them: the parties PROV-O and the Web
     * Annotation model let a resource or an annotation name in one place, as
     * one agent or several.
     */
    OneOrMoreAgents:
      components['schemas']['Agent'] | components['schemas']['Agent'][];
    /**
     * One string, or a non-empty list of them: a JSON-LD term that may take one
     * value or several.
     */
    OneOrMoreStrings: string | string[];
    /**
     * One URI, or a non-empty list of them: a JSON-LD term that may name one
     * resource or several.
     */
    OneOrMoreUris: string | string[];
    /**
     * A resource open in a knowledge base: which resource, the name it is shown
     * by, when it was opened and its place among the others open there. A
     * registry shows them by their places, and two in one place by when each
     * was opened, first first.
     */
    OpenResource: {
      /** The resource. */
      id: components['schemas']['ResourceId'];
      /** The name the resource is shown by. */
      name: string;
      /**
       * When the resource was opened, in milliseconds since the Unix epoch.
       * Opening it again while it is open changes neither this nor its place.
       */
      openedAt: number;
      /**
       * The resource's place among those open in the knowledge base. One opened
       * is given the place after the last taken, so a place freed by closing
       * one is not given twice; a move gives each its place in the new order,
       * counted from 0.
       */
      order: number;
      /**
       * The resource's media type, which its icon is chosen by. Absent when it
       * is not known.
       */
      mediaType?: string;
      /**
       * Where the resource is in the knowledge base's working tree, as a URI
       * (file://docs/overview.md). Absent when it is not known.
       */
      storageUri?: string;
    };
    /**
     * How the address a resource came from was learned, in the word of whoever
     * yielded the resource. 'given': the application the content was in handed
     * the address over with it. 'read': the address was looked for, as in the
     * page a browser had in front, so it may be the wrong one. 'stated': a
     * person typed the address, or corrected it. Never defaulted: an address
     * whose learning is not known is not recorded.
     */
    OriginLearned: 'given' | 'read' | 'stated';
    /** Which of a container's streams a line was on. */
    OutputStream: 'stdout' | 'stderr';
    /**
     * What the bytes of an anchored text are, as JSON, where its words have
     * places on pages: the text with each word's place, the words packed in
     * lines, or a decline naming why there is no text.
     * definitions/tables/text/unpack_cases.ml states the ExtractionOutcome each
     * unpacks to, and what is refused that no schema can state.
     */
    PageAnchoredText:
      | components['schemas']['PageAnchoredTextExtracted']
      | components['schemas']['PageAnchoredTextDeclined'];
    /** A decline: the content was read, and gave no text. */
    PageAnchoredTextDeclined: {
      /** Why extraction yielded nothing, by class. */
      declined: components['schemas']['ExtractionDeclinedReason'];
    };
    /**
     * A text, where each of its words is on the pages, and how the text was
     * read.
     */
    PageAnchoredTextExtracted: {
      /** Reading-order text of the whole resource. */
      text: string;
      /**
       * Where each word of `text` is, line by line. The words of a line are
       * packed under what they share, and a line's place in the list says
       * nothing of its place in the text.
       */
      lines: PageAnchoredTextExtractedLinesItem[];
      /** How the text was extracted. */
      method: components['schemas']['ExtractionMethod'];
      /** PDF classification, when the source was a PDF. */
      pdfClass?: components['schemas']['PdfClass'];
      /**
       * How well the engine read the pixels, when any of this text came from
       * OCR.
       */
      ocrConfidence?: components['schemas']['OcrConfidence'];
      /**
       * 1-indexed pages this extraction could not read — present only for
       * partially covered documents (class C).
       */
      unreadPages?: number[];
    };
    /**
     * A part of a path that a table writes in braces, by its name, and what
     * fills it.
     */
    PathHole: {
      /** Its name, as it is in the braces. */
      name: string;
      /** What fills it, in prose. */
      what: string;
      /** The schema of the text that fills it. */
      schema: unknown;
    };
    /**
     * The class a PDF is sorted into, which decides how its text is read.
     * definitions/tables/worker/extraction_cases.ml states what each class is.
     */
    PdfClass: 'A' | 'B' | 'C' | 'D' | 'E' | 'F' | 'G';
    /**
     * One positioned text run. Coordinates are PDF points with the origin at
     * the bottom-left of the page, Y increasing upward; the flip to canvas
     * pixels happens in the browser.
     */
    PdfTextItem: {
      /**
       * Offset into AnchoredText.text, in Unicode code points from its start,
       * inclusive.
       */
      start: number;
      /**
       * Offset into AnchoredText.text, in Unicode code points from its start,
       * exclusive.
       */
      end: number;
      /** 1-indexed page number. */
      page: number;
      x: number;
      y: number;
      width: number;
      height: number;
    };
    /**
     * `p-<scope>-<sequenceNumber>` — the id of a persisted event delivered on a
     * scoped subscription, or of the `bus:resume-gap` that stands for every
     * event up to that one. Resumable: send it back as that scope's
     * `lastEventId`. Stable across connections, so a client dedups by it.
     */
    PersistedEventId: string & { readonly __brand: 'PersistedEventId' };
    /**
     * A principal's DID, a person's or an agent's: `did:web:`, the domain of
     * the knowledge base that named them, `:users:` or `:agents:`, and their
     * subject, percent-encoded. It is as the gateway writes it
     * (definitions/tables/principals/cases.ml), so it has one spelling, and a
     * link that ends in one has one too. A `UserId` is any DID that did
     * something, and a knowledge base's own is one of those; this is the DID of
     * somebody it has a log of.
     */
    PrincipalDid: string & { readonly __brand: 'PrincipalDid' };
    /**
     * Bus command saying what a principal is called. The gateway publishes it
     * when a principal ACTS, carrying the display name it just verified on its
     * token, a person's or an agent's. Nobody else may emit it, so a profile is
     * its issuer's word and never its owner's own. The Stower persists it as
     * principal:profiled, and only when the name differs from the latest one
     * recorded for that DID — so the log holds one line per name a principal
     * has had, not one per act. A name is a fact ABOUT an identity, never part
     * of the record of an act: no artifact carries it, and readers resolve it
     * from the profiles projection. Published for a person and for an agent
     * alike; never for a request that merely reads.
     */
    PrincipalProfileCommand: {
      /**
       * The principal's DID, injected by the /bus/emit gateway from the
       * verified token. Clients do not set this.
       */
      _userId?: components['schemas']['UserId'];
      /**
       * The display name: the issuer's `name` claim, as verified on the token
       * that carried an act. A token with no name produces no command: the
       * issuer is where a principal's name is set, and the name last recorded
       * stays.
       */
      name: string;
    };
    /**
     * Payload for principal:profiled — what this principal is called, as the
     * issuer's verified `name` claim said, recorded once per change in that
     * principal's own stream. The event's `userId` is the principal's DID; this
     * payload is the fact about it. Provenance never reads it: every artifact
     * joins on the DID alone, and this is projected into `profiles` of
     * definitions/tables/archivist/derived.ml for readers to resolve against.
     * Two lines for one DID mean the name changed, and the timestamps say when
     * — which is why no artifact ever had to freeze a copy.
     */
    PrincipalProfiledPayload: {
      /**
       * The display name as of this event: the issuer's verified `name` claim.
       */
      name: string;
    };
    /**
     * definitions/tables/principals/roles.ml: the claims a token carries for
     * the gateway to read its holder's roles and kind by, and each role.
     */
    PrincipalsRoles: {
      /** The rule the table states, in prose. */
      $comment: string;
      /** The claim whose value is a flat array of the account's roles. */
      rolesClaim: string;
      /** Each role the gateway reads. */
      roles: PrincipalsRolesRolesItem[];
      /** The claim that says what kind of account the token's is. */
      kindClaim: string;
      /**
       * What the kind claim holds on an agent's account. A person's account
       * carries any other value, or none.
       */
      agentKind: string;
    };
    /**
     * What a principal is called, and since when: the profile its latest
     * `principal:profiled` event gives.
     */
    Profile: {
      /** The name its issuer last gave it. */
      name: string;
      /** The timestamp of the event that gave it. */
      since: string;
    };
    /**
     * What the principals of a knowledge base are called: `profiles` of
     * definitions/tables/archivist/derived.ml, the sum of the
     * `principal:profiled` events. The Archivist writes it, and reads it to
     * name the principals a reply mentions. Written as JSON indented by two
     * spaces.
     */
    ProfilesProjection: {
      /**
       * Each principal's current profile, keyed by its DID, in the order of the
       * DIDs' bytes, whatever order their streams were read in.
       */
      profiles: { [key: string]: components['schemas']['Profile'] };
    };
    /**
     * One line of what an operation is doing, as the command line would tell a
     * person, without colour. A secret value the launcher generated or read
     * never appears in one.
     */
    Progress: {
      requestId: components['schemas']['RequestId'];
      /**
       * What the line is: narration (log, note), an outcome (ok, warn, fail), a
       * heading (banner, section), a timestamp (stamp), a runtime command about
       * to run (command), or text the operation printed (output).
       */
      kind: ProgressKind;
      /** The line. */
      text: string;
    };
    /**
     * A knowledge base's committed project file, `projectFile` of
     * definitions/tables/archivist/layout.ml: its name, whether its changes are
     * staged in git, and its permanent identity. A deployment's documents never
     * restate any of it.
     */
    ProjectConfig: {
      /** The knowledge base's name. */
      project: ProjectConfigProject;
      /** How the knowledge base's changes reach git. */
      git: ProjectConfigGit;
      /** The knowledge base's identity. */
      site: ProjectConfigSite;
    };
    /**
     * OAuth 2.0 Protected Resource Metadata (RFC 9728): which authorization
     * server this knowledge base trusts, served at
     * /.well-known/oauth-protected-resource so a client — a desktop app, an MCP
     * client — learns where to send a user to sign in without configuration. A
     * 401 from any protected route points here in its WWW-Authenticate
     * challenge.
     */
    ProtectedResourceMetadata: {
      /**
       * This knowledge base's resource identifier: its did:web identity
       * resolved to an https URL (did:web:example.github.io:my-kb identifies
       * https://example.github.io/my-kb). This is the exact value a token's aud
       * claim must carry. It is an identifier, not an address — nothing
       * dereferences it, and a knowledge base reached over http in local
       * development still names itself by the https form, which is what makes
       * the value stable across every host, port and proxy it is reached
       * through.
       */
      resource: string;
      /**
       * Issuer identifiers whose tokens this resource accepts — the configured
       * identity issuer.
       */
      authorization_servers: string[];
      /**
       * How a bearer token reaches this resource: the Authorization header
       * only.
       */
      bearer_methods_supported: 'header'[];
      /** The knowledge base's name, for a client's sign-in prompt. */
      resource_name?: string;
    };
    /** How an inference provider is reached. */
    Provider: {
      /**
       * Where the provider's API is reached. Anthropic's own API, and the
       * shared Ollama, are stated by no baseURL.
       */
      baseURL?: string;
      apiKey?: components['schemas']['SecretRef'];
    };
    /**
     * A vector index kept in a Qdrant server, asked over its REST API with a
     * token.
     */
    QdrantVectorsConfig: {
      type: 'qdrant';
      /** The server's host. */
      host: string;
      /** The port its REST API listens on. */
      port: number;
      /**
       * The environment variable holding the token the service presents to the
       * server on every request, which says what of the index it may read and
       * write. The token is never a value here.
       */
      tokenEnv: string;
    };
    /** A `job:released` to append. */
    ReleasedJobAppend: {
      type: 'job:released';
      payload: components['schemas']['JobReleasedPayload'];
    };
    /**
     * Its holder lets go of a job. It waits for somebody again, and has spent
     * no retry. If a stop was asked for, it is cancelled.
     */
    ReleasedJobSettleCommand: {
      /**
       * The emitter's verified DID, injected by the gateway. Clients do not set
       * this.
       */
      _userId?: components['schemas']['UserId'];
      /**
       * What the emitter does this with, each thing by its name, when they say:
       * a model, an application, a pen. The knowledge base records it on each
       * event this command appends, beside the emitter's DID, as their own
       * word. Unlike `_userId`, which the gateway sets, nothing checks it.
       */
      instrument?: components['schemas']['Instrument'][];
      jobId: components['schemas']['JobId'];
      /** The sender's attempt, which this ends. */
      attempt: components['schemas']['JobAttempt'];
      outcome: 'released';
      /**
       * The units whose annotations are all recorded. A later attempt skips
       * them. The queue adds them to those it has.
       */
      completedUnits?: string[];
      /**
       * The furthest each unit begun got, keyed by unit, with what it had
       * counted there. A unit named in `completedUnits` is stated here too, by
       * the cursor it ended at. A cursor never says a unit is finished; only
       * `completedUnits` does. The queue keeps the furthest of each unit, so
       * one that is said late moves none backward.
       */
      unitCursors?: { [key: string]: components['schemas']['UnitCursor'] };
    };
    /**
     * `e-<channel>:<correlationId>` — the id of a frame that carries a
     * correlationId. Deterministic: the same reply has the same id on every
     * connection, so a copy arriving on two connections (a reconnect overlap,
     * or a replay of a retained reply) dedups. Never a resumption watermark.
     */
    ReplyEventId: string & { readonly __brand: 'ReplyEventId' };
    /**
     * A specific, byte-addressable rendition of a resource
     * (file/asset/variant).
     */
    Representation: {
      /** Stable ID for this representation. */
      '@id'?: string;
      /** Type(s), e.g., schema:MediaObject. */
      '@type'?: components['schemas']['OneOrMoreStrings'];
      /** MIME/media type (e.g., text/markdown, image/png). */
      mediaType: string;
      /**
       * Working-tree URI identifying where this rendition's bytes live. Only
       * file:// is supported (e.g. file://docs/overview.md). The single home of
       * the storage location: maintained across moves (yield:moved relocates
       * it), absent when the rendition has no stored bytes.
       */
      storageUri?: string;
      filename?: string;
      /** Size of the payload in bytes. */
      byteSize?: number;
      /**
       * The SHA-256 of the bytes, as the Archivist computes it: 64 lower-case
       * hexadecimal digits with nothing before them. Whatever compares the
       * checksums of two representations compares this text.
       */
      checksum: string;
      /** Compression/transfer encoding if applicable. */
      encoding?: string;
      /** IETF BCP 47 language tag (e.g., en, es-ES). */
      language?: string;
      /** Pixels (images/video). */
      width?: number;
      /** Pixels (images/video). */
      height?: number;
      /** Seconds (audio/video). */
      duration?: number;
      created?: string;
      modified?: string;
      /**
       * Profile/shape the bytes conform to (e.g., a JSON profile or SVG
       * profile).
       */
      conformsTo?: components['schemas']['OneOrMoreUris'];
      tags?: string[];
      /**
       * What this rendition is for. `display`: what a reader shows and
       * annotations attach to, the resource's content; a resource has one.
       * `source`: what the display was made from, in the form it is edited in
       * (a drawing beside its picture, Markdown beside its PDF). `thumbnail`,
       * `preview`, `optimized`: the display made smaller or quicker to show.
       * `anchored-text`: the content's words and where each is. `other`: none
       * of these. Where a rendition came from is not said here.
       */
      rel?: RepresentationRel;
      /**
       * The checksum of the content an anchored text was read from, as its
       * upload states. A resource shows the text of its display's present bytes
       * alone. An event that adds one may be of a text read from content the
       * resource had before: where this is not the display's `checksum`, the
       * text is not what the display says. No other rendition has it.
       */
      contentChecksum?: string;
      /**
       * Who added this rendition to the resource: the verified sender of the
       * upload, a person or software alike. Never accepted from an uploader.
       * The display has none: the resource's `generator` made it. A rendition
       * read from the graph, as a search's may be, does not carry it.
       */
      generator?: components['schemas']['Agent'];
      /**
       * What this rendition was made with, each thing by its name, as the
       * upload or command that gave its bytes states: their own word, which
       * nothing checks. New bytes for a resource's display are a new rendition,
       * so the display carries what they were made with, or nothing where
       * nothing was stated. A rendition read from the graph, as a search's may
       * be, does not carry it.
       */
      instrument?: components['schemas']['Instrument'][];
    } & { [key: string]: unknown };
    /** Payload for yield:representation-added domain event */
    RepresentationAddedPayload: {
      representation: components['schemas']['Representation'];
      /**
       * The job an anchored text was added for, as its upload cited it. Absent
       * where it cited none, and for any other file.
       */
      jobId?: components['schemas']['JobId'];
    };
    /**
     * What an upload states of a file it adds to a resource beside its display.
     */
    RepresentationFields: {
      /**
       * Media type of the file (e.g. application/pdf, image/png): one the
       * media-type registry has.
       */
      format: string;
      rel: components['schemas']['AddedRepresentationRole'];
      /**
       * Where the file goes in the working tree (file://...). No part of its
       * path begins with a `.`, unless it is `.` alone. No other file is there,
       * and no resource holds one there, by whatever name of the place, though
       * the file be gone.
       */
      storageUri: string;
      /** IETF BCP 47 language tag (e.g., en, es-ES). */
      language?: string;
      /**
       * What this file was made with, when the uploader says: a
       * JSON-stringified array of Instrument, never empty. The knowledge base
       * records it on the event that adds the file, as the uploader's own word,
       * and the representation shows it. The display, and each other file, says
       * its own.
       */
      instrument?: string;
    };
    /**
     * The 406 of a read of a resource's bytes: an ErrorResponse whose `code`
     * says why none of the resource's representations is of a media type the
     * read's `Accept` allows, and so whether to come back.
     *
     * `not-yet` — an anchored text would do, the resource's display is of a
     * type whose text is derived by reading it, and nobody has added a text
     * read from its present bytes. The same read is answered once somebody has.
     *
     * `no-such-type` — the resource has nothing the read allows, and no text to
     * wait for.
     */
    RepresentationNotAcceptable: components['schemas']['ErrorResponse'] &
      RepresentationNotAcceptableValue;
    /**
     * The 404 of a read of a resource's bytes: an ErrorResponse whose `code`
     * says which half of the lookup failed — `resource` when the record holds
     * no such resource, `representation` when it holds the resource but not its
     * bytes, or no representation with the checksum asked for. Each reader
     * answers the two differently.
     */
    RepresentationNotFound: components['schemas']['ErrorResponse'] &
      RepresentationNotFoundValue;
    /** Payload for yield:representation-removed domain event */
    RepresentationRemovedPayload: {
      /** Checksum of the representation to remove */
      checksum: string;
    };
    /**
     * The multipart upload that adds a representation to a resource: the file,
     * and its RepresentationFields. A client sends it to the gateway's `POST
     * /resources/{id}/representations`; the gateway forwards it untouched to
     * the Archivist's, which stores the bytes and records the representation.
     */
    RepresentationUpload: components['schemas']['RepresentationFields'] &
      RepresentationUploadValue;
    /**
     * The request a notification is about: the JSON-RPC id its client gave it,
     * as the client gave it.
     */
    RequestId: string | number;
    /** The annotations on one resource, as its materialized view holds them. */
    ResourceAnnotations: {
      resourceId: components['schemas']['ResourceId'];
      /**
       * Each annotation as the `mark:added` event that recorded it carried it,
       * with the body changes recorded since applied. In the order they were
       * first recorded.
       */
      annotations: components['schemas']['Annotation'][];
      /** How many of the resource's events the view has applied. */
      version: number;
      /**
       * The timestamp of the last event applied; the empty string before any.
       */
      updatedAt: string;
    };
    /** Payload for mark:archived domain event */
    ResourceArchivedPayload: {
      reason?: string;
    };
    /**
     * A resource, and the content it had when it was pointed to: the checksum
     * of its display, as the Archivist read it from its record.
     */
    ResourceAtChecksum: {
      resourceId: components['schemas']['ResourceId'];
      /** SHA-256 of the content */
      contentChecksum: string;
    };
    /** Payload for yield:cloned domain event */
    ResourceClonedPayload: {
      name: string;
      format: components['schemas']['ContentFormat'];
      contentChecksum: string;
      contentByteSize?: number;
      /**
       * Where the clone's bytes are, on the resource's display Representation —
       * the same single home `yield:created` writes to.
       */
      storageUri?: string;
      parentResourceId: components['schemas']['ResourceId'];
      entityTypes?: string[];
      language?: string;
      /**
       * Who made the clone: its verified emitter, a person or software alike.
       * Set by the knowledge base at write time, never sent by the emitter.
       */
      generator: components['schemas']['Agent'];
      /**
       * Who asked for the clone. A clone fulfils no job, so this is its
       * emitter, as `generator` is. Set by the knowledge base at write time,
       * never sent by the emitter.
       */
      creator: components['schemas']['Agent'];
      /**
       * PROV-O wasAttributedTo, derived at write time: the cloner alone. The
       * value the resource view carries.
       */
      wasAttributedTo: components['schemas']['OneOrMoreAgents'];
    };
    /** Payload for yield:created domain event */
    ResourceCreatedPayload: {
      name: string;
      format: components['schemas']['ContentFormat'];
      /** SHA-256 of content */
      contentChecksum: string;
      contentByteSize?: number;
      entityTypes?: string[];
      /**
       * The creating instruction's URI, recorded on the event. Append-only, so
       * this value never changes — the LOCATION the projection serves is
       * maintained across moves and lives on the resource's display, relocated
       * by yield:moved. Optional: a resource may have no bytes. Working-tree
       * URI, only file:// is supported (e.g. file://docs/overview.md).
       */
      storageUri?: string;
      language?: string;
      isDraft?: boolean;
      /**
       * The job this resource was made in fulfilment of, when its create cited
       * one. A write that cites the same job on this resource, by the one who
       * made it, is attributed to that job's requester: the `creator` here.
       */
      jobId?: components['schemas']['JobId'];
      /**
       * What this resource was generated from: the resource, and the annotation
       * on it when the generation was for one. The resource's descriptor names
       * the resource as `wasDerivedFrom`.
       */
      generatedFrom?: ResourceCreatedPayloadGeneratedFrom;
      generationPrompt?: string;
      /**
       * The address this resource came from and how it was learned, as the
       * create stated them. The resource's descriptor carries the same. Absent
       * when the create stated none.
       */
      originatedFrom?: components['schemas']['ResourceOrigin'];
      /**
       * What this resource was made as, when it was made for a conversation.
       * The Archivist's own word, of an upload that only it may make one by: no
       * other command or upload carries it. Absent for any other resource.
       */
      madeAs?: components['schemas']['MadeAs'];
      /**
       * Who made this resource: the verified emitter of the create, a person or
       * software alike. Set by the knowledge base at write time, never sent by
       * the emitter.
       */
      generator: components['schemas']['Agent'];
      /**
       * Who requested this resource — derived by the knowledge base at write
       * time, never sent by the emitter. For a resource created in fulfilment
       * of a job, the requester recorded on that job's job:assigned; otherwise
       * the emitter itself.
       */
      creator: components['schemas']['Agent'];
      /**
       * PROV-O wasAttributedTo, derived at write time from `creator` and the
       * executor: both parties when they differ, one when they are the same.
       * The value the resource view carries; readers do not re-derive it.
       */
      wasAttributedTo: components['schemas']['OneOrMoreAgents'];
    };
    /**
     * Metadata about a resource (1:1 with its URI). JSON-LD subject is @id.
     * Link to concrete bytes via representations.
     */
    ResourceDescriptor: {
      /** JSON-LD context; URI, object, or array of these. */
      '@context': ResourceDescriptorContext;
      /** The id of the resource being described. */
      '@id': components['schemas']['ResourceId'];
      /** Type(s) of the resource (IRIs/CURIEs via @context). */
      '@type'?: components['schemas']['OneOrMoreStrings'];
      name: string;
      description?: string;
      /** Persistent identifiers (e.g., DOI, URN). */
      identifier?: ResourceDescriptorIdentifier;
      /** Topics (IRIs or strings). */
      about?: components['schemas']['OneOrMoreStrings'];
      /** Equivalent/authoritative references. */
      sameAs?: string[];
      isPartOf?: string[];
      hasPart?: string[];
      license?: string;
      version?: string;
      dateCreated?: string;
      dateModified?: string;
      /**
       * W3C PROV: the resource, or resources, this one was derived from, each
       * by its id
       */
      wasDerivedFrom?: ResourceDescriptorWasDerivedFrom;
      /**
       * W3C PROV — every party responsible for this resource, derived by the
       * knowledge base at creation from verified identities: `[requester,
       * generator]` for a resource a job made, collapsed to the one agent when
       * the requester made it. Never accepted from an emitter.
       */
      wasAttributedTo?: components['schemas']['OneOrMoreAgents'];
      /**
       * Who made this resource (W3C Web Annotation model): the verified emitter
       * of the write that created it, a person or software alike. Never
       * accepted from an emitter. What the maker used is `instrument`. A
       * descriptor read from the graph, as a search's may be, does not carry
       * it.
       */
      generator?: components['schemas']['Agent'];
      /**
       * What the resource was made with, each thing by its name, as the upload
       * or command that made it states: its maker's own word, which nothing
       * checks. It says how the resource came to be, so new content leaves it
       * as it is; what the new content was made with is on the resource's
       * display. A clone's is its own, and never its source's. A descriptor
       * read from the record carries it when one was stated. One read from the
       * graph, as a search's may be, does not carry it.
       */
      instrument?: components['schemas']['Instrument'][];
      /** Profile/shape URI this resource description conforms to. */
      conformsTo?: components['schemas']['OneOrMoreUris'];
      /** Convenience set summarizing media types across representations. */
      availableFormats?: string[];
      /**
       * Managed or referenced byte-level renditions of this resource, each with
       * its `rel`. The one whose `rel` is `display` is the resource's content.
       */
      representations: ResourceDescriptorRepresentations;
      /** Application-specific: Whether this resource is archived */
      archived?: boolean;
      /** Application-specific: Entity types for this resource */
      entityTypes?: string[];
      /** Application-specific: Whether this resource is a draft */
      isDraft?: boolean;
      /**
       * What the resource was made as, when it was made for a conversation, as
       * its `yield:created` records it. Absent for any other: a clone of a
       * message is a document of its own, and a document a turn points to stays
       * one.
       */
      madeAs?: components['schemas']['MadeAs'];
      /** Application-specific: ID of annotation that triggered generation */
      sourceAnnotationId?: components['schemas']['AnnotationId'];
      /** Application-specific: ID of source resource for clones/derivatives */
      sourceResourceId?: components['schemas']['ResourceId'];
      /**
       * The address this resource came from and how it was learned, as its
       * `yield:created` records them. It says how the resource came to be, so
       * new content leaves it as it is. A descriptor read from the record
       * carries it when one was stated. One read from the graph, as a search's
       * may be, does not carry it. A clone has none of its own; its source,
       * `sourceResourceId`, may.
       */
      originatedFrom?: components['schemas']['ResourceOrigin'];
    } & { [key: string]: unknown };
    /**
     * A client-local notice that a command on a resource failed, for a UI to
     * show: the payload of `mark:create-error`, `mark:delete-error` and
     * `bind:body-error`. Emitted by the caller that awaited the command, which
     * knows whose command failed on which resource. The `*-failed` wire replies
     * are correlation plumbing and are not for this.
     */
    ResourceErrorEvent: {
      /** The resource the command addressed. */
      resourceId: components['schemas']['ResourceId'];
      /** Human-readable error message. */
      message: string;
    };
    /**
     * A resource's id: a name, never the resource's URI or a path. 1 to 128 of
     * the letters `A`–`Z` and `a`–`z`, the digits, `_` and `-`. It is one
     * segment of a URL and one name in a file system, and it is held to that
     * wherever it enters: a gateway refuses a payload that carries anything
     * else. How one is made is no part of the rule.
     */
    ResourceId: string & { readonly __brand: 'ResourceId' };
    /** What a job made that makes a resource. */
    ResourceMade: {
      /** The resource. */
      resourceId: components['schemas']['ResourceId'];
      /** What it is called. */
      resourceName: string;
    };
    /** Payload for yield:moved domain event */
    ResourceMovedPayload: {
      /**
       * Previous file:// URI: the `storageUri` of the representation that
       * moved.
       */
      fromUri: string;
      /** New file:// URI */
      toUri: string;
    };
    /**
     * The address a resource came from, and how that address was learned. A
     * whole page and a passage of it have the same one: nothing here says which
     * the resource is. It is the word of whoever yielded the resource: the
     * knowledge base records it and does not check it.
     */
    ResourceOrigin: {
      /**
       * Where the content was: any absolute URI, a web page's (`https:`) or a
       * mail message's (`message:`) among them. A reader makes a link of it
       * only when it knows the scheme to be safe to open.
       */
      address: string;
      learned: components['schemas']['OriginLearned'];
    };
    /** Payload for mark:unarchived domain event (empty payload) */
    ResourceUnarchivedPayload: Record<string, never>;
    /** Payload for yield:updated domain event */
    ResourceUpdatedPayload: {
      /** SHA-256 of new content */
      contentChecksum: string;
      contentByteSize?: number;
    };
    /**
     * The multipart upload that creates a resource. A client sends it to the
     * gateway's `POST /resources`; the gateway forwards it untouched to the
     * Archivist's `POST /resources`, which stores the bytes and records the
     * resource. One body, two hops. Who made the resource and who asked for it
     * are never sent: the knowledge base derives `generator`, `creator` and
     * `wasAttributedTo` from the verified uploader and the cited job.
     */
    ResourceUpload: {
      /**
       * What the resource is called, for people to read. Not empty, and at most
       * 1024 code points.
       */
      name: string;
      /** The bytes, as the part carries them: the resource's display. */
      file: components['schemas']['Binary'];
      /**
       * Further files of the resource, a part each: its representations beside
       * the display. Each is stored and recorded as `POST
       * /resources/{id}/representations` does.
       */
      representation?: components['schemas']['Binary'][];
      /**
       * What the `representation` parts are: a JSON-stringified array of
       * RepresentationFields, one for each part, in the parts' order. Absent
       * when there is none.
       */
      representationFields?: string;
      /**
       * Media type of the content (e.g. text/plain, text/markdown, image/png)
       */
      format: string;
      /**
       * Where the content lives (file://... for local). Required — the client
       * names the location; the server does not derive one. No part of its path
       * begins with a `.`, unless it is `.` alone. No other file is there, and
       * no resource holds one there, by whatever name of the place, though the
       * file be gone.
       */
      storageUri: string;
      /** IETF BCP 47 language tag (e.g., en, es-ES). */
      language?: string;
      /** JSON-stringified array of entity type names */
      entityTypes?: string;
      /**
       * The annotation the content was made for, when it was made for one.
       * Nested into generatedFrom.annotationId on the persisted event.
       */
      sourceAnnotationId?: components['schemas']['AnnotationId'];
      /**
       * The resource the content was made from, which that annotation is on.
       * Nested into generatedFrom.resourceId on the persisted event.
       */
      sourceResourceId?: components['schemas']['ResourceId'];
      /**
       * What whoever made the content was asked for, in the words they were
       * asked in.
       */
      generationPrompt?: string;
      /**
       * The address the content came from and how it was learned: a
       * JSON-stringified ResourceOrigin. Absent when the uploader knows none.
       */
      originatedFrom?: string;
      /**
       * What the content was made with, when the uploader says: a
       * JSON-stringified array of Instrument, never empty. The knowledge base
       * records it on the event that creates the resource, as the uploader's
       * own word. Each file of `representation` states its own in
       * `representationFields`.
       */
      instrument?: string;
      /**
       * The job this resource is made for, of which it is the one resource. The
       * knowledge base takes it from the job's holder alone, and records
       * whoever the job is for as who asked for it. Absent when the uploader
       * makes it on their own account.
       */
      jobId?: components['schemas']['JobId'];
      /**
       * The attempt of that job in which this is written, which its sender
       * holds. With `jobId`, and never without. In decimal digits.
       */
      attempt?: string;
      /** 'true' or 'false' — whether the resource is a draft */
      isDraft?: string;
      /**
       * A clone token from `yield:clone-token-requested`. With it, the resource
       * is created as a clone of the token's source, inheriting its entity
       * types; `language`, `entityTypes`, `originatedFrom`,
       * `sourceAnnotationId`, `sourceResourceId` and `generationPrompt` are
       * then not read. `instrument` is: it says what the clone was made with.
       */
      cloneToken?: string;
      /**
       * With `cloneToken`: 'true' archives the source once the clone exists.
       */
      archiveOriginal?: string;
    };
    /**
     * A resource's materialized view: `view` of
     * definitions/tables/archivist/derived.ml, which the Archivist writes and
     * every reader of that file reads. It is what the resource's events add up
     * to, and is rebuilt from the event log whenever it is missing. Written as
     * JSON indented by two spaces, by writing a sibling temporary file and
     * renaming it onto the path, so a reader sees a whole document or none.
     */
    ResourceView: {
      resource: components['schemas']['ResourceDescriptor'];
      annotations: components['schemas']['ResourceAnnotations'];
      /**
       * The sequence number of the last event applied. A graph read that
       * follows a write waits for the graph projection to reach it.
       */
      lastSequence: number;
    };
    /** What a container is given, in Kubernetes' spelling. */
    Resources: {
      /** The most a container may use. */
      limits: ResourcesLimits;
    };
    /**
     * A retry budget: how many `attempts` are allowed, with a backoff that
     * starts at `initialDelayMs` and doubles to `maxDelayMs`.
     */
    RetryBudget: {
      /** How many attempts the budget allows. */
      attempts: number;
      /** The delay before the second attempt, in milliseconds. */
      initialDelayMs: number;
      /** The longest delay between attempts, in milliseconds. */
      maxDelayMs: number;
    };
    /**
     * One knowledge base this machine knows: a local clone that is registered
     * or has a stack recorded here, or a codespace stack recorded here.
     * Registration, the directory, the stack and the forward are separate
     * facts, each stated as it is. Told apart by `placement`, a KbPlacement: a
     * local root names its clone's path, and a codespace root its repository
     * and codespace.
     */
    Root:
      | components['schemas']['LocalRoot']
      | components['schemas']['CodespaceRoot'];
    /** roots.forget's params. */
    RootsForgetParams: {
      /** The version of the control API the request is written to. */
      apiVersion: components['schemas']['ApiVersion'];
      /**
       * The registered root to forget: its path, or its basename when only one
       * registered root has it.
       */
      root: string;
    };
    /**
     * A forgotten registry row. Only the row is removed: no file of the clone,
     * and none of its persistent stack state.
     */
    RootsForgetResult: {
      /** The forgotten root's path. */
      path: string;
      /** Whether its directory was already gone. */
      directoryMissing: boolean;
      /**
       * The key whose persistent stack state remains, when some does and no
       * surviving root shares its DID: xynolog clean --root <key> removes it.
       */
      persistentState?: string;
    };
    /**
     * roots.init's params: the local directory, permanent identity, and
     * optional configuration inputs xynolog init takes.
     */
    RootsInitParams: {
      apiVersion: components['schemas']['ApiVersion'];
      /** Existing local directory in which to create the knowledge base. */
      path: string;
      /**
       * The permanent did:web domain, in colon-path form, such as
       * owner.github.io:repo, spelled as its DID spells it
       * (definitions/schemas/components/schemas/kb_did.ml).
       */
      domain: string;
      /** Project name. Absent: the directory basename. */
      name?: string;
      /** Human-readable site name. Absent: the project name. */
      siteName?: string;
      /** Inference provider for the generated local stack documents. */
      inference?: RootsInitParamsInference;
      /** The primary model bound to roles and jobs. */
      model?: string;
      /** A light model example emitted in the generated config. */
      modelLight?: string;
      /** Ollama embedding model name, without the ollama: prefix. */
      embedding?: string;
      /** Inference document name. Absent: the provider name. */
      configName?: string;
      /** Anthropic API base URL. */
      anthropicEndpoint?: string;
      /** Local Ollama API base URL. */
      ollamaBase?: string;
      /** Ollama registry base URL. */
      ollamaRegistry?: string;
    };
    /**
     * The local directory where xynolog init created and registered the
     * knowledge base.
     */
    RootsInitResult: {
      path: string;
    };
    /** roots.list's params. */
    RootsListParams: {
      /** The version of the control API the request is written to. */
      apiVersion: components['schemas']['ApiVersion'];
    };
    /**
     * Every knowledge base this machine knows, as xynolog roots lists them: the
     * local roots first, then the codespace stacks.
     */
    RootsListResult: {
      /** Each root. */
      roots: components['schemas']['Root'][];
      /**
       * What xynolog roots warns of without failing: an invalid XYNOLOG_ROOT, a
       * clone whose project file is refused.
       */
      warnings?: string[];
    };
    /**
     * How a run ended without an answer: it `failed`, or somebody `stopped` it.
     * A run that answers is ended by its turn.
     */
    RunEnd: 'failed' | 'stopped';
    /**
     * Payload for conversation:run-ended domain event: a run ended without an
     * answer.
     */
    RunEndedPayload: {
      conversationId: components['schemas']['ConversationId'];
      runId: components['schemas']['RunId'];
      outcome: components['schemas']['RunEnd'];
      /**
       * Why, in words: a failure's message, or what cut the run off. Absent
       * when there is nothing to say.
       */
      reason?: string;
    };
    /**
     * The id of a run of a model, which is its own within its conversation. 1
     * to 128 of the letters `A`–`Z` and `a`–`z`, the digits, `_` and `-`.
     * Whoever starts the run chooses it.
     */
    RunId: string & { readonly __brand: 'RunId' };
    /**
     * A run's instance, by the name its caller gave it: unique among the
     * target's instances that run on this machine. A second dispatcher beside
     * the first is another instance. The launcher names the instance's
     * container from the target's key and this name.
     */
    RunInstance: string & { readonly __brand: 'RunInstance' };
    /**
     * One of a knowledge base's own services, which service.run runs: the seven
     * Xynolog services, as definitions/tables/service_telemetry/telemetry.ml
     * names them. The compiler holds the two lists to each other.
     */
    RunService:
      | 'archivist'
      | 'dispatcher'
      | 'gateway'
      | 'librarian'
      | 'smelter'
      | 'weaver'
      | 'worker';
    /**
     * Payload for conversation:run-started domain event: a model was given a
     * conversation to answer. With the texts it was given, the turns from the
     * oldest it was shown to the one it answers, and the calls and results of
     * their runs, what it read can be put together again.
     */
    RunStartedPayload: {
      conversationId: components['schemas']['ConversationId'];
      runId: components['schemas']['RunId'];
      /** The turn the run answers. */
      answersTurnId: components['schemas']['TurnId'];
      /**
       * Each text the model was given beside the conversation, its instructions
       * and its tool definitions, in the order it was given them. Empty when it
       * was given none.
       */
      given: components['schemas']['ResourceAtChecksum'][];
      /**
       * The oldest turn whose message the model was shown: a turn on the way
       * back from the one it answers, or that one.
       */
      shownFromTurnId: components['schemas']['TurnId'];
      /**
       * The oldest turn from which on the model was also shown the tool calls
       * and results of the runs that made the messages it was shown. Absent
       * when it was shown none.
       */
      callsShownFromTurnId?: components['schemas']['TurnId'];
    };
    /**
     * Who runs a daemon: the launcher, from `image` with `resources`, or
     * somebody else, reached at `external`. Exactly one of the two.
     */
    Runner: Record<string, never>;
    /**
     * A container runtime the launcher drives, as --runtime names it: Apple
     * container, Podman or Docker, listed in the order the launcher prefers
     * them when nothing chooses one, which is the order runtimes.status answers
     * them in.
     */
    Runtime: 'container' | 'podman' | 'docker';
    /** runtime.start's params: what xynolog runtime start takes. */
    RuntimeStartParams: {
      /** The version of the control API the request is written to. */
      apiVersion: components['schemas']['ApiVersion'];
      /** The container runtime to start. */
      runtime: components['schemas']['Runtime'];
    };
    /**
     * runtime.start's result: the runtime, which answers. A runtime that
     * answered already is answered at once.
     */
    RuntimeStartResult: {
      runtime: components['schemas']['Runtime'];
    };
    /**
     * One container runtime the launcher drives: whether this machine has it,
     * and whether it answers.
     */
    RuntimeState: {
      name: components['schemas']['Runtime'];
      /** Whether it is on the launcher's PATH. */
      found: boolean;
      verdict: components['schemas']['RuntimeVerdict'];
    };
    /**
     * Whether a container runtime answers the launcher's check of it: answers:
     * the check succeeded. refuses: the check ran and failed: the runtime's
     * service or daemon is not running. no-verdict: the check did not end
     * within its bound, or could not be run, as for a runtime this machine does
     * not have.
     */
    RuntimeVerdict: 'answers' | 'refuses' | 'no-verdict';
    /** runtimes.status's params. */
    RuntimesStatusParams: {
      /** The version of the control API the request is written to. */
      apiVersion: components['schemas']['ApiVersion'];
    };
    /**
     * The container runtimes the launcher drives, whether each answers, and
     * which one a start that names none would use.
     */
    RuntimesStatusResult: {
      /**
       * Each container runtime it drives, in the order it prefers them: whether
       * this machine has it, and whether it answers.
       */
      runtimes: components['schemas']['RuntimeState'][];
      /**
       * The machine's saved choice: xynolog settings runtime. Absent when none
       * is saved.
       */
      preference?: components['schemas']['Runtime'];
      /**
       * The runtime a start that names none uses for a knowledge base whose
       * record names none, and for a service several knowledge bases share when
       * no knowledge base's start starts it: the preference, else the first of
       * runtimes this machine has. Absent when there is none.
       */
      chosen?: components['schemas']['Runtime'];
    };
    /**
     * A resource returned by a search, carrying its relevance score and the
     * reason it matched.
     */
    ScoredResource: components['schemas']['ResourceDescriptor'] &
      ScoredResourceValue;
    /**
     * definitions/tables/sdk_telemetry/telemetry.ml: the telemetry a Xynolog
     * SDK's transports export over OTLP: its spans and metrics, the transport
     * each comes from, and the attributes each carries.
     */
    SdkTelemetryTelemetry: {
      /** The rule the table states, in prose. */
      $comment: string;
      spans: SdkTelemetryTelemetrySpansItem[];
      metrics: SdkTelemetryTelemetryMetricsItem[];
    };
    /**
     * A secret the document names and does not hold. The launcher hands it to
     * the service that needs it, from where the reference says it is.
     */
    SecretRef: {
      /**
       * The environment variable that holds the secret where the launcher runs.
       * Unset, the start that needs it is refused.
       */
      fromEnv: string;
    };
    /**
     * One W3C selector: a way of finding a segment of a resource. Tell them
     * apart by `type`, which is required on each and single-valued.
     */
    Selector:
      | components['schemas']['TextPositionSelector']
      | components['schemas']['TextQuoteSelector']
      | components['schemas']['SvgSelector']
      | components['schemas']['FragmentSelector'];
    SemanticMatch: {
      /** The chunk text that matched */
      text: string;
      /** Source resource ID */
      resourceId: components['schemas']['ResourceId'];
      /**
       * The source resource's display name, resolved from its view at gather
       * time. Required: a match card must name its source, and corpus matches
       * routinely come from outside the graph neighborhood, so there is no node
       * to borrow a name from. A match whose source no longer resolves to a
       * view is dropped by the producer rather than served nameless.
       */
      resourceName: string;
      /** Source annotation ID, if the match is from an annotation */
      annotationId?: components['schemas']['AnnotationId'];
      /** Cosine similarity score (0-1) */
      score: number;
      /** Entity types on the matched passage */
      entityTypes?: string[];
      /**
       * True when this passage's text was recognized from pixels (OCR of a
       * scanned page) rather than read from the document. Absent means read
       * directly — the common case — so the flag is only present where it
       * changes how the text should be trusted. It travels with the passage
       * because a consumer receives the chunk with no document attached and
       * cannot recompute how the text was obtained.
       */
      machineRead?: boolean;
    };
    /** The host and port a service listens at. */
    ServiceAddress: {
      host: string;
      port: number;
    };
    /**
     * The container a service runs in, as the launcher recorded it when it
     * started it: not as the stack's documents describe it now, which may have
     * changed since. These four members are all that is said of it. The
     * launcher passes secrets in a container's environment, so no answer holds
     * its environment, its mounts or its arguments.
     */
    ServiceContainer: {
      /** The container's name, as its runtime lists it. */
      name: string;
      /**
       * The image it was started from, with its digest when the launcher was
       * given one or verified one.
       */
      image: components['schemas']['Image'];
      /** The most memory it may use. */
      memory: components['schemas']['MemoryLimit'];
      /** When the launcher recorded its start. */
      startedAt: string;
    };
    /**
     * A group of services, as xynolog status reports them and --group names
     * them: a knowledge base's record and its index, the issuer that signs its
     * accounts in, the knowledge workers that do its jobs, the providers of its
     * models, and the telemetry that watches them all.
     */
    ServiceGroup:
      | 'record'
      | 'index'
      | 'issuer'
      | 'knowledge-workers'
      | 'providers'
      | 'telemetry';
    /** service.host's params. */
    ServiceHostParams: {
      /** The version of the control API the request is written to. */
      apiVersion: components['schemas']['ApiVersion'];
      /**
       * The container runtime to ask, as --runtime names it. Absent: the
       * machine's (runtimes.status's chosen).
       */
      runtime?: components['schemas']['Runtime'];
    };
    /**
     * Where this machine and a run's instance meet, under a runtime: the
     * address the launcher publishes an instance's ports on, and the address
     * the instance reaches this machine's listeners at. A caller writes it into
     * a document before the run.
     */
    ServiceHostResult: {
      runtime: components['schemas']['Runtime'];
      /**
       * The host address: an IP address or a host name, as the launcher's own
       * stack dials it under this runtime.
       */
      address: string;
    };
    /** The identity provider a service's account signs in at, by its issuer. */
    ServiceIdentity: {
      /** The issuer URL, exactly as tokens carry it in `iss`. */
      issuer: string;
    };
    /**
     * notifications/serviceOutput: one line a run's instance wrote, from its
     * start, every line, in the order of its stream, as the instance wrote it.
     * The launcher gives an instance none of its own secrets (R2), and keeps no
     * copy.
     */
    ServiceOutput: {
      requestId: components['schemas']['RequestId'];
      instance: components['schemas']['RunInstance'];
      stream: components['schemas']['OutputStream'];
      /** The line, without its newline. */
      line: string;
    };
    /**
     * One service of a stack, as xynolog status names it: its role, whatever
     * product fills it. Each is in one ServiceGroup, as
     * definitions/tables/control/service_groups.ml states, and these are in
     * that table's order. The compiler holds the two to each other, and
     * RunService's to these.
     */
    ServiceRole:
      | 'gateway'
      | 'archivist'
      | 'dispatcher'
      | 'messaging'
      | 'librarian'
      | 'smelter'
      | 'weaver'
      | 'graph'
      | 'vectors'
      | 'identity'
      | 'identity-store'
      | 'worker'
      | 'inference'
      | 'embedding'
      | 'collector'
      | 'traces'
      | 'metrics';
    /**
     * service.run's params: one instance of one of a knowledge base's own
     * services, run once from the image the target's stack documents name,
     * unsupervised, on the caller's document, arguments and environment.
     * contract/LAUNCHER-CONTROL.md, R1-R8.
     */
    ServiceRunParams: {
      /** The version of the control API the request is written to. */
      apiVersion: components['schemas']['ApiVersion'];
      /**
       * The knowledge base whose stack documents name the service's image, and
       * whose stack the instance belongs to: stack.stop of it removes the
       * instance too.
       */
      target: components['schemas']['LocalTarget'];
      /**
       * The container runtime to ask, as --runtime names it. Absent: the one
       * the stack's record names, else the first installed one.
       */
      runtime?: components['schemas']['Runtime'];
      /** The service whose image runs. */
      service: components['schemas']['RunService'];
      instance: components['schemas']['RunInstance'];
      /**
       * The configuration document's text, written as it is, at the path the
       * image's own arguments name: it need not be JSON. Absent: no file is at
       * that path.
       */
      document?: string;
      /**
       * The arguments the image's program is given in place of the image's own
       * (--config and the document's path). Absent: the image's own.
       */
      args?: string[];
      /**
       * Every variable the instance is given beside the image's own, by name:
       * nothing of the launcher's is added (R2). Empty: none.
       */
      environment: { [key: string]: string };
      /**
       * Directories of this machine, each mounted read-write at its own path,
       * so that a path the document names is the same inside the instance and
       * out (R4). Empty: none.
       */
      mounts: string[];
      /**
       * Directories put before the image's PATH, in order, each mounted at its
       * own path. Empty: the image's PATH as it is.
       */
      pathFirst: string[];
      /**
       * The ports the instance listens on, each published at the same number on
       * the host address (R3). Empty: none.
       */
      ports: number[];
    };
    /**
     * A run that ended: its instance exited. Sent once the instance's container
     * has exited, after all of its output.
     */
    ServiceRunResult: {
      instance: components['schemas']['RunInstance'];
      /**
       * The instance's exit status: the service's own, since nothing supervises
       * it (R1). An instance a signal ended exits with 128 and the signal's
       * number: 143 for SIGTERM, 137 for SIGKILL.
       */
      exitCode: number;
      /** Milliseconds from its container's start to its exit. */
      ranMs: number;
    };
    /** service.signal's params: a signal for a run's instance. */
    ServiceSignalParams: {
      /** The version of the control API the request is written to. */
      apiVersion: components['schemas']['ApiVersion'];
      /**
       * The knowledge base whose stack documents name the service's image, and
       * whose stack the instance belongs to: stack.stop of it removes the
       * instance too.
       */
      target: components['schemas']['LocalTarget'];
      /**
       * The container runtime to ask, as --runtime names it. Absent: the one
       * the stack's record names, else the first installed one.
       */
      runtime?: components['schemas']['Runtime'];
      instance: components['schemas']['RunInstance'];
      /**
       * term: SIGTERM, and SIGKILL 30 seconds later if it has not exited. kill:
       * SIGKILL, so nothing it would settle on the way out is settled.
       */
      signal: ServiceSignalParamsSignal;
    };
    /**
     * A signal sent, or not needed. The instance's exit is its run's answer,
     * not this one.
     */
    ServiceSignalResult: {
      /**
       * Whether the instance still ran when the signal came. false: it has
       * exited, and its run's answer is on its way; nothing was sent.
       */
      delivered: boolean;
    };
    /**
     * notifications/serviceStarted: a run's instance is running. Sent once,
     * before any of its output.
     */
    ServiceStarted: {
      requestId: components['schemas']['RequestId'];
      instance: components['schemas']['RunInstance'];
      /** The runtime's name for the instance's container. */
      container: string;
      /**
       * Where the instance reads its document: the path the image's own
       * arguments name. Present when the run gave a document.
       */
      documentPath?: string;
      /**
       * The host address the instance's ports are published on, as service.host
       * names it for the run's runtime.
       */
      address: string;
    };
    /**
     * One service, as xynolog status reads it: where it runs, its state, and
     * whether it answers. Nothing is reported that the launcher did not
     * observe: an endpoint is named only when the stack's record or the
     * descriptor names one, and a page to open only when the service answers.
     */
    ServiceStatus: {
      /** The service, as xynolog status names it. */
      role: components['schemas']['ServiceRole'];
      /**
       * For the role worker: which of the machine's workers, each of which is a
       * service of its own here.
       */
      worker?: components['schemas']['WorkerName'];
      /**
       * The group it belongs to: its role's, as
       * definitions/tables/control/service_groups.ml states it.
       */
      group: components['schemas']['ServiceGroup'];
      /**
       * The product its driver names (Neo4j, Keycloak), when its record names a
       * driver.
       */
      product?: string;
      /**
       * Where it runs: the runtime its container runs under, external (somebody
       * else runs it), or host (a process on this machine). Absent when nothing
       * runs it.
       */
      runsOn?: string;
      /**
       * running: its container runs. stopped: its container exists and does not
       * run (containerState says how). reachable, unreachable: somebody else
       * runs it, and its endpoint answers or does not. absent: there is no
       * container of it. not-configured: the stack's documents ask for none.
       * unknown: the runtime that would run it did not answer, so nothing of it
       * was inspected.
       */
      state: ServiceStatusState;
      /**
       * The runtime's own word for a container that is not running (exited,
       * created).
       */
      containerState?: string;
      /**
       * The container it runs in, when state is running or stopped and the
       * launcher recorded all of this when it started it. Absent where there is
       * no container to describe: somebody else runs the service, a process on
       * this machine does, its container is gone or was never asked for, or the
       * runtime did not answer.
       */
      container?: components['schemas']['ServiceContainer'];
      /** Whether its health endpoint answers. */
      healthy: boolean;
      /**
       * Whether its health counts toward its knowledge base's: a service the
       * documents ask for none of, and a telemetry backend --no-observe leaves
       * out, do not.
       */
      counted: boolean;
      /**
       * The endpoint the launcher asks its health of: an http URL, or
       * tcp://host:port.
       */
      probe?: string;
      /**
       * The page a person opens: the interfaces of Neo4j, Qdrant, Jaeger and
       * Prometheus, the collector's metrics readout. Present only when the
       * service answers. The collector's OTLP receiver is never one. It carries
       * no secret: a page that asks for a password or a key asks the person.
       */
      page?: string;
      /**
       * For the issuer the knowledge base signs in at, when it is the
       * machine's: its realm there.
       */
      realm?: string;
      /**
       * For a service several knowledge bases share: the name of each it
       * serves, as knowledgeBases names them.
       */
      serves?: string[];
    };
    /**
     * The launcher's own stored sign-in for a stack (xynolog login), never
     * Desktop's. No token is in it.
     */
    Session: {
      /**
       * valid: the stack's gateway accepts the stored token. expired: it
       * refuses it (a refresh, or xynolog login, renews it). unverified: the
       * stack did not answer. none: nothing is stored.
       */
      state: SessionState;
      /** The email the session was signed in as, when the store records one. */
      email?: string;
    };
    /**
     * A participant opened a live connection to this KB — an SSE stream on
     * /bus/subscribe. Presence is CONNECTION lifecycle, not login: a token can
     * be minted and sit unused, so what this reports is that someone is
     * WATCHING. One person with two tabs produces two of these, which is why
     * connectionId is required — the DID alone cannot tell two connections
     * apart, and a consumer that counts DIDs will undercount viewers.
     */
    SessionJoinedEvent: {
      /**
       * DID of the authenticated principal on that connection. A person or a
       * software agent — the bus does not distinguish.
       */
      participant: components['schemas']['UserId'];
      /**
       * Identifies this connection for its lifetime. The matching session:left
       * carries the same value.
       */
      connectionId: string;
    };
    /**
     * A participant's live connection to this KB ended — the SSE stream
     * aborted. Carries the same connectionId as the session:joined that opened
     * it, so a consumer tracking who is present can retire the right connection
     * rather than assuming one per participant.
     */
    SessionLeftEvent: {
      /** DID of the authenticated principal on that connection. */
      participant: components['schemas']['UserId'];
      /** The connectionId announced by the matching session:joined. */
      connectionId: string;
    };
    /**
     * definitions/tables/session/oauth.ml: the clients a Xynolog client signs
     * in to the issuer as, and the scope every sign-in asks for.
     */
    SessionOauth: {
      /** The rule the table states, in prose. */
      $comment: string;
      /** The clients the realm registers. */
      clients: SessionOauthClientsItem[];
      /** What every sign-in asks for. */
      scopes: SessionOauthScopes;
    };
    /** One setting the launcher keeps, as xynolog settings shows it. */
    Setting: {
      /** Its name, as xynolog settings takes it. */
      name: string;
      /**
       * Whether this is the machine-wide form of a knowledge-base setting
       * (secret-store --default).
       */
      default: boolean;
      /** What it applies to: every knowledge base on this machine, or one. */
      appliesTo: SettingAppliesTo;
      /** The values in effect, one per line xynolog settings shows. */
      values: components['schemas']['SettingLine'][];
      /** Whether settings.set and settings.unset change it. */
      settable: boolean;
      /** For one they do not: how it is changed instead. */
      changedBy?: string;
    };
    /**
     * One value of a setting, and where it came from, as xynolog settings shows
     * it. A secret's value is never one: a secret setting shows where the value
     * is kept.
     */
    SettingLine: {
      /** The value in effect. */
      value: string;
      /** Where it came from: a record, a document, the default. */
      source: string;
    };
    /** settings.get's params. */
    SettingsGetParams: {
      /** The version of the control API the request is written to. */
      apiVersion: components['schemas']['ApiVersion'];
      /** The setting, as xynolog settings names it. */
      name: string;
      /** The machine-wide form of a knowledge-base setting: --default. */
      default?: boolean;
      /**
       * A knowledge base's clone, by path or by the basename of a registered
       * root, as --root takes it. Absent: the clone the control server was
       * started in.
       */
      root?: string;
    };
    /** Emitted when the hover delay setting changes */
    SettingsHoverDelayChangedEvent: {
      hoverDelayMs: number;
    };
    /** settings.list's params. */
    SettingsListParams: {
      /** The version of the control API the request is written to. */
      apiVersion: components['schemas']['ApiVersion'];
      /**
       * A knowledge base's clone, by path or by the basename of a registered
       * root, as --root takes it. Absent: the clone the control server was
       * started in.
       */
      root?: string;
    };
    /**
     * Every setting the launcher keeps: the machine's, then the knowledge
     * base's.
     */
    SettingsListResult: {
      /** The knowledge base whose settings are listed, when one resolved. */
      root?: string;
      /**
       * Why no knowledge base resolved, when none did: its settings are not
       * listed.
       */
      unresolved?: string;
      /** Each setting. */
      settings: components['schemas']['Setting'][];
    };
    /** Emitted when the UI locale setting changes */
    SettingsLocaleChangedEvent: {
      locale: string;
    };
    /** settings.path's params. */
    SettingsPathParams: {
      /** The version of the control API the request is written to. */
      apiVersion: components['schemas']['ApiVersion'];
      /** Whose document: the worker's, the issuer's or the vector store's. */
      document: SettingsPathParamsDocument;
    };
    /**
     * Where a machine document is. When there is none, it is written from the
     * launcher's catalog first, as a start writes it; one that does not hold is
     * refused, as a start refuses it.
     */
    SettingsPathResult: {
      /** The document's path. */
      path: string;
    };
    /** settings.set's params. */
    SettingsSetParams: {
      /** The version of the control API the request is written to. */
      apiVersion: components['schemas']['ApiVersion'];
      /** The setting, as xynolog settings names it. */
      name: string;
      /** The machine-wide form of a knowledge-base setting: --default. */
      default?: boolean;
      /**
       * A knowledge base's clone, by path or by the basename of a registered
       * root, as --root takes it. Absent: the clone the control server was
       * started in.
       */
      root?: string;
      /** The value, checked as a start would check it. */
      value: string;
    };
    /** Emitted when the UI theme setting changes */
    SettingsThemeChangedEvent: {
      theme: SettingsThemeChangedEventTheme;
    };
    /** settings.unset's params. */
    SettingsUnsetParams: {
      /** The version of the control API the request is written to. */
      apiVersion: components['schemas']['ApiVersion'];
      /** The setting, as xynolog settings names it. */
      name: string;
      /** The machine-wide form of a knowledge-base setting: --default. */
      default?: boolean;
      /**
       * A knowledge base's clone, by path or by the basename of a registered
       * root, as --root takes it. Absent: the clone the control server was
       * started in.
       */
      root?: string;
    };
    /**
     * definitions/tables/sign_in_store/names.ml: the names of the store's files
     * in the state home, and where on its lock a Windows writer locks.
     */
    SignInStoreNames: {
      /** The rule the table states, in prose. */
      $comment: string;
      /** The store's name in the state home. */
      document: SignInStoreNamesDocument;
      /** The lock's name in the state home. */
      lock: SignInStoreNamesLock;
      /**
       * The high 32 bits of the offset of the first byte a Windows writer locks
       * (LockFileEx's OffsetHigh).
       */
      windowsLockOffsetHigh: SignInStoreNamesWindowsLockOffsetHigh;
      /** How many bytes a Windows writer locks, from that offset. */
      windowsLockLength: SignInStoreNamesWindowsLockLength;
    };
    /**
     * definitions/tables/sign_in_store/owner_only.ml: how a writer keeps a
     * directory and a file to its owner.
     */
    SignInStoreOwnerOnly: {
      /** The rule the table states, in prose. */
      $comment: string;
      /** A mode, on a system that has modes. */
      directoryMode: SignInStoreOwnerOnlyDirectoryMode;
      /** A mode, on a system that has modes. */
      fileMode: SignInStoreOwnerOnlyDirectoryMode;
      /** An access list, on Windows. */
      directoryAccessList: SignInStoreOwnerOnlyDirectoryAccessList;
      /** An access list, on Windows. */
      fileAccessList: SignInStoreOwnerOnlyDirectoryAccessList;
    };
    /**
     * The payload of `smelt:settled`: the Smelter's decision for one resource's
     * content, keyed by the checksum of the bytes it inspected. `indexed`: the
     * content is in the vector index. `skipped`: it declined, and `reason` says
     * why.
     */
    SmeltSettled: {
      /** The resource whose content was inspected. */
      resourceId: components['schemas']['ResourceId'];
      /** The checksum of the bytes inspected. */
      contentChecksum: string;
      outcome: SmeltSettledOutcome;
      /** Why the content was skipped. */
      reason?: SmeltSettledReason;
    };
    /**
     * The two numbers a text is cut by before it is embedded, both in tokens, a
     * token being taken as four code points.
     */
    SmelterChunking: {
      /** The size of a chunk. */
      chunkSize: number;
      /** How much of a chunk the next one repeats. */
      overlap: number;
    };
    /**
     * Everything a Smelter reads at boot: nothing in it is defaulted by the
     * Smelter. Whoever starts a Smelter writes it, from the knowledge base's
     * stack documents, and the Smelter reads it from the path its `--config`
     * flag names. This schema is the contract, and a Smelter needs no launcher.
     * Started without `--config`, or with a path that names no file, the
     * Smelter refuses to start and says which. No secret is a value here: an
     * embedding provider's key is named by the environment variable that holds
     * it, and the Smelter's own service account is `XYNOLOG_OIDC_CLIENT_ID` and
     * `XYNOLOG_OIDC_CLIENT_SECRET` in its environment. A document that is not
     * this schema's is refused at boot, by its first fault
     * (definitions/tables/service_environment/boot_refusals.ml's `invalid`).
     */
    SmelterConfig: {
      kb: components['schemas']['KbIdentity'];
      /** The URL the Smelter reaches the gateway at: its route to the bus. */
      gatewayUrl: string;
      /** The issuer the Smelter's service account signs in at. */
      identity: components['schemas']['ServiceIdentity'];
      /**
       * Where the Archivist listens. The Smelter reads a resource's bytes from
       * it, as its service account.
       */
      archivist: components['schemas']['ServiceAddress'];
      embedding: components['schemas']['EmbeddingConfig'];
      vectors: components['schemas']['VectorsConfig'];
      chunking: components['schemas']['SmelterChunking'];
      cursorsPath: components['schemas']['CursorsPath'];
      /** The port the Smelter answers `/health` on. */
      port: number;
      logLevel: components['schemas']['LogLevel'];
      logFormat: components['schemas']['LogFormat'];
    };
    /**
     * The Smelter's health answer (SMELTER.md § Health): seven members, each
     * from what the Smelter holds, for it asks nothing of the gateway, its
     * embedding provider or its vector database to answer. `status` is `ok`
     * whenever it answers, and says what else is so in the members beside it.
     */
    SmelterHealth: {
      status: 'ok';
      /**
       * The DID of the knowledge base it serves: the one its settings name,
       * which that knowledge base said it is before the Smelter reached its
       * index.
       */
      kb: components['schemas']['KbDid'];
      /**
       * The state of its own stream of the record, one of
       * definitions/tables/client/connection_states.ml's. Events are delivered
       * to it while it is `open`.
       */
      stream: components['schemas']['ConnectionState'];
      /**
       * How far it has followed the record. Its sweep is also `due` where its
       * start's reconcile failed.
       */
      following: components['schemas']['FollowerFollowing'];
      /**
       * How many events it has applied since it started: events of the kinds
       * that do something, and not refused. Neither an event taken as nothing
       * nor the work of a reconcile or a rebuild is counted.
       */
      eventsProcessed: number;
      /**
       * How far the latest reconcile has got: the pass's `summary` when it is
       * done, or its `error` when it failed.
       */
      reconcile: SmelterHealthReconcile;
      /**
       * What the Smelter holds its index to, and what this start did for that.
       */
      index: SmelterHealthIndex;
    };
    /**
     * What a Smelter's reconcile came to (SMELTER.md § Reconcile), as its
     * health reports a pass that is done (SmelterHealth's `reconcile.summary`).
     * The first four add up to how many resources it set out to index, less any
     * whose indexing was no longer wanted when its turn came.
     */
    SmelterReconcileSummary: {
      /** How many resources it set out to index were indexed. */
      resourcesEmbedded: number;
      /**
       * How many were skipped, by the reason each was skipped for: a reason
       * `smelt:settled` carries (SmeltSettled).
       */
      resourcesSkipped: { [key: string]: number };
      /** How many could not be read. */
      resourcesUnavailable: number;
      /** How many failed. */
      resourcesFailed: number;
      /** How many resources it planned to rewrite the entity types of. */
      resourcesRestamped: number;
      /** How many resources it planned to take out of the index. */
      resourceVectorsDeleted: number;
      /** How many annotations it planned to index. */
      annotationsEmbedded: number;
      /** How many annotations it planned to rewrite the entity types of. */
      annotationsRestamped: number;
      /** How many annotations it planned to take out of the index. */
      annotationVectorsDeleted: number;
      /**
       * How many resources of the catalog are of a media type that has text.
       */
      resourcesEligible: number;
      /** How many resources have points when it ends. */
      resourcesIndexed: number;
    };
    SpecificResource: {
      type: 'SpecificResource';
      /** The id of the resource this body leads to */
      source: components['schemas']['ResourceId'];
      /**
       * The part of `source` this body leads to, where it leads to a part: a
       * generated text's citation names the passage it cites so. Absent where
       * it leads to the resource as a whole.
       */
      selector?: components['schemas']['AnnotationSelector'];
      /** Why this body is included */
      purpose?: components['schemas']['BodyPurpose'];
    };
    /**
     * The group and version of Xynolog's kinds. The group names who defines a
     * kind, under the domain the knowledge bases' DIDs use; which knowledge
     * base a document is about is said inside it.
     */
    StackApiVersion: 'xynolog.org/v1alpha1';
    /**
     * A knowledge base's record and the services that keep it: the Gateway, the
     * Dispatcher, the Archivist, and the broker between them. They live and die
     * with the knowledge base.
     */
    StackKnowledgeBase: {
      apiVersion: components['schemas']['StackApiVersion'];
      kind: 'KnowledgeBase';
      metadata: components['schemas']['Metadata'];
      /** The knowledge base's services, and how each runs. */
      spec: StackKnowledgeBaseSpec;
    };
    /**
     * stack.start's params: what xynolog start takes, but its help and its
     * narration switches.
     */
    StackStartParams: {
      /** The version of the control API the request is written to. */
      apiVersion: components['schemas']['ApiVersion'];
      /**
       * Which knowledge base's stack. Absent: the one the command line chooses,
       * standing where the control server was started.
       */
      target?: components['schemas']['Target'];
      /**
       * The container runtime to ask, as --runtime names it; a start that
       * succeeds saves it as the machine's choice. Absent: the one the stack's
       * record names, else runtimes.status's chosen.
       */
      runtime?: components['schemas']['Runtime'];
      /**
       * The Inference document to run, as --config names it. Absent: the
       * knowledge base's recorded preference, else the default.
       */
      config?: string;
      /** Just this one service, as --service names it. */
      service?: string;
      /** Just this one group of services, as --group names it. */
      group?: components['schemas']['ServiceGroup'];
      /**
       * Just this one worker, as --worker names it. Refused beside service or
       * group, whose worker is every worker.
       */
      worker?: components['schemas']['WorkerName'];
      /**
       * For a codespace target: which of the repository's codespaces, as
       * --codespace names it.
       */
      codespaceName?: string;
      /**
       * For a codespace target being created: its VM class, as --machine names
       * it.
       */
      machine?: string;
      /**
       * For a codespace target being created: inactivity before it stops, as
       * --idle-timeout takes it.
       */
      idleTimeout?: string;
      /**
       * For a codespace target being created: how long a stopped codespace is
       * kept, as --retention-period takes it.
       */
      retentionPeriod?: string;
      /**
       * Whether to start the telemetry backends, Jaeger and Prometheus. false
       * is --no-observe. Absent: true.
       */
      observe?: boolean;
      /**
       * Where a started Ollama keeps its models, as --ollama-cache names it.
       * Absent: the host's ~/.ollama when there is one, else the named volume —
       * what the command line's prompt does when nobody answers it.
       */
      ollamaCache?: StackStartParamsOllamaCache;
      /**
       * Whether to run nothing, and report each runtime command a start would
       * run as a command progress line.
       */
      dryRun?: boolean;
    };
    /**
     * A start that ran to its end: the stack as status reads it afterwards. A
     * start that failed is an error, whatever it started before it did; its
     * progress lines say what it did.
     */
    StackStartResult: {
      /** Whether the start ran nothing. */
      dryRun: boolean;
      /**
       * The started knowledge base's stack, as status reads it after the start.
       * Absent from a dry run, and from a start of services no knowledge base
       * owns.
       */
      knowledgeBase?: components['schemas']['KnowledgeBaseStatus'];
      /**
       * The shared services, as status reads them after the start. Absent from
       * a dry run.
       */
      shared?: components['schemas']['ServiceStatus'][];
    };
    /** stack.stop's params: what xynolog stop takes, but its help. */
    StackStopParams: {
      /** The version of the control API the request is written to. */
      apiVersion: components['schemas']['ApiVersion'];
      /**
       * Which knowledge base's stack. Absent: the one the command line chooses,
       * standing where the control server was started.
       */
      target?: components['schemas']['Target'];
      /**
       * The container runtime to ask, as --runtime names it. Absent: the one
       * the stack's record names, else every installed one.
       */
      runtime?: components['schemas']['Runtime'];
      /** Just this one service, as --service names it. */
      service?: string;
      /** Just this one group of services, as --group names it. */
      group?: components['schemas']['ServiceGroup'];
      /**
       * Just this one worker, as --worker names it. Refused beside service or
       * group, whose worker is every worker.
       */
      worker?: components['schemas']['WorkerName'];
      /**
       * For a codespace target: destroy the codespace, state and all, and
       * forget its record. The command line's --delete. Refused without
       * deleteConfirmed.
       */
      delete?: boolean;
      /**
       * That the person confirmed the deletion: delete is refused with
       * control.confirmation-required without it.
       */
      deleteConfirmed?: boolean;
      /**
       * Whether to stop nothing, and report each runtime command a stop would
       * run as a command progress line.
       */
      dryRun?: boolean;
    };
    /**
     * A stop that ran to its end: what status reads afterwards. A stop that
     * failed is an error.
     */
    StackStopResult: {
      /** Whether the stop stopped nothing. */
      dryRun: boolean;
      /**
       * The knowledge bases still recorded, as status reads them after the
       * stop. Absent from a dry run.
       */
      knowledgeBases?: components['schemas']['KnowledgeBaseStatus'][];
      /**
       * The shared services, as status reads them after the stop. Absent from a
       * dry run.
       */
      shared?: components['schemas']['ServiceStatus'][];
    };
    StatusResponse: {
      status: string;
      version: string;
      features: StatusResponseFeatures;
      message: string;
      authenticatedAs?: string;
    };
    /** status.snapshot's params. */
    StatusSnapshotParams: {
      /** The version of the control API the request is written to. */
      apiVersion: components['schemas']['ApiVersion'];
      /**
       * Which knowledge base's stack. Absent: the one the command line chooses,
       * standing where the control server was started.
       */
      target?: components['schemas']['Target'];
      /**
       * The container runtime to ask, as --runtime names it. Absent: the one
       * the stack's record names, else every installed one.
       */
      runtime?: components['schemas']['Runtime'];
    };
    /**
     * What xynolog status reports: each knowledge base with its own services,
     * and each service the knowledge bases share, once, with the knowledge
     * bases it serves.
     */
    StatusSnapshotResult: {
      /**
       * The target's stack; with no target, the stack of the knowledge base the
       * control server stands in, else every recorded one.
       */
      knowledgeBases: components['schemas']['KnowledgeBaseStatus'][];
      /**
       * The services every knowledge base shares, group by group, and those the
       * machine serves for the knowledge bases that name them.
       */
      shared: components['schemas']['ServiceStatus'][];
    };
    /**
     * One part of the left side of a rule of the Steward's, or of a way for a
     * word of the rules to be so: that a word is so of some variables, or that
     * it is not.
     */
    StewardRulePart: {
      /** Stated where the word must not be so. */
      not?: true;
      /**
       * A fact of definitions/tables/steward/words.ml, or a word that is
       * defined.
       */
      word: string;
      /** Its variables, in order. */
      of: string[];
    };
    /**
     * One entry of the storage-uri index: `storageUri` of
     * definitions/tables/archivist/derived.ml. It answers which resource holds
     * the file at a place in the working tree, as its display or as another of
     * its representations. Written as JSON indented by two spaces, `uri` first.
     */
    StorageUriEntry: {
      /**
       * The one URI of a path in the working tree: `file://` and the path from
       * the knowledge base's root, with no `/` before it and no empty or `.`
       * part, however the record spells it.
       */
      uri: string;
      resourceId: components['schemas']['ResourceId'];
    };
    /**
     * A persisted domain event with metadata. Flat shape — event fields and
     * metadata are peers.
     */
    StoredEventResponse: {
      /** Unique event ID (UUID) */
      id: string;
      /** Event type (flow verb name, e.g. mark:added) */
      type: string;
      /** When the event occurred */
      timestamp: string;
      /** DID of the user who triggered the event */
      userId: components['schemas']['UserId'];
      /**
       * What the emitter did this with, each thing by its name, as the command
       * or upload that appended this event states it: their own word, which
       * nothing checks. Who they are, `userId`, is verified. Absent when they
       * stated nothing, and on an event no emitter's command appended.
       */
      instrument?: components['schemas']['Instrument'][];
      /**
       * The resource whose stream the event is in. Absent from an event of any
       * other stream.
       */
      resourceId?: components['schemas']['ResourceId'];
      /** Event schema version */
      version: number;
      /** Event-type-specific payload */
      payload: { [key: string]: unknown };
      metadata: components['schemas']['EventMetadata'];
    };
    /**
     * Base MIME types (no parameters) admitted by Xynolog. Membership is the
     * create/yield gate — every member is storable, nameable, and uploadable.
     * What more the system can do with a type (render, annotate, extract text,
     * author) is curated per type in @xynolog/core's media-type registry, which
     * is keyed by this enum.
     */
    SupportedMediaType:
      | 'text/plain'
      | 'text/markdown'
      | 'text/html'
      | 'text/css'
      | 'text/csv'
      | 'text/xml'
      | 'application/json'
      | 'application/xml'
      | 'application/yaml'
      | 'application/x-yaml'
      | 'application/pdf'
      | 'application/msword'
      | 'application/vnd.openxmlformats-officedocument.wordprocessingml.document'
      | 'application/vnd.ms-excel'
      | 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet'
      | 'application/vnd.ms-powerpoint'
      | 'application/vnd.openxmlformats-officedocument.presentationml.presentation'
      | 'application/zip'
      | 'application/gzip'
      | 'application/x-tar'
      | 'application/x-7z-compressed'
      | 'application/octet-stream'
      | 'application/wasm'
      | 'image/png'
      | 'image/jpeg'
      | 'image/gif'
      | 'image/webp'
      | 'image/svg+xml'
      | 'image/bmp'
      | 'image/tiff'
      | 'image/x-icon'
      | 'application/vnd.apple.drawing'
      | 'application/vnd.xynolog.anchored-text+json'
      | 'video/mp4'
      | 'video/mpeg'
      | 'video/webm'
      | 'video/ogg'
      | 'video/quicktime'
      | 'video/x-msvideo'
      | 'audio/mpeg'
      | 'audio/wav'
      | 'audio/ogg'
      | 'audio/webm'
      | 'audio/aac'
      | 'audio/flac'
      | 'audio/mp4'
      | 'text/javascript'
      | 'application/javascript'
      | 'text/x-typescript'
      | 'application/typescript'
      | 'text/x-python'
      | 'text/x-java'
      | 'text/x-c'
      | 'text/x-c++'
      | 'text/x-csharp'
      | 'text/x-go'
      | 'text/x-rust'
      | 'text/x-ruby'
      | 'text/x-php'
      | 'text/x-swift'
      | 'text/x-kotlin'
      | 'text/x-shell'
      | 'font/woff'
      | 'font/woff2'
      | 'font/ttf'
      | 'font/otf';
    SvgSelector: {
      type: 'SvgSelector';
      /** SVG markup defining the region (must include xmlns attribute) */
      value: string;
    };
    /**
     * What a state home differs by
     * (definitions/schemas/sign_in_store/README.md): macOS, Windows, and every
     * other system.
     */
    System: 'macos' | 'windows' | 'other';
    /**
     * A single category within a tag schema (e.g. 'Issue' in IRAC,
     * 'distinguished' in legal-citation-treatment). Each category carries
     * methodology-bound semantics: a name, a description, and examples used in
     * the LLM prompt.
     */
    TagCategory: {
      name: string;
      description: string;
      examples: string[];
    };
    /**
     * A structural-analysis schema (e.g. legal-irac, scientific-imrad,
     * argument-toulmin). Defines a methodology framework as an id, name,
     * description, domain hint, and an ordered list of categories. KBs and
     * their skills register schemas with the runtime registry via
     * `frame.addTagSchema(...)` at session start.
     */
    TagSchema: {
      id: string;
      name: string;
      description: string;
      /**
       * Free-form domain hint (e.g. 'legal', 'scientific', 'general'). Used in
       * the LLM prompt to tune the model's analysis voice. KB authors choose.
       */
      domain: string;
      tags: components['schemas']['TagCategory'][];
    };
    /**
     * Payload for frame:tag-schema-added domain event, in the vocabulary's
     * stream: no resourceId, and its fan-out is global to the KB.
     */
    TagSchemaAddedPayload: {
      schema: components['schemas']['TagSchema'];
    };
    /**
     * The knowledge base's tag schemas: `tagSchemas` of
     * definitions/tables/archivist/derived.ml, the sum of the
     * `frame:tag-schema-added` events. Written as JSON indented by two spaces.
     */
    TagSchemasProjection: {
      /**
       * Every tag schema added, sorted by `id`. A schema added again under an
       * `id` replaces the one held.
       */
      tagSchemas: components['schemas']['TagSchema'][];
    };
    /**
     * What a tagging job takes: passages of the resource are marked with
     * categories of one tag schema.
     */
    TaggingJobParams: {
      motivation: 'tagging';
      /** The tag schema to tag by. It is one the knowledge base registers. */
      schemaId: string;
      /** The categories of that schema to tag with. */
      categories: string[];
      /** The language the annotations' own text is written in. BCP 47. */
      language?: string;
      /** The language of the resource being read. BCP 47. */
      sourceLanguage?: string;
    };
    /**
     * Which knowledge base an operation acts on: a local clone's stack, or a
     * codespace's. The launcher resolves it as the command line resolves --root
     * and --repo, and refuses a choice it would have to guess.
     */
    Target: {
      /**
       * Where the stack runs: on this machine (local), or on a GitHub codespace
       * whose knowledge base is forwarded here (codespace).
       */
      kind: components['schemas']['KbPlacement'];
      /**
       * For a local target: the knowledge base's clone, by path or by the
       * basename of a registered root, as --root takes it. Absent: the local
       * stack the command line chooses with --runtime, standing where the
       * control server was started.
       */
      root?: string;
      /** For a codespace target: the GitHub repository, as --repo takes it. */
      repo?: string;
    };
    TextPositionSelector: {
      type: 'TextPositionSelector';
      /**
       * Offset into the resource's decoded text, exactly as decoded, in Unicode
       * code points from its start: where the selected text starts.
       */
      start: number;
      /**
       * Offset into the resource's decoded text, exactly as decoded, in Unicode
       * code points from its start: just past where the selected text ends.
       */
      end: number;
    };
    TextQuoteSelector: {
      type: 'TextQuoteSelector';
      exact: string;
      prefix?: string;
      suffix?: string;
    };
    TextualBody: {
      type: 'TextualBody';
      /** The text content (e.g., entity type name) */
      value: string;
      /** Why this body is included */
      purpose?: components['schemas']['BodyPurpose'];
      /** MIME type (defaults to text/plain) */
      format?: string;
      /** BCP 47 language tag */
      language?: string;
    };
    /**
     * A value within a tool call's arguments: any JSON, with no member, at any
     * depth, under a name a credential goes by.
     */
    ToolArgument: unknown & { readonly __brand: 'ToolArgument' };
    /**
     * A tool call's arguments, by name, as the model gave them, in no model
     * API's shape. A member under a name a credential goes by is refused,
     * however deep in them it is; a credential under any other name is recorded
     * as any argument is.
     */
    ToolArguments: { [key: string]: components['schemas']['ToolArgument'] } & {
      readonly __brand: 'ToolArguments';
    };
    /** A model's call of a tool: which tool, and with what. */
    ToolCall: {
      callId: components['schemas']['CallId'];
      /** The tool's name, as the model was given it. */
      tool: string;
      arguments: components['schemas']['ToolArguments'];
    };
    /** A tool call of a run, with what became of it. */
    ToolCallMade: {
      callId: components['schemas']['CallId'];
      /** The tool's name, as the model was given it. */
      tool: string;
      arguments: components['schemas']['ToolArguments'];
      /**
       * What became of it. Absent until that is recorded: the call was cut off,
       * or is under way.
       */
      result?: components['schemas']['ToolCallResult'];
    };
    /**
     * What became of a tool call: the tool `returned`, it `failed`, or the
     * person `declined` the call, so that it was never made.
     */
    ToolCallOutcome: 'returned' | 'failed' | 'declined';
    /**
     * What became of a tool call, and what the model was told, as the
     * conversation's log recorded it.
     */
    ToolCallResult: {
      outcome: components['schemas']['ToolCallOutcome'];
      /**
       * What the model was told of it, word for word: the tool's result, its
       * failure, or that the person declined.
       */
      told: string;
      /** Who recorded it: the event's `userId`. */
      by: components['schemas']['Agent'];
      /**
       * What they recorded it with, by their own account: the application, or
       * the program that ran the tool. Absent when they said nothing.
       */
      instrument?: components['schemas']['Instrument'][];
      /** When it was recorded. */
      returned: string;
    };
    /**
     * The tools a model called at once in a run, and what it said beside them.
     */
    ToolCallsMade: {
      /**
       * What the model said beside its calls, in its own words. Absent when it
       * said nothing.
       */
      said?: string;
      /** Each call, in the order the model made them. */
      calls: components['schemas']['ToolCallMade'][];
      /** Who recorded the calls: the event's `userId`. */
      by: components['schemas']['Agent'];
      /**
       * What the calls were made with, by their own account. Absent when they
       * said nothing.
       */
      instrument?: components['schemas']['Instrument'][];
      /** When the calls were recorded, before any was run. */
      called: string;
    };
    /**
     * Payload for conversation:tool-returned domain event: what became of one
     * tool call, and what the model was told.
     */
    ToolReturnedPayload: {
      conversationId: components['schemas']['ConversationId'];
      runId: components['schemas']['RunId'];
      callId: components['schemas']['CallId'];
      outcome: components['schemas']['ToolCallOutcome'];
      /**
       * What the model was told of it, word for word: the tool's result, its
       * failure, or that the person declined.
       */
      told: string;
    };
    /**
     * Payload for conversation:tools-called domain event: a model called tools,
     * all at once. It is recorded before any of them is run.
     */
    ToolsCalledPayload: {
      conversationId: components['schemas']['ConversationId'];
      runId: components['schemas']['RunId'];
      /**
       * What the model said beside its calls, in its own words. Absent when it
       * said nothing.
       */
      said?: string;
      /** Each call, in the order the model made them. */
      calls: components['schemas']['ToolCall'][];
    };
    /**
     * A W3C trace context, as a relayed frame's trace field carries it
     * (definitions/tables/bus/registry.ml `trace`) and a held job states it as
     * its `trace`: the trace a frame was sent under, so its reader's work is
     * recorded in the same trace.
     */
    TraceCarrier: {
      /** W3C `traceparent` (`00-<traceId>-<spanId>-<flags>`). */
      traceparent: string;
      /** W3C `tracestate`, when the trace has one. */
      tracestate?: string;
    };
    /**
     * Payload for yield:turn-added domain event: a message joined a
     * conversation.
     */
    TurnAddedPayload: {
      conversationId: components['schemas']['ConversationId'];
      turnId: components['schemas']['TurnId'];
      /**
       * The turn this one comes after. Absent for a turn that comes after none:
       * the conversation's first, or a second beginning of it.
       */
      priorTurnId?: components['schemas']['TurnId'];
      /**
       * The resource that is the turn's message, and the content it then had.
       */
      message: components['schemas']['ResourceAtChecksum'];
      /**
       * The run of a model that made the message. The turn ends it. Absent when
       * no run did.
       */
      runId?: components['schemas']['RunId'];
    };
    /**
     * A turn's id, which is its own within its conversation. 1 to 128 of the
     * letters `A`–`Z` and `a`–`z`, the digits, `_` and `-`. Whoever adds the
     * turn chooses it, and sends it again with every attempt at that turn.
     */
    TurnId: string & { readonly __brand: 'TurnId' };
    /**
     * The furthest a single unit got, and what it had counted when it got
     * there. A unit left partway is resumed from its cursor rather than redone.
     * A finished unit keeps its cursor: `next` at the length of the text,
     * `size` the size its last piece was cut at, and its final `found`,
     * `emitted` and `errors`, so that an attempt that skips the unit still
     * counts it. A cursor never says a unit is finished, wherever it stands:
     * `completedUnits` does. A unit is an entity type for a linking job, a
     * category for a tagging job, and the job's own motivation for every other
     * — which is why a unit-grain checkpoint alone is too coarse: those three
     * have exactly one unit, so nothing could be recorded until the whole
     * document was done.
     *
     * MERGE IS MONOTONE PER UNIT, not a union. `completedUnits` is a set and
     * converges under concurrent snapshots because a set only grows; a cursor
     * converges only if a stale snapshot can never move it backward.
     *
     * IT CARRIES THE UNIT'S RUNNING TALLIES TOO, and they are required. A
     * resumed unit counts only the chunks it actually runs, so without them a
     * retry's terminal record reports the remainder of the document as if it
     * were the whole — measured at a `found` of 19 where the document yielded
     * 25. The position and the tallies are ONE observation of the same
     * committed chunk; splitting them would let a resume take the saving and
     * still report a number nobody can trust.
     */
    UnitCursor: {
      /**
       * Unicode code points of the text consumed once the last COMMITTED chunk
       * completed — the resume position, and the length of the text for a unit
       * whose last chunk it was. Deliberately the chunk's `next`, never its
       * `at`: the checkpoint must not lead the log, so it records where a chunk
       * that is already durable ended, not where the in-flight one began.
       * Recording `at` would make a resume re-run the chunk it already paid
       * for.
       */
      next: number;
      /**
       * The token size that last committed chunk was cut at — the calibration
       * the attempt paid for over the chunks before it. A resume seeds from
       * this and then takes ONE adaptive step, as if the last outcome were a
       * failure, which it was: the job died. Seeding alone would re-cut the
       * failing piece identically; opening at the default would discard the
       * calibration.
       */
      size: number;
      /**
       * Items detection has returned for this unit through the last committed
       * chunk — the numerator a resumed attempt continues from rather than
       * restarting at zero. Counts what was proposed, before dedupe.
       */
      found: number;
      /**
       * Annotations actually committed for this unit through the last committed
       * chunk, after dedupe. With `found` and `errors` it is what the job's
       * terminal result reports, so a resumed unit seeds all three and its
       * record describes the whole document rather than one attempt's share.
       */
      emitted: number;
      /**
       * Items detection returned for this unit through the last committed chunk
       * that could not be anchored in the text. Carried with the other two
       * tallies so that a resumed job reports the whole document's, and not
       * only its last attempt's.
       */
      errors: number;
    };
    UpdateAnnotationBodyRequest: {
      /**
       * Resource ID containing the annotation (required for O(1) Layer 3
       * lookup)
       */
      resourceId: components['schemas']['ResourceId'];
      /** Array of body modification operations to apply */
      operations: components['schemas']['BodyOperation'][];
    };
    /**
     * A sign-in waits for a person: open the verification page and enter the
     * code. The code is sent here and nowhere else — in no progress line, no
     * log record and no diagnostic.
     */
    UserAction: {
      requestId: components['schemas']['RequestId'];
      /** The page where the person enters the code. */
      verificationUri: string;
      /** The page with the code already in it, when the issuer offers one. */
      verificationUriComplete?: string;
      /** The code the person enters. */
      userCode: string;
      /** How long the code is good for, from when it was issued. */
      expiresInSeconds: number;
    };
    /**
     * The identity of whoever did something, a person or a software agent
     * alike: a DID (`did:web:<domain>:users:<subject>`,
     * `did:web:<domain>:agents:<subject>`), with no whitespace in it. Never a
     * name, an address, or a row in a table. What follows `did:` is not
     * constrained further: a subject is the issuer's, percent-encoded, and that
     * encoding leaves some punctuation as it is.
     */
    UserId: string & { readonly __brand: 'UserId' };
    /**
     * The authenticated principal, as this knowledge base names it.
     *
     * The `did` is the identity: it is what the bus stamps on every event, what
     * resource creation is attributed to, and what a client must compare
     * against to recognise its own work in the data. It is the only identifier:
     * a row id would appear nowhere else in the system and correlate with
     * nothing.
     *
     * The remaining fields exist to be displayed, and all of them come from the
     * token's own claims.
     */
    UserResponse: {
      /**
       * The authenticated principal's DID: `did:web:<domain>:agents:<subject>`
       * for an agent, whose token's `kind` claim is `agent`, and
       * `did:web:<domain>:users:<subject>` for a person, where the subject is
       * the issuer claim the knowledge base names its principals by
       * (`identity.subjectClaim`).
       */
      did: components['schemas']['UserId'];
      /**
       * The address the token carries, when it carries one: an agent's account
       * need not have one.
       */
      email: string | null;
      name: string | null;
      image: string | null;
      /**
       * The knowledge base's domain: the authority the principal is named
       * under.
       */
      domain: string;
    };
    /**
     * The vector store the launcher runs for the knowledge bases on a machine,
     * each knowledge base's index in collections of its own. It belongs to no
     * knowledge base, so its document is kept in the launcher's state home, in
     * `stack/vectors.yaml`, not in a knowledge base's repository. A knowledge
     * base keeps its index in it by naming `shared` at `spec.vectors`.
     */
    VectorStore: {
      apiVersion: components['schemas']['StackApiVersion'];
      kind: 'VectorStore';
      metadata: components['schemas']['Metadata'];
      /** The vector store, and where it is published. */
      spec: VectorStoreSpec;
    };
    /**
     * The vector index a service writes or searches, and what that kind of
     * index needs to be reached: one of the kinds `xynolog-vectors` has a store
     * for, told apart by `type`.
     */
    VectorsConfig:
      | components['schemas']['QdrantVectorsConfig']
      | components['schemas']['MemoryVectorsConfig'];
    /**
     * An embedding model served by Voyage AI. No service has been run against
     * Voyage itself.
     */
    VoyageEmbeddingConfig: {
      type: 'voyage';
      /** The model asked for, by Voyage's name for it. */
      model: string;
      /**
       * The whole address of Voyage's embeddings call
       * (`https://api.voyageai.com/v1/embeddings`).
       */
      endpoint: string;
      /**
       * The environment variable holding the Voyage API key. The key is never a
       * value here.
       */
      apiKeyEnv: string;
    };
    /**
     * The payload of `weave:applied`: the Weaver has applied a resource's
     * events to the graph up to this sequence number. Emitted after applying an
     * event, or a batch's last event.
     */
    WeaveApplied: {
      /** The resource whose events were applied. */
      resourceId: components['schemas']['ResourceId'];
      /** The resource-stream sequence of the last applied event. */
      sequenceNumber: number;
    };
    /**
     * Bus command to rebuild the graph projection from the event log — the
     * whole graph when resourceId is absent, one resource when present. Served
     * by the Weaver; replaces direct rebuild access, which does not survive the
     * Weaver's container split.
     */
    WeaveRebuildCommand: {
      /**
       * When present, rebuild only this resource; otherwise clear and rebuild
       * the entire graph.
       */
      resourceId?: components['schemas']['ResourceId'];
      /**
       * Authenticated user's DID, injected by the /bus/emit gateway. Clients do
       * not set this.
       */
      _userId?: components['schemas']['UserId'];
    };
    /**
     * Everything a Weaver reads at boot: nothing in it is defaulted by the
     * Weaver. The launcher writes it for the Weaver it starts, from the
     * knowledge base's stack documents, and the Weaver reads it from the path
     * its `--config` flag names (its image passes `/etc/xynolog/weaver.json`).
     * Whoever starts a Weaver another way writes the same document: this schema
     * is the contract, and a Weaver needs no launcher. Started without
     * `--config`, or with a path that names no file, the Weaver refuses to
     * start and says which. No secret is a value here: the graph database's
     * password is named by the environment variable that holds it, and the
     * Weaver's own service account is `XYNOLOG_OIDC_CLIENT_ID` and
     * `XYNOLOG_OIDC_CLIENT_SECRET` in its environment. A document that is not
     * this schema's is refused at boot, by its first fault
     * (definitions/tables/service_environment/boot_refusals.ml's `invalid`).
     */
    WeaverConfig: {
      kb: components['schemas']['KbIdentity'];
      /** The URL the Weaver reaches the gateway at: its route to the bus. */
      gatewayUrl: string;
      /** The issuer the Weaver's service account signs in at. */
      identity: components['schemas']['ServiceIdentity'];
      /**
       * Where the Archivist listens. The Weaver reads the record by position
       * from it, and a resource's annotations, as its service account.
       */
      archivist: components['schemas']['ServiceAddress'];
      graph: components['schemas']['GraphConfig'];
      cursorsPath: components['schemas']['CursorsPath'];
      /** The port the Weaver answers `/health` on. */
      port: number;
      logLevel: components['schemas']['LogLevel'];
      logFormat: components['schemas']['LogFormat'];
    };
    /**
     * The Weaver's health answer (WEAVER.md § Health). `status` is `ok`
     * whenever the Weaver answers: it says nothing of whether the Weaver can
     * reach the gateway or the graph.
     */
    WeaverHealth: {
      status: 'ok';
      /**
       * The DID of the knowledge base it serves: the one its settings name,
       * which that knowledge base said it is before the Weaver connected to the
       * graph database.
       */
      kb: components['schemas']['KbDid'];
      following: components['schemas']['FollowerFollowing'];
      /**
       * How far the reconcile its first sweep is followed by has got (WEAVER.md
       * § Reconcile): the pass's `summary` when it is done, or its `error` when
       * it failed.
       */
      reconcile: WeaverHealthReconcile;
    };
    /** The job an engine holds: which it is, of what type, and since when. */
    WorkerActiveJob: {
      jobId: components['schemas']['JobId'];
      type: components['schemas']['JobType'];
      /** When it was handed the job. */
      since: string;
    };
    /**
     * Everything a worker reads at boot: nothing in it is defaulted by the
     * worker. The launcher writes one for each worker of the machine, from the
     * knowledge bases that worker is switched on for: each local one as its
     * start places it, from its stack documents, and each added by `xynolog
     * worker kb add`. The models are the worker's own where the machine defines
     * it, and the knowledge base's where that does. The worker reads it from
     * the path its `--config` flag names (its image passes
     * `/etc/xynolog/worker.json`). Whoever starts a worker another way writes
     * the same document: this schema is the contract, and a worker needs no
     * launcher. Started without `--config`, or with a path that names no file,
     * the worker refuses to start and says which. No secret is a value here: a
     * provider's key is named by the environment variable that holds it, and
     * the key the worker signs in with at every knowledge base is
     * `XYNOLOG_OIDC_CLIENT_KEY` in its environment, an RSA private key; each
     * knowledge base names the client that holds its public half there. A
     * document that is not this schema's is refused at boot, by its first fault
     * (definitions/tables/service_environment/boot_refusals.ml's `invalid`).
     */
    WorkerConfig: {
      /**
       * The knowledge bases this worker does jobs for. At each it signs in,
       * confirms which knowledge base it reached and claims for its engines,
       * apart from every other: one knowledge base's trouble stops that
       * knowledge base's work alone (`contract/WORKER-SERVICE.md` § Knowledge
       * bases). No two name one `domain`, which the worker refuses at boot.
       */
      knowledgeBases: components['schemas']['WorkerKnowledgeBaseConfig'][];
      /**
       * The path of a model catalogue file: what each model of a provider can
       * take, for the providers whose own APIs do not say (`google`, `openai`,
       * `together`). A worker with an engine of one of those providers refuses
       * to start where the file cannot be read, and where it states nothing of
       * that engine's model. A worker with no such engine does not read it.
       */
      modelCatalogue: string;
      /** The port the worker answers `/health` on. */
      port: number;
      logLevel: components['schemas']['LogLevel'];
      logFormat: components['schemas']['LogFormat'];
    };
    /**
     * One engine a worker runs: a model, or the programs that read files for
     * their text. The two share no member: an entry that states `reads` is one
     * that reads files, and any other has a model.
     */
    WorkerEngineConfig:
      | components['schemas']['WorkerModelEngineConfig']
      | components['schemas']['WorkerReaderEngineConfig'];
    /**
     * One engine at one knowledge base: which it is, the jobs it claims, and
     * what its claims can say of themselves (WORKER-CONTRACT V1).
     */
    WorkerEngineHealth: {
      /**
       * The provider and model. Absent for one that reads files for their text,
       * which has none.
       */
      engine?: components['schemas']['Engine'];
      /** The jobs it takes, as it is listed with them where it claims. */
      jobs: components['schemas']['JobFilter'][];
      /**
       * When it last heard of a job that waits, one it takes or not, or null.
       */
      lastQueuedEventAt: string | null;
      /**
       * When it was last given a job, or null. A claim answered with none
       * pending is not one.
       */
      lastClaimAt: string | null;
      /** When a job it held last settled, or null. */
      lastFinishedAt: string | null;
      /** When it was last active, or null. */
      lastActivityAt: string | null;
      /** The job it holds, or null. */
      activeJob: components['schemas']['WorkerActiveJob'] | null;
      /** How many jobs it has completed since the service started. */
      jobsCompleted: number;
    };
    /**
     * The Worker service's health answer (WORKER-SERVICE H1). It answers only
     * once a knowledge base of its document is confirmed, so a 200 means it is
     * working somewhere.
     */
    WorkerHealth: {
      status: 'ok';
      /**
       * One entry for each of the document's `knowledgeBases`, in its order.
       */
      knowledgeBases: components['schemas']['WorkerKnowledgeBaseHealth'][];
    };
    /**
     * What one worker of this machine is to one knowledge base: whether it is
     * switched on there, and the models it does the jobs with.
     */
    WorkerKnowledgeBase: {
      did: components['schemas']['KbDid'];
      /**
       * Its clone on this machine. Absent for a knowledge base somebody else
       * runs, which xynolog worker kb add put on the worker's list.
       */
      root?: string;
      /**
       * Whether the worker is switched on there. Where it is not, its account
       * there is locked, so it signs in to nothing and reads nothing; at an
       * issuer somebody else runs, that is theirs to do. For a knowledge base
       * that has never started, it is what its first start will do: local, and
       * each worker this machine provides whose every provider the knowledge
       * base's own document names, are on.
       */
      on: boolean;
      /**
       * The model it does each job with there, of the jobs a model does. It
       * claims none of those that is absent here.
       */
      jobs: components['schemas']['JobEngines'];
    };
    /**
     * One knowledge base a worker does jobs for: which it is, where its gateway
     * is, the account the worker signs in as there, and the engines it offers
     * it. The worker signs in, confirms the knowledge base and claims at each
     * knowledge base apart from every other.
     */
    WorkerKnowledgeBaseConfig: {
      /**
       * The knowledge base's did:web domain, as it answers
       * `browse:kb-requested`: which knowledge base this is. The worker
       * confirms it there before it claims, and refuses a knowledge base that
       * answers another domain, or none.
       */
      domain: string;
      /**
       * The URL the worker reaches the knowledge base's gateway at: its route
       * to the bus and to a resource's bytes, and the only address of the
       * knowledge base it holds.
       */
      gatewayUrl: string;
      /**
       * Where the worker signs in for this knowledge base, and as which client.
       */
      identity: WorkerKnowledgeBaseConfigIdentity;
      /**
       * The engines the worker offers this knowledge base, and the jobs it does
       * with each: its own choice, on its own providers' keys. It claims each
       * engine's jobs there for it, so a job no engine here is used for is not
       * claimed at this knowledge base.
       */
      engines: components['schemas']['WorkerEngineConfig'][];
    };
    /**
     * One knowledge base the worker serves, as its health says it. `did` and
     * `engines` are there while it is `working`, and only then.
     */
    WorkerKnowledgeBaseHealth: {
      /** The entry's `domain`. */
      domain: string;
      /**
       * `starting`: signing in, opening its stream, confirming it, or waiting
       * to start again. `working`: confirmed, its engines claiming. `refused`:
       * refused, until the service is started again.
       */
      state: WorkerKnowledgeBaseHealthState;
      /** The agent's DID at this knowledge base, as its gateway named it. */
      did?: string;
      /** One entry for each of the entry's engines, in its order. */
      engines?: components['schemas']['WorkerEngineHealth'][];
    };
    /**
     * An engine a worker runs that has a model: which it is, the jobs the
     * worker claims to do with it, and where its provider is reached.
     */
    WorkerModelEngineConfig: {
      engine: components['schemas']['Engine'];
      /**
       * The jobs the worker claims to do with this engine, as a claim names
       * them (`job:claim`'s `accepts`): it claims with these filters and no
       * other. None is for an anchored text, which the worker refuses at boot
       * (definitions/tables/worker/messages.ml's `text-by-a-model`).
       */
      jobs: components['schemas']['JobFilter'][];
      /** The address the provider's API is reached at. */
      baseUrl: string;
      /**
       * The environment variable holding the provider's API key, for a provider
       * that takes one (definitions/tables/inference/provider_keys.ml):
       * required for one that always does.
       */
      apiKeyEnv?: string;
    };
    /**
     * What a worker is called: one to forty lower-case letters, digits and
     * inner hyphens. It names one worker of a machine, its container there, and
     * its account at each knowledge base it serves, whose issuer calls it by
     * this name.
     */
    WorkerName: string & { readonly __brand: 'WorkerName' };
    /**
     * The workers that do knowledge bases' jobs on one machine: how each runs,
     * and those the machine itself provides. They are shared, not any knowledge
     * base's, so their document is kept in the launcher's state home, in
     * `stack/workers.yaml`, not in a knowledge base's repository. A knowledge
     * base's Inference documents define the others: `local`, which does its
     * jobs with the one its stack starts on, and one for each other document
     * that gives a job an engine and whose name a worker can have, called by
     * that name. Each worker is a process and an account of its own, and serves
     * the knowledge bases it is switched on for. A worker needs only the
     * Gateway, and an account of its own at each knowledge base's issuer.
     */
    WorkerPool: {
      apiVersion: components['schemas']['StackApiVersion'];
      kind: 'WorkerPool';
      metadata: components['schemas']['Metadata'];
      /** How each worker runs, and the workers this machine provides. */
      spec: WorkerPoolSpec;
    };
    /**
     * An engine a worker runs that reads files for their text, with the
     * programs its image carries. It has no model, and so no provider, address
     * or key (`contract/WORKER-SERVICE.md` § Giving a resource its text).
     */
    WorkerReaderEngineConfig: {
      /**
       * The types of file it reads. The worker claims, for each, the jobs that
       * yield the anchored text of a file of that type, and with this engine no
       * other job.
       */
      reads: components['schemas']['DerivedTextMediaType'][];
    };
    /**
     * workers.add's params: a worker's name, and the models it is given. The
     * launcher writes both into this machine's WorkerPool document, where a
     * person can change them.
     */
    WorkersAddParams: {
      /** The version of the control API the request is written to. */
      apiVersion: components['schemas']['ApiVersion'];
      /**
       * What the new worker is called. A name that a worker of this machine
       * has, or one a knowledge base here defines, is refused.
       */
      name: components['schemas']['WorkerName'];
      /** The provider of its models. */
      inference: RootsInitParamsInference;
      /**
       * The model it does each job with. Absent: the one roots.init binds for
       * the provider.
       */
      model?: string;
    };
    /** workers.give's params. */
    WorkersGiveParams: {
      /** The version of the control API the request is written to. */
      apiVersion: components['schemas']['ApiVersion'];
      /** The worker to switch on. */
      name: components['schemas']['WorkerName'];
      target: components['schemas']['LocalTarget'];
    };
    /** workers.list's params. */
    WorkersListParams: {
      /** The version of the control API the request is written to. */
      apiVersion: components['schemas']['ApiVersion'];
    };
    /**
     * The workers this machine can run: those its WorkerPool document states,
     * and those the knowledge bases registered here define.
     */
    WorkersListResult: {
      /** Each worker once: local first, then the others by name. */
      workers: components['schemas']['MachineWorker'][];
    };
    /** workers.remove's params. */
    WorkersRemoveParams: {
      /** The version of the control API the request is written to. */
      apiVersion: components['schemas']['ApiVersion'];
      /**
       * The worker to remove: one this machine's document states. One a
       * knowledge base defines is switched off with workers.withdraw.
       */
      name: components['schemas']['WorkerName'];
    };
    /** workers.withdraw's params. */
    WorkersWithdrawParams: {
      /** The version of the control API the request is written to. */
      apiVersion: components['schemas']['ApiVersion'];
      /** The worker to switch off. */
      name: components['schemas']['WorkerName'];
      target: components['schemas']['LocalTarget'];
    };
    /**
     * A knowledge base's operational readings from Collector metrics.
     * Request-tracking occupancy and queue depth are current gauges; completed
     * and failed are the workers' counters, each since its own process started.
     * Missing readings are unknown, never zero.
     */
    WorkloadStatus: {
      /**
       * The Gateway's request tracking: correlation IDs it currently holds so
       * replies can be routed to the app client that sent each request, and the
       * tracking capacity.
       */
      ledger?: WorkloadStatusLedger;
      /**
       * Current Dispatcher depth and, when a worker has emitted counters, the
       * work completed and failed, summed over the workers of this machine.
       * These are different measurements and time windows.
       */
      queue?: WorkloadStatusQueue;
    };
    /**
     * Bus command to add a turn whose message is a resource the knowledge base
     * already holds. A message that is not there yet is uploaded with its turn,
     * at `PUT /conversations/{conversationId}/turns/{turnId}`.
     */
    YieldAddTurnCommand: {
      conversationId: components['schemas']['ConversationId'];
      turnId: components['schemas']['TurnId'];
      /**
       * The turn this one comes after. Absent for a turn that comes after none:
       * the conversation's first, or a second beginning of it.
       */
      priorTurnId?: components['schemas']['TurnId'];
      /** The resource that is the turn's message. */
      resourceId: components['schemas']['ResourceId'];
      /**
       * The run of a model that made the message. The turn ends it. Absent when
       * no run did.
       */
      runId?: components['schemas']['RunId'];
      /**
       * Authenticated user's DID, injected by the /bus/emit gateway. Clients do
       * not set this.
       */
      _userId?: components['schemas']['UserId'];
      /**
       * What the emitter does this with, each thing by its name, when they say:
       * a model, an application, a pen. The knowledge base records it on each
       * event this command appends, beside the emitter's DID, as their own
       * word. Unlike `_userId`, which the gateway sets, nothing checks it.
       */
      instrument?: components['schemas']['Instrument'][];
    };
    /**
     * Bus command to create a cloned resource from a clone token. The copy's
     * bytes are a file of the working tree BEFORE this command is emitted,
     * because bytes never travel over the bus — the command carries the storage
     * coordinates, never content. A copy whose bytes are uploaded is made by
     * the upload, which carries the token.
     */
    YieldCloneCreateCommand: {
      /**
       * Authenticated user's DID, injected by the /bus/emit gateway. Clients do
       * not set this.
       */
      _userId?: components['schemas']['UserId'];
      /**
       * What the emitter does this with, each thing by its name, when they say:
       * a model, an application, a pen. The knowledge base records it on each
       * event this command appends, beside the emitter's DID, as their own
       * word. Unlike `_userId`, which the gateway sets, nothing checks it.
       */
      instrument?: components['schemas']['Instrument'][];
      token: string;
      /** What the copy is called. Not empty, and at most 1024 code points. */
      name: string;
      /**
       * Where the caller already wrote the clone's bytes — an instruction, not
       * a copy of the stored fact (that lives on the clone's display). It names
       * a file that is there already and that no resource holds, by whatever
       * name of the place, though the file be gone. Working-tree URI, only
       * file:// is supported.
       */
      storageUri: string;
      contentChecksum: string;
      byteSize: number;
      format: components['schemas']['ContentFormat'];
      archiveOriginal?: boolean;
    };
    /** Success response after creating a cloned resource. */
    YieldCloneCreated: {
      response: components['schemas']['YieldedResource'];
    };
    /**
     * Command: take a clone's file, which is in the working tree already, into
     * the record and append `yield:cloned`.
     *
     * The INNER half of the clone flow. `yield:clone-create` reaches the
     * CloneTokenManager, which alone can validate the token and read the
     * source's entity types; it then emits this so the Stower — the only
     * appendEvent caller — writes the domain event.
     *
     * Distinct from `yield:create` because a clone is a distinct operation, not
     * a creation with an extra field. It REQUIRES a parent, and that
     * requirement is what a separate command expresses: an optional
     * `parentResourceId` on the create command could not say that a clone
     * without a parent is not a clone. `ResourceClonedPayload` requires it for
     * the same reason.
     *
     * Generated resources are NOT clones: they carry provenance in
     * `generatedFrom` and stay on `yield:create`.
     */
    YieldClonePersistCommand: {
      /**
       * Injected by the gateway from the authenticated principal; never
       * supplied by a wire caller.
       */
      _userId?: components['schemas']['UserId'];
      /**
       * What the emitter does this with, each thing by its name, when they say:
       * a model, an application, a pen. The knowledge base records it on each
       * event this command appends, beside the emitter's DID, as their own
       * word. Unlike `_userId`, which the gateway sets, nothing checks it.
       */
      instrument?: components['schemas']['Instrument'][];
      /** What the copy is called. Not empty, and at most 1024 code points. */
      name: string;
      /**
       * The caller's instruction for WHERE the bytes are: a file that is there
       * already and that no resource holds, by whatever name of the place,
       * though the file be gone. The stored location lives on the clone's
       * display, the one home of a storage URI.
       */
      storageUri: string;
      contentChecksum: string;
      byteSize: number;
      format: components['schemas']['ContentFormat'];
      language?: string;
      /**
       * Inherited from the source resource by the CloneTokenManager, which is
       * the only party that knows the token is valid.
       */
      entityTypes?: string[];
      /**
       * The resource this one is cloned FROM. Required: it is what makes this a
       * clone rather than a creation.
       */
      parentResourceId: components['schemas']['ResourceId'];
    };
    /**
     * Success reply after cloning a resource, matched to the originating
     * command by correlationId.
     */
    YieldClonePersistOk: {
      /** The clone's identity — a new resource, distinct from its parent. */
      response: components['schemas']['YieldedResource'];
    };
    /** Bus command to request cloning a resource using a clone token. */
    YieldCloneResourceRequest: {
      token: string;
    };
    /** Bus command to request a clone token for a resource. */
    YieldCloneTokenRequest: {
      resourceId: components['schemas']['ResourceId'];
    };
    /**
     * Bus command to create a yielded resource in the knowledge base. Who made
     * it and who asked for it are never sent: the knowledge base derives
     * `generator`, `creator` and `wasAttributedTo` from the verified emitter
     * and the cited job.
     */
    YieldCreateCommand: {
      /**
       * Authenticated user's DID, injected by the /bus/emit gateway. Clients do
       * not set this.
       */
      _userId?: components['schemas']['UserId'];
      /**
       * What the emitter does this with, each thing by its name, when they say:
       * a model, an application, a pen. The knowledge base records it on each
       * event this command appends, beside the emitter's DID, as their own
       * word. Unlike `_userId`, which the gateway sets, nothing checks it.
       */
      instrument?: components['schemas']['Instrument'][];
      /**
       * The job this resource is made for, of which it is the one resource. The
       * knowledge base takes it from the job's holder alone, and records
       * whoever the job is for as who asked for it. Absent when the sender
       * makes it on their own account.
       */
      jobId?: components['schemas']['JobId'];
      /**
       * The attempt of that job in which this is written, which its sender
       * holds. With `jobId`, and never without.
       */
      attempt?: components['schemas']['JobAttempt'];
      /**
       * What the resource is called. Not empty, and at most 1024 code points.
       */
      name: string;
      /**
       * The caller's instruction for WHERE the bytes are — not a copy of the
       * stored fact. The stored location lives on the resource's display
       * (`Representation.storageUri`), which is its single home; this field is
       * the message that puts it there. It names a file that is there already
       * and that no resource holds, by whatever name of the place, though the
       * file be gone. Working-tree URI, only file:// is supported (e.g.
       * file://docs/overview.md).
       */
      storageUri: string;
      contentChecksum: string;
      byteSize: number;
      format: components['schemas']['ContentFormat'];
      language?: string;
      entityTypes?: string[];
      isDraft?: boolean;
      generatedFrom?: YieldCreateCommandGeneratedFrom;
      generationPrompt?: string;
      /**
       * The address the content came from and how it was learned. Absent when
       * the emitter knows none.
       */
      originatedFrom?: components['schemas']['ResourceOrigin'];
    };
    /**
     * Success reply after creating a yielded resource, matched to the
     * originating command by correlationId.
     */
    YieldCreateOk: {
      /** The created resource's identity. */
      response: components['schemas']['YieldedResource'];
    };
    /**
     * A `yield` job, which makes what its `params` say it `yields`. One that
     * yields an anchored text names the resource whose text it is, in
     * `resourceId`. One that yields a resource names none: it is about the
     * resource its context focuses on, which the Dispatcher reads from
     * `params.context.focus`.
     */
    YieldJobDescription: {
      jobType: 'yield';
      /**
       * The resource whose anchored text is yielded. On a job that yields one,
       * and on no other.
       */
      resourceId?: components['schemas']['ResourceId'];
      params: components['schemas']['YieldJobParams'];
    };
    /**
     * What a `yield` job that yields a resource reports when it has made it.
     * Which resource that is, is no part of it: the record says that.
     */
    YieldJobDone: {
      /**
       * True when the work stopped at its length limit: the resource is cut
       * off, not complete. Required, because whoever made it always knows:
       * software that a model wrote it for, by the provider's stopReason
       * ('max_tokens' → true).
       */
      truncated: boolean;
      /**
       * The citations made: the annotations committed on the generated
       * resource, each linking a claim to what it cites. 0 when the job did not
       * ask for `cite`.
       */
      citations: number;
      /**
       * The citations written in the document uploaded that were not made,
       * whatever the reason: a source the context did not show, a claim that
       * could not be placed in the document, or a source the claim had named
       * already. 0 when the job did not ask for `cite`.
       */
      citationsDropped: number;
    };
    /**
     * `yield` jobs that yield one thing: a resource, or the anchored text of a
     * file of one media type.
     */
    YieldJobFilter: {
      jobType: 'yield';
      params: YieldJobFilterParams;
    };
    /** The parameters of a `yield` job, told apart by what it `yields`. */
    YieldJobParams:
      | components['schemas']['GenerationJobParams']
      | components['schemas']['AnchoredTextJobParams'];
    /**
     * What a `yield` job is asked to make, as everybody is told it, told apart
     * by what it `yields`: all of its parameters but the `context` a resource
     * is made from.
     */
    YieldJobRequest:
      | components['schemas']['GenerationJobRequest']
      | components['schemas']['AnchoredTextJobParams'];
    /**
     * What the holder of a `yield` job says of it once it is done: how its
     * resource was written, what became of the anchored text it was to add, or
     * a decline. None names its kind: each is told by what it alone carries, a
     * decline by `declined`.
     */
    YieldJobResult:
      | components['schemas']['YieldJobDone']
      | components['schemas']['AnchoredTextJobDone']
      | components['schemas']['JobDeclined'];
    /** Bus command to record new bytes of a resource's display. */
    YieldUpdateCommand: {
      /**
       * Authenticated user's DID, injected by the /bus/emit gateway. Clients do
       * not set this.
       */
      _userId?: components['schemas']['UserId'];
      /**
       * What the emitter does this with, each thing by its name, when they say:
       * a model, an application, a pen. The knowledge base records it on each
       * event this command appends, beside the emitter's DID, as their own
       * word. Unlike `_userId`, which the gateway sets, nothing checks it.
       */
      instrument?: components['schemas']['Instrument'][];
      resourceId: components['schemas']['ResourceId'];
      /**
       * Where the new bytes are: the place of the resource's display, which an
       * update leaves where it is. Any other is refused. Working-tree URI, only
       * file:// is supported (e.g. file://docs/overview.md).
       */
      storageUri: string;
      contentChecksum: string;
      byteSize: number;
    };
    /**
     * Success reply after updating a yielded resource, matched to the
     * originating command by correlationId.
     */
    YieldUpdateOk: {
      /** The updated resource's identity. */
      response: components['schemas']['YieldedResource'];
    };
    /** The resource a yield command wrote, by its id. */
    YieldedResource: {
      resourceId: components['schemas']['ResourceId'];
    };
  };
}

/**
 * The records Protocol states in its tables and the client types that are JSON,
 * which no wire message carries, and what only they reach.
 */
export interface records {
  /**
   * An access token, as its issuer issued it: short-lived, and what a session's
   * transport sends as a Bearer token. Opaque to a client, which reads nothing
   * in it but its expiry.
   */
  AccessToken: string & { readonly __brand: 'AccessToken' };
  /**
   * How a quoted selection was found in a text. Which word a span is found by
   * is reconcile's rule (definitions/tables/annotations/reconcile_cases.ml).
   */
  AnchorMethod:
    'unique-match' | 'context-recovered' | 'first-of-many' | 'fuzzy-match';
  /**
   * What starting an authorization-code grant is told: the knowledge base to
   * sign in to, where the issuer sends the person back, and, re-authenticating,
   * which registered knowledge base it is and what the person believed they
   * chose.
   */
  BeginAuthorizationOptions: {
    target: components['schemas']['HttpEndpoint'];
    /** Where the issuer sends the person back to. */
    redirectUri: string;
    /**
     * The registered knowledge base being re-authenticated, rather than a new
     * address connected to.
     */
    kbId?: string;
    /**
     * The knowledge base's DID the person believed they chose: verified after,
     * never assumed.
     */
    expectedDid?: components['schemas']['KbDid'];
    /**
     * The knowledge base's name the person believed they chose: verified after,
     * never assumed.
     */
    expectedName?: string;
  };
  /**
   * Where a live query's key stands (contract/CACHE-SEMANTICS.md): pending,
   * with no value yet; ready, with a stored value; or failed, a value-less
   * key's failure, which is an emission and not the stream's end.
   */
  CacheStatus: 'pending' | 'ready' | 'failed';
  /**
   * A channel of the bus, by its name: each of
   * definitions/tables/bus/registry.ml's channels, in its order. Which a
   * channel is decides what it carries.
   */
  ChannelName:
    | 'yield:created'
    | 'yield:cloned'
    | 'yield:updated'
    | 'yield:moved'
    | 'yield:representation-added'
    | 'yield:representation-removed'
    | 'yield:turn-added'
    | 'yield:create'
    | 'yield:clone-persist'
    | 'yield:update'
    | 'yield:clone'
    | 'yield:clone-token-requested'
    | 'yield:clone-resource-requested'
    | 'yield:clone-create'
    | 'yield:create-ok'
    | 'yield:create-failed'
    | 'yield:clone-persist-ok'
    | 'yield:clone-persist-failed'
    | 'yield:update-ok'
    | 'yield:update-failed'
    | 'yield:clone-token-generated'
    | 'yield:clone-token-failed'
    | 'yield:clone-resource-result'
    | 'yield:clone-resource-failed'
    | 'yield:clone-created'
    | 'yield:clone-create-failed'
    | 'yield:add-turn'
    | 'yield:add-turn-ok'
    | 'yield:add-turn-failed'
    | 'mark:added'
    | 'mark:removed'
    | 'mark:body-updated'
    | 'mark:entity-tag-added'
    | 'mark:entity-tag-removed'
    | 'mark:archived'
    | 'mark:unarchived'
    | 'mark:conversation-named'
    | 'mark:create-request'
    | 'mark:delete'
    | 'mark:update-body'
    | 'mark:archive'
    | 'mark:unarchive'
    | 'mark:update-entity-types'
    | 'mark:create-ok'
    | 'mark:create-failed'
    | 'mark:commit'
    | 'mark:commit-ok'
    | 'mark:commit-failed'
    | 'mark:delete-ok'
    | 'mark:delete-failed'
    | 'mark:archive-ok'
    | 'mark:archive-failed'
    | 'mark:unarchive-ok'
    | 'mark:unarchive-failed'
    | 'mark:update-entity-types-ok'
    | 'mark:update-entity-types-failed'
    | 'mark:name-conversation'
    | 'mark:name-conversation-ok'
    | 'mark:name-conversation-failed'
    | 'mark:body-update-failed'
    | 'mark:requested'
    | 'mark:submit'
    | 'mark:create-error'
    | 'mark:delete-error'
    | 'bind:body-error'
    | 'frame:entity-type-added'
    | 'frame:tag-schema-added'
    | 'frame:add-entity-type'
    | 'frame:add-tag-schema'
    | 'frame:entity-type-add-ok'
    | 'frame:entity-type-add-failed'
    | 'frame:tag-schema-add-ok'
    | 'frame:tag-schema-add-failed'
    | 'principal:profiled'
    | 'principal:profile'
    | 'bind:initiate'
    | 'bind:update-body'
    | 'bind:body-updated'
    | 'bind:body-update-failed'
    | 'match:search-requested'
    | 'match:search-results'
    | 'match:search-failed'
    | 'match:resources-requested'
    | 'match:resources-result'
    | 'match:resources-failed'
    | 'match:limits-requested'
    | 'match:limits-result'
    | 'match:limits-failed'
    | 'gather:requested'
    | 'gather:complete'
    | 'gather:failed'
    | 'gather:resource-requested'
    | 'gather:resource-complete'
    | 'gather:resource-failed'
    | 'gather:summary-requested'
    | 'gather:summary-result'
    | 'gather:summary-failed'
    | 'gather:referenced-by-requested'
    | 'gather:referenced-by-result'
    | 'gather:referenced-by-failed'
    | 'gather:limits-requested'
    | 'gather:limits-result'
    | 'gather:limits-failed'
    | 'browse:resource-requested'
    | 'browse:resource-result'
    | 'browse:resource-failed'
    | 'browse:resources-requested'
    | 'browse:resources-result'
    | 'browse:resources-failed'
    | 'browse:annotation-requested'
    | 'browse:annotation-result'
    | 'browse:annotation-failed'
    | 'browse:events-requested'
    | 'browse:events-result'
    | 'browse:events-failed'
    | 'browse:annotation-history-requested'
    | 'browse:annotation-history-result'
    | 'browse:annotation-history-failed'
    | 'browse:entity-types-requested'
    | 'browse:entity-types-result'
    | 'browse:entity-types-failed'
    | 'browse:tag-schemas-requested'
    | 'browse:tag-schemas-result'
    | 'browse:tag-schemas-failed'
    | 'browse:engines-requested'
    | 'browse:engines-result'
    | 'browse:engines-failed'
    | 'browse:profiles-requested'
    | 'browse:profiles-result'
    | 'browse:profiles-failed'
    | 'browse:kb-requested'
    | 'browse:kb-result'
    | 'browse:kb-failed'
    | 'browse:directory-requested'
    | 'browse:directory-result'
    | 'browse:directory-failed'
    | 'browse:conversations-requested'
    | 'browse:conversations-result'
    | 'browse:conversations-failed'
    | 'browse:click'
    | 'browse:resource-open'
    | 'browse:resource-viewed'
    | 'browse:entity-type-clicked'
    | 'panel:toggle'
    | 'panel:open'
    | 'panel:close'
    | 'shell:sidebar-toggle'
    | 'tabs:close'
    | 'tabs:reorder'
    | 'nav:link-clicked'
    | 'nav:push'
    | 'nav:external'
    | 'beckon:hover'
    | 'beckon:focus'
    | 'beckon:sparkle'
    | 'job:assigned'
    | 'job:cancel-accepted'
    | 'job:released'
    | 'job:completed'
    | 'job:failed'
    | 'job:cancelled'
    | 'job:append'
    | 'job:append-ok'
    | 'job:append-failed'
    | 'job:report-progress'
    | 'job:checkpoint'
    | 'job:announce'
    | 'job:status-requested'
    | 'job:list-requested'
    | 'job:create'
    | 'job:ask'
    | 'job:take'
    | 'job:claim'
    | 'job:settle'
    | 'job:cancel-requested'
    | 'job:register-workers'
    | 'job:workers-requested'
    | 'job:status-result'
    | 'job:status-failed'
    | 'job:list-result'
    | 'job:list-failed'
    | 'job:created'
    | 'job:create-failed'
    | 'job:ask-ok'
    | 'job:ask-failed'
    | 'job:take-ok'
    | 'job:take-failed'
    | 'job:claimed'
    | 'job:claim-failed'
    | 'job:settle-ok'
    | 'job:settle-failed'
    | 'job:cancel-ok'
    | 'job:cancel-failed'
    | 'job:register-workers-ok'
    | 'job:register-workers-failed'
    | 'job:workers-result'
    | 'job:workers-failed'
    | 'conversation:run-started'
    | 'conversation:tools-called'
    | 'conversation:tool-returned'
    | 'conversation:run-ended'
    | 'conversation:start-run'
    | 'conversation:start-run-ok'
    | 'conversation:start-run-failed'
    | 'conversation:call-tools'
    | 'conversation:call-tools-ok'
    | 'conversation:call-tools-failed'
    | 'conversation:return-tool'
    | 'conversation:return-tool-ok'
    | 'conversation:return-tool-failed'
    | 'conversation:end-run'
    | 'conversation:end-run-ok'
    | 'conversation:end-run-failed'
    | 'weave:applied'
    | 'smelt:settled'
    | 'weave:rebuild'
    | 'weave:rebuild-ok'
    | 'weave:rebuild-failed'
    | 'settings:theme-changed'
    | 'settings:line-numbers-toggled'
    | 'settings:locale-changed'
    | 'settings:hover-delay-changed'
    | 'bus:resume-gap'
    | 'session:joined'
    | 'session:left';
  /**
   * How long a worker's claims wait for what they wait on. A wait left out is
   * definitions/tables/client/timing.ml's of the same name.
   */
  ClaimOptions: {
    /**
     * How long it waits for the dispatcher's answer to a claim, a registration
     * or an end, in milliseconds.
     */
    jobClaimTimeoutMs?: number;
    /**
     * How long a held job may show no activity before it is called stalled, in
     * milliseconds.
     */
    heldJobStallMs?: number;
    /**
     * How often it looks at how long a held job has shown no activity, in
     * milliseconds.
     */
    heldJobStallCheckMs?: number;
    /**
     * How long it waits for the record to acknowledge a commit of annotations
     * before it sends the batch again, in milliseconds. A commit has twice this
     * in all.
     */
    markCommitTimeoutMs?: number;
    /**
     * How long it waits before it sends a batch of annotations again, after a
     * sending that failed otherwise than for want of time, in milliseconds.
     */
    markCommitAgainMs?: number;
  };
  /**
   * A claim refused for a reason other than that nothing is pending, which is
   * no fault: what a worker's claims say on `refused`
   * (contract/WORKER-CONTRACT.md § Claiming). A `bus.not-registered` is none of
   * these either: the client registers its workers again, and claims again.
   */
  ClaimRefusal: {
    /**
     * The bus code the reply was read as, or null when the refusal was the
     * worker's own: a reply its schema does not allow. Never a code the reply
     * did not state, and never `bus.none-pending`.
     */
    code: BusRequestErrorCode | null;
    /** What the refusal said. */
    message: string;
  };
  /**
   * Who the knowledge base at an address says it is, asked with a token just
   * issued, before any entry is made for it.
   */
  ConnectionIdentity: {
    /** The did it reports for itself. */
    did: components['schemas']['KbDid'];
    /** What it says of itself. */
    description: components['schemas']['KbDescription'];
  };
  /**
   * What creating a resource from a clone token is told: the token, the clone's
   * name and text, where its text goes, what it was made with, and whether the
   * source is archived once the clone exists.
   */
  CreateFromTokenOptions: {
    token: string;
    /** What the copy is called. Not empty, and at most 1024 code points. */
    name: string;
    /** The clone's text, uploaded as its content. */
    content: string;
    /**
     * Where the content lives (file://... for local). Required — the client
     * names the location; the server does not derive one. No part of its path
     * begins with a `.`, unless it is `.` alone. No other file is there, and no
     * resource holds one there, by whatever name of the place, though the file
     * be gone.
     */
    storageUri: string;
    /**
     * What the emitter does this with, each thing by its name, when they say: a
     * model, an application, a pen. The knowledge base records it on each event
     * this command appends, beside the emitter's DID, as their own word. Unlike
     * `_userId`, which the gateway sets, nothing checks it.
     */
    instrument?: components['schemas']['Instrument'][];
    archiveOriginal?: boolean;
  };
  /**
   * Why a delegated job's follower ended without its result: how the job ended
   * (`job`, contract/JOBS.md § Following a job), or why a request of the
   * follower failed (`busRequest`, `transport`). Each SDK's errors of those
   * vocabularies carry it, as each states them.
   */
  DelegationFailureCode:
    JobErrorCode | BusRequestErrorCode | TransportErrorCode;
  /**
   * A frame delivered on a channel, its payload a P, what the channel carries:
   * with its envelope, who emitted it and the trace its reader's work
   * continues, each absent where there is none.
   */
  Delivered: Delivered<unknown>;
  /**
   * What a device-authorization grant (RFC 8628) shows the person signing in:
   * the code they enter, and where.
   */
  DeviceCode: {
    /** The code the person enters at the issuer. */
    userCode: string;
    /** Where the person enters it. */
    verificationUri: string;
    /**
     * Where the person goes to sign in with the code already entered, when the
     * issuer gives one.
     */
    verificationUriComplete?: string;
    /** How many seconds the code stays good for. */
    expiresIn: number;
  };
  /**
   * One of the knowledge base's engines as a client joins it: the entry
   * `browse:engines-result` names, with the inference limits the service
   * holding its credentials reported. A client asks each such service for its
   * limits; an engine no service reported has no `limits`.
   */
  EngineWithLimits: {
    engine: components['schemas']['Engine'];
    limits?: components['schemas']['InferenceLimits'];
  };
  /**
   * The knowledge base's engines, in the order `browse:engines-result` names
   * them, each with the limits reported for it.
   */
  EnginesWithLimits: records['EngineWithLimits'][] & {
    readonly __brand: 'EnginesWithLimits';
  };
  /**
   * What a frame carries beside its channel and its payload, as an emitter
   * gives it: BusFrame's correlation id, and the scope it is published on, each
   * absent when the frame carries none.
   */
  Envelope: {
    /**
     * The request this frame answers. Present on correlated replies; absent
     * otherwise.
     */
    correlationId?: string;
    /**
     * The resource scope to publish the frame on; absent to publish on none.
     */
    scope?: components['schemas']['ResourceId'];
  };
  /**
   * What a person believed they were signing in to: the did and the name of the
   * row they clicked, or of the entry they signed in to again.
   */
  Expected: {
    /** The did they believed it has. */
    did: components['schemas']['KbDid'];
    /** The name they believed it has. Absent when they had none. */
    name?: string;
  };
  /**
   * The first fault a value has as its schema allows: where it is, and why
   * (contract/TRANSPORT-CONTRACT.md § Identity). What a refusal of a frame, a
   * payload or an answer names.
   */
  Fault: {
    /**
     * The way from the value to its first fault: the names of the members it is
     * within, and its own, joined by dots; empty for the value itself.
     */
    member: string;
    /** Why it is at fault. */
    reason: records['FrameRefusalReason'];
  };
  /**
   * A frame refused, given to its readers in its place: by its transport, for
   * its first fault as BusFrame, or by its channel's typed read, for its
   * payload's first fault as its channel's (contract/TRANSPORT-CONTRACT.md §
   * Frames). A transport's own, never on the wire.
   */
  FrameRefusal: {
    /** The channel the frame names. */
    channel: string;
    /**
     * The way from the frame to its first fault; a fault of its payload is
     * within `payload`.
     */
    member: string;
    /** Why it is at fault. */
    reason: records['FrameRefusalReason'];
    payload?: unknown;
    /**
     * The resource whose scope it was delivered on; absent when it names none.
     */
    scope?: components['schemas']['ResourceId'];
    /**
     * The frame's correlation id, when it carries one BusFrame allows: a
     * request awaiting the reply it names is told of the refusal at once.
     */
    correlationId?: string;
  };
  /**
   * Why a reader refused a frame, for its first fault: `lacks`, a member it
   * lacks; `malformed`, a member that is not of its shape. A reader's rule
   * (definitions/tables/bus/frame_cases.ml).
   */
  FrameRefusalReason: 'lacks' | 'malformed';
  /**
   * What gathering the context of a resource is told beside the resource:
   * GatherResourceRequestOptions, each member of which a caller may leave out.
   * definitions/tables/client/surface.ml's `gather.resource` cases state what
   * is sent for one left out.
   */
  GatherResourceOptions: {
    /**
     * How many links out from the resource the knowledge graph reaches, nearest
     * first: 1 is what the resource links to and what cites it, and each
     * further link out adds what those link to and what cites them
     */
    depth?: number;
    /**
     * The most resources the context takes, the resource it is gathered around
     * among them, and the most passages like it
     */
    maxResources?: number;
    /** Whether to include resource content in the gathered result */
    includeContent?: boolean;
    /** Whether to include resource summaries in the gathered result */
    includeSummary?: boolean;
    /**
     * Entity types to exclude from the semantic recall built into this context
     * (caller-supplied; e.g. a chat consumer passes ['Question'] so prior
     * questions never ground answer generation). Optional; default none.
     */
    excludeEntityTypes?: string[];
  };
  /**
   * The job a worker holds, as its claim hands it: read from the job that
   * `job:claimed` carries, its attempt, its metadata's id, type, units, cursors
   * and retries, and its params, with the resource they name and with the
   * `context` that stands beside a job that yields a resource. A unit the job
   * has not reached is no member of `completedUnits` and no key of
   * `unitCursors`.
   */
  HeldJobRecord: {
    jobId: components['schemas']['JobId'];
    jobType: components['schemas']['JobType'];
    resourceId: components['schemas']['ResourceId'];
    params: components['schemas']['JobParams'];
    /**
     * The attempt in which the worker holds it. Everything it says or writes
     * for the job names it.
     */
    attempt: components['schemas']['JobAttempt'];
    /**
     * The units a worker has finished, merged across checkpoints and failures
     * as a set.
     */
    completedUnits: string[];
    /**
     * The furthest each unit begun got, keyed by unit, with what it had counted
     * there. A finished unit keeps its cursor: where it ended, and its final
     * counts.
     */
    unitCursors: { [key: string]: components['schemas']['UnitCursor'] };
    retryCount: number;
    /**
     * How many transient failures the queue retries, which
     * definitions/tables/jobs/budgets.ml states for each kind of job.
     */
    maxRetries: number;
  };
  /**
   * A held job that showed no activity for `heldJobStallMs`
   * (contract/WORKER-CONTRACT.md V2): what a worker's claims say on `stalled`.
   * What its host does then is the host's.
   */
  HeldJobStall: {
    jobId: components['schemas']['JobId'];
    jobType: components['schemas']['JobType'];
    /** When the worker was handed the job. */
    heldSince: string;
    /**
     * When the job last showed activity: its claim, a progress report, a
     * checkpoint or a commit.
     */
    lastActivityAt: string;
    /** How long it has shown none, in milliseconds. */
    silentForMs: number;
    /** The `heldJobStallMs` it was held to, in milliseconds. */
    thresholdMs: number;
  };
  /** The tokens an issuer issued at the end of a sign-in. */
  IssuedTokens: {
    /** The access token: short-lived, sent as a Bearer token. */
    access: string;
    /**
     * The refresh token: what renews the access token without another sign-in.
     */
    refresh: string;
  };
  /**
   * What a held job states when it checkpoints (`job:checkpoint`,
   * contract/JOBS.md § Checkpoints): the units finished, and the furthest each
   * unit begun got.
   */
  JobCheckpoint: {
    /**
     * The units whose annotations are all recorded. A later attempt skips them.
     * The queue adds them to those it has.
     */
    completedUnits: string[];
    /**
     * The furthest each unit begun got, keyed by unit, with what it had counted
     * there. A unit named in `completedUnits` is stated here too, by the cursor
     * it ended at. A cursor never says a unit is finished; only
     * `completedUnits` does. The queue keeps the furthest of each unit, so one
     * that is said late moves none backward.
     */
    unitCursors?: { [key: string]: components['schemas']['UnitCursor'] };
  };
  /**
   * What an attempt that failed states beside its error: what it had reached,
   * and the failure's class when its holder knows it.
   */
  JobFailure: {
    /**
     * The units whose annotations are all recorded. A later attempt skips them.
     * The queue adds them to those it has.
     */
    completedUnits?: string[];
    /**
     * The furthest each unit begun got, keyed by unit, with what it had counted
     * there. A unit named in `completedUnits` is stated here too, by the cursor
     * it ended at. A cursor never says a unit is finished; only
     * `completedUnits` does. The queue keeps the furthest of each unit, so one
     * that is said late moves none backward.
     */
    unitCursors?: { [key: string]: components['schemas']['UnitCursor'] };
    failureClass?: components['schemas']['FailureClass'];
  };
  /**
   * What whoever gives a job back states they had reached: the units finished,
   * and the furthest each unit begun got.
   */
  JobReached: {
    /**
     * The units whose annotations are all recorded. A later attempt skips them.
     * The queue adds them to those it has.
     */
    completedUnits?: string[];
    /**
     * The furthest each unit begun got, keyed by unit, with what it had counted
     * there. A unit named in `completedUnits` is stated here too, by the cursor
     * it ended at. A cursor never says a unit is finished; only
     * `completedUnits` does. The queue keeps the furthest of each unit, so one
     * that is said late moves none backward.
     */
    unitCursors?: { [key: string]: components['schemas']['UnitCursor'] };
  };
  /**
   * A different knowledge base answers at a registered address. Both dids,
   * because neither alone says what to do: a person has to recognise which
   * knowledge base they registered and which one answers. What the session's
   * signals raise (definitions/tables/client/surface.ml's `sessionSignals`).
   */
  KbIdentityConflict: {
    /** The did the entry records. */
    expectedDid: components['schemas']['KbDid'];
    /** The did the knowledge base that answered reported. */
    observedDid: components['schemas']['KbDid'];
  };
  /** What reading the active knowledge base against its entry concluded. */
  KbReadKind: 'recorded' | 'conflict' | 'no-verdict';
  /**
   * What a knowledge base said when it was asked to describe itself, read
   * against the entry it was asked as.
   */
  KbReadVerdict:
    KbReadVerdictRecorded | KbReadVerdictConflict | KbReadVerdictNoVerdict;
  /**
   * What the credential stored for a knowledge base says, read without asking
   * anyone: `authenticated`, a token is stored and has not expired; `expired`,
   * a token is stored and has expired; `signed-out`, nothing is stored.
   */
  KbSessionStatus: 'authenticated' | 'expired' | 'signed-out';
  /**
   * Where a knowledge base's stream was: for each scope, a resource's id, the
   * id of the last recorded event delivered on it.
   */
  LastEventIds: Record<
    components['schemas']['ResourceId'],
    components['schemas']['PersistedEventId']
  > & { readonly __brand: 'LastEventIds' };
  /**
   * What writing an annotation is handed: the annotation, and the job it is
   * for, where it is for one. MarkCreateRequest is the message that is sent of
   * it, with the job beside the annotation and not in it.
   */
  MarkAnnotationRequest: {
    motivation: components['schemas']['Motivation'];
    target: components['schemas']['AnnotationTarget'];
    /**
     * Optional body. Omit for annotations whose motivation alone is meaningful
     * (highlighting) or whose user-supplied content is empty. Shape matches
     * Annotation.body.
     */
    body?: components['schemas']['AnnotationBodies'];
    /**
     * The job this annotation is written for. Absent when it is written on its
     * writer's own account.
     */
    jobId?: components['schemas']['JobId'];
    /**
     * The attempt of that job in which this is written, which its sender holds.
     * With `jobId`, and never without.
     */
    attempt?: components['schemas']['JobAttempt'];
  };
  /**
   * Which looser search found a quoted selection, stated of a span whose
   * `anchorMethod` is `fuzzy-match` and only then. Which search finds it is
   * reconcile's rule (definitions/tables/annotations/reconcile_cases.ml).
   */
  MatchQuality: 'normalized' | 'case-insensitive' | 'fuzzy';
  /**
   * What a search for what a reference could refer to is told beside the
   * reference and its context: MatchSearchRequest's other members.
   * definitions/tables/client/surface.ml's `match.search` cases state what is
   * sent for one left out.
   */
  MatchSearchOptions: {
    /** Maximum number of candidate results to return */
    limit?: number;
    /** Enable semantic similarity scoring in addition to keyword matching */
    useSemanticScoring?: boolean;
  };
  /**
   * An address that opens one file of a resource by itself, for what is given
   * an address and nothing else: an image, a media player, a download link
   * (contract/TRANSPORT-HTTP.md, An address that opens one file).
   */
  MediaUrl: {
    /**
     * The address, under the client's own base URL. Whoever holds it can read
     * the file until it ends.
     */
    url: string;
    /**
     * How long the address is good for, from when the gateway minted the token
     * in it. A read begun by then is answered whole.
     */
    expiresInSeconds: number;
  };
  /**
   * A request/reply operation of the bus, by its request channel: each of
   * definitions/tables/bus/registry.ml's operations, in its order. Which an
   * operation is decides what its request, its result and its failure carry.
   */
  OperationName:
    | 'bind:update-body'
    | 'browse:resource-requested'
    | 'browse:resources-requested'
    | 'browse:annotation-requested'
    | 'browse:annotation-history-requested'
    | 'browse:events-requested'
    | 'browse:entity-types-requested'
    | 'browse:tag-schemas-requested'
    | 'browse:engines-requested'
    | 'browse:profiles-requested'
    | 'browse:kb-requested'
    | 'browse:directory-requested'
    | 'browse:conversations-requested'
    | 'frame:add-entity-type'
    | 'frame:add-tag-schema'
    | 'gather:requested'
    | 'gather:resource-requested'
    | 'gather:summary-requested'
    | 'gather:referenced-by-requested'
    | 'gather:limits-requested'
    | 'job:create'
    | 'job:ask'
    | 'job:status-requested'
    | 'job:list-requested'
    | 'job:take'
    | 'job:claim'
    | 'job:settle'
    | 'job:cancel-requested'
    | 'job:register-workers'
    | 'job:workers-requested'
    | 'job:append'
    | 'conversation:start-run'
    | 'conversation:call-tools'
    | 'conversation:return-tool'
    | 'conversation:end-run'
    | 'mark:create-request'
    | 'mark:commit'
    | 'mark:delete'
    | 'mark:archive'
    | 'mark:unarchive'
    | 'mark:update-entity-types'
    | 'mark:name-conversation'
    | 'match:search-requested'
    | 'match:resources-requested'
    | 'match:limits-requested'
    | 'weave:rebuild'
    | 'yield:create'
    | 'yield:clone-persist'
    | 'yield:update'
    | 'yield:clone-create'
    | 'yield:clone-resource-requested'
    | 'yield:clone-token-requested'
    | 'yield:add-turn';
  /**
   * A rectangle on a page of a PDF, in PDF points from the page's bottom-left
   * corner, y increasing upward: what the value of a PDF's FragmentSelector
   * names. RFC 3778, whose parameters that value has, measures from the top
   * left corner instead.
   */
  PdfCoordinate: {
    /** The page the rectangle is on. */
    page: number;
    /** The rectangle's left edge. */
    x: number;
    /** The rectangle's bottom edge. */
    y: number;
    /** The rectangle's width. */
    width: number;
    /** The rectangle's height. */
    height: number;
  };
  /**
   * The annotation a mark state unit is composing, from the selection a request
   * asked for, until it is submitted or cancelled.
   */
  PendingAnnotation: {
    selector: components['schemas']['AnnotationSelector'];
    motivation: components['schemas']['Motivation'];
  };
  /**
   * What a sign-in by a page redirect remembers across the trip to the issuer
   * and back: the verifier and the state the issuer's response must match,
   * where the person was connecting, what they believed they were connecting
   * to, and the issuer's endpoints, so its completion asks nothing twice.
   */
  PendingAuthorization: {
    /**
     * What the issuer's response must carry back to belong to this sign-in:
     * random, as base64url.
     */
    state: string;
    /**
     * The PKCE code verifier (RFC 7636) the authorization code is exchanged
     * with: random, as base64url.
     */
    verifier: string;
    /**
     * Where the issuer sends the person back to, named again when the code is
     * exchanged.
     */
    redirectUri: string;
    /** Where the person was connecting. */
    target: components['schemas']['HttpEndpoint'];
    /**
     * The issuer the knowledge base trusts, and the endpoints of it a client
     * uses.
     */
    issuer: PendingAuthorizationIssuer;
    /**
     * The registered knowledge base being signed in to again. Absent when it is
     * none.
     */
    kbId?: string;
    /**
     * The did of what the person believed they clicked, checked against the
     * answer and never assumed. Absent when they named nothing.
     */
    expectedDid?: components['schemas']['KbDid'];
    /**
     * The name of what the person believed they clicked. Absent when they named
     * nothing.
     */
    expectedName?: string;
  };
  /**
   * A request was refused for lack of permission. What the session's signals
   * raise (definitions/tables/client/surface.ml's `sessionSignals`).
   */
  PermissionDenied: {
    /** The refusal's own message, untranslated; null when it gave none. */
    detail: string | null;
  };
  /**
   * Words of a text, as a selection quotes them: the words themselves, and
   * maybe the text just before and just after them, which tell apart the places
   * they occur.
   */
  QuotedText: {
    /** The words quoted. */
    exact: string;
    /** The text just before them. */
    prefix?: string;
    /** The text just after them. */
    suffix?: string;
  };
  /**
   * Where a quoted selection was found in a text, and how it was found, told
   * apart by `anchorMethod`, one of AnchorMethod's words: a fuzzy match also
   * names its search, `matchQuality`, and no other states one.
   */
  ReconciledSpan:
    | ReconciledSpanUniqueMatch
    | ReconciledSpanContextRecovered
    | ReconciledSpanFirstOfMany
    | ReconciledSpanFuzzyMatch;
  /**
   * What a reading of what refers to a resource is told beside the resource:
   * GatherReferencedByRequest's other members.
   * definitions/tables/client/surface.ml's `gather.referencedBy` cases state
   * what is sent for one left out.
   */
  ReferencedByFilters: {
    /**
     * The one motivation the annotations answered have. A conversation has
     * none, so where one is stated annotations alone are answered. Where none
     * is, every annotation and every conversation that refers to the resource
     * is.
     */
    motivation?: components['schemas']['Motivation'];
    /**
     * How many of what refers to the resource are passed over before the page
     * begins.
     */
    offset?: number;
    /** The most entries a page has. */
    limit?: number;
  };
  /**
   * Why a request of a client failed: a live query, a cache's load, or a read
   * asked afresh. A request over the bus fails with a code of `busRequest`; one
   * its transport could not carry, or one over HTTP, with a code of
   * `transport`. Each SDK's errors of those two vocabularies carry it, as each
   * states them.
   */
  RequestFailureCode: BusRequestErrorCode | TransportErrorCode;
  /**
   * A resource's bytes as the content transport answers them, whole, with the
   * media type it answered with.
   */
  ResourceRepresentation: {
    /** The bytes, whole. */
    data: components['schemas']['Binary'];
    /** The media type the content transport answered with. */
    contentType: string;
  };
  /**
   * What a text search for resources is told beside its text:
   * MatchResourcesRequest's other members.
   * definitions/tables/client/surface.ml's `match.resources` cases state what
   * is sent for one left out.
   */
  ResourceSearchFilters: {
    archived?: boolean;
    entityType?: string;
    /**
     * How many of the resources the search finds are passed over before the
     * page begins.
     */
    offset?: number;
    /** The most resources a page has. */
    limit?: number;
  };
  /**
   * A channel a resource's scope carries, by its name: each of
   * definitions/tables/bus/registry.ml's channels that its `audience.scoped`
   * lists, in the registry's order. One is read for a resource.
   */
  ScopedChannelName:
    | 'yield:representation-added'
    | 'yield:representation-removed'
    | 'mark:added'
    | 'mark:removed'
    | 'mark:body-updated'
    | 'mark:entity-tag-added'
    | 'mark:entity-tag-removed'
    | 'mark:archived'
    | 'mark:unarchived'
    | 'job:assigned'
    | 'job:cancel-accepted'
    | 'job:released'
    | 'job:completed'
    | 'job:failed'
    | 'job:cancelled';
  /**
   * A search pipeline's state: the results of the last query answered, and
   * whether a query is still on its way. What a result is, R, is the search's
   * source's.
   */
  SearchState: SearchState<unknown>;
  /**
   * Why a session ended: `expired`, the issuer refused to renew its token;
   * `refused`, the gateway refused a token its issuer had just issued.
   */
  SessionEndReason: 'expired' | 'refused';
  /**
   * A session ended, and why. What the session's signals raise
   * (definitions/tables/client/surface.ml's `sessionSignals`).
   */
  SessionEnded: {
    /** Why it ended. */
    reason: records['SessionEndReason'];
  };
  /**
   * The entry a sign-in landed on, and what the person believed, so a host can
   * set the two against each other and say when they differ. The sign-in stands
   * either way: the knowledge base that answered is the one reached.
   */
  SignInOutcome: {
    /** The entry the sign-in made or signed in to again. */
    kb: components['schemas']['KnowledgeBase'];
    /**
     * What the person believed they were signing in to. Absent when they named
     * nothing.
     */
    expected?: records['Expected'];
  };
  /**
   * What a completed sign-in learned, as a registry is handed it to record:
   * where it was, who the knowledge base there says it is, the tokens, and what
   * the person believed they were signing in to.
   */
  SignedIn: {
    /** Where the sign-in was. */
    endpoint: components['schemas']['KbEndpoint'];
    /** What the knowledge base said of itself, asked with the new token. */
    description: components['schemas']['KbDescription'];
    /** The tokens, as a registry keeps them. */
    session: records['StoredSession'];
    /**
     * The registered knowledge base the person signed in to again. Absent when
     * it is none.
     */
    kbId?: string;
    /**
     * The did of what the person believed they clicked. Absent when they named
     * nothing.
     */
    expectedDid?: components['schemas']['KbDid'];
    /**
     * The name of what the person believed they clicked. Absent when they named
     * nothing.
     */
    expectedName?: string;
  };
  /**
   * What is kept of a sign-in: the tokens an issuer issued, the client they
   * were issued to, and the issuer's endpoints a renewal and a sign-out need,
   * learned once at sign-in so no session asks again. TOKENS, never a password.
   * A stored value that lacks a member it requires is no session.
   */
  StoredSession: {
    /** The access token: short-lived, sent as a Bearer token. */
    access: records['AccessToken'];
    /**
     * The refresh token: what renews the access token at the issuer without
     * another sign-in.
     */
    refresh: string;
    /**
     * The client the tokens were issued to, which a renewal and a revocation
     * name.
     */
    clientId: string;
    /** The issuer's token endpoint, where the refresh grant is made. */
    tokenEndpoint: string;
    /**
     * The issuer's revocation endpoint (RFC 7009), where a sign-out tells it to
     * forget the refresh token. Absent when the issuer has none.
     */
    revocationEndpoint?: string;
    /**
     * Who the gateway said the sign-in's person is, as the key their caches and
     * stream position are kept under (`lastEventIdKeyPrefix`), never the did
     * itself. Written once the gateway names the person, on the sign-in whose
     * token it was asked about; a renewal keeps it, a new sign-in starts
     * without it, and forgetting the sign-in, however it is forgotten, reads it
     * first to delete what is kept under it. Absent for a sign-in whose gateway
     * has not yet named its person.
     */
    personKey?: string;
  };
  /**
   * What checking one open resource against its knowledge base concluded.
   * `gone` is the only verdict that closes it, and it means the knowledge base
   * said the resource does not exist, not that the check failed: a failed
   * transport, a timeout and a peer that is down are each `unknown`, and an
   * unknown resource stays open.
   */
  TabCheck: TabCheckGone | TabCheckReady | TabCheckUnknown;
  /** What checking an open resource against its knowledge base concluded. */
  TabVerdict: 'gone' | 'ready' | 'unknown';
  /**
   * A span of a text: the code points from `start` up to but not including
   * `end`, the words they are, and maybe the text just before and just after
   * them.
   */
  TextSpan: {
    /**
     * The offset the span starts at, in Unicode code points from the text's
     * start.
     */
    start: number;
    /**
     * The offset just past the span, in Unicode code points from the text's
     * start.
     */
    end: number;
    /** The words quoted. */
    exact: string;
    /** The text just before them. */
    prefix?: string;
    /** The text just after them. */
    suffix?: string;
  };
  /**
   * A channel no resource's scope carries, by its name: each of
   * definitions/tables/bus/registry.ml's channels that its `audience.scoped`
   * does not list, in the registry's order. One is read for no resource.
   */
  UnscopedChannelName:
    | 'yield:created'
    | 'yield:cloned'
    | 'yield:updated'
    | 'yield:moved'
    | 'yield:turn-added'
    | 'yield:create'
    | 'yield:clone-persist'
    | 'yield:update'
    | 'yield:clone'
    | 'yield:clone-token-requested'
    | 'yield:clone-resource-requested'
    | 'yield:clone-create'
    | 'yield:create-ok'
    | 'yield:create-failed'
    | 'yield:clone-persist-ok'
    | 'yield:clone-persist-failed'
    | 'yield:update-ok'
    | 'yield:update-failed'
    | 'yield:clone-token-generated'
    | 'yield:clone-token-failed'
    | 'yield:clone-resource-result'
    | 'yield:clone-resource-failed'
    | 'yield:clone-created'
    | 'yield:clone-create-failed'
    | 'yield:add-turn'
    | 'yield:add-turn-ok'
    | 'yield:add-turn-failed'
    | 'mark:conversation-named'
    | 'mark:create-request'
    | 'mark:delete'
    | 'mark:update-body'
    | 'mark:archive'
    | 'mark:unarchive'
    | 'mark:update-entity-types'
    | 'mark:create-ok'
    | 'mark:create-failed'
    | 'mark:commit'
    | 'mark:commit-ok'
    | 'mark:commit-failed'
    | 'mark:delete-ok'
    | 'mark:delete-failed'
    | 'mark:archive-ok'
    | 'mark:archive-failed'
    | 'mark:unarchive-ok'
    | 'mark:unarchive-failed'
    | 'mark:update-entity-types-ok'
    | 'mark:update-entity-types-failed'
    | 'mark:name-conversation'
    | 'mark:name-conversation-ok'
    | 'mark:name-conversation-failed'
    | 'mark:body-update-failed'
    | 'mark:requested'
    | 'mark:submit'
    | 'mark:create-error'
    | 'mark:delete-error'
    | 'bind:body-error'
    | 'frame:entity-type-added'
    | 'frame:tag-schema-added'
    | 'frame:add-entity-type'
    | 'frame:add-tag-schema'
    | 'frame:entity-type-add-ok'
    | 'frame:entity-type-add-failed'
    | 'frame:tag-schema-add-ok'
    | 'frame:tag-schema-add-failed'
    | 'principal:profiled'
    | 'principal:profile'
    | 'bind:initiate'
    | 'bind:update-body'
    | 'bind:body-updated'
    | 'bind:body-update-failed'
    | 'match:search-requested'
    | 'match:search-results'
    | 'match:search-failed'
    | 'match:resources-requested'
    | 'match:resources-result'
    | 'match:resources-failed'
    | 'match:limits-requested'
    | 'match:limits-result'
    | 'match:limits-failed'
    | 'gather:requested'
    | 'gather:complete'
    | 'gather:failed'
    | 'gather:resource-requested'
    | 'gather:resource-complete'
    | 'gather:resource-failed'
    | 'gather:summary-requested'
    | 'gather:summary-result'
    | 'gather:summary-failed'
    | 'gather:referenced-by-requested'
    | 'gather:referenced-by-result'
    | 'gather:referenced-by-failed'
    | 'gather:limits-requested'
    | 'gather:limits-result'
    | 'gather:limits-failed'
    | 'browse:resource-requested'
    | 'browse:resource-result'
    | 'browse:resource-failed'
    | 'browse:resources-requested'
    | 'browse:resources-result'
    | 'browse:resources-failed'
    | 'browse:annotation-requested'
    | 'browse:annotation-result'
    | 'browse:annotation-failed'
    | 'browse:events-requested'
    | 'browse:events-result'
    | 'browse:events-failed'
    | 'browse:annotation-history-requested'
    | 'browse:annotation-history-result'
    | 'browse:annotation-history-failed'
    | 'browse:entity-types-requested'
    | 'browse:entity-types-result'
    | 'browse:entity-types-failed'
    | 'browse:tag-schemas-requested'
    | 'browse:tag-schemas-result'
    | 'browse:tag-schemas-failed'
    | 'browse:engines-requested'
    | 'browse:engines-result'
    | 'browse:engines-failed'
    | 'browse:profiles-requested'
    | 'browse:profiles-result'
    | 'browse:profiles-failed'
    | 'browse:kb-requested'
    | 'browse:kb-result'
    | 'browse:kb-failed'
    | 'browse:directory-requested'
    | 'browse:directory-result'
    | 'browse:directory-failed'
    | 'browse:conversations-requested'
    | 'browse:conversations-result'
    | 'browse:conversations-failed'
    | 'browse:click'
    | 'browse:resource-open'
    | 'browse:resource-viewed'
    | 'browse:entity-type-clicked'
    | 'panel:toggle'
    | 'panel:open'
    | 'panel:close'
    | 'shell:sidebar-toggle'
    | 'tabs:close'
    | 'tabs:reorder'
    | 'nav:link-clicked'
    | 'nav:push'
    | 'nav:external'
    | 'beckon:hover'
    | 'beckon:focus'
    | 'beckon:sparkle'
    | 'job:append'
    | 'job:append-ok'
    | 'job:append-failed'
    | 'job:report-progress'
    | 'job:checkpoint'
    | 'job:announce'
    | 'job:status-requested'
    | 'job:list-requested'
    | 'job:create'
    | 'job:ask'
    | 'job:take'
    | 'job:claim'
    | 'job:settle'
    | 'job:cancel-requested'
    | 'job:register-workers'
    | 'job:workers-requested'
    | 'job:status-result'
    | 'job:status-failed'
    | 'job:list-result'
    | 'job:list-failed'
    | 'job:created'
    | 'job:create-failed'
    | 'job:ask-ok'
    | 'job:ask-failed'
    | 'job:take-ok'
    | 'job:take-failed'
    | 'job:claimed'
    | 'job:claim-failed'
    | 'job:settle-ok'
    | 'job:settle-failed'
    | 'job:cancel-ok'
    | 'job:cancel-failed'
    | 'job:register-workers-ok'
    | 'job:register-workers-failed'
    | 'job:workers-result'
    | 'job:workers-failed'
    | 'conversation:run-started'
    | 'conversation:tools-called'
    | 'conversation:tool-returned'
    | 'conversation:run-ended'
    | 'conversation:start-run'
    | 'conversation:start-run-ok'
    | 'conversation:start-run-failed'
    | 'conversation:call-tools'
    | 'conversation:call-tools-ok'
    | 'conversation:call-tools-failed'
    | 'conversation:return-tool'
    | 'conversation:return-tool-ok'
    | 'conversation:return-tool-failed'
    | 'conversation:end-run'
    | 'conversation:end-run-ok'
    | 'conversation:end-run-failed'
    | 'weave:applied'
    | 'smelt:settled'
    | 'weave:rebuild'
    | 'weave:rebuild-ok'
    | 'weave:rebuild-failed'
    | 'settings:theme-changed'
    | 'settings:line-numbers-toggled'
    | 'settings:locale-changed'
    | 'settings:hover-delay-changed'
    | 'bus:resume-gap'
    | 'session:joined'
    | 'session:left';
  /**
   * What an upload reports as it goes, told apart by `phase`: that it began,
   * with its size when its ByteSource states one, then the bytes sent so far,
   * then the resource they are of. An upload of several files reports them as
   * one: its size is all of theirs, stated when every ByteSource states its
   * own. An upload with a source that states no length reports none: a size it
   * made up would be a size the caller could not tell from a true one.
   */
  UploadProgress:
    UploadProgressStarted | UploadProgressProgress | UploadProgressFinished;
  /**
   * What a worker can say of itself at any moment (contract/WORKER-CONTRACT.md
   * V1): what a worker's claims hand it as `vitals`, and what the worker
   * service answers of each engine beside the engine and its jobs
   * (definitions/schemas/worker/worker_engine_health.ml).
   */
  WorkerVitals: {
    /** When it last heard of a job that waits, one it takes or not, or null. */
    lastQueuedEventAt: string | null;
    /**
     * When it was last given a job, or null. A claim answered with none pending
     * is not one.
     */
    lastClaimAt: string | null;
    /** When a job it held last settled, or null. */
    lastFinishedAt: string | null;
    /** When it was last active, or null. */
    lastActivityAt: string | null;
    /** The job it holds, or null. */
    activeJob: components['schemas']['WorkerActiveJob'] | null;
    /** How many jobs it has completed since the service started. */
    jobsCompleted: number;
  };
}

/** The tables the SDK carries as values, and what only they reach. */
export interface tables {
  /**
   * definitions/tables/archivist/default_entity_types.ml: the entity types an
   * Archivist seeds, in the order it seeds them.
   */
  ArchivistDefaultEntityTypes: {
    /** The rule the table states, in prose. */
    $comment: string;
    /** The default entity types, in seed order. */
    entityTypes: string[];
  };
  /**
   * definitions/tables/archivist/derived.ml: each kind of file the Archivist
   * makes of the record, in its state directory, and can make again.
   */
  ArchivistDerived: {
    /** The rule the table states, in prose. */
    $comment: string;
    /** Each kind of derived file, by its name. */
    files: ArchivistDerivedFiles;
    /** What fills each part of a path that is in braces. */
    holes: components['schemas']['PathHole'][];
  };
  /**
   * definitions/tables/archivist/layout.ml: what a knowledge base's folder is
   * called, and every kind of file in it.
   */
  ArchivistLayout: {
    /** The rule the table states, in prose. */
    $comment: string;
    /**
     * What a knowledge base's folder is called. It is at the top of the working
     * tree.
     */
    folder: string;
    /**
     * Every kind of file in the folder, by its name. A file there that is of
     * none of them is no part of a knowledge base.
     */
    files: ArchivistLayoutFiles;
    /** What fills each part of a path that is in braces. */
    holes: components['schemas']['PathHole'][];
    /**
     * The directory the stack's documents are in, from the root of the working
     * tree. The launcher reads them, and the Archivist does not.
     */
    stackDirectory: string;
    /**
     * Each kind of stream the record has, as definitions/tables/bus/registry.ml
     * says which kind an event is in: what a stream of it is called, and its
     * directory.
     */
    streams: ArchivistLayoutStreams;
    /** The files of a stream. */
    eventFile: ArchivistLayoutEventFile;
  };
  /**
   * definitions/tables/archivist/messages.ml: the words of the Archivist's own
   * refusals, and of the messages it logs that a reader relies on.
   */
  ArchivistMessages: {
    /** The rule the table states, in prose. */
    $comment: string;
    /**
     * Each refusal to start of the Archivist's own, written in
     * definitions/tables/service_environment/boot_refusals.ml's `line`.
     */
    boot: ArchivistMessagesBootItem[];
    /**
     * The failure a reply that cannot be sent is answered with instead, on the
     * operation's failure channel.
     */
    unsent: ArchivistMessagesUnsentItem[];
    /** Each refusal of an operation, on the operation's failure channel. */
    refusals: ArchivistMessagesRefusalsItem[];
    /**
     * The refusal of every route of the HTTP surface but `/health`: a token
     * that is missing, or not of the knowledge base's issuer and audience, or
     * without the service role.
     */
    unauthorized: ArchivistMessagesUnauthorized;
    /** Each other error a route of the HTTP surface answers with. */
    http: ArchivistMessagesHttpItem[];
    /**
     * Each message the Archivist logs that a reader of its output relies on.
     */
    logged: ArchivistMessagesLoggedItem[];
  };
  /**
   * definitions/tables/bus/reply_bounds.ml: each list or map an operation's
   * reply carries that its own schema does not bound, and what bounds it.
   */
  BusReplyBounds: {
    /** The rule the table states, in prose. */
    $comment: string;
    /** Each operation, by its request's channel. */
    replies: {
      [key: string]: { [key: string]: BusReplyBoundsRepliesValueValue };
    };
  };
  /**
   * definitions/tables/control/service_groups.ml: each service group's roles.
   */
  ControlServiceGroups: {
    /** The rule the table states, in prose. */
    $comment: string;
    groups: ControlServiceGroupsGroupsItem[];
  };
  /**
   * definitions/tables/dispatcher/messages.ml: the words of the dispatcher's
   * own refusals, and of the errors it writes into a job.
   */
  DispatcherMessages: {
    /** The rule the table states, in prose. */
    $comment: string;
    /**
     * Each refusal the dispatcher makes itself, on the operation's failure
     * channel.
     */
    refusals: DispatcherMessagesRefusalsItem[];
    /** Each error the dispatcher ends a job with in words of its own. */
    errors: DispatcherMessagesErrorsItem[];
  };
  /**
   * definitions/tables/embedding/requests.ml: how a service asks its embedding
   * provider for the vectors of many texts.
   */
  EmbeddingRequests: {
    /** The rule the table states, in prose. */
    $comment: string;
    /**
     * How each kind of provider is asked, by its `type` (EmbeddingConfig):
     * every kind, and no other.
     */
    providers: { [key: string]: EmbeddingRequestsProvidersValue };
    /**
     * How long each request has, counted from when it is sent and not from when
     * its batch began. Asking a busy provider again is within it.
     */
    requestSeconds: number;
    /**
     * A request for the vectors of documents that the provider answers busy is
     * asked again, after each wait in turn, while the request's own time allows
     * the wait. A provider busy at every asking fails the request with that
     * status. A query is asked once.
     */
    busy: EmbeddingRequestsBusy;
    /**
     * How many times, at most, a starting service asks again a provider that
     * answered 404, taken to be still fetching the model, or could not be
     * reached, taken to be still starting: within the time the service has to
     * start.
     */
    startAgain: number;
  };
  /** definitions/tables/gateway/media_token.ml: what a media token is. */
  GatewayMediaToken: {
    /** The rule the table states, in prose. */
    $comment: string;
    /** Its JOSE header, exactly. */
    header: GatewayMediaTokenHeader;
    /** Its claims beside `iat` and `exp`, each filled as the table says. */
    claims: GatewayMediaTokenClaims;
    /** `exp` less `iat`. */
    lifetimeSeconds: number;
  };
  /**
   * definitions/tables/gateway/messages.ml: the words of the gateway's own
   * refusals.
   */
  GatewayMessages: {
    /** The rule the table states, in prose. */
    $comment: string;
    /** Each refusal the gateway makes itself. */
    messages: GatewayMessagesMessagesItem[];
    /**
     * Each failure frame the gateway delivers itself, on the stream of the
     * client whose request it answers.
     */
    failures: GatewayMessagesFailuresItem[];
    /** The `WWW-Authenticate` of a 401. */
    challenges: GatewayMessagesChallenges;
  };
  /**
   * definitions/tables/gateway/response_headers.ml: the headers on every
   * response the gateway sends.
   */
  GatewayResponseHeaders: {
    /** The rule the table states, in prose. */
    $comment: string;
    /** Each header every response carries, and its value. */
    every: GatewayResponseHeadersEveryItem[];
    /** The header that names the request. */
    requestId: string;
    /** Each header no response carries. */
    absent: string[];
    /** How the gateway answers an `OPTIONS` request. */
    preflight: GatewayResponseHeadersPreflight;
  };
  /**
   * definitions/tables/graph/schema.ml: the shape of the graph a store keeps,
   * as a reader of the store finds it.
   */
  GraphSchema: {
    /** The rule the table states, in prose. */
    $comment: string;
    /** Each kind of node the graph holds. */
    nodes: GraphSchemaNodes;
    /** Each kind of relationship the graph holds. */
    relationships: GraphSchemaRelationships;
    /**
     * What a relationship goes to and the graph has not been given yet: a node
     * of its kind that holds its key and the marker, `true`, and nothing else.
     * A node without the marker is no stub.
     */
    stub: GraphSchemaStub;
  };
  /**
   * definitions/tables/inference/provider_keys.ml: which inference providers
   * take a key, and what each is called.
   */
  InferenceProviderKeys: {
    /** The rule the table states, in prose. */
    $comment: string;
    /**
     * Each provider, by its name (InferenceProvider): every provider, and no
     * other.
     */
    providers: Partial<
      Record<
        components['schemas']['InferenceProvider'],
        InferenceProviderKeysProvidersValue
      >
    >;
  };
  /**
   * definitions/tables/jobs/budgets.ml: the retry budget of each kind of job.
   */
  JobsBudgets: {
    /** The rule the table states, in prose. */
    $comment: string;
    /** One row for each kind of job. */
    budgets: JobsBudgetsBudgetsItem[];
  };
  /**
   * definitions/tables/jobs/storage.ml: where the job queue keeps its state on
   * the broker.
   */
  JobsStorage: {
    /** The rule the table states, in prose. */
    $comment: string;
    /** The work-queue stream every job is published into. */
    stream: JobsStorageStream;
    /**
     * The durable consumer that delivers each job to the dispatcher holding its
     * lease.
     */
    consumer: JobsStorageConsumer;
    /** The KV bucket that keeps one record per job, keyed by the job's id. */
    bucket: JobsStorageBucket;
    /**
     * The KV bucket that keeps what each account said last of its workers,
     * keyed by the SHA-256 of the account's DID.
     */
    workers: JobsStorageWorkers;
  };
  /**
   * definitions/tables/librarian/answer_formats.ml: the element of the array
   * each prompt that asks for elements asks a model for.
   */
  LibrarianAnswerFormats: {
    /** The rule the table states, in prose. */
    $comment: string;
    formats: LibrarianAnswerFormatsFormatsItem[];
  };
  /**
   * definitions/tables/librarian/followed.ml: the signals a Librarian follows.
   */
  LibrarianFollowed: {
    /** The rule the table states, in prose. */
    $comment: string;
    /** Each signal the Librarian follows. */
    signals: string[];
  };
  /**
   * definitions/tables/librarian/messages.ml: the words of a Librarian's
   * refusals to start on its document or its environment, of the failures it
   * answers that are the Librarian's own, and of the messages it logs that a
   * reader relies on.
   */
  LibrarianMessages: {
    /** The rule the table states, in prose. */
    $comment: string;
    /**
     * Each refusal to start on its document or its environment, written in
     * definitions/tables/service_environment/boot_refusals.ml's `line`.
     */
    boot: WorkerMessagesBootItem[];
    /**
     * Each failure of a request that is the Librarian's own, on the request's
     * failure channel.
     */
    failures: ArchivistMessagesUnsentItem[];
    /**
     * Each message the Librarian logs that a reader of its output relies on.
     */
    logged: SmelterMessagesLoggedItem[];
  };
  /**
   * definitions/tables/librarian/places.ml: how many requests of one channel a
   * Librarian answers at once, and how many wait.
   */
  LibrarianPlaces: {
    /** The rule the table states, in prose. */
    $comment: string;
    /** Each request the two bounds are of: each has places of its own. */
    requests: string[];
    /** How many requests of one channel are answered at once, at most. */
    atOnce: number;
    /**
     * How many requests of one channel wait, at most, beside those being
     * answered.
     */
    waiting: number;
  };
  /**
   * definitions/tables/retry/rules.ml: what each of the five retry rules
   * retries, as sets. definitions/tables/retry/cases.ml's rows are examples of
   * them.
   */
  RetryRules: {
    /** The rule the table states, in prose. */
    $comment: string;
    /** A boot pass or a bus request, asked about a response's status. */
    boot: RetryRulesBoot;
    /** A job's retry budget, asked about a response's status. */
    job: RetryRulesJob;
    /**
     * An HTTP client's request, asked about a response's status, the request's
     * method, and whether it carries an `Idempotency-Key`. It is retried at one
     * of `statuses` when it carries a key or its method is one of
     * `idempotentMethods`, and at no other status.
     */
    transport: RetryRulesTransport;
    /**
     * Exchanging a refresh token at its issuer, asked about the issuer's
     * answer.
     */
    refresh: RetryRulesRefresh;
    /**
     * A request its sender sends again itself, asked about the code it failed
     * with: a job's follower's ask for the job's status
     * (`job:status-requested`, contract/JOBS.md § Following a job), and a held
     * job's commit (`mark:commit`, contract/WORKER-CONTRACT.md § Committing
     * annotations).
     */
    follow: RetryRulesFollow;
  };
  /**
   * definitions/tables/service_environment/boot_refusals.ml: what a service
   * writes when it refuses to start on its configuration document or its
   * environment.
   */
  ServiceEnvironmentBootRefusals: {
    /** The rule the table states, in prose. */
    $comment: string;
    /** The services that refuse to start so. */
    services: ServiceTelemetryTelemetrySpansItemServicesItem[];
    /**
     * The one line the service writes to stderr, its refusal in place of
     * `{refusal}`, before it exits.
     */
    line: string;
    /** The status it exits with. */
    exitCode: number;
    /** Each refusal. */
    refusals: ServiceEnvironmentBootRefusalsRefusalsItem[];
  };
  /**
   * definitions/tables/service_environment/variables.ml: every environment
   * variable a Xynolog service reads, beside its configuration document.
   */
  ServiceEnvironmentVariables: {
    /** The rule the table states, in prose. */
    $comment: string;
    variables: ServiceEnvironmentVariablesVariablesItem[];
  };
  /**
   * definitions/tables/service_telemetry/log_lines.ml: the lines a service
   * writes to its log, and the line of its supervisor it counts.
   */
  ServiceTelemetryLogLines: {
    /** The rule the table states, in prose. */
    $comment: string;
    /** The lines of a service's logger. */
    logger: ServiceTelemetryLogLinesLogger;
    /** A line of the bus log. */
    bus: ServiceTelemetryLogLinesBus;
    /** The line the supervisor writes when it starts a service. */
    supervisor: ServiceTelemetryLogLinesSupervisor;
  };
  /**
   * definitions/tables/service_telemetry/messages.ml: the words of the messages
   * more than one service logs that a reader relies on.
   */
  ServiceTelemetryMessages: {
    /** The rule the table states, in prose. */
    $comment: string;
    /** The services that log every message of `logged`. */
    services: ServiceTelemetryTelemetrySpansItemServicesItem[];
    /** Each message every one of `services` logs. */
    logged: SmelterMessagesLoggedItem[];
  };
  /**
   * definitions/tables/service_telemetry/telemetry.ml: the telemetry each
   * Xynolog service exports over OTLP: its spans and metrics, the services that
   * export each, and the attributes each carries.
   */
  ServiceTelemetryTelemetry: {
    /** The rule the table states, in prose. */
    $comment: string;
    /**
     * The services that reach the bus through an SDK, and for each the SDK
     * transports it uses, or of a transport it uses part of, the rows it
     * exports.
     */
    sdk: Partial<
      Record<ServiceTelemetryTelemetrySpansItemServicesItem, string[]>
    >;
    resource: ServiceTelemetryTelemetryResourceItem[];
    spans: ServiceTelemetryTelemetrySpansItem[];
    metrics: ServiceTelemetryTelemetryMetricsItem[];
  };
  /**
   * definitions/tables/smelter/applied.ml: the events of the record a Smelter
   * applies.
   */
  SmelterApplied: {
    /** The rule the table states, in prose. */
    $comment: string;
    /**
     * The streams of the record a Smelter follows, by what they are of: every
     * stream of each kind named.
     */
    follows: SmelterAppliedFollowsItem[];
    /** Each event the Smelter applies. */
    events: string[];
  };
  /**
   * definitions/tables/smelter/messages.ml: the words of the messages the
   * Smelter logs that a reader relies on.
   */
  SmelterMessages: {
    /** The rule the table states, in prose. */
    $comment: string;
    /** Each message the Smelter logs that a reader of its output relies on. */
    logged: SmelterMessagesLoggedItem[];
  };
  /**
   * definitions/tables/steward/followed.ml: the events of the record that have
   * the Steward look at a resource.
   */
  StewardFollowed: {
    /** The rule the table states, in prose. */
    $comment: string;
    events: string[];
  };
  /**
   * definitions/tables/steward/rules.ml: the rules by which the Steward asks
   * for jobs, and what the words of them say.
   */
  StewardRules: {
    /** The rule the table states, in prose. */
    $comment: string;
    /**
     * The words that the rules use and that are no facts, each after those it
     * is made of.
     */
    definitions: StewardRulesDefinitionsItem[];
    rules: StewardRulesRulesItem[];
    /**
     * After how many of a rule's jobs in a row have failed for a passing
     * reason, of whatever things, the rule pauses.
     */
    pauseAfterCount: number;
  };
  /**
   * definitions/tables/steward/words.ml: the words that the Steward's rules are
   * made of in the end, and what each says.
   */
  StewardWords: {
    /** The rule the table states, in prose. */
    $comment: string;
    /**
     * What a Steward reads, of the record or of the registry of media types,
     * and is so or not.
     */
    facts: StewardWordsFactsItem[];
    /** Who may be named by what they are to a resource. */
    people: StewardWordsPeopleItem[];
  };
  /**
   * definitions/tables/weaver/folded.ml: the events of the record a Weaver's
   * fold applies.
   */
  WeaverFolded: {
    /** The rule the table states, in prose. */
    $comment: string;
    /**
     * The streams of the record a Weaver follows, by what they are of: every
     * stream of each kind named.
     */
    follows: WeaverFoldedFollowsItem[];
    /** Each event the Weaver's fold applies. */
    events: string[];
  };
  /**
   * definitions/tables/weaver/messages.ml: the words of the Weaver's refusals
   * to start, and of the messages it logs that a reader relies on.
   */
  WeaverMessages: {
    /** The rule the table states, in prose. */
    $comment: string;
    /**
     * Each refusal to start whose words are stated, written in
     * definitions/tables/service_environment/boot_refusals.ml's `line`.
     */
    boot: WorkerMessagesBootItem[];
    /** Each message the Weaver logs that a reader of its output relies on. */
    logged: SmelterMessagesLoggedItem[];
  };
  /**
   * definitions/tables/worker/answer_formats.ml: the element of the array each
   * kind of detection asks a model for.
   */
  WorkerAnswerFormats: {
    /** The rule the table states, in prose. */
    $comment: string;
    formats: WorkerAnswerFormatsFormatsItem[];
  };
  /**
   * definitions/tables/worker/generation_choices.ml: the values of a
   * generation's `task` and `structure` a worker has words of its own for.
   */
  WorkerGenerationChoices: {
    /** The rule the table states, in prose. */
    $comment: string;
    /** The values of GenerationJobRequest's `task`, in order. */
    tasks: WorkerGenerationChoicesTasksItem[];
    /** The one of `tasks` a job that states no `task` is given. */
    unsetTask: string;
    /**
     * The values of GenerationJobRequest's `structure`, in order. A job that
     * states none is asked for none.
     */
    structures: WorkerGenerationChoicesStructuresItem[];
  };
  /**
   * definitions/tables/worker/messages.ml: the words of a Worker service's
   * refusals to start, of the errors it fails a job with, of the refusals of
   * the factory that makes an engine's client, and of the messages it logs that
   * a reader relies on.
   */
  WorkerMessages: {
    /** The rule the table states, in prose. */
    $comment: string;
    /**
     * Each refusal to start, written in
     * definitions/tables/service_environment/boot_refusals.ml's `line`.
     */
    boot: WorkerMessagesBootItem[];
    /**
     * How an error names the job, by its type, as `{job}`: `{motivation}` is a
     * mark job's motivation, and `{yields}` what a yield job yields.
     */
    job: WorkerMessagesJob;
    /**
     * Each error a job is failed with that is the worker's own: the `error` of
     * its `job:settle`.
     */
    errors: WorkerMessagesErrorsItem[];
    /**
     * Each refusal of the factory that makes an engine's client, which a
     * service's refusal to start carries as its `{refused}`.
     */
    factory: WorkerMessagesFactoryItem[];
    /** Each `{detail}` of `unreadable`. */
    details: WorkerMessagesDetailsItem[];
    /** Each `{said}` of `wait-stated`. */
    waits: WorkerMessagesWaitsItem[];
    /**
     * Each hole of an error that has words of its own: the `{source}` of an
     * error of learning a model's limits, by provider, and the `{said}` of
     * `pdf-cut-off` and `pdf-uncompiled`, where the compiler had none.
     */
    said: WorkerMessagesSaidItem[];
    /**
     * Each part of the `{why}` of `withheld` and of `generation-failed`, in the
     * order of its rows: a part is there where its `situation` holds, and
     * `{why}` is empty where none does.
     */
    stopDetails: WorkerMessagesStopDetailsItem[];
    /**
     * Each message a Worker service logs that a reader of its output relies on,
     * among them what its inference drivers and its limits answers log, which a
     * Librarian logs too.
     */
    logged: SmelterMessagesLoggedItem[];
  };
}

/** launcher.about's params. */
export type AboutParams = components['schemas']['AboutParams'];

/**
 * What the launcher is. A client asks this first, to learn whether it speaks to
 * the launcher it found.
 */
export type AboutResult = components['schemas']['AboutResult'];

/**
 * The representation an upload added, as the resource now holds it. Bytes the
 * resource held already add nothing, and the answer is the representation that
 * holds them: its `rel` and `storageUri` are its own, and may not be the
 * upload's.
 */
export type AddRepresentationResponse =
  components['schemas']['AddRepresentationResponse'];

/**
 * What a file added to a resource is for, as Representation's `rel` says it.
 * Never `display`: a resource has one, the file it was created with. Never
 * `anchored-text`: AnchoredTextFields is what an upload states of one.
 */
export type AddedRepresentationRole =
  components['schemas']['AddedRepresentationRole'];

/**
 * Who did something, or asked for it: a Web Annotation / W3C PROV Agent,
 * identified by its DID and nothing else. Discriminated by @type: Person or
 * Software (named member schemas: AgentPerson, AgentSoftware). The two are
 * peers, and are described alike. What an agent used is no part of who it is:
 * an act says that in its `instrument`.
 */
export type Agent = components['schemas']['Agent'];

/**
 * A human participant, the Person branch of Agent: who they are, and nothing
 * else.
 */
export type AgentPerson = components['schemas']['AgentPerson'];

/**
 * A software peer, the Software branch of Agent: an agent, which is an account
 * as a person is. It is who it is, and nothing else: the model it ran, and how
 * that was set, are its act's `instrument`. Its `name` is no part of what the
 * knowledge base writes: what its issuer calls it is its profile, and readers
 * fill it in, as they do a person's.
 */
export type AgentSoftware = components['schemas']['AgentSoftware'];

/**
 * Where a clicked annotation's element is on the viewer's screen: its rectangle
 * in viewport pixels, as a DOM rectangle states it. A viewer's own geometry: it
 * rides a viewer's local frames, and a frame another participant's screen
 * receives carries none.
 */
export type AnchorRect = components['schemas']['AnchorRect'];

/**
 * Text paired with the geometry that indexes it — the minimum needed to turn a
 * range of the text, two offsets counted in Unicode code points, into a
 * selection, or a rectangle into a quote. Whole-resource: a producer iterates
 * page by page, but every consumer wants one map.
 */
export type AnchoredText = components['schemas']['AnchoredText'];

/**
 * There is no coordinate map to serve, and WHY — the distinction a bare null
 * could not carry.
 *
 * One member covers both absences because neither carries a payload; `kind`
 * alone is the fact. Retryability is legible from the name, deliberately: a
 * caller must not need a lookup table to decide whether to come back.
 */
export type AnchoredTextAbsent = components['schemas']['AnchoredTextAbsent'];

/**
 * What a reader gets when it asks for a resource's coordinate map: the map, a
 * decline, or a named absence.
 *
 * Distinct from `ExtractionOutcome` on purpose. That type is what an extractor
 * RETURNS, which can never be 'not yet'. This is the read answer, which can, so
 * widening ExtractionOutcome itself would have put an impossible state into an
 * extraction's own type.
 *
 * Flat, one discriminant: every member carries `kind`, rather than nesting an
 * outcome inside a status envelope and giving the wire two `kind` fields at
 * different depths.
 */
export type AnchoredTextAnswer = components['schemas']['AnchoredTextAnswer'];

/**
 * What an upload states of an anchored text it adds to a resource. It names no
 * place: the Archivist chooses it. The text belongs to the content it was read
 * from, which has at most one, so the one added takes the place of that
 * content's. The resource shows the one of its display's present bytes.
 */
export type AnchoredTextFields = components['schemas']['AnchoredTextFields'];

/**
 * What a `yield` job that yields an anchored text reports, where it read a text
 * or added nothing. Where the resource has no text to read, that is added as a
 * decline, and the job reports JobDeclined.
 */
export type AnchoredTextJobDone = components['schemas']['AnchoredTextJobDone'];

/**
 * The parameters of a `yield` job that yields a resource's anchored text. The
 * resource is the description's own `resourceId`. Whoever holds the job reads
 * the bytes the resource's display has when it begins, and adds the text to the
 * resource as theirs, or a decline that says why they have none.
 */
export type AnchoredTextJobParams =
  components['schemas']['AnchoredTextJobParams'];

/** What a job made that makes a resource's anchored text. */
export type AnchoredTextMade = components['schemas']['AnchoredTextMade'];

/**
 * The multipart upload that adds an anchored text to a resource: the file, and
 * its AnchoredTextFields. It is sent and forwarded as a RepresentationUpload
 * is, and by the same routes.
 */
export type AnchoredTextUpload = components['schemas']['AnchoredTextUpload'];

export type Annotation = components['schemas']['Annotation'];

/** Payload for mark:added domain event */
export type AnnotationAddedPayload =
  components['schemas']['AnnotationAddedPayload'];

/**
 * What an annotation's `body` holds: one body, or a non-empty list of them.
 * There is no empty list: an annotation with nothing to say has no `body`.
 */
export type AnnotationBodies = components['schemas']['AnnotationBodies'];

/**
 * An annotation's body: a TextualBody carries text the annotation states
 * (entity tags, descriptions, comments), a SpecificResource points at what it
 * links to. Tell them apart by `type`, which is required on both and
 * single-valued — a consumer never has to probe for which fields happen to be
 * present.
 */
export type AnnotationBody = components['schemas']['AnnotationBody'];

/** Payload for mark:body-updated domain event */
export type AnnotationBodyUpdatedPayload =
  components['schemas']['AnnotationBodyUpdatedPayload'];

/**
 * An annotation's id: a name, never the annotation's URI. 1 to 128 of the
 * letters `A`–`Z` and `a`–`z`, the digits, `_` and `-`. It is one segment of a
 * URL and one name in a file system, and it is held to that wherever it enters:
 * a gateway refuses a payload that carries anything else. How one is made is no
 * part of the rule.
 */
export type AnnotationId = components['schemas']['AnnotationId'];

/** An annotation elsewhere that refers to a resource. */
export type AnnotationReference = components['schemas']['AnnotationReference'];

/** Payload for mark:removed domain event */
export type AnnotationRemovedPayload =
  components['schemas']['AnnotationRemovedPayload'];

/**
 * What the `selector` of a target, or of a body that links to a passage, holds:
 * one W3C selector, or several of the same segment.
 */
export type AnnotationSelector = components['schemas']['AnnotationSelector'];

/**
 * W3C Web Annotation target object - source is required, selector is optional
 */
export type AnnotationTarget = components['schemas']['AnnotationTarget'];

/** What a job made that annotates a resource. */
export type AnnotationsMade = components['schemas']['AnnotationsMade'];

/**
 * The group and version of the control API. Every request's params state it; a
 * launcher refuses a version it does not speak with
 * control.unsupported-api-version, and names the ones it does.
 */
export type ApiVersion = components['schemas']['ApiVersion'];

/**
 * Everything the Archivist reads at boot: nothing in it is defaulted by the
 * Archivist. The launcher writes it for the Archivist it starts, from the
 * knowledge base's stack documents, and the Archivist reads it from the path
 * its `--config` flag names (its image passes `/etc/xynolog/archivist.json`).
 * Started without `--config`, or with a path that names no file, the Archivist
 * refuses to start and says which. No secret is a value here. What the
 * knowledge base says of itself is not here either: its name, its `site.domain`
 * and its `git.sync` are read from the committed project file of the tree at
 * `root`. The Archivist's other inputs are the environment variables
 * definitions/tables/service_environment/variables.ml lists for it. A document
 * that is not this schema's is refused at boot, by its first fault
 * (definitions/tables/service_environment/boot_refusals.ml's `invalid`).
 */
export type ArchivistConfig = components['schemas']['ArchivistConfig'];

/**
 * The engine for each job and each Librarian actor, behind `browse:engines`: a
 * provider and a model, and no credential. It is the knowledge base's Inference
 * document's `engines` as they stand, with no fallback, so a job or an actor
 * absent here has no engine.
 */
export type ArchivistEngines = components['schemas']['ArchivistEngines'];

/**
 * A page of one stream's events from one sequence number, inclusive, in log
 * order, and the sequence number of the stream's last event: the Archivist's
 * answer to `GET /events/` and a stream's name.
 */
export type ArchivistEventsResponse =
  components['schemas']['ArchivistEventsResponse'];

/** The Archivist's liveness answer: it serves, and the actors it hosts. */
export type ArchivistHealth = components['schemas']['ArchivistHealth'];

/**
 * One stream of the record, by its name, and where it stands: the sequence
 * number of its last event.
 */
export type ArchivistStream = components['schemas']['ArchivistStream'];

/**
 * Every stream of the event log that holds an event, of whatever kind, each by
 * its name with the sequence number of its last event, in no order: the
 * Archivist's answer to `GET /events`.
 */
export type ArchivistStreamsResponse =
  components['schemas']['ArchivistStreamsResponse'];

/**
 * What an assessing job takes: passages of the resource are marked, each with
 * an assessment of it.
 */
export type AssessingJobParams = components['schemas']['AssessingJobParams'];

/** A `job:assigned` to append. */
export type AssignedJobAppend = components['schemas']['AssignedJobAppend'];

/**
 * A persisted event as a history reply carries it: the stored event, and the
 * agent its `userId` identifies. The agent is derived when the reply is made —
 * the DID read into a Person or a Software agent, and its `name` filled in from
 * the knowledge base's profiles — and is stored nowhere. An agent with no
 * profile carries no `name`.
 */
export type AttributedEvent = components['schemas']['AttributedEvent'];

/** auth.login's params. */
export type AuthLoginParams = components['schemas']['AuthLoginParams'];

/**
 * A completed sign-in, kept in the launcher's sign-in store. No token is in it.
 */
export type AuthLoginResult = components['schemas']['AuthLoginResult'];

/** auth.logout's params. */
export type AuthLogoutParams = components['schemas']['AuthLogoutParams'];

/**
 * The launcher's session for a stack, ended. Desktop's own session is not
 * touched.
 */
export type AuthLogoutResult = components['schemas']['AuthLogoutResult'];

/**
 * Emitted to draw attention to a resource: to one of its annotations, or, with
 * no annotation, to the resource as a whole. The resource is always named. A
 * focus on an annotation scrolls a viewer showing that resource to it, and a
 * viewer showing a different resource ignores it — a deliberate ignore rather
 * than a silent no-op. A focus on the resource as a whole brings that resource
 * forward, opened if it is not open, at its top.
 */
export type BeckonFocusEvent = components['schemas']['BeckonFocusEvent'];

/** Emitted when an annotation is hovered over for beckoning */
export type BeckonHoverEvent = components['schemas']['BeckonHoverEvent'];

/** Emitted when a sparkle effect is triggered on an annotation */
export type BeckonSparkleEvent = components['schemas']['BeckonSparkleEvent'];

/**
 * One edit to a linking annotation's body list: add or remove a body item, or
 * replace an existing one.
 */
export type BindBodyOperation = components['schemas']['BindBodyOperation'];

/**
 * Void success reply emitted on the bind:body-updated channel after
 * bind:update-body has been applied, matched to the originating command by
 * correlationId.
 */
export type BindBodyUpdated = components['schemas']['BindBodyUpdated'];

/**
 * Command payload sent on the bind:initiate bus channel to start a bind flow.
 */
export type BindInitiateCommand = components['schemas']['BindInitiateCommand'];

/**
 * Command payload sent on the bind:update-body bus channel to modify annotation
 * bodies.
 */
export type BindUpdateBodyCommand =
  components['schemas']['BindUpdateBodyCommand'];

/**
 * One change to an annotation's bodies: a body added, a body removed, or one
 * body replaced by another.
 */
export type BodyOperation = components['schemas']['BodyOperation'];

export type BodyOperationAdd = components['schemas']['BodyOperationAdd'];

export type BodyOperationRemove = components['schemas']['BodyOperationRemove'];

export type BodyOperationReplace =
  components['schemas']['BodyOperationReplace'];

/**
 * W3C Web Annotation body purpose vocabulary -
 * https://www.w3.org/TR/annotation-vocab/#motivation
 */
export type BodyPurpose = components['schemas']['BodyPurpose'];

/** Request to browse the history of an annotation */
export type BrowseAnnotationHistoryRequest =
  components['schemas']['BrowseAnnotationHistoryRequest'];

/** Result of browsing annotation history */
export type BrowseAnnotationHistoryResult =
  components['schemas']['BrowseAnnotationHistoryResult'];

/** Request to browse a single annotation */
export type BrowseAnnotationRequest =
  components['schemas']['BrowseAnnotationRequest'];

/** Result of browsing a single annotation */
export type BrowseAnnotationResult =
  components['schemas']['BrowseAnnotationResult'];

/**
 * An annotation was clicked — open it: the viewer selects its entry in the
 * annotations panel and relays a focus signal to scroll to it. The annotation
 * id is the whole address; it identifies exactly one annotation on exactly one
 * resource, so no resource field is carried and none is needed to scope the
 * event. Motivation is NOT on the wire either: the viewer derives it from the
 * annotation the id names, so the wire states the fact once. A viewer that has
 * not loaded that annotation finds nothing and does nothing. Emitted locally by
 * every clickable annotation surface, and over the wire by a driver opening an
 * annotation on another participant's screen.
 */
export type BrowseClickEvent = components['schemas']['BrowseClickEvent'];

/**
 * Request for a page of the knowledge base's conversations, the one with the
 * latest turn first.
 */
export type BrowseConversationsRequest =
  components['schemas']['BrowseConversationsRequest'];

/** Result of browsing conversations */
export type BrowseConversationsResult =
  components['schemas']['BrowseConversationsResult'];

/**
 * The payload of `browse:directory-failed`: a CommandError that names the
 * directory that could not be read.
 */
export type BrowseDirectoryFailed =
  components['schemas']['BrowseDirectoryFailed'];

/** Request to browse a directory listing */
export type BrowseDirectoryRequest =
  components['schemas']['BrowseDirectoryRequest'];

/** Result of browsing a directory listing */
export type BrowseDirectoryResult =
  components['schemas']['BrowseDirectoryResult'];

/**
 * A listing of a directory of the working tree, as the Archivist answers
 * `browse:directory-requested` with it (contract/ARCHIVIST.md).
 */
export type BrowseDirectoryResultResponse =
  components['schemas']['BrowseDirectoryResultResponse'];

/**
 * Request for the knowledge base's engines: those its Inference document names
 */
export type BrowseEnginesRequest =
  components['schemas']['BrowseEnginesRequest'];

/** The knowledge base's engines: those its Inference document names. */
export type BrowseEnginesResult = components['schemas']['BrowseEnginesResult'];

/** Emitted when an entity type is clicked in the browse panel */
export type BrowseEntityTypeClickedEvent =
  components['schemas']['BrowseEntityTypeClickedEvent'];

/** Request to browse available entity types */
export type BrowseEntityTypesRequest =
  components['schemas']['BrowseEntityTypesRequest'];

/** Result of browsing entity types */
export type BrowseEntityTypesResult =
  components['schemas']['BrowseEntityTypesResult'];

/** Request to browse events for a resource */
export type BrowseEventsRequest = components['schemas']['BrowseEventsRequest'];

/** Result of browsing events for a resource */
export type BrowseEventsResult = components['schemas']['BrowseEventsResult'];

/** Emitted when navigation to an external URL is requested */
export type BrowseExternalNavigateEvent =
  components['schemas']['BrowseExternalNavigateEvent'];

/** Request for the knowledge base's description of itself */
export type BrowseKbRequest = components['schemas']['BrowseKbRequest'];

/** Result of browse:kb-requested */
export type BrowseKbResult = components['schemas']['BrowseKbResult'];

/** Emitted when a link is clicked in the browse panel */
export type BrowseLinkClickedEvent =
  components['schemas']['BrowseLinkClickedEvent'];

/** Emitted when a browse panel is opened */
export type BrowsePanelOpenEvent =
  components['schemas']['BrowsePanelOpenEvent'];

/** Emitted when a browse panel is toggled */
export type BrowsePanelToggleEvent =
  components['schemas']['BrowsePanelToggleEvent'];

/**
 * Asks who some principals are, or who everybody is that the knowledge base
 * knows by name.
 */
export type BrowseProfilesRequest =
  components['schemas']['BrowseProfilesRequest'];

/**
 * The principals asked after, or everybody, each with the name the knowledge
 * base knows them by. One it knows no name of is absent.
 */
export type BrowseProfilesResult =
  components['schemas']['BrowseProfilesResult'];

/** Emitted when a resource is closed in the browse panel */
export type BrowseResourceCloseEvent =
  components['schemas']['BrowseResourceCloseEvent'];

/**
 * Domain intent to open a resource in the viewer: emitted locally by in-app
 * link handlers and remotely by another participant or a script; the viewer
 * translates it to host routing (nav:push), which never crosses the wire.
 * Deliberately not named 'navigate' — that word and the nav:* prefix belong to
 * the host-local framework layer.
 */
export type BrowseResourceOpenEvent =
  components['schemas']['BrowseResourceOpenEvent'];

/** Emitted when resources are reordered in the browse panel */
export type BrowseResourceReorderEvent =
  components['schemas']['BrowseResourceReorderEvent'];

/** Request to browse a single resource */
export type BrowseResourceRequest =
  components['schemas']['BrowseResourceRequest'];

/**
 * A resource's descriptor, and the sequence number of the last of its events
 * the descriptor reflects. Its annotations are not here: their number follows
 * the document's, so they are read over HTTP (`GET
 * /resources/{id}/annotations`).
 */
export type BrowseResourceResult =
  components['schemas']['BrowseResourceResult'];

/**
 * REPORT that a resource has loaded in a viewer — emitted on arrival by ANY
 * means: a followed cue, an in-app link, the back button, a typed URL.
 * Deliberately distinct from the imperative browse:resource-open: drive and
 * report never share a channel, or the driver hears its own commands and one
 * viewer's arrival steers another's page.
 */
export type BrowseResourceViewedEvent =
  components['schemas']['BrowseResourceViewedEvent'];

/** Request to browse resources with optional filtering and pagination */
export type BrowseResourcesRequest =
  components['schemas']['BrowseResourcesRequest'];

/** Result of browsing resources */
export type BrowseResourcesResult =
  components['schemas']['BrowseResourcesResult'];

/** Emitted when the browse panel requests a router navigation */
export type BrowseRouterPushEvent =
  components['schemas']['BrowseRouterPushEvent'];

/** Request to browse registered tag schemas */
export type BrowseTagSchemasRequest =
  components['schemas']['BrowseTagSchemasRequest'];

/** Result of browsing tag schemas */
export type BrowseTagSchemasResult =
  components['schemas']['BrowseTagSchemasResult'];

/**
 * Result of publishing one event. `subscribers` is the number of observers
 * attached to the target subject at dispatch — the GLOBAL subject for an
 * unscoped emit, the scoped one when `scope` is set. Zero means the signal
 * reached nobody: /bus/subscribe enforces no channel allowlist and the emit
 * handler publishes unconditionally, so a client can emit a channel no
 * participant subscribes to and otherwise receive a clean 202 with no way to
 * tell. Deliberately NOT named `delivered`: this is the count at dispatch, and
 * a subscriber may still drop the frame downstream, so the field is named after
 * what the server can actually observe.
 */
export type BusEmitAccepted = components['schemas']['BusEmitAccepted'];

/**
 * One event for the bus. `channel` names a channel of the bus registry
 * (definitions/tables/bus/registry.ml) and `payload` must match the schema the
 * registry's `validate` names for it. `scope` publishes a resource-bound
 * broadcast to that resource's subscribers only; everything else is unscoped.
 * `clientId` and `correlationId` are routing facts beside the payload, never
 * inside it.
 */
export type BusEmitRequest = components['schemas']['BusEmitRequest'];

/**
 * A bus frame on the stream: `event: bus-event`, an `id:` line, and one `data:`
 * line holding the JSON-serialised BusFrame. This schema describes the message
 * with `data` already parsed.
 */
export type BusEventMessage = components['schemas']['BusEventMessage'];

/**
 * One frame of the bus stream, as the `data` line of a `bus-event` message
 * carries it (JSON-serialised on one line). `payload` is the channel's payload
 * as its registry entry declares it. A frame on a scoped subscription carries
 * the scope it was published on; a correlated reply carries the `correlationId`
 * of the request it answers.
 */
export type BusFrame = components['schemas']['BusFrame'];

/**
 * The heartbeat: `event: ping` with an empty `data:` line. The first is written
 * once the stream has caught up (after any replay), then one every
 * `x-xynolog-limits.heartbeatSeconds`. It carries no id, so it never disturbs a
 * client's last-seen ids.
 */
export type BusPingMessage = components['schemas']['BusPingMessage'];

/**
 * The payload of `bus:resume-gap`: the client cannot trust that it has every
 * persisted event of a scope and must refetch what it caches for it. Either the
 * scope's `lastEventId` could not be honoured, or its entry carried none, and
 * events may have been recorded after the client last asked and before the
 * stream carried the scope. Written by the gateway, never by a participant.
 */
export type BusResumeGap = components['schemas']['BusResumeGap'];

/**
 * Every message the bus stream carries. A client ignores an `event` it does not
 * know; the gateway writes no other.
 */
export type BusStreamMessage = components['schemas']['BusStreamMessage'];

/**
 * Subscription matrix for the bus stream. `global` channels are delivered
 * unscoped; each `scoped` entry subscribes the connection to one resource
 * scope's channels, optionally resuming from that scope's last-seen persisted
 * event id. At least one global channel or one scoped entry is required, and no
 * scope may appear in two entries.
 */
export type BusSubscribeRequest = components['schemas']['BusSubscribeRequest'];

/**
 * The id of a tool call, which is its own within its run. 1 to 128 of the
 * letters `A`–`Z` and `a`–`z`, the digits, `_` and `-`. Whoever records the
 * call chooses it. A model's own id for a call may be one, where it is of this
 * form.
 */
export type CallId = components['schemas']['CallId'];

/** A `job:cancel-accepted` to append. */
export type CancelAcceptedJobAppend =
  components['schemas']['CancelAcceptedJobAppend'];

/**
 * The client gives up on one of its requests. The launcher answers that request
 * with control.cancelled, unless it has answered it already; a cancellation of
 * a request it does not know is ignored.
 */
export type Cancelled = components['schemas']['Cancelled'];

/** A `job:cancelled` to append. */
export type CancelledJobAppend = components['schemas']['CancelledJobAppend'];

/**
 * definitions/tables/client/connection_states.ml: where a client's stream can
 * be, and where it can move from each.
 */
export type ClientConnectionStates =
  components['schemas']['ClientConnectionStates'];

/**
 * definitions/tables/client/option_defaults.ml: what a public option of a
 * Xynolog client is when its caller leaves it out, where the client, not the
 * service, decides.
 */
export type ClientOptionDefaults =
  components['schemas']['ClientOptionDefaults'];

/**
 * definitions/tables/client/refresh.ml: what a Xynolog client asks again for,
 * and when.
 */
export type ClientRefresh = components['schemas']['ClientRefresh'];

/**
 * The form a service account that holds a client secret posts to its issuer's
 * token endpoint for a client-credentials grant: its client id and secret in
 * the body (RFC 6749 §2.3.1). An account that holds a key proves itself by the
 * client assertion of definitions/tables/session/client_assertion_cases.ml
 * instead.
 */
export type ClientSecretForm = components['schemas']['ClientSecretForm'];

/** definitions/tables/client/testing.ml: the testing kit every SDK ships. */
export type ClientTesting = components['schemas']['ClientTesting'];

export type CloneResourceWithTokenResponse =
  components['schemas']['CloneResourceWithTokenResponse'];

/** A codespace root: a codespace stack recorded on this machine. */
export type CodespaceRoot = components['schemas']['CodespaceRoot'];

/**
 * Error response for failed bus commands. Replaces native Error objects on the
 * EventBus so payloads are serializable and OpenAPI-typed.
 */
export type CommandError = components['schemas']['CommandError'];

/**
 * What a commenting job takes: passages of the resource are marked, each with a
 * comment on it.
 */
export type CommentingJobParams = components['schemas']['CommentingJobParams'];

/** A `job:completed` to append. */
export type CompletedJobAppend = components['schemas']['CompletedJobAppend'];

/** Its holder says that a job is done. */
export type CompletedJobSettleCommand =
  components['schemas']['CompletedJobSettleCommand'];

/**
 * A request on the bus a live case expects the client to make, on this channel;
 * `as` names its correlation id, for the backend to answer.
 */
export type ConformanceBusFetch = components['schemas']['ConformanceBusFetch'];

/**
 * One case of the conformance corpus: a scenario every SDK's driver is put
 * through, a JSON file of conformance/sdk/wire, conformance/sdk/live or
 * conformance/worker/cases named by the case. What the client is asked to do,
 * what the backend does around it, and the transcript a conforming client
 * produces. conformance/sdk/README.md explains each step; the compiler holds
 * every case of the corpus to this schema.
 */
export type ConformanceCase = components['schemas']['ConformanceCase'];

/**
 * A line a conformance driver writes on its standard output, one JSON object
 * each (conformance/sdk/README.md, "The driver protocol";
 * conformance/worker/README.md, "The worker driver"): that it is ready, an
 * operation's outcome, or what its client observed as it happened. The suite
 * refuses any other line.
 */
export type ConformanceDriverLine =
  components['schemas']['ConformanceDriverLine'];

/**
 * A failure as an SDK reports it to the suite (conformance/sdk/README.md, "The
 * driver protocol"): its code, the status when a server stated one, and a job
 * failure's class when it has one; and the SDK's own words for it.
 */
export type ConformanceFailure = components['schemas']['ConformanceFailure'];

/**
 * A job a worker driver's worker holds, as its claimed line reports it
 * (conformance/worker/README.md, "The worker driver"): every member of its
 * HeldJobRecord, as the worker read the record, and the held job's
 * `description`.
 */
export type ConformanceHeldJob = components['schemas']['ConformanceHeldJob'];

/**
 * A read over HTTP a live case expects the client to make: an operation of the
 * gateway's API by its method and path, with the values its path and its query
 * carry. The stand-in Archivist answers it from what the case seeded.
 */
export type ConformanceHttpFetch =
  components['schemas']['ConformanceHttpFetch'];

/**
 * The implementations manifest: the file a run of the conformance harness is
 * given with --implementations, naming what the run holds to Protocol. Every
 * service is run by the xynolog launcher, from the image the knowledge base's
 * stack documents name (contract/LAUNCHER-CONTROL.md, service.run): an
 * implementation is a knowledge base whose documents name its images, and
 * another implementation is another manifest. Each SDK's drivers are programs
 * the harness starts itself, since none is a service. There is no default
 * manifest. The compiler reads this schema in the table dialect and derives its
 * model (Tables.Conformance_implementations), for the harness to decode a
 * manifest by.
 */
export type ConformanceImplementations =
  components['schemas']['ConformanceImplementations'];

/**
 * One step of a case of the conformance corpus
 * (definitions/schemas/conformance/conformance_case.ml): each is told apart by
 * the member only it requires. conformance/sdk/README.md, "A case", says what
 * each does.
 */
export type ConformanceStep = components['schemas']['ConformanceStep'];

/**
 * Where a client's stream is: one of the states of
 * definitions/tables/client/connection_states.ml, which says what each means
 * and where it moves.
 */
export type ConnectionState = components['schemas']['ConnectionState'];

export type ContextualSummaryResponse =
  components['schemas']['ContextualSummaryResponse'];

/**
 * definitions/tables/control/cli.ml: every option of the launcher commands the
 * control API covers, and what it is in the API.
 */
export type ControlCli = components['schemas']['ControlCli'];

/**
 * definitions/tables/control/rpc_codes.ml: the JSON-RPC error codes the control
 * API answers with.
 */
export type ControlRpcCodes = components['schemas']['ControlRpcCodes'];

/**
 * Which side of the control API sends a message: the client, whose
 * notifications arrive on the launcher's stdin, or the launcher, whose
 * notifications leave on its stdout (LAUNCHER-CONTROL.md F1).
 */
export type ControlSender = components['schemas']['ControlSender'];

/**
 * A conversation, as its log adds it up: its turns, and the runs of a model
 * over it with how each stands. The words of its messages are their resources',
 * and what a run called is in ConversationRunDetail.
 */
export type Conversation = components['schemas']['Conversation'];

/**
 * Bus command to record the tool calls a model made at once. It is sent before
 * any of them is run, and a call whose recording is refused is not made.
 */
export type ConversationCallToolsCommand =
  components['schemas']['ConversationCallToolsCommand'];

/**
 * Bus command to record that a run ended without an answer. An application that
 * starts again sends one for each run it left open.
 */
export type ConversationEndRunCommand =
  components['schemas']['ConversationEndRunCommand'];

/**
 * A conversation's id: a name, never a path. 1 to 128 of the letters `a`–`z`,
 * the digits, `_` and `-`. It names the folder the conversation is kept in, and
 * has no capital, since a file system may ignore case: two ids that differed in
 * nothing else would name one folder. Nor is it `aux`, `con`, `nul`, `prn`,
 * `com1` to `com9` or `lpt0` to `lpt9`: a knowledge base with a folder of such
 * a name cannot be checked out on Windows. A longer id may begin with one.
 * Whoever begins a conversation chooses its id, and another conversation of the
 * knowledge base has another.
 */
export type ConversationId = components['schemas']['ConversationId'];

/**
 * Payload for mark:conversation-named domain event: a conversation was given a
 * name, in place of any it had.
 */
export type ConversationNamedPayload =
  components['schemas']['ConversationNamedPayload'];

/**
 * A conversation that refers to a resource: the resource is the message of one
 * of its turns, or a text a model was given in it. It is one entry, however
 * many of its turns and runs refer to the resource.
 */
export type ConversationReference =
  components['schemas']['ConversationReference'];

/**
 * Bus command to record what became of one tool call, and what the model is
 * told of it.
 */
export type ConversationReturnToolCommand =
  components['schemas']['ConversationReturnToolCommand'];

/**
 * A run of a model over a conversation, as the conversation's log recorded it:
 * what it was given, and how it stands. Its calls are in ConversationRunDetail.
 */
export type ConversationRun = components['schemas']['ConversationRun'];

/** A run of a model over a conversation, with each tool it called. */
export type ConversationRunDetail =
  components['schemas']['ConversationRunDetail'];

/**
 * How a run stands: `answered`, once a turn has its answer; `failed` or
 * `stopped`, as it was ended; and `open` until then. An open run is under way,
 * or was cut off, and nothing in the record tells the two apart.
 */
export type ConversationRunState =
  components['schemas']['ConversationRunState'];

/**
 * Bus command to record that a model is being given a conversation to answer.
 * It is sent before the model is asked.
 */
export type ConversationStartRunCommand =
  components['schemas']['ConversationStartRunCommand'];

/** A conversation, as a list of them shows it. */
export type ConversationSummary = components['schemas']['ConversationSummary'];

/** A turn of a conversation, as its log recorded it. */
export type ConversationTurn = components['schemas']['ConversationTurn'];

export type CreateAnnotationRequest =
  components['schemas']['CreateAnnotationRequest'];

/**
 * The id of the resource an upload created. The Archivist answers it (200) once
 * it has stored the bytes and recorded the resource, and the gateway forwards
 * it (202), so the id is the one the record minted and its creation event is
 * persisted. What remains asynchronous is downstream projection: graph, views
 * and vectors settle afterwards.
 */
export type CreateResourceResponse =
  components['schemas']['CreateResourceResponse'];

/**
 * One kind of file the Archivist makes of the record and can make again, as
 * definitions/tables/archivist/derived.ml lists them. Each is JSON indented by
 * two spaces.
 */
export type DerivedFile = components['schemas']['DerivedFile'];

/**
 * A media type whose text is derived: not its bytes decoded, but read from them
 * and added to the resource as an anchored text. Each type whose `textSource`
 * in definitions/tables/media_types/registry.ml is `derived`, and no other.
 */
export type DerivedTextMediaType =
  components['schemas']['DerivedTextMediaType'];

export type DirEntry = components['schemas']['DirEntry'];

/**
 * One entry in a directory listing: a file, which may carry the resource it was
 * ingested as, or a subdirectory. Tell them apart by `type`, which is required
 * on both and single-valued.
 */
export type DirectoryEntry = components['schemas']['DirectoryEntry'];

/**
 * One knowledge base the Xynolog launcher manages on this machine: the address
 * it is reached at, and which it is. Endpoints and identity only — never
 * credentials; login remains the consumer's per-KB business.
 */
export type DiscoveredKB = components['schemas']['DiscoveredKB'];

/**
 * Everything the dispatcher reads at boot: nothing in it is defaulted by the
 * dispatcher. The launcher writes it for the dispatcher it starts, from the
 * knowledge base's stack documents, and the dispatcher reads it from the path
 * its `--config` flag names (its image passes `/etc/xynolog/dispatcher.json`).
 * Started without `--config`, or with a path that names no file, the dispatcher
 * refuses to start and says which. Secrets are never values here: a field that
 * needs one names the environment variable holding it. The dispatcher's other
 * inputs are the environment variables
 * definitions/tables/service_environment/variables.ml lists for it, and the
 * ones this document names. A document that is not this schema's is refused at
 * boot, by its first fault
 * (definitions/tables/service_environment/boot_refusals.ml's `invalid`).
 */
export type DispatcherConfig = components['schemas']['DispatcherConfig'];

/**
 * The dispatcher's liveness answer. It answers only once its queue has
 * connected and its bus pumps are attached, so a 200 means it can take work.
 */
export type DispatcherHealth = components['schemas']['DispatcherHealth'];

/**
 * The embedding provider a service asks for vectors, and what that kind of
 * provider needs to be asked: one of the providers `xynolog-vectors` has, told
 * apart by `type`. Two services that share an index name the same provider and
 * the same model: a vector is compared only with vectors of the model that made
 * it. A secret is never a value here: a provider's key is named by the
 * environment variable that holds it.
 */
export type EmbeddingConfig = components['schemas']['EmbeddingConfig'];

/**
 * An engine: an inference provider and a model, which software does a job or an
 * actor's step with. An engine is not a principal: the principal that used one
 * names it on each write it produced with it (`instrument`). A person who does
 * a job uses none.
 */
export type Engine = components['schemas']['Engine'];

/**
 * One of the knowledge base's engines: a provider and a model its Inference
 * document names. An engine is not a principal: whoever takes a job does it,
 * under their own account, and names on each write the engine they used, if
 * any. Who takes which jobs, and with what engine, the dispatcher says
 * (`job:workers-requested`).
 */
export type EngineEntry = components['schemas']['EngineEntry'];

/** The discovered limits of one engine. */
export type EngineLimits = components['schemas']['EngineLimits'];

/**
 * Wire format for persisted events delivered over the bus SSE stream (GET
 * /bus/subscribe). Extends StoredEventResponse with optional enrichment fields
 * the EventStore populates from the materialized view at publish time
 * (persistence → view → enrich → notification). Subscribers read the enrichment
 * fields directly to update local caches without an additional fetch.
 */
export type EnrichedResourceEvent =
  components['schemas']['EnrichedResourceEvent'];

/**
 * Payload for mark:entity-tag-added and mark:entity-tag-removed domain events
 */
export type EntityTagChangedPayload =
  components['schemas']['EntityTagChangedPayload'];

/**
 * Payload for frame:entity-type-added domain event, in the vocabulary's stream:
 * no resourceId, and its fan-out is global to the KB.
 */
export type EntityTypeAddedPayload =
  components['schemas']['EntityTypeAddedPayload'];

/**
 * The knowledge base's entity-type vocabulary: `entityTypes` of
 * definitions/tables/archivist/derived.ml, the sum of the
 * `frame:entity-type-added` events. Written as JSON indented by two spaces.
 */
export type EntityTypesProjection =
  components['schemas']['EntityTypesProjection'];

/**
 * The data of a control error: the launcher's code for the failure, one of
 * definitions/tables/errors/codes.ml's control group, and what a client can act
 * on. A request's failure is never only a message.
 */
export type ErrorData = components['schemas']['ErrorData'];

/**
 * The body of every error the gateway answers, whatever the status and whatever
 * the route — including a path it does not serve.
 */
export type ErrorResponse = components['schemas']['ErrorResponse'];

/**
 * definitions/tables/errors/codes.ml: the error codes a Xynolog client reports,
 * in one vocabulary for each kind of failure.
 */
export type ErrorsCodes = components['schemas']['ErrorsCodes'];

/**
 * Metadata added at persistence time. Part of every StoredEvent. Integrity is
 * provided by git at the commit level (when gitSync is enabled), not by
 * in-event metadata fields.
 */
export type EventMetadata = components['schemas']['EventMetadata'];

/**
 * A successful extraction: the anchored text plus its provenance. The
 * 'extracted' member of ExtractionOutcome.
 */
export type ExtractedText = components['schemas']['ExtractedText'];

/**
 * A named decline: extraction ran and yielded nothing, by class. A first-class,
 * cacheable outcome — 'we ran and there was nothing' costs a full recognition
 * pass to discover.
 */
export type ExtractionDeclined = components['schemas']['ExtractionDeclined'];

/** Why extraction yielded nothing, by class. */
export type ExtractionDeclinedReason =
  components['schemas']['ExtractionDeclinedReason'];

/**
 * How a text was read: a PDF's text layer (`pdf-text-layer`), a grid written as
 * rows (`table`), a filled form's values (`form`), pixels by OCR (`ocr`), or by
 * somebody who wrote it out or corrected it, a person or a model
 * (`transcribed`).
 */
export type ExtractionMethod = components['schemas']['ExtractionMethod'];

/**
 * The full outcome of text extraction for one representation. Discriminated on
 * `kind`: 'extracted' — the anchored text with its provenance; 'declined' — a
 * named decline. ocrConfidence is extraction quality for operators,
 * deliberately not anchor confidence.
 */
export type ExtractionOutcome = components['schemas']['ExtractionOutcome'];

/** A `job:failed` to append. */
export type FailedJobAppend = components['schemas']['FailedJobAppend'];

/**
 * Its holder says that they could not do a job. The dispatcher decides whether
 * it is tried again.
 */
export type FailedJobSettleCommand =
  components['schemas']['FailedJobSettleCommand'];

/**
 * The class of a job's failure, stated by its holder, where the failure is
 * still typed: at the gateway it is already text, and classing a failure by its
 * text is what this exists to avoid. Each value is a claim. 'transient':
 * nothing about the request was judged (the worker's own bound ran out, the
 * provider said not now), so another attempt may succeed. 'deterministic': the
 * same request cannot succeed on a second attempt. 'withheld': the model's
 * provider had the request and withheld its answer, by a refusal or a content
 * filter, and the same request is withheld again; nothing broke. A
 * 'deterministic' or a 'withheld' failure is not retried, whatever retry budget
 * is left. ABSENT means the failure was not classified, which is not the claim
 * 'transient' makes; it is retried as a transient one is. Only a failure known
 * to be deterministic or withheld is called so: calling a transient failure
 * either one halves reliability, where the reverse costs one wasted attempt.
 */
export type FailureClass = components['schemas']['FailureClass'];

/** One fault in a request's params, named where it is. */
export type FieldFault = components['schemas']['FieldFault'];

export type FileEntry = components['schemas']['FileEntry'];

/**
 * How far a follower of the record has followed it, as every follower says it
 * at its health port (WEAVER.md § Health, SMELTER.md § Health).
 */
export type FollowerFollowing = components['schemas']['FollowerFollowing'];

/**
 * W3C Web Annotation FragmentSelector: a part of a PDF, named by RFC 3778's
 * parameters `page` and `viewrect`, or of audio or video, named by a Media
 * Fragments fragment. A `viewrect` here is measured from the page's bottom left
 * corner, and not from the top left as in the RFC (contract/W3C-SELECTORS.md).
 * The resource's media type says which of the two its value is read as, whether
 * or not `conformsTo` does.
 */
export type FragmentSelector = components['schemas']['FragmentSelector'];

/**
 * Bus command to add a new entity type to the KB's vocabulary. Carried on the
 * `frame:add-entity-type` channel — Frame is the schema-layer flow that owns
 * vocabulary writes.
 */
export type FrameAddEntityTypeCommand =
  components['schemas']['FrameAddEntityTypeCommand'];

/**
 * Success reply to a command that adds to the KB's vocabulary, matched to the
 * originating command by correlationId.
 */
export type FrameAddOk = components['schemas']['FrameAddOk'];

/** What the command did to the KB's vocabulary. */
export type FrameAddOkResponse = components['schemas']['FrameAddOkResponse'];

/**
 * Bus command to register a tag schema with the KB's runtime registry. Carried
 * on the `frame:add-tag-schema` channel — Frame is the schema-layer flow that
 * owns vocabulary writes. Most-recent registration of a given `schema.id` wins;
 * the projection reflects the latest content. Identical re-registrations are
 * silent; differing content overwrites and logs a warning.
 */
export type FrameAddTagSchemaCommand =
  components['schemas']['FrameAddTagSchemaCommand'];

/**
 * Everything the gateway reads at boot: nothing in it is defaulted by the
 * gateway. The launcher writes it for the gateway it starts — from the
 * knowledge base's committed identity and its stack documents — and a gateway
 * started any other way is given the same document at the path its `--config`
 * flag names (the image passes `/etc/xynolog/gateway.json`). Started without
 * `--config`, or with a path that names no file, the gateway refuses to start
 * and says which. Secrets are never values here: a field that needs one names
 * the environment variable holding it. The gateway's other inputs are the
 * environment variables definitions/tables/service_environment/variables.ml
 * lists for it, and the ones this document names. A document that is not this
 * schema's is refused at boot, by its first fault
 * (definitions/tables/service_environment/boot_refusals.ml's `invalid`).
 */
export type GatewayConfig = components['schemas']['GatewayConfig'];

/**
 * Completion payload emitted on the gather:annotation-complete bus channel when
 * annotation context gathering finishes.
 */
export type GatherAnnotationComplete =
  components['schemas']['GatherAnnotationComplete'];

/**
 * Optional configuration for an annotation-focus gather, which windows text
 * around a mark. Distinct from the resource-focus options (depth / maxResources
 * / includeContent / includeSummary), which traverse the resource graph.
 */
export type GatherAnnotationOptions =
  components['schemas']['GatherAnnotationOptions'];

/**
 * Request payload sent on the gather:requested bus channel to gather context
 * for an annotation.
 */
export type GatherAnnotationRequest =
  components['schemas']['GatherAnnotationRequest'];

/**
 * The payload of `gather:failed`: a CommandError that names the annotation
 * whose context could not be gathered.
 */
export type GatherFailed = components['schemas']['GatherFailed'];

/**
 * Request for a page of the annotations elsewhere, and the conversations, that
 * refer to a resource. The Librarian answers from the graph.
 */
export type GatherReferencedByRequest =
  components['schemas']['GatherReferencedByRequest'];

/** A page of the annotations elsewhere that refer to a resource */
export type GatherReferencedByResult =
  components['schemas']['GatherReferencedByResult'];

/**
 * Completion payload emitted on the gather:resource-complete bus channel when
 * resource context gathering finishes.
 */
export type GatherResourceComplete =
  components['schemas']['GatherResourceComplete'];

/**
 * The payload of `gather:resource-failed`: a CommandError that names the
 * resource whose context could not be gathered.
 */
export type GatherResourceFailed =
  components['schemas']['GatherResourceFailed'];

/**
 * Request payload sent on the gather:resource-requested bus channel to gather
 * context for a resource.
 */
export type GatherResourceRequest =
  components['schemas']['GatherResourceRequest'];

/** Gathering configuration */
export type GatherResourceRequestOptions =
  components['schemas']['GatherResourceRequestOptions'];

/** Request to generate an AI summary of an annotation */
export type GatherSummaryRequest =
  components['schemas']['GatherSummaryRequest'];

/**
 * Context gathered for a gather.* call — consumed by yield.* (generation) and
 * the matcher. A shared base (graph, semanticContext, metadata,
 * inferredRelationshipSummary) plus a discriminated `focus` that names the
 * anchor: an annotation or a whole resource.
 */
export type GatheredContext = components['schemas']['GatheredContext'];

/**
 * The parameters of a `yield` job that yields a resource: what it is asked to
 * make (GenerationJobRequest) and the gathered context it is made from. The
 * job's resource is derived from `context.focus` by the dispatcher (resource
 * focus → focus.resource; annotation focus → focus.sourceResource, with the
 * worker binding to focus.annotation), and the dispatcher refuses a parameter
 * this schema does not name.
 */
export type GenerationJobParams = components['schemas']['GenerationJobParams'];

/**
 * What a `yield` job that yields a resource is asked to make: every parameter
 * of GenerationJobParams but its `context`, the input the resource is made
 * from. It is what everybody is told of the job.
 */
export type GenerationJobRequest =
  components['schemas']['GenerationJobRequest'];

export type GetAnnotationHistoryResponse =
  components['schemas']['GetAnnotationHistoryResponse'];

export type GetAnnotationResponse =
  components['schemas']['GetAnnotationResponse'];

export type GetAnnotationsResponse =
  components['schemas']['GetAnnotationsResponse'];

export type GetEntityTypesResponse =
  components['schemas']['GetEntityTypesResponse'];

export type GetEventsResponse = components['schemas']['GetEventsResponse'];

/**
 * One page of the annotations elsewhere, and the conversations, that refer to a
 * resource.
 */
export type GetReferencedByResponse =
  components['schemas']['GetReferencedByResponse'];

export type GetResourceByTokenResponse =
  components['schemas']['GetResourceByTokenResponse'];

/**
 * A resource's description, in JSON-LD: its descriptor, which lists its
 * representations, and all its annotations.
 */
export type GetResourceResponse = components['schemas']['GetResourceResponse'];

export type GetTagSchemasResponse =
  components['schemas']['GetTagSchemasResponse'];

/**
 * Which text a model is given beside a conversation: its `instructions`, or its
 * `tool-definitions`. Each is what the text's resource was made as.
 */
export type GivenTextKind = components['schemas']['GivenTextKind'];

/**
 * The multipart upload of a text a model is given beside a conversation: its
 * instructions, or the definitions of its tools. A client sends it to the
 * gateway's `POST /given-texts`, which forwards it untouched to the Archivist's
 * route of the same path. The same text is one resource, whoever sends it and
 * for whichever conversation, so an upload says nothing else of it.
 */
export type GivenTextUpload = components['schemas']['GivenTextUpload'];

/**
 * An annotation's graph presence. The node IS the annotation as the graph holds
 * it, so the W3C object is required: its target's selectors are there, which is
 * what lets a client place context annotations without a second fetch, and a
 * link in its body is without the passage it names, which
 * `browse:annotation-requested` gives. Citations ride here too: an inbound
 * reference is its linking annotation, anchored by an `annotation-of` edge to
 * the resource it lives on and a `cites` edge to the focal resource.
 */
export type GraphAnnotationNode = components['schemas']['GraphAnnotationNode'];

/**
 * A resource an annotation on which cites a knowledge graph's main resource.
 */
export type GraphCiter = components['schemas']['GraphCiter'];

/**
 * The graph database a service writes or reads, and what that kind of database
 * needs to be reached: one of the kinds `xynolog-graph` has a store for, told
 * apart by `type`. A secret is never a value here: a database's password is
 * named by the environment variable that holds it.
 */
export type GraphConfig = components['schemas']['GraphConfig'];

/**
 * An edge out of a knowledge graph's main resource that is no citation, and the
 * node at its other end.
 */
export type GraphConnection = components['schemas']['GraphConnection'];

/** A resource's presence in the gathered knowledge graph. */
export type GraphResourceNode = components['schemas']['GraphResourceNode'];

/**
 * Liveness: the process is up and serving. It asks nothing of the Archivist or
 * the broker — a gateway that cannot reach them refuses to start, so one that
 * answers here got past both at boot.
 */
export type HealthResponse = components['schemas']['HealthResponse'];

/**
 * What a highlighting job takes: passages of the resource worth a reader's
 * attention are marked, with no text of the job's own.
 */
export type HighlightingJobParams =
  components['schemas']['HighlightingJobParams'];

/** Where somebody else's daemon listens. */
export type HostPort = components['schemas']['HostPort'];

/**
 * A knowledge base reached through its gateway, over HTTP. The gateway's origin
 * is the protocol, the host in lowercase and the port; a host that is not a
 * host's name is refused before it is put into a URL
 * (definitions/tables/session/gateway_url_cases.ml).
 */
export type HttpEndpoint = components['schemas']['HttpEndpoint'];

/**
 * definitions/tables/identifiers/kinds.ml: the kinds of id the protocol names,
 * the properties that carry each, and the properties named like an id that
 * carry something else.
 */
export type IdentifiersKinds = components['schemas']['IdentifiersKinds'];

/**
 * An account in a knowledge base's launcher-managed identity realm. Passwords
 * and tokens are never included.
 */
export type IdentityUser = components['schemas']['IdentityUser'];

/**
 * Create one account in the launcher-managed Keycloak realm for a specific
 * local knowledge base.
 */
export type IdentityUseraddParams =
  components['schemas']['IdentityUseraddParams'];

/**
 * The created account's sign-in identity. A generated password is present only
 * in this one answer and is not stored by the launcher.
 */
export type IdentityUseraddResult =
  components['schemas']['IdentityUseraddResult'];

/**
 * List accounts in one local knowledge base's launcher-managed Keycloak realm.
 */
export type IdentityUsersListParams =
  components['schemas']['IdentityUsersListParams'];

/**
 * Accounts in the selected knowledge base's launcher-managed identity realm.
 */
export type IdentityUsersListResult =
  components['schemas']['IdentityUsersListResult'];

/**
 * The account of a worker somebody else runs, in a knowledge base's
 * launcher-managed identity realm. Its key is never included.
 */
export type IdentityWorker = components['schemas']['IdentityWorker'];

/**
 * Let a worker somebody else runs in to one local knowledge base's
 * launcher-managed Keycloak realm, by the public half of its key.
 */
export type IdentityWorkersGrantParams =
  components['schemas']['IdentityWorkersGrantParams'];

/**
 * The account the worker was let in by, and what whoever runs it needs to have
 * it serve this knowledge base: xynolog worker kb add takes the last three.
 * None of it is secret.
 */
export type IdentityWorkersGrantResult =
  components['schemas']['IdentityWorkersGrantResult'];

/**
 * List the workers other people run that one local knowledge base's
 * launcher-managed Keycloak realm lets in.
 */
export type IdentityWorkersListParams =
  components['schemas']['IdentityWorkersListParams'];

/**
 * The workers other people run that the selected knowledge base lets in. This
 * machine's own are workers.list's.
 */
export type IdentityWorkersListResult =
  components['schemas']['IdentityWorkersListResult'];

/** Take back what identity.workers.grant gave. */
export type IdentityWorkersRevokeParams =
  components['schemas']['IdentityWorkersRevokeParams'];

/**
 * What refers to a resource from elsewhere: an annotation, or a conversation.
 * Tell them apart by `kind`.
 */
export type IncomingReference = components['schemas']['IncomingReference'];

/**
 * The engines a machine uses for a knowledge base: the providers it reaches,
 * and the provider and model each job and each Librarian actor is done with. A
 * knowledge base's repository may carry several, one for each provider, and a
 * machine chooses one.
 */
export type Inference = components['schemas']['Inference'];

/**
 * A model's ceilings as its engine has learned them: from the provider itself
 * where the provider states them (WORKER-SERVICE.md: Ollama's /api/show, M2;
 * Anthropic's Models API, M5; Google's models.get, M6; the window of Together's
 * model list, M8), and otherwise from the model catalogue the service's
 * document names (B4): all of an OpenAI model's (M7), and what a Together model
 * writes and the most input it takes. contextTokens is the most input a model
 * takes, and maxOutputTokens the most it writes. Ollama has one window for both
 * and no separate ceiling on either, so it reports the window as both:
 * maxOutputTokens === contextTokens is read as a shared window.
 */
export type InferenceLimits = components['schemas']['InferenceLimits'];

/**
 * Request for the inference limits of the engines the librarian holds a client
 * for, on gather:limits-requested and match:limits-requested. Whoever runs a
 * worker says the limits of its engine as it registers it (JobWorker).
 */
export type InferenceLimitsRequest =
  components['schemas']['InferenceLimitsRequest'];

/**
 * The inference limits one service discovered for the engines it holds a client
 * for. An engine whose discovery is currently unavailable is absent.
 */
export type InferenceLimitsResult =
  components['schemas']['InferenceLimitsResult'];

/**
 * The inference provider: who serves the model. `anthropic`, `google`, `openai`
 * and `together` are those companies' own APIs. `llamacpp`, `ollama` and `vllm`
 * are servers a deployment runs or reaches, each named for the server's
 * software. Which of them take a key, and what each is called, is
 * definitions/tables/inference/provider_keys.ml's to say.
 */
export type InferenceProvider = components['schemas']['InferenceProvider'];

/**
 * One thing an act was done with: a model, a text extractor, an application, a
 * pen. It is what the one who acted says, recorded as theirs and not checked.
 * Who acted is never said here: that is the event's `userId`, which the gateway
 * verified.
 */
export type Instrument = components['schemas']['Instrument'];

/**
 * The issuer the launcher runs for the knowledge bases on a machine, with a
 * realm for each, and the database it keeps their realms in. It belongs to no
 * knowledge base, so its document is kept in the launcher's state home, in
 * `stack/issuer.yaml`, not in a knowledge base's repository. A knowledge base
 * trusts it by naming `shared`; one trusting somebody else's issuer names it at
 * `external`.
 */
export type Issuer = components['schemas']['Issuer'];

/**
 * A graph kept in a JanusGraph server, asked in Gremlin over HTTP, so the
 * server must serve HTTP. No service has been run against one.
 */
export type JanusGraphConfig = components['schemas']['JanusGraphConfig'];

/**
 * A job as the dispatcher holds it, and as everybody is given it: stored,
 * answered, listed and announced alike, so that one `metadata.revision` is one
 * job. Its `status` decides what else it says. What a job that yields a
 * resource is to make it from, its `context`, is never in it: it stands beside
 * the job where the queue stores it, in a JobRecord, and where whoever holds it
 * is given it (`job:take-ok`, `job:claimed`).
 */
export type Job = components['schemas']['Job'];

/**
 * How a job stands, which the dispatcher tells every client each time it has
 * written a change of one: asked for, taken, its progress recorded, asked to
 * stop, waiting again, or ended; when a job that waits may be claimed that was
 * passed over; and when the queue lets go of one. It says what a status would.
 * One may be said more than once, and two that carry a job may arrive in either
 * order: the one whose job has the higher `metadata.revision` is the later.
 * That the queue has let go of a job is the last said of it.
 */
export type JobAnnouncement = components['schemas']['JobAnnouncement'];

/**
 * The dispatcher has the Archivist append one event of a job to the log of the
 * job's resource, and is told how the job stands by that log. The event is
 * appended only if the log has as many of the job's events as the dispatcher
 * knew when it decided. Without an event it asks alone.
 */
export type JobAppendCommand = components['schemas']['JobAppendCommand'];

/** One event of a job, as the dispatcher has the Archivist append it. */
export type JobAppendEvent = components['schemas']['JobAppendEvent'];

/** The Archivist's answer to `job:append`, matched to it by correlationId. */
export type JobAppendOk = components['schemas']['JobAppendOk'];

/**
 * How a job stands by the log of its resource, with the command's event
 * appended if it was. Whoever asked works out from this whether it was, and
 * what they did not know.
 */
export type JobAppendOkResponse = components['schemas']['JobAppendOkResponse'];

/**
 * Have the queue hold a job that a rule asks for. Only a service may send it.
 * The job is not the sender's: `requester` is whom it is for, and `rule` says
 * that they did not ask for it. The sender gives the job its id, so an ask that
 * is sent twice is one job: where the queue has a job of that id, however it
 * stands, nothing is changed.
 */
export type JobAskCommand = components['schemas']['JobAskCommand'];

/**
 * Payload for job:assigned: somebody took the job, by its id or by a claim, and
 * holds it from here until an event says that this attempt is over. A write
 * that cites the job is taken from its holder alone, and is attributed to its
 * requester, by this event.
 */
export type JobAssignedPayload = components['schemas']['JobAssignedPayload'];

/**
 * Payload for job:cancel-accepted: somebody asked for a stop of a job that is
 * held. Its holder still holds it, and says how the attempt ended. Nothing is
 * tried again after this.
 */
export type JobCancelAcceptedPayload =
  components['schemas']['JobCancelAcceptedPayload'];

/**
 * Ask for one job to be stopped, by its id. One that waits is cancelled. One
 * that is held stays with its holder, who is told of this and says how it
 * ended.
 */
export type JobCancelRequest = components['schemas']['JobCancelRequest'];

/** The reply to a `job:cancel-requested`. */
export type JobCancelResult = components['schemas']['JobCancelResult'];

/**
 * A job that stopped because somebody asked: before anybody took it, or once
 * its holder let go of it. Who stopped is its `holder`, and who asked is in
 * `cancelRequested`.
 */
export type JobCancelled = components['schemas']['JobCancelled'];

/**
 * Payload for job:cancelled: the job stopped, because somebody asked. Its
 * holder let go of it after that, or nobody held it and it ended at once,
 * without `attempt` and `holder`.
 */
export type JobCancelledPayload = components['schemas']['JobCancelledPayload'];

/**
 * The holder of a job says what of it is done for good, so that a later attempt
 * goes on from there. It is taken from the holder alone, for the attempt that
 * is open, and is not answered.
 */
export type JobCheckpointCommand =
  components['schemas']['JobCheckpointCommand'];

/**
 * One of the sender's workers asks for the next job it takes. What it takes is
 * in the account's registration, and a worker that is not in it is given none.
 * A worker that holds a job is given that one again.
 */
export type JobClaimCommand = components['schemas']['JobClaimCommand'];

/** The answer to a claim: a job, which the worker holds from now on. */
export type JobClaimReply = components['schemas']['JobClaimReply'];

/** The reply to a `job:claim` that was given a job. */
export type JobClaimedResult = components['schemas']['JobClaimedResult'];

/** A job that is done, by its holder's word. */
export type JobComplete = components['schemas']['JobComplete'];

/** Payload for job:completed: its holder said that the job is done. */
export type JobCompletedPayload = components['schemas']['JobCompletedPayload'];

/**
 * Ask for a job. It is for whoever sends this. Its id comes from them, the
 * job's resource and `key`, so an ask that is sent twice is one job.
 */
export type JobCreateCommand = components['schemas']['JobCreateCommand'];

/**
 * The reply to a `job:create`, or to a `job:ask`: the job, which the queue has.
 */
export type JobCreatedResult = components['schemas']['JobCreatedResult'];

/**
 * Result of a job that completed without doing its work because the resource
 * could not be read. Distinct from a failure: nothing went wrong, there was
 * simply no text to work with — an encrypted or damaged PDF, a scan whose text
 * could not be recognized, or a document that yielded nothing. A job that was
 * to add a resource's anchored text completes so when there is none to add, and
 * the decline is added in its place. The reasons are the extraction vocabulary
 * the Smelter reports on `smelt:settled`, MINUS `no-extractor`: a media type
 * that can never yield text (a zip, an image) is a bad request rather than a
 * decline, so a worker asked to detect over one throws and the job fails.
 * Everything here is a resource-specific outcome — the same media type would
 * have succeeded on a different document.
 */
export type JobDeclined = components['schemas']['JobDeclined'];

/**
 * What a job is: its `jobType` and enough parameters to be well formed. A
 * `mark` job names its resource and, in its parameters, its motivation. A
 * `yield` job says what it yields, and names its context or its resource.
 */
export type JobDescription = components['schemas']['JobDescription'];

/**
 * The engine each job is done with when software does it, keyed as a job
 * description is: by `jobType`, for `mark` by motivation, and for `yield` by
 * what is yielded.
 */
export type JobEngines = components['schemas']['JobEngines'];

/**
 * A job that failed and is not tried again. One that nobody took is one whose
 * resource the knowledge base does not have.
 */
export type JobFailed = components['schemas']['JobFailed'];

/**
 * Payload for job:failed: an attempt ended without the work done, by its
 * holder's word. The judgments are kept beside the words, since nobody can work
 * them out of the words again.
 */
export type JobFailedPayload = components['schemas']['JobFailedPayload'];

/**
 * Some jobs, named by fields of the job description: a partial description, at
 * the description's own paths. A job matches when every field stated here
 * equals the job's. A `mark` filter always states its motivation.
 */
export type JobFilter = components['schemas']['JobFilter'];

/** That a worker of an account holds a job, which it claimed. */
export type JobHeld = components['schemas']['JobHeld'];

/**
 * A job's id. 1 to 128 of the letters `A`–`Z` and `a`–`z`, the digits, `_` and
 * `-`. It is one segment of a URL and one name in a file system, and it is held
 * to that wherever it enters: a gateway refuses a payload that carries anything
 * else. How one is made is no part of the rule.
 */
export type JobId = components['schemas']['JobId'];

/**
 * The last time a job was taken that is over: why the job waits again, or is
 * being done again. It was given back, or it failed and is to be tried once
 * more, and then `error` says why.
 */
export type JobLastAttempt = components['schemas']['JobLastAttempt'];

/**
 * Asks for one page of the jobs the queue has, oldest first: the open ones, and
 * each that ended, for as long as the queue keeps it.
 */
export type JobListRequest = components['schemas']['JobListRequest'];

/** One page of the jobs the queue has. */
export type JobListResponse = components['schemas']['JobListResponse'];

/** The reply to `job:list-requested`. */
export type JobListResult = components['schemas']['JobListResult'];

/**
 * What was made for a job, by the record and by nobody's word. It has no
 * discriminant of its own: the job beside it says what it makes, and the three
 * share no member.
 */
export type JobMade = components['schemas']['JobMade'];

/**
 * What the dispatcher records about a job beside its parameters.
 * `completedUnits` and `unitCursors` appear once a worker has checkpointed.
 * `retryCount` counts the times the queue has put the job back to pending after
 * a failure it classes as transient.
 */
export type JobMetadata = components['schemas']['JobMetadata'];

/**
 * A job's parameters, as everybody is told them: those of its JobDescription,
 * but for the `context` a job makes a resource from, which its holder alone is
 * given; and what the dispatcher adds. It adds `resourceId`, the resource the
 * job is about: the one the description names, or, for a job that yields a
 * resource, the one its context focuses on. For a `yield` job whose context
 * focuses on an annotation it adds `annotationId`, that annotation's id. For a
 * tagging job it adds `schema`, the tag schema its `schemaId` names, so that
 * whoever holds the job needs no registry. Nothing else the asker sent is
 * changed or removed.
 */
export type JobParams = components['schemas']['JobParams'];

/** A job that waits for somebody to take it. */
export type JobPending = components['schemas']['JobPending'];

/**
 * A place in the order jobs are listed in, just after one job: oldest
 * `metadata.created` first, and by id among equals. It stays where it is
 * whatever becomes of that job.
 */
export type JobPosition = components['schemas']['JobPosition'];

/**
 * Progress report from a running job. The required field is `percentage`;
 * `message` carries the coded phase and the rest are optional job-shape fields.
 * This is the single progress shape for every job type — annotation workers and
 * generation alike. That the work is over is no progress: `job:settle` says
 * that. A flow that iterates a user-chosen list (entity types for references,
 * categories for tags) reports its position as one
 * `current`/`processed`/`total` triple, the same shape for both, so a client
 * never needs to know which flow it is drawing.
 */
export type JobProgress = components['schemas']['JobProgress'];

/** Analyzing the content. */
export type JobProgressAnalyzing =
  components['schemas']['JobProgressAnalyzing'];

/** Analyzing the content against the tag schema. */
export type JobProgressAnalyzingTags =
  components['schemas']['JobProgressAnalyzingTags'];

/** Terminal success summary. */
export type JobProgressCompleteCreated =
  components['schemas']['JobProgressCompleteCreated'];

/**
 * That a generation is written. Which resource it is, the job says once it is
 * complete. `truncated` is the same bit `YieldJobDone.truncated` carries.
 */
export type JobProgressCompleteGenerated =
  components['schemas']['JobProgressCompleteGenerated'];

/** Writing detected annotations back to the resource. */
export type JobProgressCreatingAnnotations =
  components['schemas']['JobProgressCreatingAnnotations'];

/** Writing the generated resource. */
export type JobProgressCreatingResource =
  components['schemas']['JobProgressCreatingResource'];

/** Writing detected tag annotations back to the resource. */
export type JobProgressCreatingTagAnnotations =
  components['schemas']['JobProgressCreatingTagAnnotations'];

/** Entity detection, one entity type at a time. */
export type JobProgressDetectingEntities =
  components['schemas']['JobProgressDetectingEntities'];

/** The resource is being generated. */
export type JobProgressGeneratingResource =
  components['schemas']['JobProgressGeneratingResource'];

/** Loading the resource content. */
export type JobProgressLoading = components['schemas']['JobProgressLoading'];

/**
 * What a running job is doing right now, as a code plus typed params — never a
 * prose sentence. The producer reports what happened; each client renders it in
 * the user's language (react-ui from its translations, the Go launcher from its
 * English map). One named schema per code, discriminated on `code`, so
 * generated clients get typed variants and copy-map completeness is statically
 * checkable. The vocabulary is every report Xynolog's worker makes
 * (contract/WORKER-SERVICE.md, D16 to D19, Y8 and W11); extending it means
 * adding a named variant here and copy in every client, gated by the
 * locale-completeness check.
 */
export type JobProgressMessage = components['schemas']['JobProgressMessage'];

/**
 * One job as the queue stores it: the job, and beside it what its holder alone
 * is told and what the dispatcher knows of the record. Where the queue keeps
 * these records is the job storage layout, definitions/tables/jobs/storage.ml.
 */
export type JobRecord = components['schemas']['JobRecord'];

/**
 * An account says which workers it runs, all of them, in place of what it said
 * last. It is answered with the jobs they hold.
 */
export type JobRegisterWorkersCommand =
  components['schemas']['JobRegisterWorkersCommand'];

/**
 * The reply to `job:register-workers`: what the account's workers hold,
 * whichever registration they claimed under. A job that the account took by its
 * id is not among them.
 */
export type JobRegisterWorkersResult =
  components['schemas']['JobRegisterWorkersResult'];

/**
 * Payload for job:released: its holder gave the job back. It waits again, and
 * no retry is spent.
 */
export type JobReleasedPayload = components['schemas']['JobReleasedPayload'];

/**
 * The answer to whoever ended their attempt at a job, or asked for a job to be
 * stopped. Of an end, `accepted` says that the attempt is over as its holder
 * said: done, failed or let go. Of a stop, that it is asked for, or that the
 * job is cancelled.
 */
export type JobReply = components['schemas']['JobReply'];

/**
 * The holder of a job says how far they are. It is taken from the holder alone,
 * for the attempt that is open, and is not answered.
 */
export type JobReportProgressCommand =
  components['schemas']['JobReportProgressCommand'];

/**
 * What the holder of a job says of it once it is done: a `mark` job's counts,
 * how a `yield` job's resource was written or what became of the anchored text
 * it was to add, or a decline from any. A result has no discriminant of its
 * own: the job says which it is, and the four share no member, so each is told
 * from the others by what it alone carries. What was made is no part of it: the
 * record says that (JobMade).
 */
export type JobResult = components['schemas']['JobResult'];

/**
 * A rule by which the Steward asks for jobs, by its name in
 * definitions/tables/steward/rules.ml. `resource-text`: every resource that is
 * not archived has its text.
 */
export type JobRule = components['schemas']['JobRule'];

/**
 * A job that somebody holds. It is theirs until they say how it ended or give
 * it back, however long that is.
 */
export type JobRunning = components['schemas']['JobRunning'];

/**
 * The holder of a job ends their attempt at it: it is done, it failed, or they
 * give it back. It is taken from the holder alone, and for the attempt that is
 * open.
 */
export type JobSettleCommand = components['schemas']['JobSettleCommand'];

/** The reply to a `job:settle`. */
export type JobSettleResult = components['schemas']['JobSettleResult'];

/** Request to check the status of a job */
export type JobStatusRequest = components['schemas']['JobStatusRequest'];

/** The reply to `job:status-requested`: the job as it stands. */
export type JobStatusResult = components['schemas']['JobStatusResult'];

/**
 * That somebody asked for a job to be stopped. Of a job that is held it is a
 * request: its holder ends it. The first that asked is kept.
 */
export type JobStopRequested = components['schemas']['JobStopRequested'];

/**
 * How far an attempt at a job got: the last JobProgress its holder reported, or
 * an empty object where they reported none.
 */
export type JobStoredProgress = components['schemas']['JobStoredProgress'];

/**
 * Take one job, by its id. It is the sender's from then on, for as long as they
 * like. Taking a job that one holds gives it again.
 */
export type JobTakeCommand = components['schemas']['JobTakeCommand'];

/**
 * The answer to whoever takes a job by its id. `accepted` says that they hold
 * it. If they do not, the job says who does, whom it was asked of, or how it
 * ended, and nothing stands beside it.
 */
export type JobTakeReply = components['schemas']['JobTakeReply'];

/** The reply to a `job:take`. */
export type JobTakeResult = components['schemas']['JobTakeResult'];

/**
 * What a job does, as the verb that asks for it: `mark` annotates a resource,
 * `yield` makes one, or makes the anchored text of one. A job description is
 * its `jobType` and the parameters that verb takes; a `mark` job's parameters
 * state its motivation, and a `yield` job's what it yields.
 */
export type JobType = components['schemas']['JobType'];

/**
 * One of the things an account runs that take jobs: what it takes, and what it
 * does them with.
 */
export type JobWorker = components['schemas']['JobWorker'];

/**
 * The workers one account runs, as it said last. It says what the account
 * takes, and not that it is there now.
 */
export type JobWorkersOfAccount = components['schemas']['JobWorkersOfAccount'];

/**
 * What an account said last of its workers, as the queue stores it: with the
 * client that said it and its number, by which a copy that comes late is told.
 * Where the queue keeps these records is the job storage layout,
 * definitions/tables/jobs/storage.ml.
 */
export type JobWorkersRecord = components['schemas']['JobWorkersRecord'];

/** Asks who takes jobs here, and which. */
export type JobWorkersRequest = components['schemas']['JobWorkersRequest'];

/**
 * The reply to `job:workers-requested`: each account that has said what it
 * takes.
 */
export type JobWorkersResult = components['schemas']['JobWorkersResult'];

/**
 * What a `yield` job yields. `resource`: a new resource, made from a gathered
 * context. `anchored-text`: the text of a resource that is there, with the
 * place of each word, which is added to it.
 */
export type JobYield = components['schemas']['JobYield'];

/**
 * What a knowledge base says about itself, answered by the Archivist from its
 * committed project file and the working tree it holds. The only source clients
 * use for a knowledge base's name and domain.
 */
export type KbDescription = components['schemas']['KbDescription'];

/**
 * A knowledge base's DID: `did:web:` and its domain, whose parts `:` separates.
 * What a knowledge base reports of itself: the knowledge base a service's
 * health names, and the one a client connected to. It has one spelling. A part
 * is ASCII letters, digits, `.`, `-` and `_`, written as themselves, and any
 * other code point percent-encoded in upper case, but for `~`, which no DID
 * holds; and none is empty, `.` or `..`. So nothing that normalizes a URL
 * changes one, and two are the same knowledge base's only when they are the
 * same code points.
 */
export type KbDid = components['schemas']['KbDid'];

/**
 * How a knowledge base is reached: a gateway over HTTP, or a knowledge base the
 * host process has loaded. Told apart by `kind`. Only what builds a transport,
 * or signs in at an issuer, reads it.
 */
export type KbEndpoint = components['schemas']['KbEndpoint'];

/**
 * A knowledge base's committed identity (`project.name` and `site.domain` in
 * its project file), as a service's document names the knowledge base it
 * serves. Its telemetry names it by its DID (`xynolog.kb`,
 * definitions/tables/service_telemetry/telemetry.ml).
 */
export type KbIdentity = components['schemas']['KbIdentity'];

/**
 * Where a knowledge base's stack runs: on this machine (local), or in a GitHub
 * codespace whose knowledge base is forwarded here (codespace).
 */
export type KbPlacement = components['schemas']['KbPlacement'];

/**
 * When a knowledge base last described itself, and what it said beyond its
 * name. A client shows it as current only while a session to the knowledge base
 * is live, and as of `at` otherwise.
 */
export type KbRead = components['schemas']['KbRead'];

/**
 * Where to connect to a knowledge base: an endpoint, and the labels a client
 * keeps of it. It carries no identity: which knowledge base answers at an
 * address is known only once it has been reached with a token and asked, so a
 * target is what every caller can build before then, and a session's whole
 * input. A client keeps it locally; it is never sent.
 */
export type KbTarget = components['schemas']['KbTarget'];

/**
 * A registered knowledge base: a target, and what registering it took, the
 * identity the knowledge base reported of itself when it was reached (`did`)
 * among it. What a client's list of knowledge bases holds. A did says which
 * knowledge base, not which running copy: a clone and a codespace of one
 * repository are one knowledge base at two addresses and report one did. So an
 * entry is looked up by its endpoint, and its did is what an answer is verified
 * against; nothing selects by did. Its `label` and `lastRead` are written only
 * from an answer that carried its did.
 */
export type KnowledgeBase = components['schemas']['KnowledgeBase'];

/**
 * One kind of file in a knowledge base's folder, as `files` in
 * definitions/tables/archivist/layout.ml lists them: where a file of the kind
 * is, what it holds, who writes it, and whether it may change.
 */
export type KnowledgeBaseFile = components['schemas']['KnowledgeBaseFile'];

/**
 * One knowledge base's stack as xynolog status reads it: what it is, where it
 * runs, and each of its own services. The services every knowledge base shares
 * are reported once, in the snapshot's shared list.
 */
export type KnowledgeBaseStatus = components['schemas']['KnowledgeBaseStatus'];

/**
 * Knowledge graph gathered for an LLM context — a shared backbone in which
 * resources AND annotations are typed nodes, connected by typed (optionally
 * bidirectional) edges. The flat views the matcher and generation read,
 * KnowledgeGraphViews, are derived from these nodes and edges.
 */
export type KnowledgeGraph = components['schemas']['KnowledgeGraph'];

/**
 * The flat views of a knowledge graph's main resource: what it is connected to,
 * which resources cite it, and the entity types of the other annotations on it.
 * No message carries them: each reader derives them from the graph, as
 * definitions/tables/librarian/derive_views_cases.ml states.
 */
export type KnowledgeGraphViews = components['schemas']['KnowledgeGraphViews'];

/**
 * What a knowledge base's record is indexed into, and the services that keep
 * and read the indexes: the Weaver's graph, the Smelter's vectors, and the
 * Librarian that answers from them. Each can be rebuilt from the record.
 */
export type KnowledgeIndex = components['schemas']['KnowledgeIndex'];

/**
 * Everything a Librarian reads at boot: nothing in it is defaulted by the
 * Librarian. Whoever starts a Librarian writes it, from the knowledge base's
 * stack documents, and the Librarian reads it from the path its `--config` flag
 * names. This schema is the contract, and a Librarian needs no launcher.
 * Started without `--config`, or with a path that names no file, the Librarian
 * refuses to start and says which. No secret is a value here: the graph
 * database's password, an embedding provider's key and a model provider's key
 * are each named by the environment variable that holds it, and the Librarian's
 * own service account is `XYNOLOG_OIDC_CLIENT_ID` and
 * `XYNOLOG_OIDC_CLIENT_SECRET` in its environment. A document that is not this
 * schema's is refused at boot, by its first fault
 * (definitions/tables/service_environment/boot_refusals.ml's `invalid`).
 */
export type LibrarianConfig = components['schemas']['LibrarianConfig'];

/**
 * The engine a Librarian actor asks: which it is, and where its provider is
 * reached.
 */
export type LibrarianEngineConfig =
  components['schemas']['LibrarianEngineConfig'];

/**
 * The Librarian's health answer (LIBRARIAN.md § Health): six members, each from
 * what the Librarian holds, for it asks nothing of the gateway, its stores or
 * its models to answer. `status` is `ok` whenever it answers, and says what
 * else is so in the members beside it. Its port opens last, after it has begun
 * to take requests from the bus, so a Librarian whose health answers has begun
 * to answer.
 */
export type LibrarianHealth = components['schemas']['LibrarianHealth'];

/**
 * How the last thing a Librarian asked of one of its models ended (LIBRARIAN.md
 * § Health): `unasked` of one it has asked nothing since it started.
 */
export type LibrarianModelAsked = components['schemas']['LibrarianModelAsked'];

export type LibrarianPromptScore =
  components['schemas']['LibrarianPromptScore'];

export type LibrarianPromptSuggestion =
  components['schemas']['LibrarianPromptSuggestion'];

/**
 * How the last thing a Librarian asked of one of its stores ended (LIBRARIAN.md
 * § Health). Reaching a store at its start is such a thing, so none is ever
 * unasked.
 */
export type LibrarianStoreAsked = components['schemas']['LibrarianStoreAsked'];

/** An ErrorResponse that names, in `code`, the limit the request met. */
export type LimitRefusal = components['schemas']['LimitRefusal'];

/**
 * What a linking job takes: mentions of the named entity types are marked as
 * references, each unresolved until it is bound to a resource.
 */
export type LinkingJobParams = components['schemas']['LinkingJobParams'];

/** One page of the knowledge base's conversations. */
export type ListConversationsResponse =
  components['schemas']['ListConversationsResponse'];

export type ListResourcesResponse =
  components['schemas']['ListResourcesResponse'];

/**
 * A knowledge base the host process has loaded and reaches through a transport
 * with no wire.
 */
export type LocalEndpoint = components['schemas']['LocalEndpoint'];

/**
 * A local root: a clone of a knowledge base on this machine, registered, with a
 * stack recorded, or both.
 */
export type LocalRoot = components['schemas']['LocalRoot'];

/**
 * A local knowledge base, named explicitly: the operations that act on one
 * local stack and never resolve one for the caller (identity administration, a
 * service's run).
 */
export type LocalTarget = components['schemas']['LocalTarget'];

/**
 * How each log line is written to stdout
 * (definitions/tables/service_telemetry/log_lines.ml): `json`, one JSON object
 * per line; or `simple`, a line of words followed by any metadata as JSON.
 */
export type LogFormat = components['schemas']['LogFormat'];

/**
 * How much a service logs: the least severe level it writes, from error, the
 * most severe, to debug.
 */
export type LogLevel = components['schemas']['LogLevel'];

/**
 * One line one of a stack's services wrote. The launcher removes from it each
 * secret value the launcher generated or read; anything else the service wrote
 * is the client's to handle. The launcher keeps no copy.
 */
export type LogRecord = components['schemas']['LogRecord'];

/** logs.follow's params. */
export type LogsFollowParams = components['schemas']['LogsFollowParams'];

/**
 * A follow whose every source ended on its own. A follow the client cancels is
 * answered with control.cancelled.
 */
export type LogsFollowResult = components['schemas']['LogsFollowResult'];

/**
 * One worker this machine can run, and the knowledge bases here it can serve.
 * Whether it runs is its service's, in status.snapshot.
 */
export type MachineWorker = components['schemas']['MachineWorker'];

/**
 * What a resource was made as, when it was made for a conversation: a `message`
 * of one, or a text a model was given, its `instructions` or its
 * `tool-definitions`. It is the Archivist's word, written when the resource is
 * made, and names no conversation: which one points to the resource is in the
 * conversation's own log.
 */
export type MadeAs = components['schemas']['MadeAs'];

/** Bus command to archive a resource. */
export type MarkArchiveCommand = components['schemas']['MarkArchiveCommand'];

/**
 * Bus command to persist a detection unit's annotations as one acknowledged
 * batch. It is answered only after every annotation is in the event log, so a
 * worker can gate unit completion on durability rather than on emission. The
 * batch is the unit: a partial commit is reported as a failure, and the worker
 * retries the whole unit, which is safe because annotation ids are
 * deterministic: content-addressed, so re-emitting one is a no-op.
 */
export type MarkCommitCommand = components['schemas']['MarkCommitCommand'];

/**
 * Durability acknowledgement for a mark:commit batch: every annotation named by
 * the command is in the event log at the moment this is emitted.
 */
export type MarkCommitOk = components['schemas']['MarkCommitOk'];

/**
 * Success reply after creating an annotation, matched to the originating
 * command by correlationId.
 */
export type MarkCreateOk = components['schemas']['MarkCreateOk'];

/** The created annotation's identity. */
export type MarkCreateOkResponse =
  components['schemas']['MarkCreateOkResponse'];

/** Raw annotation creation intent — bus handler assembles the W3C annotation */
export type MarkCreateRequest = components['schemas']['MarkCreateRequest'];

/** Bus command to delete an annotation. */
export type MarkDeleteCommand = components['schemas']['MarkDeleteCommand'];

/**
 * Success reply after deleting an annotation, matched to the originating
 * command by correlationId.
 */
export type MarkDeleteOk = components['schemas']['MarkDeleteOk'];

/** A `mark` job: annotate one resource for one motivation. */
export type MarkJobDescription = components['schemas']['MarkJobDescription'];

/**
 * What a `mark` job reports when it has done its work, whatever its motivation.
 * How many annotations were made is no part of it: the record says that.
 */
export type MarkJobDone = components['schemas']['MarkJobDone'];

/** `mark` jobs of one motivation. */
export type MarkJobFilter = components['schemas']['MarkJobFilter'];

/**
 * The parameters of a `mark` job, told apart by `motivation`. Each motivation
 * takes its own parameters and no others: a parameter a job does not take is
 * refused where the job is created.
 */
export type MarkJobParams = components['schemas']['MarkJobParams'];

/**
 * What the holder of a `mark` job says of it once it is done: its counts, or a
 * decline. Neither names its kind: a decline is the one with `declined`.
 */
export type MarkJobResult = components['schemas']['MarkJobResult'];

/** Bus command to name a conversation, in place of any name it has. */
export type MarkNameConversationCommand =
  components['schemas']['MarkNameConversationCommand'];

/** Emitted when the user requests a new mark (annotation) on a resource */
export type MarkRequestedEvent = components['schemas']['MarkRequestedEvent'];

/** Emitted when a mark is submitted with its annotation body */
export type MarkSubmitEvent = components['schemas']['MarkSubmitEvent'];

/** Bus command to unarchive a previously archived resource. */
export type MarkUnarchiveCommand =
  components['schemas']['MarkUnarchiveCommand'];

/** Bus command to update an annotation's body with patch operations. */
export type MarkUpdateBodyCommand =
  components['schemas']['MarkUpdateBodyCommand'];

/** Bus command to replace the entity types on a resource. */
export type MarkUpdateEntityTypesCommand =
  components['schemas']['MarkUpdateEntityTypesCommand'];

/**
 * Request to search the knowledge base's resources by text. The Librarian
 * answers: it matches the text lexically, and when nothing matches, by meaning.
 */
export type MatchResourcesRequest =
  components['schemas']['MatchResourcesRequest'];

/**
 * One page of the resources a text search found, and which kind of answer it
 * is.
 */
export type MatchResourcesResponse =
  components['schemas']['MatchResourcesResponse'];

/** Result of searching resources by text */
export type MatchResourcesResult =
  components['schemas']['MatchResourcesResult'];

/**
 * The payload of `match:search-failed`: a CommandError that names the reference
 * whose candidates could not be searched for.
 */
export type MatchSearchFailed = components['schemas']['MatchSearchFailed'];

/**
 * Request payload sent on the match:search-request bus channel to find
 * candidate matches.
 */
export type MatchSearchRequest = components['schemas']['MatchSearchRequest'];

/** Search results payload emitted on match:search-results SSE channel. */
export type MatchSearchResult = components['schemas']['MatchSearchResult'];

/**
 * definitions/tables/mcp/tools.ml: the tools `xynolog mcp` serves, each with
 * the client methods it calls and its arguments and result by where the spec
 * states them, and every client method no tool calls.
 */
export type McpTools = components['schemas']['McpTools'];

export type MediaTokenRequest = components['schemas']['MediaTokenRequest'];

export type MediaTokenResponse = components['schemas']['MediaTokenResponse'];

/**
 * definitions/tables/media_types/registry.ml: the media types a knowledge base
 * admits, and what the system can do with each.
 */
export type MediaTypesRegistry = components['schemas']['MediaTypesRegistry'];

/**
 * A graph held in the memory of the one process that is given it: for a test.
 * It cannot be shared between processes, so a service that writes the graph for
 * another to read, or reads what another wrote, refuses it.
 */
export type MemoryGraphConfig = components['schemas']['MemoryGraphConfig'];

/**
 * A vector index held in the memory of the one process that is given it: for a
 * test. It cannot be shared between processes, so a service that writes the
 * index for another to search, or searches what another wrote, refuses it.
 */
export type MemoryVectorsConfig = components['schemas']['MemoryVectorsConfig'];

/**
 * The multipart upload of a turn with its message. A client sends it to the
 * gateway's `PUT /conversations/{conversationId}/turns/{turnId}`, which
 * forwards it untouched to the Archivist's route of the same path. The
 * Archivist makes the message a resource, chooses where its file goes, and adds
 * the turn. The two ids of the path name the turn, so an upload sent again
 * under them is the same one.
 */
export type MessageUpload = components['schemas']['MessageUpload'];

/**
 * What names a document, as Kubernetes names an object. Documents refer to one
 * another by `name`.
 */
export type Metadata = components['schemas']['Metadata'];

/**
 * Xynolog-supported W3C Web Annotation motivations -
 * https://www.w3.org/TR/annotation-vocab/#motivation
 */
export type Motivation = components['schemas']['Motivation'];

/** A graph kept in a Neo4j database. */
export type Neo4jGraphConfig = components['schemas']['Neo4jGraphConfig'];

/**
 * What registering a knowledge base takes: everything a registered one holds
 * but its id, which the client's list makes. It has a did, because registering
 * follows a sign-in: the knowledge base has already said what it is.
 */
export type NewKnowledgeBase = components['schemas']['NewKnowledgeBase'];

/** How well an OCR engine read the pixels. */
export type OcrConfidence = components['schemas']['OcrConfidence'];

/** An embedding model served by an Ollama. */
export type OllamaEmbeddingConfig =
  components['schemas']['OllamaEmbeddingConfig'];

/**
 * One Agent, or a non-empty list of them: the parties PROV-O and the Web
 * Annotation model let a resource or an annotation name in one place, as one
 * agent or several.
 */
export type OneOrMoreAgents = components['schemas']['OneOrMoreAgents'];

/**
 * One string, or a non-empty list of them: a JSON-LD term that may take one
 * value or several.
 */
export type OneOrMoreStrings = components['schemas']['OneOrMoreStrings'];

/**
 * One URI, or a non-empty list of them: a JSON-LD term that may name one
 * resource or several.
 */
export type OneOrMoreUris = components['schemas']['OneOrMoreUris'];

/**
 * A resource open in a knowledge base: which resource, the name it is shown by,
 * when it was opened and its place among the others open there. A registry
 * shows them by their places, and two in one place by when each was opened,
 * first first.
 */
export type OpenResource = components['schemas']['OpenResource'];

/**
 * How the address a resource came from was learned, in the word of whoever
 * yielded the resource. 'given': the application the content was in handed the
 * address over with it. 'read': the address was looked for, as in the page a
 * browser had in front, so it may be the wrong one. 'stated': a person typed
 * the address, or corrected it. Never defaulted: an address whose learning is
 * not known is not recorded.
 */
export type OriginLearned = components['schemas']['OriginLearned'];

/** Which of a container's streams a line was on. */
export type OutputStream = components['schemas']['OutputStream'];

/**
 * What the bytes of an anchored text are, as JSON, where its words have places
 * on pages: the text with each word's place, the words packed in lines, or a
 * decline naming why there is no text. definitions/tables/text/unpack_cases.ml
 * states the ExtractionOutcome each unpacks to, and what is refused that no
 * schema can state.
 */
export type PageAnchoredText = components['schemas']['PageAnchoredText'];

/** A decline: the content was read, and gave no text. */
export type PageAnchoredTextDeclined =
  components['schemas']['PageAnchoredTextDeclined'];

/**
 * A text, where each of its words is on the pages, and how the text was read.
 */
export type PageAnchoredTextExtracted =
  components['schemas']['PageAnchoredTextExtracted'];

/**
 * A part of a path that a table writes in braces, by its name, and what fills
 * it.
 */
export type PathHole = components['schemas']['PathHole'];

/**
 * The class a PDF is sorted into, which decides how its text is read.
 * definitions/tables/worker/extraction_cases.ml states what each class is.
 */
export type PdfClass = components['schemas']['PdfClass'];

/**
 * One positioned text run. Coordinates are PDF points with the origin at the
 * bottom-left of the page, Y increasing upward; the flip to canvas pixels
 * happens in the browser.
 */
export type PdfTextItem = components['schemas']['PdfTextItem'];

/**
 * A principal's DID, a person's or an agent's: `did:web:`, the domain of the
 * knowledge base that named them, `:users:` or `:agents:`, and their subject,
 * percent-encoded. It is as the gateway writes it
 * (definitions/tables/principals/cases.ml), so it has one spelling, and a link
 * that ends in one has one too. A `UserId` is any DID that did something, and a
 * knowledge base's own is one of those; this is the DID of somebody it has a
 * log of.
 */
export type PrincipalDid = components['schemas']['PrincipalDid'];

/**
 * Bus command saying what a principal is called. The gateway publishes it when
 * a principal ACTS, carrying the display name it just verified on its token, a
 * person's or an agent's. Nobody else may emit it, so a profile is its issuer's
 * word and never its owner's own. The Stower persists it as principal:profiled,
 * and only when the name differs from the latest one recorded for that DID — so
 * the log holds one line per name a principal has had, not one per act. A name
 * is a fact ABOUT an identity, never part of the record of an act: no artifact
 * carries it, and readers resolve it from the profiles projection. Published
 * for a person and for an agent alike; never for a request that merely reads.
 */
export type PrincipalProfileCommand =
  components['schemas']['PrincipalProfileCommand'];

/**
 * Payload for principal:profiled — what this principal is called, as the
 * issuer's verified `name` claim said, recorded once per change in that
 * principal's own stream. The event's `userId` is the principal's DID; this
 * payload is the fact about it. Provenance never reads it: every artifact joins
 * on the DID alone, and this is projected into `profiles` of
 * definitions/tables/archivist/derived.ml for readers to resolve against. Two
 * lines for one DID mean the name changed, and the timestamps say when — which
 * is why no artifact ever had to freeze a copy.
 */
export type PrincipalProfiledPayload =
  components['schemas']['PrincipalProfiledPayload'];

/**
 * definitions/tables/principals/roles.ml: the claims a token carries for the
 * gateway to read its holder's roles and kind by, and each role.
 */
export type PrincipalsRoles = components['schemas']['PrincipalsRoles'];

/**
 * What a principal is called, and since when: the profile its latest
 * `principal:profiled` event gives.
 */
export type Profile = components['schemas']['Profile'];

/**
 * What the principals of a knowledge base are called: `profiles` of
 * definitions/tables/archivist/derived.ml, the sum of the `principal:profiled`
 * events. The Archivist writes it, and reads it to name the principals a reply
 * mentions. Written as JSON indented by two spaces.
 */
export type ProfilesProjection = components['schemas']['ProfilesProjection'];

/**
 * One line of what an operation is doing, as the command line would tell a
 * person, without colour. A secret value the launcher generated or read never
 * appears in one.
 */
export type Progress = components['schemas']['Progress'];

/**
 * A knowledge base's committed project file, `projectFile` of
 * definitions/tables/archivist/layout.ml: its name, whether its changes are
 * staged in git, and its permanent identity. A deployment's documents never
 * restate any of it.
 */
export type ProjectConfig = components['schemas']['ProjectConfig'];

/**
 * OAuth 2.0 Protected Resource Metadata (RFC 9728): which authorization server
 * this knowledge base trusts, served at /.well-known/oauth-protected-resource
 * so a client — a desktop app, an MCP client — learns where to send a user to
 * sign in without configuration. A 401 from any protected route points here in
 * its WWW-Authenticate challenge.
 */
export type ProtectedResourceMetadata =
  components['schemas']['ProtectedResourceMetadata'];

/** How an inference provider is reached. */
export type Provider = components['schemas']['Provider'];

/**
 * A vector index kept in a Qdrant server, asked over its REST API with a token.
 */
export type QdrantVectorsConfig = components['schemas']['QdrantVectorsConfig'];

/** A `job:released` to append. */
export type ReleasedJobAppend = components['schemas']['ReleasedJobAppend'];

/**
 * Its holder lets go of a job. It waits for somebody again, and has spent no
 * retry. If a stop was asked for, it is cancelled.
 */
export type ReleasedJobSettleCommand =
  components['schemas']['ReleasedJobSettleCommand'];

/**
 * A specific, byte-addressable rendition of a resource (file/asset/variant).
 */
export type Representation = components['schemas']['Representation'];

/** Payload for yield:representation-added domain event */
export type RepresentationAddedPayload =
  components['schemas']['RepresentationAddedPayload'];

/** What an upload states of a file it adds to a resource beside its display. */
export type RepresentationFields =
  components['schemas']['RepresentationFields'];

/**
 * The 406 of a read of a resource's bytes: an ErrorResponse whose `code` says
 * why none of the resource's representations is of a media type the read's
 * `Accept` allows, and so whether to come back.
 *
 * `not-yet` — an anchored text would do, the resource's display is of a type
 * whose text is derived by reading it, and nobody has added a text read from
 * its present bytes. The same read is answered once somebody has.
 *
 * `no-such-type` — the resource has nothing the read allows, and no text to
 * wait for.
 */
export type RepresentationNotAcceptable =
  components['schemas']['RepresentationNotAcceptable'];

/**
 * The 404 of a read of a resource's bytes: an ErrorResponse whose `code` says
 * which half of the lookup failed — `resource` when the record holds no such
 * resource, `representation` when it holds the resource but not its bytes, or
 * no representation with the checksum asked for. Each reader answers the two
 * differently.
 */
export type RepresentationNotFound =
  components['schemas']['RepresentationNotFound'];

/** Payload for yield:representation-removed domain event */
export type RepresentationRemovedPayload =
  components['schemas']['RepresentationRemovedPayload'];

/**
 * The multipart upload that adds a representation to a resource: the file, and
 * its RepresentationFields. A client sends it to the gateway's `POST
 * /resources/{id}/representations`; the gateway forwards it untouched to the
 * Archivist's, which stores the bytes and records the representation.
 */
export type RepresentationUpload =
  components['schemas']['RepresentationUpload'];

/**
 * The request a notification is about: the JSON-RPC id its client gave it, as
 * the client gave it.
 */
export type RequestId = components['schemas']['RequestId'];

/** The annotations on one resource, as its materialized view holds them. */
export type ResourceAnnotations = components['schemas']['ResourceAnnotations'];

/** Payload for mark:archived domain event */
export type ResourceArchivedPayload =
  components['schemas']['ResourceArchivedPayload'];

/**
 * A resource, and the content it had when it was pointed to: the checksum of
 * its display, as the Archivist read it from its record.
 */
export type ResourceAtChecksum = components['schemas']['ResourceAtChecksum'];

/** Payload for yield:cloned domain event */
export type ResourceClonedPayload =
  components['schemas']['ResourceClonedPayload'];

/** Payload for yield:created domain event */
export type ResourceCreatedPayload =
  components['schemas']['ResourceCreatedPayload'];

/**
 * Metadata about a resource (1:1 with its URI). JSON-LD subject is @id. Link to
 * concrete bytes via representations.
 */
export type ResourceDescriptor = components['schemas']['ResourceDescriptor'];

/**
 * A client-local notice that a command on a resource failed, for a UI to show:
 * the payload of `mark:create-error`, `mark:delete-error` and
 * `bind:body-error`. Emitted by the caller that awaited the command, which
 * knows whose command failed on which resource. The `*-failed` wire replies are
 * correlation plumbing and are not for this.
 */
export type ResourceErrorEvent = components['schemas']['ResourceErrorEvent'];

/**
 * A resource's id: a name, never the resource's URI or a path. 1 to 128 of the
 * letters `A`–`Z` and `a`–`z`, the digits, `_` and `-`. It is one segment of a
 * URL and one name in a file system, and it is held to that wherever it enters:
 * a gateway refuses a payload that carries anything else. How one is made is no
 * part of the rule.
 */
export type ResourceId = components['schemas']['ResourceId'];

/** What a job made that makes a resource. */
export type ResourceMade = components['schemas']['ResourceMade'];

/** Payload for yield:moved domain event */
export type ResourceMovedPayload =
  components['schemas']['ResourceMovedPayload'];

/**
 * The address a resource came from, and how that address was learned. A whole
 * page and a passage of it have the same one: nothing here says which the
 * resource is. It is the word of whoever yielded the resource: the knowledge
 * base records it and does not check it.
 */
export type ResourceOrigin = components['schemas']['ResourceOrigin'];

/** Payload for mark:unarchived domain event (empty payload) */
export type ResourceUnarchivedPayload =
  components['schemas']['ResourceUnarchivedPayload'];

/** Payload for yield:updated domain event */
export type ResourceUpdatedPayload =
  components['schemas']['ResourceUpdatedPayload'];

/**
 * The multipart upload that creates a resource. A client sends it to the
 * gateway's `POST /resources`; the gateway forwards it untouched to the
 * Archivist's `POST /resources`, which stores the bytes and records the
 * resource. One body, two hops. Who made the resource and who asked for it are
 * never sent: the knowledge base derives `generator`, `creator` and
 * `wasAttributedTo` from the verified uploader and the cited job.
 */
export type ResourceUpload = components['schemas']['ResourceUpload'];

/**
 * A resource's materialized view: `view` of
 * definitions/tables/archivist/derived.ml, which the Archivist writes and every
 * reader of that file reads. It is what the resource's events add up to, and is
 * rebuilt from the event log whenever it is missing. Written as JSON indented
 * by two spaces, by writing a sibling temporary file and renaming it onto the
 * path, so a reader sees a whole document or none.
 */
export type ResourceView = components['schemas']['ResourceView'];

/** What a container is given, in Kubernetes' spelling. */
export type Resources = components['schemas']['Resources'];

/**
 * A retry budget: how many `attempts` are allowed, with a backoff that starts
 * at `initialDelayMs` and doubles to `maxDelayMs`.
 */
export type RetryBudget = components['schemas']['RetryBudget'];

/**
 * One knowledge base this machine knows: a local clone that is registered or
 * has a stack recorded here, or a codespace stack recorded here. Registration,
 * the directory, the stack and the forward are separate facts, each stated as
 * it is. Told apart by `placement`, a KbPlacement: a local root names its
 * clone's path, and a codespace root its repository and codespace.
 */
export type Root = components['schemas']['Root'];

/** roots.forget's params. */
export type RootsForgetParams = components['schemas']['RootsForgetParams'];

/**
 * A forgotten registry row. Only the row is removed: no file of the clone, and
 * none of its persistent stack state.
 */
export type RootsForgetResult = components['schemas']['RootsForgetResult'];

/**
 * roots.init's params: the local directory, permanent identity, and optional
 * configuration inputs xynolog init takes.
 */
export type RootsInitParams = components['schemas']['RootsInitParams'];

/**
 * The local directory where xynolog init created and registered the knowledge
 * base.
 */
export type RootsInitResult = components['schemas']['RootsInitResult'];

/** roots.list's params. */
export type RootsListParams = components['schemas']['RootsListParams'];

/**
 * Every knowledge base this machine knows, as xynolog roots lists them: the
 * local roots first, then the codespace stacks.
 */
export type RootsListResult = components['schemas']['RootsListResult'];

/**
 * How a run ended without an answer: it `failed`, or somebody `stopped` it. A
 * run that answers is ended by its turn.
 */
export type RunEnd = components['schemas']['RunEnd'];

/**
 * Payload for conversation:run-ended domain event: a run ended without an
 * answer.
 */
export type RunEndedPayload = components['schemas']['RunEndedPayload'];

/**
 * The id of a run of a model, which is its own within its conversation. 1 to
 * 128 of the letters `A`–`Z` and `a`–`z`, the digits, `_` and `-`. Whoever
 * starts the run chooses it.
 */
export type RunId = components['schemas']['RunId'];

/**
 * One of a knowledge base's own services, which service.run runs: the seven
 * Xynolog services, as definitions/tables/service_telemetry/telemetry.ml names
 * them. The compiler holds the two lists to each other.
 */
export type RunService = components['schemas']['RunService'];

/**
 * Payload for conversation:run-started domain event: a model was given a
 * conversation to answer. With the texts it was given, the turns from the
 * oldest it was shown to the one it answers, and the calls and results of their
 * runs, what it read can be put together again.
 */
export type RunStartedPayload = components['schemas']['RunStartedPayload'];

/**
 * Who runs a daemon: the launcher, from `image` with `resources`, or somebody
 * else, reached at `external`. Exactly one of the two.
 */
export type Runner = components['schemas']['Runner'];

/**
 * A container runtime the launcher drives, as --runtime names it: Apple
 * container, Podman or Docker, listed in the order the launcher prefers them
 * when nothing chooses one, which is the order runtimes.status answers them in.
 */
export type Runtime = components['schemas']['Runtime'];

/** runtime.start's params: what xynolog runtime start takes. */
export type RuntimeStartParams = components['schemas']['RuntimeStartParams'];

/**
 * runtime.start's result: the runtime, which answers. A runtime that answered
 * already is answered at once.
 */
export type RuntimeStartResult = components['schemas']['RuntimeStartResult'];

/**
 * One container runtime the launcher drives: whether this machine has it, and
 * whether it answers.
 */
export type RuntimeState = components['schemas']['RuntimeState'];

/**
 * Whether a container runtime answers the launcher's check of it: answers: the
 * check succeeded. refuses: the check ran and failed: the runtime's service or
 * daemon is not running. no-verdict: the check did not end within its bound, or
 * could not be run, as for a runtime this machine does not have.
 */
export type RuntimeVerdict = components['schemas']['RuntimeVerdict'];

/** runtimes.status's params. */
export type RuntimesStatusParams =
  components['schemas']['RuntimesStatusParams'];

/**
 * The container runtimes the launcher drives, whether each answers, and which
 * one a start that names none would use.
 */
export type RuntimesStatusResult =
  components['schemas']['RuntimesStatusResult'];

/**
 * A resource returned by a search, carrying its relevance score and the reason
 * it matched.
 */
export type ScoredResource = components['schemas']['ScoredResource'];

/**
 * definitions/tables/sdk_telemetry/telemetry.ml: the telemetry a Xynolog SDK's
 * transports export over OTLP: its spans and metrics, the transport each comes
 * from, and the attributes each carries.
 */
export type SdkTelemetryTelemetry =
  components['schemas']['SdkTelemetryTelemetry'];

/**
 * A secret the document names and does not hold. The launcher hands it to the
 * service that needs it, from where the reference says it is.
 */
export type SecretRef = components['schemas']['SecretRef'];

/**
 * One W3C selector: a way of finding a segment of a resource. Tell them apart
 * by `type`, which is required on each and single-valued.
 */
export type Selector = components['schemas']['Selector'];

export type SemanticMatch = components['schemas']['SemanticMatch'];

/** The host and port a service listens at. */
export type ServiceAddress = components['schemas']['ServiceAddress'];

/**
 * The container a service runs in, as the launcher recorded it when it started
 * it: not as the stack's documents describe it now, which may have changed
 * since. These four members are all that is said of it. The launcher passes
 * secrets in a container's environment, so no answer holds its environment, its
 * mounts or its arguments.
 */
export type ServiceContainer = components['schemas']['ServiceContainer'];

/**
 * A group of services, as xynolog status reports them and --group names them: a
 * knowledge base's record and its index, the issuer that signs its accounts in,
 * the knowledge workers that do its jobs, the providers of its models, and the
 * telemetry that watches them all.
 */
export type ServiceGroup = components['schemas']['ServiceGroup'];

/** service.host's params. */
export type ServiceHostParams = components['schemas']['ServiceHostParams'];

/**
 * Where this machine and a run's instance meet, under a runtime: the address
 * the launcher publishes an instance's ports on, and the address the instance
 * reaches this machine's listeners at. A caller writes it into a document
 * before the run.
 */
export type ServiceHostResult = components['schemas']['ServiceHostResult'];

/** The identity provider a service's account signs in at, by its issuer. */
export type ServiceIdentity = components['schemas']['ServiceIdentity'];

/**
 * notifications/serviceOutput: one line a run's instance wrote, from its start,
 * every line, in the order of its stream, as the instance wrote it. The
 * launcher gives an instance none of its own secrets (R2), and keeps no copy.
 */
export type ServiceOutput = components['schemas']['ServiceOutput'];

/**
 * One service of a stack, as xynolog status names it: its role, whatever
 * product fills it. Each is in one ServiceGroup, as
 * definitions/tables/control/service_groups.ml states, and these are in that
 * table's order. The compiler holds the two to each other, and RunService's to
 * these.
 */
export type ServiceRole = components['schemas']['ServiceRole'];

/**
 * service.run's params: one instance of one of a knowledge base's own services,
 * run once from the image the target's stack documents name, unsupervised, on
 * the caller's document, arguments and environment.
 * contract/LAUNCHER-CONTROL.md, R1-R8.
 */
export type ServiceRunParams = components['schemas']['ServiceRunParams'];

/**
 * A run that ended: its instance exited. Sent once the instance's container has
 * exited, after all of its output.
 */
export type ServiceRunResult = components['schemas']['ServiceRunResult'];

/** service.signal's params: a signal for a run's instance. */
export type ServiceSignalParams = components['schemas']['ServiceSignalParams'];

/**
 * A signal sent, or not needed. The instance's exit is its run's answer, not
 * this one.
 */
export type ServiceSignalResult = components['schemas']['ServiceSignalResult'];

/**
 * notifications/serviceStarted: a run's instance is running. Sent once, before
 * any of its output.
 */
export type ServiceStarted = components['schemas']['ServiceStarted'];

/**
 * One service, as xynolog status reads it: where it runs, its state, and
 * whether it answers. Nothing is reported that the launcher did not observe: an
 * endpoint is named only when the stack's record or the descriptor names one,
 * and a page to open only when the service answers.
 */
export type ServiceStatus = components['schemas']['ServiceStatus'];

/**
 * The launcher's own stored sign-in for a stack (xynolog login), never
 * Desktop's. No token is in it.
 */
export type Session = components['schemas']['Session'];

/**
 * A participant opened a live connection to this KB — an SSE stream on
 * /bus/subscribe. Presence is CONNECTION lifecycle, not login: a token can be
 * minted and sit unused, so what this reports is that someone is WATCHING. One
 * person with two tabs produces two of these, which is why connectionId is
 * required — the DID alone cannot tell two connections apart, and a consumer
 * that counts DIDs will undercount viewers.
 */
export type SessionJoinedEvent = components['schemas']['SessionJoinedEvent'];

/**
 * A participant's live connection to this KB ended — the SSE stream aborted.
 * Carries the same connectionId as the session:joined that opened it, so a
 * consumer tracking who is present can retire the right connection rather than
 * assuming one per participant.
 */
export type SessionLeftEvent = components['schemas']['SessionLeftEvent'];

/**
 * definitions/tables/session/oauth.ml: the clients a Xynolog client signs in to
 * the issuer as, and the scope every sign-in asks for.
 */
export type SessionOauth = components['schemas']['SessionOauth'];

/** One setting the launcher keeps, as xynolog settings shows it. */
export type Setting = components['schemas']['Setting'];

/**
 * One value of a setting, and where it came from, as xynolog settings shows it.
 * A secret's value is never one: a secret setting shows where the value is
 * kept.
 */
export type SettingLine = components['schemas']['SettingLine'];

/** settings.get's params. */
export type SettingsGetParams = components['schemas']['SettingsGetParams'];

/** Emitted when the hover delay setting changes */
export type SettingsHoverDelayChangedEvent =
  components['schemas']['SettingsHoverDelayChangedEvent'];

/** settings.list's params. */
export type SettingsListParams = components['schemas']['SettingsListParams'];

/**
 * Every setting the launcher keeps: the machine's, then the knowledge base's.
 */
export type SettingsListResult = components['schemas']['SettingsListResult'];

/** Emitted when the UI locale setting changes */
export type SettingsLocaleChangedEvent =
  components['schemas']['SettingsLocaleChangedEvent'];

/** settings.path's params. */
export type SettingsPathParams = components['schemas']['SettingsPathParams'];

/**
 * Where a machine document is. When there is none, it is written from the
 * launcher's catalog first, as a start writes it; one that does not hold is
 * refused, as a start refuses it.
 */
export type SettingsPathResult = components['schemas']['SettingsPathResult'];

/** settings.set's params. */
export type SettingsSetParams = components['schemas']['SettingsSetParams'];

/** Emitted when the UI theme setting changes */
export type SettingsThemeChangedEvent =
  components['schemas']['SettingsThemeChangedEvent'];

/** settings.unset's params. */
export type SettingsUnsetParams = components['schemas']['SettingsUnsetParams'];

/**
 * definitions/tables/sign_in_store/names.ml: the names of the store's files in
 * the state home, and where on its lock a Windows writer locks.
 */
export type SignInStoreNames = components['schemas']['SignInStoreNames'];

/**
 * definitions/tables/sign_in_store/owner_only.ml: how a writer keeps a
 * directory and a file to its owner.
 */
export type SignInStoreOwnerOnly =
  components['schemas']['SignInStoreOwnerOnly'];

/**
 * The payload of `smelt:settled`: the Smelter's decision for one resource's
 * content, keyed by the checksum of the bytes it inspected. `indexed`: the
 * content is in the vector index. `skipped`: it declined, and `reason` says
 * why.
 */
export type SmeltSettled = components['schemas']['SmeltSettled'];

/**
 * The two numbers a text is cut by before it is embedded, both in tokens, a
 * token being taken as four code points.
 */
export type SmelterChunking = components['schemas']['SmelterChunking'];

/**
 * Everything a Smelter reads at boot: nothing in it is defaulted by the
 * Smelter. Whoever starts a Smelter writes it, from the knowledge base's stack
 * documents, and the Smelter reads it from the path its `--config` flag names.
 * This schema is the contract, and a Smelter needs no launcher. Started without
 * `--config`, or with a path that names no file, the Smelter refuses to start
 * and says which. No secret is a value here: an embedding provider's key is
 * named by the environment variable that holds it, and the Smelter's own
 * service account is `XYNOLOG_OIDC_CLIENT_ID` and `XYNOLOG_OIDC_CLIENT_SECRET`
 * in its environment. A document that is not this schema's is refused at boot,
 * by its first fault (definitions/tables/service_environment/boot_refusals.ml's
 * `invalid`).
 */
export type SmelterConfig = components['schemas']['SmelterConfig'];

/**
 * The Smelter's health answer (SMELTER.md § Health): seven members, each from
 * what the Smelter holds, for it asks nothing of the gateway, its embedding
 * provider or its vector database to answer. `status` is `ok` whenever it
 * answers, and says what else is so in the members beside it.
 */
export type SmelterHealth = components['schemas']['SmelterHealth'];

/**
 * What a Smelter's reconcile came to (SMELTER.md § Reconcile), as its health
 * reports a pass that is done (SmelterHealth's `reconcile.summary`). The first
 * four add up to how many resources it set out to index, less any whose
 * indexing was no longer wanted when its turn came.
 */
export type SmelterReconcileSummary =
  components['schemas']['SmelterReconcileSummary'];

export type SpecificResource = components['schemas']['SpecificResource'];

/**
 * The group and version of Xynolog's kinds. The group names who defines a kind,
 * under the domain the knowledge bases' DIDs use; which knowledge base a
 * document is about is said inside it.
 */
export type StackApiVersion = components['schemas']['StackApiVersion'];

/**
 * A knowledge base's record and the services that keep it: the Gateway, the
 * Dispatcher, the Archivist, and the broker between them. They live and die
 * with the knowledge base.
 */
export type StackKnowledgeBase = components['schemas']['StackKnowledgeBase'];

/**
 * stack.start's params: what xynolog start takes, but its help and its
 * narration switches.
 */
export type StackStartParams = components['schemas']['StackStartParams'];

/**
 * A start that ran to its end: the stack as status reads it afterwards. A start
 * that failed is an error, whatever it started before it did; its progress
 * lines say what it did.
 */
export type StackStartResult = components['schemas']['StackStartResult'];

/** stack.stop's params: what xynolog stop takes, but its help. */
export type StackStopParams = components['schemas']['StackStopParams'];

/**
 * A stop that ran to its end: what status reads afterwards. A stop that failed
 * is an error.
 */
export type StackStopResult = components['schemas']['StackStopResult'];

export type StatusResponse = components['schemas']['StatusResponse'];

/** status.snapshot's params. */
export type StatusSnapshotParams =
  components['schemas']['StatusSnapshotParams'];

/**
 * What xynolog status reports: each knowledge base with its own services, and
 * each service the knowledge bases share, once, with the knowledge bases it
 * serves.
 */
export type StatusSnapshotResult =
  components['schemas']['StatusSnapshotResult'];

/**
 * One part of the left side of a rule of the Steward's, or of a way for a word
 * of the rules to be so: that a word is so of some variables, or that it is
 * not.
 */
export type StewardRulePart = components['schemas']['StewardRulePart'];

/**
 * One entry of the storage-uri index: `storageUri` of
 * definitions/tables/archivist/derived.ml. It answers which resource holds the
 * file at a place in the working tree, as its display or as another of its
 * representations. Written as JSON indented by two spaces, `uri` first.
 */
export type StorageUriEntry = components['schemas']['StorageUriEntry'];

/**
 * A persisted domain event with metadata. Flat shape — event fields and
 * metadata are peers.
 */
export type StoredEventResponse = components['schemas']['StoredEventResponse'];

/**
 * Base MIME types (no parameters) admitted by Xynolog. Membership is the
 * create/yield gate — every member is storable, nameable, and uploadable. What
 * more the system can do with a type (render, annotate, extract text, author)
 * is curated per type in @xynolog/core's media-type registry, which is keyed by
 * this enum.
 */
export type SupportedMediaType = components['schemas']['SupportedMediaType'];

export type SvgSelector = components['schemas']['SvgSelector'];

/**
 * What a state home differs by (definitions/schemas/sign_in_store/README.md):
 * macOS, Windows, and every other system.
 */
export type System = components['schemas']['System'];

/**
 * A single category within a tag schema (e.g. 'Issue' in IRAC, 'distinguished'
 * in legal-citation-treatment). Each category carries methodology-bound
 * semantics: a name, a description, and examples used in the LLM prompt.
 */
export type TagCategory = components['schemas']['TagCategory'];

/**
 * A structural-analysis schema (e.g. legal-irac, scientific-imrad,
 * argument-toulmin). Defines a methodology framework as an id, name,
 * description, domain hint, and an ordered list of categories. KBs and their
 * skills register schemas with the runtime registry via
 * `frame.addTagSchema(...)` at session start.
 */
export type TagSchema = components['schemas']['TagSchema'];

/**
 * Payload for frame:tag-schema-added domain event, in the vocabulary's stream:
 * no resourceId, and its fan-out is global to the KB.
 */
export type TagSchemaAddedPayload =
  components['schemas']['TagSchemaAddedPayload'];

/**
 * The knowledge base's tag schemas: `tagSchemas` of
 * definitions/tables/archivist/derived.ml, the sum of the
 * `frame:tag-schema-added` events. Written as JSON indented by two spaces.
 */
export type TagSchemasProjection =
  components['schemas']['TagSchemasProjection'];

/**
 * What a tagging job takes: passages of the resource are marked with categories
 * of one tag schema.
 */
export type TaggingJobParams = components['schemas']['TaggingJobParams'];

/**
 * Which knowledge base an operation acts on: a local clone's stack, or a
 * codespace's. The launcher resolves it as the command line resolves --root and
 * --repo, and refuses a choice it would have to guess.
 */
export type Target = components['schemas']['Target'];

export type TextPositionSelector =
  components['schemas']['TextPositionSelector'];

export type TextQuoteSelector = components['schemas']['TextQuoteSelector'];

export type TextualBody = components['schemas']['TextualBody'];

/** A model's call of a tool: which tool, and with what. */
export type ToolCall = components['schemas']['ToolCall'];

/** A tool call of a run, with what became of it. */
export type ToolCallMade = components['schemas']['ToolCallMade'];

/**
 * What became of a tool call: the tool `returned`, it `failed`, or the person
 * `declined` the call, so that it was never made.
 */
export type ToolCallOutcome = components['schemas']['ToolCallOutcome'];

/**
 * What became of a tool call, and what the model was told, as the
 * conversation's log recorded it.
 */
export type ToolCallResult = components['schemas']['ToolCallResult'];

/** The tools a model called at once in a run, and what it said beside them. */
export type ToolCallsMade = components['schemas']['ToolCallsMade'];

/**
 * Payload for conversation:tool-returned domain event: what became of one tool
 * call, and what the model was told.
 */
export type ToolReturnedPayload = components['schemas']['ToolReturnedPayload'];

/**
 * Payload for conversation:tools-called domain event: a model called tools, all
 * at once. It is recorded before any of them is run.
 */
export type ToolsCalledPayload = components['schemas']['ToolsCalledPayload'];

/**
 * A W3C trace context, as a relayed frame's trace field carries it
 * (definitions/tables/bus/registry.ml `trace`) and a held job states it as its
 * `trace`: the trace a frame was sent under, so its reader's work is recorded
 * in the same trace.
 */
export type TraceCarrier = components['schemas']['TraceCarrier'];

/**
 * Payload for yield:turn-added domain event: a message joined a conversation.
 */
export type TurnAddedPayload = components['schemas']['TurnAddedPayload'];

/**
 * A turn's id, which is its own within its conversation. 1 to 128 of the
 * letters `A`–`Z` and `a`–`z`, the digits, `_` and `-`. Whoever adds the turn
 * chooses it, and sends it again with every attempt at that turn.
 */
export type TurnId = components['schemas']['TurnId'];

/**
 * The furthest a single unit got, and what it had counted when it got there. A
 * unit left partway is resumed from its cursor rather than redone. A finished
 * unit keeps its cursor: `next` at the length of the text, `size` the size its
 * last piece was cut at, and its final `found`, `emitted` and `errors`, so that
 * an attempt that skips the unit still counts it. A cursor never says a unit is
 * finished, wherever it stands: `completedUnits` does. A unit is an entity type
 * for a linking job, a category for a tagging job, and the job's own motivation
 * for every other — which is why a unit-grain checkpoint alone is too coarse:
 * those three have exactly one unit, so nothing could be recorded until the
 * whole document was done.
 *
 * MERGE IS MONOTONE PER UNIT, not a union. `completedUnits` is a set and
 * converges under concurrent snapshots because a set only grows; a cursor
 * converges only if a stale snapshot can never move it backward.
 *
 * IT CARRIES THE UNIT'S RUNNING TALLIES TOO, and they are required. A resumed
 * unit counts only the chunks it actually runs, so without them a retry's
 * terminal record reports the remainder of the document as if it were the whole
 * — measured at a `found` of 19 where the document yielded 25. The position and
 * the tallies are ONE observation of the same committed chunk; splitting them
 * would let a resume take the saving and still report a number nobody can
 * trust.
 */
export type UnitCursor = components['schemas']['UnitCursor'];

export type UpdateAnnotationBodyRequest =
  components['schemas']['UpdateAnnotationBodyRequest'];

/**
 * A sign-in waits for a person: open the verification page and enter the code.
 * The code is sent here and nowhere else — in no progress line, no log record
 * and no diagnostic.
 */
export type UserAction = components['schemas']['UserAction'];

/**
 * The identity of whoever did something, a person or a software agent alike: a
 * DID (`did:web:<domain>:users:<subject>`,
 * `did:web:<domain>:agents:<subject>`), with no whitespace in it. Never a name,
 * an address, or a row in a table. What follows `did:` is not constrained
 * further: a subject is the issuer's, percent-encoded, and that encoding leaves
 * some punctuation as it is.
 */
export type UserId = components['schemas']['UserId'];

/**
 * The authenticated principal, as this knowledge base names it.
 *
 * The `did` is the identity: it is what the bus stamps on every event, what
 * resource creation is attributed to, and what a client must compare against to
 * recognise its own work in the data. It is the only identifier: a row id would
 * appear nowhere else in the system and correlate with nothing.
 *
 * The remaining fields exist to be displayed, and all of them come from the
 * token's own claims.
 */
export type UserResponse = components['schemas']['UserResponse'];

/**
 * The vector store the launcher runs for the knowledge bases on a machine, each
 * knowledge base's index in collections of its own. It belongs to no knowledge
 * base, so its document is kept in the launcher's state home, in
 * `stack/vectors.yaml`, not in a knowledge base's repository. A knowledge base
 * keeps its index in it by naming `shared` at `spec.vectors`.
 */
export type VectorStore = components['schemas']['VectorStore'];

/**
 * The vector index a service writes or searches, and what that kind of index
 * needs to be reached: one of the kinds `xynolog-vectors` has a store for, told
 * apart by `type`.
 */
export type VectorsConfig = components['schemas']['VectorsConfig'];

/**
 * An embedding model served by Voyage AI. No service has been run against
 * Voyage itself.
 */
export type VoyageEmbeddingConfig =
  components['schemas']['VoyageEmbeddingConfig'];

/**
 * The payload of `weave:applied`: the Weaver has applied a resource's events to
 * the graph up to this sequence number. Emitted after applying an event, or a
 * batch's last event.
 */
export type WeaveApplied = components['schemas']['WeaveApplied'];

/**
 * Bus command to rebuild the graph projection from the event log — the whole
 * graph when resourceId is absent, one resource when present. Served by the
 * Weaver; replaces direct rebuild access, which does not survive the Weaver's
 * container split.
 */
export type WeaveRebuildCommand = components['schemas']['WeaveRebuildCommand'];

/**
 * Everything a Weaver reads at boot: nothing in it is defaulted by the Weaver.
 * The launcher writes it for the Weaver it starts, from the knowledge base's
 * stack documents, and the Weaver reads it from the path its `--config` flag
 * names (its image passes `/etc/xynolog/weaver.json`). Whoever starts a Weaver
 * another way writes the same document: this schema is the contract, and a
 * Weaver needs no launcher. Started without `--config`, or with a path that
 * names no file, the Weaver refuses to start and says which. No secret is a
 * value here: the graph database's password is named by the environment
 * variable that holds it, and the Weaver's own service account is
 * `XYNOLOG_OIDC_CLIENT_ID` and `XYNOLOG_OIDC_CLIENT_SECRET` in its environment.
 * A document that is not this schema's is refused at boot, by its first fault
 * (definitions/tables/service_environment/boot_refusals.ml's `invalid`).
 */
export type WeaverConfig = components['schemas']['WeaverConfig'];

/**
 * The Weaver's health answer (WEAVER.md § Health). `status` is `ok` whenever
 * the Weaver answers: it says nothing of whether the Weaver can reach the
 * gateway or the graph.
 */
export type WeaverHealth = components['schemas']['WeaverHealth'];

/** The job an engine holds: which it is, of what type, and since when. */
export type WorkerActiveJob = components['schemas']['WorkerActiveJob'];

/**
 * Everything a worker reads at boot: nothing in it is defaulted by the worker.
 * The launcher writes one for each worker of the machine, from the knowledge
 * bases that worker is switched on for: each local one as its start places it,
 * from its stack documents, and each added by `xynolog worker kb add`. The
 * models are the worker's own where the machine defines it, and the knowledge
 * base's where that does. The worker reads it from the path its `--config` flag
 * names (its image passes `/etc/xynolog/worker.json`). Whoever starts a worker
 * another way writes the same document: this schema is the contract, and a
 * worker needs no launcher. Started without `--config`, or with a path that
 * names no file, the worker refuses to start and says which. No secret is a
 * value here: a provider's key is named by the environment variable that holds
 * it, and the key the worker signs in with at every knowledge base is
 * `XYNOLOG_OIDC_CLIENT_KEY` in its environment, an RSA private key; each
 * knowledge base names the client that holds its public half there. A document
 * that is not this schema's is refused at boot, by its first fault
 * (definitions/tables/service_environment/boot_refusals.ml's `invalid`).
 */
export type WorkerConfig = components['schemas']['WorkerConfig'];

/**
 * One engine a worker runs: a model, or the programs that read files for their
 * text. The two share no member: an entry that states `reads` is one that reads
 * files, and any other has a model.
 */
export type WorkerEngineConfig = components['schemas']['WorkerEngineConfig'];

/**
 * One engine at one knowledge base: which it is, the jobs it claims, and what
 * its claims can say of themselves (WORKER-CONTRACT V1).
 */
export type WorkerEngineHealth = components['schemas']['WorkerEngineHealth'];

/**
 * The Worker service's health answer (WORKER-SERVICE H1). It answers only once
 * a knowledge base of its document is confirmed, so a 200 means it is working
 * somewhere.
 */
export type WorkerHealth = components['schemas']['WorkerHealth'];

/**
 * What one worker of this machine is to one knowledge base: whether it is
 * switched on there, and the models it does the jobs with.
 */
export type WorkerKnowledgeBase = components['schemas']['WorkerKnowledgeBase'];

/**
 * One knowledge base a worker does jobs for: which it is, where its gateway is,
 * the account the worker signs in as there, and the engines it offers it. The
 * worker signs in, confirms the knowledge base and claims at each knowledge
 * base apart from every other.
 */
export type WorkerKnowledgeBaseConfig =
  components['schemas']['WorkerKnowledgeBaseConfig'];

/**
 * One knowledge base the worker serves, as its health says it. `did` and
 * `engines` are there while it is `working`, and only then.
 */
export type WorkerKnowledgeBaseHealth =
  components['schemas']['WorkerKnowledgeBaseHealth'];

/**
 * An engine a worker runs that has a model: which it is, the jobs the worker
 * claims to do with it, and where its provider is reached.
 */
export type WorkerModelEngineConfig =
  components['schemas']['WorkerModelEngineConfig'];

/**
 * The workers that do knowledge bases' jobs on one machine: how each runs, and
 * those the machine itself provides. They are shared, not any knowledge base's,
 * so their document is kept in the launcher's state home, in
 * `stack/workers.yaml`, not in a knowledge base's repository. A knowledge
 * base's Inference documents define the others: `local`, which does its jobs
 * with the one its stack starts on, and one for each other document that gives
 * a job an engine and whose name a worker can have, called by that name. Each
 * worker is a process and an account of its own, and serves the knowledge bases
 * it is switched on for. A worker needs only the Gateway, and an account of its
 * own at each knowledge base's issuer.
 */
export type WorkerPool = components['schemas']['WorkerPool'];

/**
 * An engine a worker runs that reads files for their text, with the programs
 * its image carries. It has no model, and so no provider, address or key
 * (`contract/WORKER-SERVICE.md` § Giving a resource its text).
 */
export type WorkerReaderEngineConfig =
  components['schemas']['WorkerReaderEngineConfig'];

/**
 * workers.add's params: a worker's name, and the models it is given. The
 * launcher writes both into this machine's WorkerPool document, where a person
 * can change them.
 */
export type WorkersAddParams = components['schemas']['WorkersAddParams'];

/** workers.give's params. */
export type WorkersGiveParams = components['schemas']['WorkersGiveParams'];

/** workers.list's params. */
export type WorkersListParams = components['schemas']['WorkersListParams'];

/**
 * The workers this machine can run: those its WorkerPool document states, and
 * those the knowledge bases registered here define.
 */
export type WorkersListResult = components['schemas']['WorkersListResult'];

/** workers.remove's params. */
export type WorkersRemoveParams = components['schemas']['WorkersRemoveParams'];

/** workers.withdraw's params. */
export type WorkersWithdrawParams =
  components['schemas']['WorkersWithdrawParams'];

/**
 * A knowledge base's operational readings from Collector metrics.
 * Request-tracking occupancy and queue depth are current gauges; completed and
 * failed are the workers' counters, each since its own process started. Missing
 * readings are unknown, never zero.
 */
export type WorkloadStatus = components['schemas']['WorkloadStatus'];

/**
 * Bus command to add a turn whose message is a resource the knowledge base
 * already holds. A message that is not there yet is uploaded with its turn, at
 * `PUT /conversations/{conversationId}/turns/{turnId}`.
 */
export type YieldAddTurnCommand = components['schemas']['YieldAddTurnCommand'];

/**
 * Bus command to create a cloned resource from a clone token. The copy's bytes
 * are a file of the working tree BEFORE this command is emitted, because bytes
 * never travel over the bus — the command carries the storage coordinates,
 * never content. A copy whose bytes are uploaded is made by the upload, which
 * carries the token.
 */
export type YieldCloneCreateCommand =
  components['schemas']['YieldCloneCreateCommand'];

/** Success response after creating a cloned resource. */
export type YieldCloneCreated = components['schemas']['YieldCloneCreated'];

/**
 * Command: take a clone's file, which is in the working tree already, into the
 * record and append `yield:cloned`.
 *
 * The INNER half of the clone flow. `yield:clone-create` reaches the
 * CloneTokenManager, which alone can validate the token and read the source's
 * entity types; it then emits this so the Stower — the only appendEvent caller
 * — writes the domain event.
 *
 * Distinct from `yield:create` because a clone is a distinct operation, not a
 * creation with an extra field. It REQUIRES a parent, and that requirement is
 * what a separate command expresses: an optional `parentResourceId` on the
 * create command could not say that a clone without a parent is not a clone.
 * `ResourceClonedPayload` requires it for the same reason.
 *
 * Generated resources are NOT clones: they carry provenance in `generatedFrom`
 * and stay on `yield:create`.
 */
export type YieldClonePersistCommand =
  components['schemas']['YieldClonePersistCommand'];

/**
 * Success reply after cloning a resource, matched to the originating command by
 * correlationId.
 */
export type YieldClonePersistOk = components['schemas']['YieldClonePersistOk'];

/** Bus command to request cloning a resource using a clone token. */
export type YieldCloneResourceRequest =
  components['schemas']['YieldCloneResourceRequest'];

/** Bus command to request a clone token for a resource. */
export type YieldCloneTokenRequest =
  components['schemas']['YieldCloneTokenRequest'];

/**
 * Bus command to create a yielded resource in the knowledge base. Who made it
 * and who asked for it are never sent: the knowledge base derives `generator`,
 * `creator` and `wasAttributedTo` from the verified emitter and the cited job.
 */
export type YieldCreateCommand = components['schemas']['YieldCreateCommand'];

/**
 * Success reply after creating a yielded resource, matched to the originating
 * command by correlationId.
 */
export type YieldCreateOk = components['schemas']['YieldCreateOk'];

/**
 * A `yield` job, which makes what its `params` say it `yields`. One that yields
 * an anchored text names the resource whose text it is, in `resourceId`. One
 * that yields a resource names none: it is about the resource its context
 * focuses on, which the Dispatcher reads from `params.context.focus`.
 */
export type YieldJobDescription = components['schemas']['YieldJobDescription'];

/**
 * What a `yield` job that yields a resource reports when it has made it. Which
 * resource that is, is no part of it: the record says that.
 */
export type YieldJobDone = components['schemas']['YieldJobDone'];

/**
 * `yield` jobs that yield one thing: a resource, or the anchored text of a file
 * of one media type.
 */
export type YieldJobFilter = components['schemas']['YieldJobFilter'];

/** The parameters of a `yield` job, told apart by what it `yields`. */
export type YieldJobParams = components['schemas']['YieldJobParams'];

/**
 * What a `yield` job is asked to make, as everybody is told it, told apart by
 * what it `yields`: all of its parameters but the `context` a resource is made
 * from.
 */
export type YieldJobRequest = components['schemas']['YieldJobRequest'];

/**
 * What the holder of a `yield` job says of it once it is done: how its resource
 * was written, what became of the anchored text it was to add, or a decline.
 * None names its kind: each is told by what it alone carries, a decline by
 * `declined`.
 */
export type YieldJobResult = components['schemas']['YieldJobResult'];

/** Bus command to record new bytes of a resource's display. */
export type YieldUpdateCommand = components['schemas']['YieldUpdateCommand'];

/**
 * Success reply after updating a yielded resource, matched to the originating
 * command by correlationId.
 */
export type YieldUpdateOk = components['schemas']['YieldUpdateOk'];

/** The resource a yield command wrote, by its id. */
export type YieldedResource = components['schemas']['YieldedResource'];

/**
 * How a quoted selection was found in a text. Which word a span is found by is
 * reconcile's rule (definitions/tables/annotations/reconcile_cases.ml).
 */
export type AnchorMethod = records['AnchorMethod'];

/**
 * What starting an authorization-code grant is told: the knowledge base to sign
 * in to, where the issuer sends the person back, and, re-authenticating, which
 * registered knowledge base it is and what the person believed they chose.
 */
export type BeginAuthorizationOptions = records['BeginAuthorizationOptions'];

/**
 * Where a live query's key stands (contract/CACHE-SEMANTICS.md): pending, with
 * no value yet; ready, with a stored value; or failed, a value-less key's
 * failure, which is an emission and not the stream's end.
 */
export type CacheStatus = records['CacheStatus'];

/**
 * A channel of the bus, by its name: each of
 * definitions/tables/bus/registry.ml's channels, in its order. Which a channel
 * is decides what it carries.
 */
export type ChannelName = records['ChannelName'];

/**
 * How long a worker's claims wait for what they wait on. A wait left out is
 * definitions/tables/client/timing.ml's of the same name.
 */
export type ClaimOptions = records['ClaimOptions'];

/**
 * A claim refused for a reason other than that nothing is pending, which is no
 * fault: what a worker's claims say on `refused` (contract/WORKER-CONTRACT.md §
 * Claiming). A `bus.not-registered` is none of these either: the client
 * registers its workers again, and claims again.
 */
export type ClaimRefusal = records['ClaimRefusal'];

/**
 * Who the knowledge base at an address says it is, asked with a token just
 * issued, before any entry is made for it.
 */
export type ConnectionIdentity = records['ConnectionIdentity'];

/**
 * What creating a resource from a clone token is told: the token, the clone's
 * name and text, where its text goes, what it was made with, and whether the
 * source is archived once the clone exists.
 */
export type CreateFromTokenOptions = records['CreateFromTokenOptions'];

/**
 * Why a delegated job's follower ended without its result: how the job ended
 * (`job`, contract/JOBS.md § Following a job), or why a request of the follower
 * failed (`busRequest`, `transport`). Each SDK's errors of those vocabularies
 * carry it, as each states them.
 */
export type DelegationFailureCode = records['DelegationFailureCode'];

/**
 * What a device-authorization grant (RFC 8628) shows the person signing in: the
 * code they enter, and where.
 */
export type DeviceCode = records['DeviceCode'];

/**
 * One of the knowledge base's engines as a client joins it: the entry
 * `browse:engines-result` names, with the inference limits the service holding
 * its credentials reported. A client asks each such service for its limits; an
 * engine no service reported has no `limits`.
 */
export type EngineWithLimits = records['EngineWithLimits'];

/**
 * What a frame carries beside its channel and its payload, as an emitter gives
 * it: BusFrame's correlation id, and the scope it is published on, each absent
 * when the frame carries none.
 */
export type Envelope = records['Envelope'];

/**
 * What a person believed they were signing in to: the did and the name of the
 * row they clicked, or of the entry they signed in to again.
 */
export type Expected = records['Expected'];

/**
 * The first fault a value has as its schema allows: where it is, and why
 * (contract/TRANSPORT-CONTRACT.md § Identity). What a refusal of a frame, a
 * payload or an answer names.
 */
export type Fault = records['Fault'];

/**
 * A frame refused, given to its readers in its place: by its transport, for its
 * first fault as BusFrame, or by its channel's typed read, for its payload's
 * first fault as its channel's (contract/TRANSPORT-CONTRACT.md § Frames). A
 * transport's own, never on the wire.
 */
export type FrameRefusal = records['FrameRefusal'];

/**
 * Why a reader refused a frame, for its first fault: `lacks`, a member it
 * lacks; `malformed`, a member that is not of its shape. A reader's rule
 * (definitions/tables/bus/frame_cases.ml).
 */
export type FrameRefusalReason = records['FrameRefusalReason'];

/**
 * What gathering the context of a resource is told beside the resource:
 * GatherResourceRequestOptions, each member of which a caller may leave out.
 * definitions/tables/client/surface.ml's `gather.resource` cases state what is
 * sent for one left out.
 */
export type GatherResourceOptions = records['GatherResourceOptions'];

/**
 * The job a worker holds, as its claim hands it: read from the job that
 * `job:claimed` carries, its attempt, its metadata's id, type, units, cursors
 * and retries, and its params, with the resource they name and with the
 * `context` that stands beside a job that yields a resource. A unit the job has
 * not reached is no member of `completedUnits` and no key of `unitCursors`.
 */
export type HeldJobRecord = records['HeldJobRecord'];

/**
 * A held job that showed no activity for `heldJobStallMs`
 * (contract/WORKER-CONTRACT.md V2): what a worker's claims say on `stalled`.
 * What its host does then is the host's.
 */
export type HeldJobStall = records['HeldJobStall'];

/** The tokens an issuer issued at the end of a sign-in. */
export type IssuedTokens = records['IssuedTokens'];

/**
 * What a held job states when it checkpoints (`job:checkpoint`,
 * contract/JOBS.md § Checkpoints): the units finished, and the furthest each
 * unit begun got.
 */
export type JobCheckpoint = records['JobCheckpoint'];

/**
 * What an attempt that failed states beside its error: what it had reached, and
 * the failure's class when its holder knows it.
 */
export type JobFailure = records['JobFailure'];

/**
 * What whoever gives a job back states they had reached: the units finished,
 * and the furthest each unit begun got.
 */
export type JobReached = records['JobReached'];

/**
 * A different knowledge base answers at a registered address. Both dids,
 * because neither alone says what to do: a person has to recognise which
 * knowledge base they registered and which one answers. What the session's
 * signals raise (definitions/tables/client/surface.ml's `sessionSignals`).
 */
export type KbIdentityConflict = records['KbIdentityConflict'];

/** What reading the active knowledge base against its entry concluded. */
export type KbReadKind = records['KbReadKind'];

/**
 * What a knowledge base said when it was asked to describe itself, read against
 * the entry it was asked as.
 */
export type KbReadVerdict = records['KbReadVerdict'];

/**
 * What the credential stored for a knowledge base says, read without asking
 * anyone: `authenticated`, a token is stored and has not expired; `expired`, a
 * token is stored and has expired; `signed-out`, nothing is stored.
 */
export type KbSessionStatus = records['KbSessionStatus'];

/**
 * What writing an annotation is handed: the annotation, and the job it is for,
 * where it is for one. MarkCreateRequest is the message that is sent of it,
 * with the job beside the annotation and not in it.
 */
export type MarkAnnotationRequest = records['MarkAnnotationRequest'];

/**
 * Which looser search found a quoted selection, stated of a span whose
 * `anchorMethod` is `fuzzy-match` and only then. Which search finds it is
 * reconcile's rule (definitions/tables/annotations/reconcile_cases.ml).
 */
export type MatchQuality = records['MatchQuality'];

/**
 * What a search for what a reference could refer to is told beside the
 * reference and its context: MatchSearchRequest's other members.
 * definitions/tables/client/surface.ml's `match.search` cases state what is
 * sent for one left out.
 */
export type MatchSearchOptions = records['MatchSearchOptions'];

/**
 * An address that opens one file of a resource by itself, for what is given an
 * address and nothing else: an image, a media player, a download link
 * (contract/TRANSPORT-HTTP.md, An address that opens one file).
 */
export type MediaUrl = records['MediaUrl'];

/**
 * A request/reply operation of the bus, by its request channel: each of
 * definitions/tables/bus/registry.ml's operations, in its order. Which an
 * operation is decides what its request, its result and its failure carry.
 */
export type OperationName = records['OperationName'];

/**
 * A rectangle on a page of a PDF, in PDF points from the page's bottom-left
 * corner, y increasing upward: what the value of a PDF's FragmentSelector
 * names. RFC 3778, whose parameters that value has, measures from the top left
 * corner instead.
 */
export type PdfCoordinate = records['PdfCoordinate'];

/**
 * The annotation a mark state unit is composing, from the selection a request
 * asked for, until it is submitted or cancelled.
 */
export type PendingAnnotation = records['PendingAnnotation'];

/**
 * What a sign-in by a page redirect remembers across the trip to the issuer and
 * back: the verifier and the state the issuer's response must match, where the
 * person was connecting, what they believed they were connecting to, and the
 * issuer's endpoints, so its completion asks nothing twice.
 */
export type PendingAuthorization = records['PendingAuthorization'];

/**
 * A request was refused for lack of permission. What the session's signals
 * raise (definitions/tables/client/surface.ml's `sessionSignals`).
 */
export type PermissionDenied = records['PermissionDenied'];

/**
 * Words of a text, as a selection quotes them: the words themselves, and maybe
 * the text just before and just after them, which tell apart the places they
 * occur.
 */
export type QuotedText = records['QuotedText'];

/**
 * Where a quoted selection was found in a text, and how it was found, told
 * apart by `anchorMethod`, one of AnchorMethod's words: a fuzzy match also
 * names its search, `matchQuality`, and no other states one.
 */
export type ReconciledSpan = records['ReconciledSpan'];

/**
 * What a reading of what refers to a resource is told beside the resource:
 * GatherReferencedByRequest's other members.
 * definitions/tables/client/surface.ml's `gather.referencedBy` cases state what
 * is sent for one left out.
 */
export type ReferencedByFilters = records['ReferencedByFilters'];

/**
 * Why a request of a client failed: a live query, a cache's load, or a read
 * asked afresh. A request over the bus fails with a code of `busRequest`; one
 * its transport could not carry, or one over HTTP, with a code of `transport`.
 * Each SDK's errors of those two vocabularies carry it, as each states them.
 */
export type RequestFailureCode = records['RequestFailureCode'];

/**
 * A resource's bytes as the content transport answers them, whole, with the
 * media type it answered with.
 */
export type ResourceRepresentation = records['ResourceRepresentation'];

/**
 * What a text search for resources is told beside its text:
 * MatchResourcesRequest's other members. definitions/tables/client/surface.ml's
 * `match.resources` cases state what is sent for one left out.
 */
export type ResourceSearchFilters = records['ResourceSearchFilters'];

/**
 * A channel a resource's scope carries, by its name: each of
 * definitions/tables/bus/registry.ml's channels that its `audience.scoped`
 * lists, in the registry's order. One is read for a resource.
 */
export type ScopedChannelName = records['ScopedChannelName'];

/**
 * Why a session ended: `expired`, the issuer refused to renew its token;
 * `refused`, the gateway refused a token its issuer had just issued.
 */
export type SessionEndReason = records['SessionEndReason'];

/**
 * A session ended, and why. What the session's signals raise
 * (definitions/tables/client/surface.ml's `sessionSignals`).
 */
export type SessionEnded = records['SessionEnded'];

/**
 * The entry a sign-in landed on, and what the person believed, so a host can
 * set the two against each other and say when they differ. The sign-in stands
 * either way: the knowledge base that answered is the one reached.
 */
export type SignInOutcome = records['SignInOutcome'];

/**
 * What a completed sign-in learned, as a registry is handed it to record: where
 * it was, who the knowledge base there says it is, the tokens, and what the
 * person believed they were signing in to.
 */
export type SignedIn = records['SignedIn'];

/**
 * What is kept of a sign-in: the tokens an issuer issued, the client they were
 * issued to, and the issuer's endpoints a renewal and a sign-out need, learned
 * once at sign-in so no session asks again. TOKENS, never a password. A stored
 * value that lacks a member it requires is no session.
 */
export type StoredSession = records['StoredSession'];

/**
 * What checking one open resource against its knowledge base concluded. `gone`
 * is the only verdict that closes it, and it means the knowledge base said the
 * resource does not exist, not that the check failed: a failed transport, a
 * timeout and a peer that is down are each `unknown`, and an unknown resource
 * stays open.
 */
export type TabCheck = records['TabCheck'];

/** What checking an open resource against its knowledge base concluded. */
export type TabVerdict = records['TabVerdict'];

/**
 * A span of a text: the code points from `start` up to but not including `end`,
 * the words they are, and maybe the text just before and just after them.
 */
export type TextSpan = records['TextSpan'];

/**
 * A channel no resource's scope carries, by its name: each of
 * definitions/tables/bus/registry.ml's channels that its `audience.scoped` does
 * not list, in the registry's order. One is read for no resource.
 */
export type UnscopedChannelName = records['UnscopedChannelName'];

/**
 * What an upload reports as it goes, told apart by `phase`: that it began, with
 * its size when its ByteSource states one, then the bytes sent so far, then the
 * resource they are of. An upload of several files reports them as one: its
 * size is all of theirs, stated when every ByteSource states its own. An upload
 * with a source that states no length reports none: a size it made up would be
 * a size the caller could not tell from a true one.
 */
export type UploadProgress = records['UploadProgress'];

/**
 * What a worker can say of itself at any moment (contract/WORKER-CONTRACT.md
 * V1): what a worker's claims hand it as `vitals`, and what the worker service
 * answers of each engine beside the engine and its jobs
 * (definitions/schemas/worker/worker_engine_health.ml).
 */
export type WorkerVitals = records['WorkerVitals'];

/**
 * A frame delivered on a channel, its payload a P, what the channel carries:
 * with its envelope, who emitted it and the trace its reader's work continues,
 * each absent where there is none.
 */
export type Delivered<P> = {
  /** The frame's payload, as its channel's typed read gives it. */
  payload: P;
  /**
   * The request this frame answers. Present on correlated replies; absent
   * otherwise.
   */
  correlationId?: string;
  /** The resource scope it was published on; absent when it names none. */
  scope?: components['schemas']['ResourceId'];
  /**
   * Who emitted it: the user the gateway stamped on its payload
   * (definitions/tables/bus/registry.ml `stamps`).
   */
  userId?: components['schemas']['UserId'];
  /**
   * The trace its reader's work continues: the trace it was sent under
   * (definitions/tables/bus/registry.ml `trace`). A frame sent under no trace
   * is received in a `bus.recv:{channel}` span with no parent
   * (definitions/tables/sdk_telemetry/telemetry.ml), and its trace is that
   * span's when the installed OpenTelemetry tracer records it; it is absent
   * when no tracer is installed or the sampler drops the span, since a trace
   * nothing recorded has nothing to join. A held job is the exception: it
   * always states a trace (WORKER-CONTRACT T1).
   */
  trace?: components['schemas']['TraceCarrier'];
};

/**
 * A search pipeline's state: the results of the last query answered, and
 * whether a query is still on its way. What a result is, R, is the search's
 * source's.
 */
export type SearchState<R> = {
  /** The last answered query's results, as its source gives them. */
  results: R[];
  /** Whether a query is on its way. */
  isSearching: boolean;
};

/**
 * Bytes an upload sends: the same bytes each time it sends them, from the
 * first, in order. Their length is stated when it is known and stated by
 * nothing when it is not. Every SDK takes them in either of two kinds, told
 * apart by who holds them. Produced bytes the caller gives as a way to open
 * them: the SDK opens them afresh for each sending and reads them once, and
 * whoever opened them releases what they opened, so a file larger than memory
 * can be sent, which bytes kept whole in memory could not be, and an upload
 * sent again has its bytes again, which a ByteStream, read once, would not.
 * Held bytes are a handle the host holds, such as a file, and their length is
 * the size it has when the upload begins: one upload has one length, which
 * every sending of it states, so a sending that finds the handle another size
 * fails the upload as bytes that give other than their length do. Where the
 * host's own network stack sends such a handle with the rest of the body, as a
 * browser's does, no code of the SDK reads it; elsewhere the SDK reads it
 * through the host's own means of reading it, as it reads produced bytes.
 */
export type ByteSource =
  /** Bytes the host holds. A browser's network stack reads them as it sends them; elsewhere the SDK reads them. Their length is their size. */
  | Blob
  /** Bytes the SDK opens and reads, from the first byte, each time they are sent. */
  | {
      /** Opens the bytes afresh, at the first byte: whoever calls it releases what it returns. */
      open: () => ReadableStream<Uint8Array>;
      /** How many bytes an opening reads: absent where that is not known. */
      length?: number;
    };

/**
 * Bytes read once, in order, as they arrive, released by whoever holds them.
 */
export type ByteStream = ReadableStream<Uint8Array>;

/**
 * Where a live query's key stands, told apart by `status`, CacheStatus's
 * (contract/CACHE-SEMANTICS.md): pending, with no value yet; ready, with its
 * value, a V; or failed, with the SDK's error. A V is what the query holds, the
 * cache's.
 */
export type CacheState<V> =
  CacheStatePending | CacheStateReady<V> | CacheStateFailed;

/**
 * The jobs of a knowledge base, or of one of its resources, as a client that
 * follows them all knows them: every job the queue has, the open ones and each
 * that ended, for as long as the queue keeps it.
 */
export type JobsState = {
  /**
   * The jobs, whoever asked for them: oldest `metadata.created` first, and by
   * id among equals.
   */
  jobs: components['schemas']['Job'][];
  /**
   * Whether the jobs have been listed yet. Until they have, `jobs` holds only
   * what the client has learned of so far, and says nothing of the rest. True
   * once a first listing is whole, and from then on.
   */
  isListed: boolean;
  /**
   * Why the client last failed to list the jobs: the SDK's own error. `jobs`
   * may be out of date meanwhile. Absent once a listing is whole.
   */
  failure?: Error;
};

/**
 * What uploading a resource's anchored text is handed: its bytes, a
 * PageAnchoredText, and what the upload states of them. The transport states
 * the rest of AnchoredTextFields, which is the same for every one: its `format`
 * and its `rel`. AnchoredTextUpload is the multipart body the content transport
 * sends of it.
 */
export type PutAnchoredTextRequest = {
  /** The bytes, opened for each sending of the upload. */
  file: ByteSource;
  /**
   * What this rendition was made with, each thing by its name, as the upload or
   * command that gave its bytes states: their own word, which nothing checks.
   * New bytes for a resource's display are a new rendition, so the display
   * carries what they were made with, or nothing where nothing was stated. A
   * rendition read from the graph, as a search's may be, does not carry it.
   */
  instrument?: components['schemas']['Instrument'][];
  /**
   * The job this text is made for: one that yields it, or the one that made the
   * resource. Absent when it is added on its uploader's own account.
   */
  jobId?: components['schemas']['JobId'];
  /**
   * The attempt of that job in which this is written, which its sender holds.
   * With `jobId`, and never without.
   */
  attempt?: components['schemas']['JobAttempt'];
  /**
   * The checksum of the bytes this text was read from: the display's, or those
   * of a content it had before, as when it was given new content while the text
   * was read. The upload is refused where the display never had them.
   */
  contentChecksum: string;
  /**
   * The checksum of the anchored text this one takes the place of, which is the
   * one read from the same bytes. Absent where there is none. The upload is
   * refused where those bytes have another by now.
   */
  replaces?: string;
  /** IETF BCP 47 language tag (e.g., en, es-ES). */
  language?: string;
};

/**
 * What uploading a resource is handed: its bytes, what the upload states of
 * them, and, for a clone, its token. Each member is as a caller holds it;
 * ResourceUpload is the multipart body the content transport sends of it.
 */
export type PutBinaryRequest = {
  /**
   * What the resource is called, for people to read. Not empty, and at most
   * 1024 code points.
   */
  name: string;
  /**
   * The bytes of the resource's display, opened for each sending of the upload:
   * the multipart body's `file` part each time.
   */
  file: ByteSource;
  /** Media type of the content (e.g. text/plain, text/markdown, image/png) */
  format: string;
  /**
   * Where the content lives (file://... for local). Required — the client names
   * the location; the server does not derive one. No part of its path begins
   * with a `.`, unless it is `.` alone. No other file is there, and no resource
   * holds one there, by whatever name of the place, though the file be gone.
   */
  storageUri: string;
  /** IETF BCP 47 language tag (e.g., en, es-ES). */
  language?: string;
  /**
   * Further files of the resource, beside the display: the multipart body's
   * `representation` parts and its `representationFields`.
   */
  representations?: PutRepresentationRequest[];
  entityTypes?: string[];
  sourceAnnotationId?: components['schemas']['AnnotationId'];
  sourceResourceId?: components['schemas']['ResourceId'];
  /**
   * What whoever made the content was asked for, in the words they were asked
   * in.
   */
  generationPrompt?: string;
  originatedFrom?: components['schemas']['ResourceOrigin'];
  /**
   * What the emitter does this with, each thing by its name, when they say: a
   * model, an application, a pen. The knowledge base records it on each event
   * this command appends, beside the emitter's DID, as their own word. Unlike
   * `_userId`, which the gateway sets, nothing checks it.
   */
  instrument?: components['schemas']['Instrument'][];
  /**
   * The job this resource is made for. Absent when it is made on its uploader's
   * own account.
   */
  jobId?: components['schemas']['JobId'];
  /**
   * The attempt of that job in which this is written, which its sender holds.
   * With `jobId`, and never without.
   */
  attempt?: components['schemas']['JobAttempt'];
  isDraft?: boolean;
  /**
   * A clone token from `yield:clone-token-requested`. With it, the resource is
   * created as a clone of the token's source, inheriting its entity types;
   * `language`, `entityTypes`, `originatedFrom`, `sourceAnnotationId`,
   * `sourceResourceId` and `generationPrompt` are then not read. `instrument`
   * is: it says what the clone was made with.
   */
  cloneToken?: string;
  archiveOriginal?: boolean;
};

/**
 * What uploading a text a model is given is handed: its bytes, and which text
 * it is. GivenTextUpload is the multipart body the content transport sends of
 * it.
 */
export type PutGivenTextRequest = {
  madeAs: components['schemas']['GivenTextKind'];
  /** The text's bytes, opened for each sending of the upload. */
  file: ByteSource;
};

/**
 * What uploading a turn with its message is handed beside the conversation's id
 * and the turn's: the message's bytes, and what the upload states of them and
 * of the turn. Each member is as a caller holds it; MessageUpload is the
 * multipart body the content transport sends of it.
 */
export type PutMessageRequest = {
  /**
   * The message's name, as its resource has it. The first turn's is the
   * conversation's title until the conversation is named.
   */
  name: string;
  /**
   * The message's bytes, opened for each sending of the upload: the multipart
   * body's `file` part each time.
   */
  file: ByteSource;
  /** Media type of the message (e.g. text/markdown) */
  format: string;
  /**
   * The turn this one comes after. Absent for a turn that comes after none: the
   * conversation's first, or a second beginning of it.
   */
  priorTurnId?: components['schemas']['TurnId'];
  /**
   * The run of a model that made the message. The turn ends it. Absent when no
   * run did.
   */
  runId?: components['schemas']['RunId'];
  /**
   * What the emitter does this with, each thing by its name, when they say: a
   * model, an application, a pen. The knowledge base records it on each event
   * this command appends, beside the emitter's DID, as their own word. Unlike
   * `_userId`, which the gateway sets, nothing checks it.
   */
  instrument?: components['schemas']['Instrument'][];
};

/**
 * What uploading one more file of a resource is handed: its bytes, and what the
 * upload states of them. RepresentationUpload is the multipart body the content
 * transport sends of it.
 */
export type PutRepresentationRequest = {
  /** The bytes, opened for each sending of the upload. */
  file: ByteSource;
  /**
   * Media type of the file (e.g. application/pdf, image/png): one the
   * media-type registry has.
   */
  format: string;
  rel: components['schemas']['AddedRepresentationRole'];
  /**
   * Where the file goes in the working tree (file://...). No part of its path
   * begins with a `.`, unless it is `.` alone. No other file is there, and no
   * resource holds one there, by whatever name of the place, though the file be
   * gone.
   */
  storageUri: string;
  /** IETF BCP 47 language tag (e.g., en, es-ES). */
  language?: string;
  /**
   * What this rendition was made with, each thing by its name, as the upload or
   * command that gave its bytes states: their own word, which nothing checks.
   * New bytes for a resource's display are a new rendition, so the display
   * carries what they were made with, or nothing where nothing was stated. A
   * rendition read from the graph, as a search's may be, does not carry it.
   */
  instrument?: components['schemas']['Instrument'][];
};

/**
 * A resource's bytes as the content transport answers them, read as they
 * arrive, with the media type it answered with.
 */
export type ResourceRepresentationStream = {
  /** The bytes, in order, as they arrive: read once. */
  stream: ByteStream;
  /** The media type the content transport answered with. */
  contentType: string;
};

/** No value yet. */
export type CacheStatePending = {
  status: 'pending';
};

/** The key holds a value. */
export type CacheStateReady<V> = {
  status: 'ready';
  /** The value the key holds. */
  value: V;
};

/** The key holds no value, and its fetch failed. */
export type CacheStateFailed = {
  status: 'failed';
  /** The failure: the SDK's own error. */
  error: Error;
};

/** Each kind of derived file, by its name. */
export type ArchivistDerivedFiles = {
  view: components['schemas']['DerivedFile'];
  entityTypes: components['schemas']['DerivedFile'];
  tagSchemas: components['schemas']['DerivedFile'];
  profiles: components['schemas']['DerivedFile'];
  storageUri: components['schemas']['DerivedFile'];
};

/**
 * Every kind of file in the folder, by its name. A file there that is of none
 * of them is no part of a knowledge base.
 */
export type ArchivistLayoutFiles = {
  projectFile: components['schemas']['KnowledgeBaseFile'];
  knowledgeBase: components['schemas']['KnowledgeBaseFile'];
  knowledgeIndex: components['schemas']['KnowledgeBaseFile'];
  inference: components['schemas']['KnowledgeBaseFile'];
  resourceEvents: components['schemas']['KnowledgeBaseFile'];
  vocabularyEvents: components['schemas']['KnowledgeBaseFile'];
  principalEvents: components['schemas']['KnowledgeBaseFile'];
  conversationEvents: components['schemas']['KnowledgeBaseFile'];
  message: components['schemas']['KnowledgeBaseFile'];
  givenText: components['schemas']['KnowledgeBaseFile'];
  anchoredText: components['schemas']['KnowledgeBaseFile'];
};

/**
 * Each kind of stream the record has, as definitions/tables/bus/registry.ml
 * says which kind an event is in: what a stream of it is called, and its
 * directory.
 */
export type ArchivistLayoutStreams = {
  /** A resource's stream. */
  resource: ArchivistLayoutStreamsResource;
  /** The vocabulary's stream. There is one, so it is not sharded. */
  vocabulary: ArchivistLayoutStreamsVocabulary;
  /** A person's stream, or an agent's. */
  principal: ArchivistLayoutStreamsPrincipal;
  /**
   * A conversation's stream. Its directory also holds the files of the
   * conversation's messages, each named by its resource's id, which is no event
   * file's name.
   */
  conversation: ArchivistLayoutStreamsConversation;
};

/** A resource's stream. */
export type ArchivistLayoutStreamsResource = {
  /**
   * The stream's name: what follows the knowledge base's DID and a `/` in a
   * link to what it is of.
   */
  name: string;
  /** Its directory, from the root of the working tree. */
  directory: string;
};

/** The vocabulary's stream. There is one, so it is not sharded. */
export type ArchivistLayoutStreamsVocabulary = {
  /** The stream's name, as a resource's is. */
  name: string;
  /** Its directory, from the root of the working tree. */
  directory: string;
};

/** A person's stream, or an agent's. */
export type ArchivistLayoutStreamsPrincipal = {
  /** The stream's name, as a resource's is. */
  name: string;
  /** Its directory, from the root of the working tree. */
  directory: string;
};

/**
 * A conversation's stream. Its directory also holds the files of the
 * conversation's messages, each named by its resource's id, which is no event
 * file's name.
 */
export type ArchivistLayoutStreamsConversation = {
  /** The stream's name, as a resource's is. */
  name: string;
  /** Its directory, from the root of the working tree. */
  directory: string;
};

/** The files of a stream. */
export type ArchivistLayoutEventFile = {
  /** A file's name, `{number}` its number in `digits` decimal digits. */
  name: string;
  /**
   * How many decimal digits a file's number is written in, with leading zeros.
   */
  digits: number;
  /**
   * The first file's number. It is created, empty, with the stream's directory.
   */
  first: number;
  /** The most events a file holds. */
  maxEvents: number;
};

export type ArchivistMessagesBootItem = {
  /** The situation's name. */
  name: string;
  /** When it is written, and what fills each `{name}` of its text. */
  situation: string;
  /**
   * The refusal, in place of the line's `{refusal}`. A `{name}` in it is filled
   * with what the row's `situation` names, and nothing else in it varies.
   */
  refusal: string;
};

export type ArchivistMessagesUnsentItem = {
  /** The situation's name. */
  name: string;
  /** When it is written, and what fills each `{name}` of its text. */
  situation: string;
  /**
   * The failure's `message`. A `{name}` in it is filled with what the row's
   * `situation` names, and nothing else in it varies.
   */
  message: string;
};

export type ArchivistMessagesRefusalsItem = {
  /** The situation's name. */
  name: string;
  /**
   * The operations it refuses: requests of definitions/tables/bus/registry.ml's
   * operations that the Archivist answers. `{channel}` in the message is the
   * one refused.
   */
  operations: string[];
  /**
   * Machine-readable failure class, for consumers that must BRANCH on why a
   * command failed rather than log it. Optional and deliberately sparse: absent
   * means 'no class declared', and every existing failure stays that way. An
   * enum rather than a free string so the vocabulary has an owner — an
   * unconstrained code is a mirror with no gate, and adding one should be a
   * deliberate spec change. `message` remains the human-readable text and is
   * unaffected. Members: `peer-unavailable` — the channel this command was sent
   * on has no subscriber, i.e. the service that answers it has not connected
   * yet, or it could not reach or write what it needs for an answer: the
   * record, or its own store. Transient by nature, which is what distinguishes
   * it from a refusal: retrying is the correct response. `not-found` — what
   * this command named is not here: a resource, or an annotation on one, that
   * this knowledge base as the Archivist holds it does not have, or a job the
   * queue has no record of. A verdict, not a symptom, so unlike
   * `peer-unavailable` retrying is pointless. Of `browse:resource-requested` it
   * is never the answer of a view that is missing or behind, so a consumer may
   * act destructively on that one (the SDK deletes a restored tab). Absence is
   * not denial: a future 'exists, but not for you' must travel as its own code,
   * never as this one. `not-registered` — a `job:claim` for a worker that its
   * account has not registered, or no longer. Registering again mends it.
   * `none-pending` — a declined claim, not an error: the queue has no job that
   * the worker takes. Nothing went wrong; the one code a consumer PARKS on,
   * meaning 'nothing to do until a job is announced'. Emitted by `job:claim`
   * only.
   */
  code?: CommandErrorCode;
  /** When it is written, and what fills each `{name}` of its text. */
  situation: string;
  /**
   * The failure's `message`. A `{name}` in it is filled with what the row's
   * `situation` names, and nothing else in it varies.
   */
  message: string;
};

/**
 * Machine-readable failure class, for consumers that must BRANCH on why a
 * command failed rather than log it. Optional and deliberately sparse: absent
 * means 'no class declared', and every existing failure stays that way. An enum
 * rather than a free string so the vocabulary has an owner — an unconstrained
 * code is a mirror with no gate, and adding one should be a deliberate spec
 * change. `message` remains the human-readable text and is unaffected. Members:
 * `peer-unavailable` — the channel this command was sent on has no subscriber,
 * i.e. the service that answers it has not connected yet, or it could not reach
 * or write what it needs for an answer: the record, or its own store. Transient
 * by nature, which is what distinguishes it from a refusal: retrying is the
 * correct response. `not-found` — what this command named is not here: a
 * resource, or an annotation on one, that this knowledge base as the Archivist
 * holds it does not have, or a job the queue has no record of. A verdict, not a
 * symptom, so unlike `peer-unavailable` retrying is pointless. Of
 * `browse:resource-requested` it is never the answer of a view that is missing
 * or behind, so a consumer may act destructively on that one (the SDK deletes a
 * restored tab). Absence is not denial: a future 'exists, but not for you' must
 * travel as its own code, never as this one. `not-registered` — a `job:claim`
 * for a worker that its account has not registered, or no longer. Registering
 * again mends it. `none-pending` — a declined claim, not an error: the queue
 * has no job that the worker takes. Nothing went wrong; the one code a consumer
 * PARKS on, meaning 'nothing to do until a job is announced'. Emitted by
 * `job:claim` only.
 */
export type CommandErrorCode =
  'peer-unavailable' | 'not-found' | 'not-registered' | 'none-pending';

/**
 * The refusal of every route of the HTTP surface but `/health`: a token that is
 * missing, or not of the knowledge base's issuer and audience, or without the
 * service role.
 */
export type ArchivistMessagesUnauthorized = {
  status: components['schemas']['HttpStatus'];
  /** The body's `error`. */
  error: string;
  /** The `WWW-Authenticate` header when a token was presented. */
  presented: string;
  /** The `WWW-Authenticate` header when none was. */
  absent: string;
};

export type ArchivistMessagesHttpItem = {
  /** The situation's name. */
  name: string;
  /** The route's method. */
  method: ArchivistMessagesHttpItemMethod;
  /** The route, as the Archivist's API names its path. */
  route: string;
  status: components['schemas']['HttpStatus'];
  /** The body's `code`, where it carries one. */
  code?: string;
  /** When it is written, and what fills each `{name}` of its text. */
  situation: string;
  /**
   * The body's `error`. A `{name}` in it is filled with what the row's
   * `situation` names, and nothing else in it varies.
   */
  error: string;
};

/** The route's method. */
export type ArchivistMessagesHttpItemMethod = 'GET' | 'PUT' | 'POST';

export type ArchivistMessagesLoggedItem = {
  /** The situation's name. */
  name: string;
  level: components['schemas']['LogLevel'];
  /** When it is written, and what fills each `{name}` of its text. */
  situation: string;
  /** The line's message, word for word. */
  message: string;
  /**
   * The fields the line is logged with whose form is stated, by name: each a
   * text whose `{name}` is filled as the row's `situation` says. The line may
   * carry others.
   */
  fields: { [key: string]: string };
};

export type BusReplyBoundsRepliesValueValue =
  | BusReplyBoundsRepliesValueValueBy
  | BusReplyBoundsRepliesValueValueNever
  | BusReplyBoundsRepliesValueValueGrows;

/** A list or map bounded by a member of the request. */
export type BusReplyBoundsRepliesValueValueBy = {
  /**
   * The way to the member of the request that bounds it, an array or an integer
   * with a maximum: the names of the members it is within and its own, joined
   * by dots.
   */
  by: string;
};

/**
 * A list or map of a schema the reply shares with another operation's, which
 * this one never states.
 */
export type BusReplyBoundsRepliesValueValueNever = {
  /** Why it never states it. */
  never: string;
};

/** A list or map not yet bounded, which grows. */
export type BusReplyBoundsRepliesValueValueGrows = {
  /** What it grows with. */
  grows: string;
};

export type ControlServiceGroupsGroupsItem = {
  /** The group. */
  group: components['schemas']['ServiceGroup'];
  /** Its roles, in the order status reads them. */
  roles: components['schemas']['ServiceRole'][];
};

export type DispatcherMessagesRefusalsItem = {
  /** The situation's name. */
  name: string;
  /**
   * The operations it refuses: requests of definitions/tables/bus/registry.ml's
   * operations that the dispatcher answers.
   */
  operations: string[];
  /**
   * Machine-readable failure class, for consumers that must BRANCH on why a
   * command failed rather than log it. Optional and deliberately sparse: absent
   * means 'no class declared', and every existing failure stays that way. An
   * enum rather than a free string so the vocabulary has an owner — an
   * unconstrained code is a mirror with no gate, and adding one should be a
   * deliberate spec change. `message` remains the human-readable text and is
   * unaffected. Members: `peer-unavailable` — the channel this command was sent
   * on has no subscriber, i.e. the service that answers it has not connected
   * yet, or it could not reach or write what it needs for an answer: the
   * record, or its own store. Transient by nature, which is what distinguishes
   * it from a refusal: retrying is the correct response. `not-found` — what
   * this command named is not here: a resource, or an annotation on one, that
   * this knowledge base as the Archivist holds it does not have, or a job the
   * queue has no record of. A verdict, not a symptom, so unlike
   * `peer-unavailable` retrying is pointless. Of `browse:resource-requested` it
   * is never the answer of a view that is missing or behind, so a consumer may
   * act destructively on that one (the SDK deletes a restored tab). Absence is
   * not denial: a future 'exists, but not for you' must travel as its own code,
   * never as this one. `not-registered` — a `job:claim` for a worker that its
   * account has not registered, or no longer. Registering again mends it.
   * `none-pending` — a declined claim, not an error: the queue has no job that
   * the worker takes. Nothing went wrong; the one code a consumer PARKS on,
   * meaning 'nothing to do until a job is announced'. Emitted by `job:claim`
   * only.
   */
  code?: CommandErrorCode;
  /** When it is written, and what fills each `{name}` of its text. */
  situation: string;
  /**
   * The failure's `message`. A `{name}` in it is filled with what the row's
   * `situation` names, and nothing else in it varies.
   */
  message: string;
};

export type DispatcherMessagesErrorsItem = {
  /** The situation's name. */
  name: string;
  /** When it is written, and what fills each `{name}` of its text. */
  situation: string;
  /**
   * The `error` it writes into the job. A `{name}` in it is filled with what
   * the row's `situation` names, and nothing else in it varies.
   */
  error: string;
  failureClass: components['schemas']['FailureClass'];
};

export type EmbeddingRequestsProvidersValue = {
  /**
   * How many texts one request carries, at most: a batch is cut into slices of
   * this many, each one request, in the order of the texts.
   */
  textsPerRequest: number;
  /**
   * How many requests are made of the provider at once, however many resources
   * are being indexed.
   */
  atOnce: number;
};

/**
 * A request for the vectors of documents that the provider answers busy is
 * asked again, after each wait in turn, while the request's own time allows the
 * wait. A provider busy at every asking fails the request with that status. A
 * query is asked once.
 */
export type EmbeddingRequestsBusy = {
  /** The statuses by which a provider says it is busy. */
  statuses: number[];
  /** The wait before each asking again, in order. */
  againAfterSeconds: number[];
};

/** Its JOSE header, exactly. */
export type GatewayMediaTokenHeader = {
  alg: 'HS256';
  typ: 'JWT';
};

/** Its claims beside `iat` and `exp`, each filled as the table says. */
export type GatewayMediaTokenClaims = {
  purpose: 'media';
  iss: '{domain}';
  sub: '{resourceId}';
  checksum: '{checksum}';
};

export type GatewayMessagesMessagesItem = {
  /** The situation's name. */
  name: string;
  status: components['schemas']['HttpStatus'];
  /**
   * Its `code`, where it carries one: a LimitRefusal's, or the transport code
   * definitions/tables/errors/codes.ml names for its status.
   */
  code?: string;
  /** When the gateway answers it, and what fills each `{name}` of its texts. */
  situation: string;
  /**
   * Its text. A `{name}` in it is filled with what the row's `situation` names,
   * and nothing else in it varies.
   */
  error: string;
  /** Its `hint`, where it carries one. */
  hint?: string;
};

export type GatewayMessagesFailuresItem = {
  /** The situation's name. */
  name: string;
  /** Its `code`. */
  code: string;
  /** When the gateway answers it, and what fills each `{name}` of its texts. */
  situation: string;
  /**
   * Its text. A `{name}` in it is filled with what the row's `situation` names,
   * and nothing else in it varies.
   */
  message: string;
};

/** The `WWW-Authenticate` of a 401. */
export type GatewayMessagesChallenges = {
  /**
   * For a request that presents no credential. The challenge. `{origin}` is the
   * origin the Unauthorized response names: `http://` and the request's `Host`,
   * or, for a request that names none, the gateway's `publicUrl`.
   */
  noCredential: string;
  /**
   * For a request whose credential, a bearer token or a media token, is
   * refused. The challenge. `{origin}` is the origin the Unauthorized response
   * names: `http://` and the request's `Host`, or, for a request that names
   * none, the gateway's `publicUrl`.
   */
  refused: string;
};

export type GatewayResponseHeadersEveryItem = {
  /** A header's name, as HTTP spells it; a receiver reads it in any case. */
  name: string;
  /** Its value, exactly. */
  value: string;
};

/** How the gateway answers an `OPTIONS` request. */
export type GatewayResponseHeadersPreflight = {
  status: components['schemas']['HttpStatus'];
  /** Each header it carries beside those of `every`, and its value. */
  headers: GatewayResponseHeadersPreflightHeadersItem[];
  /**
   * Each header it carries when the request carries the header it echoes, with
   * that header's value.
   */
  echoes: GatewayResponseHeadersPreflightEchoesItem[];
  /**
   * The value of the `Vary` it carries when it echoes a header: the request
   * headers it echoes.
   */
  vary: string;
};

export type GatewayResponseHeadersPreflightHeadersItem = {
  /** A header's name, as HTTP spells it; a receiver reads it in any case. */
  name: string;
  /** Its value, exactly. */
  value: string;
};

export type GatewayResponseHeadersPreflightEchoesItem = {
  /** A header's name, as HTTP spells it; a receiver reads it in any case. */
  name: string;
  /** The request's header whose value it carries. */
  of: string;
};

/** Each kind of node the graph holds. */
export type GraphSchemaNodes = {
  /**
   * A kind of node: its label, the codec row it holds, the property it is one
   * of its kind by, and the properties a reader finds one by.
   */
  resource: GraphSchemaNodesResource;
  /**
   * A kind of node: its label, the codec row it holds, the property it is one
   * of its kind by, and the properties a reader finds one by.
   */
  annotation: GraphSchemaNodesResource;
  /**
   * A kind of node: its label, the codec row it holds, the property it is one
   * of its kind by, and the properties a reader finds one by.
   */
  entityType: GraphSchemaNodesResource;
  /**
   * A kind of node: its label, the codec row it holds, the property it is one
   * of its kind by, and the properties a reader finds one by.
   */
  conversation: GraphSchemaNodesResource;
  /**
   * A kind of node: its label, the codec row it holds, the property it is one
   * of its kind by, and the properties a reader finds one by.
   */
  turn: GraphSchemaNodesResource;
};

/**
 * A kind of node: its label, the codec row it holds, the property it is one of
 * its kind by, and the properties a reader finds one by.
 */
export type GraphSchemaNodesResource = {
  /** Its label. */
  label: string;
  /**
   * The part of definitions/tables/graph/codec_cases.ml whose `properties` and
   * `json` are the node's properties. A node without one holds its key alone.
   */
  row?: string;
  /** The property no two nodes of its kind share. */
  key: string;
  /**
   * The properties other than its key that a reader finds a node of its kind
   * by.
   */
  lookups: string[];
};

/** Each kind of relationship the graph holds. */
export type GraphSchemaRelationships = {
  /**
   * A kind of relationship: its type, the kind of node it goes from and the
   * kind it goes to, and what it says.
   */
  belongsTo: GraphSchemaRelationshipsBelongsTo;
  /**
   * A kind of relationship: its type, the kind of node it goes from and the
   * kind it goes to, and what it says.
   */
  references: GraphSchemaRelationshipsBelongsTo;
  /**
   * A kind of relationship: its type, the kind of node it goes from and the
   * kind it goes to, and what it says.
   */
  taggedAs: GraphSchemaRelationshipsBelongsTo;
  /**
   * A kind of relationship: its type, the kind of node it goes from and the
   * kind it goes to, and what it says.
   */
  partOf: GraphSchemaRelationshipsBelongsTo;
  /**
   * A kind of relationship: its type, the kind of node it goes from and the
   * kind it goes to, and what it says.
   */
  comesAfter: GraphSchemaRelationshipsBelongsTo;
  /**
   * A kind of relationship: its type, the kind of node it goes from and the
   * kind it goes to, and what it says.
   */
  hasMessage: GraphSchemaRelationshipsBelongsTo;
  /**
   * A kind of relationship: its type, the kind of node it goes from and the
   * kind it goes to, and what it says.
   */
  wasGiven: GraphSchemaRelationshipsBelongsTo;
};

/**
 * A kind of relationship: its type, the kind of node it goes from and the kind
 * it goes to, and what it says.
 */
export type GraphSchemaRelationshipsBelongsTo = {
  /** Its type. */
  type: string;
  /** The kind of node it goes from, by its name under `nodes`. */
  from: string;
  /** The kind of node it goes to, by its name under `nodes`. */
  to: string;
  /** What one says. */
  says: string;
};

/**
 * What a relationship goes to and the graph has not been given yet: a node of
 * its kind that holds its key and the marker, `true`, and nothing else. A node
 * without the marker is no stub.
 */
export type GraphSchemaStub = {
  /** The kind of node a stub is, by its name under `nodes`. */
  node: string;
  /** The property that marks a stub. */
  marker: string;
};

export type InferenceProviderKeysProvidersValue = {
  /**
   * Whether it takes a key. `always`: it takes one, and a client of it is not
   * made without one. `where-set`: it takes one where whoever runs its server
   * set one, and a client of it is made with one or without. `never`: it takes
   * none, and a client of it is made without one.
   */
  key: InferenceProviderKeysProvidersValueKey;
  /**
   * What the provider is called where a service's words name it, as its makers
   * write its name: no two providers are called one name.
   */
  called: string;
};

/**
 * Whether it takes a key. `always`: it takes one, and a client of it is not
 * made without one. `where-set`: it takes one where whoever runs its server set
 * one, and a client of it is made with one or without. `never`: it takes none,
 * and a client of it is made without one.
 */
export type InferenceProviderKeysProvidersValueKey =
  'always' | 'where-set' | 'never';

export type JobsBudgetsBudgetsItem = {
  jobType: components['schemas']['JobType'];
  /** What the job yields. On a `yield` job, and on no other. */
  yields?: components['schemas']['JobYield'];
  /**
   * How many times a failed attempt of a job of this kind may be retried: its
   * record's `metadata.maxRetries`.
   */
  maxRetries: number;
};

/** The work-queue stream every job is published into. */
export type JobsStorageStream = {
  name: string;
  /**
   * The root of the subjects the stream captures: a job is published on
   * `<subjectRoot>.<jobType>`.
   */
  subjectRoot: string;
};

/**
 * The durable consumer that delivers each job to the dispatcher holding its
 * lease.
 */
export type JobsStorageConsumer = {
  durableName: string;
  /**
   * How many messages the broker delivers before one of them is acknowledged.
   * `-1` is any number.
   */
  maxAckPending: number;
};

/** The KV bucket that keeps one record per job, keyed by the job's id. */
export type JobsStorageBucket = {
  name: string;
  /** The component schema each of the bucket's values is. */
  record: string;
};

/**
 * The KV bucket that keeps what each account said last of its workers, keyed by
 * the SHA-256 of the account's DID.
 */
export type JobsStorageWorkers = {
  name: string;
  /** The component schema each of the bucket's values is. */
  record: string;
};

export type LibrarianAnswerFormatsFormatsItem = {
  /**
   * A prompt that asks for elements, as
   * definitions/tables/librarian/prompt_cases.ml's `elements` names it.
   */
  name: string;
  /** What an element is, in prose. */
  about: string;
  /** The JSON Schema of one element of the answer. */
  element: unknown;
};

export type WorkerMessagesBootItem =
  | WorkerMessagesBootItemOwnBootRefusal
  | WorkerMessagesBootItemSharedBootRefusal;

export type WorkerMessagesBootItemOwnBootRefusal = {
  /** The situation's name. */
  name: string;
  /** When it is written, and what fills each `{name}` of its text. */
  situation: string;
  /**
   * The refusal, in place of the line's `{refusal}`. A `{name}` in it is filled
   * with what the row's `situation` names, and nothing else in it varies.
   */
  refusal: string;
};

export type WorkerMessagesBootItemSharedBootRefusal = {
  /** The situation's name. */
  name: string;
  /** When it is written. What fills its text is the shared row's. */
  situation: string;
  /**
   * The `name` of the row of
   * definitions/tables/service_environment/boot_refusals.ml's `refusals` that
   * is this refusal, with `{service}` and `{schema}` the service's and its
   * document's, as its table's `$comment` names them.
   */
  bootRefusal: string;
};

export type SmelterMessagesLoggedItem = {
  /** The situation's name. */
  name: string;
  level: components['schemas']['LogLevel'];
  /**
   * When it is written, what fills each `{name}` of its fields, and what each
   * fact it carries says.
   */
  situation: string;
  /** The line's message, word for word. */
  message: string;
  /**
   * The facts the line is logged with whose form is stated, by name: each a
   * text whose `{name}` is filled as the row's `situation` says. A fact that is
   * a number is its decimal digits.
   */
  fields: { [key: string]: string };
  /**
   * The facts the line is logged with beside `fields`, whose value the row's
   * `situation` says and whose form is not stated. The line may carry others.
   */
  carries: string[];
};

/** A boot pass or a bus request, asked about a response's status. */
export type RetryRulesBoot = {
  /** The statuses the rule retries, in ascending order. */
  statuses: components['schemas']['HttpStatus'][];
};

/** A job's retry budget, asked about a response's status. */
export type RetryRulesJob = {
  /** The statuses the rule retries, in ascending order. */
  statuses: components['schemas']['HttpStatus'][];
  /**
   * Every status at or above this one is retried too. It is above every status
   * of `statuses`.
   */
  statusFrom: components['schemas']['HttpStatus'];
};

/**
 * An HTTP client's request, asked about a response's status, the request's
 * method, and whether it carries an `Idempotency-Key`. It is retried at one of
 * `statuses` when it carries a key or its method is one of `idempotentMethods`,
 * and at no other status.
 */
export type RetryRulesTransport = {
  /** The statuses the rule retries, in ascending order. */
  statuses: components['schemas']['HttpStatus'][];
  /**
   * The methods a repeat of which cannot cause a second effect (RFC 9110 §
   * 9.2.2), in capitals. A request's method is read in any case.
   */
  idempotentMethods: string[];
};

/**
 * Exchanging a refresh token at its issuer, asked about the issuer's answer.
 */
export type RetryRulesRefresh = {
  /** The statuses the rule retries, in ascending order. */
  statuses: components['schemas']['HttpStatus'][];
  /**
   * Every status at or above this one is retried too. It is above every status
   * of `statuses`.
   */
  statusFrom: components['schemas']['HttpStatus'];
  /** Whether the exchange is retried when the issuer gave no answer at all. */
  noResponse: boolean;
};

/**
 * A request its sender sends again itself, asked about the code it failed with:
 * a job's follower's ask for the job's status (`job:status-requested`,
 * contract/JOBS.md § Following a job), and a held job's commit (`mark:commit`,
 * contract/WORKER-CONTRACT.md § Committing annotations).
 */
export type RetryRulesFollow = {
  /**
   * The codes such a request is sent again at, in the order
   * definitions/tables/errors/codes.ml states them, its vocabularies in order.
   * Any other ends the follower with that code. A commit is also sent again,
   * once, after `error` (contract/WORKER-CONTRACT.md A5).
   */
  codes: records['RequestFailureCode'][];
};

/** A Xynolog service, by its name. */
export type ServiceTelemetryTelemetrySpansItemServicesItem =
  | 'archivist'
  | 'dispatcher'
  | 'gateway'
  | 'librarian'
  | 'smelter'
  | 'weaver'
  | 'worker';

export type ServiceEnvironmentBootRefusalsRefusalsItem = {
  /** The situation's name. */
  name: string;
  /** When it is written, and what fills each `{name}` of its text. */
  situation: string;
  /**
   * Its text. A `{name}` in it is filled with what the row's `situation` names,
   * and nothing else in it varies.
   */
  refusal: string;
};

export type ServiceEnvironmentVariablesVariablesItem = {
  /** The variable's name. */
  name: string;
  /** The services that read it. */
  services: ServiceTelemetryTelemetrySpansItemServicesItem[];
  /** What reads it: the service's own code, or the OpenTelemetry SDK. */
  readBy: ServiceEnvironmentVariablesVariablesItemReadBy;
  /** Whether every Xynolog SDK reads it, in every process it runs in. */
  sdk: boolean;
  /** What sets it where the launcher runs the service. */
  providedBy: ServiceEnvironmentVariablesVariablesItemProvidedBy;
  /** Whether the service refuses to start without it. */
  required: boolean;
  /** What it does. */
  effect: string;
};

/** What reads it: the service's own code, or the OpenTelemetry SDK. */
export type ServiceEnvironmentVariablesVariablesItemReadBy =
  'service' | 'opentelemetry';

/** What sets it where the launcher runs the service. */
export type ServiceEnvironmentVariablesVariablesItemProvidedBy =
  'launcher' | 'image' | 'operator';

/** The lines of a service's logger. */
export type ServiceTelemetryLogLinesLogger = {
  /** The services whose document names a LogFormat. */
  services: ServiceTelemetryLogLinesLoggerServicesItem[];
  /** A line of the `json` format. */
  json: ServiceTelemetryLogLinesLoggerJson;
  /** A line of the `simple` format. */
  simple: string;
};

export type ServiceTelemetryLogLinesLoggerServicesItem =
  'archivist' | 'dispatcher' | 'gateway';

/** A line of the `json` format. */
export type ServiceTelemetryLogLinesLoggerJson = {
  /** Its first members, in order. */
  first: string[];
  /** The member that names the request a line was logged while answering. */
  requestId: string;
  /** The members that name the active trace and span, in that order. */
  trace: string[];
  /** Its last member: the moment. */
  last: string;
};

/** A line of the bus log. */
export type ServiceTelemetryLogLinesBus = {
  /** Its head. */
  line: string;
  /** What follows the head, in order, each where there is one. */
  parts: ServiceTelemetryLogLinesBusPartsItem[];
  /** Each operation a line names. */
  ops: ServiceTelemetryLogLinesBusOpsItem[];
  /** What a LINGER line says after its channel. */
  lingerNote: string;
};

export type ServiceTelemetryLogLinesBusPartsItem = {
  /** What it shows. */
  part: string;
  /** Its text. */
  text: string;
  /** How many characters of it are shown, from its first. */
  characters?: number;
};

export type ServiceTelemetryLogLinesBusOpsItem =
  'EMIT' | 'RECV' | 'SSE' | 'PUT' | 'GET' | 'LINGER';

/** The line the supervisor writes when it starts a service. */
export type ServiceTelemetryLogLinesSupervisor = {
  /** The line. */
  line: string;
  /** What a service counts the lines that hold of, for each of its lives. */
  counted: string;
};

/**
 * An attribute of the resource the services' spans and metrics are exported
 * under.
 */
export type ServiceTelemetryTelemetryResourceItem = {
  /** The attribute's key. */
  key: string;
  /** The services that export the row. */
  services: ServiceTelemetryTelemetrySpansItemServicesItem[];
  /** What the attribute says. */
  meaning: string;
  /**
   * Its value when nothing says another, with `{service}` the service's name.
   */
  default?: string;
};

export type ServiceTelemetryTelemetrySpansItem = {
  /**
   * The row's name; `{channel}` in it is the bus channel, and `{jobType}` the
   * job's type.
   */
  name: string;
  /** The services that export the row. */
  services: ServiceTelemetryTelemetrySpansItemServicesItem[];
  /** The span's kind, in OTLP's words. */
  kind: ServiceTelemetryTelemetrySpansItemKind;
  /** When the row arrives. */
  when: ServiceTelemetryTelemetrySpansItemWhen;
  /** What the row says. */
  meaning: string;
  /** The attributes the span carries. */
  attributes: ServiceTelemetryTelemetrySpansItemAttributesItem[];
};

/** The span's kind, in OTLP's words. */
export type ServiceTelemetryTelemetrySpansItemKind =
  'client' | 'consumer' | 'internal' | 'producer' | 'server';

/** When the row arrives. */
export type ServiceTelemetryTelemetrySpansItemWhen =
  'export' | 'traffic' | 'supervised' | 'fatal';

/** An attribute a row carries. */
export type ServiceTelemetryTelemetrySpansItemAttributesItem = {
  /** The attribute's key. */
  key: string;
  /**
   * When alone the attribute is carried: a row's attribute without it is
   * carried every time.
   */
  only?: string;
  /**
   * The only values it carries, each of the type it is carried as: a string or
   * a boolean.
   */
  values?: ServiceTelemetryTelemetrySpansItemAttributesItemValuesItem[];
};

export type ServiceTelemetryTelemetrySpansItemAttributesItemValuesItem =
  string | boolean;

export type ServiceTelemetryTelemetryMetricsItem = {
  /**
   * The row's name; `{channel}` in it is the bus channel, and `{jobType}` the
   * job's type.
   */
  name: string;
  /** The services that export the row. */
  services: ServiceTelemetryTelemetrySpansItemServicesItem[];
  /** The metric's instrument. */
  instrument: ServiceTelemetryTelemetryMetricsItemInstrument;
  /**
   * What its values are in, as UCUM writes it: the unit the metric is exported
   * with. Absent where its values count things, and it is exported with none.
   */
  unit?: ServiceTelemetryTelemetryMetricsItemUnit;
  /** When the row arrives. */
  when: ServiceTelemetryTelemetrySpansItemWhen;
  /** The only signal planes a gateway row arrives on. */
  planes?: GatewayConfigSignalType[];
  /** What the row says. */
  meaning: string;
  /** The attributes the span carries. */
  attributes: ServiceTelemetryTelemetryMetricsItemAttributesItem[];
};

/** The metric's instrument. */
export type ServiceTelemetryTelemetryMetricsItemInstrument =
  'counter' | 'up-down counter' | 'gauge' | 'histogram';

/**
 * What its values are in, as UCUM writes it: the unit the metric is exported
 * with. Absent where its values count things, and it is exported with none.
 */
export type ServiceTelemetryTelemetryMetricsItemUnit = 'ms' | 's' | 'By';

export type GatewayConfigSignalType = 'in-process' | 'nats';

/** An attribute a row carries. */
export type ServiceTelemetryTelemetryMetricsItemAttributesItem = {
  /** The attribute's key. */
  key: string;
  /**
   * When alone the attribute is carried: a row's attribute without it is
   * carried every time.
   */
  only?: string;
  /**
   * The only values it carries, each of the type it is carried as: a string or
   * a boolean.
   */
  values?: ServiceTelemetryTelemetryMetricsItemAttributesItemValuesItem[];
};

export type ServiceTelemetryTelemetryMetricsItemAttributesItemValuesItem =
  string | boolean;

/**
 * What the stream is of. `streams` in definitions/tables/archivist/layout.ml
 * says what a stream of each kind is called and where it is kept.
 */
export type SmelterAppliedFollowsItem =
  'resource' | 'vocabulary' | 'principal' | 'conversation';

/**
 * One word that is no fact, and the ways for it to be so. It is made of facts,
 * and of the words that are defined before it.
 */
export type StewardRulesDefinitionsItem = {
  /** What it is called. No fact and no other word is called so. */
  word: string;
  /** Its variables, in order. */
  of: string[];
  /**
   * It is so where all of `where` is so in one of these, of whatever its
   * variables stand for, and nowhere else.
   */
  ways: StewardRulesDefinitionsItemWaysItem[];
};

export type StewardRulesDefinitionsItemWaysItem = {
  /** What this way is called. */
  name: string;
  /** All of these are so. Each is of variables that the word is of. */
  where: components['schemas']['StewardRulePart'][];
};

/**
 * One rule: for each way to give its variables values that makes all of `where`
 * so, `holds` must be so. Where it is not, the Steward asks for `make`.
 */
export type StewardRulesRulesItem = {
  /** The rule's name, which each job it asks for carries as its `rule`. */
  name: string;
  /** Which cases it is about: all of these are so. Their order says nothing. */
  where: components['schemas']['StewardRulePart'][];
  /** What must be so in each case. */
  holds: StewardRulesRulesItemHolds;
  /** The job that makes it so, of the values the variables have. */
  make: StewardRulesRulesItemMake;
  /** Whom the job is for. */
  for: StewardRulesRulesItemFor;
  /**
   * When the same thing is asked for again, after a job for it failed for a
   * passing reason.
   */
  retry: StewardRulesRulesItemRetry;
};

/** What must be so in each case. */
export type StewardRulesRulesItemHolds = {
  /**
   * A fact of definitions/tables/steward/words.ml, or a word that is defined.
   */
  word: string;
  /** Its variables, in order. */
  of: string[];
};

/** The job that makes it so, of the values the variables have. */
export type StewardRulesRulesItemMake = {
  jobType: components['schemas']['JobType'];
  /** What the job yields. On a `yield` job, and on no other. */
  yields?: components['schemas']['JobYield'];
  /** Its variables, in order. */
  of: string[];
};

/** Whom the job is for. */
export type StewardRulesRulesItemFor = {
  word: 'creator';
  /** Its variables, in order. */
  of: string[];
};

/**
 * When the same thing is asked for again, after a job for it failed for a
 * passing reason.
 */
export type StewardRulesRulesItemRetry = {
  /**
   * How many of its jobs may fail so. After the last, the thing is not asked
   * for again.
   */
  count: number;
  /** How long after each such failure. */
  everyMs: number;
};

export type StewardWordsFactsItem = {
  word: StewardWordsFactsItemWord;
  /** What each of its variables stands for, in order. */
  of: StewardWordsFactsItemOfItem[];
  /** What it says, of the variables `r`, a resource, and `c`, a content. */
  means: string;
  /**
   * The kind of job that makes it so, of the same variables. Absent where no
   * job does.
   */
  madeBy?: StewardWordsFactsItemMadeBy;
};

export type StewardWordsFactsItemWord =
  'resource' | 'archived' | 'content' | 'decoded' | 'derived' | 'anchored';

export type StewardWordsFactsItemOfItem = 'resource' | 'content';

/**
 * The kind of job that makes it so, of the same variables. Absent where no job
 * does.
 */
export type StewardWordsFactsItemMadeBy = {
  jobType: components['schemas']['JobType'];
  /** What the job yields. On a `yield` job, and on no other. */
  yields?: components['schemas']['JobYield'];
};

export type StewardWordsPeopleItem = {
  word: 'creator';
  /** What each of its variables stands for, in order. */
  of: StewardWordsPeopleItemOfItem[];
  /** What it says, of the variables `r`, a resource, and `c`, a content. */
  means: string;
};

export type StewardWordsPeopleItemOfItem = 'resource' | 'content';

/**
 * What the stream is of. `streams` in definitions/tables/archivist/layout.ml
 * says what a stream of each kind is called and where it is kept.
 */
export type WeaverFoldedFollowsItem =
  'resource' | 'vocabulary' | 'principal' | 'conversation';

export type WorkerAnswerFormatsFormatsItem = {
  /** A motivation a `mark` job takes, or `count`. */
  name: string;
  /** What an element is, in prose. */
  about: string;
  /** The JSON Schema of one element of the answer. */
  element: unknown;
};

export type WorkerGenerationChoicesTasksItem = {
  /** What the job states. */
  value: string;
  /** What a client calls it, where it offers it. */
  label: string;
  /** What the model is asked for, in prose. */
  asks: string;
};

export type WorkerGenerationChoicesStructuresItem = {
  /** What the job states. */
  value: string;
  /** What a client calls it, where it offers it. */
  label: string;
  /** What the model is asked for, in prose. */
  asks: string;
};

/**
 * How an error names the job, by its type, as `{job}`: `{motivation}` is a mark
 * job's motivation, and `{yields}` what a yield job yields.
 */
export type WorkerMessagesJob = {
  mark: string;
  yield: string;
};

export type WorkerMessagesErrorsItem = {
  /** The situation's name. */
  name: string;
  /** When it is written, and what fills each `{name}` of its text. */
  situation: string;
  /**
   * The error. `{job}` in it is the job, as `job` names it. A `{name}` in it is
   * filled with what the row's `situation` names, and nothing else in it
   * varies.
   */
  error: string;
};

export type WorkerMessagesFactoryItem = {
  /** The situation's name. */
  name: string;
  /** When it is written, and what fills each `{name}` of its text. */
  situation: string;
  /**
   * The refusal. A `{name}` in it is filled with what the row's `situation`
   * names, and nothing else in it varies.
   */
  refused: string;
};

export type WorkerMessagesDetailsItem = {
  /** The situation's name. */
  name: string;
  /** When it is written, and what fills each `{name}` of its text. */
  situation: string;
  /**
   * The detail. A `{name}` in it is filled with what the row's `situation`
   * names, and nothing else in it varies.
   */
  detail: string;
};

export type WorkerMessagesWaitsItem = {
  /** The situation's name. */
  name: string;
  /** When it is written, and what fills each `{name}` of its text. */
  situation: string;
  /**
   * The wait, as the refusal stated it. A `{name}` in it is filled with what
   * the row's `situation` names, and nothing else in it varies.
   */
  said: string;
};

export type WorkerMessagesSaidItem = {
  /** The situation's name. */
  name: string;
  /** When it is written, and what fills each `{name}` of its text. */
  situation: string;
  /**
   * The words. A `{name}` in it is filled with what the row's `situation`
   * names, and nothing else in it varies.
   */
  said: string;
};

export type WorkerMessagesStopDetailsItem = {
  /** The situation's name. */
  name: string;
  /** When it is written, and what fills each `{name}` of its text. */
  situation: string;
  /**
   * The part. A `{name}` in it is filled with what the row's `situation` names,
   * and nothing else in it varies.
   */
  said: string;
};

/** It answered as that entry, and its name and branch are on the entry now. */
export type KbReadVerdictRecorded = {
  kind: KbReadVerdictRecordedKind;
};

export type KbReadVerdictRecordedKind = records['KbReadKind'] & 'recorded';

/**
 * A different knowledge base answered. Its did and the name it gave itself are
 * here and nowhere else: the entry is as it was.
 */
export type KbReadVerdictConflict = {
  kind: KbReadVerdictConflictKind;
  /** The did the knowledge base that answered reported. */
  observedDid: components['schemas']['KbDid'];
  /** The name the knowledge base that answered gave itself. */
  observedName: string;
};

export type KbReadVerdictConflictKind = records['KbReadKind'] & 'conflict';

/** It did not answer, or could not say who it is. Evidence of nothing. */
export type KbReadVerdictNoVerdict = {
  kind: KbReadVerdictNoVerdictKind;
};

export type KbReadVerdictNoVerdictKind = records['KbReadKind'] & 'no-verdict';

/**
 * The issuer the knowledge base trusts, and the endpoints of it a client uses.
 */
export type PendingAuthorizationIssuer = {
  /** The issuer's identifier. */
  issuer: string;
  /** The issuer's authorization endpoint, where the person is sent. */
  authorization: string;
  /** The issuer's token endpoint, where the code is exchanged. */
  token: string;
  /**
   * The issuer's device authorization endpoint (RFC 8628). Absent when the
   * issuer has none.
   */
  device?: string;
  /**
   * The issuer's revocation endpoint (RFC 7009). Absent when the issuer has
   * none.
   */
  revocation?: string;
};

/** The text has the words in exactly one place. */
export type ReconciledSpanUniqueMatch = {
  /**
   * The offset the span starts at, in Unicode code points from the text's
   * start.
   */
  start: number;
  /**
   * The offset just past the span, in Unicode code points from the text's
   * start.
   */
  end: number;
  /** The words quoted. */
  exact: string;
  /** The text just before them. */
  prefix?: string;
  /** The text just after them. */
  suffix?: string;
  anchorMethod: 'unique-match';
};

/**
 * The text has the words in more than one place, and the span is the first that
 * fits every hint the quote gave.
 */
export type ReconciledSpanContextRecovered = {
  /**
   * The offset the span starts at, in Unicode code points from the text's
   * start.
   */
  start: number;
  /**
   * The offset just past the span, in Unicode code points from the text's
   * start.
   */
  end: number;
  /** The words quoted. */
  exact: string;
  /** The text just before them. */
  prefix?: string;
  /** The text just after them. */
  suffix?: string;
  anchorMethod: 'context-recovered';
};

/**
 * The text has the words in more than one place, and the span is the first,
 * since the quote gave no hint or none fits.
 */
export type ReconciledSpanFirstOfMany = {
  /**
   * The offset the span starts at, in Unicode code points from the text's
   * start.
   */
  start: number;
  /**
   * The offset just past the span, in Unicode code points from the text's
   * start.
   */
  end: number;
  /** The words quoted. */
  exact: string;
  /** The text just before them. */
  prefix?: string;
  /** The text just after them. */
  suffix?: string;
  anchorMethod: 'first-of-many';
};

/**
 * The text has the words nowhere, and a looser search found the span:
 * `matchQuality` names which.
 */
export type ReconciledSpanFuzzyMatch = {
  /**
   * The offset the span starts at, in Unicode code points from the text's
   * start.
   */
  start: number;
  /**
   * The offset just past the span, in Unicode code points from the text's
   * start.
   */
  end: number;
  /** The words quoted. */
  exact: string;
  /** The text just before them. */
  prefix?: string;
  /** The text just after them. */
  suffix?: string;
  anchorMethod: 'fuzzy-match';
  matchQuality: records['MatchQuality'];
};

/** The knowledge base said the resource does not exist. */
export type TabCheckGone = {
  verdict: TabCheckGoneVerdict;
};

export type TabCheckGoneVerdict = records['TabVerdict'] & 'gone';

/** The knowledge base has the resource, and said what it is called now. */
export type TabCheckReady = {
  verdict: TabCheckReadyVerdict;
  /** The name the knowledge base gave the resource. */
  name: string;
  /** The media type of its display. Absent when it said none. */
  mediaType?: string;
};

export type TabCheckReadyVerdict = records['TabVerdict'] & 'ready';

/** The check found out nothing. */
export type TabCheckUnknown = {
  verdict: TabCheckUnknownVerdict;
};

export type TabCheckUnknownVerdict = records['TabVerdict'] & 'unknown';

/** The upload began. */
export type UploadProgressStarted = {
  phase: 'started';
  /**
   * How many bytes the upload is: the length of its ByteSource, or of all of
   * them together. Absent when one states none.
   */
  totalBytes?: number;
};

/** Bytes were sent. */
export type UploadProgressProgress = {
  phase: 'progress';
  /** How many bytes are sent so far. */
  bytesUploaded: number;
  /**
   * How many bytes the upload is: the length of its ByteSource, or of all of
   * them together. Absent when one states none.
   */
  totalBytes?: number;
};

/** The upload ended: the resource it made, or added a representation to. */
export type UploadProgressFinished = {
  phase: 'finished';
  resourceId: components['schemas']['ResourceId'];
};

/**
 * Discriminant, sharing the `kind` field with the
 * ExtractedText/ExtractionDeclined members so the whole answer is one flat
 * union.
 *
 * `not-yet` — the resource's media type has text that is derived by reading its
 * content, and nobody has added a text read from the display's present bytes.
 * RETRY.
 *
 * `no-map` — the resource's media type has no derived text, or the resource has
 * no display, or none with stored bytes. TERMINAL, until it has another
 * display.
 */
export type AnchoredTextAbsentKind = 'not-yet' | 'no-map';

/**
 * What became of the text. `added`: the content has it. The rest say why
 * nothing was added. `other-media-type`: the resource has no display, or one
 * that is not of the job's `mediaType`. `already-there`: the content has an
 * anchored text, and the job does not name it as the one to replace.
 * `content-unrecorded`: the display's file holds bytes the record does not say
 * it has, as when new content was saved there and is not recorded yet.
 */
export type AnchoredTextJobDoneAnchoredText =
  'added' | 'other-media-type' | 'already-there' | 'content-unrecorded';

export type AnchoredTextUploadValue = {
  /** The bytes, as the part carries them. */
  file: components['schemas']['Binary'];
};

/**
 * W3C Web Annotation target: the id of the resource annotated, when the whole
 * of it is, or an object with source and optional selector (fragment)
 */
export type AnnotationTargetValue =
  | components['schemas']['ResourceId']
  | components['schemas']['AnnotationTarget'];

export type AnnotationReferenceTarget = {
  /** ID of resource containing the reference */
  source: components['schemas']['ResourceId'];
  selector: AnnotationReferenceTargetSelector;
};

export type AnnotationReferenceTargetSelector = {
  /** The selected text that references this resource */
  exact: string;
};

/**
 * The bounds on how far the staging driver may run behind the working tree, in
 * milliseconds. A knowledge base that does not sync git stages nothing, and
 * reads neither.
 */
export type ArchivistConfigStaging = {
  /**
   * The quiet period after the last change before pending changes are staged.
   */
  flushMs: number;
  /**
   * The longest a change waits to be staged while others keep arriving,
   * measured from the oldest pending change.
   */
  maxWaitMs: number;
};

/**
 * The engine each job is done with when software does it, keyed as a job
 * description is: by `jobType`, for `mark` by motivation, and for `yield` by
 * what is yielded.
 */
export type ArchivistEnginesJobs = {
  /** The engine for `mark` jobs of each motivation. */
  mark?: ArchivistEnginesJobsMark;
  /** The engine for `yield` jobs of each thing a model yields. */
  yield?: ArchivistEnginesJobsYield;
};

/** The engine for `mark` jobs of each motivation. */
export type ArchivistEnginesJobsMark = {
  highlighting?: components['schemas']['Engine'];
  commenting?: components['schemas']['Engine'];
  assessing?: components['schemas']['Engine'];
  linking?: components['schemas']['Engine'];
  tagging?: components['schemas']['Engine'];
};

/** The engine for `yield` jobs of each thing a model yields. */
export type ArchivistEnginesJobsYield = {
  resource?: components['schemas']['Engine'];
};

/** The engine each Librarian actor that calls a model asks. */
export type ArchivistEnginesActors = {
  gatherer?: components['schemas']['Engine'];
  matcher?: components['schemas']['Engine'];
};

export type ArchivistHealthActorsItem =
  'stower' | 'browser' | 'cloneTokenManager';

/** The stance the assessments are written from. */
export type AssessingJobParamsTone =
  'analytical' | 'critical' | 'balanced' | 'constructive';

export type AttributedEventValue = {
  /** Who `userId` is. */
  agent: components['schemas']['Agent'];
};

/** The type of body operation */
export type BindBodyOperationOp = 'add' | 'remove' | 'replace';

export type BrowseDirectoryFailedValue = {
  /** The path the read was asked for. */
  path: string;
};

export type BrowseDirectoryRequestSort = 'name' | 'mtime' | 'annotationCount';

export type BrowseEnginesResultResponse = {
  engines: components['schemas']['EngineEntry'][];
};

export type BrowseProfilesResultResponse = {
  /** Each a person or a program, in the order of their DIDs' bytes. */
  profiles: components['schemas']['Agent'][];
};

export type BrowseResourceResultResponse = {
  resource: components['schemas']['ResourceDescriptor'];
  /**
   * The sequence number of the resource's last event. A graph read that follows
   * a write waits for the graph projection to reach it.
   */
  lastSequence: number;
};

export type BusEventMessageId =
  | components['schemas']['PersistedEventId']
  | components['schemas']['ReplyEventId']
  | components['schemas']['EphemeralEventId'];

/**
 * Where the gap stands in the resource's record. Stated with
 * `no-last-event-id`, and with no other reason.
 */
export type BusResumeGapMetadata = {
  /**
   * The gap stands for every event up to this one, and those after it follow on
   * the stream. The message's id carries it (PersistedEventId), so it is sent
   * back as the scope's `lastEventId`. 0 when the gap stands before the first
   * event.
   */
  sequenceNumber: number;
};

/**
 * `no-last-event-id`: the entry carried no watermark.
 * `unparseable-last-event-id`: the watermark is not a PersistedEventId.
 * `scope-mismatch`: it names another scope. `retention-exceeded`: the record no
 * longer holds the events after it (what it still holds is replayed first).
 * `query-error`: the record could not be read, for an entry with a watermark or
 * with none.
 */
export type BusResumeGapReason =
  | 'no-last-event-id'
  | 'unparseable-last-event-id'
  | 'scope-mismatch'
  | 'retention-exceeded'
  | 'query-error';

export type BusSubscribeRequestScopedItem = {
  /** Resource scope (a resourceId). */
  scope: components['schemas']['ResourceId'];
  /** Channels to subscribe within this scope. */
  channels: string[];
  /**
   * This scope's last-seen PersistedEventId. The gateway replays this scope's
   * persisted events after it — those on the entry's channels — before the live
   * tail, and writes a scoped `bus:resume-gap` (BusResumeGap) when it cannot
   * cover the gap. Absent for a scope the client has been given no such id on:
   * the gateway then writes a `bus:resume-gap` whose id is one.
   */
  lastEventId?: string;
};

export type ClientConnectionStatesStatesItem = {
  state: components['schemas']['ConnectionState'];
  /** What the state is, in prose. */
  meaning: string;
  /**
   * The states it can move to, in ConnectionState's order; none for a terminal
   * state.
   */
  moves: components['schemas']['ConnectionState'][];
};

export type ClientOptionDefaultsDefaultsItem = {
  /**
   * What takes the option, as definitions/tables/client/surface.ml names it: a
   * namespace's method, or a module's function, the two joined by a dot.
   */
  method: string;
  /** The parameter it is, or the parameter whose member it is. */
  parameter: string;
  /**
   * The member of the parameter it is, where the parameter is an object of
   * options. Absent: the parameter itself.
   */
  option?: string;
  value: unknown;
  /**
   * What the parameter is. Left out where it is the SDK's own: its error, which
   * no schema states.
   */
  schema?: ClientOptionDefaultsDefaultsItemSchema;
  /**
   * Where in the request the method sends it, as a JSON Pointer into a case's
   * `sends`. Absent: the option is not sent, and only changes what the client
   * does.
   */
  sends?: string;
  /** What the option is, in prose. */
  docs: string;
};

/**
 * What the parameter is. Left out where it is the SDK's own: its error, which
 * no schema states.
 */
export type ClientOptionDefaultsDefaultsItemSchema =
  | ClientOptionDefaultsDefaultsItemSchemaReference
  | ClientOptionDefaultsDefaultsItemSchemaDateTime
  | ClientOptionDefaultsDefaultsItemSchemaTypeParameter
  | ClientOptionDefaultsDefaultsItemSchemaDecided;

export type ClientOptionDefaultsDefaultsItemSchemaReference = {
  /**
   * The $id of a component, a member within one, or a client type of
   * definitions/schemas/client/types: an object is always one of these, so that
   * it is named.
   */
  $ref: string;
  /**
   * What each of the client type's type parameters is here, by its name: a type
   * parameter of the unit it is given in, or a schema a value decides; one for
   * each the client type's x-xynolog-typeParameters states, and only where it
   * states any.
   */
  typeArguments?: {
    [
      key: string
    ]: ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValue;
  };
};

export type ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValue =
  | ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueTypeParameter
  | ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecided;

export type ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueTypeParameter =
  {
    /**
     * A type parameter of the state unit the member is of, by its name: what it
     * is, the unit's maker says.
     */
    typeParameter: string;
  };

export type ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecided =
  {
    /** What a value decides: the schema a table names for it. */
    decided: ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecidedDecided;
  };

/** What a value decides: the schema a table names for it. */
export type ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecidedDecided =
  {
    /** What decides it. */
    by: ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecidedDecidedBy;
    /**
     * The table that names the schema: `takes`, the member's own, by each of the
     * enum's values in its order; `channels`, what
     * definitions/tables/bus/registry.ml states a channel carries; `request` and
     * `result`, what it states an operation's request or its result carries.
     */
    in: ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecidedDecidedIn;
  };

/** What decides it. */
export type ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecidedDecidedBy =
  | ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecidedDecidedByByMember
  | ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecidedDecidedByByParameter;

export type ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecidedDecidedByByMember =
  {
    /**
     * A member beside the function, whose value is of an enum: the schema is what
     * the function's `takes` names for it.
     */
    member: string;
  };

export type ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecidedDecidedByByParameter =
  {
    /**
     * Another parameter of the function, whose value names a channel or an
     * operation of definitions/tables/bus/registry.ml: the schema is what the
     * registry states the channel, or the operation's request or result, carries.
     */
    parameter: string;
  };

/**
 * The table that names the schema: `takes`, the member's own, by each of the
 * enum's values in its order; `channels`, what
 * definitions/tables/bus/registry.ml states a channel carries; `request` and
 * `result`, what it states an operation's request or its result carries.
 */
export type ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecidedDecidedIn =
  'takes' | 'channels' | 'request' | 'result';

export type ClientOptionDefaultsDefaultsItemSchemaDateTime = {
  /** The value's type, where no component states one. */
  type: ClientOptionDefaultsDefaultsItemSchemaDateTimeType;
  /** The least an integer may be. */
  minimum?: number;
  /** The most an integer may be. */
  maximum?: number;
  /** The string's format, where it has one: `date-time` is an RFC 3339 time. */
  format?: 'date-time';
  /** What the value is. */
  description: string;
};

/** The value's type, where no component states one. */
export type ClientOptionDefaultsDefaultsItemSchemaDateTimeType =
  'integer' | 'string' | 'boolean';

export type ClientOptionDefaultsDefaultsItemSchemaTypeParameter = {
  /**
   * A type parameter of the state unit the member is of, by its name: what it
   * is, the unit's maker says.
   */
  typeParameter: string;
};

export type ClientOptionDefaultsDefaultsItemSchemaDecided = {
  /** What a value decides: the schema a table names for it. */
  decided: ClientOptionDefaultsDefaultsItemSchemaDecidedDecided;
};

/** What a value decides: the schema a table names for it. */
export type ClientOptionDefaultsDefaultsItemSchemaDecidedDecided = {
  /** What decides it. */
  by: ClientOptionDefaultsDefaultsItemSchemaDecidedDecidedBy;
  /**
   * The table that names the schema: `takes`, the member's own, by each of the
   * enum's values in its order; `channels`, what
   * definitions/tables/bus/registry.ml states a channel carries; `request` and
   * `result`, what it states an operation's request or its result carries.
   */
  in: ClientOptionDefaultsDefaultsItemSchemaDecidedDecidedIn;
};

/** What decides it. */
export type ClientOptionDefaultsDefaultsItemSchemaDecidedDecidedBy =
  | ClientOptionDefaultsDefaultsItemSchemaDecidedDecidedByByMember
  | ClientOptionDefaultsDefaultsItemSchemaDecidedDecidedByByParameter;

export type ClientOptionDefaultsDefaultsItemSchemaDecidedDecidedByByMember = {
  /**
   * A member beside the function, whose value is of an enum: the schema is what
   * the function's `takes` names for it.
   */
  member: string;
};

export type ClientOptionDefaultsDefaultsItemSchemaDecidedDecidedByByParameter =
  {
    /**
     * Another parameter of the function, whose value names a channel or an
     * operation of definitions/tables/bus/registry.ml: the schema is what the
     * registry states the channel, or the operation's request or result, carries.
     */
    parameter: string;
  };

/**
 * The table that names the schema: `takes`, the member's own, by each of the
 * enum's values in its order; `channels`, what
 * definitions/tables/bus/registry.ml states a channel carries; `request` and
 * `result`, what it states an operation's request or its result carries.
 */
export type ClientOptionDefaultsDefaultsItemSchemaDecidedDecidedIn =
  'takes' | 'channels' | 'request' | 'result';

export type ClientRefreshQueriesItem =
  ClientRefreshQueriesItemAsks | ClientRefreshQueriesItemReads;

/**
 * A live query that asks an operation of the registry, by its request's
 * channel.
 */
export type ClientRefreshQueriesItemAsks = {
  /** A query, by its name. */
  name: string;
  /** What one is kept per; absent, the knowledge base has one. */
  per?: ClientRefreshQueriesItemAsksPer;
  /** The channel's name. */
  asks: string;
  /** Its answers are kept across a client's lives. */
  persisted?: true;
  /** A reference to the schema of its value. */
  value: ClientRefreshQueriesItemAsksValue;
  /** What it is, in prose. */
  docs: string;
};

/** What one is kept per; absent, the knowledge base has one. */
export type ClientRefreshQueriesItemAsksPer =
  | 'resource'
  | 'annotation'
  | 'filters'
  | 'resource-filters'
  | 'conversation'
  | 'conversation-run';

/** A reference to the schema of its value. */
export type ClientRefreshQueriesItemAsksValue = {
  /**
   * The $id of the schema of what its cache holds for a key: a component, or a
   * member within one.
   */
  $ref: string;
};

/** A live query that reads a GET of the gateway's API. */
export type ClientRefreshQueriesItemReads = {
  /** A query, by its name. */
  name: string;
  /** What one is kept per; absent, the knowledge base has one. */
  per?: ClientRefreshQueriesItemReadsPer;
  /** The GET of the gateway's API it reads. */
  reads: string;
  /** Its answers are kept across a client's lives. */
  persisted?: true;
  /** A reference to the schema of its value. */
  value: ClientRefreshQueriesItemReadsValue;
  /** What it is, in prose. */
  docs: string;
};

/** What one is kept per; absent, the knowledge base has one. */
export type ClientRefreshQueriesItemReadsPer =
  | 'resource'
  | 'annotation'
  | 'filters'
  | 'resource-filters'
  | 'conversation'
  | 'conversation-run';

/** A reference to the schema of its value. */
export type ClientRefreshQueriesItemReadsValue = {
  /**
   * The $id of the schema of what its cache holds for a key: a component, or a
   * member within one.
   */
  $ref: string;
};

export type ClientRefreshRefreshItem =
  ClientRefreshRefreshItemOn | ClientRefreshRefreshItemStream;

/** A row for a channel's events. */
export type ClientRefreshRefreshItemOn = {
  /** The channel's name. */
  on: string;
  /** Which of a channel's two ways of event the row is for. */
  when?: ClientRefreshRefreshItemOnWhen;
  /** Which keys the row reaches: the event's subject, or every key held. */
  reach?: ClientRefreshRefreshItemOnReach;
  /** Where in the event a subject row finds what it names. */
  names?: ClientRefreshRefreshItemOnNames;
  /**
   * A way into the event's payload: the names of the members it passes through
   * and of its own, joined by dots.
   */
  carries?: string;
  /** The queries asked again. */
  refetches?: string[];
  /** The queries whose new value the event carries. */
  writes?: string[];
  /** The queries whose entity the event says is gone. */
  removes?: string[];
  /** What it is, in prose. */
  docs: string;
};

/** Which of a channel's two ways of event the row is for. */
export type ClientRefreshRefreshItemOnWhen = 'enriched' | 'unenriched';

/** Which keys the row reaches: the event's subject, or every key held. */
export type ClientRefreshRefreshItemOnReach = 'subject' | 'held';

/** Where in the event a subject row finds what it names. */
export type ClientRefreshRefreshItemOnNames = {
  /**
   * A way into the event's payload: the names of the members it passes through
   * and of its own, joined by dots.
   */
  resource?: string;
  /**
   * A way into the event's payload: the names of the members it passes through
   * and of its own, joined by dots.
   */
  annotation?: string;
  /**
   * A way into the event's payload: the names of the members it passes through
   * and of its own, joined by dots.
   */
  conversation?: string;
  /**
   * A way into the event's payload: the names of the members it passes through
   * and of its own, joined by dots.
   */
  run?: string;
};

/** A row for what befalls the stream itself. */
export type ClientRefreshRefreshItemStream = {
  /**
   * `reopened`, the stream open again after a drop; or `unreadable`, an event
   * that cannot be read.
   */
  stream: ClientRefreshRefreshItemStreamStream;
  /** Which keys the row reaches: the event's subject, or every key held. */
  reach?: ClientRefreshRefreshItemOnReach;
  /** The queries asked again. */
  refetches?: string[];
  /** What it is, in prose. */
  docs: string;
};

/**
 * `reopened`, the stream open again after a drop; or `unreadable`, an event
 * that cannot be read.
 */
export type ClientRefreshRefreshItemStreamStream = 'reopened' | 'unreadable';

export type ClientTestingFaultActionsItem = {
  /** The fault's type's name. */
  name: string;
  /** The word that names the fault in a request log. */
  kind: string;
  /** What it is, in prose. */
  docs: string;
  /** The whole numbers the fault carries, by name. */
  holds: string[];
};

export type ClientTestingDelayMs = {
  /** What it is, in prose. */
  docs: string;
  /** The fewest milliseconds a drawn delay is. */
  minimum: number;
  /** The most milliseconds a drawn delay is. */
  maximum: number;
};

export type ClientTestingScheduleLength = {
  /** What it is, in prose. */
  docs: string;
  /** The fewest faults a drawn schedule is of. */
  minimum: number;
  /** The most faults a drawn schedule is of. */
  maximum: number;
};

export type ClientTestingSlack = {
  /** What it is, in prose. */
  docs: string;
  /** How many times its reckoned bound a case is given. */
  times: number;
};

export type ClientTestingDeliveryOps = {
  /** What it is, in prose. */
  docs: string;
  /** The steps an interleaving is of. */
  ops: string[];
};

export type ClientTestingRecordsItem = {
  /** The record's type's name. */
  name: string;
  /** What it is, in prose. */
  docs: string;
  /**
   * The record's members, named as definitions/tables/client/surface.ml names
   * members.
   */
  members: string[];
};

/** The voice the comments are written in. */
export type CommentingJobParamsTone =
  'scholarly' | 'explanatory' | 'conversational' | 'technical';

/**
 * A live case's tier: `fleet`, what every SDK with a live layer does, or
 * `parity`, what one that implements all of CACHE-SEMANTICS does.
 */
export type ConformanceCaseTier = 'fleet' | 'parity';

/**
 * Run the client exporting to an OTLP receiver, with an OpenTelemetry tracer
 * installed. `recorded`: its sampler records every span, and once the client
 * has exited what it exported is held to
 * definitions/tables/sdk_telemetry/telemetry.ml; a worker case also holds the
 * worker to a trace of its own for each job it ran
 * (conformance/worker/README.md). `dropped`: its sampler drops every span
 * (OTEL_TRACES_SAMPLER `always_off`), and once the client has exited it has
 * exported the table's metrics and no span. Absent, the client runs with no
 * tracer installed and exports nothing.
 */
export type ConformanceCaseTelemetry = 'recorded' | 'dropped';

/** The driver can take operations. */
export type ConformanceDriverLineReady = {
  /** Written once. */
  ready: true;
};

/** The operation succeeded. */
export type ConformanceDriverLineOk = {
  /** The operation's id. */
  id: number;
  ok: unknown;
};

/** The SDK failed the operation. */
export type ConformanceDriverLineFailed = {
  /** The operation's id. */
  id: number;
  /** The failure. */
  error: components['schemas']['ConformanceFailure'];
};

/** The suite abandoned the operation, and the SDK reported nothing else. */
export type ConformanceDriverLineAbandoned = {
  /** The operation's id. */
  id: number;
  /** It was abandoned. */
  abandoned: true;
};

/**
 * The driver has no such operation. It says so at once, before it reads its
 * next operation.
 */
export type ConformanceDriverLineUnsupported = {
  /** The operation's id. */
  id: number;
  /** It has none. */
  unsupported: true;
};

/**
 * The suite's arguments made no sense: the suite's mistake, never the SDK's.
 */
export type ConformanceDriverLineMisuse = {
  /** The operation's id. */
  id: number;
  /** What made no sense. */
  misuse: string;
};

/** The transport's connection state changed. */
export type ConformanceDriverLineState = {
  /**
   * The state it is in now: one a case's `state` step names
   * (definitions/schemas/conformance/conformance_step.ml), or another the case
   * never waits for.
   */
  state: string;
};

/** A frame was delivered on a channel the driver listens to. */
export type ConformanceDriverLineFrame = {
  /** The frame. */
  frame: ConformanceDriverLineFrameFrame;
};

/** The frame. */
export type ConformanceDriverLineFrameFrame = {
  /** The channel. */
  channel: string;
  payload?: unknown;
  /** The frame's correlation id, when it has one. */
  correlationId?: string;
  /** The frame's scope, when it has one. */
  scope?: components['schemas']['ResourceId'];
  /**
   * The trace the frame was delivered in
   * (definitions/schemas/client/types/delivered.ml `trace`), when it was
   * delivered in one: absent when its subscriber was handed none.
   */
  trace?: components['schemas']['TraceCarrier'];
};

/** The error stream carried a failure. */
export type ConformanceDriverLineErrorStream = {
  /** The failure. */
  error: components['schemas']['ConformanceFailure'];
};

/** An upload reported how much of it has been sent. */
export type ConformanceDriverLineProgress = {
  /** The report. */
  progress: ConformanceDriverLineProgressProgress;
};

/** The report. */
export type ConformanceDriverLineProgressProgress = {
  /** The `upload` operation's id. */
  upload: number;
  /** How many bytes it has sent. */
  bytesUploaded: number;
  /**
   * How many it will send. Absent for an upload whose source states no length.
   */
  totalBytes?: number;
};

/** The live driver: an observer was given a state. */
export type ConformanceDriverLineEmission = {
  /** The emission. */
  emission: ConformanceDriverLineEmissionEmission;
};

/** The emission. */
export type ConformanceDriverLineEmissionEmission = {
  /** The observer. */
  observer: string;
  /** The state. */
  state: ConformanceDriverLineEmissionEmissionState;
};

/** The state. */
export type ConformanceDriverLineEmissionEmissionState =
  | ConformanceDriverLineEmissionEmissionStatePending
  | ConformanceDriverLineEmissionEmissionStateReady
  | ConformanceDriverLineEmissionEmissionStateFailed;

export type ConformanceDriverLineEmissionEmissionStatePending = {
  /** Nothing to show yet. */
  status: 'pending';
};

export type ConformanceDriverLineEmissionEmissionStateReady = {
  /** A value to show. */
  status: 'ready';
  value: unknown;
};

export type ConformanceDriverLineEmissionEmissionStateFailed = {
  /** The query failed. */
  status: 'failed';
  /** The failure. */
  error: components['schemas']['ConformanceFailure'];
};

/** The live driver: the observer's live query completed. */
export type ConformanceDriverLineCompleted = {
  /** The observer. */
  completed: string;
};

/** A worker driver: its worker claimed a job. */
export type ConformanceDriverLineClaimed = {
  /** The job the worker holds. */
  claimed: components['schemas']['ConformanceHeldJob'];
};

/** A worker driver: a claim was refused. */
export type ConformanceDriverLineRefused = {
  /**
   * The refusal: with a code when the bus refused it, with none when the worker
   * did.
   */
  refused: components['schemas']['ConformanceFailure'];
};

/** A worker driver: a held job's cancellation was signalled. */
export type ConformanceDriverLineSignalled = {
  /** The job's id. */
  signalled: string;
};

/** A worker driver: a held job stalled. */
export type ConformanceDriverLineStalled = {
  /** The job's id. */
  stalled: string;
};

/**
 * The params the worker hands out, as its verb's: a `mark` job's MarkJobParams,
 * a `yield` job's YieldJobParams, without what the dispatcher adds
 * (contract/WORKER-CONTRACT.md R3).
 */
export type ConformanceHeldJobDescription =
  | components['schemas']['MarkJobParams']
  | components['schemas']['YieldJobParams'];

/** One SDK's drivers. */
export type ConformanceImplementationsSdksValue = {
  /**
   * How its wire driver is started. A command and its arguments, as the harness
   * starts it. An argument that starts with ./ or ../ is a path, resolved
   * against the manifest's own directory; every other is passed as written.
   */
  wire?: string[];
  /**
   * How its live driver is started, and the tier of the live corpus the SDK is
   * held to.
   */
  live?: ConformanceImplementationsSdksValueLive;
  /**
   * How its worker driver is started, when the SDK has a worker's surface
   * (conformance/worker/README.md). A command and its arguments, as the harness
   * starts it. An argument that starts with ./ or ../ is a path, resolved
   * against the manifest's own directory; every other is passed as written.
   */
  worker?: string[];
  /**
   * The wire cases its driver cannot be put through, by the case's name, each
   * with why. The suite holds an exemption as it holds a case: the driver must
   * answer unsupported to what the case asks, or the exemption is stale.
   */
  exempt?: { [key: string]: string };
};

/**
 * How its live driver is started, and the tier of the live corpus the SDK is
 * held to.
 */
export type ConformanceImplementationsSdksValueLive = {
  /**
   * How its live driver is started. A command and its arguments, as the harness
   * starts it. An argument that starts with ./ or ../ is a path, resolved
   * against the manifest's own directory; every other is passed as written.
   */
  command: string[];
  /**
   * A live case's tier: `fleet`, what every SDK with a live layer does, or
   * `parity`, what one that implements all of CACHE-SEMANTICS does.
   */
  tier: ConformanceCaseTier;
};

/** Name values for later steps. */
export type ConformanceStepLet = {
  /** Each name, and the value it takes. */
  let: { [key: string]: unknown };
};

/**
 * Ask the driver for an operation. It must succeed, with `returns` when given,
 * or fail with `fails`. With `as`, the step does not wait: a later `settles`
 * step does.
 */
export type ConformanceStepDriver = {
  /** The operation (conformance/sdk/README.md, "Operations"). */
  driver: string;
  /** The operation's arguments. */
  with?: { [key: string]: unknown };
  returns?: unknown;
  fails?: unknown;
  /** The operation's name, for the `settles` or `abandon` step that ends it. */
  as?: string;
};

/** Abandon an operation started with `as`, as its caller would. */
export type ConformanceStepAbandon = {
  /** The operation. */
  abandon: string;
};

/**
 * An operation started with `as` settles: it succeeded, with `returns` when
 * given; or failed with `fails`; or, `abandoned`, it ended because the case
 * abandoned it and reported nothing.
 */
export type ConformanceStepSettles = {
  /** The operation. */
  settles: string;
  returns?: unknown;
  fails?: unknown;
  /** It ended because the case abandoned it. */
  abandoned?: true;
};

/**
 * The next request the client put on the wire is this operation, with each
 * field given.
 */
export type ConformanceStepWire = {
  /** The operation of the gateway's API, by its method and path. */
  wire: string;
  /**
   * When it is read: on arrival, once answered (the default), or once its
   * stream has caught up.
   */
  at?: ConformanceStepWireAt;
  /** The status it was answered with. */
  status?: components['schemas']['HttpStatus'];
  params?: unknown;
  body?: unknown;
  token?: unknown;
  /**
   * The request's headers named here, each as a pattern; headers not named are
   * not compared.
   */
  headers?: { [key: string]: unknown };
  answer?: unknown;
  /** The request's name, for a later step. */
  as?: string;
  /** A request named earlier, which was answered before this one arrived. */
  follows?: string;
  /**
   * A request named earlier, answered with a Retry-After, which this one waited
   * out.
   */
  waited?: string;
};

/**
 * When it is read: on arrival, once answered (the default), or once its stream
 * has caught up.
 */
export type ConformanceStepWireAt = 'arrival' | 'answer' | 'live';

/** The stream a wire step named has carried this frame to the client. */
export type ConformanceStepCarried = {
  /** The stream. */
  carried: string;
  is: unknown;
};

/**
 * The request a `wire` step named has ended with no answer reaching the client:
 * the client closed it, or the proxy kept the gateway's answer from it
 * (`answer-lost`).
 */
export type ConformanceStepClosed = {
  /** The request. */
  closed: string;
};

/**
 * An upload started with `as`, and not yet settled, has reported all of it
 * sent: every report states the same total, none states less than the one
 * before, and the last states the total.
 */
export type ConformanceStepProgress = {
  /** The upload. */
  progress: string;
};

/** The transport comes to report this state. */
export type ConformanceStepState = {
  /** The state. */
  state: components['schemas']['ConnectionState'];
};

/**
 * The transport is in this state and has reported no other since the case last
 * read its state.
 */
export type ConformanceStepStays = {
  /** The state. */
  stays: components['schemas']['ConnectionState'];
};

/** The next frame the client delivers on this channel is this one. */
export type ConformanceStepFrame = {
  /** The channel. */
  frame: string;
  is: unknown;
};

/**
 * The client delivers this many more frames on this channel. What they are is
 * held, as every frame is, to what the gateway sent.
 */
export type ConformanceStepFrames = {
  /** The channel. */
  frames: string;
  /** How many more. */
  count: number;
};

/** The next failure on the client's error stream is this one. */
export type ConformanceStepError = {
  error: unknown;
};

/**
 * The backend does something (conformance/sdk/README.md, "Backend directives").
 */
export type ConformanceStepBackend = {
  /** The directive. */
  backend: ConformanceStepBackendBackend;
  /** The directive's arguments. */
  with?: { [key: string]: unknown };
  /**
   * On an `emit` alone: its payload is one a client turns away, and how
   * (conformance/sdk/README.md, "Backend directives"). Every corpus walk reads
   * it, and reads every other payload whole.
   */
  turnedAway?: ConformanceStepBackendTurnedAway;
};

/** The directive. */
export type ConformanceStepBackendBackend =
  | 'listen'
  | 'emit'
  | 'record'
  | 'content'
  | 'description'
  | 'annotations'
  | 'representation'
  | 'conversation'
  | 'conversation-run'
  | 'uploaded'
  | 'added'
  | 'address-opened'
  | 'refuse'
  | 'unanswered'
  | 'answer-lost'
  | 'hold'
  | 'release'
  | 'rechunk'
  | 'carry'
  | 'cut'
  | 'down'
  | 'up'
  | 'archivist';

/**
 * On an `emit` alone: its payload is one a client turns away, and how
 * (conformance/sdk/README.md, "Backend directives"). Every corpus walk reads
 * it, and reads every other payload whole.
 */
export type ConformanceStepBackendTurnedAway =
  'refused' | ConformanceStepBackendTurnedAwayObject;

export type ConformanceStepBackendTurnedAwayObject = {
  /**
   * The members a client reads the payload without, each named by the names of
   * the members it is within and its own joined by dots: what it holds there is
   * no value it recognizes, which a reader leaves out.
   */
  readWithout: string[];
};

/** The client puts nothing more on the wire for this many milliseconds. */
export type ConformanceStepQuiet = {
  /** How long, in milliseconds. */
  quiet: number;
};

/** Live: an observer, named by `as`, begins observing a live query. */
export type ConformanceStepObserve = {
  /** The live query. */
  observe: ConformanceStepObserveObserve;
  /** The observer. */
  as: string;
};

/** The live query. */
export type ConformanceStepObserveObserve = {
  /** The live query, by its name in definitions/tables/client/refresh.ml. */
  query: string;
  resource?: unknown;
  annotation?: unknown;
  conversation?: unknown;
  run?: unknown;
  search?: unknown;
  filters?: unknown;
};

/** Live: the observer stops observing. */
export type ConformanceStepLeave = {
  /** The observer. */
  leave: string;
};

/** Live: the observer comes to hold this state. */
export type ConformanceStepReaches = {
  /** The observer. */
  reaches: string;
  state: unknown;
};

/** Live: the state the observer holds now is this one. */
export type ConformanceStepHolds = {
  /** The observer. */
  holds: string;
  state: unknown;
};

/** Live: the observer's live query completes. */
export type ConformanceStepCompletes = {
  /** The observer. */
  completes: string;
};

/**
 * Live: the next requests the client makes of a service are these, in whatever
 * order it makes them.
 */
export type ConformanceStepFetches = {
  /** The requests. */
  fetches: ConformanceStepFetchesFetchesItem[];
};

export type ConformanceStepFetchesFetchesItem =
  | components['schemas']['ConformanceBusFetch']
  | components['schemas']['ConformanceHttpFetch'];

/** Live: the client's stream comes to name exactly these scopes. */
export type ConformanceStepScopes = {
  /** The scopes. */
  scopes: unknown[];
};

/**
 * A worker case: the next job the worker reports as claimed, as it read the
 * record.
 */
export type ConformanceStepClaimed = {
  claimed: unknown;
};

/** A worker case: the next refusal of a claim the worker reports. */
export type ConformanceStepRefused = {
  refused: unknown;
};

/**
 * A worker case: the next held job whose cancellation the worker says was
 * signalled.
 */
export type ConformanceStepSignalled = {
  signalled: unknown;
};

/** A worker case: the next held job the worker says has stalled. */
export type ConformanceStepStalled = {
  stalled: unknown;
};

/**
 * What the summary is of: the resource the annotation is on, and the
 * annotation's entity types.
 */
export type ContextualSummaryResponseRelevantFields = {
  resourceId: components['schemas']['ResourceId'];
  resourceName: string;
  entityTypes: string[];
};

export type ContextualSummaryResponseContext = {
  before?: string;
  selected: string;
  after?: string;
};

/** A command. */
export type ControlCliCommandsValue = {
  /**
   * The Go function in cli/internal/launcher whose switch reads the command's
   * options.
   */
  parser: string;
  /** The method's name. */
  method: string;
  /** The command's operands, which no switch reads by name. */
  positionals?: ControlCliCommandsValuePositionalsItem[];
  /** Each option, by its flag. */
  flags: { [key: string]: ControlCliCommandsValueFlagsValue };
};

export type ControlCliCommandsValuePositionalsItem =
  | ControlCliCommandsValuePositionalsItemFields
  | ControlCliCommandsValuePositionalsItemCliOnly;

/** An operand that becomes params fields. */
export type ControlCliCommandsValuePositionalsItemFields = {
  /** The operand, as its usage writes it. */
  name: string;
  /** The params fields it becomes, each `<method>.<field path>`. */
  fields: string[];
};

/** An operand the API has no place for. */
export type ControlCliCommandsValuePositionalsItemCliOnly = {
  /** The operand, as its usage writes it. */
  name: string;
  /** Why it has no place in the API. */
  cliOnly: string;
};

export type ControlCliCommandsValueFlagsValue =
  | ControlCliCommandsValueFlagsValueFields
  | ControlCliCommandsValueFlagsValueMethod
  | ControlCliCommandsValueFlagsValueCliOnly;

/** An option that becomes params fields. */
export type ControlCliCommandsValueFlagsValueFields = {
  /** The params fields it becomes, each `<method>.<field path>`. */
  fields: string[];
  /** What else a reader of the row must know. */
  notes?: string;
};

/** An option that selects a method. */
export type ControlCliCommandsValueFlagsValueMethod = {
  /** The method's name. */
  method: string;
};

/** An option the API has no place for. */
export type ControlCliCommandsValueFlagsValueCliOnly = {
  /** Why it has no place in the API. */
  cliOnly: string;
};

export type ControlRpcCodesCodesItem = {
  /** The JSON-RPC error's code. */
  number: number;
  /** Its name, as every SDK names it. */
  name: string;
  /** When the launcher answers with it, in prose, by the contract's rules. */
  docs: string;
  /** The data every answer under it carries, whatever failed. */
  data?: components['schemas']['ErrorData'];
};

/**
 * The key whose shard is in the path: a resource's id, or a storage-uri entry's
 * `uri`. Absent where the path has no shard.
 */
export type DerivedFileShardedBy = 'resourceId' | 'uri';

/**
 * The JetStream broker holding the job queue, whose layout is
 * definitions/tables/jobs/storage.ml.
 */
export type DispatcherConfigQueue = {
  /** The broker's address (`host:port`, or several, comma-separated). */
  servers: string;
  /**
   * The environment variable holding the broker user, when the broker requires
   * one.
   */
  userEnv?: string;
  /**
   * The environment variable holding the broker password, when the broker
   * requires one.
   */
  passwordEnv?: string;
};

/**
 * The queue's clocks, in milliseconds. None of them is on how long a job is
 * held. The launcher writes the values a deployment runs with; a test harness
 * shrinks them.
 */
export type DispatcherConfigTiming = {
  /** How soon the Steward asks again for what it could not read or ask for. */
  askAgainMs: number;
  /**
   * How long the broker waits, after this dispatcher stops renewing a job's
   * lease, before redelivering its message.
   */
  ackWaitMs: number;
  /**
   * How long the queue keeps a job once it has ended, and a job record that
   * does not decode after its last write. Past it no list and no status gives
   * the job.
   */
  retentionMs: number;
  /**
   * How often the jobs and records past `retentionMs` are announced as let go
   * of, and deleted, and how often the Steward looks at every resource.
   */
  retentionSweepMs: number;
  /**
   * The least time between two progress writes for one job. A report that comes
   * sooner waits, in place of any that waits already, and is written when this
   * has passed.
   */
  progressWriteIntervalMs: number;
  /**
   * How long the dispatcher waits at boot for the broker before it exits, so
   * that a restart policy can retry.
   */
  bootDeadlineMs: number;
};

export type EnrichedResourceEventValue = {
  /**
   * Populated for events that mutate an annotation (mark:added,
   * mark:body-updated, mark:removed). Carries the post-materialization
   * annotation as it exists in the view, so subscribers can update local caches
   * in-place without refetching. Absent for events that don't touch
   * annotations.
   */
  annotation?: components['schemas']['Annotation'];
};

/** Why a bus request did not resolve. */
export type ErrorsCodesBusRequest = {
  /**
   * Its documentation, in prose: what a generated type or member says of it.
   */
  docs: string;
  /** The code, as every SDK names it. */
  unrecognizedFailure: string;
  /**
   * Each code, and the wire's `CommandError.code` it restates, where it
   * restates one.
   */
  codes: ErrorsCodesBusRequestCodesItem[];
};

export type ErrorsCodesBusRequestCodesItem = {
  /** The code, as every SDK names it. */
  code: string;
  /**
   * Its documentation, in prose: what a generated type or member says of it.
   */
  docs: string;
  /**
   * Machine-readable failure class, for consumers that must BRANCH on why a
   * command failed rather than log it. Optional and deliberately sparse: absent
   * means 'no class declared', and every existing failure stays that way. An
   * enum rather than a free string so the vocabulary has an owner — an
   * unconstrained code is a mirror with no gate, and adding one should be a
   * deliberate spec change. `message` remains the human-readable text and is
   * unaffected. Members: `peer-unavailable` — the channel this command was sent
   * on has no subscriber, i.e. the service that answers it has not connected
   * yet, or it could not reach or write what it needs for an answer: the
   * record, or its own store. Transient by nature, which is what distinguishes
   * it from a refusal: retrying is the correct response. `not-found` — what
   * this command named is not here: a resource, or an annotation on one, that
   * this knowledge base as the Archivist holds it does not have, or a job the
   * queue has no record of. A verdict, not a symptom, so unlike
   * `peer-unavailable` retrying is pointless. Of `browse:resource-requested` it
   * is never the answer of a view that is missing or behind, so a consumer may
   * act destructively on that one (the SDK deletes a restored tab). Absence is
   * not denial: a future 'exists, but not for you' must travel as its own code,
   * never as this one. `not-registered` — a `job:claim` for a worker that its
   * account has not registered, or no longer. Registering again mends it.
   * `none-pending` — a declined claim, not an error: the queue has no job that
   * the worker takes. Nothing went wrong; the one code a consumer PARKS on,
   * meaning 'nothing to do until a job is announced'. Emitted by `job:claim`
   * only.
   */
  wire?: CommandErrorCode;
};

/** The transport-neutral failure vocabulary. */
export type ErrorsCodesTransport = {
  /**
   * Its documentation, in prose: what a generated type or member says of it.
   */
  docs: string;
  /** The code, as every SDK names it. */
  unclassified: string;
  /** Each code, and the HTTP statuses it is read from. */
  codes: ErrorsCodesTransportCodesItem[];
};

export type ErrorsCodesTransportCodesItem =
  | ErrorsCodesTransportCodesItemStatus
  | ErrorsCodesTransportCodesItemStatusFrom
  | ErrorsCodesTransportCodesItemNoStatus;

/** A code read from one HTTP status. */
export type ErrorsCodesTransportCodesItemStatus = {
  /** The code, as every SDK names it. */
  code: string;
  /**
   * Its documentation, in prose: what a generated type or member says of it.
   */
  docs: string;
  status: components['schemas']['HttpStatus'];
  /**
   * The limit refusals read as this code and not as the code of their status:
   * each a status and the LimitRefusal `code` it carries, as a row of
   * definitions/tables/gateway/messages.ml states them.
   */
  limitRefusals?: ErrorsCodesTransportCodesItemStatusLimitRefusalsItem[];
};

export type ErrorsCodesTransportCodesItemStatusLimitRefusalsItem = {
  status: components['schemas']['HttpStatus'];
  /**
   * `streams`: the principal already holds as many streams as its coefficient
   * of `x-xynolog-limits.streamsPerPrincipal` allows. `emit-rate`: the
   * principal's emits have used its bucket, whose rate and burst are its
   * coefficient of `x-xynolog-limits.emitsPerPrincipal`, per gateway process.
   * `unanswered-requests`: the client already awaits as many replies as
   * `BusSubscribeRequest.pendingReplies` may name. `capacity`: the gateway
   * holds as many queued bytes as it can. `refusal-rate`: the request's
   * credential was refused, and the requests its holder has had refused have
   * used their allowance; it answers only a request whose token has already
   * failed verification, so it says what a 401 says, and a client that can
   * renew its token renews it and sends the request again rather than waiting
   * (contract/TRANSPORT-CONTRACT.md § A refused credential).
   */
  code: LimitRefusalValueCode;
};

/**
 * `streams`: the principal already holds as many streams as its coefficient of
 * `x-xynolog-limits.streamsPerPrincipal` allows. `emit-rate`: the principal's
 * emits have used its bucket, whose rate and burst are its coefficient of
 * `x-xynolog-limits.emitsPerPrincipal`, per gateway process.
 * `unanswered-requests`: the client already awaits as many replies as
 * `BusSubscribeRequest.pendingReplies` may name. `capacity`: the gateway holds
 * as many queued bytes as it can. `refusal-rate`: the request's credential was
 * refused, and the requests its holder has had refused have used their
 * allowance; it answers only a request whose token has already failed
 * verification, so it says what a 401 says, and a client that can renew its
 * token renews it and sends the request again rather than waiting
 * (contract/TRANSPORT-CONTRACT.md § A refused credential).
 */
export type LimitRefusalValueCode =
  'streams' | 'emit-rate' | 'unanswered-requests' | 'capacity' | 'refusal-rate';

/** A code read from every HTTP status at or above one. */
export type ErrorsCodesTransportCodesItemStatusFrom = {
  /** The code, as every SDK names it. */
  code: string;
  /**
   * Its documentation, in prose: what a generated type or member says of it.
   */
  docs: string;
  statusFrom: components['schemas']['HttpStatus'];
};

/** A code no HTTP status is read as. */
export type ErrorsCodesTransportCodesItemNoStatus = {
  /** The code, as every SDK names it. */
  code: string;
  /**
   * Its documentation, in prose: what a generated type or member says of it.
   */
  docs: string;
};

/**
 * A vocabulary that states nothing of its codes but each one's docs: here, why
 * a job its client follows ended without a result.
 */
export type ErrorsCodesJob = {
  /**
   * Its documentation, in prose: what a generated type or member says of it.
   */
  docs: string;
  codes: ErrorsCodesJobCodesItem[];
};

export type ErrorsCodesJobCodesItem = {
  /** The code, as every SDK names it. */
  code: string;
  /**
   * Its documentation, in prose: what a generated type or member says of it.
   */
  docs: string;
};

/**
 * Why a request of the launcher's control API failed: each code, the JSON-RPC
 * code an answer carries it under, and whether a request that fails with it is
 * retryable.
 */
export type ErrorsCodesControl = {
  /**
   * Its documentation, in prose: what a generated type or member says of it.
   */
  docs: string;
  codes: ErrorsCodesControlCodesItem[];
};

export type ErrorsCodesControlCodesItem = {
  /** The code, as every SDK names it. */
  code: string;
  /**
   * Its documentation, in prose: what a generated type or member says of it.
   */
  docs: string;
  /**
   * The JSON-RPC error's code an answer carries it under: a number of
   * definitions/tables/control/rpc_codes.ml.
   */
  rpc: number;
  /**
   * Whether the same request can succeed sent again unchanged, once something
   * outside it changes (contract/LAUNCHER-CONTROL.md E3): what ErrorData's
   * retryable says of it when it is answered under its rpc. Under a code of
   * definitions/tables/control/rpc_codes.ml that states its data, the data is
   * that row's.
   */
  retryable: boolean;
};

export type ExtractedTextValue = {
  /**
   * Discriminant — both ExtractionOutcome members carry `kind`, single-valued:
   * the category here, the detail in `method`.
   */
  kind: 'extracted';
  /** How the text was extracted. */
  method: components['schemas']['ExtractionMethod'];
  /** PDF classification, when the source was a PDF. */
  pdfClass?: components['schemas']['PdfClass'];
  /**
   * How well the engine read the pixels, when any of this text came from OCR.
   */
  ocrConfidence?: components['schemas']['OcrConfidence'];
  /**
   * 1-indexed pages this extraction could not read — present only for partially
   * covered documents (class C).
   */
  unreadPages?: number[];
};

/**
 * The latest sweep's phase: `pending` before its stream first opens, `running`,
 * `done`, or `due` where the record could not be listed and the sweep is tried
 * again.
 */
export type FollowerFollowingSweep = 'pending' | 'running' | 'done' | 'due';

/** The issuer this knowledge base trusts. */
export type GatewayConfigIdentity = {
  /** The issuer URL, exactly as tokens carry it in `iss`. */
  issuer: string;
  /**
   * The claim a person's DID is built from: `did:web:<domain>:users:<its
   * value>`.
   */
  subjectClaim: string;
};

/**
 * The signal plane: `in-process`, one gateway on its own fabric; or `nats`, the
 * fabric every replica on one broker shares, which requires `servers` and a
 * broker with JetStream.
 */
export type GatewayConfigSignal = {
  type: GatewayConfigSignalType;
  /**
   * The broker's address (`host:port`, or several, comma-separated). Required
   * for `nats`.
   */
  servers?: string;
  /**
   * The environment variable holding the broker user, when the broker requires
   * one.
   */
  userEnv?: string;
  /**
   * The environment variable holding the broker password, when the broker
   * requires one.
   */
  passwordEnv?: string;
};

/**
 * What this gateway process can hold, from the memory its deployment gives it.
 * `queuedBytes`: the bytes queued for all its streams together; at it, a new
 * stream is refused with 503 (`AtCapacity`, code `capacity`) until the queues
 * drain — each stream's own bound is `x-xynolog-limits.pendingWriteBytes`.
 * `connections`: the connections it holds open at once; one past it is closed
 * unanswered. The launcher derives both from the memory it gives the gateway's
 * container.
 */
export type GatewayConfigCapacity = {
  queuedBytes: number;
  connections: number;
};

export type GatherFailedValue = {
  /** The annotation the gather was asked for. */
  annotationId: components['schemas']['AnnotationId'];
};

export type GatherResourceFailedValue = {
  /** The resource the gather was asked for. */
  resourceId: components['schemas']['ResourceId'];
};

/** The gather anchor. Discriminated on `kind`. */
export type GatheredContextFocus =
  GatheredContextFocusAnnotation | GatheredContextFocusResource;

/** Annotation-anchored focus. */
export type GatheredContextFocusAnnotation = {
  kind: 'annotation';
  /** The annotation this context was gathered for */
  annotation: components['schemas']['Annotation'];
  /** The resource containing the annotation */
  sourceResource: components['schemas']['ResourceDescriptor'];
  /** Text context around the annotation target */
  selected?: GatheredContextFocusAnnotationSelected;
  /**
   * User-provided hint to supplement or replace the selected text for search
   * and generation
   */
  userHint?: string;
  /**
   * The resource the annotation links to, if it is a resolved reference.
   * Dormant capability — produced/exposed but not yet consumed.
   */
  targetResource?: components['schemas']['ResourceDescriptor'];
  /**
   * Context about the annotation's link target. Dormant — produced/exposed but
   * not yet consumed.
   */
  targetContext?: GatheredContextFocusAnnotationTargetContext;
};

/** Text context around the annotation target */
export type GatheredContextFocusAnnotationSelected = {
  /** Text appearing before the selected passage */
  before?: string;
  /** The selected text passage (the annotation target) */
  text: string;
  /** Text appearing after the selected passage */
  after?: string;
};

/**
 * Context about the annotation's link target. Dormant — produced/exposed but
 * not yet consumed.
 */
export type GatheredContextFocusAnnotationTargetContext = {
  content: string;
  summary?: string;
};

/** Whole-resource focus. */
export type GatheredContextFocusResource = {
  kind: 'resource';
  /** The resource this context was gathered for */
  resource: components['schemas']['ResourceDescriptor'];
  summary?: string;
  suggestedReferences?: string[];
  /** Resource content (included when requested) */
  content?: GatheredContextFocusResourceContent;
};

/** Resource content (included when requested) */
export type GatheredContextFocusResourceContent = {
  /** Content of the focal resource */
  main?: string;
  /** Map of related resource IDs to their content */
  related?: { [key: string]: string };
};

/**
 * Semantically similar passages from across the knowledge base, found via
 * vector search
 */
export type GatheredContextSemanticContext = {
  /** Passages ranked by cosine similarity to the focal text */
  similar: components['schemas']['SemanticMatch'][];
  /**
   * Entity types excluded from this recall — a record of how `similar` was
   * filtered (e.g. ['Question'] so answer-generation never surfaces prior
   * questions). Absent when no exclusion was applied.
   */
  excludedEntityTypes?: string[];
};

/** Context metadata about the focal anchor and its source */
export type GatheredContextMetadata = {
  /** Type of source resource (e.g., 'document', 'image', 'video') */
  resourceType?: string;
  /** BCP 47 language tag of source content */
  language?: string;
  /** Entity types associated with the focal anchor */
  entityTypes?: string[];
  /**
   * How many of the knowledge base's resources carry each of `entityTypes` (for
   * IDF-like weighting): one no resource carries is not named. A KB-wide
   * statistic, not a neighborhood property — kept here rather than on the
   * graph.
   */
  entityTypeFrequencies?: { [key: string]: number };
};

export type GenerationJobParamsValue = {
  /**
   * The gathered context that grounds the generation. Its `focus` names the
   * anchor: the DISPATCHER derives the job's resourceId from it (resource focus
   * → focus.resource; annotation focus → focus.sourceResource, with the worker
   * auto-binding to focus.annotation) and REJECTS a caller-supplied id — the
   * context is authoritative. Under `cite`, the ids its embedding carries are
   * the only valid citation targets.
   */
  context: components['schemas']['GatheredContext'];
};

/** What the gateway is reached over. */
export type HttpEndpointProtocol = 'http' | 'https';

export type IdentifiersKindsKindsItem = {
  /** The component under components/schemas that states the kind, by name. */
  schema: string;
  /**
   * The property names that always carry the kind: none when every name that
   * carries it also carries something else.
   */
  properties: string[];
  /** Strings the kind's rule takes. */
  accepts: IdentifiersKindsKindsItemAcceptsItem[];
  /** Strings the kind's rule does not take. */
  refuses: IdentifiersKindsKindsItemAcceptsItem[];
};

export type IdentifiersKindsKindsItemAcceptsItem = {
  /** A string the kind's rule is asked about. */
  id: string;
  /** What the case shows, in prose. */
  why: string;
};

export type IdentifiersKindsOthersItem = {
  /** A property named like an id. */
  property: string;
  /** What it carries instead. */
  docs: string;
};

/** The providers, and the engine for each job and each Librarian actor. */
export type InferenceSpec = {
  /** Each provider an engine names, and how it is reached. */
  providers: Partial<
    Record<
      components['schemas']['InferenceProvider'],
      components['schemas']['Provider']
    >
  >;
  /**
   * The engine each job is done with when software does it, and the engine each
   * Librarian actor asks.
   */
  engines: components['schemas']['ArchivistEngines'];
};

export type InferenceLimitsResultResponse = {
  limits: components['schemas']['EngineLimits'][];
};

export type InstrumentSettingsValue = number | boolean | string;

/**
 * The issuer, where it is published, and the database it keeps its realms in.
 */
export type IssuerSpec = {
  /** The issuer's driver: `keycloak`. */
  type: string;
  image: components['schemas']['Image'];
  resources: components['schemas']['Resources'];
  /**
   * The port the issuer is published on, on this machine: the origin of every
   * realm's `iss`, so the one number wherever the issuer is reached.
   */
  port: number;
  /** The database the issuer keeps its realms in. */
  database: IssuerSpecDatabase;
};

/** The database the issuer keeps its realms in. */
export type IssuerSpecDatabase = components['schemas']['Runner'] &
  unknown & {
    /** The database's driver: `postgres`. */
    type: string;
    /**
     * The database the issuer keeps its realms in: a lowercase PostgreSQL
     * identifier, as PostgreSQL itself names an unquoted one. On a PostgreSQL the
     * launcher runs, the launcher creates it; on one somebody else runs
     * (`external`), it must already exist there.
     */
    name: string;
    /** The user the issuer signs in as. */
    user: string;
    image?: components['schemas']['Image'];
    resources?: components['schemas']['Resources'];
    /**
     * The port a PostgreSQL the launcher runs is published on, on this machine,
     * where the issuer reaches it. One somebody else runs is reached at
     * `external`.
     */
    port?: number;
    /** A database somebody else runs. */
    external?: IssuerSpecDatabaseExternal;
  };

/** A database somebody else runs. */
export type IssuerSpecDatabaseExternal = {
  /** A host name or address the issuer can reach. */
  host: string;
  /** The port it listens on. */
  port: number;
  password: components['schemas']['SecretRef'];
};

/**
 * Why the resource could not be read. A CODE, not a sentence: the client owns
 * the wording, so a browser renders it in the user's language and the CLI
 * renders English terminal copy from the same value. A prose `message` composed
 * server-side would be English everywhere.
 */
export type JobDeclinedReason =
  | 'no-text-layer'
  | 'encrypted'
  | 'corrupt'
  | 'too-large'
  | 'language-not-taken'
  | 'empty';

/** The engine for `mark` jobs of each motivation. */
export type JobEnginesMark = {
  highlighting?: components['schemas']['Engine'];
  commenting?: components['schemas']['Engine'];
  assessing?: components['schemas']['Engine'];
  linking?: components['schemas']['Engine'];
  tagging?: components['schemas']['Engine'];
};

/** The engine for `yield` jobs of each thing a model yields. */
export type JobEnginesYield = {
  resource?: components['schemas']['Engine'];
};

/**
 * What the run is working on right now. `kind` is a CODE the client renders a
 * localized name for; `value` is KB data (an entity type, a tag category) shown
 * verbatim. Absent on flows that iterate nothing, such as generation.
 */
export type JobProgressCurrent = {
  /**
   * What sort of thing `value` is. Adding a variant means adding client copy
   * for it in every locale.
   */
  kind: JobProgressCurrentKind;
  /** The item itself, shown verbatim and never translated. */
  value: string;
};

/**
 * What sort of thing `value` is. Adding a variant means adding client copy for
 * it in every locale.
 */
export type JobProgressCurrentKind = 'entity-type' | 'category';

export type JobProgressCompletedItemsItem = {
  /** The item, shown verbatim. */
  value: string;
  /** Annotations found for it. */
  foundCount: number;
  /**
   * Annotations actually persisted for it — post-dedupe and
   * post-durability-acknowledgement, so it counts what the event log holds, not
   * what was proposed. Beside foundCount this is the per-unit yield the sizing
   * work is judged by. Present on flows whose units persist as they complete (a
   * linking job); the tagging flow reports the same fact as byCategory on its
   * result, because its annotations are built after the per-category loop.
   */
  persistedCount?: number;
  /**
   * Present only when pieces of this unit were accepted at the subdivision
   * floor while a count call said more was present. The unit completed, but
   * incompletely — this carries the EVIDENCE (found vs counted, over how many
   * pieces), never a judgment against any expected yield. Absent means
   * complete: genuinely absent, not defaulted.
   */
  underReported?: JobProgressCompletedItemsItemUnderReported;
};

/**
 * Present only when pieces of this unit were accepted at the subdivision floor
 * while a count call said more was present. The unit completed, but
 * incompletely — this carries the EVIDENCE (found vs counted, over how many
 * pieces), never a judgment against any expected yield. Absent means complete:
 * genuinely absent, not defaulted.
 */
export type JobProgressCompletedItemsItemUnderReported = {
  /** Floor-accepted pieces in this unit. */
  pieces: number;
  /**
   * Annotations extraction did find on those pieces — every span
   * write-time-verified.
   */
  found: number;
  /**
   * Mentions the count calls reported across those pieces (approximate by
   * nature).
   */
  counted: number;
};

export type JobRegisterWorkersResultResponse = {
  held: components['schemas']['JobHeld'][];
};

export type JobWorkersResultResponse = {
  accounts: components['schemas']['JobWorkersOfAccount'][];
};

/**
 * The key whose shard is in the path: the id of the resource or of the
 * conversation it is filed by, or a principal's DID. Absent where the path has
 * no shard.
 */
export type KnowledgeBaseFileShardedBy =
  'resourceId' | 'conversationId' | 'principalDid';

/**
 * How its bytes are read. `yaml` and `json`: one value. `jsonLines`: one value
 * to a line, compact JSON, each line ended by a single newline. `text`: UTF-8.
 * `bytes`: as the event that records the file says, by its media type.
 */
export type KnowledgeBaseFileEncoding =
  'yaml' | 'json' | 'jsonLines' | 'text' | 'bytes';

/**
 * `archivist`: the Archivist, and nobody else. `person`: a person, by hand or
 * with a tool of theirs.
 */
export type KnowledgeBaseFileWrittenBy = 'archivist' | 'person';

/**
 * Whether a file that is there may change. `appended`: it grows, and what is in
 * it stays. `writtenOver`: a later one takes its place. `never`: what is
 * recorded of it is so for good, and other bytes in its place are a crash's or
 * a hand's.
 */
export type KnowledgeBaseFileChange = 'appended' | 'writtenOver' | 'never';

export type KnowledgeGraphNodesItem =
  | components['schemas']['GraphResourceNode']
  | components['schemas']['GraphAnnotationNode'];

export type KnowledgeGraphEdgesItem = {
  source: string;
  target: string;
  /**
   * Edge kind: `annotation-of` (an annotation → the resource it lives on),
   * `cites` (a citing linking annotation → the focal resource), or `link` (a
   * resource → a resource it links to)
   */
  type: string;
  /**
   * Whether the connection goes both ways. Absent on a `link` edge found
   * through what cites a resource, which says nothing of the way back
   */
  bidirectional?: boolean;
  metadata?: { [key: string]: unknown };
};

/**
 * The indexes, the services that keep and read them, and the knowledge base
 * they index.
 */
export type KnowledgeIndexSpec = {
  /** The name of the KnowledgeBase document whose record this indexes. */
  knowledgeBase: string;
  logLevel: components['schemas']['LogLevel'];
  /**
   * The graph store the Weaver writes and the Librarian reads. The knowledge
   * base's graph is in the database its DID names
   * (definitions/tables/graph/database_cases.ml): a Neo4j the launcher runs
   * makes it when it first starts, and one somebody else runs must already hold
   * it.
   */
  graph: KnowledgeIndexSpecGraph;
  /**
   * The vector store the Smelter writes and the Librarian reads: the one the
   * launcher runs for the knowledge bases on a machine, at `shared`; one of the
   * knowledge base's own the launcher runs, from `image` with `resources`; or
   * somebody else's, at `external`. Exactly one of the three.
   */
  vectors: KnowledgeIndexSpecVectors;
  /**
   * The model that turns text into vectors. Vectors made by one model are not
   * comparable with another's, so the model is the index's.
   */
  embedding: KnowledgeIndexSpecEmbedding;
  /** The Librarian: it answers gathers and searches from the indexes. */
  librarian: KnowledgeIndexSpecLibrarian;
  /** The Smelter: it writes the vectors. */
  smelter: KnowledgeIndexSpecSmelter;
  /** The Weaver: it writes the graph. */
  weaver: KnowledgeIndexSpecWeaver;
};

/**
 * The graph store the Weaver writes and the Librarian reads. The knowledge
 * base's graph is in the database its DID names
 * (definitions/tables/graph/database_cases.ml): a Neo4j the launcher runs makes
 * it when it first starts, and one somebody else runs must already hold it.
 */
export type KnowledgeIndexSpecGraph = components['schemas']['Runner'] & {
  /** The graph store's driver: `neo4j`. */
  type: string;
  /** The user the services sign in to the store as. */
  username: string;
  image?: components['schemas']['Image'];
  resources?: components['schemas']['Resources'];
  /** A graph store somebody else runs. */
  external?: KnowledgeIndexSpecGraphExternal;
};

/** A graph store somebody else runs. */
export type KnowledgeIndexSpecGraphExternal = {
  uri: components['schemas']['Neo4jUri'];
  password: components['schemas']['SecretRef'];
};

/**
 * The vector store the Smelter writes and the Librarian reads: the one the
 * launcher runs for the knowledge bases on a machine, at `shared`; one of the
 * knowledge base's own the launcher runs, from `image` with `resources`; or
 * somebody else's, at `external`. Exactly one of the three.
 */
export type KnowledgeIndexSpecVectors = {
  /** The vector store's driver: `qdrant`. */
  type: string;
  /**
   * The vector store the launcher runs for the knowledge bases on a machine
   * (the state home's VectorStore document). Each knowledge base keeps its
   * index in collections of its own there, so nothing is said of it here.
   */
  shared?: Record<string, never>;
  image?: components['schemas']['Image'];
  resources?: components['schemas']['Resources'];
  /**
   * A vector store somebody else runs, with the token each service presents to
   * it: the Smelter's may make, write and delete this knowledge base's
   * collections, and the Librarian's may read them.
   */
  external?: KnowledgeIndexSpecVectorsExternal;
};

/**
 * A vector store somebody else runs, with the token each service presents to
 * it: the Smelter's may make, write and delete this knowledge base's
 * collections, and the Librarian's may read them.
 */
export type KnowledgeIndexSpecVectorsExternal = {
  /** A host name or address the stack's containers can reach. */
  host: string;
  /** The port its REST API listens on. */
  port: number;
  smelterToken: components['schemas']['SecretRef'];
  librarianToken: components['schemas']['SecretRef'];
};

/**
 * The model that turns text into vectors. Vectors made by one model are not
 * comparable with another's, so the model is the index's.
 */
export type KnowledgeIndexSpecEmbedding = {
  /** Who serves the model: `ollama`, or `voyage`. */
  type: string;
  /** The model, as its provider names it. */
  model: string;
  /** How a text is cut before it is embedded. */
  chunking: KnowledgeIndexSpecEmbeddingChunking;
  /**
   * Where the provider's API is reached. The shared Ollama is stated by no
   * endpoint.
   */
  endpoint?: string;
  apiKey?: components['schemas']['SecretRef'];
};

/** How a text is cut before it is embedded. */
export type KnowledgeIndexSpecEmbeddingChunking = {
  /** The size of a piece. */
  chunkSize: number;
  /** How much of one piece the next repeats. */
  overlap: number;
};

/** The Librarian: it answers gathers and searches from the indexes. */
export type KnowledgeIndexSpecLibrarian = {
  image: components['schemas']['Image'];
  resources: components['schemas']['Resources'];
  /** How a gather waits. */
  gather: KnowledgeIndexSpecLibrarianGather;
  /** What a search by meaning keeps. */
  search: KnowledgeIndexSpecLibrarianSearch;
};

/** How a gather waits. */
export type KnowledgeIndexSpecLibrarianGather = {
  /**
   * How long a gather waits for the Smelter to settle a resource, in
   * milliseconds.
   */
  settleTimeoutMs: number;
};

/** What a search by meaning keeps. */
export type KnowledgeIndexSpecLibrarianSearch = {
  /** The least similarity a hit by meaning must have. */
  semanticFloor: number;
};

/** The Smelter: it writes the vectors. */
export type KnowledgeIndexSpecSmelter = {
  image: components['schemas']['Image'];
  resources: components['schemas']['Resources'];
};

/** The Weaver: it writes the graph. */
export type KnowledgeIndexSpecWeaver = {
  image: components['schemas']['Image'];
  resources: components['schemas']['Resources'];
};

/** The bound on a gather. */
export type LibrarianConfigGather = {
  /**
   * How long one request waits for the Smelter, in milliseconds: for the text
   * of a resource whose text is derived, and, in a gather around a resource,
   * for its decision on the resource, before the request is answered without
   * the text or the similar passages.
   */
  settleTimeoutMs: number;
};

/** The bound on a search by meaning. */
export type LibrarianConfigSearch = {
  /** The least similarity a hit by meaning must have. */
  semanticFloor: number;
};

export type LibrarianHealthActorsItem = 'matcher' | 'gatherer';

/** How the last thing it asked of each of its stores ended. */
export type LibrarianHealthStores = {
  /** Its graph database. */
  graph: components['schemas']['LibrarianStoreAsked'];
  /** Its vector index. One that says it has no such collection answered. */
  vectors: components['schemas']['LibrarianStoreAsked'];
};

/** How the last thing it asked of each of its models ended. */
export type LibrarianHealthModels = {
  /**
   * The model that makes the vector of a search's words, by its last embedding.
   */
  embedding: components['schemas']['LibrarianModelAsked'];
  /**
   * The model that scores the candidates of a reference, by its last
   * generation.
   */
  matcher: components['schemas']['LibrarianModelAsked'];
  /**
   * The model that writes what a gather and a summary carry, by its last
   * generation.
   */
  gatherer: components['schemas']['LibrarianModelAsked'];
};

export type LimitRefusalValue = {
  /**
   * `streams`: the principal already holds as many streams as its coefficient
   * of `x-xynolog-limits.streamsPerPrincipal` allows. `emit-rate`: the
   * principal's emits have used its bucket, whose rate and burst are its
   * coefficient of `x-xynolog-limits.emitsPerPrincipal`, per gateway process.
   * `unanswered-requests`: the client already awaits as many replies as
   * `BusSubscribeRequest.pendingReplies` may name. `capacity`: the gateway
   * holds as many queued bytes as it can. `refusal-rate`: the request's
   * credential was refused, and the requests its holder has had refused have
   * used their allowance; it answers only a request whose token has already
   * failed verification, so it says what a 401 says, and a client that can
   * renew its token renews it and sends the request again rather than waiting
   * (contract/TRANSPORT-CONTRACT.md § A refused credential).
   */
  code: LimitRefusalValueCode;
};

/**
 * How the control server's own directory selects it, when it does — standing in
 * it (cwd), or XYNOLOG_ROOT.
 */
export type LocalRootCurrent = 'cwd' | 'xynolog-root';

/**
 * Whose file states its models. machine: this machine's WorkerPool document,
 * which gives it the same models everywhere. knowledge-base: each knowledge
 * base's own Inference document. The worker local does a knowledge base's jobs
 * with the document its stack starts on, and any other with the document of its
 * own name, where the stack starts on another.
 */
export type MachineWorkerDefinedBy = 'machine' | 'knowledge-base';

/** What the commit persisted. */
export type MarkCommitOkResponse = {
  /**
   * Annotations the command named that are durable in the event log. Equals the
   * batch size on success, on a first commit and on a retry alike — the commit
   * appends only what the resource does not already hold and, of a job's batch,
   * what nobody has removed from it since the job was first assigned, so a
   * wholly-redundant retry has still succeeded and says so. Not an append
   * tally: a caller must never have to read a 0 as 'all good'.
   */
  persisted: number;
  /**
   * Ids the batch covers, whether appended now, already present, or removed
   * since the job was first assigned.
   */
  annotationIds: components['schemas']['AnnotationId'][];
};

/** The deleted annotation's identity. */
export type MarkDeleteOkResponse = {
  annotationId: components['schemas']['AnnotationId'];
};

export type MarkJobFilterParams = {
  motivation: components['schemas']['Motivation'];
};

/**
 * What kind of answer this is: 'lexical' — the resources matched the query
 * text; 'semantic' — no lexical match existed, and these resources discuss the
 * query per the vector index. Required so every producer labels its answer; a
 * UI can render semantic results as a different kind of page ('no title
 * matches, but these documents discuss it').
 */
export type MatchResourcesResponseMatchKind = 'lexical' | 'semantic';

export type MatchSearchFailedValue = {
  /** The reference the search was asked for. */
  referenceId: components['schemas']['AnnotationId'];
};

export type McpToolsToolsItem = {
  /** The tool's name, as tools/list gives it. */
  name: string;
  /** The tool's title, and its annotations' title. */
  title: string;
  /** What the tool does, for a model. */
  description: string;
  /** The client methods the tool calls. A tool that calls none takes no kb. */
  calls: string[];
  /** The tool changes nothing: its readOnlyHint. Absent, it may. */
  readOnly?: true;
  /**
   * The tool may destroy what it changes: its destructiveHint. Absent, it does
   * not.
   */
  destructive?: true;
  /** The tool's arguments, besides kb. */
  arguments: McpToolsToolsItemArgumentsItem[];
  /** The tool's structured result. A tool with none answers in text alone. */
  result?: McpToolsToolsItemResult;
};

export type McpToolsToolsItemArgumentsItem =
  | McpToolsToolsItemArgumentsItemArgumentMember
  | McpToolsToolsItemArgumentsItemComponent
  | McpToolsToolsItemArgumentsItemComponentList
  | McpToolsToolsItemArgumentsItemOwn;

/**
 * A member of a component, required when the component requires it, unless
 * optional says why the tool leaves it out.
 */
export type McpToolsToolsItemArgumentsItemArgumentMember = {
  /** The component. */
  from: string;
  /** A property of the component, by its name. */
  member: string;
  /** Why the tool leaves out a member the component requires. */
  optional?: string;
};

/** A whole component, by the argument's own name. */
export type McpToolsToolsItemArgumentsItemComponent = {
  /** The argument's name. */
  name: string;
  /** Whether the tool requires it. */
  required: boolean;
  /** The component. */
  schema: string;
};

/** A list of a component, or of a member of one, by the argument's own name. */
export type McpToolsToolsItemArgumentsItemComponentList = {
  /** The argument's name. */
  name: string;
  /** Whether the tool requires it. */
  required: boolean;
  /** A list of a component, or of a member of one. */
  listOf: McpToolsToolsItemArgumentsItemComponentListListOf;
};

/** A list of a component, or of a member of one. */
export type McpToolsToolsItemArgumentsItemComponentListListOf =
  string | McpToolsToolsItemArgumentsItemComponentListListOfListOfMember;

/** A member of a component. */
export type McpToolsToolsItemArgumentsItemComponentListListOfListOfMember = {
  /** The component. */
  from: string;
  /** A property of the component, by its name. */
  member: string;
};

/** An argument of the tool's own, by its name. */
export type McpToolsToolsItemArgumentsItemOwn = {
  /** The argument's name. */
  name: string;
  /** Whether the tool requires it. */
  required: boolean;
  /** The MCP layer's own schema, not the spec's. */
  own: unknown;
};

/** The tool's structured result. A tool with none answers in text alone. */
export type McpToolsToolsItemResult =
  McpToolsToolsItemResultWhole | McpToolsToolsItemResultMembers;

/** A whole component. */
export type McpToolsToolsItemResultWhole = {
  /** The component. */
  component: string;
};

/** An object of members, by name. */
export type McpToolsToolsItemResultMembers = {
  /** Each member, by its name. */
  members: { [key: string]: McpToolsToolsItemResultMembersMembersValue };
};

export type McpToolsToolsItemResultMembersMembersValue =
  | McpToolsToolsItemResultMembersMembersValueResultMember
  | McpToolsToolsItemResultMembersMembersValueResultComponent
  | McpToolsToolsItemResultMembersMembersValueResultComponentList
  | McpToolsToolsItemResultMembersMembersValueResultOwn;

/** A member of a component. */
export type McpToolsToolsItemResultMembersMembersValueResultMember = {
  /** The component. */
  from: string;
  /** A property of the component, by its name. */
  member: string;
  /** Whether the tool requires it. */
  required: boolean;
};

/** A whole component. */
export type McpToolsToolsItemResultMembersMembersValueResultComponent = {
  /** Whether the tool requires it. */
  required: boolean;
  /** The component. */
  schema: string;
};

/** A list of a component, or of a member of one. */
export type McpToolsToolsItemResultMembersMembersValueResultComponentList = {
  /** Whether the tool requires it. */
  required: boolean;
  /** A list of a component, or of a member of one. */
  listOf: McpToolsToolsItemResultMembersMembersValueResultComponentListListOf;
};

/** A list of a component, or of a member of one. */
export type McpToolsToolsItemResultMembersMembersValueResultComponentListListOf =
  | string
  | McpToolsToolsItemResultMembersMembersValueResultComponentListListOfListOfMember;

/** A member of a component. */
export type McpToolsToolsItemResultMembersMembersValueResultComponentListListOfListOfMember =
  {
    /** The component. */
    from: string;
    /** A property of the component, by its name. */
    member: string;
  };

/** A member of the tool's own. */
export type McpToolsToolsItemResultMembersMembersValueResultOwn = {
  /** Whether the tool requires it. */
  required: boolean;
  /** The MCP layer's own schema, not the spec's. */
  own: unknown;
};

export type MediaTypesRegistryMediaTypesItem = {
  mediaType: components['schemas']['SupportedMediaType'];
  /** A file extension, with its dot. */
  extension: string;
  /** The name a person reads. */
  label: string;
  /**
   * The viewer a reader mounts, one of `render`. It does not say that every
   * reader can show every file of the type: one that cannot show a file says
   * so, and offers its download.
   */
  render: string;
  /** The annotation model, one of `anchoring`. */
  anchoring: string;
  /** Where its text comes from, one of `textSource`. */
  textSource: string;
  authorable: boolean;
  uploadable: boolean;
  generatable: boolean;
};

/** Words that share a page, a baseline and a height. */
export type PageAnchoredTextExtractedLinesItem = {
  /** The page, counted from 1. */
  p: number;
  /**
   * The words' vertical position in PDF points, from the bottom of the page.
   */
  y: number;
  /** The words' height in PDF points. */
  h: number;
  /**
   * Each word as `[x, width, start, end]`: its horizontal position and width in
   * PDF points, and the offsets of its text in `text`, which are whole numbers
   * of Unicode code points from the start of `text`.
   */
  words: number[][];
};

export type PrincipalsRolesRolesItem = {
  /** The role, as the token carries it. */
  role: string;
  /** What it grants, in prose. */
  docs: string;
};

/**
 * What the line is: narration (log, note), an outcome (ok, warn, fail), a
 * heading (banner, section), a timestamp (stamp), a runtime command about to
 * run (command), or text the operation printed (output).
 */
export type ProgressKind =
  | 'log'
  | 'note'
  | 'ok'
  | 'warn'
  | 'fail'
  | 'banner'
  | 'section'
  | 'stamp'
  | 'command'
  | 'output';

/** The knowledge base's name. */
export type ProjectConfigProject = {
  /** The knowledge base's name, which decides where its state is kept. */
  name: string;
  /** A version the knowledge base's author gives it. Nothing changes it. */
  version?: string;
};

/** How the knowledge base's changes reach git. */
export type ProjectConfigGit = {
  /**
   * Whether changes to the working tree and the event log are staged in git as
   * they are made.
   */
  sync: boolean;
};

/** The knowledge base's identity. */
export type ProjectConfigSite = {
  /**
   * The knowledge base's permanent identity, in did:web's colon-path form
   * (`owner.github.io:repo`): stamped into every event it records, so never a
   * machine's address and never changed. Spelled as its DID spells it
   * (definitions/schemas/components/schemas/kb_did.ml).
   */
  domain: string;
  /** The name people see for the knowledge base. */
  siteName: string;
};

/**
 * What this rendition is for. `display`: what a reader shows and annotations
 * attach to, the resource's content; a resource has one. `source`: what the
 * display was made from, in the form it is edited in (a drawing beside its
 * picture, Markdown beside its PDF). `thumbnail`, `preview`, `optimized`: the
 * display made smaller or quicker to show. `anchored-text`: the content's words
 * and where each is. `other`: none of these. Where a rendition came from is not
 * said here.
 */
export type RepresentationRel =
  | 'display'
  | 'source'
  | 'thumbnail'
  | 'preview'
  | 'optimized'
  | 'anchored-text'
  | 'other';

export type RepresentationNotAcceptableValue = {
  code: RepresentationNotAcceptableValueCode;
};

export type RepresentationNotAcceptableValueCode = 'not-yet' | 'no-such-type';

export type RepresentationNotFoundValue = {
  code: RepresentationNotFoundValueCode;
};

export type RepresentationNotFoundValueCode = 'resource' | 'representation';

export type RepresentationUploadValue = {
  /** The bytes, as the part carries them. */
  file: components['schemas']['Binary'];
};

/**
 * What this resource was generated from: the resource, and the annotation on it
 * when the generation was for one. The resource's descriptor names the resource
 * as `wasDerivedFrom`.
 */
export type ResourceCreatedPayloadGeneratedFrom = {
  resourceId: components['schemas']['ResourceId'];
  annotationId?: components['schemas']['AnnotationId'];
};

/** JSON-LD context; URI, object, or array of these. */
export type ResourceDescriptorContext =
  string | { [key: string]: unknown } | ResourceDescriptorContextItem[];

export type ResourceDescriptorContextItem = string | { [key: string]: unknown };

/** Persistent identifiers (e.g., DOI, URN). */
export type ResourceDescriptorIdentifier =
  string | string[] | ResourceDescriptorIdentifierObject;

export type ResourceDescriptorIdentifierObject = {
  '@id'?: string;
  value?: string;
  scheme?: string;
} & { [key: string]: unknown };

/**
 * W3C PROV: the resource, or resources, this one was derived from, each by its
 * id
 */
export type ResourceDescriptorWasDerivedFrom =
  components['schemas']['ResourceId'] | components['schemas']['ResourceId'][];

/**
 * Managed or referenced byte-level renditions of this resource, each with its
 * `rel`. The one whose `rel` is `display` is the resource's content.
 */
export type ResourceDescriptorRepresentations =
  | components['schemas']['Representation']
  | components['schemas']['Representation'][];

/** The most a container may use. */
export type ResourcesLimits = {
  memory: components['schemas']['MemoryLimit'];
};

/** Inference provider for the generated local stack documents. */
export type RootsInitParamsInference = 'anthropic' | 'ollama';

export type ScoredResourceValue = {
  /** Relevance score assigned by the matcher; higher is a better candidate. */
  score?: number;
  /** Human-readable reason for the match. */
  matchReason?: string;
};

export type SdkTelemetryTelemetrySpansItem = {
  /**
   * The row's name; `{channel}` in it is the bus channel, and `{jobType}` the
   * job's type.
   */
  name: string;
  /**
   * The transport the row comes from: `bus`, the stream and emits; `content`,
   * uploads and reads.
   */
  transport: SdkTelemetryTelemetrySpansItemTransport;
  /** The span's kind, in OTLP's words. */
  kind: ServiceTelemetryTelemetrySpansItemKind;
  /** What the row says. */
  meaning: string;
  /** The attributes the span carries. */
  attributes: SdkTelemetryTelemetrySpansItemAttributesItem[];
};

/**
 * The transport the row comes from: `bus`, the stream and emits; `content`,
 * uploads and reads.
 */
export type SdkTelemetryTelemetrySpansItemTransport = 'bus' | 'content';

/** An attribute a row carries. */
export type SdkTelemetryTelemetrySpansItemAttributesItem = {
  /** The attribute's key. */
  key: string;
  /**
   * When alone the attribute is carried: a row's attribute without it is
   * carried every time.
   */
  only?: string;
  /**
   * The only values it carries, each of the type it is carried as: a string or
   * a boolean.
   */
  values?: SdkTelemetryTelemetrySpansItemAttributesItemValuesItem[];
};

export type SdkTelemetryTelemetrySpansItemAttributesItemValuesItem =
  string | boolean;

export type SdkTelemetryTelemetryMetricsItem = {
  /**
   * The row's name; `{channel}` in it is the bus channel, and `{jobType}` the
   * job's type.
   */
  name: string;
  /**
   * The transport the row comes from: `bus`, the stream and emits; `content`,
   * uploads and reads.
   */
  transport: SdkTelemetryTelemetrySpansItemTransport;
  /** The metric's instrument. */
  instrument: ServiceTelemetryTelemetryMetricsItemInstrument;
  /** What the row says. */
  meaning: string;
  /** The attributes the span carries. */
  attributes: SdkTelemetryTelemetryMetricsItemAttributesItem[];
};

/** An attribute a row carries. */
export type SdkTelemetryTelemetryMetricsItemAttributesItem = {
  /** The attribute's key. */
  key: string;
  /**
   * When alone the attribute is carried: a row's attribute without it is
   * carried every time.
   */
  only?: string;
  /**
   * The only values it carries, each of the type it is carried as: a string or
   * a boolean.
   */
  values?: SdkTelemetryTelemetryMetricsItemAttributesItemValuesItem[];
};

export type SdkTelemetryTelemetryMetricsItemAttributesItemValuesItem =
  string | boolean;

/**
 * term: SIGTERM, and SIGKILL 30 seconds later if it has not exited. kill:
 * SIGKILL, so nothing it would settle on the way out is settled.
 */
export type ServiceSignalParamsSignal = 'term' | 'kill';

/**
 * running: its container runs. stopped: its container exists and does not run
 * (containerState says how). reachable, unreachable: somebody else runs it, and
 * its endpoint answers or does not. absent: there is no container of it.
 * not-configured: the stack's documents ask for none. unknown: the runtime that
 * would run it did not answer, so nothing of it was inspected.
 */
export type ServiceStatusState =
  | 'running'
  | 'stopped'
  | 'reachable'
  | 'unreachable'
  | 'absent'
  | 'not-configured'
  | 'unknown';

/**
 * valid: the stack's gateway accepts the stored token. expired: it refuses it
 * (a refresh, or xynolog login, renews it). unverified: the stack did not
 * answer. none: nothing is stored.
 */
export type SessionState = 'valid' | 'expired' | 'unverified' | 'none';

export type SessionOauthClientsItem = {
  /** What the client is named by in every SDK. */
  name: string;
  /** The client id the realm registers. */
  id: string;
  /** Its documentation, in prose. */
  docs: string;
};

/** What every sign-in asks for. */
export type SessionOauthScopes = {
  /** The scopes, separated by a space. */
  value: string;
  /** Its documentation, in prose. */
  docs: string;
};

/** What it applies to: every knowledge base on this machine, or one. */
export type SettingAppliesTo = 'machine' | 'knowledge-base';

/** Whose document: the worker's, the issuer's or the vector store's. */
export type SettingsPathParamsDocument = 'worker' | 'issuer' | 'vectors';

export type SettingsThemeChangedEventTheme = 'light' | 'dark' | 'system';

/** The store's name in the state home. */
export type SignInStoreNamesDocument = {
  /** The name: lowercase letters and hyphens, then `.json`. */
  value: string;
  docs: string;
};

/** The lock's name in the state home. */
export type SignInStoreNamesLock = {
  /** The name: lowercase letters and hyphens, then `.lock`. */
  value: string;
  docs: string;
};

/**
 * The high 32 bits of the offset of the first byte a Windows writer locks
 * (LockFileEx's OffsetHigh).
 */
export type SignInStoreNamesWindowsLockOffsetHigh = {
  value: number;
  docs: string;
};

/** How many bytes a Windows writer locks, from that offset. */
export type SignInStoreNamesWindowsLockLength = {
  value: number;
  docs: string;
};

/** A mode, on a system that has modes. */
export type SignInStoreOwnerOnlyDirectoryMode = {
  /** The mode, in octal. */
  value: string;
  docs: string;
};

/** An access list, on Windows. */
export type SignInStoreOwnerOnlyDirectoryAccessList = {
  /** The access list in SDDL, with `{owner}` where the owner's SID goes. */
  value: string;
  docs: string;
};

export type SmeltSettledOutcome = 'indexed' | 'skipped';

/** Why the content was skipped. */
export type SmeltSettledReason =
  | 'no-extractor'
  | 'empty'
  | 'no-text-layer'
  | 'encrypted'
  | 'corrupt'
  | 'too-large'
  | 'language-not-taken';

/**
 * How far the latest reconcile has got: the pass's `summary` when it is done,
 * or its `error` when it failed.
 */
export type SmelterHealthReconcile = {
  phase: SmelterHealthReconcilePhase;
  /** What the pass came to. */
  summary?: components['schemas']['SmelterReconcileSummary'];
  /** Why it failed. */
  error?: string;
};

export type SmelterHealthReconcilePhase =
  'pending' | 'running' | 'done' | 'failed';

/** What the Smelter holds its index to, and what this start did for that. */
export type SmelterHealthIndex = {
  /** The model and the cut it makes an index by. */
  stamp: SmelterHealthIndexStamp;
  /**
   * Whether this start made the index again, as it does where the index stated
   * another stamp, or none.
   */
  madeAnew: boolean;
};

/** The model and the cut it makes an index by. */
export type SmelterHealthIndexStamp = {
  /** The embedding provider's kind and model. */
  embedding: SmelterHealthIndexStampEmbedding;
  chunking: components['schemas']['SmelterChunking'];
};

/** The embedding provider's kind and model. */
export type SmelterHealthIndexStampEmbedding = {
  type: string;
  model: string;
};

/** The knowledge base's services, and how each runs. */
export type StackKnowledgeBaseSpec = {
  logLevel: components['schemas']['LogLevel'];
  /**
   * The Gateway: where every client and every service reaches the knowledge
   * base.
   */
  gateway: StackKnowledgeBaseSpecGateway;
  /** The Dispatcher: it hands queued jobs to workers. */
  dispatcher: StackKnowledgeBaseSpecDispatcher;
  /**
   * The Archivist: it keeps the knowledge base's record in its working tree.
   */
  archivist: StackKnowledgeBaseSpecArchivist;
  /**
   * The broker the job queue and the signal plane share: the launcher's, run
   * from `image`, or somebody else's, at `external`.
   */
  messaging: StackKnowledgeBaseSpecMessaging;
  /**
   * The issuer the knowledge base trusts: the one the launcher runs for the
   * knowledge bases on a machine, at `shared`, with the knowledge base's own
   * realm in it, or somebody else's, at `external`.
   */
  issuer: StackKnowledgeBaseSpecIssuer;
};

/**
 * The Gateway: where every client and every service reaches the knowledge base.
 */
export type StackKnowledgeBaseSpecGateway = {
  image: components['schemas']['Image'];
  resources: components['schemas']['Resources'];
  /** The port the Gateway is published on. */
  port: number;
  /**
   * Where clients reach the Gateway: the server its API document names. A
   * service of the stack reaches it where the launcher places it, on `port`.
   */
  publicURL: string;
};

/** The Dispatcher: it hands queued jobs to workers. */
export type StackKnowledgeBaseSpecDispatcher = {
  image: components['schemas']['Image'];
  resources: components['schemas']['Resources'];
};

/** The Archivist: it keeps the knowledge base's record in its working tree. */
export type StackKnowledgeBaseSpecArchivist = {
  image: components['schemas']['Image'];
  resources: components['schemas']['Resources'];
  /**
   * Where the stack's services reach the Archivist, when that is somewhere the
   * launcher cannot see. Absent, they reach it where the launcher places it.
   */
  address?: components['schemas']['HostPort'];
};

/**
 * The broker the job queue and the signal plane share: the launcher's, run from
 * `image`, or somebody else's, at `external`.
 */
export type StackKnowledgeBaseSpecMessaging =
  components['schemas']['Runner'] & {
    /** The Dispatcher's queue. */
    jobs: StackKnowledgeBaseSpecMessagingJobs;
    /** The Gateway's signal plane. */
    signal: StackKnowledgeBaseSpecMessagingSignal;
    image?: components['schemas']['Image'];
    resources?: components['schemas']['Resources'];
    /**
     * A broker somebody else runs, serving this knowledge base alone: a second
     * knowledge base on it would share the job queue and, on a `nats` signal
     * plane, the frames and the gateway's record of pending replies. The launcher
     * refuses to start a knowledge base whose `servers` another knowledge base on
     * its machine names.
     */
    external?: StackKnowledgeBaseSpecMessagingExternal;
  };

/** The Dispatcher's queue. */
export type StackKnowledgeBaseSpecMessagingJobs = {
  /** The queue's driver: `jetstream`. */
  type: string;
};

/** The Gateway's signal plane. */
export type StackKnowledgeBaseSpecMessagingSignal = {
  /** `in-process`, one Gateway on its own fabric, or `nats`, on the broker. */
  type: string;
};

/**
 * A broker somebody else runs, serving this knowledge base alone: a second
 * knowledge base on it would share the job queue and, on a `nats` signal plane,
 * the frames and the gateway's record of pending replies. The launcher refuses
 * to start a knowledge base whose `servers` another knowledge base on its
 * machine names.
 */
export type StackKnowledgeBaseSpecMessagingExternal = {
  /** Where it listens: `host:port`. */
  servers: string;
  user: components['schemas']['SecretRef'];
  password: components['schemas']['SecretRef'];
};

/**
 * The issuer the knowledge base trusts: the one the launcher runs for the
 * knowledge bases on a machine, at `shared`, with the knowledge base's own
 * realm in it, or somebody else's, at `external`.
 */
export type StackKnowledgeBaseSpecIssuer = {
  /**
   * The issuer the launcher runs for the knowledge bases on a machine (the
   * state home's Issuer document). The launcher creates the knowledge base's
   * realm in it.
   */
  shared?: StackKnowledgeBaseSpecIssuerShared;
  /** An issuer somebody else runs. */
  external?: StackKnowledgeBaseSpecIssuerExternal;
  /**
   * The claim a person's DID is built from: did:web:<site domain>:users:<its
   * value>.
   */
  subjectClaim: string;
};

/**
 * The issuer the launcher runs for the knowledge bases on a machine (the state
 * home's Issuer document). The launcher creates the knowledge base's realm in
 * it.
 */
export type StackKnowledgeBaseSpecIssuerShared = {
  /**
   * How long a token the realm mints stays valid, in seconds: the window in
   * which a disabled account can still act.
   */
  accessTokenLifespan: number;
};

/** An issuer somebody else runs. */
export type StackKnowledgeBaseSpecIssuerExternal = {
  /** `oidc`, or `keycloak`. */
  type: string;
  /** The URL in its tokens' `iss` claim. */
  url: string;
};

/**
 * Where a started Ollama keeps its models, as --ollama-cache names it. Absent:
 * the host's ~/.ollama when there is one, else the named volume — what the
 * command line's prompt does when nobody answers it.
 */
export type StackStartParamsOllamaCache = 'host' | 'volume';

export type StatusResponseFeatures = {
  semanticContent: string;
  collaboration: string;
};

/** The vector store, and where it is published. */
export type VectorStoreSpec = {
  /** The vector store's driver: `qdrant`. */
  type: string;
  image: components['schemas']['Image'];
  resources: components['schemas']['Resources'];
  /**
   * The port the vector store is published on, on this machine, where every
   * knowledge base's Smelter and Librarian reach it.
   */
  port: number;
};

/**
 * How far the reconcile its first sweep is followed by has got (WEAVER.md §
 * Reconcile): the pass's `summary` when it is done, or its `error` when it
 * failed.
 */
export type WeaverHealthReconcile = {
  phase: WeaverHealthReconcilePhase;
  /** What the pass found and did. */
  summary?: WeaverHealthReconcileSummary;
  /** Why it failed. */
  error?: string;
};

export type WeaverHealthReconcilePhase =
  'pending' | 'running' | 'done' | 'failed';

/** What the pass found and did. */
export type WeaverHealthReconcileSummary = {
  /** How many resources it checked. */
  resourcesChecked: number;
  /** How many conversations it checked. */
  conversationsChecked: number;
  /**
   * How many of either were divergent: the graph held them otherwise than the
   * record.
   */
  divergent: number;
  /** How many of the divergent it rebuilt. */
  healed: number;
  /**
   * How many it did not heal, because the rebuild stopped at an event it could
   * not apply.
   */
  healFailures: number;
  /**
   * How many orphaned views it found: resources the catalog lists and the
   * record holds no events for. Each is counted, and not healed.
   */
  orphaned: number;
};

/** Where the worker signs in for this knowledge base, and as which client. */
export type WorkerKnowledgeBaseConfigIdentity = {
  /** The issuer URL, exactly as tokens carry it in `iss`. */
  issuer: string;
  /**
   * The client the issuer holds the public half of the worker's key on: the
   * worker's account at this knowledge base. What the worker is called there is
   * the `name` the issuer puts in that account's token.
   */
  clientId: string;
};

/**
 * `starting`: signing in, opening its stream, confirming it, or waiting to
 * start again. `working`: confirmed, its engines claiming. `refused`: refused,
 * until the service is started again.
 */
export type WorkerKnowledgeBaseHealthState = 'starting' | 'working' | 'refused';

/** How each worker runs, and the workers this machine provides. */
export type WorkerPoolSpec = {
  logLevel: components['schemas']['LogLevel'];
  /** What each worker of this machine runs, whoever defines it. */
  worker: WorkerPoolSpecWorker;
  /**
   * The workers this machine provides, each with models of its own, the same at
   * every knowledge base. Absent: there are only those the knowledge bases
   * define. The launcher refuses a name stated twice here or defined by a
   * knowledge base on this machine, an engine whose provider the worker states
   * none of, and a worker with no engine.
   */
  workers?: WorkerPoolSpecWorkersItem[];
};

/** What each worker of this machine runs, whoever defines it. */
export type WorkerPoolSpecWorker = {
  image: components['schemas']['Image'];
  resources: components['schemas']['Resources'];
};

/** A worker. */
export type WorkerPoolSpecWorkersItem = {
  /** What it is called. `local` is each knowledge base's own. */
  name: components['schemas']['WorkerName'];
  /** Each provider an engine names, and how it is reached. */
  providers: Partial<
    Record<
      components['schemas']['InferenceProvider'],
      components['schemas']['Provider']
    >
  >;
  jobs: components['schemas']['JobEngines'];
};

/**
 * The Gateway's request tracking: correlation IDs it currently holds so replies
 * can be routed to the app client that sent each request, and the tracking
 * capacity.
 */
export type WorkloadStatusLedger = {
  /**
   * Number of request IDs currently held to route replies to their requesting
   * app clients. Includes requests still waiting for a reply and recently
   * answered requests still within the tracking window.
   */
  claims: number;
  /**
   * The maximum number of IDs held in this Gateway's local tracking projection.
   */
  capacity: number;
};

/**
 * Current Dispatcher depth and, when a worker has emitted counters, the work
 * completed and failed, summed over the workers of this machine. These are
 * different measurements and time windows.
 */
export type WorkloadStatusQueue = {
  /** Jobs that nobody holds yet. */
  pending: number;
  /** Jobs that somebody holds, a worker or a person. */
  running: number;
  /** Jobs completed, by each worker since it started. */
  completed?: number;
  /** Jobs finally failed, by each worker since it started. */
  failed?: number;
};

export type YieldCreateCommandGeneratedFrom = {
  resourceId?: components['schemas']['ResourceId'];
  annotationId?: components['schemas']['AnnotationId'];
};

export type YieldJobFilterParams = {
  yields: components['schemas']['JobYield'];
  /**
   * The type of file whose text is yielded. Stated where that is what is
   * yielded, and nowhere else.
   */
  mediaType?: components['schemas']['DerivedTextMediaType'];
};
