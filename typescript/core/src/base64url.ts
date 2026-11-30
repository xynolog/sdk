/**
 * Base64url (RFC 4648 section 5), unpadded: what the id of an annotation is
 * cut from, a JWT's segments are written in, and a person's key and a
 * sign-in's PKCE values are spelled in.
 */
export function base64url(bytes: Uint8Array): string {
  let binary = '';
  for (const byte of bytes) binary += String.fromCharCode(byte);
  return btoa(binary)
    .replace(/\+/g, '-')
    .replace(/\//g, '_')
    .replace(/=+$/, '');
}
