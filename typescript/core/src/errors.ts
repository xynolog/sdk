/**
 * The unified Xynolog error hierarchy.
 *
 * `XynologError` is the base every other Xynolog error class extends:
 * `TransportError` (here) with `APIError` (http-transport), `BusRequestError`
 * (`bus-request.ts`), `XynologSessionError` (sdk), and the rest. An error
 * that carries a code declares it, as a literal union of its vocabulary, for
 * discriminated handling; one that is a caller's mistake carries none.
 */

import type { TransportErrorCode } from './error-codes';

export class XynologError extends Error {
  constructor(
    message: string,
    public details?: Record<string, unknown>,
    options?: ErrorOptions,
  ) {
    super(message, options);
    this.name = 'XynologError';
    Error.captureStackTrace(this, this.constructor);
  }
}

/** The code an SDK error carries, when it is one that carries a code. */
export function errorCodeOf(error: unknown): string | undefined {
  return error instanceof XynologError &&
    'code' in error &&
    typeof error.code === 'string'
    ? error.code
    : undefined;
}

/**
 * A failure its transport states: a request it could not carry, a refusal
 * over HTTP, or a fault no other code names. Every transport's errors carry a
 * `TransportErrorCode` (`ITransport.errors$`).
 */
export class TransportError extends XynologError {
  constructor(
    message: string,
    public readonly code: TransportErrorCode,
    details?: Record<string, unknown>,
    options?: ErrorOptions,
  ) {
    super(message, details, options);
    this.name = 'TransportError';
  }
}
