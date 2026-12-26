/** The parameters a route's path names, each as `{name}`. */
type PathParameters<Path extends string> =
  Path extends `${string}{${infer Name}}${infer Rest}`
    ? Name | PathParameters<Rest>
    : never;

/**
 * A route's path, each parameter it names filled with an id as one segment of
 * it. An id needs no encoding, by its kind's rule; a caller with no type
 * checker can hand over any text, and that text is one segment too.
 */
export function pathOf<Path extends string>(
  path: Path,
  ids: Readonly<Record<PathParameters<Path>, string>>,
): string {
  const segments: Readonly<Record<string, string>> = ids;
  return path.replace(/\{(\w+)\}/g, (_, name: string) =>
    encodeURIComponent(segments[name]!),
  );
}
