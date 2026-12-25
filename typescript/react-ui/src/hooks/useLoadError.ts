'use client';

import { useCallback, useState } from 'react';

/**
 * Whether the content a view was given could not be shown, which its renderer
 * says by calling `onLoadError`.
 *
 * The failure is that content's, and not the resource's. A media URL is made
 * anew each time its token is renewed, and a refused token fails a load as
 * surely as a type the browser does not decode. So other content is tried.
 */
export function useLoadError(content: string): {
  failed: boolean;
  onLoadError: () => void;
} {
  const [failedContent, setFailedContent] = useState<string | null>(null);
  const onLoadError = useCallback(() => setFailedContent(content), [content]);
  return { failed: failedContent === content, onLoadError };
}
