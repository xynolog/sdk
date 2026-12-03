/**
 * The replacer the JSON the SDK sends and keeps is written with
 * (`JSON.stringify(value, refuseNonFinite)`): it refuses a NaN or an
 * infinity, which JSON has no text for and RFC 8785 refuses to write, where
 * `JSON.stringify` alone would write `null` in its place. The refusal is a
 * `TypeError`, as `JSON.stringify`'s own refusal of what does not encode is.
 */
export function refuseNonFinite(key: string, value: unknown): unknown {
  if (typeof value === 'number' && !Number.isFinite(value))
    throw new TypeError(
      `${key === '' ? 'The value' : `The member ${key}`} is ${String(value)}, which is no number JSON writes`,
    );
  return value;
}
