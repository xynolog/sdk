// Generated from protocol/conformance/sdk/wire, protocol/conformance/sdk/live, protocol/conformance/worker/cases; do not edit.
// Regenerate: make generate (codegen/lib/case_data/typescript.ml)

export type Json =
  null | boolean | number | string | Json[] | { [key: string]: Json };

export type Case = {
  file: string;
  json: Json;
};

export const cases: Case[] = [
  {
    file: 'conformance/sdk/wire/attach-gate.json',
    json: {
      about:
        'a request is not sent before the stream that carries its reply is open: it waits for the stream, inside its own deadline',
      source:
        'contract/TRANSPORT-CONTRACT.md § Requests; contract/TRANSPORT-HTTP.md § Connection lifecycle; definitions/tables/client/timing.ml busRequestTimeoutMs',
      steps: [
        {
          let: {
            response: {
              resource: {
                '@context': 'https://schema.org/',
                '@id': 'r',
                name: 'r',
                representations: [],
              },
              lastSequence: 1,
            },
          },
        },
        {
          backend: 'listen',
          with: {
            channels: ['browse:resource-requested'],
          },
        },
        {
          backend: 'hold',
          with: {
            wire: 'POST /bus/subscribe',
          },
        },
        {
          driver: 'open',
          with: {
            channels: ['browse:resource-failed', 'browse:resource-result'],
            timing: {
              reconnectMs: 50,
              lazyRemoveMs: 50,
            },
          },
        },
        {
          wire: 'POST /bus/subscribe',
          at: 'arrival',
          body: {
            clientId: {
              $var: 'clientId',
            },
            global: ['browse:resource-failed', 'browse:resource-result'],
            scoped: [],
            pendingReplies: [],
          },
          as: 'stream',
        },
        {
          driver: 'request',
          with: {
            operation: 'browse:resource-requested',
            payload: {
              resourceId: {
                $var: 'r1',
              },
            },
            timeoutMs: 10000,
          },
          as: 'asked',
        },
        {
          quiet: 300,
        },
        {
          backend: 'release',
        },
        {
          state: 'open',
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'browse:resource-requested',
            payload: {
              resourceId: {
                $var: 'r1',
              },
            },
            correlationId: {
              $var: 'cid',
            },
            clientId: {
              $var: 'clientId',
            },
          },
          follows: 'stream',
        },
        {
          backend: 'emit',
          with: {
            channel: 'browse:resource-result',
            correlationId: {
              $var: 'cid',
            },
            payload: {
              response: {
                $var: 'response',
              },
            },
          },
        },
        {
          settles: 'asked',
          returns: {
            response: {
              $var: 'response',
            },
          },
        },
      ],
    },
  },
  {
    file: 'conformance/sdk/wire/chunked-stream.json',
    json: {
      about:
        'a stream arriving a byte at a time, its lines, its blank lines and its characters split across reads, delivers every frame whole',
      source:
        'contract/TRANSPORT-HTTP.md § Wire framing and client parser obligations',
      steps: [
        {
          let: {
            response: {
              resource: {
                '@context': 'https://schema.org/',
                '@id': 'r',
                name: 'naïve — 日本語 😀',
                representations: [],
              },
              lastSequence: 1,
            },
          },
        },
        {
          backend: 'rechunk',
          with: {
            bytes: 1,
          },
        },
        {
          backend: 'listen',
          with: {
            channels: ['browse:resource-requested'],
          },
        },
        {
          driver: 'open',
          with: {
            channels: [
              'beckon:focus',
              'browse:resource-failed',
              'browse:resource-result',
            ],
            timing: {
              reconnectMs: 50,
              lazyRemoveMs: 50,
            },
          },
        },
        {
          wire: 'POST /bus/subscribe',
          at: 'live',
          status: 200,
          body: {
            clientId: {
              $var: 'clientId',
            },
            global: [
              'beckon:focus',
              'browse:resource-failed',
              'browse:resource-result',
            ],
            scoped: [],
            pendingReplies: [],
          },
        },
        {
          state: 'open',
        },
        {
          driver: 'listen',
          with: {
            channel: 'beckon:focus',
          },
        },
        {
          backend: 'emit',
          with: {
            channel: 'beckon:focus',
            payload: {
              annotationId: 'a-1',
              resourceId: 'res-1',
            },
          },
        },
        {
          frame: 'beckon:focus',
          is: {
            payload: {
              annotationId: 'a-1',
              resourceId: 'res-1',
              _userId: {
                $var: 'participant',
              },
              _roles: {
                $var: 'participantRoles',
              },
            },
          },
        },
        {
          driver: 'request',
          with: {
            operation: 'browse:resource-requested',
            payload: {
              resourceId: {
                $var: 'r1',
              },
            },
            timeoutMs: 10000,
          },
          as: 'asked',
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'browse:resource-requested',
            payload: {
              resourceId: {
                $var: 'r1',
              },
            },
            correlationId: {
              $var: 'cid',
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          backend: 'emit',
          with: {
            channel: 'browse:resource-result',
            correlationId: {
              $var: 'cid',
            },
            payload: {
              response: {
                $var: 'response',
              },
            },
          },
        },
        {
          settles: 'asked',
          returns: {
            response: {
              $var: 'response',
            },
          },
        },
      ],
    },
  },
  {
    file: 'conformance/sdk/wire/content-read.json',
    json: {
      about:
        "a resource's bytes are read unchanged with their media type, whole or as a stream; its description is what the gateway answers; its annotations are what the gateway answers; its anchored text is what the gateway answers, the text or that there is none yet; a resource that is not there fails as not-found; and a read of anchored text the gateway refuses fails as a refused read of a description does",
      source:
        "contract/TRANSPORT-CONTRACT.md § Content and the gateway's own operations; definitions/gateway/paths/get_resource_representation.ml, definitions/gateway/paths/get_resource_json_ld.ml, definitions/gateway/paths/get_resource_annotations.ml, definitions/gateway/paths/get_resource_anchored_text.ml",
      steps: [
        {
          let: {
            graph: {
              resource: {
                '@context': 'https://schema.org/',
                '@id': 'described',
                name: 'Described',
                representations: [],
              },
              annotations: [],
            },
          },
        },
        {
          let: {
            annotations: {
              annotations: [
                {
                  '@context': 'http://www.w3.org/ns/anno.jsonld',
                  type: 'Annotation',
                  id: {
                    $var: 'a1',
                  },
                  motivation: 'highlighting',
                  target: {
                    source: {
                      $var: 'r1',
                    },
                  },
                  created: '2026-01-01T00:00:00.000Z',
                },
              ],
              total: 1,
            },
          },
        },
        {
          let: {
            anchored: {
              kind: 'extracted',
              method: 'ocr',
              pdfClass: 'C',
              ocrConfidence: {
                mean: 91.5,
                lowConfidenceWords: 1,
                totalWords: 6,
              },
              unreadPages: [2],
              text: 'Ada Lovelace wrote the first program.',
              items: [
                {
                  start: 0,
                  end: 19,
                  page: 1,
                  x: 72,
                  y: 700,
                  width: 190,
                  height: 12,
                },
                {
                  start: 19,
                  end: 37,
                  page: 1,
                  x: 72,
                  y: 680,
                  width: 180,
                  height: 12,
                },
              ],
            },
          },
        },
        {
          backend: 'content',
          with: {
            resource: {
              $var: 'r1',
            },
            mediaType: 'image/png',
            bytes:
              'AAECAwQFBgcICQoLDA0ODxAREhMUFRYXGBkaGxwdHh8gISIjJCUmJygpKissLS4vMDEyMzQ1Njc4OTo7PD0+P0BBQkNERUZHSElKS0xNTk9QUVJTVFVWV1hZWltcXV5fYGFiY2RlZmdoaWprbG1ub3BxcnN0dXZ3eHl6e3x9fn+AgYKDhIWGh4iJiouMjY6PkJGSk5SVlpeYmZqbnJ2en6ChoqOkpaanqKmqq6ytrq+wsbKztLW2t7i5uru8vb6/wMHCw8TFxsfIycrLzM3Oz9DR0tPU1dbX2Nna29zd3t/g4eLj5OXm5+jp6uvs7e7v8PHy8/T19vf4+fr7/P3+/w==',
          },
        },
        {
          backend: 'description',
          with: {
            resource: {
              $var: 'r1',
            },
            graph: {
              $var: 'graph',
            },
          },
        },
        {
          backend: 'annotations',
          with: {
            resource: {
              $var: 'r1',
            },
            annotations: {
              $var: 'annotations',
            },
          },
        },
        {
          backend: 'anchored-text',
          with: {
            resource: {
              $var: 'r1',
            },
            answer: {
              $var: 'anchored',
            },
          },
        },
        {
          backend: 'anchored-text',
          with: {
            resource: {
              $var: 'r3',
            },
            answer: {
              kind: 'not-yet',
            },
          },
        },
        {
          driver: 'open',
          with: {
            channels: ['beckon:focus'],
            timing: {
              reconnectMs: 50,
              lazyRemoveMs: 50,
            },
          },
        },
        {
          wire: 'POST /bus/subscribe',
          status: 200,
          body: {
            clientId: {
              $var: 'clientId',
            },
            global: ['beckon:focus'],
            scoped: [],
            pendingReplies: [],
          },
        },
        {
          state: 'open',
        },
        {
          driver: 'get',
          with: {
            resource: {
              $var: 'r1',
            },
          },
          returns: {
            contentType: 'image/png',
            bytes:
              'AAECAwQFBgcICQoLDA0ODxAREhMUFRYXGBkaGxwdHh8gISIjJCUmJygpKissLS4vMDEyMzQ1Njc4OTo7PD0+P0BBQkNERUZHSElKS0xNTk9QUVJTVFVWV1hZWltcXV5fYGFiY2RlZmdoaWprbG1ub3BxcnN0dXZ3eHl6e3x9fn+AgYKDhIWGh4iJiouMjY6PkJGSk5SVlpeYmZqbnJ2en6ChoqOkpaanqKmqq6ytrq+wsbKztLW2t7i5uru8vb6/wMHCw8TFxsfIycrLzM3Oz9DR0tPU1dbX2Nna29zd3t/g4eLj5OXm5+jp6uvs7e7v8PHy8/T19vf4+fr7/P3+/w==',
          },
        },
        {
          wire: 'GET /resources/{id}',
          status: 200,
          params: {
            id: {
              $var: 'r1',
            },
          },
          token: {
            $var: 'token',
          },
        },
        {
          driver: 'get-stream',
          with: {
            resource: {
              $var: 'r1',
            },
          },
          returns: {
            contentType: 'image/png',
            bytes:
              'AAECAwQFBgcICQoLDA0ODxAREhMUFRYXGBkaGxwdHh8gISIjJCUmJygpKissLS4vMDEyMzQ1Njc4OTo7PD0+P0BBQkNERUZHSElKS0xNTk9QUVJTVFVWV1hZWltcXV5fYGFiY2RlZmdoaWprbG1ub3BxcnN0dXZ3eHl6e3x9fn+AgYKDhIWGh4iJiouMjY6PkJGSk5SVlpeYmZqbnJ2en6ChoqOkpaanqKmqq6ytrq+wsbKztLW2t7i5uru8vb6/wMHCw8TFxsfIycrLzM3Oz9DR0tPU1dbX2Nna29zd3t/g4eLj5OXm5+jp6uvs7e7v8PHy8/T19vf4+fr7/P3+/w==',
          },
        },
        {
          wire: 'GET /resources/{id}',
          status: 200,
          params: {
            id: {
              $var: 'r1',
            },
          },
        },
        {
          driver: 'graph',
          with: {
            resource: {
              $var: 'r1',
            },
          },
          returns: {
            $var: 'graph',
          },
        },
        {
          wire: 'GET /resources/{id}/jsonld',
          status: 200,
          params: {
            id: {
              $var: 'r1',
            },
          },
          token: {
            $var: 'token',
          },
          answer: {
            $var: 'graph',
          },
        },
        {
          driver: 'annotations',
          with: {
            resource: {
              $var: 'r1',
            },
          },
          returns: {
            $var: 'annotations',
          },
        },
        {
          wire: 'GET /resources/{id}/annotations',
          status: 200,
          params: {
            id: {
              $var: 'r1',
            },
          },
          token: {
            $var: 'token',
          },
          answer: {
            $var: 'annotations',
          },
        },
        {
          driver: 'anchored-text',
          with: {
            resource: {
              $var: 'r1',
            },
          },
          returns: {
            $var: 'anchored',
          },
        },
        {
          wire: 'GET /resources/{id}/anchored-text',
          status: 200,
          params: {
            id: {
              $var: 'r1',
            },
          },
          token: {
            $var: 'token',
          },
          answer: {
            $var: 'anchored',
          },
        },
        {
          driver: 'anchored-text',
          with: {
            resource: {
              $var: 'r3',
            },
          },
          returns: {
            kind: 'not-yet',
          },
        },
        {
          wire: 'GET /resources/{id}/anchored-text',
          status: 200,
          params: {
            id: {
              $var: 'r3',
            },
          },
          answer: {
            kind: 'not-yet',
          },
        },
        {
          driver: 'get',
          with: {
            resource: {
              $var: 'r2',
            },
          },
          fails: {
            code: 'not-found',
            status: 404,
          },
        },
        {
          wire: 'GET /resources/{id}',
          status: 404,
          params: {
            id: {
              $var: 'r2',
            },
          },
        },
        {
          error: {
            code: 'not-found',
            status: 404,
          },
        },
        {
          driver: 'graph',
          with: {
            resource: {
              $var: 'r2',
            },
          },
          fails: {
            code: 'not-found',
            status: 404,
          },
        },
        {
          wire: 'GET /resources/{id}/jsonld',
          status: 404,
          params: {
            id: {
              $var: 'r2',
            },
          },
        },
        {
          error: {
            code: 'not-found',
            status: 404,
          },
        },
        {
          driver: 'annotations',
          with: {
            resource: {
              $var: 'r2',
            },
          },
          fails: {
            code: 'not-found',
            status: 404,
          },
        },
        {
          wire: 'GET /resources/{id}/annotations',
          status: 404,
          params: {
            id: {
              $var: 'r2',
            },
          },
        },
        {
          error: {
            code: 'not-found',
            status: 404,
          },
        },
        {
          backend: 'refuse',
          with: {
            wire: 'GET /resources/{id}/anchored-text',
            status: 404,
            body: {
              error: 'Resource not found',
            },
            times: 1,
          },
        },
        {
          driver: 'anchored-text',
          with: {
            resource: {
              $var: 'r2',
            },
          },
          fails: {
            code: 'not-found',
            status: 404,
          },
        },
        {
          wire: 'GET /resources/{id}/anchored-text',
          status: 404,
          params: {
            id: {
              $var: 'r2',
            },
          },
        },
        {
          error: {
            code: 'not-found',
            status: 404,
          },
        },
      ],
    },
  },
  {
    file: 'conformance/sdk/wire/content-upload.json',
    json: {
      about:
        'an upload carries its bytes unchanged with each field under its own name, and resolves with the id the gateway answers',
      source:
        "contract/TRANSPORT-CONTRACT.md § Content and the gateway's own operations; definitions/gateway/paths/upload_resource.ml",
      steps: [
        {
          driver: 'open',
          with: {
            channels: ['beckon:focus'],
            timing: {
              reconnectMs: 50,
              lazyRemoveMs: 50,
            },
          },
        },
        {
          wire: 'POST /bus/subscribe',
          status: 200,
          body: {
            clientId: {
              $var: 'clientId',
            },
            global: ['beckon:focus'],
            scoped: [],
            pendingReplies: [],
          },
        },
        {
          state: 'open',
        },
        {
          driver: 'put',
          with: {
            name: 'Every byte',
            format: 'image/png',
            storageUri: 'file://uploads/every-byte.png',
            bytes:
              'AAECAwQFBgcICQoLDA0ODxAREhMUFRYXGBkaGxwdHh8gISIjJCUmJygpKissLS4vMDEyMzQ1Njc4OTo7PD0+P0BBQkNERUZHSElKS0xNTk9QUVJTVFVWV1hZWltcXV5fYGFiY2RlZmdoaWprbG1ub3BxcnN0dXZ3eHl6e3x9fn+AgYKDhIWGh4iJiouMjY6PkJGSk5SVlpeYmZqbnJ2en6ChoqOkpaanqKmqq6ytrq+wsbKztLW2t7i5uru8vb6/wMHCw8TFxsfIycrLzM3Oz9DR0tPU1dbX2Nna29zd3t/g4eLj5OXm5+jp6uvs7e7v8PHy8/T19vf4+fr7/P3+/w==',
            language: 'en',
            entityTypes: ['Person', 'Place'],
            sourceResourceId: 'res-source',
            sourceAnnotationId: 'ann-source',
            generationPrompt: 'a prompt',
            jobId: 'job-1',
            isDraft: true,
          },
          returns: {
            resourceId: {
              $var: 'uploaded',
            },
          },
        },
        {
          wire: 'POST /resources',
          status: 202,
          token: {
            $var: 'token',
          },
          answer: {
            resourceId: {
              $var: 'uploaded',
            },
          },
        },
        {
          backend: 'uploaded',
          with: {
            resource: {
              $var: 'uploaded',
            },
            bytes:
              'AAECAwQFBgcICQoLDA0ODxAREhMUFRYXGBkaGxwdHh8gISIjJCUmJygpKissLS4vMDEyMzQ1Njc4OTo7PD0+P0BBQkNERUZHSElKS0xNTk9QUVJTVFVWV1hZWltcXV5fYGFiY2RlZmdoaWprbG1ub3BxcnN0dXZ3eHl6e3x9fn+AgYKDhIWGh4iJiouMjY6PkJGSk5SVlpeYmZqbnJ2en6ChoqOkpaanqKmqq6ytrq+wsbKztLW2t7i5uru8vb6/wMHCw8TFxsfIycrLzM3Oz9DR0tPU1dbX2Nna29zd3t/g4eLj5OXm5+jp6uvs7e7v8PHy8/T19vf4+fr7/P3+/w==',
            fields: {
              name: 'Every byte',
              format: 'image/png',
              storageUri: 'file://uploads/every-byte.png',
              language: 'en',
              entityTypes: '["Person","Place"]',
              sourceResourceId: 'res-source',
              sourceAnnotationId: 'ann-source',
              generationPrompt: 'a prompt',
              jobId: 'job-1',
              isDraft: 'true',
            },
          },
        },
        {
          driver: 'get',
          with: {
            resource: {
              $var: 'uploaded',
            },
          },
          returns: {
            contentType: 'image/png',
            bytes:
              'AAECAwQFBgcICQoLDA0ODxAREhMUFRYXGBkaGxwdHh8gISIjJCUmJygpKissLS4vMDEyMzQ1Njc4OTo7PD0+P0BBQkNERUZHSElKS0xNTk9QUVJTVFVWV1hZWltcXV5fYGFiY2RlZmdoaWprbG1ub3BxcnN0dXZ3eHl6e3x9fn+AgYKDhIWGh4iJiouMjY6PkJGSk5SVlpeYmZqbnJ2en6ChoqOkpaanqKmqq6ytrq+wsbKztLW2t7i5uru8vb6/wMHCw8TFxsfIycrLzM3Oz9DR0tPU1dbX2Nna29zd3t/g4eLj5OXm5+jp6uvs7e7v8PHy8/T19vf4+fr7/P3+/w==',
          },
        },
        {
          wire: 'GET /resources/{id}',
          status: 200,
          params: {
            id: {
              $var: 'uploaded',
            },
          },
        },
      ],
    },
  },
  {
    file: 'conformance/sdk/wire/dedup-window.json',
    json: {
      about:
        'a client remembers the ids of the last seenEventIdsCount events it delivered: a new stream that replays that many events the old one already carried delivers none of them a second time',
      source:
        'contract/TRANSPORT-CONTRACT.md § The three classes; contract/TRANSPORT-HTTP.md § Delivering a frame once; definitions/tables/client/timing.ml seenEventIdsCount',
      steps: [
        {
          let: {
            recordedAnnotation: {
              '@context': 'http://www.w3.org/ns/anno.jsonld',
              type: 'Annotation',
              id: {
                $var: 'a1',
              },
              motivation: 'highlighting',
              target: {
                source: {
                  $var: 'r1',
                },
              },
              created: '2026-01-01T00:00:00.000Z',
            },
          },
        },
        {
          driver: 'open',
          with: {
            channels: ['beckon:sparkle'],
            timing: {
              reconnectMs: 50,
              lazyRemoveMs: 50,
              lingerMs: 50,
            },
          },
        },
        {
          wire: 'POST /bus/subscribe',
          status: 200,
          body: {
            clientId: {
              $var: 'clientId',
            },
            global: ['beckon:sparkle'],
            scoped: [],
            pendingReplies: [],
          },
        },
        {
          state: 'open',
        },
        {
          driver: 'listen',
          with: {
            channel: 'mark:added',
          },
        },
        {
          driver: 'subscribe-resource',
          with: {
            resource: {
              $var: 'r1',
            },
          },
        },
        {
          wire: 'POST /bus/subscribe',
          at: 'live',
          status: 200,
          body: {
            clientId: {
              $var: 'clientId',
            },
            global: ['beckon:sparkle'],
            scoped: [
              {
                scope: {
                  $var: 'r1',
                },
                channels: {
                  $var: 'resourceScopedChannels',
                },
              },
            ],
            pendingReplies: [],
          },
        },
        {
          backend: 'record',
          with: {
            resource: {
              $var: 'r1',
            },
            channel: 'mark:added',
            sequence: 1,
            live: true,
            payload: {
              annotation: {
                $var: 'recordedAnnotation',
              },
            },
          },
        },
        {
          frame: 'mark:added',
          is: {
            payload: {
              $var: '_',
            },
            scope: {
              $var: 'r1',
            },
          },
        },
        {
          backend: 'hold',
          with: {
            wire: 'POST /bus/subscribe',
          },
        },
        {
          driver: 'subscribe-resource',
          with: {
            resource: {
              $var: 'r2',
            },
          },
        },
        {
          wire: 'POST /bus/subscribe',
          at: 'arrival',
          body: {
            clientId: {
              $var: 'clientId',
            },
            global: ['beckon:sparkle'],
            scoped: [
              {
                scope: {
                  $var: 'r1',
                },
                channels: {
                  $var: 'resourceScopedChannels',
                },
                lastEventId: {
                  $join: [
                    'p-',
                    {
                      $var: 'r1',
                    },
                    '-1',
                  ],
                },
              },
              {
                scope: {
                  $var: 'r2',
                },
                channels: {
                  $var: 'resourceScopedChannels',
                },
              },
            ],
            pendingReplies: [],
          },
        },
        {
          backend: 'record',
          with: {
            resource: {
              $var: 'r1',
            },
            channel: 'mark:added',
            sequence: 2,
            live: true,
            count: 512,
            payload: {
              annotation: {
                $var: 'recordedAnnotation',
              },
            },
          },
        },
        {
          frames: 'mark:added',
          count: 512,
        },
        {
          backend: 'release',
        },
        {
          scopes: [
            {
              $var: 'r1',
            },
            {
              $var: 'r2',
            },
          ],
        },
        {
          backend: 'record',
          with: {
            resource: {
              $var: 'r1',
            },
            channel: 'mark:added',
            sequence: 514,
            live: true,
            payload: {
              annotation: {
                $var: 'recordedAnnotation',
              },
            },
          },
        },
        {
          frame: 'mark:added',
          is: {
            payload: {
              $var: '_',
            },
            scope: {
              $var: 'r1',
            },
          },
        },
        {
          stays: 'open',
        },
      ],
    },
  },
  {
    file: 'conformance/sdk/wire/emit-answer-lost.json',
    json: {
      about:
        "a request's emit the gateway accepted, whose answer never reached the client, is sent again inside emitRetry with the key and the envelope it was first sent with; the gateway answers the repeat as it answered the first, and the request resolves with the response of its reply",
      source:
        'contract/TRANSPORT-HTTP.md § Emitting; definitions/gateway/paths/emit_on_bus.ml; definitions/tables/client/timing.ml emitRetry',
      steps: [
        {
          let: {
            response: {
              resource: {
                '@context': 'https://schema.org/',
                '@id': 'r',
                name: 'r',
                representations: [],
              },
              lastSequence: 1,
            },
          },
        },
        {
          backend: 'listen',
          with: {
            channels: ['browse:resource-requested'],
          },
        },
        {
          driver: 'open',
          with: {
            channels: ['browse:resource-failed', 'browse:resource-result'],
            timing: {
              reconnectMs: 50,
              lazyRemoveMs: 50,
              emitRetry: {
                attempts: 2,
                initialDelayMs: 10,
                maxDelayMs: 10,
              },
            },
          },
        },
        {
          wire: 'POST /bus/subscribe',
          status: 200,
          body: {
            clientId: {
              $var: 'clientId',
            },
            global: ['browse:resource-failed', 'browse:resource-result'],
            scoped: [],
            pendingReplies: [],
          },
        },
        {
          state: 'open',
        },
        {
          backend: 'answer-lost',
          with: {
            wire: 'POST /bus/emit',
            times: 1,
          },
        },
        {
          driver: 'request',
          with: {
            operation: 'browse:resource-requested',
            payload: {
              resourceId: {
                $var: 'r1',
              },
            },
            timeoutMs: 10000,
          },
          as: 'asked',
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'browse:resource-requested',
            payload: {
              resourceId: {
                $var: 'r1',
              },
            },
            correlationId: {
              $var: 'cid',
            },
            clientId: {
              $var: 'clientId',
            },
          },
          headers: {
            'Idempotency-Key': {
              $fresh: 'key',
            },
          },
          answer: {
            $var: 'accepted',
          },
          as: 'lost',
        },
        {
          closed: 'lost',
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'browse:resource-requested',
            payload: {
              resourceId: {
                $var: 'r1',
              },
            },
            correlationId: {
              $var: 'cid',
            },
            clientId: {
              $var: 'clientId',
            },
          },
          headers: {
            'Idempotency-Key': {
              $var: 'key',
            },
          },
          answer: {
            $var: 'accepted',
          },
        },
        {
          backend: 'emit',
          with: {
            channel: 'browse:resource-result',
            correlationId: {
              $var: 'cid',
            },
            payload: {
              response: {
                $var: 'response',
              },
            },
          },
        },
        {
          settles: 'asked',
          returns: {
            response: {
              $var: 'response',
            },
          },
        },
        {
          quiet: 300,
        },
      ],
    },
  },
  {
    file: 'conformance/sdk/wire/emit-budget-renewed.json',
    json: {
      about:
        'an emit sent again with a renewed credential has an emitRetry budget of its own: the attempts made before the renewal are not counted against it, so an emit refused 503 on every attempt but the one refused 401 is sent as many times as two budgets allow, and fails as unavailable once the second is spent',
      source:
        'contract/TRANSPORT-HTTP.md § Emitting; contract/TRANSPORT-CONTRACT.md § Emits; definitions/tables/client/timing.ml emitRetry',
      steps: [
        {
          driver: 'open',
          with: {
            channels: ['beckon:focus'],
            timing: {
              reconnectMs: 50,
              lazyRemoveMs: 50,
              emitRetry: {
                attempts: 4,
                initialDelayMs: 10,
                maxDelayMs: 10,
              },
            },
            renewals: [
              {
                $var: 'token2',
              },
              'never-asked',
            ],
          },
        },
        {
          wire: 'POST /bus/subscribe',
          status: 200,
          body: {
            clientId: {
              $var: 'clientId',
            },
            global: ['beckon:focus'],
            scoped: [],
            pendingReplies: [],
          },
          token: {
            $var: 'token',
          },
        },
        {
          state: 'open',
        },
        {
          backend: 'refuse',
          with: {
            wire: 'POST /bus/emit',
            status: 503,
            body: {
              error: "The signal plane's broker is not connected",
            },
            times: 3,
          },
        },
        {
          backend: 'refuse',
          with: {
            wire: 'POST /bus/emit',
            status: 401,
            headers: {
              'WWW-Authenticate':
                'Bearer error="invalid_token", resource_metadata="http://gateway.test/.well-known/oauth-protected-resource"',
            },
            body: {
              error: 'Invalid token',
            },
            times: 1,
          },
        },
        {
          backend: 'refuse',
          with: {
            wire: 'POST /bus/emit',
            status: 503,
            body: {
              error: "The signal plane's broker is not connected",
            },
            times: 4,
          },
        },
        {
          driver: 'emit',
          with: {
            channel: 'beckon:focus',
            payload: {
              resourceId: 'res-1',
            },
          },
          as: 'emitted',
        },
        {
          wire: 'POST /bus/emit',
          status: 503,
          body: {
            channel: 'beckon:focus',
            payload: {
              resourceId: 'res-1',
            },
            clientId: {
              $var: 'clientId',
            },
          },
          token: {
            $var: 'token',
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 503,
          body: {
            channel: 'beckon:focus',
            payload: {
              resourceId: 'res-1',
            },
            clientId: {
              $var: 'clientId',
            },
          },
          token: {
            $var: 'token',
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 503,
          body: {
            channel: 'beckon:focus',
            payload: {
              resourceId: 'res-1',
            },
            clientId: {
              $var: 'clientId',
            },
          },
          token: {
            $var: 'token',
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 401,
          body: {
            channel: 'beckon:focus',
            payload: {
              resourceId: 'res-1',
            },
            clientId: {
              $var: 'clientId',
            },
          },
          token: {
            $var: 'token',
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 503,
          body: {
            channel: 'beckon:focus',
            payload: {
              resourceId: 'res-1',
            },
            clientId: {
              $var: 'clientId',
            },
          },
          token: {
            $var: 'token2',
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 503,
          body: {
            channel: 'beckon:focus',
            payload: {
              resourceId: 'res-1',
            },
            clientId: {
              $var: 'clientId',
            },
          },
          token: {
            $var: 'token2',
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 503,
          body: {
            channel: 'beckon:focus',
            payload: {
              resourceId: 'res-1',
            },
            clientId: {
              $var: 'clientId',
            },
          },
          token: {
            $var: 'token2',
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 503,
          body: {
            channel: 'beckon:focus',
            payload: {
              resourceId: 'res-1',
            },
            clientId: {
              $var: 'clientId',
            },
          },
          token: {
            $var: 'token2',
          },
        },
        {
          settles: 'emitted',
          fails: {
            code: 'unavailable',
            status: 503,
          },
        },
        {
          error: {
            code: 'unavailable',
            status: 503,
          },
        },
        {
          quiet: 300,
        },
      ],
    },
  },
  {
    file: 'conformance/sdk/wire/emit-budget-spent.json',
    json: {
      about:
        "an emit refused by a limit on every attempt its budget allows fails as rate-limited, each attempt having waited the last refusal's Retry-After",
      source:
        'contract/TRANSPORT-CONTRACT.md § Emits; contract/TRANSPORT-HTTP.md § Emitting; definitions/tables/client/timing.ml emitRetry',
      planes: ['in-process'],
      steps: [
        {
          driver: 'open',
          with: {
            channels: ['beckon:focus'],
            timing: {
              reconnectMs: 50,
              lazyRemoveMs: 50,
            },
          },
        },
        {
          wire: 'POST /bus/subscribe',
          status: 200,
          body: {
            clientId: {
              $var: 'clientId',
            },
            global: ['beckon:focus'],
            scoped: [],
            pendingReplies: [],
          },
        },
        {
          state: 'open',
        },
        {
          backend: 'refuse',
          with: {
            wire: 'POST /bus/emit',
            status: 429,
            retryAfter: 1,
            body: {
              error: "The principal's emits have used its bucket",
              code: 'emit-rate',
            },
            times: 4,
          },
        },
        {
          driver: 'emit',
          with: {
            channel: 'beckon:focus',
            payload: {
              annotationId: 'a-1',
              resourceId: 'res-1',
            },
          },
          as: 'emitted',
        },
        {
          wire: 'POST /bus/emit',
          status: 429,
          body: {
            channel: 'beckon:focus',
            payload: {
              annotationId: 'a-1',
              resourceId: 'res-1',
            },
            clientId: {
              $var: 'clientId',
            },
          },
          as: 'first',
        },
        {
          wire: 'POST /bus/emit',
          status: 429,
          body: {
            channel: 'beckon:focus',
            payload: {
              annotationId: 'a-1',
              resourceId: 'res-1',
            },
            clientId: {
              $var: 'clientId',
            },
          },
          as: 'second',
          waited: 'first',
        },
        {
          wire: 'POST /bus/emit',
          status: 429,
          body: {
            channel: 'beckon:focus',
            payload: {
              annotationId: 'a-1',
              resourceId: 'res-1',
            },
            clientId: {
              $var: 'clientId',
            },
          },
          as: 'third',
          waited: 'second',
        },
        {
          wire: 'POST /bus/emit',
          status: 429,
          body: {
            channel: 'beckon:focus',
            payload: {
              annotationId: 'a-1',
              resourceId: 'res-1',
            },
            clientId: {
              $var: 'clientId',
            },
          },
          waited: 'third',
        },
        {
          settles: 'emitted',
          fails: {
            code: 'rate-limited',
            status: 429,
          },
        },
        {
          error: {
            code: 'rate-limited',
            status: 429,
          },
        },
      ],
    },
  },
  {
    file: 'conformance/sdk/wire/emit-counted.json',
    json: {
      about:
        "an emit carries its channel, payload and scope beside the client's id, and resolves with the count of subscribers the gateway reports",
      source:
        'contract/TRANSPORT-CONTRACT.md § Emits; contract/TRANSPORT-HTTP.md § Emitting; BusEmitRequest, BusEmitAccepted',
      planes: ['in-process'],
      steps: [
        {
          backend: 'listen',
          with: {
            channels: ['beckon:focus'],
            scope: {
              $var: 'r1',
            },
          },
        },
        {
          driver: 'open',
          with: {
            channels: ['beckon:sparkle'],
            timing: {
              reconnectMs: 50,
              lazyRemoveMs: 50,
            },
          },
        },
        {
          wire: 'POST /bus/subscribe',
          status: 200,
          body: {
            clientId: {
              $var: 'clientId',
            },
            global: ['beckon:sparkle'],
            scoped: [],
            pendingReplies: [],
          },
        },
        {
          state: 'open',
        },
        {
          driver: 'emit',
          with: {
            channel: 'beckon:focus',
            payload: {
              annotationId: 'a-1',
              resourceId: {
                $var: 'r1',
              },
            },
            scope: {
              $var: 'r1',
            },
          },
          returns: {
            subscribers: 1,
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'beckon:focus',
            payload: {
              annotationId: 'a-1',
              resourceId: {
                $var: 'r1',
              },
            },
            scope: {
              $var: 'r1',
            },
            clientId: {
              $var: 'clientId',
            },
          },
          token: {
            $var: 'token',
          },
          answer: {
            subscribers: 1,
          },
        },
        {
          driver: 'emit',
          with: {
            channel: 'beckon:focus',
            payload: {
              annotationId: 'a-2',
              resourceId: {
                $var: 'r2',
              },
            },
            scope: {
              $var: 'r2',
            },
          },
          returns: {
            subscribers: 0,
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'beckon:focus',
            payload: {
              annotationId: 'a-2',
              resourceId: {
                $var: 'r2',
              },
            },
            scope: {
              $var: 'r2',
            },
            clientId: {
              $var: 'clientId',
            },
          },
          answer: {
            subscribers: 0,
          },
        },
      ],
    },
  },
  {
    file: 'conformance/sdk/wire/emit-credential-limit-renewed.json',
    json: {
      about:
        'an emit refused 429 refusal-rate is a refused credential, not a limit: it is sent again at once with the renewed token, not after Retry-After with the refused one, and settles with nothing reported',
      source:
        'contract/TRANSPORT-CONTRACT.md § A refused credential; definitions/schemas/components/schemas/limit_refusal.ml',
      steps: [
        {
          driver: 'open',
          with: {
            channels: ['beckon:focus'],
            timing: {
              reconnectMs: 50,
              lazyRemoveMs: 50,
            },
            renewals: [
              {
                $var: 'token2',
              },
              'never-asked',
            ],
          },
        },
        {
          wire: 'POST /bus/subscribe',
          status: 200,
          body: {
            clientId: {
              $var: 'clientId',
            },
            global: ['beckon:focus'],
            scoped: [],
            pendingReplies: [],
          },
          token: {
            $var: 'token',
          },
        },
        {
          state: 'open',
        },
        {
          backend: 'refuse',
          with: {
            wire: 'POST /bus/emit',
            status: 429,
            retryAfter: 1,
            body: {
              error:
                'The requests this holder has had refused have used their allowance',
              code: 'refusal-rate',
            },
            times: 1,
          },
        },
        {
          driver: 'emit',
          with: {
            channel: 'beckon:focus',
            payload: {
              resourceId: 'res-1',
            },
          },
          as: 'emitted',
        },
        {
          wire: 'POST /bus/emit',
          status: 429,
          body: {
            channel: 'beckon:focus',
            payload: {
              resourceId: 'res-1',
            },
            clientId: {
              $var: 'clientId',
            },
          },
          token: {
            $var: 'token',
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'beckon:focus',
            payload: {
              resourceId: 'res-1',
            },
            clientId: {
              $var: 'clientId',
            },
          },
          token: {
            $var: 'token2',
          },
        },
        {
          settles: 'emitted',
        },
        {
          quiet: 300,
        },
      ],
    },
  },
  {
    file: 'conformance/sdk/wire/emit-credential-refused-twice.json',
    json: {
      about:
        'an emit whose renewed token is refused too fails as unauthorized with the status it was answered, never as rate-limited, is reported on the error stream, and is not sent a third time',
      source:
        'contract/TRANSPORT-CONTRACT.md § A refused credential; definitions/schemas/components/schemas/limit_refusal.ml',
      steps: [
        {
          driver: 'open',
          with: {
            channels: ['beckon:focus'],
            timing: {
              reconnectMs: 50,
              lazyRemoveMs: 50,
            },
            renewals: [
              {
                $var: 'token2',
              },
              'never-asked',
            ],
          },
        },
        {
          wire: 'POST /bus/subscribe',
          status: 200,
          body: {
            clientId: {
              $var: 'clientId',
            },
            global: ['beckon:focus'],
            scoped: [],
            pendingReplies: [],
          },
          token: {
            $var: 'token',
          },
        },
        {
          state: 'open',
        },
        {
          backend: 'refuse',
          with: {
            wire: 'POST /bus/emit',
            status: 429,
            retryAfter: 1,
            body: {
              error:
                'The requests this holder has had refused have used their allowance',
              code: 'refusal-rate',
            },
            times: 2,
          },
        },
        {
          driver: 'emit',
          with: {
            channel: 'beckon:focus',
            payload: {
              resourceId: 'res-1',
            },
          },
          fails: {
            code: 'unauthorized',
            status: 429,
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 429,
          body: {
            channel: 'beckon:focus',
            payload: {
              resourceId: 'res-1',
            },
            clientId: {
              $var: 'clientId',
            },
          },
          token: {
            $var: 'token',
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 429,
          body: {
            channel: 'beckon:focus',
            payload: {
              resourceId: 'res-1',
            },
            clientId: {
              $var: 'clientId',
            },
          },
          token: {
            $var: 'token2',
          },
        },
        {
          error: {
            code: 'unauthorized',
            status: 429,
          },
        },
        {
          quiet: 300,
        },
      ],
    },
  },
  {
    file: 'conformance/sdk/wire/emit-credential-renewed.json',
    json: {
      about:
        "an emit refused 401 asks the client's refresher once, is sent again at once with the token it gives and the key it was first sent with, and settles as if it had never been refused: nothing is reported",
      source:
        'contract/TRANSPORT-CONTRACT.md § A refused credential; definitions/schemas/components/schemas/limit_refusal.ml',
      steps: [
        {
          driver: 'open',
          with: {
            channels: ['beckon:focus'],
            timing: {
              reconnectMs: 50,
              lazyRemoveMs: 50,
            },
            renewals: [
              {
                $var: 'token2',
              },
              'never-asked',
            ],
          },
        },
        {
          wire: 'POST /bus/subscribe',
          status: 200,
          body: {
            clientId: {
              $var: 'clientId',
            },
            global: ['beckon:focus'],
            scoped: [],
            pendingReplies: [],
          },
          token: {
            $var: 'token',
          },
        },
        {
          state: 'open',
        },
        {
          backend: 'refuse',
          with: {
            wire: 'POST /bus/emit',
            status: 401,
            headers: {
              'WWW-Authenticate':
                'Bearer error="invalid_token", resource_metadata="http://gateway.test/.well-known/oauth-protected-resource"',
            },
            body: {
              error: 'Invalid token',
            },
            times: 1,
          },
        },
        {
          driver: 'emit',
          with: {
            channel: 'beckon:focus',
            payload: {
              resourceId: 'res-1',
            },
          },
          as: 'emitted',
        },
        {
          wire: 'POST /bus/emit',
          status: 401,
          body: {
            channel: 'beckon:focus',
            payload: {
              resourceId: 'res-1',
            },
            clientId: {
              $var: 'clientId',
            },
          },
          token: {
            $var: 'token',
          },
          headers: {
            'Idempotency-Key': {
              $fresh: 'key',
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'beckon:focus',
            payload: {
              resourceId: 'res-1',
            },
            clientId: {
              $var: 'clientId',
            },
          },
          token: {
            $var: 'token2',
          },
          headers: {
            'Idempotency-Key': {
              $var: 'key',
            },
          },
        },
        {
          settles: 'emitted',
        },
        {
          quiet: 300,
        },
      ],
    },
  },
  {
    file: 'conformance/sdk/wire/emit-keyed.json',
    json: {
      about:
        "every emit carries an Idempotency-Key: one of its own, never another emit's, and the same on each attempt made again inside emitRetry",
      source:
        'contract/TRANSPORT-HTTP.md § Emitting; definitions/gateway/paths/emit_on_bus.ml',
      steps: [
        {
          driver: 'open',
          with: {
            channels: ['beckon:focus'],
            timing: {
              reconnectMs: 50,
              lazyRemoveMs: 50,
            },
          },
        },
        {
          wire: 'POST /bus/subscribe',
          status: 200,
          body: {
            clientId: {
              $var: 'clientId',
            },
            global: ['beckon:focus'],
            scoped: [],
            pendingReplies: [],
          },
        },
        {
          state: 'open',
        },
        {
          backend: 'refuse',
          with: {
            wire: 'POST /bus/emit',
            status: 503,
            body: {
              error: "The signal plane's broker is not connected",
            },
            times: 1,
          },
        },
        {
          driver: 'emit',
          with: {
            channel: 'beckon:focus',
            payload: {
              resourceId: 'res-1',
            },
          },
          as: 'first',
        },
        {
          wire: 'POST /bus/emit',
          status: 503,
          body: {
            channel: 'beckon:focus',
            payload: {
              resourceId: 'res-1',
            },
            clientId: {
              $var: 'clientId',
            },
          },
          headers: {
            'Idempotency-Key': {
              $fresh: 'firstKey',
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'beckon:focus',
            payload: {
              resourceId: 'res-1',
            },
            clientId: {
              $var: 'clientId',
            },
          },
          headers: {
            'Idempotency-Key': {
              $var: 'firstKey',
            },
          },
        },
        {
          settles: 'first',
        },
        {
          driver: 'emit',
          with: {
            channel: 'beckon:focus',
            payload: {
              resourceId: 'res-2',
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'beckon:focus',
            payload: {
              resourceId: 'res-2',
            },
            clientId: {
              $var: 'clientId',
            },
          },
          headers: {
            'Idempotency-Key': {
              $fresh: 'secondKey',
            },
          },
        },
        {
          quiet: 300,
        },
      ],
    },
  },
  {
    file: 'conformance/sdk/wire/emit-rate-limited.json',
    json: {
      about:
        "an emit refused by a limit is sent again, no sooner than the refusal's Retry-After, and then resolves as if it had never been refused",
      source:
        'contract/TRANSPORT-CONTRACT.md § Emits; contract/TRANSPORT-HTTP.md § Limits; definitions/tables/client/timing.ml emitRetry',
      steps: [
        {
          driver: 'open',
          with: {
            channels: ['beckon:focus'],
            timing: {
              reconnectMs: 50,
              lazyRemoveMs: 50,
            },
          },
        },
        {
          wire: 'POST /bus/subscribe',
          status: 200,
          body: {
            clientId: {
              $var: 'clientId',
            },
            global: ['beckon:focus'],
            scoped: [],
            pendingReplies: [],
          },
        },
        {
          state: 'open',
        },
        {
          backend: 'refuse',
          with: {
            wire: 'POST /bus/emit',
            status: 429,
            retryAfter: 1,
            body: {
              error: "The principal's emits have used its bucket",
              code: 'emit-rate',
            },
            times: 1,
          },
        },
        {
          driver: 'emit',
          with: {
            channel: 'beckon:focus',
            payload: {
              annotationId: 'a-1',
              resourceId: 'res-1',
            },
          },
          as: 'emitted',
        },
        {
          wire: 'POST /bus/emit',
          status: 429,
          body: {
            channel: 'beckon:focus',
            payload: {
              annotationId: 'a-1',
              resourceId: 'res-1',
            },
            clientId: {
              $var: 'clientId',
            },
          },
          as: 'refused',
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'beckon:focus',
            payload: {
              annotationId: 'a-1',
              resourceId: 'res-1',
            },
            clientId: {
              $var: 'clientId',
            },
          },
          waited: 'refused',
        },
        {
          settles: 'emitted',
        },
      ],
    },
  },
  {
    file: 'conformance/sdk/wire/emit-refused.json',
    json: {
      about:
        "an emit the gateway refuses outright fails with that refusal's code, is reported on the error stream, and is not sent again",
      source:
        'contract/TRANSPORT-CONTRACT.md § Emits; contract/TRANSPORT-HTTP.md § Emitting; definitions/tables/retry/rules.ml; definitions/tables/errors/codes.ml',
      steps: [
        {
          backend: 'listen',
          with: {
            channels: ['browse:resource-requested'],
          },
        },
        {
          driver: 'open',
          with: {
            channels: ['beckon:focus'],
            timing: {
              reconnectMs: 50,
              lazyRemoveMs: 50,
            },
          },
        },
        {
          wire: 'POST /bus/subscribe',
          status: 200,
          body: {
            clientId: {
              $var: 'clientId',
            },
            global: ['beckon:focus'],
            scoped: [],
            pendingReplies: [],
          },
        },
        {
          state: 'open',
        },
        {
          driver: 'emit',
          with: {
            channel: 'browse:resource-requested',
            payload: {
              resourceId: {
                $var: 'r1',
              },
            },
            correlationId: {
              $join: [
                'claim-',
                {
                  $var: 'r1',
                },
              ],
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'browse:resource-requested',
            payload: {
              resourceId: {
                $var: 'r1',
              },
            },
            correlationId: {
              $join: [
                'claim-',
                {
                  $var: 'r1',
                },
              ],
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          driver: 'emit',
          with: {
            channel: 'browse:resource-requested',
            payload: {
              resourceId: {
                $var: 'r1',
              },
            },
            correlationId: {
              $join: [
                'claim-',
                {
                  $var: 'r1',
                },
              ],
            },
          },
          fails: {
            code: 'conflict',
            status: 409,
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 409,
          body: {
            channel: 'browse:resource-requested',
            payload: {
              resourceId: {
                $var: 'r1',
              },
            },
            correlationId: {
              $join: [
                'claim-',
                {
                  $var: 'r1',
                },
              ],
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          error: {
            code: 'conflict',
            status: 409,
          },
        },
      ],
    },
  },
  {
    file: 'conformance/sdk/wire/emit-trace-dropped.json',
    json: {
      about:
        "a client whose tracer's sampler drops every span sends an emit made in a span it dropped, and one made in that span's child, in the span's trace, unsampled",
      source: 'contract/EVENT-BUS.md § Trace context on a relayed frame',
      planes: ['in-process'],
      telemetry: 'dropped',
      steps: [
        {
          let: {
            caller: '00-0af7651916cd43dd8448eb211c80319c-b7ad6b7169203331-01',
          },
        },
        {
          driver: 'open',
          with: {
            channels: ['beckon:focus'],
            timing: {
              reconnectMs: 50,
              lazyRemoveMs: 50,
            },
          },
        },
        {
          wire: 'POST /bus/subscribe',
          status: 200,
          body: {
            clientId: {
              $var: 'clientId',
            },
            global: ['beckon:focus'],
            scoped: [],
            pendingReplies: [],
          },
        },
        {
          state: 'open',
        },
        {
          driver: 'emit',
          with: {
            channel: 'beckon:sparkle',
            payload: {
              annotationId: 'a-1',
            },
            continuing: {
              $var: 'caller',
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'beckon:sparkle',
            payload: {
              annotationId: 'a-1',
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          driver: 'emit',
          with: {
            channel: 'beckon:sparkle',
            payload: {
              annotationId: 'a-2',
            },
            continuing: {
              $var: 'caller',
            },
            child: true,
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'beckon:sparkle',
            payload: {
              annotationId: 'a-2',
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
      ],
    },
  },
  {
    file: 'conformance/sdk/wire/emit-uncounted.json',
    json: {
      about:
        'an emit the gateway could not count resolves with no count: an absence stays an absence, never a zero',
      source: 'contract/TRANSPORT-CONTRACT.md § Emits; BusEmitAccepted',
      planes: ['nats'],
      steps: [
        {
          backend: 'listen',
          with: {
            channels: ['beckon:focus'],
          },
        },
        {
          driver: 'open',
          with: {
            channels: ['beckon:sparkle'],
            timing: {
              reconnectMs: 50,
              lazyRemoveMs: 50,
            },
          },
        },
        {
          wire: 'POST /bus/subscribe',
          status: 200,
          body: {
            clientId: {
              $var: 'clientId',
            },
            global: ['beckon:sparkle'],
            scoped: [],
            pendingReplies: [],
          },
        },
        {
          state: 'open',
        },
        {
          driver: 'emit',
          with: {
            channel: 'beckon:focus',
            payload: {
              annotationId: 'a-1',
              resourceId: 'res-1',
            },
          },
          returns: {},
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'beckon:focus',
            payload: {
              annotationId: 'a-1',
              resourceId: 'res-1',
            },
            clientId: {
              $var: 'clientId',
            },
          },
          answer: {},
        },
      ],
    },
  },
  {
    file: 'conformance/sdk/wire/failure-codes.json',
    json: {
      about:
        "a request answered on its failure channel fails with the client code the failure's own code becomes; a failure stating no code, or one the client does not know, is rejected; a failure that is not its channel's, one with no words, is refused as `error`",
      source:
        'contract/TRANSPORT-CONTRACT.md § Requests; definitions/tables/errors/codes.ml busRequest; CommandError',
      steps: [
        {
          backend: 'listen',
          with: {
            channels: ['browse:resource-requested'],
          },
        },
        {
          driver: 'open',
          with: {
            channels: ['browse:resource-failed', 'browse:resource-result'],
            timing: {
              reconnectMs: 50,
              lazyRemoveMs: 50,
            },
          },
        },
        {
          wire: 'POST /bus/subscribe',
          status: 200,
          body: {
            clientId: {
              $var: 'clientId',
            },
            global: ['browse:resource-failed', 'browse:resource-result'],
            scoped: [],
            pendingReplies: [],
          },
        },
        {
          state: 'open',
        },
        {
          driver: 'request',
          with: {
            operation: 'browse:resource-requested',
            payload: {
              resourceId: {
                $var: 'r1',
              },
            },
            timeoutMs: 10000,
          },
          as: 'asked1',
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'browse:resource-requested',
            payload: {
              resourceId: {
                $var: 'r1',
              },
            },
            correlationId: {
              $var: 'cid1',
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          backend: 'emit',
          with: {
            channel: 'browse:resource-failed',
            correlationId: {
              $var: 'cid1',
            },
            payload: {
              message: 'no such resource',
              code: 'not-found',
            },
          },
        },
        {
          settles: 'asked1',
          fails: {
            code: 'bus.not-found',
          },
        },
        {
          driver: 'request',
          with: {
            operation: 'browse:resource-requested',
            payload: {
              resourceId: {
                $var: 'r1',
              },
            },
            timeoutMs: 10000,
          },
          as: 'asked2',
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'browse:resource-requested',
            payload: {
              resourceId: {
                $var: 'r1',
              },
            },
            correlationId: {
              $var: 'cid2',
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          backend: 'emit',
          with: {
            channel: 'browse:resource-failed',
            correlationId: {
              $var: 'cid2',
            },
            payload: {
              message: 'nobody answers that',
              code: 'peer-unavailable',
            },
          },
        },
        {
          settles: 'asked2',
          fails: {
            code: 'bus.peer-unavailable',
          },
        },
        {
          driver: 'request',
          with: {
            operation: 'browse:resource-requested',
            payload: {
              resourceId: {
                $var: 'r1',
              },
            },
            timeoutMs: 10000,
          },
          as: 'asked3',
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'browse:resource-requested',
            payload: {
              resourceId: {
                $var: 'r1',
              },
            },
            correlationId: {
              $var: 'cid3',
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          backend: 'emit',
          with: {
            channel: 'browse:resource-failed',
            correlationId: {
              $var: 'cid3',
            },
            payload: {
              message: 'not yours to ask',
              code: 'unauthorized',
            },
          },
        },
        {
          settles: 'asked3',
          fails: {
            code: 'bus.unauthorized',
          },
        },
        {
          driver: 'request',
          with: {
            operation: 'browse:resource-requested',
            payload: {
              resourceId: {
                $var: 'r1',
              },
            },
            timeoutMs: 10000,
          },
          as: 'asked4',
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'browse:resource-requested',
            payload: {
              resourceId: {
                $var: 'r1',
              },
            },
            correlationId: {
              $var: 'cid4',
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          backend: 'emit',
          with: {
            channel: 'browse:resource-failed',
            correlationId: {
              $var: 'cid4',
            },
            payload: {
              message: 'nothing is pending',
              code: 'none-pending',
            },
          },
        },
        {
          settles: 'asked4',
          fails: {
            code: 'bus.none-pending',
          },
        },
        {
          driver: 'request',
          with: {
            operation: 'browse:resource-requested',
            payload: {
              resourceId: {
                $var: 'r1',
              },
            },
            timeoutMs: 10000,
          },
          as: 'asked5',
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'browse:resource-requested',
            payload: {
              resourceId: {
                $var: 'r1',
              },
            },
            correlationId: {
              $var: 'cid5',
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          backend: 'emit',
          with: {
            channel: 'browse:resource-failed',
            correlationId: {
              $var: 'cid5',
            },
            payload: {
              message: 'it went wrong',
            },
          },
        },
        {
          settles: 'asked5',
          fails: {
            code: 'bus.rejected',
          },
        },
        {
          driver: 'request',
          with: {
            operation: 'browse:resource-requested',
            payload: {
              resourceId: {
                $var: 'r1',
              },
            },
            timeoutMs: 10000,
          },
          as: 'asked6',
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'browse:resource-requested',
            payload: {
              resourceId: {
                $var: 'r1',
              },
            },
            correlationId: {
              $var: 'cid6',
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          backend: 'emit',
          with: {
            channel: 'browse:resource-failed',
            correlationId: {
              $var: 'cid6',
            },
            payload: {
              message: 'a code from the future',
              code: 'not-invented-yet',
            },
          },
          turnedAway: {
            readWithout: ['code'],
          },
        },
        {
          settles: 'asked6',
          fails: {
            code: 'bus.rejected',
          },
        },
        {
          driver: 'request',
          with: {
            operation: 'browse:resource-requested',
            payload: {
              resourceId: {
                $var: 'r1',
              },
            },
            timeoutMs: 10000,
          },
          as: 'asked7',
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'browse:resource-requested',
            payload: {
              resourceId: {
                $var: 'r1',
              },
            },
            correlationId: {
              $var: 'cid7',
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          backend: 'emit',
          with: {
            channel: 'browse:resource-failed',
            correlationId: {
              $var: 'cid7',
            },
            payload: {
              code: 'not-found',
            },
          },
          turnedAway: 'refused',
        },
        {
          settles: 'asked7',
          fails: {
            code: 'error',
          },
        },
      ],
    },
  },
  {
    file: 'conformance/sdk/wire/frame-trace-dropped.json',
    json: {
      about:
        "a client whose tracer's sampler drops every span delivers a frame sent in no trace in none, never in the ids of the span it dropped, and a frame sent in a trace in that trace",
      source:
        'contract/EVENT-BUS.md § Trace context on a relayed frame; definitions/schemas/client/types/delivered.ml',
      planes: ['in-process'],
      telemetry: 'dropped',
      steps: [
        {
          driver: 'open',
          with: {
            channels: ['beckon:focus'],
            timing: {
              reconnectMs: 50,
              lazyRemoveMs: 50,
            },
          },
        },
        {
          wire: 'POST /bus/subscribe',
          at: 'live',
          status: 200,
          body: {
            clientId: {
              $var: 'clientId',
            },
            global: ['beckon:focus'],
            scoped: [],
            pendingReplies: [],
          },
        },
        {
          state: 'open',
        },
        {
          driver: 'listen',
          with: {
            channel: 'beckon:focus',
          },
        },
        {
          backend: 'emit',
          with: {
            channel: 'beckon:focus',
            payload: {
              annotationId: 'a-1',
              resourceId: 'res-1',
            },
          },
        },
        {
          frame: 'beckon:focus',
          is: {
            payload: {
              annotationId: 'a-1',
              resourceId: 'res-1',
              _userId: {
                $var: 'participant',
              },
              _roles: {
                $var: 'participantRoles',
              },
            },
          },
        },
        {
          backend: 'carry',
          with: {
            frame: {
              channel: 'beckon:focus',
              payload: {
                annotationId: 'a-2',
                resourceId: 'res-1',
                _userId: {
                  $var: 'participant',
                },
                _roles: {
                  $var: 'participantRoles',
                },
                _trace: {
                  traceparent:
                    '00-4bf92f3577b34da6a3ce929d0e0e4736-00f067aa0ba902b7-01',
                },
              },
            },
          },
        },
        {
          frame: 'beckon:focus',
          is: {
            payload: {
              annotationId: 'a-2',
              resourceId: 'res-1',
              _userId: {
                $var: 'participant',
              },
              _roles: {
                $var: 'participantRoles',
              },
            },
            trace: {
              $var: '_',
            },
          },
        },
        {
          driver: 'emit',
          with: {
            channel: 'beckon:sparkle',
            payload: {
              annotationId: 'a-3',
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'beckon:sparkle',
            payload: {
              annotationId: 'a-3',
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
      ],
    },
  },
  {
    file: 'conformance/sdk/wire/frame-trace.json',
    json: {
      about:
        'a client with no tracer installed delivers a frame sent in no trace in none, and a frame sent in a trace in that trace, its context as it was sent',
      source:
        'contract/EVENT-BUS.md § Trace context on a relayed frame; definitions/schemas/client/types/delivered.ml',
      steps: [
        {
          driver: 'open',
          with: {
            channels: ['beckon:focus'],
            timing: {
              reconnectMs: 50,
              lazyRemoveMs: 50,
            },
          },
        },
        {
          wire: 'POST /bus/subscribe',
          at: 'live',
          status: 200,
          body: {
            clientId: {
              $var: 'clientId',
            },
            global: ['beckon:focus'],
            scoped: [],
            pendingReplies: [],
          },
        },
        {
          state: 'open',
        },
        {
          driver: 'listen',
          with: {
            channel: 'beckon:focus',
          },
        },
        {
          backend: 'emit',
          with: {
            channel: 'beckon:focus',
            payload: {
              annotationId: 'a-1',
              resourceId: 'res-1',
            },
          },
        },
        {
          frame: 'beckon:focus',
          is: {
            payload: {
              annotationId: 'a-1',
              resourceId: 'res-1',
              _userId: {
                $var: 'participant',
              },
              _roles: {
                $var: 'participantRoles',
              },
            },
          },
        },
        {
          backend: 'carry',
          with: {
            frame: {
              channel: 'beckon:focus',
              payload: {
                annotationId: 'a-2',
                resourceId: 'res-1',
                _userId: {
                  $var: 'participant',
                },
                _roles: {
                  $var: 'participantRoles',
                },
                _trace: {
                  traceparent:
                    '00-4bf92f3577b34da6a3ce929d0e0e4736-00f067aa0ba902b7-01',
                },
              },
            },
          },
        },
        {
          frame: 'beckon:focus',
          is: {
            payload: {
              annotationId: 'a-2',
              resourceId: 'res-1',
              _userId: {
                $var: 'participant',
              },
              _roles: {
                $var: 'participantRoles',
              },
            },
            trace: {
              traceparent:
                '00-4bf92f3577b34da6a3ce929d0e0e4736-00f067aa0ba902b7-01',
            },
          },
        },
      ],
    },
  },
  {
    file: 'conformance/sdk/wire/gateway-operations.json',
    json: {
      about:
        "each gateway operation is one request to its own path, carrying the client's token, and resolves with what the gateway answered",
      source:
        "contract/TRANSPORT-CONTRACT.md § Content and the gateway's own operations; definitions/gateway/paths: get_health.ml, get_status.ml, get_current_user.ml, create_media_token.ml, get_protected_resource_metadata.ml",
      steps: [
        {
          backend: 'content',
          with: {
            resource: {
              $var: 'r1',
            },
            mediaType: 'image/png',
            bytes:
              'AAECAwQFBgcICQoLDA0ODxAREhMUFRYXGBkaGxwdHh8gISIjJCUmJygpKissLS4vMDEyMzQ1Njc4OTo7PD0+P0BBQkNERUZHSElKS0xNTk9QUVJTVFVWV1hZWltcXV5fYGFiY2RlZmdoaWprbG1ub3BxcnN0dXZ3eHl6e3x9fn+AgYKDhIWGh4iJiouMjY6PkJGSk5SVlpeYmZqbnJ2en6ChoqOkpaanqKmqq6ytrq+wsbKztLW2t7i5uru8vb6/wMHCw8TFxsfIycrLzM3Oz9DR0tPU1dbX2Nna29zd3t/g4eLj5OXm5+jp6uvs7e7v8PHy8/T19vf4+fr7/P3+/w==',
          },
        },
        {
          driver: 'open',
          with: {
            channels: ['beckon:focus'],
            timing: {
              reconnectMs: 50,
              lazyRemoveMs: 50,
            },
          },
        },
        {
          wire: 'POST /bus/subscribe',
          status: 200,
          body: {
            clientId: {
              $var: 'clientId',
            },
            global: ['beckon:focus'],
            scoped: [],
            pendingReplies: [],
          },
        },
        {
          state: 'open',
        },
        {
          driver: 'health',
          returns: {
            $var: 'health',
          },
        },
        {
          wire: 'GET /api/health',
          status: 200,
          answer: {
            $var: 'health',
          },
        },
        {
          driver: 'status',
          returns: {
            $var: 'status',
          },
        },
        {
          wire: 'GET /api/status',
          status: 200,
          token: {
            $var: 'token',
          },
          answer: {
            $var: 'status',
          },
        },
        {
          driver: 'current-user',
          returns: {
            $var: 'user',
          },
        },
        {
          wire: 'GET /api/users/me',
          status: 200,
          token: {
            $var: 'token',
          },
          answer: {
            $var: 'user',
          },
        },
        {
          driver: 'protected-resource-metadata',
          returns: {
            $var: 'metadata',
          },
        },
        {
          wire: 'GET /.well-known/oauth-protected-resource',
          status: 200,
          answer: {
            $var: 'metadata',
          },
        },
        {
          driver: 'media-token',
          with: {
            resource: {
              $var: 'r1',
            },
          },
          returns: {
            $var: 'media',
          },
        },
        {
          wire: 'POST /api/tokens/media',
          status: 200,
          body: {
            resourceId: {
              $var: 'r1',
            },
          },
          token: {
            $var: 'token',
          },
          answer: {
            $var: 'media',
          },
        },
      ],
    },
  },
  {
    file: 'conformance/sdk/wire/job-cancel-outcomes.json',
    json: {
      about:
        "a cancellation the dispatcher did not act on resolves with `cancelled: false`, as one it acted on resolves with true; one the dispatcher's store failed, answered with its message and no code, is rejected",
      source:
        'contract/JOBS.md § job:cancel-requested; definitions/tables/errors/codes.ml busRequest',
      steps: [
        {
          backend: 'listen',
          with: {
            channels: ['job:cancel-requested'],
          },
        },
        {
          driver: 'open',
          with: {
            channels: ['job:cancel-failed', 'job:cancel-ok'],
            timing: {
              reconnectMs: 50,
              lazyRemoveMs: 50,
            },
          },
        },
        {
          wire: 'POST /bus/subscribe',
          status: 200,
          body: {
            clientId: {
              $var: 'clientId',
            },
            global: ['job:cancel-failed', 'job:cancel-ok'],
            scoped: [],
            pendingReplies: [],
          },
        },
        {
          state: 'open',
        },
        {
          driver: 'request',
          with: {
            operation: 'job:cancel-requested',
            payload: {
              jobId: 'job-1',
            },
            timeoutMs: 10000,
          },
          as: 'declined',
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:cancel-requested',
            payload: {
              jobId: 'job-1',
            },
            correlationId: {
              $var: 'cid1',
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          backend: 'emit',
          with: {
            channel: 'job:cancel-ok',
            correlationId: {
              $var: 'cid1',
            },
            payload: {
              response: {
                cancelled: false,
              },
            },
          },
        },
        {
          settles: 'declined',
          returns: {
            response: {
              cancelled: false,
            },
          },
        },
        {
          driver: 'request',
          with: {
            operation: 'job:cancel-requested',
            payload: {
              jobId: 'job-2',
            },
            timeoutMs: 10000,
          },
          as: 'failed',
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:cancel-requested',
            payload: {
              jobId: 'job-2',
            },
            correlationId: {
              $var: 'cid2',
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          backend: 'emit',
          with: {
            channel: 'job:cancel-failed',
            correlationId: {
              $var: 'cid2',
            },
            payload: {
              message: 'the job store is unavailable',
            },
          },
        },
        {
          settles: 'failed',
          fails: {
            code: 'bus.rejected',
          },
        },
      ],
    },
  },
  {
    file: 'conformance/sdk/wire/job-create.json',
    json: {
      about:
        'creating a job resolves with the id the dispatcher gave it, and a job the dispatcher refuses fails with that refusal rather than passing in silence',
      source:
        'contract/TRANSPORT-CONTRACT.md § Requests; contract/JOBS.md § job:create; definitions/tables/bus/registry.ml operations',
      steps: [
        {
          let: {
            job: {
              jobType: 'yield',
              params: {
                title: 'A generated page',
                storageUri: 'file://generated/a-page.md',
                entityTypes: ['Unicorn'],
                context: {
                  focus: {
                    kind: 'resource',
                    resource: {
                      '@context': 'https://schema.org/',
                      '@id': 'res-one',
                      name: 'one',
                      representations: [],
                    },
                  },
                  graph: {
                    nodes: [],
                    edges: [],
                  },
                  metadata: {},
                },
              },
            },
          },
        },
        {
          backend: 'listen',
          with: {
            channels: ['job:create'],
          },
        },
        {
          driver: 'open',
          with: {
            channels: ['job:create-failed', 'job:created'],
            timing: {
              reconnectMs: 50,
              lazyRemoveMs: 50,
            },
          },
        },
        {
          wire: 'POST /bus/subscribe',
          status: 200,
          body: {
            clientId: {
              $var: 'clientId',
            },
            global: ['job:create-failed', 'job:created'],
            scoped: [],
            pendingReplies: [],
          },
        },
        {
          state: 'open',
        },
        {
          driver: 'request',
          with: {
            operation: 'job:create',
            payload: {
              $var: 'job',
            },
            timeoutMs: 10000,
          },
          as: 'job1',
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:create',
            payload: {
              $var: 'job',
            },
            correlationId: {
              $var: 'jobCid1',
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          backend: 'emit',
          with: {
            channel: 'job:created',
            correlationId: {
              $var: 'jobCid1',
            },
            payload: {
              response: {
                jobId: 'job-1',
              },
            },
          },
        },
        {
          settles: 'job1',
          returns: {
            response: {
              jobId: 'job-1',
            },
          },
        },
        {
          driver: 'request',
          with: {
            operation: 'job:create',
            payload: {
              $var: 'job',
            },
            timeoutMs: 10000,
          },
          as: 'job2',
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:create',
            payload: {
              $var: 'job',
            },
            correlationId: {
              $var: 'jobCid2',
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          backend: 'emit',
          with: {
            channel: 'job:create-failed',
            correlationId: {
              $var: 'jobCid2',
            },
            payload: {
              message: 'Entity type not registered: Unicorn',
            },
          },
        },
        {
          settles: 'job2',
          fails: {
            code: 'bus.rejected',
          },
        },
        {
          driver: 'request',
          with: {
            operation: 'job:create',
            payload: {
              $var: 'job',
            },
            timeoutMs: 10000,
          },
          as: 'job3',
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:create',
            payload: {
              $var: 'job',
            },
            correlationId: {
              $var: 'jobCid3',
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          backend: 'emit',
          with: {
            channel: 'job:create-failed',
            correlationId: {
              $var: 'jobCid3',
            },
            payload: {
              message:
                'No subscriber for frame:entity-types-requested: the service that answers it is not connected',
              code: 'peer-unavailable',
            },
          },
        },
        {
          settles: 'job3',
          fails: {
            code: 'bus.peer-unavailable',
          },
        },
      ],
    },
  },
  {
    file: 'conformance/sdk/wire/number-written.json',
    json: {
      about:
        "every number a client emits is written as RFC 8785 writes it, whatever text it was read as: each case of definitions/tables/json/number_cases.ml, as a number its payload's type names and as one the payload carries without naming it, is written as the case's written text, byte for byte",
      source:
        'contract/TRANSPORT-CONTRACT.md; definitions/tables/json/number_cases.ml; JobReportProgressCommand',
      planes: ['in-process'],
      steps: [
        {
          driver: 'open',
          with: {
            channels: ['beckon:sparkle'],
            timing: {
              reconnectMs: 50,
              lazyRemoveMs: 50,
            },
          },
        },
        {
          wire: 'POST /bus/subscribe',
          status: 200,
          body: {
            clientId: {
              $var: 'clientId',
            },
            global: ['beckon:sparkle'],
            scoped: [],
            pendingReplies: [],
          },
        },
        {
          state: 'open',
        },
        {
          driver: 'emit',
          with: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '3',
              },
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '3',
              },
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          driver: 'emit',
          with: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '0',
              },
              carried: {
                $number: '3',
              },
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '0',
              },
              carried: {
                $number: '3',
              },
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          driver: 'emit',
          with: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '3.0',
              },
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '3',
              },
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          driver: 'emit',
          with: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '0',
              },
              carried: {
                $number: '3.0',
              },
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '0',
              },
              carried: {
                $number: '3',
              },
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          driver: 'emit',
          with: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '1E2',
              },
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '100',
              },
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          driver: 'emit',
          with: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '0',
              },
              carried: {
                $number: '1E2',
              },
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '0',
              },
              carried: {
                $number: '100',
              },
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          driver: 'emit',
          with: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '0',
              },
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '0',
              },
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          driver: 'emit',
          with: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '0',
              },
              carried: {
                $number: '0',
              },
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '0',
              },
              carried: {
                $number: '0',
              },
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          driver: 'emit',
          with: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '-0',
              },
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '0',
              },
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          driver: 'emit',
          with: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '0',
              },
              carried: {
                $number: '-0',
              },
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '0',
              },
              carried: {
                $number: '0',
              },
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          driver: 'emit',
          with: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '-0.0',
              },
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '0',
              },
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          driver: 'emit',
          with: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '0',
              },
              carried: {
                $number: '-0.0',
              },
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '0',
              },
              carried: {
                $number: '0',
              },
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          driver: 'emit',
          with: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '-4',
              },
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '-4',
              },
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          driver: 'emit',
          with: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '0',
              },
              carried: {
                $number: '-4',
              },
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '0',
              },
              carried: {
                $number: '-4',
              },
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          driver: 'emit',
          with: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '0.5',
              },
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '0.5',
              },
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          driver: 'emit',
          with: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '0',
              },
              carried: {
                $number: '0.5',
              },
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '0',
              },
              carried: {
                $number: '0.5',
              },
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          driver: 'emit',
          with: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '0.50',
              },
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '0.5',
              },
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          driver: 'emit',
          with: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '0',
              },
              carried: {
                $number: '0.50',
              },
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '0',
              },
              carried: {
                $number: '0.5',
              },
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          driver: 'emit',
          with: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '91.50',
              },
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '91.5',
              },
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          driver: 'emit',
          with: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '0',
              },
              carried: {
                $number: '91.50',
              },
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '0',
              },
              carried: {
                $number: '91.5',
              },
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          driver: 'emit',
          with: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '0.1',
              },
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '0.1',
              },
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          driver: 'emit',
          with: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '0',
              },
              carried: {
                $number: '0.1',
              },
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '0',
              },
              carried: {
                $number: '0.1',
              },
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          driver: 'emit',
          with: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '0.30000000000000004',
              },
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '0.30000000000000004',
              },
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          driver: 'emit',
          with: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '0',
              },
              carried: {
                $number: '0.30000000000000004',
              },
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '0',
              },
              carried: {
                $number: '0.30000000000000004',
              },
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          driver: 'emit',
          with: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '4.35',
              },
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '4.35',
              },
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          driver: 'emit',
          with: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '0',
              },
              carried: {
                $number: '4.35',
              },
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '0',
              },
              carried: {
                $number: '4.35',
              },
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          driver: 'emit',
          with: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '0.001',
              },
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '0.001',
              },
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          driver: 'emit',
          with: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '0',
              },
              carried: {
                $number: '0.001',
              },
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '0',
              },
              carried: {
                $number: '0.001',
              },
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          driver: 'emit',
          with: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '0.0005',
              },
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '0.0005',
              },
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          driver: 'emit',
          with: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '0',
              },
              carried: {
                $number: '0.0005',
              },
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '0',
              },
              carried: {
                $number: '0.0005',
              },
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          driver: 'emit',
          with: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '0.0001',
              },
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '0.0001',
              },
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          driver: 'emit',
          with: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '0',
              },
              carried: {
                $number: '0.0001',
              },
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '0',
              },
              carried: {
                $number: '0.0001',
              },
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          driver: 'emit',
          with: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '0.00001',
              },
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '0.00001',
              },
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          driver: 'emit',
          with: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '0',
              },
              carried: {
                $number: '0.00001',
              },
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '0',
              },
              carried: {
                $number: '0.00001',
              },
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          driver: 'emit',
          with: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '2.5e-5',
              },
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '0.000025',
              },
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          driver: 'emit',
          with: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '0',
              },
              carried: {
                $number: '2.5e-5',
              },
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '0',
              },
              carried: {
                $number: '0.000025',
              },
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          driver: 'emit',
          with: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '0.000001',
              },
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '0.000001',
              },
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          driver: 'emit',
          with: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '0',
              },
              carried: {
                $number: '0.000001',
              },
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '0',
              },
              carried: {
                $number: '0.000001',
              },
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          driver: 'emit',
          with: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '1e-6',
              },
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '0.000001',
              },
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          driver: 'emit',
          with: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '0',
              },
              carried: {
                $number: '1e-6',
              },
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '0',
              },
              carried: {
                $number: '0.000001',
              },
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          driver: 'emit',
          with: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '9.999999999999997e-7',
              },
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '9.999999999999997e-7',
              },
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          driver: 'emit',
          with: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '0',
              },
              carried: {
                $number: '9.999999999999997e-7',
              },
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '0',
              },
              carried: {
                $number: '9.999999999999997e-7',
              },
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          driver: 'emit',
          with: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '1e-7',
              },
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '1e-7',
              },
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          driver: 'emit',
          with: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '0',
              },
              carried: {
                $number: '1e-7',
              },
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '0',
              },
              carried: {
                $number: '1e-7',
              },
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          driver: 'emit',
          with: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '123e-20',
              },
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '1.23e-18',
              },
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          driver: 'emit',
          with: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '0',
              },
              carried: {
                $number: '123e-20',
              },
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '0',
              },
              carried: {
                $number: '1.23e-18',
              },
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          driver: 'emit',
          with: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '-0.0000033333333333333333',
              },
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '-0.0000033333333333333333',
              },
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          driver: 'emit',
          with: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '0',
              },
              carried: {
                $number: '-0.0000033333333333333333',
              },
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '0',
              },
              carried: {
                $number: '-0.0000033333333333333333',
              },
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          driver: 'emit',
          with: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '12345678.5',
              },
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '12345678.5',
              },
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          driver: 'emit',
          with: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '0',
              },
              carried: {
                $number: '12345678.5',
              },
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '0',
              },
              carried: {
                $number: '12345678.5',
              },
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          driver: 'emit',
          with: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '1e7',
              },
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '10000000',
              },
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          driver: 'emit',
          with: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '0',
              },
              carried: {
                $number: '1e7',
              },
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '0',
              },
              carried: {
                $number: '10000000',
              },
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          driver: 'emit',
          with: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '1e15',
              },
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '1000000000000000',
              },
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          driver: 'emit',
          with: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '0',
              },
              carried: {
                $number: '1e15',
              },
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '0',
              },
              carried: {
                $number: '1000000000000000',
              },
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          driver: 'emit',
          with: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '1424953923781206.2',
              },
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '1424953923781206.2',
              },
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          driver: 'emit',
          with: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '0',
              },
              carried: {
                $number: '1424953923781206.2',
              },
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '0',
              },
              carried: {
                $number: '1424953923781206.2',
              },
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          driver: 'emit',
          with: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '1e16',
              },
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '10000000000000000',
              },
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          driver: 'emit',
          with: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '0',
              },
              carried: {
                $number: '1e16',
              },
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '0',
              },
              carried: {
                $number: '10000000000000000',
              },
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          driver: 'emit',
          with: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '9007199254740991',
              },
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '9007199254740991',
              },
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          driver: 'emit',
          with: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '0',
              },
              carried: {
                $number: '9007199254740991',
              },
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '0',
              },
              carried: {
                $number: '9007199254740991',
              },
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          driver: 'emit',
          with: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '9007199254740992',
              },
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '9007199254740992',
              },
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          driver: 'emit',
          with: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '0',
              },
              carried: {
                $number: '9007199254740992',
              },
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '0',
              },
              carried: {
                $number: '9007199254740992',
              },
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          driver: 'emit',
          with: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '9007199254740993',
              },
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '9007199254740992',
              },
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          driver: 'emit',
          with: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '0',
              },
              carried: {
                $number: '9007199254740993',
              },
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '0',
              },
              carried: {
                $number: '9007199254740992',
              },
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          driver: 'emit',
          with: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '-9007199254740992',
              },
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '-9007199254740992',
              },
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          driver: 'emit',
          with: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '0',
              },
              carried: {
                $number: '-9007199254740992',
              },
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '0',
              },
              carried: {
                $number: '-9007199254740992',
              },
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          driver: 'emit',
          with: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '295147905179352830000',
              },
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '295147905179352830000',
              },
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          driver: 'emit',
          with: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '0',
              },
              carried: {
                $number: '295147905179352830000',
              },
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '0',
              },
              carried: {
                $number: '295147905179352830000',
              },
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          driver: 'emit',
          with: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '1.2345678901234568e20',
              },
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '123456789012345680000',
              },
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          driver: 'emit',
          with: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '0',
              },
              carried: {
                $number: '1.2345678901234568e20',
              },
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '0',
              },
              carried: {
                $number: '123456789012345680000',
              },
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          driver: 'emit',
          with: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '999999999999999700000',
              },
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '999999999999999700000',
              },
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          driver: 'emit',
          with: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '0',
              },
              carried: {
                $number: '999999999999999700000',
              },
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '0',
              },
              carried: {
                $number: '999999999999999700000',
              },
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          driver: 'emit',
          with: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '999999999999999900000',
              },
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '999999999999999900000',
              },
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          driver: 'emit',
          with: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '0',
              },
              carried: {
                $number: '999999999999999900000',
              },
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '0',
              },
              carried: {
                $number: '999999999999999900000',
              },
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          driver: 'emit',
          with: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '1e21',
              },
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '1e+21',
              },
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          driver: 'emit',
          with: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '0',
              },
              carried: {
                $number: '1e21',
              },
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '0',
              },
              carried: {
                $number: '1e+21',
              },
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          driver: 'emit',
          with: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '1e+21',
              },
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '1e+21',
              },
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          driver: 'emit',
          with: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '0',
              },
              carried: {
                $number: '1e+21',
              },
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '0',
              },
              carried: {
                $number: '1e+21',
              },
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          driver: 'emit',
          with: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '1000000000000000000000',
              },
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '1e+21',
              },
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          driver: 'emit',
          with: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '0',
              },
              carried: {
                $number: '1000000000000000000000',
              },
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '0',
              },
              carried: {
                $number: '1e+21',
              },
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          driver: 'emit',
          with: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '9.999999999999997e+22',
              },
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '9.999999999999997e+22',
              },
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          driver: 'emit',
          with: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '0',
              },
              carried: {
                $number: '9.999999999999997e+22',
              },
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '0',
              },
              carried: {
                $number: '9.999999999999997e+22',
              },
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          driver: 'emit',
          with: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '1e23',
              },
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '1e+23',
              },
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          driver: 'emit',
          with: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '0',
              },
              carried: {
                $number: '1e23',
              },
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '0',
              },
              carried: {
                $number: '1e+23',
              },
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          driver: 'emit',
          with: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '1.0000000000000001e+23',
              },
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '1.0000000000000001e+23',
              },
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          driver: 'emit',
          with: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '0',
              },
              carried: {
                $number: '1.0000000000000001e+23',
              },
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '0',
              },
              carried: {
                $number: '1.0000000000000001e+23',
              },
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          driver: 'emit',
          with: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '1.5e300',
              },
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '1.5e+300',
              },
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          driver: 'emit',
          with: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '0',
              },
              carried: {
                $number: '1.5e300',
              },
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '0',
              },
              carried: {
                $number: '1.5e+300',
              },
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          driver: 'emit',
          with: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '333333333.3333332',
              },
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '333333333.3333332',
              },
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          driver: 'emit',
          with: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '0',
              },
              carried: {
                $number: '333333333.3333332',
              },
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '0',
              },
              carried: {
                $number: '333333333.3333332',
              },
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          driver: 'emit',
          with: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '333333333.33333325',
              },
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '333333333.33333325',
              },
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          driver: 'emit',
          with: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '0',
              },
              carried: {
                $number: '333333333.33333325',
              },
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '0',
              },
              carried: {
                $number: '333333333.33333325',
              },
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          driver: 'emit',
          with: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '333333333.3333333',
              },
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '333333333.3333333',
              },
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          driver: 'emit',
          with: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '0',
              },
              carried: {
                $number: '333333333.3333333',
              },
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '0',
              },
              carried: {
                $number: '333333333.3333333',
              },
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          driver: 'emit',
          with: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '333333333.3333334',
              },
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '333333333.3333334',
              },
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          driver: 'emit',
          with: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '0',
              },
              carried: {
                $number: '333333333.3333334',
              },
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '0',
              },
              carried: {
                $number: '333333333.3333334',
              },
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          driver: 'emit',
          with: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '333333333.33333343',
              },
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '333333333.33333343',
              },
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          driver: 'emit',
          with: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '0',
              },
              carried: {
                $number: '333333333.33333343',
              },
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '0',
              },
              carried: {
                $number: '333333333.33333343',
              },
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          driver: 'emit',
          with: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '5e-324',
              },
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '5e-324',
              },
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          driver: 'emit',
          with: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '0',
              },
              carried: {
                $number: '5e-324',
              },
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '0',
              },
              carried: {
                $number: '5e-324',
              },
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          driver: 'emit',
          with: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '-5e-324',
              },
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '-5e-324',
              },
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          driver: 'emit',
          with: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '0',
              },
              carried: {
                $number: '-5e-324',
              },
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '0',
              },
              carried: {
                $number: '-5e-324',
              },
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          driver: 'emit',
          with: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '1e-400',
              },
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '0',
              },
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          driver: 'emit',
          with: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '0',
              },
              carried: {
                $number: '1e-400',
              },
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '0',
              },
              carried: {
                $number: '0',
              },
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          driver: 'emit',
          with: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '-1e-400',
              },
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '0',
              },
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          driver: 'emit',
          with: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '0',
              },
              carried: {
                $number: '-1e-400',
              },
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '0',
              },
              carried: {
                $number: '0',
              },
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          driver: 'emit',
          with: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '1e-9223372036854775809',
              },
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '0',
              },
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          driver: 'emit',
          with: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '0',
              },
              carried: {
                $number: '1e-9223372036854775809',
              },
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '0',
              },
              carried: {
                $number: '0',
              },
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          driver: 'emit',
          with: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '0e9223372036854775808',
              },
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '0',
              },
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          driver: 'emit',
          with: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '0',
              },
              carried: {
                $number: '0e9223372036854775808',
              },
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '0',
              },
              carried: {
                $number: '0',
              },
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          driver: 'emit',
          with: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '1.7976931348623157e+308',
              },
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '1.7976931348623157e+308',
              },
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          driver: 'emit',
          with: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '0',
              },
              carried: {
                $number: '1.7976931348623157e+308',
              },
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '0',
              },
              carried: {
                $number: '1.7976931348623157e+308',
              },
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          driver: 'emit',
          with: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '-1.7976931348623157e+308',
              },
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '-1.7976931348623157e+308',
              },
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          driver: 'emit',
          with: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '0',
              },
              carried: {
                $number: '-1.7976931348623157e+308',
              },
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-1',
              jobId: 'job-1',
              jobType: 'mark',
              percentage: {
                $number: '0',
              },
              carried: {
                $number: '-1.7976931348623157e+308',
              },
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
      ],
    },
  },
  {
    file: 'conformance/sdk/wire/outage.json',
    json: {
      about:
        'a stream that stays down becomes degraded, and opens again by itself when the gateway returns; a dropped stream is a state, never a failure on the error stream',
      source:
        'contract/TRANSPORT-CONTRACT.md § State; contract/TRANSPORT-HTTP.md § Connection lifecycle; definitions/tables/client/timing.ml degradedThresholdMs',
      planes: ['in-process'],
      steps: [
        {
          driver: 'open',
          with: {
            channels: ['beckon:focus'],
            timing: {
              reconnectMs: 50,
              lazyRemoveMs: 50,
            },
          },
        },
        {
          wire: 'POST /bus/subscribe',
          status: 200,
          body: {
            clientId: {
              $var: 'clientId',
            },
            global: ['beckon:focus'],
            scoped: [],
            pendingReplies: [],
          },
        },
        {
          state: 'open',
        },
        {
          backend: 'down',
        },
        {
          state: 'reconnecting',
        },
        {
          state: 'degraded',
        },
        {
          backend: 'up',
        },
        {
          wire: 'POST /bus/subscribe',
          status: 200,
          body: {
            clientId: {
              $var: 'clientId',
            },
            global: ['beckon:focus'],
            scoped: [],
            pendingReplies: [],
          },
        },
        {
          state: 'open',
        },
      ],
    },
  },
  {
    file: 'conformance/sdk/wire/overlap-dedup.json',
    json: {
      about:
        'while a changed subscription is handed from the old stream to the new, both carry a reply and the client delivers it once',
      source:
        'contract/TRANSPORT-CONTRACT.md § The three classes; contract/TRANSPORT-HTTP.md § Abort discipline, § Delivering a frame once; definitions/tables/client/timing.ml lingerMs',
      steps: [
        {
          let: {
            response: {
              resource: {
                '@context': 'https://schema.org/',
                '@id': 'r',
                name: 'r',
                representations: [],
              },
              lastSequence: 1,
            },
          },
        },
        {
          backend: 'listen',
          with: {
            channels: ['browse:resource-requested'],
          },
        },
        {
          driver: 'open',
          with: {
            channels: ['browse:resource-failed', 'browse:resource-result'],
            timing: {
              reconnectMs: 50,
              lazyRemoveMs: 50,
            },
          },
        },
        {
          wire: 'POST /bus/subscribe',
          status: 200,
          body: {
            clientId: {
              $var: 'clientId',
            },
            global: ['browse:resource-failed', 'browse:resource-result'],
            scoped: [],
            pendingReplies: [],
          },
          as: 'old',
        },
        {
          state: 'open',
        },
        {
          driver: 'listen',
          with: {
            channel: 'browse:resource-result',
          },
        },
        {
          driver: 'request',
          with: {
            operation: 'browse:resource-requested',
            payload: {
              resourceId: {
                $var: 'r1',
              },
            },
            timeoutMs: 10000,
          },
          as: 'asked',
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'browse:resource-requested',
            payload: {
              resourceId: {
                $var: 'r1',
              },
            },
            correlationId: {
              $var: 'cid',
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          driver: 'subscribe-resource',
          with: {
            resource: {
              $var: 'r1',
            },
          },
        },
        {
          wire: 'POST /bus/subscribe',
          at: 'live',
          status: 200,
          body: {
            clientId: {
              $var: 'clientId',
            },
            global: ['browse:resource-failed', 'browse:resource-result'],
            scoped: [
              {
                scope: {
                  $var: 'r1',
                },
                channels: {
                  $var: 'resourceScopedChannels',
                },
              },
            ],
            pendingReplies: [
              {
                $var: 'cid',
              },
            ],
          },
          as: 'new',
        },
        {
          backend: 'emit',
          with: {
            channel: 'browse:resource-result',
            correlationId: {
              $var: 'cid',
            },
            payload: {
              response: {
                $var: 'response',
              },
            },
          },
        },
        {
          carried: 'old',
          is: {
            channel: 'browse:resource-result',
            payload: {
              $var: '_',
            },
            correlationId: {
              $var: 'cid',
            },
          },
        },
        {
          carried: 'new',
          is: {
            channel: 'browse:resource-result',
            payload: {
              $var: '_',
            },
            correlationId: {
              $var: 'cid',
            },
          },
        },
        {
          settles: 'asked',
          returns: {
            response: {
              $var: 'response',
            },
          },
        },
        {
          frame: 'browse:resource-result',
          is: {
            payload: {
              $var: '_',
            },
            correlationId: {
              $var: 'cid',
            },
          },
        },
        {
          driver: 'request',
          with: {
            operation: 'browse:resource-requested',
            payload: {
              resourceId: {
                $var: 'r1',
              },
            },
            timeoutMs: 10000,
          },
          as: 'again',
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'browse:resource-requested',
            payload: {
              resourceId: {
                $var: 'r1',
              },
            },
            correlationId: {
              $var: 'cid2',
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          backend: 'emit',
          with: {
            channel: 'browse:resource-result',
            correlationId: {
              $var: 'cid2',
            },
            payload: {
              response: {
                $var: 'response',
              },
            },
          },
        },
        {
          settles: 'again',
          returns: {
            response: {
              $var: 'response',
            },
          },
        },
        {
          frame: 'browse:resource-result',
          is: {
            payload: {
              $var: '_',
            },
            correlationId: {
              $var: 'cid2',
            },
          },
        },
      ],
    },
  },
  {
    file: 'conformance/sdk/wire/passing-across-drop.json',
    json: {
      about:
        'a frame with neither a position nor a correlationId that is published while the stream is down is lost: the stream that reopens does not carry it, and the client delivers what came before and after',
      source: 'contract/TRANSPORT-CONTRACT.md § The three classes',
      steps: [
        {
          let: {
            lost: 'ann-published-while-down',
          },
        },
        {
          driver: 'open',
          with: {
            channels: ['beckon:sparkle'],
            timing: {
              reconnectMs: 50,
              lazyRemoveMs: 50,
            },
          },
        },
        {
          wire: 'POST /bus/subscribe',
          status: 200,
          body: {
            clientId: {
              $var: 'clientId',
            },
            global: ['beckon:sparkle'],
            scoped: [],
            pendingReplies: [],
          },
        },
        {
          state: 'open',
        },
        {
          driver: 'listen',
          with: {
            channel: 'beckon:sparkle',
          },
        },
        {
          backend: 'emit',
          with: {
            channel: 'beckon:sparkle',
            payload: {
              annotationId: {
                $var: 'a1',
              },
            },
          },
        },
        {
          frame: 'beckon:sparkle',
          is: {
            payload: {
              annotationId: {
                $var: 'a1',
              },
              _userId: {
                $var: 'participant',
              },
              _roles: {
                $var: 'participantRoles',
              },
            },
          },
        },
        {
          backend: 'down',
        },
        {
          state: 'reconnecting',
        },
        {
          backend: 'emit',
          with: {
            channel: 'beckon:sparkle',
            payload: {
              annotationId: {
                $var: 'lost',
              },
            },
          },
        },
        {
          backend: 'up',
        },
        {
          wire: 'POST /bus/subscribe',
          at: 'live',
          status: 200,
          body: {
            clientId: {
              $var: 'clientId',
            },
            global: ['beckon:sparkle'],
            scoped: [],
            pendingReplies: [],
          },
        },
        {
          state: 'open',
        },
        {
          backend: 'emit',
          with: {
            channel: 'beckon:sparkle',
            payload: {
              annotationId: {
                $var: 'a2',
              },
            },
          },
        },
        {
          frame: 'beckon:sparkle',
          is: {
            payload: {
              annotationId: {
                $var: 'a2',
              },
              _userId: {
                $var: 'participant',
              },
              _roles: {
                $var: 'participantRoles',
              },
            },
          },
        },
      ],
    },
  },
  {
    file: 'conformance/sdk/wire/passing-across-handoff.json',
    json: {
      about:
        'a frame with neither a position nor a correlationId that is published while a changed subscription is handed from the old stream to the new is carried by both under the one id it was published with, and the client delivers it once. The connection stays open throughout',
      source:
        'contract/TRANSPORT-CONTRACT.md § The three classes; contract/TRANSPORT-HTTP.md § Delivering a frame once; definitions/tables/client/timing.ml lingerMs',
      steps: [
        {
          driver: 'open',
          with: {
            channels: ['beckon:sparkle'],
            timing: {
              reconnectMs: 50,
              lazyRemoveMs: 50,
              lingerMs: 5000,
            },
          },
        },
        {
          wire: 'POST /bus/subscribe',
          status: 200,
          body: {
            clientId: {
              $var: 'clientId',
            },
            global: ['beckon:sparkle'],
            scoped: [],
            pendingReplies: [],
          },
          as: 'old',
        },
        {
          state: 'open',
        },
        {
          driver: 'listen',
          with: {
            channel: 'beckon:sparkle',
          },
        },
        {
          driver: 'subscribe-resource',
          with: {
            resource: {
              $var: 'r1',
            },
          },
        },
        {
          wire: 'POST /bus/subscribe',
          at: 'live',
          status: 200,
          body: {
            clientId: {
              $var: 'clientId',
            },
            global: ['beckon:sparkle'],
            scoped: [
              {
                scope: {
                  $var: 'r1',
                },
                channels: {
                  $var: 'resourceScopedChannels',
                },
              },
            ],
            pendingReplies: [],
          },
          as: 'new',
        },
        {
          backend: 'emit',
          with: {
            channel: 'beckon:sparkle',
            payload: {
              annotationId: {
                $var: 'a1',
              },
            },
          },
        },
        {
          carried: 'old',
          is: {
            channel: 'beckon:sparkle',
            payload: {
              annotationId: {
                $var: 'a1',
              },
              _userId: {
                $var: 'participant',
              },
              _roles: {
                $var: 'participantRoles',
              },
            },
          },
        },
        {
          carried: 'new',
          is: {
            channel: 'beckon:sparkle',
            payload: {
              annotationId: {
                $var: 'a1',
              },
              _userId: {
                $var: 'participant',
              },
              _roles: {
                $var: 'participantRoles',
              },
            },
          },
        },
        {
          frame: 'beckon:sparkle',
          is: {
            payload: {
              annotationId: {
                $var: 'a1',
              },
              _userId: {
                $var: 'participant',
              },
              _roles: {
                $var: 'participantRoles',
              },
            },
          },
        },
        {
          stays: 'open',
        },
      ],
    },
  },
  {
    file: 'conformance/sdk/wire/pending-replies.json',
    json: {
      about:
        'a client that loses its stream while it awaits a reply names that reply when it reopens, so the gateway redelivers it; once the reply has settled it is named no more',
      source:
        'contract/TRANSPORT-CONTRACT.md § The three classes; contract/TRANSPORT-HTTP.md § Correlated-reply retention, § Reconnect discipline',
      steps: [
        {
          let: {
            response: {
              resource: {
                '@context': 'https://schema.org/',
                '@id': 'r',
                name: 'r',
                representations: [],
              },
              lastSequence: 1,
            },
          },
        },
        {
          backend: 'listen',
          with: {
            channels: ['browse:resource-requested'],
          },
        },
        {
          driver: 'open',
          with: {
            channels: ['browse:resource-failed', 'browse:resource-result'],
            timing: {
              reconnectMs: 50,
              lazyRemoveMs: 50,
            },
          },
        },
        {
          wire: 'POST /bus/subscribe',
          status: 200,
          body: {
            clientId: {
              $var: 'clientId',
            },
            global: ['browse:resource-failed', 'browse:resource-result'],
            scoped: [],
            pendingReplies: [],
          },
        },
        {
          state: 'open',
        },
        {
          driver: 'request',
          with: {
            operation: 'browse:resource-requested',
            payload: {
              resourceId: {
                $var: 'r1',
              },
            },
            timeoutMs: 10000,
          },
          as: 'asked',
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'browse:resource-requested',
            payload: {
              resourceId: {
                $var: 'r1',
              },
            },
            correlationId: {
              $var: 'cid',
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          backend: 'down',
        },
        {
          state: 'reconnecting',
        },
        {
          backend: 'emit',
          with: {
            channel: 'browse:resource-result',
            correlationId: {
              $var: 'cid',
            },
            payload: {
              response: {
                $var: 'response',
              },
            },
          },
        },
        {
          backend: 'up',
        },
        {
          wire: 'POST /bus/subscribe',
          status: 200,
          body: {
            clientId: {
              $var: 'clientId',
            },
            global: ['browse:resource-failed', 'browse:resource-result'],
            scoped: [],
            pendingReplies: [
              {
                $var: 'cid',
              },
            ],
          },
        },
        {
          settles: 'asked',
          returns: {
            response: {
              $var: 'response',
            },
          },
        },
        {
          driver: 'subscribe-resource',
          with: {
            resource: {
              $var: 'r1',
            },
          },
        },
        {
          wire: 'POST /bus/subscribe',
          status: 200,
          body: {
            clientId: {
              $var: 'clientId',
            },
            global: ['browse:resource-failed', 'browse:resource-result'],
            scoped: [
              {
                scope: {
                  $var: 'r1',
                },
                channels: {
                  $var: 'resourceScopedChannels',
                },
              },
            ],
            pendingReplies: [],
          },
        },
        {
          state: 'open',
        },
      ],
    },
  },
  {
    file: 'conformance/sdk/wire/read-unanswered.json',
    json: {
      about:
        'a read whose connection closed with no answer is sent once more, and resolves with what the gateway answers it; nothing is reported',
      source:
        'contract/TRANSPORT-CONTRACT.md § Failures; definitions/tables/client/timing.ml requestRetryPauseMs',
      steps: [
        {
          backend: 'content',
          with: {
            resource: {
              $var: 'r1',
            },
            mediaType: 'text/plain',
            bytes: 'c2VudCB0d2ljZSwgcmVhZCBvbmNl',
          },
        },
        {
          driver: 'open',
          with: {
            channels: ['beckon:focus'],
            timing: {
              reconnectMs: 50,
              lazyRemoveMs: 50,
            },
          },
        },
        {
          wire: 'POST /bus/subscribe',
          status: 200,
          body: {
            clientId: {
              $var: 'clientId',
            },
            global: ['beckon:focus'],
            scoped: [],
            pendingReplies: [],
          },
        },
        {
          state: 'open',
        },
        {
          backend: 'unanswered',
          with: {
            wire: 'GET /resources/{id}',
            times: 1,
          },
        },
        {
          driver: 'get',
          with: {
            resource: {
              $var: 'r1',
            },
          },
          returns: {
            contentType: 'text/plain',
            bytes: 'c2VudCB0d2ljZSwgcmVhZCBvbmNl',
          },
        },
        {
          wire: 'GET /resources/{id}',
          at: 'arrival',
          params: {
            id: {
              $var: 'r1',
            },
          },
        },
        {
          wire: 'GET /resources/{id}',
          status: 200,
          params: {
            id: {
              $var: 'r1',
            },
          },
        },
        {
          quiet: 300,
        },
      ],
    },
  },
  {
    file: 'conformance/sdk/wire/request-abandoned-waiting.json',
    json: {
      about:
        'a request abandoned while it waits for its stream to open is never sent',
      source: 'contract/TRANSPORT-CONTRACT.md § Requests',
      steps: [
        {
          backend: 'listen',
          with: {
            channels: ['browse:resource-requested'],
          },
        },
        {
          backend: 'hold',
          with: {
            wire: 'POST /bus/subscribe',
          },
        },
        {
          driver: 'open',
          with: {
            channels: ['browse:resource-failed', 'browse:resource-result'],
            timing: {
              reconnectMs: 50,
              lazyRemoveMs: 50,
            },
          },
        },
        {
          wire: 'POST /bus/subscribe',
          at: 'arrival',
          body: {
            clientId: {
              $var: 'clientId',
            },
            global: ['browse:resource-failed', 'browse:resource-result'],
            scoped: [],
            pendingReplies: [],
          },
        },
        {
          driver: 'request',
          with: {
            operation: 'browse:resource-requested',
            payload: {
              resourceId: {
                $var: 'r1',
              },
            },
            timeoutMs: 10000,
          },
          as: 'asked',
        },
        {
          abandon: 'asked',
        },
        {
          settles: 'asked',
          abandoned: true,
        },
        {
          backend: 'release',
        },
        {
          state: 'open',
        },
        {
          quiet: 300,
        },
      ],
    },
  },
  {
    file: 'conformance/sdk/wire/request-abandoned.json',
    json: {
      about:
        'a request its caller abandons reports nothing more: what it sent stays sent, the client stops asking the gateway for its reply, and a reply that comes anyway settles nothing',
      source:
        'contract/TRANSPORT-CONTRACT.md § Requests; definitions/tables/client/timing.ml busRequestTimeoutMs',
      steps: [
        {
          let: {
            response: {
              resource: {
                '@context': 'https://schema.org/',
                '@id': 'r',
                name: 'r',
                representations: [],
              },
              lastSequence: 1,
            },
          },
        },
        {
          backend: 'listen',
          with: {
            channels: ['browse:resource-requested'],
          },
        },
        {
          driver: 'open',
          with: {
            channels: ['browse:resource-failed', 'browse:resource-result'],
            timing: {
              reconnectMs: 50,
              lazyRemoveMs: 50,
            },
          },
        },
        {
          wire: 'POST /bus/subscribe',
          status: 200,
          body: {
            clientId: {
              $var: 'clientId',
            },
            global: ['browse:resource-failed', 'browse:resource-result'],
            scoped: [],
            pendingReplies: [],
          },
        },
        {
          state: 'open',
        },
        {
          driver: 'request',
          with: {
            operation: 'browse:resource-requested',
            payload: {
              resourceId: {
                $var: 'r1',
              },
            },
            timeoutMs: 10000,
          },
          as: 'asked',
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'browse:resource-requested',
            payload: {
              resourceId: {
                $var: 'r1',
              },
            },
            correlationId: {
              $var: 'cid',
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          abandon: 'asked',
        },
        {
          settles: 'asked',
          abandoned: true,
        },
        {
          backend: 'cut',
        },
        {
          wire: 'POST /bus/subscribe',
          at: 'live',
          status: 200,
          body: {
            clientId: {
              $var: 'clientId',
            },
            global: ['browse:resource-failed', 'browse:resource-result'],
            scoped: [],
            pendingReplies: [],
          },
          as: 'reopened',
        },
        {
          state: 'open',
        },
        {
          backend: 'emit',
          with: {
            channel: 'browse:resource-result',
            correlationId: {
              $var: 'cid',
            },
            payload: {
              response: {
                $var: 'response',
              },
            },
          },
        },
        {
          carried: 'reopened',
          is: {
            channel: 'browse:resource-result',
            payload: {
              $var: '_',
            },
            correlationId: {
              $var: 'cid',
            },
          },
        },
      ],
    },
  },
  {
    file: 'conformance/sdk/wire/request-closed.json',
    json: {
      about:
        'a request made of a client that has been closed fails as closed, and nothing is sent',
      source:
        'contract/TRANSPORT-CONTRACT.md § Requests; definitions/tables/errors/codes.ml bus.closed',
      steps: [
        {
          driver: 'open',
          with: {
            channels: ['browse:resource-failed', 'browse:resource-result'],
            timing: {
              reconnectMs: 50,
              lazyRemoveMs: 50,
            },
          },
        },
        {
          wire: 'POST /bus/subscribe',
          status: 200,
          body: {
            clientId: {
              $var: 'clientId',
            },
            global: ['browse:resource-failed', 'browse:resource-result'],
            scoped: [],
            pendingReplies: [],
          },
        },
        {
          state: 'open',
        },
        {
          driver: 'close',
        },
        {
          state: 'closed',
        },
        {
          driver: 'request',
          with: {
            operation: 'browse:resource-requested',
            payload: {
              resourceId: {
                $var: 'r1',
              },
            },
            timeoutMs: 2000,
          },
          fails: {
            code: 'bus.closed',
          },
        },
      ],
    },
  },
  {
    file: 'conformance/sdk/wire/request-credential-limit-refused-twice.json',
    json: {
      about:
        "one of the gateway's own operations refused 429 refusal-rate is renewed, not waited out; refused again, it fails as unauthorized with its 429, never as rate-limited, is reported, and is not sent a third time",
      source:
        'contract/TRANSPORT-CONTRACT.md § A refused credential; definitions/schemas/components/schemas/limit_refusal.ml',
      steps: [
        {
          driver: 'open',
          with: {
            channels: ['beckon:focus'],
            timing: {
              reconnectMs: 50,
              lazyRemoveMs: 50,
            },
            renewals: [
              {
                $var: 'token2',
              },
              'never-asked',
            ],
          },
        },
        {
          wire: 'POST /bus/subscribe',
          status: 200,
          body: {
            clientId: {
              $var: 'clientId',
            },
            global: ['beckon:focus'],
            scoped: [],
            pendingReplies: [],
          },
          token: {
            $var: 'token',
          },
        },
        {
          state: 'open',
        },
        {
          backend: 'refuse',
          with: {
            wire: 'GET /api/users/me',
            status: 429,
            retryAfter: 1,
            body: {
              error:
                'The requests this holder has had refused have used their allowance',
              code: 'refusal-rate',
            },
            times: 2,
          },
        },
        {
          driver: 'current-user',
          fails: {
            code: 'unauthorized',
            status: 429,
          },
        },
        {
          wire: 'GET /api/users/me',
          status: 429,
          token: {
            $var: 'token',
          },
        },
        {
          wire: 'GET /api/users/me',
          status: 429,
          token: {
            $var: 'token2',
          },
        },
        {
          error: {
            code: 'unauthorized',
            status: 429,
          },
        },
        {
          quiet: 300,
        },
      ],
    },
  },
  {
    file: 'conformance/sdk/wire/request-credential-renewed.json',
    json: {
      about:
        "one of the gateway's own operations refused 401 asks the client's refresher once, is sent again with the token it gives, and answers as if it had never been refused: nothing is reported",
      source:
        'contract/TRANSPORT-CONTRACT.md § A refused credential; definitions/schemas/components/schemas/limit_refusal.ml',
      steps: [
        {
          driver: 'open',
          with: {
            channels: ['beckon:focus'],
            timing: {
              reconnectMs: 50,
              lazyRemoveMs: 50,
            },
            renewals: [
              {
                $var: 'token2',
              },
              'never-asked',
            ],
          },
        },
        {
          wire: 'POST /bus/subscribe',
          status: 200,
          body: {
            clientId: {
              $var: 'clientId',
            },
            global: ['beckon:focus'],
            scoped: [],
            pendingReplies: [],
          },
          token: {
            $var: 'token',
          },
        },
        {
          state: 'open',
        },
        {
          backend: 'refuse',
          with: {
            wire: 'GET /api/users/me',
            status: 401,
            headers: {
              'WWW-Authenticate':
                'Bearer error="invalid_token", resource_metadata="http://gateway.test/.well-known/oauth-protected-resource"',
            },
            body: {
              error: 'Invalid token',
            },
            times: 1,
          },
        },
        {
          driver: 'current-user',
        },
        {
          wire: 'GET /api/users/me',
          status: 401,
          token: {
            $var: 'token',
          },
        },
        {
          wire: 'GET /api/users/me',
          status: 200,
          token: {
            $var: 'token2',
          },
        },
        {
          quiet: 300,
        },
      ],
    },
  },
  {
    file: 'conformance/sdk/wire/request-reply.json',
    json: {
      about:
        "a request is one emit carrying a correlation id of the client's making on its envelope, and resolves with the response of the reply that carries the same id",
      source:
        'contract/TRANSPORT-CONTRACT.md § Requests; definitions/tables/bus/registry.ml operations',
      steps: [
        {
          let: {
            response: {
              resource: {
                '@context': 'https://schema.org/',
                '@id': 'r',
                name: 'r',
                representations: [],
              },
              lastSequence: 1,
            },
          },
        },
        {
          backend: 'listen',
          with: {
            channels: ['browse:resource-requested'],
          },
        },
        {
          driver: 'open',
          with: {
            channels: ['browse:resource-failed', 'browse:resource-result'],
            timing: {
              reconnectMs: 50,
              lazyRemoveMs: 50,
            },
          },
        },
        {
          wire: 'POST /bus/subscribe',
          status: 200,
          body: {
            clientId: {
              $var: 'clientId',
            },
            global: ['browse:resource-failed', 'browse:resource-result'],
            scoped: [],
            pendingReplies: [],
          },
        },
        {
          state: 'open',
        },
        {
          driver: 'request',
          with: {
            operation: 'browse:resource-requested',
            payload: {
              resourceId: {
                $var: 'r1',
              },
            },
            timeoutMs: 10000,
          },
          as: 'asked',
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'browse:resource-requested',
            payload: {
              resourceId: {
                $var: 'r1',
              },
            },
            correlationId: {
              $var: 'cid',
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          backend: 'emit',
          with: {
            channel: 'browse:resource-result',
            correlationId: {
              $var: 'cid',
            },
            payload: {
              response: {
                $var: 'response',
              },
            },
          },
        },
        {
          settles: 'asked',
          returns: {
            response: {
              $var: 'response',
            },
          },
        },
      ],
    },
  },
  {
    file: 'conformance/sdk/wire/request-timeout.json',
    json: {
      about:
        'a request nobody answers fails as a timeout when its time is up, and the client stops asking the gateway for its reply',
      source:
        'contract/TRANSPORT-CONTRACT.md § Requests; definitions/tables/errors/codes.ml',
      steps: [
        {
          backend: 'listen',
          with: {
            channels: ['browse:resource-requested'],
          },
        },
        {
          driver: 'open',
          with: {
            channels: ['browse:resource-failed', 'browse:resource-result'],
            timing: {
              reconnectMs: 50,
              lazyRemoveMs: 50,
            },
          },
        },
        {
          wire: 'POST /bus/subscribe',
          status: 200,
          body: {
            clientId: {
              $var: 'clientId',
            },
            global: ['browse:resource-failed', 'browse:resource-result'],
            scoped: [],
            pendingReplies: [],
          },
        },
        {
          state: 'open',
        },
        {
          driver: 'request',
          with: {
            operation: 'browse:resource-requested',
            payload: {
              resourceId: {
                $var: 'r1',
              },
            },
            timeoutMs: 300,
          },
          fails: {
            code: 'bus.timeout',
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'browse:resource-requested',
            payload: {
              resourceId: {
                $var: 'r1',
              },
            },
            correlationId: {
              $var: '_',
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          backend: 'cut',
        },
        {
          wire: 'POST /bus/subscribe',
          status: 200,
          body: {
            clientId: {
              $var: 'clientId',
            },
            global: ['browse:resource-failed', 'browse:resource-result'],
            scoped: [],
            pendingReplies: [],
          },
        },
        {
          state: 'open',
        },
      ],
    },
  },
  {
    file: 'conformance/sdk/wire/request-unanswerable.json',
    json: {
      about:
        'a request no service is there to answer fails as peer-unavailable, from the failure the gateway itself sends',
      source:
        'contract/TRANSPORT-CONTRACT.md § Requests; contract/TRANSPORT-HTTP.md § POST /bus/emit; definitions/tables/errors/codes.ml',
      steps: [
        {
          driver: 'open',
          with: {
            channels: ['browse:resource-failed', 'browse:resource-result'],
            timing: {
              reconnectMs: 50,
              lazyRemoveMs: 50,
            },
          },
        },
        {
          wire: 'POST /bus/subscribe',
          status: 200,
          body: {
            clientId: {
              $var: 'clientId',
            },
            global: ['browse:resource-failed', 'browse:resource-result'],
            scoped: [],
            pendingReplies: [],
          },
        },
        {
          state: 'open',
        },
        {
          driver: 'request',
          with: {
            operation: 'browse:resource-requested',
            payload: {
              resourceId: {
                $var: 'r1',
              },
            },
            timeoutMs: 10000,
          },
          fails: {
            code: 'bus.peer-unavailable',
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'browse:resource-requested',
            payload: {
              resourceId: {
                $var: 'r1',
              },
            },
            correlationId: {
              $var: '_',
            },
            clientId: {
              $var: 'clientId',
            },
          },
          answer: {
            subscribers: 0,
          },
        },
      ],
    },
  },
  {
    file: 'conformance/sdk/wire/request-unsubscribed.json',
    json: {
      about:
        "a request whose reply channels the client's stream does not carry fails at once as unsubscribed, and nothing is sent",
      source:
        'contract/TRANSPORT-CONTRACT.md § Requests; definitions/tables/errors/codes.ml bus.unsubscribed',
      steps: [
        {
          driver: 'open',
          with: {
            channels: ['beckon:focus'],
            timing: {
              reconnectMs: 50,
              lazyRemoveMs: 50,
            },
          },
        },
        {
          wire: 'POST /bus/subscribe',
          status: 200,
          body: {
            clientId: {
              $var: 'clientId',
            },
            global: ['beckon:focus'],
            scoped: [],
            pendingReplies: [],
          },
        },
        {
          state: 'open',
        },
        {
          driver: 'request',
          with: {
            operation: 'browse:resource-requested',
            payload: {
              resourceId: {
                $var: 'r1',
              },
            },
            timeoutMs: 10000,
          },
          fails: {
            code: 'bus.unsubscribed',
          },
        },
      ],
    },
  },
  {
    file: 'conformance/sdk/wire/resumption.json',
    json: {
      about:
        'a stream reopened after a drop resumes each scope from the last persisted event the client delivered on it, a scope with none carrying no watermark, and what was recorded meanwhile is delivered once, in order',
      source:
        'contract/TRANSPORT-CONTRACT.md § The three classes; contract/TRANSPORT-HTTP.md § Event id and resumption',
      steps: [
        {
          let: {
            recordedAnnotation: {
              '@context': 'http://www.w3.org/ns/anno.jsonld',
              type: 'Annotation',
              id: {
                $var: 'a1',
              },
              motivation: 'highlighting',
              target: {
                source: {
                  $var: 'r1',
                },
              },
              created: '2026-01-01T00:00:00.000Z',
            },
          },
        },
        {
          driver: 'open',
          with: {
            channels: ['beckon:sparkle'],
            timing: {
              reconnectMs: 50,
              lazyRemoveMs: 50,
            },
          },
        },
        {
          wire: 'POST /bus/subscribe',
          status: 200,
          body: {
            clientId: {
              $var: 'clientId',
            },
            global: ['beckon:sparkle'],
            scoped: [],
            pendingReplies: [],
          },
        },
        {
          state: 'open',
        },
        {
          driver: 'listen',
          with: {
            channel: 'mark:added',
          },
        },
        {
          driver: 'subscribe-resource',
          with: {
            resource: {
              $var: 'r1',
            },
          },
        },
        {
          wire: 'POST /bus/subscribe',
          status: 200,
          body: {
            clientId: {
              $var: 'clientId',
            },
            global: ['beckon:sparkle'],
            scoped: [
              {
                scope: {
                  $var: 'r1',
                },
                channels: {
                  $var: 'resourceScopedChannels',
                },
              },
            ],
            pendingReplies: [],
          },
        },
        {
          driver: 'subscribe-resource',
          with: {
            resource: {
              $var: 'r2',
            },
          },
        },
        {
          wire: 'POST /bus/subscribe',
          at: 'live',
          status: 200,
          body: {
            clientId: {
              $var: 'clientId',
            },
            global: ['beckon:sparkle'],
            scoped: [
              {
                scope: {
                  $var: 'r1',
                },
                channels: {
                  $var: 'resourceScopedChannels',
                },
              },
              {
                scope: {
                  $var: 'r2',
                },
                channels: {
                  $var: 'resourceScopedChannels',
                },
              },
            ],
            pendingReplies: [],
          },
        },
        {
          backend: 'record',
          with: {
            resource: {
              $var: 'r1',
            },
            channel: 'mark:added',
            sequence: 1,
            live: true,
            payload: {
              annotation: {
                $var: 'recordedAnnotation',
              },
            },
          },
        },
        {
          frame: 'mark:added',
          is: {
            payload: {
              $var: '_',
            },
            scope: {
              $var: 'r1',
            },
          },
        },
        {
          backend: 'record',
          with: {
            resource: {
              $var: 'r1',
            },
            channel: 'mark:added',
            sequence: 2,
            live: true,
            payload: {
              annotation: {
                $var: 'recordedAnnotation',
              },
            },
          },
        },
        {
          frame: 'mark:added',
          is: {
            payload: {
              $var: '_',
            },
            scope: {
              $var: 'r1',
            },
          },
        },
        {
          backend: 'down',
        },
        {
          state: 'reconnecting',
        },
        {
          backend: 'record',
          with: {
            resource: {
              $var: 'r1',
            },
            channel: 'mark:added',
            sequence: 3,
            live: false,
            payload: {
              annotation: {
                $var: 'recordedAnnotation',
              },
            },
          },
        },
        {
          backend: 'record',
          with: {
            resource: {
              $var: 'r1',
            },
            channel: 'mark:added',
            sequence: 4,
            live: false,
            payload: {
              annotation: {
                $var: 'recordedAnnotation',
              },
            },
          },
        },
        {
          backend: 'up',
        },
        {
          wire: 'POST /bus/subscribe',
          status: 200,
          body: {
            clientId: {
              $var: 'clientId',
            },
            global: ['beckon:sparkle'],
            scoped: [
              {
                scope: {
                  $var: 'r1',
                },
                channels: {
                  $var: 'resourceScopedChannels',
                },
                lastEventId: {
                  $join: [
                    'p-',
                    {
                      $var: 'r1',
                    },
                    '-2',
                  ],
                },
              },
              {
                scope: {
                  $var: 'r2',
                },
                channels: {
                  $var: 'resourceScopedChannels',
                },
              },
            ],
            pendingReplies: [],
          },
        },
        {
          frame: 'mark:added',
          is: {
            payload: {
              $var: '_',
            },
            scope: {
              $var: 'r1',
            },
          },
        },
        {
          frame: 'mark:added',
          is: {
            payload: {
              $var: '_',
            },
            scope: {
              $var: 'r1',
            },
          },
        },
        {
          state: 'open',
        },
      ],
    },
  },
  {
    file: 'conformance/sdk/wire/stream-credential-limit-renewed.json',
    json: {
      about:
        'a stream refused 429 refusal-rate is a refused credential: it is reported as unauthorized with its 429, renewed, and opened with the token it is given',
      source:
        'contract/TRANSPORT-CONTRACT.md § A refused credential; definitions/schemas/components/schemas/limit_refusal.ml',
      steps: [
        {
          backend: 'refuse',
          with: {
            wire: 'POST /bus/subscribe',
            status: 429,
            retryAfter: 1,
            body: {
              error:
                'The requests this holder has had refused have used their allowance',
              code: 'refusal-rate',
            },
            times: 1,
          },
        },
        {
          driver: 'open',
          with: {
            channels: ['beckon:focus'],
            timing: {
              reconnectMs: 50,
              lazyRemoveMs: 50,
            },
            renewals: [
              {
                $var: 'token2',
              },
              'never-asked',
            ],
          },
        },
        {
          wire: 'POST /bus/subscribe',
          status: 429,
          body: {
            clientId: {
              $var: 'clientId',
            },
            global: ['beckon:focus'],
            scoped: [],
            pendingReplies: [],
          },
          token: {
            $var: 'token',
          },
        },
        {
          error: {
            code: 'unauthorized',
            status: 429,
          },
        },
        {
          wire: 'POST /bus/subscribe',
          status: 200,
          body: {
            clientId: {
              $var: 'clientId',
            },
            global: ['beckon:focus'],
            scoped: [],
            pendingReplies: [],
          },
          token: {
            $var: 'token2',
          },
        },
        {
          state: 'open',
        },
        {
          quiet: 300,
        },
      ],
    },
  },
  {
    file: 'conformance/sdk/wire/stream-credential-renewed.json',
    json: {
      about:
        "a stream refused 401 is reported as unauthorized, asks the client's refresher once, and opens with the token it gives",
      source:
        'contract/TRANSPORT-CONTRACT.md § A refused credential; definitions/schemas/components/schemas/limit_refusal.ml',
      steps: [
        {
          backend: 'refuse',
          with: {
            wire: 'POST /bus/subscribe',
            status: 401,
            headers: {
              'WWW-Authenticate':
                'Bearer error="invalid_token", resource_metadata="http://gateway.test/.well-known/oauth-protected-resource"',
            },
            body: {
              error: 'Invalid token',
            },
            times: 1,
          },
        },
        {
          driver: 'open',
          with: {
            channels: ['beckon:focus'],
            timing: {
              reconnectMs: 50,
              lazyRemoveMs: 50,
            },
            renewals: [
              {
                $var: 'token2',
              },
              'never-asked',
            ],
          },
        },
        {
          wire: 'POST /bus/subscribe',
          status: 401,
          body: {
            clientId: {
              $var: 'clientId',
            },
            global: ['beckon:focus'],
            scoped: [],
            pendingReplies: [],
          },
          token: {
            $var: 'token',
          },
        },
        {
          error: {
            code: 'unauthorized',
            status: 401,
          },
        },
        {
          wire: 'POST /bus/subscribe',
          status: 200,
          body: {
            clientId: {
              $var: 'clientId',
            },
            global: ['beckon:focus'],
            scoped: [],
            pendingReplies: [],
          },
          token: {
            $var: 'token2',
          },
        },
        {
          state: 'open',
        },
        {
          quiet: 300,
        },
      ],
    },
  },
  {
    file: 'conformance/sdk/wire/stream-rate-limited.json',
    json: {
      about:
        "a stream refused by a limit is reported and opened again, no sooner than the refusal's Retry-After",
      source:
        'contract/TRANSPORT-CONTRACT.md § Failures; contract/TRANSPORT-HTTP.md § Limits, § Reconnect discipline',
      steps: [
        {
          backend: 'refuse',
          with: {
            wire: 'POST /bus/subscribe',
            status: 429,
            retryAfter: 1,
            body: {
              error: 'The principal holds as many streams as it may',
              code: 'streams',
            },
            times: 1,
          },
        },
        {
          driver: 'open',
          with: {
            channels: ['beckon:focus'],
            timing: {
              reconnectMs: 50,
              lazyRemoveMs: 50,
            },
          },
        },
        {
          wire: 'POST /bus/subscribe',
          status: 429,
          body: {
            clientId: {
              $var: 'clientId',
            },
            global: ['beckon:focus'],
            scoped: [],
            pendingReplies: [],
          },
          as: 'refused',
        },
        {
          error: {
            code: 'rate-limited',
            status: 429,
          },
        },
        {
          state: 'reconnecting',
        },
        {
          wire: 'POST /bus/subscribe',
          status: 200,
          body: {
            clientId: {
              $var: 'clientId',
            },
            global: ['beckon:focus'],
            scoped: [],
            pendingReplies: [],
          },
          waited: 'refused',
        },
        {
          state: 'open',
        },
      ],
    },
  },
  {
    file: 'conformance/sdk/wire/subscribe-matrix.json',
    json: {
      about:
        "the stream names the client's global channels and one entry per resource it holds; a resource joins when its first holder takes it and leaves when its last lets go; a changed subscription is handed to a new stream, and the connection stays open throughout",
      source:
        'contract/TRANSPORT-CONTRACT.md § Scopes; contract/TRANSPORT-HTTP.md § Reconnect discipline; BusSubscribeRequest',
      steps: [
        {
          driver: 'open',
          with: {
            channels: [
              'beckon:focus',
              'browse:resource-failed',
              'browse:resource-result',
            ],
            timing: {
              reconnectMs: 50,
              lazyRemoveMs: 50,
            },
          },
        },
        {
          wire: 'POST /bus/subscribe',
          status: 200,
          body: {
            clientId: {
              $var: 'clientId',
            },
            global: [
              'beckon:focus',
              'browse:resource-failed',
              'browse:resource-result',
            ],
            scoped: [],
            pendingReplies: [],
          },
          token: {
            $var: 'token',
          },
        },
        {
          state: 'open',
        },
        {
          driver: 'subscribe-resource',
          with: {
            resource: {
              $var: 'r1',
            },
          },
        },
        {
          wire: 'POST /bus/subscribe',
          status: 200,
          body: {
            clientId: {
              $var: 'clientId',
            },
            global: [
              'beckon:focus',
              'browse:resource-failed',
              'browse:resource-result',
            ],
            scoped: [
              {
                scope: {
                  $var: 'r1',
                },
                channels: {
                  $var: 'resourceScopedChannels',
                },
              },
            ],
            pendingReplies: [],
          },
        },
        {
          driver: 'subscribe-resource',
          with: {
            resource: {
              $var: 'r1',
            },
          },
        },
        {
          driver: 'subscribe-resource',
          with: {
            resource: {
              $var: 'r2',
            },
          },
        },
        {
          wire: 'POST /bus/subscribe',
          status: 200,
          body: {
            clientId: {
              $var: 'clientId',
            },
            global: [
              'beckon:focus',
              'browse:resource-failed',
              'browse:resource-result',
            ],
            scoped: [
              {
                scope: {
                  $var: 'r1',
                },
                channels: {
                  $var: 'resourceScopedChannels',
                },
              },
              {
                scope: {
                  $var: 'r2',
                },
                channels: {
                  $var: 'resourceScopedChannels',
                },
              },
            ],
            pendingReplies: [],
          },
        },
        {
          driver: 'release-resource',
          with: {
            resource: {
              $var: 'r1',
            },
          },
        },
        {
          driver: 'subscribe-resource',
          with: {
            resource: {
              $var: 'r3',
            },
          },
        },
        {
          wire: 'POST /bus/subscribe',
          status: 200,
          body: {
            clientId: {
              $var: 'clientId',
            },
            global: [
              'beckon:focus',
              'browse:resource-failed',
              'browse:resource-result',
            ],
            scoped: [
              {
                scope: {
                  $var: 'r1',
                },
                channels: {
                  $var: 'resourceScopedChannels',
                },
              },
              {
                scope: {
                  $var: 'r2',
                },
                channels: {
                  $var: 'resourceScopedChannels',
                },
              },
              {
                scope: {
                  $var: 'r3',
                },
                channels: {
                  $var: 'resourceScopedChannels',
                },
              },
            ],
            pendingReplies: [],
          },
        },
        {
          driver: 'release-resource',
          with: {
            resource: {
              $var: 'r1',
            },
          },
        },
        {
          wire: 'POST /bus/subscribe',
          status: 200,
          body: {
            clientId: {
              $var: 'clientId',
            },
            global: [
              'beckon:focus',
              'browse:resource-failed',
              'browse:resource-result',
            ],
            scoped: [
              {
                scope: {
                  $var: 'r2',
                },
                channels: {
                  $var: 'resourceScopedChannels',
                },
              },
              {
                scope: {
                  $var: 'r3',
                },
                channels: {
                  $var: 'resourceScopedChannels',
                },
              },
            ],
            pendingReplies: [],
          },
        },
        {
          stays: 'open',
        },
      ],
    },
  },
  {
    file: 'conformance/sdk/wire/telemetry.json',
    json: {
      about:
        'a client that exports sends the spans and the count the SDK telemetry table lists, each of its kind and carrying its attributes, and nothing else under their names; and delivers a frame sent in no trace in the trace of the bus.recv span it recorded, and a frame sent in a trace in that trace',
      source:
        'contract/TRANSPORT-CONTRACT.md § Telemetry; definitions/tables/sdk_telemetry/telemetry.ml; contract/EVENT-BUS.md § Trace context on a relayed frame',
      planes: ['in-process'],
      telemetry: 'recorded',
      steps: [
        {
          let: {
            graph: {
              resource: {
                '@context': 'https://schema.org/',
                '@id': 'described',
                name: 'Described',
                representations: [],
              },
              annotations: [],
            },
          },
        },
        {
          backend: 'content',
          with: {
            resource: {
              $var: 'r1',
            },
            mediaType: 'image/png',
            bytes:
              'AAECAwQFBgcICQoLDA0ODxAREhMUFRYXGBkaGxwdHh8gISIjJCUmJygpKissLS4vMDEyMzQ1Njc4OTo7PD0+P0BBQkNERUZHSElKS0xNTk9QUVJTVFVWV1hZWltcXV5fYGFiY2RlZmdoaWprbG1ub3BxcnN0dXZ3eHl6e3x9fn+AgYKDhIWGh4iJiouMjY6PkJGSk5SVlpeYmZqbnJ2en6ChoqOkpaanqKmqq6ytrq+wsbKztLW2t7i5uru8vb6/wMHCw8TFxsfIycrLzM3Oz9DR0tPU1dbX2Nna29zd3t/g4eLj5OXm5+jp6uvs7e7v8PHy8/T19vf4+fr7/P3+/w==',
          },
        },
        {
          backend: 'description',
          with: {
            resource: {
              $var: 'r1',
            },
            graph: {
              $var: 'graph',
            },
          },
        },
        {
          backend: 'annotations',
          with: {
            resource: {
              $var: 'r1',
            },
            annotations: {
              annotations: [],
              total: 0,
            },
          },
        },
        {
          backend: 'anchored-text',
          with: {
            resource: {
              $var: 'r1',
            },
            answer: {
              kind: 'no-map',
            },
          },
        },
        {
          driver: 'open',
          with: {
            channels: ['beckon:focus'],
            timing: {
              reconnectMs: 50,
              lazyRemoveMs: 50,
            },
          },
        },
        {
          wire: 'POST /bus/subscribe',
          at: 'live',
          status: 200,
          body: {
            clientId: {
              $var: 'clientId',
            },
            global: ['beckon:focus'],
            scoped: [],
            pendingReplies: [],
          },
        },
        {
          state: 'open',
        },
        {
          driver: 'listen',
          with: {
            channel: 'beckon:focus',
          },
        },
        {
          backend: 'emit',
          with: {
            channel: 'beckon:focus',
            payload: {
              annotationId: 'a-1',
              resourceId: 'res-1',
            },
          },
        },
        {
          frame: 'beckon:focus',
          is: {
            payload: {
              $var: '_',
            },
            trace: {
              $var: '_',
            },
          },
        },
        {
          backend: 'carry',
          with: {
            frame: {
              channel: 'beckon:focus',
              payload: {
                annotationId: 'a-2',
                resourceId: 'res-1',
                _userId: {
                  $var: 'participant',
                },
                _roles: {
                  $var: 'participantRoles',
                },
                _trace: {
                  traceparent:
                    '00-4bf92f3577b34da6a3ce929d0e0e4736-00f067aa0ba902b7-01',
                },
              },
            },
          },
        },
        {
          frame: 'beckon:focus',
          is: {
            payload: {
              $var: '_',
            },
            trace: {
              $var: '_',
            },
          },
        },
        {
          driver: 'emit',
          with: {
            channel: 'beckon:sparkle',
            payload: {
              annotationId: 'a-2',
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'beckon:sparkle',
            payload: {
              annotationId: 'a-2',
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          driver: 'put',
          with: {
            name: 'Every byte',
            format: 'image/png',
            storageUri: 'file://uploads/telemetry.png',
            bytes:
              'AAECAwQFBgcICQoLDA0ODxAREhMUFRYXGBkaGxwdHh8gISIjJCUmJygpKissLS4vMDEyMzQ1Njc4OTo7PD0+P0BBQkNERUZHSElKS0xNTk9QUVJTVFVWV1hZWltcXV5fYGFiY2RlZmdoaWprbG1ub3BxcnN0dXZ3eHl6e3x9fn+AgYKDhIWGh4iJiouMjY6PkJGSk5SVlpeYmZqbnJ2en6ChoqOkpaanqKmqq6ytrq+wsbKztLW2t7i5uru8vb6/wMHCw8TFxsfIycrLzM3Oz9DR0tPU1dbX2Nna29zd3t/g4eLj5OXm5+jp6uvs7e7v8PHy8/T19vf4+fr7/P3+/w==',
          },
          returns: {
            resourceId: {
              $var: '_',
            },
          },
        },
        {
          wire: 'POST /resources',
          status: 202,
        },
        {
          driver: 'get',
          with: {
            resource: {
              $var: 'r1',
            },
          },
        },
        {
          wire: 'GET /resources/{id}',
          status: 200,
        },
        {
          driver: 'get-stream',
          with: {
            resource: {
              $var: 'r1',
            },
          },
        },
        {
          wire: 'GET /resources/{id}',
          status: 200,
        },
        {
          driver: 'graph',
          with: {
            resource: {
              $var: 'r1',
            },
          },
        },
        {
          wire: 'GET /resources/{id}/jsonld',
          status: 200,
        },
        {
          driver: 'annotations',
          with: {
            resource: {
              $var: 'r1',
            },
          },
        },
        {
          wire: 'GET /resources/{id}/annotations',
          status: 200,
        },
        {
          driver: 'anchored-text',
          with: {
            resource: {
              $var: 'r1',
            },
          },
        },
        {
          wire: 'GET /resources/{id}/anchored-text',
          status: 200,
        },
      ],
    },
  },
  {
    file: 'conformance/sdk/wire/unauthenticated.json',
    json: {
      about:
        'a stream refused as unauthorized is reported, and the refused credential is not sent again: the client waits, and opens its stream when it is given another',
      source:
        'contract/TRANSPORT-CONTRACT.md § State; contract/TRANSPORT-HTTP.md § Reconnect discipline',
      steps: [
        {
          driver: 'open',
          with: {
            token: 'not-a-token',
            channels: ['beckon:focus'],
            timing: {
              reconnectMs: 50,
              lazyRemoveMs: 50,
            },
          },
        },
        {
          wire: 'POST /bus/subscribe',
          status: 401,
          body: {
            clientId: {
              $var: 'clientId',
            },
            global: ['beckon:focus'],
            scoped: [],
            pendingReplies: [],
          },
          token: 'not-a-token',
        },
        {
          error: {
            code: 'unauthorized',
            status: 401,
          },
        },
        {
          state: 'unauthenticated',
        },
        {
          quiet: 400,
        },
        {
          driver: 'set-token',
          with: {
            token: {
              $var: 'token',
            },
          },
        },
        {
          wire: 'POST /bus/subscribe',
          status: 200,
          body: {
            clientId: {
              $var: 'clientId',
            },
            global: ['beckon:focus'],
            scoped: [],
            pendingReplies: [],
          },
          token: {
            $var: 'token',
          },
        },
        {
          state: 'open',
        },
        {
          driver: 'emit',
          with: {
            channel: 'beckon:focus',
            payload: {
              resourceId: 'res-1',
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'beckon:focus',
            payload: {
              resourceId: 'res-1',
            },
            clientId: {
              $var: 'clientId',
            },
          },
          token: {
            $var: 'token',
          },
        },
      ],
    },
  },
  {
    file: 'conformance/sdk/wire/unreachable.json',
    json: {
      about:
        'with the gateway unreachable, an emit and a read each fail as unavailable once their attempts are spent, and each is reported on the error stream',
      source:
        'contract/TRANSPORT-CONTRACT.md § Failures; definitions/tables/errors/codes.ml transport; definitions/tables/client/timing.ml emitRetry',
      planes: ['in-process'],
      steps: [
        {
          driver: 'open',
          with: {
            channels: ['beckon:focus'],
            timing: {
              reconnectMs: 50,
              lazyRemoveMs: 50,
              emitRetry: {
                attempts: 2,
                initialDelayMs: 10,
                maxDelayMs: 10,
              },
            },
          },
        },
        {
          wire: 'POST /bus/subscribe',
          status: 200,
          body: {
            clientId: {
              $var: 'clientId',
            },
            global: ['beckon:focus'],
            scoped: [],
            pendingReplies: [],
          },
        },
        {
          state: 'open',
        },
        {
          backend: 'down',
        },
        {
          state: 'reconnecting',
        },
        {
          driver: 'emit',
          with: {
            channel: 'beckon:focus',
            payload: {
              annotationId: 'a-1',
              resourceId: 'res-1',
            },
          },
          fails: {
            code: 'unavailable',
          },
        },
        {
          error: {
            code: 'unavailable',
          },
        },
        {
          driver: 'get',
          with: {
            resource: {
              $var: 'r1',
            },
          },
          fails: {
            code: 'unavailable',
          },
        },
        {
          error: {
            code: 'unavailable',
          },
        },
      ],
    },
  },
  {
    file: 'conformance/sdk/wire/upload-answer-lost.json',
    json: {
      about:
        'an upload the gateway answered, whose answer never reached the client, is sent once more with the key it was first sent with; the repeat is answered with the resource the first made, and the upload resolves with its id; nothing is reported',
      source:
        'contract/TRANSPORT-CONTRACT.md § Failures; definitions/tables/retry/rules.ml transport; definitions/gateway/paths/upload_resource.ml; definitions/archivist/paths/store_resource.ml',
      steps: [
        {
          driver: 'open',
          with: {
            channels: ['beckon:focus'],
            timing: {
              reconnectMs: 50,
              lazyRemoveMs: 50,
            },
          },
        },
        {
          wire: 'POST /bus/subscribe',
          status: 200,
          body: {
            clientId: {
              $var: 'clientId',
            },
            global: ['beckon:focus'],
            scoped: [],
            pendingReplies: [],
          },
        },
        {
          state: 'open',
        },
        {
          backend: 'answer-lost',
          with: {
            wire: 'POST /resources',
            times: 1,
          },
        },
        {
          driver: 'put',
          with: {
            name: 'Answered twice',
            format: 'text/plain',
            storageUri: 'file://uploads/answered-twice.txt',
            bytes: 'YW5zd2VyZWQgdHdpY2UsIHJlY29yZGVkIG9uY2U=',
          },
          as: 'sent',
        },
        {
          wire: 'POST /resources',
          status: 202,
          headers: {
            'Idempotency-Key': {
              $fresh: 'key',
            },
          },
          answer: {
            resourceId: {
              $var: 'uploaded',
            },
          },
          as: 'lost',
        },
        {
          closed: 'lost',
        },
        {
          wire: 'POST /resources',
          status: 202,
          headers: {
            'Idempotency-Key': {
              $var: 'key',
            },
          },
          answer: {
            resourceId: {
              $var: 'uploaded',
            },
          },
        },
        {
          settles: 'sent',
          returns: {
            resourceId: {
              $var: 'uploaded',
            },
          },
        },
        {
          backend: 'uploaded',
          with: {
            resource: {
              $var: 'uploaded',
            },
            bytes: 'YW5zd2VyZWQgdHdpY2UsIHJlY29yZGVkIG9uY2U=',
            fields: {
              name: 'Answered twice',
              format: 'text/plain',
              storageUri: 'file://uploads/answered-twice.txt',
            },
          },
        },
        {
          quiet: 300,
        },
      ],
    },
  },
  {
    file: 'conformance/sdk/wire/upload-cancelled.json',
    json: {
      about:
        'an upload its caller cancels before the gateway has answered reports nothing more: its connection is closed, nothing is put on the error stream, and it is not sent again',
      source:
        "contract/TRANSPORT-CONTRACT.md § Content and the gateway's own operations",
      steps: [
        {
          backend: 'hold',
          with: {
            wire: 'POST /resources',
          },
        },
        {
          driver: 'open',
          with: {
            channels: ['beckon:focus'],
            timing: {
              reconnectMs: 50,
              lazyRemoveMs: 50,
            },
          },
        },
        {
          wire: 'POST /bus/subscribe',
          status: 200,
          body: {
            clientId: {
              $var: 'clientId',
            },
            global: ['beckon:focus'],
            scoped: [],
            pendingReplies: [],
          },
        },
        {
          state: 'open',
        },
        {
          driver: 'upload',
          with: {
            name: 'Every byte',
            format: 'image/png',
            storageUri: 'file://uploads/cancelled.png',
            bytes:
              'AAECAwQFBgcICQoLDA0ODxAREhMUFRYXGBkaGxwdHh8gISIjJCUmJygpKissLS4vMDEyMzQ1Njc4OTo7PD0+P0BBQkNERUZHSElKS0xNTk9QUVJTVFVWV1hZWltcXV5fYGFiY2RlZmdoaWprbG1ub3BxcnN0dXZ3eHl6e3x9fn+AgYKDhIWGh4iJiouMjY6PkJGSk5SVlpeYmZqbnJ2en6ChoqOkpaanqKmqq6ytrq+wsbKztLW2t7i5uru8vb6/wMHCw8TFxsfIycrLzM3Oz9DR0tPU1dbX2Nna29zd3t/g4eLj5OXm5+jp6uvs7e7v8PHy8/T19vf4+fr7/P3+/w==',
          },
          as: 'sent',
        },
        {
          wire: 'POST /resources',
          at: 'arrival',
          as: 'held',
        },
        {
          abandon: 'sent',
        },
        {
          settles: 'sent',
          abandoned: true,
        },
        {
          closed: 'held',
        },
        {
          quiet: 300,
        },
      ],
    },
  },
  {
    file: 'conformance/sdk/wire/upload-credential-renewed.json',
    json: {
      about:
        "an upload refused 401 asks the client's refresher once and is sent again whole with the token it gives and the key it was first sent with; it resolves as if never refused, and nothing is reported",
      source:
        "contract/TRANSPORT-CONTRACT.md § A refused credential, § Content and the gateway's own operations",
      steps: [
        {
          driver: 'open',
          with: {
            channels: ['beckon:focus'],
            timing: {
              reconnectMs: 50,
              lazyRemoveMs: 50,
            },
            renewals: [
              {
                $var: 'token2',
              },
              'never-asked',
            ],
          },
        },
        {
          wire: 'POST /bus/subscribe',
          status: 200,
          body: {
            clientId: {
              $var: 'clientId',
            },
            global: ['beckon:focus'],
            scoped: [],
            pendingReplies: [],
          },
          token: {
            $var: 'token',
          },
        },
        {
          state: 'open',
        },
        {
          backend: 'refuse',
          with: {
            wire: 'POST /resources',
            status: 401,
            headers: {
              'WWW-Authenticate':
                'Bearer error="invalid_token", resource_metadata="http://gateway.test/.well-known/oauth-protected-resource"',
            },
            body: {
              error: 'Invalid token',
            },
            times: 1,
          },
        },
        {
          driver: 'put',
          with: {
            name: 'Renewed',
            format: 'text/plain',
            storageUri: 'file://uploads/renewed.txt',
            bytes: 'c2VudCB0d2ljZSwga2VwdCBvbmNl',
          },
          returns: {
            resourceId: {
              $var: 'uploaded',
            },
          },
        },
        {
          wire: 'POST /resources',
          status: 401,
          token: {
            $var: 'token',
          },
          headers: {
            'Idempotency-Key': {
              $fresh: 'key',
            },
          },
        },
        {
          wire: 'POST /resources',
          status: 202,
          token: {
            $var: 'token2',
          },
          headers: {
            'Idempotency-Key': {
              $var: 'key',
            },
          },
          answer: {
            resourceId: {
              $var: 'uploaded',
            },
          },
        },
        {
          backend: 'uploaded',
          with: {
            resource: {
              $var: 'uploaded',
            },
            bytes: 'c2VudCB0d2ljZSwga2VwdCBvbmNl',
            fields: {
              name: 'Renewed',
              format: 'text/plain',
              storageUri: 'file://uploads/renewed.txt',
            },
          },
        },
        {
          quiet: 300,
        },
      ],
    },
  },
  {
    file: 'conformance/sdk/wire/upload-held-resized.json',
    json: {
      about:
        "a held file whose size changed after the upload's first sending, which went unanswered, fails the upload as error when it is to be sent again: one upload has one length, the size the file had when it began, so the client sends it no more and reports the failure on the error stream",
      source:
        "contract/TRANSPORT-CONTRACT.md § Content and the gateway's own operations; definitions/schemas/client/types/byte_source.ml; definitions/schemas/client/types/upload_progress.ml; definitions/gateway/paths/upload_resource.ml",
      steps: [
        {
          backend: 'hold',
          with: {
            wire: 'POST /resources',
          },
        },
        {
          driver: 'open',
          with: {
            channels: ['beckon:focus'],
            timing: {
              reconnectMs: 50,
              lazyRemoveMs: 50,
            },
          },
        },
        {
          wire: 'POST /bus/subscribe',
          status: 200,
          body: {
            clientId: {
              $var: 'clientId',
            },
            global: ['beckon:focus'],
            scoped: [],
            pendingReplies: [],
          },
        },
        {
          state: 'open',
        },
        {
          driver: 'upload-held',
          with: {
            file: 'resized',
            name: 'Resized',
            format: 'text/plain',
            storageUri: 'file://uploads/resized.txt',
            bytes: 'aGVsZCwgdGhlbiByZXNpemVkIHVuZGVyIGl0cyB1cGxvYWQ=',
          },
          as: 'sent',
        },
        {
          wire: 'POST /resources',
          at: 'arrival',
          headers: {
            'Idempotency-Key': {
              $fresh: 'key',
            },
          },
        },
        {
          driver: 'resize-held',
          with: {
            file: 'resized',
            bytes:
              'aGVsZCwgdGhlbiByZXNpemVkIHVuZGVyIGl0cyB1cGxvYWQsIGFuZCBsb25nZXIgZm9yIGl0',
          },
        },
        {
          backend: 'cut',
        },
        {
          wire: 'POST /bus/subscribe',
          status: 200,
          body: {
            clientId: {
              $var: 'clientId',
            },
            global: ['beckon:focus'],
            scoped: [],
            pendingReplies: [],
          },
        },
        {
          state: 'open',
        },
        {
          settles: 'sent',
          fails: {
            code: 'error',
          },
        },
        {
          error: {
            code: 'error',
          },
        },
        {
          quiet: 300,
        },
      ],
    },
  },
  {
    file: 'conformance/sdk/wire/upload-keyed.json',
    json: {
      about:
        "every upload carries an Idempotency-Key of its own, never another upload's",
      source:
        "contract/TRANSPORT-CONTRACT.md § Content and the gateway's own operations; definitions/gateway/paths/upload_resource.ml",
      steps: [
        {
          driver: 'open',
          with: {
            channels: ['beckon:focus'],
            timing: {
              reconnectMs: 50,
              lazyRemoveMs: 50,
            },
          },
        },
        {
          wire: 'POST /bus/subscribe',
          status: 200,
          body: {
            clientId: {
              $var: 'clientId',
            },
            global: ['beckon:focus'],
            scoped: [],
            pendingReplies: [],
          },
        },
        {
          state: 'open',
        },
        {
          driver: 'put',
          with: {
            name: 'One',
            format: 'text/plain',
            storageUri: 'file://uploads/one.txt',
            bytes: 'b25lIHVwbG9hZA==',
          },
          returns: {
            resourceId: {
              $var: 'one',
            },
          },
        },
        {
          wire: 'POST /resources',
          status: 202,
          headers: {
            'Idempotency-Key': {
              $fresh: 'oneKey',
            },
          },
          answer: {
            resourceId: {
              $var: 'one',
            },
          },
        },
        {
          driver: 'put',
          with: {
            name: 'Another',
            format: 'text/plain',
            storageUri: 'file://uploads/another.txt',
            bytes: 'YW5vdGhlciB1cGxvYWQ=',
          },
          returns: {
            resourceId: {
              $var: 'another',
            },
          },
        },
        {
          wire: 'POST /resources',
          status: 202,
          headers: {
            'Idempotency-Key': {
              $fresh: 'anotherKey',
            },
          },
          answer: {
            resourceId: {
              $var: 'another',
            },
          },
        },
        {
          quiet: 300,
        },
      ],
    },
  },
  {
    file: 'conformance/sdk/wire/upload-progress.json',
    json: {
      about:
        'an upload reports its progress as it is sent: how much has gone and how much there is, never less than it last said, and all of it by the time the upload resolves',
      source:
        "contract/TRANSPORT-CONTRACT.md § Content and the gateway's own operations; definitions/gateway/paths/upload_resource.ml",
      steps: [
        {
          driver: 'open',
          with: {
            channels: ['beckon:focus'],
            timing: {
              reconnectMs: 50,
              lazyRemoveMs: 50,
            },
          },
        },
        {
          wire: 'POST /bus/subscribe',
          status: 200,
          body: {
            clientId: {
              $var: 'clientId',
            },
            global: ['beckon:focus'],
            scoped: [],
            pendingReplies: [],
          },
        },
        {
          state: 'open',
        },
        {
          driver: 'upload',
          with: {
            name: 'Every byte',
            format: 'image/png',
            storageUri: 'file://uploads/progress.png',
            bytes:
              'AAECAwQFBgcICQoLDA0ODxAREhMUFRYXGBkaGxwdHh8gISIjJCUmJygpKissLS4vMDEyMzQ1Njc4OTo7PD0+P0BBQkNERUZHSElKS0xNTk9QUVJTVFVWV1hZWltcXV5fYGFiY2RlZmdoaWprbG1ub3BxcnN0dXZ3eHl6e3x9fn+AgYKDhIWGh4iJiouMjY6PkJGSk5SVlpeYmZqbnJ2en6ChoqOkpaanqKmqq6ytrq+wsbKztLW2t7i5uru8vb6/wMHCw8TFxsfIycrLzM3Oz9DR0tPU1dbX2Nna29zd3t/g4eLj5OXm5+jp6uvs7e7v8PHy8/T19vf4+fr7/P3+/w==',
          },
          as: 'sent',
        },
        {
          wire: 'POST /resources',
          status: 202,
          answer: {
            resourceId: {
              $var: 'uploaded',
            },
          },
        },
        {
          progress: 'sent',
        },
        {
          settles: 'sent',
          returns: {
            resourceId: {
              $var: 'uploaded',
            },
          },
        },
      ],
    },
  },
  {
    file: 'conformance/sdk/wire/upload-unanswered.json',
    json: {
      about:
        'an upload whose connection closed with no answer is sent once more, whole, with the key it was first sent with, and resolves with the id the gateway answers; nothing is reported',
      source:
        'contract/TRANSPORT-CONTRACT.md § Failures; definitions/tables/retry/rules.ml transport; definitions/tables/client/timing.ml requestRetryPauseMs; definitions/gateway/paths/upload_resource.ml',
      steps: [
        {
          driver: 'open',
          with: {
            channels: ['beckon:focus'],
            timing: {
              reconnectMs: 50,
              lazyRemoveMs: 50,
            },
          },
        },
        {
          wire: 'POST /bus/subscribe',
          status: 200,
          body: {
            clientId: {
              $var: 'clientId',
            },
            global: ['beckon:focus'],
            scoped: [],
            pendingReplies: [],
          },
        },
        {
          state: 'open',
        },
        {
          backend: 'unanswered',
          with: {
            wire: 'POST /resources',
            times: 1,
          },
        },
        {
          driver: 'put',
          with: {
            name: 'Sent once more',
            format: 'text/plain',
            storageUri: 'file://uploads/sent-once-more.txt',
            bytes: 'c2VudCBvbmNlIG1vcmUsIHJlY29yZGVkIG9uY2U=',
          },
          as: 'sent',
        },
        {
          wire: 'POST /resources',
          at: 'arrival',
          headers: {
            'Idempotency-Key': {
              $fresh: 'key',
            },
          },
        },
        {
          wire: 'POST /resources',
          status: 202,
          headers: {
            'Idempotency-Key': {
              $var: 'key',
            },
          },
          answer: {
            resourceId: {
              $var: 'uploaded',
            },
          },
        },
        {
          settles: 'sent',
          returns: {
            resourceId: {
              $var: 'uploaded',
            },
          },
        },
        {
          backend: 'uploaded',
          with: {
            resource: {
              $var: 'uploaded',
            },
            bytes: 'c2VudCBvbmNlIG1vcmUsIHJlY29yZGVkIG9uY2U=',
            fields: {
              name: 'Sent once more',
              format: 'text/plain',
              storageUri: 'file://uploads/sent-once-more.txt',
            },
          },
        },
        {
          quiet: 300,
        },
      ],
    },
  },
  {
    file: 'conformance/sdk/wire/upload-unsized-progress.json',
    json: {
      about:
        'an upload whose source states no length reports how much has gone and never how much there is, never less than it last said, and all of it by the time the upload resolves',
      source:
        "contract/TRANSPORT-CONTRACT.md § Content and the gateway's own operations; definitions/schemas/client/types/byte_source.ml; definitions/schemas/client/types/upload_progress.ml",
      steps: [
        {
          driver: 'open',
          with: {
            channels: ['beckon:focus'],
            timing: {
              reconnectMs: 50,
              lazyRemoveMs: 50,
            },
          },
        },
        {
          wire: 'POST /bus/subscribe',
          status: 200,
          body: {
            clientId: {
              $var: 'clientId',
            },
            global: ['beckon:focus'],
            scoped: [],
            pendingReplies: [],
          },
        },
        {
          state: 'open',
        },
        {
          driver: 'upload-unsized',
          with: {
            name: 'No length stated',
            format: 'text/plain',
            storageUri: 'file://uploads/no-length-stated.txt',
            bytes: 'bm8gbGVuZ3RoIHN0YXRlZCwgZXZlcnkgYnl0ZSBzZW50',
          },
          as: 'sent',
        },
        {
          wire: 'POST /resources',
          status: 202,
          answer: {
            resourceId: {
              $var: 'uploaded',
            },
          },
        },
        {
          progress: 'sent',
        },
        {
          settles: 'sent',
          returns: {
            resourceId: {
              $var: 'uploaded',
            },
          },
        },
        {
          backend: 'uploaded',
          with: {
            resource: {
              $var: 'uploaded',
            },
            bytes: 'bm8gbGVuZ3RoIHN0YXRlZCwgZXZlcnkgYnl0ZSBzZW50',
            fields: {
              name: 'No length stated',
              format: 'text/plain',
              storageUri: 'file://uploads/no-length-stated.txt',
            },
          },
        },
      ],
    },
  },
  {
    file: 'conformance/sdk/wire/upload-unsized-unanswered.json',
    json: {
      about:
        'an upload whose source states no length, and whose connection closed with no answer, opens its source again and sends it once more, whole, with the key it was first sent with, and resolves with the id the gateway answers; nothing is reported',
      source:
        'contract/TRANSPORT-CONTRACT.md § Failures; definitions/schemas/client/types/byte_source.ml; definitions/tables/retry/rules.ml transport; definitions/tables/client/timing.ml requestRetryPauseMs; definitions/gateway/paths/upload_resource.ml',
      steps: [
        {
          driver: 'open',
          with: {
            channels: ['beckon:focus'],
            timing: {
              reconnectMs: 50,
              lazyRemoveMs: 50,
            },
          },
        },
        {
          wire: 'POST /bus/subscribe',
          status: 200,
          body: {
            clientId: {
              $var: 'clientId',
            },
            global: ['beckon:focus'],
            scoped: [],
            pendingReplies: [],
          },
        },
        {
          state: 'open',
        },
        {
          backend: 'unanswered',
          with: {
            wire: 'POST /resources',
            times: 1,
          },
        },
        {
          driver: 'upload-unsized',
          with: {
            name: 'Opened again',
            format: 'text/plain',
            storageUri: 'file://uploads/opened-again.txt',
            bytes: 'b3BlbmVkIGFnYWluLCBzZW50IHdob2xlLCByZWNvcmRlZCBvbmNl',
          },
          as: 'sent',
        },
        {
          wire: 'POST /resources',
          at: 'arrival',
          headers: {
            'Idempotency-Key': {
              $fresh: 'key',
            },
          },
        },
        {
          wire: 'POST /resources',
          status: 202,
          headers: {
            'Idempotency-Key': {
              $var: 'key',
            },
          },
          answer: {
            resourceId: {
              $var: 'uploaded',
            },
          },
        },
        {
          settles: 'sent',
          returns: {
            resourceId: {
              $var: 'uploaded',
            },
          },
        },
        {
          backend: 'uploaded',
          with: {
            resource: {
              $var: 'uploaded',
            },
            bytes: 'b3BlbmVkIGFnYWluLCBzZW50IHdob2xlLCByZWNvcmRlZCBvbmNl',
            fields: {
              name: 'Opened again',
              format: 'text/plain',
              storageUri: 'file://uploads/opened-again.txt',
            },
          },
        },
        {
          quiet: 300,
        },
      ],
    },
  },
  {
    file: 'conformance/sdk/live/body-updated-appends.json',
    json: {
      about:
        "an event that carries an annotation a resource's annotation list lacks adds it at the list's end; one that carries an annotation the list holds replaces it where it is, and the list keeps its length",
      source:
        'contract/CACHE-SEMANTICS.md B13b; definitions/tables/client/refresh.ml mark:body-updated',
      tier: 'parity',
      steps: [
        {
          let: {
            original: {
              '@context': 'http://www.w3.org/ns/anno.jsonld',
              type: 'Annotation',
              id: {
                $var: 'a1',
              },
              motivation: 'highlighting',
              target: {
                source: {
                  $var: 'r1',
                },
              },
              created: '2026-01-01T00:00:00.000Z',
            },
            updated: {
              '@context': 'http://www.w3.org/ns/anno.jsonld',
              type: 'Annotation',
              id: {
                $var: 'a1',
              },
              motivation: 'commenting',
              target: {
                source: {
                  $var: 'r1',
                },
              },
              created: '2026-01-01T00:00:00.000Z',
            },
            added: {
              '@context': 'http://www.w3.org/ns/anno.jsonld',
              type: 'Annotation',
              id: {
                $var: 'a2',
              },
              motivation: 'highlighting',
              target: {
                source: {
                  $var: 'r1',
                },
              },
              created: '2026-01-01T00:00:00.000Z',
            },
          },
        },
        {
          backend: 'listen',
          with: {
            channels: [
              'browse:resource-requested',
              'browse:annotation-requested',
              'browse:events-requested',
              'gather:referenced-by-requested',
              'browse:resources-requested',
              'browse:entity-types-requested',
              'browse:tag-schemas-requested',
            ],
          },
        },
        {
          backend: 'annotations',
          with: {
            resource: {
              $var: 'r1',
            },
            annotations: {
              annotations: [
                {
                  $var: 'original',
                },
              ],
              total: 1,
            },
          },
        },
        {
          driver: 'open',
          with: {
            timing: {
              busRequestTimeoutMs: 5000,
              invalidationWindowMs: 100,
              reconnectMs: 50,
              lazyRemoveMs: 50,
              lingerMs: 50,
            },
          },
        },
        {
          state: 'open',
        },
        {
          observe: {
            query: 'annotations',
            resource: {
              $var: 'r1',
            },
          },
          as: 'marks',
        },
        {
          fetch: 'GET /resources/{id}/annotations',
          params: {
            id: {
              $var: 'r1',
            },
          },
        },
        {
          reaches: 'marks',
          state: {
            status: 'ready',
            value: [
              {
                $var: 'original',
              },
            ],
          },
        },
        {
          scopes: [
            {
              $var: 'r1',
            },
          ],
        },
        {
          backend: 'record',
          with: {
            resource: {
              $var: 'r1',
            },
            channel: 'mark:body-updated',
            sequence: 1,
            live: true,
            payload: {
              annotationId: {
                $var: 'a2',
              },
              operations: [],
            },
            enriched: {
              annotation: {
                $var: 'added',
              },
            },
          },
        },
        {
          reaches: 'marks',
          state: {
            status: 'ready',
            value: [
              {
                $var: 'original',
              },
              {
                $var: 'added',
              },
            ],
          },
        },
        {
          backend: 'record',
          with: {
            resource: {
              $var: 'r1',
            },
            channel: 'mark:body-updated',
            sequence: 2,
            live: true,
            payload: {
              annotationId: {
                $var: 'a1',
              },
              operations: [],
            },
            enriched: {
              annotation: {
                $var: 'updated',
              },
            },
          },
        },
        {
          reaches: 'marks',
          state: {
            status: 'ready',
            value: [
              {
                $var: 'updated',
              },
              {
                $var: 'added',
              },
            ],
          },
        },
        {
          quiet: 300,
        },
        {
          holds: 'marks',
          state: {
            status: 'ready',
            value: [
              {
                $var: 'updated',
              },
              {
                $var: 'added',
              },
            ],
          },
        },
      ],
    },
  },
  {
    file: 'conformance/sdk/live/closed-read.json',
    json: {
      about:
        'a one-shot read of a closed client fails as a request of a closed bus does, with no request made (B16)',
      source:
        'contract/CACHE-SEMANTICS.md B16; definitions/tables/errors/codes.ml bus.closed',
      tier: 'parity',
      steps: [
        {
          backend: 'listen',
          with: {
            channels: [
              'browse:resource-requested',
              'browse:annotation-requested',
              'browse:events-requested',
              'gather:referenced-by-requested',
              'browse:resources-requested',
              'browse:entity-types-requested',
              'browse:tag-schemas-requested',
            ],
          },
        },
        {
          driver: 'open',
          with: {
            timing: {
              busRequestTimeoutMs: 5000,
              invalidationWindowMs: 100,
              reconnectMs: 50,
              lazyRemoveMs: 50,
              lingerMs: 50,
            },
          },
        },
        {
          state: 'open',
        },
        {
          driver: 'close',
        },
        {
          driver: 'fresh',
          with: {
            query: {
              query: 'resource',
              resource: {
                $var: 'r1',
              },
            },
          },
          fails: {
            code: 'bus.closed',
          },
        },
        {
          driver: 'fresh',
          with: {
            query: {
              query: 'entityTypes',
            },
          },
          fails: {
            code: 'bus.closed',
          },
        },
        {
          quiet: 300,
        },
      ],
    },
  },
  {
    file: 'conformance/sdk/live/closed-while-fetching.json',
    json: {
      about:
        'closing the client while a request is unanswered completes its observer and reports no failure: the request died with the client (B16)',
      source: 'contract/CACHE-SEMANTICS.md B16',
      tier: 'parity',
      steps: [
        {
          backend: 'listen',
          with: {
            channels: [
              'browse:resource-requested',
              'browse:annotation-requested',
              'browse:events-requested',
              'gather:referenced-by-requested',
              'browse:resources-requested',
              'browse:entity-types-requested',
              'browse:tag-schemas-requested',
            ],
          },
        },
        {
          driver: 'open',
          with: {
            timing: {
              busRequestTimeoutMs: 5000,
              invalidationWindowMs: 100,
              reconnectMs: 50,
              lazyRemoveMs: 50,
              lingerMs: 50,
            },
          },
        },
        {
          state: 'open',
        },
        {
          observe: {
            query: 'resource',
            resource: {
              $var: 'r1',
            },
          },
          as: 'a',
        },
        {
          fetch: 'browse:resource-requested',
          payload: {
            resourceId: {
              $var: 'r1',
            },
          },
          as: 'f1',
        },
        {
          driver: 'close',
        },
        {
          completes: 'a',
        },
        {
          holds: 'a',
          state: {
            status: 'pending',
          },
        },
        {
          observe: {
            query: 'resource',
            resource: {
              $var: 'r2',
            },
          },
          as: 'b',
        },
        {
          completes: 'b',
        },
        {
          quiet: 300,
        },
      ],
    },
  },
  {
    file: 'conformance/sdk/live/coalescing.json',
    json: {
      about:
        'events arriving together refresh an observed key at once for the first, and once more, when the window closes, for all that came inside it (B19)',
      source:
        'contract/CACHE-SEMANTICS.md B19; definitions/tables/client/timing.ml invalidationWindowMs',
      tier: 'parity',
      steps: [
        {
          backend: 'listen',
          with: {
            channels: [
              'browse:resource-requested',
              'browse:annotation-requested',
              'browse:events-requested',
              'gather:referenced-by-requested',
              'browse:resources-requested',
              'browse:entity-types-requested',
              'browse:tag-schemas-requested',
            ],
          },
        },
        {
          driver: 'open',
          with: {
            timing: {
              busRequestTimeoutMs: 5000,
              invalidationWindowMs: 600,
              reconnectMs: 50,
              lazyRemoveMs: 50,
              lingerMs: 50,
            },
          },
        },
        {
          state: 'open',
        },
        {
          observe: {
            query: 'events',
            resource: {
              $var: 'r1',
            },
          },
          as: 'a',
        },
        {
          fetch: 'browse:events-requested',
          payload: {
            resourceId: {
              $var: 'r1',
            },
          },
          as: 'f1',
        },
        {
          backend: 'emit',
          with: {
            channel: 'browse:events-result',
            correlationId: {
              $var: 'f1',
            },
            payload: {
              response: {
                events: [],
                total: 0,
                resourceId: {
                  $var: 'r1',
                },
              },
            },
          },
        },
        {
          reaches: 'a',
          state: {
            status: 'ready',
            value: [],
          },
        },
        {
          scopes: [
            {
              $var: 'r1',
            },
          ],
        },
        {
          backend: 'record',
          with: {
            resource: {
              $var: 'r1',
            },
            channel: 'mark:added',
            sequence: 1,
            live: true,
          },
        },
        {
          backend: 'record',
          with: {
            resource: {
              $var: 'r1',
            },
            channel: 'mark:added',
            sequence: 2,
            live: true,
          },
        },
        {
          backend: 'record',
          with: {
            resource: {
              $var: 'r1',
            },
            channel: 'mark:added',
            sequence: 3,
            live: true,
          },
        },
        {
          fetch: 'browse:events-requested',
          payload: {
            resourceId: {
              $var: 'r1',
            },
          },
          as: 'f2',
        },
        {
          backend: 'emit',
          with: {
            channel: 'browse:events-result',
            correlationId: {
              $var: 'f2',
            },
            payload: {
              response: {
                events: [],
                total: 0,
                resourceId: {
                  $var: 'r1',
                },
              },
            },
          },
        },
        {
          fetch: 'browse:events-requested',
          payload: {
            resourceId: {
              $var: 'r1',
            },
          },
          as: 'f3',
        },
        {
          backend: 'emit',
          with: {
            channel: 'browse:events-result',
            correlationId: {
              $var: 'f3',
            },
            payload: {
              response: {
                events: [
                  {
                    id: 'event-1',
                    type: 'mark:added',
                    timestamp: '2026-01-01T00:00:00.000Z',
                    userId: {
                      $var: 'client',
                    },
                    resourceId: {
                      $var: 'r1',
                    },
                    version: 1,
                    payload: {},
                    metadata: {
                      sequenceNumber: 1,
                    },
                    agent: {
                      '@type': 'Person',
                      '@id': {
                        $var: 'client',
                      },
                    },
                  },
                ],
                total: 1,
                resourceId: {
                  $var: 'r1',
                },
              },
            },
          },
        },
        {
          reaches: 'a',
          state: {
            status: 'ready',
            value: [
              {
                id: 'event-1',
                type: 'mark:added',
                timestamp: '2026-01-01T00:00:00.000Z',
                userId: {
                  $var: 'client',
                },
                resourceId: {
                  $var: 'r1',
                },
                version: 1,
                payload: {},
                metadata: {
                  sequenceNumber: 1,
                },
                agent: {
                  '@type': 'Person',
                  '@id': {
                    $var: 'client',
                  },
                },
              },
            ],
          },
        },
        {
          quiet: 900,
        },
      ],
    },
  },
  {
    file: 'conformance/sdk/live/concurrent-observations.json',
    json: {
      about:
        'two observers that arrive at a key before it has a value cost one request between them, and see the same value (B3)',
      source: 'contract/CACHE-SEMANTICS.md B3',
      tier: 'fleet',
      steps: [
        {
          let: {
            one: {
              '@context': 'https://schema.org/',
              '@id': 'one',
              name: 'one',
              representations: [],
            },
          },
        },
        {
          backend: 'listen',
          with: {
            channels: [
              'browse:resource-requested',
              'browse:annotation-requested',
              'browse:events-requested',
              'gather:referenced-by-requested',
              'browse:resources-requested',
              'browse:entity-types-requested',
              'browse:tag-schemas-requested',
            ],
          },
        },
        {
          driver: 'open',
          with: {
            timing: {
              busRequestTimeoutMs: 5000,
              invalidationWindowMs: 100,
              reconnectMs: 50,
              lazyRemoveMs: 50,
              lingerMs: 50,
            },
          },
        },
        {
          state: 'open',
        },
        {
          observe: {
            query: 'resource',
            resource: {
              $var: 'r1',
            },
          },
          as: 'a',
        },
        {
          observe: {
            query: 'resource',
            resource: {
              $var: 'r1',
            },
          },
          as: 'b',
        },
        {
          reaches: 'a',
          state: {
            status: 'pending',
          },
        },
        {
          reaches: 'b',
          state: {
            status: 'pending',
          },
        },
        {
          fetch: 'browse:resource-requested',
          payload: {
            resourceId: {
              $var: 'r1',
            },
          },
          as: 'f1',
        },
        {
          backend: 'emit',
          with: {
            channel: 'browse:resource-result',
            correlationId: {
              $var: 'f1',
            },
            payload: {
              response: {
                resource: {
                  $var: 'one',
                },
                lastSequence: 1,
              },
            },
          },
        },
        {
          reaches: 'a',
          state: {
            status: 'ready',
            value: {
              $var: 'one',
            },
          },
        },
        {
          reaches: 'b',
          state: {
            status: 'ready',
            value: {
              $var: 'one',
            },
          },
        },
        {
          quiet: 300,
        },
      ],
    },
  },
  {
    file: 'conformance/sdk/live/disposal.json',
    json: {
      about: "closing the client completes every observer's live query (B16)",
      source: 'contract/CACHE-SEMANTICS.md B16',
      tier: 'fleet',
      steps: [
        {
          let: {
            one: {
              '@context': 'https://schema.org/',
              '@id': 'one',
              name: 'one',
              representations: [],
            },
          },
        },
        {
          backend: 'listen',
          with: {
            channels: [
              'browse:resource-requested',
              'browse:annotation-requested',
              'browse:events-requested',
              'gather:referenced-by-requested',
              'browse:resources-requested',
              'browse:entity-types-requested',
              'browse:tag-schemas-requested',
            ],
          },
        },
        {
          driver: 'open',
          with: {
            timing: {
              busRequestTimeoutMs: 5000,
              invalidationWindowMs: 100,
              reconnectMs: 50,
              lazyRemoveMs: 50,
              lingerMs: 50,
            },
          },
        },
        {
          state: 'open',
        },
        {
          observe: {
            query: 'resource',
            resource: {
              $var: 'r1',
            },
          },
          as: 'a',
        },
        {
          fetch: 'browse:resource-requested',
          payload: {
            resourceId: {
              $var: 'r1',
            },
          },
          as: 'f1',
        },
        {
          backend: 'emit',
          with: {
            channel: 'browse:resource-result',
            correlationId: {
              $var: 'f1',
            },
            payload: {
              response: {
                resource: {
                  $var: 'one',
                },
                lastSequence: 1,
              },
            },
          },
        },
        {
          reaches: 'a',
          state: {
            status: 'ready',
            value: {
              $var: 'one',
            },
          },
        },
        {
          observe: {
            query: 'entityTypes',
          },
          as: 'b',
        },
        {
          fetch: 'browse:entity-types-requested',
          as: 'f2',
        },
        {
          reaches: 'b',
          state: {
            status: 'pending',
          },
        },
        {
          driver: 'close',
        },
        {
          completes: 'a',
        },
        {
          completes: 'b',
        },
        {
          state: 'closed',
        },
      ],
    },
  },
  {
    file: 'conformance/sdk/live/failed-is-a-state.json',
    json: {
      about:
        'when the retry fails too, a key with no value is failed: a state its observers are given, on a stream that lives on; an observer arriving starts over, and every observer of the key is pending again, then ready (B15)',
      source: 'contract/CACHE-SEMANTICS.md B15',
      tier: 'fleet',
      steps: [
        {
          let: {
            one: {
              '@context': 'https://schema.org/',
              '@id': 'one',
              name: 'one',
              representations: [],
            },
          },
        },
        {
          backend: 'listen',
          with: {
            channels: [
              'browse:resource-requested',
              'browse:annotation-requested',
              'browse:events-requested',
              'gather:referenced-by-requested',
              'browse:resources-requested',
              'browse:entity-types-requested',
              'browse:tag-schemas-requested',
            ],
          },
        },
        {
          driver: 'open',
          with: {
            timing: {
              busRequestTimeoutMs: 5000,
              invalidationWindowMs: 100,
              reconnectMs: 50,
              lazyRemoveMs: 50,
              lingerMs: 50,
            },
          },
        },
        {
          state: 'open',
        },
        {
          observe: {
            query: 'resource',
            resource: {
              $var: 'r1',
            },
          },
          as: 'a',
        },
        {
          fetch: 'browse:resource-requested',
          payload: {
            resourceId: {
              $var: 'r1',
            },
          },
          as: 'f1',
        },
        {
          backend: 'emit',
          with: {
            channel: 'browse:resource-failed',
            correlationId: {
              $var: 'f1',
            },
            payload: {
              message: 'it went wrong',
            },
          },
        },
        {
          fetch: 'browse:resource-requested',
          payload: {
            resourceId: {
              $var: 'r1',
            },
          },
          as: 'f2',
        },
        {
          backend: 'emit',
          with: {
            channel: 'browse:resource-failed',
            correlationId: {
              $var: 'f2',
            },
            payload: {
              message: 'it went wrong',
            },
          },
        },
        {
          reaches: 'a',
          state: {
            status: 'failed',
            error: {
              code: 'bus.rejected',
            },
          },
        },
        {
          quiet: 300,
        },
        {
          observe: {
            query: 'resource',
            resource: {
              $var: 'r1',
            },
          },
          as: 'b',
        },
        {
          fetch: 'browse:resource-requested',
          payload: {
            resourceId: {
              $var: 'r1',
            },
          },
          as: 'f3',
        },
        {
          holds: 'a',
          state: {
            status: 'pending',
          },
        },
        {
          holds: 'b',
          state: {
            status: 'pending',
          },
        },
        {
          backend: 'emit',
          with: {
            channel: 'browse:resource-result',
            correlationId: {
              $var: 'f3',
            },
            payload: {
              response: {
                resource: {
                  $var: 'one',
                },
                lastSequence: 1,
              },
            },
          },
        },
        {
          reaches: 'a',
          state: {
            status: 'ready',
            value: {
              $var: 'one',
            },
          },
        },
        {
          reaches: 'b',
          state: {
            status: 'ready',
            value: {
              $var: 'one',
            },
          },
        },
        {
          quiet: 300,
        },
      ],
    },
  },
  {
    file: 'conformance/sdk/live/first-observation.json',
    json: {
      about:
        'the first observer of a key sees it pending, costs exactly one request, and sees the value that request is answered with (B1)',
      source: 'contract/CACHE-SEMANTICS.md B1',
      tier: 'fleet',
      steps: [
        {
          let: {
            one: {
              '@context': 'https://schema.org/',
              '@id': 'one',
              name: 'one',
              representations: [],
            },
          },
        },
        {
          backend: 'listen',
          with: {
            channels: [
              'browse:resource-requested',
              'browse:annotation-requested',
              'browse:events-requested',
              'gather:referenced-by-requested',
              'browse:resources-requested',
              'browse:entity-types-requested',
              'browse:tag-schemas-requested',
            ],
          },
        },
        {
          driver: 'open',
          with: {
            timing: {
              busRequestTimeoutMs: 5000,
              invalidationWindowMs: 100,
              reconnectMs: 50,
              lazyRemoveMs: 50,
              lingerMs: 50,
            },
          },
        },
        {
          state: 'open',
        },
        {
          observe: {
            query: 'resource',
            resource: {
              $var: 'r1',
            },
          },
          as: 'a',
        },
        {
          reaches: 'a',
          state: {
            status: 'pending',
          },
        },
        {
          fetch: 'browse:resource-requested',
          payload: {
            resourceId: {
              $var: 'r1',
            },
          },
          as: 'f1',
        },
        {
          backend: 'emit',
          with: {
            channel: 'browse:resource-result',
            correlationId: {
              $var: 'f1',
            },
            payload: {
              response: {
                resource: {
                  $var: 'one',
                },
                lastSequence: 1,
              },
            },
          },
        },
        {
          reaches: 'a',
          state: {
            status: 'ready',
            value: {
              $var: 'one',
            },
          },
        },
        {
          scopes: [
            {
              $var: 'r1',
            },
          ],
        },
        {
          quiet: 300,
        },
      ],
    },
  },
  {
    file: 'conformance/sdk/live/first-open.json',
    json: {
      about:
        'observers that arrive before the stream has first opened wait for it, and cost one request each when it does: the first open is not a reopening, and nothing is asked for twice (B13)',
      source:
        'contract/CACHE-SEMANTICS.md B13; definitions/tables/client/refresh.ml reopened',
      tier: 'parity',
      steps: [
        {
          backend: 'listen',
          with: {
            channels: [
              'browse:resource-requested',
              'browse:resources-requested',
              'browse:entity-types-requested',
            ],
          },
        },
        {
          backend: 'hold',
          with: {
            wire: 'POST /bus/subscribe',
          },
        },
        {
          driver: 'open',
          with: {
            timing: {
              busRequestTimeoutMs: 5000,
              invalidationWindowMs: 100,
              reconnectMs: 50,
              lazyRemoveMs: 50,
              lingerMs: 50,
            },
          },
        },
        {
          observe: {
            query: 'resources',
          },
          as: 'list',
        },
        {
          observe: {
            query: 'entityTypes',
          },
          as: 'types',
        },
        {
          holds: 'list',
          state: {
            status: 'pending',
          },
        },
        {
          backend: 'release',
        },
        {
          state: 'open',
        },
        {
          fetches: [
            {
              fetch: 'browse:resources-requested',
              payload: {},
              as: 'f1',
            },
            {
              fetch: 'browse:entity-types-requested',
              as: 'f2',
            },
          ],
        },
        {
          backend: 'emit',
          with: {
            channel: 'browse:resources-result',
            correlationId: {
              $var: 'f1',
            },
            payload: {
              response: {
                resources: [],
                total: 0,
                offset: 0,
                limit: 100,
              },
            },
          },
        },
        {
          backend: 'emit',
          with: {
            channel: 'browse:entity-types-result',
            correlationId: {
              $var: 'f2',
            },
            payload: {
              response: {
                entityTypes: ['Person'],
              },
            },
          },
        },
        {
          reaches: 'list',
          state: {
            status: 'ready',
            value: {
              resources: [],
              total: 0,
              offset: 0,
              limit: 100,
            },
          },
        },
        {
          reaches: 'types',
          state: {
            status: 'ready',
            value: ['Person'],
          },
        },
        {
          quiet: 400,
        },
      ],
    },
  },
  {
    file: 'conformance/sdk/live/fresh.json',
    json: {
      about:
        'a one-shot read always asks: it costs a request though the key has a value, gives its observers the new value too, shares one request with a read made alongside it, and when it fails says so, once, to its caller alone',
      source:
        'contract/CACHE-SEMANTICS.md § Two consumption paths, B14 boundary 1',
      tier: 'parity',
      steps: [
        {
          let: {
            one: {
              '@context': 'https://schema.org/',
              '@id': 'one',
              name: 'one',
              representations: [],
            },
            two: {
              '@context': 'https://schema.org/',
              '@id': 'two',
              name: 'two',
              representations: [],
            },
          },
        },
        {
          backend: 'listen',
          with: {
            channels: [
              'browse:resource-requested',
              'browse:annotation-requested',
              'browse:events-requested',
              'gather:referenced-by-requested',
              'browse:resources-requested',
              'browse:entity-types-requested',
              'browse:tag-schemas-requested',
            ],
          },
        },
        {
          driver: 'open',
          with: {
            timing: {
              busRequestTimeoutMs: 5000,
              invalidationWindowMs: 100,
              reconnectMs: 50,
              lazyRemoveMs: 50,
              lingerMs: 50,
            },
          },
        },
        {
          state: 'open',
        },
        {
          observe: {
            query: 'resource',
            resource: {
              $var: 'r1',
            },
          },
          as: 'a',
        },
        {
          fetch: 'browse:resource-requested',
          payload: {
            resourceId: {
              $var: 'r1',
            },
          },
          as: 'f1',
        },
        {
          backend: 'emit',
          with: {
            channel: 'browse:resource-result',
            correlationId: {
              $var: 'f1',
            },
            payload: {
              response: {
                resource: {
                  $var: 'one',
                },
                lastSequence: 1,
              },
            },
          },
        },
        {
          reaches: 'a',
          state: {
            status: 'ready',
            value: {
              $var: 'one',
            },
          },
        },
        {
          driver: 'fresh',
          with: {
            query: {
              query: 'resource',
              resource: {
                $var: 'r1',
              },
            },
          },
          as: 'x',
        },
        {
          driver: 'fresh',
          with: {
            query: {
              query: 'resource',
              resource: {
                $var: 'r1',
              },
            },
          },
          as: 'y',
        },
        {
          fetch: 'browse:resource-requested',
          payload: {
            resourceId: {
              $var: 'r1',
            },
          },
          as: 'f2',
        },
        {
          backend: 'emit',
          with: {
            channel: 'browse:resource-result',
            correlationId: {
              $var: 'f2',
            },
            payload: {
              response: {
                resource: {
                  $var: 'two',
                },
                lastSequence: 1,
              },
            },
          },
        },
        {
          settles: 'x',
          returns: {
            value: {
              $var: 'two',
            },
          },
        },
        {
          settles: 'y',
          returns: {
            value: {
              $var: 'two',
            },
          },
        },
        {
          reaches: 'a',
          state: {
            status: 'ready',
            value: {
              $var: 'two',
            },
          },
        },
        {
          driver: 'fresh',
          with: {
            query: {
              query: 'resource',
              resource: {
                $var: 'r1',
              },
            },
          },
          as: 'z',
        },
        {
          fetch: 'browse:resource-requested',
          payload: {
            resourceId: {
              $var: 'r1',
            },
          },
          as: 'f3',
        },
        {
          backend: 'emit',
          with: {
            channel: 'browse:resource-failed',
            correlationId: {
              $var: 'f3',
            },
            payload: {
              message: 'it went wrong',
            },
          },
        },
        {
          settles: 'z',
          fails: {
            code: 'bus.rejected',
          },
        },
        {
          quiet: 300,
        },
        {
          holds: 'a',
          state: {
            status: 'ready',
            value: {
              $var: 'two',
            },
          },
        },
      ],
    },
  },
  {
    file: 'conformance/sdk/live/generation-retried.json',
    json: {
      about:
        "a generation's setback is not its end: a job:fail the queue will try again is reported and followed past, as a mark job's is; the follower does not ask for the status of the attempt that died, the setback starts its stall deadline again, and the next attempt's frames are the job's to their completion",
      source:
        'contract/JOBS.md § Following a job; definitions/tables/client/timing.ml jobSilenceMs',
      tier: 'parity',
      steps: [
        {
          let: {
            params: {
              title: 'A summary',
              storageUri: 'file://a-summary.md',
              context: {
                focus: {
                  kind: 'resource',
                  resource: {
                    '@context': 'https://schema.org/',
                    '@id': 'res-one',
                    name: 'one',
                    representations: [],
                  },
                },
                graph: {
                  nodes: [],
                  edges: [],
                },
                metadata: {},
              },
            },
          },
        },
        {
          backend: 'listen',
          with: {
            channels: [
              'job:create',
              'job:status-requested',
              'job:cancel-requested',
            ],
          },
        },
        {
          driver: 'open',
          with: {
            timing: {
              busRequestTimeoutMs: 5000,
              invalidationWindowMs: 100,
              reconnectMs: 50,
              lazyRemoveMs: 50,
              lingerMs: 50,
              jobSilenceMs: 1500,
              jobStatusPollMs: 60000,
            },
          },
        },
        {
          state: 'open',
        },
        {
          driver: 'yieldDelegate',
          with: {
            observer: 'job',
            params: {
              $var: 'params',
            },
            stallDeadlineMs: 2000,
          },
        },
        {
          fetch: 'job:create',
          payload: {
            jobType: 'yield',
            params: {
              $var: 'params',
            },
          },
          as: 'c1',
        },
        {
          backend: 'emit',
          with: {
            channel: 'job:created',
            correlationId: {
              $var: 'c1',
            },
            payload: {
              response: {
                jobId: 'job-1',
              },
            },
          },
        },
        {
          quiet: 1200,
        },
        {
          backend: 'emit',
          with: {
            channel: 'job:fail',
            payload: {
              resourceId: 'res-one',
              jobId: 'job-1',
              jobType: 'yield',
              attempt: 1,
              error: 'the model did not answer',
              willRetry: true,
            },
          },
        },
        {
          reaches: 'job',
          state: {
            status: 'ready',
            value: {
              kind: 'failed',
              data: {
                _userId: {
                  $var: '_',
                },
                resourceId: 'res-one',
                jobId: 'job-1',
                jobType: 'yield',
                attempt: 1,
                error: 'the model did not answer',
                willRetry: true,
              },
            },
          },
        },
        {
          quiet: 1200,
        },
        {
          backend: 'emit',
          with: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-one',
              jobId: 'job-1',
              jobType: 'yield',
              percentage: 40,
              progress: {
                percentage: 40,
              },
            },
          },
        },
        {
          reaches: 'job',
          state: {
            status: 'ready',
            value: {
              kind: 'progress',
              data: {
                percentage: 40,
              },
            },
          },
        },
        {
          backend: 'emit',
          with: {
            channel: 'job:complete',
            payload: {
              resourceId: 'res-one',
              jobId: 'job-1',
              jobType: 'yield',
              attempt: 2,
            },
          },
        },
        {
          reaches: 'job',
          state: {
            status: 'ready',
            value: {
              kind: 'complete',
              data: {
                _userId: {
                  $var: '_',
                },
                resourceId: 'res-one',
                jobId: 'job-1',
                jobType: 'yield',
                attempt: 2,
              },
            },
          },
        },
        {
          completes: 'job',
        },
        {
          quiet: 300,
        },
      ],
    },
  },
  {
    file: 'conformance/sdk/live/invalidate-empty-key.json',
    json: {
      about:
        'an invalidation the caller asks for, of a key nothing holds, fetches it: an observer arriving afterwards is given the value and costs nothing (B8)',
      source: 'contract/CACHE-SEMANTICS.md B8',
      tier: 'parity',
      steps: [
        {
          let: {
            one: {
              '@context': 'https://schema.org/',
              '@id': 'one',
              name: 'one',
              representations: [],
            },
          },
        },
        {
          backend: 'listen',
          with: {
            channels: [
              'browse:resource-requested',
              'browse:annotation-requested',
              'browse:events-requested',
              'gather:referenced-by-requested',
              'browse:resources-requested',
              'browse:entity-types-requested',
              'browse:tag-schemas-requested',
            ],
          },
        },
        {
          driver: 'open',
          with: {
            timing: {
              busRequestTimeoutMs: 5000,
              invalidationWindowMs: 100,
              reconnectMs: 50,
              lazyRemoveMs: 50,
              lingerMs: 50,
            },
          },
        },
        {
          state: 'open',
        },
        {
          driver: 'invalidate',
          with: {
            query: {
              query: 'resource',
              resource: {
                $var: 'r1',
              },
            },
          },
        },
        {
          fetch: 'browse:resource-requested',
          payload: {
            resourceId: {
              $var: 'r1',
            },
          },
          as: 'f1',
        },
        {
          backend: 'emit',
          with: {
            channel: 'browse:resource-result',
            correlationId: {
              $var: 'f1',
            },
            payload: {
              response: {
                resource: {
                  $var: 'one',
                },
                lastSequence: 1,
              },
            },
          },
        },
        {
          observe: {
            query: 'resource',
            resource: {
              $var: 'r1',
            },
          },
          as: 'a',
        },
        {
          reaches: 'a',
          state: {
            status: 'ready',
            value: {
              $var: 'one',
            },
          },
        },
        {
          quiet: 300,
        },
      ],
    },
  },
  {
    file: 'conformance/sdk/live/invalidate-while-fetching.json',
    json: {
      about:
        "an invalidation while a request for the key is unanswered makes a new request rather than waiting on the old; only the new request's answer is written, and the old one's, coming later, is not (B9)",
      source: 'contract/CACHE-SEMANTICS.md B9',
      tier: 'parity',
      steps: [
        {
          let: {
            one: {
              '@context': 'https://schema.org/',
              '@id': 'one',
              name: 'one',
              representations: [],
            },
            two: {
              '@context': 'https://schema.org/',
              '@id': 'two',
              name: 'two',
              representations: [],
            },
          },
        },
        {
          backend: 'listen',
          with: {
            channels: [
              'browse:resource-requested',
              'browse:annotation-requested',
              'browse:events-requested',
              'gather:referenced-by-requested',
              'browse:resources-requested',
              'browse:entity-types-requested',
              'browse:tag-schemas-requested',
            ],
          },
        },
        {
          driver: 'open',
          with: {
            timing: {
              busRequestTimeoutMs: 5000,
              invalidationWindowMs: 100,
              reconnectMs: 50,
              lazyRemoveMs: 50,
              lingerMs: 50,
            },
          },
        },
        {
          state: 'open',
        },
        {
          observe: {
            query: 'resource',
            resource: {
              $var: 'r1',
            },
          },
          as: 'a',
        },
        {
          fetch: 'browse:resource-requested',
          payload: {
            resourceId: {
              $var: 'r1',
            },
          },
          as: 'f1',
        },
        {
          driver: 'invalidate',
          with: {
            query: {
              query: 'resource',
              resource: {
                $var: 'r1',
              },
            },
          },
        },
        {
          fetch: 'browse:resource-requested',
          payload: {
            resourceId: {
              $var: 'r1',
            },
          },
          as: 'f2',
        },
        {
          backend: 'emit',
          with: {
            channel: 'browse:resource-result',
            correlationId: {
              $var: 'f2',
            },
            payload: {
              response: {
                resource: {
                  $var: 'two',
                },
                lastSequence: 1,
              },
            },
          },
        },
        {
          reaches: 'a',
          state: {
            status: 'ready',
            value: {
              $var: 'two',
            },
          },
        },
        {
          backend: 'emit',
          with: {
            channel: 'browse:resource-result',
            correlationId: {
              $var: 'f1',
            },
            payload: {
              response: {
                resource: {
                  $var: 'one',
                },
                lastSequence: 1,
              },
            },
          },
        },
        {
          quiet: 300,
        },
        {
          holds: 'a',
          state: {
            status: 'ready',
            value: {
              $var: 'two',
            },
          },
        },
      ],
    },
  },
  {
    file: 'conformance/sdk/live/invalidation.json',
    json: {
      about:
        'an event on an observed resource makes the client ask again for what is observed, which keeps its value until the new one arrives; what nobody has observed is not asked for, and an event on a resource nobody observes never reaches the client (B7)',
      source:
        'contract/CACHE-SEMANTICS.md B7; definitions/tables/client/refresh.ml',
      tier: 'fleet',
      steps: [
        {
          backend: 'listen',
          with: {
            channels: [
              'browse:resource-requested',
              'browse:annotation-requested',
              'browse:events-requested',
              'gather:referenced-by-requested',
              'browse:resources-requested',
              'browse:entity-types-requested',
              'browse:tag-schemas-requested',
            ],
          },
        },
        {
          driver: 'open',
          with: {
            timing: {
              busRequestTimeoutMs: 5000,
              invalidationWindowMs: 100,
              reconnectMs: 50,
              lazyRemoveMs: 50,
              lingerMs: 50,
            },
          },
        },
        {
          state: 'open',
        },
        {
          observe: {
            query: 'events',
            resource: {
              $var: 'r1',
            },
          },
          as: 'a',
        },
        {
          fetch: 'browse:events-requested',
          payload: {
            resourceId: {
              $var: 'r1',
            },
          },
          as: 'f1',
        },
        {
          backend: 'emit',
          with: {
            channel: 'browse:events-result',
            correlationId: {
              $var: 'f1',
            },
            payload: {
              response: {
                events: [],
                total: 0,
                resourceId: {
                  $var: 'r1',
                },
              },
            },
          },
        },
        {
          reaches: 'a',
          state: {
            status: 'ready',
            value: [],
          },
        },
        {
          scopes: [
            {
              $var: 'r1',
            },
          ],
        },
        {
          backend: 'record',
          with: {
            resource: {
              $var: 'r1',
            },
            channel: 'mark:added',
            sequence: 1,
            live: true,
          },
        },
        {
          fetch: 'browse:events-requested',
          payload: {
            resourceId: {
              $var: 'r1',
            },
          },
          as: 'f2',
        },
        {
          holds: 'a',
          state: {
            status: 'ready',
            value: [],
          },
        },
        {
          backend: 'emit',
          with: {
            channel: 'browse:events-result',
            correlationId: {
              $var: 'f2',
            },
            payload: {
              response: {
                events: [
                  {
                    id: 'event-1',
                    type: 'mark:added',
                    timestamp: '2026-01-01T00:00:00.000Z',
                    userId: {
                      $var: 'client',
                    },
                    resourceId: {
                      $var: 'r1',
                    },
                    version: 1,
                    payload: {},
                    metadata: {
                      sequenceNumber: 1,
                    },
                    agent: {
                      '@type': 'Person',
                      '@id': {
                        $var: 'client',
                      },
                    },
                  },
                ],
                total: 1,
                resourceId: {
                  $var: 'r1',
                },
              },
            },
          },
        },
        {
          reaches: 'a',
          state: {
            status: 'ready',
            value: [
              {
                id: 'event-1',
                type: 'mark:added',
                timestamp: '2026-01-01T00:00:00.000Z',
                userId: {
                  $var: 'client',
                },
                resourceId: {
                  $var: 'r1',
                },
                version: 1,
                payload: {},
                metadata: {
                  sequenceNumber: 1,
                },
                agent: {
                  '@type': 'Person',
                  '@id': {
                    $var: 'client',
                  },
                },
              },
            ],
          },
        },
        {
          backend: 'record',
          with: {
            resource: {
              $var: 'r2',
            },
            channel: 'mark:added',
            sequence: 1,
            live: true,
          },
        },
        {
          quiet: 400,
        },
      ],
    },
  },
  {
    file: 'conformance/sdk/live/job-across-drop.json',
    json: {
      about:
        "a job's end reaches the client that follows it as a passing frame, which a dropped stream loses: the follower, hearing nothing for jobSilenceMs, asks for the job's status and reports the end it was not sent",
      source:
        'definitions/tables/client/timing.ml jobSilenceMs, jobStatusPollMs; contract/JOBS.md § job:status-requested',
      tier: 'parity',
      steps: [
        {
          backend: 'listen',
          with: {
            channels: ['job:create', 'job:status-requested'],
          },
        },
        {
          driver: 'open',
          with: {
            timing: {
              busRequestTimeoutMs: 5000,
              invalidationWindowMs: 100,
              reconnectMs: 50,
              lazyRemoveMs: 50,
              lingerMs: 50,
              jobSilenceMs: 1500,
              jobStatusPollMs: 60000,
            },
          },
        },
        {
          state: 'open',
        },
        {
          driver: 'markDelegate',
          with: {
            observer: 'job',
            resource: {
              $var: 'r1',
            },
            params: {
              motivation: 'highlighting',
            },
          },
        },
        {
          fetch: 'job:create',
          payload: {
            jobType: 'mark',
            resourceId: {
              $var: 'r1',
            },
            params: {
              motivation: 'highlighting',
            },
          },
          as: 'c1',
        },
        {
          backend: 'emit',
          with: {
            channel: 'job:created',
            correlationId: {
              $var: 'c1',
            },
            payload: {
              response: {
                jobId: 'job-1',
              },
            },
          },
        },
        {
          backend: 'emit',
          with: {
            channel: 'job:report-progress',
            payload: {
              resourceId: {
                $var: 'r1',
              },
              jobId: 'job-1',
              jobType: 'mark',
              percentage: 10,
              progress: {
                percentage: 10,
              },
            },
          },
        },
        {
          reaches: 'job',
          state: {
            status: 'ready',
            value: {
              kind: 'progress',
              data: {
                percentage: 10,
              },
            },
          },
        },
        {
          backend: 'down',
        },
        {
          state: 'reconnecting',
        },
        {
          backend: 'emit',
          with: {
            channel: 'job:complete',
            payload: {
              resourceId: {
                $var: 'r1',
              },
              jobId: 'job-1',
              jobType: 'mark',
            },
          },
        },
        {
          backend: 'up',
        },
        {
          state: 'open',
        },
        {
          fetch: 'job:status-requested',
          payload: {
            jobId: 'job-1',
          },
          as: 's1',
        },
        {
          backend: 'emit',
          with: {
            channel: 'job:status-result',
            correlationId: {
              $var: 's1',
            },
            payload: {
              response: {
                jobId: 'job-1',
                type: 'mark',
                status: 'complete',
                userId: {
                  $var: 'client',
                },
                created: '2026-01-01T00:00:00.000Z',
                result: {},
              },
            },
          },
        },
        {
          reaches: 'job',
          state: {
            status: 'ready',
            value: {
              kind: 'complete',
              data: {
                resourceId: {
                  $var: 'r1',
                },
                jobId: 'job-1',
                jobType: 'mark',
              },
            },
          },
        },
        {
          completes: 'job',
        },
        {
          quiet: 300,
        },
      ],
    },
  },
  {
    file: 'conformance/sdk/live/job-cancelled.json',
    json: {
      about:
        "a job somebody cancels: nothing announces a cancellation, so its follower, hearing nothing for jobSilenceMs, asks for the job's status, and a status of cancelled ends it, under the code every SDK reports it by",
      source:
        'contract/JOBS.md § Following a job; definitions/tables/client/timing.ml jobSilenceMs, jobStatusPollMs; definitions/tables/errors/codes.ml job',
      tier: 'parity',
      steps: [
        {
          backend: 'listen',
          with: {
            channels: ['job:create', 'job:status-requested'],
          },
        },
        {
          driver: 'open',
          with: {
            timing: {
              busRequestTimeoutMs: 5000,
              invalidationWindowMs: 100,
              reconnectMs: 50,
              lazyRemoveMs: 50,
              lingerMs: 50,
              jobSilenceMs: 500,
              jobStatusPollMs: 60000,
            },
          },
        },
        {
          state: 'open',
        },
        {
          driver: 'markDelegate',
          with: {
            observer: 'job',
            resource: {
              $var: 'r1',
            },
            params: {
              motivation: 'highlighting',
            },
          },
        },
        {
          fetch: 'job:create',
          payload: {
            jobType: 'mark',
            resourceId: {
              $var: 'r1',
            },
            params: {
              motivation: 'highlighting',
            },
          },
          as: 'c1',
        },
        {
          backend: 'emit',
          with: {
            channel: 'job:created',
            correlationId: {
              $var: 'c1',
            },
            payload: {
              response: {
                jobId: 'job-1',
              },
            },
          },
        },
        {
          fetch: 'job:status-requested',
          payload: {
            jobId: 'job-1',
          },
          as: 's1',
        },
        {
          backend: 'emit',
          with: {
            channel: 'job:status-result',
            correlationId: {
              $var: 's1',
            },
            payload: {
              response: {
                jobId: 'job-1',
                type: 'mark',
                status: 'cancelled',
                userId: {
                  $var: 'client',
                },
                created: '2026-01-01T00:00:00.000Z',
                completedAt: '2026-01-01T00:00:05.000Z',
              },
            },
          },
        },
        {
          reaches: 'job',
          state: {
            status: 'failed',
            error: {
              code: 'job.cancelled',
            },
          },
        },
        {
          quiet: 300,
        },
      ],
    },
  },
  {
    file: 'conformance/sdk/live/job-created.json',
    json: {
      about:
        "a follower names its job before anything else of it: the queue's answer to job:create is its first event, ahead of a frame of the job that reached the client before the reply did",
      source: 'contract/JOBS.md § Following a job',
      tier: 'parity',
      steps: [
        {
          backend: 'listen',
          with: {
            channels: ['job:create'],
          },
        },
        {
          driver: 'open',
          with: {
            timing: {
              busRequestTimeoutMs: 5000,
              invalidationWindowMs: 100,
              reconnectMs: 50,
              lazyRemoveMs: 50,
              lingerMs: 50,
              jobSilenceMs: 60000,
              jobStatusPollMs: 60000,
            },
          },
        },
        {
          state: 'open',
        },
        {
          driver: 'markDelegate',
          with: {
            observer: 'job',
            resource: {
              $var: 'r1',
            },
            params: {
              motivation: 'highlighting',
            },
          },
        },
        {
          fetch: 'job:create',
          payload: {
            jobType: 'mark',
            resourceId: {
              $var: 'r1',
            },
            params: {
              motivation: 'highlighting',
            },
          },
          as: 'c1',
        },
        {
          backend: 'emit',
          with: {
            channel: 'job:report-progress',
            payload: {
              resourceId: {
                $var: 'r1',
              },
              jobId: 'job-1',
              jobType: 'mark',
              percentage: 10,
              progress: {
                percentage: 10,
              },
            },
          },
        },
        {
          backend: 'emit',
          with: {
            channel: 'job:created',
            correlationId: {
              $var: 'c1',
            },
            payload: {
              response: {
                jobId: 'job-1',
              },
            },
          },
        },
        {
          reaches: 'job',
          state: {
            status: 'ready',
            value: {
              kind: 'created',
              data: {
                jobId: 'job-1',
              },
            },
          },
        },
        {
          reaches: 'job',
          state: {
            status: 'ready',
            value: {
              kind: 'progress',
              data: {
                percentage: 10,
              },
            },
          },
        },
        {
          backend: 'emit',
          with: {
            channel: 'job:complete',
            payload: {
              resourceId: {
                $var: 'r1',
              },
              jobId: 'job-1',
              jobType: 'mark',
            },
          },
        },
        {
          reaches: 'job',
          state: {
            status: 'ready',
            value: {
              kind: 'complete',
              data: {
                _userId: {
                  $var: '_',
                },
                resourceId: {
                  $var: 'r1',
                },
                jobId: 'job-1',
                jobType: 'mark',
              },
            },
          },
        },
        {
          completes: 'job',
        },
        {
          quiet: 300,
        },
      ],
    },
  },
  {
    file: 'conformance/sdk/live/job-failed-unheard.json',
    json: {
      about:
        "a job that fails while nothing reaches the client that follows it: the follower, hearing nothing for jobSilenceMs, asks for the job's status, and a status of failed ends it as the frame would have, under the code every SDK reports it by and with the class the status states",
      source:
        'contract/JOBS.md § Following a job; definitions/tables/client/timing.ml jobSilenceMs, jobStatusPollMs; definitions/tables/errors/codes.ml job',
      tier: 'parity',
      steps: [
        {
          backend: 'listen',
          with: {
            channels: ['job:create', 'job:status-requested'],
          },
        },
        {
          driver: 'open',
          with: {
            timing: {
              busRequestTimeoutMs: 5000,
              invalidationWindowMs: 100,
              reconnectMs: 50,
              lazyRemoveMs: 50,
              lingerMs: 50,
              jobSilenceMs: 500,
              jobStatusPollMs: 60000,
            },
          },
        },
        {
          state: 'open',
        },
        {
          driver: 'markDelegate',
          with: {
            observer: 'job',
            resource: {
              $var: 'r1',
            },
            params: {
              motivation: 'highlighting',
            },
          },
        },
        {
          fetch: 'job:create',
          payload: {
            jobType: 'mark',
            resourceId: {
              $var: 'r1',
            },
            params: {
              motivation: 'highlighting',
            },
          },
          as: 'c1',
        },
        {
          backend: 'emit',
          with: {
            channel: 'job:created',
            correlationId: {
              $var: 'c1',
            },
            payload: {
              response: {
                jobId: 'job-1',
              },
            },
          },
        },
        {
          fetch: 'job:status-requested',
          payload: {
            jobId: 'job-1',
          },
          as: 's1',
        },
        {
          backend: 'emit',
          with: {
            channel: 'job:status-result',
            correlationId: {
              $var: 's1',
            },
            payload: {
              response: {
                jobId: 'job-1',
                type: 'mark',
                status: 'failed',
                userId: {
                  $var: 'client',
                },
                created: '2026-01-01T00:00:00.000Z',
                error: 'the worker gave up',
                failureClass: 'withheld',
              },
            },
          },
        },
        {
          reaches: 'job',
          state: {
            status: 'failed',
            error: {
              code: 'job.failed',
              failureClass: 'withheld',
            },
          },
        },
        {
          quiet: 300,
        },
      ],
    },
  },
  {
    file: 'conformance/sdk/live/job-failed.json',
    json: {
      about:
        "a job's failure reaches the client that follows it as a frame: one the queue will try again is a setback the follower reports and follows past, and it does not ask for the status of the attempt that died however long the next takes to begin; one that is final ends the follower as failed, under the code every SDK reports it by and with the class its worker gave it",
      source:
        'contract/JOBS.md § Following a job; definitions/tables/client/timing.ml jobSilenceMs; definitions/tables/errors/codes.ml job',
      tier: 'parity',
      steps: [
        {
          backend: 'listen',
          with: {
            channels: ['job:create', 'job:status-requested'],
          },
        },
        {
          driver: 'open',
          with: {
            timing: {
              busRequestTimeoutMs: 5000,
              invalidationWindowMs: 100,
              reconnectMs: 50,
              lazyRemoveMs: 50,
              lingerMs: 50,
              jobSilenceMs: 1000,
              jobStatusPollMs: 60000,
            },
          },
        },
        {
          state: 'open',
        },
        {
          driver: 'markDelegate',
          with: {
            observer: 'job',
            resource: {
              $var: 'r1',
            },
            params: {
              motivation: 'highlighting',
            },
          },
        },
        {
          fetch: 'job:create',
          payload: {
            jobType: 'mark',
            resourceId: {
              $var: 'r1',
            },
            params: {
              motivation: 'highlighting',
            },
          },
          as: 'c1',
        },
        {
          backend: 'emit',
          with: {
            channel: 'job:created',
            correlationId: {
              $var: 'c1',
            },
            payload: {
              response: {
                jobId: 'job-1',
              },
            },
          },
        },
        {
          backend: 'emit',
          with: {
            channel: 'job:fail',
            payload: {
              resourceId: {
                $var: 'r1',
              },
              jobId: 'job-1',
              jobType: 'mark',
              attempt: 1,
              error: 'the model did not answer',
              willRetry: true,
            },
          },
        },
        {
          reaches: 'job',
          state: {
            status: 'ready',
            value: {
              kind: 'failed',
              data: {
                _userId: {
                  $var: '_',
                },
                resourceId: {
                  $var: 'r1',
                },
                jobId: 'job-1',
                jobType: 'mark',
                attempt: 1,
                error: 'the model did not answer',
                willRetry: true,
              },
            },
          },
        },
        {
          quiet: 2000,
        },
        {
          backend: 'emit',
          with: {
            channel: 'job:fail',
            payload: {
              resourceId: {
                $var: 'r1',
              },
              jobId: 'job-1',
              jobType: 'mark',
              attempt: 2,
              error: 'the model did not answer',
              failureClass: 'deterministic',
              willRetry: false,
            },
          },
        },
        {
          reaches: 'job',
          state: {
            status: 'failed',
            error: {
              code: 'job.failed',
              failureClass: 'deterministic',
            },
          },
        },
        {
          quiet: 300,
        },
      ],
    },
  },
  {
    file: 'conformance/sdk/live/job-refused-completion.json',
    json: {
      about:
        "a job's completion that the follower's reading refuses is reported as a refusal and is not taken for the end, nor for word of the job: the follower, having heard nothing of the job for jobSilenceMs, asks for its status and reports the end the status states",
      source:
        'contract/JOBS.md § Following a job; definitions/tables/client/timing.ml jobSilenceMs, jobStatusPollMs; definitions/tables/bus/frame_cases.ml',
      tier: 'parity',
      steps: [
        {
          backend: 'listen',
          with: {
            channels: ['job:create', 'job:status-requested'],
          },
        },
        {
          driver: 'open',
          with: {
            timing: {
              busRequestTimeoutMs: 5000,
              invalidationWindowMs: 100,
              reconnectMs: 50,
              lazyRemoveMs: 50,
              lingerMs: 50,
              jobSilenceMs: 1500,
              jobStatusPollMs: 60000,
            },
          },
        },
        {
          state: 'open',
        },
        {
          driver: 'markDelegate',
          with: {
            observer: 'job',
            resource: {
              $var: 'r1',
            },
            params: {
              motivation: 'highlighting',
            },
          },
        },
        {
          fetch: 'job:create',
          payload: {
            jobType: 'mark',
            resourceId: {
              $var: 'r1',
            },
            params: {
              motivation: 'highlighting',
            },
          },
          as: 'c1',
        },
        {
          backend: 'emit',
          with: {
            channel: 'job:created',
            correlationId: {
              $var: 'c1',
            },
            payload: {
              response: {
                jobId: 'job-1',
              },
            },
          },
        },
        {
          reaches: 'job',
          state: {
            status: 'ready',
            value: {
              kind: 'created',
              data: {
                jobId: 'job-1',
              },
            },
          },
        },
        {
          backend: 'carry',
          with: {
            frame: {
              channel: 'job:complete',
              payload: {
                resourceId: {
                  $var: 'r1',
                },
                jobType: 'mark',
              },
            },
          },
        },
        {
          reaches: 'job',
          state: {
            status: 'ready',
            value: {
              kind: 'refused',
              data: {
                channel: 'job:complete',
                member: 'payload.jobId',
                reason: 'lacks',
              },
            },
          },
        },
        {
          fetch: 'job:status-requested',
          payload: {
            jobId: 'job-1',
          },
          as: 's1',
        },
        {
          backend: 'emit',
          with: {
            channel: 'job:status-result',
            correlationId: {
              $var: 's1',
            },
            payload: {
              response: {
                jobId: 'job-1',
                type: 'mark',
                status: 'complete',
                userId: {
                  $var: 'client',
                },
                created: '2026-01-01T00:00:00.000Z',
                result: {},
              },
            },
          },
        },
        {
          reaches: 'job',
          state: {
            status: 'ready',
            value: {
              kind: 'complete',
              data: {
                resourceId: {
                  $var: 'r1',
                },
                jobId: 'job-1',
                jobType: 'mark',
              },
            },
          },
        },
        {
          completes: 'job',
        },
        {
          quiet: 300,
        },
      ],
    },
  },
  {
    file: 'conformance/sdk/live/job-refused-progress.json',
    json: {
      about:
        "a frame of a job's lifecycle that the follower's reading refuses is reported, once the job has its id, as a refusal naming the channel, the member and the reason, and the follower goes on following: a later completion ends it",
      source:
        'contract/JOBS.md § Following a job; definitions/tables/bus/frame_cases.ml',
      tier: 'parity',
      steps: [
        {
          backend: 'listen',
          with: {
            channels: ['job:create'],
          },
        },
        {
          driver: 'open',
          with: {
            timing: {
              busRequestTimeoutMs: 5000,
              invalidationWindowMs: 100,
              reconnectMs: 50,
              lazyRemoveMs: 50,
              lingerMs: 50,
              jobSilenceMs: 60000,
              jobStatusPollMs: 60000,
            },
          },
        },
        {
          state: 'open',
        },
        {
          driver: 'markDelegate',
          with: {
            observer: 'job',
            resource: {
              $var: 'r1',
            },
            params: {
              motivation: 'highlighting',
            },
          },
        },
        {
          fetch: 'job:create',
          payload: {
            jobType: 'mark',
            resourceId: {
              $var: 'r1',
            },
            params: {
              motivation: 'highlighting',
            },
          },
          as: 'c1',
        },
        {
          backend: 'emit',
          with: {
            channel: 'job:created',
            correlationId: {
              $var: 'c1',
            },
            payload: {
              response: {
                jobId: 'job-1',
              },
            },
          },
        },
        {
          reaches: 'job',
          state: {
            status: 'ready',
            value: {
              kind: 'created',
              data: {
                jobId: 'job-1',
              },
            },
          },
        },
        {
          backend: 'carry',
          with: {
            frame: {
              channel: 'job:report-progress',
              payload: {
                resourceId: {
                  $var: 'r1',
                },
                jobType: 'mark',
                percentage: 10,
                progress: {
                  percentage: 10,
                },
              },
            },
          },
        },
        {
          reaches: 'job',
          state: {
            status: 'ready',
            value: {
              kind: 'refused',
              data: {
                channel: 'job:report-progress',
                member: 'payload.jobId',
                reason: 'lacks',
              },
            },
          },
        },
        {
          backend: 'emit',
          with: {
            channel: 'job:complete',
            payload: {
              resourceId: {
                $var: 'r1',
              },
              jobId: 'job-1',
              jobType: 'mark',
            },
          },
        },
        {
          reaches: 'job',
          state: {
            status: 'ready',
            value: {
              kind: 'complete',
              data: {
                _userId: {
                  $var: '_',
                },
                resourceId: {
                  $var: 'r1',
                },
                jobId: 'job-1',
                jobType: 'mark',
              },
            },
          },
        },
        {
          completes: 'job',
        },
        {
          quiet: 300,
        },
      ],
    },
  },
  {
    file: 'conformance/sdk/live/job-stalled.json',
    json: {
      about:
        'a generation that says nothing: its follower gives up on it once its stall deadline has passed with nothing heard, asks for that job to be cancelled, by its id and no other, and ends as stalled under the code every SDK reports it by; a frame of the job starts the deadline again, and the deadline the caller stated is not sent to the knowledge base',
      source:
        'contract/JOBS.md § Following a job; definitions/tables/errors/codes.ml job',
      tier: 'parity',
      steps: [
        {
          let: {
            params: {
              title: 'A summary',
              storageUri: 'file://a-summary.md',
              context: {
                focus: {
                  kind: 'resource',
                  resource: {
                    '@context': 'https://schema.org/',
                    '@id': 'res-one',
                    name: 'one',
                    representations: [],
                  },
                },
                graph: {
                  nodes: [],
                  edges: [],
                },
                metadata: {},
              },
            },
          },
        },
        {
          backend: 'listen',
          with: {
            channels: [
              'job:create',
              'job:status-requested',
              'job:cancel-requested',
            ],
          },
        },
        {
          driver: 'open',
          with: {
            timing: {
              busRequestTimeoutMs: 5000,
              invalidationWindowMs: 100,
              reconnectMs: 50,
              lazyRemoveMs: 50,
              lingerMs: 50,
              jobSilenceMs: 60000,
              jobStatusPollMs: 60000,
            },
          },
        },
        {
          state: 'open',
        },
        {
          driver: 'yieldDelegate',
          with: {
            observer: 'job',
            params: {
              $var: 'params',
            },
            stallDeadlineMs: 2000,
          },
        },
        {
          fetch: 'job:create',
          payload: {
            jobType: 'yield',
            params: {
              $var: 'params',
            },
          },
          as: 'c1',
        },
        {
          backend: 'emit',
          with: {
            channel: 'job:created',
            correlationId: {
              $var: 'c1',
            },
            payload: {
              response: {
                jobId: 'job-1',
              },
            },
          },
        },
        {
          quiet: 1200,
        },
        {
          backend: 'emit',
          with: {
            channel: 'job:report-progress',
            payload: {
              resourceId: 'res-one',
              jobId: 'job-1',
              jobType: 'yield',
              percentage: 10,
              progress: {
                percentage: 10,
              },
            },
          },
        },
        {
          reaches: 'job',
          state: {
            status: 'ready',
            value: {
              kind: 'progress',
              data: {
                percentage: 10,
              },
            },
          },
        },
        {
          quiet: 1200,
        },
        {
          fetch: 'job:cancel-requested',
          payload: {
            jobId: 'job-1',
          },
          as: 'k1',
        },
        {
          reaches: 'job',
          state: {
            status: 'failed',
            error: {
              code: 'job.stalled',
            },
          },
        },
        {
          backend: 'emit',
          with: {
            channel: 'job:cancel-ok',
            correlationId: {
              $var: 'k1',
            },
            payload: {
              response: {
                cancelled: true,
              },
            },
          },
        },
        {
          quiet: 300,
        },
      ],
    },
  },
  {
    file: 'conformance/sdk/live/keys-are-independent.json',
    json: {
      about:
        'one key failing leaves another untouched: each has its own requests, its own retry and its own state (B10)',
      source: 'contract/CACHE-SEMANTICS.md B10',
      tier: 'parity',
      steps: [
        {
          let: {
            two: {
              '@context': 'https://schema.org/',
              '@id': 'two',
              name: 'two',
              representations: [],
            },
          },
        },
        {
          backend: 'listen',
          with: {
            channels: [
              'browse:resource-requested',
              'browse:annotation-requested',
              'browse:events-requested',
              'gather:referenced-by-requested',
              'browse:resources-requested',
              'browse:entity-types-requested',
              'browse:tag-schemas-requested',
            ],
          },
        },
        {
          driver: 'open',
          with: {
            timing: {
              busRequestTimeoutMs: 5000,
              invalidationWindowMs: 100,
              reconnectMs: 50,
              lazyRemoveMs: 50,
              lingerMs: 50,
            },
          },
        },
        {
          state: 'open',
        },
        {
          observe: {
            query: 'resource',
            resource: {
              $var: 'r1',
            },
          },
          as: 'a',
        },
        {
          fetch: 'browse:resource-requested',
          payload: {
            resourceId: {
              $var: 'r1',
            },
          },
          as: 'f1',
        },
        {
          observe: {
            query: 'resource',
            resource: {
              $var: 'r2',
            },
          },
          as: 'b',
        },
        {
          fetch: 'browse:resource-requested',
          payload: {
            resourceId: {
              $var: 'r2',
            },
          },
          as: 'g1',
        },
        {
          backend: 'emit',
          with: {
            channel: 'browse:resource-failed',
            correlationId: {
              $var: 'f1',
            },
            payload: {
              message: 'it went wrong',
            },
          },
        },
        {
          fetch: 'browse:resource-requested',
          payload: {
            resourceId: {
              $var: 'r1',
            },
          },
          as: 'f2',
        },
        {
          backend: 'emit',
          with: {
            channel: 'browse:resource-failed',
            correlationId: {
              $var: 'f2',
            },
            payload: {
              message: 'it went wrong',
            },
          },
        },
        {
          reaches: 'a',
          state: {
            status: 'failed',
            error: {
              code: 'bus.rejected',
            },
          },
        },
        {
          holds: 'b',
          state: {
            status: 'pending',
          },
        },
        {
          backend: 'emit',
          with: {
            channel: 'browse:resource-result',
            correlationId: {
              $var: 'g1',
            },
            payload: {
              response: {
                resource: {
                  $var: 'two',
                },
                lastSequence: 1,
              },
            },
          },
        },
        {
          reaches: 'b',
          state: {
            status: 'ready',
            value: {
              $var: 'two',
            },
          },
        },
        {
          holds: 'a',
          state: {
            status: 'failed',
            error: {
              code: 'bus.rejected',
            },
          },
        },
        {
          quiet: 300,
        },
      ],
    },
  },
  {
    file: 'conformance/sdk/live/missed-while-down.json',
    json: {
      about:
        "what every client hears is lost while the stream is down, so a client whose stream reopens after a drop asks again for what those events feed and it holds: its lists of resources, the resources themselves, the entity types and the tag schemas. What a scope's own events feed it does not ask for, and a stream handed over for a changed subscription costs no request at all (B13)",
      source:
        'contract/CACHE-SEMANTICS.md B13; definitions/tables/client/refresh.ml reopened',
      tier: 'parity',
      steps: [
        {
          let: {
            one: {
              '@context': 'https://schema.org/',
              '@id': 'one',
              name: 'one',
              representations: [],
            },
            two: {
              '@context': 'https://schema.org/',
              '@id': 'two',
              name: 'two',
              representations: [],
            },
          },
        },
        {
          backend: 'listen',
          with: {
            channels: [
              'browse:resource-requested',
              'browse:annotation-requested',
              'browse:events-requested',
              'gather:referenced-by-requested',
              'browse:resources-requested',
              'browse:entity-types-requested',
              'browse:tag-schemas-requested',
            ],
          },
        },
        {
          driver: 'open',
          with: {
            timing: {
              busRequestTimeoutMs: 5000,
              invalidationWindowMs: 100,
              reconnectMs: 50,
              lazyRemoveMs: 50,
              lingerMs: 50,
            },
          },
        },
        {
          state: 'open',
        },
        {
          observe: {
            query: 'resources',
          },
          as: 'list',
        },
        {
          fetch: 'browse:resources-requested',
          payload: {},
          as: 'f1',
        },
        {
          backend: 'emit',
          with: {
            channel: 'browse:resources-result',
            correlationId: {
              $var: 'f1',
            },
            payload: {
              response: {
                resources: [],
                total: 0,
                offset: 0,
                limit: 100,
              },
            },
          },
        },
        {
          reaches: 'list',
          state: {
            status: 'ready',
            value: {
              resources: [],
              total: 0,
              offset: 0,
              limit: 100,
            },
          },
        },
        {
          observe: {
            query: 'entityTypes',
          },
          as: 'types',
        },
        {
          fetch: 'browse:entity-types-requested',
          as: 'f2',
        },
        {
          backend: 'emit',
          with: {
            channel: 'browse:entity-types-result',
            correlationId: {
              $var: 'f2',
            },
            payload: {
              response: {
                entityTypes: ['Person'],
              },
            },
          },
        },
        {
          reaches: 'types',
          state: {
            status: 'ready',
            value: ['Person'],
          },
        },
        {
          observe: {
            query: 'tagSchemas',
          },
          as: 'schemas',
        },
        {
          fetch: 'browse:tag-schemas-requested',
          as: 'f3',
        },
        {
          backend: 'emit',
          with: {
            channel: 'browse:tag-schemas-result',
            correlationId: {
              $var: 'f3',
            },
            payload: {
              response: {
                tagSchemas: [],
              },
            },
          },
        },
        {
          reaches: 'schemas',
          state: {
            status: 'ready',
            value: [],
          },
        },
        {
          observe: {
            query: 'resource',
            resource: {
              $var: 'r1',
            },
          },
          as: 'res',
        },
        {
          fetch: 'browse:resource-requested',
          payload: {
            resourceId: {
              $var: 'r1',
            },
          },
          as: 'f4',
        },
        {
          backend: 'emit',
          with: {
            channel: 'browse:resource-result',
            correlationId: {
              $var: 'f4',
            },
            payload: {
              response: {
                resource: {
                  $var: 'one',
                },
                lastSequence: 1,
              },
            },
          },
        },
        {
          reaches: 'res',
          state: {
            status: 'ready',
            value: {
              $var: 'one',
            },
          },
        },
        {
          observe: {
            query: 'events',
            resource: {
              $var: 'r1',
            },
          },
          as: 'marks',
        },
        {
          fetch: 'browse:events-requested',
          payload: {
            resourceId: {
              $var: 'r1',
            },
          },
          as: 'f5',
        },
        {
          backend: 'emit',
          with: {
            channel: 'browse:events-result',
            correlationId: {
              $var: 'f5',
            },
            payload: {
              response: {
                events: [],
                total: 0,
                resourceId: {
                  $var: 'r1',
                },
              },
            },
          },
        },
        {
          reaches: 'marks',
          state: {
            status: 'ready',
            value: [],
          },
        },
        {
          scopes: [
            {
              $var: 'r1',
            },
          ],
        },
        {
          backend: 'down',
        },
        {
          state: 'reconnecting',
        },
        {
          backend: 'record',
          with: {
            resource: {
              $var: 'r2',
            },
            channel: 'yield:created',
            sequence: 1,
            live: true,
            unscoped: true,
          },
        },
        {
          backend: 'record',
          with: {
            resource: {
              $var: 'r2',
            },
            channel: 'frame:entity-type-added',
            sequence: 2,
            live: true,
            unscoped: true,
          },
        },
        {
          backend: 'up',
        },
        {
          state: 'open',
        },
        {
          fetches: [
            {
              fetch: 'browse:resources-requested',
              payload: {},
              as: 'g1',
            },
            {
              fetch: 'browse:entity-types-requested',
              as: 'g2',
            },
            {
              fetch: 'browse:tag-schemas-requested',
              as: 'g3',
            },
            {
              fetch: 'browse:resource-requested',
              payload: {
                resourceId: {
                  $var: 'r1',
                },
              },
              as: 'g4',
            },
          ],
        },
        {
          backend: 'emit',
          with: {
            channel: 'browse:resources-result',
            correlationId: {
              $var: 'g1',
            },
            payload: {
              response: {
                resources: [
                  {
                    $var: 'two',
                  },
                ],
                total: 1,
                offset: 0,
                limit: 100,
              },
            },
          },
        },
        {
          backend: 'emit',
          with: {
            channel: 'browse:entity-types-result',
            correlationId: {
              $var: 'g2',
            },
            payload: {
              response: {
                entityTypes: ['Person', 'Place'],
              },
            },
          },
        },
        {
          backend: 'emit',
          with: {
            channel: 'browse:tag-schemas-result',
            correlationId: {
              $var: 'g3',
            },
            payload: {
              response: {
                tagSchemas: [],
              },
            },
          },
        },
        {
          backend: 'emit',
          with: {
            channel: 'browse:resource-result',
            correlationId: {
              $var: 'g4',
            },
            payload: {
              response: {
                resource: {
                  $var: 'one',
                },
                lastSequence: 1,
              },
            },
          },
        },
        {
          reaches: 'list',
          state: {
            status: 'ready',
            value: {
              resources: [
                {
                  $var: 'two',
                },
              ],
              total: 1,
              offset: 0,
              limit: 100,
            },
          },
        },
        {
          reaches: 'types',
          state: {
            status: 'ready',
            value: ['Person', 'Place'],
          },
        },
        {
          scopes: [
            {
              $var: 'r1',
            },
          ],
        },
        {
          quiet: 400,
        },
        {
          observe: {
            query: 'events',
            resource: {
              $var: 'r2',
            },
          },
          as: 'others',
        },
        {
          fetch: 'browse:events-requested',
          payload: {
            resourceId: {
              $var: 'r2',
            },
          },
          as: 'h1',
        },
        {
          backend: 'emit',
          with: {
            channel: 'browse:events-result',
            correlationId: {
              $var: 'h1',
            },
            payload: {
              response: {
                events: [],
                total: 0,
                resourceId: {
                  $var: 'r2',
                },
              },
            },
          },
        },
        {
          reaches: 'others',
          state: {
            status: 'ready',
            value: [],
          },
        },
        {
          scopes: [
            {
              $var: 'r1',
            },
            {
              $var: 'r2',
            },
          ],
        },
        {
          quiet: 400,
        },
        {
          holds: 'marks',
          state: {
            status: 'ready',
            value: [],
          },
        },
      ],
    },
  },
  {
    file: 'conformance/sdk/live/patch-while-fetching.json',
    json: {
      about:
        "an event that carries an annotation, heard while its resource's annotation list is first asked for, is patched into what that request answers: neither the answer nor the event is lost, and nothing more is asked (B13b)",
      source:
        'contract/CACHE-SEMANTICS.md B13b; definitions/tables/client/refresh.ml mark:body-updated',
      tier: 'parity',
      steps: [
        {
          let: {
            original: {
              '@context': 'http://www.w3.org/ns/anno.jsonld',
              type: 'Annotation',
              id: {
                $var: 'a1',
              },
              motivation: 'highlighting',
              target: {
                source: {
                  $var: 'r1',
                },
              },
              created: '2026-01-01T00:00:00.000Z',
            },
            updated: {
              '@context': 'http://www.w3.org/ns/anno.jsonld',
              type: 'Annotation',
              id: {
                $var: 'a1',
              },
              motivation: 'commenting',
              target: {
                source: {
                  $var: 'r1',
                },
              },
              created: '2026-01-01T00:00:00.000Z',
            },
            added: {
              '@context': 'http://www.w3.org/ns/anno.jsonld',
              type: 'Annotation',
              id: {
                $var: 'a2',
              },
              motivation: 'highlighting',
              target: {
                source: {
                  $var: 'r1',
                },
              },
              created: '2026-01-01T00:00:00.000Z',
            },
          },
        },
        {
          backend: 'listen',
          with: {
            channels: [
              'browse:resource-requested',
              'browse:annotation-requested',
              'browse:events-requested',
              'gather:referenced-by-requested',
              'browse:resources-requested',
              'browse:entity-types-requested',
              'browse:tag-schemas-requested',
            ],
          },
        },
        {
          backend: 'annotations',
          with: {
            resource: {
              $var: 'r1',
            },
            annotations: {
              annotations: [
                {
                  $var: 'original',
                },
              ],
              total: 1,
            },
          },
        },
        {
          driver: 'open',
          with: {
            timing: {
              busRequestTimeoutMs: 5000,
              invalidationWindowMs: 100,
              reconnectMs: 50,
              lazyRemoveMs: 50,
              lingerMs: 50,
            },
          },
        },
        {
          state: 'open',
        },
        {
          observe: {
            query: 'annotation',
            resource: {
              $var: 'r1',
            },
            annotation: {
              $var: 'a1',
            },
          },
          as: 'mark',
        },
        {
          fetch: 'browse:annotation-requested',
          payload: {
            resourceId: {
              $var: 'r1',
            },
            annotationId: {
              $var: 'a1',
            },
          },
          as: 'd1',
        },
        {
          backend: 'emit',
          with: {
            channel: 'browse:annotation-result',
            correlationId: {
              $var: 'd1',
            },
            payload: {
              response: {
                annotation: {
                  $var: 'original',
                },
                resource: null,
                resolvedResource: null,
              },
            },
          },
        },
        {
          reaches: 'mark',
          state: {
            status: 'ready',
            value: {
              $var: 'original',
            },
          },
        },
        {
          backend: 'hold',
          with: {
            wire: 'GET /resources/{id}/annotations',
          },
        },
        {
          observe: {
            query: 'annotations',
            resource: {
              $var: 'r1',
            },
          },
          as: 'marks',
        },
        {
          holds: 'marks',
          state: {
            status: 'pending',
          },
        },
        {
          scopes: [
            {
              $var: 'r1',
            },
          ],
        },
        {
          backend: 'annotations',
          with: {
            resource: {
              $var: 'r1',
            },
            annotations: {
              annotations: [
                {
                  $var: 'original',
                },
                {
                  $var: 'added',
                },
              ],
              total: 2,
            },
          },
        },
        {
          backend: 'record',
          with: {
            resource: {
              $var: 'r1',
            },
            channel: 'mark:body-updated',
            sequence: 1,
            live: true,
            payload: {
              annotationId: {
                $var: 'a1',
              },
              operations: [],
            },
            enriched: {
              annotation: {
                $var: 'updated',
              },
            },
          },
        },
        {
          reaches: 'mark',
          state: {
            status: 'ready',
            value: {
              $var: 'updated',
            },
          },
        },
        {
          backend: 'release',
        },
        {
          fetch: 'GET /resources/{id}/annotations',
          params: {
            id: {
              $var: 'r1',
            },
          },
        },
        {
          reaches: 'marks',
          state: {
            status: 'ready',
            value: [
              {
                $var: 'updated',
              },
              {
                $var: 'added',
              },
            ],
          },
        },
        {
          quiet: 300,
        },
        {
          holds: 'marks',
          state: {
            status: 'ready',
            value: [
              {
                $var: 'updated',
              },
              {
                $var: 'added',
              },
            ],
          },
        },
      ],
    },
  },
  {
    file: 'conformance/sdk/live/reconnect.json',
    json: {
      about:
        "a stream that drops and reopens costs no request for what a scope's own events feed: they are replayed from where the client left off, and what it observes keeps its value (B13)",
      source: 'contract/CACHE-SEMANTICS.md B13',
      tier: 'parity',
      steps: [
        {
          backend: 'listen',
          with: {
            channels: [
              'browse:resource-requested',
              'browse:annotation-requested',
              'browse:events-requested',
              'gather:referenced-by-requested',
              'browse:resources-requested',
              'browse:entity-types-requested',
              'browse:tag-schemas-requested',
            ],
          },
        },
        {
          driver: 'open',
          with: {
            timing: {
              busRequestTimeoutMs: 5000,
              invalidationWindowMs: 100,
              reconnectMs: 50,
              lazyRemoveMs: 50,
              lingerMs: 50,
            },
          },
        },
        {
          state: 'open',
        },
        {
          observe: {
            query: 'events',
            resource: {
              $var: 'r1',
            },
          },
          as: 'a',
        },
        {
          fetch: 'browse:events-requested',
          payload: {
            resourceId: {
              $var: 'r1',
            },
          },
          as: 'f1',
        },
        {
          backend: 'emit',
          with: {
            channel: 'browse:events-result',
            correlationId: {
              $var: 'f1',
            },
            payload: {
              response: {
                events: [],
                total: 0,
                resourceId: {
                  $var: 'r1',
                },
              },
            },
          },
        },
        {
          reaches: 'a',
          state: {
            status: 'ready',
            value: [],
          },
        },
        {
          scopes: [
            {
              $var: 'r1',
            },
          ],
        },
        {
          backend: 'cut',
        },
        {
          state: 'reconnecting',
        },
        {
          state: 'open',
        },
        {
          scopes: [
            {
              $var: 'r1',
            },
          ],
        },
        {
          quiet: 400,
        },
        {
          holds: 'a',
          state: {
            status: 'ready',
            value: [],
          },
        },
      ],
    },
  },
  {
    file: 'conformance/sdk/live/refresh-failure-keeps-value.json',
    json: {
      about:
        'a refresh that fails, and fails again on its one retry, leaves the observer holding the value it had: a key with a value is never failed (B6, B14)',
      source: 'contract/CACHE-SEMANTICS.md B6, B14',
      tier: 'parity',
      steps: [
        {
          backend: 'listen',
          with: {
            channels: [
              'browse:resource-requested',
              'browse:annotation-requested',
              'browse:events-requested',
              'gather:referenced-by-requested',
              'browse:resources-requested',
              'browse:entity-types-requested',
              'browse:tag-schemas-requested',
            ],
          },
        },
        {
          driver: 'open',
          with: {
            timing: {
              busRequestTimeoutMs: 5000,
              invalidationWindowMs: 100,
              reconnectMs: 50,
              lazyRemoveMs: 50,
              lingerMs: 50,
            },
          },
        },
        {
          state: 'open',
        },
        {
          observe: {
            query: 'events',
            resource: {
              $var: 'r1',
            },
          },
          as: 'a',
        },
        {
          fetch: 'browse:events-requested',
          payload: {
            resourceId: {
              $var: 'r1',
            },
          },
          as: 'f1',
        },
        {
          backend: 'emit',
          with: {
            channel: 'browse:events-result',
            correlationId: {
              $var: 'f1',
            },
            payload: {
              response: {
                events: [],
                total: 0,
                resourceId: {
                  $var: 'r1',
                },
              },
            },
          },
        },
        {
          reaches: 'a',
          state: {
            status: 'ready',
            value: [],
          },
        },
        {
          scopes: [
            {
              $var: 'r1',
            },
          ],
        },
        {
          backend: 'record',
          with: {
            resource: {
              $var: 'r1',
            },
            channel: 'mark:added',
            sequence: 1,
            live: true,
          },
        },
        {
          fetch: 'browse:events-requested',
          payload: {
            resourceId: {
              $var: 'r1',
            },
          },
          as: 'f2',
        },
        {
          backend: 'emit',
          with: {
            channel: 'browse:events-failed',
            correlationId: {
              $var: 'f2',
            },
            payload: {
              message: 'it went wrong',
            },
          },
        },
        {
          fetch: 'browse:events-requested',
          payload: {
            resourceId: {
              $var: 'r1',
            },
          },
          as: 'f3',
        },
        {
          backend: 'emit',
          with: {
            channel: 'browse:events-failed',
            correlationId: {
              $var: 'f3',
            },
            payload: {
              message: 'it went wrong',
            },
          },
        },
        {
          quiet: 300,
        },
        {
          holds: 'a',
          state: {
            status: 'ready',
            value: [],
          },
        },
      ],
    },
  },
  {
    file: 'conformance/sdk/live/rehydration.json',
    json: {
      about:
        'a client that persists its cache gives a returning observer the value it had at once, never pending, and asks once more to make sure of it (B17, B18)',
      source: 'contract/CACHE-SEMANTICS.md B17, B18',
      tier: 'parity',
      steps: [
        {
          let: {
            one: {
              '@context': 'https://schema.org/',
              '@id': 'one',
              name: 'one',
              representations: [],
            },
            two: {
              '@context': 'https://schema.org/',
              '@id': 'two',
              name: 'two',
              representations: [],
            },
          },
        },
        {
          backend: 'listen',
          with: {
            channels: [
              'browse:resource-requested',
              'browse:annotation-requested',
              'browse:events-requested',
              'gather:referenced-by-requested',
              'browse:resources-requested',
              'browse:entity-types-requested',
              'browse:tag-schemas-requested',
            ],
          },
        },
        {
          driver: 'open',
          with: {
            timing: {
              busRequestTimeoutMs: 5000,
              invalidationWindowMs: 100,
              reconnectMs: 50,
              lazyRemoveMs: 50,
              lingerMs: 50,
            },
            persist: true,
          },
        },
        {
          state: 'open',
        },
        {
          observe: {
            query: 'resource',
            resource: {
              $var: 'r1',
            },
          },
          as: 'a',
        },
        {
          fetch: 'browse:resource-requested',
          payload: {
            resourceId: {
              $var: 'r1',
            },
          },
          as: 'f1',
        },
        {
          backend: 'emit',
          with: {
            channel: 'browse:resource-result',
            correlationId: {
              $var: 'f1',
            },
            payload: {
              response: {
                resource: {
                  $var: 'one',
                },
                lastSequence: 1,
              },
            },
          },
        },
        {
          reaches: 'a',
          state: {
            status: 'ready',
            value: {
              $var: 'one',
            },
          },
        },
        {
          driver: 'close',
        },
        {
          completes: 'a',
        },
        {
          state: 'closed',
        },
        {
          driver: 'open',
          with: {
            timing: {
              busRequestTimeoutMs: 5000,
              invalidationWindowMs: 100,
              reconnectMs: 50,
              lazyRemoveMs: 50,
              lingerMs: 50,
            },
            persist: true,
          },
        },
        {
          state: 'open',
        },
        {
          observe: {
            query: 'resource',
            resource: {
              $var: 'r1',
            },
          },
          as: 'b',
        },
        {
          fetch: 'browse:resource-requested',
          payload: {
            resourceId: {
              $var: 'r1',
            },
          },
          as: 'f2',
        },
        {
          holds: 'b',
          state: {
            status: 'ready',
            value: {
              $var: 'one',
            },
          },
        },
        {
          backend: 'emit',
          with: {
            channel: 'browse:resource-result',
            correlationId: {
              $var: 'f2',
            },
            payload: {
              response: {
                resource: {
                  $var: 'two',
                },
                lastSequence: 1,
              },
            },
          },
        },
        {
          reaches: 'b',
          state: {
            status: 'ready',
            value: {
              $var: 'two',
            },
          },
        },
        {
          quiet: 300,
        },
      ],
    },
  },
  {
    file: 'conformance/sdk/live/removed.json',
    json: {
      about:
        'an event saying an annotation is gone ends it: its observer is told it is not found, with no request made; an observer arriving later asks, and the service tells every observer the same (B13a)',
      source:
        'contract/CACHE-SEMANTICS.md B13a; definitions/tables/client/refresh.ml mark:removed',
      tier: 'parity',
      steps: [
        {
          backend: 'listen',
          with: {
            channels: [
              'browse:resource-requested',
              'browse:annotation-requested',
              'browse:events-requested',
              'gather:referenced-by-requested',
              'browse:resources-requested',
              'browse:entity-types-requested',
              'browse:tag-schemas-requested',
            ],
          },
        },
        {
          driver: 'open',
          with: {
            timing: {
              busRequestTimeoutMs: 5000,
              invalidationWindowMs: 100,
              reconnectMs: 50,
              lazyRemoveMs: 50,
              lingerMs: 50,
            },
          },
        },
        {
          state: 'open',
        },
        {
          observe: {
            query: 'annotation',
            resource: {
              $var: 'r1',
            },
            annotation: {
              $var: 'a1',
            },
          },
          as: 'a',
        },
        {
          fetch: 'browse:annotation-requested',
          payload: {
            resourceId: {
              $var: 'r1',
            },
            annotationId: {
              $var: 'a1',
            },
          },
          as: 'd1',
        },
        {
          backend: 'emit',
          with: {
            channel: 'browse:annotation-result',
            correlationId: {
              $var: 'd1',
            },
            payload: {
              response: {
                annotation: {
                  '@context': 'http://www.w3.org/ns/anno.jsonld',
                  type: 'Annotation',
                  id: {
                    $var: 'a1',
                  },
                  motivation: 'highlighting',
                  target: {
                    source: {
                      $var: 'r1',
                    },
                  },
                  created: '2026-01-01T00:00:00.000Z',
                },
                resource: null,
                resolvedResource: null,
              },
            },
          },
        },
        {
          reaches: 'a',
          state: {
            status: 'ready',
            value: {
              '@context': 'http://www.w3.org/ns/anno.jsonld',
              type: 'Annotation',
              id: {
                $var: 'a1',
              },
              motivation: 'highlighting',
              target: {
                source: {
                  $var: 'r1',
                },
              },
              created: '2026-01-01T00:00:00.000Z',
            },
          },
        },
        {
          scopes: [
            {
              $var: 'r1',
            },
          ],
        },
        {
          backend: 'record',
          with: {
            resource: {
              $var: 'r1',
            },
            channel: 'mark:removed',
            sequence: 1,
            live: true,
            payload: {
              annotationId: {
                $var: 'a1',
              },
            },
          },
        },
        {
          reaches: 'a',
          state: {
            status: 'failed',
            error: {
              code: 'bus.not-found',
            },
          },
        },
        {
          quiet: 300,
        },
        {
          observe: {
            query: 'annotation',
            resource: {
              $var: 'r1',
            },
            annotation: {
              $var: 'a1',
            },
          },
          as: 'b',
        },
        {
          reaches: 'a',
          state: {
            status: 'pending',
          },
        },
        {
          fetch: 'browse:annotation-requested',
          payload: {
            resourceId: {
              $var: 'r1',
            },
            annotationId: {
              $var: 'a1',
            },
          },
          as: 'd2',
        },
        {
          backend: 'emit',
          with: {
            channel: 'browse:annotation-failed',
            correlationId: {
              $var: 'd2',
            },
            payload: {
              message: 'no such annotation',
              code: 'not-found',
            },
          },
        },
        {
          fetch: 'browse:annotation-requested',
          payload: {
            resourceId: {
              $var: 'r1',
            },
            annotationId: {
              $var: 'a1',
            },
          },
          as: 'd3',
        },
        {
          backend: 'emit',
          with: {
            channel: 'browse:annotation-failed',
            correlationId: {
              $var: 'd3',
            },
            payload: {
              message: 'no such annotation',
              code: 'not-found',
            },
          },
        },
        {
          reaches: 'a',
          state: {
            status: 'failed',
            error: {
              code: 'bus.not-found',
            },
          },
        },
        {
          reaches: 'b',
          state: {
            status: 'failed',
            error: {
              code: 'bus.not-found',
            },
          },
        },
        {
          quiet: 300,
        },
      ],
    },
  },
  {
    file: 'conformance/sdk/live/retry-once.json',
    json: {
      about:
        'a request that fails is made once more, and no more; the observer waits through both and sees the value the second is answered with (B14)',
      source: 'contract/CACHE-SEMANTICS.md B14',
      tier: 'fleet',
      steps: [
        {
          let: {
            one: {
              '@context': 'https://schema.org/',
              '@id': 'one',
              name: 'one',
              representations: [],
            },
          },
        },
        {
          backend: 'listen',
          with: {
            channels: [
              'browse:resource-requested',
              'browse:annotation-requested',
              'browse:events-requested',
              'gather:referenced-by-requested',
              'browse:resources-requested',
              'browse:entity-types-requested',
              'browse:tag-schemas-requested',
            ],
          },
        },
        {
          driver: 'open',
          with: {
            timing: {
              busRequestTimeoutMs: 5000,
              invalidationWindowMs: 100,
              reconnectMs: 50,
              lazyRemoveMs: 50,
              lingerMs: 50,
            },
          },
        },
        {
          state: 'open',
        },
        {
          observe: {
            query: 'resource',
            resource: {
              $var: 'r1',
            },
          },
          as: 'a',
        },
        {
          fetch: 'browse:resource-requested',
          payload: {
            resourceId: {
              $var: 'r1',
            },
          },
          as: 'f1',
        },
        {
          backend: 'emit',
          with: {
            channel: 'browse:resource-failed',
            correlationId: {
              $var: 'f1',
            },
            payload: {
              message: 'it went wrong',
            },
          },
        },
        {
          fetch: 'browse:resource-requested',
          payload: {
            resourceId: {
              $var: 'r1',
            },
          },
          as: 'f2',
        },
        {
          holds: 'a',
          state: {
            status: 'pending',
          },
        },
        {
          backend: 'emit',
          with: {
            channel: 'browse:resource-result',
            correlationId: {
              $var: 'f2',
            },
            payload: {
              response: {
                resource: {
                  $var: 'one',
                },
                lastSequence: 1,
              },
            },
          },
        },
        {
          reaches: 'a',
          state: {
            status: 'ready',
            value: {
              $var: 'one',
            },
          },
        },
        {
          quiet: 300,
        },
      ],
    },
  },
  {
    file: 'conformance/sdk/live/scope-by-observation.json',
    json: {
      about:
        "a resource's scope is on the stream while anything of that resource is observed: it joins with the first observer, stays while one remains, and leaves with the last",
      source:
        'contract/CACHE-SEMANTICS.md § Bus-event-driven invalidation; contract/TRANSPORT-CONTRACT.md § Scopes',
      tier: 'fleet',
      steps: [
        {
          let: {
            one: {
              '@context': 'https://schema.org/',
              '@id': 'one',
              name: 'one',
              representations: [],
            },
            two: {
              '@context': 'https://schema.org/',
              '@id': 'two',
              name: 'two',
              representations: [],
            },
          },
        },
        {
          backend: 'listen',
          with: {
            channels: [
              'browse:resource-requested',
              'browse:annotation-requested',
              'browse:events-requested',
              'gather:referenced-by-requested',
              'browse:resources-requested',
              'browse:entity-types-requested',
              'browse:tag-schemas-requested',
            ],
          },
        },
        {
          driver: 'open',
          with: {
            timing: {
              busRequestTimeoutMs: 5000,
              invalidationWindowMs: 100,
              reconnectMs: 50,
              lazyRemoveMs: 50,
              lingerMs: 50,
            },
          },
        },
        {
          state: 'open',
        },
        {
          observe: {
            query: 'resource',
            resource: {
              $var: 'r1',
            },
          },
          as: 'a',
        },
        {
          fetch: 'browse:resource-requested',
          payload: {
            resourceId: {
              $var: 'r1',
            },
          },
          as: 'f1',
        },
        {
          backend: 'emit',
          with: {
            channel: 'browse:resource-result',
            correlationId: {
              $var: 'f1',
            },
            payload: {
              response: {
                resource: {
                  $var: 'one',
                },
                lastSequence: 1,
              },
            },
          },
        },
        {
          scopes: [
            {
              $var: 'r1',
            },
          ],
        },
        {
          observe: {
            query: 'events',
            resource: {
              $var: 'r1',
            },
          },
          as: 'b',
        },
        {
          fetch: 'browse:events-requested',
          payload: {
            resourceId: {
              $var: 'r1',
            },
          },
          as: 'f2',
        },
        {
          backend: 'emit',
          with: {
            channel: 'browse:events-result',
            correlationId: {
              $var: 'f2',
            },
            payload: {
              response: {
                events: [],
                total: 0,
                resourceId: {
                  $var: 'r1',
                },
              },
            },
          },
        },
        {
          reaches: 'b',
          state: {
            status: 'ready',
            value: [],
          },
        },
        {
          leave: 'a',
        },
        {
          observe: {
            query: 'resource',
            resource: {
              $var: 'r2',
            },
          },
          as: 'c',
        },
        {
          fetch: 'browse:resource-requested',
          payload: {
            resourceId: {
              $var: 'r2',
            },
          },
          as: 'f3',
        },
        {
          backend: 'emit',
          with: {
            channel: 'browse:resource-result',
            correlationId: {
              $var: 'f3',
            },
            payload: {
              response: {
                resource: {
                  $var: 'two',
                },
                lastSequence: 1,
              },
            },
          },
        },
        {
          scopes: [
            {
              $var: 'r1',
            },
            {
              $var: 'r2',
            },
          ],
        },
        {
          leave: 'b',
        },
        {
          scopes: [
            {
              $var: 'r2',
            },
          ],
        },
        {
          leave: 'c',
        },
        {
          scopes: [],
        },
      ],
    },
  },
  {
    file: 'conformance/sdk/live/second-observation.json',
    json: {
      about:
        'an observer arriving at a key that has its value is given it at once, and costs no request (B2)',
      source: 'contract/CACHE-SEMANTICS.md B2',
      tier: 'parity',
      steps: [
        {
          let: {
            one: {
              '@context': 'https://schema.org/',
              '@id': 'one',
              name: 'one',
              representations: [],
            },
          },
        },
        {
          backend: 'listen',
          with: {
            channels: [
              'browse:resource-requested',
              'browse:annotation-requested',
              'browse:events-requested',
              'gather:referenced-by-requested',
              'browse:resources-requested',
              'browse:entity-types-requested',
              'browse:tag-schemas-requested',
            ],
          },
        },
        {
          driver: 'open',
          with: {
            timing: {
              busRequestTimeoutMs: 5000,
              invalidationWindowMs: 100,
              reconnectMs: 50,
              lazyRemoveMs: 50,
              lingerMs: 50,
            },
          },
        },
        {
          state: 'open',
        },
        {
          observe: {
            query: 'resource',
            resource: {
              $var: 'r1',
            },
          },
          as: 'a',
        },
        {
          fetch: 'browse:resource-requested',
          payload: {
            resourceId: {
              $var: 'r1',
            },
          },
          as: 'f1',
        },
        {
          backend: 'emit',
          with: {
            channel: 'browse:resource-result',
            correlationId: {
              $var: 'f1',
            },
            payload: {
              response: {
                resource: {
                  $var: 'one',
                },
                lastSequence: 1,
              },
            },
          },
        },
        {
          reaches: 'a',
          state: {
            status: 'ready',
            value: {
              $var: 'one',
            },
          },
        },
        {
          observe: {
            query: 'resource',
            resource: {
              $var: 'r1',
            },
          },
          as: 'b',
        },
        {
          holds: 'b',
          state: {
            status: 'ready',
            value: {
              $var: 'one',
            },
          },
        },
        {
          quiet: 300,
        },
      ],
    },
  },
  {
    file: 'conformance/sdk/live/write-while-fetching.json',
    json: {
      about:
        "an event that carries an annotation writes it while the annotation's first request is unanswered, and that request is let go of: its answer, coming later, is not written, and nothing more is asked (B13b, B9)",
      source:
        'contract/CACHE-SEMANTICS.md B13b; definitions/tables/client/refresh.ml mark:body-updated',
      tier: 'parity',
      steps: [
        {
          backend: 'listen',
          with: {
            channels: [
              'browse:resource-requested',
              'browse:annotation-requested',
              'browse:events-requested',
              'gather:referenced-by-requested',
              'browse:resources-requested',
              'browse:entity-types-requested',
              'browse:tag-schemas-requested',
            ],
          },
        },
        {
          driver: 'open',
          with: {
            timing: {
              busRequestTimeoutMs: 5000,
              invalidationWindowMs: 100,
              reconnectMs: 50,
              lazyRemoveMs: 50,
              lingerMs: 50,
            },
          },
        },
        {
          state: 'open',
        },
        {
          observe: {
            query: 'annotation',
            resource: {
              $var: 'r1',
            },
            annotation: {
              $var: 'a1',
            },
          },
          as: 'a',
        },
        {
          fetch: 'browse:annotation-requested',
          payload: {
            resourceId: {
              $var: 'r1',
            },
            annotationId: {
              $var: 'a1',
            },
          },
          as: 'd1',
        },
        {
          scopes: [
            {
              $var: 'r1',
            },
          ],
        },
        {
          backend: 'record',
          with: {
            resource: {
              $var: 'r1',
            },
            channel: 'mark:body-updated',
            sequence: 1,
            live: true,
            payload: {
              annotationId: {
                $var: 'a1',
              },
              operations: [],
            },
            enriched: {
              annotation: {
                '@context': 'http://www.w3.org/ns/anno.jsonld',
                type: 'Annotation',
                id: {
                  $var: 'a1',
                },
                motivation: 'commenting',
                target: {
                  source: {
                    $var: 'r1',
                  },
                },
                created: '2026-01-01T00:00:00.000Z',
              },
            },
          },
        },
        {
          reaches: 'a',
          state: {
            status: 'ready',
            value: {
              '@context': 'http://www.w3.org/ns/anno.jsonld',
              type: 'Annotation',
              id: {
                $var: 'a1',
              },
              motivation: 'commenting',
              target: {
                source: {
                  $var: 'r1',
                },
              },
              created: '2026-01-01T00:00:00.000Z',
            },
          },
        },
        {
          backend: 'emit',
          with: {
            channel: 'browse:annotation-result',
            correlationId: {
              $var: 'd1',
            },
            payload: {
              response: {
                annotation: {
                  '@context': 'http://www.w3.org/ns/anno.jsonld',
                  type: 'Annotation',
                  id: {
                    $var: 'a1',
                  },
                  motivation: 'highlighting',
                  target: {
                    source: {
                      $var: 'r1',
                    },
                  },
                  created: '2026-01-01T00:00:00.000Z',
                },
                resource: null,
                resolvedResource: null,
              },
            },
          },
        },
        {
          quiet: 300,
        },
        {
          holds: 'a',
          state: {
            status: 'ready',
            value: {
              '@context': 'http://www.w3.org/ns/anno.jsonld',
              type: 'Annotation',
              id: {
                $var: 'a1',
              },
              motivation: 'commenting',
              target: {
                source: {
                  $var: 'r1',
                },
              },
              created: '2026-01-01T00:00:00.000Z',
            },
          },
        },
      ],
    },
  },
  {
    file: 'conformance/worker/cases/anchored-job.json',
    json: {
      about:
        'a job anchored to an annotation, a yield job whose context is focused on one, names that annotation as annotationId on each lifecycle message it sends: its job:start, its progress and its settling',
      source: 'contract/WORKER-CONTRACT.md § The lifecycle',
      steps: [
        {
          let: {
            accepts: [
              {
                jobType: 'yield',
              },
            ],
          },
        },
        {
          let: {
            anchor: {
              '@context': 'http://www.w3.org/ns/anno.jsonld',
              type: 'Annotation',
              id: 'ann-7',
              motivation: 'linking',
              target: {
                source: {
                  $var: 'r1',
                },
                selector: {
                  type: 'TextQuoteSelector',
                  exact: 'the words the reference is on',
                },
              },
              created: '2026-01-01T00:00:00.000Z',
            },
          },
        },
        {
          let: {
            context: {
              focus: {
                kind: 'annotation',
                annotation: {
                  $var: 'anchor',
                },
                sourceResource: {
                  '@context': 'https://schema.org/',
                  '@id': {
                    $var: 'r1',
                  },
                  name: 'one',
                  representations: [],
                },
              },
              graph: {
                nodes: [],
                edges: [],
              },
              metadata: {},
            },
          },
        },
        {
          let: {
            params: {
              resourceId: {
                $var: 'r1',
              },
              title: 'The reference, written out',
              storageUri: 'file://generated/anchored.md',
              context: {
                $var: 'context',
              },
            },
          },
        },
        {
          let: {
            job: {
              status: 'running',
              metadata: {
                id: 'job-1',
                type: 'yield',
                userId: {
                  $var: 'client',
                },
                created: '2026-01-01T00:00:00.000Z',
                retryCount: 0,
                maxRetries: 3,
              },
              params: {
                $var: 'params',
              },
              startedAt: '2026-01-01T00:00:01.000Z',
              progress: {},
            },
          },
        },
        {
          backend: 'listen',
          with: {
            channels: ['job:claim'],
          },
        },
        {
          driver: 'open',
          with: {
            timing: {
              reconnectMs: 50,
              lazyRemoveMs: 50,
            },
          },
        },
        {
          wire: 'POST /bus/subscribe',
          status: 200,
          body: {
            clientId: {
              $var: 'clientId',
            },
            global: [
              'job:cancel-requested',
              'job:claim-failed',
              'job:claimed',
              'job:queued',
            ],
            scoped: [],
            pendingReplies: [],
          },
        },
        {
          state: 'open',
        },
        {
          driver: 'claim',
          with: {
            accepts: {
              $var: 'accepts',
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:claim',
            payload: {
              accepts: {
                $var: 'accepts',
              },
            },
            correlationId: {
              $var: 'c1',
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          backend: 'emit',
          with: {
            channel: 'job:claimed',
            correlationId: {
              $var: 'c1',
            },
            payload: {
              response: {
                $var: 'job',
              },
            },
          },
        },
        {
          claimed: {
            jobId: 'job-1',
            jobType: 'yield',
            resourceId: {
              $var: 'r1',
            },
            params: {
              $var: 'params',
            },
            completedUnits: [],
            unitCursors: {},
            retryCount: 0,
            maxRetries: 3,
            description: {
              title: 'The reference, written out',
              storageUri: 'file://generated/anchored.md',
              context: {
                $var: 'context',
              },
            },
          },
        },
        {
          driver: 'start',
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:start',
            payload: {
              resourceId: {
                $var: 'r1',
              },
              jobId: 'job-1',
              jobType: 'yield',
              annotationId: 'ann-7',
              attempt: 1,
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          driver: 'progress',
          with: {
            percentage: 40,
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:report-progress',
            payload: {
              resourceId: {
                $var: 'r1',
              },
              jobId: 'job-1',
              jobType: 'yield',
              annotationId: 'ann-7',
              attempt: 1,
              percentage: 40,
              progress: {
                percentage: 40,
                annotationId: 'ann-7',
              },
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          driver: 'fail',
          with: {
            error: 'the model timed out',
            failureClass: 'transient',
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:fail',
            payload: {
              resourceId: {
                $var: 'r1',
              },
              jobId: 'job-1',
              jobType: 'yield',
              annotationId: 'ann-7',
              attempt: 1,
              error: 'the model timed out',
              failureClass: 'transient',
              willRetry: true,
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:claim',
            payload: {
              accepts: {
                $var: 'accepts',
              },
            },
            correlationId: {
              $var: 'c2',
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          backend: 'emit',
          with: {
            channel: 'job:claim-failed',
            correlationId: {
              $var: 'c2',
            },
            payload: {
              message: 'No pending job matches',
              code: 'none-pending',
            },
          },
        },
        {
          quiet: 200,
        },
      ],
    },
  },
  {
    file: 'conformance/worker/cases/announcement-while-held.json',
    json: {
      about:
        'an announcement that arrives while a job is held causes no claim; the worker claims when it settles',
      source: 'contract/WORKER-CONTRACT.md § Claiming',
      steps: [
        {
          let: {
            accepts: [
              {
                jobType: 'mark',
                params: {
                  motivation: 'highlighting',
                },
              },
            ],
          },
        },
        {
          let: {
            job: {
              status: 'running',
              metadata: {
                id: 'job-1',
                type: 'mark',
                userId: {
                  $var: 'client',
                },
                created: '2026-01-01T00:00:00.000Z',
                retryCount: 0,
                maxRetries: 3,
              },
              params: {
                resourceId: {
                  $var: 'r1',
                },
                motivation: 'highlighting',
              },
              startedAt: '2026-01-01T00:00:01.000Z',
              progress: {},
            },
          },
        },
        {
          backend: 'listen',
          with: {
            channels: ['job:claim'],
          },
        },
        {
          driver: 'open',
          with: {
            timing: {
              reconnectMs: 50,
              lazyRemoveMs: 50,
            },
          },
        },
        {
          wire: 'POST /bus/subscribe',
          status: 200,
          body: {
            clientId: {
              $var: 'clientId',
            },
            global: [
              'job:cancel-requested',
              'job:claim-failed',
              'job:claimed',
              'job:queued',
            ],
            scoped: [],
            pendingReplies: [],
          },
        },
        {
          state: 'open',
        },
        {
          driver: 'claim',
          with: {
            accepts: {
              $var: 'accepts',
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:claim',
            payload: {
              accepts: {
                $var: 'accepts',
              },
            },
            correlationId: {
              $var: 'c1',
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          backend: 'emit',
          with: {
            channel: 'job:claimed',
            correlationId: {
              $var: 'c1',
            },
            payload: {
              response: {
                $var: 'job',
              },
            },
          },
        },
        {
          claimed: {
            jobId: 'job-1',
            jobType: 'mark',
            resourceId: {
              $var: 'r1',
            },
            params: {
              resourceId: {
                $var: 'r1',
              },
              motivation: 'highlighting',
            },
            completedUnits: [],
            unitCursors: {},
            retryCount: 0,
            maxRetries: 3,
            description: {
              motivation: 'highlighting',
            },
          },
        },
        {
          backend: 'emit',
          with: {
            channel: 'job:queued',
            payload: {
              jobId: 'job-9',
              jobType: 'mark',
              resourceId: {
                $var: 'r2',
              },
              userId: {
                $var: 'client',
              },
              params: {
                motivation: 'highlighting',
              },
            },
          },
        },
        {
          quiet: 300,
        },
        {
          driver: 'complete',
          with: {
            result: {
              found: 0,
              persisted: 0,
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:complete',
            payload: {
              resourceId: {
                $var: 'r1',
              },
              jobId: 'job-1',
              jobType: 'mark',
              attempt: 1,
              result: {
                found: 0,
                persisted: 0,
              },
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:claim',
            payload: {
              accepts: {
                $var: 'accepts',
              },
            },
            correlationId: {
              $var: 'c2',
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          backend: 'emit',
          with: {
            channel: 'job:claim-failed',
            correlationId: {
              $var: 'c2',
            },
            payload: {
              message: 'No pending job matches',
              code: 'none-pending',
            },
          },
        },
        {
          quiet: 200,
        },
      ],
    },
  },
  {
    file: 'conformance/worker/cases/cancel.json',
    json: {
      about:
        'a cancellation that names the held job is signalled to the work, and the worker settles with a cancel carrying the units it finished; one that names another job is ignored',
      source: 'contract/WORKER-CONTRACT.md § Cancellation',
      steps: [
        {
          let: {
            accepts: [
              {
                jobType: 'mark',
                params: {
                  motivation: 'highlighting',
                },
              },
            ],
          },
        },
        {
          let: {
            job: {
              status: 'running',
              metadata: {
                id: 'job-1',
                type: 'mark',
                userId: {
                  $var: 'client',
                },
                created: '2026-01-01T00:00:00.000Z',
                retryCount: 0,
                maxRetries: 3,
              },
              params: {
                resourceId: {
                  $var: 'r1',
                },
                motivation: 'highlighting',
              },
              startedAt: '2026-01-01T00:00:01.000Z',
              progress: {},
            },
          },
        },
        {
          backend: 'listen',
          with: {
            channels: ['job:claim'],
          },
        },
        {
          driver: 'open',
          with: {
            timing: {
              reconnectMs: 50,
              lazyRemoveMs: 50,
            },
          },
        },
        {
          wire: 'POST /bus/subscribe',
          status: 200,
          body: {
            clientId: {
              $var: 'clientId',
            },
            global: [
              'job:cancel-requested',
              'job:claim-failed',
              'job:claimed',
              'job:queued',
            ],
            scoped: [],
            pendingReplies: [],
          },
        },
        {
          state: 'open',
        },
        {
          driver: 'claim',
          with: {
            accepts: {
              $var: 'accepts',
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:claim',
            payload: {
              accepts: {
                $var: 'accepts',
              },
            },
            correlationId: {
              $var: 'c1',
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          backend: 'emit',
          with: {
            channel: 'job:claimed',
            correlationId: {
              $var: 'c1',
            },
            payload: {
              response: {
                $var: 'job',
              },
            },
          },
        },
        {
          claimed: {
            jobId: 'job-1',
            jobType: 'mark',
            resourceId: {
              $var: 'r1',
            },
            params: {
              resourceId: {
                $var: 'r1',
              },
              motivation: 'highlighting',
            },
            completedUnits: [],
            unitCursors: {},
            retryCount: 0,
            maxRetries: 3,
            description: {
              motivation: 'highlighting',
            },
          },
        },
        {
          backend: 'emit',
          with: {
            channel: 'job:cancel-requested',
            payload: {
              jobId: 'job-7',
            },
          },
        },
        {
          quiet: 300,
        },
        {
          backend: 'emit',
          with: {
            channel: 'job:cancel-requested',
            payload: {
              jobId: 'job-1',
            },
          },
        },
        {
          signalled: 'job-1',
        },
        {
          driver: 'cancel',
          with: {
            completedUnits: ['Person'],
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:cancel',
            payload: {
              resourceId: {
                $var: 'r1',
              },
              jobId: 'job-1',
              jobType: 'mark',
              completedUnits: ['Person'],
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:claim',
            payload: {
              accepts: {
                $var: 'accepts',
              },
            },
            correlationId: {
              $var: 'c2',
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          backend: 'emit',
          with: {
            channel: 'job:claim-failed',
            correlationId: {
              $var: 'c2',
            },
            payload: {
              message: 'No pending job matches',
              code: 'none-pending',
            },
          },
        },
        {
          quiet: 200,
        },
      ],
    },
  },
  {
    file: 'conformance/worker/cases/checkpoint-read.json',
    json: {
      about:
        "a claimed record's finished units and cursors are the checkpoint earlier attempts left, a finished unit's cursor among them, and a worker holds them as the record states them",
      source: 'contract/WORKER-CONTRACT.md § The claimed record',
      steps: [
        {
          let: {
            accepts: [
              {
                jobType: 'mark',
                params: {
                  motivation: 'highlighting',
                },
              },
            ],
          },
        },
        {
          let: {
            cursors: {
              Person: {
                next: 5000,
                size: 900,
                found: 9,
                emitted: 7,
                errors: 2,
              },
              Place: {
                next: 1200,
                size: 800,
                found: 4,
                emitted: 3,
                errors: 1,
              },
            },
          },
        },
        {
          let: {
            job: {
              status: 'running',
              metadata: {
                id: 'job-1',
                type: 'mark',
                userId: {
                  $var: 'client',
                },
                created: '2026-01-01T00:00:00.000Z',
                retryCount: 2,
                maxRetries: 3,
                completedUnits: ['Person'],
                unitCursors: {
                  $var: 'cursors',
                },
              },
              params: {
                resourceId: {
                  $var: 'r1',
                },
                motivation: 'highlighting',
              },
              startedAt: '2026-01-01T00:00:01.000Z',
              progress: {},
            },
          },
        },
        {
          backend: 'listen',
          with: {
            channels: ['job:claim'],
          },
        },
        {
          driver: 'open',
          with: {
            timing: {
              reconnectMs: 50,
              lazyRemoveMs: 50,
            },
          },
        },
        {
          wire: 'POST /bus/subscribe',
          status: 200,
          body: {
            clientId: {
              $var: 'clientId',
            },
            global: [
              'job:cancel-requested',
              'job:claim-failed',
              'job:claimed',
              'job:queued',
            ],
            scoped: [],
            pendingReplies: [],
          },
        },
        {
          state: 'open',
        },
        {
          driver: 'claim',
          with: {
            accepts: {
              $var: 'accepts',
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:claim',
            payload: {
              accepts: {
                $var: 'accepts',
              },
            },
            correlationId: {
              $var: 'c1',
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          backend: 'emit',
          with: {
            channel: 'job:claimed',
            correlationId: {
              $var: 'c1',
            },
            payload: {
              response: {
                $var: 'job',
              },
            },
          },
        },
        {
          claimed: {
            jobId: 'job-1',
            jobType: 'mark',
            resourceId: {
              $var: 'r1',
            },
            params: {
              resourceId: {
                $var: 'r1',
              },
              motivation: 'highlighting',
            },
            completedUnits: ['Person'],
            unitCursors: {
              $var: 'cursors',
            },
            retryCount: 2,
            maxRetries: 3,
            description: {
              motivation: 'highlighting',
            },
          },
        },
        {
          quiet: 200,
        },
      ],
    },
  },
  {
    file: 'conformance/worker/cases/claim-on-announcement.json',
    json: {
      about:
        'an announcement that matches what a worker accepts makes an idle worker claim, and one that matches none of it does not',
      source: 'contract/WORKER-CONTRACT.md § Claiming',
      steps: [
        {
          let: {
            accepts: [
              {
                jobType: 'mark',
                params: {
                  motivation: 'highlighting',
                },
              },
            ],
          },
        },
        {
          backend: 'listen',
          with: {
            channels: ['job:claim'],
          },
        },
        {
          driver: 'open',
          with: {
            timing: {
              reconnectMs: 50,
              lazyRemoveMs: 50,
            },
          },
        },
        {
          wire: 'POST /bus/subscribe',
          status: 200,
          body: {
            clientId: {
              $var: 'clientId',
            },
            global: [
              'job:cancel-requested',
              'job:claim-failed',
              'job:claimed',
              'job:queued',
            ],
            scoped: [],
            pendingReplies: [],
          },
        },
        {
          state: 'open',
        },
        {
          driver: 'claim',
          with: {
            accepts: {
              $var: 'accepts',
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:claim',
            payload: {
              accepts: {
                $var: 'accepts',
              },
            },
            correlationId: {
              $var: 'c1',
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          backend: 'emit',
          with: {
            channel: 'job:claim-failed',
            correlationId: {
              $var: 'c1',
            },
            payload: {
              message: 'No pending job matches',
              code: 'none-pending',
            },
          },
        },
        {
          backend: 'emit',
          with: {
            channel: 'job:queued',
            payload: {
              jobId: 'job-8',
              jobType: 'mark',
              resourceId: {
                $var: 'r2',
              },
              userId: {
                $var: 'client',
              },
              params: {
                motivation: 'tagging',
                schemaId: 'irac',
                categories: ['Issue'],
              },
            },
          },
        },
        {
          quiet: 300,
        },
        {
          backend: 'emit',
          with: {
            channel: 'job:queued',
            payload: {
              jobId: 'job-9',
              jobType: 'mark',
              resourceId: {
                $var: 'r2',
              },
              userId: {
                $var: 'client',
              },
              params: {
                motivation: 'highlighting',
              },
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:claim',
            payload: {
              accepts: {
                $var: 'accepts',
              },
            },
            correlationId: {
              $var: 'c2',
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          backend: 'emit',
          with: {
            channel: 'job:claim-failed',
            correlationId: {
              $var: 'c2',
            },
            payload: {
              message: 'No pending job matches',
              code: 'none-pending',
            },
          },
        },
        {
          quiet: 200,
        },
      ],
    },
  },
  {
    file: 'conformance/worker/cases/claim-on-refused-announcement.json',
    json: {
      about:
        "an announcement the worker's transport refuses is still one received: it is stamped as heard, and, since no filter can be compared with what cannot be read, it wakes the worker as a matching one would, a claim when it holds nothing and one more claim when it arrives while a claim is in flight",
      source:
        'contract/WORKER-CONTRACT.md § Claiming, § Liveness; definitions/tables/bus/frame_cases.ml',
      steps: [
        {
          let: {
            accepts: [
              {
                jobType: 'mark',
                params: {
                  motivation: 'highlighting',
                },
              },
            ],
          },
        },
        {
          backend: 'listen',
          with: {
            channels: ['job:claim'],
          },
        },
        {
          driver: 'open',
          with: {
            timing: {
              reconnectMs: 50,
              lazyRemoveMs: 50,
            },
          },
        },
        {
          wire: 'POST /bus/subscribe',
          status: 200,
          body: {
            clientId: {
              $var: 'clientId',
            },
            global: [
              'job:cancel-requested',
              'job:claim-failed',
              'job:claimed',
              'job:queued',
            ],
            scoped: [],
            pendingReplies: [],
          },
        },
        {
          state: 'open',
        },
        {
          driver: 'claim',
          with: {
            accepts: {
              $var: 'accepts',
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:claim',
            payload: {
              accepts: {
                $var: 'accepts',
              },
            },
            correlationId: {
              $var: 'c1',
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          backend: 'emit',
          with: {
            channel: 'job:claim-failed',
            correlationId: {
              $var: 'c1',
            },
            payload: {
              message: 'No pending job matches',
              code: 'none-pending',
            },
          },
        },
        {
          driver: 'vitals',
          returns: {
            lastQueuedEventAt: null,
            lastClaimAt: null,
            lastFinishedAt: null,
            lastActivityAt: null,
            activeJob: null,
            jobsCompleted: 0,
          },
        },
        {
          backend: 'carry',
          with: {
            frame: {
              channel: 'job:queued',
              payload: 'job-8',
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:claim',
            payload: {
              accepts: {
                $var: 'accepts',
              },
            },
            correlationId: {
              $var: 'c2',
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          driver: 'vitals',
          returns: {
            lastQueuedEventAt: {
              $var: 'heard',
            },
            lastClaimAt: null,
            lastFinishedAt: null,
            lastActivityAt: null,
            activeJob: null,
            jobsCompleted: 0,
          },
        },
        {
          backend: 'carry',
          with: {
            frame: {
              channel: 'job:queued',
              payload: 'job-9',
            },
          },
        },
        {
          quiet: 300,
        },
        {
          backend: 'emit',
          with: {
            channel: 'job:claim-failed',
            correlationId: {
              $var: 'c2',
            },
            payload: {
              message: 'No pending job matches',
              code: 'none-pending',
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:claim',
            payload: {
              accepts: {
                $var: 'accepts',
              },
            },
            correlationId: {
              $var: 'c3',
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          backend: 'emit',
          with: {
            channel: 'job:claim-failed',
            correlationId: {
              $var: 'c3',
            },
            payload: {
              message: 'No pending job matches',
              code: 'none-pending',
            },
          },
        },
        {
          quiet: 300,
        },
      ],
    },
  },
  {
    file: 'conformance/worker/cases/claim-on-reopen.json',
    json: {
      about: 'a worker whose stream drops claims when it is open again',
      source: 'contract/WORKER-CONTRACT.md § Claiming',
      steps: [
        {
          let: {
            accepts: [
              {
                jobType: 'mark',
                params: {
                  motivation: 'highlighting',
                },
              },
            ],
          },
        },
        {
          backend: 'listen',
          with: {
            channels: ['job:claim'],
          },
        },
        {
          driver: 'open',
          with: {
            timing: {
              reconnectMs: 50,
              lazyRemoveMs: 50,
            },
          },
        },
        {
          wire: 'POST /bus/subscribe',
          status: 200,
          body: {
            clientId: {
              $var: 'clientId',
            },
            global: [
              'job:cancel-requested',
              'job:claim-failed',
              'job:claimed',
              'job:queued',
            ],
            scoped: [],
            pendingReplies: [],
          },
        },
        {
          state: 'open',
        },
        {
          driver: 'claim',
          with: {
            accepts: {
              $var: 'accepts',
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:claim',
            payload: {
              accepts: {
                $var: 'accepts',
              },
            },
            correlationId: {
              $var: 'c1',
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          backend: 'emit',
          with: {
            channel: 'job:claim-failed',
            correlationId: {
              $var: 'c1',
            },
            payload: {
              message: 'No pending job matches',
              code: 'none-pending',
            },
          },
        },
        {
          backend: 'cut',
        },
        {
          wire: 'POST /bus/subscribe',
          status: 200,
        },
        {
          state: 'open',
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:claim',
            payload: {
              accepts: {
                $var: 'accepts',
              },
            },
            correlationId: {
              $var: 'c2',
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          backend: 'emit',
          with: {
            channel: 'job:claim-failed',
            correlationId: {
              $var: 'c2',
            },
            payload: {
              message: 'No pending job matches',
              code: 'none-pending',
            },
          },
        },
        {
          quiet: 200,
        },
      ],
    },
  },
  {
    file: 'conformance/worker/cases/claim-on-start.json',
    json: {
      about:
        "a worker's stream names its claim's replies and the two broadcasts it reads; once the stream is open it claims, with what it accepts, and holds the job it is handed as the record states it",
      source:
        'contract/WORKER-CONTRACT.md § The stream, § Claiming, § The claimed record',
      steps: [
        {
          let: {
            accepts: [
              {
                jobType: 'mark',
                params: {
                  motivation: 'highlighting',
                },
              },
              {
                jobType: 'yield',
              },
            ],
          },
        },
        {
          let: {
            job: {
              status: 'running',
              metadata: {
                id: 'job-1',
                type: 'mark',
                userId: {
                  $var: 'client',
                },
                created: '2026-01-01T00:00:00.000Z',
                retryCount: 1,
                maxRetries: 3,
              },
              params: {
                resourceId: {
                  $var: 'r1',
                },
                motivation: 'highlighting',
                density: 3,
              },
              startedAt: '2026-01-01T00:00:01.000Z',
              progress: {},
            },
          },
        },
        {
          backend: 'listen',
          with: {
            channels: ['job:claim'],
          },
        },
        {
          driver: 'open',
          with: {
            timing: {
              reconnectMs: 50,
              lazyRemoveMs: 50,
            },
          },
        },
        {
          wire: 'POST /bus/subscribe',
          status: 200,
          body: {
            clientId: {
              $var: 'clientId',
            },
            global: [
              'job:cancel-requested',
              'job:claim-failed',
              'job:claimed',
              'job:queued',
            ],
            scoped: [],
            pendingReplies: [],
          },
        },
        {
          state: 'open',
        },
        {
          driver: 'claim',
          with: {
            accepts: {
              $var: 'accepts',
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:claim',
            payload: {
              accepts: {
                $var: 'accepts',
              },
            },
            correlationId: {
              $var: 'c1',
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          backend: 'emit',
          with: {
            channel: 'job:claimed',
            correlationId: {
              $var: 'c1',
            },
            payload: {
              response: {
                $var: 'job',
              },
            },
          },
        },
        {
          claimed: {
            jobId: 'job-1',
            jobType: 'mark',
            resourceId: {
              $var: 'r1',
            },
            params: {
              resourceId: {
                $var: 'r1',
              },
              motivation: 'highlighting',
              density: 3,
            },
            completedUnits: [],
            unitCursors: {},
            retryCount: 1,
            maxRetries: 3,
            description: {
              motivation: 'highlighting',
              density: 3,
            },
          },
        },
        {
          quiet: 200,
        },
      ],
    },
  },
  {
    file: 'conformance/worker/cases/claim-timeout.json',
    json: {
      about:
        "a claim nobody answers is given up after the claim's timeout and reported as a refusal; the worker claims again at its next idle moment",
      source: 'contract/WORKER-CONTRACT.md § Claiming',
      steps: [
        {
          let: {
            accepts: [
              {
                jobType: 'mark',
                params: {
                  motivation: 'highlighting',
                },
              },
            ],
          },
        },
        {
          backend: 'listen',
          with: {
            channels: ['job:claim'],
          },
        },
        {
          driver: 'open',
          with: {
            timing: {
              reconnectMs: 50,
              lazyRemoveMs: 50,
              jobClaimTimeoutMs: 300,
            },
          },
        },
        {
          wire: 'POST /bus/subscribe',
          status: 200,
          body: {
            clientId: {
              $var: 'clientId',
            },
            global: [
              'job:cancel-requested',
              'job:claim-failed',
              'job:claimed',
              'job:queued',
            ],
            scoped: [],
            pendingReplies: [],
          },
        },
        {
          state: 'open',
        },
        {
          driver: 'claim',
          with: {
            accepts: {
              $var: 'accepts',
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:claim',
            payload: {
              accepts: {
                $var: 'accepts',
              },
            },
            correlationId: {
              $var: 'c1',
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          refused: {
            code: 'bus.timeout',
          },
        },
        {
          quiet: 300,
        },
        {
          backend: 'emit',
          with: {
            channel: 'job:queued',
            payload: {
              jobId: 'job-9',
              jobType: 'mark',
              resourceId: {
                $var: 'r2',
              },
              userId: {
                $var: 'client',
              },
              params: {
                motivation: 'highlighting',
              },
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:claim',
            payload: {
              accepts: {
                $var: 'accepts',
              },
            },
            correlationId: {
              $var: 'c2',
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          backend: 'emit',
          with: {
            channel: 'job:claim-failed',
            correlationId: {
              $var: 'c2',
            },
            payload: {
              message: 'No pending job matches',
              code: 'none-pending',
            },
          },
        },
        {
          quiet: 200,
        },
      ],
    },
  },
  {
    file: 'conformance/worker/cases/commit-ack-lost.json',
    json: {
      about:
        "when no acknowledgement arrives, the worker asks whether the batch's last annotation is on the resource; answered with it, the commit is established, and the job's completion says it was established by asking",
      source: 'contract/WORKER-CONTRACT.md § Committing annotations',
      steps: [
        {
          let: {
            accepts: [
              {
                jobType: 'mark',
                params: {
                  motivation: 'highlighting',
                },
              },
            ],
          },
        },
        {
          let: {
            job: {
              status: 'running',
              metadata: {
                id: 'job-1',
                type: 'mark',
                userId: {
                  $var: 'client',
                },
                created: '2026-01-01T00:00:00.000Z',
                retryCount: 0,
                maxRetries: 3,
              },
              params: {
                resourceId: {
                  $var: 'r1',
                },
                motivation: 'highlighting',
              },
              startedAt: '2026-01-01T00:00:01.000Z',
              progress: {},
            },
          },
        },
        {
          let: {
            first: {
              '@context': 'http://www.w3.org/ns/anno.jsonld',
              type: 'Annotation',
              id: 'ann-1',
              motivation: 'highlighting',
              target: {
                source: {
                  $var: 'r1',
                },
                selector: {
                  type: 'TextQuoteSelector',
                  exact: 'the words of annotation 1',
                },
              },
              created: '2026-01-01T00:00:00.000Z',
            },
          },
        },
        {
          let: {
            last: {
              '@context': 'http://www.w3.org/ns/anno.jsonld',
              type: 'Annotation',
              id: 'ann-2',
              motivation: 'highlighting',
              target: {
                source: {
                  $var: 'r1',
                },
                selector: {
                  type: 'TextQuoteSelector',
                  exact: 'the words of annotation 2',
                },
              },
              created: '2026-01-01T00:00:00.000Z',
            },
          },
        },
        {
          backend: 'listen',
          with: {
            channels: [
              'job:claim',
              'mark:commit',
              'browse:annotation-requested',
            ],
          },
        },
        {
          driver: 'open',
          with: {
            commits: true,
            timing: {
              reconnectMs: 50,
              lazyRemoveMs: 50,
              markCommitTimeoutMs: 300,
            },
          },
        },
        {
          wire: 'POST /bus/subscribe',
          status: 200,
          body: {
            clientId: {
              $var: 'clientId',
            },
            global: [
              'browse:annotation-failed',
              'browse:annotation-result',
              'job:cancel-requested',
              'job:claim-failed',
              'job:claimed',
              'job:queued',
              'mark:commit-failed',
              'mark:commit-ok',
            ],
            scoped: [],
            pendingReplies: [],
          },
        },
        {
          state: 'open',
        },
        {
          driver: 'claim',
          with: {
            accepts: {
              $var: 'accepts',
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:claim',
            payload: {
              accepts: {
                $var: 'accepts',
              },
            },
            correlationId: {
              $var: 'c1',
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          backend: 'emit',
          with: {
            channel: 'job:claimed',
            correlationId: {
              $var: 'c1',
            },
            payload: {
              response: {
                $var: 'job',
              },
            },
          },
        },
        {
          claimed: {
            jobId: 'job-1',
            jobType: 'mark',
            resourceId: {
              $var: 'r1',
            },
            params: {
              resourceId: {
                $var: 'r1',
              },
              motivation: 'highlighting',
            },
            completedUnits: [],
            unitCursors: {},
            retryCount: 0,
            maxRetries: 3,
            description: {
              motivation: 'highlighting',
            },
          },
        },
        {
          driver: 'start',
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:start',
            payload: {
              resourceId: {
                $var: 'r1',
              },
              jobId: 'job-1',
              jobType: 'mark',
              attempt: 1,
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          driver: 'commit',
          with: {
            resourceId: {
              $var: 'r1',
            },
            annotations: [
              {
                $var: 'first',
              },
              {
                $var: 'last',
              },
            ],
          },
          as: 'commit',
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'mark:commit',
            payload: {
              resourceId: {
                $var: 'r1',
              },
              annotations: [
                {
                  $var: 'first',
                },
                {
                  $var: 'last',
                },
              ],
              jobId: 'job-1',
            },
            correlationId: {
              $var: 'm1',
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'browse:annotation-requested',
            payload: {
              resourceId: {
                $var: 'r1',
              },
              annotationId: 'ann-2',
            },
            correlationId: {
              $var: 'p1',
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          backend: 'emit',
          with: {
            channel: 'browse:annotation-result',
            correlationId: {
              $var: 'p1',
            },
            payload: {
              response: {
                annotation: {
                  $var: 'last',
                },
                resource: null,
                resolvedResource: null,
              },
            },
          },
        },
        {
          settles: 'commit',
          returns: null,
        },
        {
          driver: 'complete',
          with: {
            result: {
              found: 2,
              persisted: 2,
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:complete',
            payload: {
              resourceId: {
                $var: 'r1',
              },
              jobId: 'job-1',
              jobType: 'mark',
              attempt: 1,
              result: {
                found: 2,
                persisted: 2,
              },
              durability: 'probe-confirmed',
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:claim',
            payload: {
              accepts: {
                $var: 'accepts',
              },
            },
            correlationId: {
              $var: 'c2',
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          backend: 'emit',
          with: {
            channel: 'job:claim-failed',
            correlationId: {
              $var: 'c2',
            },
            payload: {
              message: 'No pending job matches',
              code: 'none-pending',
            },
          },
        },
        {
          quiet: 200,
        },
      ],
    },
  },
  {
    file: 'conformance/worker/cases/commit-acknowledged.json',
    json: {
      about:
        "a held job commits a batch, citing itself, and the commit is established when the record acknowledges it and not before; the job's completion says its commits were acknowledged",
      source: 'contract/WORKER-CONTRACT.md § Committing annotations',
      steps: [
        {
          let: {
            accepts: [
              {
                jobType: 'mark',
                params: {
                  motivation: 'highlighting',
                },
              },
            ],
          },
        },
        {
          let: {
            job: {
              status: 'running',
              metadata: {
                id: 'job-1',
                type: 'mark',
                userId: {
                  $var: 'client',
                },
                created: '2026-01-01T00:00:00.000Z',
                retryCount: 0,
                maxRetries: 3,
              },
              params: {
                resourceId: {
                  $var: 'r1',
                },
                motivation: 'highlighting',
              },
              startedAt: '2026-01-01T00:00:01.000Z',
              progress: {},
            },
          },
        },
        {
          let: {
            first: {
              '@context': 'http://www.w3.org/ns/anno.jsonld',
              type: 'Annotation',
              id: 'ann-1',
              motivation: 'highlighting',
              target: {
                source: {
                  $var: 'r1',
                },
                selector: {
                  type: 'TextQuoteSelector',
                  exact: 'the words of annotation 1',
                },
              },
              created: '2026-01-01T00:00:00.000Z',
            },
          },
        },
        {
          let: {
            last: {
              '@context': 'http://www.w3.org/ns/anno.jsonld',
              type: 'Annotation',
              id: 'ann-2',
              motivation: 'highlighting',
              target: {
                source: {
                  $var: 'r1',
                },
                selector: {
                  type: 'TextQuoteSelector',
                  exact: 'the words of annotation 2',
                },
              },
              created: '2026-01-01T00:00:00.000Z',
            },
          },
        },
        {
          backend: 'listen',
          with: {
            channels: ['job:claim', 'mark:commit'],
          },
        },
        {
          driver: 'open',
          with: {
            commits: true,
            timing: {
              reconnectMs: 50,
              lazyRemoveMs: 50,
            },
          },
        },
        {
          wire: 'POST /bus/subscribe',
          status: 200,
          body: {
            clientId: {
              $var: 'clientId',
            },
            global: [
              'browse:annotation-failed',
              'browse:annotation-result',
              'job:cancel-requested',
              'job:claim-failed',
              'job:claimed',
              'job:queued',
              'mark:commit-failed',
              'mark:commit-ok',
            ],
            scoped: [],
            pendingReplies: [],
          },
        },
        {
          state: 'open',
        },
        {
          driver: 'claim',
          with: {
            accepts: {
              $var: 'accepts',
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:claim',
            payload: {
              accepts: {
                $var: 'accepts',
              },
            },
            correlationId: {
              $var: 'c1',
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          backend: 'emit',
          with: {
            channel: 'job:claimed',
            correlationId: {
              $var: 'c1',
            },
            payload: {
              response: {
                $var: 'job',
              },
            },
          },
        },
        {
          claimed: {
            jobId: 'job-1',
            jobType: 'mark',
            resourceId: {
              $var: 'r1',
            },
            params: {
              resourceId: {
                $var: 'r1',
              },
              motivation: 'highlighting',
            },
            completedUnits: [],
            unitCursors: {},
            retryCount: 0,
            maxRetries: 3,
            description: {
              motivation: 'highlighting',
            },
          },
        },
        {
          driver: 'start',
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:start',
            payload: {
              resourceId: {
                $var: 'r1',
              },
              jobId: 'job-1',
              jobType: 'mark',
              attempt: 1,
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          driver: 'commit',
          with: {
            resourceId: {
              $var: 'r1',
            },
            annotations: [
              {
                $var: 'first',
              },
              {
                $var: 'last',
              },
            ],
          },
          as: 'commit',
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'mark:commit',
            payload: {
              resourceId: {
                $var: 'r1',
              },
              annotations: [
                {
                  $var: 'first',
                },
                {
                  $var: 'last',
                },
              ],
              jobId: 'job-1',
            },
            correlationId: {
              $var: 'm1',
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          quiet: 150,
        },
        {
          backend: 'emit',
          with: {
            channel: 'mark:commit-ok',
            correlationId: {
              $var: 'm1',
            },
            payload: {
              response: {
                persisted: 2,
                annotationIds: ['ann-1', 'ann-2'],
              },
            },
          },
        },
        {
          settles: 'commit',
          returns: null,
        },
        {
          driver: 'complete',
          with: {
            result: {
              found: 2,
              persisted: 2,
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:complete',
            payload: {
              resourceId: {
                $var: 'r1',
              },
              jobId: 'job-1',
              jobType: 'mark',
              attempt: 1,
              result: {
                found: 2,
                persisted: 2,
              },
              durability: 'acknowledged',
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:claim',
            payload: {
              accepts: {
                $var: 'accepts',
              },
            },
            correlationId: {
              $var: 'c2',
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          backend: 'emit',
          with: {
            channel: 'job:claim-failed',
            correlationId: {
              $var: 'c2',
            },
            payload: {
              message: 'No pending job matches',
              code: 'none-pending',
            },
          },
        },
        {
          quiet: 200,
        },
      ],
    },
  },
  {
    file: 'conformance/worker/cases/commit-empty.json',
    json: {
      about:
        'a batch of no annotations is no commit: nothing is sent, and a job that committed nothing says nothing of how its commits were established',
      source: 'contract/WORKER-CONTRACT.md § Committing annotations',
      steps: [
        {
          let: {
            accepts: [
              {
                jobType: 'mark',
                params: {
                  motivation: 'highlighting',
                },
              },
            ],
          },
        },
        {
          let: {
            job: {
              status: 'running',
              metadata: {
                id: 'job-1',
                type: 'mark',
                userId: {
                  $var: 'client',
                },
                created: '2026-01-01T00:00:00.000Z',
                retryCount: 0,
                maxRetries: 3,
              },
              params: {
                resourceId: {
                  $var: 'r1',
                },
                motivation: 'highlighting',
              },
              startedAt: '2026-01-01T00:00:01.000Z',
              progress: {},
            },
          },
        },
        {
          backend: 'listen',
          with: {
            channels: ['job:claim', 'mark:commit'],
          },
        },
        {
          driver: 'open',
          with: {
            commits: true,
            timing: {
              reconnectMs: 50,
              lazyRemoveMs: 50,
            },
          },
        },
        {
          wire: 'POST /bus/subscribe',
          status: 200,
          body: {
            clientId: {
              $var: 'clientId',
            },
            global: [
              'browse:annotation-failed',
              'browse:annotation-result',
              'job:cancel-requested',
              'job:claim-failed',
              'job:claimed',
              'job:queued',
              'mark:commit-failed',
              'mark:commit-ok',
            ],
            scoped: [],
            pendingReplies: [],
          },
        },
        {
          state: 'open',
        },
        {
          driver: 'claim',
          with: {
            accepts: {
              $var: 'accepts',
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:claim',
            payload: {
              accepts: {
                $var: 'accepts',
              },
            },
            correlationId: {
              $var: 'c1',
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          backend: 'emit',
          with: {
            channel: 'job:claimed',
            correlationId: {
              $var: 'c1',
            },
            payload: {
              response: {
                $var: 'job',
              },
            },
          },
        },
        {
          claimed: {
            jobId: 'job-1',
            jobType: 'mark',
            resourceId: {
              $var: 'r1',
            },
            params: {
              resourceId: {
                $var: 'r1',
              },
              motivation: 'highlighting',
            },
            completedUnits: [],
            unitCursors: {},
            retryCount: 0,
            maxRetries: 3,
            description: {
              motivation: 'highlighting',
            },
          },
        },
        {
          driver: 'start',
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:start',
            payload: {
              resourceId: {
                $var: 'r1',
              },
              jobId: 'job-1',
              jobType: 'mark',
              attempt: 1,
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          driver: 'commit',
          with: {
            resourceId: {
              $var: 'r1',
            },
            annotations: [],
          },
        },
        {
          quiet: 150,
        },
        {
          driver: 'complete',
          with: {
            result: {
              found: 2,
              persisted: 2,
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:complete',
            payload: {
              resourceId: {
                $var: 'r1',
              },
              jobId: 'job-1',
              jobType: 'mark',
              attempt: 1,
              result: {
                found: 2,
                persisted: 2,
              },
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:claim',
            payload: {
              accepts: {
                $var: 'accepts',
              },
            },
            correlationId: {
              $var: 'c2',
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          backend: 'emit',
          with: {
            channel: 'job:claim-failed',
            correlationId: {
              $var: 'c2',
            },
            payload: {
              message: 'No pending job matches',
              code: 'none-pending',
            },
          },
        },
        {
          quiet: 200,
        },
      ],
    },
  },
  {
    file: 'conformance/worker/cases/commit-probe-refused.json',
    json: {
      about:
        "an unacknowledged commit whose last annotation the record says is not there is not established: the commit fails as its unanswered request did, and the job's failure says what was observed",
      source: 'contract/WORKER-CONTRACT.md § Committing annotations',
      steps: [
        {
          let: {
            accepts: [
              {
                jobType: 'mark',
                params: {
                  motivation: 'highlighting',
                },
              },
            ],
          },
        },
        {
          let: {
            job: {
              status: 'running',
              metadata: {
                id: 'job-1',
                type: 'mark',
                userId: {
                  $var: 'client',
                },
                created: '2026-01-01T00:00:00.000Z',
                retryCount: 0,
                maxRetries: 3,
              },
              params: {
                resourceId: {
                  $var: 'r1',
                },
                motivation: 'highlighting',
              },
              startedAt: '2026-01-01T00:00:01.000Z',
              progress: {},
            },
          },
        },
        {
          let: {
            first: {
              '@context': 'http://www.w3.org/ns/anno.jsonld',
              type: 'Annotation',
              id: 'ann-1',
              motivation: 'highlighting',
              target: {
                source: {
                  $var: 'r1',
                },
                selector: {
                  type: 'TextQuoteSelector',
                  exact: 'the words of annotation 1',
                },
              },
              created: '2026-01-01T00:00:00.000Z',
            },
          },
        },
        {
          let: {
            last: {
              '@context': 'http://www.w3.org/ns/anno.jsonld',
              type: 'Annotation',
              id: 'ann-2',
              motivation: 'highlighting',
              target: {
                source: {
                  $var: 'r1',
                },
                selector: {
                  type: 'TextQuoteSelector',
                  exact: 'the words of annotation 2',
                },
              },
              created: '2026-01-01T00:00:00.000Z',
            },
          },
        },
        {
          backend: 'listen',
          with: {
            channels: [
              'job:claim',
              'mark:commit',
              'browse:annotation-requested',
            ],
          },
        },
        {
          driver: 'open',
          with: {
            commits: true,
            timing: {
              reconnectMs: 50,
              lazyRemoveMs: 50,
              markCommitTimeoutMs: 300,
            },
          },
        },
        {
          wire: 'POST /bus/subscribe',
          status: 200,
          body: {
            clientId: {
              $var: 'clientId',
            },
            global: [
              'browse:annotation-failed',
              'browse:annotation-result',
              'job:cancel-requested',
              'job:claim-failed',
              'job:claimed',
              'job:queued',
              'mark:commit-failed',
              'mark:commit-ok',
            ],
            scoped: [],
            pendingReplies: [],
          },
        },
        {
          state: 'open',
        },
        {
          driver: 'claim',
          with: {
            accepts: {
              $var: 'accepts',
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:claim',
            payload: {
              accepts: {
                $var: 'accepts',
              },
            },
            correlationId: {
              $var: 'c1',
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          backend: 'emit',
          with: {
            channel: 'job:claimed',
            correlationId: {
              $var: 'c1',
            },
            payload: {
              response: {
                $var: 'job',
              },
            },
          },
        },
        {
          claimed: {
            jobId: 'job-1',
            jobType: 'mark',
            resourceId: {
              $var: 'r1',
            },
            params: {
              resourceId: {
                $var: 'r1',
              },
              motivation: 'highlighting',
            },
            completedUnits: [],
            unitCursors: {},
            retryCount: 0,
            maxRetries: 3,
            description: {
              motivation: 'highlighting',
            },
          },
        },
        {
          driver: 'start',
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:start',
            payload: {
              resourceId: {
                $var: 'r1',
              },
              jobId: 'job-1',
              jobType: 'mark',
              attempt: 1,
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          driver: 'commit',
          with: {
            resourceId: {
              $var: 'r1',
            },
            annotations: [
              {
                $var: 'first',
              },
              {
                $var: 'last',
              },
            ],
          },
          as: 'commit',
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'mark:commit',
            payload: {
              resourceId: {
                $var: 'r1',
              },
              annotations: [
                {
                  $var: 'first',
                },
                {
                  $var: 'last',
                },
              ],
              jobId: 'job-1',
            },
            correlationId: {
              $var: 'm1',
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'browse:annotation-requested',
            payload: {
              resourceId: {
                $var: 'r1',
              },
              annotationId: 'ann-2',
            },
            correlationId: {
              $var: 'p1',
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          backend: 'emit',
          with: {
            channel: 'browse:annotation-failed',
            correlationId: {
              $var: 'p1',
            },
            payload: {
              message: 'Annotation not found',
            },
          },
        },
        {
          settles: 'commit',
          fails: {
            code: 'bus.timeout',
          },
        },
        {
          driver: 'fail',
          with: {
            error: 'the commit was not established',
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:fail',
            payload: {
              resourceId: {
                $var: 'r1',
              },
              jobId: 'job-1',
              jobType: 'mark',
              attempt: 1,
              error: 'the commit was not established',
              durability: 'probe-refused',
              willRetry: true,
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:claim',
            payload: {
              accepts: {
                $var: 'accepts',
              },
            },
            correlationId: {
              $var: 'c2',
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          backend: 'emit',
          with: {
            channel: 'job:claim-failed',
            correlationId: {
              $var: 'c2',
            },
            payload: {
              message: 'No pending job matches',
              code: 'none-pending',
            },
          },
        },
        {
          quiet: 200,
        },
      ],
    },
  },
  {
    file: 'conformance/worker/cases/commit-probe-unreachable.json',
    json: {
      about:
        'an unacknowledged commit whose question nobody answers is not established either, and that is said as its own observation: not answered is not the same as answered no',
      source: 'contract/WORKER-CONTRACT.md § Committing annotations',
      steps: [
        {
          let: {
            accepts: [
              {
                jobType: 'mark',
                params: {
                  motivation: 'highlighting',
                },
              },
            ],
          },
        },
        {
          let: {
            job: {
              status: 'running',
              metadata: {
                id: 'job-1',
                type: 'mark',
                userId: {
                  $var: 'client',
                },
                created: '2026-01-01T00:00:00.000Z',
                retryCount: 0,
                maxRetries: 3,
              },
              params: {
                resourceId: {
                  $var: 'r1',
                },
                motivation: 'highlighting',
              },
              startedAt: '2026-01-01T00:00:01.000Z',
              progress: {},
            },
          },
        },
        {
          let: {
            first: {
              '@context': 'http://www.w3.org/ns/anno.jsonld',
              type: 'Annotation',
              id: 'ann-1',
              motivation: 'highlighting',
              target: {
                source: {
                  $var: 'r1',
                },
                selector: {
                  type: 'TextQuoteSelector',
                  exact: 'the words of annotation 1',
                },
              },
              created: '2026-01-01T00:00:00.000Z',
            },
          },
        },
        {
          let: {
            last: {
              '@context': 'http://www.w3.org/ns/anno.jsonld',
              type: 'Annotation',
              id: 'ann-2',
              motivation: 'highlighting',
              target: {
                source: {
                  $var: 'r1',
                },
                selector: {
                  type: 'TextQuoteSelector',
                  exact: 'the words of annotation 2',
                },
              },
              created: '2026-01-01T00:00:00.000Z',
            },
          },
        },
        {
          backend: 'listen',
          with: {
            channels: [
              'job:claim',
              'mark:commit',
              'browse:annotation-requested',
            ],
          },
        },
        {
          driver: 'open',
          with: {
            commits: true,
            timing: {
              reconnectMs: 50,
              lazyRemoveMs: 50,
              markCommitTimeoutMs: 300,
            },
          },
        },
        {
          wire: 'POST /bus/subscribe',
          status: 200,
          body: {
            clientId: {
              $var: 'clientId',
            },
            global: [
              'browse:annotation-failed',
              'browse:annotation-result',
              'job:cancel-requested',
              'job:claim-failed',
              'job:claimed',
              'job:queued',
              'mark:commit-failed',
              'mark:commit-ok',
            ],
            scoped: [],
            pendingReplies: [],
          },
        },
        {
          state: 'open',
        },
        {
          driver: 'claim',
          with: {
            accepts: {
              $var: 'accepts',
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:claim',
            payload: {
              accepts: {
                $var: 'accepts',
              },
            },
            correlationId: {
              $var: 'c1',
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          backend: 'emit',
          with: {
            channel: 'job:claimed',
            correlationId: {
              $var: 'c1',
            },
            payload: {
              response: {
                $var: 'job',
              },
            },
          },
        },
        {
          claimed: {
            jobId: 'job-1',
            jobType: 'mark',
            resourceId: {
              $var: 'r1',
            },
            params: {
              resourceId: {
                $var: 'r1',
              },
              motivation: 'highlighting',
            },
            completedUnits: [],
            unitCursors: {},
            retryCount: 0,
            maxRetries: 3,
            description: {
              motivation: 'highlighting',
            },
          },
        },
        {
          driver: 'start',
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:start',
            payload: {
              resourceId: {
                $var: 'r1',
              },
              jobId: 'job-1',
              jobType: 'mark',
              attempt: 1,
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          driver: 'commit',
          with: {
            resourceId: {
              $var: 'r1',
            },
            annotations: [
              {
                $var: 'first',
              },
              {
                $var: 'last',
              },
            ],
          },
          as: 'commit',
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'mark:commit',
            payload: {
              resourceId: {
                $var: 'r1',
              },
              annotations: [
                {
                  $var: 'first',
                },
                {
                  $var: 'last',
                },
              ],
              jobId: 'job-1',
            },
            correlationId: {
              $var: 'm1',
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'browse:annotation-requested',
            payload: {
              resourceId: {
                $var: 'r1',
              },
              annotationId: 'ann-2',
            },
            correlationId: {
              $var: 'p1',
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          settles: 'commit',
          fails: {
            code: 'bus.timeout',
          },
        },
        {
          driver: 'fail',
          with: {
            error: 'the commit was not established',
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:fail',
            payload: {
              resourceId: {
                $var: 'r1',
              },
              jobId: 'job-1',
              jobType: 'mark',
              attempt: 1,
              error: 'the commit was not established',
              durability: 'probe-unreachable',
              willRetry: true,
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:claim',
            payload: {
              accepts: {
                $var: 'accepts',
              },
            },
            correlationId: {
              $var: 'c2',
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          backend: 'emit',
          with: {
            channel: 'job:claim-failed',
            correlationId: {
              $var: 'c2',
            },
            payload: {
              message: 'No pending job matches',
              code: 'none-pending',
            },
          },
        },
        {
          quiet: 200,
        },
      ],
    },
  },
  {
    file: 'conformance/worker/cases/commit-refused.json',
    json: {
      about:
        "a commit the record refuses fails with the record's reason; nothing is asked, since the record has answered, and the job's failure states no observation",
      source: 'contract/WORKER-CONTRACT.md § Committing annotations',
      steps: [
        {
          let: {
            accepts: [
              {
                jobType: 'mark',
                params: {
                  motivation: 'highlighting',
                },
              },
            ],
          },
        },
        {
          let: {
            job: {
              status: 'running',
              metadata: {
                id: 'job-1',
                type: 'mark',
                userId: {
                  $var: 'client',
                },
                created: '2026-01-01T00:00:00.000Z',
                retryCount: 0,
                maxRetries: 3,
              },
              params: {
                resourceId: {
                  $var: 'r1',
                },
                motivation: 'highlighting',
              },
              startedAt: '2026-01-01T00:00:01.000Z',
              progress: {},
            },
          },
        },
        {
          let: {
            first: {
              '@context': 'http://www.w3.org/ns/anno.jsonld',
              type: 'Annotation',
              id: 'ann-1',
              motivation: 'highlighting',
              target: {
                source: {
                  $var: 'r1',
                },
                selector: {
                  type: 'TextQuoteSelector',
                  exact: 'the words of annotation 1',
                },
              },
              created: '2026-01-01T00:00:00.000Z',
            },
          },
        },
        {
          let: {
            last: {
              '@context': 'http://www.w3.org/ns/anno.jsonld',
              type: 'Annotation',
              id: 'ann-2',
              motivation: 'highlighting',
              target: {
                source: {
                  $var: 'r1',
                },
                selector: {
                  type: 'TextQuoteSelector',
                  exact: 'the words of annotation 2',
                },
              },
              created: '2026-01-01T00:00:00.000Z',
            },
          },
        },
        {
          backend: 'listen',
          with: {
            channels: ['job:claim', 'mark:commit'],
          },
        },
        {
          driver: 'open',
          with: {
            commits: true,
            timing: {
              reconnectMs: 50,
              lazyRemoveMs: 50,
            },
          },
        },
        {
          wire: 'POST /bus/subscribe',
          status: 200,
          body: {
            clientId: {
              $var: 'clientId',
            },
            global: [
              'browse:annotation-failed',
              'browse:annotation-result',
              'job:cancel-requested',
              'job:claim-failed',
              'job:claimed',
              'job:queued',
              'mark:commit-failed',
              'mark:commit-ok',
            ],
            scoped: [],
            pendingReplies: [],
          },
        },
        {
          state: 'open',
        },
        {
          driver: 'claim',
          with: {
            accepts: {
              $var: 'accepts',
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:claim',
            payload: {
              accepts: {
                $var: 'accepts',
              },
            },
            correlationId: {
              $var: 'c1',
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          backend: 'emit',
          with: {
            channel: 'job:claimed',
            correlationId: {
              $var: 'c1',
            },
            payload: {
              response: {
                $var: 'job',
              },
            },
          },
        },
        {
          claimed: {
            jobId: 'job-1',
            jobType: 'mark',
            resourceId: {
              $var: 'r1',
            },
            params: {
              resourceId: {
                $var: 'r1',
              },
              motivation: 'highlighting',
            },
            completedUnits: [],
            unitCursors: {},
            retryCount: 0,
            maxRetries: 3,
            description: {
              motivation: 'highlighting',
            },
          },
        },
        {
          driver: 'start',
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:start',
            payload: {
              resourceId: {
                $var: 'r1',
              },
              jobId: 'job-1',
              jobType: 'mark',
              attempt: 1,
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          driver: 'commit',
          with: {
            resourceId: {
              $var: 'r1',
            },
            annotations: [
              {
                $var: 'first',
              },
              {
                $var: 'last',
              },
            ],
          },
          as: 'commit',
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'mark:commit',
            payload: {
              resourceId: {
                $var: 'r1',
              },
              annotations: [
                {
                  $var: 'first',
                },
                {
                  $var: 'last',
                },
              ],
              jobId: 'job-1',
            },
            correlationId: {
              $var: 'm1',
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          backend: 'emit',
          with: {
            channel: 'mark:commit-failed',
            correlationId: {
              $var: 'm1',
            },
            payload: {
              message: 'the record could not append',
            },
          },
        },
        {
          settles: 'commit',
          fails: {
            code: 'bus.rejected',
          },
        },
        {
          quiet: 150,
        },
        {
          driver: 'fail',
          with: {
            error: 'the record could not append',
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:fail',
            payload: {
              resourceId: {
                $var: 'r1',
              },
              jobId: 'job-1',
              jobType: 'mark',
              attempt: 1,
              error: 'the record could not append',
              willRetry: true,
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:claim',
            payload: {
              accepts: {
                $var: 'accepts',
              },
            },
            correlationId: {
              $var: 'c2',
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          backend: 'emit',
          with: {
            channel: 'job:claim-failed',
            correlationId: {
              $var: 'c2',
            },
            payload: {
              message: 'No pending job matches',
              code: 'none-pending',
            },
          },
        },
        {
          quiet: 200,
        },
      ],
    },
  },
  {
    file: 'conformance/worker/cases/fail-final.json',
    json: {
      about:
        "a failure says it will not be retried when it is deterministic or withheld, whatever budget is left, and when the record's budget is spent",
      source: 'contract/WORKER-CONTRACT.md § The lifecycle',
      steps: [
        {
          let: {
            accepts: [
              {
                jobType: 'mark',
                params: {
                  motivation: 'highlighting',
                },
              },
            ],
          },
        },
        {
          let: {
            job: {
              status: 'running',
              metadata: {
                id: 'job-1',
                type: 'mark',
                userId: {
                  $var: 'client',
                },
                created: '2026-01-01T00:00:00.000Z',
                retryCount: 0,
                maxRetries: 3,
              },
              params: {
                resourceId: {
                  $var: 'r1',
                },
                motivation: 'highlighting',
              },
              startedAt: '2026-01-01T00:00:01.000Z',
              progress: {},
            },
          },
        },
        {
          let: {
            spent: {
              status: 'running',
              metadata: {
                id: 'job-2',
                type: 'mark',
                userId: {
                  $var: 'client',
                },
                created: '2026-01-01T00:00:00.000Z',
                retryCount: 3,
                maxRetries: 3,
              },
              params: {
                resourceId: {
                  $var: 'r1',
                },
                motivation: 'highlighting',
              },
              startedAt: '2026-01-01T00:00:01.000Z',
              progress: {},
            },
          },
        },
        {
          let: {
            withheld: {
              status: 'running',
              metadata: {
                id: 'job-3',
                type: 'mark',
                userId: {
                  $var: 'client',
                },
                created: '2026-01-01T00:00:00.000Z',
                retryCount: 1,
                maxRetries: 3,
              },
              params: {
                resourceId: {
                  $var: 'r1',
                },
                motivation: 'highlighting',
              },
              startedAt: '2026-01-01T00:00:01.000Z',
              progress: {},
            },
          },
        },
        {
          backend: 'listen',
          with: {
            channels: ['job:claim'],
          },
        },
        {
          driver: 'open',
          with: {
            timing: {
              reconnectMs: 50,
              lazyRemoveMs: 50,
            },
          },
        },
        {
          wire: 'POST /bus/subscribe',
          status: 200,
          body: {
            clientId: {
              $var: 'clientId',
            },
            global: [
              'job:cancel-requested',
              'job:claim-failed',
              'job:claimed',
              'job:queued',
            ],
            scoped: [],
            pendingReplies: [],
          },
        },
        {
          state: 'open',
        },
        {
          driver: 'claim',
          with: {
            accepts: {
              $var: 'accepts',
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:claim',
            payload: {
              accepts: {
                $var: 'accepts',
              },
            },
            correlationId: {
              $var: 'c1',
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          backend: 'emit',
          with: {
            channel: 'job:claimed',
            correlationId: {
              $var: 'c1',
            },
            payload: {
              response: {
                $var: 'job',
              },
            },
          },
        },
        {
          claimed: {
            jobId: 'job-1',
            jobType: 'mark',
            resourceId: {
              $var: 'r1',
            },
            params: {
              resourceId: {
                $var: 'r1',
              },
              motivation: 'highlighting',
            },
            completedUnits: [],
            unitCursors: {},
            retryCount: 0,
            maxRetries: 3,
            description: {
              motivation: 'highlighting',
            },
          },
        },
        {
          driver: 'fail',
          with: {
            error: 'the resource has no text',
            failureClass: 'deterministic',
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:fail',
            payload: {
              resourceId: {
                $var: 'r1',
              },
              jobId: 'job-1',
              jobType: 'mark',
              attempt: 1,
              error: 'the resource has no text',
              failureClass: 'deterministic',
              willRetry: false,
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:claim',
            payload: {
              accepts: {
                $var: 'accepts',
              },
            },
            correlationId: {
              $var: 'c2',
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          backend: 'emit',
          with: {
            channel: 'job:claimed',
            correlationId: {
              $var: 'c2',
            },
            payload: {
              response: {
                $var: 'spent',
              },
            },
          },
        },
        {
          claimed: {
            jobId: 'job-2',
            jobType: 'mark',
            resourceId: {
              $var: 'r1',
            },
            params: {
              $var: '_',
            },
            completedUnits: [],
            unitCursors: {},
            retryCount: 3,
            maxRetries: 3,
            description: {
              motivation: 'highlighting',
            },
          },
        },
        {
          driver: 'fail',
          with: {
            error: 'the model timed out',
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:fail',
            payload: {
              resourceId: {
                $var: 'r1',
              },
              jobId: 'job-2',
              jobType: 'mark',
              attempt: 4,
              error: 'the model timed out',
              willRetry: false,
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:claim',
            payload: {
              accepts: {
                $var: 'accepts',
              },
            },
            correlationId: {
              $var: 'c3',
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          backend: 'emit',
          with: {
            channel: 'job:claimed',
            correlationId: {
              $var: 'c3',
            },
            payload: {
              response: {
                $var: 'withheld',
              },
            },
          },
        },
        {
          claimed: {
            jobId: 'job-3',
            jobType: 'mark',
            resourceId: {
              $var: 'r1',
            },
            params: {
              $var: '_',
            },
            completedUnits: [],
            unitCursors: {},
            retryCount: 1,
            maxRetries: 3,
            description: {
              motivation: 'highlighting',
            },
          },
        },
        {
          driver: 'fail',
          with: {
            error: 'The provider withheld its answer: refusal',
            failureClass: 'withheld',
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:fail',
            payload: {
              resourceId: {
                $var: 'r1',
              },
              jobId: 'job-3',
              jobType: 'mark',
              attempt: 2,
              error: 'The provider withheld its answer: refusal',
              failureClass: 'withheld',
              willRetry: false,
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:claim',
            payload: {
              accepts: {
                $var: 'accepts',
              },
            },
            correlationId: {
              $var: 'c4',
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          backend: 'emit',
          with: {
            channel: 'job:claim-failed',
            correlationId: {
              $var: 'c4',
            },
            payload: {
              message: 'No pending job matches',
              code: 'none-pending',
            },
          },
        },
        {
          quiet: 200,
        },
      ],
    },
  },
  {
    file: 'conformance/worker/cases/fail-will-retry.json',
    json: {
      about:
        "a failure carries its error, its class and its checkpoint, and says it will be retried while the record's budget has room and the failure is not deterministic",
      source: 'contract/WORKER-CONTRACT.md § The lifecycle',
      steps: [
        {
          let: {
            accepts: [
              {
                jobType: 'mark',
                params: {
                  motivation: 'highlighting',
                },
              },
            ],
          },
        },
        {
          let: {
            job: {
              status: 'running',
              metadata: {
                id: 'job-1',
                type: 'mark',
                userId: {
                  $var: 'client',
                },
                created: '2026-01-01T00:00:00.000Z',
                retryCount: 0,
                maxRetries: 3,
              },
              params: {
                resourceId: {
                  $var: 'r1',
                },
                motivation: 'highlighting',
              },
              startedAt: '2026-01-01T00:00:01.000Z',
              progress: {},
            },
          },
        },
        {
          backend: 'listen',
          with: {
            channels: ['job:claim'],
          },
        },
        {
          driver: 'open',
          with: {
            timing: {
              reconnectMs: 50,
              lazyRemoveMs: 50,
            },
          },
        },
        {
          wire: 'POST /bus/subscribe',
          status: 200,
          body: {
            clientId: {
              $var: 'clientId',
            },
            global: [
              'job:cancel-requested',
              'job:claim-failed',
              'job:claimed',
              'job:queued',
            ],
            scoped: [],
            pendingReplies: [],
          },
        },
        {
          state: 'open',
        },
        {
          driver: 'claim',
          with: {
            accepts: {
              $var: 'accepts',
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:claim',
            payload: {
              accepts: {
                $var: 'accepts',
              },
            },
            correlationId: {
              $var: 'c1',
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          backend: 'emit',
          with: {
            channel: 'job:claimed',
            correlationId: {
              $var: 'c1',
            },
            payload: {
              response: {
                $var: 'job',
              },
            },
          },
        },
        {
          claimed: {
            jobId: 'job-1',
            jobType: 'mark',
            resourceId: {
              $var: 'r1',
            },
            params: {
              resourceId: {
                $var: 'r1',
              },
              motivation: 'highlighting',
            },
            completedUnits: [],
            unitCursors: {},
            retryCount: 0,
            maxRetries: 3,
            description: {
              motivation: 'highlighting',
            },
          },
        },
        {
          driver: 'fail',
          with: {
            error: 'the model timed out',
            failureClass: 'transient',
            completedUnits: ['Person'],
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:fail',
            payload: {
              resourceId: {
                $var: 'r1',
              },
              jobId: 'job-1',
              jobType: 'mark',
              attempt: 1,
              error: 'the model timed out',
              completedUnits: ['Person'],
              failureClass: 'transient',
              willRetry: true,
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:claim',
            payload: {
              accepts: {
                $var: 'accepts',
              },
            },
            correlationId: {
              $var: 'c2',
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          backend: 'emit',
          with: {
            channel: 'job:claim-failed',
            correlationId: {
              $var: 'c2',
            },
            payload: {
              message: 'No pending job matches',
              code: 'none-pending',
            },
          },
        },
        {
          quiet: 200,
        },
      ],
    },
  },
  {
    file: 'conformance/worker/cases/handover.json',
    json: {
      about:
        'a stream that hands over to a new connection without closing has not opened again, and causes no claim',
      source: 'contract/WORKER-CONTRACT.md § Claiming',
      steps: [
        {
          let: {
            accepts: [
              {
                jobType: 'mark',
                params: {
                  motivation: 'highlighting',
                },
              },
            ],
          },
        },
        {
          backend: 'listen',
          with: {
            channels: ['job:claim'],
          },
        },
        {
          driver: 'open',
          with: {
            timing: {
              reconnectMs: 50,
              lazyRemoveMs: 50,
              lingerMs: 50,
            },
          },
        },
        {
          wire: 'POST /bus/subscribe',
          status: 200,
          body: {
            clientId: {
              $var: 'clientId',
            },
            global: [
              'job:cancel-requested',
              'job:claim-failed',
              'job:claimed',
              'job:queued',
            ],
            scoped: [],
            pendingReplies: [],
          },
        },
        {
          state: 'open',
        },
        {
          driver: 'claim',
          with: {
            accepts: {
              $var: 'accepts',
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:claim',
            payload: {
              accepts: {
                $var: 'accepts',
              },
            },
            correlationId: {
              $var: 'c1',
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          backend: 'emit',
          with: {
            channel: 'job:claim-failed',
            correlationId: {
              $var: 'c1',
            },
            payload: {
              message: 'No pending job matches',
              code: 'none-pending',
            },
          },
        },
        {
          driver: 'subscribe-resource',
          with: {
            resource: {
              $var: 'r1',
            },
          },
        },
        {
          wire: 'POST /bus/subscribe',
          at: 'live',
          status: 200,
          body: {
            clientId: {
              $var: 'clientId',
            },
            global: [
              'job:cancel-requested',
              'job:claim-failed',
              'job:claimed',
              'job:queued',
            ],
            scoped: [
              {
                scope: {
                  $var: 'r1',
                },
                channels: {
                  $var: 'resourceScopedChannels',
                },
              },
            ],
            pendingReplies: [],
          },
        },
        {
          stays: 'open',
        },
        {
          quiet: 400,
        },
      ],
    },
  },
  {
    file: 'conformance/worker/cases/job-trace-dropped.json',
    json: {
      about:
        "a held job states a trace even where the tracer's sampler drops every span: each job whose reply carried no trace sends its messages in a fresh trace of its own, unsampled, which is no other job's, and the worker exports no span",
      source:
        'contract/WORKER-CONTRACT.md § Traces; contract/EVENT-BUS.md § Trace context on a relayed frame',
      telemetry: 'dropped',
      steps: [
        {
          let: {
            accepts: [
              {
                jobType: 'mark',
                params: {
                  motivation: 'highlighting',
                },
              },
            ],
          },
        },
        {
          let: {
            job1: {
              status: 'running',
              metadata: {
                id: 'job-1',
                type: 'mark',
                userId: {
                  $var: 'client',
                },
                created: '2026-01-01T00:00:00.000Z',
                retryCount: 0,
                maxRetries: 3,
              },
              params: {
                resourceId: {
                  $var: 'r1',
                },
                motivation: 'highlighting',
              },
              startedAt: '2026-01-01T00:00:01.000Z',
              progress: {},
            },
          },
        },
        {
          let: {
            job2: {
              status: 'running',
              metadata: {
                id: 'job-2',
                type: 'mark',
                userId: {
                  $var: 'client',
                },
                created: '2026-01-01T00:00:00.000Z',
                retryCount: 0,
                maxRetries: 3,
              },
              params: {
                resourceId: {
                  $var: 'r2',
                },
                motivation: 'highlighting',
              },
              startedAt: '2026-01-01T00:00:01.000Z',
              progress: {},
            },
          },
        },
        {
          backend: 'listen',
          with: {
            channels: ['job:claim'],
          },
        },
        {
          driver: 'open',
          with: {
            timing: {
              reconnectMs: 50,
              lazyRemoveMs: 50,
            },
          },
        },
        {
          wire: 'POST /bus/subscribe',
          status: 200,
          body: {
            clientId: {
              $var: 'clientId',
            },
            global: [
              'job:cancel-requested',
              'job:claim-failed',
              'job:claimed',
              'job:queued',
            ],
            scoped: [],
            pendingReplies: [],
          },
        },
        {
          state: 'open',
        },
        {
          driver: 'claim',
          with: {
            accepts: {
              $var: 'accepts',
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:claim',
            payload: {
              accepts: {
                $var: 'accepts',
              },
            },
            correlationId: {
              $var: 'c1',
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          backend: 'carry',
          with: {
            frame: {
              channel: 'job:claimed',
              correlationId: {
                $var: 'c1',
              },
              payload: {
                response: {
                  $var: 'job1',
                },
              },
            },
          },
        },
        {
          claimed: {
            jobId: 'job-1',
            jobType: 'mark',
            resourceId: {
              $var: 'r1',
            },
            params: {
              resourceId: {
                $var: 'r1',
              },
              motivation: 'highlighting',
            },
            completedUnits: [],
            unitCursors: {},
            retryCount: 0,
            maxRetries: 3,
            description: {
              motivation: 'highlighting',
            },
          },
        },
        {
          driver: 'start',
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:start',
            payload: {
              resourceId: {
                $var: 'r1',
              },
              jobId: 'job-1',
              jobType: 'mark',
              attempt: 1,
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          driver: 'complete',
          with: {
            result: {
              found: 9,
              persisted: 7,
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:complete',
            payload: {
              resourceId: {
                $var: 'r1',
              },
              jobId: 'job-1',
              jobType: 'mark',
              attempt: 1,
              result: {
                found: 9,
                persisted: 7,
              },
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:claim',
            payload: {
              accepts: {
                $var: 'accepts',
              },
            },
            correlationId: {
              $var: 'c2',
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          backend: 'carry',
          with: {
            frame: {
              channel: 'job:claimed',
              correlationId: {
                $var: 'c2',
              },
              payload: {
                response: {
                  $var: 'job2',
                },
              },
            },
          },
        },
        {
          claimed: {
            jobId: 'job-2',
            jobType: 'mark',
            resourceId: {
              $var: 'r2',
            },
            params: {
              resourceId: {
                $var: 'r2',
              },
              motivation: 'highlighting',
            },
            completedUnits: [],
            unitCursors: {},
            retryCount: 0,
            maxRetries: 3,
            description: {
              motivation: 'highlighting',
            },
          },
        },
        {
          driver: 'start',
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:start',
            payload: {
              resourceId: {
                $var: 'r2',
              },
              jobId: 'job-2',
              jobType: 'mark',
              attempt: 1,
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          driver: 'complete',
          with: {
            result: {
              found: 2,
              persisted: 2,
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:complete',
            payload: {
              resourceId: {
                $var: 'r2',
              },
              jobId: 'job-2',
              jobType: 'mark',
              attempt: 1,
              result: {
                found: 2,
                persisted: 2,
              },
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:claim',
            payload: {
              accepts: {
                $var: 'accepts',
              },
            },
            correlationId: {
              $var: 'c3',
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          backend: 'emit',
          with: {
            channel: 'job:claim-failed',
            correlationId: {
              $var: 'c3',
            },
            payload: {
              message: 'No pending job matches',
              code: 'none-pending',
            },
          },
        },
        {
          quiet: 200,
        },
      ],
    },
  },
  {
    file: 'conformance/worker/cases/job-trace-elsewhere.json',
    json: {
      about:
        "a held job sends every message in its own trace, whatever trace the code sending it is in: its progress, a commit and its completion, each sent from code running in another trace, are sent in the job's",
      source: 'contract/WORKER-CONTRACT.md § Traces',
      telemetry: 'recorded',
      steps: [
        {
          let: {
            accepts: [
              {
                jobType: 'mark',
                params: {
                  motivation: 'highlighting',
                },
              },
            ],
          },
        },
        {
          let: {
            elsewhere:
              '00-0af7651916cd43dd8448eb211c80319c-b7ad6b7169203331-01',
          },
        },
        {
          let: {
            job: {
              status: 'running',
              metadata: {
                id: 'job-1',
                type: 'mark',
                userId: {
                  $var: 'client',
                },
                created: '2026-01-01T00:00:00.000Z',
                retryCount: 0,
                maxRetries: 3,
              },
              params: {
                resourceId: {
                  $var: 'r1',
                },
                motivation: 'highlighting',
              },
              startedAt: '2026-01-01T00:00:01.000Z',
              progress: {},
            },
          },
        },
        {
          let: {
            first: {
              '@context': 'http://www.w3.org/ns/anno.jsonld',
              type: 'Annotation',
              id: 'ann-1',
              motivation: 'highlighting',
              target: {
                source: {
                  $var: 'r1',
                },
                selector: {
                  type: 'TextQuoteSelector',
                  exact: 'the words of annotation 1',
                },
              },
              created: '2026-01-01T00:00:00.000Z',
            },
          },
        },
        {
          let: {
            last: {
              '@context': 'http://www.w3.org/ns/anno.jsonld',
              type: 'Annotation',
              id: 'ann-2',
              motivation: 'highlighting',
              target: {
                source: {
                  $var: 'r1',
                },
                selector: {
                  type: 'TextQuoteSelector',
                  exact: 'the words of annotation 2',
                },
              },
              created: '2026-01-01T00:00:00.000Z',
            },
          },
        },
        {
          backend: 'listen',
          with: {
            channels: ['job:claim', 'mark:commit'],
          },
        },
        {
          driver: 'open',
          with: {
            commits: true,
            timing: {
              reconnectMs: 50,
              lazyRemoveMs: 50,
            },
          },
        },
        {
          wire: 'POST /bus/subscribe',
          status: 200,
          body: {
            clientId: {
              $var: 'clientId',
            },
            global: [
              'browse:annotation-failed',
              'browse:annotation-result',
              'job:cancel-requested',
              'job:claim-failed',
              'job:claimed',
              'job:queued',
              'mark:commit-failed',
              'mark:commit-ok',
            ],
            scoped: [],
            pendingReplies: [],
          },
        },
        {
          state: 'open',
        },
        {
          driver: 'claim',
          with: {
            accepts: {
              $var: 'accepts',
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:claim',
            payload: {
              accepts: {
                $var: 'accepts',
              },
            },
            correlationId: {
              $var: 'c1',
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          backend: 'carry',
          with: {
            frame: {
              channel: 'job:claimed',
              correlationId: {
                $var: 'c1',
              },
              payload: {
                response: {
                  $var: 'job',
                },
              },
            },
          },
        },
        {
          claimed: {
            jobId: 'job-1',
            jobType: 'mark',
            resourceId: {
              $var: 'r1',
            },
            params: {
              resourceId: {
                $var: 'r1',
              },
              motivation: 'highlighting',
            },
            completedUnits: [],
            unitCursors: {},
            retryCount: 0,
            maxRetries: 3,
            description: {
              motivation: 'highlighting',
            },
          },
        },
        {
          driver: 'start',
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:start',
            payload: {
              resourceId: {
                $var: 'r1',
              },
              jobId: 'job-1',
              jobType: 'mark',
              attempt: 1,
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          driver: 'progress',
          with: {
            percentage: 40,
            continuing: {
              $var: 'elsewhere',
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:report-progress',
            payload: {
              resourceId: {
                $var: 'r1',
              },
              jobId: 'job-1',
              jobType: 'mark',
              attempt: 1,
              percentage: 40,
              progress: {
                percentage: 40,
              },
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          driver: 'commit',
          with: {
            resourceId: {
              $var: 'r1',
            },
            annotations: [
              {
                $var: 'first',
              },
              {
                $var: 'last',
              },
            ],
            continuing: {
              $var: 'elsewhere',
            },
          },
          as: 'commit',
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'mark:commit',
            payload: {
              resourceId: {
                $var: 'r1',
              },
              annotations: [
                {
                  $var: 'first',
                },
                {
                  $var: 'last',
                },
              ],
              jobId: 'job-1',
            },
            correlationId: {
              $var: 'm1',
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          quiet: 150,
        },
        {
          backend: 'emit',
          with: {
            channel: 'mark:commit-ok',
            correlationId: {
              $var: 'm1',
            },
            payload: {
              response: {
                persisted: 2,
                annotationIds: ['ann-1', 'ann-2'],
              },
            },
          },
        },
        {
          settles: 'commit',
          returns: null,
        },
        {
          driver: 'complete',
          with: {
            result: {
              found: 2,
              persisted: 2,
            },
            continuing: {
              $var: 'elsewhere',
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:complete',
            payload: {
              resourceId: {
                $var: 'r1',
              },
              jobId: 'job-1',
              jobType: 'mark',
              attempt: 1,
              result: {
                found: 2,
                persisted: 2,
              },
              durability: 'acknowledged',
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:claim',
            payload: {
              accepts: {
                $var: 'accepts',
              },
            },
            correlationId: {
              $var: 'c2',
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          backend: 'emit',
          with: {
            channel: 'job:claim-failed',
            correlationId: {
              $var: 'c2',
            },
            payload: {
              message: 'No pending job matches',
              code: 'none-pending',
            },
          },
        },
        {
          quiet: 200,
        },
      ],
    },
  },
  {
    file: 'conformance/worker/cases/job-trace-traceless.json',
    json: {
      about:
        "a job whose reply carried no trace has a trace of its own all the same: every message it sends, the job:fail the SDK makes for params that are not its job type's among them, is sent in one trace, which is no claim's and no other job's",
      source: 'contract/WORKER-CONTRACT.md § Traces',
      telemetry: 'recorded',
      steps: [
        {
          let: {
            accepts: [
              {
                jobType: 'mark',
                params: {
                  motivation: 'highlighting',
                },
              },
              {
                jobType: 'yield',
              },
            ],
          },
        },
        {
          let: {
            untitled: {
              status: 'running',
              metadata: {
                id: 'job-1',
                type: 'yield',
                userId: {
                  $var: 'client',
                },
                created: '2026-01-01T00:00:00.000Z',
                retryCount: 0,
                maxRetries: 3,
              },
              params: {
                resourceId: {
                  $var: 'r1',
                },
                storageUri: 'file://generated/one.md',
                context: {
                  focus: {
                    kind: 'resource',
                    resource: {
                      '@context': 'https://schema.org/',
                      '@id': {
                        $var: 'r1',
                      },
                      name: 'one',
                      representations: [],
                    },
                  },
                  graph: {
                    nodes: [],
                    edges: [],
                  },
                  metadata: {},
                },
              },
              startedAt: '2026-01-01T00:00:01.000Z',
              progress: {},
            },
          },
        },
        {
          let: {
            job2: {
              status: 'running',
              metadata: {
                id: 'job-2',
                type: 'mark',
                userId: {
                  $var: 'client',
                },
                created: '2026-01-01T00:00:00.000Z',
                retryCount: 0,
                maxRetries: 3,
              },
              params: {
                resourceId: {
                  $var: 'r2',
                },
                motivation: 'highlighting',
              },
              startedAt: '2026-01-01T00:00:01.000Z',
              progress: {},
            },
          },
        },
        {
          backend: 'listen',
          with: {
            channels: ['job:claim'],
          },
        },
        {
          driver: 'open',
          with: {
            timing: {
              reconnectMs: 50,
              lazyRemoveMs: 50,
            },
          },
        },
        {
          wire: 'POST /bus/subscribe',
          status: 200,
          body: {
            clientId: {
              $var: 'clientId',
            },
            global: [
              'job:cancel-requested',
              'job:claim-failed',
              'job:claimed',
              'job:queued',
            ],
            scoped: [],
            pendingReplies: [],
          },
        },
        {
          state: 'open',
        },
        {
          driver: 'claim',
          with: {
            accepts: {
              $var: 'accepts',
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:claim',
            payload: {
              accepts: {
                $var: 'accepts',
              },
            },
            correlationId: {
              $var: 'c1',
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          backend: 'carry',
          with: {
            frame: {
              channel: 'job:claimed',
              correlationId: {
                $var: 'c1',
              },
              payload: {
                response: {
                  $var: 'untitled',
                },
              },
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:fail',
            payload: {
              resourceId: {
                $var: 'r1',
              },
              jobId: 'job-1',
              jobType: 'yield',
              attempt: 1,
              error:
                "the params of a `yield` job are not `GenerationJobParams`'s: it has no `title`",
              failureClass: 'deterministic',
              willRetry: false,
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:claim',
            payload: {
              accepts: {
                $var: 'accepts',
              },
            },
            correlationId: {
              $var: 'c2',
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          backend: 'carry',
          with: {
            frame: {
              channel: 'job:claimed',
              correlationId: {
                $var: 'c2',
              },
              payload: {
                response: {
                  $var: 'job2',
                },
              },
            },
          },
        },
        {
          claimed: {
            jobId: 'job-2',
            jobType: 'mark',
            resourceId: {
              $var: 'r2',
            },
            params: {
              resourceId: {
                $var: 'r2',
              },
              motivation: 'highlighting',
            },
            completedUnits: [],
            unitCursors: {},
            retryCount: 0,
            maxRetries: 3,
            description: {
              motivation: 'highlighting',
            },
          },
        },
        {
          driver: 'start',
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:start',
            payload: {
              resourceId: {
                $var: 'r2',
              },
              jobId: 'job-2',
              jobType: 'mark',
              attempt: 1,
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          driver: 'complete',
          with: {
            result: {
              found: 9,
              persisted: 7,
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:complete',
            payload: {
              resourceId: {
                $var: 'r2',
              },
              jobId: 'job-2',
              jobType: 'mark',
              attempt: 1,
              result: {
                found: 9,
                persisted: 7,
              },
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:claim',
            payload: {
              accepts: {
                $var: 'accepts',
              },
            },
            correlationId: {
              $var: 'c3',
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          backend: 'emit',
          with: {
            channel: 'job:claim-failed',
            correlationId: {
              $var: 'c3',
            },
            payload: {
              message: 'No pending job matches',
              code: 'none-pending',
            },
          },
        },
        {
          quiet: 200,
        },
      ],
    },
  },
  {
    file: 'conformance/worker/cases/job-trace-untraced.json',
    json: {
      about:
        "a held job states a trace even where no tracer is installed: each job whose reply carried no trace sends its messages in a fresh trace of its own, unsampled, which is no other job's",
      source:
        'contract/WORKER-CONTRACT.md § Traces; contract/EVENT-BUS.md § Trace context on a relayed frame',
      steps: [
        {
          let: {
            accepts: [
              {
                jobType: 'mark',
                params: {
                  motivation: 'highlighting',
                },
              },
            ],
          },
        },
        {
          let: {
            job1: {
              status: 'running',
              metadata: {
                id: 'job-1',
                type: 'mark',
                userId: {
                  $var: 'client',
                },
                created: '2026-01-01T00:00:00.000Z',
                retryCount: 0,
                maxRetries: 3,
              },
              params: {
                resourceId: {
                  $var: 'r1',
                },
                motivation: 'highlighting',
              },
              startedAt: '2026-01-01T00:00:01.000Z',
              progress: {},
            },
          },
        },
        {
          let: {
            job2: {
              status: 'running',
              metadata: {
                id: 'job-2',
                type: 'mark',
                userId: {
                  $var: 'client',
                },
                created: '2026-01-01T00:00:00.000Z',
                retryCount: 0,
                maxRetries: 3,
              },
              params: {
                resourceId: {
                  $var: 'r2',
                },
                motivation: 'highlighting',
              },
              startedAt: '2026-01-01T00:00:01.000Z',
              progress: {},
            },
          },
        },
        {
          backend: 'listen',
          with: {
            channels: ['job:claim'],
          },
        },
        {
          driver: 'open',
          with: {
            timing: {
              reconnectMs: 50,
              lazyRemoveMs: 50,
            },
          },
        },
        {
          wire: 'POST /bus/subscribe',
          status: 200,
          body: {
            clientId: {
              $var: 'clientId',
            },
            global: [
              'job:cancel-requested',
              'job:claim-failed',
              'job:claimed',
              'job:queued',
            ],
            scoped: [],
            pendingReplies: [],
          },
        },
        {
          state: 'open',
        },
        {
          driver: 'claim',
          with: {
            accepts: {
              $var: 'accepts',
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:claim',
            payload: {
              accepts: {
                $var: 'accepts',
              },
            },
            correlationId: {
              $var: 'c1',
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          backend: 'carry',
          with: {
            frame: {
              channel: 'job:claimed',
              correlationId: {
                $var: 'c1',
              },
              payload: {
                response: {
                  $var: 'job1',
                },
              },
            },
          },
        },
        {
          claimed: {
            jobId: 'job-1',
            jobType: 'mark',
            resourceId: {
              $var: 'r1',
            },
            params: {
              resourceId: {
                $var: 'r1',
              },
              motivation: 'highlighting',
            },
            completedUnits: [],
            unitCursors: {},
            retryCount: 0,
            maxRetries: 3,
            description: {
              motivation: 'highlighting',
            },
          },
        },
        {
          driver: 'start',
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:start',
            payload: {
              resourceId: {
                $var: 'r1',
              },
              jobId: 'job-1',
              jobType: 'mark',
              attempt: 1,
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          driver: 'complete',
          with: {
            result: {
              found: 9,
              persisted: 7,
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:complete',
            payload: {
              resourceId: {
                $var: 'r1',
              },
              jobId: 'job-1',
              jobType: 'mark',
              attempt: 1,
              result: {
                found: 9,
                persisted: 7,
              },
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:claim',
            payload: {
              accepts: {
                $var: 'accepts',
              },
            },
            correlationId: {
              $var: 'c2',
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          backend: 'carry',
          with: {
            frame: {
              channel: 'job:claimed',
              correlationId: {
                $var: 'c2',
              },
              payload: {
                response: {
                  $var: 'job2',
                },
              },
            },
          },
        },
        {
          claimed: {
            jobId: 'job-2',
            jobType: 'mark',
            resourceId: {
              $var: 'r2',
            },
            params: {
              resourceId: {
                $var: 'r2',
              },
              motivation: 'highlighting',
            },
            completedUnits: [],
            unitCursors: {},
            retryCount: 0,
            maxRetries: 3,
            description: {
              motivation: 'highlighting',
            },
          },
        },
        {
          driver: 'start',
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:start',
            payload: {
              resourceId: {
                $var: 'r2',
              },
              jobId: 'job-2',
              jobType: 'mark',
              attempt: 1,
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          driver: 'complete',
          with: {
            result: {
              found: 2,
              persisted: 2,
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:complete',
            payload: {
              resourceId: {
                $var: 'r2',
              },
              jobId: 'job-2',
              jobType: 'mark',
              attempt: 1,
              result: {
                found: 2,
                persisted: 2,
              },
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:claim',
            payload: {
              accepts: {
                $var: 'accepts',
              },
            },
            correlationId: {
              $var: 'c3',
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          backend: 'emit',
          with: {
            channel: 'job:claim-failed',
            correlationId: {
              $var: 'c3',
            },
            payload: {
              message: 'No pending job matches',
              code: 'none-pending',
            },
          },
        },
        {
          quiet: 200,
        },
      ],
    },
  },
  {
    file: 'conformance/worker/cases/job-trace.json',
    json: {
      about:
        'each job a worker runs has a trace of its own: no two of its claims are in one trace, none is in the trace of a job it did not hand over, and a job is run in the trace of the claim that handed it over',
      source: 'contract/WORKER-CONTRACT.md § Traces',
      telemetry: 'recorded',
      steps: [
        {
          let: {
            accepts: [
              {
                jobType: 'mark',
                params: {
                  motivation: 'highlighting',
                },
              },
            ],
          },
        },
        {
          let: {
            job1: {
              status: 'running',
              metadata: {
                id: 'job-1',
                type: 'mark',
                userId: {
                  $var: 'client',
                },
                created: '2026-01-01T00:00:00.000Z',
                retryCount: 0,
                maxRetries: 3,
              },
              params: {
                resourceId: {
                  $var: 'r1',
                },
                motivation: 'highlighting',
              },
              startedAt: '2026-01-01T00:00:01.000Z',
              progress: {},
            },
          },
        },
        {
          let: {
            job2: {
              status: 'running',
              metadata: {
                id: 'job-2',
                type: 'mark',
                userId: {
                  $var: 'client',
                },
                created: '2026-01-01T00:00:00.000Z',
                retryCount: 0,
                maxRetries: 3,
              },
              params: {
                resourceId: {
                  $var: 'r2',
                },
                motivation: 'highlighting',
              },
              startedAt: '2026-01-01T00:00:01.000Z',
              progress: {},
            },
          },
        },
        {
          backend: 'listen',
          with: {
            channels: ['job:claim'],
          },
        },
        {
          driver: 'open',
          with: {
            timing: {
              reconnectMs: 50,
              lazyRemoveMs: 50,
            },
          },
        },
        {
          wire: 'POST /bus/subscribe',
          status: 200,
          body: {
            clientId: {
              $var: 'clientId',
            },
            global: [
              'job:cancel-requested',
              'job:claim-failed',
              'job:claimed',
              'job:queued',
            ],
            scoped: [],
            pendingReplies: [],
          },
        },
        {
          state: 'open',
        },
        {
          driver: 'claim',
          with: {
            accepts: {
              $var: 'accepts',
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:claim',
            payload: {
              accepts: {
                $var: 'accepts',
              },
            },
            correlationId: {
              $var: 'c1',
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          backend: 'emit',
          with: {
            channel: 'job:claimed',
            correlationId: {
              $var: 'c1',
            },
            payload: {
              response: {
                $var: 'job1',
              },
            },
          },
        },
        {
          claimed: {
            jobId: 'job-1',
            jobType: 'mark',
            resourceId: {
              $var: 'r1',
            },
            params: {
              resourceId: {
                $var: 'r1',
              },
              motivation: 'highlighting',
            },
            completedUnits: [],
            unitCursors: {},
            retryCount: 0,
            maxRetries: 3,
            description: {
              motivation: 'highlighting',
            },
          },
        },
        {
          driver: 'start',
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:start',
            payload: {
              resourceId: {
                $var: 'r1',
              },
              jobId: 'job-1',
              jobType: 'mark',
              attempt: 1,
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          driver: 'complete',
          with: {
            result: {
              found: 9,
              persisted: 7,
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:complete',
            payload: {
              resourceId: {
                $var: 'r1',
              },
              jobId: 'job-1',
              jobType: 'mark',
              attempt: 1,
              result: {
                found: 9,
                persisted: 7,
              },
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:claim',
            payload: {
              accepts: {
                $var: 'accepts',
              },
            },
            correlationId: {
              $var: 'c2',
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          backend: 'emit',
          with: {
            channel: 'job:claimed',
            correlationId: {
              $var: 'c2',
            },
            payload: {
              response: {
                $var: 'job2',
              },
            },
          },
        },
        {
          claimed: {
            jobId: 'job-2',
            jobType: 'mark',
            resourceId: {
              $var: 'r2',
            },
            params: {
              resourceId: {
                $var: 'r2',
              },
              motivation: 'highlighting',
            },
            completedUnits: [],
            unitCursors: {},
            retryCount: 0,
            maxRetries: 3,
            description: {
              motivation: 'highlighting',
            },
          },
        },
        {
          driver: 'start',
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:start',
            payload: {
              resourceId: {
                $var: 'r2',
              },
              jobId: 'job-2',
              jobType: 'mark',
              attempt: 1,
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          driver: 'fail',
          with: {
            error: 'the model timed out',
            failureClass: 'transient',
            completedUnits: ['Person'],
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:fail',
            payload: {
              resourceId: {
                $var: 'r2',
              },
              jobId: 'job-2',
              jobType: 'mark',
              attempt: 1,
              error: 'the model timed out',
              completedUnits: ['Person'],
              failureClass: 'transient',
              willRetry: true,
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:claim',
            payload: {
              accepts: {
                $var: 'accepts',
              },
            },
            correlationId: {
              $var: 'c3',
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          backend: 'emit',
          with: {
            channel: 'job:claim-failed',
            correlationId: {
              $var: 'c3',
            },
            payload: {
              message: 'No pending job matches',
              code: 'none-pending',
            },
          },
        },
        {
          quiet: 200,
        },
      ],
    },
  },
  {
    file: 'conformance/worker/cases/lifecycle.json',
    json: {
      about:
        "a held job's lifecycle is one start, then progress and checkpoints, then one completion that states the job's type and its verb's result; every message is global and carries the job's identity; after it the worker claims again",
      source: 'contract/WORKER-CONTRACT.md § The lifecycle',
      steps: [
        {
          let: {
            accepts: [
              {
                jobType: 'mark',
                params: {
                  motivation: 'highlighting',
                },
              },
            ],
          },
        },
        {
          let: {
            job: {
              status: 'running',
              metadata: {
                id: 'job-1',
                type: 'mark',
                userId: {
                  $var: 'client',
                },
                created: '2026-01-01T00:00:00.000Z',
                retryCount: 0,
                maxRetries: 3,
              },
              params: {
                resourceId: {
                  $var: 'r1',
                },
                motivation: 'highlighting',
              },
              startedAt: '2026-01-01T00:00:01.000Z',
              progress: {},
            },
          },
        },
        {
          backend: 'listen',
          with: {
            channels: ['job:claim'],
          },
        },
        {
          driver: 'open',
          with: {
            timing: {
              reconnectMs: 50,
              lazyRemoveMs: 50,
            },
          },
        },
        {
          wire: 'POST /bus/subscribe',
          status: 200,
          body: {
            clientId: {
              $var: 'clientId',
            },
            global: [
              'job:cancel-requested',
              'job:claim-failed',
              'job:claimed',
              'job:queued',
            ],
            scoped: [],
            pendingReplies: [],
          },
        },
        {
          state: 'open',
        },
        {
          driver: 'claim',
          with: {
            accepts: {
              $var: 'accepts',
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:claim',
            payload: {
              accepts: {
                $var: 'accepts',
              },
            },
            correlationId: {
              $var: 'c1',
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          backend: 'emit',
          with: {
            channel: 'job:claimed',
            correlationId: {
              $var: 'c1',
            },
            payload: {
              response: {
                $var: 'job',
              },
            },
          },
        },
        {
          claimed: {
            jobId: 'job-1',
            jobType: 'mark',
            resourceId: {
              $var: 'r1',
            },
            params: {
              resourceId: {
                $var: 'r1',
              },
              motivation: 'highlighting',
            },
            completedUnits: [],
            unitCursors: {},
            retryCount: 0,
            maxRetries: 3,
            description: {
              motivation: 'highlighting',
            },
          },
        },
        {
          driver: 'start',
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:start',
            payload: {
              resourceId: {
                $var: 'r1',
              },
              jobId: 'job-1',
              jobType: 'mark',
              attempt: 1,
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          driver: 'progress',
          with: {
            percentage: 40,
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:report-progress',
            payload: {
              resourceId: {
                $var: 'r1',
              },
              jobId: 'job-1',
              jobType: 'mark',
              attempt: 1,
              percentage: 40,
              progress: {
                percentage: 40,
              },
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          driver: 'checkpoint',
          with: {
            completedUnits: ['Person'],
            unitCursors: {
              Person: {
                next: 5000,
                size: 900,
                found: 9,
                emitted: 7,
                errors: 2,
              },
              Place: {
                next: 1200,
                size: 800,
                found: 4,
                emitted: 3,
                errors: 0,
              },
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:checkpoint',
            payload: {
              jobId: 'job-1',
              completedUnits: ['Person'],
              unitCursors: {
                Person: {
                  next: 5000,
                  size: 900,
                  found: 9,
                  emitted: 7,
                  errors: 2,
                },
                Place: {
                  next: 1200,
                  size: 800,
                  found: 4,
                  emitted: 3,
                  errors: 0,
                },
              },
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          driver: 'complete',
          with: {
            result: {
              found: 9,
              persisted: 7,
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:complete',
            payload: {
              resourceId: {
                $var: 'r1',
              },
              jobId: 'job-1',
              jobType: 'mark',
              attempt: 1,
              result: {
                found: 9,
                persisted: 7,
              },
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:claim',
            payload: {
              accepts: {
                $var: 'accepts',
              },
            },
            correlationId: {
              $var: 'c2',
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          backend: 'emit',
          with: {
            channel: 'job:claim-failed',
            correlationId: {
              $var: 'c2',
            },
            payload: {
              message: 'No pending job matches',
              code: 'none-pending',
            },
          },
        },
        {
          quiet: 200,
        },
      ],
    },
  },
  {
    file: 'conformance/worker/cases/malformed-params.json',
    json: {
      about:
        "a claimed job whose params are not its job type's is never run: the worker emits no job:start, fails it at once as deterministic with the params' first fault, and goes on claiming",
      source: 'contract/WORKER-CONTRACT.md § The claimed record',
      steps: [
        {
          let: {
            accepts: [
              {
                jobType: 'mark',
                params: {
                  motivation: 'highlighting',
                },
              },
              {
                jobType: 'yield',
              },
            ],
          },
        },
        {
          let: {
            untitled: {
              status: 'running',
              metadata: {
                id: 'job-1',
                type: 'yield',
                userId: {
                  $var: 'client',
                },
                created: '2026-01-01T00:00:00.000Z',
                retryCount: 0,
                maxRetries: 3,
              },
              params: {
                resourceId: {
                  $var: 'r1',
                },
                storageUri: 'file://generated/one.md',
                context: {
                  focus: {
                    kind: 'resource',
                    resource: {
                      '@context': 'https://schema.org/',
                      '@id': {
                        $var: 'r1',
                      },
                      name: 'one',
                      representations: [],
                    },
                  },
                  graph: {
                    nodes: [],
                    edges: [],
                  },
                  metadata: {},
                },
              },
              startedAt: '2026-01-01T00:00:01.000Z',
              progress: {},
            },
          },
        },
        {
          let: {
            wordy: {
              status: 'running',
              metadata: {
                id: 'job-2',
                type: 'mark',
                userId: {
                  $var: 'client',
                },
                created: '2026-01-01T00:00:00.000Z',
                retryCount: 1,
                maxRetries: 3,
              },
              params: {
                resourceId: {
                  $var: 'r1',
                },
                motivation: 'highlighting',
                density: 'many',
              },
              startedAt: '2026-01-01T00:00:01.000Z',
              progress: {},
            },
          },
        },
        {
          backend: 'listen',
          with: {
            channels: ['job:claim'],
          },
        },
        {
          driver: 'open',
          with: {
            timing: {
              reconnectMs: 50,
              lazyRemoveMs: 50,
            },
          },
        },
        {
          wire: 'POST /bus/subscribe',
          status: 200,
          body: {
            clientId: {
              $var: 'clientId',
            },
            global: [
              'job:cancel-requested',
              'job:claim-failed',
              'job:claimed',
              'job:queued',
            ],
            scoped: [],
            pendingReplies: [],
          },
        },
        {
          state: 'open',
        },
        {
          driver: 'claim',
          with: {
            accepts: {
              $var: 'accepts',
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:claim',
            payload: {
              accepts: {
                $var: 'accepts',
              },
            },
            correlationId: {
              $var: 'c1',
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          backend: 'emit',
          with: {
            channel: 'job:claimed',
            correlationId: {
              $var: 'c1',
            },
            payload: {
              response: {
                $var: 'untitled',
              },
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:fail',
            payload: {
              resourceId: {
                $var: 'r1',
              },
              jobId: 'job-1',
              jobType: 'yield',
              attempt: 1,
              error:
                "the params of a `yield` job are not `GenerationJobParams`'s: it has no `title`",
              failureClass: 'deterministic',
              willRetry: false,
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:claim',
            payload: {
              accepts: {
                $var: 'accepts',
              },
            },
            correlationId: {
              $var: 'c2',
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          backend: 'emit',
          with: {
            channel: 'job:claimed',
            correlationId: {
              $var: 'c2',
            },
            payload: {
              response: {
                $var: 'wordy',
              },
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:fail',
            payload: {
              resourceId: {
                $var: 'r1',
              },
              jobId: 'job-2',
              jobType: 'mark',
              attempt: 2,
              error:
                "the params of a `mark` job are not `MarkJobParams`'s: its `density` is malformed",
              failureClass: 'deterministic',
              willRetry: false,
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:claim',
            payload: {
              accepts: {
                $var: 'accepts',
              },
            },
            correlationId: {
              $var: 'c3',
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          backend: 'emit',
          with: {
            channel: 'job:claim-failed',
            correlationId: {
              $var: 'c3',
            },
            payload: {
              message: 'No pending job matches',
              code: 'none-pending',
            },
          },
        },
        {
          quiet: 200,
        },
      ],
    },
  },
  {
    file: 'conformance/worker/cases/malformed-reply.json',
    json: {
      about:
        'a reply to a claim that names no job is refused where it arrives, never held, and the worker goes on claiming',
      source: 'contract/WORKER-CONTRACT.md § Claiming',
      steps: [
        {
          let: {
            accepts: [
              {
                jobType: 'mark',
                params: {
                  motivation: 'highlighting',
                },
              },
            ],
          },
        },
        {
          backend: 'listen',
          with: {
            channels: ['job:claim'],
          },
        },
        {
          driver: 'open',
          with: {
            timing: {
              reconnectMs: 50,
              lazyRemoveMs: 50,
            },
          },
        },
        {
          wire: 'POST /bus/subscribe',
          status: 200,
          body: {
            clientId: {
              $var: 'clientId',
            },
            global: [
              'job:cancel-requested',
              'job:claim-failed',
              'job:claimed',
              'job:queued',
            ],
            scoped: [],
            pendingReplies: [],
          },
        },
        {
          state: 'open',
        },
        {
          driver: 'claim',
          with: {
            accepts: {
              $var: 'accepts',
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:claim',
            payload: {
              accepts: {
                $var: 'accepts',
              },
            },
            correlationId: {
              $var: 'c1',
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          backend: 'emit',
          with: {
            channel: 'job:claimed',
            correlationId: {
              $var: 'c1',
            },
            payload: {
              response: {
                status: 'running',
                params: {
                  resourceId: {
                    $var: 'r1',
                  },
                },
              },
            },
          },
          turnedAway: 'refused',
        },
        {
          refused: {},
        },
        {
          quiet: 300,
        },
        {
          backend: 'emit',
          with: {
            channel: 'job:queued',
            payload: {
              jobId: 'job-9',
              jobType: 'mark',
              resourceId: {
                $var: 'r2',
              },
              userId: {
                $var: 'client',
              },
              params: {
                motivation: 'highlighting',
              },
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:claim',
            payload: {
              accepts: {
                $var: 'accepts',
              },
            },
            correlationId: {
              $var: 'c2',
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          backend: 'emit',
          with: {
            channel: 'job:claim-failed',
            correlationId: {
              $var: 'c2',
            },
            payload: {
              message: 'No pending job matches',
              code: 'none-pending',
            },
          },
        },
        {
          quiet: 200,
        },
      ],
    },
  },
  {
    file: 'conformance/worker/cases/none-pending.json',
    json: {
      about:
        'nothing pending is not a fault: the worker reports it to nobody and claims no more until its next idle moment',
      source: 'contract/WORKER-CONTRACT.md § Claiming',
      steps: [
        {
          let: {
            accepts: [
              {
                jobType: 'mark',
                params: {
                  motivation: 'highlighting',
                },
              },
            ],
          },
        },
        {
          backend: 'listen',
          with: {
            channels: ['job:claim'],
          },
        },
        {
          driver: 'open',
          with: {
            timing: {
              reconnectMs: 50,
              lazyRemoveMs: 50,
            },
          },
        },
        {
          wire: 'POST /bus/subscribe',
          status: 200,
          body: {
            clientId: {
              $var: 'clientId',
            },
            global: [
              'job:cancel-requested',
              'job:claim-failed',
              'job:claimed',
              'job:queued',
            ],
            scoped: [],
            pendingReplies: [],
          },
        },
        {
          state: 'open',
        },
        {
          driver: 'claim',
          with: {
            accepts: {
              $var: 'accepts',
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:claim',
            payload: {
              accepts: {
                $var: 'accepts',
              },
            },
            correlationId: {
              $var: 'c1',
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          backend: 'emit',
          with: {
            channel: 'job:claim-failed',
            correlationId: {
              $var: 'c1',
            },
            payload: {
              message: 'No pending job matches',
              code: 'none-pending',
            },
          },
        },
        {
          driver: 'sync',
        },
        {
          quiet: 400,
        },
      ],
    },
  },
  {
    file: 'conformance/worker/cases/one-claim-in-flight.json',
    json: {
      about:
        'one claim is in flight at a time: announcements that arrive before it is answered earn one more claim between them, made when it is answered with no job',
      source: 'contract/WORKER-CONTRACT.md § Claiming',
      steps: [
        {
          let: {
            accepts: [
              {
                jobType: 'mark',
                params: {
                  motivation: 'highlighting',
                },
              },
            ],
          },
        },
        {
          backend: 'listen',
          with: {
            channels: ['job:claim'],
          },
        },
        {
          driver: 'open',
          with: {
            timing: {
              reconnectMs: 50,
              lazyRemoveMs: 50,
            },
          },
        },
        {
          wire: 'POST /bus/subscribe',
          status: 200,
          body: {
            clientId: {
              $var: 'clientId',
            },
            global: [
              'job:cancel-requested',
              'job:claim-failed',
              'job:claimed',
              'job:queued',
            ],
            scoped: [],
            pendingReplies: [],
          },
        },
        {
          state: 'open',
        },
        {
          driver: 'claim',
          with: {
            accepts: {
              $var: 'accepts',
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:claim',
            payload: {
              accepts: {
                $var: 'accepts',
              },
            },
            correlationId: {
              $var: 'c1',
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          backend: 'emit',
          with: {
            channel: 'job:queued',
            payload: {
              jobId: 'job-9',
              jobType: 'mark',
              resourceId: {
                $var: 'r2',
              },
              userId: {
                $var: 'client',
              },
              params: {
                motivation: 'highlighting',
              },
            },
          },
        },
        {
          backend: 'emit',
          with: {
            channel: 'job:queued',
            payload: {
              jobId: 'job-9',
              jobType: 'mark',
              resourceId: {
                $var: 'r2',
              },
              userId: {
                $var: 'client',
              },
              params: {
                motivation: 'highlighting',
              },
            },
          },
        },
        {
          quiet: 300,
        },
        {
          backend: 'emit',
          with: {
            channel: 'job:claim-failed',
            correlationId: {
              $var: 'c1',
            },
            payload: {
              message: 'No pending job matches',
              code: 'none-pending',
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:claim',
            payload: {
              accepts: {
                $var: 'accepts',
              },
            },
            correlationId: {
              $var: 'c2',
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          backend: 'emit',
          with: {
            channel: 'job:claim-failed',
            correlationId: {
              $var: 'c2',
            },
            payload: {
              message: 'No pending job matches',
              code: 'none-pending',
            },
          },
        },
        {
          quiet: 300,
        },
      ],
    },
  },
  {
    file: 'conformance/worker/cases/refusal.json',
    json: {
      about:
        'a claim refused for any other reason is reported with its code, and the worker claims no more until its next idle moment',
      source: 'contract/WORKER-CONTRACT.md § Claiming',
      steps: [
        {
          let: {
            accepts: [
              {
                jobType: 'mark',
                params: {
                  motivation: 'highlighting',
                },
              },
            ],
          },
        },
        {
          backend: 'listen',
          with: {
            channels: ['job:claim'],
          },
        },
        {
          driver: 'open',
          with: {
            timing: {
              reconnectMs: 50,
              lazyRemoveMs: 50,
            },
          },
        },
        {
          wire: 'POST /bus/subscribe',
          status: 200,
          body: {
            clientId: {
              $var: 'clientId',
            },
            global: [
              'job:cancel-requested',
              'job:claim-failed',
              'job:claimed',
              'job:queued',
            ],
            scoped: [],
            pendingReplies: [],
          },
        },
        {
          state: 'open',
        },
        {
          driver: 'claim',
          with: {
            accepts: {
              $var: 'accepts',
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:claim',
            payload: {
              accepts: {
                $var: 'accepts',
              },
            },
            correlationId: {
              $var: 'c1',
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          backend: 'emit',
          with: {
            channel: 'job:claim-failed',
            correlationId: {
              $var: 'c1',
            },
            payload: {
              message:
                'job:claim refused: the caller is not a worker for this knowledge base',
              code: 'unauthorized',
            },
          },
        },
        {
          refused: {
            code: 'bus.unauthorized',
          },
        },
        {
          quiet: 400,
        },
        {
          backend: 'emit',
          with: {
            channel: 'job:queued',
            payload: {
              jobId: 'job-9',
              jobType: 'mark',
              resourceId: {
                $var: 'r2',
              },
              userId: {
                $var: 'client',
              },
              params: {
                motivation: 'highlighting',
              },
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:claim',
            payload: {
              accepts: {
                $var: 'accepts',
              },
            },
            correlationId: {
              $var: 'c2',
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          backend: 'emit',
          with: {
            channel: 'job:claim-failed',
            correlationId: {
              $var: 'c2',
            },
            payload: {
              message: 'No pending job matches',
              code: 'none-pending',
            },
          },
        },
        {
          quiet: 200,
        },
      ],
    },
  },
  {
    file: 'conformance/worker/cases/stall.json',
    json: {
      about:
        'a held job that shows no activity for the stall threshold is reported as stalled, and one that keeps reporting is not; an idle worker is never stalled',
      source: 'contract/WORKER-CONTRACT.md § Liveness',
      steps: [
        {
          let: {
            accepts: [
              {
                jobType: 'mark',
                params: {
                  motivation: 'highlighting',
                },
              },
            ],
          },
        },
        {
          let: {
            job: {
              status: 'running',
              metadata: {
                id: 'job-1',
                type: 'mark',
                userId: {
                  $var: 'client',
                },
                created: '2026-01-01T00:00:00.000Z',
                retryCount: 0,
                maxRetries: 3,
              },
              params: {
                resourceId: {
                  $var: 'r1',
                },
                motivation: 'highlighting',
              },
              startedAt: '2026-01-01T00:00:01.000Z',
              progress: {},
            },
          },
        },
        {
          backend: 'listen',
          with: {
            channels: ['job:claim'],
          },
        },
        {
          driver: 'open',
          with: {
            timing: {
              reconnectMs: 50,
              lazyRemoveMs: 50,
              heldJobStallMs: 600,
              heldJobStallCheckMs: 50,
            },
          },
        },
        {
          wire: 'POST /bus/subscribe',
          status: 200,
          body: {
            clientId: {
              $var: 'clientId',
            },
            global: [
              'job:cancel-requested',
              'job:claim-failed',
              'job:claimed',
              'job:queued',
            ],
            scoped: [],
            pendingReplies: [],
          },
        },
        {
          state: 'open',
        },
        {
          driver: 'claim',
          with: {
            accepts: {
              $var: 'accepts',
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:claim',
            payload: {
              accepts: {
                $var: 'accepts',
              },
            },
            correlationId: {
              $var: 'c1',
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          backend: 'emit',
          with: {
            channel: 'job:claim-failed',
            correlationId: {
              $var: 'c1',
            },
            payload: {
              message: 'No pending job matches',
              code: 'none-pending',
            },
          },
        },
        {
          quiet: 900,
        },
        {
          backend: 'emit',
          with: {
            channel: 'job:queued',
            payload: {
              jobId: 'job-9',
              jobType: 'mark',
              resourceId: {
                $var: 'r2',
              },
              userId: {
                $var: 'client',
              },
              params: {
                motivation: 'highlighting',
              },
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:claim',
            payload: {
              accepts: {
                $var: 'accepts',
              },
            },
            correlationId: {
              $var: 'c2',
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          backend: 'emit',
          with: {
            channel: 'job:claimed',
            correlationId: {
              $var: 'c2',
            },
            payload: {
              response: {
                $var: 'job',
              },
            },
          },
        },
        {
          claimed: {
            jobId: 'job-1',
            jobType: 'mark',
            resourceId: {
              $var: 'r1',
            },
            params: {
              resourceId: {
                $var: 'r1',
              },
              motivation: 'highlighting',
            },
            completedUnits: [],
            unitCursors: {},
            retryCount: 0,
            maxRetries: 3,
            description: {
              motivation: 'highlighting',
            },
          },
        },
        {
          quiet: 350,
        },
        {
          driver: 'progress',
          with: {
            percentage: 10,
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:report-progress',
            payload: {
              resourceId: {
                $var: 'r1',
              },
              jobId: 'job-1',
              jobType: 'mark',
              attempt: 1,
              percentage: 10,
              progress: {
                percentage: 10,
              },
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          quiet: 350,
        },
        {
          stalled: 'job-1',
        },
      ],
    },
  },
  {
    file: 'conformance/worker/cases/stop-while-held.json',
    json: {
      about:
        "a worker that stops while it holds a job fails the job first, stating no class, and says whether it will be retried from the record's budget",
      source: 'contract/WORKER-CONTRACT.md § The lifecycle',
      steps: [
        {
          let: {
            accepts: [
              {
                jobType: 'mark',
                params: {
                  motivation: 'highlighting',
                },
              },
            ],
          },
        },
        {
          let: {
            job: {
              status: 'running',
              metadata: {
                id: 'job-1',
                type: 'mark',
                userId: {
                  $var: 'client',
                },
                created: '2026-01-01T00:00:00.000Z',
                retryCount: 0,
                maxRetries: 1,
              },
              params: {
                resourceId: {
                  $var: 'r1',
                },
                motivation: 'highlighting',
              },
              startedAt: '2026-01-01T00:00:01.000Z',
              progress: {},
            },
          },
        },
        {
          backend: 'listen',
          with: {
            channels: ['job:claim'],
          },
        },
        {
          driver: 'open',
          with: {
            timing: {
              reconnectMs: 50,
              lazyRemoveMs: 50,
            },
          },
        },
        {
          wire: 'POST /bus/subscribe',
          status: 200,
          body: {
            clientId: {
              $var: 'clientId',
            },
            global: [
              'job:cancel-requested',
              'job:claim-failed',
              'job:claimed',
              'job:queued',
            ],
            scoped: [],
            pendingReplies: [],
          },
        },
        {
          state: 'open',
        },
        {
          driver: 'claim',
          with: {
            accepts: {
              $var: 'accepts',
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:claim',
            payload: {
              accepts: {
                $var: 'accepts',
              },
            },
            correlationId: {
              $var: 'c1',
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          backend: 'emit',
          with: {
            channel: 'job:claimed',
            correlationId: {
              $var: 'c1',
            },
            payload: {
              response: {
                $var: 'job',
              },
            },
          },
        },
        {
          claimed: {
            jobId: 'job-1',
            jobType: 'mark',
            resourceId: {
              $var: 'r1',
            },
            params: {
              resourceId: {
                $var: 'r1',
              },
              motivation: 'highlighting',
            },
            completedUnits: [],
            unitCursors: {},
            retryCount: 0,
            maxRetries: 1,
            description: {
              motivation: 'highlighting',
            },
          },
        },
        {
          driver: 'start',
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:start',
            payload: {
              resourceId: {
                $var: 'r1',
              },
              jobId: 'job-1',
              jobType: 'mark',
              attempt: 1,
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          driver: 'close',
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:fail',
            payload: {
              resourceId: {
                $var: 'r1',
              },
              jobId: 'job-1',
              jobType: 'mark',
              attempt: 1,
              error: {
                $var: '_',
              },
              willRetry: true,
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          quiet: 200,
        },
      ],
    },
  },
  {
    file: 'conformance/worker/cases/vitals.json',
    json: {
      about:
        'a worker can say when it last heard an announcement, claimed, was active and settled, what it holds and since when, and how many jobs it has completed',
      source: 'contract/WORKER-CONTRACT.md § Liveness',
      steps: [
        {
          let: {
            accepts: [
              {
                jobType: 'mark',
                params: {
                  motivation: 'highlighting',
                },
              },
            ],
          },
        },
        {
          let: {
            job: {
              status: 'running',
              metadata: {
                id: 'job-1',
                type: 'mark',
                userId: {
                  $var: 'client',
                },
                created: '2026-01-01T00:00:00.000Z',
                retryCount: 0,
                maxRetries: 3,
              },
              params: {
                resourceId: {
                  $var: 'r1',
                },
                motivation: 'highlighting',
              },
              startedAt: '2026-01-01T00:00:01.000Z',
              progress: {},
            },
          },
        },
        {
          backend: 'listen',
          with: {
            channels: ['job:claim'],
          },
        },
        {
          driver: 'open',
          with: {
            timing: {
              reconnectMs: 50,
              lazyRemoveMs: 50,
            },
          },
        },
        {
          wire: 'POST /bus/subscribe',
          status: 200,
          body: {
            clientId: {
              $var: 'clientId',
            },
            global: [
              'job:cancel-requested',
              'job:claim-failed',
              'job:claimed',
              'job:queued',
            ],
            scoped: [],
            pendingReplies: [],
          },
        },
        {
          state: 'open',
        },
        {
          driver: 'claim',
          with: {
            accepts: {
              $var: 'accepts',
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:claim',
            payload: {
              accepts: {
                $var: 'accepts',
              },
            },
            correlationId: {
              $var: 'c1',
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          backend: 'emit',
          with: {
            channel: 'job:claim-failed',
            correlationId: {
              $var: 'c1',
            },
            payload: {
              message: 'No pending job matches',
              code: 'none-pending',
            },
          },
        },
        {
          driver: 'vitals',
          returns: {
            lastQueuedEventAt: null,
            lastClaimAt: null,
            lastFinishedAt: null,
            lastActivityAt: null,
            activeJob: null,
            jobsCompleted: 0,
          },
        },
        {
          backend: 'emit',
          with: {
            channel: 'job:queued',
            payload: {
              jobId: 'job-8',
              jobType: 'mark',
              resourceId: {
                $var: 'r2',
              },
              userId: {
                $var: 'client',
              },
              params: {
                motivation: 'tagging',
                schemaId: 'irac',
                categories: ['Issue'],
              },
            },
          },
        },
        {
          backend: 'emit',
          with: {
            channel: 'job:queued',
            payload: {
              jobId: 'job-9',
              jobType: 'mark',
              resourceId: {
                $var: 'r2',
              },
              userId: {
                $var: 'client',
              },
              params: {
                motivation: 'highlighting',
              },
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:claim',
            payload: {
              accepts: {
                $var: 'accepts',
              },
            },
            correlationId: {
              $var: 'c2',
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          backend: 'emit',
          with: {
            channel: 'job:claimed',
            correlationId: {
              $var: 'c2',
            },
            payload: {
              response: {
                $var: 'job',
              },
            },
          },
        },
        {
          claimed: {
            jobId: 'job-1',
            jobType: 'mark',
            resourceId: {
              $var: 'r1',
            },
            params: {
              resourceId: {
                $var: 'r1',
              },
              motivation: 'highlighting',
            },
            completedUnits: [],
            unitCursors: {},
            retryCount: 0,
            maxRetries: 3,
            description: {
              motivation: 'highlighting',
            },
          },
        },
        {
          driver: 'vitals',
          returns: {
            lastQueuedEventAt: {
              $var: 'heard',
            },
            lastClaimAt: {
              $var: 'claimedAt',
            },
            lastFinishedAt: null,
            lastActivityAt: {
              $var: '_',
            },
            activeJob: {
              jobId: 'job-1',
              type: 'mark',
              since: {
                $var: '_',
              },
            },
            jobsCompleted: 0,
          },
        },
        {
          driver: 'complete',
          with: {
            result: {
              found: 0,
              persisted: 0,
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:complete',
            payload: {
              resourceId: {
                $var: 'r1',
              },
              jobId: 'job-1',
              jobType: 'mark',
              attempt: 1,
              result: {
                found: 0,
                persisted: 0,
              },
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          wire: 'POST /bus/emit',
          status: 202,
          body: {
            channel: 'job:claim',
            payload: {
              accepts: {
                $var: 'accepts',
              },
            },
            correlationId: {
              $var: 'c3',
            },
            clientId: {
              $var: 'clientId',
            },
          },
        },
        {
          backend: 'emit',
          with: {
            channel: 'job:claim-failed',
            correlationId: {
              $var: 'c3',
            },
            payload: {
              message: 'No pending job matches',
              code: 'none-pending',
            },
          },
        },
        {
          driver: 'vitals',
          returns: {
            lastQueuedEventAt: {
              $var: 'heard',
            },
            lastClaimAt: {
              $var: 'claimedAt',
            },
            lastFinishedAt: {
              $var: '_',
            },
            lastActivityAt: {
              $var: '_',
            },
            activeJob: null,
            jobsCompleted: 1,
          },
        },
        {
          quiet: 200,
        },
      ],
    },
  },
];
