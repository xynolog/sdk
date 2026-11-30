/**
 * What an upload's bytes are made from by hand: a source of whole bytes, how
 * long any source says it is, and an opening of any source.
 */

import type { ByteSource } from './types';

/**
 * A source of `bytes`, held whole, of their length: each opening reads them
 * from the first byte, in one piece. It is one the SDK opens, not a `Blob`.
 */
export function byteSourceOf(bytes: Uint8Array): Exclude<ByteSource, Blob> {
  return {
    open: () =>
      new ReadableStream<Uint8Array>({
        start(controller) {
          controller.enqueue(bytes);
          controller.close();
        },
      }),
    length: bytes.byteLength,
  };
}

/**
 * How many bytes `source` states it is: a `Blob`'s size, or the length a
 * source the SDK opens states, which may be none.
 */
export function lengthOf(source: ByteSource): number | undefined {
  return source instanceof Blob ? source.size : source.length;
}

/**
 * A fresh opening of `source`, from its first byte: a `Blob`'s own stream, or
 * what a source the SDK opens opens. Whoever opens it releases it.
 */
export function openSource(source: ByteSource): ReadableStream<Uint8Array> {
  return source instanceof Blob ? source.stream() : source.open();
}
