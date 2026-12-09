import { isObject } from './type-guards';

/**
 * The way from `value` to the first number it holds, in the order its text
 * holds them, that JSON.parse took past the greatest finite double to an
 * infinity, which no SDK can hold (I-JSON, RFC 7493 § 2.2): `way` and the
 * names of the members it is within, joined by dots, an array adding no step.
 * None when `value` holds no such number.
 */
export function pastDouble(value: unknown, way: string): string | undefined {
  if (typeof value === 'number')
    return Number.isFinite(value) ? undefined : way;
  const members = Array.isArray(value)
    ? value.map((item) => [way, item] as const)
    : isObject(value)
      ? Object.entries(value).map(
          ([name, member]) => [`${way}.${name}`, member] as const,
        )
      : [];
  for (const [within, member] of members) {
    const found = pastDouble(member, within);
    if (found !== undefined) return found;
  }
  return undefined;
}

/**
 * `text` read as JSON, as every reader of a body, a kept value or a token's
 * claims reads it. Text that is no JSON throws a `SyntaxError`, as
 * `JSON.parse` does: among it, text holding a raw character below U+0020 in
 * a string, and text holding a number that IEEE 754's rounding takes past
 * the greatest finite double (`1e400`), which `JSON.parse` alone reads as an
 * infinity. The stream reads a frame with `JSON.parse` and `pastDouble`, as
 * its refusal of such a number names the member that holds it.
 */
export function readJson(text: string): unknown {
  const value: unknown = JSON.parse(text);
  const member = pastDouble(value, 'the text');
  if (member !== undefined)
    throw new SyntaxError(
      `${member} holds a number past the greatest finite double, which is no JSON`,
    );
  return value;
}
