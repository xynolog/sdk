// Generated from the schemas of protocol/specs/src that hold a value of another schema; do not edit.
// Regenerate: make generate (codegen/lib/typescript_types/typescript_types.ml)

import type { components, records } from './types';
import { heldKind } from './held-kind';

/**
 * An access token, as its issuer issued it: short-lived, and what a session's
 * transport sends as a Bearer token. Opaque to a client, which reads nothing in
 * it but its expiry.
 */
export type AccessToken = records['AccessToken'];

/** `value` held as the type `AccessToken`, unchecked: a value is held to its schema where it is read. */
export const AccessToken = heldKind<AccessToken, string>();

/**
 * What a stream of the record is called, by what it is of: `resources/` and a
 * resource's id, `vocabulary`, `principals/` and the DID of a person or an
 * agent, as it is spelled, or `conversations/` and a conversation's id.
 * `xyno:`, the knowledge base's DID, `/` and this name are the link to what the
 * stream is of. Its pattern is `streams` in
 * definitions/tables/archivist/layout.ml: each kind's `name`, its id's own
 * pattern in place of the id.
 */
export type ArchivistStreamName = components['schemas']['ArchivistStreamName'];

/** `value` held as the type `ArchivistStreamName`, unchecked: a value is held to its schema where it is read. */
export const ArchivistStreamName = heldKind<ArchivistStreamName, string>();

/**
 * Bytes held whole: all of them at once, read as often as wanted. In JSON, the
 * standard base64 of the bytes, padded (RFC 4648 section 4), as
 * definitions/tables/json/binary_cases.ml states it.
 */
export type Binary = components['schemas']['Binary'];

/** `value` held as the type `Binary`, unchecked: a value is held to its schema where it is read. */
export const Binary = heldKind<Binary, Uint8Array>();

/**
 * Content format as a MIME type, optionally with parameters. The base type
 * (everything before the first ';') MUST be a SupportedMediaType; parameters
 * such as charset are preserved as metadata. It holds no ASCII control code but
 * a tab: a file is answered with it as its Content-Type, which carries none.
 * Semantic validation happens in code at the create/yield boundary — there is
 * deliberately no pattern here, the vocabulary lives in SupportedMediaType.
 * Examples: text/plain, text/plain; charset=iso-8859-1, text/markdown;
 * charset=windows-1252, image/png, application/pdf
 */
export type ContentFormat = components['schemas']['ContentFormat'];

/** `value` held as the type `ContentFormat`, unchecked: a value is held to its schema where it is read. */
export const ContentFormat = heldKind<ContentFormat, string>();

/**
 * The file a follower of the record keeps its cursors in: for each log of the
 * record it follows, the sequence number of the last event of it taken
 * (contract/TRANSPORT-CONTRACT.md § What repairs a passing frame). A file of
 * the service's own disk, never of the knowledge base: a service that finds
 * none starts each log as it starts one with no cursor, so losing it costs time
 * and never correctness.
 */
export type CursorsPath = components['schemas']['CursorsPath'];

/** `value` held as the type `CursorsPath`, unchecked: a value is held to its schema where it is read. */
export const CursorsPath = heldKind<CursorsPath, string>();

/**
 * The knowledge base's engines, in the order `browse:engines-result` names
 * them, each with the limits reported for it.
 */
export type EnginesWithLimits = records['EnginesWithLimits'];

/** `value` held as the type `EnginesWithLimits`, unchecked: a value is held to its schema where it is read. */
export const EnginesWithLimits = heldKind<
  EnginesWithLimits,
  records['EngineWithLimits'][]
>();

/**
 * `e-<publishId>` — the id of any other frame, given once when the frame is
 * published: the same on every connection that carries it, through every
 * replica, so a copy arriving on two connections (a reconnect overlap) dedups.
 * Never a resumption watermark.
 */
export type EphemeralEventId = components['schemas']['EphemeralEventId'];

/** `value` held as the type `EphemeralEventId`, unchecked: a value is held to its schema where it is read. */
export const EphemeralEventId = heldKind<EphemeralEventId, string>();

/**
 * An HTTP response's status code, as the tables state one. No API states it, so
 * it is no component.
 */
export type HttpStatus = components['schemas']['HttpStatus'];

/** `value` held as the type `HttpStatus`, unchecked: a value is held to its schema where it is read. */
export const HttpStatus = heldKind<HttpStatus, number>();

/**
 * The container image a service runs, as a registry names it:
 * `ghcr.io/xynolog/xynolog-gateway:26.12.0`.
 */
export type Image = components['schemas']['Image'];

/** `value` held as the type `Image`, unchecked: a value is held to its schema where it is read. */
export const Image = heldKind<Image, string>();

/**
 * One time that somebody took a job, counted from 1 by the dispatcher. It is
 * open from when they took it until they gave the job back or said how it
 * ended. A job that is taken again is in a new attempt, whoever takes it.
 */
export type JobAttempt = components['schemas']['JobAttempt'];

/** `value` held as the type `JobAttempt`, unchecked: a value is held to its schema where it is read. */
export const JobAttempt = heldKind<JobAttempt, number>();

/**
 * What went wrong with a job, in words, for whoever asked for it. A client that
 * has more to say cuts it to this.
 */
export type JobError = components['schemas']['JobError'];

/** `value` held as the type `JobError`, unchecked: a value is held to its schema where it is read. */
export const JobError = heldKind<JobError, string>();

/**
 * The id of one worker of an account, which its program makes when it starts,
 * anew each time. A worker is its account and its id together.
 */
export type JobWorkerId = components['schemas']['JobWorkerId'];

/** `value` held as the type `JobWorkerId`, unchecked: a value is held to its schema where it is read. */
export const JobWorkerId = heldKind<JobWorkerId, string>();

/**
 * Where a knowledge base's stream was: for each scope, a resource's id, the id
 * of the last recorded event delivered on it.
 */
export type LastEventIds = records['LastEventIds'];

/** `value` held as the type `LastEventIds`, unchecked: a value is held to its schema where it is read. */
export const LastEventIds = heldKind<
  LastEventIds,
  Record<
    components['schemas']['ResourceId'],
    components['schemas']['PersistedEventId']
  >
>();

/**
 * What of Lean's a case that Lean writes is there for: declarations of lean/,
 * by their names. An implementation that fails the case has one of these wrong.
 * Each case of a table that Lean writes states them.
 */
export type LeanAxioms = components['schemas']['LeanAxioms'];

/** `value` held as the type `LeanAxioms`, unchecked: a value is held to its schema where it is read. */
export const LeanAxioms = heldKind<LeanAxioms, string[]>();

/**
 * The memory ceiling: a whole number of gigabytes or megabytes, `8G` or `512M`.
 */
export type MemoryLimit = components['schemas']['MemoryLimit'];

/** `value` held as the type `MemoryLimit`, unchecked: a value is held to its schema where it is read. */
export const MemoryLimit = heldKind<MemoryLimit, string>();

/**
 * Where a Neo4j listens, and how it is reached: the scheme picks the
 * connection. `bolt://` is Bolt (`bolt://host:7687`); `bolt+s://` is Bolt
 * encrypted, with the server's certificate verified. There is no `bolt+ssc://`:
 * a server's certificate is verified or the connection is refused, since
 * encryption to a server nobody verified proves nothing about who answers. A
 * private certificate authority is trusted through the system certificates of
 * the container that connects. `http://` or `https://` is the server's Query
 * API (`http://host:7474`). A service that speaks Bolt only refuses an HTTP
 * address when it starts.
 */
export type Neo4jUri = components['schemas']['Neo4jUri'];

/** `value` held as the type `Neo4jUri`, unchecked: a value is held to its schema where it is read. */
export const Neo4jUri = heldKind<Neo4jUri, string>();

/**
 * `p-<scope>-<sequenceNumber>` — the id of a persisted event delivered on a
 * scoped subscription, or of the `bus:resume-gap` that stands for every event
 * up to that one. Resumable: send it back as that scope's `lastEventId`. Stable
 * across connections, so a client dedups by it.
 */
export type PersistedEventId = components['schemas']['PersistedEventId'];

/** `value` held as the type `PersistedEventId`, unchecked: a value is held to its schema where it is read. */
export const PersistedEventId = heldKind<PersistedEventId, string>();

/**
 * `e-<channel>:<correlationId>` — the id of a frame that carries a
 * correlationId. Deterministic: the same reply has the same id on every
 * connection, so a copy arriving on two connections (a reconnect overlap, or a
 * replay of a retained reply) dedups. Never a resumption watermark.
 */
export type ReplyEventId = components['schemas']['ReplyEventId'];

/** `value` held as the type `ReplyEventId`, unchecked: a value is held to its schema where it is read. */
export const ReplyEventId = heldKind<ReplyEventId, string>();

/**
 * A run's instance, by the name its caller gave it: unique among the target's
 * instances that run on this machine. A second dispatcher beside the first is
 * another instance. The launcher names the instance's container from the
 * target's key and this name.
 */
export type RunInstance = components['schemas']['RunInstance'];

/** `value` held as the type `RunInstance`, unchecked: a value is held to its schema where it is read. */
export const RunInstance = heldKind<RunInstance, string>();

/**
 * A value within a tool call's arguments: any JSON, with no member, at any
 * depth, under a name a credential goes by.
 */
export type ToolArgument = components['schemas']['ToolArgument'];

/** `value` held as the type `ToolArgument`, unchecked: a value is held to its schema where it is read. */
export const ToolArgument = heldKind<ToolArgument, unknown>();

/**
 * A tool call's arguments, by name, as the model gave them, in no model API's
 * shape. A member under a name a credential goes by is refused, however deep in
 * them it is; a credential under any other name is recorded as any argument is.
 */
export type ToolArguments = components['schemas']['ToolArguments'];

/** `value` held as the type `ToolArguments`, unchecked: a value is held to its schema where it is read. */
export const ToolArguments = heldKind<
  ToolArguments,
  { [key: string]: components['schemas']['ToolArgument'] }
>();

/**
 * What a worker is called: one to forty lower-case letters, digits and inner
 * hyphens. It names one worker of a machine, its container there, and its
 * account at each knowledge base it serves, whose issuer calls it by this name.
 */
export type WorkerName = components['schemas']['WorkerName'];

/** `value` held as the type `WorkerName`, unchecked: a value is held to its schema where it is read. */
export const WorkerName = heldKind<WorkerName, string>();
