/**
 * The records Protocol states in its tables, by their names: each is
 * `records['<Name>']`. A component schema's type is named in `types.ts`.
 *
 * These are not about the bus. They live here so that bus-protocol.ts can
 * focus on channel-protocol concerns (EventMap, CHANNEL_SCHEMAS, scope
 * classification).
 */

import type { records } from './types';

// What a job is asked with and what it reports, under the spec's own names —
// the wire owns these shapes, and a differently-named local alias is a rename
// layer, not a derivation.

export type EngineWithLimits = records['EngineWithLimits'];

/** A resource's bytes, whole, with the media type they were answered with. */
export type ResourceRepresentation = records['ResourceRepresentation'];

/**
 * What a registry of knowledge bases hands its caller, and what the state
 * units' signals say: records Protocol states in its tables
 * (protocol/specs/src/client/registry.json, client/state-units.json), with why
 * a session ended (session/cases.json's `told`) and what is kept of a sign-in
 * (session/stored.json).
 */
export type ConnectionIdentity = records['ConnectionIdentity'];
export type Expected = records['Expected'];
export type SignInOutcome = records['SignInOutcome'];
export type KbReadVerdict = records['KbReadVerdict'];
export type TabCheck = records['TabCheck'];
export type KbSessionStatus = records['KbSessionStatus'];
export type SessionEnded = records['SessionEnded'];
export type PermissionDenied = records['PermissionDenied'];
export type KbIdentityConflict = records['KbIdentityConflict'];
export type SessionEndReason = records['SessionEndReason'];
export type StoredSession = records['StoredSession'];
export type PendingAuthorization = records['PendingAuthorization'];

/**
 * The client types (protocol/specs/src/client/types) a client holds beside the
 * wire's, the options its methods take, and why discovery found no launcher
 * (client/discovery-absent.json).
 */
export type AnchorMethod = records['AnchorMethod'];
export type MatchQuality = records['MatchQuality'];
export type Fault = records['Fault'];
export type FrameRefusal = records['FrameRefusal'];

/**
 * The codes a failure of several vocabularies carries: a request's
 * (`RequestFailureCode`, a bus or a transport code) and a delegated job's
 * follower's (`DelegationFailureCode`, a job's code or its request's).
 */
export type RequestFailureCode = records['RequestFailureCode'];
export type DelegationFailureCode = records['DelegationFailureCode'];
export type FrameRefusalReason = records['FrameRefusalReason'];
export type DiscoveryAbsent = records['DiscoveryAbsent'];
export type DiscoveryManaged = records['DiscoveryManaged'];
export type DiscoveryUnchanged = records['DiscoveryUnchanged'];
export type DiscoveryState = records['DiscoveryState'];
export type DiscoveryRead = records['DiscoveryRead'];
export type DiscoveryDiff = records['DiscoveryDiff'];
export type BeginAuthorizationOptions = records['BeginAuthorizationOptions'];
export type DeviceCode = records['DeviceCode'];
export type IssuedTokens = records['IssuedTokens'];
export type PdfCoordinate = records['PdfCoordinate'];
export type PendingAnnotation = records['PendingAnnotation'];
export type QuotedText = records['QuotedText'];
export type TextSpan = records['TextSpan'];
export type ReconciledSpan = records['ReconciledSpan'];
export type UploadProgress = records['UploadProgress'];
export type ClaimOptions = records['ClaimOptions'];
export type CreateFromTokenOptions = records['CreateFromTokenOptions'];
export type GatherResourceOptions = records['GatherResourceOptions'];
export type JobPollOptions = records['JobPollOptions'];
export type MatchSearchOptions = records['MatchSearchOptions'];
export type ResourceSearchFilters = records['ResourceSearchFilters'];
export type WorkerVitals = records['WorkerVitals'];
export type HeldJobStall = records['HeldJobStall'];
export type ClaimRefusal = records['ClaimRefusal'];
export type JobCheckpoint = records['JobCheckpoint'];
export type JobFailure = records['JobFailure'];
export type JobReached = records['JobReached'];
