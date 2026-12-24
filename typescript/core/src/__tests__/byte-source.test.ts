/**
 * A source of whole bytes, how long sources state they are, and the sources of
 * an upload.
 */

import { describe, expect, test } from 'vitest';
import { byteSourceOf, lengthOf, sourcesOf } from '../byte-source';

const read = async (stream: ReadableStream<Uint8Array>): Promise<Uint8Array> =>
  new Uint8Array(await new Response(stream).arrayBuffer());

describe('byteSourceOf', () => {
  test('is opened afresh each time, from the first byte, and states its length', async () => {
    const whole = byteSourceOf(new Uint8Array([1, 2, 3]));

    expect(whole.length).toBe(3);
    expect(await read(whole.open())).toEqual(new Uint8Array([1, 2, 3]));
    expect(await read(whole.open())).toEqual(new Uint8Array([1, 2, 3]));
  });
});

describe('lengthOf', () => {
  test("is a Blob's size, a stated length, or none", () => {
    expect(lengthOf(new Blob(['four']))).toBe(4);
    expect(lengthOf(byteSourceOf(new Uint8Array(5)))).toBe(5);
    expect(lengthOf({ open: byteSourceOf(new Uint8Array(5)).open })).toBe(
      undefined,
    );
  });

  test('of several is their sum, or none as soon as one states none', () => {
    const [blob, stated] = [
      new Blob(['four']),
      byteSourceOf(new Uint8Array(5)),
    ];
    expect(lengthOf(blob, stated)).toBe(9);
    expect(lengthOf(blob, { open: stated.open }, stated)).toBe(undefined);
  });
});

describe('sourcesOf', () => {
  test("is the display's file, then each further file's in the order given", () => {
    const [file, drawing, thumbnail] = [
      new Blob(['a picture']),
      new Blob(['a drawing']),
      byteSourceOf(new Uint8Array(5)),
    ];
    const alone = {
      name: 'a picture',
      file,
      format: 'image/png',
      storageUri: 'file://a.png',
    };
    expect(sourcesOf(alone)).toEqual([file]);

    const sources = sourcesOf({
      ...alone,
      representations: [
        {
          file: drawing,
          format: 'application/vnd.apple.drawing',
          rel: 'source',
          storageUri: 'file://a.drawing',
        },
        {
          file: thumbnail,
          format: 'image/webp',
          rel: 'thumbnail',
          storageUri: 'file://a.webp',
        },
      ],
    });
    expect(sources).toHaveLength(3);
    [file, drawing, thumbnail].forEach((source, at) =>
      expect(sources[at]).toBe(source),
    );
  });
});
