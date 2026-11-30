/**
 * The `@emits` and `@subscribes` tags of react-ui's documentation, held to the
 * bus: each names a channel the bus has. A tag says which channel, and that
 * channel's payload is `EventMap`'s, so a tag that restates the payload in
 * prose (`Payload: …`) restates what it cannot be held to, and is refused.
 */
import { describe, it, expect } from 'vitest';
import { readdirSync, readFileSync } from 'node:fs';
import { resolve } from 'node:path';
import { CHANNEL_SCHEMAS } from '@xynolog/core';

const SOURCES = resolve(__dirname, '..');

/** Every `@emits` and `@subscribes` tag in react-ui's sources: where it is, and the line. */
const tags = readdirSync(SOURCES, { recursive: true, encoding: 'utf8' })
  .filter((file) => /\.tsx?$/.test(file))
  .flatMap((file) =>
    readFileSync(resolve(SOURCES, file), 'utf8')
      .split('\n')
      .flatMap((line, index) =>
        /^\s*\*\s*@(emits|subscribes)\s/.test(line)
          ? [{ at: `${file}:${index + 1}`, line: line.trim() }]
          : [],
      ),
  );

const channels = new Set(Object.keys(CHANNEL_SCHEMAS));

describe("react-ui's bus documentation tags", () => {
  it('are found', () => {
    expect(tags.length).toBeGreaterThan(50);
  });

  it('each name a channel the bus has', () => {
    const unknown = tags.filter(
      ({ line }) => !channels.has(line.split(/\s+/)[2] ?? ''),
    );
    expect(unknown).toEqual([]);
  });

  it('none restates its payload', () => {
    expect(tags.filter(({ line }) => /\bPayload:/.test(line))).toEqual([]);
  });
});
