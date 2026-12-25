'use client';

import type { Annotation } from '@xynolog/core';
import { renderAgentLabel } from './agent-label';
import { renderInstrumentLabel } from './instrument-label';

/**
 * The line of an annotation's entry that says who made it, where that is not
 * its author, and what they made it with, where they said. An annotation its
 * author made, saying nothing of what with, has no such line.
 */
export function MakerLine({ annotation }: { annotation: Annotation }) {
  const { creator, generator, instrument } = annotation;
  const used = renderInstrumentLabel(instrument);
  const maker =
    generator &&
    generator['@id'] !== creator?.['@id'] &&
    `Via ${renderAgentLabel(generator)}`;
  if (!maker && !used) return null;
  return (
    <div className="xynolog-annotation-entry__metadata">
      {maker ? (used ? `${maker}, with ${used}` : maker) : `With ${used}`}
    </div>
  );
}
