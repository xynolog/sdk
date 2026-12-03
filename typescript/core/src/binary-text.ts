/**
 * The text a `Binary` is held as in JSON, as protocol/specs/src/json/binary-cases.json
 * states it: the standard base64 of its bytes, padded (RFC 4648 section 4).
 */

/** `bytes` as their text: each run of bytes has one. */
export function binaryText(bytes: Uint8Array): string {
  let binary = '';
  for (const byte of bytes) binary += String.fromCharCode(byte);
  return btoa(binary);
}

/**
 * The bytes `text` is, or undefined for a text no bytes are written as: one
 * not of the standard alphabet, not a whole four, padded short, with white
 * space, or whose padded last four leaves bits that are not zero. `atob`
 * forgives all but the first, so a text is read only when its bytes are
 * written as it.
 */
export function binaryOf(text: string): Uint8Array | undefined {
  let binary: string;
  try {
    binary = atob(text);
  } catch {
    return undefined;
  }
  const bytes = Uint8Array.from(binary, (character) => character.charCodeAt(0));
  return binaryText(bytes) === text ? bytes : undefined;
}
