import { describe, it, expect, vi } from 'vitest';
import { asStates } from '../../../../__tests__/test-client';
import { sessionOf } from '../../../../__tests__/test-client';
import { BehaviorSubject, Observable, firstValueFrom } from 'rxjs';
import { filter } from 'rxjs/operators';
import type { XynologClient } from '@xynolog/sdk';
import { AccessToken } from '@xynolog/core';
import type { ShellStateUnit } from '../../../../state/shell-state-unit';
import {
  createComposePageStateUnit,
  type ComposePageStateUnit,
} from '../compose-page-state-unit';
import {
  assertStateUnitAxioms,
  disposeProbe,
} from '@xynolog/core/testing/axioms';

/** Build an `UploadObservable`-shaped mock that emits started → finished. */
function mockUpload(resourceId: string) {
  return vi.fn().mockReturnValue(
    new Observable((subscriber) => {
      subscriber.next({ phase: 'started', totalBytes: 100 });
      subscriber.next({ phase: 'finished', resourceId });
      subscriber.complete();
    }),
  );
}

function mockBrowse(): ShellStateUnit {
  return { dispose: vi.fn() } as unknown as ShellStateUnit;
}

function mockClient(
  overrides: {
    entityTypes$?: BehaviorSubject<string[] | undefined>;
    fromToken?: ReturnType<typeof vi.fn>;
    files?: ReturnType<typeof vi.fn>;
    createFromToken?: ReturnType<typeof vi.fn>;
    resource?: ReturnType<typeof vi.fn>;
    body?: ReturnType<typeof vi.fn>;
  } = {},
): XynologClient {
  const entityTypes$ =
    overrides.entityTypes$ ??
    new BehaviorSubject<string[] | undefined>(['Person']);
  return {
    browse: {
      entityTypes: () => asStates(entityTypes$.asObservable()),
      files:
        overrides.files ??
        vi.fn().mockResolvedValue({ path: '.', entries: [] }),
      resourceRepresentation: vi.fn().mockResolvedValue({
        data: new TextEncoder().encode('source content'),
        contentType: 'text/plain',
      }),
    },
    yield: {
      fromToken:
        overrides.fromToken ??
        vi.fn().mockResolvedValue({
          '@id': 'src-1',
          representations: [
            {
              mediaType: 'text/plain',
              checksum: 'a'.repeat(64),
              rel: 'display',
            },
          ],
        }),
      createFromToken:
        overrides.createFromToken ??
        vi.fn().mockResolvedValue({ resourceId: 'new-1' }),
      resource: overrides.resource ?? mockUpload('new-2'),
    },
    bind: {
      body: overrides.body ?? vi.fn().mockResolvedValue(undefined),
    },
  } as unknown as XynologClient;
}

describe('createComposePageStateUnit', () => {
  it('defaults to "new" mode', async () => {
    const stateUnit = createComposePageStateUnit(
      sessionOf(mockClient()),
      mockBrowse(),
      {},
    );

    const mode = await firstValueFrom(stateUnit.mode$);
    expect(mode).toBe('new');

    const loading = await firstValueFrom(
      stateUnit.loading$.pipe(filter((l) => !l)),
    );
    expect(loading).toBe(false);

    stateUnit.dispose();
  });

  it('exposes entity types', async () => {
    const stateUnit = createComposePageStateUnit(
      sessionOf(mockClient()),
      mockBrowse(),
      {},
    );

    const types = await firstValueFrom(stateUnit.entityTypes.value$);
    expect(types).toEqual(['Person']);

    stateUnit.dispose();
  });

  it('save in new mode calls yield.resource', async () => {
    const resource = mockUpload('new-3');
    const stateUnit = createComposePageStateUnit(
      sessionOf(mockClient({ resource })),
      mockBrowse(),
      {},
    );

    const id = await stateUnit.save({
      mode: 'new',
      name: 'Test',
      storageUri: '/docs/test.md',
      content: '# Hello',
      format: 'text/markdown',
      language: 'en',
    });

    expect(id).toBe('new-3');
    expect(resource).toHaveBeenCalledOnce();

    stateUnit.dispose();
  });

  it('names written content by its media type', async () => {
    const resource = mockUpload('new-2');
    const stateUnit = createComposePageStateUnit(
      sessionOf(mockClient({ resource })),
      mockBrowse(),
      {},
    );
    await stateUnit.save({
      mode: 'new',
      name: 'Notes',
      storageUri: 'file://notes.md',
      content: 'Hello',
      format: 'text/markdown',
      language: 'en',
    });
    expect(resource.mock.calls[0]![0].file.name).toBe('Notes.md');
    stateUnit.dispose();
  });

  it('uploads nothing of a media type the registry has no row for', async () => {
    const resource = mockUpload('new-2');
    const stateUnit = createComposePageStateUnit(
      sessionOf(mockClient({ resource })),
      mockBrowse(),
      {},
    );
    await expect(
      stateUnit.save({
        mode: 'new',
        name: 'Notes',
        storageUri: 'file://notes',
        content: 'Hello',
        format: 'application/x-proprietary',
        language: 'en',
      }),
    ).rejects.toThrow(
      'The registry has no media type application/x-proprietary',
    );
    expect(resource).not.toHaveBeenCalled();
    stateUnit.dispose();
  });

  it('a clone goes to the save location, as it is given', async () => {
    const createFromToken = vi
      .fn()
      .mockResolvedValue({ resourceId: 'cloned-1' });
    const stateUnit = createComposePageStateUnit(
      sessionOf(mockClient({ createFromToken })),
      mockBrowse(),
      {
        mode: 'clone',
        token: 'tok-abc',
      },
    );

    const id = await stateUnit.save({
      mode: 'clone',
      name: 'Cloned',
      storageUri: 'file://drafts/second.md',
      content: 'cloned content',
      language: 'en',
    });

    expect(id).toBe('cloned-1');
    expect(createFromToken).toHaveBeenCalledExactlyOnceWith({
      token: 'tok-abc',
      name: 'Cloned',
      content: 'cloned content',
      storageUri: 'file://drafts/second.md',
      archiveOriginal: true,
    });

    stateUnit.dispose();
  });

  it('a clone is not sent to a place that is taken, where it would be refused', async () => {
    const createFromToken = vi.fn();
    const stateUnit = createComposePageStateUnit(
      sessionOf(
        mockClient({
          createFromToken,
          files: vi.fn().mockResolvedValue({
            path: '.',
            entries: [{ type: 'file', name: 'taken.md', path: 'taken.md' }],
          }),
        }),
      ),
      mockBrowse(),
      { mode: 'clone', token: 'tok-abc' },
    );

    await expect(
      stateUnit.save({
        mode: 'clone',
        name: 'Taken',
        storageUri: 'file://taken.md',
        content: 'cloned content',
        language: 'en',
      }),
    ).rejects.toThrow('file://taken.md');
    expect(createFromToken).not.toHaveBeenCalled();

    stateUnit.dispose();
  });

  it('a clone comes with the names its source’s folder holds', async () => {
    const files = vi.fn().mockResolvedValue({
      path: 'notes',
      entries: [
        { type: 'file', name: 'plan.md', path: 'notes/plan.md' },
        { type: 'dir', name: 'q3', path: 'notes/q3' },
      ],
    });
    const stateUnit = createComposePageStateUnit(
      sessionOf(
        mockClient({
          files,
          fromToken: vi.fn().mockResolvedValue({
            '@id': 'src-1',
            name: 'Plan',
            representations: [
              {
                mediaType: 'text/markdown',
                checksum: 'a'.repeat(64),
                rel: 'display',
                storageUri: 'file://notes/plan.md',
              },
            ],
          }),
        }),
      ),
      mockBrowse(),
      { mode: 'clone', token: 'tok-abc' },
      AccessToken('access'),
    );

    const clone = await firstValueFrom(
      stateUnit.cloneData$.pipe(filter((data) => data !== null)),
    );
    expect(clone.sourceContent).toBe('source content');
    expect(clone.sourceFolderNames).toEqual(['plan.md', 'q3']);
    expect(files).toHaveBeenCalledWith('notes');

    stateUnit.dispose();
  });
});

describe('ComposePageStateUnit — StateUnit axioms', () => {
  it('satisfies the StateUnit axioms (incl. A7-passed: never disposes the injected browse)', async () => {
    await assertStateUnitAxioms<ComposePageStateUnit>({
      setup: () => {
        const browse = disposeProbe();
        return {
          unit: createComposePageStateUnit(
            sessionOf(mockClient()),
            browse as unknown as ShellStateUnit,
            {},
          ),
          passedIn: [browse],
        };
      },
      surfaces: (u) => [u.mode$, u.loading$, u.cloneData$, u.uploadProgress$],
    });
  });
});

describe('createComposePageStateUnit — entity types load failure', () => {
  // Lower severity than the two hangs: compose defaults to an empty picker,
  // which misrepresents a failed load as "this KB has no entity types".

  it('surfaces the failure rather than presenting an empty picker as fact', async () => {
    const entityTypes$ = new BehaviorSubject<string[] | undefined>(undefined);
    const stateUnit = createComposePageStateUnit(
      sessionOf(mockClient({ entityTypes$ })),
      mockBrowse(),
      {},
    );

    entityTypes$.next({ status: 'failed', error: new Error('boom') } as never);

    expect(await firstValueFrom(stateUnit.entityTypes.loading$)).toBe(false);
    expect(await firstValueFrom(stateUnit.entityTypes.error$)).not.toBeNull();
    expect(await firstValueFrom(stateUnit.entityTypes.value$)).toEqual([]);

    stateUnit.dispose();
  });
});
