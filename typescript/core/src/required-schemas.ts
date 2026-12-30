// Generated from every schema Protocol roots (codegen/lib/roots.ml), each record its tables state, each client type every SDK generates, and the sign-in store's entry (protocol/specs/src/sign-in-store/SignIn.json); do not edit.
// Regenerate: make generate (codegen/lib/required/typescript.ml)
// The rules: codegen/lib/required/shape.ml

import type { Shape } from './required';
import type { components, records } from './types';

/** What each schema and each table record requires of a value, by its name. */
export const REQUIRED_SCHEMAS: {
  readonly [
    Name in keyof components['schemas'] | keyof records | 'SignIn'
  ]: Shape;
} = {
  AboutParams: {
    kinds: ['object'],
    required: ['apiVersion'],
    members: { apiVersion: { ref: 'ApiVersion' } },
    closed: ['apiVersion'],
  },
  AboutResult: {
    kinds: ['object'],
    required: ['development', 'apiVersions', 'imageRegistry'],
    members: {
      apiVersions: { kinds: ['array'], items: { kinds: ['string'] } },
      built: { kinds: ['string'] },
      commit: {
        kinds: ['string'],
        pattern: [
          {
            of: [
              [48, 57],
              [97, 102],
            ],
            min: 40,
            max: 40,
          },
        ],
      },
      development: { kinds: ['boolean'] },
      imageRegistry: { kinds: ['string'] },
      version: { kinds: ['string'] },
    },
    closed: [
      'apiVersions',
      'built',
      'commit',
      'development',
      'imageRegistry',
      'version',
    ],
  },
  AccessToken: { kinds: ['string'], minLength: 1 },
  AddRepresentationResponse: {
    kinds: ['object'],
    required: ['representation'],
    members: { representation: { ref: 'Representation' } },
    held: ['representation'],
  },
  AddedRepresentationRole: {
    kinds: ['string'],
    enum: ['source', 'thumbnail', 'preview', 'optimized', 'other'],
  },
  Agent: {
    kinds: ['object'],
    oneOf: [{ ref: 'AgentPerson' }, { ref: 'AgentSoftware' }],
    discriminator: { property: '@type', mapping: { Person: 0, Software: 1 } },
  },
  AgentPerson: {
    kinds: ['object'],
    required: ['@type', '@id'],
    members: {
      '@id': { kinds: ['string'] },
      '@type': { kinds: ['string'], enum: ['Person'] },
      name: { kinds: ['string'] },
    },
    closed: ['@id', '@type', 'name'],
  },
  AgentSoftware: {
    kinds: ['object'],
    required: ['@type', '@id'],
    members: {
      '@id': { kinds: ['string'] },
      '@type': { kinds: ['string'], enum: ['Software'] },
      name: { kinds: ['string'] },
    },
    closed: ['@id', '@type', 'name'],
  },
  AnchorMethod: {
    kinds: ['string'],
    enum: ['unique-match', 'context-recovered', 'first-of-many', 'fuzzy-match'],
  },
  AnchorRect: {
    kinds: ['object'],
    required: ['x', 'y', 'width', 'height', 'top', 'right', 'bottom', 'left'],
    members: {
      bottom: { kinds: ['number'] },
      height: { kinds: ['number'] },
      left: { kinds: ['number'] },
      right: { kinds: ['number'] },
      top: { kinds: ['number'] },
      width: { kinds: ['number'] },
      x: { kinds: ['number'] },
      y: { kinds: ['number'] },
    },
    held: ['bottom', 'height', 'left', 'right', 'top', 'width', 'x', 'y'],
  },
  AnchoredText: {
    kinds: ['object'],
    required: ['text', 'items'],
    members: {
      items: { kinds: ['array'], items: { ref: 'PdfTextItem' } },
      text: { kinds: ['string'] },
    },
    held: ['items', 'text'],
  },
  AnchoredTextAbsent: {
    kinds: ['object'],
    required: ['kind'],
    members: { kind: { kinds: ['string'], enum: ['not-yet', 'no-map'] } },
    held: ['kind'],
  },
  AnchoredTextAnswer: {
    kinds: ['object'],
    oneOf: [
      { ref: 'ExtractedText' },
      { ref: 'ExtractionDeclined' },
      { ref: 'AnchoredTextAbsent' },
    ],
    discriminator: {
      property: 'kind',
      mapping: { extracted: 0, declined: 1, 'not-yet': 2, 'no-map': 2 },
    },
  },
  AnchoredTextFields: {
    kinds: ['object'],
    required: ['format', 'rel', 'contentChecksum'],
    members: {
      attempt: {
        kinds: ['string'],
        pattern: [
          { of: [[49, 57]], min: 1, max: 1 },
          { of: [[48, 57]], min: 0, max: 15 },
        ],
      },
      contentChecksum: {
        kinds: ['string'],
        pattern: [
          {
            of: [
              [48, 57],
              [97, 102],
            ],
            min: 64,
            max: 64,
          },
        ],
      },
      format: {
        kinds: ['string'],
        enum: ['application/vnd.xynolog.anchored-text+json'],
      },
      instrument: { kinds: ['string'] },
      jobId: { ref: 'JobId' },
      language: { kinds: ['string'] },
      rel: { kinds: ['string'], enum: ['anchored-text'] },
      replaces: {
        kinds: ['string'],
        pattern: [
          {
            of: [
              [48, 57],
              [97, 102],
            ],
            min: 64,
            max: 64,
          },
        ],
      },
    },
    held: [
      'attempt',
      'contentChecksum',
      'format',
      'instrument',
      'jobId',
      'language',
      'rel',
      'replaces',
    ],
    notAll: [['storageUri']],
  },
  AnchoredTextJobDone: {
    kinds: ['object'],
    required: ['anchoredText'],
    members: {
      anchoredText: {
        kinds: ['string'],
        enum: [
          'added',
          'other-media-type',
          'already-there',
          'content-unrecorded',
        ],
      },
      contentChecksum: {
        kinds: ['string'],
        pattern: [
          {
            of: [
              [48, 57],
              [97, 102],
            ],
            min: 64,
            max: 64,
          },
        ],
      },
    },
    closed: ['anchoredText', 'contentChecksum'],
  },
  AnchoredTextJobParams: {
    kinds: ['object'],
    required: ['yields', 'mediaType'],
    members: {
      mediaType: { ref: 'DerivedTextMediaType' },
      replaces: {
        kinds: ['string'],
        pattern: [
          {
            of: [
              [48, 57],
              [97, 102],
            ],
            min: 64,
            max: 64,
          },
        ],
      },
      yields: { kinds: ['string'], enum: ['anchored-text'] },
    },
    closed: ['mediaType', 'replaces', 'yields'],
  },
  AnchoredTextMade: {
    kinds: ['object'],
    required: ['anchoredText'],
    members: {
      anchoredText: {
        kinds: ['string'],
        pattern: [
          {
            of: [
              [48, 57],
              [97, 102],
            ],
            min: 64,
            max: 64,
          },
        ],
      },
    },
    closed: ['anchoredText'],
  },
  AnchoredTextUpload: {
    kinds: ['object'],
    allOf: [
      { ref: 'AnchoredTextFields' },
      {
        kinds: ['object'],
        required: ['file'],
        members: { file: { ref: 'Binary' } },
        held: ['file'],
      },
    ],
  },
  Annotation: {
    kinds: ['object'],
    required: ['@context', 'type', 'id', 'motivation', 'target', 'created'],
    members: {
      '@context': {
        kinds: ['string'],
        enum: ['http://www.w3.org/ns/anno.jsonld'],
      },
      body: { ref: 'AnnotationBodies' },
      created: { kinds: ['string'] },
      creator: { ref: 'Agent' },
      generator: { ref: 'Agent' },
      id: { ref: 'AnnotationId' },
      instrument: {
        kinds: ['array'],
        minItems: 1,
        maxItems: 16,
        items: { ref: 'Instrument' },
      },
      modified: { kinds: ['string'] },
      motivation: { ref: 'Motivation' },
      target: {
        kinds: ['object', 'string'],
        oneOf: [{ ref: 'ResourceId' }, { ref: 'AnnotationTarget' }],
      },
      type: { kinds: ['string'], enum: ['Annotation'] },
      wasAttributedTo: { ref: 'OneOrMoreAgents' },
    },
    held: [
      '@context',
      'body',
      'created',
      'creator',
      'generator',
      'id',
      'instrument',
      'modified',
      'motivation',
      'target',
      'type',
      'wasAttributedTo',
    ],
  },
  AnnotationAddedPayload: {
    kinds: ['object'],
    required: ['annotation'],
    members: {
      annotation: { ref: 'Annotation' },
      contentChecksum: { kinds: ['string'] },
      jobId: { ref: 'JobId' },
    },
    held: ['annotation', 'contentChecksum', 'jobId'],
  },
  AnnotationBodies: {
    kinds: ['object', 'array'],
    oneOf: [
      { ref: 'AnnotationBody' },
      { kinds: ['array'], minItems: 1, items: { ref: 'AnnotationBody' } },
    ],
  },
  AnnotationBody: {
    kinds: ['object'],
    oneOf: [{ ref: 'TextualBody' }, { ref: 'SpecificResource' }],
    discriminator: {
      property: 'type',
      mapping: { TextualBody: 0, SpecificResource: 1 },
    },
  },
  AnnotationBodyUpdatedPayload: {
    kinds: ['object'],
    required: ['annotationId', 'operations'],
    members: {
      annotationId: { ref: 'AnnotationId' },
      operations: { kinds: ['array'], items: { ref: 'BodyOperation' } },
    },
    held: ['annotationId', 'operations'],
  },
  AnnotationId: {
    kinds: ['string'],
    pattern: [
      {
        of: [
          [45, 45],
          [48, 57],
          [65, 90],
          [95, 95],
          [97, 122],
        ],
        min: 1,
        max: 128,
      },
    ],
  },
  AnnotationReference: {
    kinds: ['object'],
    required: ['kind', 'id', 'target'],
    members: {
      id: { ref: 'AnnotationId' },
      kind: { kinds: ['string'], enum: ['annotation'] },
      resourceName: { kinds: ['string'], minLength: 1 },
      target: {
        kinds: ['object'],
        required: ['source', 'selector'],
        members: {
          selector: {
            kinds: ['object'],
            required: ['exact'],
            members: { exact: { kinds: ['string'] } },
            held: ['exact'],
          },
          source: { ref: 'ResourceId' },
        },
        held: ['selector', 'source'],
      },
    },
    held: ['id', 'kind', 'resourceName', 'target'],
  },
  AnnotationRemovedPayload: {
    kinds: ['object'],
    required: ['annotationId'],
    members: { annotationId: { ref: 'AnnotationId' } },
    held: ['annotationId'],
  },
  AnnotationSelector: {
    kinds: ['object', 'array'],
    oneOf: [
      { ref: 'Selector' },
      { kinds: ['array'], items: { ref: 'Selector' } },
    ],
  },
  AnnotationTarget: {
    kinds: ['object'],
    required: ['source'],
    members: {
      selector: { ref: 'AnnotationSelector' },
      source: { ref: 'ResourceId' },
      type: { kinds: ['string'], enum: ['SpecificResource'] },
    },
    held: ['selector', 'source', 'type'],
  },
  AnnotationsMade: {
    kinds: ['object'],
    required: ['annotations'],
    members: {
      annotations: {
        kinds: ['integer'],
        minimum: 0,
        maximum: 9007199254740991,
      },
    },
    closed: ['annotations'],
  },
  ApiVersion: { kinds: ['string'], enum: ['control.xynolog.org/v1alpha1'] },
  ArchivistConfig: {
    kinds: ['object'],
    required: [
      'gatewayUrl',
      'identity',
      'root',
      'stateHome',
      'engines',
      'port',
      'skipRebuild',
      'staging',
      'logLevel',
      'logFormat',
    ],
    members: {
      engines: { ref: 'ArchivistEngines' },
      gatewayUrl: { kinds: ['string'], minLength: 1 },
      identity: { ref: 'ServiceIdentity' },
      logFormat: { ref: 'LogFormat' },
      logLevel: { ref: 'LogLevel' },
      port: { kinds: ['integer'], minimum: 1, maximum: 65535 },
      root: { kinds: ['string'], minLength: 1 },
      skipRebuild: { kinds: ['boolean'] },
      staging: {
        kinds: ['object'],
        required: ['flushMs', 'maxWaitMs'],
        members: {
          flushMs: {
            kinds: ['integer'],
            minimum: 1,
            maximum: 9007199254740991,
          },
          maxWaitMs: {
            kinds: ['integer'],
            minimum: 1,
            maximum: 9007199254740991,
          },
        },
        closed: ['flushMs', 'maxWaitMs'],
      },
      stateHome: { kinds: ['string'], minLength: 1 },
    },
    closed: [
      'engines',
      'gatewayUrl',
      'identity',
      'logFormat',
      'logLevel',
      'port',
      'root',
      'skipRebuild',
      'staging',
      'stateHome',
    ],
  },
  ArchivistEngines: {
    kinds: ['object'],
    required: ['jobs', 'actors'],
    members: {
      actors: {
        kinds: ['object'],
        members: { gatherer: { ref: 'Engine' }, matcher: { ref: 'Engine' } },
        closed: ['gatherer', 'matcher'],
      },
      jobs: {
        kinds: ['object'],
        members: {
          mark: {
            kinds: ['object'],
            members: {
              assessing: { ref: 'Engine' },
              commenting: { ref: 'Engine' },
              highlighting: { ref: 'Engine' },
              linking: { ref: 'Engine' },
              tagging: { ref: 'Engine' },
            },
            closed: [
              'assessing',
              'commenting',
              'highlighting',
              'linking',
              'tagging',
            ],
          },
          yield: {
            kinds: ['object'],
            members: { resource: { ref: 'Engine' } },
            closed: ['resource'],
          },
        },
        closed: ['mark', 'yield'],
      },
    },
    closed: ['actors', 'jobs'],
  },
  ArchivistEventsResponse: {
    kinds: ['object'],
    required: ['events', 'lastSequence'],
    members: {
      events: { kinds: ['array'], items: { ref: 'StoredEventResponse' } },
      lastSequence: {
        kinds: ['integer'],
        minimum: 0,
        maximum: 9007199254740991,
      },
    },
    held: ['events', 'lastSequence'],
  },
  ArchivistHealth: {
    kinds: ['object'],
    required: ['status', 'actors'],
    members: {
      actors: {
        kinds: ['array'],
        minItems: 3,
        maxItems: 3,
        items: {
          kinds: ['string'],
          enum: ['stower', 'browser', 'cloneTokenManager'],
        },
      },
      status: { kinds: ['string'], enum: ['ok'] },
    },
    held: ['actors', 'status'],
  },
  ArchivistStream: {
    kinds: ['object'],
    required: ['name', 'lastSequence'],
    members: {
      lastSequence: {
        kinds: ['integer'],
        minimum: 1,
        maximum: 9007199254740991,
      },
      name: { ref: 'ArchivistStreamName' },
    },
    closed: ['lastSequence', 'name'],
  },
  ArchivistStreamName: {
    kinds: ['string'],
    pattern: [
      {
        either: [
          [
            { of: [[114, 114]], min: 1, max: 1 },
            { of: [[101, 101]], min: 1, max: 1 },
            { of: [[115, 115]], min: 1, max: 1 },
            { of: [[111, 111]], min: 1, max: 1 },
            { of: [[117, 117]], min: 1, max: 1 },
            { of: [[114, 114]], min: 1, max: 1 },
            { of: [[99, 99]], min: 1, max: 1 },
            { of: [[101, 101]], min: 1, max: 1 },
            { of: [[115, 115]], min: 1, max: 1 },
            { of: [[47, 47]], min: 1, max: 1 },
            {
              of: [
                [45, 45],
                [48, 57],
                [65, 90],
                [95, 95],
                [97, 122],
              ],
              min: 1,
              max: 128,
            },
          ],
          [
            { of: [[118, 118]], min: 1, max: 1 },
            { of: [[111, 111]], min: 1, max: 1 },
            { of: [[99, 99]], min: 1, max: 1 },
            { of: [[97, 97]], min: 1, max: 1 },
            { of: [[98, 98]], min: 1, max: 1 },
            { of: [[117, 117]], min: 1, max: 1 },
            { of: [[108, 108]], min: 1, max: 1 },
            { of: [[97, 97]], min: 1, max: 1 },
            { of: [[114, 114]], min: 1, max: 1 },
            { of: [[121, 121]], min: 1, max: 1 },
          ],
          [
            { of: [[112, 112]], min: 1, max: 1 },
            { of: [[114, 114]], min: 1, max: 1 },
            { of: [[105, 105]], min: 1, max: 1 },
            { of: [[110, 110]], min: 1, max: 1 },
            { of: [[99, 99]], min: 1, max: 1 },
            { of: [[105, 105]], min: 1, max: 1 },
            { of: [[112, 112]], min: 1, max: 1 },
            { of: [[97, 97]], min: 1, max: 1 },
            { of: [[108, 108]], min: 1, max: 1 },
            { of: [[115, 115]], min: 1, max: 1 },
            { of: [[47, 47]], min: 1, max: 1 },
            { of: [[100, 100]], min: 1, max: 1 },
            { of: [[105, 105]], min: 1, max: 1 },
            { of: [[100, 100]], min: 1, max: 1 },
            { of: [[58, 58]], min: 1, max: 1 },
            { of: [[119, 119]], min: 1, max: 1 },
            { of: [[101, 101]], min: 1, max: 1 },
            { of: [[98, 98]], min: 1, max: 1 },
            {
              either: [
                [
                  { of: [[58, 58]], min: 1, max: 1 },
                  {
                    either: [
                      [
                        { of: [[46, 46]], min: 0, max: 2 },
                        {
                          either: [
                            [
                              {
                                of: [
                                  [45, 45],
                                  [48, 57],
                                  [65, 90],
                                  [95, 95],
                                  [97, 122],
                                ],
                                min: 1,
                                max: 1,
                              },
                            ],
                            [
                              { of: [[37, 37]], min: 1, max: 1 },
                              {
                                either: [
                                  [
                                    {
                                      of: [
                                        [48, 49],
                                        [56, 57],
                                        [65, 70],
                                      ],
                                      min: 1,
                                      max: 1,
                                    },
                                    {
                                      of: [
                                        [48, 57],
                                        [65, 70],
                                      ],
                                      min: 1,
                                      max: 1,
                                    },
                                  ],
                                  [
                                    { of: [[50, 50]], min: 1, max: 1 },
                                    {
                                      of: [
                                        [48, 57],
                                        [65, 67],
                                        [70, 70],
                                      ],
                                      min: 1,
                                      max: 1,
                                    },
                                  ],
                                  [
                                    { of: [[51, 51]], min: 1, max: 1 },
                                    { of: [[65, 70]], min: 1, max: 1 },
                                  ],
                                  [
                                    { of: [[52, 52]], min: 1, max: 1 },
                                    { of: [[48, 48]], min: 1, max: 1 },
                                  ],
                                  [
                                    { of: [[53, 53]], min: 1, max: 1 },
                                    { of: [[66, 69]], min: 1, max: 1 },
                                  ],
                                  [
                                    { of: [[54, 54]], min: 1, max: 1 },
                                    { of: [[48, 48]], min: 1, max: 1 },
                                  ],
                                  [
                                    { of: [[55, 55]], min: 1, max: 1 },
                                    {
                                      of: [
                                        [66, 68],
                                        [70, 70],
                                      ],
                                      min: 1,
                                      max: 1,
                                    },
                                  ],
                                ],
                                min: 1,
                                max: 1,
                              },
                            ],
                          ],
                          min: 1,
                          max: 1,
                        },
                      ],
                      [{ of: [[46, 46]], min: 3, max: 3 }],
                    ],
                    min: 1,
                    max: 1,
                  },
                  {
                    of: [
                      [45, 46],
                      [48, 57],
                      [65, 90],
                      [95, 95],
                      [97, 122],
                    ],
                    min: 0,
                  },
                  {
                    either: [
                      [
                        { of: [[37, 37]], min: 1, max: 1 },
                        {
                          either: [
                            [
                              {
                                of: [
                                  [48, 49],
                                  [56, 57],
                                  [65, 70],
                                ],
                                min: 1,
                                max: 1,
                              },
                              {
                                of: [
                                  [48, 57],
                                  [65, 70],
                                ],
                                min: 1,
                                max: 1,
                              },
                            ],
                            [
                              { of: [[50, 50]], min: 1, max: 1 },
                              {
                                of: [
                                  [48, 57],
                                  [65, 67],
                                  [70, 70],
                                ],
                                min: 1,
                                max: 1,
                              },
                            ],
                            [
                              { of: [[51, 51]], min: 1, max: 1 },
                              { of: [[65, 70]], min: 1, max: 1 },
                            ],
                            [
                              { of: [[52, 52]], min: 1, max: 1 },
                              { of: [[48, 48]], min: 1, max: 1 },
                            ],
                            [
                              { of: [[53, 53]], min: 1, max: 1 },
                              { of: [[66, 69]], min: 1, max: 1 },
                            ],
                            [
                              { of: [[54, 54]], min: 1, max: 1 },
                              { of: [[48, 48]], min: 1, max: 1 },
                            ],
                            [
                              { of: [[55, 55]], min: 1, max: 1 },
                              {
                                of: [
                                  [66, 68],
                                  [70, 70],
                                ],
                                min: 1,
                                max: 1,
                              },
                            ],
                          ],
                          min: 1,
                          max: 1,
                        },
                        {
                          of: [
                            [45, 46],
                            [48, 57],
                            [65, 90],
                            [95, 95],
                            [97, 122],
                          ],
                          min: 0,
                        },
                      ],
                    ],
                    min: 0,
                  },
                ],
              ],
              min: 1,
            },
            { of: [[58, 58]], min: 1, max: 1 },
            {
              either: [
                [
                  { of: [[117, 117]], min: 1, max: 1 },
                  { of: [[115, 115]], min: 1, max: 1 },
                  { of: [[101, 101]], min: 1, max: 1 },
                  { of: [[114, 114]], min: 1, max: 1 },
                  { of: [[115, 115]], min: 1, max: 1 },
                ],
                [
                  { of: [[97, 97]], min: 1, max: 1 },
                  { of: [[103, 103]], min: 1, max: 1 },
                  { of: [[101, 101]], min: 1, max: 1 },
                  { of: [[110, 110]], min: 1, max: 1 },
                  { of: [[116, 116]], min: 1, max: 1 },
                  { of: [[115, 115]], min: 1, max: 1 },
                ],
              ],
              min: 1,
              max: 1,
            },
            { of: [[58, 58]], min: 1, max: 1 },
            {
              either: [
                [
                  {
                    of: [
                      [33, 33],
                      [39, 42],
                      [45, 46],
                      [48, 57],
                      [65, 90],
                      [95, 95],
                      [97, 122],
                      [126, 126],
                    ],
                    min: 1,
                    max: 1,
                  },
                ],
                [
                  { of: [[37, 37]], min: 1, max: 1 },
                  {
                    either: [
                      [
                        {
                          of: [
                            [48, 49],
                            [56, 57],
                            [65, 70],
                          ],
                          min: 1,
                          max: 1,
                        },
                        {
                          of: [
                            [48, 57],
                            [65, 70],
                          ],
                          min: 1,
                          max: 1,
                        },
                      ],
                      [
                        { of: [[50, 50]], min: 1, max: 1 },
                        {
                          of: [
                            [48, 48],
                            [50, 54],
                            [66, 67],
                            [70, 70],
                          ],
                          min: 1,
                          max: 1,
                        },
                      ],
                      [
                        { of: [[51, 51]], min: 1, max: 1 },
                        { of: [[65, 70]], min: 1, max: 1 },
                      ],
                      [
                        { of: [[52, 52]], min: 1, max: 1 },
                        { of: [[48, 48]], min: 1, max: 1 },
                      ],
                      [
                        { of: [[53, 53]], min: 1, max: 1 },
                        { of: [[66, 69]], min: 1, max: 1 },
                      ],
                      [
                        { of: [[54, 54]], min: 1, max: 1 },
                        { of: [[48, 48]], min: 1, max: 1 },
                      ],
                      [
                        { of: [[55, 55]], min: 1, max: 1 },
                        {
                          of: [
                            [66, 68],
                            [70, 70],
                          ],
                          min: 1,
                          max: 1,
                        },
                      ],
                    ],
                    min: 1,
                    max: 1,
                  },
                ],
              ],
              min: 1,
              max: 1,
            },
            {
              of: [
                [33, 33],
                [39, 42],
                [45, 46],
                [48, 57],
                [65, 90],
                [95, 95],
                [97, 122],
                [126, 126],
              ],
              min: 0,
            },
            {
              either: [
                [
                  { of: [[37, 37]], min: 1, max: 1 },
                  {
                    either: [
                      [
                        {
                          of: [
                            [48, 49],
                            [56, 57],
                            [65, 70],
                          ],
                          min: 1,
                          max: 1,
                        },
                        {
                          of: [
                            [48, 57],
                            [65, 70],
                          ],
                          min: 1,
                          max: 1,
                        },
                      ],
                      [
                        { of: [[50, 50]], min: 1, max: 1 },
                        {
                          of: [
                            [48, 48],
                            [50, 54],
                            [66, 67],
                            [70, 70],
                          ],
                          min: 1,
                          max: 1,
                        },
                      ],
                      [
                        { of: [[51, 51]], min: 1, max: 1 },
                        { of: [[65, 70]], min: 1, max: 1 },
                      ],
                      [
                        { of: [[52, 52]], min: 1, max: 1 },
                        { of: [[48, 48]], min: 1, max: 1 },
                      ],
                      [
                        { of: [[53, 53]], min: 1, max: 1 },
                        { of: [[66, 69]], min: 1, max: 1 },
                      ],
                      [
                        { of: [[54, 54]], min: 1, max: 1 },
                        { of: [[48, 48]], min: 1, max: 1 },
                      ],
                      [
                        { of: [[55, 55]], min: 1, max: 1 },
                        {
                          of: [
                            [66, 68],
                            [70, 70],
                          ],
                          min: 1,
                          max: 1,
                        },
                      ],
                    ],
                    min: 1,
                    max: 1,
                  },
                  {
                    of: [
                      [33, 33],
                      [39, 42],
                      [45, 46],
                      [48, 57],
                      [65, 90],
                      [95, 95],
                      [97, 122],
                      [126, 126],
                    ],
                    min: 0,
                  },
                ],
              ],
              min: 0,
            },
          ],
          [
            { of: [[99, 99]], min: 1, max: 1 },
            { of: [[111, 111]], min: 1, max: 1 },
            { of: [[110, 110]], min: 1, max: 1 },
            { of: [[118, 118]], min: 1, max: 1 },
            { of: [[101, 101]], min: 1, max: 1 },
            { of: [[114, 114]], min: 1, max: 1 },
            { of: [[115, 115]], min: 1, max: 1 },
            { of: [[97, 97]], min: 1, max: 1 },
            { of: [[116, 116]], min: 1, max: 1 },
            { of: [[105, 105]], min: 1, max: 1 },
            { of: [[111, 111]], min: 1, max: 1 },
            { of: [[110, 110]], min: 1, max: 1 },
            { of: [[115, 115]], min: 1, max: 1 },
            { of: [[47, 47]], min: 1, max: 1 },
            {
              either: [
                [
                  {
                    of: [
                      [45, 45],
                      [48, 57],
                      [95, 95],
                      [97, 122],
                    ],
                    min: 1,
                    max: 2,
                  },
                ],
                [
                  {
                    either: [
                      [
                        {
                          of: [
                            [45, 45],
                            [48, 57],
                            [95, 95],
                            [98, 98],
                            [100, 109],
                            [111, 111],
                            [113, 122],
                          ],
                          min: 1,
                          max: 1,
                        },
                        {
                          of: [
                            [45, 45],
                            [48, 57],
                            [95, 95],
                            [97, 122],
                          ],
                          min: 2,
                          max: 2,
                        },
                      ],
                      [
                        { of: [[97, 97]], min: 1, max: 1 },
                        {
                          either: [
                            [
                              {
                                of: [
                                  [45, 45],
                                  [48, 57],
                                  [95, 95],
                                  [97, 116],
                                  [118, 122],
                                ],
                                min: 1,
                                max: 1,
                              },
                              {
                                of: [
                                  [45, 45],
                                  [48, 57],
                                  [95, 95],
                                  [97, 122],
                                ],
                                min: 1,
                                max: 1,
                              },
                            ],
                            [
                              { of: [[117, 117]], min: 1, max: 1 },
                              {
                                of: [
                                  [45, 45],
                                  [48, 57],
                                  [95, 95],
                                  [97, 119],
                                  [121, 122],
                                ],
                                min: 1,
                                max: 1,
                              },
                            ],
                          ],
                          min: 1,
                          max: 1,
                        },
                      ],
                      [
                        { of: [[99, 99]], min: 1, max: 1 },
                        {
                          either: [
                            [
                              {
                                of: [
                                  [45, 45],
                                  [48, 57],
                                  [95, 95],
                                  [97, 110],
                                  [112, 122],
                                ],
                                min: 1,
                                max: 1,
                              },
                              {
                                of: [
                                  [45, 45],
                                  [48, 57],
                                  [95, 95],
                                  [97, 122],
                                ],
                                min: 1,
                                max: 1,
                              },
                            ],
                            [
                              { of: [[111, 111]], min: 1, max: 1 },
                              {
                                of: [
                                  [45, 45],
                                  [48, 57],
                                  [95, 95],
                                  [97, 109],
                                  [111, 122],
                                ],
                                min: 1,
                                max: 1,
                              },
                            ],
                          ],
                          min: 1,
                          max: 1,
                        },
                      ],
                      [
                        { of: [[110, 110]], min: 1, max: 1 },
                        {
                          either: [
                            [
                              {
                                of: [
                                  [45, 45],
                                  [48, 57],
                                  [95, 95],
                                  [97, 116],
                                  [118, 122],
                                ],
                                min: 1,
                                max: 1,
                              },
                              {
                                of: [
                                  [45, 45],
                                  [48, 57],
                                  [95, 95],
                                  [97, 122],
                                ],
                                min: 1,
                                max: 1,
                              },
                            ],
                            [
                              { of: [[117, 117]], min: 1, max: 1 },
                              {
                                of: [
                                  [45, 45],
                                  [48, 57],
                                  [95, 95],
                                  [97, 107],
                                  [109, 122],
                                ],
                                min: 1,
                                max: 1,
                              },
                            ],
                          ],
                          min: 1,
                          max: 1,
                        },
                      ],
                      [
                        { of: [[112, 112]], min: 1, max: 1 },
                        {
                          either: [
                            [
                              {
                                of: [
                                  [45, 45],
                                  [48, 57],
                                  [95, 95],
                                  [97, 113],
                                  [115, 122],
                                ],
                                min: 1,
                                max: 1,
                              },
                              {
                                of: [
                                  [45, 45],
                                  [48, 57],
                                  [95, 95],
                                  [97, 122],
                                ],
                                min: 1,
                                max: 1,
                              },
                            ],
                            [
                              { of: [[114, 114]], min: 1, max: 1 },
                              {
                                of: [
                                  [45, 45],
                                  [48, 57],
                                  [95, 95],
                                  [97, 109],
                                  [111, 122],
                                ],
                                min: 1,
                                max: 1,
                              },
                            ],
                          ],
                          min: 1,
                          max: 1,
                        },
                      ],
                    ],
                    min: 1,
                    max: 1,
                  },
                ],
                [
                  {
                    either: [
                      [
                        {
                          of: [
                            [45, 45],
                            [48, 57],
                            [95, 95],
                            [97, 98],
                            [100, 107],
                            [109, 122],
                          ],
                          min: 1,
                          max: 1,
                        },
                        {
                          of: [
                            [45, 45],
                            [48, 57],
                            [95, 95],
                            [97, 122],
                          ],
                          min: 3,
                          max: 3,
                        },
                      ],
                      [
                        { of: [[99, 99]], min: 1, max: 1 },
                        {
                          either: [
                            [
                              {
                                of: [
                                  [45, 45],
                                  [48, 57],
                                  [95, 95],
                                  [97, 110],
                                  [112, 122],
                                ],
                                min: 1,
                                max: 1,
                              },
                              {
                                of: [
                                  [45, 45],
                                  [48, 57],
                                  [95, 95],
                                  [97, 122],
                                ],
                                min: 2,
                                max: 2,
                              },
                            ],
                            [
                              { of: [[111, 111]], min: 1, max: 1 },
                              {
                                either: [
                                  [
                                    {
                                      of: [
                                        [45, 45],
                                        [48, 57],
                                        [95, 95],
                                        [97, 108],
                                        [110, 122],
                                      ],
                                      min: 1,
                                      max: 1,
                                    },
                                    {
                                      of: [
                                        [45, 45],
                                        [48, 57],
                                        [95, 95],
                                        [97, 122],
                                      ],
                                      min: 1,
                                      max: 1,
                                    },
                                  ],
                                  [
                                    { of: [[109, 109]], min: 1, max: 1 },
                                    {
                                      of: [
                                        [45, 45],
                                        [48, 48],
                                        [95, 95],
                                        [97, 122],
                                      ],
                                      min: 1,
                                      max: 1,
                                    },
                                  ],
                                ],
                                min: 1,
                                max: 1,
                              },
                            ],
                          ],
                          min: 1,
                          max: 1,
                        },
                      ],
                      [
                        { of: [[108, 108]], min: 1, max: 1 },
                        {
                          either: [
                            [
                              {
                                of: [
                                  [45, 45],
                                  [48, 57],
                                  [95, 95],
                                  [97, 111],
                                  [113, 122],
                                ],
                                min: 1,
                                max: 1,
                              },
                              {
                                of: [
                                  [45, 45],
                                  [48, 57],
                                  [95, 95],
                                  [97, 122],
                                ],
                                min: 2,
                                max: 2,
                              },
                            ],
                            [
                              { of: [[112, 112]], min: 1, max: 1 },
                              {
                                either: [
                                  [
                                    {
                                      of: [
                                        [45, 45],
                                        [48, 57],
                                        [95, 95],
                                        [97, 115],
                                        [117, 122],
                                      ],
                                      min: 1,
                                      max: 1,
                                    },
                                    {
                                      of: [
                                        [45, 45],
                                        [48, 57],
                                        [95, 95],
                                        [97, 122],
                                      ],
                                      min: 1,
                                      max: 1,
                                    },
                                  ],
                                  [
                                    { of: [[116, 116]], min: 1, max: 1 },
                                    {
                                      of: [
                                        [45, 45],
                                        [95, 95],
                                        [97, 122],
                                      ],
                                      min: 1,
                                      max: 1,
                                    },
                                  ],
                                ],
                                min: 1,
                                max: 1,
                              },
                            ],
                          ],
                          min: 1,
                          max: 1,
                        },
                      ],
                    ],
                    min: 1,
                    max: 1,
                  },
                ],
                [
                  {
                    of: [
                      [45, 45],
                      [48, 57],
                      [95, 95],
                      [97, 122],
                    ],
                    min: 5,
                    max: 128,
                  },
                ],
              ],
              min: 1,
              max: 1,
            },
          ],
        ],
        min: 1,
        max: 1,
      },
    ],
  },
  ArchivistStreamsResponse: {
    kinds: ['object'],
    required: ['streams'],
    members: {
      streams: { kinds: ['array'], items: { ref: 'ArchivistStream' } },
    },
    closed: ['streams'],
  },
  AssessingJobParams: {
    kinds: ['object'],
    required: ['motivation'],
    members: {
      density: { kinds: ['number'] },
      instructions: { kinds: ['string'] },
      language: { kinds: ['string'] },
      motivation: { kinds: ['string'], enum: ['assessing'] },
      sourceLanguage: { kinds: ['string'] },
      tone: {
        kinds: ['string'],
        enum: ['analytical', 'critical', 'balanced', 'constructive'],
      },
    },
    closed: [
      'density',
      'instructions',
      'language',
      'motivation',
      'sourceLanguage',
      'tone',
    ],
  },
  AssignedJobAppend: {
    kinds: ['object'],
    required: ['type', 'payload'],
    members: {
      payload: { ref: 'JobAssignedPayload' },
      type: { kinds: ['string'], enum: ['job:assigned'] },
    },
    closed: ['payload', 'type'],
  },
  AttributedEvent: {
    kinds: ['object'],
    allOf: [
      { ref: 'StoredEventResponse' },
      {
        kinds: ['object'],
        required: ['agent'],
        members: { agent: { ref: 'Agent' } },
        held: ['agent'],
      },
    ],
  },
  AuthLoginParams: {
    kinds: ['object'],
    required: ['apiVersion'],
    members: {
      apiVersion: { ref: 'ApiVersion' },
      runtime: { ref: 'Runtime' },
      target: { ref: 'Target' },
    },
    closed: ['apiVersion', 'runtime', 'target'],
  },
  AuthLoginResult: {
    kinds: ['object'],
    required: ['key', 'who', 'issuer'],
    members: {
      issuer: { kinds: ['string'] },
      key: { kinds: ['string'] },
      who: { kinds: ['string'] },
    },
    closed: ['issuer', 'key', 'who'],
  },
  AuthLogoutParams: {
    kinds: ['object'],
    required: ['apiVersion'],
    members: {
      apiVersion: { ref: 'ApiVersion' },
      runtime: { ref: 'Runtime' },
      target: { ref: 'Target' },
    },
    closed: ['apiVersion', 'runtime', 'target'],
  },
  AuthLogoutResult: {
    kinds: ['object'],
    required: ['wasSignedIn', 'revoked'],
    members: {
      key: { kinds: ['string'] },
      revoked: { kinds: ['boolean'] },
      wasSignedIn: { kinds: ['boolean'] },
    },
    closed: ['key', 'revoked', 'wasSignedIn'],
  },
  BeckonFocusEvent: {
    kinds: ['object'],
    required: ['resourceId'],
    members: {
      annotationId: { ref: 'AnnotationId' },
      resourceId: { ref: 'ResourceId' },
    },
    held: ['annotationId', 'resourceId'],
  },
  BeckonHoverEvent: {
    kinds: ['object'],
    required: ['annotationId'],
    members: {
      annotationId: {
        kinds: ['string', 'null'],
        oneOf: [{ kinds: ['null'] }, { ref: 'AnnotationId' }],
      },
    },
    held: ['annotationId'],
  },
  BeckonSparkleEvent: {
    kinds: ['object'],
    required: ['annotationId'],
    members: { annotationId: { ref: 'AnnotationId' } },
    held: ['annotationId'],
  },
  BeginAuthorizationOptions: {
    kinds: ['object'],
    required: ['target', 'redirectUri'],
    members: {
      expectedDid: { ref: 'KbDid' },
      expectedName: { kinds: ['string'] },
      kbId: { kinds: ['string'] },
      redirectUri: { kinds: ['string'] },
      target: { ref: 'HttpEndpoint' },
    },
    closed: ['expectedDid', 'expectedName', 'kbId', 'redirectUri', 'target'],
  },
  Binary: {
    kinds: ['string'],
    pattern: [
      {
        either: [
          [
            {
              of: [
                [43, 43],
                [47, 57],
                [65, 90],
                [97, 122],
              ],
              min: 4,
              max: 4,
            },
          ],
        ],
        min: 0,
      },
      {
        either: [
          [
            {
              of: [
                [43, 43],
                [47, 57],
                [65, 90],
                [97, 122],
              ],
              min: 1,
              max: 1,
            },
            {
              of: [
                [65, 65],
                [81, 81],
                [103, 103],
                [119, 119],
              ],
              min: 1,
              max: 1,
            },
            { of: [[61, 61]], min: 1, max: 1 },
            { of: [[61, 61]], min: 1, max: 1 },
          ],
          [
            {
              of: [
                [43, 43],
                [47, 57],
                [65, 90],
                [97, 122],
              ],
              min: 2,
              max: 2,
            },
            {
              of: [
                [48, 48],
                [52, 52],
                [56, 56],
                [65, 65],
                [69, 69],
                [73, 73],
                [77, 77],
                [81, 81],
                [85, 85],
                [89, 89],
                [99, 99],
                [103, 103],
                [107, 107],
                [111, 111],
                [115, 115],
                [119, 119],
              ],
              min: 1,
              max: 1,
            },
            { of: [[61, 61]], min: 1, max: 1 },
          ],
        ],
        min: 0,
        max: 1,
      },
    ],
  },
  BindBodyOperation: {
    kinds: ['object'],
    required: ['op'],
    members: {
      item: { ref: 'AnnotationBody' },
      newItem: { ref: 'AnnotationBody' },
      oldItem: { ref: 'AnnotationBody' },
      op: { kinds: ['string'], enum: ['add', 'remove', 'replace'] },
    },
    held: ['item', 'newItem', 'oldItem', 'op'],
  },
  BindBodyUpdated: { kinds: ['object'] },
  BindInitiateCommand: {
    kinds: ['object'],
    required: ['annotationId', 'resourceId', 'defaultTitle', 'entityTypes'],
    members: {
      annotationId: { ref: 'AnnotationId' },
      defaultTitle: { kinds: ['string'] },
      entityTypes: { kinds: ['array'], items: { kinds: ['string'] } },
      resourceId: { ref: 'ResourceId' },
    },
    held: ['annotationId', 'defaultTitle', 'entityTypes', 'resourceId'],
  },
  BindUpdateBodyCommand: {
    kinds: ['object'],
    required: ['annotationId', 'resourceId', 'operations'],
    members: {
      _userId: { ref: 'UserId' },
      annotationId: { ref: 'AnnotationId' },
      instrument: {
        kinds: ['array'],
        minItems: 1,
        maxItems: 16,
        items: { ref: 'Instrument' },
      },
      operations: { kinds: ['array'], items: { ref: 'BindBodyOperation' } },
      resourceId: { ref: 'ResourceId' },
    },
    held: ['_userId', 'annotationId', 'instrument', 'operations', 'resourceId'],
  },
  BodyOperation: {
    kinds: ['object'],
    oneOf: [
      { ref: 'BodyOperationAdd' },
      { ref: 'BodyOperationRemove' },
      { ref: 'BodyOperationReplace' },
    ],
  },
  BodyOperationAdd: {
    kinds: ['object'],
    required: ['op', 'item'],
    members: {
      item: { ref: 'AnnotationBody' },
      op: { kinds: ['string'], enum: ['add'] },
    },
    held: ['item', 'op'],
  },
  BodyOperationRemove: {
    kinds: ['object'],
    required: ['op', 'item'],
    members: {
      item: { ref: 'AnnotationBody' },
      op: { kinds: ['string'], enum: ['remove'] },
    },
    held: ['item', 'op'],
  },
  BodyOperationReplace: {
    kinds: ['object'],
    required: ['op', 'oldItem', 'newItem'],
    members: {
      newItem: { ref: 'AnnotationBody' },
      oldItem: { ref: 'AnnotationBody' },
      op: { kinds: ['string'], enum: ['replace'] },
    },
    held: ['newItem', 'oldItem', 'op'],
  },
  BodyPurpose: {
    kinds: ['string'],
    enum: [
      'assessing',
      'bookmarking',
      'classifying',
      'commenting',
      'describing',
      'editing',
      'highlighting',
      'identifying',
      'linking',
      'moderating',
      'questioning',
      'replying',
      'tagging',
    ],
  },
  BrowseAnnotationHistoryRequest: {
    kinds: ['object'],
    required: ['resourceId', 'annotationId'],
    members: {
      annotationId: { ref: 'AnnotationId' },
      resourceId: { ref: 'ResourceId' },
    },
    held: ['annotationId', 'resourceId'],
  },
  BrowseAnnotationHistoryResult: {
    kinds: ['object'],
    required: ['response'],
    members: { response: { ref: 'GetAnnotationHistoryResponse' } },
    held: ['response'],
  },
  BrowseAnnotationRequest: {
    kinds: ['object'],
    required: ['resourceId', 'annotationId'],
    members: {
      annotationId: { ref: 'AnnotationId' },
      resourceId: { ref: 'ResourceId' },
    },
    held: ['annotationId', 'resourceId'],
  },
  BrowseAnnotationResult: {
    kinds: ['object'],
    required: ['response'],
    members: { response: { ref: 'GetAnnotationResponse' } },
    held: ['response'],
  },
  BrowseClickEvent: {
    kinds: ['object'],
    required: ['annotationId'],
    members: {
      anchorRect: { ref: 'AnchorRect' },
      annotationId: { ref: 'AnnotationId' },
    },
    held: ['anchorRect', 'annotationId'],
  },
  BrowseConversationsRequest: {
    kinds: ['object'],
    members: {
      conversationIds: {
        kinds: ['array'],
        minItems: 1,
        maxItems: 200,
        items: { ref: 'ConversationId' },
      },
      limit: { kinds: ['integer'], minimum: 1, maximum: 200 },
      offset: { kinds: ['integer'], minimum: 0, maximum: 9007199254740991 },
    },
    held: ['conversationIds', 'limit', 'offset'],
  },
  BrowseConversationsResult: {
    kinds: ['object'],
    required: ['response'],
    members: { response: { ref: 'ListConversationsResponse' } },
    held: ['response'],
  },
  BrowseDirectoryFailed: {
    kinds: ['object'],
    allOf: [
      { ref: 'CommandError' },
      {
        kinds: ['object'],
        required: ['path'],
        members: { path: { kinds: ['string'] } },
        held: ['path'],
      },
    ],
  },
  BrowseDirectoryRequest: {
    kinds: ['object'],
    required: ['path'],
    members: {
      path: { kinds: ['string'] },
      sort: { kinds: ['string'], enum: ['name', 'mtime', 'annotationCount'] },
    },
    held: ['path', 'sort'],
  },
  BrowseDirectoryResult: {
    kinds: ['object'],
    required: ['response'],
    members: { response: { ref: 'BrowseDirectoryResultResponse' } },
    held: ['response'],
  },
  BrowseDirectoryResultResponse: {
    kinds: ['object'],
    required: ['path', 'entries'],
    members: {
      entries: { kinds: ['array'], items: { ref: 'DirectoryEntry' } },
      path: { kinds: ['string'] },
    },
    closed: ['entries', 'path'],
  },
  BrowseEnginesRequest: { kinds: ['object'] },
  BrowseEnginesResult: {
    kinds: ['object'],
    required: ['response'],
    members: {
      response: {
        kinds: ['object'],
        required: ['engines'],
        members: {
          engines: { kinds: ['array'], items: { ref: 'EngineEntry' } },
        },
        held: ['engines'],
      },
    },
    held: ['response'],
  },
  BrowseEntityTypeClickedEvent: {
    kinds: ['object'],
    required: ['entityType'],
    members: { entityType: { kinds: ['string'] } },
    held: ['entityType'],
  },
  BrowseEntityTypesRequest: { kinds: ['object'] },
  BrowseEntityTypesResult: {
    kinds: ['object'],
    required: ['response'],
    members: { response: { ref: 'GetEntityTypesResponse' } },
    held: ['response'],
  },
  BrowseEventsRequest: {
    kinds: ['object'],
    required: ['resourceId'],
    members: {
      limit: { kinds: ['integer'], minimum: 1, maximum: 9007199254740991 },
      resourceId: { ref: 'ResourceId' },
      type: { kinds: ['string'] },
      userId: { ref: 'UserId' },
    },
    held: ['limit', 'resourceId', 'type', 'userId'],
  },
  BrowseEventsResult: {
    kinds: ['object'],
    required: ['response'],
    members: { response: { ref: 'GetEventsResponse' } },
    held: ['response'],
  },
  BrowseExternalNavigateEvent: {
    kinds: ['object'],
    required: ['url'],
    members: { resourceId: { ref: 'ResourceId' }, url: { kinds: ['string'] } },
    held: ['resourceId', 'url'],
  },
  BrowseKbRequest: { kinds: ['object'] },
  BrowseKbResult: {
    kinds: ['object'],
    required: ['response'],
    members: { response: { ref: 'KbDescription' } },
    held: ['response'],
  },
  BrowseLinkClickedEvent: {
    kinds: ['object'],
    required: ['href'],
    members: { href: { kinds: ['string'] }, label: { kinds: ['string'] } },
    held: ['href', 'label'],
  },
  BrowsePanelOpenEvent: {
    kinds: ['object'],
    required: ['panel'],
    members: {
      anchorRect: { ref: 'AnchorRect' },
      motivation: { ref: 'Motivation' },
      panel: { kinds: ['string'] },
      scrollToAnnotationId: { ref: 'AnnotationId' },
    },
    held: ['anchorRect', 'motivation', 'panel', 'scrollToAnnotationId'],
  },
  BrowsePanelToggleEvent: {
    kinds: ['object'],
    required: ['panel'],
    members: { panel: { kinds: ['string'] } },
    held: ['panel'],
  },
  BrowseProfilesRequest: {
    kinds: ['object'],
    members: {
      dids: {
        kinds: ['array'],
        minItems: 1,
        maxItems: 500,
        items: { ref: 'UserId' },
      },
    },
    closed: ['dids'],
  },
  BrowseProfilesResult: {
    kinds: ['object'],
    required: ['response'],
    members: {
      response: {
        kinds: ['object'],
        required: ['profiles'],
        members: { profiles: { kinds: ['array'], items: { ref: 'Agent' } } },
        closed: ['profiles'],
      },
    },
    held: ['response'],
  },
  BrowseResourceCloseEvent: {
    kinds: ['object'],
    required: ['resourceId'],
    members: { resourceId: { ref: 'ResourceId' } },
    held: ['resourceId'],
  },
  BrowseResourceOpenEvent: {
    kinds: ['object'],
    required: ['resourceId'],
    members: { resourceId: { ref: 'ResourceId' } },
    held: ['resourceId'],
  },
  BrowseResourceReorderEvent: {
    kinds: ['object'],
    required: ['oldIndex', 'newIndex'],
    members: {
      newIndex: { kinds: ['integer'], minimum: 0, maximum: 9007199254740991 },
      oldIndex: { kinds: ['integer'], minimum: 0, maximum: 9007199254740991 },
    },
    held: ['newIndex', 'oldIndex'],
  },
  BrowseResourceRequest: {
    kinds: ['object'],
    required: ['resourceId'],
    members: { resourceId: { ref: 'ResourceId' } },
    held: ['resourceId'],
  },
  BrowseResourceResult: {
    kinds: ['object'],
    required: ['response'],
    members: {
      response: {
        kinds: ['object'],
        required: ['resource', 'lastSequence'],
        members: {
          lastSequence: {
            kinds: ['integer'],
            minimum: 1,
            maximum: 9007199254740991,
          },
          resource: { ref: 'ResourceDescriptor' },
        },
        closed: ['lastSequence', 'resource'],
      },
    },
    held: ['response'],
  },
  BrowseResourceViewedEvent: {
    kinds: ['object'],
    required: ['resourceId'],
    members: { resourceId: { ref: 'ResourceId' } },
    held: ['resourceId'],
  },
  BrowseResourcesRequest: {
    kinds: ['object'],
    members: {
      archived: { kinds: ['boolean'] },
      entityType: { kinds: ['string'] },
      limit: { kinds: ['integer'], minimum: 1, maximum: 9007199254740991 },
      madeForConversation: { kinds: ['boolean'] },
      offset: { kinds: ['integer'], minimum: 0, maximum: 9007199254740991 },
    },
    held: ['archived', 'entityType', 'limit', 'madeForConversation', 'offset'],
  },
  BrowseResourcesResult: {
    kinds: ['object'],
    required: ['response'],
    members: { response: { ref: 'ListResourcesResponse' } },
    held: ['response'],
  },
  BrowseRouterPushEvent: {
    kinds: ['object'],
    required: ['path'],
    members: { path: { kinds: ['string'] }, reason: { kinds: ['string'] } },
    held: ['path', 'reason'],
  },
  BrowseTagSchemasRequest: { kinds: ['object'] },
  BrowseTagSchemasResult: {
    kinds: ['object'],
    required: ['response'],
    members: { response: { ref: 'GetTagSchemasResponse' } },
    held: ['response'],
  },
  BusEmitAccepted: {
    kinds: ['object'],
    members: {
      subscribers: {
        kinds: ['integer'],
        minimum: 0,
        maximum: 9007199254740991,
      },
    },
    held: ['subscribers'],
  },
  BusEmitRequest: {
    kinds: ['object'],
    required: ['channel', 'payload'],
    members: {
      channel: { kinds: ['string'], minLength: 1 },
      clientId: { kinds: ['string'] },
      correlationId: { kinds: ['string'], minLength: 1 },
      payload: { kinds: ['object'] },
      scope: { ref: 'ResourceId' },
    },
    held: ['channel', 'clientId', 'correlationId', 'payload', 'scope'],
  },
  BusEventMessage: {
    kinds: ['object'],
    required: ['event', 'id', 'data'],
    members: {
      data: { ref: 'BusFrame' },
      event: { kinds: ['string'], enum: ['bus-event'] },
      id: {
        kinds: ['string'],
        oneOf: [
          { ref: 'PersistedEventId' },
          { ref: 'ReplyEventId' },
          { ref: 'EphemeralEventId' },
        ],
      },
    },
    closed: ['data', 'event', 'id'],
  },
  BusFrame: {
    kinds: ['object'],
    required: ['channel', 'payload'],
    members: {
      channel: { kinds: ['string'], minLength: 1 },
      correlationId: { kinds: ['string'], minLength: 1 },
      payload: { kinds: ['object'] },
      scope: { ref: 'ResourceId' },
    },
    closed: ['channel', 'correlationId', 'payload', 'scope'],
  },
  BusPingMessage: {
    kinds: ['object'],
    required: ['event', 'data'],
    members: {
      data: { kinds: ['string'], maxLength: 0 },
      event: { kinds: ['string'], enum: ['ping'] },
    },
    closed: ['data', 'event'],
  },
  BusResumeGap: {
    kinds: ['object'],
    required: ['scope', 'reason'],
    members: {
      lastSeenId: { kinds: ['string'] },
      metadata: {
        kinds: ['object'],
        required: ['sequenceNumber'],
        members: {
          sequenceNumber: {
            kinds: ['integer'],
            minimum: 0,
            maximum: 9007199254740991,
          },
        },
        closed: ['sequenceNumber'],
      },
      reason: {
        kinds: ['string'],
        enum: [
          'no-last-event-id',
          'unparseable-last-event-id',
          'scope-mismatch',
          'retention-exceeded',
          'query-error',
        ],
      },
      scope: { ref: 'ResourceId' },
    },
    closed: ['lastSeenId', 'metadata', 'reason', 'scope'],
    oneOf: [
      {
        kinds: ['object'],
        required: ['metadata'],
        members: { reason: { kinds: ['string'], enum: ['no-last-event-id'] } },
        held: ['reason'],
        notAll: [['lastSeenId']],
      },
      {
        kinds: ['object'],
        required: ['lastSeenId'],
        members: {
          reason: {
            kinds: ['string'],
            enum: [
              'unparseable-last-event-id',
              'scope-mismatch',
              'retention-exceeded',
            ],
          },
        },
        held: ['reason'],
        notAll: [['metadata']],
      },
      {
        kinds: ['object'],
        members: { reason: { kinds: ['string'], enum: ['query-error'] } },
        held: ['reason'],
        notAll: [['metadata']],
      },
    ],
  },
  BusStreamMessage: {
    kinds: ['object'],
    oneOf: [{ ref: 'BusEventMessage' }, { ref: 'BusPingMessage' }],
  },
  BusSubscribeRequest: {
    kinds: ['object'],
    required: ['clientId'],
    members: {
      clientId: { kinds: ['string'], minLength: 1 },
      global: { kinds: ['array'], items: { kinds: ['string'], minLength: 1 } },
      pendingReplies: {
        kinds: ['array'],
        maxItems: 256,
        items: { kinds: ['string'], minLength: 1 },
      },
      scoped: {
        kinds: ['array'],
        maxItems: 512,
        items: {
          kinds: ['object'],
          required: ['scope', 'channels'],
          members: {
            channels: {
              kinds: ['array'],
              minItems: 1,
              items: { kinds: ['string'], minLength: 1 },
            },
            lastEventId: { kinds: ['string'] },
            scope: { ref: 'ResourceId' },
          },
          closed: ['channels', 'lastEventId', 'scope'],
        },
      },
    },
    closed: ['clientId', 'global', 'pendingReplies', 'scoped'],
  },
  CacheStatus: { kinds: ['string'], enum: ['pending', 'ready', 'failed'] },
  CallId: {
    kinds: ['string'],
    pattern: [
      {
        of: [
          [45, 45],
          [48, 57],
          [65, 90],
          [95, 95],
          [97, 122],
        ],
        min: 1,
        max: 128,
      },
    ],
  },
  CancelAcceptedJobAppend: {
    kinds: ['object'],
    required: ['type', 'payload'],
    members: {
      payload: { ref: 'JobCancelAcceptedPayload' },
      type: { kinds: ['string'], enum: ['job:cancel-accepted'] },
    },
    closed: ['payload', 'type'],
  },
  Cancelled: {
    kinds: ['object'],
    required: ['requestId'],
    members: { reason: { kinds: ['string'] }, requestId: { ref: 'RequestId' } },
    closed: ['reason', 'requestId'],
  },
  CancelledJobAppend: {
    kinds: ['object'],
    required: ['type', 'payload'],
    members: {
      payload: { ref: 'JobCancelledPayload' },
      type: { kinds: ['string'], enum: ['job:cancelled'] },
    },
    closed: ['payload', 'type'],
  },
  ChannelName: {
    kinds: ['string'],
    enum: [
      'yield:created',
      'yield:cloned',
      'yield:updated',
      'yield:moved',
      'yield:representation-added',
      'yield:representation-removed',
      'yield:turn-added',
      'yield:create',
      'yield:clone-persist',
      'yield:update',
      'yield:clone',
      'yield:clone-token-requested',
      'yield:clone-resource-requested',
      'yield:clone-create',
      'yield:create-ok',
      'yield:create-failed',
      'yield:clone-persist-ok',
      'yield:clone-persist-failed',
      'yield:update-ok',
      'yield:update-failed',
      'yield:clone-token-generated',
      'yield:clone-token-failed',
      'yield:clone-resource-result',
      'yield:clone-resource-failed',
      'yield:clone-created',
      'yield:clone-create-failed',
      'yield:add-turn',
      'yield:add-turn-ok',
      'yield:add-turn-failed',
      'mark:added',
      'mark:removed',
      'mark:body-updated',
      'mark:entity-tag-added',
      'mark:entity-tag-removed',
      'mark:archived',
      'mark:unarchived',
      'mark:conversation-named',
      'mark:create-request',
      'mark:delete',
      'mark:update-body',
      'mark:archive',
      'mark:unarchive',
      'mark:update-entity-types',
      'mark:create-ok',
      'mark:create-failed',
      'mark:commit',
      'mark:commit-ok',
      'mark:commit-failed',
      'mark:delete-ok',
      'mark:delete-failed',
      'mark:archive-ok',
      'mark:archive-failed',
      'mark:unarchive-ok',
      'mark:unarchive-failed',
      'mark:update-entity-types-ok',
      'mark:update-entity-types-failed',
      'mark:name-conversation',
      'mark:name-conversation-ok',
      'mark:name-conversation-failed',
      'mark:body-update-failed',
      'mark:requested',
      'mark:submit',
      'mark:create-error',
      'mark:delete-error',
      'bind:body-error',
      'frame:entity-type-added',
      'frame:tag-schema-added',
      'frame:add-entity-type',
      'frame:add-tag-schema',
      'frame:entity-type-add-ok',
      'frame:entity-type-add-failed',
      'frame:tag-schema-add-ok',
      'frame:tag-schema-add-failed',
      'principal:profiled',
      'principal:profile',
      'bind:initiate',
      'bind:update-body',
      'bind:body-updated',
      'bind:body-update-failed',
      'match:search-requested',
      'match:search-results',
      'match:search-failed',
      'match:resources-requested',
      'match:resources-result',
      'match:resources-failed',
      'match:limits-requested',
      'match:limits-result',
      'match:limits-failed',
      'gather:requested',
      'gather:complete',
      'gather:failed',
      'gather:resource-requested',
      'gather:resource-complete',
      'gather:resource-failed',
      'gather:summary-requested',
      'gather:summary-result',
      'gather:summary-failed',
      'gather:referenced-by-requested',
      'gather:referenced-by-result',
      'gather:referenced-by-failed',
      'gather:limits-requested',
      'gather:limits-result',
      'gather:limits-failed',
      'browse:resource-requested',
      'browse:resource-result',
      'browse:resource-failed',
      'browse:resources-requested',
      'browse:resources-result',
      'browse:resources-failed',
      'browse:annotation-requested',
      'browse:annotation-result',
      'browse:annotation-failed',
      'browse:events-requested',
      'browse:events-result',
      'browse:events-failed',
      'browse:annotation-history-requested',
      'browse:annotation-history-result',
      'browse:annotation-history-failed',
      'browse:entity-types-requested',
      'browse:entity-types-result',
      'browse:entity-types-failed',
      'browse:tag-schemas-requested',
      'browse:tag-schemas-result',
      'browse:tag-schemas-failed',
      'browse:engines-requested',
      'browse:engines-result',
      'browse:engines-failed',
      'browse:profiles-requested',
      'browse:profiles-result',
      'browse:profiles-failed',
      'browse:kb-requested',
      'browse:kb-result',
      'browse:kb-failed',
      'browse:directory-requested',
      'browse:directory-result',
      'browse:directory-failed',
      'browse:conversations-requested',
      'browse:conversations-result',
      'browse:conversations-failed',
      'browse:click',
      'browse:resource-open',
      'browse:resource-viewed',
      'browse:entity-type-clicked',
      'panel:toggle',
      'panel:open',
      'panel:close',
      'shell:sidebar-toggle',
      'tabs:close',
      'tabs:reorder',
      'nav:link-clicked',
      'nav:push',
      'nav:external',
      'beckon:hover',
      'beckon:focus',
      'beckon:sparkle',
      'job:assigned',
      'job:cancel-accepted',
      'job:released',
      'job:completed',
      'job:failed',
      'job:cancelled',
      'job:append',
      'job:append-ok',
      'job:append-failed',
      'job:report-progress',
      'job:checkpoint',
      'job:announce',
      'job:status-requested',
      'job:list-requested',
      'job:create',
      'job:ask',
      'job:take',
      'job:claim',
      'job:settle',
      'job:cancel-requested',
      'job:register-workers',
      'job:workers-requested',
      'job:status-result',
      'job:status-failed',
      'job:list-result',
      'job:list-failed',
      'job:created',
      'job:create-failed',
      'job:ask-ok',
      'job:ask-failed',
      'job:take-ok',
      'job:take-failed',
      'job:claimed',
      'job:claim-failed',
      'job:settle-ok',
      'job:settle-failed',
      'job:cancel-ok',
      'job:cancel-failed',
      'job:register-workers-ok',
      'job:register-workers-failed',
      'job:workers-result',
      'job:workers-failed',
      'conversation:run-started',
      'conversation:tools-called',
      'conversation:tool-returned',
      'conversation:run-ended',
      'conversation:start-run',
      'conversation:start-run-ok',
      'conversation:start-run-failed',
      'conversation:call-tools',
      'conversation:call-tools-ok',
      'conversation:call-tools-failed',
      'conversation:return-tool',
      'conversation:return-tool-ok',
      'conversation:return-tool-failed',
      'conversation:end-run',
      'conversation:end-run-ok',
      'conversation:end-run-failed',
      'weave:applied',
      'smelt:settled',
      'weave:rebuild',
      'weave:rebuild-ok',
      'weave:rebuild-failed',
      'settings:theme-changed',
      'settings:line-numbers-toggled',
      'settings:locale-changed',
      'settings:hover-delay-changed',
      'bus:resume-gap',
      'session:joined',
      'session:left',
    ],
  },
  ClaimOptions: {
    kinds: ['object'],
    members: {
      heldJobStallCheckMs: {
        kinds: ['integer'],
        minimum: 0,
        maximum: 9007199254740991,
      },
      heldJobStallMs: {
        kinds: ['integer'],
        minimum: 0,
        maximum: 9007199254740991,
      },
      jobClaimTimeoutMs: {
        kinds: ['integer'],
        minimum: 0,
        maximum: 9007199254740991,
      },
      markCommitAgainMs: {
        kinds: ['integer'],
        minimum: 0,
        maximum: 9007199254740991,
      },
      markCommitTimeoutMs: {
        kinds: ['integer'],
        minimum: 0,
        maximum: 9007199254740991,
      },
    },
    closed: [
      'heldJobStallCheckMs',
      'heldJobStallMs',
      'jobClaimTimeoutMs',
      'markCommitAgainMs',
      'markCommitTimeoutMs',
    ],
  },
  ClaimRefusal: {
    kinds: ['object'],
    required: ['code', 'message'],
    members: {
      code: {
        kinds: ['string', 'null'],
        oneOf: [
          { kinds: ['null'] },
          {
            kinds: ['string'],
            enum: [
              'bus.timeout',
              'bus.rejected',
              'bus.closed',
              'bus.not-found',
              'bus.unsubscribed',
              'bus.peer-unavailable',
              'bus.not-registered',
              'bus.none-pending',
            ],
          },
        ],
      },
      message: { kinds: ['string'] },
    },
    closed: ['code', 'message'],
  },
  ClientConnectionStates: {
    kinds: ['object'],
    required: ['$comment', 'states'],
    members: {
      $comment: {
        kinds: ['string'],
        pattern: [
          { of: [[0, 1114111]], min: 0 },
          {
            of: [
              [0, 8],
              [14, 31],
              [33, 159],
              [161, 5759],
              [5761, 8191],
              [8203, 8231],
              [8234, 8238],
              [8240, 8286],
              [8288, 12287],
              [12289, 65278],
              [65280, 1114111],
            ],
            min: 1,
            max: 1,
          },
          { of: [[0, 1114111]], min: 0 },
        ],
      },
      states: {
        kinds: ['array'],
        minItems: 1,
        items: {
          kinds: ['object'],
          required: ['state', 'meaning', 'moves'],
          members: {
            meaning: { kinds: ['string'], minLength: 1 },
            moves: { kinds: ['array'], items: { ref: 'ConnectionState' } },
            state: { ref: 'ConnectionState' },
          },
          closed: ['meaning', 'moves', 'state'],
        },
      },
    },
    closed: ['$comment', 'states'],
  },
  ClientOptionDefaults: {
    kinds: ['object'],
    required: ['$comment', 'defaults'],
    members: {
      $comment: {
        kinds: ['string'],
        pattern: [
          { of: [[0, 1114111]], min: 0 },
          {
            of: [
              [0, 8],
              [14, 31],
              [33, 159],
              [161, 5759],
              [5761, 8191],
              [8203, 8231],
              [8234, 8238],
              [8240, 8286],
              [8288, 12287],
              [12289, 65278],
              [65280, 1114111],
            ],
            min: 1,
            max: 1,
          },
          { of: [[0, 1114111]], min: 0 },
        ],
      },
      defaults: {
        kinds: ['array'],
        minItems: 1,
        items: {
          kinds: ['object'],
          required: ['method', 'parameter', 'value', 'docs'],
          members: {
            docs: { kinds: ['string'], minLength: 1 },
            method: {
              kinds: ['string'],
              pattern: [
                { of: [[97, 122]], min: 1, max: 1 },
                {
                  of: [
                    [65, 90],
                    [97, 122],
                  ],
                  min: 0,
                },
                { of: [[46, 46]], min: 1, max: 1 },
                { of: [[97, 122]], min: 1, max: 1 },
                {
                  of: [
                    [65, 90],
                    [97, 122],
                  ],
                  min: 0,
                },
              ],
            },
            option: { kinds: ['string'], minLength: 1 },
            parameter: { kinds: ['string'], minLength: 1 },
            schema: {
              kinds: ['object'],
              oneOf: [
                {
                  kinds: ['object'],
                  required: ['$ref'],
                  members: {
                    $ref: {
                      kinds: ['string'],
                      pattern: [
                        { of: [[104, 104]], min: 1, max: 1 },
                        { of: [[116, 116]], min: 1, max: 1 },
                        { of: [[116, 116]], min: 1, max: 1 },
                        { of: [[112, 112]], min: 1, max: 1 },
                        { of: [[115, 115]], min: 1, max: 1 },
                        { of: [[58, 58]], min: 1, max: 1 },
                        { of: [[47, 47]], min: 1, max: 1 },
                        { of: [[47, 47]], min: 1, max: 1 },
                        { of: [[120, 120]], min: 1, max: 1 },
                        { of: [[121, 121]], min: 1, max: 1 },
                        { of: [[110, 110]], min: 1, max: 1 },
                        { of: [[111, 111]], min: 1, max: 1 },
                        { of: [[108, 108]], min: 1, max: 1 },
                        { of: [[111, 111]], min: 1, max: 1 },
                        { of: [[103, 103]], min: 1, max: 1 },
                        { of: [[46, 46]], min: 1, max: 1 },
                        { of: [[111, 111]], min: 1, max: 1 },
                        { of: [[114, 114]], min: 1, max: 1 },
                        { of: [[103, 103]], min: 1, max: 1 },
                        { of: [[47, 47]], min: 1, max: 1 },
                        { of: [[112, 112]], min: 1, max: 1 },
                        { of: [[114, 114]], min: 1, max: 1 },
                        { of: [[111, 111]], min: 1, max: 1 },
                        { of: [[116, 116]], min: 1, max: 1 },
                        { of: [[111, 111]], min: 1, max: 1 },
                        { of: [[99, 99]], min: 1, max: 1 },
                        { of: [[111, 111]], min: 1, max: 1 },
                        { of: [[108, 108]], min: 1, max: 1 },
                        { of: [[47, 47]], min: 1, max: 1 },
                        { of: [[65, 90]], min: 1, max: 1 },
                        {
                          of: [
                            [65, 90],
                            [97, 122],
                          ],
                          min: 0,
                        },
                        { of: [[46, 46]], min: 1, max: 1 },
                        { of: [[106, 106]], min: 1, max: 1 },
                        { of: [[115, 115]], min: 1, max: 1 },
                        { of: [[111, 111]], min: 1, max: 1 },
                        { of: [[110, 110]], min: 1, max: 1 },
                        {
                          either: [
                            [
                              { of: [[35, 35]], min: 1, max: 1 },
                              {
                                either: [
                                  [
                                    { of: [[47, 47]], min: 1, max: 1 },
                                    { of: [[112, 112]], min: 1, max: 1 },
                                    { of: [[114, 114]], min: 1, max: 1 },
                                    { of: [[111, 111]], min: 1, max: 1 },
                                    { of: [[112, 112]], min: 1, max: 1 },
                                    { of: [[101, 101]], min: 1, max: 1 },
                                    { of: [[114, 114]], min: 1, max: 1 },
                                    { of: [[116, 116]], min: 1, max: 1 },
                                    { of: [[105, 105]], min: 1, max: 1 },
                                    { of: [[101, 101]], min: 1, max: 1 },
                                    { of: [[115, 115]], min: 1, max: 1 },
                                    { of: [[47, 47]], min: 1, max: 1 },
                                    { of: [[97, 122]], min: 1, max: 1 },
                                    {
                                      of: [
                                        [65, 90],
                                        [97, 122],
                                      ],
                                      min: 0,
                                    },
                                  ],
                                ],
                                min: 1,
                              },
                            ],
                          ],
                          min: 0,
                          max: 1,
                        },
                      ],
                    },
                    typeArguments: {
                      kinds: ['object'],
                      values: {
                        kinds: ['object'],
                        oneOf: [
                          {
                            kinds: ['object'],
                            required: ['typeParameter'],
                            members: {
                              typeParameter: {
                                kinds: ['string'],
                                pattern: [
                                  { of: [[65, 90]], min: 1, max: 1 },
                                  {
                                    of: [
                                      [65, 90],
                                      [97, 122],
                                    ],
                                    min: 0,
                                  },
                                ],
                              },
                            },
                            closed: ['typeParameter'],
                          },
                          {
                            kinds: ['object'],
                            required: ['decided'],
                            members: {
                              decided: {
                                kinds: ['object'],
                                required: ['by', 'in'],
                                members: {
                                  by: {
                                    kinds: ['object'],
                                    oneOf: [
                                      {
                                        kinds: ['object'],
                                        required: ['member'],
                                        members: {
                                          member: {
                                            kinds: ['string'],
                                            minLength: 1,
                                          },
                                        },
                                        closed: ['member'],
                                      },
                                      {
                                        kinds: ['object'],
                                        required: ['parameter'],
                                        members: {
                                          parameter: {
                                            kinds: ['string'],
                                            pattern: [
                                              {
                                                of: [[97, 122]],
                                                min: 1,
                                                max: 1,
                                              },
                                              {
                                                of: [
                                                  [65, 90],
                                                  [97, 122],
                                                ],
                                                min: 0,
                                              },
                                            ],
                                          },
                                        },
                                        closed: ['parameter'],
                                      },
                                    ],
                                  },
                                  in: {
                                    kinds: ['string'],
                                    enum: [
                                      'takes',
                                      'channels',
                                      'request',
                                      'result',
                                    ],
                                  },
                                },
                                closed: ['by', 'in'],
                              },
                            },
                            closed: ['decided'],
                          },
                        ],
                      },
                      minMembers: 1,
                    },
                  },
                  closed: ['$ref', 'typeArguments'],
                },
                {
                  kinds: ['object'],
                  required: ['type', 'description'],
                  members: {
                    description: {
                      kinds: ['string'],
                      pattern: [
                        { of: [[0, 1114111]], min: 0 },
                        {
                          of: [
                            [0, 8],
                            [14, 31],
                            [33, 159],
                            [161, 5759],
                            [5761, 8191],
                            [8203, 8231],
                            [8234, 8238],
                            [8240, 8286],
                            [8288, 12287],
                            [12289, 65278],
                            [65280, 1114111],
                          ],
                          min: 1,
                          max: 1,
                        },
                        { of: [[0, 1114111]], min: 0 },
                      ],
                    },
                    format: { kinds: ['string'], enum: ['date-time'] },
                    maximum: {
                      kinds: ['integer'],
                      minimum: -9007199254740991,
                      maximum: 9007199254740991,
                    },
                    minimum: {
                      kinds: ['integer'],
                      minimum: -9007199254740991,
                      maximum: 9007199254740991,
                    },
                    type: {
                      kinds: ['string'],
                      enum: ['integer', 'string', 'boolean'],
                    },
                  },
                  closed: [
                    'description',
                    'format',
                    'maximum',
                    'minimum',
                    'type',
                  ],
                },
                {
                  kinds: ['object'],
                  required: ['typeParameter'],
                  members: {
                    typeParameter: {
                      kinds: ['string'],
                      pattern: [
                        { of: [[65, 90]], min: 1, max: 1 },
                        {
                          of: [
                            [65, 90],
                            [97, 122],
                          ],
                          min: 0,
                        },
                      ],
                    },
                  },
                  closed: ['typeParameter'],
                },
                {
                  kinds: ['object'],
                  required: ['decided'],
                  members: {
                    decided: {
                      kinds: ['object'],
                      required: ['by', 'in'],
                      members: {
                        by: {
                          kinds: ['object'],
                          oneOf: [
                            {
                              kinds: ['object'],
                              required: ['member'],
                              members: {
                                member: { kinds: ['string'], minLength: 1 },
                              },
                              closed: ['member'],
                            },
                            {
                              kinds: ['object'],
                              required: ['parameter'],
                              members: {
                                parameter: {
                                  kinds: ['string'],
                                  pattern: [
                                    { of: [[97, 122]], min: 1, max: 1 },
                                    {
                                      of: [
                                        [65, 90],
                                        [97, 122],
                                      ],
                                      min: 0,
                                    },
                                  ],
                                },
                              },
                              closed: ['parameter'],
                            },
                          ],
                        },
                        in: {
                          kinds: ['string'],
                          enum: ['takes', 'channels', 'request', 'result'],
                        },
                      },
                      closed: ['by', 'in'],
                    },
                  },
                  closed: ['decided'],
                },
              ],
            },
            sends: {
              kinds: ['string'],
              pattern: [
                {
                  either: [
                    [
                      { of: [[47, 47]], min: 1, max: 1 },
                      {
                        of: [
                          [65, 90],
                          [97, 122],
                        ],
                        min: 1,
                      },
                    ],
                  ],
                  min: 1,
                },
              ],
            },
          },
          closed: [
            'docs',
            'method',
            'option',
            'parameter',
            'schema',
            'sends',
            'value',
          ],
        },
      },
    },
    closed: ['$comment', 'defaults'],
  },
  ClientRefresh: {
    kinds: ['object'],
    required: ['$comment', 'queries', 'refresh'],
    members: {
      $comment: {
        kinds: ['string'],
        pattern: [
          { of: [[0, 1114111]], min: 0 },
          {
            of: [
              [0, 8],
              [14, 31],
              [33, 159],
              [161, 5759],
              [5761, 8191],
              [8203, 8231],
              [8234, 8238],
              [8240, 8286],
              [8288, 12287],
              [12289, 65278],
              [65280, 1114111],
            ],
            min: 1,
            max: 1,
          },
          { of: [[0, 1114111]], min: 0 },
        ],
      },
      queries: {
        kinds: ['array'],
        minItems: 1,
        items: {
          kinds: ['object'],
          oneOf: [
            {
              kinds: ['object'],
              required: ['name', 'asks', 'value', 'docs'],
              members: {
                asks: {
                  kinds: ['string'],
                  pattern: [
                    { of: [[97, 122]], min: 1 },
                    { of: [[58, 58]], min: 1, max: 1 },
                    { of: [[97, 122]], min: 1 },
                    {
                      either: [
                        [
                          { of: [[45, 45]], min: 1, max: 1 },
                          { of: [[97, 122]], min: 1 },
                        ],
                      ],
                      min: 0,
                    },
                  ],
                },
                docs: { kinds: ['string'], minLength: 1 },
                name: {
                  kinds: ['string'],
                  pattern: [
                    { of: [[97, 122]], min: 1, max: 1 },
                    {
                      of: [
                        [65, 90],
                        [97, 122],
                      ],
                      min: 0,
                    },
                  ],
                },
                per: {
                  kinds: ['string'],
                  enum: [
                    'resource',
                    'annotation',
                    'filters',
                    'resource-filters',
                    'conversation',
                    'conversation-run',
                  ],
                },
                persisted: { kinds: ['boolean'], enum: [true] },
                value: {
                  kinds: ['object'],
                  required: ['$ref'],
                  members: {
                    $ref: {
                      kinds: ['string'],
                      pattern: [
                        { of: [[104, 104]], min: 1, max: 1 },
                        { of: [[116, 116]], min: 1, max: 1 },
                        { of: [[116, 116]], min: 1, max: 1 },
                        { of: [[112, 112]], min: 1, max: 1 },
                        { of: [[115, 115]], min: 1, max: 1 },
                        { of: [[58, 58]], min: 1, max: 1 },
                        { of: [[47, 47]], min: 1, max: 1 },
                        { of: [[47, 47]], min: 1, max: 1 },
                        { of: [[120, 120]], min: 1, max: 1 },
                        { of: [[121, 121]], min: 1, max: 1 },
                        { of: [[110, 110]], min: 1, max: 1 },
                        { of: [[111, 111]], min: 1, max: 1 },
                        { of: [[108, 108]], min: 1, max: 1 },
                        { of: [[111, 111]], min: 1, max: 1 },
                        { of: [[103, 103]], min: 1, max: 1 },
                        { of: [[46, 46]], min: 1, max: 1 },
                        { of: [[111, 111]], min: 1, max: 1 },
                        { of: [[114, 114]], min: 1, max: 1 },
                        { of: [[103, 103]], min: 1, max: 1 },
                        { of: [[47, 47]], min: 1, max: 1 },
                        { of: [[112, 112]], min: 1, max: 1 },
                        { of: [[114, 114]], min: 1, max: 1 },
                        { of: [[111, 111]], min: 1, max: 1 },
                        { of: [[116, 116]], min: 1, max: 1 },
                        { of: [[111, 111]], min: 1, max: 1 },
                        { of: [[99, 99]], min: 1, max: 1 },
                        { of: [[111, 111]], min: 1, max: 1 },
                        { of: [[108, 108]], min: 1, max: 1 },
                        { of: [[47, 47]], min: 1, max: 1 },
                        { of: [[65, 90]], min: 1, max: 1 },
                        {
                          of: [
                            [65, 90],
                            [97, 122],
                          ],
                          min: 0,
                        },
                        { of: [[46, 46]], min: 1, max: 1 },
                        { of: [[106, 106]], min: 1, max: 1 },
                        { of: [[115, 115]], min: 1, max: 1 },
                        { of: [[111, 111]], min: 1, max: 1 },
                        { of: [[110, 110]], min: 1, max: 1 },
                        {
                          either: [
                            [
                              { of: [[35, 35]], min: 1, max: 1 },
                              {
                                either: [
                                  [
                                    { of: [[47, 47]], min: 1, max: 1 },
                                    { of: [[112, 112]], min: 1, max: 1 },
                                    { of: [[114, 114]], min: 1, max: 1 },
                                    { of: [[111, 111]], min: 1, max: 1 },
                                    { of: [[112, 112]], min: 1, max: 1 },
                                    { of: [[101, 101]], min: 1, max: 1 },
                                    { of: [[114, 114]], min: 1, max: 1 },
                                    { of: [[116, 116]], min: 1, max: 1 },
                                    { of: [[105, 105]], min: 1, max: 1 },
                                    { of: [[101, 101]], min: 1, max: 1 },
                                    { of: [[115, 115]], min: 1, max: 1 },
                                    { of: [[47, 47]], min: 1, max: 1 },
                                    { of: [[97, 122]], min: 1, max: 1 },
                                    {
                                      of: [
                                        [65, 90],
                                        [97, 122],
                                      ],
                                      min: 0,
                                    },
                                  ],
                                ],
                                min: 1,
                              },
                            ],
                          ],
                          min: 0,
                          max: 1,
                        },
                      ],
                    },
                  },
                  closed: ['$ref'],
                },
              },
              closed: ['asks', 'docs', 'name', 'per', 'persisted', 'value'],
            },
            {
              kinds: ['object'],
              required: ['name', 'reads', 'value', 'docs'],
              members: {
                docs: { kinds: ['string'], minLength: 1 },
                name: {
                  kinds: ['string'],
                  pattern: [
                    { of: [[97, 122]], min: 1, max: 1 },
                    {
                      of: [
                        [65, 90],
                        [97, 122],
                      ],
                      min: 0,
                    },
                  ],
                },
                per: {
                  kinds: ['string'],
                  enum: [
                    'resource',
                    'annotation',
                    'filters',
                    'resource-filters',
                    'conversation',
                    'conversation-run',
                  ],
                },
                persisted: { kinds: ['boolean'], enum: [true] },
                reads: {
                  kinds: ['string'],
                  pattern: [
                    { of: [[71, 71]], min: 1, max: 1 },
                    { of: [[69, 69]], min: 1, max: 1 },
                    { of: [[84, 84]], min: 1, max: 1 },
                    { of: [[32, 32]], min: 1, max: 1 },
                    { of: [[47, 47]], min: 1, max: 1 },
                    {
                      of: [
                        [0, 31],
                        [33, 1114111],
                      ],
                      min: 1,
                    },
                  ],
                },
                value: {
                  kinds: ['object'],
                  required: ['$ref'],
                  members: {
                    $ref: {
                      kinds: ['string'],
                      pattern: [
                        { of: [[104, 104]], min: 1, max: 1 },
                        { of: [[116, 116]], min: 1, max: 1 },
                        { of: [[116, 116]], min: 1, max: 1 },
                        { of: [[112, 112]], min: 1, max: 1 },
                        { of: [[115, 115]], min: 1, max: 1 },
                        { of: [[58, 58]], min: 1, max: 1 },
                        { of: [[47, 47]], min: 1, max: 1 },
                        { of: [[47, 47]], min: 1, max: 1 },
                        { of: [[120, 120]], min: 1, max: 1 },
                        { of: [[121, 121]], min: 1, max: 1 },
                        { of: [[110, 110]], min: 1, max: 1 },
                        { of: [[111, 111]], min: 1, max: 1 },
                        { of: [[108, 108]], min: 1, max: 1 },
                        { of: [[111, 111]], min: 1, max: 1 },
                        { of: [[103, 103]], min: 1, max: 1 },
                        { of: [[46, 46]], min: 1, max: 1 },
                        { of: [[111, 111]], min: 1, max: 1 },
                        { of: [[114, 114]], min: 1, max: 1 },
                        { of: [[103, 103]], min: 1, max: 1 },
                        { of: [[47, 47]], min: 1, max: 1 },
                        { of: [[112, 112]], min: 1, max: 1 },
                        { of: [[114, 114]], min: 1, max: 1 },
                        { of: [[111, 111]], min: 1, max: 1 },
                        { of: [[116, 116]], min: 1, max: 1 },
                        { of: [[111, 111]], min: 1, max: 1 },
                        { of: [[99, 99]], min: 1, max: 1 },
                        { of: [[111, 111]], min: 1, max: 1 },
                        { of: [[108, 108]], min: 1, max: 1 },
                        { of: [[47, 47]], min: 1, max: 1 },
                        { of: [[65, 90]], min: 1, max: 1 },
                        {
                          of: [
                            [65, 90],
                            [97, 122],
                          ],
                          min: 0,
                        },
                        { of: [[46, 46]], min: 1, max: 1 },
                        { of: [[106, 106]], min: 1, max: 1 },
                        { of: [[115, 115]], min: 1, max: 1 },
                        { of: [[111, 111]], min: 1, max: 1 },
                        { of: [[110, 110]], min: 1, max: 1 },
                        {
                          either: [
                            [
                              { of: [[35, 35]], min: 1, max: 1 },
                              {
                                either: [
                                  [
                                    { of: [[47, 47]], min: 1, max: 1 },
                                    { of: [[112, 112]], min: 1, max: 1 },
                                    { of: [[114, 114]], min: 1, max: 1 },
                                    { of: [[111, 111]], min: 1, max: 1 },
                                    { of: [[112, 112]], min: 1, max: 1 },
                                    { of: [[101, 101]], min: 1, max: 1 },
                                    { of: [[114, 114]], min: 1, max: 1 },
                                    { of: [[116, 116]], min: 1, max: 1 },
                                    { of: [[105, 105]], min: 1, max: 1 },
                                    { of: [[101, 101]], min: 1, max: 1 },
                                    { of: [[115, 115]], min: 1, max: 1 },
                                    { of: [[47, 47]], min: 1, max: 1 },
                                    { of: [[97, 122]], min: 1, max: 1 },
                                    {
                                      of: [
                                        [65, 90],
                                        [97, 122],
                                      ],
                                      min: 0,
                                    },
                                  ],
                                ],
                                min: 1,
                              },
                            ],
                          ],
                          min: 0,
                          max: 1,
                        },
                      ],
                    },
                  },
                  closed: ['$ref'],
                },
              },
              closed: ['docs', 'name', 'per', 'persisted', 'reads', 'value'],
            },
          ],
        },
      },
      refresh: {
        kinds: ['array'],
        minItems: 1,
        items: {
          kinds: ['object'],
          oneOf: [
            {
              kinds: ['object'],
              required: ['on', 'docs'],
              members: {
                carries: {
                  kinds: ['string'],
                  pattern: [
                    { of: [[97, 122]], min: 1, max: 1 },
                    {
                      of: [
                        [65, 90],
                        [97, 122],
                      ],
                      min: 0,
                    },
                    {
                      either: [
                        [
                          { of: [[46, 46]], min: 1, max: 1 },
                          { of: [[97, 122]], min: 1, max: 1 },
                          {
                            of: [
                              [65, 90],
                              [97, 122],
                            ],
                            min: 0,
                          },
                        ],
                      ],
                      min: 0,
                    },
                  ],
                },
                docs: { kinds: ['string'], minLength: 1 },
                names: {
                  kinds: ['object'],
                  members: {
                    annotation: {
                      kinds: ['string'],
                      pattern: [
                        { of: [[97, 122]], min: 1, max: 1 },
                        {
                          of: [
                            [65, 90],
                            [97, 122],
                          ],
                          min: 0,
                        },
                        {
                          either: [
                            [
                              { of: [[46, 46]], min: 1, max: 1 },
                              { of: [[97, 122]], min: 1, max: 1 },
                              {
                                of: [
                                  [65, 90],
                                  [97, 122],
                                ],
                                min: 0,
                              },
                            ],
                          ],
                          min: 0,
                        },
                      ],
                    },
                    conversation: {
                      kinds: ['string'],
                      pattern: [
                        { of: [[97, 122]], min: 1, max: 1 },
                        {
                          of: [
                            [65, 90],
                            [97, 122],
                          ],
                          min: 0,
                        },
                        {
                          either: [
                            [
                              { of: [[46, 46]], min: 1, max: 1 },
                              { of: [[97, 122]], min: 1, max: 1 },
                              {
                                of: [
                                  [65, 90],
                                  [97, 122],
                                ],
                                min: 0,
                              },
                            ],
                          ],
                          min: 0,
                        },
                      ],
                    },
                    resource: {
                      kinds: ['string'],
                      pattern: [
                        { of: [[97, 122]], min: 1, max: 1 },
                        {
                          of: [
                            [65, 90],
                            [97, 122],
                          ],
                          min: 0,
                        },
                        {
                          either: [
                            [
                              { of: [[46, 46]], min: 1, max: 1 },
                              { of: [[97, 122]], min: 1, max: 1 },
                              {
                                of: [
                                  [65, 90],
                                  [97, 122],
                                ],
                                min: 0,
                              },
                            ],
                          ],
                          min: 0,
                        },
                      ],
                    },
                    run: {
                      kinds: ['string'],
                      pattern: [
                        { of: [[97, 122]], min: 1, max: 1 },
                        {
                          of: [
                            [65, 90],
                            [97, 122],
                          ],
                          min: 0,
                        },
                        {
                          either: [
                            [
                              { of: [[46, 46]], min: 1, max: 1 },
                              { of: [[97, 122]], min: 1, max: 1 },
                              {
                                of: [
                                  [65, 90],
                                  [97, 122],
                                ],
                                min: 0,
                              },
                            ],
                          ],
                          min: 0,
                        },
                      ],
                    },
                  },
                  closed: ['annotation', 'conversation', 'resource', 'run'],
                },
                on: {
                  kinds: ['string'],
                  pattern: [
                    { of: [[97, 122]], min: 1 },
                    { of: [[58, 58]], min: 1, max: 1 },
                    { of: [[97, 122]], min: 1 },
                    {
                      either: [
                        [
                          { of: [[45, 45]], min: 1, max: 1 },
                          { of: [[97, 122]], min: 1 },
                        ],
                      ],
                      min: 0,
                    },
                  ],
                },
                reach: { kinds: ['string'], enum: ['subject', 'held'] },
                refetches: {
                  kinds: ['array'],
                  minItems: 1,
                  items: {
                    kinds: ['string'],
                    pattern: [
                      { of: [[97, 122]], min: 1, max: 1 },
                      {
                        of: [
                          [65, 90],
                          [97, 122],
                        ],
                        min: 0,
                      },
                    ],
                  },
                },
                removes: {
                  kinds: ['array'],
                  minItems: 1,
                  items: {
                    kinds: ['string'],
                    pattern: [
                      { of: [[97, 122]], min: 1, max: 1 },
                      {
                        of: [
                          [65, 90],
                          [97, 122],
                        ],
                        min: 0,
                      },
                    ],
                  },
                },
                when: { kinds: ['string'], enum: ['enriched', 'unenriched'] },
                writes: {
                  kinds: ['array'],
                  minItems: 1,
                  items: {
                    kinds: ['string'],
                    pattern: [
                      { of: [[97, 122]], min: 1, max: 1 },
                      {
                        of: [
                          [65, 90],
                          [97, 122],
                        ],
                        min: 0,
                      },
                    ],
                  },
                },
              },
              closed: [
                'carries',
                'docs',
                'names',
                'on',
                'reach',
                'refetches',
                'removes',
                'when',
                'writes',
              ],
            },
            {
              kinds: ['object'],
              required: ['stream', 'docs'],
              members: {
                docs: { kinds: ['string'], minLength: 1 },
                reach: { kinds: ['string'], enum: ['subject', 'held'] },
                refetches: {
                  kinds: ['array'],
                  minItems: 1,
                  items: {
                    kinds: ['string'],
                    pattern: [
                      { of: [[97, 122]], min: 1, max: 1 },
                      {
                        of: [
                          [65, 90],
                          [97, 122],
                        ],
                        min: 0,
                      },
                    ],
                  },
                },
                stream: { kinds: ['string'], enum: ['reopened', 'unreadable'] },
              },
              closed: ['docs', 'reach', 'refetches', 'stream'],
            },
          ],
        },
      },
    },
    closed: ['$comment', 'queries', 'refresh'],
  },
  ClientSecretForm: {
    kinds: ['object'],
    required: ['grant_type', 'client_id', 'client_secret'],
    members: {
      client_id: { kinds: ['string'] },
      client_secret: { kinds: ['string'] },
      grant_type: { kinds: ['string'], enum: ['client_credentials'] },
    },
    held: ['client_id', 'client_secret', 'grant_type'],
  },
  ClientTesting: {
    kinds: ['object'],
    required: [
      '$comment',
      'faultActions',
      'delayMs',
      'scheduleLength',
      'slack',
      'deliveryOps',
      'records',
    ],
    members: {
      $comment: {
        kinds: ['string'],
        pattern: [
          { of: [[0, 1114111]], min: 0 },
          {
            of: [
              [0, 8],
              [14, 31],
              [33, 159],
              [161, 5759],
              [5761, 8191],
              [8203, 8231],
              [8234, 8238],
              [8240, 8286],
              [8288, 12287],
              [12289, 65278],
              [65280, 1114111],
            ],
            min: 1,
            max: 1,
          },
          { of: [[0, 1114111]], min: 0 },
        ],
      },
      delayMs: {
        kinds: ['object'],
        required: ['docs', 'minimum', 'maximum'],
        members: {
          docs: { kinds: ['string'], minLength: 1 },
          maximum: {
            kinds: ['integer'],
            minimum: 0,
            maximum: 9007199254740991,
          },
          minimum: {
            kinds: ['integer'],
            minimum: 0,
            maximum: 9007199254740991,
          },
        },
        closed: ['docs', 'maximum', 'minimum'],
      },
      deliveryOps: {
        kinds: ['object'],
        required: ['docs', 'ops'],
        members: {
          docs: { kinds: ['string'], minLength: 1 },
          ops: {
            kinds: ['array'],
            minItems: 1,
            items: {
              kinds: ['string'],
              pattern: [{ of: [[97, 122]], min: 1 }],
            },
          },
        },
        closed: ['docs', 'ops'],
      },
      faultActions: {
        kinds: ['array'],
        minItems: 1,
        items: {
          kinds: ['object'],
          required: ['name', 'kind', 'docs', 'holds'],
          members: {
            docs: { kinds: ['string'], minLength: 1 },
            holds: {
              kinds: ['array'],
              items: {
                kinds: ['string'],
                pattern: [
                  { of: [[97, 122]], min: 1, max: 1 },
                  {
                    of: [
                      [65, 90],
                      [97, 122],
                    ],
                    min: 0,
                  },
                ],
              },
            },
            kind: {
              kinds: ['string'],
              pattern: [
                { of: [[97, 122]], min: 1 },
                {
                  either: [
                    [
                      { of: [[45, 45]], min: 1, max: 1 },
                      { of: [[97, 122]], min: 1 },
                    ],
                  ],
                  min: 0,
                },
              ],
            },
            name: {
              kinds: ['string'],
              pattern: [
                { of: [[65, 90]], min: 1, max: 1 },
                {
                  of: [
                    [65, 90],
                    [97, 122],
                  ],
                  min: 0,
                },
              ],
            },
          },
          closed: ['docs', 'holds', 'kind', 'name'],
        },
      },
      records: {
        kinds: ['array'],
        minItems: 1,
        items: {
          kinds: ['object'],
          required: ['name', 'docs', 'members'],
          members: {
            docs: { kinds: ['string'], minLength: 1 },
            members: {
              kinds: ['array'],
              minItems: 1,
              items: {
                kinds: ['string'],
                pattern: [
                  { of: [[97, 122]], min: 1, max: 1 },
                  {
                    of: [
                      [65, 90],
                      [97, 122],
                    ],
                    min: 0,
                  },
                ],
              },
            },
            name: {
              kinds: ['string'],
              pattern: [
                { of: [[65, 90]], min: 1, max: 1 },
                {
                  of: [
                    [65, 90],
                    [97, 122],
                  ],
                  min: 0,
                },
              ],
            },
          },
          closed: ['docs', 'members', 'name'],
        },
      },
      scheduleLength: {
        kinds: ['object'],
        required: ['docs', 'minimum', 'maximum'],
        members: {
          docs: { kinds: ['string'], minLength: 1 },
          maximum: {
            kinds: ['integer'],
            minimum: 0,
            maximum: 9007199254740991,
          },
          minimum: {
            kinds: ['integer'],
            minimum: 1,
            maximum: 9007199254740991,
          },
        },
        closed: ['docs', 'maximum', 'minimum'],
      },
      slack: {
        kinds: ['object'],
        required: ['docs', 'times'],
        members: {
          docs: { kinds: ['string'], minLength: 1 },
          times: { kinds: ['integer'], minimum: 1, maximum: 9007199254740991 },
        },
        closed: ['docs', 'times'],
      },
    },
    closed: [
      '$comment',
      'delayMs',
      'deliveryOps',
      'faultActions',
      'records',
      'scheduleLength',
      'slack',
    ],
  },
  CloneResourceWithTokenResponse: {
    kinds: ['object'],
    required: ['token', 'expiresAt', 'resource'],
    members: {
      expiresAt: { kinds: ['string'] },
      resource: { ref: 'ResourceDescriptor' },
      token: { kinds: ['string'] },
    },
    held: ['expiresAt', 'resource', 'token'],
  },
  CodespaceRoot: {
    kinds: ['object'],
    required: ['placement', 'repo', 'codespace', 'registered'],
    members: {
      codespace: { kinds: ['string'] },
      codespaceState: { kinds: ['string'] },
      did: { ref: 'KbDid' },
      forwardPort: {
        kinds: ['integer'],
        minimum: 1,
        maximum: 9007199254740991,
      },
      forwarded: { kinds: ['boolean'] },
      placement: { kinds: ['string'], enum: ['codespace'] },
      reachable: { kinds: ['boolean'] },
      registered: { kinds: ['boolean'] },
      repo: { kinds: ['string'] },
      siteName: { kinds: ['string'] },
    },
    closed: [
      'codespace',
      'codespaceState',
      'did',
      'forwardPort',
      'forwarded',
      'placement',
      'reachable',
      'registered',
      'repo',
      'siteName',
    ],
  },
  CommandError: {
    kinds: ['object'],
    required: ['message'],
    members: {
      code: {
        kinds: ['string'],
        recognized: [
          'peer-unavailable',
          'not-found',
          'not-registered',
          'none-pending',
        ],
      },
      details: { kinds: ['string'] },
      message: { kinds: ['string'] },
    },
    held: ['code', 'details', 'message'],
  },
  CommentingJobParams: {
    kinds: ['object'],
    required: ['motivation'],
    members: {
      density: { kinds: ['number'] },
      instructions: { kinds: ['string'] },
      language: { kinds: ['string'] },
      motivation: { kinds: ['string'], enum: ['commenting'] },
      sourceLanguage: { kinds: ['string'] },
      tone: {
        kinds: ['string'],
        enum: ['scholarly', 'explanatory', 'conversational', 'technical'],
      },
    },
    closed: [
      'density',
      'instructions',
      'language',
      'motivation',
      'sourceLanguage',
      'tone',
    ],
  },
  CompletedJobAppend: {
    kinds: ['object'],
    required: ['type', 'payload'],
    members: {
      payload: { ref: 'JobCompletedPayload' },
      type: { kinds: ['string'], enum: ['job:completed'] },
    },
    closed: ['payload', 'type'],
  },
  CompletedJobSettleCommand: {
    kinds: ['object'],
    required: ['jobId', 'attempt', 'outcome'],
    members: {
      _userId: { ref: 'UserId' },
      attempt: { ref: 'JobAttempt' },
      instrument: {
        kinds: ['array'],
        minItems: 1,
        maxItems: 16,
        items: { ref: 'Instrument' },
      },
      jobId: { ref: 'JobId' },
      outcome: { kinds: ['string'], enum: ['completed'] },
      result: { ref: 'JobResult' },
    },
    closed: ['_userId', 'attempt', 'instrument', 'jobId', 'outcome', 'result'],
  },
  ConformanceBusFetch: {
    kinds: ['object'],
    required: ['fetch', 'as'],
    members: {
      as: {
        kinds: ['string'],
        pattern: [
          {
            of: [
              [65, 90],
              [97, 122],
            ],
            min: 1,
            max: 1,
          },
          {
            of: [
              [48, 57],
              [65, 90],
              [97, 122],
            ],
            min: 0,
          },
        ],
      },
      fetch: {
        kinds: ['string'],
        pattern: [
          { of: [[97, 122]], min: 1 },
          { of: [[58, 58]], min: 1, max: 1 },
          {
            of: [
              [45, 45],
              [97, 122],
            ],
            min: 1,
          },
        ],
      },
    },
    closed: ['as', 'fetch', 'payload'],
  },
  ConformanceCase: {
    kinds: ['object'],
    required: ['about', 'source', 'steps'],
    members: {
      about: { kinds: ['string'], minLength: 1 },
      planes: {
        kinds: ['array'],
        minItems: 1,
        items: { kinds: ['string'], enum: ['in-process', 'nats'] },
      },
      source: { kinds: ['string'], minLength: 1 },
      steps: {
        kinds: ['array'],
        minItems: 1,
        items: { ref: 'ConformanceStep' },
      },
      telemetry: { kinds: ['string'], enum: ['recorded', 'dropped'] },
      tier: { kinds: ['string'], enum: ['fleet', 'parity'] },
    },
    closed: ['about', 'planes', 'source', 'steps', 'telemetry', 'tier'],
  },
  ConformanceDriverLine: {
    kinds: ['object'],
    oneOf: [
      {
        kinds: ['object'],
        required: ['ready'],
        members: { ready: { kinds: ['boolean'], enum: [true] } },
        closed: ['ready'],
      },
      {
        kinds: ['object'],
        required: ['id', 'ok'],
        members: {
          id: { kinds: ['integer'], minimum: 1, maximum: 9007199254740991 },
        },
        closed: ['id', 'ok'],
      },
      {
        kinds: ['object'],
        required: ['id', 'error'],
        members: {
          error: { ref: 'ConformanceFailure' },
          id: { kinds: ['integer'], minimum: 1, maximum: 9007199254740991 },
        },
        closed: ['error', 'id'],
      },
      {
        kinds: ['object'],
        required: ['id', 'abandoned'],
        members: {
          abandoned: { kinds: ['boolean'], enum: [true] },
          id: { kinds: ['integer'], minimum: 1, maximum: 9007199254740991 },
        },
        closed: ['abandoned', 'id'],
      },
      {
        kinds: ['object'],
        required: ['id', 'unsupported'],
        members: {
          id: { kinds: ['integer'], minimum: 1, maximum: 9007199254740991 },
          unsupported: { kinds: ['boolean'], enum: [true] },
        },
        closed: ['id', 'unsupported'],
      },
      {
        kinds: ['object'],
        required: ['id', 'misuse'],
        members: {
          id: { kinds: ['integer'], minimum: 1, maximum: 9007199254740991 },
          misuse: { kinds: ['string'] },
        },
        closed: ['id', 'misuse'],
      },
      {
        kinds: ['object'],
        required: ['state'],
        members: { state: { kinds: ['string'] } },
        closed: ['state'],
      },
      {
        kinds: ['object'],
        required: ['frame'],
        members: {
          frame: {
            kinds: ['object'],
            required: ['channel'],
            members: {
              channel: { kinds: ['string'] },
              correlationId: { kinds: ['string'] },
              scope: { ref: 'ResourceId' },
              trace: { ref: 'TraceCarrier' },
            },
            closed: ['channel', 'correlationId', 'payload', 'scope', 'trace'],
          },
        },
        closed: ['frame'],
      },
      {
        kinds: ['object'],
        required: ['error'],
        members: { error: { ref: 'ConformanceFailure' } },
        closed: ['error'],
      },
      {
        kinds: ['object'],
        required: ['progress'],
        members: {
          progress: {
            kinds: ['object'],
            required: ['upload', 'bytesUploaded'],
            members: {
              bytesUploaded: {
                kinds: ['integer'],
                minimum: 0,
                maximum: 9007199254740991,
              },
              totalBytes: {
                kinds: ['integer'],
                minimum: 0,
                maximum: 9007199254740991,
              },
              upload: {
                kinds: ['integer'],
                minimum: 1,
                maximum: 9007199254740991,
              },
            },
            closed: ['bytesUploaded', 'totalBytes', 'upload'],
          },
        },
        closed: ['progress'],
      },
      {
        kinds: ['object'],
        required: ['emission'],
        members: {
          emission: {
            kinds: ['object'],
            required: ['observer', 'state'],
            members: {
              observer: { kinds: ['string'] },
              state: {
                kinds: ['object'],
                oneOf: [
                  {
                    kinds: ['object'],
                    required: ['status'],
                    members: {
                      status: { kinds: ['string'], enum: ['pending'] },
                    },
                    closed: ['status'],
                  },
                  {
                    kinds: ['object'],
                    required: ['status', 'value'],
                    members: { status: { kinds: ['string'], enum: ['ready'] } },
                    closed: ['status', 'value'],
                  },
                  {
                    kinds: ['object'],
                    required: ['status', 'error'],
                    members: {
                      error: { ref: 'ConformanceFailure' },
                      status: { kinds: ['string'], enum: ['failed'] },
                    },
                    closed: ['error', 'status'],
                  },
                ],
              },
            },
            closed: ['observer', 'state'],
          },
        },
        closed: ['emission'],
      },
      {
        kinds: ['object'],
        required: ['completed'],
        members: { completed: { kinds: ['string'] } },
        closed: ['completed'],
      },
      {
        kinds: ['object'],
        required: ['claimed'],
        members: { claimed: { ref: 'ConformanceHeldJob' } },
        closed: ['claimed'],
      },
      {
        kinds: ['object'],
        required: ['refused'],
        members: { refused: { ref: 'ConformanceFailure' } },
        closed: ['refused'],
      },
      {
        kinds: ['object'],
        required: ['signalled'],
        members: { signalled: { kinds: ['string'] } },
        closed: ['signalled'],
      },
      {
        kinds: ['object'],
        required: ['stalled'],
        members: { stalled: { kinds: ['string'] } },
        closed: ['stalled'],
      },
    ],
  },
  ConformanceFailure: {
    kinds: ['object'],
    required: ['detail'],
    members: {
      code: { kinds: ['string'] },
      detail: { kinds: ['string'] },
      failureClass: { ref: 'FailureClass' },
      status: { ref: 'HttpStatus' },
    },
    closed: ['code', 'detail', 'failureClass', 'status'],
  },
  ConformanceHeldJob: {
    kinds: ['object'],
    required: [
      'jobId',
      'jobType',
      'resourceId',
      'params',
      'attempt',
      'completedUnits',
      'unitCursors',
      'retryCount',
      'maxRetries',
      'description',
    ],
    members: {
      attempt: { ref: 'JobAttempt' },
      completedUnits: { kinds: ['array'], items: { kinds: ['string'] } },
      description: {
        kinds: ['object'],
        oneOf: [{ ref: 'MarkJobParams' }, { ref: 'YieldJobParams' }],
      },
      jobId: { ref: 'JobId' },
      jobType: { ref: 'JobType' },
      maxRetries: { kinds: ['integer'], minimum: 0, maximum: 9007199254740991 },
      params: { ref: 'JobParams' },
      resourceId: { ref: 'ResourceId' },
      retryCount: { kinds: ['integer'], minimum: 0, maximum: 9007199254740991 },
      unitCursors: { kinds: ['object'], values: { ref: 'UnitCursor' } },
    },
    closed: [
      'attempt',
      'completedUnits',
      'description',
      'jobId',
      'jobType',
      'maxRetries',
      'params',
      'resourceId',
      'retryCount',
      'unitCursors',
    ],
  },
  ConformanceHttpFetch: {
    kinds: ['object'],
    required: ['fetch'],
    members: {
      fetch: {
        kinds: ['string'],
        pattern: [
          { of: [[71, 71]], min: 1, max: 1 },
          { of: [[69, 69]], min: 1, max: 1 },
          { of: [[84, 84]], min: 1, max: 1 },
          { of: [[32, 32]], min: 1, max: 1 },
          { of: [[47, 47]], min: 1, max: 1 },
          { of: [[0, 1114111]], min: 0 },
        ],
      },
      status: { kinds: ['integer'], minimum: 100, maximum: 599 },
    },
    closed: ['fetch', 'params', 'status'],
  },
  ConformanceImplementations: {
    kinds: ['object'],
    required: ['launcher', 'target', 'sdks'],
    members: {
      launcher: {
        kinds: ['array'],
        minItems: 1,
        items: { kinds: ['string'], minLength: 1 },
      },
      modelCatalogue: { kinds: ['string'], minLength: 1 },
      sdks: {
        kinds: ['object'],
        values: {
          kinds: ['object'],
          members: {
            exempt: {
              kinds: ['object'],
              values: { kinds: ['string'], minLength: 1 },
            },
            live: {
              kinds: ['object'],
              required: ['command', 'tier'],
              members: {
                command: {
                  kinds: ['array'],
                  minItems: 1,
                  items: { kinds: ['string'], minLength: 1 },
                },
                tier: { kinds: ['string'], enum: ['fleet', 'parity'] },
              },
              closed: ['command', 'tier'],
            },
            wire: {
              kinds: ['array'],
              minItems: 1,
              items: { kinds: ['string'], minLength: 1 },
            },
            worker: {
              kinds: ['array'],
              minItems: 1,
              items: { kinds: ['string'], minLength: 1 },
            },
          },
          closed: ['exempt', 'live', 'wire', 'worker'],
        },
      },
      target: { ref: 'LocalTarget' },
    },
    closed: ['launcher', 'modelCatalogue', 'sdks', 'target'],
  },
  ConformanceStep: {
    kinds: ['object'],
    oneOf: [
      {
        kinds: ['object'],
        required: ['let'],
        members: { let: { kinds: ['object'], minMembers: 1 } },
        closed: ['let'],
      },
      {
        kinds: ['object'],
        required: ['driver'],
        members: {
          as: {
            kinds: ['string'],
            pattern: [
              {
                of: [
                  [65, 90],
                  [97, 122],
                ],
                min: 1,
                max: 1,
              },
              {
                of: [
                  [48, 57],
                  [65, 90],
                  [97, 122],
                ],
                min: 0,
              },
            ],
          },
          driver: { kinds: ['string'], minLength: 1 },
          with: { kinds: ['object'] },
        },
        closed: ['as', 'driver', 'fails', 'returns', 'with'],
        notAll: [['returns', 'fails']],
      },
      {
        kinds: ['object'],
        required: ['abandon'],
        members: {
          abandon: {
            kinds: ['string'],
            pattern: [
              {
                of: [
                  [65, 90],
                  [97, 122],
                ],
                min: 1,
                max: 1,
              },
              {
                of: [
                  [48, 57],
                  [65, 90],
                  [97, 122],
                ],
                min: 0,
              },
            ],
          },
        },
        closed: ['abandon'],
      },
      {
        kinds: ['object'],
        required: ['settles'],
        members: {
          abandoned: { kinds: ['boolean'], enum: [true] },
          settles: {
            kinds: ['string'],
            pattern: [
              {
                of: [
                  [65, 90],
                  [97, 122],
                ],
                min: 1,
                max: 1,
              },
              {
                of: [
                  [48, 57],
                  [65, 90],
                  [97, 122],
                ],
                min: 0,
              },
            ],
          },
        },
        closed: ['abandoned', 'fails', 'returns', 'settles'],
        notAll: [
          ['returns', 'fails'],
          ['returns', 'abandoned'],
          ['fails', 'abandoned'],
        ],
      },
      {
        kinds: ['object'],
        required: ['wire'],
        members: {
          as: {
            kinds: ['string'],
            pattern: [
              {
                of: [
                  [65, 90],
                  [97, 122],
                ],
                min: 1,
                max: 1,
              },
              {
                of: [
                  [48, 57],
                  [65, 90],
                  [97, 122],
                ],
                min: 0,
              },
            ],
          },
          at: { kinds: ['string'], enum: ['arrival', 'answer', 'live'] },
          follows: {
            kinds: ['string'],
            pattern: [
              {
                of: [
                  [65, 90],
                  [97, 122],
                ],
                min: 1,
                max: 1,
              },
              {
                of: [
                  [48, 57],
                  [65, 90],
                  [97, 122],
                ],
                min: 0,
              },
            ],
          },
          headers: { kinds: ['object'] },
          status: { ref: 'HttpStatus' },
          waited: {
            kinds: ['string'],
            pattern: [
              {
                of: [
                  [65, 90],
                  [97, 122],
                ],
                min: 1,
                max: 1,
              },
              {
                of: [
                  [48, 57],
                  [65, 90],
                  [97, 122],
                ],
                min: 0,
              },
            ],
          },
          wire: {
            kinds: ['string'],
            pattern: [
              {
                either: [
                  [
                    { of: [[71, 71]], min: 1, max: 1 },
                    { of: [[69, 69]], min: 1, max: 1 },
                    { of: [[84, 84]], min: 1, max: 1 },
                  ],
                  [
                    { of: [[80, 80]], min: 1, max: 1 },
                    { of: [[79, 79]], min: 1, max: 1 },
                    { of: [[83, 83]], min: 1, max: 1 },
                    { of: [[84, 84]], min: 1, max: 1 },
                  ],
                  [
                    { of: [[80, 80]], min: 1, max: 1 },
                    { of: [[85, 85]], min: 1, max: 1 },
                    { of: [[84, 84]], min: 1, max: 1 },
                  ],
                  [
                    { of: [[68, 68]], min: 1, max: 1 },
                    { of: [[69, 69]], min: 1, max: 1 },
                    { of: [[76, 76]], min: 1, max: 1 },
                    { of: [[69, 69]], min: 1, max: 1 },
                    { of: [[84, 84]], min: 1, max: 1 },
                    { of: [[69, 69]], min: 1, max: 1 },
                  ],
                  [
                    { of: [[80, 80]], min: 1, max: 1 },
                    { of: [[65, 65]], min: 1, max: 1 },
                    { of: [[84, 84]], min: 1, max: 1 },
                    { of: [[67, 67]], min: 1, max: 1 },
                    { of: [[72, 72]], min: 1, max: 1 },
                  ],
                ],
                min: 1,
                max: 1,
              },
              { of: [[32, 32]], min: 1, max: 1 },
              { of: [[47, 47]], min: 1, max: 1 },
              { of: [[0, 1114111]], min: 0 },
            ],
          },
        },
        closed: [
          'answer',
          'as',
          'at',
          'body',
          'follows',
          'headers',
          'params',
          'status',
          'token',
          'waited',
          'wire',
        ],
      },
      {
        kinds: ['object'],
        required: ['carried', 'is'],
        members: {
          carried: {
            kinds: ['string'],
            pattern: [
              {
                of: [
                  [65, 90],
                  [97, 122],
                ],
                min: 1,
                max: 1,
              },
              {
                of: [
                  [48, 57],
                  [65, 90],
                  [97, 122],
                ],
                min: 0,
              },
            ],
          },
        },
        closed: ['carried', 'is'],
      },
      {
        kinds: ['object'],
        required: ['closed'],
        members: {
          closed: {
            kinds: ['string'],
            pattern: [
              {
                of: [
                  [65, 90],
                  [97, 122],
                ],
                min: 1,
                max: 1,
              },
              {
                of: [
                  [48, 57],
                  [65, 90],
                  [97, 122],
                ],
                min: 0,
              },
            ],
          },
        },
        closed: ['closed'],
      },
      {
        kinds: ['object'],
        required: ['progress'],
        members: {
          progress: {
            kinds: ['string'],
            pattern: [
              {
                of: [
                  [65, 90],
                  [97, 122],
                ],
                min: 1,
                max: 1,
              },
              {
                of: [
                  [48, 57],
                  [65, 90],
                  [97, 122],
                ],
                min: 0,
              },
            ],
          },
        },
        closed: ['progress'],
      },
      {
        kinds: ['object'],
        required: ['state'],
        members: { state: { ref: 'ConnectionState' } },
        closed: ['state'],
      },
      {
        kinds: ['object'],
        required: ['stays'],
        members: { stays: { ref: 'ConnectionState' } },
        closed: ['stays'],
      },
      {
        kinds: ['object'],
        required: ['frame', 'is'],
        members: { frame: { kinds: ['string'], minLength: 1 } },
        closed: ['frame', 'is'],
      },
      {
        kinds: ['object'],
        required: ['frames', 'count'],
        members: {
          count: { kinds: ['integer'], minimum: 1, maximum: 9007199254740991 },
          frames: { kinds: ['string'], minLength: 1 },
        },
        closed: ['count', 'frames'],
      },
      { kinds: ['object'], required: ['error'], closed: ['error'] },
      {
        kinds: ['object'],
        required: ['backend'],
        members: {
          backend: {
            kinds: ['string'],
            enum: [
              'listen',
              'emit',
              'record',
              'content',
              'description',
              'annotations',
              'representation',
              'conversation',
              'conversation-run',
              'uploaded',
              'added',
              'address-opened',
              'refuse',
              'unanswered',
              'answer-lost',
              'hold',
              'release',
              'rechunk',
              'carry',
              'cut',
              'down',
              'up',
              'archivist',
            ],
          },
          turnedAway: {
            kinds: ['object', 'string'],
            oneOf: [
              { kinds: ['string'], enum: ['refused'] },
              {
                kinds: ['object'],
                required: ['readWithout'],
                members: {
                  readWithout: {
                    kinds: ['array'],
                    minItems: 1,
                    items: {
                      kinds: ['string'],
                      pattern: [
                        {
                          of: [
                            [65, 90],
                            [95, 95],
                            [97, 122],
                          ],
                          min: 1,
                          max: 1,
                        },
                        {
                          of: [
                            [48, 57],
                            [65, 90],
                            [95, 95],
                            [97, 122],
                          ],
                          min: 0,
                        },
                        {
                          either: [
                            [
                              { of: [[46, 46]], min: 1, max: 1 },
                              {
                                of: [
                                  [65, 90],
                                  [95, 95],
                                  [97, 122],
                                ],
                                min: 1,
                                max: 1,
                              },
                              {
                                of: [
                                  [48, 57],
                                  [65, 90],
                                  [95, 95],
                                  [97, 122],
                                ],
                                min: 0,
                              },
                            ],
                          ],
                          min: 0,
                        },
                      ],
                    },
                  },
                },
                closed: ['readWithout'],
              },
            ],
          },
          with: { kinds: ['object'] },
        },
        closed: ['backend', 'turnedAway', 'with'],
      },
      {
        kinds: ['object'],
        required: ['quiet'],
        members: {
          quiet: { kinds: ['integer'], minimum: 1, maximum: 9007199254740991 },
        },
        closed: ['quiet'],
      },
      {
        kinds: ['object'],
        required: ['observe', 'as'],
        members: {
          as: {
            kinds: ['string'],
            pattern: [
              {
                of: [
                  [65, 90],
                  [97, 122],
                ],
                min: 1,
                max: 1,
              },
              {
                of: [
                  [48, 57],
                  [65, 90],
                  [97, 122],
                ],
                min: 0,
              },
            ],
          },
          observe: {
            kinds: ['object'],
            required: ['query'],
            members: { query: { kinds: ['string'], minLength: 1 } },
            closed: [
              'annotation',
              'conversation',
              'filters',
              'query',
              'resource',
              'run',
              'search',
            ],
          },
        },
        closed: ['as', 'observe'],
      },
      {
        kinds: ['object'],
        required: ['leave'],
        members: {
          leave: {
            kinds: ['string'],
            pattern: [
              {
                of: [
                  [65, 90],
                  [97, 122],
                ],
                min: 1,
                max: 1,
              },
              {
                of: [
                  [48, 57],
                  [65, 90],
                  [97, 122],
                ],
                min: 0,
              },
            ],
          },
        },
        closed: ['leave'],
      },
      {
        kinds: ['object'],
        required: ['reaches', 'state'],
        members: {
          reaches: {
            kinds: ['string'],
            pattern: [
              {
                of: [
                  [65, 90],
                  [97, 122],
                ],
                min: 1,
                max: 1,
              },
              {
                of: [
                  [48, 57],
                  [65, 90],
                  [97, 122],
                ],
                min: 0,
              },
            ],
          },
        },
        closed: ['reaches', 'state'],
      },
      {
        kinds: ['object'],
        required: ['holds', 'state'],
        members: {
          holds: {
            kinds: ['string'],
            pattern: [
              {
                of: [
                  [65, 90],
                  [97, 122],
                ],
                min: 1,
                max: 1,
              },
              {
                of: [
                  [48, 57],
                  [65, 90],
                  [97, 122],
                ],
                min: 0,
              },
            ],
          },
        },
        closed: ['holds', 'state'],
      },
      {
        kinds: ['object'],
        required: ['completes'],
        members: {
          completes: {
            kinds: ['string'],
            pattern: [
              {
                of: [
                  [65, 90],
                  [97, 122],
                ],
                min: 1,
                max: 1,
              },
              {
                of: [
                  [48, 57],
                  [65, 90],
                  [97, 122],
                ],
                min: 0,
              },
            ],
          },
        },
        closed: ['completes'],
      },
      { ref: 'ConformanceBusFetch' },
      { ref: 'ConformanceHttpFetch' },
      {
        kinds: ['object'],
        required: ['fetches'],
        members: {
          fetches: {
            kinds: ['array'],
            minItems: 2,
            items: {
              kinds: ['object'],
              oneOf: [
                { ref: 'ConformanceBusFetch' },
                { ref: 'ConformanceHttpFetch' },
              ],
            },
          },
        },
        closed: ['fetches'],
      },
      {
        kinds: ['object'],
        required: ['scopes'],
        members: { scopes: { kinds: ['array'] } },
        closed: ['scopes'],
      },
      { kinds: ['object'], required: ['claimed'], closed: ['claimed'] },
      { kinds: ['object'], required: ['refused'], closed: ['refused'] },
      { kinds: ['object'], required: ['signalled'], closed: ['signalled'] },
      { kinds: ['object'], required: ['stalled'], closed: ['stalled'] },
    ],
  },
  ConnectionIdentity: {
    kinds: ['object'],
    required: ['did', 'description'],
    members: { description: { ref: 'KbDescription' }, did: { ref: 'KbDid' } },
    closed: ['description', 'did'],
  },
  ConnectionState: {
    kinds: ['string'],
    enum: [
      'initial',
      'connecting',
      'open',
      'reconnecting',
      'degraded',
      'unauthenticated',
      'closed',
    ],
  },
  ContentFormat: { kinds: ['string'] },
  ContextualSummaryResponse: {
    kinds: ['object'],
    required: ['summary', 'relevantFields', 'context'],
    members: {
      context: {
        kinds: ['object'],
        required: ['selected'],
        members: {
          after: { kinds: ['string'] },
          before: { kinds: ['string'] },
          selected: { kinds: ['string'] },
        },
        held: ['after', 'before', 'selected'],
      },
      relevantFields: {
        kinds: ['object'],
        required: ['resourceId', 'resourceName', 'entityTypes'],
        members: {
          entityTypes: { kinds: ['array'], items: { kinds: ['string'] } },
          resourceId: { ref: 'ResourceId' },
          resourceName: { kinds: ['string'] },
        },
        closed: ['entityTypes', 'resourceId', 'resourceName'],
      },
      summary: { kinds: ['string'] },
    },
    held: ['context', 'relevantFields', 'summary'],
  },
  ControlCli: {
    kinds: ['object'],
    required: ['$comment', 'commands'],
    members: {
      $comment: {
        kinds: ['string'],
        pattern: [
          { of: [[0, 1114111]], min: 0 },
          {
            of: [
              [0, 8],
              [14, 31],
              [33, 159],
              [161, 5759],
              [5761, 8191],
              [8203, 8231],
              [8234, 8238],
              [8240, 8286],
              [8288, 12287],
              [12289, 65278],
              [65280, 1114111],
            ],
            min: 1,
            max: 1,
          },
          { of: [[0, 1114111]], min: 0 },
        ],
      },
      commands: {
        kinds: ['object'],
        values: {
          kinds: ['object'],
          required: ['parser', 'method', 'flags'],
          members: {
            flags: {
              kinds: ['object'],
              values: {
                kinds: ['object'],
                oneOf: [
                  {
                    kinds: ['object'],
                    required: ['fields'],
                    members: {
                      fields: {
                        kinds: ['array'],
                        minItems: 1,
                        items: {
                          kinds: ['string'],
                          pattern: [
                            { of: [[97, 122]], min: 1, max: 1 },
                            {
                              of: [
                                [65, 90],
                                [97, 122],
                              ],
                              min: 0,
                            },
                            {
                              either: [
                                [
                                  { of: [[46, 46]], min: 1, max: 1 },
                                  { of: [[97, 122]], min: 1, max: 1 },
                                  {
                                    of: [
                                      [65, 90],
                                      [97, 122],
                                    ],
                                    min: 0,
                                  },
                                ],
                              ],
                              min: 1,
                            },
                          ],
                        },
                      },
                      notes: { kinds: ['string'], minLength: 1 },
                    },
                    closed: ['fields', 'notes'],
                  },
                  {
                    kinds: ['object'],
                    required: ['method'],
                    members: {
                      method: {
                        kinds: ['string'],
                        pattern: [
                          { of: [[97, 122]], min: 1, max: 1 },
                          {
                            of: [
                              [65, 90],
                              [97, 122],
                            ],
                            min: 0,
                          },
                          {
                            either: [
                              [
                                { of: [[46, 46]], min: 1, max: 1 },
                                { of: [[97, 122]], min: 1, max: 1 },
                                {
                                  of: [
                                    [65, 90],
                                    [97, 122],
                                  ],
                                  min: 0,
                                },
                              ],
                            ],
                            min: 1,
                          },
                        ],
                      },
                    },
                    closed: ['method'],
                  },
                  {
                    kinds: ['object'],
                    required: ['cliOnly'],
                    members: { cliOnly: { kinds: ['string'], minLength: 1 } },
                    closed: ['cliOnly'],
                  },
                ],
              },
            },
            method: {
              kinds: ['string'],
              pattern: [
                { of: [[97, 122]], min: 1, max: 1 },
                {
                  of: [
                    [65, 90],
                    [97, 122],
                  ],
                  min: 0,
                },
                {
                  either: [
                    [
                      { of: [[46, 46]], min: 1, max: 1 },
                      { of: [[97, 122]], min: 1, max: 1 },
                      {
                        of: [
                          [65, 90],
                          [97, 122],
                        ],
                        min: 0,
                      },
                    ],
                  ],
                  min: 1,
                },
              ],
            },
            parser: {
              kinds: ['string'],
              pattern: [
                {
                  of: [
                    [65, 90],
                    [97, 122],
                  ],
                  min: 1,
                },
              ],
            },
            positionals: {
              kinds: ['array'],
              minItems: 1,
              items: {
                kinds: ['object'],
                oneOf: [
                  {
                    kinds: ['object'],
                    required: ['name', 'fields'],
                    members: {
                      fields: {
                        kinds: ['array'],
                        minItems: 1,
                        items: {
                          kinds: ['string'],
                          pattern: [
                            { of: [[97, 122]], min: 1, max: 1 },
                            {
                              of: [
                                [65, 90],
                                [97, 122],
                              ],
                              min: 0,
                            },
                            {
                              either: [
                                [
                                  { of: [[46, 46]], min: 1, max: 1 },
                                  { of: [[97, 122]], min: 1, max: 1 },
                                  {
                                    of: [
                                      [65, 90],
                                      [97, 122],
                                    ],
                                    min: 0,
                                  },
                                ],
                              ],
                              min: 1,
                            },
                          ],
                        },
                      },
                      name: { kinds: ['string'], minLength: 1 },
                    },
                    closed: ['fields', 'name'],
                  },
                  {
                    kinds: ['object'],
                    required: ['name', 'cliOnly'],
                    members: {
                      cliOnly: { kinds: ['string'], minLength: 1 },
                      name: { kinds: ['string'], minLength: 1 },
                    },
                    closed: ['cliOnly', 'name'],
                  },
                ],
              },
            },
          },
          closed: ['flags', 'method', 'parser', 'positionals'],
        },
      },
    },
    closed: ['$comment', 'commands'],
  },
  ControlRpcCodes: {
    kinds: ['object'],
    required: ['$comment', 'codes'],
    members: {
      $comment: {
        kinds: ['string'],
        pattern: [
          { of: [[0, 1114111]], min: 0 },
          {
            of: [
              [0, 8],
              [14, 31],
              [33, 159],
              [161, 5759],
              [5761, 8191],
              [8203, 8231],
              [8234, 8238],
              [8240, 8286],
              [8288, 12287],
              [12289, 65278],
              [65280, 1114111],
            ],
            min: 1,
            max: 1,
          },
          { of: [[0, 1114111]], min: 0 },
        ],
      },
      codes: {
        kinds: ['array'],
        minItems: 1,
        items: {
          kinds: ['object'],
          required: ['number', 'name', 'docs'],
          members: {
            data: { ref: 'ErrorData' },
            docs: {
              kinds: ['string'],
              pattern: [
                { of: [[0, 1114111]], min: 0 },
                {
                  of: [
                    [0, 8],
                    [14, 31],
                    [33, 159],
                    [161, 5759],
                    [5761, 8191],
                    [8203, 8231],
                    [8234, 8238],
                    [8240, 8286],
                    [8288, 12287],
                    [12289, 65278],
                    [65280, 1114111],
                  ],
                  min: 1,
                  max: 1,
                },
                { of: [[0, 1114111]], min: 0 },
              ],
            },
            name: {
              kinds: ['string'],
              pattern: [
                { of: [[97, 122]], min: 1 },
                {
                  either: [
                    [
                      { of: [[45, 45]], min: 1, max: 1 },
                      { of: [[97, 122]], min: 1 },
                    ],
                  ],
                  min: 0,
                },
              ],
            },
            number: {
              kinds: ['integer'],
              minimum: -9007199254740991,
              maximum: 9007199254740991,
            },
          },
          closed: ['data', 'docs', 'name', 'number'],
        },
      },
    },
    closed: ['$comment', 'codes'],
  },
  ControlSender: { kinds: ['string'], enum: ['client', 'launcher'] },
  Conversation: {
    kinds: ['object'],
    required: ['conversationId', 'title', 'turns', 'runs'],
    members: {
      conversationId: { ref: 'ConversationId' },
      name: { kinds: ['string'], minLength: 1 },
      runs: { kinds: ['array'], items: { ref: 'ConversationRun' } },
      title: { kinds: ['string'] },
      turns: {
        kinds: ['array'],
        minItems: 1,
        items: { ref: 'ConversationTurn' },
      },
    },
    closed: ['conversationId', 'name', 'runs', 'title', 'turns'],
  },
  ConversationCallToolsCommand: {
    kinds: ['object'],
    required: ['conversationId', 'runId', 'calls'],
    members: {
      _userId: { ref: 'UserId' },
      calls: { kinds: ['array'], minItems: 1, items: { ref: 'ToolCall' } },
      conversationId: { ref: 'ConversationId' },
      instrument: {
        kinds: ['array'],
        minItems: 1,
        maxItems: 16,
        items: { ref: 'Instrument' },
      },
      runId: { ref: 'RunId' },
      said: { kinds: ['string'], minLength: 1 },
    },
    held: ['_userId', 'calls', 'conversationId', 'instrument', 'runId', 'said'],
  },
  ConversationEndRunCommand: {
    kinds: ['object'],
    required: ['conversationId', 'runId', 'outcome'],
    members: {
      _userId: { ref: 'UserId' },
      conversationId: { ref: 'ConversationId' },
      instrument: {
        kinds: ['array'],
        minItems: 1,
        maxItems: 16,
        items: { ref: 'Instrument' },
      },
      outcome: { ref: 'RunEnd' },
      reason: { kinds: ['string'], minLength: 1 },
      runId: { ref: 'RunId' },
    },
    held: [
      '_userId',
      'conversationId',
      'instrument',
      'outcome',
      'reason',
      'runId',
    ],
  },
  ConversationId: {
    kinds: ['string'],
    pattern: [
      {
        either: [
          [
            {
              of: [
                [45, 45],
                [48, 57],
                [95, 95],
                [97, 122],
              ],
              min: 1,
              max: 2,
            },
          ],
          [
            {
              either: [
                [
                  {
                    of: [
                      [45, 45],
                      [48, 57],
                      [95, 95],
                      [98, 98],
                      [100, 109],
                      [111, 111],
                      [113, 122],
                    ],
                    min: 1,
                    max: 1,
                  },
                  {
                    of: [
                      [45, 45],
                      [48, 57],
                      [95, 95],
                      [97, 122],
                    ],
                    min: 2,
                    max: 2,
                  },
                ],
                [
                  { of: [[97, 97]], min: 1, max: 1 },
                  {
                    either: [
                      [
                        {
                          of: [
                            [45, 45],
                            [48, 57],
                            [95, 95],
                            [97, 116],
                            [118, 122],
                          ],
                          min: 1,
                          max: 1,
                        },
                        {
                          of: [
                            [45, 45],
                            [48, 57],
                            [95, 95],
                            [97, 122],
                          ],
                          min: 1,
                          max: 1,
                        },
                      ],
                      [
                        { of: [[117, 117]], min: 1, max: 1 },
                        {
                          of: [
                            [45, 45],
                            [48, 57],
                            [95, 95],
                            [97, 119],
                            [121, 122],
                          ],
                          min: 1,
                          max: 1,
                        },
                      ],
                    ],
                    min: 1,
                    max: 1,
                  },
                ],
                [
                  { of: [[99, 99]], min: 1, max: 1 },
                  {
                    either: [
                      [
                        {
                          of: [
                            [45, 45],
                            [48, 57],
                            [95, 95],
                            [97, 110],
                            [112, 122],
                          ],
                          min: 1,
                          max: 1,
                        },
                        {
                          of: [
                            [45, 45],
                            [48, 57],
                            [95, 95],
                            [97, 122],
                          ],
                          min: 1,
                          max: 1,
                        },
                      ],
                      [
                        { of: [[111, 111]], min: 1, max: 1 },
                        {
                          of: [
                            [45, 45],
                            [48, 57],
                            [95, 95],
                            [97, 109],
                            [111, 122],
                          ],
                          min: 1,
                          max: 1,
                        },
                      ],
                    ],
                    min: 1,
                    max: 1,
                  },
                ],
                [
                  { of: [[110, 110]], min: 1, max: 1 },
                  {
                    either: [
                      [
                        {
                          of: [
                            [45, 45],
                            [48, 57],
                            [95, 95],
                            [97, 116],
                            [118, 122],
                          ],
                          min: 1,
                          max: 1,
                        },
                        {
                          of: [
                            [45, 45],
                            [48, 57],
                            [95, 95],
                            [97, 122],
                          ],
                          min: 1,
                          max: 1,
                        },
                      ],
                      [
                        { of: [[117, 117]], min: 1, max: 1 },
                        {
                          of: [
                            [45, 45],
                            [48, 57],
                            [95, 95],
                            [97, 107],
                            [109, 122],
                          ],
                          min: 1,
                          max: 1,
                        },
                      ],
                    ],
                    min: 1,
                    max: 1,
                  },
                ],
                [
                  { of: [[112, 112]], min: 1, max: 1 },
                  {
                    either: [
                      [
                        {
                          of: [
                            [45, 45],
                            [48, 57],
                            [95, 95],
                            [97, 113],
                            [115, 122],
                          ],
                          min: 1,
                          max: 1,
                        },
                        {
                          of: [
                            [45, 45],
                            [48, 57],
                            [95, 95],
                            [97, 122],
                          ],
                          min: 1,
                          max: 1,
                        },
                      ],
                      [
                        { of: [[114, 114]], min: 1, max: 1 },
                        {
                          of: [
                            [45, 45],
                            [48, 57],
                            [95, 95],
                            [97, 109],
                            [111, 122],
                          ],
                          min: 1,
                          max: 1,
                        },
                      ],
                    ],
                    min: 1,
                    max: 1,
                  },
                ],
              ],
              min: 1,
              max: 1,
            },
          ],
          [
            {
              either: [
                [
                  {
                    of: [
                      [45, 45],
                      [48, 57],
                      [95, 95],
                      [97, 98],
                      [100, 107],
                      [109, 122],
                    ],
                    min: 1,
                    max: 1,
                  },
                  {
                    of: [
                      [45, 45],
                      [48, 57],
                      [95, 95],
                      [97, 122],
                    ],
                    min: 3,
                    max: 3,
                  },
                ],
                [
                  { of: [[99, 99]], min: 1, max: 1 },
                  {
                    either: [
                      [
                        {
                          of: [
                            [45, 45],
                            [48, 57],
                            [95, 95],
                            [97, 110],
                            [112, 122],
                          ],
                          min: 1,
                          max: 1,
                        },
                        {
                          of: [
                            [45, 45],
                            [48, 57],
                            [95, 95],
                            [97, 122],
                          ],
                          min: 2,
                          max: 2,
                        },
                      ],
                      [
                        { of: [[111, 111]], min: 1, max: 1 },
                        {
                          either: [
                            [
                              {
                                of: [
                                  [45, 45],
                                  [48, 57],
                                  [95, 95],
                                  [97, 108],
                                  [110, 122],
                                ],
                                min: 1,
                                max: 1,
                              },
                              {
                                of: [
                                  [45, 45],
                                  [48, 57],
                                  [95, 95],
                                  [97, 122],
                                ],
                                min: 1,
                                max: 1,
                              },
                            ],
                            [
                              { of: [[109, 109]], min: 1, max: 1 },
                              {
                                of: [
                                  [45, 45],
                                  [48, 48],
                                  [95, 95],
                                  [97, 122],
                                ],
                                min: 1,
                                max: 1,
                              },
                            ],
                          ],
                          min: 1,
                          max: 1,
                        },
                      ],
                    ],
                    min: 1,
                    max: 1,
                  },
                ],
                [
                  { of: [[108, 108]], min: 1, max: 1 },
                  {
                    either: [
                      [
                        {
                          of: [
                            [45, 45],
                            [48, 57],
                            [95, 95],
                            [97, 111],
                            [113, 122],
                          ],
                          min: 1,
                          max: 1,
                        },
                        {
                          of: [
                            [45, 45],
                            [48, 57],
                            [95, 95],
                            [97, 122],
                          ],
                          min: 2,
                          max: 2,
                        },
                      ],
                      [
                        { of: [[112, 112]], min: 1, max: 1 },
                        {
                          either: [
                            [
                              {
                                of: [
                                  [45, 45],
                                  [48, 57],
                                  [95, 95],
                                  [97, 115],
                                  [117, 122],
                                ],
                                min: 1,
                                max: 1,
                              },
                              {
                                of: [
                                  [45, 45],
                                  [48, 57],
                                  [95, 95],
                                  [97, 122],
                                ],
                                min: 1,
                                max: 1,
                              },
                            ],
                            [
                              { of: [[116, 116]], min: 1, max: 1 },
                              {
                                of: [
                                  [45, 45],
                                  [95, 95],
                                  [97, 122],
                                ],
                                min: 1,
                                max: 1,
                              },
                            ],
                          ],
                          min: 1,
                          max: 1,
                        },
                      ],
                    ],
                    min: 1,
                    max: 1,
                  },
                ],
              ],
              min: 1,
              max: 1,
            },
          ],
          [
            {
              of: [
                [45, 45],
                [48, 57],
                [95, 95],
                [97, 122],
              ],
              min: 5,
              max: 128,
            },
          ],
        ],
        min: 1,
        max: 1,
      },
    ],
  },
  ConversationNamedPayload: {
    kinds: ['object'],
    required: ['conversationId', 'name'],
    members: {
      conversationId: { ref: 'ConversationId' },
      name: { kinds: ['string'], minLength: 1 },
    },
    held: ['conversationId', 'name'],
  },
  ConversationReference: {
    kinds: ['object'],
    required: ['kind', 'conversationId'],
    members: {
      conversationId: { ref: 'ConversationId' },
      kind: { kinds: ['string'], enum: ['conversation'] },
      title: { kinds: ['string'], minLength: 1 },
    },
    held: ['conversationId', 'kind', 'title'],
  },
  ConversationReturnToolCommand: {
    kinds: ['object'],
    required: ['conversationId', 'runId', 'callId', 'outcome', 'told'],
    members: {
      _userId: { ref: 'UserId' },
      callId: { ref: 'CallId' },
      conversationId: { ref: 'ConversationId' },
      instrument: {
        kinds: ['array'],
        minItems: 1,
        maxItems: 16,
        items: { ref: 'Instrument' },
      },
      outcome: { ref: 'ToolCallOutcome' },
      runId: { ref: 'RunId' },
      told: { kinds: ['string'] },
    },
    held: [
      '_userId',
      'callId',
      'conversationId',
      'instrument',
      'outcome',
      'runId',
      'told',
    ],
  },
  ConversationRun: {
    kinds: ['object'],
    required: [
      'runId',
      'answersTurnId',
      'given',
      'shownFromTurnId',
      'by',
      'started',
      'state',
    ],
    members: {
      answersTurnId: { ref: 'TurnId' },
      by: { ref: 'Agent' },
      callsShownFromTurnId: { ref: 'TurnId' },
      ended: { kinds: ['string'] },
      given: { kinds: ['array'], items: { ref: 'ResourceAtChecksum' } },
      instrument: {
        kinds: ['array'],
        minItems: 1,
        maxItems: 16,
        items: { ref: 'Instrument' },
      },
      reason: { kinds: ['string'], minLength: 1 },
      runId: { ref: 'RunId' },
      shownFromTurnId: { ref: 'TurnId' },
      started: { kinds: ['string'] },
      state: { ref: 'ConversationRunState' },
    },
    closed: [
      'answersTurnId',
      'by',
      'callsShownFromTurnId',
      'ended',
      'given',
      'instrument',
      'reason',
      'runId',
      'shownFromTurnId',
      'started',
      'state',
    ],
  },
  ConversationRunDetail: {
    kinds: ['object'],
    required: ['conversationId', 'run', 'steps'],
    members: {
      conversationId: { ref: 'ConversationId' },
      run: { ref: 'ConversationRun' },
      steps: { kinds: ['array'], items: { ref: 'ToolCallsMade' } },
    },
    closed: ['conversationId', 'run', 'steps'],
  },
  ConversationRunState: {
    kinds: ['string'],
    enum: ['open', 'answered', 'failed', 'stopped'],
  },
  ConversationStartRunCommand: {
    kinds: ['object'],
    required: [
      'conversationId',
      'runId',
      'answersTurnId',
      'givenResourceIds',
      'shownFromTurnId',
    ],
    members: {
      _userId: { ref: 'UserId' },
      answersTurnId: { ref: 'TurnId' },
      callsShownFromTurnId: { ref: 'TurnId' },
      conversationId: { ref: 'ConversationId' },
      givenResourceIds: { kinds: ['array'], items: { ref: 'ResourceId' } },
      instrument: {
        kinds: ['array'],
        minItems: 1,
        maxItems: 16,
        items: { ref: 'Instrument' },
      },
      runId: { ref: 'RunId' },
      shownFromTurnId: { ref: 'TurnId' },
    },
    held: [
      '_userId',
      'answersTurnId',
      'callsShownFromTurnId',
      'conversationId',
      'givenResourceIds',
      'instrument',
      'runId',
      'shownFromTurnId',
    ],
  },
  ConversationSummary: {
    kinds: ['object'],
    required: ['conversationId', 'title', 'began', 'lastAddedTo', 'writers'],
    members: {
      began: { kinds: ['string'] },
      conversationId: { ref: 'ConversationId' },
      lastAddedTo: { kinds: ['string'] },
      title: { kinds: ['string'] },
      writers: { kinds: ['array'], minItems: 1, items: { ref: 'Agent' } },
    },
    closed: ['began', 'conversationId', 'lastAddedTo', 'title', 'writers'],
  },
  ConversationTurn: {
    kinds: ['object'],
    required: ['turnId', 'message', 'by', 'added'],
    members: {
      added: { kinds: ['string'] },
      by: { ref: 'Agent' },
      instrument: {
        kinds: ['array'],
        minItems: 1,
        maxItems: 16,
        items: { ref: 'Instrument' },
      },
      message: { ref: 'ResourceAtChecksum' },
      priorTurnId: { ref: 'TurnId' },
      runId: { ref: 'RunId' },
      turnId: { ref: 'TurnId' },
    },
    closed: [
      'added',
      'by',
      'instrument',
      'message',
      'priorTurnId',
      'runId',
      'turnId',
    ],
  },
  CreateAnnotationRequest: {
    kinds: ['object'],
    required: ['target', 'motivation'],
    members: {
      body: { ref: 'AnnotationBodies' },
      motivation: { ref: 'Motivation' },
      target: { ref: 'AnnotationTarget' },
    },
    held: ['body', 'motivation', 'target'],
  },
  CreateFromTokenOptions: {
    kinds: ['object'],
    required: ['token', 'name', 'content', 'storageUri'],
    members: {
      archiveOriginal: { kinds: ['boolean'] },
      content: { kinds: ['string'] },
      instrument: {
        kinds: ['array'],
        minItems: 1,
        maxItems: 16,
        items: { ref: 'Instrument' },
      },
      name: { kinds: ['string'], minLength: 1, maxLength: 1024 },
      storageUri: { kinds: ['string'] },
      token: { kinds: ['string'] },
    },
    closed: [
      'archiveOriginal',
      'content',
      'instrument',
      'name',
      'storageUri',
      'token',
    ],
  },
  CreateResourceResponse: {
    kinds: ['object'],
    required: ['resourceId'],
    members: { resourceId: { ref: 'ResourceId' } },
    held: ['resourceId'],
  },
  CursorsPath: { kinds: ['string'], minLength: 1 },
  DelegationFailureCode: {
    kinds: ['string'],
    enum: [
      'job.failed',
      'job.cancelled',
      'bus.timeout',
      'bus.rejected',
      'bus.closed',
      'bus.not-found',
      'bus.unsubscribed',
      'bus.peer-unavailable',
      'bus.not-registered',
      'bus.none-pending',
      'unauthorized',
      'forbidden',
      'not-found',
      'conflict',
      'bad-request',
      'unprocessable',
      'rate-limited',
      'unavailable',
      'error',
    ],
  },
  Delivered: {
    kinds: ['object'],
    required: ['payload'],
    members: {
      correlationId: { kinds: ['string'], minLength: 1 },
      scope: { ref: 'ResourceId' },
      trace: { ref: 'TraceCarrier' },
      userId: { ref: 'UserId' },
    },
    closed: ['correlationId', 'payload', 'scope', 'trace', 'userId'],
  },
  DerivedFile: {
    kinds: ['object'],
    required: ['what', 'path', 'schema'],
    members: {
      path: { kinds: ['string'], minLength: 1 },
      shardedBy: { kinds: ['string'], enum: ['resourceId', 'uri'] },
      what: {
        kinds: ['string'],
        pattern: [
          { of: [[0, 1114111]], min: 0 },
          {
            of: [
              [0, 8],
              [14, 31],
              [33, 159],
              [161, 5759],
              [5761, 8191],
              [8203, 8231],
              [8234, 8238],
              [8240, 8286],
              [8288, 12287],
              [12289, 65278],
              [65280, 1114111],
            ],
            min: 1,
            max: 1,
          },
          { of: [[0, 1114111]], min: 0 },
        ],
      },
    },
    closed: ['path', 'schema', 'shardedBy', 'what'],
  },
  DerivedTextMediaType: { kinds: ['string'], enum: ['application/pdf'] },
  DeviceCode: {
    kinds: ['object'],
    required: ['userCode', 'verificationUri', 'expiresIn'],
    members: {
      expiresIn: { kinds: ['integer'], minimum: 0, maximum: 9007199254740991 },
      userCode: { kinds: ['string'] },
      verificationUri: { kinds: ['string'] },
      verificationUriComplete: { kinds: ['string'] },
    },
    closed: [
      'expiresIn',
      'userCode',
      'verificationUri',
      'verificationUriComplete',
    ],
  },
  DirEntry: {
    kinds: ['object'],
    required: ['type', 'name', 'path', 'mtime'],
    members: {
      mtime: { kinds: ['string'] },
      name: { kinds: ['string'] },
      path: { kinds: ['string'] },
      type: { kinds: ['string'], enum: ['dir'] },
    },
    closed: ['mtime', 'name', 'path', 'type'],
  },
  DirectoryEntry: {
    kinds: ['object'],
    oneOf: [{ ref: 'FileEntry' }, { ref: 'DirEntry' }],
    discriminator: { property: 'type', mapping: { file: 0, dir: 1 } },
  },
  DiscoveredKB: {
    kinds: ['object'],
    required: ['host', 'port', 'placement', 'did', 'managedBy'],
    members: {
      did: { ref: 'KbDid' },
      host: { kinds: ['string'] },
      managedBy: { kinds: ['string'] },
      placement: { ref: 'KbPlacement' },
      port: { kinds: ['integer'], minimum: 1, maximum: 65535 },
      repo: { kinds: ['string'] },
      siteName: { kinds: ['string'] },
    },
    held: ['did', 'host', 'managedBy', 'placement', 'port', 'repo', 'siteName'],
  },
  DispatcherConfig: {
    kinds: ['object'],
    required: [
      'kb',
      'gatewayUrl',
      'identity',
      'queue',
      'port',
      'timing',
      'logLevel',
      'logFormat',
    ],
    members: {
      gatewayUrl: { kinds: ['string'], minLength: 1 },
      identity: { ref: 'ServiceIdentity' },
      kb: { ref: 'KbIdentity' },
      logFormat: { ref: 'LogFormat' },
      logLevel: { ref: 'LogLevel' },
      port: { kinds: ['integer'], minimum: 1, maximum: 65535 },
      queue: {
        kinds: ['object'],
        required: ['servers'],
        members: {
          passwordEnv: { kinds: ['string'], minLength: 1 },
          servers: { kinds: ['string'], minLength: 1 },
          userEnv: { kinds: ['string'], minLength: 1 },
        },
        closed: ['passwordEnv', 'servers', 'userEnv'],
      },
      timing: {
        kinds: ['object'],
        required: [
          'askAgainMs',
          'ackWaitMs',
          'retentionMs',
          'retentionSweepMs',
          'progressWriteIntervalMs',
          'bootDeadlineMs',
        ],
        members: {
          ackWaitMs: {
            kinds: ['integer'],
            minimum: 1,
            maximum: 9007199254740991,
          },
          askAgainMs: {
            kinds: ['integer'],
            minimum: 1,
            maximum: 9007199254740991,
          },
          bootDeadlineMs: {
            kinds: ['integer'],
            minimum: 1,
            maximum: 9007199254740991,
          },
          progressWriteIntervalMs: {
            kinds: ['integer'],
            minimum: 1,
            maximum: 9007199254740991,
          },
          retentionMs: {
            kinds: ['integer'],
            minimum: 1,
            maximum: 9007199254740991,
          },
          retentionSweepMs: {
            kinds: ['integer'],
            minimum: 1,
            maximum: 9007199254740991,
          },
        },
        closed: [
          'ackWaitMs',
          'askAgainMs',
          'bootDeadlineMs',
          'progressWriteIntervalMs',
          'retentionMs',
          'retentionSweepMs',
        ],
      },
    },
    closed: [
      'gatewayUrl',
      'identity',
      'kb',
      'logFormat',
      'logLevel',
      'port',
      'queue',
      'timing',
    ],
  },
  DispatcherHealth: {
    kinds: ['object'],
    required: ['status', 'queue'],
    members: {
      queue: { kinds: ['string'], enum: ['jetstream'] },
      status: { kinds: ['string'], enum: ['ok'] },
    },
    closed: ['queue', 'status'],
  },
  EmbeddingConfig: {
    kinds: ['object'],
    oneOf: [{ ref: 'OllamaEmbeddingConfig' }, { ref: 'VoyageEmbeddingConfig' }],
    discriminator: { property: 'type', mapping: { ollama: 0, voyage: 1 } },
  },
  Engine: {
    kinds: ['object'],
    required: ['provider', 'model'],
    members: {
      model: { kinds: ['string'], minLength: 1, maxLength: 256 },
      provider: { ref: 'InferenceProvider' },
    },
    closed: ['model', 'provider'],
  },
  EngineEntry: {
    kinds: ['object'],
    required: ['engine'],
    members: { engine: { ref: 'Engine' } },
    closed: ['engine'],
  },
  EngineLimits: {
    kinds: ['object'],
    required: ['engine', 'limits'],
    members: { engine: { ref: 'Engine' }, limits: { ref: 'InferenceLimits' } },
    closed: ['engine', 'limits'],
  },
  EngineWithLimits: {
    kinds: ['object'],
    required: ['engine'],
    members: { engine: { ref: 'Engine' }, limits: { ref: 'InferenceLimits' } },
    closed: ['engine', 'limits'],
  },
  EnginesWithLimits: { kinds: ['array'], items: { ref: 'EngineWithLimits' } },
  EnrichedResourceEvent: {
    kinds: ['object'],
    allOf: [
      { ref: 'StoredEventResponse' },
      {
        kinds: ['object'],
        members: { annotation: { ref: 'Annotation' } },
        held: ['annotation'],
      },
    ],
  },
  EntityTagChangedPayload: {
    kinds: ['object'],
    required: ['entityType'],
    members: { entityType: { kinds: ['string'] } },
    held: ['entityType'],
  },
  EntityTypeAddedPayload: {
    kinds: ['object'],
    required: ['entityType'],
    members: { entityType: { kinds: ['string'] } },
    held: ['entityType'],
  },
  EntityTypesProjection: {
    kinds: ['object'],
    required: ['entityTypes'],
    members: {
      entityTypes: { kinds: ['array'], items: { kinds: ['string'] } },
    },
    closed: ['entityTypes'],
  },
  Envelope: {
    kinds: ['object'],
    members: {
      correlationId: { kinds: ['string'], minLength: 1 },
      scope: { ref: 'ResourceId' },
    },
    closed: ['correlationId', 'scope'],
  },
  EphemeralEventId: {
    kinds: ['string'],
    pattern: [
      { of: [[101, 101]], min: 1, max: 1 },
      { of: [[45, 45]], min: 1, max: 1 },
      {
        of: [
          [0, 57],
          [59, 1114111],
        ],
        min: 1,
      },
    ],
  },
  ErrorData: {
    kinds: ['object'],
    required: ['code', 'retryable'],
    members: {
      choices: { kinds: ['array'], items: { ref: 'Target' } },
      code: {
        kinds: ['string'],
        enum: [
          'control.invalid-params',
          'control.unsupported-api-version',
          'control.invalid-request',
          'control.invalid-service',
          'control.invalid-value',
          'control.unknown-setting',
          'control.unknown-worker',
          'control.worker-name-taken',
          'control.target-required',
          'control.target-ambiguous',
          'control.root-not-found',
          'control.root-not-registered',
          'control.stack-not-recorded',
          'control.stack-recorded',
          'control.start-in-progress',
          'control.runtime-unavailable',
          'control.runtime-not-running',
          'control.runtime-not-answering',
          'control.runtime-not-startable',
          'control.image-missing',
          'control.dependency-unavailable',
          'control.unreachable',
          'control.instance-in-use',
          'control.instance-not-found',
          'control.confirmation-required',
          'control.unreadable-state',
          'control.already-signed-in',
          'control.sign-in-failed',
          'control.cancelled',
          'control.failed',
        ],
      },
      fields: { kinds: ['array'], items: { ref: 'FieldFault' } },
      mayStillRun: { kinds: ['boolean'] },
      retryable: { kinds: ['boolean'] },
      supported: { kinds: ['array'], items: { kinds: ['string'] } },
    },
    closed: [
      'choices',
      'code',
      'fields',
      'mayStillRun',
      'retryable',
      'supported',
    ],
  },
  ErrorResponse: {
    kinds: ['object'],
    required: ['error'],
    members: {
      code: { kinds: ['string'] },
      error: { kinds: ['string'] },
      hint: { kinds: ['string'] },
    },
    held: ['code', 'details', 'error', 'hint'],
  },
  ErrorsCodes: {
    kinds: ['object'],
    required: [
      '$comment',
      'busRequest',
      'transport',
      'job',
      'session',
      'signIn',
      'kbIdentity',
      'spanRefusal',
      'control',
    ],
    members: {
      $comment: {
        kinds: ['string'],
        pattern: [
          { of: [[0, 1114111]], min: 0 },
          {
            of: [
              [0, 8],
              [14, 31],
              [33, 159],
              [161, 5759],
              [5761, 8191],
              [8203, 8231],
              [8234, 8238],
              [8240, 8286],
              [8288, 12287],
              [12289, 65278],
              [65280, 1114111],
            ],
            min: 1,
            max: 1,
          },
          { of: [[0, 1114111]], min: 0 },
        ],
      },
      busRequest: {
        kinds: ['object'],
        required: ['docs', 'unrecognizedFailure', 'codes'],
        members: {
          codes: {
            kinds: ['array'],
            minItems: 1,
            items: {
              kinds: ['object'],
              required: ['code', 'docs'],
              members: {
                code: {
                  kinds: ['string'],
                  pattern: [
                    { of: [[97, 122]], min: 1 },
                    {
                      either: [
                        [
                          { of: [[45, 46]], min: 1, max: 1 },
                          { of: [[97, 122]], min: 1 },
                        ],
                      ],
                      min: 0,
                    },
                  ],
                },
                docs: {
                  kinds: ['string'],
                  pattern: [
                    { of: [[0, 1114111]], min: 0 },
                    {
                      of: [
                        [0, 8],
                        [14, 31],
                        [33, 159],
                        [161, 5759],
                        [5761, 8191],
                        [8203, 8231],
                        [8234, 8238],
                        [8240, 8286],
                        [8288, 12287],
                        [12289, 65278],
                        [65280, 1114111],
                      ],
                      min: 1,
                      max: 1,
                    },
                    { of: [[0, 1114111]], min: 0 },
                  ],
                },
                wire: {
                  kinds: ['string'],
                  enum: [
                    'peer-unavailable',
                    'not-found',
                    'not-registered',
                    'none-pending',
                  ],
                },
              },
              closed: ['code', 'docs', 'wire'],
            },
          },
          docs: {
            kinds: ['string'],
            pattern: [
              { of: [[0, 1114111]], min: 0 },
              {
                of: [
                  [0, 8],
                  [14, 31],
                  [33, 159],
                  [161, 5759],
                  [5761, 8191],
                  [8203, 8231],
                  [8234, 8238],
                  [8240, 8286],
                  [8288, 12287],
                  [12289, 65278],
                  [65280, 1114111],
                ],
                min: 1,
                max: 1,
              },
              { of: [[0, 1114111]], min: 0 },
            ],
          },
          unrecognizedFailure: {
            kinds: ['string'],
            pattern: [
              { of: [[97, 122]], min: 1 },
              {
                either: [
                  [
                    { of: [[45, 46]], min: 1, max: 1 },
                    { of: [[97, 122]], min: 1 },
                  ],
                ],
                min: 0,
              },
            ],
          },
        },
        closed: ['codes', 'docs', 'unrecognizedFailure'],
      },
      control: {
        kinds: ['object'],
        required: ['docs', 'codes'],
        members: {
          codes: {
            kinds: ['array'],
            minItems: 1,
            items: {
              kinds: ['object'],
              required: ['code', 'docs', 'rpc', 'retryable'],
              members: {
                code: {
                  kinds: ['string'],
                  pattern: [
                    { of: [[97, 122]], min: 1 },
                    {
                      either: [
                        [
                          { of: [[45, 46]], min: 1, max: 1 },
                          { of: [[97, 122]], min: 1 },
                        ],
                      ],
                      min: 0,
                    },
                  ],
                },
                docs: {
                  kinds: ['string'],
                  pattern: [
                    { of: [[0, 1114111]], min: 0 },
                    {
                      of: [
                        [0, 8],
                        [14, 31],
                        [33, 159],
                        [161, 5759],
                        [5761, 8191],
                        [8203, 8231],
                        [8234, 8238],
                        [8240, 8286],
                        [8288, 12287],
                        [12289, 65278],
                        [65280, 1114111],
                      ],
                      min: 1,
                      max: 1,
                    },
                    { of: [[0, 1114111]], min: 0 },
                  ],
                },
                retryable: { kinds: ['boolean'] },
                rpc: {
                  kinds: ['integer'],
                  minimum: -9007199254740991,
                  maximum: 9007199254740991,
                },
              },
              closed: ['code', 'docs', 'retryable', 'rpc'],
            },
          },
          docs: {
            kinds: ['string'],
            pattern: [
              { of: [[0, 1114111]], min: 0 },
              {
                of: [
                  [0, 8],
                  [14, 31],
                  [33, 159],
                  [161, 5759],
                  [5761, 8191],
                  [8203, 8231],
                  [8234, 8238],
                  [8240, 8286],
                  [8288, 12287],
                  [12289, 65278],
                  [65280, 1114111],
                ],
                min: 1,
                max: 1,
              },
              { of: [[0, 1114111]], min: 0 },
            ],
          },
        },
        closed: ['codes', 'docs'],
      },
      job: {
        kinds: ['object'],
        required: ['docs', 'codes'],
        members: {
          codes: {
            kinds: ['array'],
            minItems: 1,
            items: {
              kinds: ['object'],
              required: ['code', 'docs'],
              members: {
                code: {
                  kinds: ['string'],
                  pattern: [
                    { of: [[97, 122]], min: 1 },
                    {
                      either: [
                        [
                          { of: [[45, 46]], min: 1, max: 1 },
                          { of: [[97, 122]], min: 1 },
                        ],
                      ],
                      min: 0,
                    },
                  ],
                },
                docs: {
                  kinds: ['string'],
                  pattern: [
                    { of: [[0, 1114111]], min: 0 },
                    {
                      of: [
                        [0, 8],
                        [14, 31],
                        [33, 159],
                        [161, 5759],
                        [5761, 8191],
                        [8203, 8231],
                        [8234, 8238],
                        [8240, 8286],
                        [8288, 12287],
                        [12289, 65278],
                        [65280, 1114111],
                      ],
                      min: 1,
                      max: 1,
                    },
                    { of: [[0, 1114111]], min: 0 },
                  ],
                },
              },
              closed: ['code', 'docs'],
            },
          },
          docs: {
            kinds: ['string'],
            pattern: [
              { of: [[0, 1114111]], min: 0 },
              {
                of: [
                  [0, 8],
                  [14, 31],
                  [33, 159],
                  [161, 5759],
                  [5761, 8191],
                  [8203, 8231],
                  [8234, 8238],
                  [8240, 8286],
                  [8288, 12287],
                  [12289, 65278],
                  [65280, 1114111],
                ],
                min: 1,
                max: 1,
              },
              { of: [[0, 1114111]], min: 0 },
            ],
          },
        },
        closed: ['codes', 'docs'],
      },
      kbIdentity: {
        kinds: ['object'],
        required: ['docs', 'codes'],
        members: {
          codes: {
            kinds: ['array'],
            minItems: 1,
            items: {
              kinds: ['object'],
              required: ['code', 'docs'],
              members: {
                code: {
                  kinds: ['string'],
                  pattern: [
                    { of: [[97, 122]], min: 1 },
                    {
                      either: [
                        [
                          { of: [[45, 46]], min: 1, max: 1 },
                          { of: [[97, 122]], min: 1 },
                        ],
                      ],
                      min: 0,
                    },
                  ],
                },
                docs: {
                  kinds: ['string'],
                  pattern: [
                    { of: [[0, 1114111]], min: 0 },
                    {
                      of: [
                        [0, 8],
                        [14, 31],
                        [33, 159],
                        [161, 5759],
                        [5761, 8191],
                        [8203, 8231],
                        [8234, 8238],
                        [8240, 8286],
                        [8288, 12287],
                        [12289, 65278],
                        [65280, 1114111],
                      ],
                      min: 1,
                      max: 1,
                    },
                    { of: [[0, 1114111]], min: 0 },
                  ],
                },
              },
              closed: ['code', 'docs'],
            },
          },
          docs: {
            kinds: ['string'],
            pattern: [
              { of: [[0, 1114111]], min: 0 },
              {
                of: [
                  [0, 8],
                  [14, 31],
                  [33, 159],
                  [161, 5759],
                  [5761, 8191],
                  [8203, 8231],
                  [8234, 8238],
                  [8240, 8286],
                  [8288, 12287],
                  [12289, 65278],
                  [65280, 1114111],
                ],
                min: 1,
                max: 1,
              },
              { of: [[0, 1114111]], min: 0 },
            ],
          },
        },
        closed: ['codes', 'docs'],
      },
      session: {
        kinds: ['object'],
        required: ['docs', 'codes'],
        members: {
          codes: {
            kinds: ['array'],
            minItems: 1,
            items: {
              kinds: ['object'],
              required: ['code', 'docs'],
              members: {
                code: {
                  kinds: ['string'],
                  pattern: [
                    { of: [[97, 122]], min: 1 },
                    {
                      either: [
                        [
                          { of: [[45, 46]], min: 1, max: 1 },
                          { of: [[97, 122]], min: 1 },
                        ],
                      ],
                      min: 0,
                    },
                  ],
                },
                docs: {
                  kinds: ['string'],
                  pattern: [
                    { of: [[0, 1114111]], min: 0 },
                    {
                      of: [
                        [0, 8],
                        [14, 31],
                        [33, 159],
                        [161, 5759],
                        [5761, 8191],
                        [8203, 8231],
                        [8234, 8238],
                        [8240, 8286],
                        [8288, 12287],
                        [12289, 65278],
                        [65280, 1114111],
                      ],
                      min: 1,
                      max: 1,
                    },
                    { of: [[0, 1114111]], min: 0 },
                  ],
                },
              },
              closed: ['code', 'docs'],
            },
          },
          docs: {
            kinds: ['string'],
            pattern: [
              { of: [[0, 1114111]], min: 0 },
              {
                of: [
                  [0, 8],
                  [14, 31],
                  [33, 159],
                  [161, 5759],
                  [5761, 8191],
                  [8203, 8231],
                  [8234, 8238],
                  [8240, 8286],
                  [8288, 12287],
                  [12289, 65278],
                  [65280, 1114111],
                ],
                min: 1,
                max: 1,
              },
              { of: [[0, 1114111]], min: 0 },
            ],
          },
        },
        closed: ['codes', 'docs'],
      },
      signIn: {
        kinds: ['object'],
        required: ['docs', 'codes'],
        members: {
          codes: {
            kinds: ['array'],
            minItems: 1,
            items: {
              kinds: ['object'],
              required: ['code', 'docs'],
              members: {
                code: {
                  kinds: ['string'],
                  pattern: [
                    { of: [[97, 122]], min: 1 },
                    {
                      either: [
                        [
                          { of: [[45, 46]], min: 1, max: 1 },
                          { of: [[97, 122]], min: 1 },
                        ],
                      ],
                      min: 0,
                    },
                  ],
                },
                docs: {
                  kinds: ['string'],
                  pattern: [
                    { of: [[0, 1114111]], min: 0 },
                    {
                      of: [
                        [0, 8],
                        [14, 31],
                        [33, 159],
                        [161, 5759],
                        [5761, 8191],
                        [8203, 8231],
                        [8234, 8238],
                        [8240, 8286],
                        [8288, 12287],
                        [12289, 65278],
                        [65280, 1114111],
                      ],
                      min: 1,
                      max: 1,
                    },
                    { of: [[0, 1114111]], min: 0 },
                  ],
                },
              },
              closed: ['code', 'docs'],
            },
          },
          docs: {
            kinds: ['string'],
            pattern: [
              { of: [[0, 1114111]], min: 0 },
              {
                of: [
                  [0, 8],
                  [14, 31],
                  [33, 159],
                  [161, 5759],
                  [5761, 8191],
                  [8203, 8231],
                  [8234, 8238],
                  [8240, 8286],
                  [8288, 12287],
                  [12289, 65278],
                  [65280, 1114111],
                ],
                min: 1,
                max: 1,
              },
              { of: [[0, 1114111]], min: 0 },
            ],
          },
        },
        closed: ['codes', 'docs'],
      },
      spanRefusal: {
        kinds: ['object'],
        required: ['docs', 'codes'],
        members: {
          codes: {
            kinds: ['array'],
            minItems: 1,
            items: {
              kinds: ['object'],
              required: ['code', 'docs'],
              members: {
                code: {
                  kinds: ['string'],
                  pattern: [
                    { of: [[97, 122]], min: 1 },
                    {
                      either: [
                        [
                          { of: [[45, 46]], min: 1, max: 1 },
                          { of: [[97, 122]], min: 1 },
                        ],
                      ],
                      min: 0,
                    },
                  ],
                },
                docs: {
                  kinds: ['string'],
                  pattern: [
                    { of: [[0, 1114111]], min: 0 },
                    {
                      of: [
                        [0, 8],
                        [14, 31],
                        [33, 159],
                        [161, 5759],
                        [5761, 8191],
                        [8203, 8231],
                        [8234, 8238],
                        [8240, 8286],
                        [8288, 12287],
                        [12289, 65278],
                        [65280, 1114111],
                      ],
                      min: 1,
                      max: 1,
                    },
                    { of: [[0, 1114111]], min: 0 },
                  ],
                },
              },
              closed: ['code', 'docs'],
            },
          },
          docs: {
            kinds: ['string'],
            pattern: [
              { of: [[0, 1114111]], min: 0 },
              {
                of: [
                  [0, 8],
                  [14, 31],
                  [33, 159],
                  [161, 5759],
                  [5761, 8191],
                  [8203, 8231],
                  [8234, 8238],
                  [8240, 8286],
                  [8288, 12287],
                  [12289, 65278],
                  [65280, 1114111],
                ],
                min: 1,
                max: 1,
              },
              { of: [[0, 1114111]], min: 0 },
            ],
          },
        },
        closed: ['codes', 'docs'],
      },
      transport: {
        kinds: ['object'],
        required: ['docs', 'unclassified', 'codes'],
        members: {
          codes: {
            kinds: ['array'],
            minItems: 1,
            items: {
              kinds: ['object'],
              oneOf: [
                {
                  kinds: ['object'],
                  required: ['code', 'docs', 'status'],
                  members: {
                    code: {
                      kinds: ['string'],
                      pattern: [
                        { of: [[97, 122]], min: 1 },
                        {
                          either: [
                            [
                              { of: [[45, 46]], min: 1, max: 1 },
                              { of: [[97, 122]], min: 1 },
                            ],
                          ],
                          min: 0,
                        },
                      ],
                    },
                    docs: {
                      kinds: ['string'],
                      pattern: [
                        { of: [[0, 1114111]], min: 0 },
                        {
                          of: [
                            [0, 8],
                            [14, 31],
                            [33, 159],
                            [161, 5759],
                            [5761, 8191],
                            [8203, 8231],
                            [8234, 8238],
                            [8240, 8286],
                            [8288, 12287],
                            [12289, 65278],
                            [65280, 1114111],
                          ],
                          min: 1,
                          max: 1,
                        },
                        { of: [[0, 1114111]], min: 0 },
                      ],
                    },
                    limitRefusals: {
                      kinds: ['array'],
                      minItems: 1,
                      items: {
                        kinds: ['object'],
                        required: ['status', 'code'],
                        members: {
                          code: {
                            kinds: ['string'],
                            enum: [
                              'streams',
                              'emit-rate',
                              'unanswered-requests',
                              'capacity',
                              'refusal-rate',
                            ],
                          },
                          status: { ref: 'HttpStatus' },
                        },
                        closed: ['code', 'status'],
                      },
                    },
                    status: { ref: 'HttpStatus' },
                  },
                  closed: ['code', 'docs', 'limitRefusals', 'status'],
                },
                {
                  kinds: ['object'],
                  required: ['code', 'docs', 'statusFrom'],
                  members: {
                    code: {
                      kinds: ['string'],
                      pattern: [
                        { of: [[97, 122]], min: 1 },
                        {
                          either: [
                            [
                              { of: [[45, 46]], min: 1, max: 1 },
                              { of: [[97, 122]], min: 1 },
                            ],
                          ],
                          min: 0,
                        },
                      ],
                    },
                    docs: {
                      kinds: ['string'],
                      pattern: [
                        { of: [[0, 1114111]], min: 0 },
                        {
                          of: [
                            [0, 8],
                            [14, 31],
                            [33, 159],
                            [161, 5759],
                            [5761, 8191],
                            [8203, 8231],
                            [8234, 8238],
                            [8240, 8286],
                            [8288, 12287],
                            [12289, 65278],
                            [65280, 1114111],
                          ],
                          min: 1,
                          max: 1,
                        },
                        { of: [[0, 1114111]], min: 0 },
                      ],
                    },
                    statusFrom: { ref: 'HttpStatus' },
                  },
                  closed: ['code', 'docs', 'statusFrom'],
                },
                {
                  kinds: ['object'],
                  required: ['code', 'docs'],
                  members: {
                    code: {
                      kinds: ['string'],
                      pattern: [
                        { of: [[97, 122]], min: 1 },
                        {
                          either: [
                            [
                              { of: [[45, 46]], min: 1, max: 1 },
                              { of: [[97, 122]], min: 1 },
                            ],
                          ],
                          min: 0,
                        },
                      ],
                    },
                    docs: {
                      kinds: ['string'],
                      pattern: [
                        { of: [[0, 1114111]], min: 0 },
                        {
                          of: [
                            [0, 8],
                            [14, 31],
                            [33, 159],
                            [161, 5759],
                            [5761, 8191],
                            [8203, 8231],
                            [8234, 8238],
                            [8240, 8286],
                            [8288, 12287],
                            [12289, 65278],
                            [65280, 1114111],
                          ],
                          min: 1,
                          max: 1,
                        },
                        { of: [[0, 1114111]], min: 0 },
                      ],
                    },
                  },
                  closed: ['code', 'docs'],
                },
              ],
            },
          },
          docs: {
            kinds: ['string'],
            pattern: [
              { of: [[0, 1114111]], min: 0 },
              {
                of: [
                  [0, 8],
                  [14, 31],
                  [33, 159],
                  [161, 5759],
                  [5761, 8191],
                  [8203, 8231],
                  [8234, 8238],
                  [8240, 8286],
                  [8288, 12287],
                  [12289, 65278],
                  [65280, 1114111],
                ],
                min: 1,
                max: 1,
              },
              { of: [[0, 1114111]], min: 0 },
            ],
          },
          unclassified: {
            kinds: ['string'],
            pattern: [
              { of: [[97, 122]], min: 1 },
              {
                either: [
                  [
                    { of: [[45, 46]], min: 1, max: 1 },
                    { of: [[97, 122]], min: 1 },
                  ],
                ],
                min: 0,
              },
            ],
          },
        },
        closed: ['codes', 'docs', 'unclassified'],
      },
    },
    closed: [
      '$comment',
      'busRequest',
      'control',
      'job',
      'kbIdentity',
      'session',
      'signIn',
      'spanRefusal',
      'transport',
    ],
  },
  EventMetadata: {
    kinds: ['object'],
    required: ['sequenceNumber'],
    members: {
      sequenceNumber: {
        kinds: ['integer'],
        minimum: 1,
        maximum: 9007199254740991,
      },
    },
    held: ['sequenceNumber'],
  },
  Expected: {
    kinds: ['object'],
    required: ['did'],
    members: { did: { ref: 'KbDid' }, name: { kinds: ['string'] } },
    closed: ['did', 'name'],
  },
  ExtractedText: {
    kinds: ['object'],
    allOf: [
      { ref: 'AnchoredText' },
      {
        kinds: ['object'],
        required: ['kind', 'method'],
        members: {
          kind: { kinds: ['string'], enum: ['extracted'] },
          method: { ref: 'ExtractionMethod' },
          ocrConfidence: { ref: 'OcrConfidence' },
          pdfClass: { ref: 'PdfClass' },
          unreadPages: {
            kinds: ['array'],
            items: {
              kinds: ['integer'],
              minimum: 1,
              maximum: 9007199254740991,
            },
          },
        },
        held: ['kind', 'method', 'ocrConfidence', 'pdfClass', 'unreadPages'],
      },
    ],
  },
  ExtractionDeclined: {
    kinds: ['object'],
    required: ['kind', 'declined'],
    members: {
      declined: { ref: 'ExtractionDeclinedReason' },
      kind: { kinds: ['string'], enum: ['declined'] },
    },
    held: ['declined', 'kind'],
  },
  ExtractionDeclinedReason: {
    kinds: ['string'],
    enum: [
      'no-text-layer',
      'encrypted',
      'corrupt',
      'too-large',
      'language-not-taken',
    ],
  },
  ExtractionMethod: {
    kinds: ['string'],
    enum: ['pdf-text-layer', 'table', 'form', 'ocr', 'transcribed'],
  },
  ExtractionOutcome: {
    kinds: ['object'],
    oneOf: [{ ref: 'ExtractedText' }, { ref: 'ExtractionDeclined' }],
    discriminator: { property: 'kind', mapping: { extracted: 0, declined: 1 } },
  },
  FailedJobAppend: {
    kinds: ['object'],
    required: ['type', 'payload'],
    members: {
      payload: { ref: 'JobFailedPayload' },
      type: { kinds: ['string'], enum: ['job:failed'] },
    },
    closed: ['payload', 'type'],
  },
  FailedJobSettleCommand: {
    kinds: ['object'],
    required: ['jobId', 'attempt', 'outcome', 'error'],
    members: {
      _userId: { ref: 'UserId' },
      attempt: { ref: 'JobAttempt' },
      completedUnits: { kinds: ['array'], items: { kinds: ['string'] } },
      error: { ref: 'JobError' },
      failureClass: { ref: 'FailureClass' },
      instrument: {
        kinds: ['array'],
        minItems: 1,
        maxItems: 16,
        items: { ref: 'Instrument' },
      },
      jobId: { ref: 'JobId' },
      outcome: { kinds: ['string'], enum: ['failed'] },
      unitCursors: { kinds: ['object'], values: { ref: 'UnitCursor' } },
    },
    closed: [
      '_userId',
      'attempt',
      'completedUnits',
      'error',
      'failureClass',
      'instrument',
      'jobId',
      'outcome',
      'unitCursors',
    ],
  },
  FailureClass: {
    kinds: ['string'],
    enum: ['transient', 'deterministic', 'withheld'],
  },
  Fault: {
    kinds: ['object'],
    required: ['member', 'reason'],
    members: {
      member: {
        kinds: ['string'],
        pattern: [
          {
            either: [
              [
                {
                  of: [
                    [65, 90],
                    [97, 122],
                  ],
                  min: 1,
                },
                {
                  either: [
                    [
                      { of: [[46, 46]], min: 1, max: 1 },
                      {
                        of: [
                          [65, 90],
                          [97, 122],
                        ],
                        min: 1,
                      },
                    ],
                  ],
                  min: 0,
                },
              ],
            ],
            min: 0,
            max: 1,
          },
        ],
      },
      reason: { ref: 'FrameRefusalReason' },
    },
    closed: ['member', 'reason'],
  },
  FieldFault: {
    kinds: ['object'],
    required: ['field', 'message'],
    members: { field: { kinds: ['string'] }, message: { kinds: ['string'] } },
    closed: ['field', 'message'],
  },
  FileEntry: {
    kinds: ['object'],
    required: ['type', 'name', 'path', 'size', 'mtime', 'tracked'],
    members: {
      annotationCount: {
        kinds: ['integer'],
        minimum: 0,
        maximum: 9007199254740991,
      },
      creator: { kinds: ['string'] },
      entityTypes: { kinds: ['array'], items: { kinds: ['string'] } },
      mtime: { kinds: ['string'] },
      name: { kinds: ['string'] },
      path: { kinds: ['string'] },
      resourceId: { ref: 'ResourceId' },
      size: { kinds: ['integer'], minimum: 0, maximum: 9007199254740991 },
      tracked: { kinds: ['boolean'] },
      type: { kinds: ['string'], enum: ['file'] },
    },
    closed: [
      'annotationCount',
      'creator',
      'entityTypes',
      'mtime',
      'name',
      'path',
      'resourceId',
      'size',
      'tracked',
      'type',
    ],
  },
  FollowerFollowing: {
    kinds: ['object'],
    required: ['sweep', 'stopped', 'refused', 'streamDrops'],
    members: {
      refused: { kinds: ['integer'], minimum: 0, maximum: 9007199254740991 },
      stopped: { kinds: ['integer'], minimum: 0, maximum: 9007199254740991 },
      streamDrops: {
        kinds: ['integer'],
        minimum: 0,
        maximum: 9007199254740991,
      },
      sweep: { kinds: ['string'], enum: ['pending', 'running', 'done', 'due'] },
    },
    closed: ['refused', 'stopped', 'streamDrops', 'sweep'],
  },
  FragmentSelector: {
    kinds: ['object'],
    required: ['type', 'value'],
    members: {
      conformsTo: { kinds: ['string'] },
      type: { kinds: ['string'], enum: ['FragmentSelector'] },
      value: { kinds: ['string'] },
    },
    held: ['conformsTo', 'type', 'value'],
  },
  FrameAddEntityTypeCommand: {
    kinds: ['object'],
    required: ['tag'],
    members: {
      _userId: { ref: 'UserId' },
      instrument: {
        kinds: ['array'],
        minItems: 1,
        maxItems: 16,
        items: { ref: 'Instrument' },
      },
      tag: { kinds: ['string'] },
    },
    held: ['_userId', 'instrument', 'tag'],
  },
  FrameAddOk: {
    kinds: ['object'],
    required: ['response'],
    members: { response: { ref: 'FrameAddOkResponse' } },
    held: ['response'],
  },
  FrameAddOkResponse: {
    kinds: ['object'],
    required: ['changed'],
    members: { changed: { kinds: ['boolean'] } },
    held: ['changed'],
  },
  FrameAddTagSchemaCommand: {
    kinds: ['object'],
    required: ['schema'],
    members: {
      _userId: { ref: 'UserId' },
      instrument: {
        kinds: ['array'],
        minItems: 1,
        maxItems: 16,
        items: { ref: 'Instrument' },
      },
      schema: { ref: 'TagSchema' },
    },
    held: ['_userId', 'instrument', 'schema'],
  },
  FrameRefusal: {
    kinds: ['object'],
    required: ['channel', 'member', 'reason'],
    members: {
      channel: { kinds: ['string'], minLength: 1 },
      correlationId: { kinds: ['string'], minLength: 1 },
      member: {
        kinds: ['string'],
        pattern: [
          {
            either: [
              [
                {
                  of: [
                    [65, 90],
                    [97, 122],
                  ],
                  min: 1,
                },
                {
                  either: [
                    [
                      { of: [[46, 46]], min: 1, max: 1 },
                      {
                        of: [
                          [65, 90],
                          [97, 122],
                        ],
                        min: 1,
                      },
                    ],
                  ],
                  min: 0,
                },
              ],
            ],
            min: 0,
            max: 1,
          },
        ],
      },
      reason: { ref: 'FrameRefusalReason' },
      scope: { ref: 'ResourceId' },
    },
    closed: [
      'channel',
      'correlationId',
      'member',
      'payload',
      'reason',
      'scope',
    ],
  },
  FrameRefusalReason: { kinds: ['string'], enum: ['lacks', 'malformed'] },
  GatewayConfig: {
    kinds: ['object'],
    required: [
      'kb',
      'port',
      'publicUrl',
      'identity',
      'archivist',
      'signal',
      'logLevel',
      'logFormat',
      'capacity',
    ],
    members: {
      archivist: { ref: 'ServiceAddress' },
      capacity: {
        kinds: ['object'],
        required: ['queuedBytes', 'connections'],
        members: {
          connections: {
            kinds: ['integer'],
            minimum: 1,
            maximum: 9007199254740991,
          },
          queuedBytes: {
            kinds: ['integer'],
            minimum: 1,
            maximum: 9007199254740991,
          },
        },
        closed: ['connections', 'queuedBytes'],
      },
      identity: {
        kinds: ['object'],
        required: ['issuer', 'subjectClaim'],
        members: {
          issuer: { kinds: ['string'], minLength: 1 },
          subjectClaim: { kinds: ['string'], minLength: 1 },
        },
        closed: ['issuer', 'subjectClaim'],
      },
      kb: { ref: 'KbIdentity' },
      logFormat: { ref: 'LogFormat' },
      logLevel: { ref: 'LogLevel' },
      port: { kinds: ['integer'], minimum: 1, maximum: 65535 },
      publicUrl: { kinds: ['string'], minLength: 1 },
      signal: {
        kinds: ['object'],
        required: ['type'],
        members: {
          passwordEnv: { kinds: ['string'], minLength: 1 },
          servers: { kinds: ['string'], minLength: 1 },
          type: { kinds: ['string'], enum: ['in-process', 'nats'] },
          userEnv: { kinds: ['string'], minLength: 1 },
        },
        closed: ['passwordEnv', 'servers', 'type', 'userEnv'],
      },
    },
    closed: [
      'archivist',
      'capacity',
      'identity',
      'kb',
      'logFormat',
      'logLevel',
      'port',
      'publicUrl',
      'signal',
    ],
  },
  GatherAnnotationComplete: {
    kinds: ['object'],
    required: ['annotationId', 'response'],
    members: {
      annotationId: { ref: 'AnnotationId' },
      response: { ref: 'GatheredContext' },
    },
    held: ['annotationId', 'response'],
  },
  GatherAnnotationOptions: {
    kinds: ['object'],
    members: {
      contextWindow: { kinds: ['integer'], minimum: 100, maximum: 5000 },
      includeSourceContext: { kinds: ['boolean'] },
      includeTargetContext: { kinds: ['boolean'] },
    },
    held: ['contextWindow', 'includeSourceContext', 'includeTargetContext'],
  },
  GatherAnnotationRequest: {
    kinds: ['object'],
    required: ['annotationId', 'resourceId'],
    members: {
      annotationId: { ref: 'AnnotationId' },
      options: { ref: 'GatherAnnotationOptions' },
      resourceId: { ref: 'ResourceId' },
    },
    held: ['annotationId', 'options', 'resourceId'],
  },
  GatherFailed: {
    kinds: ['object'],
    allOf: [
      { ref: 'CommandError' },
      {
        kinds: ['object'],
        required: ['annotationId'],
        members: { annotationId: { ref: 'AnnotationId' } },
        held: ['annotationId'],
      },
    ],
  },
  GatherReferencedByRequest: {
    kinds: ['object'],
    required: ['resourceId'],
    members: {
      limit: { kinds: ['integer'], minimum: 1, maximum: 100 },
      motivation: { ref: 'Motivation' },
      offset: { kinds: ['integer'], minimum: 0, maximum: 9007199254740991 },
      resourceId: { ref: 'ResourceId' },
    },
    held: ['limit', 'motivation', 'offset', 'resourceId'],
  },
  GatherReferencedByResult: {
    kinds: ['object'],
    required: ['response'],
    members: { response: { ref: 'GetReferencedByResponse' } },
    held: ['response'],
  },
  GatherResourceComplete: {
    kinds: ['object'],
    required: ['resourceId', 'response'],
    members: {
      resourceId: { ref: 'ResourceId' },
      response: { ref: 'GatheredContext' },
    },
    held: ['resourceId', 'response'],
  },
  GatherResourceFailed: {
    kinds: ['object'],
    allOf: [
      { ref: 'CommandError' },
      {
        kinds: ['object'],
        required: ['resourceId'],
        members: { resourceId: { ref: 'ResourceId' } },
        held: ['resourceId'],
      },
    ],
  },
  GatherResourceOptions: {
    kinds: ['object'],
    members: {
      depth: { kinds: ['integer'], minimum: 1, maximum: 3 },
      excludeEntityTypes: { kinds: ['array'], items: { kinds: ['string'] } },
      includeContent: { kinds: ['boolean'] },
      includeSummary: { kinds: ['boolean'] },
      maxResources: { kinds: ['integer'], minimum: 1, maximum: 200 },
    },
    closed: [
      'depth',
      'excludeEntityTypes',
      'includeContent',
      'includeSummary',
      'maxResources',
    ],
  },
  GatherResourceRequest: {
    kinds: ['object'],
    required: ['resourceId', 'options'],
    members: {
      options: { ref: 'GatherResourceRequestOptions' },
      resourceId: { ref: 'ResourceId' },
    },
    held: ['options', 'resourceId'],
  },
  GatherResourceRequestOptions: {
    kinds: ['object'],
    required: ['depth', 'maxResources', 'includeContent', 'includeSummary'],
    members: {
      depth: { kinds: ['integer'], minimum: 1, maximum: 3 },
      excludeEntityTypes: { kinds: ['array'], items: { kinds: ['string'] } },
      includeContent: { kinds: ['boolean'] },
      includeSummary: { kinds: ['boolean'] },
      maxResources: { kinds: ['integer'], minimum: 1, maximum: 200 },
    },
    held: [
      'depth',
      'excludeEntityTypes',
      'includeContent',
      'includeSummary',
      'maxResources',
    ],
  },
  GatherSummaryRequest: {
    kinds: ['object'],
    required: ['annotationId', 'resourceId'],
    members: {
      annotationId: { ref: 'AnnotationId' },
      resourceId: { ref: 'ResourceId' },
    },
    held: ['annotationId', 'resourceId'],
  },
  GatheredContext: {
    kinds: ['object'],
    required: ['focus', 'graph', 'metadata'],
    members: {
      focus: {
        kinds: ['object'],
        oneOf: [
          {
            kinds: ['object'],
            required: ['kind', 'annotation', 'sourceResource'],
            members: {
              annotation: { ref: 'Annotation' },
              kind: { kinds: ['string'], enum: ['annotation'] },
              selected: {
                kinds: ['object'],
                required: ['text'],
                members: {
                  after: { kinds: ['string'] },
                  before: { kinds: ['string'] },
                  text: { kinds: ['string'] },
                },
                held: ['after', 'before', 'text'],
              },
              sourceResource: { ref: 'ResourceDescriptor' },
              targetContext: {
                kinds: ['object'],
                required: ['content'],
                members: {
                  content: { kinds: ['string'] },
                  summary: { kinds: ['string'] },
                },
                held: ['content', 'summary'],
              },
              targetResource: { ref: 'ResourceDescriptor' },
              userHint: { kinds: ['string'] },
            },
            held: [
              'annotation',
              'kind',
              'selected',
              'sourceResource',
              'targetContext',
              'targetResource',
              'userHint',
            ],
          },
          {
            kinds: ['object'],
            required: ['kind', 'resource'],
            members: {
              content: {
                kinds: ['object'],
                members: {
                  main: { kinds: ['string'] },
                  related: {
                    kinds: ['object'],
                    values: { kinds: ['string'] },
                    maxMembers: 199,
                  },
                },
                held: ['main', 'related'],
              },
              kind: { kinds: ['string'], enum: ['resource'] },
              resource: { ref: 'ResourceDescriptor' },
              suggestedReferences: {
                kinds: ['array'],
                maxItems: 3,
                items: { kinds: ['string'] },
              },
              summary: { kinds: ['string'] },
            },
            held: [
              'content',
              'kind',
              'resource',
              'suggestedReferences',
              'summary',
            ],
          },
        ],
      },
      graph: { ref: 'KnowledgeGraph' },
      inferredRelationshipSummary: { kinds: ['string'] },
      metadata: {
        kinds: ['object'],
        members: {
          entityTypeFrequencies: {
            kinds: ['object'],
            values: {
              kinds: ['integer'],
              minimum: 0,
              maximum: 9007199254740991,
            },
            maxMembers: 100,
          },
          entityTypes: {
            kinds: ['array'],
            maxItems: 100,
            items: { kinds: ['string'] },
          },
          language: { kinds: ['string'] },
          resourceType: { kinds: ['string'] },
        },
        held: [
          'entityTypeFrequencies',
          'entityTypes',
          'language',
          'resourceType',
        ],
      },
      semanticContext: {
        kinds: ['object'],
        required: ['similar'],
        members: {
          excludedEntityTypes: {
            kinds: ['array'],
            items: { kinds: ['string'] },
          },
          similar: {
            kinds: ['array'],
            maxItems: 200,
            items: { ref: 'SemanticMatch' },
          },
        },
        held: ['excludedEntityTypes', 'similar'],
      },
    },
    held: [
      'focus',
      'graph',
      'inferredRelationshipSummary',
      'metadata',
      'semanticContext',
    ],
  },
  GenerationJobParams: {
    kinds: ['object'],
    allOf: [
      { ref: 'GenerationJobRequest' },
      {
        kinds: ['object'],
        required: ['context'],
        members: { context: { ref: 'GatheredContext' } },
        held: ['context'],
      },
    ],
  },
  GenerationJobRequest: {
    kinds: ['object'],
    required: ['yields', 'title', 'storageUri'],
    members: {
      cite: { kinds: ['boolean'] },
      entityTypes: { kinds: ['array'], items: { kinds: ['string'] } },
      language: { kinds: ['string'] },
      maxTokens: { kinds: ['integer'], minimum: 1, maximum: 9007199254740991 },
      outputMediaType: { ref: 'SupportedMediaType' },
      prompt: { kinds: ['string'] },
      sourceLanguage: { kinds: ['string'] },
      storageUri: { kinds: ['string'], minLength: 1 },
      structure: { kinds: ['string'] },
      task: { kinds: ['string'] },
      temperature: { kinds: ['number'] },
      title: { kinds: ['string'], minLength: 1, maxLength: 1024 },
      yields: { kinds: ['string'], enum: ['resource'] },
    },
    held: [
      'cite',
      'entityTypes',
      'language',
      'maxTokens',
      'outputMediaType',
      'prompt',
      'sourceLanguage',
      'storageUri',
      'structure',
      'task',
      'temperature',
      'title',
      'yields',
    ],
  },
  GetAnnotationHistoryResponse: {
    kinds: ['object'],
    required: ['events', 'total', 'annotationId', 'resourceId'],
    members: {
      annotationId: { ref: 'AnnotationId' },
      events: { kinds: ['array'], items: { ref: 'AttributedEvent' } },
      resourceId: { ref: 'ResourceId' },
      total: { kinds: ['integer'], minimum: 0, maximum: 9007199254740991 },
    },
    held: ['annotationId', 'events', 'resourceId', 'total'],
  },
  GetAnnotationResponse: {
    kinds: ['object'],
    required: ['annotation', 'resource', 'resolvedResource'],
    members: {
      annotation: { ref: 'Annotation' },
      resolvedResource: {
        kinds: ['object', 'null'],
        oneOf: [{ kinds: ['null'] }, { ref: 'ResourceDescriptor' }],
      },
      resource: {
        kinds: ['object', 'null'],
        oneOf: [{ kinds: ['null'] }, { ref: 'ResourceDescriptor' }],
      },
    },
    held: ['annotation', 'resolvedResource', 'resource'],
  },
  GetAnnotationsResponse: {
    kinds: ['object'],
    required: ['annotations', 'total'],
    members: {
      annotations: { kinds: ['array'], items: { ref: 'Annotation' } },
      motivation: { ref: 'Motivation' },
      total: { kinds: ['integer'], minimum: 0, maximum: 9007199254740991 },
    },
    held: ['annotations', 'motivation', 'total'],
  },
  GetEntityTypesResponse: {
    kinds: ['object'],
    required: ['entityTypes'],
    members: {
      entityTypes: { kinds: ['array'], items: { kinds: ['string'] } },
    },
    held: ['entityTypes'],
  },
  GetEventsResponse: {
    kinds: ['object'],
    required: ['events', 'total', 'resourceId'],
    members: {
      events: { kinds: ['array'], items: { ref: 'AttributedEvent' } },
      resourceId: { ref: 'ResourceId' },
      total: { kinds: ['integer'], minimum: 0, maximum: 9007199254740991 },
    },
    held: ['events', 'resourceId', 'total'],
  },
  GetReferencedByResponse: {
    kinds: ['object'],
    required: ['referencedBy', 'total', 'offset', 'limit'],
    members: {
      limit: { kinds: ['integer'], minimum: 1, maximum: 9007199254740991 },
      offset: { kinds: ['integer'], minimum: 0, maximum: 9007199254740991 },
      referencedBy: { kinds: ['array'], items: { ref: 'IncomingReference' } },
      total: { kinds: ['integer'], minimum: 0, maximum: 9007199254740991 },
    },
    held: ['limit', 'offset', 'referencedBy', 'total'],
  },
  GetResourceByTokenResponse: {
    kinds: ['object'],
    required: ['sourceResource', 'expiresAt'],
    members: {
      expiresAt: { kinds: ['string'] },
      sourceResource: { ref: 'ResourceDescriptor' },
    },
    held: ['expiresAt', 'sourceResource'],
  },
  GetResourceResponse: {
    kinds: ['object'],
    required: ['resource', 'annotations'],
    members: {
      annotations: { kinds: ['array'], items: { ref: 'Annotation' } },
      resource: { ref: 'ResourceDescriptor' },
    },
    held: ['annotations', 'resource'],
  },
  GetTagSchemasResponse: {
    kinds: ['object'],
    required: ['tagSchemas'],
    members: { tagSchemas: { kinds: ['array'], items: { ref: 'TagSchema' } } },
    held: ['tagSchemas'],
  },
  GivenTextKind: {
    kinds: ['string'],
    enum: ['instructions', 'tool-definitions'],
  },
  GivenTextUpload: {
    kinds: ['object'],
    required: ['madeAs', 'file'],
    members: { file: { ref: 'Binary' }, madeAs: { ref: 'GivenTextKind' } },
    held: ['file', 'madeAs'],
  },
  GraphAnnotationNode: {
    kinds: ['object'],
    required: ['id', 'type', 'label', 'annotation'],
    members: {
      annotation: { ref: 'Annotation' },
      entityTypes: { kinds: ['array'], items: { kinds: ['string'] } },
      id: { ref: 'AnnotationId' },
      label: { kinds: ['string'] },
      metadata: { kinds: ['object'] },
      type: { kinds: ['string'], enum: ['annotation'] },
    },
    held: ['annotation', 'entityTypes', 'id', 'label', 'metadata', 'type'],
  },
  GraphCiter: {
    kinds: ['object'],
    required: ['resourceId', 'resourceName'],
    members: {
      resourceId: { ref: 'ResourceId' },
      resourceName: { kinds: ['string'] },
    },
    closed: ['resourceId', 'resourceName'],
  },
  GraphConfig: {
    kinds: ['object'],
    oneOf: [
      { ref: 'Neo4jGraphConfig' },
      { ref: 'JanusGraphConfig' },
      { ref: 'MemoryGraphConfig' },
    ],
    discriminator: {
      property: 'type',
      mapping: { neo4j: 0, janusgraph: 1, memory: 2 },
    },
  },
  GraphConnection: {
    kinds: ['object'],
    required: ['resourceId', 'resourceName', 'entityTypes', 'bidirectional'],
    members: {
      bidirectional: { kinds: ['boolean'] },
      entityTypes: { kinds: ['array'], items: { kinds: ['string'] } },
      resourceId: { ref: 'ResourceId' },
      resourceName: { kinds: ['string'] },
    },
    closed: ['bidirectional', 'entityTypes', 'resourceId', 'resourceName'],
  },
  GraphResourceNode: {
    kinds: ['object'],
    required: ['id', 'type', 'label'],
    members: {
      entityTypes: { kinds: ['array'], items: { kinds: ['string'] } },
      id: { ref: 'ResourceId' },
      label: { kinds: ['string'] },
      metadata: { kinds: ['object'] },
      type: { kinds: ['string'], enum: ['resource'] },
    },
    held: ['entityTypes', 'id', 'label', 'metadata', 'type'],
  },
  HealthResponse: {
    kinds: ['object'],
    required: ['status', 'message', 'version', 'timestamp'],
    members: {
      message: { kinds: ['string'] },
      status: { kinds: ['string'] },
      timestamp: { kinds: ['string'] },
      version: { kinds: ['string'] },
    },
    held: ['message', 'status', 'timestamp', 'version'],
  },
  HeldJobRecord: {
    kinds: ['object'],
    required: [
      'jobId',
      'jobType',
      'resourceId',
      'params',
      'attempt',
      'completedUnits',
      'unitCursors',
      'retryCount',
      'maxRetries',
    ],
    members: {
      attempt: { ref: 'JobAttempt' },
      completedUnits: { kinds: ['array'], items: { kinds: ['string'] } },
      jobId: { ref: 'JobId' },
      jobType: { ref: 'JobType' },
      maxRetries: { kinds: ['integer'], minimum: 0, maximum: 9007199254740991 },
      params: { ref: 'JobParams' },
      resourceId: { ref: 'ResourceId' },
      retryCount: { kinds: ['integer'], minimum: 0, maximum: 9007199254740991 },
      unitCursors: { kinds: ['object'], values: { ref: 'UnitCursor' } },
    },
    closed: [
      'attempt',
      'completedUnits',
      'jobId',
      'jobType',
      'maxRetries',
      'params',
      'resourceId',
      'retryCount',
      'unitCursors',
    ],
  },
  HeldJobStall: {
    kinds: ['object'],
    required: [
      'jobId',
      'jobType',
      'heldSince',
      'lastActivityAt',
      'silentForMs',
      'thresholdMs',
    ],
    members: {
      heldSince: { kinds: ['string'] },
      jobId: { ref: 'JobId' },
      jobType: { ref: 'JobType' },
      lastActivityAt: { kinds: ['string'] },
      silentForMs: {
        kinds: ['integer'],
        minimum: 0,
        maximum: 9007199254740991,
      },
      thresholdMs: {
        kinds: ['integer'],
        minimum: 0,
        maximum: 9007199254740991,
      },
    },
    closed: [
      'heldSince',
      'jobId',
      'jobType',
      'lastActivityAt',
      'silentForMs',
      'thresholdMs',
    ],
  },
  HighlightingJobParams: {
    kinds: ['object'],
    required: ['motivation'],
    members: {
      density: { kinds: ['number'] },
      instructions: { kinds: ['string'] },
      motivation: { kinds: ['string'], enum: ['highlighting'] },
      sourceLanguage: { kinds: ['string'] },
    },
    closed: ['density', 'instructions', 'motivation', 'sourceLanguage'],
  },
  HostPort: {
    kinds: ['object'],
    required: ['host', 'port'],
    members: {
      host: { kinds: ['string'], minLength: 1 },
      port: { kinds: ['integer'], minimum: 1, maximum: 65535 },
    },
    closed: ['host', 'port'],
  },
  HttpEndpoint: {
    kinds: ['object'],
    required: ['kind', 'host', 'port', 'protocol'],
    members: {
      host: { kinds: ['string'] },
      kind: { kinds: ['string'], enum: ['http'] },
      port: { kinds: ['integer'], minimum: 1, maximum: 65535 },
      protocol: { kinds: ['string'], enum: ['http', 'https'] },
    },
    held: ['host', 'kind', 'port', 'protocol'],
  },
  HttpStatus: { kinds: ['integer'], minimum: 100, maximum: 599 },
  IdentifiersKinds: {
    kinds: ['object'],
    required: ['$comment', 'kinds', 'others'],
    members: {
      $comment: {
        kinds: ['string'],
        pattern: [
          { of: [[0, 1114111]], min: 0 },
          {
            of: [
              [0, 8],
              [14, 31],
              [33, 159],
              [161, 5759],
              [5761, 8191],
              [8203, 8231],
              [8234, 8238],
              [8240, 8286],
              [8288, 12287],
              [12289, 65278],
              [65280, 1114111],
            ],
            min: 1,
            max: 1,
          },
          { of: [[0, 1114111]], min: 0 },
        ],
      },
      kinds: {
        kinds: ['array'],
        minItems: 1,
        items: {
          kinds: ['object'],
          required: ['schema', 'properties', 'accepts', 'refuses'],
          members: {
            accepts: {
              kinds: ['array'],
              minItems: 1,
              items: {
                kinds: ['object'],
                required: ['id', 'why'],
                members: {
                  id: { kinds: ['string'] },
                  why: {
                    kinds: ['string'],
                    pattern: [
                      { of: [[0, 1114111]], min: 0 },
                      {
                        of: [
                          [0, 8],
                          [14, 31],
                          [33, 159],
                          [161, 5759],
                          [5761, 8191],
                          [8203, 8231],
                          [8234, 8238],
                          [8240, 8286],
                          [8288, 12287],
                          [12289, 65278],
                          [65280, 1114111],
                        ],
                        min: 1,
                        max: 1,
                      },
                      { of: [[0, 1114111]], min: 0 },
                    ],
                  },
                },
                closed: ['id', 'why'],
              },
            },
            properties: {
              kinds: ['array'],
              items: {
                kinds: ['string'],
                pattern: [
                  { of: [[95, 95]], min: 0, max: 1 },
                  { of: [[97, 122]], min: 1, max: 1 },
                  {
                    of: [
                      [48, 57],
                      [65, 90],
                      [97, 122],
                    ],
                    min: 0,
                  },
                ],
              },
            },
            refuses: {
              kinds: ['array'],
              minItems: 1,
              items: {
                kinds: ['object'],
                required: ['id', 'why'],
                members: {
                  id: { kinds: ['string'] },
                  why: {
                    kinds: ['string'],
                    pattern: [
                      { of: [[0, 1114111]], min: 0 },
                      {
                        of: [
                          [0, 8],
                          [14, 31],
                          [33, 159],
                          [161, 5759],
                          [5761, 8191],
                          [8203, 8231],
                          [8234, 8238],
                          [8240, 8286],
                          [8288, 12287],
                          [12289, 65278],
                          [65280, 1114111],
                        ],
                        min: 1,
                        max: 1,
                      },
                      { of: [[0, 1114111]], min: 0 },
                    ],
                  },
                },
                closed: ['id', 'why'],
              },
            },
            schema: {
              kinds: ['string'],
              pattern: [
                { of: [[65, 90]], min: 1, max: 1 },
                {
                  of: [
                    [48, 57],
                    [65, 90],
                    [97, 122],
                  ],
                  min: 0,
                },
              ],
            },
          },
          closed: ['accepts', 'properties', 'refuses', 'schema'],
        },
      },
      others: {
        kinds: ['array'],
        minItems: 1,
        items: {
          kinds: ['object'],
          required: ['property', 'docs'],
          members: {
            docs: {
              kinds: ['string'],
              pattern: [
                { of: [[0, 1114111]], min: 0 },
                {
                  of: [
                    [0, 8],
                    [14, 31],
                    [33, 159],
                    [161, 5759],
                    [5761, 8191],
                    [8203, 8231],
                    [8234, 8238],
                    [8240, 8286],
                    [8288, 12287],
                    [12289, 65278],
                    [65280, 1114111],
                  ],
                  min: 1,
                  max: 1,
                },
                { of: [[0, 1114111]], min: 0 },
              ],
            },
            property: {
              kinds: ['string'],
              pattern: [
                { of: [[97, 122]], min: 1, max: 1 },
                {
                  of: [
                    [48, 57],
                    [65, 90],
                    [97, 122],
                  ],
                  min: 0,
                },
              ],
            },
          },
          closed: ['docs', 'property'],
        },
      },
    },
    closed: ['$comment', 'kinds', 'others'],
  },
  IdentityUser: {
    kinds: ['object'],
    required: ['email', 'identity', 'enabled'],
    members: {
      email: { kinds: ['string'] },
      enabled: { kinds: ['boolean'] },
      identity: { kinds: ['string'] },
    },
    closed: ['email', 'enabled', 'identity'],
  },
  IdentityUseraddParams: {
    kinds: ['object'],
    required: ['apiVersion', 'target', 'email', 'generatePassword'],
    members: {
      apiVersion: { ref: 'ApiVersion' },
      email: { kinds: ['string'], minLength: 3 },
      generatePassword: { kinds: ['boolean'] },
      password: { kinds: ['string'], minLength: 1 },
      target: { ref: 'LocalTarget' },
    },
    closed: ['apiVersion', 'email', 'generatePassword', 'password', 'target'],
    oneOf: [
      {
        kinds: ['object'],
        required: ['password'],
        members: { generatePassword: { kinds: ['boolean'], enum: [false] } },
        held: ['generatePassword'],
      },
      {
        kinds: ['object'],
        members: { generatePassword: { kinds: ['boolean'], enum: [true] } },
        held: ['generatePassword'],
        notAll: [['password']],
      },
    ],
  },
  IdentityUseraddResult: {
    kinds: ['object'],
    required: ['email', 'identity', 'created'],
    members: {
      created: { kinds: ['boolean'] },
      email: { kinds: ['string'] },
      generatedPassword: { kinds: ['string'] },
      identity: { kinds: ['string'] },
    },
    closed: ['created', 'email', 'generatedPassword', 'identity'],
  },
  IdentityUsersListParams: {
    kinds: ['object'],
    required: ['apiVersion', 'target'],
    members: {
      apiVersion: { ref: 'ApiVersion' },
      target: { ref: 'LocalTarget' },
    },
    closed: ['apiVersion', 'target'],
  },
  IdentityUsersListResult: {
    kinds: ['object'],
    required: ['users'],
    members: { users: { kinds: ['array'], items: { ref: 'IdentityUser' } } },
    closed: ['users'],
  },
  IdentityWorker: {
    kinds: ['object'],
    required: ['name', 'identity', 'enabled'],
    members: {
      enabled: { kinds: ['boolean'] },
      identity: { kinds: ['string'] },
      name: { ref: 'WorkerName' },
    },
    closed: ['enabled', 'identity', 'name'],
  },
  IdentityWorkersGrantParams: {
    kinds: ['object'],
    required: ['apiVersion', 'target', 'name', 'key'],
    members: {
      apiVersion: { ref: 'ApiVersion' },
      key: { kinds: ['string'], minLength: 1 },
      name: { ref: 'WorkerName' },
      target: { ref: 'LocalTarget' },
    },
    closed: ['apiVersion', 'key', 'name', 'target'],
  },
  IdentityWorkersGrantResult: {
    kinds: ['object'],
    required: ['worker', 'created', 'did', 'gateway', 'clientId'],
    members: {
      clientId: { kinds: ['string'] },
      created: { kinds: ['boolean'] },
      did: { ref: 'KbDid' },
      gateway: { kinds: ['string'] },
      worker: { ref: 'IdentityWorker' },
    },
    closed: ['clientId', 'created', 'did', 'gateway', 'worker'],
  },
  IdentityWorkersListParams: {
    kinds: ['object'],
    required: ['apiVersion', 'target'],
    members: {
      apiVersion: { ref: 'ApiVersion' },
      target: { ref: 'LocalTarget' },
    },
    closed: ['apiVersion', 'target'],
  },
  IdentityWorkersListResult: {
    kinds: ['object'],
    required: ['workers'],
    members: {
      workers: { kinds: ['array'], items: { ref: 'IdentityWorker' } },
    },
    closed: ['workers'],
  },
  IdentityWorkersRevokeParams: {
    kinds: ['object'],
    required: ['apiVersion', 'target', 'name'],
    members: {
      apiVersion: { ref: 'ApiVersion' },
      name: { ref: 'WorkerName' },
      target: { ref: 'LocalTarget' },
    },
    closed: ['apiVersion', 'name', 'target'],
  },
  Image: { kinds: ['string'], minLength: 1 },
  IncomingReference: {
    kinds: ['object'],
    oneOf: [{ ref: 'AnnotationReference' }, { ref: 'ConversationReference' }],
    discriminator: {
      property: 'kind',
      mapping: { annotation: 0, conversation: 1 },
    },
  },
  Inference: {
    kinds: ['object'],
    required: ['apiVersion', 'kind', 'metadata', 'spec'],
    members: {
      apiVersion: { ref: 'StackApiVersion' },
      kind: { kinds: ['string'], enum: ['Inference'] },
      metadata: { ref: 'Metadata' },
      spec: {
        kinds: ['object'],
        required: ['providers', 'engines'],
        members: {
          engines: { ref: 'ArchivistEngines' },
          providers: {
            kinds: ['object'],
            values: { ref: 'Provider' },
            minMembers: 1,
            names: { ref: 'InferenceProvider' },
          },
        },
        closed: ['engines', 'providers'],
      },
    },
    closed: ['apiVersion', 'kind', 'metadata', 'spec'],
  },
  InferenceLimits: {
    kinds: ['object'],
    required: ['contextTokens', 'maxOutputTokens'],
    members: {
      acceptsTemperature: { kinds: ['boolean'] },
      contextTokens: {
        kinds: ['integer'],
        minimum: 1,
        maximum: 9007199254740991,
      },
      maxOutputTokens: {
        kinds: ['integer'],
        minimum: 1,
        maximum: 9007199254740991,
      },
    },
    held: ['acceptsTemperature', 'contextTokens', 'maxOutputTokens'],
  },
  InferenceLimitsRequest: { kinds: ['object'] },
  InferenceLimitsResult: {
    kinds: ['object'],
    required: ['response'],
    members: {
      response: {
        kinds: ['object'],
        required: ['limits'],
        members: {
          limits: { kinds: ['array'], items: { ref: 'EngineLimits' } },
        },
        held: ['limits'],
      },
    },
    held: ['response'],
  },
  InferenceProvider: {
    kinds: ['string'],
    enum: [
      'anthropic',
      'google',
      'llamacpp',
      'ollama',
      'openai',
      'together',
      'vllm',
    ],
  },
  Instrument: {
    kinds: ['object'],
    required: ['name'],
    members: {
      name: { kinds: ['string'], minLength: 1, maxLength: 256 },
      provider: { kinds: ['string'], minLength: 1, maxLength: 256 },
      settings: {
        kinds: ['object'],
        values: {
          kinds: ['string', 'number', 'boolean'],
          oneOf: [
            { kinds: ['number'] },
            { kinds: ['boolean'] },
            { kinds: ['string'], maxLength: 256 },
          ],
        },
        allOf: [
          { notAll: [['token']] },
          { notAll: [['cloneToken']] },
          { notAll: [['accessToken']] },
          { notAll: [['access_token']] },
          { notAll: [['refreshToken']] },
          { notAll: [['refresh_token']] },
          { notAll: [['apiKey']] },
          { notAll: [['api_key']] },
          { notAll: [['clientSecret']] },
          { notAll: [['client_secret']] },
          { notAll: [['secret']] },
          { notAll: [['password']] },
          { notAll: [['authorization']] },
          { notAll: [['Authorization']] },
          { notAll: [['x-api-key']] },
          { notAll: [['x-goog-api-key']] },
        ],
        minMembers: 1,
        maxMembers: 64,
        names: { kinds: ['string'], maxLength: 64 },
      },
      version: { kinds: ['string'], minLength: 1, maxLength: 256 },
    },
    closed: ['name', 'provider', 'settings', 'version'],
  },
  IssuedTokens: {
    kinds: ['object'],
    required: ['access', 'refresh'],
    members: { access: { kinds: ['string'] }, refresh: { kinds: ['string'] } },
    closed: ['access', 'refresh'],
  },
  Issuer: {
    kinds: ['object'],
    required: ['apiVersion', 'kind', 'metadata', 'spec'],
    members: {
      apiVersion: { ref: 'StackApiVersion' },
      kind: { kinds: ['string'], enum: ['Issuer'] },
      metadata: { ref: 'Metadata' },
      spec: {
        kinds: ['object'],
        required: ['type', 'image', 'resources', 'port', 'database'],
        members: {
          database: {
            kinds: ['object'],
            required: ['type', 'name', 'user'],
            members: {
              external: {
                kinds: ['object'],
                required: ['host', 'port', 'password'],
                members: {
                  host: { kinds: ['string'], minLength: 1 },
                  password: { ref: 'SecretRef' },
                  port: { kinds: ['integer'], minimum: 1, maximum: 65535 },
                },
                closed: ['host', 'password', 'port'],
              },
              image: { ref: 'Image' },
              name: {
                kinds: ['string'],
                pattern: [
                  {
                    of: [
                      [95, 95],
                      [97, 122],
                    ],
                    min: 1,
                    max: 1,
                  },
                  {
                    of: [
                      [48, 57],
                      [95, 95],
                      [97, 122],
                    ],
                    min: 0,
                    max: 62,
                  },
                ],
              },
              port: { kinds: ['integer'], minimum: 1, maximum: 65535 },
              resources: { ref: 'Resources' },
              type: { kinds: ['string'], minLength: 1 },
              user: { kinds: ['string'], minLength: 1 },
            },
            closed: [
              'external',
              'image',
              'name',
              'port',
              'resources',
              'type',
              'user',
            ],
            allOf: [
              { ref: 'Runner' },
              {
                kinds: ['object'],
                oneOf: [
                  {
                    kinds: ['object'],
                    required: ['port'],
                    notAll: [['external']],
                  },
                  {
                    kinds: ['object'],
                    required: ['external'],
                    notAll: [['port']],
                  },
                ],
              },
            ],
          },
          image: { ref: 'Image' },
          port: { kinds: ['integer'], minimum: 1, maximum: 65535 },
          resources: { ref: 'Resources' },
          type: { kinds: ['string'], minLength: 1 },
        },
        closed: ['database', 'image', 'port', 'resources', 'type'],
      },
    },
    closed: ['apiVersion', 'kind', 'metadata', 'spec'],
  },
  JanusGraphConfig: {
    kinds: ['object'],
    required: ['type', 'host', 'port'],
    members: {
      host: { kinds: ['string'], minLength: 1 },
      port: { kinds: ['integer'], minimum: 1, maximum: 65535 },
      type: { kinds: ['string'], enum: ['janusgraph'] },
    },
    closed: ['host', 'port', 'type'],
  },
  Job: {
    kinds: ['object'],
    oneOf: [
      { ref: 'JobPending' },
      { ref: 'JobRunning' },
      { ref: 'JobComplete' },
      { ref: 'JobFailed' },
      { ref: 'JobCancelled' },
    ],
    discriminator: {
      property: 'status',
      mapping: { pending: 0, running: 1, complete: 2, failed: 3, cancelled: 4 },
    },
  },
  JobAnnouncement: {
    kinds: ['object'],
    required: ['jobId'],
    members: {
      _userId: { ref: 'UserId' },
      job: { ref: 'Job' },
      jobId: { ref: 'JobId' },
    },
    held: ['_userId', 'job', 'jobId'],
  },
  JobAppendCommand: {
    kinds: ['object'],
    required: ['resourceId', 'jobId', 'after'],
    members: {
      _userId: { ref: 'UserId' },
      after: { kinds: ['integer'], minimum: 0, maximum: 9007199254740991 },
      event: { ref: 'JobAppendEvent' },
      jobId: { ref: 'JobId' },
      resourceId: { ref: 'ResourceId' },
    },
    held: ['_userId', 'after', 'event', 'jobId', 'resourceId'],
  },
  JobAppendEvent: {
    kinds: ['object'],
    oneOf: [
      { ref: 'AssignedJobAppend' },
      { ref: 'CancelAcceptedJobAppend' },
      { ref: 'ReleasedJobAppend' },
      { ref: 'CompletedJobAppend' },
      { ref: 'FailedJobAppend' },
      { ref: 'CancelledJobAppend' },
    ],
    discriminator: {
      property: 'type',
      mapping: {
        'job:assigned': 0,
        'job:cancel-accepted': 1,
        'job:released': 2,
        'job:completed': 3,
        'job:failed': 4,
        'job:cancelled': 5,
      },
    },
  },
  JobAppendOk: {
    kinds: ['object'],
    required: ['response'],
    members: { response: { ref: 'JobAppendOkResponse' } },
    held: ['response'],
  },
  JobAppendOkResponse: {
    kinds: ['object'],
    required: ['count', 'events'],
    members: {
      count: { kinds: ['integer'], minimum: 0, maximum: 9007199254740991 },
      events: {
        kinds: ['array'],
        maxItems: 3,
        items: { ref: 'StoredEventResponse' },
      },
      made: { ref: 'JobMade' },
    },
    held: ['count', 'events', 'made'],
  },
  JobAskCommand: {
    kinds: ['object'],
    required: ['jobId', 'requester', 'rule', 'job'],
    members: {
      _userId: { ref: 'UserId' },
      job: { ref: 'JobDescription' },
      jobId: { ref: 'JobId' },
      requester: { ref: 'UserId' },
      rule: { ref: 'JobRule' },
    },
    closed: ['_userId', 'job', 'jobId', 'requester', 'rule'],
  },
  JobAssignedPayload: {
    kinds: ['object'],
    required: ['jobId', 'jobType', 'attempt', 'holder', 'requester'],
    members: {
      annotationId: { ref: 'AnnotationId' },
      askedOf: { ref: 'UserId' },
      attempt: { ref: 'JobAttempt' },
      holder: { ref: 'UserId' },
      instrument: {
        kinds: ['array'],
        minItems: 1,
        maxItems: 16,
        items: { ref: 'Instrument' },
      },
      jobId: { ref: 'JobId' },
      jobType: { ref: 'JobType' },
      requester: { ref: 'UserId' },
      rule: { ref: 'JobRule' },
      yields: { ref: 'JobYield' },
    },
    held: [
      'annotationId',
      'askedOf',
      'attempt',
      'holder',
      'instrument',
      'jobId',
      'jobType',
      'requester',
      'rule',
      'yields',
    ],
    oneOf: [
      {
        kinds: ['object'],
        members: { jobType: { kinds: ['string'], enum: ['mark'] } },
        held: ['jobType'],
        notAll: [['yields']],
      },
      {
        kinds: ['object'],
        required: ['yields'],
        members: { jobType: { kinds: ['string'], enum: ['yield'] } },
        held: ['jobType'],
      },
    ],
  },
  JobAttempt: { kinds: ['integer'], minimum: 1, maximum: 9007199254740991 },
  JobCancelAcceptedPayload: {
    kinds: ['object'],
    required: ['jobId', 'jobType', 'attempt', 'holder', 'cancelRequestedBy'],
    members: {
      annotationId: { ref: 'AnnotationId' },
      attempt: { ref: 'JobAttempt' },
      cancelRequestedBy: { ref: 'UserId' },
      holder: { ref: 'UserId' },
      instrument: {
        kinds: ['array'],
        minItems: 1,
        maxItems: 16,
        items: { ref: 'Instrument' },
      },
      jobId: { ref: 'JobId' },
      jobType: { ref: 'JobType' },
      yields: { ref: 'JobYield' },
    },
    held: [
      'annotationId',
      'attempt',
      'cancelRequestedBy',
      'holder',
      'instrument',
      'jobId',
      'jobType',
      'yields',
    ],
    oneOf: [
      {
        kinds: ['object'],
        members: { jobType: { kinds: ['string'], enum: ['mark'] } },
        held: ['jobType'],
        notAll: [['yields']],
      },
      {
        kinds: ['object'],
        required: ['yields'],
        members: { jobType: { kinds: ['string'], enum: ['yield'] } },
        held: ['jobType'],
      },
    ],
  },
  JobCancelRequest: {
    kinds: ['object'],
    required: ['jobId'],
    members: {
      _userId: { ref: 'UserId' },
      instrument: {
        kinds: ['array'],
        minItems: 1,
        maxItems: 16,
        items: { ref: 'Instrument' },
      },
      jobId: { ref: 'JobId' },
    },
    closed: ['_userId', 'instrument', 'jobId'],
  },
  JobCancelResult: {
    kinds: ['object'],
    required: ['response'],
    members: { response: { ref: 'JobReply' } },
    closed: ['response'],
  },
  JobCancelled: {
    kinds: ['object'],
    required: [
      'status',
      'metadata',
      'params',
      'completedAt',
      'cancelRequested',
    ],
    members: {
      attempt: { ref: 'JobAttempt' },
      cancelRequested: { ref: 'JobStopRequested' },
      completedAt: { kinds: ['string'] },
      holder: { ref: 'UserId' },
      made: { ref: 'JobMade' },
      metadata: { ref: 'JobMetadata' },
      params: { ref: 'JobParams' },
      progress: { ref: 'JobStoredProgress' },
      startedAt: { kinds: ['string'] },
      status: { kinds: ['string'], enum: ['cancelled'] },
    },
    closed: [
      'attempt',
      'cancelRequested',
      'completedAt',
      'holder',
      'made',
      'metadata',
      'params',
      'progress',
      'startedAt',
      'status',
    ],
    oneOf: [
      {
        kinds: ['object'],
        required: ['attempt', 'holder', 'startedAt', 'progress'],
      },
      { notAll: [['attempt'], ['holder'], ['startedAt'], ['progress']] },
    ],
  },
  JobCancelledPayload: {
    kinds: ['object'],
    required: ['jobId', 'jobType', 'requester', 'cancelRequestedBy'],
    members: {
      annotationId: { ref: 'AnnotationId' },
      askedOf: { ref: 'UserId' },
      attempt: { ref: 'JobAttempt' },
      cancelRequestedBy: { ref: 'UserId' },
      holder: { ref: 'UserId' },
      instrument: {
        kinds: ['array'],
        minItems: 1,
        maxItems: 16,
        items: { ref: 'Instrument' },
      },
      jobId: { ref: 'JobId' },
      jobType: { ref: 'JobType' },
      made: { ref: 'JobMade' },
      requester: { ref: 'UserId' },
      rule: { ref: 'JobRule' },
      yields: { ref: 'JobYield' },
    },
    held: [
      'annotationId',
      'askedOf',
      'attempt',
      'cancelRequestedBy',
      'holder',
      'instrument',
      'jobId',
      'jobType',
      'made',
      'requester',
      'rule',
      'yields',
    ],
    oneOf: [
      {
        kinds: ['object'],
        members: { jobType: { kinds: ['string'], enum: ['mark'] } },
        held: ['jobType'],
        notAll: [['yields']],
      },
      {
        kinds: ['object'],
        required: ['yields'],
        members: { jobType: { kinds: ['string'], enum: ['yield'] } },
        held: ['jobType'],
      },
    ],
  },
  JobCheckpoint: {
    kinds: ['object'],
    required: ['completedUnits'],
    members: {
      completedUnits: { kinds: ['array'], items: { kinds: ['string'] } },
      unitCursors: { kinds: ['object'], values: { ref: 'UnitCursor' } },
    },
    closed: ['completedUnits', 'unitCursors'],
  },
  JobCheckpointCommand: {
    kinds: ['object'],
    required: ['jobId', 'attempt', 'completedUnits'],
    members: {
      _userId: { ref: 'UserId' },
      attempt: { ref: 'JobAttempt' },
      completedUnits: { kinds: ['array'], items: { kinds: ['string'] } },
      jobId: { ref: 'JobId' },
      unitCursors: { kinds: ['object'], values: { ref: 'UnitCursor' } },
    },
    closed: ['_userId', 'attempt', 'completedUnits', 'jobId', 'unitCursors'],
  },
  JobClaimCommand: {
    kinds: ['object'],
    required: ['worker'],
    members: {
      _userId: { ref: 'UserId' },
      instrument: {
        kinds: ['array'],
        minItems: 1,
        maxItems: 16,
        items: { ref: 'Instrument' },
      },
      worker: { ref: 'JobWorkerId' },
    },
    closed: ['_userId', 'instrument', 'worker'],
  },
  JobClaimReply: {
    kinds: ['object'],
    required: ['job'],
    members: {
      context: { ref: 'GatheredContext' },
      job: { ref: 'JobRunning' },
    },
    closed: ['context', 'job'],
  },
  JobClaimedResult: {
    kinds: ['object'],
    required: ['response'],
    members: { response: { ref: 'JobClaimReply' } },
    closed: ['response'],
  },
  JobComplete: {
    kinds: ['object'],
    required: [
      'status',
      'metadata',
      'params',
      'attempt',
      'holder',
      'startedAt',
      'progress',
      'completedAt',
    ],
    members: {
      attempt: { ref: 'JobAttempt' },
      cancelRequested: { ref: 'JobStopRequested' },
      completedAt: { kinds: ['string'] },
      holder: { ref: 'UserId' },
      made: { ref: 'JobMade' },
      metadata: { ref: 'JobMetadata' },
      params: { ref: 'JobParams' },
      progress: { ref: 'JobStoredProgress' },
      result: { ref: 'JobResult' },
      startedAt: { kinds: ['string'] },
      status: { kinds: ['string'], enum: ['complete'] },
    },
    closed: [
      'attempt',
      'cancelRequested',
      'completedAt',
      'holder',
      'made',
      'metadata',
      'params',
      'progress',
      'result',
      'startedAt',
      'status',
    ],
  },
  JobCompletedPayload: {
    kinds: ['object'],
    required: ['jobId', 'jobType', 'attempt', 'holder'],
    members: {
      annotationId: { ref: 'AnnotationId' },
      attempt: { ref: 'JobAttempt' },
      holder: { ref: 'UserId' },
      instrument: {
        kinds: ['array'],
        minItems: 1,
        maxItems: 16,
        items: { ref: 'Instrument' },
      },
      jobId: { ref: 'JobId' },
      jobType: { ref: 'JobType' },
      made: { ref: 'JobMade' },
      result: { ref: 'JobResult' },
      yields: { ref: 'JobYield' },
    },
    held: [
      'annotationId',
      'attempt',
      'holder',
      'instrument',
      'jobId',
      'jobType',
      'made',
      'result',
      'yields',
    ],
    oneOf: [
      {
        kinds: ['object'],
        members: { jobType: { kinds: ['string'], enum: ['mark'] } },
        held: ['jobType'],
        notAll: [['yields']],
      },
      {
        kinds: ['object'],
        required: ['yields'],
        members: { jobType: { kinds: ['string'], enum: ['yield'] } },
        held: ['jobType'],
      },
    ],
  },
  JobCreateCommand: {
    kinds: ['object'],
    required: ['key', 'job'],
    members: {
      _userId: { ref: 'UserId' },
      askedOf: { ref: 'UserId' },
      job: { ref: 'JobDescription' },
      key: {
        kinds: ['string'],
        pattern: [
          {
            of: [
              [45, 45],
              [48, 57],
              [65, 90],
              [95, 95],
              [97, 122],
            ],
            min: 1,
            max: 64,
          },
        ],
      },
    },
    closed: ['_userId', 'askedOf', 'job', 'key'],
  },
  JobCreatedResult: {
    kinds: ['object'],
    required: ['response'],
    members: { response: { ref: 'Job' } },
    closed: ['response'],
  },
  JobDeclined: {
    kinds: ['object'],
    required: ['declined', 'reason'],
    members: {
      contentChecksum: {
        kinds: ['string'],
        pattern: [
          {
            of: [
              [48, 57],
              [97, 102],
            ],
            min: 64,
            max: 64,
          },
        ],
      },
      declined: { kinds: ['boolean'], enum: [true] },
      reason: {
        kinds: ['string'],
        enum: [
          'no-text-layer',
          'encrypted',
          'corrupt',
          'too-large',
          'language-not-taken',
          'empty',
        ],
      },
    },
    closed: ['contentChecksum', 'declined', 'reason'],
  },
  JobDescription: {
    kinds: ['object'],
    oneOf: [{ ref: 'MarkJobDescription' }, { ref: 'YieldJobDescription' }],
    discriminator: { property: 'jobType', mapping: { mark: 0, yield: 1 } },
  },
  JobEngines: {
    kinds: ['object'],
    members: {
      mark: {
        kinds: ['object'],
        members: {
          assessing: { ref: 'Engine' },
          commenting: { ref: 'Engine' },
          highlighting: { ref: 'Engine' },
          linking: { ref: 'Engine' },
          tagging: { ref: 'Engine' },
        },
        closed: [
          'assessing',
          'commenting',
          'highlighting',
          'linking',
          'tagging',
        ],
      },
      yield: {
        kinds: ['object'],
        members: { resource: { ref: 'Engine' } },
        closed: ['resource'],
      },
    },
    closed: ['mark', 'yield'],
  },
  JobError: { kinds: ['string'], minLength: 1, maxLength: 2000 },
  JobFailed: {
    kinds: ['object'],
    required: ['status', 'metadata', 'params', 'completedAt', 'error'],
    members: {
      attempt: { ref: 'JobAttempt' },
      cancelRequested: { ref: 'JobStopRequested' },
      completedAt: { kinds: ['string'] },
      error: { ref: 'JobError' },
      failureClass: { ref: 'FailureClass' },
      holder: { ref: 'UserId' },
      made: { ref: 'JobMade' },
      metadata: { ref: 'JobMetadata' },
      params: { ref: 'JobParams' },
      progress: { ref: 'JobStoredProgress' },
      startedAt: { kinds: ['string'] },
      status: { kinds: ['string'], enum: ['failed'] },
    },
    closed: [
      'attempt',
      'cancelRequested',
      'completedAt',
      'error',
      'failureClass',
      'holder',
      'made',
      'metadata',
      'params',
      'progress',
      'startedAt',
      'status',
    ],
    oneOf: [
      {
        kinds: ['object'],
        required: ['attempt', 'holder', 'startedAt', 'progress'],
      },
      { notAll: [['attempt'], ['holder'], ['startedAt'], ['progress']] },
    ],
  },
  JobFailedPayload: {
    kinds: ['object'],
    required: ['jobId', 'jobType', 'attempt', 'holder', 'error', 'willRetry'],
    members: {
      annotationId: { ref: 'AnnotationId' },
      attempt: { ref: 'JobAttempt' },
      error: { kinds: ['string'] },
      failureClass: { ref: 'FailureClass' },
      holder: { ref: 'UserId' },
      instrument: {
        kinds: ['array'],
        minItems: 1,
        maxItems: 16,
        items: { ref: 'Instrument' },
      },
      jobId: { ref: 'JobId' },
      jobType: { ref: 'JobType' },
      made: { ref: 'JobMade' },
      willRetry: { kinds: ['boolean'] },
      yields: { ref: 'JobYield' },
    },
    held: [
      'annotationId',
      'attempt',
      'error',
      'failureClass',
      'holder',
      'instrument',
      'jobId',
      'jobType',
      'made',
      'willRetry',
      'yields',
    ],
    oneOf: [
      {
        kinds: ['object'],
        members: { jobType: { kinds: ['string'], enum: ['mark'] } },
        held: ['jobType'],
        notAll: [['yields']],
      },
      {
        kinds: ['object'],
        required: ['yields'],
        members: { jobType: { kinds: ['string'], enum: ['yield'] } },
        held: ['jobType'],
      },
    ],
  },
  JobFailure: {
    kinds: ['object'],
    members: {
      completedUnits: { kinds: ['array'], items: { kinds: ['string'] } },
      failureClass: { ref: 'FailureClass' },
      unitCursors: { kinds: ['object'], values: { ref: 'UnitCursor' } },
    },
    closed: ['completedUnits', 'failureClass', 'unitCursors'],
  },
  JobFilter: {
    kinds: ['object'],
    oneOf: [{ ref: 'MarkJobFilter' }, { ref: 'YieldJobFilter' }],
    discriminator: { property: 'jobType', mapping: { mark: 0, yield: 1 } },
  },
  JobHeld: {
    kinds: ['object'],
    required: ['jobId', 'worker', 'attempt'],
    members: {
      attempt: { ref: 'JobAttempt' },
      jobId: { ref: 'JobId' },
      worker: { ref: 'JobWorkerId' },
    },
    closed: ['attempt', 'jobId', 'worker'],
  },
  JobId: {
    kinds: ['string'],
    pattern: [
      {
        of: [
          [45, 45],
          [48, 57],
          [65, 90],
          [95, 95],
          [97, 122],
        ],
        min: 1,
        max: 128,
      },
    ],
  },
  JobLastAttempt: {
    kinds: ['object'],
    required: ['attempt', 'holder', 'endedAt'],
    members: {
      attempt: { ref: 'JobAttempt' },
      endedAt: { kinds: ['string'] },
      error: { ref: 'JobError' },
      failureClass: { ref: 'FailureClass' },
      holder: { ref: 'UserId' },
    },
    closed: ['attempt', 'endedAt', 'error', 'failureClass', 'holder'],
  },
  JobListRequest: {
    kinds: ['object'],
    required: ['limit'],
    members: {
      after: { ref: 'JobPosition' },
      limit: { kinds: ['integer'], minimum: 1, maximum: 200 },
      resourceId: { ref: 'ResourceId' },
    },
    closed: ['after', 'limit', 'resourceId'],
  },
  JobListResponse: {
    kinds: ['object'],
    required: ['jobs', 'total', 'limit'],
    members: {
      jobs: { kinds: ['array'], items: { ref: 'Job' } },
      limit: { kinds: ['integer'], minimum: 1, maximum: 200 },
      next: { ref: 'JobPosition' },
      total: { kinds: ['integer'], minimum: 0, maximum: 9007199254740991 },
    },
    closed: ['jobs', 'limit', 'next', 'total'],
  },
  JobListResult: {
    kinds: ['object'],
    required: ['response'],
    members: { response: { ref: 'JobListResponse' } },
    held: ['response'],
  },
  JobMade: {
    kinds: ['object'],
    oneOf: [
      { ref: 'AnnotationsMade' },
      { ref: 'ResourceMade' },
      { ref: 'AnchoredTextMade' },
    ],
  },
  JobMetadata: {
    kinds: ['object'],
    required: [
      'id',
      'type',
      'userId',
      'created',
      'revision',
      'retryCount',
      'maxRetries',
    ],
    members: {
      askedOf: { ref: 'UserId' },
      completedUnits: { kinds: ['array'], items: { kinds: ['string'] } },
      created: { kinds: ['string'] },
      id: { ref: 'JobId' },
      maxRetries: { kinds: ['integer'], minimum: 0, maximum: 9007199254740991 },
      retryCount: { kinds: ['integer'], minimum: 0, maximum: 9007199254740991 },
      revision: { kinds: ['integer'], minimum: 1, maximum: 9007199254740991 },
      rule: { ref: 'JobRule' },
      type: { ref: 'JobType' },
      unitCursors: { kinds: ['object'], values: { ref: 'UnitCursor' } },
      userId: { ref: 'UserId' },
    },
    closed: [
      'askedOf',
      'completedUnits',
      'created',
      'id',
      'maxRetries',
      'retryCount',
      'revision',
      'rule',
      'type',
      'unitCursors',
      'userId',
    ],
  },
  JobParams: {
    kinds: ['object'],
    required: ['resourceId'],
    members: {
      annotationId: { ref: 'AnnotationId' },
      resourceId: { ref: 'ResourceId' },
      schema: { ref: 'TagSchema' },
    },
  },
  JobPending: {
    kinds: ['object'],
    required: ['status', 'metadata', 'params'],
    members: {
      lastAttempt: { ref: 'JobLastAttempt' },
      metadata: { ref: 'JobMetadata' },
      params: { ref: 'JobParams' },
      status: { kinds: ['string'], enum: ['pending'] },
    },
    closed: ['lastAttempt', 'metadata', 'params', 'status'],
  },
  JobPosition: {
    kinds: ['object'],
    required: ['created', 'id'],
    members: { created: { kinds: ['string'] }, id: { ref: 'JobId' } },
    closed: ['created', 'id'],
  },
  JobProgress: {
    kinds: ['object'],
    required: ['percentage'],
    members: {
      completedItems: {
        kinds: ['array'],
        items: {
          kinds: ['object'],
          required: ['value', 'foundCount'],
          members: {
            foundCount: {
              kinds: ['integer'],
              minimum: 0,
              maximum: 9007199254740991,
            },
            persistedCount: {
              kinds: ['integer'],
              minimum: 0,
              maximum: 9007199254740991,
            },
            underReported: {
              kinds: ['object'],
              required: ['pieces', 'found', 'counted'],
              members: {
                counted: {
                  kinds: ['integer'],
                  minimum: 0,
                  maximum: 9007199254740991,
                },
                found: {
                  kinds: ['integer'],
                  minimum: 0,
                  maximum: 9007199254740991,
                },
                pieces: {
                  kinds: ['integer'],
                  minimum: 0,
                  maximum: 9007199254740991,
                },
              },
              held: ['counted', 'found', 'pieces'],
            },
            value: { kinds: ['string'] },
          },
          held: ['foundCount', 'persistedCount', 'underReported', 'value'],
        },
      },
      current: {
        kinds: ['object'],
        required: ['kind', 'value'],
        members: {
          kind: { kinds: ['string'], enum: ['entity-type', 'category'] },
          value: { kinds: ['string'] },
        },
        held: ['kind', 'value'],
      },
      entitiesEmitted: {
        kinds: ['integer'],
        minimum: 0,
        maximum: 9007199254740991,
      },
      entitiesExpected: {
        kinds: ['integer'],
        minimum: 0,
        maximum: 9007199254740991,
      },
      entitiesFound: {
        kinds: ['integer'],
        minimum: 0,
        maximum: 9007199254740991,
      },
      message: { ref: 'JobProgressMessage' },
      percentage: { kinds: ['number'] },
      processed: { kinds: ['integer'], minimum: 0, maximum: 9007199254740991 },
      total: { kinds: ['integer'], minimum: 0, maximum: 9007199254740991 },
    },
    held: [
      'completedItems',
      'current',
      'entitiesEmitted',
      'entitiesExpected',
      'entitiesFound',
      'message',
      'percentage',
      'processed',
      'total',
    ],
  },
  JobProgressAnalyzing: {
    kinds: ['object'],
    required: ['code'],
    members: { code: { kinds: ['string'], enum: ['analyzing'] } },
    held: ['code'],
  },
  JobProgressAnalyzingTags: {
    kinds: ['object'],
    required: ['code'],
    members: { code: { kinds: ['string'], enum: ['analyzing-tags'] } },
    held: ['code'],
  },
  JobProgressCompleteCreated: {
    kinds: ['object'],
    required: ['code', 'count', 'motivation'],
    members: {
      code: { kinds: ['string'], enum: ['complete-created'] },
      count: { kinds: ['integer'], minimum: 0, maximum: 9007199254740991 },
      motivation: { ref: 'Motivation' },
    },
    held: ['code', 'count', 'motivation'],
  },
  JobProgressCompleteGenerated: {
    kinds: ['object'],
    required: ['code', 'truncated'],
    members: {
      code: { kinds: ['string'], enum: ['complete-generated'] },
      truncated: { kinds: ['boolean'] },
    },
    held: ['code', 'truncated'],
  },
  JobProgressCreatingAnnotations: {
    kinds: ['object'],
    required: ['code', 'count'],
    members: {
      code: { kinds: ['string'], enum: ['creating-annotations'] },
      count: { kinds: ['integer'], minimum: 0, maximum: 9007199254740991 },
    },
    held: ['code', 'count'],
  },
  JobProgressCreatingResource: {
    kinds: ['object'],
    required: ['code'],
    members: { code: { kinds: ['string'], enum: ['creating-resource'] } },
    held: ['code'],
  },
  JobProgressCreatingTagAnnotations: {
    kinds: ['object'],
    required: ['code', 'count'],
    members: {
      code: { kinds: ['string'], enum: ['creating-tag-annotations'] },
      count: { kinds: ['integer'], minimum: 0, maximum: 9007199254740991 },
    },
    held: ['code', 'count'],
  },
  JobProgressDetectingEntities: {
    kinds: ['object'],
    required: ['code', 'entityType'],
    members: {
      code: { kinds: ['string'], enum: ['detecting-entities'] },
      entityType: { kinds: ['string'] },
    },
    held: ['code', 'entityType'],
  },
  JobProgressGeneratingResource: {
    kinds: ['object'],
    required: ['code'],
    members: { code: { kinds: ['string'], enum: ['generating-resource'] } },
    held: ['code'],
  },
  JobProgressLoading: {
    kinds: ['object'],
    required: ['code'],
    members: { code: { kinds: ['string'], enum: ['loading'] } },
    held: ['code'],
  },
  JobProgressMessage: {
    kinds: ['object'],
    oneOf: [
      { ref: 'JobProgressLoading' },
      { ref: 'JobProgressAnalyzing' },
      { ref: 'JobProgressAnalyzingTags' },
      { ref: 'JobProgressGeneratingResource' },
      { ref: 'JobProgressCreatingResource' },
      { ref: 'JobProgressCompleteGenerated' },
      { ref: 'JobProgressDetectingEntities' },
      { ref: 'JobProgressCreatingAnnotations' },
      { ref: 'JobProgressCreatingTagAnnotations' },
      { ref: 'JobProgressCompleteCreated' },
    ],
    discriminator: {
      property: 'code',
      mapping: {
        loading: 0,
        analyzing: 1,
        'analyzing-tags': 2,
        'generating-resource': 3,
        'creating-resource': 4,
        'complete-generated': 5,
        'detecting-entities': 6,
        'creating-annotations': 7,
        'creating-tag-annotations': 8,
        'complete-created': 9,
      },
    },
  },
  JobReached: {
    kinds: ['object'],
    members: {
      completedUnits: { kinds: ['array'], items: { kinds: ['string'] } },
      unitCursors: { kinds: ['object'], values: { ref: 'UnitCursor' } },
    },
    closed: ['completedUnits', 'unitCursors'],
  },
  JobRecord: {
    kinds: ['object'],
    required: ['job', 'events'],
    members: {
      context: { ref: 'GatheredContext' },
      events: { kinds: ['integer'], minimum: 0, maximum: 9007199254740991 },
      job: { ref: 'Job' },
      made: { ref: 'JobMade' },
    },
    closed: ['context', 'events', 'job', 'made'],
  },
  JobRegisterWorkersCommand: {
    kinds: ['object'],
    required: ['client', 'number', 'workers'],
    members: {
      _userId: { ref: 'UserId' },
      client: {
        kinds: ['string'],
        pattern: [
          {
            of: [
              [45, 45],
              [48, 57],
              [65, 90],
              [95, 95],
              [97, 122],
            ],
            min: 1,
            max: 64,
          },
        ],
      },
      number: { kinds: ['integer'], minimum: 1, maximum: 9007199254740991 },
      workers: { kinds: ['array'], maxItems: 256, items: { ref: 'JobWorker' } },
    },
    closed: ['_userId', 'client', 'number', 'workers'],
  },
  JobRegisterWorkersResult: {
    kinds: ['object'],
    required: ['response'],
    members: {
      response: {
        kinds: ['object'],
        required: ['held'],
        members: { held: { kinds: ['array'], items: { ref: 'JobHeld' } } },
        closed: ['held'],
      },
    },
    closed: ['response'],
  },
  JobReleasedPayload: {
    kinds: ['object'],
    required: ['jobId', 'jobType', 'attempt', 'holder'],
    members: {
      annotationId: { ref: 'AnnotationId' },
      attempt: { ref: 'JobAttempt' },
      holder: { ref: 'UserId' },
      instrument: {
        kinds: ['array'],
        minItems: 1,
        maxItems: 16,
        items: { ref: 'Instrument' },
      },
      jobId: { ref: 'JobId' },
      jobType: { ref: 'JobType' },
      yields: { ref: 'JobYield' },
    },
    held: [
      'annotationId',
      'attempt',
      'holder',
      'instrument',
      'jobId',
      'jobType',
      'yields',
    ],
    oneOf: [
      {
        kinds: ['object'],
        members: { jobType: { kinds: ['string'], enum: ['mark'] } },
        held: ['jobType'],
        notAll: [['yields']],
      },
      {
        kinds: ['object'],
        required: ['yields'],
        members: { jobType: { kinds: ['string'], enum: ['yield'] } },
        held: ['jobType'],
      },
    ],
  },
  JobReply: {
    kinds: ['object'],
    required: ['accepted', 'job'],
    members: { accepted: { kinds: ['boolean'] }, job: { ref: 'Job' } },
    closed: ['accepted', 'job'],
  },
  JobReportProgressCommand: {
    kinds: ['object'],
    required: ['jobId', 'attempt', 'progress'],
    members: {
      _userId: { ref: 'UserId' },
      attempt: { ref: 'JobAttempt' },
      jobId: { ref: 'JobId' },
      progress: { ref: 'JobProgress' },
    },
    closed: ['_userId', 'attempt', 'jobId', 'progress'],
  },
  JobResult: {
    kinds: ['object'],
    oneOf: [
      { ref: 'MarkJobDone' },
      { ref: 'YieldJobDone' },
      { ref: 'AnchoredTextJobDone' },
      { ref: 'JobDeclined' },
    ],
  },
  JobRule: { kinds: ['string'], enum: ['resource-text'] },
  JobRunning: {
    kinds: ['object'],
    required: [
      'status',
      'metadata',
      'params',
      'attempt',
      'holder',
      'startedAt',
      'progress',
      'heardAt',
    ],
    members: {
      attempt: { ref: 'JobAttempt' },
      cancelRequested: { ref: 'JobStopRequested' },
      heardAt: { kinds: ['string'] },
      holder: { ref: 'UserId' },
      lastAttempt: { ref: 'JobLastAttempt' },
      metadata: { ref: 'JobMetadata' },
      params: { ref: 'JobParams' },
      progress: { ref: 'JobStoredProgress' },
      startedAt: { kinds: ['string'] },
      status: { kinds: ['string'], enum: ['running'] },
      worker: { ref: 'JobWorkerId' },
    },
    closed: [
      'attempt',
      'cancelRequested',
      'heardAt',
      'holder',
      'lastAttempt',
      'metadata',
      'params',
      'progress',
      'startedAt',
      'status',
      'worker',
    ],
  },
  JobSettleCommand: {
    kinds: ['object'],
    oneOf: [
      { ref: 'CompletedJobSettleCommand' },
      { ref: 'FailedJobSettleCommand' },
      { ref: 'ReleasedJobSettleCommand' },
    ],
    discriminator: {
      property: 'outcome',
      mapping: { completed: 0, failed: 1, released: 2 },
    },
  },
  JobSettleResult: {
    kinds: ['object'],
    required: ['response'],
    members: { response: { ref: 'JobReply' } },
    closed: ['response'],
  },
  JobStatusRequest: {
    kinds: ['object'],
    required: ['jobId'],
    members: { jobId: { ref: 'JobId' } },
    held: ['jobId'],
  },
  JobStatusResult: {
    kinds: ['object'],
    required: ['response'],
    members: { response: { ref: 'Job' } },
    closed: ['response'],
  },
  JobStopRequested: {
    kinds: ['object'],
    required: ['by', 'at'],
    members: { at: { kinds: ['string'] }, by: { ref: 'UserId' } },
    closed: ['at', 'by'],
  },
  JobStoredProgress: {
    kinds: ['object'],
    oneOf: [{ ref: 'JobProgress' }, { kinds: ['object'], closed: [] }],
  },
  JobTakeCommand: {
    kinds: ['object'],
    required: ['jobId', 'lastAttempt'],
    members: {
      _userId: { ref: 'UserId' },
      instrument: {
        kinds: ['array'],
        minItems: 1,
        maxItems: 16,
        items: { ref: 'Instrument' },
      },
      jobId: { ref: 'JobId' },
      lastAttempt: {
        kinds: ['integer'],
        minimum: 0,
        maximum: 9007199254740991,
      },
    },
    closed: ['_userId', 'instrument', 'jobId', 'lastAttempt'],
  },
  JobTakeReply: {
    kinds: ['object'],
    required: ['accepted', 'job'],
    members: {
      accepted: { kinds: ['boolean'] },
      context: { ref: 'GatheredContext' },
      job: { ref: 'Job' },
      made: { ref: 'JobMade' },
    },
    closed: ['accepted', 'context', 'job', 'made'],
  },
  JobTakeResult: {
    kinds: ['object'],
    required: ['response'],
    members: { response: { ref: 'JobTakeReply' } },
    closed: ['response'],
  },
  JobType: { kinds: ['string'], enum: ['mark', 'yield'] },
  JobWorker: {
    kinds: ['object'],
    required: ['accepts'],
    members: {
      accepts: {
        kinds: ['array'],
        minItems: 1,
        maxItems: 64,
        items: { ref: 'JobFilter' },
      },
      engine: { ref: 'Engine' },
      id: { ref: 'JobWorkerId' },
      limits: { ref: 'InferenceLimits' },
    },
    closed: ['accepts', 'engine', 'id', 'limits'],
  },
  JobWorkerId: {
    kinds: ['string'],
    pattern: [
      {
        of: [
          [45, 45],
          [48, 57],
          [65, 90],
          [95, 95],
          [97, 122],
        ],
        min: 1,
        max: 64,
      },
    ],
  },
  JobWorkersOfAccount: {
    kinds: ['object'],
    required: ['account', 'registeredAt', 'workers'],
    members: {
      account: { ref: 'UserId' },
      registeredAt: { kinds: ['string'] },
      workers: { kinds: ['array'], maxItems: 256, items: { ref: 'JobWorker' } },
    },
    closed: ['account', 'registeredAt', 'workers'],
  },
  JobWorkersRecord: {
    kinds: ['object'],
    required: ['said', 'client', 'number'],
    members: {
      client: {
        kinds: ['string'],
        pattern: [
          {
            of: [
              [45, 45],
              [48, 57],
              [65, 90],
              [95, 95],
              [97, 122],
            ],
            min: 1,
            max: 64,
          },
        ],
      },
      number: { kinds: ['integer'], minimum: 1, maximum: 9007199254740991 },
      said: { ref: 'JobWorkersOfAccount' },
    },
    closed: ['client', 'number', 'said'],
  },
  JobWorkersRequest: { kinds: ['object'], closed: [] },
  JobWorkersResult: {
    kinds: ['object'],
    required: ['response'],
    members: {
      response: {
        kinds: ['object'],
        required: ['accounts'],
        members: {
          accounts: { kinds: ['array'], items: { ref: 'JobWorkersOfAccount' } },
        },
        closed: ['accounts'],
      },
    },
    closed: ['response'],
  },
  JobYield: { kinds: ['string'], enum: ['resource', 'anchored-text'] },
  KbDescription: {
    kinds: ['object'],
    required: ['name', 'domain'],
    members: {
      domain: { kinds: ['string'] },
      gitBranch: { kinds: ['string'] },
      name: { kinds: ['string'] },
    },
    held: ['domain', 'gitBranch', 'name'],
  },
  KbDid: {
    kinds: ['string'],
    pattern: [
      { of: [[100, 100]], min: 1, max: 1 },
      { of: [[105, 105]], min: 1, max: 1 },
      { of: [[100, 100]], min: 1, max: 1 },
      { of: [[58, 58]], min: 1, max: 1 },
      { of: [[119, 119]], min: 1, max: 1 },
      { of: [[101, 101]], min: 1, max: 1 },
      { of: [[98, 98]], min: 1, max: 1 },
      {
        either: [
          [
            { of: [[58, 58]], min: 1, max: 1 },
            {
              either: [
                [
                  { of: [[46, 46]], min: 0, max: 2 },
                  {
                    either: [
                      [
                        {
                          of: [
                            [45, 45],
                            [48, 57],
                            [65, 90],
                            [95, 95],
                            [97, 122],
                          ],
                          min: 1,
                          max: 1,
                        },
                      ],
                      [
                        { of: [[37, 37]], min: 1, max: 1 },
                        {
                          either: [
                            [
                              {
                                of: [
                                  [48, 49],
                                  [56, 57],
                                  [65, 70],
                                ],
                                min: 1,
                                max: 1,
                              },
                              {
                                of: [
                                  [48, 57],
                                  [65, 70],
                                ],
                                min: 1,
                                max: 1,
                              },
                            ],
                            [
                              { of: [[50, 50]], min: 1, max: 1 },
                              {
                                of: [
                                  [48, 57],
                                  [65, 67],
                                  [70, 70],
                                ],
                                min: 1,
                                max: 1,
                              },
                            ],
                            [
                              { of: [[51, 51]], min: 1, max: 1 },
                              { of: [[65, 70]], min: 1, max: 1 },
                            ],
                            [
                              { of: [[52, 52]], min: 1, max: 1 },
                              { of: [[48, 48]], min: 1, max: 1 },
                            ],
                            [
                              { of: [[53, 53]], min: 1, max: 1 },
                              { of: [[66, 69]], min: 1, max: 1 },
                            ],
                            [
                              { of: [[54, 54]], min: 1, max: 1 },
                              { of: [[48, 48]], min: 1, max: 1 },
                            ],
                            [
                              { of: [[55, 55]], min: 1, max: 1 },
                              {
                                of: [
                                  [66, 68],
                                  [70, 70],
                                ],
                                min: 1,
                                max: 1,
                              },
                            ],
                          ],
                          min: 1,
                          max: 1,
                        },
                      ],
                    ],
                    min: 1,
                    max: 1,
                  },
                ],
                [{ of: [[46, 46]], min: 3, max: 3 }],
              ],
              min: 1,
              max: 1,
            },
            {
              of: [
                [45, 46],
                [48, 57],
                [65, 90],
                [95, 95],
                [97, 122],
              ],
              min: 0,
            },
            {
              either: [
                [
                  { of: [[37, 37]], min: 1, max: 1 },
                  {
                    either: [
                      [
                        {
                          of: [
                            [48, 49],
                            [56, 57],
                            [65, 70],
                          ],
                          min: 1,
                          max: 1,
                        },
                        {
                          of: [
                            [48, 57],
                            [65, 70],
                          ],
                          min: 1,
                          max: 1,
                        },
                      ],
                      [
                        { of: [[50, 50]], min: 1, max: 1 },
                        {
                          of: [
                            [48, 57],
                            [65, 67],
                            [70, 70],
                          ],
                          min: 1,
                          max: 1,
                        },
                      ],
                      [
                        { of: [[51, 51]], min: 1, max: 1 },
                        { of: [[65, 70]], min: 1, max: 1 },
                      ],
                      [
                        { of: [[52, 52]], min: 1, max: 1 },
                        { of: [[48, 48]], min: 1, max: 1 },
                      ],
                      [
                        { of: [[53, 53]], min: 1, max: 1 },
                        { of: [[66, 69]], min: 1, max: 1 },
                      ],
                      [
                        { of: [[54, 54]], min: 1, max: 1 },
                        { of: [[48, 48]], min: 1, max: 1 },
                      ],
                      [
                        { of: [[55, 55]], min: 1, max: 1 },
                        {
                          of: [
                            [66, 68],
                            [70, 70],
                          ],
                          min: 1,
                          max: 1,
                        },
                      ],
                    ],
                    min: 1,
                    max: 1,
                  },
                  {
                    of: [
                      [45, 46],
                      [48, 57],
                      [65, 90],
                      [95, 95],
                      [97, 122],
                    ],
                    min: 0,
                  },
                ],
              ],
              min: 0,
            },
          ],
        ],
        min: 1,
      },
    ],
  },
  KbEndpoint: {
    kinds: ['object'],
    oneOf: [{ ref: 'HttpEndpoint' }, { ref: 'LocalEndpoint' }],
    discriminator: { property: 'kind', mapping: { http: 0, local: 1 } },
  },
  KbIdentity: {
    kinds: ['object'],
    required: ['name', 'domain'],
    members: {
      domain: {
        kinds: ['string'],
        pattern: [
          {
            either: [
              [
                { of: [[46, 46]], min: 0, max: 2 },
                {
                  either: [
                    [
                      {
                        of: [
                          [45, 45],
                          [48, 57],
                          [65, 90],
                          [95, 95],
                          [97, 122],
                        ],
                        min: 1,
                        max: 1,
                      },
                    ],
                    [
                      { of: [[37, 37]], min: 1, max: 1 },
                      {
                        either: [
                          [
                            {
                              of: [
                                [48, 49],
                                [56, 57],
                                [65, 70],
                              ],
                              min: 1,
                              max: 1,
                            },
                            {
                              of: [
                                [48, 57],
                                [65, 70],
                              ],
                              min: 1,
                              max: 1,
                            },
                          ],
                          [
                            { of: [[50, 50]], min: 1, max: 1 },
                            {
                              of: [
                                [48, 57],
                                [65, 67],
                                [70, 70],
                              ],
                              min: 1,
                              max: 1,
                            },
                          ],
                          [
                            { of: [[51, 51]], min: 1, max: 1 },
                            { of: [[65, 70]], min: 1, max: 1 },
                          ],
                          [
                            { of: [[52, 52]], min: 1, max: 1 },
                            { of: [[48, 48]], min: 1, max: 1 },
                          ],
                          [
                            { of: [[53, 53]], min: 1, max: 1 },
                            { of: [[66, 69]], min: 1, max: 1 },
                          ],
                          [
                            { of: [[54, 54]], min: 1, max: 1 },
                            { of: [[48, 48]], min: 1, max: 1 },
                          ],
                          [
                            { of: [[55, 55]], min: 1, max: 1 },
                            {
                              of: [
                                [66, 68],
                                [70, 70],
                              ],
                              min: 1,
                              max: 1,
                            },
                          ],
                        ],
                        min: 1,
                        max: 1,
                      },
                    ],
                  ],
                  min: 1,
                  max: 1,
                },
              ],
              [{ of: [[46, 46]], min: 3, max: 3 }],
            ],
            min: 1,
            max: 1,
          },
          {
            of: [
              [45, 46],
              [48, 57],
              [65, 90],
              [95, 95],
              [97, 122],
            ],
            min: 0,
          },
          {
            either: [
              [
                { of: [[37, 37]], min: 1, max: 1 },
                {
                  either: [
                    [
                      {
                        of: [
                          [48, 49],
                          [56, 57],
                          [65, 70],
                        ],
                        min: 1,
                        max: 1,
                      },
                      {
                        of: [
                          [48, 57],
                          [65, 70],
                        ],
                        min: 1,
                        max: 1,
                      },
                    ],
                    [
                      { of: [[50, 50]], min: 1, max: 1 },
                      {
                        of: [
                          [48, 57],
                          [65, 67],
                          [70, 70],
                        ],
                        min: 1,
                        max: 1,
                      },
                    ],
                    [
                      { of: [[51, 51]], min: 1, max: 1 },
                      { of: [[65, 70]], min: 1, max: 1 },
                    ],
                    [
                      { of: [[52, 52]], min: 1, max: 1 },
                      { of: [[48, 48]], min: 1, max: 1 },
                    ],
                    [
                      { of: [[53, 53]], min: 1, max: 1 },
                      { of: [[66, 69]], min: 1, max: 1 },
                    ],
                    [
                      { of: [[54, 54]], min: 1, max: 1 },
                      { of: [[48, 48]], min: 1, max: 1 },
                    ],
                    [
                      { of: [[55, 55]], min: 1, max: 1 },
                      {
                        of: [
                          [66, 68],
                          [70, 70],
                        ],
                        min: 1,
                        max: 1,
                      },
                    ],
                  ],
                  min: 1,
                  max: 1,
                },
                {
                  of: [
                    [45, 46],
                    [48, 57],
                    [65, 90],
                    [95, 95],
                    [97, 122],
                  ],
                  min: 0,
                },
              ],
            ],
            min: 0,
          },
          {
            either: [
              [
                { of: [[58, 58]], min: 1, max: 1 },
                {
                  either: [
                    [
                      { of: [[46, 46]], min: 0, max: 2 },
                      {
                        either: [
                          [
                            {
                              of: [
                                [45, 45],
                                [48, 57],
                                [65, 90],
                                [95, 95],
                                [97, 122],
                              ],
                              min: 1,
                              max: 1,
                            },
                          ],
                          [
                            { of: [[37, 37]], min: 1, max: 1 },
                            {
                              either: [
                                [
                                  {
                                    of: [
                                      [48, 49],
                                      [56, 57],
                                      [65, 70],
                                    ],
                                    min: 1,
                                    max: 1,
                                  },
                                  {
                                    of: [
                                      [48, 57],
                                      [65, 70],
                                    ],
                                    min: 1,
                                    max: 1,
                                  },
                                ],
                                [
                                  { of: [[50, 50]], min: 1, max: 1 },
                                  {
                                    of: [
                                      [48, 57],
                                      [65, 67],
                                      [70, 70],
                                    ],
                                    min: 1,
                                    max: 1,
                                  },
                                ],
                                [
                                  { of: [[51, 51]], min: 1, max: 1 },
                                  { of: [[65, 70]], min: 1, max: 1 },
                                ],
                                [
                                  { of: [[52, 52]], min: 1, max: 1 },
                                  { of: [[48, 48]], min: 1, max: 1 },
                                ],
                                [
                                  { of: [[53, 53]], min: 1, max: 1 },
                                  { of: [[66, 69]], min: 1, max: 1 },
                                ],
                                [
                                  { of: [[54, 54]], min: 1, max: 1 },
                                  { of: [[48, 48]], min: 1, max: 1 },
                                ],
                                [
                                  { of: [[55, 55]], min: 1, max: 1 },
                                  {
                                    of: [
                                      [66, 68],
                                      [70, 70],
                                    ],
                                    min: 1,
                                    max: 1,
                                  },
                                ],
                              ],
                              min: 1,
                              max: 1,
                            },
                          ],
                        ],
                        min: 1,
                        max: 1,
                      },
                    ],
                    [{ of: [[46, 46]], min: 3, max: 3 }],
                  ],
                  min: 1,
                  max: 1,
                },
                {
                  of: [
                    [45, 46],
                    [48, 57],
                    [65, 90],
                    [95, 95],
                    [97, 122],
                  ],
                  min: 0,
                },
                {
                  either: [
                    [
                      { of: [[37, 37]], min: 1, max: 1 },
                      {
                        either: [
                          [
                            {
                              of: [
                                [48, 49],
                                [56, 57],
                                [65, 70],
                              ],
                              min: 1,
                              max: 1,
                            },
                            {
                              of: [
                                [48, 57],
                                [65, 70],
                              ],
                              min: 1,
                              max: 1,
                            },
                          ],
                          [
                            { of: [[50, 50]], min: 1, max: 1 },
                            {
                              of: [
                                [48, 57],
                                [65, 67],
                                [70, 70],
                              ],
                              min: 1,
                              max: 1,
                            },
                          ],
                          [
                            { of: [[51, 51]], min: 1, max: 1 },
                            { of: [[65, 70]], min: 1, max: 1 },
                          ],
                          [
                            { of: [[52, 52]], min: 1, max: 1 },
                            { of: [[48, 48]], min: 1, max: 1 },
                          ],
                          [
                            { of: [[53, 53]], min: 1, max: 1 },
                            { of: [[66, 69]], min: 1, max: 1 },
                          ],
                          [
                            { of: [[54, 54]], min: 1, max: 1 },
                            { of: [[48, 48]], min: 1, max: 1 },
                          ],
                          [
                            { of: [[55, 55]], min: 1, max: 1 },
                            {
                              of: [
                                [66, 68],
                                [70, 70],
                              ],
                              min: 1,
                              max: 1,
                            },
                          ],
                        ],
                        min: 1,
                        max: 1,
                      },
                      {
                        of: [
                          [45, 46],
                          [48, 57],
                          [65, 90],
                          [95, 95],
                          [97, 122],
                        ],
                        min: 0,
                      },
                    ],
                  ],
                  min: 0,
                },
              ],
            ],
            min: 0,
          },
        ],
      },
      name: { kinds: ['string'], minLength: 1 },
    },
    closed: ['domain', 'name'],
  },
  KbIdentityConflict: {
    kinds: ['object'],
    required: ['expectedDid', 'observedDid'],
    members: { expectedDid: { ref: 'KbDid' }, observedDid: { ref: 'KbDid' } },
    closed: ['expectedDid', 'observedDid'],
  },
  KbPlacement: { kinds: ['string'], enum: ['local', 'codespace'] },
  KbRead: {
    kinds: ['object'],
    required: ['at'],
    members: { at: { kinds: ['string'] }, gitBranch: { kinds: ['string'] } },
    held: ['at', 'gitBranch'],
  },
  KbReadKind: {
    kinds: ['string'],
    enum: ['recorded', 'conflict', 'no-verdict'],
  },
  KbReadVerdict: {
    kinds: ['object'],
    oneOf: [
      {
        kinds: ['object'],
        required: ['kind'],
        members: {
          kind: {
            kinds: ['string'],
            enum: ['recorded'],
            allOf: [{ ref: 'KbReadKind' }],
          },
        },
        closed: ['kind'],
      },
      {
        kinds: ['object'],
        required: ['kind', 'observedDid', 'observedName'],
        members: {
          kind: {
            kinds: ['string'],
            enum: ['conflict'],
            allOf: [{ ref: 'KbReadKind' }],
          },
          observedDid: { ref: 'KbDid' },
          observedName: { kinds: ['string'] },
        },
        closed: ['kind', 'observedDid', 'observedName'],
      },
      {
        kinds: ['object'],
        required: ['kind'],
        members: {
          kind: {
            kinds: ['string'],
            enum: ['no-verdict'],
            allOf: [{ ref: 'KbReadKind' }],
          },
        },
        closed: ['kind'],
      },
    ],
    discriminator: {
      property: 'kind',
      mapping: { recorded: 0, conflict: 1, 'no-verdict': 2 },
    },
  },
  KbSessionStatus: {
    kinds: ['string'],
    enum: ['authenticated', 'expired', 'signed-out'],
  },
  KbTarget: {
    kinds: ['object'],
    required: ['id', 'label', 'endpoint'],
    members: {
      endpoint: { ref: 'KbEndpoint' },
      id: { kinds: ['string'] },
      label: { kinds: ['string'] },
    },
    held: ['endpoint', 'id', 'label'],
  },
  KnowledgeBase: {
    kinds: ['object'],
    allOf: [{ ref: 'KbTarget' }, { ref: 'NewKnowledgeBase' }],
  },
  KnowledgeBaseFile: {
    kinds: ['object'],
    required: ['what', 'path', 'encoding', 'writtenBy', 'change', 'required'],
    members: {
      change: { kinds: ['string'], enum: ['appended', 'writtenOver', 'never'] },
      encoding: {
        kinds: ['string'],
        enum: ['yaml', 'json', 'jsonLines', 'text', 'bytes'],
      },
      path: { kinds: ['string'], minLength: 1 },
      required: { kinds: ['boolean'] },
      shardedBy: {
        kinds: ['string'],
        enum: ['resourceId', 'conversationId', 'principalDid'],
      },
      what: {
        kinds: ['string'],
        pattern: [
          { of: [[0, 1114111]], min: 0 },
          {
            of: [
              [0, 8],
              [14, 31],
              [33, 159],
              [161, 5759],
              [5761, 8191],
              [8203, 8231],
              [8234, 8238],
              [8240, 8286],
              [8288, 12287],
              [12289, 65278],
              [65280, 1114111],
            ],
            min: 1,
            max: 1,
          },
          { of: [[0, 1114111]], min: 0 },
        ],
      },
      writtenBy: { kinds: ['string'], enum: ['archivist', 'person'] },
    },
    closed: [
      'change',
      'encoding',
      'path',
      'required',
      'schema',
      'shardedBy',
      'what',
      'writtenBy',
    ],
  },
  KnowledgeBaseStatus: {
    kinds: ['object'],
    required: [
      'name',
      'key',
      'recorded',
      'placement',
      'starting',
      'healthy',
      'services',
    ],
    members: {
      did: { ref: 'KbDid' },
      gateway: { kinds: ['string'] },
      healthy: { kinds: ['boolean'] },
      identityError: { kinds: ['string'] },
      kb: { ref: 'DiscoveredKB' },
      key: { kinds: ['string'] },
      lan: { kinds: ['string'] },
      name: { kinds: ['string'] },
      placement: { ref: 'KbPlacement' },
      recorded: { kinds: ['boolean'] },
      repo: { kinds: ['string'] },
      root: { kinds: ['string'] },
      runtime: { ref: 'Runtime' },
      secretStore: { kinds: ['string'] },
      services: { kinds: ['array'], items: { ref: 'ServiceStatus' } },
      session: { ref: 'Session' },
      siteName: { kinds: ['string'] },
      starting: { kinds: ['boolean'] },
      startsUnder: { ref: 'Runtime' },
      workload: { ref: 'WorkloadStatus' },
    },
    closed: [
      'did',
      'gateway',
      'healthy',
      'identityError',
      'kb',
      'key',
      'lan',
      'name',
      'placement',
      'recorded',
      'repo',
      'root',
      'runtime',
      'secretStore',
      'services',
      'session',
      'siteName',
      'starting',
      'startsUnder',
      'workload',
    ],
  },
  KnowledgeGraph: {
    kinds: ['object'],
    required: ['nodes', 'edges'],
    members: {
      edges: {
        kinds: ['array'],
        maxItems: 1000,
        items: {
          kinds: ['object'],
          required: ['source', 'target', 'type'],
          members: {
            bidirectional: { kinds: ['boolean'] },
            metadata: { kinds: ['object'] },
            source: { kinds: ['string'] },
            target: { kinds: ['string'] },
            type: { kinds: ['string'] },
          },
          held: ['bidirectional', 'metadata', 'source', 'target', 'type'],
        },
      },
      nodes: {
        kinds: ['array'],
        maxItems: 500,
        items: {
          kinds: ['object'],
          oneOf: [{ ref: 'GraphResourceNode' }, { ref: 'GraphAnnotationNode' }],
          discriminator: {
            property: 'type',
            mapping: { resource: 0, annotation: 1 },
          },
        },
      },
      truncated: { kinds: ['boolean'] },
    },
    held: ['edges', 'nodes', 'truncated'],
  },
  KnowledgeGraphViews: {
    kinds: ['object'],
    required: ['connections', 'citedBy', 'citedByCount', 'siblingEntityTypes'],
    members: {
      citedBy: { kinds: ['array'], items: { ref: 'GraphCiter' } },
      citedByCount: {
        kinds: ['integer'],
        minimum: 0,
        maximum: 9007199254740991,
      },
      connections: { kinds: ['array'], items: { ref: 'GraphConnection' } },
      siblingEntityTypes: { kinds: ['array'], items: { kinds: ['string'] } },
    },
    closed: ['citedBy', 'citedByCount', 'connections', 'siblingEntityTypes'],
  },
  KnowledgeIndex: {
    kinds: ['object'],
    required: ['apiVersion', 'kind', 'metadata', 'spec'],
    members: {
      apiVersion: { ref: 'StackApiVersion' },
      kind: { kinds: ['string'], enum: ['KnowledgeIndex'] },
      metadata: { ref: 'Metadata' },
      spec: {
        kinds: ['object'],
        required: [
          'knowledgeBase',
          'logLevel',
          'graph',
          'vectors',
          'embedding',
          'librarian',
          'smelter',
          'weaver',
        ],
        members: {
          embedding: {
            kinds: ['object'],
            required: ['type', 'model', 'chunking'],
            members: {
              apiKey: { ref: 'SecretRef' },
              chunking: {
                kinds: ['object'],
                required: ['chunkSize', 'overlap'],
                members: {
                  chunkSize: {
                    kinds: ['integer'],
                    minimum: 1,
                    maximum: 9007199254740991,
                  },
                  overlap: {
                    kinds: ['integer'],
                    minimum: 0,
                    maximum: 9007199254740991,
                  },
                },
                closed: ['chunkSize', 'overlap'],
              },
              endpoint: { kinds: ['string'], minLength: 1 },
              model: { kinds: ['string'], minLength: 1 },
              type: { kinds: ['string'], minLength: 1 },
            },
            closed: ['apiKey', 'chunking', 'endpoint', 'model', 'type'],
          },
          graph: {
            kinds: ['object'],
            required: ['type', 'username'],
            members: {
              external: {
                kinds: ['object'],
                required: ['uri', 'password'],
                members: {
                  password: { ref: 'SecretRef' },
                  uri: { ref: 'Neo4jUri' },
                },
                closed: ['password', 'uri'],
              },
              image: { ref: 'Image' },
              resources: { ref: 'Resources' },
              type: { kinds: ['string'], minLength: 1 },
              username: { kinds: ['string'], minLength: 1 },
            },
            closed: ['external', 'image', 'resources', 'type', 'username'],
            allOf: [{ ref: 'Runner' }],
          },
          knowledgeBase: {
            kinds: ['string'],
            pattern: [
              {
                of: [
                  [48, 57],
                  [97, 122],
                ],
                min: 1,
                max: 1,
              },
              {
                either: [
                  [
                    {
                      of: [
                        [45, 45],
                        [48, 57],
                        [97, 122],
                      ],
                      min: 0,
                    },
                    {
                      of: [
                        [48, 57],
                        [97, 122],
                      ],
                      min: 1,
                      max: 1,
                    },
                  ],
                ],
                min: 0,
                max: 1,
              },
            ],
          },
          librarian: {
            kinds: ['object'],
            required: ['image', 'resources', 'gather', 'search'],
            members: {
              gather: {
                kinds: ['object'],
                required: ['settleTimeoutMs'],
                members: {
                  settleTimeoutMs: {
                    kinds: ['integer'],
                    minimum: 1,
                    maximum: 9007199254740991,
                  },
                },
                closed: ['settleTimeoutMs'],
              },
              image: { ref: 'Image' },
              resources: { ref: 'Resources' },
              search: {
                kinds: ['object'],
                required: ['semanticFloor'],
                members: {
                  semanticFloor: { kinds: ['number'], minimum: 0, maximum: 1 },
                },
                closed: ['semanticFloor'],
              },
            },
            closed: ['gather', 'image', 'resources', 'search'],
          },
          logLevel: { ref: 'LogLevel' },
          smelter: {
            kinds: ['object'],
            required: ['image', 'resources'],
            members: {
              image: { ref: 'Image' },
              resources: { ref: 'Resources' },
            },
            closed: ['image', 'resources'],
          },
          vectors: {
            kinds: ['object'],
            required: ['type'],
            members: {
              external: {
                kinds: ['object'],
                required: ['host', 'port', 'smelterToken', 'librarianToken'],
                members: {
                  host: { kinds: ['string'], minLength: 1 },
                  librarianToken: { ref: 'SecretRef' },
                  port: { kinds: ['integer'], minimum: 1, maximum: 65535 },
                  smelterToken: { ref: 'SecretRef' },
                },
                closed: ['host', 'librarianToken', 'port', 'smelterToken'],
              },
              image: { ref: 'Image' },
              resources: { ref: 'Resources' },
              shared: { kinds: ['object'], closed: [] },
              type: { kinds: ['string'], minLength: 1 },
            },
            closed: ['external', 'image', 'resources', 'shared', 'type'],
            oneOf: [
              {
                kinds: ['object'],
                required: ['shared'],
                notAll: [['image'], ['resources'], ['external']],
              },
              {
                kinds: ['object'],
                required: ['image', 'resources'],
                notAll: [['shared'], ['external']],
              },
              {
                kinds: ['object'],
                required: ['external'],
                notAll: [['shared'], ['image'], ['resources']],
              },
            ],
          },
          weaver: {
            kinds: ['object'],
            required: ['image', 'resources'],
            members: {
              image: { ref: 'Image' },
              resources: { ref: 'Resources' },
            },
            closed: ['image', 'resources'],
          },
        },
        closed: [
          'embedding',
          'graph',
          'knowledgeBase',
          'librarian',
          'logLevel',
          'smelter',
          'vectors',
          'weaver',
        ],
      },
    },
    closed: ['apiVersion', 'kind', 'metadata', 'spec'],
  },
  LastEventIds: {
    kinds: ['object'],
    values: { ref: 'PersistedEventId' },
    names: { ref: 'ResourceId' },
  },
  LeanAxioms: {
    kinds: ['array'],
    minItems: 1,
    items: {
      kinds: ['string'],
      pattern: [
        { of: [[0, 1114111]], min: 0 },
        {
          of: [
            [0, 8],
            [14, 31],
            [33, 159],
            [161, 5759],
            [5761, 8191],
            [8203, 8231],
            [8234, 8238],
            [8240, 8286],
            [8288, 12287],
            [12289, 65278],
            [65280, 1114111],
          ],
          min: 1,
          max: 1,
        },
        { of: [[0, 1114111]], min: 0 },
      ],
    },
  },
  LibrarianConfig: {
    kinds: ['object'],
    required: [
      'kb',
      'gatewayUrl',
      'identity',
      'archivist',
      'graph',
      'vectors',
      'embedding',
      'matcher',
      'gatherer',
      'modelCatalogue',
      'gather',
      'search',
      'port',
      'logLevel',
      'logFormat',
    ],
    members: {
      archivist: { ref: 'ServiceAddress' },
      embedding: { ref: 'EmbeddingConfig' },
      gatewayUrl: { kinds: ['string'], minLength: 1 },
      gather: {
        kinds: ['object'],
        required: ['settleTimeoutMs'],
        members: {
          settleTimeoutMs: {
            kinds: ['integer'],
            minimum: 1,
            maximum: 9007199254740991,
          },
        },
        closed: ['settleTimeoutMs'],
      },
      gatherer: { ref: 'LibrarianEngineConfig' },
      graph: { ref: 'GraphConfig' },
      identity: { ref: 'ServiceIdentity' },
      kb: { ref: 'KbIdentity' },
      logFormat: { ref: 'LogFormat' },
      logLevel: { ref: 'LogLevel' },
      matcher: { ref: 'LibrarianEngineConfig' },
      modelCatalogue: { kinds: ['string'], minLength: 1 },
      port: { kinds: ['integer'], minimum: 1, maximum: 65535 },
      search: {
        kinds: ['object'],
        required: ['semanticFloor'],
        members: {
          semanticFloor: { kinds: ['number'], minimum: 0, maximum: 1 },
        },
        closed: ['semanticFloor'],
      },
      vectors: { ref: 'VectorsConfig' },
    },
    closed: [
      'archivist',
      'embedding',
      'gatewayUrl',
      'gather',
      'gatherer',
      'graph',
      'identity',
      'kb',
      'logFormat',
      'logLevel',
      'matcher',
      'modelCatalogue',
      'port',
      'search',
      'vectors',
    ],
  },
  LibrarianEngineConfig: {
    kinds: ['object'],
    required: ['engine', 'baseUrl'],
    members: {
      apiKeyEnv: { kinds: ['string'], minLength: 1 },
      baseUrl: { kinds: ['string'], minLength: 1 },
      engine: { ref: 'Engine' },
    },
    closed: ['apiKeyEnv', 'baseUrl', 'engine'],
  },
  LibrarianHealth: {
    kinds: ['object'],
    required: ['status', 'kb', 'actors', 'stream', 'stores', 'models'],
    members: {
      actors: {
        kinds: ['array'],
        minItems: 2,
        items: { kinds: ['string'], enum: ['matcher', 'gatherer'] },
      },
      kb: { ref: 'KbDid' },
      models: {
        kinds: ['object'],
        required: ['embedding', 'matcher', 'gatherer'],
        members: {
          embedding: { ref: 'LibrarianModelAsked' },
          gatherer: { ref: 'LibrarianModelAsked' },
          matcher: { ref: 'LibrarianModelAsked' },
        },
        closed: ['embedding', 'gatherer', 'matcher'],
      },
      status: { kinds: ['string'], enum: ['ok'] },
      stores: {
        kinds: ['object'],
        required: ['graph', 'vectors'],
        members: {
          graph: { ref: 'LibrarianStoreAsked' },
          vectors: { ref: 'LibrarianStoreAsked' },
        },
        closed: ['graph', 'vectors'],
      },
      stream: { ref: 'ConnectionState' },
    },
    closed: ['actors', 'kb', 'models', 'status', 'stores', 'stream'],
  },
  LibrarianModelAsked: {
    kinds: ['string'],
    enum: ['unasked', 'answered', 'failed'],
  },
  LibrarianPromptScore: {
    kinds: ['object'],
    required: ['candidate', 'score'],
    members: { candidate: { kinds: ['number'] }, score: { kinds: ['number'] } },
    closed: ['candidate', 'score'],
  },
  LibrarianPromptSuggestion: {
    kinds: ['object'],
    required: ['suggestion'],
    members: { suggestion: { kinds: ['string'] } },
    closed: ['suggestion'],
  },
  LibrarianStoreAsked: { kinds: ['string'], enum: ['answered', 'failed'] },
  LimitRefusal: {
    kinds: ['object'],
    allOf: [
      { ref: 'ErrorResponse' },
      {
        kinds: ['object'],
        required: ['code'],
        members: {
          code: {
            kinds: ['string'],
            enum: [
              'streams',
              'emit-rate',
              'unanswered-requests',
              'capacity',
              'refusal-rate',
            ],
          },
        },
        held: ['code'],
      },
    ],
  },
  LinkingJobParams: {
    kinds: ['object'],
    required: ['motivation', 'entityTypes'],
    members: {
      entityTypes: {
        kinds: ['array'],
        minItems: 1,
        items: { kinds: ['string'] },
      },
      includeDescriptiveReferences: { kinds: ['boolean'] },
      language: { kinds: ['string'] },
      motivation: { kinds: ['string'], enum: ['linking'] },
      sourceLanguage: { kinds: ['string'] },
    },
    closed: [
      'entityTypes',
      'includeDescriptiveReferences',
      'language',
      'motivation',
      'sourceLanguage',
    ],
  },
  ListConversationsResponse: {
    kinds: ['object'],
    required: ['conversations', 'total', 'offset', 'limit'],
    members: {
      conversations: {
        kinds: ['array'],
        items: { ref: 'ConversationSummary' },
      },
      limit: { kinds: ['integer'], minimum: 1, maximum: 9007199254740991 },
      offset: { kinds: ['integer'], minimum: 0, maximum: 9007199254740991 },
      total: { kinds: ['integer'], minimum: 0, maximum: 9007199254740991 },
    },
    held: ['conversations', 'limit', 'offset', 'total'],
  },
  ListResourcesResponse: {
    kinds: ['object'],
    required: ['resources', 'total', 'offset', 'limit'],
    members: {
      limit: { kinds: ['integer'], minimum: 1, maximum: 9007199254740991 },
      offset: { kinds: ['integer'], minimum: 0, maximum: 9007199254740991 },
      resources: { kinds: ['array'], items: { ref: 'ResourceDescriptor' } },
      total: { kinds: ['integer'], minimum: 0, maximum: 9007199254740991 },
    },
    held: ['limit', 'offset', 'resources', 'total'],
  },
  LocalEndpoint: {
    kinds: ['object'],
    required: ['kind', 'kbId'],
    members: {
      kbId: { kinds: ['string'] },
      kind: { kinds: ['string'], enum: ['local'] },
    },
    held: ['kbId', 'kind'],
  },
  LocalRoot: {
    kinds: ['object'],
    required: ['placement', 'path', 'present', 'registered', 'recorded'],
    members: {
      config: { kinds: ['string'] },
      configs: { kinds: ['array'], items: { kinds: ['string'] } },
      current: { kinds: ['string'], enum: ['cwd', 'xynolog-root'] },
      did: { ref: 'KbDid' },
      identityError: { kinds: ['string'] },
      lastUsed: { kinds: ['string'] },
      path: { kinds: ['string'] },
      placement: { kinds: ['string'], enum: ['local'] },
      present: { kinds: ['boolean'] },
      recorded: { kinds: ['boolean'] },
      registered: { kinds: ['boolean'] },
      siteName: { kinds: ['string'] },
    },
    closed: [
      'config',
      'configs',
      'current',
      'did',
      'identityError',
      'lastUsed',
      'path',
      'placement',
      'present',
      'recorded',
      'registered',
      'siteName',
    ],
  },
  LocalTarget: {
    kinds: ['object'],
    required: ['kind', 'root'],
    members: {
      kind: { kinds: ['string'], enum: ['local'] },
      root: { kinds: ['string'], minLength: 1 },
    },
    closed: ['kind', 'root'],
  },
  LogFormat: { kinds: ['string'], enum: ['json', 'simple'] },
  LogLevel: {
    kinds: ['string'],
    enum: ['error', 'warn', 'info', 'http', 'debug'],
  },
  LogRecord: {
    kinds: ['object'],
    required: ['requestId', 'service', 'stream', 'line', 'receivedAt'],
    members: {
      line: { kinds: ['string'] },
      receivedAt: { kinds: ['string'], minLength: 1 },
      requestId: { ref: 'RequestId' },
      service: { ref: 'ServiceRole' },
      stream: { ref: 'OutputStream' },
      worker: { ref: 'WorkerName' },
    },
    closed: ['line', 'receivedAt', 'requestId', 'service', 'stream', 'worker'],
  },
  LogsFollowParams: {
    kinds: ['object'],
    required: ['apiVersion'],
    members: {
      apiVersion: { ref: 'ApiVersion' },
      runtime: { ref: 'Runtime' },
      service: { kinds: ['string'], minLength: 1 },
      target: { ref: 'Target' },
      worker: { ref: 'WorkerName' },
    },
    closed: ['apiVersion', 'runtime', 'service', 'target', 'worker'],
  },
  LogsFollowResult: {
    kinds: ['object'],
    required: ['services'],
    members: { services: { kinds: ['array'], items: { ref: 'ServiceRole' } } },
    closed: ['services'],
  },
  MachineWorker: {
    kinds: ['object'],
    required: ['name', 'definedBy', 'knowledgeBases'],
    members: {
      definedBy: { kinds: ['string'], enum: ['machine', 'knowledge-base'] },
      knowledgeBases: {
        kinds: ['array'],
        items: { ref: 'WorkerKnowledgeBase' },
      },
      name: { ref: 'WorkerName' },
    },
    closed: ['definedBy', 'knowledgeBases', 'name'],
  },
  MadeAs: {
    kinds: ['string'],
    enum: ['message', 'instructions', 'tool-definitions'],
  },
  MarkAnnotationRequest: {
    kinds: ['object'],
    required: ['target', 'motivation'],
    members: {
      attempt: { ref: 'JobAttempt' },
      body: { ref: 'AnnotationBodies' },
      jobId: { ref: 'JobId' },
      motivation: { ref: 'Motivation' },
      target: { ref: 'AnnotationTarget' },
    },
    closed: ['attempt', 'body', 'jobId', 'motivation', 'target'],
  },
  MarkArchiveCommand: {
    kinds: ['object'],
    required: ['resourceId'],
    members: {
      _userId: { ref: 'UserId' },
      instrument: {
        kinds: ['array'],
        minItems: 1,
        maxItems: 16,
        items: { ref: 'Instrument' },
      },
      resourceId: { ref: 'ResourceId' },
    },
    held: ['_userId', 'instrument', 'resourceId'],
  },
  MarkCommitCommand: {
    kinds: ['object'],
    required: ['resourceId', 'annotations'],
    members: {
      _userId: { ref: 'UserId' },
      annotations: { kinds: ['array'], items: { ref: 'Annotation' } },
      attempt: { ref: 'JobAttempt' },
      instrument: {
        kinds: ['array'],
        minItems: 1,
        maxItems: 16,
        items: { ref: 'Instrument' },
      },
      jobId: { ref: 'JobId' },
      resourceId: { ref: 'ResourceId' },
    },
    held: [
      '_userId',
      'annotations',
      'attempt',
      'instrument',
      'jobId',
      'resourceId',
    ],
  },
  MarkCommitOk: {
    kinds: ['object'],
    required: ['response'],
    members: {
      response: {
        kinds: ['object'],
        required: ['persisted', 'annotationIds'],
        members: {
          annotationIds: { kinds: ['array'], items: { ref: 'AnnotationId' } },
          persisted: {
            kinds: ['integer'],
            minimum: 0,
            maximum: 9007199254740991,
          },
        },
        held: ['annotationIds', 'persisted'],
      },
    },
    held: ['response'],
  },
  MarkCreateOk: {
    kinds: ['object'],
    required: ['response'],
    members: { response: { ref: 'MarkCreateOkResponse' } },
    held: ['response'],
  },
  MarkCreateOkResponse: {
    kinds: ['object'],
    required: ['annotationId'],
    members: { annotationId: { ref: 'AnnotationId' } },
    held: ['annotationId'],
  },
  MarkCreateRequest: {
    kinds: ['object'],
    required: ['resourceId', 'request'],
    members: {
      attempt: { ref: 'JobAttempt' },
      instrument: {
        kinds: ['array'],
        minItems: 1,
        maxItems: 16,
        items: { ref: 'Instrument' },
      },
      jobId: { ref: 'JobId' },
      request: { ref: 'CreateAnnotationRequest' },
      resourceId: { ref: 'ResourceId' },
    },
    held: ['attempt', 'instrument', 'jobId', 'request', 'resourceId'],
  },
  MarkDeleteCommand: {
    kinds: ['object'],
    required: ['annotationId'],
    members: {
      _userId: { ref: 'UserId' },
      annotationId: { ref: 'AnnotationId' },
      instrument: {
        kinds: ['array'],
        minItems: 1,
        maxItems: 16,
        items: { ref: 'Instrument' },
      },
      resourceId: { ref: 'ResourceId' },
    },
    held: ['_userId', 'annotationId', 'instrument', 'resourceId'],
  },
  MarkDeleteOk: {
    kinds: ['object'],
    required: ['response'],
    members: {
      response: {
        kinds: ['object'],
        required: ['annotationId'],
        members: { annotationId: { ref: 'AnnotationId' } },
        held: ['annotationId'],
      },
    },
    held: ['response'],
  },
  MarkJobDescription: {
    kinds: ['object'],
    required: ['jobType', 'resourceId', 'params'],
    members: {
      jobType: { kinds: ['string'], enum: ['mark'] },
      params: { ref: 'MarkJobParams' },
      resourceId: { ref: 'ResourceId' },
    },
    closed: ['jobType', 'params', 'resourceId'],
  },
  MarkJobDone: {
    kinds: ['object'],
    required: ['found'],
    members: {
      byCategory: {
        kinds: ['object'],
        values: { kinds: ['integer'], minimum: 0, maximum: 9007199254740991 },
      },
      errors: { kinds: ['integer'], minimum: 1, maximum: 9007199254740991 },
      found: { kinds: ['integer'], minimum: 0, maximum: 9007199254740991 },
      uncheckedPieces: {
        kinds: ['integer'],
        minimum: 1,
        maximum: 9007199254740991,
      },
      underReportedPieces: {
        kinds: ['integer'],
        minimum: 0,
        maximum: 9007199254740991,
      },
    },
    closed: [
      'byCategory',
      'errors',
      'found',
      'uncheckedPieces',
      'underReportedPieces',
    ],
  },
  MarkJobFilter: {
    kinds: ['object'],
    required: ['jobType', 'params'],
    members: {
      jobType: { kinds: ['string'], enum: ['mark'] },
      params: {
        kinds: ['object'],
        required: ['motivation'],
        members: { motivation: { ref: 'Motivation' } },
        closed: ['motivation'],
      },
    },
    closed: ['jobType', 'params'],
  },
  MarkJobParams: {
    kinds: ['object'],
    oneOf: [
      { ref: 'HighlightingJobParams' },
      { ref: 'CommentingJobParams' },
      { ref: 'AssessingJobParams' },
      { ref: 'LinkingJobParams' },
      { ref: 'TaggingJobParams' },
    ],
    discriminator: {
      property: 'motivation',
      mapping: {
        highlighting: 0,
        commenting: 1,
        assessing: 2,
        linking: 3,
        tagging: 4,
      },
    },
  },
  MarkJobResult: {
    kinds: ['object'],
    oneOf: [{ ref: 'MarkJobDone' }, { ref: 'JobDeclined' }],
  },
  MarkNameConversationCommand: {
    kinds: ['object'],
    required: ['conversationId', 'name'],
    members: {
      _userId: { ref: 'UserId' },
      conversationId: { ref: 'ConversationId' },
      instrument: {
        kinds: ['array'],
        minItems: 1,
        maxItems: 16,
        items: { ref: 'Instrument' },
      },
      name: { kinds: ['string'], minLength: 1 },
    },
    held: ['_userId', 'conversationId', 'instrument', 'name'],
  },
  MarkRequestedEvent: {
    kinds: ['object'],
    required: ['source', 'selector', 'motivation'],
    members: {
      motivation: { ref: 'Motivation' },
      selector: { ref: 'AnnotationSelector' },
      source: { ref: 'ResourceId' },
    },
    held: ['motivation', 'selector', 'source'],
  },
  MarkSubmitEvent: {
    kinds: ['object'],
    required: ['source', 'motivation', 'selector'],
    members: {
      body: { ref: 'AnnotationBodies' },
      motivation: { ref: 'Motivation' },
      selector: { ref: 'AnnotationSelector' },
      source: { ref: 'ResourceId' },
    },
    held: ['body', 'motivation', 'selector', 'source'],
  },
  MarkUnarchiveCommand: {
    kinds: ['object'],
    required: ['resourceId'],
    members: {
      _userId: { ref: 'UserId' },
      instrument: {
        kinds: ['array'],
        minItems: 1,
        maxItems: 16,
        items: { ref: 'Instrument' },
      },
      resourceId: { ref: 'ResourceId' },
    },
    held: ['_userId', 'instrument', 'resourceId'],
  },
  MarkUpdateBodyCommand: {
    kinds: ['object'],
    required: ['annotationId', 'resourceId', 'operations'],
    members: {
      _userId: { ref: 'UserId' },
      annotationId: { ref: 'AnnotationId' },
      operations: { kinds: ['array'], items: { ref: 'BodyOperation' } },
      resourceId: { ref: 'ResourceId' },
    },
    held: ['_userId', 'annotationId', 'operations', 'resourceId'],
  },
  MarkUpdateEntityTypesCommand: {
    kinds: ['object'],
    required: ['resourceId', 'currentEntityTypes', 'updatedEntityTypes'],
    members: {
      _userId: { ref: 'UserId' },
      currentEntityTypes: { kinds: ['array'], items: { kinds: ['string'] } },
      instrument: {
        kinds: ['array'],
        minItems: 1,
        maxItems: 16,
        items: { ref: 'Instrument' },
      },
      resourceId: { ref: 'ResourceId' },
      updatedEntityTypes: { kinds: ['array'], items: { kinds: ['string'] } },
    },
    held: [
      '_userId',
      'currentEntityTypes',
      'instrument',
      'resourceId',
      'updatedEntityTypes',
    ],
  },
  MatchQuality: {
    kinds: ['string'],
    enum: ['normalized', 'case-insensitive', 'fuzzy'],
  },
  MatchResourcesRequest: {
    kinds: ['object'],
    required: ['search'],
    members: {
      archived: { kinds: ['boolean'] },
      entityType: { kinds: ['string'] },
      limit: { kinds: ['integer'], minimum: 1, maximum: 200 },
      offset: { kinds: ['integer'], minimum: 0, maximum: 9007199254740991 },
      search: { kinds: ['string'] },
    },
    held: ['archived', 'entityType', 'limit', 'offset', 'search'],
  },
  MatchResourcesResponse: {
    kinds: ['object'],
    required: ['resources', 'total', 'offset', 'limit', 'matchKind'],
    members: {
      limit: { kinds: ['integer'], minimum: 1, maximum: 9007199254740991 },
      matchKind: { kinds: ['string'], enum: ['lexical', 'semantic'] },
      offset: { kinds: ['integer'], minimum: 0, maximum: 9007199254740991 },
      resources: { kinds: ['array'], items: { ref: 'ResourceDescriptor' } },
      total: { kinds: ['integer'], minimum: 0, maximum: 9007199254740991 },
    },
    held: ['limit', 'matchKind', 'offset', 'resources', 'total'],
  },
  MatchResourcesResult: {
    kinds: ['object'],
    required: ['response'],
    members: { response: { ref: 'MatchResourcesResponse' } },
    held: ['response'],
  },
  MatchSearchFailed: {
    kinds: ['object'],
    allOf: [
      { ref: 'CommandError' },
      {
        kinds: ['object'],
        required: ['referenceId'],
        members: { referenceId: { ref: 'AnnotationId' } },
        held: ['referenceId'],
      },
    ],
  },
  MatchSearchOptions: {
    kinds: ['object'],
    members: {
      limit: { kinds: ['integer'], minimum: 1, maximum: 200 },
      useSemanticScoring: { kinds: ['boolean'] },
    },
    closed: ['limit', 'useSemanticScoring'],
  },
  MatchSearchRequest: {
    kinds: ['object'],
    required: ['resourceId', 'referenceId', 'context'],
    members: {
      context: { ref: 'GatheredContext' },
      limit: { kinds: ['integer'], minimum: 1, maximum: 200 },
      referenceId: { ref: 'AnnotationId' },
      resourceId: { ref: 'ResourceId' },
      useSemanticScoring: { kinds: ['boolean'] },
    },
    held: [
      'context',
      'limit',
      'referenceId',
      'resourceId',
      'useSemanticScoring',
    ],
  },
  MatchSearchResult: {
    kinds: ['object'],
    required: ['referenceId', 'response'],
    members: {
      referenceId: { ref: 'AnnotationId' },
      response: { kinds: ['array'], items: { ref: 'ScoredResource' } },
    },
    held: ['referenceId', 'response'],
  },
  McpTools: {
    kinds: ['object'],
    required: ['$comment', 'kb', 'tools', 'leftOut'],
    members: {
      $comment: {
        kinds: ['string'],
        pattern: [
          { of: [[0, 1114111]], min: 0 },
          {
            of: [
              [0, 8],
              [14, 31],
              [33, 159],
              [161, 5759],
              [5761, 8191],
              [8203, 8231],
              [8234, 8238],
              [8240, 8286],
              [8288, 12287],
              [12289, 65278],
              [65280, 1114111],
            ],
            min: 1,
            max: 1,
          },
          { of: [[0, 1114111]], min: 0 },
        ],
      },
      leftOut: {
        kinds: ['object'],
        values: {
          kinds: ['string'],
          pattern: [
            { of: [[0, 1114111]], min: 0 },
            {
              of: [
                [0, 8],
                [14, 31],
                [33, 159],
                [161, 5759],
                [5761, 8191],
                [8203, 8231],
                [8234, 8238],
                [8240, 8286],
                [8288, 12287],
                [12289, 65278],
                [65280, 1114111],
              ],
              min: 1,
              max: 1,
            },
            { of: [[0, 1114111]], min: 0 },
          ],
        },
        names: {
          kinds: ['string'],
          pattern: [
            { of: [[97, 122]], min: 1, max: 1 },
            {
              of: [
                [65, 90],
                [97, 122],
              ],
              min: 0,
            },
            { of: [[46, 46]], min: 1, max: 1 },
            { of: [[97, 122]], min: 1, max: 1 },
            {
              of: [
                [65, 90],
                [97, 122],
              ],
              min: 0,
            },
          ],
        },
      },
      tools: {
        kinds: ['array'],
        minItems: 1,
        items: {
          kinds: ['object'],
          required: ['name', 'title', 'description', 'calls', 'arguments'],
          members: {
            arguments: {
              kinds: ['array'],
              items: {
                kinds: ['object'],
                oneOf: [
                  {
                    kinds: ['object'],
                    required: ['from', 'member'],
                    members: {
                      from: {
                        kinds: ['string'],
                        pattern: [
                          { of: [[65, 90]], min: 1, max: 1 },
                          {
                            of: [
                              [48, 57],
                              [65, 90],
                              [97, 122],
                            ],
                            min: 0,
                          },
                        ],
                      },
                      member: {
                        kinds: ['string'],
                        pattern: [
                          {
                            of: [
                              [36, 36],
                              [64, 90],
                              [97, 122],
                            ],
                            min: 1,
                            max: 1,
                          },
                          {
                            of: [
                              [48, 57],
                              [65, 90],
                              [97, 122],
                            ],
                            min: 0,
                          },
                        ],
                      },
                      optional: {
                        kinds: ['string'],
                        pattern: [
                          { of: [[0, 1114111]], min: 0 },
                          {
                            of: [
                              [0, 8],
                              [14, 31],
                              [33, 159],
                              [161, 5759],
                              [5761, 8191],
                              [8203, 8231],
                              [8234, 8238],
                              [8240, 8286],
                              [8288, 12287],
                              [12289, 65278],
                              [65280, 1114111],
                            ],
                            min: 1,
                            max: 1,
                          },
                          { of: [[0, 1114111]], min: 0 },
                        ],
                      },
                    },
                    closed: ['from', 'member', 'optional'],
                  },
                  {
                    kinds: ['object'],
                    required: ['name', 'required', 'schema'],
                    members: {
                      name: {
                        kinds: ['string'],
                        pattern: [
                          { of: [[97, 122]], min: 1, max: 1 },
                          {
                            of: [
                              [65, 90],
                              [97, 122],
                            ],
                            min: 0,
                          },
                        ],
                      },
                      required: { kinds: ['boolean'] },
                      schema: {
                        kinds: ['string'],
                        pattern: [
                          { of: [[65, 90]], min: 1, max: 1 },
                          {
                            of: [
                              [48, 57],
                              [65, 90],
                              [97, 122],
                            ],
                            min: 0,
                          },
                        ],
                      },
                    },
                    closed: ['name', 'required', 'schema'],
                  },
                  {
                    kinds: ['object'],
                    required: ['name', 'required', 'listOf'],
                    members: {
                      listOf: {
                        kinds: ['object', 'string'],
                        oneOf: [
                          { kinds: ['string'] },
                          {
                            kinds: ['object'],
                            required: ['from', 'member'],
                            members: {
                              from: {
                                kinds: ['string'],
                                pattern: [
                                  { of: [[65, 90]], min: 1, max: 1 },
                                  {
                                    of: [
                                      [48, 57],
                                      [65, 90],
                                      [97, 122],
                                    ],
                                    min: 0,
                                  },
                                ],
                              },
                              member: {
                                kinds: ['string'],
                                pattern: [
                                  {
                                    of: [
                                      [36, 36],
                                      [64, 90],
                                      [97, 122],
                                    ],
                                    min: 1,
                                    max: 1,
                                  },
                                  {
                                    of: [
                                      [48, 57],
                                      [65, 90],
                                      [97, 122],
                                    ],
                                    min: 0,
                                  },
                                ],
                              },
                            },
                            closed: ['from', 'member'],
                          },
                        ],
                      },
                      name: {
                        kinds: ['string'],
                        pattern: [
                          { of: [[97, 122]], min: 1, max: 1 },
                          {
                            of: [
                              [65, 90],
                              [97, 122],
                            ],
                            min: 0,
                          },
                        ],
                      },
                      required: { kinds: ['boolean'] },
                    },
                    closed: ['listOf', 'name', 'required'],
                  },
                  {
                    kinds: ['object'],
                    required: ['name', 'required', 'own'],
                    members: {
                      name: {
                        kinds: ['string'],
                        pattern: [
                          { of: [[97, 122]], min: 1, max: 1 },
                          {
                            of: [
                              [65, 90],
                              [97, 122],
                            ],
                            min: 0,
                          },
                        ],
                      },
                      required: { kinds: ['boolean'] },
                    },
                    closed: ['name', 'own', 'required'],
                  },
                ],
              },
            },
            calls: {
              kinds: ['array'],
              items: {
                kinds: ['string'],
                pattern: [
                  { of: [[97, 122]], min: 1, max: 1 },
                  {
                    of: [
                      [65, 90],
                      [97, 122],
                    ],
                    min: 0,
                  },
                  { of: [[46, 46]], min: 1, max: 1 },
                  { of: [[97, 122]], min: 1, max: 1 },
                  {
                    of: [
                      [65, 90],
                      [97, 122],
                    ],
                    min: 0,
                  },
                ],
              },
            },
            description: {
              kinds: ['string'],
              pattern: [
                { of: [[0, 1114111]], min: 0 },
                {
                  of: [
                    [0, 8],
                    [14, 31],
                    [33, 159],
                    [161, 5759],
                    [5761, 8191],
                    [8203, 8231],
                    [8234, 8238],
                    [8240, 8286],
                    [8288, 12287],
                    [12289, 65278],
                    [65280, 1114111],
                  ],
                  min: 1,
                  max: 1,
                },
                { of: [[0, 1114111]], min: 0 },
              ],
            },
            destructive: { kinds: ['boolean'], enum: [true] },
            name: {
              kinds: ['string'],
              pattern: [
                { of: [[97, 122]], min: 1, max: 1 },
                {
                  of: [
                    [95, 95],
                    [97, 122],
                  ],
                  min: 0,
                },
                { of: [[97, 122]], min: 1, max: 1 },
              ],
            },
            readOnly: { kinds: ['boolean'], enum: [true] },
            result: {
              kinds: ['object'],
              oneOf: [
                {
                  kinds: ['object'],
                  required: ['component'],
                  members: {
                    component: {
                      kinds: ['string'],
                      pattern: [
                        { of: [[65, 90]], min: 1, max: 1 },
                        {
                          of: [
                            [48, 57],
                            [65, 90],
                            [97, 122],
                          ],
                          min: 0,
                        },
                      ],
                    },
                  },
                  closed: ['component'],
                },
                {
                  kinds: ['object'],
                  required: ['members'],
                  members: {
                    members: {
                      kinds: ['object'],
                      values: {
                        kinds: ['object'],
                        oneOf: [
                          {
                            kinds: ['object'],
                            required: ['from', 'member', 'required'],
                            members: {
                              from: {
                                kinds: ['string'],
                                pattern: [
                                  { of: [[65, 90]], min: 1, max: 1 },
                                  {
                                    of: [
                                      [48, 57],
                                      [65, 90],
                                      [97, 122],
                                    ],
                                    min: 0,
                                  },
                                ],
                              },
                              member: {
                                kinds: ['string'],
                                pattern: [
                                  {
                                    of: [
                                      [36, 36],
                                      [64, 90],
                                      [97, 122],
                                    ],
                                    min: 1,
                                    max: 1,
                                  },
                                  {
                                    of: [
                                      [48, 57],
                                      [65, 90],
                                      [97, 122],
                                    ],
                                    min: 0,
                                  },
                                ],
                              },
                              required: { kinds: ['boolean'] },
                            },
                            closed: ['from', 'member', 'required'],
                          },
                          {
                            kinds: ['object'],
                            required: ['required', 'schema'],
                            members: {
                              required: { kinds: ['boolean'] },
                              schema: {
                                kinds: ['string'],
                                pattern: [
                                  { of: [[65, 90]], min: 1, max: 1 },
                                  {
                                    of: [
                                      [48, 57],
                                      [65, 90],
                                      [97, 122],
                                    ],
                                    min: 0,
                                  },
                                ],
                              },
                            },
                            closed: ['required', 'schema'],
                          },
                          {
                            kinds: ['object'],
                            required: ['required', 'listOf'],
                            members: {
                              listOf: {
                                kinds: ['object', 'string'],
                                oneOf: [
                                  { kinds: ['string'] },
                                  {
                                    kinds: ['object'],
                                    required: ['from', 'member'],
                                    members: {
                                      from: {
                                        kinds: ['string'],
                                        pattern: [
                                          { of: [[65, 90]], min: 1, max: 1 },
                                          {
                                            of: [
                                              [48, 57],
                                              [65, 90],
                                              [97, 122],
                                            ],
                                            min: 0,
                                          },
                                        ],
                                      },
                                      member: {
                                        kinds: ['string'],
                                        pattern: [
                                          {
                                            of: [
                                              [36, 36],
                                              [64, 90],
                                              [97, 122],
                                            ],
                                            min: 1,
                                            max: 1,
                                          },
                                          {
                                            of: [
                                              [48, 57],
                                              [65, 90],
                                              [97, 122],
                                            ],
                                            min: 0,
                                          },
                                        ],
                                      },
                                    },
                                    closed: ['from', 'member'],
                                  },
                                ],
                              },
                              required: { kinds: ['boolean'] },
                            },
                            closed: ['listOf', 'required'],
                          },
                          {
                            kinds: ['object'],
                            required: ['required', 'own'],
                            members: { required: { kinds: ['boolean'] } },
                            closed: ['own', 'required'],
                          },
                        ],
                      },
                      names: {
                        kinds: ['string'],
                        pattern: [
                          { of: [[97, 122]], min: 1, max: 1 },
                          {
                            of: [
                              [65, 90],
                              [97, 122],
                            ],
                            min: 0,
                          },
                        ],
                      },
                    },
                  },
                  closed: ['members'],
                },
              ],
            },
            title: {
              kinds: ['string'],
              pattern: [
                { of: [[0, 1114111]], min: 0 },
                {
                  of: [
                    [0, 8],
                    [14, 31],
                    [33, 159],
                    [161, 5759],
                    [5761, 8191],
                    [8203, 8231],
                    [8234, 8238],
                    [8240, 8286],
                    [8288, 12287],
                    [12289, 65278],
                    [65280, 1114111],
                  ],
                  min: 1,
                  max: 1,
                },
                { of: [[0, 1114111]], min: 0 },
              ],
            },
          },
          closed: [
            'arguments',
            'calls',
            'description',
            'destructive',
            'name',
            'readOnly',
            'result',
            'title',
          ],
        },
      },
    },
    closed: ['$comment', 'kb', 'leftOut', 'tools'],
  },
  MediaTokenRequest: {
    kinds: ['object'],
    required: ['resourceId', 'checksum'],
    members: {
      checksum: {
        kinds: ['string'],
        pattern: [
          {
            of: [
              [48, 57],
              [97, 102],
            ],
            min: 64,
            max: 64,
          },
        ],
      },
      resourceId: { ref: 'ResourceId' },
    },
    held: ['checksum', 'resourceId'],
  },
  MediaTokenResponse: {
    kinds: ['object'],
    required: ['token', 'expiresInSeconds'],
    members: {
      expiresInSeconds: {
        kinds: ['integer'],
        minimum: 1,
        maximum: 9007199254740991,
      },
      token: { kinds: ['string'] },
    },
    held: ['expiresInSeconds', 'token'],
  },
  MediaTypesRegistry: {
    kinds: ['object'],
    required: [
      '$comment',
      'render',
      'anchoring',
      'textSource',
      'extensionAliases',
      'mediaTypes',
    ],
    members: {
      $comment: {
        kinds: ['string'],
        pattern: [
          { of: [[0, 1114111]], min: 0 },
          {
            of: [
              [0, 8],
              [14, 31],
              [33, 159],
              [161, 5759],
              [5761, 8191],
              [8203, 8231],
              [8234, 8238],
              [8240, 8286],
              [8288, 12287],
              [12289, 65278],
              [65280, 1114111],
            ],
            min: 1,
            max: 1,
          },
          { of: [[0, 1114111]], min: 0 },
        ],
      },
      anchoring: {
        kinds: ['array'],
        minItems: 1,
        items: {
          kinds: ['string'],
          pattern: [
            { of: [[97, 122]], min: 1, max: 1 },
            {
              of: [
                [45, 45],
                [97, 122],
              ],
              min: 0,
            },
          ],
        },
      },
      extensionAliases: {
        kinds: ['object'],
        values: {
          kinds: ['string'],
          pattern: [
            { of: [[46, 46]], min: 1, max: 1 },
            {
              of: [
                [48, 57],
                [97, 122],
              ],
              min: 1,
            },
          ],
        },
      },
      mediaTypes: {
        kinds: ['array'],
        minItems: 1,
        items: {
          kinds: ['object'],
          required: [
            'mediaType',
            'extension',
            'label',
            'render',
            'anchoring',
            'textSource',
            'authorable',
            'uploadable',
            'generatable',
          ],
          members: {
            anchoring: {
              kinds: ['string'],
              pattern: [
                { of: [[0, 1114111]], min: 0 },
                {
                  of: [
                    [0, 8],
                    [14, 31],
                    [33, 159],
                    [161, 5759],
                    [5761, 8191],
                    [8203, 8231],
                    [8234, 8238],
                    [8240, 8286],
                    [8288, 12287],
                    [12289, 65278],
                    [65280, 1114111],
                  ],
                  min: 1,
                  max: 1,
                },
                { of: [[0, 1114111]], min: 0 },
              ],
            },
            authorable: { kinds: ['boolean'] },
            extension: {
              kinds: ['string'],
              pattern: [
                { of: [[46, 46]], min: 1, max: 1 },
                {
                  of: [
                    [48, 57],
                    [97, 122],
                  ],
                  min: 1,
                },
              ],
            },
            generatable: { kinds: ['boolean'] },
            label: {
              kinds: ['string'],
              pattern: [
                { of: [[0, 1114111]], min: 0 },
                {
                  of: [
                    [0, 8],
                    [14, 31],
                    [33, 159],
                    [161, 5759],
                    [5761, 8191],
                    [8203, 8231],
                    [8234, 8238],
                    [8240, 8286],
                    [8288, 12287],
                    [12289, 65278],
                    [65280, 1114111],
                  ],
                  min: 1,
                  max: 1,
                },
                { of: [[0, 1114111]], min: 0 },
              ],
            },
            mediaType: { ref: 'SupportedMediaType' },
            render: {
              kinds: ['string'],
              pattern: [
                { of: [[0, 1114111]], min: 0 },
                {
                  of: [
                    [0, 8],
                    [14, 31],
                    [33, 159],
                    [161, 5759],
                    [5761, 8191],
                    [8203, 8231],
                    [8234, 8238],
                    [8240, 8286],
                    [8288, 12287],
                    [12289, 65278],
                    [65280, 1114111],
                  ],
                  min: 1,
                  max: 1,
                },
                { of: [[0, 1114111]], min: 0 },
              ],
            },
            textSource: {
              kinds: ['string'],
              pattern: [
                { of: [[0, 1114111]], min: 0 },
                {
                  of: [
                    [0, 8],
                    [14, 31],
                    [33, 159],
                    [161, 5759],
                    [5761, 8191],
                    [8203, 8231],
                    [8234, 8238],
                    [8240, 8286],
                    [8288, 12287],
                    [12289, 65278],
                    [65280, 1114111],
                  ],
                  min: 1,
                  max: 1,
                },
                { of: [[0, 1114111]], min: 0 },
              ],
            },
            uploadable: { kinds: ['boolean'] },
          },
          closed: [
            'anchoring',
            'authorable',
            'extension',
            'generatable',
            'label',
            'mediaType',
            'render',
            'textSource',
            'uploadable',
          ],
        },
      },
      render: {
        kinds: ['array'],
        minItems: 1,
        items: {
          kinds: ['string'],
          pattern: [
            { of: [[97, 122]], min: 1, max: 1 },
            {
              of: [
                [45, 45],
                [97, 122],
              ],
              min: 0,
            },
          ],
        },
      },
      textSource: {
        kinds: ['array'],
        minItems: 1,
        items: {
          kinds: ['string'],
          pattern: [
            { of: [[97, 122]], min: 1, max: 1 },
            {
              of: [
                [45, 45],
                [97, 122],
              ],
              min: 0,
            },
          ],
        },
      },
    },
    closed: [
      '$comment',
      'anchoring',
      'extensionAliases',
      'mediaTypes',
      'render',
      'textSource',
    ],
  },
  MediaUrl: {
    kinds: ['object'],
    required: ['url', 'expiresInSeconds'],
    members: {
      expiresInSeconds: {
        kinds: ['integer'],
        minimum: 1,
        maximum: 9007199254740991,
      },
      url: { kinds: ['string'] },
    },
    closed: ['expiresInSeconds', 'url'],
  },
  MemoryGraphConfig: {
    kinds: ['object'],
    required: ['type'],
    members: { type: { kinds: ['string'], enum: ['memory'] } },
    closed: ['type'],
  },
  MemoryLimit: {
    kinds: ['string'],
    pattern: [
      { of: [[49, 57]], min: 1, max: 1 },
      { of: [[48, 57]], min: 0 },
      {
        of: [
          [71, 71],
          [77, 77],
        ],
        min: 1,
        max: 1,
      },
    ],
  },
  MemoryVectorsConfig: {
    kinds: ['object'],
    required: ['type'],
    members: { type: { kinds: ['string'], enum: ['memory'] } },
    closed: ['type'],
  },
  MessageUpload: {
    kinds: ['object'],
    required: ['name', 'file', 'format'],
    members: {
      file: { ref: 'Binary' },
      format: { kinds: ['string'] },
      instrument: { kinds: ['string'] },
      name: { kinds: ['string'], minLength: 1 },
      priorTurnId: { ref: 'TurnId' },
      runId: { ref: 'RunId' },
    },
    held: ['file', 'format', 'instrument', 'name', 'priorTurnId', 'runId'],
  },
  Metadata: {
    kinds: ['object'],
    required: ['name'],
    members: {
      annotations: { kinds: ['object'], values: { kinds: ['string'] } },
      labels: { kinds: ['object'], values: { kinds: ['string'] } },
      name: {
        kinds: ['string'],
        pattern: [
          {
            of: [
              [48, 57],
              [97, 122],
            ],
            min: 1,
            max: 1,
          },
          {
            either: [
              [
                {
                  of: [
                    [45, 45],
                    [48, 57],
                    [97, 122],
                  ],
                  min: 0,
                },
                {
                  of: [
                    [48, 57],
                    [97, 122],
                  ],
                  min: 1,
                  max: 1,
                },
              ],
            ],
            min: 0,
            max: 1,
          },
        ],
        maxLength: 63,
      },
      namespace: {
        kinds: ['string'],
        pattern: [
          {
            of: [
              [48, 57],
              [97, 122],
            ],
            min: 1,
            max: 1,
          },
          {
            either: [
              [
                {
                  of: [
                    [45, 45],
                    [48, 57],
                    [97, 122],
                  ],
                  min: 0,
                },
                {
                  of: [
                    [48, 57],
                    [97, 122],
                  ],
                  min: 1,
                  max: 1,
                },
              ],
            ],
            min: 0,
            max: 1,
          },
        ],
        maxLength: 63,
      },
    },
    closed: ['annotations', 'labels', 'name', 'namespace'],
  },
  Motivation: {
    kinds: ['string'],
    enum: ['assessing', 'commenting', 'highlighting', 'linking', 'tagging'],
  },
  Neo4jGraphConfig: {
    kinds: ['object'],
    required: ['type', 'uri', 'username', 'passwordEnv', 'database'],
    members: {
      database: { kinds: ['string'], minLength: 1 },
      passwordEnv: { kinds: ['string'], minLength: 1 },
      type: { kinds: ['string'], enum: ['neo4j'] },
      uri: { ref: 'Neo4jUri' },
      username: { kinds: ['string'], minLength: 1 },
    },
    closed: ['database', 'passwordEnv', 'type', 'uri', 'username'],
  },
  Neo4jUri: {
    kinds: ['string'],
    pattern: [
      {
        either: [
          [
            { of: [[98, 98]], min: 1, max: 1 },
            { of: [[111, 111]], min: 1, max: 1 },
            { of: [[108, 108]], min: 1, max: 1 },
            { of: [[116, 116]], min: 1, max: 1 },
          ],
          [
            { of: [[98, 98]], min: 1, max: 1 },
            { of: [[111, 111]], min: 1, max: 1 },
            { of: [[108, 108]], min: 1, max: 1 },
            { of: [[116, 116]], min: 1, max: 1 },
            { of: [[43, 43]], min: 1, max: 1 },
            { of: [[115, 115]], min: 1, max: 1 },
          ],
          [
            { of: [[104, 104]], min: 1, max: 1 },
            { of: [[116, 116]], min: 1, max: 1 },
            { of: [[116, 116]], min: 1, max: 1 },
            { of: [[112, 112]], min: 1, max: 1 },
          ],
          [
            { of: [[104, 104]], min: 1, max: 1 },
            { of: [[116, 116]], min: 1, max: 1 },
            { of: [[116, 116]], min: 1, max: 1 },
            { of: [[112, 112]], min: 1, max: 1 },
            { of: [[115, 115]], min: 1, max: 1 },
          ],
        ],
        min: 1,
        max: 1,
      },
      { of: [[58, 58]], min: 1, max: 1 },
      { of: [[47, 47]], min: 1, max: 1 },
      { of: [[47, 47]], min: 1, max: 1 },
      {
        of: [
          [0, 8],
          [14, 31],
          [33, 159],
          [161, 5759],
          [5761, 8191],
          [8203, 8231],
          [8234, 8238],
          [8240, 8286],
          [8288, 12287],
          [12289, 65278],
          [65280, 1114111],
        ],
        min: 1,
      },
    ],
  },
  NewKnowledgeBase: {
    kinds: ['object'],
    required: ['label', 'endpoint', 'did'],
    members: {
      did: { ref: 'KbDid' },
      endpoint: { ref: 'KbEndpoint' },
      label: { kinds: ['string'] },
      lastRead: { ref: 'KbRead' },
    },
    held: ['did', 'endpoint', 'label', 'lastRead'],
  },
  OcrConfidence: {
    kinds: ['object'],
    required: ['mean', 'lowConfidenceWords', 'totalWords'],
    members: {
      lowConfidenceWords: {
        kinds: ['integer'],
        minimum: 0,
        maximum: 9007199254740991,
      },
      mean: { kinds: ['number'] },
      totalWords: { kinds: ['integer'], minimum: 0, maximum: 9007199254740991 },
    },
    held: ['lowConfidenceWords', 'mean', 'totalWords'],
  },
  OllamaEmbeddingConfig: {
    kinds: ['object'],
    required: ['type', 'model', 'baseUrl'],
    members: {
      baseUrl: { kinds: ['string'], minLength: 1 },
      model: { kinds: ['string'], minLength: 1 },
      type: { kinds: ['string'], enum: ['ollama'] },
    },
    closed: ['baseUrl', 'model', 'type'],
  },
  OneOrMoreAgents: {
    kinds: ['object', 'array'],
    oneOf: [
      { ref: 'Agent' },
      { kinds: ['array'], minItems: 1, items: { ref: 'Agent' } },
    ],
  },
  OneOrMoreStrings: {
    kinds: ['array', 'string'],
    oneOf: [
      { kinds: ['string'] },
      { kinds: ['array'], minItems: 1, items: { kinds: ['string'] } },
    ],
  },
  OneOrMoreUris: {
    kinds: ['array', 'string'],
    oneOf: [
      { kinds: ['string'] },
      { kinds: ['array'], minItems: 1, items: { kinds: ['string'] } },
    ],
  },
  OpenResource: {
    kinds: ['object'],
    required: ['id', 'name', 'openedAt', 'order'],
    members: {
      id: { ref: 'ResourceId' },
      mediaType: { kinds: ['string'] },
      name: { kinds: ['string'] },
      openedAt: { kinds: ['integer'], minimum: 0, maximum: 9007199254740991 },
      order: { kinds: ['integer'], minimum: 0, maximum: 9007199254740991 },
      storageUri: { kinds: ['string'] },
    },
    held: ['id', 'mediaType', 'name', 'openedAt', 'order', 'storageUri'],
  },
  OperationName: {
    kinds: ['string'],
    enum: [
      'bind:update-body',
      'browse:resource-requested',
      'browse:resources-requested',
      'browse:annotation-requested',
      'browse:annotation-history-requested',
      'browse:events-requested',
      'browse:entity-types-requested',
      'browse:tag-schemas-requested',
      'browse:engines-requested',
      'browse:profiles-requested',
      'browse:kb-requested',
      'browse:directory-requested',
      'browse:conversations-requested',
      'frame:add-entity-type',
      'frame:add-tag-schema',
      'gather:requested',
      'gather:resource-requested',
      'gather:summary-requested',
      'gather:referenced-by-requested',
      'gather:limits-requested',
      'job:create',
      'job:ask',
      'job:status-requested',
      'job:list-requested',
      'job:take',
      'job:claim',
      'job:settle',
      'job:cancel-requested',
      'job:register-workers',
      'job:workers-requested',
      'job:append',
      'conversation:start-run',
      'conversation:call-tools',
      'conversation:return-tool',
      'conversation:end-run',
      'mark:create-request',
      'mark:commit',
      'mark:delete',
      'mark:archive',
      'mark:unarchive',
      'mark:update-entity-types',
      'mark:name-conversation',
      'match:search-requested',
      'match:resources-requested',
      'match:limits-requested',
      'weave:rebuild',
      'yield:create',
      'yield:clone-persist',
      'yield:update',
      'yield:clone-create',
      'yield:clone-resource-requested',
      'yield:clone-token-requested',
      'yield:add-turn',
    ],
  },
  OriginLearned: { kinds: ['string'], enum: ['given', 'read', 'stated'] },
  OutputStream: { kinds: ['string'], enum: ['stdout', 'stderr'] },
  PageAnchoredText: {
    kinds: ['object'],
    oneOf: [
      { ref: 'PageAnchoredTextExtracted' },
      { ref: 'PageAnchoredTextDeclined' },
    ],
  },
  PageAnchoredTextDeclined: {
    kinds: ['object'],
    required: ['declined'],
    members: { declined: { ref: 'ExtractionDeclinedReason' } },
    closed: ['declined'],
  },
  PageAnchoredTextExtracted: {
    kinds: ['object'],
    required: ['text', 'lines', 'method'],
    members: {
      lines: {
        kinds: ['array'],
        items: {
          kinds: ['object'],
          required: ['p', 'y', 'h', 'words'],
          members: {
            h: { kinds: ['number'] },
            p: { kinds: ['integer'], minimum: 1, maximum: 9007199254740991 },
            words: {
              kinds: ['array'],
              items: {
                kinds: ['array'],
                minItems: 4,
                maxItems: 4,
                items: { kinds: ['number'] },
              },
            },
            y: { kinds: ['number'] },
          },
          closed: ['h', 'p', 'words', 'y'],
        },
      },
      method: { ref: 'ExtractionMethod' },
      ocrConfidence: { ref: 'OcrConfidence' },
      pdfClass: { ref: 'PdfClass' },
      text: { kinds: ['string'] },
      unreadPages: {
        kinds: ['array'],
        items: { kinds: ['integer'], minimum: 1, maximum: 9007199254740991 },
      },
    },
    closed: [
      'lines',
      'method',
      'ocrConfidence',
      'pdfClass',
      'text',
      'unreadPages',
    ],
  },
  PathHole: {
    kinds: ['object'],
    required: ['name', 'what', 'schema'],
    members: {
      name: {
        kinds: ['string'],
        pattern: [
          { of: [[97, 122]], min: 1, max: 1 },
          {
            of: [
              [65, 90],
              [97, 122],
            ],
            min: 0,
          },
        ],
      },
      what: {
        kinds: ['string'],
        pattern: [
          { of: [[0, 1114111]], min: 0 },
          {
            of: [
              [0, 8],
              [14, 31],
              [33, 159],
              [161, 5759],
              [5761, 8191],
              [8203, 8231],
              [8234, 8238],
              [8240, 8286],
              [8288, 12287],
              [12289, 65278],
              [65280, 1114111],
            ],
            min: 1,
            max: 1,
          },
          { of: [[0, 1114111]], min: 0 },
        ],
      },
    },
    closed: ['name', 'schema', 'what'],
  },
  PdfClass: { kinds: ['string'], enum: ['A', 'B', 'C', 'D', 'E', 'F', 'G'] },
  PdfCoordinate: {
    kinds: ['object'],
    required: ['page', 'x', 'y', 'width', 'height'],
    members: {
      height: { kinds: ['number'] },
      page: { kinds: ['integer'], minimum: 1, maximum: 9007199254740991 },
      width: { kinds: ['number'] },
      x: { kinds: ['number'] },
      y: { kinds: ['number'] },
    },
    closed: ['height', 'page', 'width', 'x', 'y'],
  },
  PdfTextItem: {
    kinds: ['object'],
    required: ['start', 'end', 'page', 'x', 'y', 'width', 'height'],
    members: {
      end: { kinds: ['integer'], minimum: 0, maximum: 9007199254740991 },
      height: { kinds: ['number'] },
      page: { kinds: ['integer'], minimum: 1, maximum: 9007199254740991 },
      start: { kinds: ['integer'], minimum: 0, maximum: 9007199254740991 },
      width: { kinds: ['number'] },
      x: { kinds: ['number'] },
      y: { kinds: ['number'] },
    },
    held: ['end', 'height', 'page', 'start', 'width', 'x', 'y'],
  },
  PendingAnnotation: {
    kinds: ['object'],
    required: ['selector', 'motivation'],
    members: {
      motivation: { ref: 'Motivation' },
      selector: { ref: 'AnnotationSelector' },
    },
    closed: ['motivation', 'selector'],
  },
  PendingAuthorization: {
    kinds: ['object'],
    required: ['state', 'verifier', 'redirectUri', 'target', 'issuer'],
    members: {
      expectedDid: { ref: 'KbDid' },
      expectedName: { kinds: ['string'] },
      issuer: {
        kinds: ['object'],
        required: ['issuer', 'authorization', 'token'],
        members: {
          authorization: { kinds: ['string'] },
          device: { kinds: ['string'] },
          issuer: { kinds: ['string'] },
          revocation: { kinds: ['string'] },
          token: { kinds: ['string'] },
        },
        held: ['authorization', 'device', 'issuer', 'revocation', 'token'],
      },
      kbId: { kinds: ['string'] },
      redirectUri: { kinds: ['string'] },
      state: { kinds: ['string'] },
      target: { ref: 'HttpEndpoint' },
      verifier: { kinds: ['string'] },
    },
    held: [
      'expectedDid',
      'expectedName',
      'issuer',
      'kbId',
      'redirectUri',
      'state',
      'target',
      'verifier',
    ],
  },
  PermissionDenied: {
    kinds: ['object'],
    required: ['detail'],
    members: { detail: { kinds: ['string', 'null'] } },
    closed: ['detail'],
  },
  PersistedEventId: {
    kinds: ['string'],
    pattern: [
      { of: [[112, 112]], min: 1, max: 1 },
      { of: [[45, 45]], min: 1, max: 1 },
      {
        of: [
          [0, 9],
          [11, 12],
          [14, 8231],
          [8234, 1114111],
        ],
        min: 1,
      },
      { of: [[45, 45]], min: 1, max: 1 },
      { of: [[48, 57]], min: 1 },
    ],
  },
  PrincipalDid: {
    kinds: ['string'],
    pattern: [
      { of: [[100, 100]], min: 1, max: 1 },
      { of: [[105, 105]], min: 1, max: 1 },
      { of: [[100, 100]], min: 1, max: 1 },
      { of: [[58, 58]], min: 1, max: 1 },
      { of: [[119, 119]], min: 1, max: 1 },
      { of: [[101, 101]], min: 1, max: 1 },
      { of: [[98, 98]], min: 1, max: 1 },
      {
        either: [
          [
            { of: [[58, 58]], min: 1, max: 1 },
            {
              either: [
                [
                  { of: [[46, 46]], min: 0, max: 2 },
                  {
                    either: [
                      [
                        {
                          of: [
                            [45, 45],
                            [48, 57],
                            [65, 90],
                            [95, 95],
                            [97, 122],
                          ],
                          min: 1,
                          max: 1,
                        },
                      ],
                      [
                        { of: [[37, 37]], min: 1, max: 1 },
                        {
                          either: [
                            [
                              {
                                of: [
                                  [48, 49],
                                  [56, 57],
                                  [65, 70],
                                ],
                                min: 1,
                                max: 1,
                              },
                              {
                                of: [
                                  [48, 57],
                                  [65, 70],
                                ],
                                min: 1,
                                max: 1,
                              },
                            ],
                            [
                              { of: [[50, 50]], min: 1, max: 1 },
                              {
                                of: [
                                  [48, 57],
                                  [65, 67],
                                  [70, 70],
                                ],
                                min: 1,
                                max: 1,
                              },
                            ],
                            [
                              { of: [[51, 51]], min: 1, max: 1 },
                              { of: [[65, 70]], min: 1, max: 1 },
                            ],
                            [
                              { of: [[52, 52]], min: 1, max: 1 },
                              { of: [[48, 48]], min: 1, max: 1 },
                            ],
                            [
                              { of: [[53, 53]], min: 1, max: 1 },
                              { of: [[66, 69]], min: 1, max: 1 },
                            ],
                            [
                              { of: [[54, 54]], min: 1, max: 1 },
                              { of: [[48, 48]], min: 1, max: 1 },
                            ],
                            [
                              { of: [[55, 55]], min: 1, max: 1 },
                              {
                                of: [
                                  [66, 68],
                                  [70, 70],
                                ],
                                min: 1,
                                max: 1,
                              },
                            ],
                          ],
                          min: 1,
                          max: 1,
                        },
                      ],
                    ],
                    min: 1,
                    max: 1,
                  },
                ],
                [{ of: [[46, 46]], min: 3, max: 3 }],
              ],
              min: 1,
              max: 1,
            },
            {
              of: [
                [45, 46],
                [48, 57],
                [65, 90],
                [95, 95],
                [97, 122],
              ],
              min: 0,
            },
            {
              either: [
                [
                  { of: [[37, 37]], min: 1, max: 1 },
                  {
                    either: [
                      [
                        {
                          of: [
                            [48, 49],
                            [56, 57],
                            [65, 70],
                          ],
                          min: 1,
                          max: 1,
                        },
                        {
                          of: [
                            [48, 57],
                            [65, 70],
                          ],
                          min: 1,
                          max: 1,
                        },
                      ],
                      [
                        { of: [[50, 50]], min: 1, max: 1 },
                        {
                          of: [
                            [48, 57],
                            [65, 67],
                            [70, 70],
                          ],
                          min: 1,
                          max: 1,
                        },
                      ],
                      [
                        { of: [[51, 51]], min: 1, max: 1 },
                        { of: [[65, 70]], min: 1, max: 1 },
                      ],
                      [
                        { of: [[52, 52]], min: 1, max: 1 },
                        { of: [[48, 48]], min: 1, max: 1 },
                      ],
                      [
                        { of: [[53, 53]], min: 1, max: 1 },
                        { of: [[66, 69]], min: 1, max: 1 },
                      ],
                      [
                        { of: [[54, 54]], min: 1, max: 1 },
                        { of: [[48, 48]], min: 1, max: 1 },
                      ],
                      [
                        { of: [[55, 55]], min: 1, max: 1 },
                        {
                          of: [
                            [66, 68],
                            [70, 70],
                          ],
                          min: 1,
                          max: 1,
                        },
                      ],
                    ],
                    min: 1,
                    max: 1,
                  },
                  {
                    of: [
                      [45, 46],
                      [48, 57],
                      [65, 90],
                      [95, 95],
                      [97, 122],
                    ],
                    min: 0,
                  },
                ],
              ],
              min: 0,
            },
          ],
        ],
        min: 1,
      },
      { of: [[58, 58]], min: 1, max: 1 },
      {
        either: [
          [
            { of: [[117, 117]], min: 1, max: 1 },
            { of: [[115, 115]], min: 1, max: 1 },
            { of: [[101, 101]], min: 1, max: 1 },
            { of: [[114, 114]], min: 1, max: 1 },
            { of: [[115, 115]], min: 1, max: 1 },
          ],
          [
            { of: [[97, 97]], min: 1, max: 1 },
            { of: [[103, 103]], min: 1, max: 1 },
            { of: [[101, 101]], min: 1, max: 1 },
            { of: [[110, 110]], min: 1, max: 1 },
            { of: [[116, 116]], min: 1, max: 1 },
            { of: [[115, 115]], min: 1, max: 1 },
          ],
        ],
        min: 1,
        max: 1,
      },
      { of: [[58, 58]], min: 1, max: 1 },
      {
        either: [
          [
            {
              of: [
                [33, 33],
                [39, 42],
                [45, 46],
                [48, 57],
                [65, 90],
                [95, 95],
                [97, 122],
                [126, 126],
              ],
              min: 1,
              max: 1,
            },
          ],
          [
            { of: [[37, 37]], min: 1, max: 1 },
            {
              either: [
                [
                  {
                    of: [
                      [48, 49],
                      [56, 57],
                      [65, 70],
                    ],
                    min: 1,
                    max: 1,
                  },
                  {
                    of: [
                      [48, 57],
                      [65, 70],
                    ],
                    min: 1,
                    max: 1,
                  },
                ],
                [
                  { of: [[50, 50]], min: 1, max: 1 },
                  {
                    of: [
                      [48, 48],
                      [50, 54],
                      [66, 67],
                      [70, 70],
                    ],
                    min: 1,
                    max: 1,
                  },
                ],
                [
                  { of: [[51, 51]], min: 1, max: 1 },
                  { of: [[65, 70]], min: 1, max: 1 },
                ],
                [
                  { of: [[52, 52]], min: 1, max: 1 },
                  { of: [[48, 48]], min: 1, max: 1 },
                ],
                [
                  { of: [[53, 53]], min: 1, max: 1 },
                  { of: [[66, 69]], min: 1, max: 1 },
                ],
                [
                  { of: [[54, 54]], min: 1, max: 1 },
                  { of: [[48, 48]], min: 1, max: 1 },
                ],
                [
                  { of: [[55, 55]], min: 1, max: 1 },
                  {
                    of: [
                      [66, 68],
                      [70, 70],
                    ],
                    min: 1,
                    max: 1,
                  },
                ],
              ],
              min: 1,
              max: 1,
            },
          ],
        ],
        min: 1,
        max: 1,
      },
      {
        of: [
          [33, 33],
          [39, 42],
          [45, 46],
          [48, 57],
          [65, 90],
          [95, 95],
          [97, 122],
          [126, 126],
        ],
        min: 0,
      },
      {
        either: [
          [
            { of: [[37, 37]], min: 1, max: 1 },
            {
              either: [
                [
                  {
                    of: [
                      [48, 49],
                      [56, 57],
                      [65, 70],
                    ],
                    min: 1,
                    max: 1,
                  },
                  {
                    of: [
                      [48, 57],
                      [65, 70],
                    ],
                    min: 1,
                    max: 1,
                  },
                ],
                [
                  { of: [[50, 50]], min: 1, max: 1 },
                  {
                    of: [
                      [48, 48],
                      [50, 54],
                      [66, 67],
                      [70, 70],
                    ],
                    min: 1,
                    max: 1,
                  },
                ],
                [
                  { of: [[51, 51]], min: 1, max: 1 },
                  { of: [[65, 70]], min: 1, max: 1 },
                ],
                [
                  { of: [[52, 52]], min: 1, max: 1 },
                  { of: [[48, 48]], min: 1, max: 1 },
                ],
                [
                  { of: [[53, 53]], min: 1, max: 1 },
                  { of: [[66, 69]], min: 1, max: 1 },
                ],
                [
                  { of: [[54, 54]], min: 1, max: 1 },
                  { of: [[48, 48]], min: 1, max: 1 },
                ],
                [
                  { of: [[55, 55]], min: 1, max: 1 },
                  {
                    of: [
                      [66, 68],
                      [70, 70],
                    ],
                    min: 1,
                    max: 1,
                  },
                ],
              ],
              min: 1,
              max: 1,
            },
            {
              of: [
                [33, 33],
                [39, 42],
                [45, 46],
                [48, 57],
                [65, 90],
                [95, 95],
                [97, 122],
                [126, 126],
              ],
              min: 0,
            },
          ],
        ],
        min: 0,
      },
    ],
  },
  PrincipalProfileCommand: {
    kinds: ['object'],
    required: ['name'],
    members: { _userId: { ref: 'UserId' }, name: { kinds: ['string'] } },
    held: ['_userId', 'name'],
  },
  PrincipalProfiledPayload: {
    kinds: ['object'],
    required: ['name'],
    members: { name: { kinds: ['string'] } },
    held: ['name'],
  },
  PrincipalsRoles: {
    kinds: ['object'],
    required: ['$comment', 'rolesClaim', 'roles', 'kindClaim', 'agentKind'],
    members: {
      $comment: {
        kinds: ['string'],
        pattern: [
          { of: [[0, 1114111]], min: 0 },
          {
            of: [
              [0, 8],
              [14, 31],
              [33, 159],
              [161, 5759],
              [5761, 8191],
              [8203, 8231],
              [8234, 8238],
              [8240, 8286],
              [8288, 12287],
              [12289, 65278],
              [65280, 1114111],
            ],
            min: 1,
            max: 1,
          },
          { of: [[0, 1114111]], min: 0 },
        ],
      },
      agentKind: { kinds: ['string'], minLength: 1 },
      kindClaim: { kinds: ['string'], minLength: 1 },
      roles: {
        kinds: ['array'],
        minItems: 1,
        items: {
          kinds: ['object'],
          required: ['role', 'docs'],
          members: {
            docs: { kinds: ['string'], minLength: 1 },
            role: {
              kinds: ['string'],
              pattern: [
                { of: [[97, 122]], min: 1 },
                {
                  either: [
                    [
                      { of: [[45, 45]], min: 1, max: 1 },
                      { of: [[97, 122]], min: 1 },
                    ],
                  ],
                  min: 0,
                },
              ],
            },
          },
          closed: ['docs', 'role'],
        },
      },
      rolesClaim: { kinds: ['string'], minLength: 1 },
    },
    closed: ['$comment', 'agentKind', 'kindClaim', 'roles', 'rolesClaim'],
  },
  Profile: {
    kinds: ['object'],
    required: ['name', 'since'],
    members: { name: { kinds: ['string'] }, since: { kinds: ['string'] } },
    closed: ['name', 'since'],
  },
  ProfilesProjection: {
    kinds: ['object'],
    required: ['profiles'],
    members: { profiles: { kinds: ['object'], values: { ref: 'Profile' } } },
    closed: ['profiles'],
  },
  Progress: {
    kinds: ['object'],
    required: ['requestId', 'kind', 'text'],
    members: {
      kind: {
        kinds: ['string'],
        enum: [
          'log',
          'note',
          'ok',
          'warn',
          'fail',
          'banner',
          'section',
          'stamp',
          'command',
          'output',
        ],
      },
      requestId: { ref: 'RequestId' },
      text: { kinds: ['string'] },
    },
    closed: ['kind', 'requestId', 'text'],
  },
  ProjectConfig: {
    kinds: ['object'],
    required: ['project', 'git', 'site'],
    members: {
      git: {
        kinds: ['object'],
        required: ['sync'],
        members: { sync: { kinds: ['boolean'] } },
        closed: ['sync'],
      },
      project: {
        kinds: ['object'],
        required: ['name'],
        members: {
          name: { kinds: ['string'], minLength: 1 },
          version: { kinds: ['string'], minLength: 1 },
        },
        closed: ['name', 'version'],
      },
      site: {
        kinds: ['object'],
        required: ['domain', 'siteName'],
        members: {
          domain: {
            kinds: ['string'],
            pattern: [
              {
                either: [
                  [
                    { of: [[46, 46]], min: 0, max: 2 },
                    {
                      either: [
                        [
                          {
                            of: [
                              [45, 45],
                              [48, 57],
                              [65, 90],
                              [95, 95],
                              [97, 122],
                            ],
                            min: 1,
                            max: 1,
                          },
                        ],
                        [
                          { of: [[37, 37]], min: 1, max: 1 },
                          {
                            either: [
                              [
                                {
                                  of: [
                                    [48, 49],
                                    [56, 57],
                                    [65, 70],
                                  ],
                                  min: 1,
                                  max: 1,
                                },
                                {
                                  of: [
                                    [48, 57],
                                    [65, 70],
                                  ],
                                  min: 1,
                                  max: 1,
                                },
                              ],
                              [
                                { of: [[50, 50]], min: 1, max: 1 },
                                {
                                  of: [
                                    [48, 57],
                                    [65, 67],
                                    [70, 70],
                                  ],
                                  min: 1,
                                  max: 1,
                                },
                              ],
                              [
                                { of: [[51, 51]], min: 1, max: 1 },
                                { of: [[65, 70]], min: 1, max: 1 },
                              ],
                              [
                                { of: [[52, 52]], min: 1, max: 1 },
                                { of: [[48, 48]], min: 1, max: 1 },
                              ],
                              [
                                { of: [[53, 53]], min: 1, max: 1 },
                                { of: [[66, 69]], min: 1, max: 1 },
                              ],
                              [
                                { of: [[54, 54]], min: 1, max: 1 },
                                { of: [[48, 48]], min: 1, max: 1 },
                              ],
                              [
                                { of: [[55, 55]], min: 1, max: 1 },
                                {
                                  of: [
                                    [66, 68],
                                    [70, 70],
                                  ],
                                  min: 1,
                                  max: 1,
                                },
                              ],
                            ],
                            min: 1,
                            max: 1,
                          },
                        ],
                      ],
                      min: 1,
                      max: 1,
                    },
                  ],
                  [{ of: [[46, 46]], min: 3, max: 3 }],
                ],
                min: 1,
                max: 1,
              },
              {
                of: [
                  [45, 46],
                  [48, 57],
                  [65, 90],
                  [95, 95],
                  [97, 122],
                ],
                min: 0,
              },
              {
                either: [
                  [
                    { of: [[37, 37]], min: 1, max: 1 },
                    {
                      either: [
                        [
                          {
                            of: [
                              [48, 49],
                              [56, 57],
                              [65, 70],
                            ],
                            min: 1,
                            max: 1,
                          },
                          {
                            of: [
                              [48, 57],
                              [65, 70],
                            ],
                            min: 1,
                            max: 1,
                          },
                        ],
                        [
                          { of: [[50, 50]], min: 1, max: 1 },
                          {
                            of: [
                              [48, 57],
                              [65, 67],
                              [70, 70],
                            ],
                            min: 1,
                            max: 1,
                          },
                        ],
                        [
                          { of: [[51, 51]], min: 1, max: 1 },
                          { of: [[65, 70]], min: 1, max: 1 },
                        ],
                        [
                          { of: [[52, 52]], min: 1, max: 1 },
                          { of: [[48, 48]], min: 1, max: 1 },
                        ],
                        [
                          { of: [[53, 53]], min: 1, max: 1 },
                          { of: [[66, 69]], min: 1, max: 1 },
                        ],
                        [
                          { of: [[54, 54]], min: 1, max: 1 },
                          { of: [[48, 48]], min: 1, max: 1 },
                        ],
                        [
                          { of: [[55, 55]], min: 1, max: 1 },
                          {
                            of: [
                              [66, 68],
                              [70, 70],
                            ],
                            min: 1,
                            max: 1,
                          },
                        ],
                      ],
                      min: 1,
                      max: 1,
                    },
                    {
                      of: [
                        [45, 46],
                        [48, 57],
                        [65, 90],
                        [95, 95],
                        [97, 122],
                      ],
                      min: 0,
                    },
                  ],
                ],
                min: 0,
              },
              {
                either: [
                  [
                    { of: [[58, 58]], min: 1, max: 1 },
                    {
                      either: [
                        [
                          { of: [[46, 46]], min: 0, max: 2 },
                          {
                            either: [
                              [
                                {
                                  of: [
                                    [45, 45],
                                    [48, 57],
                                    [65, 90],
                                    [95, 95],
                                    [97, 122],
                                  ],
                                  min: 1,
                                  max: 1,
                                },
                              ],
                              [
                                { of: [[37, 37]], min: 1, max: 1 },
                                {
                                  either: [
                                    [
                                      {
                                        of: [
                                          [48, 49],
                                          [56, 57],
                                          [65, 70],
                                        ],
                                        min: 1,
                                        max: 1,
                                      },
                                      {
                                        of: [
                                          [48, 57],
                                          [65, 70],
                                        ],
                                        min: 1,
                                        max: 1,
                                      },
                                    ],
                                    [
                                      { of: [[50, 50]], min: 1, max: 1 },
                                      {
                                        of: [
                                          [48, 57],
                                          [65, 67],
                                          [70, 70],
                                        ],
                                        min: 1,
                                        max: 1,
                                      },
                                    ],
                                    [
                                      { of: [[51, 51]], min: 1, max: 1 },
                                      { of: [[65, 70]], min: 1, max: 1 },
                                    ],
                                    [
                                      { of: [[52, 52]], min: 1, max: 1 },
                                      { of: [[48, 48]], min: 1, max: 1 },
                                    ],
                                    [
                                      { of: [[53, 53]], min: 1, max: 1 },
                                      { of: [[66, 69]], min: 1, max: 1 },
                                    ],
                                    [
                                      { of: [[54, 54]], min: 1, max: 1 },
                                      { of: [[48, 48]], min: 1, max: 1 },
                                    ],
                                    [
                                      { of: [[55, 55]], min: 1, max: 1 },
                                      {
                                        of: [
                                          [66, 68],
                                          [70, 70],
                                        ],
                                        min: 1,
                                        max: 1,
                                      },
                                    ],
                                  ],
                                  min: 1,
                                  max: 1,
                                },
                              ],
                            ],
                            min: 1,
                            max: 1,
                          },
                        ],
                        [{ of: [[46, 46]], min: 3, max: 3 }],
                      ],
                      min: 1,
                      max: 1,
                    },
                    {
                      of: [
                        [45, 46],
                        [48, 57],
                        [65, 90],
                        [95, 95],
                        [97, 122],
                      ],
                      min: 0,
                    },
                    {
                      either: [
                        [
                          { of: [[37, 37]], min: 1, max: 1 },
                          {
                            either: [
                              [
                                {
                                  of: [
                                    [48, 49],
                                    [56, 57],
                                    [65, 70],
                                  ],
                                  min: 1,
                                  max: 1,
                                },
                                {
                                  of: [
                                    [48, 57],
                                    [65, 70],
                                  ],
                                  min: 1,
                                  max: 1,
                                },
                              ],
                              [
                                { of: [[50, 50]], min: 1, max: 1 },
                                {
                                  of: [
                                    [48, 57],
                                    [65, 67],
                                    [70, 70],
                                  ],
                                  min: 1,
                                  max: 1,
                                },
                              ],
                              [
                                { of: [[51, 51]], min: 1, max: 1 },
                                { of: [[65, 70]], min: 1, max: 1 },
                              ],
                              [
                                { of: [[52, 52]], min: 1, max: 1 },
                                { of: [[48, 48]], min: 1, max: 1 },
                              ],
                              [
                                { of: [[53, 53]], min: 1, max: 1 },
                                { of: [[66, 69]], min: 1, max: 1 },
                              ],
                              [
                                { of: [[54, 54]], min: 1, max: 1 },
                                { of: [[48, 48]], min: 1, max: 1 },
                              ],
                              [
                                { of: [[55, 55]], min: 1, max: 1 },
                                {
                                  of: [
                                    [66, 68],
                                    [70, 70],
                                  ],
                                  min: 1,
                                  max: 1,
                                },
                              ],
                            ],
                            min: 1,
                            max: 1,
                          },
                          {
                            of: [
                              [45, 46],
                              [48, 57],
                              [65, 90],
                              [95, 95],
                              [97, 122],
                            ],
                            min: 0,
                          },
                        ],
                      ],
                      min: 0,
                    },
                  ],
                ],
                min: 0,
              },
            ],
          },
          siteName: { kinds: ['string'], minLength: 1 },
        },
        closed: ['domain', 'siteName'],
      },
    },
    closed: ['git', 'project', 'site'],
  },
  ProtectedResourceMetadata: {
    kinds: ['object'],
    required: ['resource', 'authorization_servers', 'bearer_methods_supported'],
    members: {
      authorization_servers: { kinds: ['array'], items: { kinds: ['string'] } },
      bearer_methods_supported: {
        kinds: ['array'],
        items: { kinds: ['string'], enum: ['header'] },
      },
      resource: { kinds: ['string'] },
      resource_name: { kinds: ['string'] },
    },
    closed: [
      'authorization_servers',
      'bearer_methods_supported',
      'resource',
      'resource_name',
    ],
  },
  Provider: {
    kinds: ['object'],
    members: {
      apiKey: { ref: 'SecretRef' },
      baseURL: { kinds: ['string'], minLength: 1 },
    },
    closed: ['apiKey', 'baseURL'],
  },
  QdrantVectorsConfig: {
    kinds: ['object'],
    required: ['type', 'host', 'port', 'tokenEnv'],
    members: {
      host: { kinds: ['string'], minLength: 1 },
      port: { kinds: ['integer'], minimum: 1, maximum: 65535 },
      tokenEnv: { kinds: ['string'], minLength: 1 },
      type: { kinds: ['string'], enum: ['qdrant'] },
    },
    closed: ['host', 'port', 'tokenEnv', 'type'],
  },
  QuotedText: {
    kinds: ['object'],
    required: ['exact'],
    members: {
      exact: { kinds: ['string'] },
      prefix: { kinds: ['string'] },
      suffix: { kinds: ['string'] },
    },
    closed: ['exact', 'prefix', 'suffix'],
  },
  ReconciledSpan: {
    kinds: ['object'],
    oneOf: [
      {
        kinds: ['object'],
        required: ['start', 'end', 'exact', 'anchorMethod'],
        members: {
          anchorMethod: { kinds: ['string'], enum: ['unique-match'] },
          end: { kinds: ['integer'], minimum: 0, maximum: 9007199254740991 },
          exact: { kinds: ['string'] },
          prefix: { kinds: ['string'] },
          start: { kinds: ['integer'], minimum: 0, maximum: 9007199254740991 },
          suffix: { kinds: ['string'] },
        },
        closed: ['anchorMethod', 'end', 'exact', 'prefix', 'start', 'suffix'],
      },
      {
        kinds: ['object'],
        required: ['start', 'end', 'exact', 'anchorMethod'],
        members: {
          anchorMethod: { kinds: ['string'], enum: ['context-recovered'] },
          end: { kinds: ['integer'], minimum: 0, maximum: 9007199254740991 },
          exact: { kinds: ['string'] },
          prefix: { kinds: ['string'] },
          start: { kinds: ['integer'], minimum: 0, maximum: 9007199254740991 },
          suffix: { kinds: ['string'] },
        },
        closed: ['anchorMethod', 'end', 'exact', 'prefix', 'start', 'suffix'],
      },
      {
        kinds: ['object'],
        required: ['start', 'end', 'exact', 'anchorMethod'],
        members: {
          anchorMethod: { kinds: ['string'], enum: ['first-of-many'] },
          end: { kinds: ['integer'], minimum: 0, maximum: 9007199254740991 },
          exact: { kinds: ['string'] },
          prefix: { kinds: ['string'] },
          start: { kinds: ['integer'], minimum: 0, maximum: 9007199254740991 },
          suffix: { kinds: ['string'] },
        },
        closed: ['anchorMethod', 'end', 'exact', 'prefix', 'start', 'suffix'],
      },
      {
        kinds: ['object'],
        required: ['start', 'end', 'exact', 'anchorMethod', 'matchQuality'],
        members: {
          anchorMethod: { kinds: ['string'], enum: ['fuzzy-match'] },
          end: { kinds: ['integer'], minimum: 0, maximum: 9007199254740991 },
          exact: { kinds: ['string'] },
          matchQuality: { ref: 'MatchQuality' },
          prefix: { kinds: ['string'] },
          start: { kinds: ['integer'], minimum: 0, maximum: 9007199254740991 },
          suffix: { kinds: ['string'] },
        },
        closed: [
          'anchorMethod',
          'end',
          'exact',
          'matchQuality',
          'prefix',
          'start',
          'suffix',
        ],
      },
    ],
    discriminator: {
      property: 'anchorMethod',
      mapping: {
        'unique-match': 0,
        'context-recovered': 1,
        'first-of-many': 2,
        'fuzzy-match': 3,
      },
    },
  },
  ReferencedByFilters: {
    kinds: ['object'],
    members: {
      limit: { kinds: ['integer'], minimum: 1, maximum: 100 },
      motivation: { ref: 'Motivation' },
      offset: { kinds: ['integer'], minimum: 0, maximum: 9007199254740991 },
    },
    closed: ['limit', 'motivation', 'offset'],
  },
  ReleasedJobAppend: {
    kinds: ['object'],
    required: ['type', 'payload'],
    members: {
      payload: { ref: 'JobReleasedPayload' },
      type: { kinds: ['string'], enum: ['job:released'] },
    },
    closed: ['payload', 'type'],
  },
  ReleasedJobSettleCommand: {
    kinds: ['object'],
    required: ['jobId', 'attempt', 'outcome'],
    members: {
      _userId: { ref: 'UserId' },
      attempt: { ref: 'JobAttempt' },
      completedUnits: { kinds: ['array'], items: { kinds: ['string'] } },
      instrument: {
        kinds: ['array'],
        minItems: 1,
        maxItems: 16,
        items: { ref: 'Instrument' },
      },
      jobId: { ref: 'JobId' },
      outcome: { kinds: ['string'], enum: ['released'] },
      unitCursors: { kinds: ['object'], values: { ref: 'UnitCursor' } },
    },
    closed: [
      '_userId',
      'attempt',
      'completedUnits',
      'instrument',
      'jobId',
      'outcome',
      'unitCursors',
    ],
  },
  ReplyEventId: {
    kinds: ['string'],
    pattern: [
      { of: [[101, 101]], min: 1, max: 1 },
      { of: [[45, 45]], min: 1, max: 1 },
      {
        of: [
          [0, 57],
          [59, 1114111],
        ],
        min: 1,
      },
      { of: [[58, 58]], min: 1, max: 1 },
      {
        of: [
          [0, 57],
          [59, 1114111],
        ],
        min: 1,
      },
      { of: [[58, 58]], min: 1, max: 1 },
      {
        of: [
          [0, 9],
          [11, 12],
          [14, 8231],
          [8234, 1114111],
        ],
        min: 1,
      },
    ],
  },
  Representation: {
    kinds: ['object'],
    required: ['mediaType', 'checksum'],
    members: {
      '@id': { kinds: ['string'] },
      '@type': { ref: 'OneOrMoreStrings' },
      byteSize: { kinds: ['integer'], minimum: 0, maximum: 9007199254740991 },
      checksum: { kinds: ['string'] },
      conformsTo: { ref: 'OneOrMoreUris' },
      contentChecksum: { kinds: ['string'] },
      created: { kinds: ['string'] },
      duration: { kinds: ['number'], minimum: 0 },
      encoding: { kinds: ['string'] },
      filename: { kinds: ['string'] },
      generator: { ref: 'Agent' },
      height: { kinds: ['integer'], minimum: 0, maximum: 9007199254740991 },
      instrument: {
        kinds: ['array'],
        minItems: 1,
        maxItems: 16,
        items: { ref: 'Instrument' },
      },
      language: { kinds: ['string'] },
      mediaType: { kinds: ['string'] },
      modified: { kinds: ['string'] },
      rel: {
        kinds: ['string'],
        enum: [
          'display',
          'source',
          'thumbnail',
          'preview',
          'optimized',
          'anchored-text',
          'other',
        ],
      },
      storageUri: { kinds: ['string'] },
      tags: { kinds: ['array'], items: { kinds: ['string'] } },
      width: { kinds: ['integer'], minimum: 0, maximum: 9007199254740991 },
    },
  },
  RepresentationAddedPayload: {
    kinds: ['object'],
    required: ['representation'],
    members: {
      jobId: { ref: 'JobId' },
      representation: { ref: 'Representation' },
    },
    held: ['jobId', 'representation'],
  },
  RepresentationFields: {
    kinds: ['object'],
    required: ['format', 'rel', 'storageUri'],
    members: {
      format: { kinds: ['string'] },
      instrument: { kinds: ['string'] },
      language: { kinds: ['string'] },
      rel: { ref: 'AddedRepresentationRole' },
      storageUri: { kinds: ['string'] },
    },
    held: ['format', 'instrument', 'language', 'rel', 'storageUri'],
  },
  RepresentationNotAcceptable: {
    kinds: ['object'],
    allOf: [
      { ref: 'ErrorResponse' },
      {
        kinds: ['object'],
        required: ['code'],
        members: {
          code: { kinds: ['string'], enum: ['not-yet', 'no-such-type'] },
        },
        held: ['code'],
      },
    ],
  },
  RepresentationNotFound: {
    kinds: ['object'],
    allOf: [
      { ref: 'ErrorResponse' },
      {
        kinds: ['object'],
        required: ['code'],
        members: {
          code: { kinds: ['string'], enum: ['resource', 'representation'] },
        },
        held: ['code'],
      },
    ],
  },
  RepresentationRemovedPayload: {
    kinds: ['object'],
    required: ['checksum'],
    members: { checksum: { kinds: ['string'] } },
    held: ['checksum'],
  },
  RepresentationUpload: {
    kinds: ['object'],
    allOf: [
      { ref: 'RepresentationFields' },
      {
        kinds: ['object'],
        required: ['file'],
        members: { file: { ref: 'Binary' } },
        held: ['file'],
      },
    ],
  },
  RequestFailureCode: {
    kinds: ['string'],
    enum: [
      'bus.timeout',
      'bus.rejected',
      'bus.closed',
      'bus.not-found',
      'bus.unsubscribed',
      'bus.peer-unavailable',
      'bus.not-registered',
      'bus.none-pending',
      'unauthorized',
      'forbidden',
      'not-found',
      'conflict',
      'bad-request',
      'unprocessable',
      'rate-limited',
      'unavailable',
      'error',
    ],
  },
  RequestId: {
    kinds: ['string', 'integer'],
    minimum: -9007199254740991,
    maximum: 9007199254740991,
  },
  ResourceAnnotations: {
    kinds: ['object'],
    required: ['resourceId', 'annotations', 'version', 'updatedAt'],
    members: {
      annotations: { kinds: ['array'], items: { ref: 'Annotation' } },
      resourceId: { ref: 'ResourceId' },
      updatedAt: { kinds: ['string'] },
      version: { kinds: ['integer'], minimum: 0, maximum: 9007199254740991 },
    },
    closed: ['annotations', 'resourceId', 'updatedAt', 'version'],
  },
  ResourceArchivedPayload: {
    kinds: ['object'],
    members: { reason: { kinds: ['string'] } },
    held: ['reason'],
  },
  ResourceAtChecksum: {
    kinds: ['object'],
    required: ['resourceId', 'contentChecksum'],
    members: {
      contentChecksum: { kinds: ['string'] },
      resourceId: { ref: 'ResourceId' },
    },
    closed: ['contentChecksum', 'resourceId'],
  },
  ResourceClonedPayload: {
    kinds: ['object'],
    required: [
      'name',
      'format',
      'contentChecksum',
      'parentResourceId',
      'generator',
      'creator',
      'wasAttributedTo',
    ],
    members: {
      contentByteSize: {
        kinds: ['integer'],
        minimum: 0,
        maximum: 9007199254740991,
      },
      contentChecksum: { kinds: ['string'] },
      creator: { ref: 'Agent' },
      entityTypes: { kinds: ['array'], items: { kinds: ['string'] } },
      format: { ref: 'ContentFormat' },
      generator: { ref: 'Agent' },
      language: { kinds: ['string'] },
      name: { kinds: ['string'] },
      parentResourceId: { ref: 'ResourceId' },
      storageUri: { kinds: ['string'] },
      wasAttributedTo: { ref: 'OneOrMoreAgents' },
    },
    held: [
      'contentByteSize',
      'contentChecksum',
      'creator',
      'entityTypes',
      'format',
      'generator',
      'language',
      'name',
      'parentResourceId',
      'storageUri',
      'wasAttributedTo',
    ],
  },
  ResourceCreatedPayload: {
    kinds: ['object'],
    required: [
      'name',
      'format',
      'contentChecksum',
      'generator',
      'creator',
      'wasAttributedTo',
    ],
    members: {
      contentByteSize: {
        kinds: ['integer'],
        minimum: 0,
        maximum: 9007199254740991,
      },
      contentChecksum: { kinds: ['string'] },
      creator: { ref: 'Agent' },
      entityTypes: { kinds: ['array'], items: { kinds: ['string'] } },
      format: { ref: 'ContentFormat' },
      generatedFrom: {
        kinds: ['object'],
        required: ['resourceId'],
        members: {
          annotationId: { ref: 'AnnotationId' },
          resourceId: { ref: 'ResourceId' },
        },
        held: ['annotationId', 'resourceId'],
      },
      generationPrompt: { kinds: ['string'] },
      generator: { ref: 'Agent' },
      isDraft: { kinds: ['boolean'] },
      jobId: { ref: 'JobId' },
      language: { kinds: ['string'] },
      madeAs: { ref: 'MadeAs' },
      name: { kinds: ['string'] },
      originatedFrom: { ref: 'ResourceOrigin' },
      storageUri: { kinds: ['string'] },
      wasAttributedTo: { ref: 'OneOrMoreAgents' },
    },
    held: [
      'contentByteSize',
      'contentChecksum',
      'creator',
      'entityTypes',
      'format',
      'generatedFrom',
      'generationPrompt',
      'generator',
      'isDraft',
      'jobId',
      'language',
      'madeAs',
      'name',
      'originatedFrom',
      'storageUri',
      'wasAttributedTo',
    ],
  },
  ResourceDescriptor: {
    kinds: ['object'],
    required: ['@context', '@id', 'name', 'representations'],
    members: {
      '@context': {
        kinds: ['object', 'array', 'string'],
        oneOf: [
          { kinds: ['string'] },
          { kinds: ['object'] },
          {
            kinds: ['array'],
            items: {
              kinds: ['object', 'string'],
              oneOf: [{ kinds: ['string'] }, { kinds: ['object'] }],
            },
          },
        ],
      },
      '@id': { ref: 'ResourceId' },
      '@type': { ref: 'OneOrMoreStrings' },
      about: { ref: 'OneOrMoreStrings' },
      archived: { kinds: ['boolean'] },
      availableFormats: { kinds: ['array'], items: { kinds: ['string'] } },
      conformsTo: { ref: 'OneOrMoreUris' },
      dateCreated: { kinds: ['string'] },
      dateModified: { kinds: ['string'] },
      description: { kinds: ['string'] },
      entityTypes: { kinds: ['array'], items: { kinds: ['string'] } },
      generator: { ref: 'Agent' },
      hasPart: { kinds: ['array'], items: { kinds: ['string'] } },
      identifier: {
        kinds: ['object', 'array', 'string'],
        oneOf: [
          { kinds: ['string'] },
          { kinds: ['array'], minItems: 1, items: { kinds: ['string'] } },
          {
            kinds: ['object'],
            members: {
              '@id': { kinds: ['string'] },
              scheme: { kinds: ['string'] },
              value: { kinds: ['string'] },
            },
          },
        ],
      },
      instrument: {
        kinds: ['array'],
        minItems: 1,
        maxItems: 16,
        items: { ref: 'Instrument' },
      },
      isDraft: { kinds: ['boolean'] },
      isPartOf: { kinds: ['array'], items: { kinds: ['string'] } },
      license: { kinds: ['string'] },
      madeAs: { ref: 'MadeAs' },
      name: { kinds: ['string'] },
      originatedFrom: { ref: 'ResourceOrigin' },
      representations: {
        kinds: ['object', 'array'],
        oneOf: [
          { ref: 'Representation' },
          { kinds: ['array'], items: { ref: 'Representation' } },
        ],
      },
      sameAs: { kinds: ['array'], items: { kinds: ['string'] } },
      sourceAnnotationId: { ref: 'AnnotationId' },
      sourceResourceId: { ref: 'ResourceId' },
      version: { kinds: ['string'] },
      wasAttributedTo: { ref: 'OneOrMoreAgents' },
      wasDerivedFrom: {
        kinds: ['array', 'string'],
        oneOf: [
          { ref: 'ResourceId' },
          { kinds: ['array'], items: { ref: 'ResourceId' } },
        ],
      },
    },
  },
  ResourceErrorEvent: {
    kinds: ['object'],
    required: ['resourceId', 'message'],
    members: {
      message: { kinds: ['string'] },
      resourceId: { ref: 'ResourceId' },
    },
    held: ['message', 'resourceId'],
  },
  ResourceId: {
    kinds: ['string'],
    pattern: [
      {
        of: [
          [45, 45],
          [48, 57],
          [65, 90],
          [95, 95],
          [97, 122],
        ],
        min: 1,
        max: 128,
      },
    ],
  },
  ResourceMade: {
    kinds: ['object'],
    required: ['resourceId', 'resourceName'],
    members: {
      resourceId: { ref: 'ResourceId' },
      resourceName: { kinds: ['string'] },
    },
    closed: ['resourceId', 'resourceName'],
  },
  ResourceMovedPayload: {
    kinds: ['object'],
    required: ['fromUri', 'toUri'],
    members: { fromUri: { kinds: ['string'] }, toUri: { kinds: ['string'] } },
    held: ['fromUri', 'toUri'],
  },
  ResourceOrigin: {
    kinds: ['object'],
    required: ['address', 'learned'],
    members: {
      address: { kinds: ['string'] },
      learned: { ref: 'OriginLearned' },
    },
    closed: ['address', 'learned'],
  },
  ResourceRepresentation: {
    kinds: ['object'],
    required: ['data', 'contentType'],
    members: {
      contentType: { kinds: ['string'], minLength: 1 },
      data: { ref: 'Binary' },
    },
    closed: ['contentType', 'data'],
  },
  ResourceSearchFilters: {
    kinds: ['object'],
    members: {
      archived: { kinds: ['boolean'] },
      entityType: { kinds: ['string'] },
      limit: { kinds: ['integer'], minimum: 1, maximum: 200 },
      offset: { kinds: ['integer'], minimum: 0, maximum: 9007199254740991 },
    },
    closed: ['archived', 'entityType', 'limit', 'offset'],
  },
  ResourceUnarchivedPayload: { kinds: ['object'] },
  ResourceUpdatedPayload: {
    kinds: ['object'],
    required: ['contentChecksum'],
    members: {
      contentByteSize: {
        kinds: ['integer'],
        minimum: 0,
        maximum: 9007199254740991,
      },
      contentChecksum: { kinds: ['string'] },
    },
    held: ['contentByteSize', 'contentChecksum'],
  },
  ResourceUpload: {
    kinds: ['object'],
    required: ['name', 'file', 'format', 'storageUri'],
    members: {
      archiveOriginal: { kinds: ['string'] },
      attempt: {
        kinds: ['string'],
        pattern: [
          { of: [[49, 57]], min: 1, max: 1 },
          { of: [[48, 57]], min: 0, max: 15 },
        ],
      },
      cloneToken: { kinds: ['string'] },
      entityTypes: { kinds: ['string'] },
      file: { ref: 'Binary' },
      format: { kinds: ['string'] },
      generationPrompt: { kinds: ['string'] },
      instrument: { kinds: ['string'] },
      isDraft: { kinds: ['string'] },
      jobId: { ref: 'JobId' },
      language: { kinds: ['string'] },
      name: { kinds: ['string'], minLength: 1, maxLength: 1024 },
      originatedFrom: { kinds: ['string'] },
      representation: { kinds: ['array'], items: { ref: 'Binary' } },
      representationFields: { kinds: ['string'] },
      sourceAnnotationId: { ref: 'AnnotationId' },
      sourceResourceId: { ref: 'ResourceId' },
      storageUri: { kinds: ['string'] },
    },
    held: [
      'archiveOriginal',
      'attempt',
      'cloneToken',
      'entityTypes',
      'file',
      'format',
      'generationPrompt',
      'instrument',
      'isDraft',
      'jobId',
      'language',
      'name',
      'originatedFrom',
      'representation',
      'representationFields',
      'sourceAnnotationId',
      'sourceResourceId',
      'storageUri',
    ],
  },
  ResourceView: {
    kinds: ['object'],
    required: ['resource', 'annotations', 'lastSequence'],
    members: {
      annotations: { ref: 'ResourceAnnotations' },
      lastSequence: {
        kinds: ['integer'],
        minimum: 1,
        maximum: 9007199254740991,
      },
      resource: { ref: 'ResourceDescriptor' },
    },
    closed: ['annotations', 'lastSequence', 'resource'],
  },
  Resources: {
    kinds: ['object'],
    required: ['limits'],
    members: {
      limits: {
        kinds: ['object'],
        required: ['memory'],
        members: { memory: { ref: 'MemoryLimit' } },
        closed: ['memory'],
      },
    },
    closed: ['limits'],
  },
  RetryBudget: {
    kinds: ['object'],
    required: ['attempts', 'initialDelayMs', 'maxDelayMs'],
    members: {
      attempts: { kinds: ['integer'], minimum: 1, maximum: 9007199254740991 },
      initialDelayMs: {
        kinds: ['integer'],
        minimum: 1,
        maximum: 9007199254740991,
      },
      maxDelayMs: { kinds: ['integer'], minimum: 1, maximum: 9007199254740991 },
    },
    closed: ['attempts', 'initialDelayMs', 'maxDelayMs'],
  },
  Root: {
    kinds: ['object'],
    oneOf: [{ ref: 'LocalRoot' }, { ref: 'CodespaceRoot' }],
    discriminator: {
      property: 'placement',
      mapping: { local: 0, codespace: 1 },
    },
  },
  RootsForgetParams: {
    kinds: ['object'],
    required: ['apiVersion', 'root'],
    members: {
      apiVersion: { ref: 'ApiVersion' },
      root: { kinds: ['string'], minLength: 1 },
    },
    closed: ['apiVersion', 'root'],
  },
  RootsForgetResult: {
    kinds: ['object'],
    required: ['path', 'directoryMissing'],
    members: {
      directoryMissing: { kinds: ['boolean'] },
      path: { kinds: ['string'] },
      persistentState: { kinds: ['string'] },
    },
    closed: ['directoryMissing', 'path', 'persistentState'],
  },
  RootsInitParams: {
    kinds: ['object'],
    required: ['apiVersion', 'path', 'domain'],
    members: {
      anthropicEndpoint: { kinds: ['string'], minLength: 1 },
      apiVersion: { ref: 'ApiVersion' },
      configName: { kinds: ['string'], minLength: 1 },
      domain: {
        kinds: ['string'],
        pattern: [
          {
            either: [
              [
                { of: [[46, 46]], min: 0, max: 2 },
                {
                  either: [
                    [
                      {
                        of: [
                          [45, 45],
                          [48, 57],
                          [65, 90],
                          [95, 95],
                          [97, 122],
                        ],
                        min: 1,
                        max: 1,
                      },
                    ],
                    [
                      { of: [[37, 37]], min: 1, max: 1 },
                      {
                        either: [
                          [
                            {
                              of: [
                                [48, 49],
                                [56, 57],
                                [65, 70],
                              ],
                              min: 1,
                              max: 1,
                            },
                            {
                              of: [
                                [48, 57],
                                [65, 70],
                              ],
                              min: 1,
                              max: 1,
                            },
                          ],
                          [
                            { of: [[50, 50]], min: 1, max: 1 },
                            {
                              of: [
                                [48, 57],
                                [65, 67],
                                [70, 70],
                              ],
                              min: 1,
                              max: 1,
                            },
                          ],
                          [
                            { of: [[51, 51]], min: 1, max: 1 },
                            { of: [[65, 70]], min: 1, max: 1 },
                          ],
                          [
                            { of: [[52, 52]], min: 1, max: 1 },
                            { of: [[48, 48]], min: 1, max: 1 },
                          ],
                          [
                            { of: [[53, 53]], min: 1, max: 1 },
                            { of: [[66, 69]], min: 1, max: 1 },
                          ],
                          [
                            { of: [[54, 54]], min: 1, max: 1 },
                            { of: [[48, 48]], min: 1, max: 1 },
                          ],
                          [
                            { of: [[55, 55]], min: 1, max: 1 },
                            {
                              of: [
                                [66, 68],
                                [70, 70],
                              ],
                              min: 1,
                              max: 1,
                            },
                          ],
                        ],
                        min: 1,
                        max: 1,
                      },
                    ],
                  ],
                  min: 1,
                  max: 1,
                },
              ],
              [{ of: [[46, 46]], min: 3, max: 3 }],
            ],
            min: 1,
            max: 1,
          },
          {
            of: [
              [45, 46],
              [48, 57],
              [65, 90],
              [95, 95],
              [97, 122],
            ],
            min: 0,
          },
          {
            either: [
              [
                { of: [[37, 37]], min: 1, max: 1 },
                {
                  either: [
                    [
                      {
                        of: [
                          [48, 49],
                          [56, 57],
                          [65, 70],
                        ],
                        min: 1,
                        max: 1,
                      },
                      {
                        of: [
                          [48, 57],
                          [65, 70],
                        ],
                        min: 1,
                        max: 1,
                      },
                    ],
                    [
                      { of: [[50, 50]], min: 1, max: 1 },
                      {
                        of: [
                          [48, 57],
                          [65, 67],
                          [70, 70],
                        ],
                        min: 1,
                        max: 1,
                      },
                    ],
                    [
                      { of: [[51, 51]], min: 1, max: 1 },
                      { of: [[65, 70]], min: 1, max: 1 },
                    ],
                    [
                      { of: [[52, 52]], min: 1, max: 1 },
                      { of: [[48, 48]], min: 1, max: 1 },
                    ],
                    [
                      { of: [[53, 53]], min: 1, max: 1 },
                      { of: [[66, 69]], min: 1, max: 1 },
                    ],
                    [
                      { of: [[54, 54]], min: 1, max: 1 },
                      { of: [[48, 48]], min: 1, max: 1 },
                    ],
                    [
                      { of: [[55, 55]], min: 1, max: 1 },
                      {
                        of: [
                          [66, 68],
                          [70, 70],
                        ],
                        min: 1,
                        max: 1,
                      },
                    ],
                  ],
                  min: 1,
                  max: 1,
                },
                {
                  of: [
                    [45, 46],
                    [48, 57],
                    [65, 90],
                    [95, 95],
                    [97, 122],
                  ],
                  min: 0,
                },
              ],
            ],
            min: 0,
          },
          {
            either: [
              [
                { of: [[58, 58]], min: 1, max: 1 },
                {
                  either: [
                    [
                      { of: [[46, 46]], min: 0, max: 2 },
                      {
                        either: [
                          [
                            {
                              of: [
                                [45, 45],
                                [48, 57],
                                [65, 90],
                                [95, 95],
                                [97, 122],
                              ],
                              min: 1,
                              max: 1,
                            },
                          ],
                          [
                            { of: [[37, 37]], min: 1, max: 1 },
                            {
                              either: [
                                [
                                  {
                                    of: [
                                      [48, 49],
                                      [56, 57],
                                      [65, 70],
                                    ],
                                    min: 1,
                                    max: 1,
                                  },
                                  {
                                    of: [
                                      [48, 57],
                                      [65, 70],
                                    ],
                                    min: 1,
                                    max: 1,
                                  },
                                ],
                                [
                                  { of: [[50, 50]], min: 1, max: 1 },
                                  {
                                    of: [
                                      [48, 57],
                                      [65, 67],
                                      [70, 70],
                                    ],
                                    min: 1,
                                    max: 1,
                                  },
                                ],
                                [
                                  { of: [[51, 51]], min: 1, max: 1 },
                                  { of: [[65, 70]], min: 1, max: 1 },
                                ],
                                [
                                  { of: [[52, 52]], min: 1, max: 1 },
                                  { of: [[48, 48]], min: 1, max: 1 },
                                ],
                                [
                                  { of: [[53, 53]], min: 1, max: 1 },
                                  { of: [[66, 69]], min: 1, max: 1 },
                                ],
                                [
                                  { of: [[54, 54]], min: 1, max: 1 },
                                  { of: [[48, 48]], min: 1, max: 1 },
                                ],
                                [
                                  { of: [[55, 55]], min: 1, max: 1 },
                                  {
                                    of: [
                                      [66, 68],
                                      [70, 70],
                                    ],
                                    min: 1,
                                    max: 1,
                                  },
                                ],
                              ],
                              min: 1,
                              max: 1,
                            },
                          ],
                        ],
                        min: 1,
                        max: 1,
                      },
                    ],
                    [{ of: [[46, 46]], min: 3, max: 3 }],
                  ],
                  min: 1,
                  max: 1,
                },
                {
                  of: [
                    [45, 46],
                    [48, 57],
                    [65, 90],
                    [95, 95],
                    [97, 122],
                  ],
                  min: 0,
                },
                {
                  either: [
                    [
                      { of: [[37, 37]], min: 1, max: 1 },
                      {
                        either: [
                          [
                            {
                              of: [
                                [48, 49],
                                [56, 57],
                                [65, 70],
                              ],
                              min: 1,
                              max: 1,
                            },
                            {
                              of: [
                                [48, 57],
                                [65, 70],
                              ],
                              min: 1,
                              max: 1,
                            },
                          ],
                          [
                            { of: [[50, 50]], min: 1, max: 1 },
                            {
                              of: [
                                [48, 57],
                                [65, 67],
                                [70, 70],
                              ],
                              min: 1,
                              max: 1,
                            },
                          ],
                          [
                            { of: [[51, 51]], min: 1, max: 1 },
                            { of: [[65, 70]], min: 1, max: 1 },
                          ],
                          [
                            { of: [[52, 52]], min: 1, max: 1 },
                            { of: [[48, 48]], min: 1, max: 1 },
                          ],
                          [
                            { of: [[53, 53]], min: 1, max: 1 },
                            { of: [[66, 69]], min: 1, max: 1 },
                          ],
                          [
                            { of: [[54, 54]], min: 1, max: 1 },
                            { of: [[48, 48]], min: 1, max: 1 },
                          ],
                          [
                            { of: [[55, 55]], min: 1, max: 1 },
                            {
                              of: [
                                [66, 68],
                                [70, 70],
                              ],
                              min: 1,
                              max: 1,
                            },
                          ],
                        ],
                        min: 1,
                        max: 1,
                      },
                      {
                        of: [
                          [45, 46],
                          [48, 57],
                          [65, 90],
                          [95, 95],
                          [97, 122],
                        ],
                        min: 0,
                      },
                    ],
                  ],
                  min: 0,
                },
              ],
            ],
            min: 0,
          },
        ],
      },
      embedding: { kinds: ['string'], minLength: 1 },
      inference: { kinds: ['string'], enum: ['anthropic', 'ollama'] },
      model: { kinds: ['string'], minLength: 1 },
      modelLight: { kinds: ['string'], minLength: 1 },
      name: { kinds: ['string'], minLength: 1 },
      ollamaBase: { kinds: ['string'], minLength: 1 },
      ollamaRegistry: { kinds: ['string'], minLength: 1 },
      path: { kinds: ['string'], minLength: 1 },
      siteName: { kinds: ['string'], minLength: 1 },
    },
    closed: [
      'anthropicEndpoint',
      'apiVersion',
      'configName',
      'domain',
      'embedding',
      'inference',
      'model',
      'modelLight',
      'name',
      'ollamaBase',
      'ollamaRegistry',
      'path',
      'siteName',
    ],
  },
  RootsInitResult: {
    kinds: ['object'],
    required: ['path'],
    members: { path: { kinds: ['string'], minLength: 1 } },
    closed: ['path'],
  },
  RootsListParams: {
    kinds: ['object'],
    required: ['apiVersion'],
    members: { apiVersion: { ref: 'ApiVersion' } },
    closed: ['apiVersion'],
  },
  RootsListResult: {
    kinds: ['object'],
    required: ['roots'],
    members: {
      roots: { kinds: ['array'], items: { ref: 'Root' } },
      warnings: { kinds: ['array'], items: { kinds: ['string'] } },
    },
    closed: ['roots', 'warnings'],
  },
  RunEnd: { kinds: ['string'], enum: ['failed', 'stopped'] },
  RunEndedPayload: {
    kinds: ['object'],
    required: ['conversationId', 'runId', 'outcome'],
    members: {
      conversationId: { ref: 'ConversationId' },
      outcome: { ref: 'RunEnd' },
      reason: { kinds: ['string'], minLength: 1 },
      runId: { ref: 'RunId' },
    },
    held: ['conversationId', 'outcome', 'reason', 'runId'],
  },
  RunId: {
    kinds: ['string'],
    pattern: [
      {
        of: [
          [45, 45],
          [48, 57],
          [65, 90],
          [95, 95],
          [97, 122],
        ],
        min: 1,
        max: 128,
      },
    ],
  },
  RunInstance: {
    kinds: ['string'],
    pattern: [
      {
        of: [
          [48, 57],
          [97, 122],
        ],
        min: 1,
      },
      {
        either: [
          [
            { of: [[45, 45]], min: 1, max: 1 },
            {
              of: [
                [48, 57],
                [97, 122],
              ],
              min: 1,
            },
          ],
        ],
        min: 0,
      },
    ],
  },
  RunService: {
    kinds: ['string'],
    enum: [
      'archivist',
      'dispatcher',
      'gateway',
      'librarian',
      'smelter',
      'weaver',
      'worker',
    ],
  },
  RunStartedPayload: {
    kinds: ['object'],
    required: [
      'conversationId',
      'runId',
      'answersTurnId',
      'given',
      'shownFromTurnId',
    ],
    members: {
      answersTurnId: { ref: 'TurnId' },
      callsShownFromTurnId: { ref: 'TurnId' },
      conversationId: { ref: 'ConversationId' },
      given: { kinds: ['array'], items: { ref: 'ResourceAtChecksum' } },
      runId: { ref: 'RunId' },
      shownFromTurnId: { ref: 'TurnId' },
    },
    held: [
      'answersTurnId',
      'callsShownFromTurnId',
      'conversationId',
      'given',
      'runId',
      'shownFromTurnId',
    ],
  },
  Runner: {
    kinds: ['object'],
    oneOf: [
      {
        kinds: ['object'],
        required: ['image', 'resources'],
        notAll: [['external']],
      },
      {
        kinds: ['object'],
        required: ['external'],
        notAll: [['image'], ['resources']],
      },
    ],
  },
  Runtime: { kinds: ['string'], enum: ['container', 'podman', 'docker'] },
  RuntimeStartParams: {
    kinds: ['object'],
    required: ['apiVersion', 'runtime'],
    members: { apiVersion: { ref: 'ApiVersion' }, runtime: { ref: 'Runtime' } },
    closed: ['apiVersion', 'runtime'],
  },
  RuntimeStartResult: {
    kinds: ['object'],
    required: ['runtime'],
    members: { runtime: { ref: 'Runtime' } },
    closed: ['runtime'],
  },
  RuntimeState: {
    kinds: ['object'],
    required: ['name', 'found', 'verdict'],
    members: {
      found: { kinds: ['boolean'] },
      name: { ref: 'Runtime' },
      verdict: { ref: 'RuntimeVerdict' },
    },
    closed: ['found', 'name', 'verdict'],
  },
  RuntimeVerdict: {
    kinds: ['string'],
    enum: ['answers', 'refuses', 'no-verdict'],
  },
  RuntimesStatusParams: {
    kinds: ['object'],
    required: ['apiVersion'],
    members: { apiVersion: { ref: 'ApiVersion' } },
    closed: ['apiVersion'],
  },
  RuntimesStatusResult: {
    kinds: ['object'],
    required: ['runtimes'],
    members: {
      chosen: { ref: 'Runtime' },
      preference: { ref: 'Runtime' },
      runtimes: { kinds: ['array'], items: { ref: 'RuntimeState' } },
    },
    closed: ['chosen', 'preference', 'runtimes'],
  },
  ScopedChannelName: {
    kinds: ['string'],
    enum: [
      'yield:representation-added',
      'yield:representation-removed',
      'mark:added',
      'mark:removed',
      'mark:body-updated',
      'mark:entity-tag-added',
      'mark:entity-tag-removed',
      'mark:archived',
      'mark:unarchived',
      'job:assigned',
      'job:cancel-accepted',
      'job:released',
      'job:completed',
      'job:failed',
      'job:cancelled',
    ],
  },
  ScoredResource: {
    kinds: ['object'],
    allOf: [
      { ref: 'ResourceDescriptor' },
      {
        kinds: ['object'],
        members: {
          matchReason: { kinds: ['string'] },
          score: { kinds: ['number'] },
        },
      },
    ],
  },
  SdkTelemetryTelemetry: {
    kinds: ['object'],
    required: ['$comment', 'spans', 'metrics'],
    members: {
      $comment: {
        kinds: ['string'],
        pattern: [
          { of: [[0, 1114111]], min: 0 },
          {
            of: [
              [0, 8],
              [14, 31],
              [33, 159],
              [161, 5759],
              [5761, 8191],
              [8203, 8231],
              [8234, 8238],
              [8240, 8286],
              [8288, 12287],
              [12289, 65278],
              [65280, 1114111],
            ],
            min: 1,
            max: 1,
          },
          { of: [[0, 1114111]], min: 0 },
        ],
      },
      metrics: {
        kinds: ['array'],
        minItems: 1,
        items: {
          kinds: ['object'],
          required: [
            'name',
            'transport',
            'instrument',
            'meaning',
            'attributes',
          ],
          members: {
            attributes: {
              kinds: ['array'],
              items: {
                kinds: ['object'],
                required: ['key'],
                members: {
                  key: {
                    kinds: ['string'],
                    pattern: [
                      { of: [[97, 122]], min: 1, max: 1 },
                      {
                        of: [
                          [95, 95],
                          [97, 122],
                        ],
                        min: 0,
                      },
                      {
                        either: [
                          [
                            { of: [[46, 46]], min: 1, max: 1 },
                            { of: [[97, 122]], min: 1, max: 1 },
                            {
                              of: [
                                [95, 95],
                                [97, 122],
                              ],
                              min: 0,
                            },
                          ],
                        ],
                        min: 0,
                      },
                    ],
                  },
                  only: { kinds: ['string'], minLength: 1 },
                  values: {
                    kinds: ['array'],
                    minItems: 1,
                    items: {
                      kinds: ['string', 'boolean'],
                      oneOf: [
                        { kinds: ['string'], minLength: 1 },
                        { kinds: ['boolean'] },
                      ],
                    },
                  },
                },
                closed: ['key', 'only', 'values'],
              },
            },
            instrument: {
              kinds: ['string'],
              enum: ['counter', 'up-down counter', 'gauge', 'histogram'],
            },
            meaning: { kinds: ['string'], minLength: 1 },
            name: { kinds: ['string'], minLength: 1 },
            transport: { kinds: ['string'], enum: ['bus', 'content'] },
          },
          closed: ['attributes', 'instrument', 'meaning', 'name', 'transport'],
        },
      },
      spans: {
        kinds: ['array'],
        minItems: 1,
        items: {
          kinds: ['object'],
          required: ['name', 'transport', 'kind', 'meaning', 'attributes'],
          members: {
            attributes: {
              kinds: ['array'],
              items: {
                kinds: ['object'],
                required: ['key'],
                members: {
                  key: {
                    kinds: ['string'],
                    pattern: [
                      { of: [[97, 122]], min: 1, max: 1 },
                      {
                        of: [
                          [95, 95],
                          [97, 122],
                        ],
                        min: 0,
                      },
                      {
                        either: [
                          [
                            { of: [[46, 46]], min: 1, max: 1 },
                            { of: [[97, 122]], min: 1, max: 1 },
                            {
                              of: [
                                [95, 95],
                                [97, 122],
                              ],
                              min: 0,
                            },
                          ],
                        ],
                        min: 0,
                      },
                    ],
                  },
                  only: { kinds: ['string'], minLength: 1 },
                  values: {
                    kinds: ['array'],
                    minItems: 1,
                    items: {
                      kinds: ['string', 'boolean'],
                      oneOf: [
                        { kinds: ['string'], minLength: 1 },
                        { kinds: ['boolean'] },
                      ],
                    },
                  },
                },
                closed: ['key', 'only', 'values'],
              },
            },
            kind: {
              kinds: ['string'],
              enum: ['client', 'consumer', 'internal', 'producer', 'server'],
            },
            meaning: { kinds: ['string'], minLength: 1 },
            name: { kinds: ['string'], minLength: 1 },
            transport: { kinds: ['string'], enum: ['bus', 'content'] },
          },
          closed: ['attributes', 'kind', 'meaning', 'name', 'transport'],
        },
      },
    },
    closed: ['$comment', 'metrics', 'spans'],
  },
  SearchState: {
    kinds: ['object'],
    required: ['results', 'isSearching'],
    members: {
      isSearching: { kinds: ['boolean'] },
      results: { kinds: ['array'] },
    },
    closed: ['isSearching', 'results'],
  },
  SecretRef: {
    kinds: ['object'],
    required: ['fromEnv'],
    members: {
      fromEnv: {
        kinds: ['string'],
        pattern: [
          {
            of: [
              [65, 90],
              [95, 95],
              [97, 122],
            ],
            min: 1,
            max: 1,
          },
          {
            of: [
              [48, 57],
              [65, 90],
              [95, 95],
              [97, 122],
            ],
            min: 0,
          },
        ],
      },
    },
    closed: ['fromEnv'],
  },
  Selector: {
    kinds: ['object'],
    oneOf: [
      { ref: 'TextPositionSelector' },
      { ref: 'TextQuoteSelector' },
      { ref: 'SvgSelector' },
      { ref: 'FragmentSelector' },
    ],
    discriminator: {
      property: 'type',
      mapping: {
        TextPositionSelector: 0,
        TextQuoteSelector: 1,
        SvgSelector: 2,
        FragmentSelector: 3,
      },
    },
  },
  SemanticMatch: {
    kinds: ['object'],
    required: ['text', 'resourceId', 'resourceName', 'score'],
    members: {
      annotationId: { ref: 'AnnotationId' },
      entityTypes: { kinds: ['array'], items: { kinds: ['string'] } },
      machineRead: { kinds: ['boolean'] },
      resourceId: { ref: 'ResourceId' },
      resourceName: { kinds: ['string'] },
      score: { kinds: ['number'] },
      text: { kinds: ['string'] },
    },
    held: [
      'annotationId',
      'entityTypes',
      'machineRead',
      'resourceId',
      'resourceName',
      'score',
      'text',
    ],
  },
  ServiceAddress: {
    kinds: ['object'],
    required: ['host', 'port'],
    members: {
      host: { kinds: ['string'], minLength: 1 },
      port: { kinds: ['integer'], minimum: 1, maximum: 65535 },
    },
    closed: ['host', 'port'],
  },
  ServiceContainer: {
    kinds: ['object'],
    required: ['name', 'image', 'memory', 'startedAt'],
    members: {
      image: { ref: 'Image' },
      memory: { ref: 'MemoryLimit' },
      name: { kinds: ['string'], minLength: 1 },
      startedAt: { kinds: ['string'] },
    },
    closed: ['image', 'memory', 'name', 'startedAt'],
  },
  ServiceGroup: {
    kinds: ['string'],
    enum: [
      'record',
      'index',
      'issuer',
      'knowledge-workers',
      'providers',
      'telemetry',
    ],
  },
  ServiceHostParams: {
    kinds: ['object'],
    required: ['apiVersion'],
    members: { apiVersion: { ref: 'ApiVersion' }, runtime: { ref: 'Runtime' } },
    closed: ['apiVersion', 'runtime'],
  },
  ServiceHostResult: {
    kinds: ['object'],
    required: ['runtime', 'address'],
    members: {
      address: { kinds: ['string'], minLength: 1 },
      runtime: { ref: 'Runtime' },
    },
    closed: ['address', 'runtime'],
  },
  ServiceIdentity: {
    kinds: ['object'],
    required: ['issuer'],
    members: { issuer: { kinds: ['string'], minLength: 1 } },
    closed: ['issuer'],
  },
  ServiceOutput: {
    kinds: ['object'],
    required: ['requestId', 'instance', 'stream', 'line'],
    members: {
      instance: { ref: 'RunInstance' },
      line: { kinds: ['string'] },
      requestId: { ref: 'RequestId' },
      stream: { ref: 'OutputStream' },
    },
    closed: ['instance', 'line', 'requestId', 'stream'],
  },
  ServiceRole: {
    kinds: ['string'],
    enum: [
      'gateway',
      'archivist',
      'dispatcher',
      'messaging',
      'librarian',
      'smelter',
      'weaver',
      'graph',
      'vectors',
      'identity',
      'identity-store',
      'worker',
      'inference',
      'embedding',
      'collector',
      'traces',
      'metrics',
    ],
  },
  ServiceRunParams: {
    kinds: ['object'],
    required: [
      'apiVersion',
      'target',
      'service',
      'instance',
      'environment',
      'mounts',
      'pathFirst',
      'ports',
    ],
    members: {
      apiVersion: { ref: 'ApiVersion' },
      args: { kinds: ['array'], items: { kinds: ['string'] } },
      document: { kinds: ['string'] },
      environment: { kinds: ['object'], values: { kinds: ['string'] } },
      instance: { ref: 'RunInstance' },
      mounts: {
        kinds: ['array'],
        items: {
          kinds: ['string'],
          pattern: [
            { of: [[47, 47]], min: 1, max: 1 },
            { of: [[0, 1114111]], min: 0 },
          ],
        },
      },
      pathFirst: {
        kinds: ['array'],
        items: {
          kinds: ['string'],
          pattern: [
            { of: [[47, 47]], min: 1, max: 1 },
            { of: [[0, 1114111]], min: 0 },
          ],
        },
      },
      ports: {
        kinds: ['array'],
        items: { kinds: ['integer'], minimum: 1, maximum: 9007199254740991 },
      },
      runtime: { ref: 'Runtime' },
      service: { ref: 'RunService' },
      target: { ref: 'LocalTarget' },
    },
    closed: [
      'apiVersion',
      'args',
      'document',
      'environment',
      'instance',
      'mounts',
      'pathFirst',
      'ports',
      'runtime',
      'service',
      'target',
    ],
  },
  ServiceRunResult: {
    kinds: ['object'],
    required: ['instance', 'exitCode', 'ranMs'],
    members: {
      exitCode: { kinds: ['integer'], minimum: 0, maximum: 9007199254740991 },
      instance: { ref: 'RunInstance' },
      ranMs: { kinds: ['integer'], minimum: 0, maximum: 9007199254740991 },
    },
    closed: ['exitCode', 'instance', 'ranMs'],
  },
  ServiceSignalParams: {
    kinds: ['object'],
    required: ['apiVersion', 'target', 'instance', 'signal'],
    members: {
      apiVersion: { ref: 'ApiVersion' },
      instance: { ref: 'RunInstance' },
      runtime: { ref: 'Runtime' },
      signal: { kinds: ['string'], enum: ['term', 'kill'] },
      target: { ref: 'LocalTarget' },
    },
    closed: ['apiVersion', 'instance', 'runtime', 'signal', 'target'],
  },
  ServiceSignalResult: {
    kinds: ['object'],
    required: ['delivered'],
    members: { delivered: { kinds: ['boolean'] } },
    closed: ['delivered'],
  },
  ServiceStarted: {
    kinds: ['object'],
    required: ['requestId', 'instance', 'container', 'address'],
    members: {
      address: { kinds: ['string'], minLength: 1 },
      container: { kinds: ['string'], minLength: 1 },
      documentPath: {
        kinds: ['string'],
        pattern: [
          { of: [[47, 47]], min: 1, max: 1 },
          { of: [[0, 1114111]], min: 0 },
        ],
      },
      instance: { ref: 'RunInstance' },
      requestId: { ref: 'RequestId' },
    },
    closed: ['address', 'container', 'documentPath', 'instance', 'requestId'],
  },
  ServiceStatus: {
    kinds: ['object'],
    required: ['role', 'group', 'state', 'healthy', 'counted'],
    members: {
      container: { ref: 'ServiceContainer' },
      containerState: { kinds: ['string'] },
      counted: { kinds: ['boolean'] },
      group: { ref: 'ServiceGroup' },
      healthy: { kinds: ['boolean'] },
      page: { kinds: ['string'] },
      probe: { kinds: ['string'] },
      product: { kinds: ['string'] },
      realm: { kinds: ['string'] },
      role: { ref: 'ServiceRole' },
      runsOn: { kinds: ['string'] },
      serves: { kinds: ['array'], items: { kinds: ['string'] } },
      state: {
        kinds: ['string'],
        enum: [
          'running',
          'stopped',
          'reachable',
          'unreachable',
          'absent',
          'not-configured',
          'unknown',
        ],
      },
      worker: { ref: 'WorkerName' },
    },
    closed: [
      'container',
      'containerState',
      'counted',
      'group',
      'healthy',
      'page',
      'probe',
      'product',
      'realm',
      'role',
      'runsOn',
      'serves',
      'state',
      'worker',
    ],
  },
  Session: {
    kinds: ['object'],
    required: ['state'],
    members: {
      email: { kinds: ['string'] },
      state: {
        kinds: ['string'],
        enum: ['valid', 'expired', 'unverified', 'none'],
      },
    },
    closed: ['email', 'state'],
  },
  SessionEndReason: { kinds: ['string'], enum: ['expired', 'refused'] },
  SessionEnded: {
    kinds: ['object'],
    required: ['reason'],
    members: { reason: { ref: 'SessionEndReason' } },
    closed: ['reason'],
  },
  SessionJoinedEvent: {
    kinds: ['object'],
    required: ['participant', 'connectionId'],
    members: {
      connectionId: { kinds: ['string'] },
      participant: { ref: 'UserId' },
    },
    held: ['connectionId', 'participant'],
  },
  SessionLeftEvent: {
    kinds: ['object'],
    required: ['participant', 'connectionId'],
    members: {
      connectionId: { kinds: ['string'] },
      participant: { ref: 'UserId' },
    },
    held: ['connectionId', 'participant'],
  },
  SessionOauth: {
    kinds: ['object'],
    required: ['$comment', 'clients', 'scopes'],
    members: {
      $comment: {
        kinds: ['string'],
        pattern: [
          { of: [[0, 1114111]], min: 0 },
          {
            of: [
              [0, 8],
              [14, 31],
              [33, 159],
              [161, 5759],
              [5761, 8191],
              [8203, 8231],
              [8234, 8238],
              [8240, 8286],
              [8288, 12287],
              [12289, 65278],
              [65280, 1114111],
            ],
            min: 1,
            max: 1,
          },
          { of: [[0, 1114111]], min: 0 },
        ],
      },
      clients: {
        kinds: ['array'],
        minItems: 1,
        items: {
          kinds: ['object'],
          required: ['name', 'id', 'docs'],
          members: {
            docs: {
              kinds: ['string'],
              pattern: [
                { of: [[0, 1114111]], min: 0 },
                {
                  of: [
                    [0, 8],
                    [14, 31],
                    [33, 159],
                    [161, 5759],
                    [5761, 8191],
                    [8203, 8231],
                    [8234, 8238],
                    [8240, 8286],
                    [8288, 12287],
                    [12289, 65278],
                    [65280, 1114111],
                  ],
                  min: 1,
                  max: 1,
                },
                { of: [[0, 1114111]], min: 0 },
              ],
            },
            id: { kinds: ['string'], minLength: 1 },
            name: { kinds: ['string'], minLength: 1 },
          },
          closed: ['docs', 'id', 'name'],
        },
      },
      scopes: {
        kinds: ['object'],
        required: ['value', 'docs'],
        members: {
          docs: {
            kinds: ['string'],
            pattern: [
              { of: [[0, 1114111]], min: 0 },
              {
                of: [
                  [0, 8],
                  [14, 31],
                  [33, 159],
                  [161, 5759],
                  [5761, 8191],
                  [8203, 8231],
                  [8234, 8238],
                  [8240, 8286],
                  [8288, 12287],
                  [12289, 65278],
                  [65280, 1114111],
                ],
                min: 1,
                max: 1,
              },
              { of: [[0, 1114111]], min: 0 },
            ],
          },
          value: { kinds: ['string'], minLength: 1 },
        },
        closed: ['docs', 'value'],
      },
    },
    closed: ['$comment', 'clients', 'scopes'],
  },
  Setting: {
    kinds: ['object'],
    required: ['name', 'default', 'appliesTo', 'values', 'settable'],
    members: {
      appliesTo: { kinds: ['string'], enum: ['machine', 'knowledge-base'] },
      changedBy: { kinds: ['string'] },
      default: { kinds: ['boolean'] },
      name: { kinds: ['string'] },
      settable: { kinds: ['boolean'] },
      values: { kinds: ['array'], items: { ref: 'SettingLine' } },
    },
    closed: ['appliesTo', 'changedBy', 'default', 'name', 'settable', 'values'],
  },
  SettingLine: {
    kinds: ['object'],
    required: ['value', 'source'],
    members: { source: { kinds: ['string'] }, value: { kinds: ['string'] } },
    closed: ['source', 'value'],
  },
  SettingsGetParams: {
    kinds: ['object'],
    required: ['apiVersion', 'name'],
    members: {
      apiVersion: { ref: 'ApiVersion' },
      default: { kinds: ['boolean'] },
      name: { kinds: ['string'], minLength: 1 },
      root: { kinds: ['string'], minLength: 1 },
    },
    closed: ['apiVersion', 'default', 'name', 'root'],
  },
  SettingsHoverDelayChangedEvent: {
    kinds: ['object'],
    required: ['hoverDelayMs'],
    members: {
      hoverDelayMs: {
        kinds: ['integer'],
        minimum: 0,
        maximum: 9007199254740991,
      },
    },
    held: ['hoverDelayMs'],
  },
  SettingsListParams: {
    kinds: ['object'],
    required: ['apiVersion'],
    members: {
      apiVersion: { ref: 'ApiVersion' },
      root: { kinds: ['string'], minLength: 1 },
    },
    closed: ['apiVersion', 'root'],
  },
  SettingsListResult: {
    kinds: ['object'],
    required: ['settings'],
    members: {
      root: { kinds: ['string'] },
      settings: { kinds: ['array'], items: { ref: 'Setting' } },
      unresolved: { kinds: ['string'] },
    },
    closed: ['root', 'settings', 'unresolved'],
  },
  SettingsLocaleChangedEvent: {
    kinds: ['object'],
    required: ['locale'],
    members: { locale: { kinds: ['string'] } },
    held: ['locale'],
  },
  SettingsPathParams: {
    kinds: ['object'],
    required: ['apiVersion', 'document'],
    members: {
      apiVersion: { ref: 'ApiVersion' },
      document: { kinds: ['string'], enum: ['worker', 'issuer', 'vectors'] },
    },
    closed: ['apiVersion', 'document'],
  },
  SettingsPathResult: {
    kinds: ['object'],
    required: ['path'],
    members: { path: { kinds: ['string'] } },
    closed: ['path'],
  },
  SettingsSetParams: {
    kinds: ['object'],
    required: ['apiVersion', 'name', 'value'],
    members: {
      apiVersion: { ref: 'ApiVersion' },
      default: { kinds: ['boolean'] },
      name: { kinds: ['string'], minLength: 1 },
      root: { kinds: ['string'], minLength: 1 },
      value: { kinds: ['string'], minLength: 1 },
    },
    closed: ['apiVersion', 'default', 'name', 'root', 'value'],
  },
  SettingsThemeChangedEvent: {
    kinds: ['object'],
    required: ['theme'],
    members: {
      theme: { kinds: ['string'], enum: ['light', 'dark', 'system'] },
    },
    held: ['theme'],
  },
  SettingsUnsetParams: {
    kinds: ['object'],
    required: ['apiVersion', 'name'],
    members: {
      apiVersion: { ref: 'ApiVersion' },
      default: { kinds: ['boolean'] },
      name: { kinds: ['string'], minLength: 1 },
      root: { kinds: ['string'], minLength: 1 },
    },
    closed: ['apiVersion', 'default', 'name', 'root'],
  },
  SignIn: {
    kinds: ['object'],
    required: ['token', 'obtainedAt', 'issuer', 'tokenEndpoint'],
    members: {
      email: { kinds: ['string'] },
      expiresAt: { kinds: ['string'] },
      issuer: { kinds: ['string'] },
      obtainedAt: { kinds: ['string'] },
      refreshToken: { kinds: ['string'] },
      revocationEndpoint: { kinds: ['string'] },
      token: { ref: 'AccessToken' },
      tokenEndpoint: { kinds: ['string'] },
    },
    held: [
      'email',
      'expiresAt',
      'issuer',
      'obtainedAt',
      'refreshToken',
      'revocationEndpoint',
      'token',
      'tokenEndpoint',
    ],
  },
  SignInOutcome: {
    kinds: ['object'],
    required: ['kb'],
    members: { expected: { ref: 'Expected' }, kb: { ref: 'KnowledgeBase' } },
    closed: ['expected', 'kb'],
  },
  SignInStoreNames: {
    kinds: ['object'],
    required: [
      '$comment',
      'document',
      'lock',
      'windowsLockOffsetHigh',
      'windowsLockLength',
    ],
    members: {
      $comment: {
        kinds: ['string'],
        pattern: [
          { of: [[0, 1114111]], min: 0 },
          {
            of: [
              [0, 8],
              [14, 31],
              [33, 159],
              [161, 5759],
              [5761, 8191],
              [8203, 8231],
              [8234, 8238],
              [8240, 8286],
              [8288, 12287],
              [12289, 65278],
              [65280, 1114111],
            ],
            min: 1,
            max: 1,
          },
          { of: [[0, 1114111]], min: 0 },
        ],
      },
      document: {
        kinds: ['object'],
        required: ['value', 'docs'],
        members: {
          docs: {
            kinds: ['string'],
            pattern: [
              { of: [[0, 1114111]], min: 0 },
              {
                of: [
                  [0, 8],
                  [14, 31],
                  [33, 159],
                  [161, 5759],
                  [5761, 8191],
                  [8203, 8231],
                  [8234, 8238],
                  [8240, 8286],
                  [8288, 12287],
                  [12289, 65278],
                  [65280, 1114111],
                ],
                min: 1,
                max: 1,
              },
              { of: [[0, 1114111]], min: 0 },
            ],
          },
          value: {
            kinds: ['string'],
            pattern: [
              { of: [[97, 122]], min: 1, max: 1 },
              {
                of: [
                  [45, 45],
                  [97, 122],
                ],
                min: 0,
              },
              { of: [[46, 46]], min: 1, max: 1 },
              { of: [[106, 106]], min: 1, max: 1 },
              { of: [[115, 115]], min: 1, max: 1 },
              { of: [[111, 111]], min: 1, max: 1 },
              { of: [[110, 110]], min: 1, max: 1 },
            ],
          },
        },
        closed: ['docs', 'value'],
      },
      lock: {
        kinds: ['object'],
        required: ['value', 'docs'],
        members: {
          docs: {
            kinds: ['string'],
            pattern: [
              { of: [[0, 1114111]], min: 0 },
              {
                of: [
                  [0, 8],
                  [14, 31],
                  [33, 159],
                  [161, 5759],
                  [5761, 8191],
                  [8203, 8231],
                  [8234, 8238],
                  [8240, 8286],
                  [8288, 12287],
                  [12289, 65278],
                  [65280, 1114111],
                ],
                min: 1,
                max: 1,
              },
              { of: [[0, 1114111]], min: 0 },
            ],
          },
          value: {
            kinds: ['string'],
            pattern: [
              { of: [[97, 122]], min: 1, max: 1 },
              {
                of: [
                  [45, 45],
                  [97, 122],
                ],
                min: 0,
              },
              { of: [[46, 46]], min: 1, max: 1 },
              { of: [[108, 108]], min: 1, max: 1 },
              { of: [[111, 111]], min: 1, max: 1 },
              { of: [[99, 99]], min: 1, max: 1 },
              { of: [[107, 107]], min: 1, max: 1 },
            ],
          },
        },
        closed: ['docs', 'value'],
      },
      windowsLockLength: {
        kinds: ['object'],
        required: ['value', 'docs'],
        members: {
          docs: {
            kinds: ['string'],
            pattern: [
              { of: [[0, 1114111]], min: 0 },
              {
                of: [
                  [0, 8],
                  [14, 31],
                  [33, 159],
                  [161, 5759],
                  [5761, 8191],
                  [8203, 8231],
                  [8234, 8238],
                  [8240, 8286],
                  [8288, 12287],
                  [12289, 65278],
                  [65280, 1114111],
                ],
                min: 1,
                max: 1,
              },
              { of: [[0, 1114111]], min: 0 },
            ],
          },
          value: { kinds: ['integer'], minimum: 1, maximum: 4294967295 },
        },
        closed: ['docs', 'value'],
      },
      windowsLockOffsetHigh: {
        kinds: ['object'],
        required: ['value', 'docs'],
        members: {
          docs: {
            kinds: ['string'],
            pattern: [
              { of: [[0, 1114111]], min: 0 },
              {
                of: [
                  [0, 8],
                  [14, 31],
                  [33, 159],
                  [161, 5759],
                  [5761, 8191],
                  [8203, 8231],
                  [8234, 8238],
                  [8240, 8286],
                  [8288, 12287],
                  [12289, 65278],
                  [65280, 1114111],
                ],
                min: 1,
                max: 1,
              },
              { of: [[0, 1114111]], min: 0 },
            ],
          },
          value: { kinds: ['integer'], minimum: 1, maximum: 4294967295 },
        },
        closed: ['docs', 'value'],
      },
    },
    closed: [
      '$comment',
      'document',
      'lock',
      'windowsLockLength',
      'windowsLockOffsetHigh',
    ],
  },
  SignInStoreOwnerOnly: {
    kinds: ['object'],
    required: [
      '$comment',
      'directoryMode',
      'fileMode',
      'directoryAccessList',
      'fileAccessList',
    ],
    members: {
      $comment: {
        kinds: ['string'],
        pattern: [
          { of: [[0, 1114111]], min: 0 },
          {
            of: [
              [0, 8],
              [14, 31],
              [33, 159],
              [161, 5759],
              [5761, 8191],
              [8203, 8231],
              [8234, 8238],
              [8240, 8286],
              [8288, 12287],
              [12289, 65278],
              [65280, 1114111],
            ],
            min: 1,
            max: 1,
          },
          { of: [[0, 1114111]], min: 0 },
        ],
      },
      directoryAccessList: {
        kinds: ['object'],
        required: ['value', 'docs'],
        members: {
          docs: {
            kinds: ['string'],
            pattern: [
              { of: [[0, 1114111]], min: 0 },
              {
                of: [
                  [0, 8],
                  [14, 31],
                  [33, 159],
                  [161, 5759],
                  [5761, 8191],
                  [8203, 8231],
                  [8234, 8238],
                  [8240, 8286],
                  [8288, 12287],
                  [12289, 65278],
                  [65280, 1114111],
                ],
                min: 1,
                max: 1,
              },
              { of: [[0, 1114111]], min: 0 },
            ],
          },
          value: {
            kinds: ['string'],
            pattern: [
              { of: [[68, 68]], min: 1, max: 1 },
              { of: [[58, 58]], min: 1, max: 1 },
              {
                of: [
                  [0, 8],
                  [14, 31],
                  [33, 159],
                  [161, 5759],
                  [5761, 8191],
                  [8203, 8231],
                  [8234, 8238],
                  [8240, 8286],
                  [8288, 12287],
                  [12289, 65278],
                  [65280, 1114111],
                ],
                min: 1,
              },
            ],
          },
        },
        closed: ['docs', 'value'],
      },
      directoryMode: {
        kinds: ['object'],
        required: ['value', 'docs'],
        members: {
          docs: {
            kinds: ['string'],
            pattern: [
              { of: [[0, 1114111]], min: 0 },
              {
                of: [
                  [0, 8],
                  [14, 31],
                  [33, 159],
                  [161, 5759],
                  [5761, 8191],
                  [8203, 8231],
                  [8234, 8238],
                  [8240, 8286],
                  [8288, 12287],
                  [12289, 65278],
                  [65280, 1114111],
                ],
                min: 1,
                max: 1,
              },
              { of: [[0, 1114111]], min: 0 },
            ],
          },
          value: {
            kinds: ['string'],
            pattern: [
              { of: [[48, 48]], min: 1, max: 1 },
              { of: [[48, 55]], min: 3, max: 3 },
            ],
          },
        },
        closed: ['docs', 'value'],
      },
      fileAccessList: {
        kinds: ['object'],
        required: ['value', 'docs'],
        members: {
          docs: {
            kinds: ['string'],
            pattern: [
              { of: [[0, 1114111]], min: 0 },
              {
                of: [
                  [0, 8],
                  [14, 31],
                  [33, 159],
                  [161, 5759],
                  [5761, 8191],
                  [8203, 8231],
                  [8234, 8238],
                  [8240, 8286],
                  [8288, 12287],
                  [12289, 65278],
                  [65280, 1114111],
                ],
                min: 1,
                max: 1,
              },
              { of: [[0, 1114111]], min: 0 },
            ],
          },
          value: {
            kinds: ['string'],
            pattern: [
              { of: [[68, 68]], min: 1, max: 1 },
              { of: [[58, 58]], min: 1, max: 1 },
              {
                of: [
                  [0, 8],
                  [14, 31],
                  [33, 159],
                  [161, 5759],
                  [5761, 8191],
                  [8203, 8231],
                  [8234, 8238],
                  [8240, 8286],
                  [8288, 12287],
                  [12289, 65278],
                  [65280, 1114111],
                ],
                min: 1,
              },
            ],
          },
        },
        closed: ['docs', 'value'],
      },
      fileMode: {
        kinds: ['object'],
        required: ['value', 'docs'],
        members: {
          docs: {
            kinds: ['string'],
            pattern: [
              { of: [[0, 1114111]], min: 0 },
              {
                of: [
                  [0, 8],
                  [14, 31],
                  [33, 159],
                  [161, 5759],
                  [5761, 8191],
                  [8203, 8231],
                  [8234, 8238],
                  [8240, 8286],
                  [8288, 12287],
                  [12289, 65278],
                  [65280, 1114111],
                ],
                min: 1,
                max: 1,
              },
              { of: [[0, 1114111]], min: 0 },
            ],
          },
          value: {
            kinds: ['string'],
            pattern: [
              { of: [[48, 48]], min: 1, max: 1 },
              { of: [[48, 55]], min: 3, max: 3 },
            ],
          },
        },
        closed: ['docs', 'value'],
      },
    },
    closed: [
      '$comment',
      'directoryAccessList',
      'directoryMode',
      'fileAccessList',
      'fileMode',
    ],
  },
  SignedIn: {
    kinds: ['object'],
    required: ['endpoint', 'description', 'session'],
    members: {
      description: { ref: 'KbDescription' },
      endpoint: { ref: 'KbEndpoint' },
      expectedDid: { ref: 'KbDid' },
      expectedName: { kinds: ['string'] },
      kbId: { kinds: ['string'] },
      session: { ref: 'StoredSession' },
    },
    closed: [
      'description',
      'endpoint',
      'expectedDid',
      'expectedName',
      'kbId',
      'session',
    ],
  },
  SmeltSettled: {
    kinds: ['object'],
    required: ['resourceId', 'contentChecksum', 'outcome'],
    members: {
      contentChecksum: { kinds: ['string'] },
      outcome: { kinds: ['string'], enum: ['indexed', 'skipped'] },
      reason: {
        kinds: ['string'],
        enum: [
          'no-extractor',
          'empty',
          'no-text-layer',
          'encrypted',
          'corrupt',
          'too-large',
          'language-not-taken',
        ],
      },
      resourceId: { ref: 'ResourceId' },
    },
    held: ['contentChecksum', 'outcome', 'reason', 'resourceId'],
  },
  SmelterChunking: {
    kinds: ['object'],
    required: ['chunkSize', 'overlap'],
    members: {
      chunkSize: { kinds: ['integer'], minimum: 1, maximum: 9007199254740991 },
      overlap: { kinds: ['integer'], minimum: 0, maximum: 9007199254740991 },
    },
    closed: ['chunkSize', 'overlap'],
  },
  SmelterConfig: {
    kinds: ['object'],
    required: [
      'kb',
      'gatewayUrl',
      'identity',
      'archivist',
      'embedding',
      'vectors',
      'chunking',
      'cursorsPath',
      'port',
      'logLevel',
      'logFormat',
    ],
    members: {
      archivist: { ref: 'ServiceAddress' },
      chunking: { ref: 'SmelterChunking' },
      cursorsPath: { ref: 'CursorsPath' },
      embedding: { ref: 'EmbeddingConfig' },
      gatewayUrl: { kinds: ['string'], minLength: 1 },
      identity: { ref: 'ServiceIdentity' },
      kb: { ref: 'KbIdentity' },
      logFormat: { ref: 'LogFormat' },
      logLevel: { ref: 'LogLevel' },
      port: { kinds: ['integer'], minimum: 1, maximum: 65535 },
      vectors: { ref: 'VectorsConfig' },
    },
    closed: [
      'archivist',
      'chunking',
      'cursorsPath',
      'embedding',
      'gatewayUrl',
      'identity',
      'kb',
      'logFormat',
      'logLevel',
      'port',
      'vectors',
    ],
  },
  SmelterHealth: {
    kinds: ['object'],
    required: [
      'status',
      'kb',
      'stream',
      'following',
      'eventsProcessed',
      'reconcile',
      'index',
    ],
    members: {
      eventsProcessed: {
        kinds: ['integer'],
        minimum: 0,
        maximum: 9007199254740991,
      },
      following: { ref: 'FollowerFollowing' },
      index: {
        kinds: ['object'],
        required: ['stamp', 'madeAnew'],
        members: {
          madeAnew: { kinds: ['boolean'] },
          stamp: {
            kinds: ['object'],
            required: ['embedding', 'chunking'],
            members: {
              chunking: { ref: 'SmelterChunking' },
              embedding: {
                kinds: ['object'],
                required: ['type', 'model'],
                members: {
                  model: { kinds: ['string'], minLength: 1 },
                  type: { kinds: ['string'], minLength: 1 },
                },
                closed: ['model', 'type'],
              },
            },
            closed: ['chunking', 'embedding'],
          },
        },
        closed: ['madeAnew', 'stamp'],
      },
      kb: { ref: 'KbDid' },
      reconcile: {
        kinds: ['object'],
        required: ['phase'],
        members: {
          error: { kinds: ['string'] },
          phase: {
            kinds: ['string'],
            enum: ['pending', 'running', 'done', 'failed'],
          },
          summary: { ref: 'SmelterReconcileSummary' },
        },
        closed: ['error', 'phase', 'summary'],
      },
      status: { kinds: ['string'], enum: ['ok'] },
      stream: { ref: 'ConnectionState' },
    },
    closed: [
      'eventsProcessed',
      'following',
      'index',
      'kb',
      'reconcile',
      'status',
      'stream',
    ],
  },
  SmelterReconcileSummary: {
    kinds: ['object'],
    required: [
      'resourcesEmbedded',
      'resourcesSkipped',
      'resourcesUnavailable',
      'resourcesFailed',
      'resourcesRestamped',
      'resourceVectorsDeleted',
      'annotationsEmbedded',
      'annotationsRestamped',
      'annotationVectorsDeleted',
      'resourcesEligible',
      'resourcesIndexed',
    ],
    members: {
      annotationVectorsDeleted: {
        kinds: ['integer'],
        minimum: 0,
        maximum: 9007199254740991,
      },
      annotationsEmbedded: {
        kinds: ['integer'],
        minimum: 0,
        maximum: 9007199254740991,
      },
      annotationsRestamped: {
        kinds: ['integer'],
        minimum: 0,
        maximum: 9007199254740991,
      },
      resourceVectorsDeleted: {
        kinds: ['integer'],
        minimum: 0,
        maximum: 9007199254740991,
      },
      resourcesEligible: {
        kinds: ['integer'],
        minimum: 0,
        maximum: 9007199254740991,
      },
      resourcesEmbedded: {
        kinds: ['integer'],
        minimum: 0,
        maximum: 9007199254740991,
      },
      resourcesFailed: {
        kinds: ['integer'],
        minimum: 0,
        maximum: 9007199254740991,
      },
      resourcesIndexed: {
        kinds: ['integer'],
        minimum: 0,
        maximum: 9007199254740991,
      },
      resourcesRestamped: {
        kinds: ['integer'],
        minimum: 0,
        maximum: 9007199254740991,
      },
      resourcesSkipped: {
        kinds: ['object'],
        values: { kinds: ['integer'], minimum: 0, maximum: 9007199254740991 },
      },
      resourcesUnavailable: {
        kinds: ['integer'],
        minimum: 0,
        maximum: 9007199254740991,
      },
    },
    closed: [
      'annotationVectorsDeleted',
      'annotationsEmbedded',
      'annotationsRestamped',
      'resourceVectorsDeleted',
      'resourcesEligible',
      'resourcesEmbedded',
      'resourcesFailed',
      'resourcesIndexed',
      'resourcesRestamped',
      'resourcesSkipped',
      'resourcesUnavailable',
    ],
  },
  SpecificResource: {
    kinds: ['object'],
    required: ['type', 'source'],
    members: {
      purpose: { ref: 'BodyPurpose' },
      selector: { ref: 'AnnotationSelector' },
      source: { ref: 'ResourceId' },
      type: { kinds: ['string'], enum: ['SpecificResource'] },
    },
    held: ['purpose', 'selector', 'source', 'type'],
  },
  StackApiVersion: { kinds: ['string'], enum: ['xynolog.org/v1alpha1'] },
  StackKnowledgeBase: {
    kinds: ['object'],
    required: ['apiVersion', 'kind', 'metadata', 'spec'],
    members: {
      apiVersion: { ref: 'StackApiVersion' },
      kind: { kinds: ['string'], enum: ['KnowledgeBase'] },
      metadata: { ref: 'Metadata' },
      spec: {
        kinds: ['object'],
        required: [
          'logLevel',
          'gateway',
          'dispatcher',
          'archivist',
          'messaging',
          'issuer',
        ],
        members: {
          archivist: {
            kinds: ['object'],
            required: ['image', 'resources'],
            members: {
              address: { ref: 'HostPort' },
              image: { ref: 'Image' },
              resources: { ref: 'Resources' },
            },
            closed: ['address', 'image', 'resources'],
          },
          dispatcher: {
            kinds: ['object'],
            required: ['image', 'resources'],
            members: {
              image: { ref: 'Image' },
              resources: { ref: 'Resources' },
            },
            closed: ['image', 'resources'],
          },
          gateway: {
            kinds: ['object'],
            required: ['image', 'resources', 'port', 'publicURL'],
            members: {
              image: { ref: 'Image' },
              port: { kinds: ['integer'], minimum: 1, maximum: 65535 },
              publicURL: { kinds: ['string'], minLength: 1 },
              resources: { ref: 'Resources' },
            },
            closed: ['image', 'port', 'publicURL', 'resources'],
          },
          issuer: {
            kinds: ['object'],
            required: ['subjectClaim'],
            members: {
              external: {
                kinds: ['object'],
                required: ['type', 'url'],
                members: {
                  type: { kinds: ['string'], minLength: 1 },
                  url: { kinds: ['string'], minLength: 1 },
                },
                closed: ['type', 'url'],
              },
              shared: {
                kinds: ['object'],
                required: ['accessTokenLifespan'],
                members: {
                  accessTokenLifespan: {
                    kinds: ['integer'],
                    minimum: 1,
                    maximum: 9007199254740991,
                  },
                },
                closed: ['accessTokenLifespan'],
              },
              subjectClaim: { kinds: ['string'], minLength: 1 },
            },
            closed: ['external', 'shared', 'subjectClaim'],
            oneOf: [
              { kinds: ['object'], required: ['shared'] },
              { kinds: ['object'], required: ['external'] },
            ],
          },
          logLevel: { ref: 'LogLevel' },
          messaging: {
            kinds: ['object'],
            required: ['jobs', 'signal'],
            members: {
              external: {
                kinds: ['object'],
                required: ['servers', 'user', 'password'],
                members: {
                  password: { ref: 'SecretRef' },
                  servers: { kinds: ['string'], minLength: 1 },
                  user: { ref: 'SecretRef' },
                },
                closed: ['password', 'servers', 'user'],
              },
              image: { ref: 'Image' },
              jobs: {
                kinds: ['object'],
                required: ['type'],
                members: { type: { kinds: ['string'], minLength: 1 } },
                closed: ['type'],
              },
              resources: { ref: 'Resources' },
              signal: {
                kinds: ['object'],
                required: ['type'],
                members: { type: { kinds: ['string'], minLength: 1 } },
                closed: ['type'],
              },
            },
            closed: ['external', 'image', 'jobs', 'resources', 'signal'],
            allOf: [{ ref: 'Runner' }],
          },
        },
        closed: [
          'archivist',
          'dispatcher',
          'gateway',
          'issuer',
          'logLevel',
          'messaging',
        ],
      },
    },
    closed: ['apiVersion', 'kind', 'metadata', 'spec'],
  },
  StackStartParams: {
    kinds: ['object'],
    required: ['apiVersion'],
    members: {
      apiVersion: { ref: 'ApiVersion' },
      codespaceName: { kinds: ['string'], minLength: 1 },
      config: { kinds: ['string'], minLength: 1 },
      dryRun: { kinds: ['boolean'] },
      group: { ref: 'ServiceGroup' },
      idleTimeout: { kinds: ['string'], minLength: 1 },
      machine: { kinds: ['string'], minLength: 1 },
      observe: { kinds: ['boolean'] },
      ollamaCache: { kinds: ['string'], enum: ['host', 'volume'] },
      retentionPeriod: { kinds: ['string'], minLength: 1 },
      runtime: { ref: 'Runtime' },
      service: { kinds: ['string'], minLength: 1 },
      target: { ref: 'Target' },
      worker: { ref: 'WorkerName' },
    },
    closed: [
      'apiVersion',
      'codespaceName',
      'config',
      'dryRun',
      'group',
      'idleTimeout',
      'machine',
      'observe',
      'ollamaCache',
      'retentionPeriod',
      'runtime',
      'service',
      'target',
      'worker',
    ],
  },
  StackStartResult: {
    kinds: ['object'],
    required: ['dryRun'],
    members: {
      dryRun: { kinds: ['boolean'] },
      knowledgeBase: { ref: 'KnowledgeBaseStatus' },
      shared: { kinds: ['array'], items: { ref: 'ServiceStatus' } },
    },
    closed: ['dryRun', 'knowledgeBase', 'shared'],
  },
  StackStopParams: {
    kinds: ['object'],
    required: ['apiVersion'],
    members: {
      apiVersion: { ref: 'ApiVersion' },
      delete: { kinds: ['boolean'] },
      deleteConfirmed: { kinds: ['boolean'] },
      dryRun: { kinds: ['boolean'] },
      group: { ref: 'ServiceGroup' },
      runtime: { ref: 'Runtime' },
      service: { kinds: ['string'], minLength: 1 },
      target: { ref: 'Target' },
      worker: { ref: 'WorkerName' },
    },
    closed: [
      'apiVersion',
      'delete',
      'deleteConfirmed',
      'dryRun',
      'group',
      'runtime',
      'service',
      'target',
      'worker',
    ],
  },
  StackStopResult: {
    kinds: ['object'],
    required: ['dryRun'],
    members: {
      dryRun: { kinds: ['boolean'] },
      knowledgeBases: {
        kinds: ['array'],
        items: { ref: 'KnowledgeBaseStatus' },
      },
      shared: { kinds: ['array'], items: { ref: 'ServiceStatus' } },
    },
    closed: ['dryRun', 'knowledgeBases', 'shared'],
  },
  StatusResponse: {
    kinds: ['object'],
    required: ['status', 'version', 'features', 'message'],
    members: {
      authenticatedAs: { kinds: ['string'] },
      features: {
        kinds: ['object'],
        required: ['semanticContent', 'collaboration'],
        members: {
          collaboration: { kinds: ['string'] },
          semanticContent: { kinds: ['string'] },
        },
        held: ['collaboration', 'semanticContent'],
      },
      message: { kinds: ['string'] },
      status: { kinds: ['string'] },
      version: { kinds: ['string'] },
    },
    held: ['authenticatedAs', 'features', 'message', 'status', 'version'],
  },
  StatusSnapshotParams: {
    kinds: ['object'],
    required: ['apiVersion'],
    members: {
      apiVersion: { ref: 'ApiVersion' },
      runtime: { ref: 'Runtime' },
      target: { ref: 'Target' },
    },
    closed: ['apiVersion', 'runtime', 'target'],
  },
  StatusSnapshotResult: {
    kinds: ['object'],
    required: ['knowledgeBases', 'shared'],
    members: {
      knowledgeBases: {
        kinds: ['array'],
        items: { ref: 'KnowledgeBaseStatus' },
      },
      shared: { kinds: ['array'], items: { ref: 'ServiceStatus' } },
    },
    closed: ['knowledgeBases', 'shared'],
  },
  StewardRulePart: {
    kinds: ['object'],
    required: ['word', 'of'],
    members: {
      not: { kinds: ['boolean'], enum: [true] },
      of: {
        kinds: ['array'],
        minItems: 1,
        items: {
          kinds: ['string'],
          pattern: [{ of: [[97, 122]], min: 1, max: 1 }],
        },
      },
      word: {
        kinds: ['string'],
        pattern: [
          { of: [[97, 122]], min: 1 },
          {
            either: [
              [
                { of: [[45, 45]], min: 1, max: 1 },
                { of: [[97, 122]], min: 1 },
              ],
            ],
            min: 0,
          },
        ],
      },
    },
    closed: ['not', 'of', 'word'],
  },
  StorageUriEntry: {
    kinds: ['object'],
    required: ['uri', 'resourceId'],
    members: { resourceId: { ref: 'ResourceId' }, uri: { kinds: ['string'] } },
    closed: ['resourceId', 'uri'],
  },
  StoredEventResponse: {
    kinds: ['object'],
    required: [
      'id',
      'type',
      'timestamp',
      'userId',
      'version',
      'payload',
      'metadata',
    ],
    members: {
      id: { kinds: ['string'] },
      instrument: {
        kinds: ['array'],
        minItems: 1,
        maxItems: 16,
        items: { ref: 'Instrument' },
      },
      metadata: { ref: 'EventMetadata' },
      payload: { kinds: ['object'] },
      resourceId: { ref: 'ResourceId' },
      timestamp: { kinds: ['string'] },
      type: { kinds: ['string'] },
      userId: { ref: 'UserId' },
      version: { kinds: ['integer'], minimum: 1, maximum: 9007199254740991 },
    },
    held: [
      'id',
      'instrument',
      'metadata',
      'payload',
      'resourceId',
      'timestamp',
      'type',
      'userId',
      'version',
    ],
  },
  StoredSession: {
    kinds: ['object'],
    required: ['access', 'refresh', 'clientId', 'tokenEndpoint'],
    members: {
      access: { ref: 'AccessToken' },
      clientId: { kinds: ['string'] },
      personKey: { kinds: ['string'] },
      refresh: { kinds: ['string'] },
      revocationEndpoint: { kinds: ['string'] },
      tokenEndpoint: { kinds: ['string'] },
    },
    held: [
      'access',
      'clientId',
      'personKey',
      'refresh',
      'revocationEndpoint',
      'tokenEndpoint',
    ],
  },
  SupportedMediaType: {
    kinds: ['string'],
    enum: [
      'text/plain',
      'text/markdown',
      'text/html',
      'text/css',
      'text/csv',
      'text/xml',
      'application/json',
      'application/xml',
      'application/yaml',
      'application/x-yaml',
      'application/pdf',
      'application/msword',
      'application/vnd.openxmlformats-officedocument.wordprocessingml.document',
      'application/vnd.ms-excel',
      'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
      'application/vnd.ms-powerpoint',
      'application/vnd.openxmlformats-officedocument.presentationml.presentation',
      'application/zip',
      'application/gzip',
      'application/x-tar',
      'application/x-7z-compressed',
      'application/octet-stream',
      'application/wasm',
      'image/png',
      'image/jpeg',
      'image/gif',
      'image/webp',
      'image/svg+xml',
      'image/bmp',
      'image/tiff',
      'image/x-icon',
      'application/vnd.apple.drawing',
      'application/vnd.xynolog.anchored-text+json',
      'video/mp4',
      'video/mpeg',
      'video/webm',
      'video/ogg',
      'video/quicktime',
      'video/x-msvideo',
      'audio/mpeg',
      'audio/wav',
      'audio/ogg',
      'audio/webm',
      'audio/aac',
      'audio/flac',
      'audio/mp4',
      'text/javascript',
      'application/javascript',
      'text/x-typescript',
      'application/typescript',
      'text/x-python',
      'text/x-java',
      'text/x-c',
      'text/x-c++',
      'text/x-csharp',
      'text/x-go',
      'text/x-rust',
      'text/x-ruby',
      'text/x-php',
      'text/x-swift',
      'text/x-kotlin',
      'text/x-shell',
      'font/woff',
      'font/woff2',
      'font/ttf',
      'font/otf',
    ],
  },
  SvgSelector: {
    kinds: ['object'],
    required: ['type', 'value'],
    members: {
      type: { kinds: ['string'], enum: ['SvgSelector'] },
      value: { kinds: ['string'] },
    },
    held: ['type', 'value'],
  },
  System: { kinds: ['string'], enum: ['macos', 'windows', 'other'] },
  TabCheck: {
    kinds: ['object'],
    oneOf: [
      {
        kinds: ['object'],
        required: ['verdict'],
        members: {
          verdict: {
            kinds: ['string'],
            enum: ['gone'],
            allOf: [{ ref: 'TabVerdict' }],
          },
        },
        closed: ['verdict'],
      },
      {
        kinds: ['object'],
        required: ['verdict', 'name'],
        members: {
          mediaType: { kinds: ['string'] },
          name: { kinds: ['string'] },
          verdict: {
            kinds: ['string'],
            enum: ['ready'],
            allOf: [{ ref: 'TabVerdict' }],
          },
        },
        closed: ['mediaType', 'name', 'verdict'],
      },
      {
        kinds: ['object'],
        required: ['verdict'],
        members: {
          verdict: {
            kinds: ['string'],
            enum: ['unknown'],
            allOf: [{ ref: 'TabVerdict' }],
          },
        },
        closed: ['verdict'],
      },
    ],
    discriminator: {
      property: 'verdict',
      mapping: { gone: 0, ready: 1, unknown: 2 },
    },
  },
  TabVerdict: { kinds: ['string'], enum: ['gone', 'ready', 'unknown'] },
  TagCategory: {
    kinds: ['object'],
    required: ['name', 'description', 'examples'],
    members: {
      description: { kinds: ['string'] },
      examples: { kinds: ['array'], items: { kinds: ['string'] } },
      name: { kinds: ['string'] },
    },
    held: ['description', 'examples', 'name'],
  },
  TagSchema: {
    kinds: ['object'],
    required: ['id', 'name', 'description', 'domain', 'tags'],
    members: {
      description: { kinds: ['string'] },
      domain: { kinds: ['string'] },
      id: { kinds: ['string'] },
      name: { kinds: ['string'] },
      tags: { kinds: ['array'], items: { ref: 'TagCategory' } },
    },
    held: ['description', 'domain', 'id', 'name', 'tags'],
  },
  TagSchemaAddedPayload: {
    kinds: ['object'],
    required: ['schema'],
    members: { schema: { ref: 'TagSchema' } },
    held: ['schema'],
  },
  TagSchemasProjection: {
    kinds: ['object'],
    required: ['tagSchemas'],
    members: { tagSchemas: { kinds: ['array'], items: { ref: 'TagSchema' } } },
    closed: ['tagSchemas'],
  },
  TaggingJobParams: {
    kinds: ['object'],
    required: ['motivation', 'schemaId', 'categories'],
    members: {
      categories: {
        kinds: ['array'],
        minItems: 1,
        items: { kinds: ['string'] },
      },
      language: { kinds: ['string'] },
      motivation: { kinds: ['string'], enum: ['tagging'] },
      schemaId: { kinds: ['string'], minLength: 1 },
      sourceLanguage: { kinds: ['string'] },
    },
    closed: [
      'categories',
      'language',
      'motivation',
      'schemaId',
      'sourceLanguage',
    ],
  },
  Target: {
    kinds: ['object'],
    required: ['kind'],
    members: {
      kind: { ref: 'KbPlacement' },
      repo: {
        kinds: ['string'],
        pattern: [
          {
            of: [
              [0, 8],
              [14, 31],
              [33, 46],
              [48, 159],
              [161, 5759],
              [5761, 8191],
              [8203, 8231],
              [8234, 8238],
              [8240, 8286],
              [8288, 12287],
              [12289, 65278],
              [65280, 1114111],
            ],
            min: 1,
          },
          { of: [[47, 47]], min: 1, max: 1 },
          {
            of: [
              [0, 8],
              [14, 31],
              [33, 46],
              [48, 159],
              [161, 5759],
              [5761, 8191],
              [8203, 8231],
              [8234, 8238],
              [8240, 8286],
              [8288, 12287],
              [12289, 65278],
              [65280, 1114111],
            ],
            min: 1,
          },
        ],
      },
      root: { kinds: ['string'], minLength: 1 },
    },
    closed: ['kind', 'repo', 'root'],
    oneOf: [
      {
        kinds: ['object'],
        members: { kind: { kinds: ['string'], enum: ['local'] } },
        held: ['kind'],
        notAll: [['repo']],
      },
      {
        kinds: ['object'],
        required: ['repo'],
        members: { kind: { kinds: ['string'], enum: ['codespace'] } },
        held: ['kind'],
        notAll: [['root']],
      },
    ],
  },
  TextPositionSelector: {
    kinds: ['object'],
    required: ['type', 'start', 'end'],
    members: {
      end: { kinds: ['integer'], minimum: 0, maximum: 9007199254740991 },
      start: { kinds: ['integer'], minimum: 0, maximum: 9007199254740991 },
      type: { kinds: ['string'], enum: ['TextPositionSelector'] },
    },
    held: ['end', 'start', 'type'],
  },
  TextQuoteSelector: {
    kinds: ['object'],
    required: ['type', 'exact'],
    members: {
      exact: { kinds: ['string'] },
      prefix: { kinds: ['string'] },
      suffix: { kinds: ['string'] },
      type: { kinds: ['string'], enum: ['TextQuoteSelector'] },
    },
    held: ['exact', 'prefix', 'suffix', 'type'],
  },
  TextSpan: {
    kinds: ['object'],
    required: ['start', 'end', 'exact'],
    members: {
      end: { kinds: ['integer'], minimum: 0, maximum: 9007199254740991 },
      exact: { kinds: ['string'] },
      prefix: { kinds: ['string'] },
      start: { kinds: ['integer'], minimum: 0, maximum: 9007199254740991 },
      suffix: { kinds: ['string'] },
    },
    closed: ['end', 'exact', 'prefix', 'start', 'suffix'],
  },
  TextualBody: {
    kinds: ['object'],
    required: ['type', 'value'],
    members: {
      format: { kinds: ['string'] },
      language: { kinds: ['string'] },
      purpose: { ref: 'BodyPurpose' },
      type: { kinds: ['string'], enum: ['TextualBody'] },
      value: { kinds: ['string'] },
    },
    held: ['format', 'language', 'purpose', 'type', 'value'],
  },
  ToolArgument: {
    items: { ref: 'ToolArgument' },
    values: { ref: 'ToolArgument' },
    notAll: [
      ['token'],
      ['cloneToken'],
      ['accessToken'],
      ['access_token'],
      ['refreshToken'],
      ['refresh_token'],
      ['apiKey'],
      ['api_key'],
      ['clientSecret'],
      ['client_secret'],
      ['secret'],
      ['password'],
      ['authorization'],
      ['Authorization'],
      ['x-api-key'],
      ['x-goog-api-key'],
    ],
  },
  ToolArguments: {
    kinds: ['object'],
    values: { ref: 'ToolArgument' },
    notAll: [
      ['token'],
      ['cloneToken'],
      ['accessToken'],
      ['access_token'],
      ['refreshToken'],
      ['refresh_token'],
      ['apiKey'],
      ['api_key'],
      ['clientSecret'],
      ['client_secret'],
      ['secret'],
      ['password'],
      ['authorization'],
      ['Authorization'],
      ['x-api-key'],
      ['x-goog-api-key'],
    ],
  },
  ToolCall: {
    kinds: ['object'],
    required: ['callId', 'tool', 'arguments'],
    members: {
      arguments: { ref: 'ToolArguments' },
      callId: { ref: 'CallId' },
      tool: { kinds: ['string'], minLength: 1 },
    },
    closed: ['arguments', 'callId', 'tool'],
  },
  ToolCallMade: {
    kinds: ['object'],
    required: ['callId', 'tool', 'arguments'],
    members: {
      arguments: { ref: 'ToolArguments' },
      callId: { ref: 'CallId' },
      result: { ref: 'ToolCallResult' },
      tool: { kinds: ['string'], minLength: 1 },
    },
    closed: ['arguments', 'callId', 'result', 'tool'],
  },
  ToolCallOutcome: {
    kinds: ['string'],
    enum: ['returned', 'failed', 'declined'],
  },
  ToolCallResult: {
    kinds: ['object'],
    required: ['outcome', 'told', 'by', 'returned'],
    members: {
      by: { ref: 'Agent' },
      instrument: {
        kinds: ['array'],
        minItems: 1,
        maxItems: 16,
        items: { ref: 'Instrument' },
      },
      outcome: { ref: 'ToolCallOutcome' },
      returned: { kinds: ['string'] },
      told: { kinds: ['string'] },
    },
    closed: ['by', 'instrument', 'outcome', 'returned', 'told'],
  },
  ToolCallsMade: {
    kinds: ['object'],
    required: ['calls', 'by', 'called'],
    members: {
      by: { ref: 'Agent' },
      called: { kinds: ['string'] },
      calls: { kinds: ['array'], minItems: 1, items: { ref: 'ToolCallMade' } },
      instrument: {
        kinds: ['array'],
        minItems: 1,
        maxItems: 16,
        items: { ref: 'Instrument' },
      },
      said: { kinds: ['string'], minLength: 1 },
    },
    closed: ['by', 'called', 'calls', 'instrument', 'said'],
  },
  ToolReturnedPayload: {
    kinds: ['object'],
    required: ['conversationId', 'runId', 'callId', 'outcome', 'told'],
    members: {
      callId: { ref: 'CallId' },
      conversationId: { ref: 'ConversationId' },
      outcome: { ref: 'ToolCallOutcome' },
      runId: { ref: 'RunId' },
      told: { kinds: ['string'] },
    },
    held: ['callId', 'conversationId', 'outcome', 'runId', 'told'],
  },
  ToolsCalledPayload: {
    kinds: ['object'],
    required: ['conversationId', 'runId', 'calls'],
    members: {
      calls: { kinds: ['array'], minItems: 1, items: { ref: 'ToolCall' } },
      conversationId: { ref: 'ConversationId' },
      runId: { ref: 'RunId' },
      said: { kinds: ['string'], minLength: 1 },
    },
    held: ['calls', 'conversationId', 'runId', 'said'],
  },
  TraceCarrier: {
    kinds: ['object'],
    required: ['traceparent'],
    members: {
      traceparent: { kinds: ['string'], minLength: 1 },
      tracestate: { kinds: ['string'], minLength: 1 },
    },
    closed: ['traceparent', 'tracestate'],
  },
  TurnAddedPayload: {
    kinds: ['object'],
    required: ['conversationId', 'turnId', 'message'],
    members: {
      conversationId: { ref: 'ConversationId' },
      message: { ref: 'ResourceAtChecksum' },
      priorTurnId: { ref: 'TurnId' },
      runId: { ref: 'RunId' },
      turnId: { ref: 'TurnId' },
    },
    held: ['conversationId', 'message', 'priorTurnId', 'runId', 'turnId'],
  },
  TurnId: {
    kinds: ['string'],
    pattern: [
      {
        of: [
          [45, 45],
          [48, 57],
          [65, 90],
          [95, 95],
          [97, 122],
        ],
        min: 1,
        max: 128,
      },
    ],
  },
  UnitCursor: {
    kinds: ['object'],
    required: ['next', 'size', 'found', 'emitted', 'errors'],
    members: {
      emitted: { kinds: ['integer'], minimum: 0, maximum: 9007199254740991 },
      errors: { kinds: ['integer'], minimum: 0, maximum: 9007199254740991 },
      found: { kinds: ['integer'], minimum: 0, maximum: 9007199254740991 },
      next: { kinds: ['integer'], minimum: 0, maximum: 9007199254740991 },
      size: { kinds: ['integer'], minimum: 1, maximum: 9007199254740991 },
    },
    held: ['emitted', 'errors', 'found', 'next', 'size'],
  },
  UnscopedChannelName: {
    kinds: ['string'],
    enum: [
      'yield:created',
      'yield:cloned',
      'yield:updated',
      'yield:moved',
      'yield:turn-added',
      'yield:create',
      'yield:clone-persist',
      'yield:update',
      'yield:clone',
      'yield:clone-token-requested',
      'yield:clone-resource-requested',
      'yield:clone-create',
      'yield:create-ok',
      'yield:create-failed',
      'yield:clone-persist-ok',
      'yield:clone-persist-failed',
      'yield:update-ok',
      'yield:update-failed',
      'yield:clone-token-generated',
      'yield:clone-token-failed',
      'yield:clone-resource-result',
      'yield:clone-resource-failed',
      'yield:clone-created',
      'yield:clone-create-failed',
      'yield:add-turn',
      'yield:add-turn-ok',
      'yield:add-turn-failed',
      'mark:conversation-named',
      'mark:create-request',
      'mark:delete',
      'mark:update-body',
      'mark:archive',
      'mark:unarchive',
      'mark:update-entity-types',
      'mark:create-ok',
      'mark:create-failed',
      'mark:commit',
      'mark:commit-ok',
      'mark:commit-failed',
      'mark:delete-ok',
      'mark:delete-failed',
      'mark:archive-ok',
      'mark:archive-failed',
      'mark:unarchive-ok',
      'mark:unarchive-failed',
      'mark:update-entity-types-ok',
      'mark:update-entity-types-failed',
      'mark:name-conversation',
      'mark:name-conversation-ok',
      'mark:name-conversation-failed',
      'mark:body-update-failed',
      'mark:requested',
      'mark:submit',
      'mark:create-error',
      'mark:delete-error',
      'bind:body-error',
      'frame:entity-type-added',
      'frame:tag-schema-added',
      'frame:add-entity-type',
      'frame:add-tag-schema',
      'frame:entity-type-add-ok',
      'frame:entity-type-add-failed',
      'frame:tag-schema-add-ok',
      'frame:tag-schema-add-failed',
      'principal:profiled',
      'principal:profile',
      'bind:initiate',
      'bind:update-body',
      'bind:body-updated',
      'bind:body-update-failed',
      'match:search-requested',
      'match:search-results',
      'match:search-failed',
      'match:resources-requested',
      'match:resources-result',
      'match:resources-failed',
      'match:limits-requested',
      'match:limits-result',
      'match:limits-failed',
      'gather:requested',
      'gather:complete',
      'gather:failed',
      'gather:resource-requested',
      'gather:resource-complete',
      'gather:resource-failed',
      'gather:summary-requested',
      'gather:summary-result',
      'gather:summary-failed',
      'gather:referenced-by-requested',
      'gather:referenced-by-result',
      'gather:referenced-by-failed',
      'gather:limits-requested',
      'gather:limits-result',
      'gather:limits-failed',
      'browse:resource-requested',
      'browse:resource-result',
      'browse:resource-failed',
      'browse:resources-requested',
      'browse:resources-result',
      'browse:resources-failed',
      'browse:annotation-requested',
      'browse:annotation-result',
      'browse:annotation-failed',
      'browse:events-requested',
      'browse:events-result',
      'browse:events-failed',
      'browse:annotation-history-requested',
      'browse:annotation-history-result',
      'browse:annotation-history-failed',
      'browse:entity-types-requested',
      'browse:entity-types-result',
      'browse:entity-types-failed',
      'browse:tag-schemas-requested',
      'browse:tag-schemas-result',
      'browse:tag-schemas-failed',
      'browse:engines-requested',
      'browse:engines-result',
      'browse:engines-failed',
      'browse:profiles-requested',
      'browse:profiles-result',
      'browse:profiles-failed',
      'browse:kb-requested',
      'browse:kb-result',
      'browse:kb-failed',
      'browse:directory-requested',
      'browse:directory-result',
      'browse:directory-failed',
      'browse:conversations-requested',
      'browse:conversations-result',
      'browse:conversations-failed',
      'browse:click',
      'browse:resource-open',
      'browse:resource-viewed',
      'browse:entity-type-clicked',
      'panel:toggle',
      'panel:open',
      'panel:close',
      'shell:sidebar-toggle',
      'tabs:close',
      'tabs:reorder',
      'nav:link-clicked',
      'nav:push',
      'nav:external',
      'beckon:hover',
      'beckon:focus',
      'beckon:sparkle',
      'job:append',
      'job:append-ok',
      'job:append-failed',
      'job:report-progress',
      'job:checkpoint',
      'job:announce',
      'job:status-requested',
      'job:list-requested',
      'job:create',
      'job:ask',
      'job:take',
      'job:claim',
      'job:settle',
      'job:cancel-requested',
      'job:register-workers',
      'job:workers-requested',
      'job:status-result',
      'job:status-failed',
      'job:list-result',
      'job:list-failed',
      'job:created',
      'job:create-failed',
      'job:ask-ok',
      'job:ask-failed',
      'job:take-ok',
      'job:take-failed',
      'job:claimed',
      'job:claim-failed',
      'job:settle-ok',
      'job:settle-failed',
      'job:cancel-ok',
      'job:cancel-failed',
      'job:register-workers-ok',
      'job:register-workers-failed',
      'job:workers-result',
      'job:workers-failed',
      'conversation:run-started',
      'conversation:tools-called',
      'conversation:tool-returned',
      'conversation:run-ended',
      'conversation:start-run',
      'conversation:start-run-ok',
      'conversation:start-run-failed',
      'conversation:call-tools',
      'conversation:call-tools-ok',
      'conversation:call-tools-failed',
      'conversation:return-tool',
      'conversation:return-tool-ok',
      'conversation:return-tool-failed',
      'conversation:end-run',
      'conversation:end-run-ok',
      'conversation:end-run-failed',
      'weave:applied',
      'smelt:settled',
      'weave:rebuild',
      'weave:rebuild-ok',
      'weave:rebuild-failed',
      'settings:theme-changed',
      'settings:line-numbers-toggled',
      'settings:locale-changed',
      'settings:hover-delay-changed',
      'bus:resume-gap',
      'session:joined',
      'session:left',
    ],
  },
  UpdateAnnotationBodyRequest: {
    kinds: ['object'],
    required: ['resourceId', 'operations'],
    members: {
      operations: {
        kinds: ['array'],
        minItems: 1,
        items: { ref: 'BodyOperation' },
      },
      resourceId: { ref: 'ResourceId' },
    },
    held: ['operations', 'resourceId'],
  },
  UploadProgress: {
    kinds: ['object'],
    oneOf: [
      {
        kinds: ['object'],
        required: ['phase'],
        members: {
          phase: { kinds: ['string'], enum: ['started'] },
          totalBytes: {
            kinds: ['integer'],
            minimum: 0,
            maximum: 9007199254740991,
          },
        },
        closed: ['phase', 'totalBytes'],
      },
      {
        kinds: ['object'],
        required: ['phase', 'bytesUploaded'],
        members: {
          bytesUploaded: {
            kinds: ['integer'],
            minimum: 0,
            maximum: 9007199254740991,
          },
          phase: { kinds: ['string'], enum: ['progress'] },
          totalBytes: {
            kinds: ['integer'],
            minimum: 0,
            maximum: 9007199254740991,
          },
        },
        closed: ['bytesUploaded', 'phase', 'totalBytes'],
      },
      {
        kinds: ['object'],
        required: ['phase', 'resourceId'],
        members: {
          phase: { kinds: ['string'], enum: ['finished'] },
          resourceId: { ref: 'ResourceId' },
        },
        closed: ['phase', 'resourceId'],
      },
    ],
    discriminator: {
      property: 'phase',
      mapping: { started: 0, progress: 1, finished: 2 },
    },
  },
  UserAction: {
    kinds: ['object'],
    required: ['requestId', 'verificationUri', 'userCode', 'expiresInSeconds'],
    members: {
      expiresInSeconds: {
        kinds: ['integer'],
        minimum: 0,
        maximum: 9007199254740991,
      },
      requestId: { ref: 'RequestId' },
      userCode: { kinds: ['string'] },
      verificationUri: { kinds: ['string'] },
      verificationUriComplete: { kinds: ['string'] },
    },
    closed: [
      'expiresInSeconds',
      'requestId',
      'userCode',
      'verificationUri',
      'verificationUriComplete',
    ],
  },
  UserId: {
    kinds: ['string'],
    pattern: [
      { of: [[100, 100]], min: 1, max: 1 },
      { of: [[105, 105]], min: 1, max: 1 },
      { of: [[100, 100]], min: 1, max: 1 },
      { of: [[58, 58]], min: 1, max: 1 },
      {
        of: [
          [0, 8],
          [14, 31],
          [33, 159],
          [161, 5759],
          [5761, 8191],
          [8203, 8231],
          [8234, 8238],
          [8240, 8286],
          [8288, 12287],
          [12289, 65278],
          [65280, 1114111],
        ],
        min: 1,
      },
    ],
  },
  UserResponse: {
    kinds: ['object'],
    required: ['did', 'email', 'name', 'image', 'domain'],
    members: {
      did: { ref: 'UserId' },
      domain: { kinds: ['string'] },
      email: { kinds: ['string', 'null'] },
      image: { kinds: ['string', 'null'] },
      name: { kinds: ['string', 'null'] },
    },
    held: ['did', 'domain', 'email', 'image', 'name'],
  },
  VectorStore: {
    kinds: ['object'],
    required: ['apiVersion', 'kind', 'metadata', 'spec'],
    members: {
      apiVersion: { ref: 'StackApiVersion' },
      kind: { kinds: ['string'], enum: ['VectorStore'] },
      metadata: { ref: 'Metadata' },
      spec: {
        kinds: ['object'],
        required: ['type', 'image', 'resources', 'port'],
        members: {
          image: { ref: 'Image' },
          port: { kinds: ['integer'], minimum: 1, maximum: 65535 },
          resources: { ref: 'Resources' },
          type: { kinds: ['string'], minLength: 1 },
        },
        closed: ['image', 'port', 'resources', 'type'],
      },
    },
    closed: ['apiVersion', 'kind', 'metadata', 'spec'],
  },
  VectorsConfig: {
    kinds: ['object'],
    oneOf: [{ ref: 'QdrantVectorsConfig' }, { ref: 'MemoryVectorsConfig' }],
    discriminator: { property: 'type', mapping: { qdrant: 0, memory: 1 } },
  },
  VoyageEmbeddingConfig: {
    kinds: ['object'],
    required: ['type', 'model', 'endpoint', 'apiKeyEnv'],
    members: {
      apiKeyEnv: { kinds: ['string'], minLength: 1 },
      endpoint: { kinds: ['string'], minLength: 1 },
      model: { kinds: ['string'], minLength: 1 },
      type: { kinds: ['string'], enum: ['voyage'] },
    },
    closed: ['apiKeyEnv', 'endpoint', 'model', 'type'],
  },
  WeaveApplied: {
    kinds: ['object'],
    required: ['resourceId', 'sequenceNumber'],
    members: {
      resourceId: { ref: 'ResourceId' },
      sequenceNumber: {
        kinds: ['integer'],
        minimum: 1,
        maximum: 9007199254740991,
      },
    },
    held: ['resourceId', 'sequenceNumber'],
  },
  WeaveRebuildCommand: {
    kinds: ['object'],
    members: { _userId: { ref: 'UserId' }, resourceId: { ref: 'ResourceId' } },
    held: ['_userId', 'resourceId'],
  },
  WeaverConfig: {
    kinds: ['object'],
    required: [
      'kb',
      'gatewayUrl',
      'identity',
      'archivist',
      'graph',
      'cursorsPath',
      'port',
      'logLevel',
      'logFormat',
    ],
    members: {
      archivist: { ref: 'ServiceAddress' },
      cursorsPath: { ref: 'CursorsPath' },
      gatewayUrl: { kinds: ['string'], minLength: 1 },
      graph: { ref: 'GraphConfig' },
      identity: { ref: 'ServiceIdentity' },
      kb: { ref: 'KbIdentity' },
      logFormat: { ref: 'LogFormat' },
      logLevel: { ref: 'LogLevel' },
      port: { kinds: ['integer'], minimum: 1, maximum: 65535 },
    },
    closed: [
      'archivist',
      'cursorsPath',
      'gatewayUrl',
      'graph',
      'identity',
      'kb',
      'logFormat',
      'logLevel',
      'port',
    ],
  },
  WeaverHealth: {
    kinds: ['object'],
    required: ['status', 'kb', 'following', 'reconcile'],
    members: {
      following: { ref: 'FollowerFollowing' },
      kb: { ref: 'KbDid' },
      reconcile: {
        kinds: ['object'],
        required: ['phase'],
        members: {
          error: { kinds: ['string'] },
          phase: {
            kinds: ['string'],
            enum: ['pending', 'running', 'done', 'failed'],
          },
          summary: {
            kinds: ['object'],
            required: [
              'resourcesChecked',
              'conversationsChecked',
              'divergent',
              'healed',
              'healFailures',
              'orphaned',
            ],
            members: {
              conversationsChecked: {
                kinds: ['integer'],
                minimum: 0,
                maximum: 9007199254740991,
              },
              divergent: {
                kinds: ['integer'],
                minimum: 0,
                maximum: 9007199254740991,
              },
              healFailures: {
                kinds: ['integer'],
                minimum: 0,
                maximum: 9007199254740991,
              },
              healed: {
                kinds: ['integer'],
                minimum: 0,
                maximum: 9007199254740991,
              },
              orphaned: {
                kinds: ['integer'],
                minimum: 0,
                maximum: 9007199254740991,
              },
              resourcesChecked: {
                kinds: ['integer'],
                minimum: 0,
                maximum: 9007199254740991,
              },
            },
            closed: [
              'conversationsChecked',
              'divergent',
              'healFailures',
              'healed',
              'orphaned',
              'resourcesChecked',
            ],
          },
        },
        closed: ['error', 'phase', 'summary'],
      },
      status: { kinds: ['string'], enum: ['ok'] },
    },
    closed: ['following', 'kb', 'reconcile', 'status'],
  },
  WorkerActiveJob: {
    kinds: ['object'],
    required: ['jobId', 'type', 'since'],
    members: {
      jobId: { ref: 'JobId' },
      since: { kinds: ['string'] },
      type: { ref: 'JobType' },
    },
    closed: ['jobId', 'since', 'type'],
  },
  WorkerConfig: {
    kinds: ['object'],
    required: [
      'knowledgeBases',
      'modelCatalogue',
      'port',
      'logLevel',
      'logFormat',
    ],
    members: {
      knowledgeBases: {
        kinds: ['array'],
        minItems: 1,
        items: { ref: 'WorkerKnowledgeBaseConfig' },
      },
      logFormat: { ref: 'LogFormat' },
      logLevel: { ref: 'LogLevel' },
      modelCatalogue: { kinds: ['string'], minLength: 1 },
      port: { kinds: ['integer'], minimum: 1, maximum: 65535 },
    },
    closed: [
      'knowledgeBases',
      'logFormat',
      'logLevel',
      'modelCatalogue',
      'port',
    ],
  },
  WorkerEngineConfig: {
    kinds: ['object'],
    oneOf: [
      { ref: 'WorkerModelEngineConfig' },
      { ref: 'WorkerReaderEngineConfig' },
    ],
  },
  WorkerEngineHealth: {
    kinds: ['object'],
    required: [
      'jobs',
      'lastQueuedEventAt',
      'lastClaimAt',
      'lastFinishedAt',
      'lastActivityAt',
      'activeJob',
      'jobsCompleted',
    ],
    members: {
      activeJob: {
        kinds: ['object', 'null'],
        oneOf: [{ kinds: ['null'] }, { ref: 'WorkerActiveJob' }],
      },
      engine: { ref: 'Engine' },
      jobs: { kinds: ['array'], minItems: 1, items: { ref: 'JobFilter' } },
      jobsCompleted: {
        kinds: ['integer'],
        minimum: 0,
        maximum: 9007199254740991,
      },
      lastActivityAt: { kinds: ['string', 'null'] },
      lastClaimAt: { kinds: ['string', 'null'] },
      lastFinishedAt: { kinds: ['string', 'null'] },
      lastQueuedEventAt: { kinds: ['string', 'null'] },
    },
    closed: [
      'activeJob',
      'engine',
      'jobs',
      'jobsCompleted',
      'lastActivityAt',
      'lastClaimAt',
      'lastFinishedAt',
      'lastQueuedEventAt',
    ],
  },
  WorkerHealth: {
    kinds: ['object'],
    required: ['status', 'knowledgeBases'],
    members: {
      knowledgeBases: {
        kinds: ['array'],
        minItems: 1,
        items: { ref: 'WorkerKnowledgeBaseHealth' },
      },
      status: { kinds: ['string'], enum: ['ok'] },
    },
    closed: ['knowledgeBases', 'status'],
  },
  WorkerKnowledgeBase: {
    kinds: ['object'],
    required: ['did', 'on', 'jobs'],
    members: {
      did: { ref: 'KbDid' },
      jobs: { ref: 'JobEngines' },
      on: { kinds: ['boolean'] },
      root: { kinds: ['string'] },
    },
    closed: ['did', 'jobs', 'on', 'root'],
  },
  WorkerKnowledgeBaseConfig: {
    kinds: ['object'],
    required: ['domain', 'gatewayUrl', 'identity', 'engines'],
    members: {
      domain: { kinds: ['string'], minLength: 1 },
      engines: {
        kinds: ['array'],
        minItems: 1,
        items: { ref: 'WorkerEngineConfig' },
      },
      gatewayUrl: { kinds: ['string'], minLength: 1 },
      identity: {
        kinds: ['object'],
        required: ['issuer', 'clientId'],
        members: {
          clientId: { kinds: ['string'], minLength: 1 },
          issuer: { kinds: ['string'], minLength: 1 },
        },
        closed: ['clientId', 'issuer'],
      },
    },
    closed: ['domain', 'engines', 'gatewayUrl', 'identity'],
  },
  WorkerKnowledgeBaseHealth: {
    kinds: ['object'],
    required: ['domain', 'state'],
    members: {
      did: { kinds: ['string'], minLength: 1 },
      domain: { kinds: ['string'], minLength: 1 },
      engines: {
        kinds: ['array'],
        minItems: 1,
        items: { ref: 'WorkerEngineHealth' },
      },
      state: { kinds: ['string'], enum: ['starting', 'working', 'refused'] },
    },
    closed: ['did', 'domain', 'engines', 'state'],
  },
  WorkerModelEngineConfig: {
    kinds: ['object'],
    required: ['engine', 'jobs', 'baseUrl'],
    members: {
      apiKeyEnv: { kinds: ['string'], minLength: 1 },
      baseUrl: { kinds: ['string'], minLength: 1 },
      engine: { ref: 'Engine' },
      jobs: { kinds: ['array'], minItems: 1, items: { ref: 'JobFilter' } },
    },
    closed: ['apiKeyEnv', 'baseUrl', 'engine', 'jobs'],
  },
  WorkerName: {
    kinds: ['string'],
    pattern: [
      {
        of: [
          [48, 57],
          [97, 122],
        ],
        min: 1,
        max: 1,
      },
      {
        either: [
          [
            {
              of: [
                [45, 45],
                [48, 57],
                [97, 122],
              ],
              min: 0,
              max: 38,
            },
            {
              of: [
                [48, 57],
                [97, 122],
              ],
              min: 1,
              max: 1,
            },
          ],
        ],
        min: 0,
        max: 1,
      },
    ],
  },
  WorkerPool: {
    kinds: ['object'],
    required: ['apiVersion', 'kind', 'metadata', 'spec'],
    members: {
      apiVersion: { ref: 'StackApiVersion' },
      kind: { kinds: ['string'], enum: ['WorkerPool'] },
      metadata: { ref: 'Metadata' },
      spec: {
        kinds: ['object'],
        required: ['logLevel', 'worker'],
        members: {
          logLevel: { ref: 'LogLevel' },
          worker: {
            kinds: ['object'],
            required: ['image', 'resources'],
            members: {
              image: { ref: 'Image' },
              resources: { ref: 'Resources' },
            },
            closed: ['image', 'resources'],
          },
          workers: {
            kinds: ['array'],
            minItems: 1,
            items: {
              kinds: ['object'],
              required: ['name', 'providers', 'jobs'],
              members: {
                jobs: { ref: 'JobEngines' },
                name: { ref: 'WorkerName' },
                providers: {
                  kinds: ['object'],
                  values: { ref: 'Provider' },
                  minMembers: 1,
                  names: { ref: 'InferenceProvider' },
                },
              },
              closed: ['jobs', 'name', 'providers'],
            },
          },
        },
        closed: ['logLevel', 'worker', 'workers'],
      },
    },
    closed: ['apiVersion', 'kind', 'metadata', 'spec'],
  },
  WorkerReaderEngineConfig: {
    kinds: ['object'],
    required: ['reads'],
    members: {
      reads: {
        kinds: ['array'],
        minItems: 1,
        items: { ref: 'DerivedTextMediaType' },
      },
    },
    closed: ['reads'],
  },
  WorkerVitals: {
    kinds: ['object'],
    required: [
      'lastQueuedEventAt',
      'lastClaimAt',
      'lastFinishedAt',
      'lastActivityAt',
      'activeJob',
      'jobsCompleted',
    ],
    members: {
      activeJob: {
        kinds: ['object', 'null'],
        oneOf: [{ kinds: ['null'] }, { ref: 'WorkerActiveJob' }],
      },
      jobsCompleted: {
        kinds: ['integer'],
        minimum: 0,
        maximum: 9007199254740991,
      },
      lastActivityAt: { kinds: ['string', 'null'] },
      lastClaimAt: { kinds: ['string', 'null'] },
      lastFinishedAt: { kinds: ['string', 'null'] },
      lastQueuedEventAt: { kinds: ['string', 'null'] },
    },
    closed: [
      'activeJob',
      'jobsCompleted',
      'lastActivityAt',
      'lastClaimAt',
      'lastFinishedAt',
      'lastQueuedEventAt',
    ],
  },
  WorkersAddParams: {
    kinds: ['object'],
    required: ['apiVersion', 'name', 'inference'],
    members: {
      apiVersion: { ref: 'ApiVersion' },
      inference: { kinds: ['string'], enum: ['anthropic', 'ollama'] },
      model: { kinds: ['string'], minLength: 1 },
      name: { ref: 'WorkerName' },
    },
    closed: ['apiVersion', 'inference', 'model', 'name'],
  },
  WorkersGiveParams: {
    kinds: ['object'],
    required: ['apiVersion', 'name', 'target'],
    members: {
      apiVersion: { ref: 'ApiVersion' },
      name: { ref: 'WorkerName' },
      target: { ref: 'LocalTarget' },
    },
    closed: ['apiVersion', 'name', 'target'],
  },
  WorkersListParams: {
    kinds: ['object'],
    required: ['apiVersion'],
    members: { apiVersion: { ref: 'ApiVersion' } },
    closed: ['apiVersion'],
  },
  WorkersListResult: {
    kinds: ['object'],
    required: ['workers'],
    members: { workers: { kinds: ['array'], items: { ref: 'MachineWorker' } } },
    closed: ['workers'],
  },
  WorkersRemoveParams: {
    kinds: ['object'],
    required: ['apiVersion', 'name'],
    members: { apiVersion: { ref: 'ApiVersion' }, name: { ref: 'WorkerName' } },
    closed: ['apiVersion', 'name'],
  },
  WorkersWithdrawParams: {
    kinds: ['object'],
    required: ['apiVersion', 'name', 'target'],
    members: {
      apiVersion: { ref: 'ApiVersion' },
      name: { ref: 'WorkerName' },
      target: { ref: 'LocalTarget' },
    },
    closed: ['apiVersion', 'name', 'target'],
  },
  WorkloadStatus: {
    kinds: ['object'],
    members: {
      ledger: {
        kinds: ['object'],
        required: ['claims', 'capacity'],
        members: {
          capacity: {
            kinds: ['integer'],
            minimum: 1,
            maximum: 9007199254740991,
          },
          claims: { kinds: ['integer'], minimum: 0, maximum: 9007199254740991 },
        },
        closed: ['capacity', 'claims'],
      },
      queue: {
        kinds: ['object'],
        required: ['pending', 'running'],
        members: {
          completed: {
            kinds: ['integer'],
            minimum: 0,
            maximum: 9007199254740991,
          },
          failed: { kinds: ['integer'], minimum: 0, maximum: 9007199254740991 },
          pending: {
            kinds: ['integer'],
            minimum: 0,
            maximum: 9007199254740991,
          },
          running: {
            kinds: ['integer'],
            minimum: 0,
            maximum: 9007199254740991,
          },
        },
        closed: ['completed', 'failed', 'pending', 'running'],
      },
    },
    closed: ['ledger', 'queue'],
  },
  YieldAddTurnCommand: {
    kinds: ['object'],
    required: ['conversationId', 'turnId', 'resourceId'],
    members: {
      _userId: { ref: 'UserId' },
      conversationId: { ref: 'ConversationId' },
      instrument: {
        kinds: ['array'],
        minItems: 1,
        maxItems: 16,
        items: { ref: 'Instrument' },
      },
      priorTurnId: { ref: 'TurnId' },
      resourceId: { ref: 'ResourceId' },
      runId: { ref: 'RunId' },
      turnId: { ref: 'TurnId' },
    },
    held: [
      '_userId',
      'conversationId',
      'instrument',
      'priorTurnId',
      'resourceId',
      'runId',
      'turnId',
    ],
  },
  YieldCloneCreateCommand: {
    kinds: ['object'],
    required: [
      'token',
      'name',
      'storageUri',
      'contentChecksum',
      'byteSize',
      'format',
    ],
    members: {
      _userId: { ref: 'UserId' },
      archiveOriginal: { kinds: ['boolean'] },
      byteSize: { kinds: ['integer'], minimum: 0, maximum: 9007199254740991 },
      contentChecksum: { kinds: ['string'] },
      format: { ref: 'ContentFormat' },
      instrument: {
        kinds: ['array'],
        minItems: 1,
        maxItems: 16,
        items: { ref: 'Instrument' },
      },
      name: { kinds: ['string'], minLength: 1, maxLength: 1024 },
      storageUri: { kinds: ['string'] },
      token: { kinds: ['string'] },
    },
    held: [
      '_userId',
      'archiveOriginal',
      'byteSize',
      'contentChecksum',
      'format',
      'instrument',
      'name',
      'storageUri',
      'token',
    ],
  },
  YieldCloneCreated: {
    kinds: ['object'],
    required: ['response'],
    members: { response: { ref: 'YieldedResource' } },
    held: ['response'],
  },
  YieldClonePersistCommand: {
    kinds: ['object'],
    required: [
      'name',
      'storageUri',
      'contentChecksum',
      'byteSize',
      'format',
      'parentResourceId',
    ],
    members: {
      _userId: { ref: 'UserId' },
      byteSize: { kinds: ['integer'], minimum: 0, maximum: 9007199254740991 },
      contentChecksum: { kinds: ['string'] },
      entityTypes: { kinds: ['array'], items: { kinds: ['string'] } },
      format: { ref: 'ContentFormat' },
      instrument: {
        kinds: ['array'],
        minItems: 1,
        maxItems: 16,
        items: { ref: 'Instrument' },
      },
      language: { kinds: ['string'] },
      name: { kinds: ['string'], minLength: 1, maxLength: 1024 },
      parentResourceId: { ref: 'ResourceId' },
      storageUri: { kinds: ['string'] },
    },
    held: [
      '_userId',
      'byteSize',
      'contentChecksum',
      'entityTypes',
      'format',
      'instrument',
      'language',
      'name',
      'parentResourceId',
      'storageUri',
    ],
  },
  YieldClonePersistOk: {
    kinds: ['object'],
    required: ['response'],
    members: { response: { ref: 'YieldedResource' } },
    held: ['response'],
  },
  YieldCloneResourceRequest: {
    kinds: ['object'],
    required: ['token'],
    members: { token: { kinds: ['string'] } },
    held: ['token'],
  },
  YieldCloneTokenRequest: {
    kinds: ['object'],
    required: ['resourceId'],
    members: { resourceId: { ref: 'ResourceId' } },
    held: ['resourceId'],
  },
  YieldCreateCommand: {
    kinds: ['object'],
    required: ['name', 'storageUri', 'contentChecksum', 'byteSize', 'format'],
    members: {
      _userId: { ref: 'UserId' },
      attempt: { ref: 'JobAttempt' },
      byteSize: { kinds: ['integer'], minimum: 0, maximum: 9007199254740991 },
      contentChecksum: { kinds: ['string'] },
      entityTypes: { kinds: ['array'], items: { kinds: ['string'] } },
      format: { ref: 'ContentFormat' },
      generatedFrom: {
        kinds: ['object'],
        members: {
          annotationId: { ref: 'AnnotationId' },
          resourceId: { ref: 'ResourceId' },
        },
        held: ['annotationId', 'resourceId'],
      },
      generationPrompt: { kinds: ['string'] },
      instrument: {
        kinds: ['array'],
        minItems: 1,
        maxItems: 16,
        items: { ref: 'Instrument' },
      },
      isDraft: { kinds: ['boolean'] },
      jobId: { ref: 'JobId' },
      language: { kinds: ['string'] },
      name: { kinds: ['string'], minLength: 1, maxLength: 1024 },
      originatedFrom: { ref: 'ResourceOrigin' },
      storageUri: { kinds: ['string'] },
    },
    held: [
      '_userId',
      'attempt',
      'byteSize',
      'contentChecksum',
      'entityTypes',
      'format',
      'generatedFrom',
      'generationPrompt',
      'instrument',
      'isDraft',
      'jobId',
      'language',
      'name',
      'originatedFrom',
      'storageUri',
    ],
  },
  YieldCreateOk: {
    kinds: ['object'],
    required: ['response'],
    members: { response: { ref: 'YieldedResource' } },
    held: ['response'],
  },
  YieldJobDescription: {
    kinds: ['object'],
    required: ['jobType', 'params'],
    members: {
      jobType: { kinds: ['string'], enum: ['yield'] },
      params: { ref: 'YieldJobParams' },
      resourceId: { ref: 'ResourceId' },
    },
    closed: ['jobType', 'params', 'resourceId'],
    oneOf: [
      {
        kinds: ['object'],
        members: {
          params: {
            kinds: ['object'],
            members: { yields: { kinds: ['string'], enum: ['resource'] } },
            held: ['yields'],
          },
        },
        held: ['params'],
        notAll: [['resourceId']],
      },
      {
        kinds: ['object'],
        required: ['resourceId'],
        members: {
          params: {
            kinds: ['object'],
            members: { yields: { kinds: ['string'], enum: ['anchored-text'] } },
            held: ['yields'],
          },
        },
        held: ['params'],
      },
    ],
  },
  YieldJobDone: {
    kinds: ['object'],
    required: ['truncated', 'citations', 'citationsDropped'],
    members: {
      citations: { kinds: ['integer'], minimum: 0, maximum: 9007199254740991 },
      citationsDropped: {
        kinds: ['integer'],
        minimum: 0,
        maximum: 9007199254740991,
      },
      truncated: { kinds: ['boolean'] },
    },
    closed: ['citations', 'citationsDropped', 'truncated'],
  },
  YieldJobFilter: {
    kinds: ['object'],
    required: ['jobType', 'params'],
    members: {
      jobType: { kinds: ['string'], enum: ['yield'] },
      params: {
        kinds: ['object'],
        required: ['yields'],
        members: {
          mediaType: { ref: 'DerivedTextMediaType' },
          yields: { ref: 'JobYield' },
        },
        closed: ['mediaType', 'yields'],
        oneOf: [
          {
            kinds: ['object'],
            members: { yields: { kinds: ['string'], enum: ['resource'] } },
            held: ['yields'],
            notAll: [['mediaType']],
          },
          {
            kinds: ['object'],
            required: ['mediaType'],
            members: { yields: { kinds: ['string'], enum: ['anchored-text'] } },
            held: ['yields'],
          },
        ],
      },
    },
    closed: ['jobType', 'params'],
  },
  YieldJobParams: {
    kinds: ['object'],
    oneOf: [{ ref: 'GenerationJobParams' }, { ref: 'AnchoredTextJobParams' }],
    discriminator: {
      property: 'yields',
      mapping: { resource: 0, 'anchored-text': 1 },
    },
  },
  YieldJobRequest: {
    kinds: ['object'],
    oneOf: [{ ref: 'GenerationJobRequest' }, { ref: 'AnchoredTextJobParams' }],
    discriminator: {
      property: 'yields',
      mapping: { resource: 0, 'anchored-text': 1 },
    },
  },
  YieldJobResult: {
    kinds: ['object'],
    oneOf: [
      { ref: 'YieldJobDone' },
      { ref: 'AnchoredTextJobDone' },
      { ref: 'JobDeclined' },
    ],
  },
  YieldUpdateCommand: {
    kinds: ['object'],
    required: ['resourceId', 'storageUri', 'contentChecksum', 'byteSize'],
    members: {
      _userId: { ref: 'UserId' },
      byteSize: { kinds: ['integer'], minimum: 0, maximum: 9007199254740991 },
      contentChecksum: { kinds: ['string'] },
      instrument: {
        kinds: ['array'],
        minItems: 1,
        maxItems: 16,
        items: { ref: 'Instrument' },
      },
      resourceId: { ref: 'ResourceId' },
      storageUri: { kinds: ['string'] },
    },
    held: [
      '_userId',
      'byteSize',
      'contentChecksum',
      'instrument',
      'resourceId',
      'storageUri',
    ],
  },
  YieldUpdateOk: {
    kinds: ['object'],
    required: ['response'],
    members: { response: { ref: 'YieldedResource' } },
    held: ['response'],
  },
  YieldedResource: {
    kinds: ['object'],
    required: ['resourceId'],
    members: { resourceId: { ref: 'ResourceId' } },
    held: ['resourceId'],
  },
};
