/**
 * A resource's anchored text: the text of a PDF, or of another file whose
 * text is not its bytes, with the place of each word. It is one of the
 * resource's files, which the knowledge base gives a reader that asks for it
 * (`browse.resourceAnchoredText`). `unpackAnchoredText` reads that file's bytes,
 * by protocol/specs/src/text/unpack-cases.json. `getAnchoredTextChecksum` tells
 * it by the resource's description, for a program that has to know which it is
 * without reading it, by protocol/specs/src/text/anchored-text-cases.json.
 */

import type { TransportErrorCode } from './error-codes';
import { TransportError } from './errors';
import { said } from './fault-said';
import { derivesTextOf } from './media-types';
import { readJson } from './read-json';
import { readOfShape } from './required';
import { getPrimaryRepresentation, representationsOf } from './resource-utils';
import { isStretchOf } from './span-refusal';
import { textOffsets } from './text-offsets';
import type {
  AnchoredTextAbsent,
  ExtractionOutcome,
  PageAnchoredText,
  PageAnchoredTextExtractedLinesItem,
  PdfTextItem,
  ResourceDescriptor,
} from './types';

/**
 * The checksum of the anchored text a reader of `resource` takes, or why there
 * is none to take.
 *
 * It is the one that says it was read from the display's bytes, wherever it is
 * among the representations. One read from other bytes would put its words
 * where they are not, and is passed over. There is none to take of a display
 * whose media type has no anchored text (`no-map`), nor where none was read
 * from its bytes (`not-yet`).
 */
export function getAnchoredTextChecksum(
  resource: ResourceDescriptor,
): string | AnchoredTextAbsent {
  const display = getPrimaryRepresentation(resource);
  if (display === undefined || !derivesTextOf(display.mediaType))
    return { kind: 'no-map' };
  const text =
    display.checksum === undefined
      ? undefined
      : representationsOf(resource).find(
          ({ rel, checksum, contentChecksum }) =>
            rel === 'anchored-text' &&
            contentChecksum === display.checksum &&
            checksum !== undefined,
        );
  return text?.checksum ?? { kind: 'not-yet' };
}

/**
 * The bytes of an anchored text unpacked: the text with an item for each word,
 * in the file's order, and what the file says of how it was read; or the
 * decline that says why there is none.
 *
 * A file is taken whole or refused whole. One that is no JSON, is not of the
 * shape `PageAnchoredText`, or has a word that is no stretch of its text
 * throws a `TransportError` whose code is `error`.
 */
export function unpackAnchoredText(data: Uint8Array): ExtractionOutcome {
  const packed = packedIn(data);
  if ('declined' in packed)
    return { kind: 'declined', declined: packed.declined };
  const { text, method, pdfClass, ocrConfidence, unreadPages } = packed;
  const { length } = textOffsets(text);
  const items = packed.lines.flatMap((line, at) =>
    line.words.map((word, place) => {
      const item = itemOf(line, word, length);
      if (item === undefined)
        throw noAnchoredText(
          `its \`lines[${at}].words[${place}]\` is no stretch of its text`,
        );
      return item;
    }),
  );
  return {
    kind: 'extracted',
    text,
    items,
    method,
    ...(pdfClass === undefined ? {} : { pdfClass }),
    ...(ocrConfidence === undefined ? {} : { ocrConfidence }),
    ...(unreadPages === undefined ? {} : { unreadPages }),
  };
}

/** The bytes of a file as the `PageAnchoredText` they are. */
function packedIn(data: Uint8Array): PageAnchoredText {
  let value: unknown;
  try {
    // A byte-order mark is no JSON, and stays in the text to be refused as none.
    value = readJson(
      new TextDecoder('utf-8', { fatal: true, ignoreBOM: true }).decode(data),
    );
  } catch {
    throw noAnchoredText('it is no JSON');
  }
  const reading = readOfShape({ ref: 'PageAnchoredText' }, value);
  if ('fault' in reading) throw noAnchoredText(said(reading.fault));
  // With no fault, what is read is of the shape it was read by.
  return reading.read as PageAnchoredText;
}

const noAnchoredText = (why: string): TransportError =>
  new TransportError(
    `The file is not an anchored text: ${why}`,
    'error' satisfies TransportErrorCode,
  );

/** A word of a line, `[x, width, start, end]`, as an item, or nothing where it is no stretch of a text of `length` code points. */
function itemOf(
  { p, y, h }: PageAnchoredTextExtractedLinesItem,
  word: readonly number[],
  length: number,
): PdfTextItem | undefined {
  const [x, width, start, end] = word;
  if (
    x === undefined ||
    width === undefined ||
    start === undefined ||
    end === undefined ||
    start === end ||
    !isStretchOf(length, start, end)
  )
    return undefined;
  return { start, end, page: p, x, y, width, height: h };
}
