/**
 * What the types that hold a value of another share (held-kinds.ts declares
 * each): a type of its own, made by its one constructor of the value it
 * holds, unchecked, as every SDK makes one. A value is held to its schema
 * where it is read.
 */

/** The constructor of `Held`, a type of its own that holds a `Value`. */
export function heldKind<
  Held extends Value & { readonly __brand: string },
  Value,
>(): (value: Value) => Held {
  const held: (value: Value) => asserts value is Held = () => {};
  return (value) => {
    held(value);
    return value;
  };
}
