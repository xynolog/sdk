/**
 * Reading a resource's anchored text (`browse.resourceAnchoredText`): the
 * description says which file it is, and the content transport gives the file.
 * Which one is protocol/specs/src/text/anchored-text-cases.json's to say, and
 * core's tests hold `getAnchoredTextChecksum` to every case of it; here the
 * read is held to the same table, and to what it does where the file was
 * written over between its two requests.
 */

import { describe, it, expect, inject, vi } from 'vitest';
import {
  Binary,
  BusRequestError,
  DEFAULT_CLIENT_TIMING,
  TransportError,
  resourceId,
} from '@xynolog/core';
import type { IContentTransport, TransportErrorCode } from '@xynolog/core';
import * as protocolData from '@xynolog/protocol-data';
import { checksumOf } from '../checksum';
import { createTestClient } from '../testing';
import { contentTransportSpies } from './helpers/in-memory-transport';

const RID = resourceId('res-1');
const PACKED = 'application/vnd.xynolog.anchored-text+json';
const bytes = (text: string): Uint8Array => new TextEncoder().encode(text);
const NO_TEXT = bytes('{"declined":"no-text-layer"}');
const ENCRYPTED = bytes('{"declined":"encrypted"}');

/** The description of a PDF whose anchored text is `packed`, or that has none. */
function paper(packed?: Uint8Array) {
  const display = checksumOf(bytes('the paper'));
  return {
    '@context': 'https://schema.org/',
    '@id': RID,
    name: 'A paper',
    representations: [
      { mediaType: 'application/pdf', rel: 'display', checksum: display },
      ...(packed
        ? [
            {
              mediaType: PACKED,
              rel: 'anchored-text',
              checksum: checksumOf(packed),
              contentChecksum: display,
            },
          ]
        : []),
    ],
  };
}

/** What a read of a file gives: its bytes, or the failure of that code. */
type Given = Uint8Array | TransportErrorCode;

/** One read of the anchored text, over the descriptions and the files given in their order. */
async function read(described: readonly unknown[], files: readonly Given[]) {
  const getBinary = vi.fn<IContentTransport['getBinary']>();
  for (const given of files)
    if (typeof given === 'string')
      getBinary.mockRejectedValueOnce(new TransportError(given, given));
    else
      getBinary.mockResolvedValueOnce({
        data: Binary(given),
        contentType: PACKED,
      });
  const { client, transport } = createTestClient({
    timing: DEFAULT_CLIENT_TIMING,
    content: contentTransportSpies({ getBinary }),
  });
  transport.queueReply(
    'browse:resource-requested',
    ...described.map((resource) => ({ resource, lastSequence: 1 })),
  );
  const outcome = await client.browse.resourceAnchoredText(RID).then(
    (answer) => ({ answer }),
    (failure: unknown) => ({ failure }),
  );
  const asked = {
    descriptions: transport.requestLog.length,
    files: getBinary.mock.calls.map(([of, options]) => {
      expect(of).toBe(RID);
      return options?.checksum;
    }),
  };
  client.dispose();
  return { ...outcome, ...asked };
}

describe('browse.resourceAnchoredText', () => {
  for (const stated of protocolData.textAnchoredTextCases(inject('protocol'))
    .cases) {
    it(`reads the file the table says, by its checksum: ${stated.why}`, async () => {
      if ('taken' in stated) {
        const given = await read([stated.resource], ['forbidden']);
        expect(given).toMatchObject({
          failure: { code: 'forbidden' },
          descriptions: 1,
          files: [stated.taken],
        });
        return;
      }
      // Where there is none to take, the answer says so, and no file is read.
      expect(await read([stated.resource], [])).toEqual({
        answer: { kind: stated.absent },
        descriptions: 1,
        files: [],
      });
    });
  }

  it('asks for the description each time, and keeps no answer', async () => {
    const { client, transport } = createTestClient({
      timing: DEFAULT_CLIENT_TIMING,
    });
    const reply = { resource: paper(), lastSequence: 1 };
    transport.queueReply('browse:resource-requested', reply, reply);

    for (const asked of [1, 2]) {
      expect(await client.browse.resourceAnchoredText(RID)).toEqual({
        kind: 'not-yet',
      });
      expect(transport.requestLog).toHaveLength(asked);
    }
    client.dispose();
  });

  // The file may be written over between the description and the read. What is
  // there now is what a new description names.
  it.each<[string, Given]>([
    ['is gone', 'not-found'],
    ['holds other bytes', ENCRYPTED],
  ])(
    'looks once more, from a new description, for a file that %s',
    async (_, first) => {
      expect(
        await read([paper(NO_TEXT), paper(ENCRYPTED)], [first, ENCRYPTED]),
      ).toEqual({
        answer: { kind: 'declined', declined: 'encrypted' },
        descriptions: 2,
        files: [checksumOf(NO_TEXT), checksumOf(ENCRYPTED)],
      });
      // The new description may name no text, and that is the answer.
      expect(await read([paper(NO_TEXT), paper()], [first])).toEqual({
        answer: { kind: 'not-yet' },
        descriptions: 2,
        files: [checksumOf(NO_TEXT)],
      });
    },
  );

  it.each<[string, Given[], TransportErrorCode]>([
    ['gone twice', ['not-found', 'not-found'], 'not-found'],
    ['another twice', [ENCRYPTED, ENCRYPTED], 'error'],
    ['gone, then another', ['not-found', ENCRYPTED], 'error'],
    ['another, then gone', [ENCRYPTED, 'not-found'], 'not-found'],
  ])(
    "fails as the second read did where the file is %s, and doesn't ask again",
    async (_, files, code) => {
      const given = await read([paper(NO_TEXT), paper(NO_TEXT)], files);
      expect(given).toMatchObject({
        failure: { code },
        descriptions: 2,
        files: [checksumOf(NO_TEXT), checksumOf(NO_TEXT)],
      });
    },
  );

  it('fails at once on a file that is no anchored text, and on a read that is refused', async () => {
    // A file with the checksum its description says is the file: that it is no
    // anchored text is not put right by another read.
    const broken = bytes('no text at all');
    expect(await read([paper(broken)], [broken])).toMatchObject({
      failure: {
        code: 'error',
        message: 'The file is not an anchored text: it is no JSON',
      },
      descriptions: 1,
      files: [checksumOf(broken)],
    });
    expect(await read([paper(NO_TEXT)], ['unauthorized'])).toMatchObject({
      failure: { code: 'unauthorized' },
      descriptions: 1,
      files: [checksumOf(NO_TEXT)],
    });
  });

  it('fails as the request does where the resource has no description', async () => {
    const getBinary = vi.fn<IContentTransport['getBinary']>();
    const { client } = createTestClient({
      timing: { ...DEFAULT_CLIENT_TIMING, busRequestTimeoutMs: 20 },
      content: contentTransportSpies({ getBinary }),
      transport: {
        schedule: [{ kind: 'drop-reply' }],
        makeResponse: () => ({}),
      },
    });
    await expect(
      client.browse.resourceAnchoredText(RID),
    ).rejects.toBeInstanceOf(BusRequestError);
    expect(getBinary).not.toHaveBeenCalled();
    client.dispose();
  });
});
