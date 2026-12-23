/**
 * An upload's multipart body, as the gateway's `ResourceUpload` names its
 * members: the bytes before the file's and the bytes after them, encoded as
 * the runtime's `FormData` encodes a form. The file's own bytes go between,
 * opened afresh for each sending, so neither half is ever sent without them.
 */

import {
  refuseNonFinite,
  uuidV4,
  type PutBinaryRequest,
  type components,
} from '@xynolog/core';

/** An upload's members, as the gateway's `ResourceUpload` names them. */
type UploadField = keyof components['schemas']['ResourceUpload'];

/** The file part's name and media type. */
interface FilePart {
  readonly filename: string;
  readonly type: string;
}

/**
 * How each of an upload's members is sent: as text, as the file, or not at
 * all. Every member is named, so one `ResourceUpload` gains or loses does not
 * compile; they are sent in this order.
 */
const UPLOAD_FORM: {
  [field in UploadField]: (
    request: PutBinaryRequest,
  ) => string | FilePart | undefined;
} = {
  name: (request) => request.name,
  format: (request) => request.format,
  storageUri: (request) => request.storageUri,
  file: filePartOf,
  entityTypes: (request) =>
    request.entityTypes && request.entityTypes.length > 0
      ? JSON.stringify(request.entityTypes, refuseNonFinite)
      : undefined,
  language: (request) => request.language || undefined,
  sourceAnnotationId: (request) =>
    request.sourceAnnotationId ? String(request.sourceAnnotationId) : undefined,
  sourceResourceId: (request) =>
    request.sourceResourceId ? String(request.sourceResourceId) : undefined,
  generationPrompt: (request) => request.generationPrompt || undefined,
  originatedFrom: (request) =>
    request.originatedFrom
      ? JSON.stringify(request.originatedFrom, refuseNonFinite)
      : undefined,
  generator: (request) =>
    request.generator
      ? JSON.stringify(request.generator, refuseNonFinite)
      : undefined,
  jobId: (request) => request.jobId || undefined,
  cloneToken: (request) => request.cloneToken || undefined,
  archiveOriginal: (request) =>
    request.archiveOriginal === undefined
      ? undefined
      : String(request.archiveOriginal),
  isDraft: (request) =>
    request.isDraft === undefined ? undefined : String(request.isDraft),
};

/**
 * The file part's name and type: a `File`'s own, and for any other bytes the
 * resource's name and format.
 */
function filePartOf(request: PutBinaryRequest): FilePart {
  return typeof File !== 'undefined' && request.file instanceof File
    ? {
        filename: request.file.name,
        type: request.file.type || 'application/octet-stream',
      }
    : { filename: request.name, type: request.format };
}

/** An upload's body, but for the file's own bytes. */
export interface UploadForm {
  /** The body's media type, which names its boundary. */
  readonly contentType: string;
  /** Every member before the file, and the file part's own headers. */
  readonly before: Uint8Array<ArrayBuffer>;
  /** The end of the file part, every member after it, and the body's end. */
  readonly after: Uint8Array<ArrayBuffer>;
}

/** A name or a filename as `FormData` writes it in a part's header. */
const quoted = (text: string): string =>
  text.replace(/\n/g, '%0A').replace(/\r/g, '%0D').replace(/"/g, '%22');

/** A text value as `FormData` sends it: each line break a CRLF. */
const lines = (text: string): string => text.replace(/\r\n|\r|\n/g, '\r\n');

/** `request`'s multipart body around its file's bytes. */
export function uploadFormOf(request: PutBinaryRequest): UploadForm {
  const boundary = `----XynologUpload${uuidV4().replace(/-/g, '')}`;
  let before = '';
  let after: string | undefined;
  for (const [field, encode] of Object.entries(UPLOAD_FORM)) {
    const value = encode(request);
    if (value === undefined) continue;
    if (typeof value === 'string') {
      const part =
        `--${boundary}\r\n` +
        `Content-Disposition: form-data; name="${quoted(lines(field))}"\r\n\r\n` +
        `${lines(value)}\r\n`;
      if (after === undefined) before += part;
      else after += part;
      continue;
    }
    before +=
      `--${boundary}\r\n` +
      `Content-Disposition: form-data; name="${quoted(lines(field))}"; filename="${quoted(value.filename)}"\r\n` +
      `Content-Type: ${value.type}\r\n\r\n`;
    after = '\r\n';
  }
  if (after === undefined) throw new Error('an upload names no file part');
  const encoder = new TextEncoder();
  return {
    contentType: `multipart/form-data; boundary=${boundary}`,
    before: encoder.encode(before),
    after: encoder.encode(`${after}--${boundary}--\r\n`),
  };
}
