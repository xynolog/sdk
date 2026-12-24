/**
 * What an upload's bytes are made from by hand: a source of whole bytes, the
 * sources of an upload's files, how long sources say they are, and an opening
 * of any source. And how a source the SDK opens is read whole, held to the
 * length it states, and what its failures are.
 */

import { TransportError } from './errors';
import type { ByteSource, PutBinaryRequest } from './types';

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
 * The source of each file `request` brings, in the order they are sent: the
 * display's, then each further file's.
 */
export function sourcesOf(request: PutBinaryRequest): ByteSource[] {
  return [
    request.file,
    ...(request.representations ?? []).map(({ file }) => file),
  ];
}

/**
 * How many bytes `sources` state they are together: a `Blob`'s size, or the
 * length a source the SDK opens states. None as soon as one states none.
 */
export function lengthOf(
  ...sources: readonly ByteSource[]
): number | undefined {
  let together = 0;
  for (const source of sources) {
    const length = source instanceof Blob ? source.size : source.length;
    if (length === undefined) return undefined;
    together += length;
  }
  return together;
}

/**
 * A fresh opening of `source`, from its first byte: a `Blob`'s own stream, or
 * what a source the SDK opens opens. Whoever opens it releases it.
 */
export function openSource(source: ByteSource): ReadableStream<Uint8Array> {
  return source instanceof Blob ? source.stream() : source.open();
}

/**
 * What an upload's source failed with: it could not be opened, a read of it
 * failed, or it gave other than the length it states. Its own failure, not
 * the network's, so the upload ends with it and is sent no more. It carries
 * what the source failed with as its cause.
 */
export function sourceFailure(cause: unknown): TransportError {
  return new TransportError(
    `the upload's source could not be read: ${cause instanceof Error ? cause.message : String(cause)}`,
    'error',
    undefined,
    { cause },
  );
}

/**
 * What releasing an opening of an upload's source failed with, carried as its
 * cause. Reported, and never the upload's outcome.
 */
export function releaseFailure(cause: unknown): TransportError {
  return new TransportError(
    `the upload's source could not be released: ${cause instanceof Error ? cause.message : String(cause)}`,
    'error',
    undefined,
    { cause },
  );
}

/**
 * A source the SDK opens, as a `Blob`: opened afresh and read whole. One that
 * cannot be opened, fails as it is read, or gives other than the length it
 * states rejects with its `sourceFailure`. The opening is released however
 * the reading ends: read through, failed, or cancelled by `signal`, which
 * rejects with its reason. A release that fails is told to
 * `onReleaseFailure`, and the reading ends as it would have.
 */
export async function heldOf(
  source: Exclude<ByteSource, Blob>,
  signal: AbortSignal | undefined,
  onReleaseFailure: (failure: TransportError) => void,
): Promise<Blob> {
  if (signal?.aborted) throw signal.reason;
  const { length } = source;
  let reader: ReadableStreamDefaultReader<Uint8Array>;
  try {
    reader = source.open().getReader();
  } catch (error) {
    throw sourceFailure(error);
  }
  let released: Promise<void> | undefined;
  const release = (reason: unknown): Promise<void> =>
    (released ??= reader.cancel(reason).catch((error: unknown) => {
      onReleaseFailure(releaseFailure(error));
    }));
  const cancelled = (): void => void release(signal?.reason);
  signal?.addEventListener('abort', cancelled, { once: true });
  const pieces: Uint8Array<ArrayBuffer>[] = [];
  let given = 0;
  try {
    for (;;) {
      const read = await reader.read().catch((error: unknown) => {
        // Its stream failed: nothing of it is left to release.
        released ??= Promise.resolve();
        throw signal?.aborted ? signal.reason : sourceFailure(error);
      });
      if (signal?.aborted) throw signal.reason;
      if (read.done) {
        const file = new Blob(pieces);
        if (length !== undefined && file.size !== length)
          throw sourceFailure(
            new Error(`it gave ${file.size} bytes, and states ${length}`),
          );
        return file;
      }
      given += read.value.byteLength;
      if (length !== undefined && given > length)
        throw sourceFailure(
          new Error(`it gave more bytes than the ${length} it states`),
        );
      // A `Blob` takes bytes of an `ArrayBuffer` of their own.
      pieces.push(new Uint8Array(read.value));
    }
  } catch (error) {
    await release(error);
    throw error;
  } finally {
    signal?.removeEventListener('abort', cancelled);
  }
}
