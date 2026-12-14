/**
 * An image's SvgSelector: the region its markup draws, and the markup written
 * of a region, as protocol/specs/src/annotations/region-cases.json states
 * them. A region is in the image's own pixels, from its top left.
 */

export interface Point {
  x: number;
  y: number;
}

/** A region of an image: one of the three shapes Protocol writes and reads. */
export type SvgShape =
  | {
      type: 'rect';
      data: { x: number; y: number; width: number; height: number };
    }
  | { type: 'circle'; data: { cx: number; cy: number; r: number } }
  | { type: 'polygon'; data: { points: Point[] } };

/**
 * The markup of an SvgSelector that finds `shape`, each number the shortest
 * decimal that reads back as it.
 */
export function createSvgSelector(shape: SvgShape): string {
  const element = (() => {
    switch (shape.type) {
      case 'rect': {
        const { x, y, width, height } = shape.data;
        return `<rect x="${x}" y="${y}" width="${width}" height="${height}"/>`;
      }
      case 'circle': {
        const { cx, cy, r } = shape.data;
        return `<circle cx="${cx}" cy="${cy}" r="${r}"/>`;
      }
      case 'polygon':
        return `<polygon points="${shape.data.points.map((p) => `${p.x},${p.y}`).join(' ')}"/>`;
    }
  })();
  return `<svg xmlns="http://www.w3.org/2000/svg">${element}</svg>`;
}

function isWhiteSpace(character: string | undefined): boolean {
  return (
    character === ' ' ||
    character === '\t' ||
    character === '\n' ||
    character === '\r'
  );
}

const svgNumberPattern = /^[+-]?(?:\d+(?:\.\d*)?|\.\d+)(?:[eE][+-]?\d+)?$/;

/**
 * `value` as SVG writes a number, whole and with no white space, read as a
 * finite double; else null.
 */
function svgNumber(value: string): number | null {
  if (!svgNumberPattern.test(value)) return null;
  const number = Number(value);
  return Number.isFinite(number) ? number : null;
}

const characterReference = /&#(?:x([0-9a-fA-F]+)|([0-9]+));/g;

/**
 * `value` with each character reference replaced by the character it stands
 * for; null where one stands for no Unicode scalar value.
 */
function withCharacters(value: string): string | null {
  let scalars = true;
  const replaced = value.replace(
    characterReference,
    (
      _reference,
      hexadecimal: string | undefined,
      decimal: string | undefined,
    ) => {
      const code =
        hexadecimal === undefined ? Number(decimal) : parseInt(hexadecimal, 16);
      if (code > 0x10ffff || (code >= 0xd800 && code <= 0xdfff)) {
        scalars = false;
        return '';
      }
      return String.fromCodePoint(code);
    },
  );
  return scalars ? replaced : null;
}

/** Each part of markup that holds no element: what opens it and what closes it. */
const holdingNoElement = [
  ['<!--', '-->'],
  ['<![CDATA[', ']]>'],
  ['<?', '?>'],
] as const;

const shapeNames = ['rect', 'circle', 'polygon'] as const;

/** Whether `character` ends an element's name in its start tag. */
function endsName(character: string | undefined): boolean {
  return (
    character !== undefined &&
    (isWhiteSpace(character) || character === '/' || character === '>')
  );
}

/**
 * The attributes of the start tag whose name ends at `from`, by their whole
 * names, up to the `>` that ends it, the first outside a quoted value: each a
 * name, `=` with white space around it or not, and a value between double or
 * single quotes, the first of a name given twice. Null where no `>` ends it.
 */
function startTagAttributes(
  svg: string,
  from: number,
): Map<string, string> | null {
  const attributes = new Map<string, string>();
  let at = from;
  for (;;) {
    while (at < svg.length && (isWhiteSpace(svg[at]) || svg[at] === '/')) at++;
    if (at === svg.length) return null;
    if (svg[at] === '>') return attributes;
    const nameStart = at;
    while (
      at < svg.length &&
      !isWhiteSpace(svg[at]) &&
      svg[at] !== '=' &&
      svg[at] !== '/' &&
      svg[at] !== '>'
    ) {
      at++;
    }
    const name = svg.slice(nameStart, at);
    while (isWhiteSpace(svg[at])) at++;
    if (svg[at] !== '=') continue;
    at++;
    while (isWhiteSpace(svg[at])) at++;
    const quote = svg[at];
    if (quote !== '"' && quote !== "'") continue;
    const close = svg.indexOf(quote, at + 1);
    if (close === -1) return null;
    if (!attributes.has(name)) attributes.set(name, svg.slice(at + 1, close));
    at = close + 1;
  }
}

/**
 * The first rect, circle or polygon in `svg`, outside every comment, CDATA
 * section and processing instruction, with its start tag's attributes. Null
 * where it has none, or where that one's start tag does not end.
 */
function firstShape(
  svg: string,
): { name: SvgShape['type']; attributes: Map<string, string> } | null {
  let at = svg.indexOf('<');
  while (at !== -1) {
    const held = holdingNoElement.find(([opening]) =>
      svg.startsWith(opening, at),
    );
    if (held !== undefined) {
      const [opening, closing] = held;
      const close = svg.indexOf(closing, at + opening.length);
      if (close === -1) return null;
      at = svg.indexOf('<', close + closing.length);
      continue;
    }
    const name = shapeNames.find(
      (shape) =>
        svg.startsWith(shape, at + 1) && endsName(svg[at + 1 + shape.length]),
    );
    if (name !== undefined) {
      const attributes = startTagAttributes(svg, at + 1 + name.length);
      return attributes === null ? null : { name, attributes };
    }
    at = svg.indexOf('<', at + 1);
  }
  return null;
}

/**
 * The points of a polygon's `points`: numbers separated by white space, a
 * comma, or a comma with white space around it, taken two by two. Null when a
 * number is none or their count is odd.
 */
function pointsOf(value: string): Point[] | null {
  const numbers: number[] = [];
  let at = 0;
  while (isWhiteSpace(value[at])) at++;
  while (at < value.length) {
    const start = at;
    while (at < value.length && !isWhiteSpace(value[at]) && value[at] !== ',') {
      at++;
    }
    const number = svgNumber(value.slice(start, at));
    if (number === null) return null;
    numbers.push(number);
    while (isWhiteSpace(value[at])) at++;
    if (value[at] === ',') {
      at++;
      while (isWhiteSpace(value[at])) at++;
      if (at === value.length) return null;
    }
  }
  if (numbers.length % 2 !== 0) return null;
  const points: Point[] = [];
  for (let i = 0; i < numbers.length; i += 2) {
    points.push({ x: numbers[i], y: numbers[i + 1] });
  }
  return points;
}

/**
 * The region an SvgSelector's markup draws, as SVG draws it: its first rect,
 * circle or polygon. Null where it has none, or where that one draws nothing:
 * a rect without a width and a height above 0, a circle without an `r` above
 * 0, a polygon of fewer than three points, or a value that is no number once
 * its character references are replaced.
 */
export function parseSvgSelector(svg: string): SvgShape | null {
  const shape = firstShape(svg);
  if (shape === null) return null;
  const value = (name: string): string | null | undefined => {
    const written = shape.attributes.get(name);
    return written === undefined ? undefined : withCharacters(written);
  };
  const number = (name: string, absent: number | null): number | null => {
    const read = value(name);
    if (read === undefined) return absent;
    return read === null ? null : svgNumber(read);
  };
  switch (shape.name) {
    case 'rect': {
      const x = number('x', 0);
      const y = number('y', 0);
      const width = number('width', null);
      const height = number('height', null);
      if (x === null || y === null || width === null || height === null) {
        return null;
      }
      if (width <= 0 || height <= 0) return null;
      return { type: 'rect', data: { x, y, width, height } };
    }
    case 'circle': {
      const cx = number('cx', 0);
      const cy = number('cy', 0);
      const r = number('r', null);
      if (cx === null || cy === null || r === null || r <= 0) return null;
      return { type: 'circle', data: { cx, cy, r } };
    }
    case 'polygon': {
      const read = value('points');
      const points =
        read === undefined || read === null ? null : pointsOf(read);
      if (points === null || points.length < 3) return null;
      return { type: 'polygon', data: { points } };
    }
  }
}

/**
 * The markup `svg`, drawn on an image shown at `displayWidth` by
 * `displayHeight`, as it draws on the image at its own `imageWidth` by
 * `imageHeight` pixels. A circle's radius scales by the lesser of the two
 * scales. Markup that draws no region is returned as it is.
 */
export function scaleSvgToNative(
  svg: string,
  displayWidth: number,
  displayHeight: number,
  imageWidth: number,
  imageHeight: number,
): string {
  const parsed = parseSvgSelector(svg);
  if (!parsed) return svg;

  const scaleX = imageWidth / displayWidth;
  const scaleY = imageHeight / displayHeight;

  switch (parsed.type) {
    case 'rect': {
      const { x, y, width, height } = parsed.data;
      return createSvgSelector({
        type: 'rect',
        data: {
          x: x * scaleX,
          y: y * scaleY,
          width: width * scaleX,
          height: height * scaleY,
        },
      });
    }
    case 'circle': {
      const { cx, cy, r } = parsed.data;
      return createSvgSelector({
        type: 'circle',
        data: {
          cx: cx * scaleX,
          cy: cy * scaleY,
          r: r * Math.min(scaleX, scaleY),
        },
      });
    }
    case 'polygon':
      return createSvgSelector({
        type: 'polygon',
        data: {
          points: parsed.data.points.map((p) => ({
            x: p.x * scaleX,
            y: p.y * scaleY,
          })),
        },
      });
  }
}
