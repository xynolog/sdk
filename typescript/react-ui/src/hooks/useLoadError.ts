'use client';

import { useCallback, useState } from 'react';

/**
 * The content a view is to show, `shown`, or `undefined` where it cannot be
 * shown: there is none, or its renderer has said so by calling `onLoadError`.
 *
 * There is none for a file that has no address, or that could not be read. An
 * empty text is content like any other.
 *
 * A failure is that content's, and not the resource's. A file's address is
 * renewed while it is shown, and one that has ended fails a load as surely as
 * a type the browser does not decode. So other content is tried.
 */
export function useLoadError(content: string | undefined): {
  shown: string | undefined;
  onLoadError: () => void;
} {
  const [failed, setFailed] = useState<string | undefined>(undefined);
  const onLoadError = useCallback(() => setFailed(content), [content]);
  return { shown: content === failed ? undefined : content, onLoadError };
}
