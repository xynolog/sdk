import { BehaviorSubject, type Observable } from 'rxjs';
import type {
  AccessToken,
  ResourceDescriptor,
  ResourceId,
} from '@xynolog/core';
import { createDisposer } from '@xynolog/sdk';
import type { StateUnit } from '@xynolog/core';
import type { ShellStateUnit } from '../../../state/shell-state-unit';
import { trackList, type ListState } from '../../../state/list-state';
import type { XynologSession } from '@xynolog/sdk';
import {
  decodeWithCharset,
  extensionForMediaType,
  folderOf,
  getPrimaryRepresentation,
  getStorageUri,
} from '@xynolog/core';
import type { UploadProgress } from '@xynolog/sdk';
import { entryAt } from './clone-place';

export type ComposeMode = 'new' | 'clone';

export interface ComposeParams {
  mode?: string | undefined;
  token?: string | undefined;
}

export interface CloneData {
  sourceResource: ResourceDescriptor;
  sourceContent: string;
  /** The names in the source's folder, its own file's among them. */
  sourceFolderNames: string[];
}

export interface SaveResourceParams {
  mode: ComposeMode;
  name: string;
  storageUri: string;
  content?: string;
  file?: File;
  format?: string;
  charset?: string;
  entityTypes?: string[];
  language: string;
  archiveOriginal?: boolean;
}

export interface ComposePageStateUnit extends StateUnit {
  browse: ShellStateUnit;
  mode$: Observable<ComposeMode>;
  loading$: Observable<boolean>;
  cloneData$: Observable<CloneData | null>;
  entityTypes: ListState<string[]>;
  /**
   * Live upload-progress for the in-flight `save(...)` call. Emits the
   * full `UploadProgress` lifecycle (started → finished) while a save is
   * underway; resets to `null` between saves and after completion. UI
   * components can subscribe to render an upload-in-progress indicator.
   */
  uploadProgress$: Observable<UploadProgress | null>;
  save(params: SaveResourceParams): Promise<string>;
}

export function createComposePageStateUnit(
  session: XynologSession,
  browse: ShellStateUnit,
  params: ComposeParams,
  auth?: AccessToken,
): ComposePageStateUnit {
  const { client } = session;
  const disposer = createDisposer();
  // `browse` (ShellStateUnit) is a *passed-in* dependency owned by the caller
  // (`useShellStateUnit`), not this unit — do NOT add it to the disposer (it's the
  // shared, app-scoped shell). See https://github.com/xynolog/docs/blob/main/builder/STATE-UNITS.md (composition rule).

  const isCloneMode = params.mode === 'clone' && Boolean(params.token);
  const pageMode: ComposeMode = isCloneMode ? 'clone' : 'new';

  const mode$ = new BehaviorSubject<ComposeMode>(pageMode);
  const loading$ = new BehaviorSubject<boolean>(true);
  const cloneData$ = new BehaviorSubject<CloneData | null>(null);
  const uploadProgress$ = new BehaviorSubject<UploadProgress | null>(null);

  const entityTypes = trackList<string[]>(
    () => client.browse.entityTypes(),
    [],
  );
  disposer.add(entityTypes.dispose);

  // Initialize based on mode
  if (isCloneMode) {
    void (async () => {
      try {
        const tokenResult = await client.yield.fromToken(params.token!);
        if (tokenResult && auth) {
          const rId = tokenResult['@id'];
          const { data, contentType } =
            await client.browse.resourceRepresentation(
              rId,
              getPrimaryRepresentation(tokenResult)?.checksum,
            );
          const content = decodeWithCharset(data, contentType);
          const { entries } = await client.browse.files(
            folderOf(getStorageUri(tokenResult)) || undefined,
          );
          cloneData$.next({
            sourceResource: tokenResult,
            sourceContent: content,
            sourceFolderNames: entries.map((entry) => entry.name),
          });
        }
      } catch {
        // Error handling is the consumer's responsibility (toast)
      }
      loading$.next(false);
    })();
  } else {
    loading$.next(false);
  }

  const save = async (saveParams: SaveResourceParams): Promise<string> => {
    if (saveParams.mode === 'clone') {
      const { storageUri } = saveParams;
      // The Archivist refuses a taken place too, but only once the whole
      // upload has arrived, and it calls a folder a file.
      const held = await entryAt(client, storageUri.replace('file://', ''));
      if (held !== undefined) {
        throw new Error(
          `There is already a ${held.type === 'dir' ? 'folder' : 'file'} at file://${held.path}. Choose another save location.`,
        );
      }
      const response = await client.yield.createFromToken({
        token: params.token!,
        name: saveParams.name,
        content: saveParams.content!,
        storageUri,
        archiveOriginal: saveParams.archiveOriginal ?? true,
      });
      return response.resourceId;
    }

    const mimeType = saveParams.format ?? 'application/octet-stream';
    let fileToUpload: File;

    if (saveParams.file) {
      fileToUpload = saveParams.file;
    } else {
      const extension = extensionForMediaType(mimeType);
      if (extension === undefined) {
        throw new Error(`The registry has no media type ${mimeType}`);
      }
      const blob = new Blob([saveParams.content || ''], { type: mimeType });
      fileToUpload = new File([blob], saveParams.name + extension, {
        type: mimeType,
      });
    }

    const format =
      saveParams.charset && !saveParams.file
        ? `${mimeType}; charset=${saveParams.charset}`
        : mimeType;

    // Subscribe to the upload's full progress lifecycle so the UI can
    // render an upload-in-progress indicator. Resolve the save() promise
    // on the `finished` event and clear the progress signal on completion
    // (success or error).
    const newResourceId = await new Promise<ResourceId>((resolve, reject) => {
      client.yield
        .resource({
          name: saveParams.name,
          file: fileToUpload,
          format,
          entityTypes: saveParams.entityTypes || [],
          language: saveParams.language,
          storageUri: saveParams.storageUri,
        })
        .subscribe({
          next: (event) => {
            uploadProgress$.next(event);
            if (event.phase === 'finished') resolve(event.resourceId);
          },
          error: (err) => {
            uploadProgress$.next(null);
            reject(err);
          },
          complete: () => uploadProgress$.next(null),
        });
    });

    return newResourceId;
  };

  return {
    browse,
    mode$: mode$.asObservable(),
    loading$: loading$.asObservable(),
    cloneData$: cloneData$.asObservable(),
    entityTypes: entityTypes.state,
    uploadProgress$: uploadProgress$.asObservable(),
    save,
    dispose: () => {
      mode$.complete();
      loading$.complete();
      cloneData$.complete();
      uploadProgress$.complete();
      disposer.dispose();
    },
  };
}
