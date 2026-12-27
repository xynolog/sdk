import { sha256 } from '@xynolog/core';

/** The checksum of a file's bytes, as its representation states one: their SHA-256, in hexadecimal. */
export const checksumOf = (bytes: Uint8Array): string =>
  Array.from(sha256(bytes), (byte) => byte.toString(16).padStart(2, '0')).join(
    '',
  );
