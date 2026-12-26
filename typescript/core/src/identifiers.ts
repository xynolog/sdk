// Generated from protocol/specs/src/identifiers/kinds.json and each kind's schema; do not edit.
// Regenerate: make generate (codegen/lib/identifiers/typescript.ml)

/**
 * The kinds of id. Each is a type of its own, so one kind is not taken for
 * another, and each is made by one constructor that holds text to the kind's
 * rule, which is the schema's pattern; its guard asks the same of text without
 * throwing. A constructor stands where text enters: a URL, a DOM attribute, a
 * script's argument. What the gateway answers is typed already and is not
 * checked again here.
 */

import type {
  ResourceId,
  AnnotationId,
  JobId,
  UserId,
  PrincipalDid,
  KbDid,
  ConversationId,
  TurnId,
  RunId,
  CallId,
} from './types';
import { identifierKind } from './identifier';

const RESOURCE_ID = identifierKind<ResourceId>(
  'ResourceId',
  '^[A-Za-z0-9_-]{1,128}$',
);

/** Whether `value` is a `ResourceId`: where text enters and what is not an id is an answer, not a fault. */
export const isResourceId = RESOURCE_ID.is;

/** `value` as a `ResourceId`. Throws a `TypeError` when the kind's rule refuses it. */
export const resourceId = RESOURCE_ID.of;

const ANNOTATION_ID = identifierKind<AnnotationId>(
  'AnnotationId',
  '^[A-Za-z0-9_-]{1,128}$',
);

/** Whether `value` is a `AnnotationId`: where text enters and what is not an id is an answer, not a fault. */
export const isAnnotationId = ANNOTATION_ID.is;

/** `value` as a `AnnotationId`. Throws a `TypeError` when the kind's rule refuses it. */
export const annotationId = ANNOTATION_ID.of;

const JOB_ID = identifierKind<JobId>('JobId', '^[A-Za-z0-9_-]{1,128}$');

/** Whether `value` is a `JobId`: where text enters and what is not an id is an answer, not a fault. */
export const isJobId = JOB_ID.is;

/** `value` as a `JobId`. Throws a `TypeError` when the kind's rule refuses it. */
export const jobId = JOB_ID.of;

const USER_ID = identifierKind<UserId>('UserId', '^did:\\S+$');

/** Whether `value` is a `UserId`: where text enters and what is not an id is an answer, not a fault. */
export const isUserId = USER_ID.is;

/** `value` as a `UserId`. Throws a `TypeError` when the kind's rule refuses it. */
export const userId = USER_ID.of;

const PRINCIPAL_DID = identifierKind<PrincipalDid>(
  'PrincipalDid',
  "^did:web(:(\\.{0,2}([A-Za-z0-9_-]|%([0189A-F][0-9A-F]|2[0-9A-CF]|3[A-F]|40|5[B-E]|60|7[B-DF]))|\\.{3})[A-Za-z0-9._-]*(%([0189A-F][0-9A-F]|2[0-9A-CF]|3[A-F]|40|5[B-E]|60|7[B-DF])[A-Za-z0-9._-]*)*)+:(users|agents):([A-Za-z0-9._!~*'()-]|%([0189A-F][0-9A-F]|2[02-6BCF]|3[A-F]|40|5[B-E]|60|7[B-DF]))[A-Za-z0-9._!~*'()-]*(%([0189A-F][0-9A-F]|2[02-6BCF]|3[A-F]|40|5[B-E]|60|7[B-DF])[A-Za-z0-9._!~*'()-]*)*$",
);

/** Whether `value` is a `PrincipalDid`: where text enters and what is not an id is an answer, not a fault. */
export const isPrincipalDid = PRINCIPAL_DID.is;

/** `value` as a `PrincipalDid`. Throws a `TypeError` when the kind's rule refuses it. */
export const principalDid = PRINCIPAL_DID.of;

const KB_DID = identifierKind<KbDid>(
  'KbDid',
  '^did:web(:(\\.{0,2}([A-Za-z0-9_-]|%([0189A-F][0-9A-F]|2[0-9A-CF]|3[A-F]|40|5[B-E]|60|7[B-DF]))|\\.{3})[A-Za-z0-9._-]*(%([0189A-F][0-9A-F]|2[0-9A-CF]|3[A-F]|40|5[B-E]|60|7[B-DF])[A-Za-z0-9._-]*)*)+$',
);

/** Whether `value` is a `KbDid`: where text enters and what is not an id is an answer, not a fault. */
export const isKbDid = KB_DID.is;

/** `value` as a `KbDid`. Throws a `TypeError` when the kind's rule refuses it. */
export const kbDid = KB_DID.of;

const CONVERSATION_ID = identifierKind<ConversationId>(
  'ConversationId',
  '^([a-z0-9_-]{1,2}|([bd-moq-z0-9_-][a-z0-9_-]{2}|a([a-tv-z0-9_-][a-z0-9_-]|u[a-wy-z0-9_-])|c([a-np-z0-9_-][a-z0-9_-]|o[a-mo-z0-9_-])|n([a-tv-z0-9_-][a-z0-9_-]|u[a-km-z0-9_-])|p([a-qs-z0-9_-][a-z0-9_-]|r[a-mo-z0-9_-]))|([a-bd-km-z0-9_-][a-z0-9_-]{3}|c([a-np-z0-9_-][a-z0-9_-]{2}|o([a-ln-z0-9_-][a-z0-9_-]|m[a-z0_-]))|l([a-oq-z0-9_-][a-z0-9_-]{2}|p([a-su-z0-9_-][a-z0-9_-]|t[a-z_-])))|[a-z0-9_-]{5,128})$',
);

/** Whether `value` is a `ConversationId`: where text enters and what is not an id is an answer, not a fault. */
export const isConversationId = CONVERSATION_ID.is;

/** `value` as a `ConversationId`. Throws a `TypeError` when the kind's rule refuses it. */
export const conversationId = CONVERSATION_ID.of;

const TURN_ID = identifierKind<TurnId>('TurnId', '^[A-Za-z0-9_-]{1,128}$');

/** Whether `value` is a `TurnId`: where text enters and what is not an id is an answer, not a fault. */
export const isTurnId = TURN_ID.is;

/** `value` as a `TurnId`. Throws a `TypeError` when the kind's rule refuses it. */
export const turnId = TURN_ID.of;

const RUN_ID = identifierKind<RunId>('RunId', '^[A-Za-z0-9_-]{1,128}$');

/** Whether `value` is a `RunId`: where text enters and what is not an id is an answer, not a fault. */
export const isRunId = RUN_ID.is;

/** `value` as a `RunId`. Throws a `TypeError` when the kind's rule refuses it. */
export const runId = RUN_ID.of;

const CALL_ID = identifierKind<CallId>('CallId', '^[A-Za-z0-9_-]{1,128}$');

/** Whether `value` is a `CallId`: where text enters and what is not an id is an answer, not a fault. */
export const isCallId = CALL_ID.is;

/** `value` as a `CallId`. Throws a `TypeError` when the kind's rule refuses it. */
export const callId = CALL_ID.of;
