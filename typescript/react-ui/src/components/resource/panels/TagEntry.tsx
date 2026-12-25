'use client';

import { useMemo } from 'react';
import { isReady } from '@xynolog/sdk';
import type { Ref } from 'react';
import type { Annotation } from '@xynolog/core';
import { getAnnotationExactText } from '@xynolog/core';
import { getTagCategory, getTagSchemaId } from '@xynolog/core';
import { useObservable } from '../../../hooks/useObservable';
import type { XynologSession } from '@xynolog/sdk';
import { useHoverEmitter } from '../../../hooks/useHoverEmitter';
import { renderAgentLabel } from './agent-label';
import { MakerLine } from './MakerLine';

interface TagEntryProps {
  /** Session for interaction routing (browse.click, tag schemas); the panel threads it. */
  session: XynologSession | null;
  tag: Annotation;
  isFocused: boolean;
  isHovered?: boolean;
  ref?: Ref<HTMLDivElement>;
}

/**
 * @emits browse:click - This entry clicked
 */
export function TagEntry({
  session,
  tag,
  isFocused,
  isHovered = false,
  ref,
}: TagEntryProps) {
  const hoverProps = useHoverEmitter(session, tag.id);

  const selectedText = getAnnotationExactText(tag);
  const category = getTagCategory(tag);
  const schemaId = getTagSchemaId(tag);

  // Resolve the schema's display name from the per-KB tag-schema registry.
  // The registry is runtime-populated (frame.addTagSchema); during the
  // initial fetch the observable yields `undefined`, which we treat as
  // "no schema name available yet" — render the category badge alone
  // until the registry resolves.
  const tagSchemas$ = useMemo(
    () => session?.client.browse.tagSchemas() ?? null,
    [session],
  );
  const schemas = useObservable(tagSchemas$);
  const schema =
    schemaId && schemas && isReady(schemas)
      ? (schemas.value.find((s) => s.id === schemaId) ?? null)
      : null;

  return (
    <div
      ref={ref}
      onClick={() => {
        session?.client.browse.click(tag.id);
      }}
      {...hoverProps}
      className={`xynolog-annotation-entry${isHovered ? ' xynolog-annotation-pulse' : ''}`}
      data-type="tag"
      data-focused={isFocused ? 'true' : 'false'}
    >
      {/* Category badge */}
      <div className="xynolog-annotation-entry__header">
        <span className="xynolog-tag-badge" data-variant="tag">
          {category}
        </span>
        {schema && (
          <span className="xynolog-annotation-entry__meta">{schema.name}</span>
        )}
      </div>

      {/* Selected text */}
      <div className="xynolog-annotation-entry__quote" data-type="tag">
        "{selectedText.substring(0, 150)}
        {selectedText.length > 150 ? '...' : ''}"
      </div>
      {tag.creator && (
        <div className="xynolog-annotation-entry__metadata">
          By {renderAgentLabel(tag.creator)}
        </div>
      )}
      <MakerLine annotation={tag} />
    </div>
  );
}
