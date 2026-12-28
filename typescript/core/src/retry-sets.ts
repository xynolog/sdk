// Generated from protocol/specs/src/retry/rules.json; do not edit.
// Regenerate: make generate (codegen/lib/typescript_types/table_modules.ml)

import type { tables } from './types';

import { HttpStatus } from './held-kinds';

/** protocol/specs/src/retry/rules.json, as `RetryRules` types it. */
export const RETRY_RULES: tables['RetryRules'] = {
  $comment:
    "What each retry rule retries, as sets: definitions/tables/retry/cases.ml's rows are examples of them, and its `$comment` says what each rule is for. `boot` and `job` are asked only about a status, and retry one of `statuses` or, for `job`, one at or above `statusFrom`. `transport` retries one of `statuses` when the request carries an `Idempotency-Key` or its method is one of `idempotentMethods`, and nothing with no status: a request whose connection failed is the transport's to send again, not this rule's (contract/TRANSPORT-CONTRACT.md). A session's ask of who its token is, which `validate` makes, is no request this rule is asked about: it is sent again only for want of an answer, and never after a status, 503 among them (contract/TRANSPORT-CONTRACT.md § Failures; definitions/tables/session/cases.ml, `startup`). `refresh` retries one of `statuses`, one at or above `statusFrom`, and, as `noResponse` says, an exchange the issuer did not answer. `follow` is asked only about the code a request failed with, by whoever sends that request again itself. When the code is one of `codes`, a job's follower asks for the job's status again, a jobs unit lists the jobs again, and a worker says who works here, claims and ends a job again, each after `jobAskAgainMs`. A held job sends a batch of annotations again (contract/WORKER-CONTRACT.md A5, which also sends one again, once, after `error`). No rule retries 401: a refused credential is renewed before any rule is asked.",
  boot: {
    statuses: [HttpStatus(429), HttpStatus(503), HttpStatus(504)],
  },
  job: {
    statuses: [HttpStatus(408), HttpStatus(409), HttpStatus(429)],
    statusFrom: HttpStatus(500),
  },
  transport: {
    statuses: [
      HttpStatus(408),
      HttpStatus(413),
      HttpStatus(429),
      HttpStatus(500),
      HttpStatus(502),
      HttpStatus(503),
      HttpStatus(504),
    ],
    idempotentMethods: ['GET', 'HEAD', 'PUT', 'DELETE', 'OPTIONS', 'TRACE'],
  },
  refresh: {
    statuses: [HttpStatus(408), HttpStatus(429)],
    statusFrom: HttpStatus(500),
    noResponse: true,
  },
  follow: {
    codes: [
      'bus.timeout',
      'bus.peer-unavailable',
      'rate-limited',
      'unavailable',
    ],
  },
};
