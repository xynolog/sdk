/**
 * Session-level error surface: a session's own errors, said on its
 * `errors$` (its sign-in could not be checked or renewed, the gateway
 * refused a token just issued, what its client keeps could not be kept, its
 * storage refused a write of it), which a registry says on
 * `XynologBrowser.error$`, with a session it could not make. Per-request
 * errors stay with the caller as normal Promise rejections.
 *
 * `XynologSessionError` extends `XynologError` (the unified Xynolog base)
 * so consumers can catch with `instanceof XynologError` for any error
 * surfaced through the SDK.
 */

import { XynologError, type XynologSessionErrorCode } from '@xynolog/core';

export class XynologSessionError extends XynologError {
  readonly kbId: string | null;

  constructor(
    public readonly code: XynologSessionErrorCode,
    message: string,
    kbId: string | null = null,
  ) {
    super(message, { kbId });
    this.name = 'XynologSessionError';
    this.kbId = kbId;
  }
}

/**
 * A registry was asked to activate a knowledge base it holds no entry of, or
 * to sign out of or remove one it holds no entry of and no sign-in is stored
 * for. An id is all it was given, and an entry is an address and a session,
 * which only a sign-in brings: it refuses, and changes nothing it holds or
 * keeps. A caller's mistake, so it carries no code.
 */
export class UnknownKbError extends XynologError {
  constructor(readonly kbId: string) {
    super(`The registry holds no knowledge base ${kbId}`, { kbId });
    this.name = 'UnknownKbError';
  }
}
