/**
 * An upload's multipart body, as the gateway's schemas name its members:
 * `ResourceUpload`'s for a new resource, `RepresentationUpload`'s for a file
 * added to one, `AnchoredTextUpload`'s for a file's anchored text,
 * `MessageUpload`'s for a message, and `GivenTextUpload`'s for a text a model
 * is given. It is the form's own bytes, encoded as the runtime's
 * `FormData` encodes a form, around each file's. A file's bytes go between,
 * opened afresh for each sending, so the form is never sent without them.
 */

import {
  TransportError,
  givenTextFormats,
  refuseNonFinite,
  uuidV4,
  type ByteSource,
  type PutAnchoredTextRequest,
  type PutBinaryRequest,
  type PutGivenTextRequest,
  type PutMessageRequest,
  type PutRepresentationRequest,
  type components,
} from '@xynolog/core';

/** The members of an upload that makes a resource. */
type ResourceUploadField = keyof components['schemas']['ResourceUpload'];

/** The members of an upload that adds a file to a resource. */
type RepresentationUploadField =
  keyof components['schemas']['RepresentationUpload'];

/** The members of an upload that adds a file's anchored text to its resource. */
type AnchoredTextUploadField =
  keyof components['schemas']['AnchoredTextUpload'];

/** The members of an upload that makes a message. */
type MessageUploadField = keyof components['schemas']['MessageUpload'];

/** The members of an upload that keeps a text a model is given. */
type GivenTextUploadField = keyof components['schemas']['GivenTextUpload'];

/** What an upload states of a file beside the display. */
type RepresentationField = keyof components['schemas']['RepresentationFields'];

/** A file part: its name, its media type, and what its bytes are read from. */
interface FilePart {
  readonly filename: string;
  readonly type: string;
  readonly source: ByteSource;
}

/**
 * How each member of a form is sent of a request: as text, as a part for each
 * file, or not at all. Every member is named, so one the schema gains or loses
 * does not compile; they are sent in this order.
 */
type Members<Field extends string, Request> = {
  readonly [field in Field]: (
    request: Request,
  ) => string | readonly FilePart[] | undefined;
};

/** A list or an object that a form carries as JSON text, where the upload states it. */
const asJson = (stated: object | undefined): string | undefined =>
  stated && JSON.stringify(stated, refuseNonFinite);

/** A number a form carries as its text, where the upload states it. */
const numbered = (stated: number | undefined): string | undefined =>
  stated === undefined ? undefined : String(stated);

/** What an upload states of a file beside the display, each member as text. */
const REPRESENTATION_FIELDS: {
  readonly [field in RepresentationField]: (
    request: PutRepresentationRequest,
  ) => string | undefined;
} = {
  format: (request) => request.format,
  rel: (request) => request.rel,
  storageUri: (request) => request.storageUri,
  language: (request) => request.language || undefined,
  instrument: (request) => asJson(request.instrument),
};

const REPRESENTATION_FORM: Members<
  RepresentationUploadField,
  PutRepresentationRequest
> = {
  ...REPRESENTATION_FIELDS,
  file: (request) => [representationPartOf(request)],
};

/** What every anchored text is, and every upload of one says. */
export const ANCHORED_TEXT = {
  format: 'application/vnd.xynolog.anchored-text+json',
  rel: 'anchored-text',
} as const satisfies Pick<
  components['schemas']['AnchoredTextFields'],
  'format' | 'rel'
>;

/** An anchored text's file is named by what it is: nobody names where it goes, and a `File`'s own name and type say nothing of it. */
const ANCHORED_TEXT_FORM: Members<
  AnchoredTextUploadField,
  PutAnchoredTextRequest
> = {
  format: () => ANCHORED_TEXT.format,
  rel: () => ANCHORED_TEXT.rel,
  contentChecksum: (request) => request.contentChecksum,
  replaces: (request) => request.replaces,
  jobId: (request) => request.jobId,
  attempt: (request) => numbered(request.attempt),
  language: (request) => request.language || undefined,
  instrument: (request) => asJson(request.instrument),
  file: ({ file }) => [partOf(ANCHORED_TEXT.rel, ANCHORED_TEXT.format, file)],
};

const RESOURCE_FORM: Members<ResourceUploadField, PutBinaryRequest> = {
  name: (request) => request.name,
  format: (request) => request.format,
  storageUri: (request) => request.storageUri,
  file: (request) => [filePartOf(request, request.name)],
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
  originatedFrom: (request) => asJson(request.originatedFrom),
  instrument: (request) => asJson(request.instrument),
  jobId: (request) => request.jobId || undefined,
  attempt: (request) => numbered(request.attempt),
  cloneToken: (request) => request.cloneToken || undefined,
  archiveOriginal: (request) =>
    request.archiveOriginal === undefined
      ? undefined
      : String(request.archiveOriginal),
  isDraft: (request) =>
    request.isDraft === undefined ? undefined : String(request.isDraft),
  representationFields: (request) =>
    request.representations && request.representations.length > 0
      ? JSON.stringify(
          request.representations.map(representationFieldsOf),
          refuseNonFinite,
        )
      : undefined,
  representation: (request) =>
    request.representations?.map(representationPartOf),
};

/** A message's file is named by its `name`, and is of its `format`: the upload states both, so a `File`'s own are neither. */
const MESSAGE_FORM: Members<MessageUploadField, PutMessageRequest> = {
  name: (request) => request.name,
  file: ({ name, format, file }) => [partOf(name, format, file)],
  format: (request) => request.format,
  priorTurnId: (request) => request.priorTurnId,
  runId: (request) => request.runId,
  instrument: (request) => asJson(request.instrument),
};

/** A given text's file is named by what it is made as, and is of the format Protocol gives that kind. */
const GIVEN_TEXT_FORM: Members<GivenTextUploadField, PutGivenTextRequest> = {
  madeAs: (request) => request.madeAs,
  file: ({ madeAs, file }) => [partOf(madeAs, givenTextFormats[madeAs], file)],
};

/** What an upload states of `request`'s file, by its members' names: one it does not state is left out as JSON is written. */
function representationFieldsOf(
  request: PutRepresentationRequest,
): Record<string, string | undefined> {
  return Object.fromEntries(
    Object.entries(REPRESENTATION_FIELDS).map(([field, encode]) => [
      field,
      encode(request),
    ]),
  );
}

/** The part of a file beside the display: a `File`'s own name, and for any other bytes the last segment of where they go. */
function representationPartOf(request: PutRepresentationRequest): FilePart {
  const { storageUri } = request;
  return filePartOf(request, storageUri.slice(storageUri.lastIndexOf('/') + 1));
}

/**
 * The part of a file: a `File`'s own name and type, and for any other bytes
 * `name` and the format the upload states.
 */
function filePartOf(
  { file, format }: { file: ByteSource; format: string },
  name: string,
): FilePart {
  const stated = partOf(name, format, file);
  return typeof File !== 'undefined' && file instanceof File
    ? {
        filename: file.name,
        type: file.type || 'application/octet-stream',
        source: file,
      }
    : stated;
}

/**
 * A file part of the name and the format an upload states. A format that
 * holds a line break would write a header of its own in the part, and is
 * refused; the type of a `File` can hold none.
 */
function partOf(
  filename: string,
  format: string,
  source: ByteSource,
): FilePart {
  if (/[\r\n]/.test(format))
    throw new TransportError(
      `the format of an upload's file holds a line break: ${JSON.stringify(format)}`,
      'error',
    );
  return { filename, type: format, source };
}

/** A file an upload brings, and the form's bytes that go before its own. */
export interface UploadFile {
  /** The end of the file before it, the members between them, and its own part's headers. */
  readonly before: Uint8Array<ArrayBuffer>;
  readonly source: ByteSource;
}

/** An upload's body, but for its files' own bytes. */
export interface UploadForm {
  /** The body's media type, which names its boundary. */
  readonly contentType: string;
  /** The upload's files, in the order their bytes are sent. */
  readonly files: readonly UploadFile[];
  /** The end of the last file's part, every member after it, and the body's end. */
  readonly after: Uint8Array<ArrayBuffer>;
}

/** A name or a filename as `FormData` writes it in a part's header. */
const quoted = (text: string): string =>
  text.replace(/\n/g, '%0A').replace(/\r/g, '%0D').replace(/"/g, '%22');

/** A text value as `FormData` sends it: each line break a CRLF. */
const lines = (text: string): string => text.replace(/\r\n|\r|\n/g, '\r\n');

/** The multipart body of the upload that makes the resource `request` states. */
export const resourceFormOf = (request: PutBinaryRequest): UploadForm =>
  formOf(RESOURCE_FORM, request);

/** The multipart body of the upload that adds `request`'s file to a resource. */
export const representationFormOf = (
  request: PutRepresentationRequest,
): UploadForm => formOf(REPRESENTATION_FORM, request);

/** The multipart body of the upload that adds `request`'s anchored text to a resource. */
export const anchoredTextFormOf = (
  request: PutAnchoredTextRequest,
): UploadForm => formOf(ANCHORED_TEXT_FORM, request);

/** The multipart body of the upload that makes the message `request` states. */
export const messageFormOf = (request: PutMessageRequest): UploadForm =>
  formOf(MESSAGE_FORM, request);

/** The multipart body of the upload that keeps the text `request` gives. */
export const givenTextFormOf = (request: PutGivenTextRequest): UploadForm =>
  formOf(GIVEN_TEXT_FORM, request);

function formOf<Request>(
  members: Members<string, Request>,
  request: Request,
): UploadForm {
  const boundary = `----XynologUpload${uuidV4().replace(/-/g, '')}`;
  const encoder = new TextEncoder();
  const files: UploadFile[] = [];
  let written = '';
  for (const [field, encode] of Object.entries(members)) {
    const value = encode(request);
    if (value === undefined) continue;
    const opening =
      `--${boundary}\r\n` +
      `Content-Disposition: form-data; name="${quoted(lines(field))}"`;
    if (typeof value === 'string') {
      written += `${opening}\r\n\r\n${lines(value)}\r\n`;
      continue;
    }
    for (const { filename, type, source } of value) {
      written +=
        `${opening}; filename="${quoted(filename)}"\r\n` +
        `Content-Type: ${type}\r\n\r\n`;
      files.push({ before: encoder.encode(written), source });
      written = '\r\n';
    }
  }
  return {
    contentType: `multipart/form-data; boundary=${boundary}`,
    files,
    after: encoder.encode(`${written}--${boundary}--\r\n`),
  };
}
