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

/** `value` as SVG writes a number, whole and with no white space; else null. */
function svgNumber(value: string): number | null {
  return svgNumberPattern.test(value) ? Number(value) : null;
}

/**
 * The first start tag in `svg` named `rect`, `circle` or `polygon`: its name,
 * and its attributes up to the `>` that ends it. A name runs from `<` to white
 * space, `/`, `>` or the next `<`, so each character is read once.
 */
function firstShapeTag(
  svg: string,
): { name: SvgShape['type']; attributes: string } | null {
  for (
    let open = svg.indexOf('<');
    open !== -1;
    open = svg.indexOf('<', open + 1)
  ) {
    let end = open + 1;
    while (
      end < svg.length &&
      !isWhiteSpace(svg[end]) &&
      svg[end] !== '/' &&
      svg[end] !== '>' &&
      svg[end] !== '<'
    ) {
      end++;
    }
    const name = svg.slice(open + 1, end);
    if (name !== 'rect' && name !== 'circle' && name !== 'polygon') continue;
    const close = svg.indexOf('>', end);
    if (close === -1) return null;
    return { name, attributes: svg.slice(end, close) };
  }
  return null;
}

/**
 * The attributes of a start tag, by their whole names: each a name, `=` with
 * white space around it or not, and a value between double or single quotes.
 */
function attributesOf(tag: string): Map<string, string> {
  const attributes = new Map<string, string>();
  let at = 0;
  while (at < tag.length) {
    while (at < tag.length && (isWhiteSpace(tag[at]) || tag[at] === '/')) at++;
    const nameStart = at;
    while (
      at < tag.length &&
      !isWhiteSpace(tag[at]) &&
      tag[at] !== '=' &&
      tag[at] !== '/'
    ) {
      at++;
    }
    const name = tag.slice(nameStart, at);
    while (isWhiteSpace(tag[at])) at++;
    if (tag[at] !== '=') continue;
    at++;
    while (isWhiteSpace(tag[at])) at++;
    const quote = tag[at];
    if (quote !== '"' && quote !== "'") continue;
    const close = tag.indexOf(quote, at + 1);
    if (close === -1) break;
    if (!attributes.has(name)) attributes.set(name, tag.slice(at + 1, close));
    at = close + 1;
  }
  return attributes;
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
 * 0, a polygon of fewer than three points, or a value that is no number.
 */
export function parseSvgSelector(svg: string): SvgShape | null {
  const tag = firstShapeTag(svg);
  if (tag === null) return null;
  const attributes = attributesOf(tag.attributes);
  const number = (name: string, absent: number | null): number | null => {
    const value = attributes.get(name);
    return value === undefined ? absent : svgNumber(value);
  };
  switch (tag.name) {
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
      const value = attributes.get('points');
      const points = value === undefined ? null : pointsOf(value);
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
