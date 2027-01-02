// Generated from the model of each table of protocol/specs/src, its schemas, its OpenAPI documents and its conformance corpus (Loaders.Catalog); do not edit.
// Regenerate: make generate (codegen/lib/loaders/typescript.ml)

import { printed, printedJson, printedSuite } from './printed-tree';
import type { Json, SuiteCase } from './printed-tree';
import type { Shape, components, tables } from '@xynolog/core';

export type { Json, SuiteCase } from './printed-tree';

export type AnnotationsBuilderCasesUnstated = {
  cases: string[];
  resources: string[];
};

export type AnnotationsBuilderCasesMotivation =
  'assessing' | 'commenting' | 'highlighting' | 'linking' | 'tagging';

export type AnnotationsBuilderCasesTextBuilt = {
  why: string;
  text: string;
  resourceId: string;
  motivation: AnnotationsBuilderCasesMotivation;
  span: Json;
  body?: Json;
  annotation: Json;
};

export type AnnotationsBuilderCasesSpan = {
  start: number;
  end: number;
  exact: string;
  prefix?: string;
  suffix?: string;
};

export type AnnotationsBuilderCasesTextRefused = {
  why: string;
  text: string;
  resourceId: string;
  motivation: AnnotationsBuilderCasesMotivation;
  span: AnnotationsBuilderCasesSpan;
  body?: Json;
  refused: string;
};

export type AnnotationsBuilderCasesPdfBuilt = {
  why: string;
  anchored: Json;
  resourceId: string;
  motivation: AnnotationsBuilderCasesMotivation;
  span: Json;
  body?: Json;
  annotation: Json;
};

export type AnnotationsBuilderCasesPdfRefused = {
  why: string;
  anchored: Json;
  resourceId: string;
  motivation: AnnotationsBuilderCasesMotivation;
  span: AnnotationsBuilderCasesSpan;
  body?: Json;
  refused: string;
};

export type AnnotationsBuilderCasesCasesItem =
  | AnnotationsBuilderCasesTextBuilt
  | AnnotationsBuilderCasesTextRefused
  | AnnotationsBuilderCasesPdfBuilt
  | AnnotationsBuilderCasesPdfRefused;

export type AnnotationsBuilderCasesResourcesItem = {
  why: string;
  resourceId: string;
  motivation: AnnotationsBuilderCasesMotivation;
  body?: Json;
  annotation: Json;
};

export type AnnotationsBuilderCasesTable = {
  $comment: string;
  unstated: AnnotationsBuilderCasesUnstated;
  builders: string[];
  cases: AnnotationsBuilderCasesCasesItem[];
  resources: AnnotationsBuilderCasesResourcesItem[];
};

const annotationsBuilderCasesUnstatedShape: Shape = {
  kinds: ['object'],
  required: ['cases', 'resources'],
  members: {
    cases: { kinds: ['array'], items: { kinds: ['string'] } },
    resources: { kinds: ['array'], items: { kinds: ['string'] } },
  },
  closed: ['cases', 'resources'],
};

const annotationsBuilderCasesMotivationShape: Shape = {
  kinds: ['string'],
  enum: ['assessing', 'commenting', 'highlighting', 'linking', 'tagging'],
};

const annotationsBuilderCasesTextBuiltShape: Shape = {
  kinds: ['object'],
  required: ['why', 'text', 'resourceId', 'motivation', 'span', 'annotation'],
  members: {
    why: { kinds: ['string'] },
    text: { kinds: ['string'] },
    resourceId: { kinds: ['string'] },
    motivation: annotationsBuilderCasesMotivationShape,
    span: {},
    body: {},
    annotation: {},
  },
  closed: [
    'why',
    'text',
    'resourceId',
    'motivation',
    'span',
    'body',
    'annotation',
  ],
};

const annotationsBuilderCasesSpanShape: Shape = {
  kinds: ['object'],
  required: ['start', 'end', 'exact'],
  members: {
    start: { kinds: ['number'] },
    end: { kinds: ['number'] },
    exact: { kinds: ['string'] },
    prefix: { kinds: ['string'] },
    suffix: { kinds: ['string'] },
  },
  closed: ['start', 'end', 'exact', 'prefix', 'suffix'],
};

const annotationsBuilderCasesTextRefusedShape: Shape = {
  kinds: ['object'],
  required: ['why', 'text', 'resourceId', 'motivation', 'span', 'refused'],
  members: {
    why: { kinds: ['string'] },
    text: { kinds: ['string'] },
    resourceId: { kinds: ['string'] },
    motivation: annotationsBuilderCasesMotivationShape,
    span: annotationsBuilderCasesSpanShape,
    body: {},
    refused: { kinds: ['string'] },
  },
  closed: [
    'why',
    'text',
    'resourceId',
    'motivation',
    'span',
    'body',
    'refused',
  ],
};

const annotationsBuilderCasesPdfBuiltShape: Shape = {
  kinds: ['object'],
  required: [
    'why',
    'anchored',
    'resourceId',
    'motivation',
    'span',
    'annotation',
  ],
  members: {
    why: { kinds: ['string'] },
    anchored: {},
    resourceId: { kinds: ['string'] },
    motivation: annotationsBuilderCasesMotivationShape,
    span: {},
    body: {},
    annotation: {},
  },
  closed: [
    'why',
    'anchored',
    'resourceId',
    'motivation',
    'span',
    'body',
    'annotation',
  ],
};

const annotationsBuilderCasesPdfRefusedShape: Shape = {
  kinds: ['object'],
  required: ['why', 'anchored', 'resourceId', 'motivation', 'span', 'refused'],
  members: {
    why: { kinds: ['string'] },
    anchored: {},
    resourceId: { kinds: ['string'] },
    motivation: annotationsBuilderCasesMotivationShape,
    span: annotationsBuilderCasesSpanShape,
    body: {},
    refused: { kinds: ['string'] },
  },
  closed: [
    'why',
    'anchored',
    'resourceId',
    'motivation',
    'span',
    'body',
    'refused',
  ],
};

const annotationsBuilderCasesCasesItemShape: Shape = {
  oneOf: [
    annotationsBuilderCasesTextBuiltShape,
    annotationsBuilderCasesTextRefusedShape,
    annotationsBuilderCasesPdfBuiltShape,
    annotationsBuilderCasesPdfRefusedShape,
  ],
};

const annotationsBuilderCasesResourcesItemShape: Shape = {
  kinds: ['object'],
  required: ['why', 'resourceId', 'motivation', 'annotation'],
  members: {
    why: { kinds: ['string'] },
    resourceId: { kinds: ['string'] },
    motivation: annotationsBuilderCasesMotivationShape,
    body: {},
    annotation: {},
  },
  closed: ['why', 'resourceId', 'motivation', 'body', 'annotation'],
};

const annotationsBuilderCasesTableShape: Shape = {
  kinds: ['object'],
  required: ['$comment', 'unstated', 'builders', 'cases', 'resources'],
  members: {
    $comment: { kinds: ['string'] },
    unstated: annotationsBuilderCasesUnstatedShape,
    builders: { kinds: ['array'], items: { kinds: ['string'] } },
    cases: { kinds: ['array'], items: annotationsBuilderCasesCasesItemShape },
    resources: {
      kinds: ['array'],
      items: annotationsBuilderCasesResourcesItemShape,
    },
  },
  closed: ['$comment', 'unstated', 'builders', 'cases', 'resources'],
};

/** protocol/specs/src/annotations/builder-cases.json, read as its table's model. */
export function annotationsBuilderCases(
  root: string,
): AnnotationsBuilderCasesTable {
  return printed<AnnotationsBuilderCasesTable>(
    root,
    'specs/src/annotations/builder-cases.json',
    annotationsBuilderCasesTableShape,
  );
}

export type AnnotationsIdCasesMotivation =
  'assessing' | 'commenting' | 'highlighting' | 'linking' | 'tagging';

export type AnnotationsIdCasesDerived = {
  why: string;
  resourceId: string;
  motivation: AnnotationsIdCasesMotivation;
  anchor: string;
  body?: Json;
  id: string;
};

export type AnnotationsIdCasesRefused = {
  why: string;
  resourceId: string;
  motivation: AnnotationsIdCasesMotivation;
  anchor: string;
  body: Json;
  refused: true;
};

export type AnnotationsIdCasesCasesItem =
  AnnotationsIdCasesDerived | AnnotationsIdCasesRefused;

export type AnnotationsIdCasesTable = {
  $comment: string;
  cases: AnnotationsIdCasesCasesItem[];
};

const annotationsIdCasesMotivationShape: Shape = {
  kinds: ['string'],
  enum: ['assessing', 'commenting', 'highlighting', 'linking', 'tagging'],
};

const annotationsIdCasesDerivedShape: Shape = {
  kinds: ['object'],
  required: ['why', 'resourceId', 'motivation', 'anchor', 'id'],
  members: {
    why: { kinds: ['string'] },
    resourceId: { kinds: ['string'] },
    motivation: annotationsIdCasesMotivationShape,
    anchor: { kinds: ['string'] },
    body: {},
    id: { kinds: ['string'] },
  },
  closed: ['why', 'resourceId', 'motivation', 'anchor', 'body', 'id'],
};

const annotationsIdCasesRefusedShape: Shape = {
  kinds: ['object'],
  required: ['why', 'resourceId', 'motivation', 'anchor', 'body', 'refused'],
  members: {
    why: { kinds: ['string'] },
    resourceId: { kinds: ['string'] },
    motivation: annotationsIdCasesMotivationShape,
    anchor: { kinds: ['string'] },
    body: {},
    refused: { enum: [true] },
  },
  closed: ['why', 'resourceId', 'motivation', 'anchor', 'body', 'refused'],
};

const annotationsIdCasesCasesItemShape: Shape = {
  oneOf: [annotationsIdCasesDerivedShape, annotationsIdCasesRefusedShape],
};

const annotationsIdCasesTableShape: Shape = {
  kinds: ['object'],
  required: ['$comment', 'cases'],
  members: {
    $comment: { kinds: ['string'] },
    cases: { kinds: ['array'], items: annotationsIdCasesCasesItemShape },
  },
  closed: ['$comment', 'cases'],
};

/** protocol/specs/src/annotations/id-cases.json, read as its table's model. */
export function annotationsIdCases(root: string): AnnotationsIdCasesTable {
  return printed<AnnotationsIdCasesTable>(
    root,
    'specs/src/annotations/id-cases.json',
    annotationsIdCasesTableShape,
  );
}

export type AnnotationsMediaFragmentCasesUnit = 'pixel' | 'percent';

export type AnnotationsMediaFragmentCasesRegion = {
  unit: AnnotationsMediaFragmentCasesUnit;
  x: number;
  y: number;
  width: number;
  height: number;
};

export type AnnotationsMediaFragmentCasesFound = {
  start: number;
  end: number | null;
  region: AnnotationsMediaFragmentCasesRegion | null;
};

export type AnnotationsMediaFragmentCasesReadItem = {
  why: string;
  fragment: string;
  found: AnnotationsMediaFragmentCasesFound | null;
};

export type AnnotationsMediaFragmentCasesWrittenItem = {
  why: string;
  start: number;
  end: number;
  fragment: string | null;
};

export type AnnotationsMediaFragmentCasesTable = {
  $comment: string;
  read: AnnotationsMediaFragmentCasesReadItem[];
  written: AnnotationsMediaFragmentCasesWrittenItem[];
};

const annotationsMediaFragmentCasesUnitShape: Shape = {
  kinds: ['string'],
  enum: ['pixel', 'percent'],
};

const annotationsMediaFragmentCasesRegionShape: Shape = {
  kinds: ['object'],
  required: ['unit', 'x', 'y', 'width', 'height'],
  members: {
    unit: annotationsMediaFragmentCasesUnitShape,
    x: { kinds: ['integer'] },
    y: { kinds: ['integer'] },
    width: { kinds: ['integer'] },
    height: { kinds: ['integer'] },
  },
  closed: ['unit', 'x', 'y', 'width', 'height'],
};

const annotationsMediaFragmentCasesFoundShape: Shape = {
  kinds: ['object'],
  required: ['start', 'end', 'region'],
  members: {
    start: { kinds: ['number'] },
    end: { oneOf: [{ kinds: ['number'] }, { kinds: ['null'] }] },
    region: {
      oneOf: [annotationsMediaFragmentCasesRegionShape, { kinds: ['null'] }],
    },
  },
  closed: ['start', 'end', 'region'],
};

const annotationsMediaFragmentCasesReadItemShape: Shape = {
  kinds: ['object'],
  required: ['why', 'fragment', 'found'],
  members: {
    why: { kinds: ['string'] },
    fragment: { kinds: ['string'] },
    found: {
      oneOf: [annotationsMediaFragmentCasesFoundShape, { kinds: ['null'] }],
    },
  },
  closed: ['why', 'fragment', 'found'],
};

const annotationsMediaFragmentCasesWrittenItemShape: Shape = {
  kinds: ['object'],
  required: ['why', 'start', 'end', 'fragment'],
  members: {
    why: { kinds: ['string'] },
    start: { kinds: ['number'] },
    end: { kinds: ['number'] },
    fragment: { oneOf: [{ kinds: ['string'] }, { kinds: ['null'] }] },
  },
  closed: ['why', 'start', 'end', 'fragment'],
};

const annotationsMediaFragmentCasesTableShape: Shape = {
  kinds: ['object'],
  required: ['$comment', 'read', 'written'],
  members: {
    $comment: { kinds: ['string'] },
    read: {
      kinds: ['array'],
      items: annotationsMediaFragmentCasesReadItemShape,
    },
    written: {
      kinds: ['array'],
      items: annotationsMediaFragmentCasesWrittenItemShape,
    },
  },
  closed: ['$comment', 'read', 'written'],
};

/** protocol/specs/src/annotations/media-fragment-cases.json, read as its table's model. */
export function annotationsMediaFragmentCases(
  root: string,
): AnnotationsMediaFragmentCasesTable {
  return printed<AnnotationsMediaFragmentCasesTable>(
    root,
    'specs/src/annotations/media-fragment-cases.json',
    annotationsMediaFragmentCasesTableShape,
  );
}

export type AnnotationsPdfFragmentCasesPdfCoordinate = {
  page: number;
  x: number;
  y: number;
  width: number;
  height: number;
};

export type AnnotationsPdfFragmentCasesReadItem = {
  why: string;
  selector: Json;
  rectangle: AnnotationsPdfFragmentCasesPdfCoordinate | null;
};

export type AnnotationsPdfFragmentCasesWritten = {
  why: string;
  rectangle: AnnotationsPdfFragmentCasesPdfCoordinate;
  selector: Json;
};

export type AnnotationsPdfFragmentCasesRefused = {
  why: string;
  rectangle: Json;
  refused: true;
};

export type AnnotationsPdfFragmentCasesWrittenItem =
  AnnotationsPdfFragmentCasesWritten | AnnotationsPdfFragmentCasesRefused;

export type AnnotationsPdfFragmentCasesTable = {
  $comment: string;
  functions: string[];
  read: AnnotationsPdfFragmentCasesReadItem[];
  written: AnnotationsPdfFragmentCasesWrittenItem[];
};

const annotationsPdfFragmentCasesPdfCoordinateShape: Shape = {
  kinds: ['object'],
  required: ['page', 'x', 'y', 'width', 'height'],
  members: {
    page: { kinds: ['integer'] },
    x: { kinds: ['number'] },
    y: { kinds: ['number'] },
    width: { kinds: ['number'] },
    height: { kinds: ['number'] },
  },
  closed: ['page', 'x', 'y', 'width', 'height'],
};

const annotationsPdfFragmentCasesReadItemShape: Shape = {
  kinds: ['object'],
  required: ['why', 'selector', 'rectangle'],
  members: {
    why: { kinds: ['string'] },
    selector: {},
    rectangle: {
      oneOf: [
        annotationsPdfFragmentCasesPdfCoordinateShape,
        { kinds: ['null'] },
      ],
    },
  },
  closed: ['why', 'selector', 'rectangle'],
};

const annotationsPdfFragmentCasesWrittenShape: Shape = {
  kinds: ['object'],
  required: ['why', 'rectangle', 'selector'],
  members: {
    why: { kinds: ['string'] },
    rectangle: annotationsPdfFragmentCasesPdfCoordinateShape,
    selector: {},
  },
  closed: ['why', 'rectangle', 'selector'],
};

const annotationsPdfFragmentCasesRefusedShape: Shape = {
  kinds: ['object'],
  required: ['why', 'rectangle', 'refused'],
  members: {
    why: { kinds: ['string'] },
    rectangle: {},
    refused: { enum: [true] },
  },
  closed: ['why', 'rectangle', 'refused'],
};

const annotationsPdfFragmentCasesWrittenItemShape: Shape = {
  oneOf: [
    annotationsPdfFragmentCasesWrittenShape,
    annotationsPdfFragmentCasesRefusedShape,
  ],
};

const annotationsPdfFragmentCasesTableShape: Shape = {
  kinds: ['object'],
  required: ['$comment', 'functions', 'read', 'written'],
  members: {
    $comment: { kinds: ['string'] },
    functions: { kinds: ['array'], items: { kinds: ['string'] } },
    read: { kinds: ['array'], items: annotationsPdfFragmentCasesReadItemShape },
    written: {
      kinds: ['array'],
      items: annotationsPdfFragmentCasesWrittenItemShape,
    },
  },
  closed: ['$comment', 'functions', 'read', 'written'],
};

/** protocol/specs/src/annotations/pdf-fragment-cases.json, read as its table's model. */
export function annotationsPdfFragmentCases(
  root: string,
): AnnotationsPdfFragmentCasesTable {
  return printed<AnnotationsPdfFragmentCasesTable>(
    root,
    'specs/src/annotations/pdf-fragment-cases.json',
    annotationsPdfFragmentCasesTableShape,
  );
}

export type AnnotationsPdfLocateCasesSpan = {
  start: number;
  end: number;
};

export type AnnotationsPdfLocateCasesPdfCoordinate = {
  page: number;
  x: number;
  y: number;
  width: number;
  height: number;
};

export type AnnotationsPdfLocateCasesCasesItem = {
  why: string;
  anchored: Json;
  span: AnnotationsPdfLocateCasesSpan;
  overlapping: Json[];
  rects: AnnotationsPdfLocateCasesPdfCoordinate[];
  fragments: string[];
};

export type AnnotationsPdfLocateCasesClaimsItem = {
  why: string;
  text: string;
  claim: string;
  spans: AnnotationsPdfLocateCasesSpan[];
};

export type AnnotationsPdfLocateCasesLanded = {
  page: number;
  x: number;
  y: number;
};

export type AnnotationsPdfLocateCasesLandingItem = {
  why: string;
  text: string;
  items: Json[];
  claim: string;
  landed: AnnotationsPdfLocateCasesLanded;
  span: AnnotationsPdfLocateCasesSpan | null;
};

export type AnnotationsPdfLocateCasesTable = {
  $comment: string;
  cases: AnnotationsPdfLocateCasesCasesItem[];
  claims: AnnotationsPdfLocateCasesClaimsItem[];
  landing: AnnotationsPdfLocateCasesLandingItem[];
};

const annotationsPdfLocateCasesSpanShape: Shape = {
  kinds: ['object'],
  required: ['start', 'end'],
  members: {
    start: { kinds: ['integer'] },
    end: { kinds: ['integer'] },
  },
  closed: ['start', 'end'],
};

const annotationsPdfLocateCasesPdfCoordinateShape: Shape = {
  kinds: ['object'],
  required: ['page', 'x', 'y', 'width', 'height'],
  members: {
    page: { kinds: ['integer'] },
    x: { kinds: ['number'] },
    y: { kinds: ['number'] },
    width: { kinds: ['number'] },
    height: { kinds: ['number'] },
  },
  closed: ['page', 'x', 'y', 'width', 'height'],
};

const annotationsPdfLocateCasesCasesItemShape: Shape = {
  kinds: ['object'],
  required: ['why', 'anchored', 'span', 'overlapping', 'rects', 'fragments'],
  members: {
    why: { kinds: ['string'] },
    anchored: {},
    span: annotationsPdfLocateCasesSpanShape,
    overlapping: { kinds: ['array'], items: {} },
    rects: {
      kinds: ['array'],
      items: annotationsPdfLocateCasesPdfCoordinateShape,
    },
    fragments: { kinds: ['array'], items: { kinds: ['string'] } },
  },
  closed: ['why', 'anchored', 'span', 'overlapping', 'rects', 'fragments'],
};

const annotationsPdfLocateCasesClaimsItemShape: Shape = {
  kinds: ['object'],
  required: ['why', 'text', 'claim', 'spans'],
  members: {
    why: { kinds: ['string'] },
    text: { kinds: ['string'] },
    claim: { kinds: ['string'] },
    spans: { kinds: ['array'], items: annotationsPdfLocateCasesSpanShape },
  },
  closed: ['why', 'text', 'claim', 'spans'],
};

const annotationsPdfLocateCasesLandedShape: Shape = {
  kinds: ['object'],
  required: ['page', 'x', 'y'],
  members: {
    page: { kinds: ['integer'] },
    x: { kinds: ['number'] },
    y: { kinds: ['number'] },
  },
  closed: ['page', 'x', 'y'],
};

const annotationsPdfLocateCasesLandingItemShape: Shape = {
  kinds: ['object'],
  required: ['why', 'text', 'items', 'claim', 'landed', 'span'],
  members: {
    why: { kinds: ['string'] },
    text: { kinds: ['string'] },
    items: { kinds: ['array'], items: {} },
    claim: { kinds: ['string'] },
    landed: annotationsPdfLocateCasesLandedShape,
    span: { oneOf: [annotationsPdfLocateCasesSpanShape, { kinds: ['null'] }] },
  },
  closed: ['why', 'text', 'items', 'claim', 'landed', 'span'],
};

const annotationsPdfLocateCasesTableShape: Shape = {
  kinds: ['object'],
  required: ['$comment', 'cases', 'claims', 'landing'],
  members: {
    $comment: { kinds: ['string'] },
    cases: { kinds: ['array'], items: annotationsPdfLocateCasesCasesItemShape },
    claims: {
      kinds: ['array'],
      items: annotationsPdfLocateCasesClaimsItemShape,
    },
    landing: {
      kinds: ['array'],
      items: annotationsPdfLocateCasesLandingItemShape,
    },
  },
  closed: ['$comment', 'cases', 'claims', 'landing'],
};

/** protocol/specs/src/annotations/pdf-locate-cases.json, read as its table's model. */
export function annotationsPdfLocateCases(
  root: string,
): AnnotationsPdfLocateCasesTable {
  return printed<AnnotationsPdfLocateCasesTable>(
    root,
    'specs/src/annotations/pdf-locate-cases.json',
    annotationsPdfLocateCasesTableShape,
  );
}

export type AnnotationsReaderCasesReads = {
  bodySource: string | null;
  isBodyResolved: boolean;
  targetSource: string;
  targetSelector: Json | null;
  isHighlight: boolean;
  isReference: boolean;
  isAssessment: boolean;
  isComment: boolean;
  isTag: boolean;
  commentText: string | null;
  isStubReference: boolean;
  isResolvedReference: boolean;
  exactText: string;
  annotationExactText: string;
  textQuoteSelector: Json | null;
  entityTypes: string[];
  tagCategory: string | null;
  tagSchemaId: string | null;
};

export type AnnotationsReaderCasesCasesItem = {
  why: string;
  annotation: Json;
  reads: AnnotationsReaderCasesReads;
};

export type AnnotationsReaderCasesTable = {
  $comment: string;
  readers: string[];
  cases: AnnotationsReaderCasesCasesItem[];
};

const annotationsReaderCasesReadsShape: Shape = {
  kinds: ['object'],
  required: [
    'bodySource',
    'isBodyResolved',
    'targetSource',
    'targetSelector',
    'isHighlight',
    'isReference',
    'isAssessment',
    'isComment',
    'isTag',
    'commentText',
    'isStubReference',
    'isResolvedReference',
    'exactText',
    'annotationExactText',
    'textQuoteSelector',
    'entityTypes',
    'tagCategory',
    'tagSchemaId',
  ],
  members: {
    bodySource: { oneOf: [{ kinds: ['string'] }, { kinds: ['null'] }] },
    isBodyResolved: { kinds: ['boolean'] },
    targetSource: { kinds: ['string'] },
    targetSelector: { oneOf: [{}, { kinds: ['null'] }] },
    isHighlight: { kinds: ['boolean'] },
    isReference: { kinds: ['boolean'] },
    isAssessment: { kinds: ['boolean'] },
    isComment: { kinds: ['boolean'] },
    isTag: { kinds: ['boolean'] },
    commentText: { oneOf: [{ kinds: ['string'] }, { kinds: ['null'] }] },
    isStubReference: { kinds: ['boolean'] },
    isResolvedReference: { kinds: ['boolean'] },
    exactText: { kinds: ['string'] },
    annotationExactText: { kinds: ['string'] },
    textQuoteSelector: { oneOf: [{}, { kinds: ['null'] }] },
    entityTypes: { kinds: ['array'], items: { kinds: ['string'] } },
    tagCategory: { oneOf: [{ kinds: ['string'] }, { kinds: ['null'] }] },
    tagSchemaId: { oneOf: [{ kinds: ['string'] }, { kinds: ['null'] }] },
  },
  closed: [
    'bodySource',
    'isBodyResolved',
    'targetSource',
    'targetSelector',
    'isHighlight',
    'isReference',
    'isAssessment',
    'isComment',
    'isTag',
    'commentText',
    'isStubReference',
    'isResolvedReference',
    'exactText',
    'annotationExactText',
    'textQuoteSelector',
    'entityTypes',
    'tagCategory',
    'tagSchemaId',
  ],
};

const annotationsReaderCasesCasesItemShape: Shape = {
  kinds: ['object'],
  required: ['why', 'annotation', 'reads'],
  members: {
    why: { kinds: ['string'] },
    annotation: {},
    reads: annotationsReaderCasesReadsShape,
  },
  closed: ['why', 'annotation', 'reads'],
};

const annotationsReaderCasesTableShape: Shape = {
  kinds: ['object'],
  required: ['$comment', 'readers', 'cases'],
  members: {
    $comment: { kinds: ['string'] },
    readers: { kinds: ['array'], items: { kinds: ['string'] } },
    cases: { kinds: ['array'], items: annotationsReaderCasesCasesItemShape },
  },
  closed: ['$comment', 'readers', 'cases'],
};

/** protocol/specs/src/annotations/reader-cases.json, read as its table's model. */
export function annotationsReaderCases(
  root: string,
): AnnotationsReaderCasesTable {
  return printed<AnnotationsReaderCasesTable>(
    root,
    'specs/src/annotations/reader-cases.json',
    annotationsReaderCasesTableShape,
  );
}

export type AnnotationsReconcileCasesCasesItem = {
  why: string;
  text: string;
  quoted: Json;
  reconciled: Json | null;
};

export type AnnotationsReconcileCasesTable = {
  $comment: string;
  cases: AnnotationsReconcileCasesCasesItem[];
};

const annotationsReconcileCasesCasesItemShape: Shape = {
  kinds: ['object'],
  required: ['why', 'text', 'quoted', 'reconciled'],
  members: {
    why: { kinds: ['string'] },
    text: { kinds: ['string'] },
    quoted: {},
    reconciled: { oneOf: [{}, { kinds: ['null'] }] },
  },
  closed: ['why', 'text', 'quoted', 'reconciled'],
};

const annotationsReconcileCasesTableShape: Shape = {
  kinds: ['object'],
  required: ['$comment', 'cases'],
  members: {
    $comment: { kinds: ['string'] },
    cases: { kinds: ['array'], items: annotationsReconcileCasesCasesItemShape },
  },
  closed: ['$comment', 'cases'],
};

/** protocol/specs/src/annotations/reconcile-cases.json, read as its table's model. */
export function annotationsReconcileCases(
  root: string,
): AnnotationsReconcileCasesTable {
  return printed<AnnotationsReconcileCasesTable>(
    root,
    'specs/src/annotations/reconcile-cases.json',
    annotationsReconcileCasesTableShape,
  );
}

export type AnnotationsRegionCasesRect = {
  x: number;
  y: number;
  width: number;
  height: number;
};

export type AnnotationsRegionCasesCircle = {
  cx: number;
  cy: number;
  r: number;
};

export type AnnotationsRegionCasesPointsItem = {
  x: number;
  y: number;
};

export type AnnotationsRegionCasesPolygon = {
  points: AnnotationsRegionCasesPointsItem[];
};

export type AnnotationsRegionCasesShape =
  | AnnotationsRegionCasesRect
  | AnnotationsRegionCasesCircle
  | AnnotationsRegionCasesPolygon;

export type AnnotationsRegionCasesShapesItem = {
  why: string;
  svg: string;
  shape: AnnotationsRegionCasesShape | null;
};

export type AnnotationsRegionCasesWrittenItem = {
  why: string;
  shape: AnnotationsRegionCasesShape;
  svg: string;
};

export type AnnotationsRegionCasesTable = {
  $comment: string;
  shapes: AnnotationsRegionCasesShapesItem[];
  written: AnnotationsRegionCasesWrittenItem[];
};

const annotationsRegionCasesRectShape: Shape = {
  kinds: ['object'],
  required: ['x', 'y', 'width', 'height'],
  members: {
    x: { kinds: ['number'] },
    y: { kinds: ['number'] },
    width: { kinds: ['number'] },
    height: { kinds: ['number'] },
  },
  closed: ['x', 'y', 'width', 'height'],
};

const annotationsRegionCasesCircleShape: Shape = {
  kinds: ['object'],
  required: ['cx', 'cy', 'r'],
  members: {
    cx: { kinds: ['number'] },
    cy: { kinds: ['number'] },
    r: { kinds: ['number'] },
  },
  closed: ['cx', 'cy', 'r'],
};

const annotationsRegionCasesPointsItemShape: Shape = {
  kinds: ['object'],
  required: ['x', 'y'],
  members: {
    x: { kinds: ['number'] },
    y: { kinds: ['number'] },
  },
  closed: ['x', 'y'],
};

const annotationsRegionCasesPolygonShape: Shape = {
  kinds: ['object'],
  required: ['points'],
  members: {
    points: { kinds: ['array'], items: annotationsRegionCasesPointsItemShape },
  },
  closed: ['points'],
};

const annotationsRegionCasesShapeShape: Shape = {
  oneOf: [
    annotationsRegionCasesRectShape,
    annotationsRegionCasesCircleShape,
    annotationsRegionCasesPolygonShape,
  ],
};

const annotationsRegionCasesShapesItemShape: Shape = {
  kinds: ['object'],
  required: ['why', 'svg', 'shape'],
  members: {
    why: { kinds: ['string'] },
    svg: { kinds: ['string'] },
    shape: { oneOf: [annotationsRegionCasesShapeShape, { kinds: ['null'] }] },
  },
  closed: ['why', 'svg', 'shape'],
};

const annotationsRegionCasesWrittenItemShape: Shape = {
  kinds: ['object'],
  required: ['why', 'shape', 'svg'],
  members: {
    why: { kinds: ['string'] },
    shape: annotationsRegionCasesShapeShape,
    svg: { kinds: ['string'] },
  },
  closed: ['why', 'shape', 'svg'],
};

const annotationsRegionCasesTableShape: Shape = {
  kinds: ['object'],
  required: ['$comment', 'shapes', 'written'],
  members: {
    $comment: { kinds: ['string'] },
    shapes: { kinds: ['array'], items: annotationsRegionCasesShapesItemShape },
    written: {
      kinds: ['array'],
      items: annotationsRegionCasesWrittenItemShape,
    },
  },
  closed: ['$comment', 'shapes', 'written'],
};

/** protocol/specs/src/annotations/region-cases.json, read as its table's model. */
export function annotationsRegionCases(
  root: string,
): AnnotationsRegionCasesTable {
  return printed<AnnotationsRegionCasesTable>(
    root,
    'specs/src/annotations/region-cases.json',
    annotationsRegionCasesTableShape,
  );
}

export type AnnotationsSvgSizeCasesSize = {
  width: number;
  height: number;
};

export type AnnotationsSvgSizeCasesCasesItem = {
  why: string;
  width: string | null;
  height: string | null;
  viewBox: string | null;
  size: AnnotationsSvgSizeCasesSize;
};

export type AnnotationsSvgSizeCasesTable = {
  $comment: string;
  cases: AnnotationsSvgSizeCasesCasesItem[];
};

const annotationsSvgSizeCasesSizeShape: Shape = {
  kinds: ['object'],
  required: ['width', 'height'],
  members: {
    width: { kinds: ['number'] },
    height: { kinds: ['number'] },
  },
  closed: ['width', 'height'],
};

const annotationsSvgSizeCasesCasesItemShape: Shape = {
  kinds: ['object'],
  required: ['why', 'width', 'height', 'viewBox', 'size'],
  members: {
    why: { kinds: ['string'] },
    width: { oneOf: [{ kinds: ['string'] }, { kinds: ['null'] }] },
    height: { oneOf: [{ kinds: ['string'] }, { kinds: ['null'] }] },
    viewBox: { oneOf: [{ kinds: ['string'] }, { kinds: ['null'] }] },
    size: annotationsSvgSizeCasesSizeShape,
  },
  closed: ['why', 'width', 'height', 'viewBox', 'size'],
};

const annotationsSvgSizeCasesTableShape: Shape = {
  kinds: ['object'],
  required: ['$comment', 'cases'],
  members: {
    $comment: { kinds: ['string'] },
    cases: { kinds: ['array'], items: annotationsSvgSizeCasesCasesItemShape },
  },
  closed: ['$comment', 'cases'],
};

/** protocol/specs/src/annotations/svg-size-cases.json, read as its table's model. */
export function annotationsSvgSizeCases(
  root: string,
): AnnotationsSvgSizeCasesTable {
  return printed<AnnotationsSvgSizeCasesTable>(
    root,
    'specs/src/annotations/svg-size-cases.json',
    annotationsSvgSizeCasesTableShape,
  );
}

export type AnnotationsTextUnderCasesPdfCoordinate = {
  page: number;
  x: number;
  y: number;
  width: number;
  height: number;
};

export type AnnotationsTextUnderCasesAnswered = {
  why: string;
  anchored: Json;
  rect: AnnotationsTextUnderCasesPdfCoordinate;
  under: string;
};

export type AnnotationsTextUnderCasesRefused = {
  why: string;
  anchored: Json;
  rect: AnnotationsTextUnderCasesPdfCoordinate;
  refused: string;
};

export type AnnotationsTextUnderCasesCasesItem =
  AnnotationsTextUnderCasesAnswered | AnnotationsTextUnderCasesRefused;

export type AnnotationsTextUnderCasesTable = {
  $comment: string;
  cases: AnnotationsTextUnderCasesCasesItem[];
};

const annotationsTextUnderCasesPdfCoordinateShape: Shape = {
  kinds: ['object'],
  required: ['page', 'x', 'y', 'width', 'height'],
  members: {
    page: { kinds: ['integer'] },
    x: { kinds: ['number'] },
    y: { kinds: ['number'] },
    width: { kinds: ['number'] },
    height: { kinds: ['number'] },
  },
  closed: ['page', 'x', 'y', 'width', 'height'],
};

const annotationsTextUnderCasesAnsweredShape: Shape = {
  kinds: ['object'],
  required: ['why', 'anchored', 'rect', 'under'],
  members: {
    why: { kinds: ['string'] },
    anchored: {},
    rect: annotationsTextUnderCasesPdfCoordinateShape,
    under: { kinds: ['string'] },
  },
  closed: ['why', 'anchored', 'rect', 'under'],
};

const annotationsTextUnderCasesRefusedShape: Shape = {
  kinds: ['object'],
  required: ['why', 'anchored', 'rect', 'refused'],
  members: {
    why: { kinds: ['string'] },
    anchored: {},
    rect: annotationsTextUnderCasesPdfCoordinateShape,
    refused: { kinds: ['string'] },
  },
  closed: ['why', 'anchored', 'rect', 'refused'],
};

const annotationsTextUnderCasesCasesItemShape: Shape = {
  oneOf: [
    annotationsTextUnderCasesAnsweredShape,
    annotationsTextUnderCasesRefusedShape,
  ],
};

const annotationsTextUnderCasesTableShape: Shape = {
  kinds: ['object'],
  required: ['$comment', 'cases'],
  members: {
    $comment: { kinds: ['string'] },
    cases: { kinds: ['array'], items: annotationsTextUnderCasesCasesItemShape },
  },
  closed: ['$comment', 'cases'],
};

/** protocol/specs/src/annotations/text-under-cases.json, read as its table's model. */
export function annotationsTextUnderCases(
  root: string,
): AnnotationsTextUnderCasesTable {
  return printed<AnnotationsTextUnderCasesTable>(
    root,
    'specs/src/annotations/text-under-cases.json',
    annotationsTextUnderCasesTableShape,
  );
}

export type ArchivistAcceptCasesRepresentationRel =
  | 'display'
  | 'source'
  | 'thumbnail'
  | 'preview'
  | 'optimized'
  | 'anchored-text'
  | 'other';

export type ArchivistAcceptCasesRepresentationsItem = {
  name: string;
  rel: ArchivistAcceptCasesRepresentationRel;
  mediaType: string;
};

export type ArchivistAcceptCasesGiven = {
  given: string;
};

export type ArchivistAcceptCasesDescribed = {
  described: true;
};

export type ArchivistAcceptCasesRepresentationNotAcceptableCode =
  'not-yet' | 'no-such-type';

export type ArchivistAcceptCasesRefused = {
  refused: ArchivistAcceptCasesRepresentationNotAcceptableCode;
};

export type ArchivistAcceptCasesAnswer =
  | ArchivistAcceptCasesGiven
  | ArchivistAcceptCasesDescribed
  | ArchivistAcceptCasesRefused;

export type ArchivistAcceptCasesCasesItem = {
  why: string;
  representations: ArchivistAcceptCasesRepresentationsItem[];
  accept: string[];
  answer: ArchivistAcceptCasesAnswer;
};

export type ArchivistAcceptCasesTable = {
  $comment: string;
  cases: ArchivistAcceptCasesCasesItem[];
};

const archivistAcceptCasesRepresentationRelShape: Shape = {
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
};

const archivistAcceptCasesRepresentationsItemShape: Shape = {
  kinds: ['object'],
  required: ['name', 'rel', 'mediaType'],
  members: {
    name: { kinds: ['string'] },
    rel: archivistAcceptCasesRepresentationRelShape,
    mediaType: { kinds: ['string'] },
  },
  closed: ['name', 'rel', 'mediaType'],
};

const archivistAcceptCasesGivenShape: Shape = {
  kinds: ['object'],
  required: ['given'],
  members: {
    given: { kinds: ['string'] },
  },
  closed: ['given'],
};

const archivistAcceptCasesDescribedShape: Shape = {
  kinds: ['object'],
  required: ['described'],
  members: {
    described: { enum: [true] },
  },
  closed: ['described'],
};

const archivistAcceptCasesRepresentationNotAcceptableCodeShape: Shape = {
  kinds: ['string'],
  enum: ['not-yet', 'no-such-type'],
};

const archivistAcceptCasesRefusedShape: Shape = {
  kinds: ['object'],
  required: ['refused'],
  members: {
    refused: archivistAcceptCasesRepresentationNotAcceptableCodeShape,
  },
  closed: ['refused'],
};

const archivistAcceptCasesAnswerShape: Shape = {
  oneOf: [
    archivistAcceptCasesGivenShape,
    archivistAcceptCasesDescribedShape,
    archivistAcceptCasesRefusedShape,
  ],
};

const archivistAcceptCasesCasesItemShape: Shape = {
  kinds: ['object'],
  required: ['why', 'representations', 'accept', 'answer'],
  members: {
    why: { kinds: ['string'] },
    representations: {
      kinds: ['array'],
      items: archivistAcceptCasesRepresentationsItemShape,
    },
    accept: { kinds: ['array'], items: { kinds: ['string'] } },
    answer: archivistAcceptCasesAnswerShape,
  },
  closed: ['why', 'representations', 'accept', 'answer'],
};

const archivistAcceptCasesTableShape: Shape = {
  kinds: ['object'],
  required: ['$comment', 'cases'],
  members: {
    $comment: { kinds: ['string'] },
    cases: { kinds: ['array'], items: archivistAcceptCasesCasesItemShape },
  },
  closed: ['$comment', 'cases'],
};

/** protocol/specs/src/archivist/accept-cases.json, read as its table's model. */
export function archivistAcceptCases(root: string): ArchivistAcceptCasesTable {
  return printed<ArchivistAcceptCasesTable>(
    root,
    'specs/src/archivist/accept-cases.json',
    archivistAcceptCasesTableShape,
  );
}

export type ArchivistAskCasesAsked = {
  operation: string;
  userId: string;
  payload: Json;
};

export type ArchivistAskCasesRecordedItem = {
  type: string;
  userId: string;
  instrument?: Json;
  payload: Json;
};

export type ArchivistAskCasesRecorded = {
  recorded: ArchivistAskCasesRecordedItem[];
};

export type ArchivistAskCasesRefused = {
  refusal: string;
  filled: { [key: string]: string };
};

export type ArchivistAskCasesComesTo =
  ArchivistAskCasesRecorded | ArchivistAskCasesRefused;

export type ArchivistAskCasesCasesItem = {
  why: string;
  events: Json[];
  asked: ArchivistAskCasesAsked;
  comesTo: ArchivistAskCasesComesTo;
};

export type ArchivistAskCasesTable = {
  $comment: string;
  resources: Json[];
  cases: ArchivistAskCasesCasesItem[];
};

const archivistAskCasesAskedShape: Shape = {
  kinds: ['object'],
  required: ['operation', 'userId', 'payload'],
  members: {
    operation: { kinds: ['string'] },
    userId: { kinds: ['string'] },
    payload: {},
  },
  closed: ['operation', 'userId', 'payload'],
};

const archivistAskCasesRecordedItemShape: Shape = {
  kinds: ['object'],
  required: ['type', 'userId', 'payload'],
  members: {
    type: { kinds: ['string'] },
    userId: { kinds: ['string'] },
    instrument: {},
    payload: {},
  },
  closed: ['type', 'userId', 'instrument', 'payload'],
};

const archivistAskCasesRecordedShape: Shape = {
  kinds: ['object'],
  required: ['recorded'],
  members: {
    recorded: { kinds: ['array'], items: archivistAskCasesRecordedItemShape },
  },
  closed: ['recorded'],
};

const archivistAskCasesRefusedShape: Shape = {
  kinds: ['object'],
  required: ['refusal', 'filled'],
  members: {
    refusal: { kinds: ['string'] },
    filled: { kinds: ['object'], values: { kinds: ['string'] } },
  },
  closed: ['refusal', 'filled'],
};

const archivistAskCasesComesToShape: Shape = {
  oneOf: [archivistAskCasesRecordedShape, archivistAskCasesRefusedShape],
};

const archivistAskCasesCasesItemShape: Shape = {
  kinds: ['object'],
  required: ['why', 'events', 'asked', 'comesTo'],
  members: {
    why: { kinds: ['string'] },
    events: { kinds: ['array'], items: {} },
    asked: archivistAskCasesAskedShape,
    comesTo: archivistAskCasesComesToShape,
  },
  closed: ['why', 'events', 'asked', 'comesTo'],
};

const archivistAskCasesTableShape: Shape = {
  kinds: ['object'],
  required: ['$comment', 'resources', 'cases'],
  members: {
    $comment: { kinds: ['string'] },
    resources: { kinds: ['array'], items: {} },
    cases: { kinds: ['array'], items: archivistAskCasesCasesItemShape },
  },
  closed: ['$comment', 'resources', 'cases'],
};

/** protocol/specs/src/archivist/ask-cases.json, read as its table's model. */
export function archivistAskCases(root: string): ArchivistAskCasesTable {
  return printed<ArchivistAskCasesTable>(
    root,
    'specs/src/archivist/ask-cases.json',
    archivistAskCasesTableShape,
  );
}

export type ArchivistConversationFileCasesMessagesItem = {
  why: string;
  conversationId: string;
  turnId: string;
  resourceId: string;
};

export type ArchivistConversationFileCasesGivenTextKind =
  'instructions' | 'tool-definitions';

export type ArchivistConversationFileCasesGivenItem = {
  why: string;
  madeAs: ArchivistConversationFileCasesGivenTextKind;
  sent: string;
  kept: string;
  name: string;
  format: string;
  contentChecksum: string;
  resourceId: string;
};

export type ArchivistConversationFileCasesTable = {
  $comment: string;
  messages: ArchivistConversationFileCasesMessagesItem[];
  given: ArchivistConversationFileCasesGivenItem[];
};

const archivistConversationFileCasesMessagesItemShape: Shape = {
  kinds: ['object'],
  required: ['why', 'conversationId', 'turnId', 'resourceId'],
  members: {
    why: { kinds: ['string'] },
    conversationId: { kinds: ['string'] },
    turnId: { kinds: ['string'] },
    resourceId: { kinds: ['string'] },
  },
  closed: ['why', 'conversationId', 'turnId', 'resourceId'],
};

const archivistConversationFileCasesGivenTextKindShape: Shape = {
  kinds: ['string'],
  enum: ['instructions', 'tool-definitions'],
};

const archivistConversationFileCasesGivenItemShape: Shape = {
  kinds: ['object'],
  required: [
    'why',
    'madeAs',
    'sent',
    'kept',
    'name',
    'format',
    'contentChecksum',
    'resourceId',
  ],
  members: {
    why: { kinds: ['string'] },
    madeAs: archivistConversationFileCasesGivenTextKindShape,
    sent: { kinds: ['string'] },
    kept: { kinds: ['string'] },
    name: { kinds: ['string'] },
    format: { kinds: ['string'] },
    contentChecksum: { kinds: ['string'] },
    resourceId: { kinds: ['string'] },
  },
  closed: [
    'why',
    'madeAs',
    'sent',
    'kept',
    'name',
    'format',
    'contentChecksum',
    'resourceId',
  ],
};

const archivistConversationFileCasesTableShape: Shape = {
  kinds: ['object'],
  required: ['$comment', 'messages', 'given'],
  members: {
    $comment: { kinds: ['string'] },
    messages: {
      kinds: ['array'],
      items: archivistConversationFileCasesMessagesItemShape,
    },
    given: {
      kinds: ['array'],
      items: archivistConversationFileCasesGivenItemShape,
    },
  },
  closed: ['$comment', 'messages', 'given'],
};

/** protocol/specs/src/archivist/conversation-file-cases.json, read as its table's model. */
export function archivistConversationFileCases(
  root: string,
): ArchivistConversationFileCasesTable {
  return printed<ArchivistConversationFileCasesTable>(
    root,
    'specs/src/archivist/conversation-file-cases.json',
    archivistConversationFileCasesTableShape,
  );
}

const archivistDefaultEntityTypesTableShape: Shape = {
  kinds: ['object'],
  required: ['$comment', 'entityTypes'],
  members: {
    $comment: { kinds: ['string'] },
    entityTypes: { kinds: ['array'], items: { kinds: ['string'] } },
  },
  closed: ['$comment', 'entityTypes'],
};

/** protocol/specs/src/archivist/default-entity-types.json, read as its table's model. */
export function archivistDefaultEntityTypes(
  root: string,
): tables['ArchivistDefaultEntityTypes'] {
  return printed<tables['ArchivistDefaultEntityTypes']>(
    root,
    'specs/src/archivist/default-entity-types.json',
    archivistDefaultEntityTypesTableShape,
  );
}

const archivistDerivedDerivedFileShardedByShape: Shape = {
  kinds: ['string'],
  enum: ['resourceId', 'uri'],
};

const archivistDerivedDerivedFileShape: Shape = {
  kinds: ['object'],
  required: ['what', 'path', 'schema'],
  members: {
    what: { kinds: ['string'] },
    path: { kinds: ['string'] },
    shardedBy: archivistDerivedDerivedFileShardedByShape,
    schema: { kinds: ['object', 'boolean'] },
  },
  closed: ['what', 'path', 'shardedBy', 'schema'],
};

const archivistDerivedFilesShape: Shape = {
  kinds: ['object'],
  required: ['view', 'entityTypes', 'tagSchemas', 'profiles', 'storageUri'],
  members: {
    view: archivistDerivedDerivedFileShape,
    entityTypes: archivistDerivedDerivedFileShape,
    tagSchemas: archivistDerivedDerivedFileShape,
    profiles: archivistDerivedDerivedFileShape,
    storageUri: archivistDerivedDerivedFileShape,
  },
  closed: ['view', 'entityTypes', 'tagSchemas', 'profiles', 'storageUri'],
};

const archivistDerivedPathHoleShape: Shape = {
  kinds: ['object'],
  required: ['name', 'what', 'schema'],
  members: {
    name: { kinds: ['string'] },
    what: { kinds: ['string'] },
    schema: { kinds: ['object', 'boolean'] },
  },
  closed: ['name', 'what', 'schema'],
};

const archivistDerivedTableShape: Shape = {
  kinds: ['object'],
  required: ['$comment', 'files', 'holes'],
  members: {
    $comment: { kinds: ['string'] },
    files: archivistDerivedFilesShape,
    holes: { kinds: ['array'], items: archivistDerivedPathHoleShape },
  },
  closed: ['$comment', 'files', 'holes'],
};

/** protocol/specs/src/archivist/derived.json, read as its table's model. */
export function archivistDerived(root: string): tables['ArchivistDerived'] {
  return printed<tables['ArchivistDerived']>(
    root,
    'specs/src/archivist/derived.json',
    archivistDerivedTableShape,
  );
}

export type ArchivistEventRuleCasesView = {
  view: Json;
};

export type ArchivistEventRuleCasesVocabulary = {
  entityTypes: Json;
  tagSchemas: Json;
};

export type ArchivistEventRuleCasesConversation = {
  conversation: Json;
  runs: Json[];
};

export type ArchivistEventRuleCasesMisfit = {
  doesNotFit: true;
};

export type ArchivistEventRuleCasesComesTo =
  | ArchivistEventRuleCasesView
  | ArchivistEventRuleCasesVocabulary
  | ArchivistEventRuleCasesConversation
  | ArchivistEventRuleCasesMisfit;

export type ArchivistEventRuleCasesCasesItem = {
  why: string;
  events: Json[];
  comesTo: ArchivistEventRuleCasesComesTo;
};

export type ArchivistEventRuleCasesTable = {
  $comment: string;
  cases: ArchivistEventRuleCasesCasesItem[];
};

const archivistEventRuleCasesViewShape: Shape = {
  kinds: ['object'],
  required: ['view'],
  members: {
    view: {},
  },
  closed: ['view'],
};

const archivistEventRuleCasesVocabularyShape: Shape = {
  kinds: ['object'],
  required: ['entityTypes', 'tagSchemas'],
  members: {
    entityTypes: {},
    tagSchemas: {},
  },
  closed: ['entityTypes', 'tagSchemas'],
};

const archivistEventRuleCasesConversationShape: Shape = {
  kinds: ['object'],
  required: ['conversation', 'runs'],
  members: {
    conversation: {},
    runs: { kinds: ['array'], items: {} },
  },
  closed: ['conversation', 'runs'],
};

const archivistEventRuleCasesMisfitShape: Shape = {
  kinds: ['object'],
  required: ['doesNotFit'],
  members: {
    doesNotFit: { enum: [true] },
  },
  closed: ['doesNotFit'],
};

const archivistEventRuleCasesComesToShape: Shape = {
  oneOf: [
    archivistEventRuleCasesViewShape,
    archivistEventRuleCasesVocabularyShape,
    archivistEventRuleCasesConversationShape,
    archivistEventRuleCasesMisfitShape,
  ],
};

const archivistEventRuleCasesCasesItemShape: Shape = {
  kinds: ['object'],
  required: ['why', 'events', 'comesTo'],
  members: {
    why: { kinds: ['string'] },
    events: { kinds: ['array'], items: {} },
    comesTo: archivistEventRuleCasesComesToShape,
  },
  closed: ['why', 'events', 'comesTo'],
};

const archivistEventRuleCasesTableShape: Shape = {
  kinds: ['object'],
  required: ['$comment', 'cases'],
  members: {
    $comment: { kinds: ['string'] },
    cases: { kinds: ['array'], items: archivistEventRuleCasesCasesItemShape },
  },
  closed: ['$comment', 'cases'],
};

/** protocol/specs/src/archivist/event-rule-cases.json, read as its table's model. */
export function archivistEventRuleCases(
  root: string,
): ArchivistEventRuleCasesTable {
  return printed<ArchivistEventRuleCasesTable>(
    root,
    'specs/src/archivist/event-rule-cases.json',
    archivistEventRuleCasesTableShape,
  );
}

export type ArchivistExampleCasesContentItem = {
  path: string;
  text: string;
};

export type ArchivistExampleCasesFilesItem = {
  path: string;
  text: string;
  value?: Json;
};

export type ArchivistExampleCasesDerivedItem = {
  path: string;
  value: Json;
};

export type ArchivistExampleCasesConversationsItem = {
  conversation: Json;
  runs: Json[];
};

export type ArchivistExampleCasesCasesItem = {
  why: string;
  content: ArchivistExampleCasesContentItem[];
  files: ArchivistExampleCasesFilesItem[];
  derived: ArchivistExampleCasesDerivedItem[];
  conversations: ArchivistExampleCasesConversationsItem[];
};

export type ArchivistExampleCasesTable = {
  $comment: string;
  cases: ArchivistExampleCasesCasesItem[];
};

const archivistExampleCasesContentItemShape: Shape = {
  kinds: ['object'],
  required: ['path', 'text'],
  members: {
    path: { kinds: ['string'] },
    text: { kinds: ['string'] },
  },
  closed: ['path', 'text'],
};

const archivistExampleCasesFilesItemShape: Shape = {
  kinds: ['object'],
  required: ['path', 'text'],
  members: {
    path: { kinds: ['string'] },
    text: { kinds: ['string'] },
    value: {},
  },
  closed: ['path', 'text', 'value'],
};

const archivistExampleCasesDerivedItemShape: Shape = {
  kinds: ['object'],
  required: ['path', 'value'],
  members: {
    path: { kinds: ['string'] },
    value: {},
  },
  closed: ['path', 'value'],
};

const archivistExampleCasesConversationsItemShape: Shape = {
  kinds: ['object'],
  required: ['conversation', 'runs'],
  members: {
    conversation: {},
    runs: { kinds: ['array'], items: {} },
  },
  closed: ['conversation', 'runs'],
};

const archivistExampleCasesCasesItemShape: Shape = {
  kinds: ['object'],
  required: ['why', 'content', 'files', 'derived', 'conversations'],
  members: {
    why: { kinds: ['string'] },
    content: { kinds: ['array'], items: archivistExampleCasesContentItemShape },
    files: { kinds: ['array'], items: archivistExampleCasesFilesItemShape },
    derived: { kinds: ['array'], items: archivistExampleCasesDerivedItemShape },
    conversations: {
      kinds: ['array'],
      items: archivistExampleCasesConversationsItemShape,
    },
  },
  closed: ['why', 'content', 'files', 'derived', 'conversations'],
};

const archivistExampleCasesTableShape: Shape = {
  kinds: ['object'],
  required: ['$comment', 'cases'],
  members: {
    $comment: { kinds: ['string'] },
    cases: { kinds: ['array'], items: archivistExampleCasesCasesItemShape },
  },
  closed: ['$comment', 'cases'],
};

/** protocol/specs/src/archivist/example-cases.json, read as its table's model. */
export function archivistExampleCases(
  root: string,
): ArchivistExampleCasesTable {
  return printed<ArchivistExampleCasesTable>(
    root,
    'specs/src/archivist/example-cases.json',
    archivistExampleCasesTableShape,
  );
}

const archivistLayoutKnowledgeBaseFileShardedByShape: Shape = {
  kinds: ['string'],
  enum: ['resourceId', 'conversationId', 'principalDid'],
};

const archivistLayoutKnowledgeBaseFileEncodingShape: Shape = {
  kinds: ['string'],
  enum: ['yaml', 'json', 'jsonLines', 'text', 'bytes'],
};

const archivistLayoutKnowledgeBaseFileWrittenByShape: Shape = {
  kinds: ['string'],
  enum: ['archivist', 'person'],
};

const archivistLayoutKnowledgeBaseFileChangeShape: Shape = {
  kinds: ['string'],
  enum: ['appended', 'writtenOver', 'never'],
};

const archivistLayoutKnowledgeBaseFileShape: Shape = {
  kinds: ['object'],
  required: ['what', 'path', 'encoding', 'writtenBy', 'change', 'required'],
  members: {
    what: { kinds: ['string'] },
    path: { kinds: ['string'] },
    shardedBy: archivistLayoutKnowledgeBaseFileShardedByShape,
    encoding: archivistLayoutKnowledgeBaseFileEncodingShape,
    schema: { kinds: ['object', 'boolean'] },
    writtenBy: archivistLayoutKnowledgeBaseFileWrittenByShape,
    change: archivistLayoutKnowledgeBaseFileChangeShape,
    required: { kinds: ['boolean'] },
  },
  closed: [
    'what',
    'path',
    'shardedBy',
    'encoding',
    'schema',
    'writtenBy',
    'change',
    'required',
  ],
};

const archivistLayoutFilesShape: Shape = {
  kinds: ['object'],
  required: [
    'projectFile',
    'knowledgeBase',
    'knowledgeIndex',
    'inference',
    'resourceEvents',
    'vocabularyEvents',
    'principalEvents',
    'conversationEvents',
    'message',
    'givenText',
    'anchoredText',
  ],
  members: {
    projectFile: archivistLayoutKnowledgeBaseFileShape,
    knowledgeBase: archivistLayoutKnowledgeBaseFileShape,
    knowledgeIndex: archivistLayoutKnowledgeBaseFileShape,
    inference: archivistLayoutKnowledgeBaseFileShape,
    resourceEvents: archivistLayoutKnowledgeBaseFileShape,
    vocabularyEvents: archivistLayoutKnowledgeBaseFileShape,
    principalEvents: archivistLayoutKnowledgeBaseFileShape,
    conversationEvents: archivistLayoutKnowledgeBaseFileShape,
    message: archivistLayoutKnowledgeBaseFileShape,
    givenText: archivistLayoutKnowledgeBaseFileShape,
    anchoredText: archivistLayoutKnowledgeBaseFileShape,
  },
  closed: [
    'projectFile',
    'knowledgeBase',
    'knowledgeIndex',
    'inference',
    'resourceEvents',
    'vocabularyEvents',
    'principalEvents',
    'conversationEvents',
    'message',
    'givenText',
    'anchoredText',
  ],
};

const archivistLayoutPathHoleShape: Shape = {
  kinds: ['object'],
  required: ['name', 'what', 'schema'],
  members: {
    name: { kinds: ['string'] },
    what: { kinds: ['string'] },
    schema: { kinds: ['object', 'boolean'] },
  },
  closed: ['name', 'what', 'schema'],
};

const archivistLayoutResourceShape: Shape = {
  kinds: ['object'],
  required: ['name', 'directory'],
  members: {
    name: { kinds: ['string'] },
    directory: { kinds: ['string'] },
  },
  closed: ['name', 'directory'],
};

const archivistLayoutVocabularyShape: Shape = {
  kinds: ['object'],
  required: ['name', 'directory'],
  members: {
    name: { kinds: ['string'] },
    directory: { kinds: ['string'] },
  },
  closed: ['name', 'directory'],
};

const archivistLayoutPrincipalShape: Shape = {
  kinds: ['object'],
  required: ['name', 'directory'],
  members: {
    name: { kinds: ['string'] },
    directory: { kinds: ['string'] },
  },
  closed: ['name', 'directory'],
};

const archivistLayoutConversationShape: Shape = {
  kinds: ['object'],
  required: ['name', 'directory'],
  members: {
    name: { kinds: ['string'] },
    directory: { kinds: ['string'] },
  },
  closed: ['name', 'directory'],
};

const archivistLayoutStreamsShape: Shape = {
  kinds: ['object'],
  required: ['resource', 'vocabulary', 'principal', 'conversation'],
  members: {
    resource: archivistLayoutResourceShape,
    vocabulary: archivistLayoutVocabularyShape,
    principal: archivistLayoutPrincipalShape,
    conversation: archivistLayoutConversationShape,
  },
  closed: ['resource', 'vocabulary', 'principal', 'conversation'],
};

const archivistLayoutEventFileShape: Shape = {
  kinds: ['object'],
  required: ['name', 'digits', 'first', 'maxEvents'],
  members: {
    name: { kinds: ['string'] },
    digits: { kinds: ['integer'] },
    first: { kinds: ['integer'] },
    maxEvents: { kinds: ['integer'] },
  },
  closed: ['name', 'digits', 'first', 'maxEvents'],
};

const archivistLayoutTableShape: Shape = {
  kinds: ['object'],
  required: [
    '$comment',
    'folder',
    'files',
    'holes',
    'stackDirectory',
    'streams',
    'eventFile',
  ],
  members: {
    $comment: { kinds: ['string'] },
    folder: { kinds: ['string'] },
    files: archivistLayoutFilesShape,
    holes: { kinds: ['array'], items: archivistLayoutPathHoleShape },
    stackDirectory: { kinds: ['string'] },
    streams: archivistLayoutStreamsShape,
    eventFile: archivistLayoutEventFileShape,
  },
  closed: [
    '$comment',
    'folder',
    'files',
    'holes',
    'stackDirectory',
    'streams',
    'eventFile',
  ],
};

/** protocol/specs/src/archivist/layout.json, read as its table's model. */
export function archivistLayout(root: string): tables['ArchivistLayout'] {
  return printed<tables['ArchivistLayout']>(
    root,
    'specs/src/archivist/layout.json',
    archivistLayoutTableShape,
  );
}

export type ArchivistLeanAskCasesArchivistAskCasesAsked = {
  operation: string;
  userId: string;
  payload: Json;
};

export type ArchivistLeanAskCasesArchivistAskCasesRecordedItem = {
  type: string;
  userId: string;
  instrument?: Json;
  payload: Json;
};

export type ArchivistLeanAskCasesRecorded = {
  recorded: ArchivistLeanAskCasesArchivistAskCasesRecordedItem[];
};

export type ArchivistLeanAskCasesRefused = {
  refusal: string;
  filled: { [key: string]: string };
};

export type ArchivistLeanAskCasesArchivistAskCasesComesTo =
  ArchivistLeanAskCasesRecorded | ArchivistLeanAskCasesRefused;

export type ArchivistLeanAskCasesCasesItem = {
  why: string;
  axioms: string[];
  events: Json[];
  asked: ArchivistLeanAskCasesArchivistAskCasesAsked;
  comesTo: ArchivistLeanAskCasesArchivistAskCasesComesTo;
};

export type ArchivistLeanAskCasesTable = {
  $comment: string;
  cases: ArchivistLeanAskCasesCasesItem[];
};

const archivistLeanAskCasesArchivistAskCasesAskedShape: Shape = {
  kinds: ['object'],
  required: ['operation', 'userId', 'payload'],
  members: {
    operation: { kinds: ['string'] },
    userId: { kinds: ['string'] },
    payload: {},
  },
  closed: ['operation', 'userId', 'payload'],
};

const archivistLeanAskCasesArchivistAskCasesRecordedItemShape: Shape = {
  kinds: ['object'],
  required: ['type', 'userId', 'payload'],
  members: {
    type: { kinds: ['string'] },
    userId: { kinds: ['string'] },
    instrument: {},
    payload: {},
  },
  closed: ['type', 'userId', 'instrument', 'payload'],
};

const archivistLeanAskCasesRecordedShape: Shape = {
  kinds: ['object'],
  required: ['recorded'],
  members: {
    recorded: {
      kinds: ['array'],
      items: archivistLeanAskCasesArchivistAskCasesRecordedItemShape,
    },
  },
  closed: ['recorded'],
};

const archivistLeanAskCasesRefusedShape: Shape = {
  kinds: ['object'],
  required: ['refusal', 'filled'],
  members: {
    refusal: { kinds: ['string'] },
    filled: { kinds: ['object'], values: { kinds: ['string'] } },
  },
  closed: ['refusal', 'filled'],
};

const archivistLeanAskCasesArchivistAskCasesComesToShape: Shape = {
  oneOf: [
    archivistLeanAskCasesRecordedShape,
    archivistLeanAskCasesRefusedShape,
  ],
};

const archivistLeanAskCasesCasesItemShape: Shape = {
  kinds: ['object'],
  required: ['why', 'axioms', 'events', 'asked', 'comesTo'],
  members: {
    why: { kinds: ['string'] },
    axioms: { kinds: ['array'], items: { kinds: ['string'] } },
    events: { kinds: ['array'], items: {} },
    asked: archivistLeanAskCasesArchivistAskCasesAskedShape,
    comesTo: archivistLeanAskCasesArchivistAskCasesComesToShape,
  },
  closed: ['why', 'axioms', 'events', 'asked', 'comesTo'],
};

const archivistLeanAskCasesTableShape: Shape = {
  kinds: ['object'],
  required: ['$comment', 'cases'],
  members: {
    $comment: { kinds: ['string'] },
    cases: { kinds: ['array'], items: archivistLeanAskCasesCasesItemShape },
  },
  closed: ['$comment', 'cases'],
};

/** protocol/specs/src/archivist/lean-ask-cases.json, read as its table's model. */
export function archivistLeanAskCases(
  root: string,
): ArchivistLeanAskCasesTable {
  return printed<ArchivistLeanAskCasesTable>(
    root,
    'specs/src/archivist/lean-ask-cases.json',
    archivistLeanAskCasesTableShape,
  );
}

export type ArchivistLeanEventRuleCasesView = {
  view: Json;
};

export type ArchivistLeanEventRuleCasesVocabulary = {
  entityTypes: Json;
  tagSchemas: Json;
};

export type ArchivistLeanEventRuleCasesConversation = {
  conversation: Json;
  runs: Json[];
};

export type ArchivistLeanEventRuleCasesMisfit = {
  doesNotFit: true;
};

export type ArchivistLeanEventRuleCasesArchivistEventRuleCasesComesTo =
  | ArchivistLeanEventRuleCasesView
  | ArchivistLeanEventRuleCasesVocabulary
  | ArchivistLeanEventRuleCasesConversation
  | ArchivistLeanEventRuleCasesMisfit;

export type ArchivistLeanEventRuleCasesCasesItem = {
  why: string;
  axioms: string[];
  events: Json[];
  comesTo: ArchivistLeanEventRuleCasesArchivistEventRuleCasesComesTo;
};

export type ArchivistLeanEventRuleCasesTable = {
  $comment: string;
  cases: ArchivistLeanEventRuleCasesCasesItem[];
};

const archivistLeanEventRuleCasesViewShape: Shape = {
  kinds: ['object'],
  required: ['view'],
  members: {
    view: {},
  },
  closed: ['view'],
};

const archivistLeanEventRuleCasesVocabularyShape: Shape = {
  kinds: ['object'],
  required: ['entityTypes', 'tagSchemas'],
  members: {
    entityTypes: {},
    tagSchemas: {},
  },
  closed: ['entityTypes', 'tagSchemas'],
};

const archivistLeanEventRuleCasesConversationShape: Shape = {
  kinds: ['object'],
  required: ['conversation', 'runs'],
  members: {
    conversation: {},
    runs: { kinds: ['array'], items: {} },
  },
  closed: ['conversation', 'runs'],
};

const archivistLeanEventRuleCasesMisfitShape: Shape = {
  kinds: ['object'],
  required: ['doesNotFit'],
  members: {
    doesNotFit: { enum: [true] },
  },
  closed: ['doesNotFit'],
};

const archivistLeanEventRuleCasesArchivistEventRuleCasesComesToShape: Shape = {
  oneOf: [
    archivistLeanEventRuleCasesViewShape,
    archivistLeanEventRuleCasesVocabularyShape,
    archivistLeanEventRuleCasesConversationShape,
    archivistLeanEventRuleCasesMisfitShape,
  ],
};

const archivistLeanEventRuleCasesCasesItemShape: Shape = {
  kinds: ['object'],
  required: ['why', 'axioms', 'events', 'comesTo'],
  members: {
    why: { kinds: ['string'] },
    axioms: { kinds: ['array'], items: { kinds: ['string'] } },
    events: { kinds: ['array'], items: {} },
    comesTo: archivistLeanEventRuleCasesArchivistEventRuleCasesComesToShape,
  },
  closed: ['why', 'axioms', 'events', 'comesTo'],
};

const archivistLeanEventRuleCasesTableShape: Shape = {
  kinds: ['object'],
  required: ['$comment', 'cases'],
  members: {
    $comment: { kinds: ['string'] },
    cases: {
      kinds: ['array'],
      items: archivistLeanEventRuleCasesCasesItemShape,
    },
  },
  closed: ['$comment', 'cases'],
};

/** protocol/specs/src/archivist/lean-event-rule-cases.json, read as its table's model. */
export function archivistLeanEventRuleCases(
  root: string,
): ArchivistLeanEventRuleCasesTable {
  return printed<ArchivistLeanEventRuleCasesTable>(
    root,
    'specs/src/archivist/lean-event-rule-cases.json',
    archivistLeanEventRuleCasesTableShape,
  );
}

const archivistMessagesBootItemShape: Shape = {
  kinds: ['object'],
  required: ['name', 'situation', 'refusal'],
  members: {
    name: { kinds: ['string'] },
    situation: { kinds: ['string'] },
    refusal: { kinds: ['string'] },
  },
  closed: ['name', 'situation', 'refusal'],
};

const archivistMessagesUnsentItemShape: Shape = {
  kinds: ['object'],
  required: ['name', 'situation', 'message'],
  members: {
    name: { kinds: ['string'] },
    situation: { kinds: ['string'] },
    message: { kinds: ['string'] },
  },
  closed: ['name', 'situation', 'message'],
};

const archivistMessagesCommandErrorCodeShape: Shape = {
  kinds: ['string'],
  enum: ['peer-unavailable', 'not-found', 'not-registered', 'none-pending'],
};

const archivistMessagesRefusalsItemShape: Shape = {
  kinds: ['object'],
  required: ['name', 'operations', 'situation', 'message'],
  members: {
    name: { kinds: ['string'] },
    operations: { kinds: ['array'], items: { kinds: ['string'] } },
    code: archivistMessagesCommandErrorCodeShape,
    situation: { kinds: ['string'] },
    message: { kinds: ['string'] },
  },
  closed: ['name', 'operations', 'code', 'situation', 'message'],
};

const archivistMessagesUnauthorizedShape: Shape = {
  kinds: ['object'],
  required: ['status', 'error', 'presented', 'absent'],
  members: {
    status: { kinds: ['integer'] },
    error: { kinds: ['string'] },
    presented: { kinds: ['string'] },
    absent: { kinds: ['string'] },
  },
  closed: ['status', 'error', 'presented', 'absent'],
};

const archivistMessagesMethodShape: Shape = {
  kinds: ['string'],
  enum: ['GET', 'PUT', 'POST'],
};

const archivistMessagesHttpItemShape: Shape = {
  kinds: ['object'],
  required: ['name', 'method', 'route', 'status', 'situation', 'error'],
  members: {
    name: { kinds: ['string'] },
    method: archivistMessagesMethodShape,
    route: { kinds: ['string'] },
    status: { kinds: ['integer'] },
    code: { kinds: ['string'] },
    situation: { kinds: ['string'] },
    error: { kinds: ['string'] },
  },
  closed: ['name', 'method', 'route', 'status', 'code', 'situation', 'error'],
};

const archivistMessagesLogLevelShape: Shape = {
  kinds: ['string'],
  enum: ['error', 'warn', 'info', 'http', 'debug'],
};

const archivistMessagesLoggedItemShape: Shape = {
  kinds: ['object'],
  required: ['name', 'level', 'situation', 'message', 'fields'],
  members: {
    name: { kinds: ['string'] },
    level: archivistMessagesLogLevelShape,
    situation: { kinds: ['string'] },
    message: { kinds: ['string'] },
    fields: { kinds: ['object'], values: { kinds: ['string'] } },
  },
  closed: ['name', 'level', 'situation', 'message', 'fields'],
};

const archivistMessagesTableShape: Shape = {
  kinds: ['object'],
  required: [
    '$comment',
    'boot',
    'unsent',
    'refusals',
    'unauthorized',
    'http',
    'logged',
  ],
  members: {
    $comment: { kinds: ['string'] },
    boot: { kinds: ['array'], items: archivistMessagesBootItemShape },
    unsent: { kinds: ['array'], items: archivistMessagesUnsentItemShape },
    refusals: { kinds: ['array'], items: archivistMessagesRefusalsItemShape },
    unauthorized: archivistMessagesUnauthorizedShape,
    http: { kinds: ['array'], items: archivistMessagesHttpItemShape },
    logged: { kinds: ['array'], items: archivistMessagesLoggedItemShape },
  },
  closed: [
    '$comment',
    'boot',
    'unsent',
    'refusals',
    'unauthorized',
    'http',
    'logged',
  ],
};

/** protocol/specs/src/archivist/messages.json, read as its table's model. */
export function archivistMessages(root: string): tables['ArchivistMessages'] {
  return printed<tables['ArchivistMessages']>(
    root,
    'specs/src/archivist/messages.json',
    archivistMessagesTableShape,
  );
}

export type ArchivistShardCasesCasesItem = {
  why: string;
  key: string;
  shard: string;
};

export type ArchivistShardCasesTable = {
  $comment: string;
  cases: ArchivistShardCasesCasesItem[];
};

const archivistShardCasesCasesItemShape: Shape = {
  kinds: ['object'],
  required: ['why', 'key', 'shard'],
  members: {
    why: { kinds: ['string'] },
    key: { kinds: ['string'] },
    shard: { kinds: ['string'] },
  },
  closed: ['why', 'key', 'shard'],
};

const archivistShardCasesTableShape: Shape = {
  kinds: ['object'],
  required: ['$comment', 'cases'],
  members: {
    $comment: { kinds: ['string'] },
    cases: { kinds: ['array'], items: archivistShardCasesCasesItemShape },
  },
  closed: ['$comment', 'cases'],
};

/** protocol/specs/src/archivist/shard-cases.json, read as its table's model. */
export function archivistShardCases(root: string): ArchivistShardCasesTable {
  return printed<ArchivistShardCasesTable>(
    root,
    'specs/src/archivist/shard-cases.json',
    archivistShardCasesTableShape,
  );
}

export type BusAnswerCasesOperationName =
  | 'bind:update-body'
  | 'browse:resource-requested'
  | 'browse:resources-requested'
  | 'browse:annotation-requested'
  | 'browse:annotation-history-requested'
  | 'browse:events-requested'
  | 'browse:entity-types-requested'
  | 'browse:tag-schemas-requested'
  | 'browse:engines-requested'
  | 'browse:profiles-requested'
  | 'browse:kb-requested'
  | 'browse:directory-requested'
  | 'browse:conversations-requested'
  | 'frame:add-entity-type'
  | 'frame:add-tag-schema'
  | 'gather:requested'
  | 'gather:resource-requested'
  | 'gather:summary-requested'
  | 'gather:referenced-by-requested'
  | 'gather:limits-requested'
  | 'job:create'
  | 'job:ask'
  | 'job:status-requested'
  | 'job:list-requested'
  | 'job:take'
  | 'job:claim'
  | 'job:settle'
  | 'job:cancel-requested'
  | 'job:register-workers'
  | 'job:workers-requested'
  | 'job:append'
  | 'conversation:start-run'
  | 'conversation:call-tools'
  | 'conversation:return-tool'
  | 'conversation:end-run'
  | 'mark:create-request'
  | 'mark:commit'
  | 'mark:delete'
  | 'mark:archive'
  | 'mark:unarchive'
  | 'mark:update-entity-types'
  | 'mark:name-conversation'
  | 'match:search-requested'
  | 'match:resources-requested'
  | 'match:limits-requested'
  | 'weave:rebuild'
  | 'yield:create'
  | 'yield:clone-persist'
  | 'yield:update'
  | 'yield:clone-create'
  | 'yield:clone-resource-requested'
  | 'yield:clone-token-requested'
  | 'yield:add-turn';

export type BusAnswerCasesBusFrame = {
  channel: string;
  correlationId?: string;
  payload: Json;
  scope?: string;
};

export type BusAnswerCasesAnswers = {
  answers: Json;
};

export type BusAnswerCasesFails = {
  fails: Json;
};

export type BusAnswerCasesRaises = {
  raises: string;
};

export type BusAnswerCasesHandled =
  BusAnswerCasesAnswers | BusAnswerCasesFails | BusAnswerCasesRaises;

export type BusAnswerCasesCasesItem = {
  why: string;
  operation: BusAnswerCasesOperationName;
  frame: BusAnswerCasesBusFrame;
  handled?: BusAnswerCasesHandled;
  sends: BusAnswerCasesBusFrame | null;
};

export type BusAnswerCasesTable = {
  $comment: string;
  cases: BusAnswerCasesCasesItem[];
};

const busAnswerCasesOperationNameShape: Shape = {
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
};

const busAnswerCasesBusFrameShape: Shape = {
  kinds: ['object'],
  required: ['channel', 'payload'],
  members: {
    channel: { kinds: ['string'] },
    correlationId: { kinds: ['string'] },
    payload: {},
    scope: { kinds: ['string'] },
  },
  closed: ['channel', 'correlationId', 'payload', 'scope'],
};

const busAnswerCasesAnswersShape: Shape = {
  kinds: ['object'],
  required: ['answers'],
  members: {
    answers: {},
  },
  closed: ['answers'],
};

const busAnswerCasesFailsShape: Shape = {
  kinds: ['object'],
  required: ['fails'],
  members: {
    fails: {},
  },
  closed: ['fails'],
};

const busAnswerCasesRaisesShape: Shape = {
  kinds: ['object'],
  required: ['raises'],
  members: {
    raises: { kinds: ['string'] },
  },
  closed: ['raises'],
};

const busAnswerCasesHandledShape: Shape = {
  oneOf: [
    busAnswerCasesAnswersShape,
    busAnswerCasesFailsShape,
    busAnswerCasesRaisesShape,
  ],
};

const busAnswerCasesCasesItemShape: Shape = {
  kinds: ['object'],
  required: ['why', 'operation', 'frame', 'sends'],
  members: {
    why: { kinds: ['string'] },
    operation: busAnswerCasesOperationNameShape,
    frame: busAnswerCasesBusFrameShape,
    handled: busAnswerCasesHandledShape,
    sends: { oneOf: [busAnswerCasesBusFrameShape, { kinds: ['null'] }] },
  },
  closed: ['why', 'operation', 'frame', 'handled', 'sends'],
};

const busAnswerCasesTableShape: Shape = {
  kinds: ['object'],
  required: ['$comment', 'cases'],
  members: {
    $comment: { kinds: ['string'] },
    cases: { kinds: ['array'], items: busAnswerCasesCasesItemShape },
  },
  closed: ['$comment', 'cases'],
};

/** protocol/specs/src/bus/answer-cases.json, read as its table's model. */
export function busAnswerCases(root: string): BusAnswerCasesTable {
  return printed<BusAnswerCasesTable>(
    root,
    'specs/src/bus/answer-cases.json',
    busAnswerCasesTableShape,
  );
}

export type BusEventIdCasesBusFrame = {
  channel: string;
  correlationId?: string;
  payload: Json;
  scope?: string;
};

export type BusEventIdCasesPersisted = {
  persisted: string;
};

export type BusEventIdCasesReply = {
  reply: string;
};

export type BusEventIdCasesEphemeral = {
  ephemeral: true;
};

export type BusEventIdCasesId =
  BusEventIdCasesPersisted | BusEventIdCasesReply | BusEventIdCasesEphemeral;

export type BusEventIdCasesCasesItem = {
  why: string;
  frame: BusEventIdCasesBusFrame;
  id: BusEventIdCasesId;
};

export type BusEventIdCasesTable = {
  $comment: string;
  cases: BusEventIdCasesCasesItem[];
};

const busEventIdCasesBusFrameShape: Shape = {
  kinds: ['object'],
  required: ['channel', 'payload'],
  members: {
    channel: { kinds: ['string'] },
    correlationId: { kinds: ['string'] },
    payload: {},
    scope: { kinds: ['string'] },
  },
  closed: ['channel', 'correlationId', 'payload', 'scope'],
};

const busEventIdCasesPersistedShape: Shape = {
  kinds: ['object'],
  required: ['persisted'],
  members: {
    persisted: { kinds: ['string'] },
  },
  closed: ['persisted'],
};

const busEventIdCasesReplyShape: Shape = {
  kinds: ['object'],
  required: ['reply'],
  members: {
    reply: { kinds: ['string'] },
  },
  closed: ['reply'],
};

const busEventIdCasesEphemeralShape: Shape = {
  kinds: ['object'],
  required: ['ephemeral'],
  members: {
    ephemeral: { enum: [true] },
  },
  closed: ['ephemeral'],
};

const busEventIdCasesIdShape: Shape = {
  oneOf: [
    busEventIdCasesPersistedShape,
    busEventIdCasesReplyShape,
    busEventIdCasesEphemeralShape,
  ],
};

const busEventIdCasesCasesItemShape: Shape = {
  kinds: ['object'],
  required: ['why', 'frame', 'id'],
  members: {
    why: { kinds: ['string'] },
    frame: busEventIdCasesBusFrameShape,
    id: busEventIdCasesIdShape,
  },
  closed: ['why', 'frame', 'id'],
};

const busEventIdCasesTableShape: Shape = {
  kinds: ['object'],
  required: ['$comment', 'cases'],
  members: {
    $comment: { kinds: ['string'] },
    cases: { kinds: ['array'], items: busEventIdCasesCasesItemShape },
  },
  closed: ['$comment', 'cases'],
};

/** protocol/specs/src/bus/event-id-cases.json, read as its table's model. */
export function busEventIdCases(root: string): BusEventIdCasesTable {
  return printed<BusEventIdCasesTable>(
    root,
    'specs/src/bus/event-id-cases.json',
    busEventIdCasesTableShape,
  );
}

export type BusFrameCasesBusFrame = {
  channel: string;
  correlationId?: string;
  payload: Json;
  scope?: string;
};

export type BusFrameCasesDelivered = {
  why: string;
  frame: BusFrameCasesBusFrame;
  read?: Json;
};

export type BusFrameCasesFrameRefusalReason = 'lacks' | 'malformed';

export type BusFrameCasesTold = 'readers' | 'failure-report';

export type BusFrameCasesPayload = 'as it came' | 'none';

export type BusFrameCasesRequest = 'fails' | 'waits';

export type BusFrameCasesFrameRefused = {
  why: string;
  frame: Json;
  refused: true;
  member: string;
  reason: BusFrameCasesFrameRefusalReason;
  told: BusFrameCasesTold;
  payload: BusFrameCasesPayload;
  correlationId?: string;
  request?: BusFrameCasesRequest;
};

export type BusFrameCasesLineRefused = {
  why: string;
  data: string;
  refused: true;
  member: string;
  reason: BusFrameCasesFrameRefusalReason;
  told: BusFrameCasesTold;
  payload: 'none';
  correlationId?: string;
  request?: BusFrameCasesRequest;
};

export type BusFrameCasesCasesItem =
  BusFrameCasesDelivered | BusFrameCasesFrameRefused | BusFrameCasesLineRefused;

export type BusFrameCasesTable = {
  $comment: string;
  cases: BusFrameCasesCasesItem[];
};

const busFrameCasesBusFrameShape: Shape = {
  kinds: ['object'],
  required: ['channel', 'payload'],
  members: {
    channel: { kinds: ['string'] },
    correlationId: { kinds: ['string'] },
    payload: {},
    scope: { kinds: ['string'] },
  },
  closed: ['channel', 'correlationId', 'payload', 'scope'],
};

const busFrameCasesDeliveredShape: Shape = {
  kinds: ['object'],
  required: ['why', 'frame'],
  members: {
    why: { kinds: ['string'] },
    frame: busFrameCasesBusFrameShape,
    read: {},
  },
  closed: ['why', 'frame', 'read'],
};

const busFrameCasesFrameRefusalReasonShape: Shape = {
  kinds: ['string'],
  enum: ['lacks', 'malformed'],
};

const busFrameCasesToldShape: Shape = {
  kinds: ['string'],
  enum: ['readers', 'failure-report'],
};

const busFrameCasesPayloadShape: Shape = {
  kinds: ['string'],
  enum: ['as it came', 'none'],
};

const busFrameCasesRequestShape: Shape = {
  kinds: ['string'],
  enum: ['fails', 'waits'],
};

const busFrameCasesFrameRefusedShape: Shape = {
  kinds: ['object'],
  required: ['why', 'frame', 'refused', 'member', 'reason', 'told', 'payload'],
  members: {
    why: { kinds: ['string'] },
    frame: {},
    refused: { enum: [true] },
    member: { kinds: ['string'] },
    reason: busFrameCasesFrameRefusalReasonShape,
    told: busFrameCasesToldShape,
    payload: busFrameCasesPayloadShape,
    correlationId: { kinds: ['string'] },
    request: busFrameCasesRequestShape,
  },
  closed: [
    'why',
    'frame',
    'refused',
    'member',
    'reason',
    'told',
    'payload',
    'correlationId',
    'request',
  ],
};

const busFrameCasesLineRefusedShape: Shape = {
  kinds: ['object'],
  required: ['why', 'data', 'refused', 'member', 'reason', 'told', 'payload'],
  members: {
    why: { kinds: ['string'] },
    data: { kinds: ['string'] },
    refused: { enum: [true] },
    member: { kinds: ['string'] },
    reason: busFrameCasesFrameRefusalReasonShape,
    told: busFrameCasesToldShape,
    payload: { enum: ['none'] },
    correlationId: { kinds: ['string'] },
    request: busFrameCasesRequestShape,
  },
  closed: [
    'why',
    'data',
    'refused',
    'member',
    'reason',
    'told',
    'payload',
    'correlationId',
    'request',
  ],
};

const busFrameCasesCasesItemShape: Shape = {
  oneOf: [
    busFrameCasesDeliveredShape,
    busFrameCasesFrameRefusedShape,
    busFrameCasesLineRefusedShape,
  ],
};

const busFrameCasesTableShape: Shape = {
  kinds: ['object'],
  required: ['$comment', 'cases'],
  members: {
    $comment: { kinds: ['string'] },
    cases: { kinds: ['array'], items: busFrameCasesCasesItemShape },
  },
  closed: ['$comment', 'cases'],
};

/** protocol/specs/src/bus/frame-cases.json, read as its table's model. */
export function busFrameCases(root: string): BusFrameCasesTable {
  return printed<BusFrameCasesTable>(
    root,
    'specs/src/bus/frame-cases.json',
    busFrameCasesTableShape,
  );
}

export type BusLogCasesCasesItem = {
  why: string;
  channel?: string;
  payload: { [key: string]: Json };
  shown: { [key: string]: Json };
};

export type BusLogCasesTable = {
  $comment: string;
  names: string[];
  cases: BusLogCasesCasesItem[];
};

const busLogCasesCasesItemShape: Shape = {
  kinds: ['object'],
  required: ['why', 'payload', 'shown'],
  members: {
    why: { kinds: ['string'] },
    channel: { kinds: ['string'] },
    payload: { kinds: ['object'], values: {} },
    shown: { kinds: ['object'], values: {} },
  },
  closed: ['why', 'channel', 'payload', 'shown'],
};

const busLogCasesTableShape: Shape = {
  kinds: ['object'],
  required: ['$comment', 'names', 'cases'],
  members: {
    $comment: { kinds: ['string'] },
    names: { kinds: ['array'], items: { kinds: ['string'] } },
    cases: { kinds: ['array'], items: busLogCasesCasesItemShape },
  },
  closed: ['$comment', 'names', 'cases'],
};

/** protocol/specs/src/bus/log-cases.json, read as its table's model. */
export function busLogCases(root: string): BusLogCasesTable {
  return printed<BusLogCasesTable>(
    root,
    'specs/src/bus/log-cases.json',
    busLogCasesTableShape,
  );
}

export type BusRegistryChannelOrder = {
  eventMap: string[];
  schemas: string[];
};

export type BusRegistrySection = {
  section: string;
};

export type BusRegistryObject = {
  items: string[];
};

export type BusRegistryEventNameItem = string | BusRegistryObject;

export type BusRegistryComment = {
  comment: BusRegistryEventNameItem[];
};

export type BusRegistryDoc = {
  doc: BusRegistryEventNameItem[];
};

export type BusRegistryLeadItem =
  '' | BusRegistrySection | BusRegistryComment | BusRegistryDoc;

export type BusRegistryDocs = {
  lead: BusRegistryLeadItem[];
  trailing: string;
};

export type BusRegistrySchema = {
  channel: string;
  shape: 'schema';
  schema: string;
  validate: string | null;
  docs: BusRegistryDocs;
  schemaDocs: BusRegistryDocs;
};

export type BusRegistryEnvelope = {
  channel: string;
  shape: 'envelope';
  schema: string;
  validate: string | null;
  docs: BusRegistryDocs;
  schemaDocs: BusRegistryDocs;
};

export type BusRegistryKind =
  'resource' | 'vocabulary' | 'principal' | 'conversation';

export type BusRegistryStream = {
  kind: BusRegistryKind;
  namedBy?: string;
};

export type BusRegistryStoredEvent = {
  channel: string;
  shape: 'storedEvent';
  event: string;
  payload: string;
  enriched?: true;
  stream: BusRegistryStream;
  validate: string | null;
  docs: BusRegistryDocs;
  schemaDocs: BusRegistryDocs;
};

export type BusRegistryVoid = {
  channel: string;
  shape: 'void';
  validate: string | null;
  docs: BusRegistryDocs;
  schemaDocs: BusRegistryDocs;
};

export type BusRegistryEmpty = {
  channel: string;
  shape: 'empty';
  validate: string | null;
  docs: BusRegistryDocs;
  schemaDocs: BusRegistryDocs;
};

export type BusRegistryChannelsItem =
  | BusRegistrySchema
  | BusRegistryEnvelope
  | BusRegistryStoredEvent
  | BusRegistryVoid
  | BusRegistryEmpty;

export type BusRegistryServiceTelemetryTelemetryServicesItem =
  | 'archivist'
  | 'dispatcher'
  | 'gateway'
  | 'librarian'
  | 'smelter'
  | 'weaver'
  | 'worker';

export type BusRegistryOperationsItem = {
  request: string;
  result: string;
  failure: string;
  answeredBy: BusRegistryServiceTelemetryTelemetryServicesItem;
  docs: BusRegistryDocs;
};

export type BusRegistryBusRegistryDocs = {
  eventName: BusRegistryEventNameItem[];
  enrichedEvents: BusRegistryEventNameItem[];
  channelSchemas: BusRegistryEventNameItem[];
  emittableChannel: BusRegistryEventNameItem[];
};

export type BusRegistryInProcess = {
  doc: BusRegistryEventNameItem[];
  channels: string[];
};

export type BusRegistryBusRegistryKind = {
  doc: BusRegistryEventNameItem[];
  command: string[];
  event: string[];
};

export type BusRegistryAudience = {
  doc: BusRegistryEventNameItem[];
  everyone: string[];
  scoped: string[];
  declared: string[];
};

export type BusRegistryEffect = {
  doc: BusRegistryEventNameItem[];
  writes: string[];
  reads: string[];
};

export type BusRegistryRolesItem = {
  role: string;
  channels: string[];
};

export type BusRegistryMayEmit = {
  doc: BusRegistryEventNameItem[];
  anyone: string[];
  roles: BusRegistryRolesItem[];
  nobody: string[];
  replies: string;
};

export type BusRegistryTakesNoneItem = {
  why: string;
  channels: string[];
};

export type BusRegistryInstrument = {
  doc: BusRegistryEventNameItem[];
  field: string;
  takes: string[];
  takesNone: BusRegistryTakesNoneItem[];
};

export type BusRegistryTrace = {
  meaning: string;
  field: string;
};

export type BusRegistryStamps = {
  meaning: string;
  emitter: string;
};

export type BusRegistryTable = {
  $comment: string;
  channelOrder: BusRegistryChannelOrder;
  channels: BusRegistryChannelsItem[];
  operations: BusRegistryOperationsItem[];
  docs: BusRegistryBusRegistryDocs;
  inProcess: BusRegistryInProcess;
  kind: BusRegistryBusRegistryKind;
  audience: BusRegistryAudience;
  effect: BusRegistryEffect;
  mayEmit: BusRegistryMayEmit;
  instrument: BusRegistryInstrument;
  trace: BusRegistryTrace;
  stamps: BusRegistryStamps;
};

const busRegistryChannelOrderShape: Shape = {
  kinds: ['object'],
  required: ['eventMap', 'schemas'],
  members: {
    eventMap: { kinds: ['array'], items: { kinds: ['string'] } },
    schemas: { kinds: ['array'], items: { kinds: ['string'] } },
  },
  closed: ['eventMap', 'schemas'],
};

const busRegistrySectionShape: Shape = {
  kinds: ['object'],
  required: ['section'],
  members: {
    section: { kinds: ['string'] },
  },
  closed: ['section'],
};

const busRegistryObjectShape: Shape = {
  kinds: ['object'],
  required: ['items'],
  members: {
    items: { kinds: ['array'], items: { kinds: ['string'] } },
  },
  closed: ['items'],
};

const busRegistryEventNameItemShape: Shape = {
  oneOf: [{ kinds: ['string'] }, busRegistryObjectShape],
};

const busRegistryCommentShape: Shape = {
  kinds: ['object'],
  required: ['comment'],
  members: {
    comment: { kinds: ['array'], items: busRegistryEventNameItemShape },
  },
  closed: ['comment'],
};

const busRegistryDocShape: Shape = {
  kinds: ['object'],
  required: ['doc'],
  members: {
    doc: { kinds: ['array'], items: busRegistryEventNameItemShape },
  },
  closed: ['doc'],
};

const busRegistryLeadItemShape: Shape = {
  oneOf: [
    { enum: [''] },
    busRegistrySectionShape,
    busRegistryCommentShape,
    busRegistryDocShape,
  ],
};

const busRegistryDocsShape: Shape = {
  kinds: ['object'],
  required: ['lead', 'trailing'],
  members: {
    lead: { kinds: ['array'], items: busRegistryLeadItemShape },
    trailing: { kinds: ['string'] },
  },
  closed: ['lead', 'trailing'],
};

const busRegistrySchemaShape: Shape = {
  kinds: ['object'],
  required: ['channel', 'shape', 'schema', 'validate', 'docs', 'schemaDocs'],
  members: {
    channel: { kinds: ['string'] },
    shape: { enum: ['schema'] },
    schema: { kinds: ['string'] },
    validate: { oneOf: [{ kinds: ['string'] }, { kinds: ['null'] }] },
    docs: busRegistryDocsShape,
    schemaDocs: busRegistryDocsShape,
  },
  closed: ['channel', 'shape', 'schema', 'validate', 'docs', 'schemaDocs'],
};

const busRegistryEnvelopeShape: Shape = {
  kinds: ['object'],
  required: ['channel', 'shape', 'schema', 'validate', 'docs', 'schemaDocs'],
  members: {
    channel: { kinds: ['string'] },
    shape: { enum: ['envelope'] },
    schema: { kinds: ['string'] },
    validate: { oneOf: [{ kinds: ['string'] }, { kinds: ['null'] }] },
    docs: busRegistryDocsShape,
    schemaDocs: busRegistryDocsShape,
  },
  closed: ['channel', 'shape', 'schema', 'validate', 'docs', 'schemaDocs'],
};

const busRegistryKindShape: Shape = {
  kinds: ['string'],
  enum: ['resource', 'vocabulary', 'principal', 'conversation'],
};

const busRegistryStreamShape: Shape = {
  kinds: ['object'],
  required: ['kind'],
  members: {
    kind: busRegistryKindShape,
    namedBy: { kinds: ['string'] },
  },
  closed: ['kind', 'namedBy'],
};

const busRegistryStoredEventShape: Shape = {
  kinds: ['object'],
  required: [
    'channel',
    'shape',
    'event',
    'payload',
    'stream',
    'validate',
    'docs',
    'schemaDocs',
  ],
  members: {
    channel: { kinds: ['string'] },
    shape: { enum: ['storedEvent'] },
    event: { kinds: ['string'] },
    payload: { kinds: ['string'] },
    enriched: { enum: [true] },
    stream: busRegistryStreamShape,
    validate: { oneOf: [{ kinds: ['string'] }, { kinds: ['null'] }] },
    docs: busRegistryDocsShape,
    schemaDocs: busRegistryDocsShape,
  },
  closed: [
    'channel',
    'shape',
    'event',
    'payload',
    'enriched',
    'stream',
    'validate',
    'docs',
    'schemaDocs',
  ],
};

const busRegistryVoidShape: Shape = {
  kinds: ['object'],
  required: ['channel', 'shape', 'validate', 'docs', 'schemaDocs'],
  members: {
    channel: { kinds: ['string'] },
    shape: { enum: ['void'] },
    validate: { oneOf: [{ kinds: ['string'] }, { kinds: ['null'] }] },
    docs: busRegistryDocsShape,
    schemaDocs: busRegistryDocsShape,
  },
  closed: ['channel', 'shape', 'validate', 'docs', 'schemaDocs'],
};

const busRegistryEmptyShape: Shape = {
  kinds: ['object'],
  required: ['channel', 'shape', 'validate', 'docs', 'schemaDocs'],
  members: {
    channel: { kinds: ['string'] },
    shape: { enum: ['empty'] },
    validate: { oneOf: [{ kinds: ['string'] }, { kinds: ['null'] }] },
    docs: busRegistryDocsShape,
    schemaDocs: busRegistryDocsShape,
  },
  closed: ['channel', 'shape', 'validate', 'docs', 'schemaDocs'],
};

const busRegistryChannelsItemShape: Shape = {
  oneOf: [
    busRegistrySchemaShape,
    busRegistryEnvelopeShape,
    busRegistryStoredEventShape,
    busRegistryVoidShape,
    busRegistryEmptyShape,
  ],
};

const busRegistryServiceTelemetryTelemetryServicesItemShape: Shape = {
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
};

const busRegistryOperationsItemShape: Shape = {
  kinds: ['object'],
  required: ['request', 'result', 'failure', 'answeredBy', 'docs'],
  members: {
    request: { kinds: ['string'] },
    result: { kinds: ['string'] },
    failure: { kinds: ['string'] },
    answeredBy: busRegistryServiceTelemetryTelemetryServicesItemShape,
    docs: busRegistryDocsShape,
  },
  closed: ['request', 'result', 'failure', 'answeredBy', 'docs'],
};

const busRegistryBusRegistryDocsShape: Shape = {
  kinds: ['object'],
  required: [
    'eventName',
    'enrichedEvents',
    'channelSchemas',
    'emittableChannel',
  ],
  members: {
    eventName: { kinds: ['array'], items: busRegistryEventNameItemShape },
    enrichedEvents: { kinds: ['array'], items: busRegistryEventNameItemShape },
    channelSchemas: { kinds: ['array'], items: busRegistryEventNameItemShape },
    emittableChannel: {
      kinds: ['array'],
      items: busRegistryEventNameItemShape,
    },
  },
  closed: ['eventName', 'enrichedEvents', 'channelSchemas', 'emittableChannel'],
};

const busRegistryInProcessShape: Shape = {
  kinds: ['object'],
  required: ['doc', 'channels'],
  members: {
    doc: { kinds: ['array'], items: busRegistryEventNameItemShape },
    channels: { kinds: ['array'], items: { kinds: ['string'] } },
  },
  closed: ['doc', 'channels'],
};

const busRegistryBusRegistryKindShape: Shape = {
  kinds: ['object'],
  required: ['doc', 'command', 'event'],
  members: {
    doc: { kinds: ['array'], items: busRegistryEventNameItemShape },
    command: { kinds: ['array'], items: { kinds: ['string'] } },
    event: { kinds: ['array'], items: { kinds: ['string'] } },
  },
  closed: ['doc', 'command', 'event'],
};

const busRegistryAudienceShape: Shape = {
  kinds: ['object'],
  required: ['doc', 'everyone', 'scoped', 'declared'],
  members: {
    doc: { kinds: ['array'], items: busRegistryEventNameItemShape },
    everyone: { kinds: ['array'], items: { kinds: ['string'] } },
    scoped: { kinds: ['array'], items: { kinds: ['string'] } },
    declared: { kinds: ['array'], items: { kinds: ['string'] } },
  },
  closed: ['doc', 'everyone', 'scoped', 'declared'],
};

const busRegistryEffectShape: Shape = {
  kinds: ['object'],
  required: ['doc', 'writes', 'reads'],
  members: {
    doc: { kinds: ['array'], items: busRegistryEventNameItemShape },
    writes: { kinds: ['array'], items: { kinds: ['string'] } },
    reads: { kinds: ['array'], items: { kinds: ['string'] } },
  },
  closed: ['doc', 'writes', 'reads'],
};

const busRegistryRolesItemShape: Shape = {
  kinds: ['object'],
  required: ['role', 'channels'],
  members: {
    role: { kinds: ['string'] },
    channels: { kinds: ['array'], items: { kinds: ['string'] } },
  },
  closed: ['role', 'channels'],
};

const busRegistryMayEmitShape: Shape = {
  kinds: ['object'],
  required: ['doc', 'anyone', 'roles', 'nobody', 'replies'],
  members: {
    doc: { kinds: ['array'], items: busRegistryEventNameItemShape },
    anyone: { kinds: ['array'], items: { kinds: ['string'] } },
    roles: { kinds: ['array'], items: busRegistryRolesItemShape },
    nobody: { kinds: ['array'], items: { kinds: ['string'] } },
    replies: { kinds: ['string'] },
  },
  closed: ['doc', 'anyone', 'roles', 'nobody', 'replies'],
};

const busRegistryTakesNoneItemShape: Shape = {
  kinds: ['object'],
  required: ['why', 'channels'],
  members: {
    why: { kinds: ['string'] },
    channels: { kinds: ['array'], items: { kinds: ['string'] } },
  },
  closed: ['why', 'channels'],
};

const busRegistryInstrumentShape: Shape = {
  kinds: ['object'],
  required: ['doc', 'field', 'takes', 'takesNone'],
  members: {
    doc: { kinds: ['array'], items: busRegistryEventNameItemShape },
    field: { kinds: ['string'] },
    takes: { kinds: ['array'], items: { kinds: ['string'] } },
    takesNone: { kinds: ['array'], items: busRegistryTakesNoneItemShape },
  },
  closed: ['doc', 'field', 'takes', 'takesNone'],
};

const busRegistryTraceShape: Shape = {
  kinds: ['object'],
  required: ['meaning', 'field'],
  members: {
    meaning: { kinds: ['string'] },
    field: { kinds: ['string'] },
  },
  closed: ['meaning', 'field'],
};

const busRegistryStampsShape: Shape = {
  kinds: ['object'],
  required: ['meaning', 'emitter'],
  members: {
    meaning: { kinds: ['string'] },
    emitter: { kinds: ['string'] },
  },
  closed: ['meaning', 'emitter'],
};

const busRegistryTableShape: Shape = {
  kinds: ['object'],
  required: [
    '$comment',
    'channelOrder',
    'channels',
    'operations',
    'docs',
    'inProcess',
    'kind',
    'audience',
    'effect',
    'mayEmit',
    'instrument',
    'trace',
    'stamps',
  ],
  members: {
    $comment: { kinds: ['string'] },
    channelOrder: busRegistryChannelOrderShape,
    channels: { kinds: ['array'], items: busRegistryChannelsItemShape },
    operations: { kinds: ['array'], items: busRegistryOperationsItemShape },
    docs: busRegistryBusRegistryDocsShape,
    inProcess: busRegistryInProcessShape,
    kind: busRegistryBusRegistryKindShape,
    audience: busRegistryAudienceShape,
    effect: busRegistryEffectShape,
    mayEmit: busRegistryMayEmitShape,
    instrument: busRegistryInstrumentShape,
    trace: busRegistryTraceShape,
    stamps: busRegistryStampsShape,
  },
  closed: [
    '$comment',
    'channelOrder',
    'channels',
    'operations',
    'docs',
    'inProcess',
    'kind',
    'audience',
    'effect',
    'mayEmit',
    'instrument',
    'trace',
    'stamps',
  ],
};

/** protocol/specs/src/bus/registry.json, read as its table's model. */
export function busRegistry(root: string): BusRegistryTable {
  return printed<BusRegistryTable>(
    root,
    'specs/src/bus/registry.json',
    busRegistryTableShape,
  );
}

const busReplyBoundsByShape: Shape = {
  kinds: ['object'],
  required: ['by'],
  members: {
    by: { kinds: ['string'] },
  },
  closed: ['by'],
};

const busReplyBoundsNeverShape: Shape = {
  kinds: ['object'],
  required: ['never'],
  members: {
    never: { kinds: ['string'] },
  },
  closed: ['never'],
};

const busReplyBoundsGrowsShape: Shape = {
  kinds: ['object'],
  required: ['grows'],
  members: {
    grows: { kinds: ['string'] },
  },
  closed: ['grows'],
};

const busReplyBoundsValueValueShape: Shape = {
  oneOf: [
    busReplyBoundsByShape,
    busReplyBoundsNeverShape,
    busReplyBoundsGrowsShape,
  ],
};

const busReplyBoundsTableShape: Shape = {
  kinds: ['object'],
  required: ['$comment', 'replies'],
  members: {
    $comment: { kinds: ['string'] },
    replies: {
      kinds: ['object'],
      values: { kinds: ['object'], values: busReplyBoundsValueValueShape },
    },
  },
  closed: ['$comment', 'replies'],
};

/** protocol/specs/src/bus/reply-bounds.json, read as its table's model. */
export function busReplyBounds(root: string): tables['BusReplyBounds'] {
  return printed<tables['BusReplyBounds']>(
    root,
    'specs/src/bus/reply-bounds.json',
    busReplyBoundsTableShape,
  );
}

export type ClientClockCasesSubject =
  | 'degradedStream'
  | 'deviceGrant'
  | 'handoffLinger'
  | 'heldJobStall'
  | 'invalidationWindow'
  | 'refusedAccountToken'
  | 'refusedAgentGrant'
  | 'refusedAgentSignIn'
  | 'refusedBusRequest'
  | 'refusedStream'
  | 'renewal'
  | 'saveDebounce'
  | 'scopeLetGo'
  | 'scopeTaken'
  | 'sharedAccountToken'
  | 'timedOutBusRequest'
  | 'unansweredEmit'
  | 'unansweredRequest'
  | 'unansweredStream'
  | 'unreachableAgentSignIn';

export type ClientClockCasesCounted = {
  counted: number;
};

export type ClientClockCasesObject = {
  timing: string;
  times?: number;
  plusMs?: number;
};

export type ClientClockCasesPassPass = number | ClientClockCasesObject;

export type ClientClockCasesPass = {
  pass: ClientClockCasesPassPass;
};

export type ClientClockCasesItemStepsItem = 'settle' | 'act';

export type ClientClockCasesStepsItem =
  | ClientClockCasesItemStepsItem
  | ClientClockCasesCounted
  | ClientClockCasesPass;

export type ClientClockCasesGiven = {
  retryAfterSeconds?: number;
  lifetimeSeconds?: number;
  intervalSeconds?: number;
  answers?: string[];
  status?: number;
};

export type ClientClockCasesCasesItem = {
  subject: ClientClockCasesSubject;
  case: string;
  steps: ClientClockCasesStepsItem[];
  given?: ClientClockCasesGiven;
};

export type ClientClockCasesTable = {
  $comment: string;
  cases: ClientClockCasesCasesItem[];
};

const clientClockCasesSubjectShape: Shape = {
  kinds: ['string'],
  enum: [
    'degradedStream',
    'deviceGrant',
    'handoffLinger',
    'heldJobStall',
    'invalidationWindow',
    'refusedAccountToken',
    'refusedAgentGrant',
    'refusedAgentSignIn',
    'refusedBusRequest',
    'refusedStream',
    'renewal',
    'saveDebounce',
    'scopeLetGo',
    'scopeTaken',
    'sharedAccountToken',
    'timedOutBusRequest',
    'unansweredEmit',
    'unansweredRequest',
    'unansweredStream',
    'unreachableAgentSignIn',
  ],
};

const clientClockCasesCountedShape: Shape = {
  kinds: ['object'],
  required: ['counted'],
  members: {
    counted: { kinds: ['integer'] },
  },
  closed: ['counted'],
};

const clientClockCasesObjectShape: Shape = {
  kinds: ['object'],
  required: ['timing'],
  members: {
    timing: { kinds: ['string'] },
    times: { kinds: ['number'] },
    plusMs: { kinds: ['integer'] },
  },
  closed: ['timing', 'times', 'plusMs'],
};

const clientClockCasesPassPassShape: Shape = {
  oneOf: [{ kinds: ['integer'] }, clientClockCasesObjectShape],
};

const clientClockCasesPassShape: Shape = {
  kinds: ['object'],
  required: ['pass'],
  members: {
    pass: clientClockCasesPassPassShape,
  },
  closed: ['pass'],
};

const clientClockCasesItemStepsItemShape: Shape = {
  kinds: ['string'],
  enum: ['settle', 'act'],
};

const clientClockCasesStepsItemShape: Shape = {
  oneOf: [
    clientClockCasesItemStepsItemShape,
    clientClockCasesCountedShape,
    clientClockCasesPassShape,
  ],
};

const clientClockCasesGivenShape: Shape = {
  kinds: ['object'],
  members: {
    retryAfterSeconds: { kinds: ['integer'] },
    lifetimeSeconds: { kinds: ['integer'] },
    intervalSeconds: { kinds: ['integer'] },
    answers: { kinds: ['array'], items: { kinds: ['string'] } },
    status: { kinds: ['integer'] },
  },
  closed: [
    'retryAfterSeconds',
    'lifetimeSeconds',
    'intervalSeconds',
    'answers',
    'status',
  ],
};

const clientClockCasesCasesItemShape: Shape = {
  kinds: ['object'],
  required: ['subject', 'case', 'steps'],
  members: {
    subject: clientClockCasesSubjectShape,
    case: { kinds: ['string'] },
    steps: { kinds: ['array'], items: clientClockCasesStepsItemShape },
    given: clientClockCasesGivenShape,
  },
  closed: ['subject', 'case', 'steps', 'given'],
};

const clientClockCasesTableShape: Shape = {
  kinds: ['object'],
  required: ['$comment', 'cases'],
  members: {
    $comment: { kinds: ['string'] },
    cases: { kinds: ['array'], items: clientClockCasesCasesItemShape },
  },
  closed: ['$comment', 'cases'],
};

/** protocol/specs/src/client/clock-cases.json, read as its table's model. */
export function clientClockCases(root: string): ClientClockCasesTable {
  return printed<ClientClockCasesTable>(
    root,
    'specs/src/client/clock-cases.json',
    clientClockCasesTableShape,
  );
}

/** protocol/specs/src/client/connection-states.json, read as its table's model. */
export function clientConnectionStates(
  root: string,
): components['schemas']['ClientConnectionStates'] {
  return printed<components['schemas']['ClientConnectionStates']>(
    root,
    'specs/src/client/connection-states.json',
    { ref: 'ClientConnectionStates' },
  );
}

/** protocol/specs/src/client/option-defaults.json, read as its table's model. */
export function clientOptionDefaults(
  root: string,
): components['schemas']['ClientOptionDefaults'] {
  return printed<components['schemas']['ClientOptionDefaults']>(
    root,
    'specs/src/client/option-defaults.json',
    { ref: 'ClientOptionDefaults' },
  );
}

/** protocol/specs/src/client/refresh.json, read as its table's model. */
export function clientRefresh(
  root: string,
): components['schemas']['ClientRefresh'] {
  return printed<components['schemas']['ClientRefresh']>(
    root,
    'specs/src/client/refresh.json',
    { ref: 'ClientRefresh' },
  );
}

export type ClientRegistryTable = {
  $comment: string;
  types: { [key: string]: Json };
};

const clientRegistryTableShape: Shape = {
  kinds: ['object'],
  required: ['$comment', 'types'],
  members: {
    $comment: { kinds: ['string'] },
    types: { kinds: ['object'], values: { kinds: ['object', 'boolean'] } },
  },
  closed: ['$comment', 'types'],
};

/** protocol/specs/src/client/registry.json, read as its table's model. */
export function clientRegistry(root: string): ClientRegistryTable {
  return printed<ClientRegistryTable>(
    root,
    'specs/src/client/registry.json',
    clientRegistryTableShape,
  );
}

export type ClientShapeCasesShapeAccepted = {
  why: string;
  schema: string;
  value: Json;
};

export type ClientShapeCasesFrameRefusalReason = 'lacks' | 'malformed';

export type ClientShapeCasesShapeRefused = {
  why: string;
  schema: string;
  value: Json;
  refused: true;
  member: string;
  reason: ClientShapeCasesFrameRefusalReason;
};

export type ClientShapeCasesCasesItem =
  ClientShapeCasesShapeAccepted | ClientShapeCasesShapeRefused;

export type ClientShapeCasesTable = {
  $comment: string;
  cases: ClientShapeCasesCasesItem[];
};

const clientShapeCasesShapeAcceptedShape: Shape = {
  kinds: ['object'],
  required: ['why', 'schema', 'value'],
  members: {
    why: { kinds: ['string'] },
    schema: { kinds: ['string'] },
    value: {},
  },
  closed: ['why', 'schema', 'value'],
};

const clientShapeCasesFrameRefusalReasonShape: Shape = {
  kinds: ['string'],
  enum: ['lacks', 'malformed'],
};

const clientShapeCasesShapeRefusedShape: Shape = {
  kinds: ['object'],
  required: ['why', 'schema', 'value', 'refused', 'member', 'reason'],
  members: {
    why: { kinds: ['string'] },
    schema: { kinds: ['string'] },
    value: {},
    refused: { enum: [true] },
    member: { kinds: ['string'] },
    reason: clientShapeCasesFrameRefusalReasonShape,
  },
  closed: ['why', 'schema', 'value', 'refused', 'member', 'reason'],
};

const clientShapeCasesCasesItemShape: Shape = {
  oneOf: [
    clientShapeCasesShapeAcceptedShape,
    clientShapeCasesShapeRefusedShape,
  ],
};

const clientShapeCasesTableShape: Shape = {
  kinds: ['object'],
  required: ['$comment', 'cases'],
  members: {
    $comment: { kinds: ['string'] },
    cases: { kinds: ['array'], items: clientShapeCasesCasesItemShape },
  },
  closed: ['$comment', 'cases'],
};

/** protocol/specs/src/client/shape-cases.json, read as its table's model. */
export function clientShapeCases(root: string): ClientShapeCasesTable {
  return printed<ClientShapeCasesTable>(
    root,
    'specs/src/client/shape-cases.json',
    clientShapeCasesTableShape,
  );
}

export type ClientStateUnitsFixtures = {
  context: Json;
  generation: Json;
};

export type ClientStateUnitsAnswers = 'refuses' | 'never';

export type ClientStateUnitsTransport = {
  answers: ClientStateUnitsAnswers;
  replies?: { [key: string]: Json[] };
  delayMs?: number;
};

export type ClientStateUnitsObject = {
  timing: string;
  times?: number;
  plusMs?: number;
};

export type ClientStateUnitsPass = number | ClientStateUnitsObject;

export type ClientStateUnitsMadeValue = {
  resourceId?: string;
  locale?: string;
  delayMs?: ClientStateUnitsPass;
  debounceMs?: number;
  initialQuery?: string;
};

export type ClientStateUnitsSay = {
  say: string;
  correlationId?: string;
  payload: Json;
};

export type ClientStateUnitsDeliver = {
  deliver: string;
  correlationId?: string;
  payload: Json;
};

export type ClientStateUnitsAnswer = {
  answer: string;
  nth: number;
  reply: string;
  payload: Json;
};

export type ClientStateUnitsInvoke = {
  invoke: string;
  of: string;
  args: { [key: string]: Json };
};

export type ClientStateUnitsStepsItemPass = {
  pass: ClientStateUnitsPass;
};

export type ClientStateUnitsDispose = {
  dispose: string;
};

export type ClientStateUnitsAnswerSearch = {
  answerSearch: number;
  results: string[] | null;
};

export type ClientStateUnitsExpect = {
  expect: { [key: string]: { [key: string]: Json } };
};

export type ClientStateUnitsSentPayloads = {
  sent: string;
  payloads: Json[];
};

export type ClientStateUnitsSentCount = {
  sent: string;
  count: number;
};

export type ClientStateUnitsNothingSent = {
  nothingSent: true;
};

export type ClientStateUnitsCorrelationIdObject = {
  sent: string;
  nth: number;
};

export type ClientStateUnitsCorrelationId =
  string | ClientStateUnitsCorrelationIdObject;

export type ClientStateUnitsHeardItem = {
  channel: string;
  correlationId?: ClientStateUnitsCorrelationId;
  payload: Json;
};

export type ClientStateUnitsHeard = {
  heard: ClientStateUnitsHeardItem[];
};

export type ClientStateUnitsEnded = {
  ended: { [key: string]: string[] };
};

export type ClientStateUnitsBusDestroyed = {
  busDestroyed: boolean;
};

export type ClientStateUnitsSearched = {
  searched: string[];
};

export type ClientStateUnitsReopen = {
  reopen: true;
};

export type ClientStateUnitsStepsItem =
  | 'settle'
  | ClientStateUnitsSay
  | ClientStateUnitsDeliver
  | ClientStateUnitsAnswer
  | ClientStateUnitsInvoke
  | ClientStateUnitsStepsItemPass
  | ClientStateUnitsDispose
  | ClientStateUnitsAnswerSearch
  | ClientStateUnitsExpect
  | ClientStateUnitsSentPayloads
  | ClientStateUnitsSentCount
  | ClientStateUnitsNothingSent
  | ClientStateUnitsHeard
  | ClientStateUnitsEnded
  | ClientStateUnitsBusDestroyed
  | ClientStateUnitsSearched
  | ClientStateUnitsReopen;

export type ClientStateUnitsCasesItem = {
  unit: string;
  case: string;
  transport: ClientStateUnitsTransport;
  made: { [key: string]: ClientStateUnitsMadeValue };
  listen?: string[];
  steps: ClientStateUnitsStepsItem[];
};

export type ClientStateUnitsTable = {
  $comment: string;
  fixtures: ClientStateUnitsFixtures;
  cases: ClientStateUnitsCasesItem[];
};

const clientStateUnitsFixturesShape: Shape = {
  kinds: ['object'],
  required: ['context', 'generation'],
  members: {
    context: {},
    generation: {},
  },
  closed: ['context', 'generation'],
};

const clientStateUnitsAnswersShape: Shape = {
  kinds: ['string'],
  enum: ['refuses', 'never'],
};

const clientStateUnitsTransportShape: Shape = {
  kinds: ['object'],
  required: ['answers'],
  members: {
    answers: clientStateUnitsAnswersShape,
    replies: { kinds: ['object'], values: { kinds: ['array'], items: {} } },
    delayMs: { kinds: ['integer'] },
  },
  closed: ['answers', 'replies', 'delayMs'],
};

const clientStateUnitsObjectShape: Shape = {
  kinds: ['object'],
  required: ['timing'],
  members: {
    timing: { kinds: ['string'] },
    times: { kinds: ['number'] },
    plusMs: { kinds: ['integer'] },
  },
  closed: ['timing', 'times', 'plusMs'],
};

const clientStateUnitsPassShape: Shape = {
  oneOf: [{ kinds: ['integer'] }, clientStateUnitsObjectShape],
};

const clientStateUnitsMadeValueShape: Shape = {
  kinds: ['object'],
  members: {
    resourceId: { kinds: ['string'] },
    locale: { kinds: ['string'] },
    delayMs: clientStateUnitsPassShape,
    debounceMs: { kinds: ['integer'] },
    initialQuery: { kinds: ['string'] },
  },
  closed: ['resourceId', 'locale', 'delayMs', 'debounceMs', 'initialQuery'],
};

const clientStateUnitsSayShape: Shape = {
  kinds: ['object'],
  required: ['say', 'payload'],
  members: {
    say: { kinds: ['string'] },
    correlationId: { kinds: ['string'] },
    payload: {},
  },
  closed: ['say', 'correlationId', 'payload'],
};

const clientStateUnitsDeliverShape: Shape = {
  kinds: ['object'],
  required: ['deliver', 'payload'],
  members: {
    deliver: { kinds: ['string'] },
    correlationId: { kinds: ['string'] },
    payload: {},
  },
  closed: ['deliver', 'correlationId', 'payload'],
};

const clientStateUnitsAnswerShape: Shape = {
  kinds: ['object'],
  required: ['answer', 'nth', 'reply', 'payload'],
  members: {
    answer: { kinds: ['string'] },
    nth: { kinds: ['integer'] },
    reply: { kinds: ['string'] },
    payload: {},
  },
  closed: ['answer', 'nth', 'reply', 'payload'],
};

const clientStateUnitsInvokeShape: Shape = {
  kinds: ['object'],
  required: ['invoke', 'of', 'args'],
  members: {
    invoke: { kinds: ['string'] },
    of: { kinds: ['string'] },
    args: { kinds: ['object'], values: {} },
  },
  closed: ['invoke', 'of', 'args'],
};

const clientStateUnitsStepsItemPassShape: Shape = {
  kinds: ['object'],
  required: ['pass'],
  members: {
    pass: clientStateUnitsPassShape,
  },
  closed: ['pass'],
};

const clientStateUnitsDisposeShape: Shape = {
  kinds: ['object'],
  required: ['dispose'],
  members: {
    dispose: { kinds: ['string'] },
  },
  closed: ['dispose'],
};

const clientStateUnitsAnswerSearchShape: Shape = {
  kinds: ['object'],
  required: ['answerSearch', 'results'],
  members: {
    answerSearch: { kinds: ['integer'] },
    results: {
      oneOf: [
        { kinds: ['array'], items: { kinds: ['string'] } },
        { kinds: ['null'] },
      ],
    },
  },
  closed: ['answerSearch', 'results'],
};

const clientStateUnitsExpectShape: Shape = {
  kinds: ['object'],
  required: ['expect'],
  members: {
    expect: { kinds: ['object'], values: { kinds: ['object'], values: {} } },
  },
  closed: ['expect'],
};

const clientStateUnitsSentPayloadsShape: Shape = {
  kinds: ['object'],
  required: ['sent', 'payloads'],
  members: {
    sent: { kinds: ['string'] },
    payloads: { kinds: ['array'], items: {} },
  },
  closed: ['sent', 'payloads'],
};

const clientStateUnitsSentCountShape: Shape = {
  kinds: ['object'],
  required: ['sent', 'count'],
  members: {
    sent: { kinds: ['string'] },
    count: { kinds: ['integer'] },
  },
  closed: ['sent', 'count'],
};

const clientStateUnitsNothingSentShape: Shape = {
  kinds: ['object'],
  required: ['nothingSent'],
  members: {
    nothingSent: { enum: [true] },
  },
  closed: ['nothingSent'],
};

const clientStateUnitsCorrelationIdObjectShape: Shape = {
  kinds: ['object'],
  required: ['sent', 'nth'],
  members: {
    sent: { kinds: ['string'] },
    nth: { kinds: ['integer'] },
  },
  closed: ['sent', 'nth'],
};

const clientStateUnitsCorrelationIdShape: Shape = {
  oneOf: [{ kinds: ['string'] }, clientStateUnitsCorrelationIdObjectShape],
};

const clientStateUnitsHeardItemShape: Shape = {
  kinds: ['object'],
  required: ['channel', 'payload'],
  members: {
    channel: { kinds: ['string'] },
    correlationId: clientStateUnitsCorrelationIdShape,
    payload: {},
  },
  closed: ['channel', 'correlationId', 'payload'],
};

const clientStateUnitsHeardShape: Shape = {
  kinds: ['object'],
  required: ['heard'],
  members: {
    heard: { kinds: ['array'], items: clientStateUnitsHeardItemShape },
  },
  closed: ['heard'],
};

const clientStateUnitsEndedShape: Shape = {
  kinds: ['object'],
  required: ['ended'],
  members: {
    ended: {
      kinds: ['object'],
      values: { kinds: ['array'], items: { kinds: ['string'] } },
    },
  },
  closed: ['ended'],
};

const clientStateUnitsBusDestroyedShape: Shape = {
  kinds: ['object'],
  required: ['busDestroyed'],
  members: {
    busDestroyed: { kinds: ['boolean'] },
  },
  closed: ['busDestroyed'],
};

const clientStateUnitsSearchedShape: Shape = {
  kinds: ['object'],
  required: ['searched'],
  members: {
    searched: { kinds: ['array'], items: { kinds: ['string'] } },
  },
  closed: ['searched'],
};

const clientStateUnitsReopenShape: Shape = {
  kinds: ['object'],
  required: ['reopen'],
  members: {
    reopen: { enum: [true] },
  },
  closed: ['reopen'],
};

const clientStateUnitsStepsItemShape: Shape = {
  oneOf: [
    { enum: ['settle'] },
    clientStateUnitsSayShape,
    clientStateUnitsDeliverShape,
    clientStateUnitsAnswerShape,
    clientStateUnitsInvokeShape,
    clientStateUnitsStepsItemPassShape,
    clientStateUnitsDisposeShape,
    clientStateUnitsAnswerSearchShape,
    clientStateUnitsExpectShape,
    clientStateUnitsSentPayloadsShape,
    clientStateUnitsSentCountShape,
    clientStateUnitsNothingSentShape,
    clientStateUnitsHeardShape,
    clientStateUnitsEndedShape,
    clientStateUnitsBusDestroyedShape,
    clientStateUnitsSearchedShape,
    clientStateUnitsReopenShape,
  ],
};

const clientStateUnitsCasesItemShape: Shape = {
  kinds: ['object'],
  required: ['unit', 'case', 'transport', 'made', 'steps'],
  members: {
    unit: { kinds: ['string'] },
    case: { kinds: ['string'] },
    transport: clientStateUnitsTransportShape,
    made: { kinds: ['object'], values: clientStateUnitsMadeValueShape },
    listen: { kinds: ['array'], items: { kinds: ['string'] } },
    steps: { kinds: ['array'], items: clientStateUnitsStepsItemShape },
  },
  closed: ['unit', 'case', 'transport', 'made', 'listen', 'steps'],
};

const clientStateUnitsTableShape: Shape = {
  kinds: ['object'],
  required: ['$comment', 'fixtures', 'cases'],
  members: {
    $comment: { kinds: ['string'] },
    fixtures: clientStateUnitsFixturesShape,
    cases: { kinds: ['array'], items: clientStateUnitsCasesItemShape },
  },
  closed: ['$comment', 'fixtures', 'cases'],
};

/** protocol/specs/src/client/state-units.json, read as its table's model. */
export function clientStateUnits(root: string): ClientStateUnitsTable {
  return printed<ClientStateUnitsTable>(
    root,
    'specs/src/client/state-units.json',
    clientStateUnitsTableShape,
  );
}

export type ClientSurfaceShapes = {
  promise: string;
  stream: string;
  delegation: string;
  upload: string;
  cache: string;
  signal: string;
  count: string;
  events: string;
  claims: string;
};

export type ClientSurfaceVia = {
  request: string;
  emit: string;
  local: string;
  content: string;
  gateway: string;
  observes: string;
};

export type ClientSurfaceFixtures = {
  context: Json;
  selector: Json;
};

export type ClientSurfaceShape =
  | 'promise'
  | 'stream'
  | 'delegation'
  | 'upload'
  | 'cache'
  | 'signal'
  | 'count'
  | 'events'
  | 'claims';

export type ClientSurfaceRequest = {
  request: string;
};

export type ClientSurfaceEmit = {
  emit: string;
};

export type ClientSurfaceLocal = {
  local: string;
};

export type ClientSurfaceContent = {
  content: string;
};

export type ClientSurfaceGateway = {
  gateway: string;
};

export type ClientSurfaceObserves = {
  observes: string;
};

export type ClientSurfaceItemVia =
  | ClientSurfaceRequest
  | ClientSurfaceEmit
  | ClientSurfaceLocal
  | ClientSurfaceContent
  | ClientSurfaceGateway
  | ClientSurfaceObserves;

export type ClientSurfaceValueSchema = {
  typeParameter: string;
};

export type ClientSurfaceByMember = {
  member: string;
};

export type ClientSurfaceByParameter = {
  parameter: string;
};

export type ClientSurfaceBy = ClientSurfaceByMember | ClientSurfaceByParameter;

export type ClientSurfaceIn = 'takes' | 'channels' | 'request' | 'result';

export type ClientSurfaceDecided = {
  by: ClientSurfaceBy;
  in: ClientSurfaceIn;
};

export type ClientSurfaceItemValueSchema = {
  decided: ClientSurfaceDecided;
};

export type ClientSurfaceTypeArgumentsValue =
  ClientSurfaceValueSchema | ClientSurfaceItemValueSchema;

export type ClientSurfaceReference = {
  $ref: string;
  typeArguments?: { [key: string]: ClientSurfaceTypeArgumentsValue };
};

export type ClientSurfaceType = 'integer' | 'string' | 'boolean';

export type ClientSurfaceScalar = {
  type: ClientSurfaceType;
  minimum?: number;
  maximum?: number;
  format?: 'date-time';
  description: string;
};

export type ClientSurfaceSchema =
  | ClientSurfaceReference
  | ClientSurfaceScalar
  | ClientSurfaceValueSchema
  | ClientSurfaceItemValueSchema;

export type ClientSurfaceValue = {
  parameter: string;
  schema?: ClientSurfaceSchema;
  required: boolean;
  absent?: boolean;
  refused?: ClientSurfaceReference;
};

export type ClientSurfaceHanded = {
  parameter: string;
  handed: string;
  schema: ClientSurfaceSchema;
};

export type ClientSurfaceCallback = {
  parameter: string;
  calls: ClientSurfaceSchema;
  required: boolean;
  returns: ClientSurfaceSchema | null;
};

export type ClientSurfaceParametersItem =
  ClientSurfaceValue | ClientSurfaceHanded | ClientSurfaceCallback;

export type ClientSurfaceThenItemRequest = {
  request: string;
  sends: Json;
};

export type ClientSurfaceThenItemContent = {
  content: string;
  sends: Json;
};

export type ClientSurfaceThenItem =
  ClientSurfaceThenItemRequest | ClientSurfaceThenItemContent;

export type ClientSurfaceCasesItem = {
  why?: string;
  args: Json;
  sends: Json;
  answers?: Json;
  then?: ClientSurfaceThenItem[];
  correlationId?: string;
};

export type ClientSurfaceMethodsItem = {
  method: string;
  shape: ClientSurfaceShape;
  via: ClientSurfaceItemVia;
  parameters: ClientSurfaceParametersItem[];
  returns: ClientSurfaceSchema | null;
  cases: ClientSurfaceCasesItem[];
};

export type ClientSurfaceNamespacesItem = {
  namespace: string;
  docs: string;
  methods: ClientSurfaceMethodsItem[];
};

export type ClientSurfaceNamedValue = {
  name: string;
  why: string;
};

export type ClientSurfaceGivesValue = {
  form: 'value';
  schema?: ClientSurfaceSchema;
  absent?: boolean;
};

export type ClientSurfaceWatched = {
  form: 'watched';
  schema?: ClientSurfaceSchema;
  absent?: boolean;
};

export type ClientSurfaceStream = {
  form: 'stream';
  schema?: ClientSurfaceSchema;
};

export type ClientSurfaceSettles = {
  form: 'settles';
};

export type ClientSurfaceCancels = {
  form: 'cancels';
};

export type ClientSurfaceReturnsHanded = {
  handed: string;
};

export type ClientSurfaceReturnsFunction = {
  function: string;
};

export type ClientSurfaceReturnsStream = {
  stream: ClientSurfaceSchema;
  refused?: ClientSurfaceReference;
};

export type ClientSurfaceItems = {
  list: ClientSurfaceSchema;
};

export type ClientSurfaceReturns =
  | ClientSurfaceReference
  | ClientSurfaceScalar
  | ClientSurfaceValueSchema
  | ClientSurfaceItemValueSchema
  | ClientSurfaceReturnsHanded
  | ClientSurfaceReturnsFunction
  | ClientSurfaceReturnsStream
  | ClientSurfaceItems;

export type ClientSurfaceSignature = {
  parameters: ClientSurfaceParametersItem[];
  returns: ClientSurfaceReturns | null;
  absent?: boolean;
};

export type ClientSurfaceFunction = {
  form: 'function';
  signature?: ClientSurfaceSignature;
};

export type ClientSurfaceGives =
  | ClientSurfaceGivesValue
  | ClientSurfaceWatched
  | ClientSurfaceStream
  | ClientSurfaceSettles
  | ClientSurfaceCancels
  | ClientSurfaceFunction;

export type ClientSurfaceMembersItem = {
  member: string;
  named?: { [key: string]: ClientSurfaceNamedValue };
  takes?: { [key: string]: string };
  gives: ClientSurfaceGives;
};

export type ClientSurfaceWorkerItem = {
  handed: string;
  docs: string;
  record?: string;
  members: ClientSurfaceMembersItem[];
};

export type ClientSurfaceTypeParametersItem = {
  name: string;
  docs: string;
};

export type ClientSurfaceItemMembersItem = {
  member: string;
  gives: ClientSurfaceGives;
};

export type ClientSurfaceStateUnitsItem = {
  unit: string;
  docs: string;
  made: { [key: string]: string };
  madeBy: { [key: string]: string };
  typeParameters?: ClientSurfaceTypeParametersItem[];
  members: ClientSurfaceItemMembersItem[];
};

export type ClientSurfaceWireMembersItem = {
  member: string;
  gives: ClientSurfaceGives;
};

export type ClientSurfaceWire = {
  docs: string;
  made: { [key: string]: string };
  members: ClientSurfaceWireMembersItem[];
};

export type ClientSurfaceStorageMembersItem = {
  member: string;
};

export type ClientSurfaceStorage = {
  docs: string;
  made: { [key: string]: string };
  members: ClientSurfaceStorageMembersItem[];
};

export type ClientSurfaceReader = {
  member: string;
  kind: 'reader';
};

export type ClientSurfaceModulesItemMembersItemFunction = {
  member: string;
  kind: 'function';
  named?: { [key: string]: string };
};

export type ClientSurfaceModulesItemMembersItemType = {
  member: string;
  kind: 'type';
  named?: { [key: string]: string };
  fieldsNamed?: { [key: string]: { [key: string]: string } };
  fields?: string[];
};

export type ClientSurfaceNames = {
  repliesOf: string[];
  channels: string[];
};

export type ClientSurfaceConstant = {
  member: string;
  kind: 'constant';
  named?: { [key: string]: string };
  names?: ClientSurfaceNames;
  value?: Json;
};

export type ClientSurfaceModulesItemMembersItem =
  | ClientSurfaceReader
  | ClientSurfaceModulesItemMembersItemFunction
  | ClientSurfaceModulesItemMembersItemType
  | ClientSurfaceConstant;

export type ClientSurfaceModulesItem = {
  module: string;
  docs: string;
  members: ClientSurfaceModulesItemMembersItem[];
};

export type ClientSurfaceClockItem = {
  source: string;
  docs: string;
  typeWords: string[];
  outside: { [key: string]: string };
  takes: { [key: string]: { [key: string]: string[] } };
};

export type ClientSurfaceTable = {
  $comment: string;
  shapes: ClientSurfaceShapes;
  via: ClientSurfaceVia;
  fixtures: ClientSurfaceFixtures;
  namespaces: ClientSurfaceNamespacesItem[];
  worker: ClientSurfaceWorkerItem[];
  stateUnits: ClientSurfaceStateUnitsItem[];
  wire: ClientSurfaceWire;
  storage: ClientSurfaceStorage;
  modules: ClientSurfaceModulesItem[];
  clock: ClientSurfaceClockItem[];
};

const clientSurfaceShapesShape: Shape = {
  kinds: ['object'],
  required: [
    'promise',
    'stream',
    'delegation',
    'upload',
    'cache',
    'signal',
    'count',
    'events',
    'claims',
  ],
  members: {
    promise: { kinds: ['string'] },
    stream: { kinds: ['string'] },
    delegation: { kinds: ['string'] },
    upload: { kinds: ['string'] },
    cache: { kinds: ['string'] },
    signal: { kinds: ['string'] },
    count: { kinds: ['string'] },
    events: { kinds: ['string'] },
    claims: { kinds: ['string'] },
  },
  closed: [
    'promise',
    'stream',
    'delegation',
    'upload',
    'cache',
    'signal',
    'count',
    'events',
    'claims',
  ],
};

const clientSurfaceViaShape: Shape = {
  kinds: ['object'],
  required: ['request', 'emit', 'local', 'content', 'gateway', 'observes'],
  members: {
    request: { kinds: ['string'] },
    emit: { kinds: ['string'] },
    local: { kinds: ['string'] },
    content: { kinds: ['string'] },
    gateway: { kinds: ['string'] },
    observes: { kinds: ['string'] },
  },
  closed: ['request', 'emit', 'local', 'content', 'gateway', 'observes'],
};

const clientSurfaceFixturesShape: Shape = {
  kinds: ['object'],
  required: ['context', 'selector'],
  members: {
    context: {},
    selector: {},
  },
  closed: ['context', 'selector'],
};

const clientSurfaceShapeShape: Shape = {
  kinds: ['string'],
  enum: [
    'promise',
    'stream',
    'delegation',
    'upload',
    'cache',
    'signal',
    'count',
    'events',
    'claims',
  ],
};

const clientSurfaceRequestShape: Shape = {
  kinds: ['object'],
  required: ['request'],
  members: {
    request: { kinds: ['string'] },
  },
  closed: ['request'],
};

const clientSurfaceEmitShape: Shape = {
  kinds: ['object'],
  required: ['emit'],
  members: {
    emit: { kinds: ['string'] },
  },
  closed: ['emit'],
};

const clientSurfaceLocalShape: Shape = {
  kinds: ['object'],
  required: ['local'],
  members: {
    local: { kinds: ['string'] },
  },
  closed: ['local'],
};

const clientSurfaceContentShape: Shape = {
  kinds: ['object'],
  required: ['content'],
  members: {
    content: { kinds: ['string'] },
  },
  closed: ['content'],
};

const clientSurfaceGatewayShape: Shape = {
  kinds: ['object'],
  required: ['gateway'],
  members: {
    gateway: { kinds: ['string'] },
  },
  closed: ['gateway'],
};

const clientSurfaceObservesShape: Shape = {
  kinds: ['object'],
  required: ['observes'],
  members: {
    observes: { kinds: ['string'] },
  },
  closed: ['observes'],
};

const clientSurfaceItemViaShape: Shape = {
  oneOf: [
    clientSurfaceRequestShape,
    clientSurfaceEmitShape,
    clientSurfaceLocalShape,
    clientSurfaceContentShape,
    clientSurfaceGatewayShape,
    clientSurfaceObservesShape,
  ],
};

const clientSurfaceValueSchemaShape: Shape = {
  kinds: ['object'],
  required: ['typeParameter'],
  members: {
    typeParameter: { kinds: ['string'] },
  },
  closed: ['typeParameter'],
};

const clientSurfaceByMemberShape: Shape = {
  kinds: ['object'],
  required: ['member'],
  members: {
    member: { kinds: ['string'] },
  },
  closed: ['member'],
};

const clientSurfaceByParameterShape: Shape = {
  kinds: ['object'],
  required: ['parameter'],
  members: {
    parameter: { kinds: ['string'] },
  },
  closed: ['parameter'],
};

const clientSurfaceByShape: Shape = {
  oneOf: [clientSurfaceByMemberShape, clientSurfaceByParameterShape],
};

const clientSurfaceInShape: Shape = {
  kinds: ['string'],
  enum: ['takes', 'channels', 'request', 'result'],
};

const clientSurfaceDecidedShape: Shape = {
  kinds: ['object'],
  required: ['by', 'in'],
  members: {
    by: clientSurfaceByShape,
    in: clientSurfaceInShape,
  },
  closed: ['by', 'in'],
};

const clientSurfaceItemValueSchemaShape: Shape = {
  kinds: ['object'],
  required: ['decided'],
  members: {
    decided: clientSurfaceDecidedShape,
  },
  closed: ['decided'],
};

const clientSurfaceTypeArgumentsValueShape: Shape = {
  oneOf: [clientSurfaceValueSchemaShape, clientSurfaceItemValueSchemaShape],
};

const clientSurfaceReferenceShape: Shape = {
  kinds: ['object'],
  required: ['$ref'],
  members: {
    $ref: { kinds: ['string'] },
    typeArguments: {
      kinds: ['object'],
      values: clientSurfaceTypeArgumentsValueShape,
    },
  },
  closed: ['$ref', 'typeArguments'],
};

const clientSurfaceTypeShape: Shape = {
  kinds: ['string'],
  enum: ['integer', 'string', 'boolean'],
};

const clientSurfaceScalarShape: Shape = {
  kinds: ['object'],
  required: ['type', 'description'],
  members: {
    type: clientSurfaceTypeShape,
    minimum: { kinds: ['integer'] },
    maximum: { kinds: ['integer'] },
    format: { enum: ['date-time'] },
    description: { kinds: ['string'] },
  },
  closed: ['type', 'minimum', 'maximum', 'format', 'description'],
};

const clientSurfaceSchemaShape: Shape = {
  oneOf: [
    clientSurfaceReferenceShape,
    clientSurfaceScalarShape,
    clientSurfaceValueSchemaShape,
    clientSurfaceItemValueSchemaShape,
  ],
};

const clientSurfaceValueShape: Shape = {
  kinds: ['object'],
  required: ['parameter', 'required'],
  members: {
    parameter: { kinds: ['string'] },
    schema: clientSurfaceSchemaShape,
    required: { kinds: ['boolean'] },
    absent: { kinds: ['boolean'] },
    refused: clientSurfaceReferenceShape,
  },
  closed: ['parameter', 'schema', 'required', 'absent', 'refused'],
};

const clientSurfaceHandedShape: Shape = {
  kinds: ['object'],
  required: ['parameter', 'handed', 'schema'],
  members: {
    parameter: { kinds: ['string'] },
    handed: { kinds: ['string'] },
    schema: clientSurfaceSchemaShape,
  },
  closed: ['parameter', 'handed', 'schema'],
};

const clientSurfaceCallbackShape: Shape = {
  kinds: ['object'],
  required: ['parameter', 'calls', 'required', 'returns'],
  members: {
    parameter: { kinds: ['string'] },
    calls: clientSurfaceSchemaShape,
    required: { kinds: ['boolean'] },
    returns: { oneOf: [clientSurfaceSchemaShape, { kinds: ['null'] }] },
  },
  closed: ['parameter', 'calls', 'required', 'returns'],
};

const clientSurfaceParametersItemShape: Shape = {
  oneOf: [
    clientSurfaceValueShape,
    clientSurfaceHandedShape,
    clientSurfaceCallbackShape,
  ],
};

const clientSurfaceThenItemRequestShape: Shape = {
  kinds: ['object'],
  required: ['request', 'sends'],
  members: {
    request: { kinds: ['string'] },
    sends: {},
  },
  closed: ['request', 'sends'],
};

const clientSurfaceThenItemContentShape: Shape = {
  kinds: ['object'],
  required: ['content', 'sends'],
  members: {
    content: { kinds: ['string'] },
    sends: {},
  },
  closed: ['content', 'sends'],
};

const clientSurfaceThenItemShape: Shape = {
  oneOf: [clientSurfaceThenItemRequestShape, clientSurfaceThenItemContentShape],
};

const clientSurfaceCasesItemShape: Shape = {
  kinds: ['object'],
  required: ['args', 'sends'],
  members: {
    why: { kinds: ['string'] },
    args: {},
    sends: {},
    answers: {},
    then: { kinds: ['array'], items: clientSurfaceThenItemShape },
    correlationId: { kinds: ['string'] },
  },
  closed: ['why', 'args', 'sends', 'answers', 'then', 'correlationId'],
};

const clientSurfaceMethodsItemShape: Shape = {
  kinds: ['object'],
  required: ['method', 'shape', 'via', 'parameters', 'returns', 'cases'],
  members: {
    method: { kinds: ['string'] },
    shape: clientSurfaceShapeShape,
    via: clientSurfaceItemViaShape,
    parameters: { kinds: ['array'], items: clientSurfaceParametersItemShape },
    returns: { oneOf: [clientSurfaceSchemaShape, { kinds: ['null'] }] },
    cases: { kinds: ['array'], items: clientSurfaceCasesItemShape },
  },
  closed: ['method', 'shape', 'via', 'parameters', 'returns', 'cases'],
};

const clientSurfaceNamespacesItemShape: Shape = {
  kinds: ['object'],
  required: ['namespace', 'docs', 'methods'],
  members: {
    namespace: { kinds: ['string'] },
    docs: { kinds: ['string'] },
    methods: { kinds: ['array'], items: clientSurfaceMethodsItemShape },
  },
  closed: ['namespace', 'docs', 'methods'],
};

const clientSurfaceNamedValueShape: Shape = {
  kinds: ['object'],
  required: ['name', 'why'],
  members: {
    name: { kinds: ['string'] },
    why: { kinds: ['string'] },
  },
  closed: ['name', 'why'],
};

const clientSurfaceGivesValueShape: Shape = {
  kinds: ['object'],
  required: ['form'],
  members: {
    form: { enum: ['value'] },
    schema: clientSurfaceSchemaShape,
    absent: { kinds: ['boolean'] },
  },
  closed: ['form', 'schema', 'absent'],
};

const clientSurfaceWatchedShape: Shape = {
  kinds: ['object'],
  required: ['form'],
  members: {
    form: { enum: ['watched'] },
    schema: clientSurfaceSchemaShape,
    absent: { kinds: ['boolean'] },
  },
  closed: ['form', 'schema', 'absent'],
};

const clientSurfaceStreamShape: Shape = {
  kinds: ['object'],
  required: ['form'],
  members: {
    form: { enum: ['stream'] },
    schema: clientSurfaceSchemaShape,
  },
  closed: ['form', 'schema'],
};

const clientSurfaceSettlesShape: Shape = {
  kinds: ['object'],
  required: ['form'],
  members: {
    form: { enum: ['settles'] },
  },
  closed: ['form'],
};

const clientSurfaceCancelsShape: Shape = {
  kinds: ['object'],
  required: ['form'],
  members: {
    form: { enum: ['cancels'] },
  },
  closed: ['form'],
};

const clientSurfaceReturnsHandedShape: Shape = {
  kinds: ['object'],
  required: ['handed'],
  members: {
    handed: { kinds: ['string'] },
  },
  closed: ['handed'],
};

const clientSurfaceReturnsFunctionShape: Shape = {
  kinds: ['object'],
  required: ['function'],
  members: {
    function: { kinds: ['string'] },
  },
  closed: ['function'],
};

const clientSurfaceReturnsStreamShape: Shape = {
  kinds: ['object'],
  required: ['stream'],
  members: {
    stream: clientSurfaceSchemaShape,
    refused: clientSurfaceReferenceShape,
  },
  closed: ['stream', 'refused'],
};

const clientSurfaceItemsShape: Shape = {
  kinds: ['object'],
  required: ['list'],
  members: {
    list: clientSurfaceSchemaShape,
  },
  closed: ['list'],
};

const clientSurfaceReturnsShape: Shape = {
  oneOf: [
    clientSurfaceReferenceShape,
    clientSurfaceScalarShape,
    clientSurfaceValueSchemaShape,
    clientSurfaceItemValueSchemaShape,
    clientSurfaceReturnsHandedShape,
    clientSurfaceReturnsFunctionShape,
    clientSurfaceReturnsStreamShape,
    clientSurfaceItemsShape,
  ],
};

const clientSurfaceSignatureShape: Shape = {
  kinds: ['object'],
  required: ['parameters', 'returns'],
  members: {
    parameters: { kinds: ['array'], items: clientSurfaceParametersItemShape },
    returns: { oneOf: [clientSurfaceReturnsShape, { kinds: ['null'] }] },
    absent: { kinds: ['boolean'] },
  },
  closed: ['parameters', 'returns', 'absent'],
};

const clientSurfaceFunctionShape: Shape = {
  kinds: ['object'],
  required: ['form'],
  members: {
    form: { enum: ['function'] },
    signature: clientSurfaceSignatureShape,
  },
  closed: ['form', 'signature'],
};

const clientSurfaceGivesShape: Shape = {
  oneOf: [
    clientSurfaceGivesValueShape,
    clientSurfaceWatchedShape,
    clientSurfaceStreamShape,
    clientSurfaceSettlesShape,
    clientSurfaceCancelsShape,
    clientSurfaceFunctionShape,
  ],
};

const clientSurfaceMembersItemShape: Shape = {
  kinds: ['object'],
  required: ['member', 'gives'],
  members: {
    member: { kinds: ['string'] },
    named: { kinds: ['object'], values: clientSurfaceNamedValueShape },
    takes: { kinds: ['object'], values: { kinds: ['string'] } },
    gives: clientSurfaceGivesShape,
  },
  closed: ['member', 'named', 'takes', 'gives'],
};

const clientSurfaceWorkerItemShape: Shape = {
  kinds: ['object'],
  required: ['handed', 'docs', 'members'],
  members: {
    handed: { kinds: ['string'] },
    docs: { kinds: ['string'] },
    record: { kinds: ['string'] },
    members: { kinds: ['array'], items: clientSurfaceMembersItemShape },
  },
  closed: ['handed', 'docs', 'record', 'members'],
};

const clientSurfaceTypeParametersItemShape: Shape = {
  kinds: ['object'],
  required: ['name', 'docs'],
  members: {
    name: { kinds: ['string'] },
    docs: { kinds: ['string'] },
  },
  closed: ['name', 'docs'],
};

const clientSurfaceItemMembersItemShape: Shape = {
  kinds: ['object'],
  required: ['member', 'gives'],
  members: {
    member: { kinds: ['string'] },
    gives: clientSurfaceGivesShape,
  },
  closed: ['member', 'gives'],
};

const clientSurfaceStateUnitsItemShape: Shape = {
  kinds: ['object'],
  required: ['unit', 'docs', 'made', 'madeBy', 'members'],
  members: {
    unit: { kinds: ['string'] },
    docs: { kinds: ['string'] },
    made: { kinds: ['object'], values: { kinds: ['string'] } },
    madeBy: { kinds: ['object'], values: { kinds: ['string'] } },
    typeParameters: {
      kinds: ['array'],
      items: clientSurfaceTypeParametersItemShape,
    },
    members: { kinds: ['array'], items: clientSurfaceItemMembersItemShape },
  },
  closed: ['unit', 'docs', 'made', 'madeBy', 'typeParameters', 'members'],
};

const clientSurfaceWireMembersItemShape: Shape = {
  kinds: ['object'],
  required: ['member', 'gives'],
  members: {
    member: { kinds: ['string'] },
    gives: clientSurfaceGivesShape,
  },
  closed: ['member', 'gives'],
};

const clientSurfaceWireShape: Shape = {
  kinds: ['object'],
  required: ['docs', 'made', 'members'],
  members: {
    docs: { kinds: ['string'] },
    made: { kinds: ['object'], values: { kinds: ['string'] } },
    members: { kinds: ['array'], items: clientSurfaceWireMembersItemShape },
  },
  closed: ['docs', 'made', 'members'],
};

const clientSurfaceStorageMembersItemShape: Shape = {
  kinds: ['object'],
  required: ['member'],
  members: {
    member: { kinds: ['string'] },
  },
  closed: ['member'],
};

const clientSurfaceStorageShape: Shape = {
  kinds: ['object'],
  required: ['docs', 'made', 'members'],
  members: {
    docs: { kinds: ['string'] },
    made: { kinds: ['object'], values: { kinds: ['string'] } },
    members: { kinds: ['array'], items: clientSurfaceStorageMembersItemShape },
  },
  closed: ['docs', 'made', 'members'],
};

const clientSurfaceReaderShape: Shape = {
  kinds: ['object'],
  required: ['member', 'kind'],
  members: {
    member: { kinds: ['string'] },
    kind: { enum: ['reader'] },
  },
  closed: ['member', 'kind'],
};

const clientSurfaceModulesItemMembersItemFunctionShape: Shape = {
  kinds: ['object'],
  required: ['member', 'kind'],
  members: {
    member: { kinds: ['string'] },
    kind: { enum: ['function'] },
    named: { kinds: ['object'], values: { kinds: ['string'] } },
  },
  closed: ['member', 'kind', 'named'],
};

const clientSurfaceModulesItemMembersItemTypeShape: Shape = {
  kinds: ['object'],
  required: ['member', 'kind'],
  members: {
    member: { kinds: ['string'] },
    kind: { enum: ['type'] },
    named: { kinds: ['object'], values: { kinds: ['string'] } },
    fieldsNamed: {
      kinds: ['object'],
      values: { kinds: ['object'], values: { kinds: ['string'] } },
    },
    fields: { kinds: ['array'], items: { kinds: ['string'] } },
  },
  closed: ['member', 'kind', 'named', 'fieldsNamed', 'fields'],
};

const clientSurfaceNamesShape: Shape = {
  kinds: ['object'],
  required: ['repliesOf', 'channels'],
  members: {
    repliesOf: { kinds: ['array'], items: { kinds: ['string'] } },
    channels: { kinds: ['array'], items: { kinds: ['string'] } },
  },
  closed: ['repliesOf', 'channels'],
};

const clientSurfaceConstantShape: Shape = {
  kinds: ['object'],
  required: ['member', 'kind'],
  members: {
    member: { kinds: ['string'] },
    kind: { enum: ['constant'] },
    named: { kinds: ['object'], values: { kinds: ['string'] } },
    names: clientSurfaceNamesShape,
    value: {},
  },
  closed: ['member', 'kind', 'named', 'names', 'value'],
};

const clientSurfaceModulesItemMembersItemShape: Shape = {
  oneOf: [
    clientSurfaceReaderShape,
    clientSurfaceModulesItemMembersItemFunctionShape,
    clientSurfaceModulesItemMembersItemTypeShape,
    clientSurfaceConstantShape,
  ],
};

const clientSurfaceModulesItemShape: Shape = {
  kinds: ['object'],
  required: ['module', 'docs', 'members'],
  members: {
    module: { kinds: ['string'] },
    docs: { kinds: ['string'] },
    members: {
      kinds: ['array'],
      items: clientSurfaceModulesItemMembersItemShape,
    },
  },
  closed: ['module', 'docs', 'members'],
};

const clientSurfaceClockItemShape: Shape = {
  kinds: ['object'],
  required: ['source', 'docs', 'typeWords', 'outside', 'takes'],
  members: {
    source: { kinds: ['string'] },
    docs: { kinds: ['string'] },
    typeWords: { kinds: ['array'], items: { kinds: ['string'] } },
    outside: { kinds: ['object'], values: { kinds: ['string'] } },
    takes: {
      kinds: ['object'],
      values: {
        kinds: ['object'],
        values: { kinds: ['array'], items: { kinds: ['string'] } },
      },
    },
  },
  closed: ['source', 'docs', 'typeWords', 'outside', 'takes'],
};

const clientSurfaceTableShape: Shape = {
  kinds: ['object'],
  required: [
    '$comment',
    'shapes',
    'via',
    'fixtures',
    'namespaces',
    'worker',
    'stateUnits',
    'wire',
    'storage',
    'modules',
    'clock',
  ],
  members: {
    $comment: { kinds: ['string'] },
    shapes: clientSurfaceShapesShape,
    via: clientSurfaceViaShape,
    fixtures: clientSurfaceFixturesShape,
    namespaces: { kinds: ['array'], items: clientSurfaceNamespacesItemShape },
    worker: { kinds: ['array'], items: clientSurfaceWorkerItemShape },
    stateUnits: { kinds: ['array'], items: clientSurfaceStateUnitsItemShape },
    wire: clientSurfaceWireShape,
    storage: clientSurfaceStorageShape,
    modules: { kinds: ['array'], items: clientSurfaceModulesItemShape },
    clock: { kinds: ['array'], items: clientSurfaceClockItemShape },
  },
  closed: [
    '$comment',
    'shapes',
    'via',
    'fixtures',
    'namespaces',
    'worker',
    'stateUnits',
    'wire',
    'storage',
    'modules',
    'clock',
  ],
};

/** protocol/specs/src/client/surface.json, read as its table's model. */
export function clientSurface(root: string): ClientSurfaceTable {
  return printed<ClientSurfaceTable>(
    root,
    'specs/src/client/surface.json',
    clientSurfaceTableShape,
  );
}

/** protocol/specs/src/client/testing.json, read as its table's model. */
export function clientTesting(
  root: string,
): components['schemas']['ClientTesting'] {
  return printed<components['schemas']['ClientTesting']>(
    root,
    'specs/src/client/testing.json',
    { ref: 'ClientTesting' },
  );
}

export type ClientTimingRetryBudget = {
  attempts: number;
  initialDelayMs: number;
  maxDelayMs: number;
};

export type ClientTimingItemValue = number | ClientTimingRetryBudget;

export type ClientTimingRecord = 'client' | 'transport';

export type ClientTimingTimingItem = {
  name: string;
  value: ClientTimingItemValue;
  record?: ClientTimingRecord;
  member?: string;
  docs: string;
};

export type ClientTimingTable = {
  $comment: string;
  timing: ClientTimingTimingItem[];
};

const clientTimingRetryBudgetShape: Shape = {
  kinds: ['object'],
  required: ['attempts', 'initialDelayMs', 'maxDelayMs'],
  members: {
    attempts: { kinds: ['integer'] },
    initialDelayMs: { kinds: ['integer'] },
    maxDelayMs: { kinds: ['integer'] },
  },
  closed: ['attempts', 'initialDelayMs', 'maxDelayMs'],
};

const clientTimingItemValueShape: Shape = {
  oneOf: [{ kinds: ['integer'] }, clientTimingRetryBudgetShape],
};

const clientTimingRecordShape: Shape = {
  kinds: ['string'],
  enum: ['client', 'transport'],
};

const clientTimingTimingItemShape: Shape = {
  kinds: ['object'],
  required: ['name', 'value', 'docs'],
  members: {
    name: { kinds: ['string'] },
    value: clientTimingItemValueShape,
    record: clientTimingRecordShape,
    member: { kinds: ['string'] },
    docs: { kinds: ['string'] },
  },
  closed: ['name', 'value', 'record', 'member', 'docs'],
};

const clientTimingTableShape: Shape = {
  kinds: ['object'],
  required: ['$comment', 'timing'],
  members: {
    $comment: { kinds: ['string'] },
    timing: { kinds: ['array'], items: clientTimingTimingItemShape },
  },
  closed: ['$comment', 'timing'],
};

/** protocol/specs/src/client/timing.json, read as its table's model. */
export function clientTiming(root: string): ClientTimingTable {
  return printed<ClientTimingTable>(
    root,
    'specs/src/client/timing.json',
    clientTimingTableShape,
  );
}

/** protocol/specs/src/control/cli.json, read as its table's model. */
export function controlCli(root: string): components['schemas']['ControlCli'] {
  return printed<components['schemas']['ControlCli']>(
    root,
    'specs/src/control/cli.json',
    { ref: 'ControlCli' },
  );
}

export type ControlLeanSequenceCasesLine = {
  what: 'line';
  line: string;
};

export type ControlLeanSequenceCasesClose = {
  what: 'close';
};

export type ControlLeanSequenceCasesTell = {
  what: 'tell';
  operation: number;
};

export type ControlLeanSequenceCasesGiveUpTurn = {
  what: 'give-up-turn';
  operation: number;
};

export type ControlLeanSequenceCasesFinish = {
  what: 'finish';
  operation: number;
};

export type ControlLeanSequenceCasesControlSequenceCasesDoes =
  | ControlLeanSequenceCasesLine
  | ControlLeanSequenceCasesClose
  | ControlLeanSequenceCasesTell
  | ControlLeanSequenceCasesGiveUpTurn
  | ControlLeanSequenceCasesFinish;

export type ControlLeanSequenceCasesBegins = {
  what: 'begins';
  operation: number;
};

export type ControlLeanSequenceCasesTold = {
  what: 'told';
  id: Json;
};

export type ControlLeanSequenceCasesControlRequestCasesAnswer = {
  id: Json;
  result: true;
};

export type ControlLeanSequenceCasesResult = {
  what: 'result';
  answer: ControlLeanSequenceCasesControlRequestCasesAnswer;
};

export type ControlLeanSequenceCasesControlRequestCasesData = {
  code: string;
  retryable: boolean;
  fields?: string[];
  supported?: string[];
  mayStillRun?: boolean;
};

export type ControlLeanSequenceCasesControlRequestCasesError = {
  code: number;
  data?: ControlLeanSequenceCasesControlRequestCasesData;
};

export type ControlLeanSequenceCasesControlRequestCasesItemAnswer = {
  id: Json | null;
  error: ControlLeanSequenceCasesControlRequestCasesError;
};

export type ControlLeanSequenceCasesError = {
  what: 'error';
  answer: ControlLeanSequenceCasesControlRequestCasesItemAnswer;
};

export type ControlLeanSequenceCasesExits = {
  what: 'exits';
};

export type ControlLeanSequenceCasesControlSequenceCasesSeenItem =
  | ControlLeanSequenceCasesBegins
  | ControlLeanSequenceCasesTold
  | ControlLeanSequenceCasesResult
  | ControlLeanSequenceCasesError
  | ControlLeanSequenceCasesExits;

export type ControlLeanSequenceCasesControlSequenceCasesStepsItem = {
  does: ControlLeanSequenceCasesControlSequenceCasesDoes;
  seen: ControlLeanSequenceCasesControlSequenceCasesSeenItem[];
};

export type ControlLeanSequenceCasesCasesItem = {
  why: string;
  axioms: string[];
  steps: ControlLeanSequenceCasesControlSequenceCasesStepsItem[];
};

export type ControlLeanSequenceCasesTable = {
  $comment: string;
  cases: ControlLeanSequenceCasesCasesItem[];
};

const controlLeanSequenceCasesLineShape: Shape = {
  kinds: ['object'],
  required: ['what', 'line'],
  members: {
    what: { enum: ['line'] },
    line: { kinds: ['string'] },
  },
  closed: ['what', 'line'],
};

const controlLeanSequenceCasesCloseShape: Shape = {
  kinds: ['object'],
  required: ['what'],
  members: {
    what: { enum: ['close'] },
  },
  closed: ['what'],
};

const controlLeanSequenceCasesTellShape: Shape = {
  kinds: ['object'],
  required: ['what', 'operation'],
  members: {
    what: { enum: ['tell'] },
    operation: { kinds: ['integer'] },
  },
  closed: ['what', 'operation'],
};

const controlLeanSequenceCasesGiveUpTurnShape: Shape = {
  kinds: ['object'],
  required: ['what', 'operation'],
  members: {
    what: { enum: ['give-up-turn'] },
    operation: { kinds: ['integer'] },
  },
  closed: ['what', 'operation'],
};

const controlLeanSequenceCasesFinishShape: Shape = {
  kinds: ['object'],
  required: ['what', 'operation'],
  members: {
    what: { enum: ['finish'] },
    operation: { kinds: ['integer'] },
  },
  closed: ['what', 'operation'],
};

const controlLeanSequenceCasesControlSequenceCasesDoesShape: Shape = {
  oneOf: [
    controlLeanSequenceCasesLineShape,
    controlLeanSequenceCasesCloseShape,
    controlLeanSequenceCasesTellShape,
    controlLeanSequenceCasesGiveUpTurnShape,
    controlLeanSequenceCasesFinishShape,
  ],
};

const controlLeanSequenceCasesBeginsShape: Shape = {
  kinds: ['object'],
  required: ['what', 'operation'],
  members: {
    what: { enum: ['begins'] },
    operation: { kinds: ['integer'] },
  },
  closed: ['what', 'operation'],
};

const controlLeanSequenceCasesToldShape: Shape = {
  kinds: ['object'],
  required: ['what', 'id'],
  members: {
    what: { enum: ['told'] },
    id: {},
  },
  closed: ['what', 'id'],
};

const controlLeanSequenceCasesControlRequestCasesAnswerShape: Shape = {
  kinds: ['object'],
  required: ['id', 'result'],
  members: {
    id: {},
    result: { enum: [true] },
  },
  closed: ['id', 'result'],
};

const controlLeanSequenceCasesResultShape: Shape = {
  kinds: ['object'],
  required: ['what', 'answer'],
  members: {
    what: { enum: ['result'] },
    answer: controlLeanSequenceCasesControlRequestCasesAnswerShape,
  },
  closed: ['what', 'answer'],
};

const controlLeanSequenceCasesControlRequestCasesDataShape: Shape = {
  kinds: ['object'],
  required: ['code', 'retryable'],
  members: {
    code: { kinds: ['string'] },
    retryable: { kinds: ['boolean'] },
    fields: { kinds: ['array'], items: { kinds: ['string'] } },
    supported: { kinds: ['array'], items: { kinds: ['string'] } },
    mayStillRun: { kinds: ['boolean'] },
  },
  closed: ['code', 'retryable', 'fields', 'supported', 'mayStillRun'],
};

const controlLeanSequenceCasesControlRequestCasesErrorShape: Shape = {
  kinds: ['object'],
  required: ['code'],
  members: {
    code: { kinds: ['integer'] },
    data: controlLeanSequenceCasesControlRequestCasesDataShape,
  },
  closed: ['code', 'data'],
};

const controlLeanSequenceCasesControlRequestCasesItemAnswerShape: Shape = {
  kinds: ['object'],
  required: ['id', 'error'],
  members: {
    id: { oneOf: [{}, { kinds: ['null'] }] },
    error: controlLeanSequenceCasesControlRequestCasesErrorShape,
  },
  closed: ['id', 'error'],
};

const controlLeanSequenceCasesErrorShape: Shape = {
  kinds: ['object'],
  required: ['what', 'answer'],
  members: {
    what: { enum: ['error'] },
    answer: controlLeanSequenceCasesControlRequestCasesItemAnswerShape,
  },
  closed: ['what', 'answer'],
};

const controlLeanSequenceCasesExitsShape: Shape = {
  kinds: ['object'],
  required: ['what'],
  members: {
    what: { enum: ['exits'] },
  },
  closed: ['what'],
};

const controlLeanSequenceCasesControlSequenceCasesSeenItemShape: Shape = {
  oneOf: [
    controlLeanSequenceCasesBeginsShape,
    controlLeanSequenceCasesToldShape,
    controlLeanSequenceCasesResultShape,
    controlLeanSequenceCasesErrorShape,
    controlLeanSequenceCasesExitsShape,
  ],
};

const controlLeanSequenceCasesControlSequenceCasesStepsItemShape: Shape = {
  kinds: ['object'],
  required: ['does', 'seen'],
  members: {
    does: controlLeanSequenceCasesControlSequenceCasesDoesShape,
    seen: {
      kinds: ['array'],
      items: controlLeanSequenceCasesControlSequenceCasesSeenItemShape,
    },
  },
  closed: ['does', 'seen'],
};

const controlLeanSequenceCasesCasesItemShape: Shape = {
  kinds: ['object'],
  required: ['why', 'axioms', 'steps'],
  members: {
    why: { kinds: ['string'] },
    axioms: { kinds: ['array'], items: { kinds: ['string'] } },
    steps: {
      kinds: ['array'],
      items: controlLeanSequenceCasesControlSequenceCasesStepsItemShape,
    },
  },
  closed: ['why', 'axioms', 'steps'],
};

const controlLeanSequenceCasesTableShape: Shape = {
  kinds: ['object'],
  required: ['$comment', 'cases'],
  members: {
    $comment: { kinds: ['string'] },
    cases: { kinds: ['array'], items: controlLeanSequenceCasesCasesItemShape },
  },
  closed: ['$comment', 'cases'],
};

/** protocol/specs/src/control/lean-sequence-cases.json, read as its table's model. */
export function controlLeanSequenceCases(
  root: string,
): ControlLeanSequenceCasesTable {
  return printed<ControlLeanSequenceCasesTable>(
    root,
    'specs/src/control/lean-sequence-cases.json',
    controlLeanSequenceCasesTableShape,
  );
}

export type ControlMethodsMethodsItem = {
  name: string;
  params: string;
  result: string;
  exclusive: boolean;
  givesUpTurn: boolean;
  sends: string[];
  docs: string;
};

export type ControlMethodsControlSender = 'client' | 'launcher';

export type ControlMethodsNotificationsItem = {
  name: string;
  from: ControlMethodsControlSender;
  params: string;
  docs: string;
};

export type ControlMethodsTable = {
  $comment: string;
  apiVersion: string;
  errorData: string;
  methods: ControlMethodsMethodsItem[];
  notifications: ControlMethodsNotificationsItem[];
};

const controlMethodsMethodsItemShape: Shape = {
  kinds: ['object'],
  required: [
    'name',
    'params',
    'result',
    'exclusive',
    'givesUpTurn',
    'sends',
    'docs',
  ],
  members: {
    name: { kinds: ['string'] },
    params: { kinds: ['string'] },
    result: { kinds: ['string'] },
    exclusive: { kinds: ['boolean'] },
    givesUpTurn: { kinds: ['boolean'] },
    sends: { kinds: ['array'], items: { kinds: ['string'] } },
    docs: { kinds: ['string'] },
  },
  closed: [
    'name',
    'params',
    'result',
    'exclusive',
    'givesUpTurn',
    'sends',
    'docs',
  ],
};

const controlMethodsControlSenderShape: Shape = {
  kinds: ['string'],
  enum: ['client', 'launcher'],
};

const controlMethodsNotificationsItemShape: Shape = {
  kinds: ['object'],
  required: ['name', 'from', 'params', 'docs'],
  members: {
    name: { kinds: ['string'] },
    from: controlMethodsControlSenderShape,
    params: { kinds: ['string'] },
    docs: { kinds: ['string'] },
  },
  closed: ['name', 'from', 'params', 'docs'],
};

const controlMethodsTableShape: Shape = {
  kinds: ['object'],
  required: ['$comment', 'apiVersion', 'errorData', 'methods', 'notifications'],
  members: {
    $comment: { kinds: ['string'] },
    apiVersion: { kinds: ['string'] },
    errorData: { kinds: ['string'] },
    methods: { kinds: ['array'], items: controlMethodsMethodsItemShape },
    notifications: {
      kinds: ['array'],
      items: controlMethodsNotificationsItemShape,
    },
  },
  closed: ['$comment', 'apiVersion', 'errorData', 'methods', 'notifications'],
};

/** protocol/specs/src/control/methods.json, read as its table's model. */
export function controlMethods(root: string): ControlMethodsTable {
  return printed<ControlMethodsTable>(
    root,
    'specs/src/control/methods.json',
    controlMethodsTableShape,
  );
}

export type ControlRequestCasesResult = {
  id: Json;
  result: true;
};

export type ControlRequestCasesData = {
  code: string;
  retryable: boolean;
  fields?: string[];
  supported?: string[];
  mayStillRun?: boolean;
};

export type ControlRequestCasesErrorError = {
  code: number;
  data?: ControlRequestCasesData;
};

export type ControlRequestCasesError = {
  id: Json | null;
  error: ControlRequestCasesErrorError;
};

export type ControlRequestCasesAnswer =
  ControlRequestCasesResult | ControlRequestCasesError;

export type ControlRequestCasesCasesItem = {
  name: string;
  line: string;
  answer: ControlRequestCasesAnswer | null;
};

export type ControlRequestCasesTable = {
  $comment: string;
  cases: ControlRequestCasesCasesItem[];
};

const controlRequestCasesResultShape: Shape = {
  kinds: ['object'],
  required: ['id', 'result'],
  members: {
    id: {},
    result: { enum: [true] },
  },
  closed: ['id', 'result'],
};

const controlRequestCasesDataShape: Shape = {
  kinds: ['object'],
  required: ['code', 'retryable'],
  members: {
    code: { kinds: ['string'] },
    retryable: { kinds: ['boolean'] },
    fields: { kinds: ['array'], items: { kinds: ['string'] } },
    supported: { kinds: ['array'], items: { kinds: ['string'] } },
    mayStillRun: { kinds: ['boolean'] },
  },
  closed: ['code', 'retryable', 'fields', 'supported', 'mayStillRun'],
};

const controlRequestCasesErrorErrorShape: Shape = {
  kinds: ['object'],
  required: ['code'],
  members: {
    code: { kinds: ['integer'] },
    data: controlRequestCasesDataShape,
  },
  closed: ['code', 'data'],
};

const controlRequestCasesErrorShape: Shape = {
  kinds: ['object'],
  required: ['id', 'error'],
  members: {
    id: { oneOf: [{}, { kinds: ['null'] }] },
    error: controlRequestCasesErrorErrorShape,
  },
  closed: ['id', 'error'],
};

const controlRequestCasesAnswerShape: Shape = {
  oneOf: [controlRequestCasesResultShape, controlRequestCasesErrorShape],
};

const controlRequestCasesCasesItemShape: Shape = {
  kinds: ['object'],
  required: ['name', 'line', 'answer'],
  members: {
    name: { kinds: ['string'] },
    line: { kinds: ['string'] },
    answer: { oneOf: [controlRequestCasesAnswerShape, { kinds: ['null'] }] },
  },
  closed: ['name', 'line', 'answer'],
};

const controlRequestCasesTableShape: Shape = {
  kinds: ['object'],
  required: ['$comment', 'cases'],
  members: {
    $comment: { kinds: ['string'] },
    cases: { kinds: ['array'], items: controlRequestCasesCasesItemShape },
  },
  closed: ['$comment', 'cases'],
};

/** protocol/specs/src/control/request-cases.json, read as its table's model. */
export function controlRequestCases(root: string): ControlRequestCasesTable {
  return printed<ControlRequestCasesTable>(
    root,
    'specs/src/control/request-cases.json',
    controlRequestCasesTableShape,
  );
}

/** protocol/specs/src/control/rpc-codes.json, read as its table's model. */
export function controlRpcCodes(
  root: string,
): components['schemas']['ControlRpcCodes'] {
  return printed<components['schemas']['ControlRpcCodes']>(
    root,
    'specs/src/control/rpc-codes.json',
    { ref: 'ControlRpcCodes' },
  );
}

export type ControlSequenceCasesLine = {
  what: 'line';
  line: string;
};

export type ControlSequenceCasesClose = {
  what: 'close';
};

export type ControlSequenceCasesTell = {
  what: 'tell';
  operation: number;
};

export type ControlSequenceCasesGiveUpTurn = {
  what: 'give-up-turn';
  operation: number;
};

export type ControlSequenceCasesFinish = {
  what: 'finish';
  operation: number;
};

export type ControlSequenceCasesDoes =
  | ControlSequenceCasesLine
  | ControlSequenceCasesClose
  | ControlSequenceCasesTell
  | ControlSequenceCasesGiveUpTurn
  | ControlSequenceCasesFinish;

export type ControlSequenceCasesBegins = {
  what: 'begins';
  operation: number;
};

export type ControlSequenceCasesTold = {
  what: 'told';
  id: Json;
};

export type ControlSequenceCasesControlRequestCasesAnswer = {
  id: Json;
  result: true;
};

export type ControlSequenceCasesResult = {
  what: 'result';
  answer: ControlSequenceCasesControlRequestCasesAnswer;
};

export type ControlSequenceCasesControlRequestCasesData = {
  code: string;
  retryable: boolean;
  fields?: string[];
  supported?: string[];
  mayStillRun?: boolean;
};

export type ControlSequenceCasesControlRequestCasesError = {
  code: number;
  data?: ControlSequenceCasesControlRequestCasesData;
};

export type ControlSequenceCasesControlRequestCasesItemAnswer = {
  id: Json | null;
  error: ControlSequenceCasesControlRequestCasesError;
};

export type ControlSequenceCasesError = {
  what: 'error';
  answer: ControlSequenceCasesControlRequestCasesItemAnswer;
};

export type ControlSequenceCasesExits = {
  what: 'exits';
};

export type ControlSequenceCasesSeenItem =
  | ControlSequenceCasesBegins
  | ControlSequenceCasesTold
  | ControlSequenceCasesResult
  | ControlSequenceCasesError
  | ControlSequenceCasesExits;

export type ControlSequenceCasesStepsItem = {
  does: ControlSequenceCasesDoes;
  seen: ControlSequenceCasesSeenItem[];
};

export type ControlSequenceCasesCasesItem = {
  why: string;
  steps: ControlSequenceCasesStepsItem[];
};

export type ControlSequenceCasesTable = {
  $comment: string;
  cases: ControlSequenceCasesCasesItem[];
};

const controlSequenceCasesLineShape: Shape = {
  kinds: ['object'],
  required: ['what', 'line'],
  members: {
    what: { enum: ['line'] },
    line: { kinds: ['string'] },
  },
  closed: ['what', 'line'],
};

const controlSequenceCasesCloseShape: Shape = {
  kinds: ['object'],
  required: ['what'],
  members: {
    what: { enum: ['close'] },
  },
  closed: ['what'],
};

const controlSequenceCasesTellShape: Shape = {
  kinds: ['object'],
  required: ['what', 'operation'],
  members: {
    what: { enum: ['tell'] },
    operation: { kinds: ['integer'] },
  },
  closed: ['what', 'operation'],
};

const controlSequenceCasesGiveUpTurnShape: Shape = {
  kinds: ['object'],
  required: ['what', 'operation'],
  members: {
    what: { enum: ['give-up-turn'] },
    operation: { kinds: ['integer'] },
  },
  closed: ['what', 'operation'],
};

const controlSequenceCasesFinishShape: Shape = {
  kinds: ['object'],
  required: ['what', 'operation'],
  members: {
    what: { enum: ['finish'] },
    operation: { kinds: ['integer'] },
  },
  closed: ['what', 'operation'],
};

const controlSequenceCasesDoesShape: Shape = {
  oneOf: [
    controlSequenceCasesLineShape,
    controlSequenceCasesCloseShape,
    controlSequenceCasesTellShape,
    controlSequenceCasesGiveUpTurnShape,
    controlSequenceCasesFinishShape,
  ],
};

const controlSequenceCasesBeginsShape: Shape = {
  kinds: ['object'],
  required: ['what', 'operation'],
  members: {
    what: { enum: ['begins'] },
    operation: { kinds: ['integer'] },
  },
  closed: ['what', 'operation'],
};

const controlSequenceCasesToldShape: Shape = {
  kinds: ['object'],
  required: ['what', 'id'],
  members: {
    what: { enum: ['told'] },
    id: {},
  },
  closed: ['what', 'id'],
};

const controlSequenceCasesControlRequestCasesAnswerShape: Shape = {
  kinds: ['object'],
  required: ['id', 'result'],
  members: {
    id: {},
    result: { enum: [true] },
  },
  closed: ['id', 'result'],
};

const controlSequenceCasesResultShape: Shape = {
  kinds: ['object'],
  required: ['what', 'answer'],
  members: {
    what: { enum: ['result'] },
    answer: controlSequenceCasesControlRequestCasesAnswerShape,
  },
  closed: ['what', 'answer'],
};

const controlSequenceCasesControlRequestCasesDataShape: Shape = {
  kinds: ['object'],
  required: ['code', 'retryable'],
  members: {
    code: { kinds: ['string'] },
    retryable: { kinds: ['boolean'] },
    fields: { kinds: ['array'], items: { kinds: ['string'] } },
    supported: { kinds: ['array'], items: { kinds: ['string'] } },
    mayStillRun: { kinds: ['boolean'] },
  },
  closed: ['code', 'retryable', 'fields', 'supported', 'mayStillRun'],
};

const controlSequenceCasesControlRequestCasesErrorShape: Shape = {
  kinds: ['object'],
  required: ['code'],
  members: {
    code: { kinds: ['integer'] },
    data: controlSequenceCasesControlRequestCasesDataShape,
  },
  closed: ['code', 'data'],
};

const controlSequenceCasesControlRequestCasesItemAnswerShape: Shape = {
  kinds: ['object'],
  required: ['id', 'error'],
  members: {
    id: { oneOf: [{}, { kinds: ['null'] }] },
    error: controlSequenceCasesControlRequestCasesErrorShape,
  },
  closed: ['id', 'error'],
};

const controlSequenceCasesErrorShape: Shape = {
  kinds: ['object'],
  required: ['what', 'answer'],
  members: {
    what: { enum: ['error'] },
    answer: controlSequenceCasesControlRequestCasesItemAnswerShape,
  },
  closed: ['what', 'answer'],
};

const controlSequenceCasesExitsShape: Shape = {
  kinds: ['object'],
  required: ['what'],
  members: {
    what: { enum: ['exits'] },
  },
  closed: ['what'],
};

const controlSequenceCasesSeenItemShape: Shape = {
  oneOf: [
    controlSequenceCasesBeginsShape,
    controlSequenceCasesToldShape,
    controlSequenceCasesResultShape,
    controlSequenceCasesErrorShape,
    controlSequenceCasesExitsShape,
  ],
};

const controlSequenceCasesStepsItemShape: Shape = {
  kinds: ['object'],
  required: ['does', 'seen'],
  members: {
    does: controlSequenceCasesDoesShape,
    seen: { kinds: ['array'], items: controlSequenceCasesSeenItemShape },
  },
  closed: ['does', 'seen'],
};

const controlSequenceCasesCasesItemShape: Shape = {
  kinds: ['object'],
  required: ['why', 'steps'],
  members: {
    why: { kinds: ['string'] },
    steps: { kinds: ['array'], items: controlSequenceCasesStepsItemShape },
  },
  closed: ['why', 'steps'],
};

const controlSequenceCasesTableShape: Shape = {
  kinds: ['object'],
  required: ['$comment', 'cases'],
  members: {
    $comment: { kinds: ['string'] },
    cases: { kinds: ['array'], items: controlSequenceCasesCasesItemShape },
  },
  closed: ['$comment', 'cases'],
};

/** protocol/specs/src/control/sequence-cases.json, read as its table's model. */
export function controlSequenceCases(root: string): ControlSequenceCasesTable {
  return printed<ControlSequenceCasesTable>(
    root,
    'specs/src/control/sequence-cases.json',
    controlSequenceCasesTableShape,
  );
}

const controlServiceGroupsServiceGroupShape: Shape = {
  kinds: ['string'],
  enum: [
    'record',
    'index',
    'issuer',
    'knowledge-workers',
    'providers',
    'telemetry',
  ],
};

const controlServiceGroupsServiceRoleShape: Shape = {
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
};

const controlServiceGroupsGroupsItemShape: Shape = {
  kinds: ['object'],
  required: ['group', 'roles'],
  members: {
    group: controlServiceGroupsServiceGroupShape,
    roles: { kinds: ['array'], items: controlServiceGroupsServiceRoleShape },
  },
  closed: ['group', 'roles'],
};

const controlServiceGroupsTableShape: Shape = {
  kinds: ['object'],
  required: ['$comment', 'groups'],
  members: {
    $comment: { kinds: ['string'] },
    groups: { kinds: ['array'], items: controlServiceGroupsGroupsItemShape },
  },
  closed: ['$comment', 'groups'],
};

/** protocol/specs/src/control/service-groups.json, read as its table's model. */
export function controlServiceGroups(
  root: string,
): tables['ControlServiceGroups'] {
  return printed<tables['ControlServiceGroups']>(
    root,
    'specs/src/control/service-groups.json',
    controlServiceGroupsTableShape,
  );
}

const dispatcherMessagesCommandErrorCodeShape: Shape = {
  kinds: ['string'],
  enum: ['peer-unavailable', 'not-found', 'not-registered', 'none-pending'],
};

const dispatcherMessagesRefusalsItemShape: Shape = {
  kinds: ['object'],
  required: ['name', 'operations', 'situation', 'message'],
  members: {
    name: { kinds: ['string'] },
    operations: { kinds: ['array'], items: { kinds: ['string'] } },
    code: dispatcherMessagesCommandErrorCodeShape,
    situation: { kinds: ['string'] },
    message: { kinds: ['string'] },
  },
  closed: ['name', 'operations', 'code', 'situation', 'message'],
};

const dispatcherMessagesFailureClassShape: Shape = {
  kinds: ['string'],
  enum: ['transient', 'deterministic', 'withheld'],
};

const dispatcherMessagesErrorsItemShape: Shape = {
  kinds: ['object'],
  required: ['name', 'situation', 'error', 'failureClass'],
  members: {
    name: { kinds: ['string'] },
    situation: { kinds: ['string'] },
    error: { kinds: ['string'] },
    failureClass: dispatcherMessagesFailureClassShape,
  },
  closed: ['name', 'situation', 'error', 'failureClass'],
};

const dispatcherMessagesTableShape: Shape = {
  kinds: ['object'],
  required: ['$comment', 'refusals', 'errors'],
  members: {
    $comment: { kinds: ['string'] },
    refusals: { kinds: ['array'], items: dispatcherMessagesRefusalsItemShape },
    errors: { kinds: ['array'], items: dispatcherMessagesErrorsItemShape },
  },
  closed: ['$comment', 'refusals', 'errors'],
};

/** protocol/specs/src/dispatcher/messages.json, read as its table's model. */
export function dispatcherMessages(root: string): tables['DispatcherMessages'] {
  return printed<tables['DispatcherMessages']>(
    root,
    'specs/src/dispatcher/messages.json',
    dispatcherMessagesTableShape,
  );
}

const embeddingRequestsProvidersValueShape: Shape = {
  kinds: ['object'],
  required: ['textsPerRequest', 'atOnce'],
  members: {
    textsPerRequest: { kinds: ['integer'] },
    atOnce: { kinds: ['integer'] },
  },
  closed: ['textsPerRequest', 'atOnce'],
};

const embeddingRequestsBusyShape: Shape = {
  kinds: ['object'],
  required: ['statuses', 'againAfterSeconds'],
  members: {
    statuses: { kinds: ['array'], items: { kinds: ['integer'] } },
    againAfterSeconds: { kinds: ['array'], items: { kinds: ['integer'] } },
  },
  closed: ['statuses', 'againAfterSeconds'],
};

const embeddingRequestsTableShape: Shape = {
  kinds: ['object'],
  required: ['$comment', 'providers', 'requestSeconds', 'busy', 'startAgain'],
  members: {
    $comment: { kinds: ['string'] },
    providers: {
      kinds: ['object'],
      values: embeddingRequestsProvidersValueShape,
    },
    requestSeconds: { kinds: ['integer'] },
    busy: embeddingRequestsBusyShape,
    startAgain: { kinds: ['integer'] },
  },
  closed: ['$comment', 'providers', 'requestSeconds', 'busy', 'startAgain'],
};

/** protocol/specs/src/embedding/requests.json, read as its table's model. */
export function embeddingRequests(root: string): tables['EmbeddingRequests'] {
  return printed<tables['EmbeddingRequests']>(
    root,
    'specs/src/embedding/requests.json',
    embeddingRequestsTableShape,
  );
}

/** protocol/specs/src/errors/codes.json, read as its table's model. */
export function errorsCodes(
  root: string,
): components['schemas']['ErrorsCodes'] {
  return printed<components['schemas']['ErrorsCodes']>(
    root,
    'specs/src/errors/codes.json',
    { ref: 'ErrorsCodes' },
  );
}

export type FollowerFollowCasesRefusesItem = {
  log: string;
  sequence: number;
};

export type FollowerFollowCasesFailsItem = {
  log: string;
  sequence: number;
  times: number;
};

export type FollowerFollowCasesFold = {
  uses: string[];
  refuses: FollowerFollowCasesRefusesItem[];
  fails: FollowerFollowCasesFailsItem[];
};

export type FollowerFollowCasesBusRegistryKind =
  'resource' | 'vocabulary' | 'principal' | 'conversation';

export type FollowerFollowCasesWithNoCursor = 'from-the-first' | 'own-start';

export type FollowerFollowCasesStart = {
  start: true;
};

export type FollowerFollowCasesRecordRecord = {
  log: string;
  type: string;
};

export type FollowerFollowCasesRecord = {
  record: FollowerFollowCasesRecordRecord;
};

export type FollowerFollowCasesDeliver = {
  deliver: FollowerFollowCasesRefusesItem;
};

export type FollowerFollowCasesDrop = {
  drop: true;
};

export type FollowerFollowCasesReopen = {
  reopen: true;
};

export type FollowerFollowCasesStepsItem =
  | FollowerFollowCasesStart
  | FollowerFollowCasesRecord
  | FollowerFollowCasesDeliver
  | FollowerFollowCasesDrop
  | FollowerFollowCasesReopen;

export type FollowerFollowCasesHow = 'applied' | 'nothing' | 'refused';

export type FollowerFollowCasesValueItem = {
  sequence: number;
  how: FollowerFollowCasesHow;
};

export type FollowerFollowCasesCasesItem = {
  why: string;
  record: { [key: string]: string[] };
  fold: FollowerFollowCasesFold;
  follows: FollowerFollowCasesBusRegistryKind[];
  cursors: { [key: string]: number };
  withNoCursor: FollowerFollowCasesWithNoCursor;
  steps: FollowerFollowCasesStepsItem[];
  taken: { [key: string]: FollowerFollowCasesValueItem[] };
  cursorsAfter: { [key: string]: number };
  stopped: string[];
  startedOwnWay: string[];
};

export type FollowerFollowCasesTable = {
  $comment: string;
  cases: FollowerFollowCasesCasesItem[];
};

const followerFollowCasesRefusesItemShape: Shape = {
  kinds: ['object'],
  required: ['log', 'sequence'],
  members: {
    log: { kinds: ['string'] },
    sequence: { kinds: ['integer'] },
  },
  closed: ['log', 'sequence'],
};

const followerFollowCasesFailsItemShape: Shape = {
  kinds: ['object'],
  required: ['log', 'sequence', 'times'],
  members: {
    log: { kinds: ['string'] },
    sequence: { kinds: ['integer'] },
    times: { kinds: ['integer'] },
  },
  closed: ['log', 'sequence', 'times'],
};

const followerFollowCasesFoldShape: Shape = {
  kinds: ['object'],
  required: ['uses', 'refuses', 'fails'],
  members: {
    uses: { kinds: ['array'], items: { kinds: ['string'] } },
    refuses: { kinds: ['array'], items: followerFollowCasesRefusesItemShape },
    fails: { kinds: ['array'], items: followerFollowCasesFailsItemShape },
  },
  closed: ['uses', 'refuses', 'fails'],
};

const followerFollowCasesBusRegistryKindShape: Shape = {
  kinds: ['string'],
  enum: ['resource', 'vocabulary', 'principal', 'conversation'],
};

const followerFollowCasesWithNoCursorShape: Shape = {
  kinds: ['string'],
  enum: ['from-the-first', 'own-start'],
};

const followerFollowCasesStartShape: Shape = {
  kinds: ['object'],
  required: ['start'],
  members: {
    start: { enum: [true] },
  },
  closed: ['start'],
};

const followerFollowCasesRecordRecordShape: Shape = {
  kinds: ['object'],
  required: ['log', 'type'],
  members: {
    log: { kinds: ['string'] },
    type: { kinds: ['string'] },
  },
  closed: ['log', 'type'],
};

const followerFollowCasesRecordShape: Shape = {
  kinds: ['object'],
  required: ['record'],
  members: {
    record: followerFollowCasesRecordRecordShape,
  },
  closed: ['record'],
};

const followerFollowCasesDeliverShape: Shape = {
  kinds: ['object'],
  required: ['deliver'],
  members: {
    deliver: followerFollowCasesRefusesItemShape,
  },
  closed: ['deliver'],
};

const followerFollowCasesDropShape: Shape = {
  kinds: ['object'],
  required: ['drop'],
  members: {
    drop: { enum: [true] },
  },
  closed: ['drop'],
};

const followerFollowCasesReopenShape: Shape = {
  kinds: ['object'],
  required: ['reopen'],
  members: {
    reopen: { enum: [true] },
  },
  closed: ['reopen'],
};

const followerFollowCasesStepsItemShape: Shape = {
  oneOf: [
    followerFollowCasesStartShape,
    followerFollowCasesRecordShape,
    followerFollowCasesDeliverShape,
    followerFollowCasesDropShape,
    followerFollowCasesReopenShape,
  ],
};

const followerFollowCasesHowShape: Shape = {
  kinds: ['string'],
  enum: ['applied', 'nothing', 'refused'],
};

const followerFollowCasesValueItemShape: Shape = {
  kinds: ['object'],
  required: ['sequence', 'how'],
  members: {
    sequence: { kinds: ['integer'] },
    how: followerFollowCasesHowShape,
  },
  closed: ['sequence', 'how'],
};

const followerFollowCasesCasesItemShape: Shape = {
  kinds: ['object'],
  required: [
    'why',
    'record',
    'fold',
    'follows',
    'cursors',
    'withNoCursor',
    'steps',
    'taken',
    'cursorsAfter',
    'stopped',
    'startedOwnWay',
  ],
  members: {
    why: { kinds: ['string'] },
    record: {
      kinds: ['object'],
      values: { kinds: ['array'], items: { kinds: ['string'] } },
    },
    fold: followerFollowCasesFoldShape,
    follows: {
      kinds: ['array'],
      items: followerFollowCasesBusRegistryKindShape,
    },
    cursors: { kinds: ['object'], values: { kinds: ['integer'] } },
    withNoCursor: followerFollowCasesWithNoCursorShape,
    steps: { kinds: ['array'], items: followerFollowCasesStepsItemShape },
    taken: {
      kinds: ['object'],
      values: { kinds: ['array'], items: followerFollowCasesValueItemShape },
    },
    cursorsAfter: { kinds: ['object'], values: { kinds: ['integer'] } },
    stopped: { kinds: ['array'], items: { kinds: ['string'] } },
    startedOwnWay: { kinds: ['array'], items: { kinds: ['string'] } },
  },
  closed: [
    'why',
    'record',
    'fold',
    'follows',
    'cursors',
    'withNoCursor',
    'steps',
    'taken',
    'cursorsAfter',
    'stopped',
    'startedOwnWay',
  ],
};

const followerFollowCasesTableShape: Shape = {
  kinds: ['object'],
  required: ['$comment', 'cases'],
  members: {
    $comment: { kinds: ['string'] },
    cases: { kinds: ['array'], items: followerFollowCasesCasesItemShape },
  },
  closed: ['$comment', 'cases'],
};

/** protocol/specs/src/follower/follow-cases.json, read as its table's model. */
export function followerFollowCases(root: string): FollowerFollowCasesTable {
  return printed<FollowerFollowCasesTable>(
    root,
    'specs/src/follower/follow-cases.json',
    followerFollowCasesTableShape,
  );
}

const gatewayMediaTokenHeaderShape: Shape = {
  kinds: ['object'],
  required: ['alg', 'typ'],
  members: {
    alg: { enum: ['HS256'] },
    typ: { enum: ['JWT'] },
  },
  closed: ['alg', 'typ'],
};

const gatewayMediaTokenClaimsShape: Shape = {
  kinds: ['object'],
  required: ['purpose', 'iss', 'sub', 'checksum'],
  members: {
    purpose: { enum: ['media'] },
    iss: { enum: ['{domain}'] },
    sub: { enum: ['{resourceId}'] },
    checksum: { enum: ['{checksum}'] },
  },
  closed: ['purpose', 'iss', 'sub', 'checksum'],
};

const gatewayMediaTokenTableShape: Shape = {
  kinds: ['object'],
  required: ['$comment', 'header', 'claims', 'lifetimeSeconds'],
  members: {
    $comment: { kinds: ['string'] },
    header: gatewayMediaTokenHeaderShape,
    claims: gatewayMediaTokenClaimsShape,
    lifetimeSeconds: { kinds: ['integer'] },
  },
  closed: ['$comment', 'header', 'claims', 'lifetimeSeconds'],
};

/** protocol/specs/src/gateway/media-token.json, read as its table's model. */
export function gatewayMediaToken(root: string): tables['GatewayMediaToken'] {
  return printed<tables['GatewayMediaToken']>(
    root,
    'specs/src/gateway/media-token.json',
    gatewayMediaTokenTableShape,
  );
}

const gatewayMessagesMessagesItemShape: Shape = {
  kinds: ['object'],
  required: ['name', 'status', 'situation', 'error'],
  members: {
    name: { kinds: ['string'] },
    status: { kinds: ['integer'] },
    code: { kinds: ['string'] },
    situation: { kinds: ['string'] },
    error: { kinds: ['string'] },
    hint: { kinds: ['string'] },
  },
  closed: ['name', 'status', 'code', 'situation', 'error', 'hint'],
};

const gatewayMessagesFailuresItemShape: Shape = {
  kinds: ['object'],
  required: ['name', 'code', 'situation', 'message'],
  members: {
    name: { kinds: ['string'] },
    code: { kinds: ['string'] },
    situation: { kinds: ['string'] },
    message: { kinds: ['string'] },
  },
  closed: ['name', 'code', 'situation', 'message'],
};

const gatewayMessagesChallengesShape: Shape = {
  kinds: ['object'],
  required: ['noCredential', 'refused'],
  members: {
    noCredential: { kinds: ['string'] },
    refused: { kinds: ['string'] },
  },
  closed: ['noCredential', 'refused'],
};

const gatewayMessagesTableShape: Shape = {
  kinds: ['object'],
  required: ['$comment', 'messages', 'failures', 'challenges'],
  members: {
    $comment: { kinds: ['string'] },
    messages: { kinds: ['array'], items: gatewayMessagesMessagesItemShape },
    failures: { kinds: ['array'], items: gatewayMessagesFailuresItemShape },
    challenges: gatewayMessagesChallengesShape,
  },
  closed: ['$comment', 'messages', 'failures', 'challenges'],
};

/** protocol/specs/src/gateway/messages.json, read as its table's model. */
export function gatewayMessages(root: string): tables['GatewayMessages'] {
  return printed<tables['GatewayMessages']>(
    root,
    'specs/src/gateway/messages.json',
    gatewayMessagesTableShape,
  );
}

const gatewayResponseHeadersEveryItemShape: Shape = {
  kinds: ['object'],
  required: ['name', 'value'],
  members: {
    name: { kinds: ['string'] },
    value: { kinds: ['string'] },
  },
  closed: ['name', 'value'],
};

const gatewayResponseHeadersHeadersItemShape: Shape = {
  kinds: ['object'],
  required: ['name', 'value'],
  members: {
    name: { kinds: ['string'] },
    value: { kinds: ['string'] },
  },
  closed: ['name', 'value'],
};

const gatewayResponseHeadersEchoesItemShape: Shape = {
  kinds: ['object'],
  required: ['name', 'of'],
  members: {
    name: { kinds: ['string'] },
    of: { kinds: ['string'] },
  },
  closed: ['name', 'of'],
};

const gatewayResponseHeadersPreflightShape: Shape = {
  kinds: ['object'],
  required: ['status', 'headers', 'echoes', 'vary'],
  members: {
    status: { kinds: ['integer'] },
    headers: {
      kinds: ['array'],
      items: gatewayResponseHeadersHeadersItemShape,
    },
    echoes: { kinds: ['array'], items: gatewayResponseHeadersEchoesItemShape },
    vary: { kinds: ['string'] },
  },
  closed: ['status', 'headers', 'echoes', 'vary'],
};

const gatewayResponseHeadersTableShape: Shape = {
  kinds: ['object'],
  required: ['$comment', 'every', 'requestId', 'absent', 'preflight'],
  members: {
    $comment: { kinds: ['string'] },
    every: { kinds: ['array'], items: gatewayResponseHeadersEveryItemShape },
    requestId: { kinds: ['string'] },
    absent: { kinds: ['array'], items: { kinds: ['string'] } },
    preflight: gatewayResponseHeadersPreflightShape,
  },
  closed: ['$comment', 'every', 'requestId', 'absent', 'preflight'],
};

/** protocol/specs/src/gateway/response-headers.json, read as its table's model. */
export function gatewayResponseHeaders(
  root: string,
): tables['GatewayResponseHeaders'] {
  return printed<tables['GatewayResponseHeaders']>(
    root,
    'specs/src/gateway/response-headers.json',
    gatewayResponseHeadersTableShape,
  );
}

export type GraphCodecCasesMotivation =
  'assessing' | 'commenting' | 'highlighting' | 'linking' | 'tagging';

export type GraphCodecCasesProperties = {
  id: string;
  resourceId: string;
  type: string;
  motivation: GraphCodecCasesMotivation;
  created: string;
  modified?: string;
  exact?: string;
  source?: string;
};

export type GraphCodecCasesInstrument = {
  name: string;
  provider?: string;
  version?: string;
  settings?: Json;
};

export type GraphCodecCasesJson = {
  creator: Json;
  selector?: Json;
  generator?: Json;
  instrument?: GraphCodecCasesInstrument[];
};

export type GraphCodecCasesAnnotationStored = {
  annotation: Json;
  properties: GraphCodecCasesProperties;
  json: GraphCodecCasesJson;
  tags: string[];
  linksTo: string | null;
  holds: Json;
};

export type GraphCodecCasesReadProperties = {
  id?: string;
  resourceId?: string;
  type: string;
  motivation?: GraphCodecCasesMotivation;
  created?: string;
  modified?: string;
  source?: string;
  exact?: string;
  selector?: string;
  creator?: string;
  generator?: string;
  instrument?: string;
};

export type GraphCodecCasesRead = {
  properties: GraphCodecCasesReadProperties;
  tags: string[];
  annotation: Json;
};

export type GraphCodecCasesRefused = {
  properties: GraphCodecCasesReadProperties;
  tags: string[];
  refused: string;
};

export type GraphCodecCasesAnnotationRead =
  GraphCodecCasesRead | GraphCodecCasesRefused;

export type GraphCodecCasesUpdates = {
  body?: Json[];
  modified?: string;
  target?: Json;
  id?: string;
};

export type GraphCodecCasesUpdated = {
  current: Json;
  updates: GraphCodecCasesUpdates;
  annotation: Json;
};

export type GraphCodecCasesAnnotationUpdatedRefused = {
  current: Json;
  updates: GraphCodecCasesUpdates;
  refused: string;
};

export type GraphCodecCasesAnnotationUpdated =
  GraphCodecCasesUpdated | GraphCodecCasesAnnotationUpdatedRefused;

export type GraphCodecCasesMadeAs =
  'message' | 'instructions' | 'tool-definitions';

export type GraphCodecCasesStoredProperties = {
  id: string;
  name: string;
  entityTypes: string[];
  format: string;
  archived: boolean;
  created: string;
  contentChecksum: string;
  storageUri?: string;
  madeAs?: GraphCodecCasesMadeAs;
};

export type GraphCodecCasesStoredJson = {
  creator: Json;
};

export type GraphCodecCasesStored = {
  resource: Json;
  properties: GraphCodecCasesStoredProperties;
  json: GraphCodecCasesStoredJson;
  holds: Json;
};

export type GraphCodecCasesResourceStoredRefused = {
  resource: Json;
  refused: string;
};

export type GraphCodecCasesResourceStored =
  GraphCodecCasesStored | GraphCodecCasesResourceStoredRefused;

export type GraphCodecCasesResourceReadReadProperties = {
  id?: string;
  name?: string;
  entityTypes?: string[];
  format?: string;
  archived?: boolean;
  created?: string;
  contentChecksum?: string;
  storageUri: string;
  madeAs?: GraphCodecCasesMadeAs;
  creator?: string;
};

export type GraphCodecCasesResourceReadRead = {
  properties: GraphCodecCasesResourceReadReadProperties;
  resource: Json;
};

export type GraphCodecCasesResourceReadRefused = {
  properties: GraphCodecCasesResourceReadReadProperties;
  refused: string;
};

export type GraphCodecCasesResourceRead =
  GraphCodecCasesResourceReadRead | GraphCodecCasesResourceReadRefused;

export type GraphCodecCasesConversationStoredProperties = {
  id: string;
  created: string;
};

export type GraphCodecCasesConversationStored = {
  conversationId: string;
  began: string;
  properties: GraphCodecCasesConversationStoredProperties;
};

export type GraphCodecCasesTurnStoredProperties = {
  id: string;
  conversationId: string;
  turnId: string;
};

export type GraphCodecCasesTurnStored = {
  conversationId: string;
  turnId: string;
  properties: GraphCodecCasesTurnStoredProperties;
};

export type GraphCodecCasesCasesItem = {
  why: string;
  annotationStored?: GraphCodecCasesAnnotationStored;
  annotationRead?: GraphCodecCasesAnnotationRead;
  annotationUpdated?: GraphCodecCasesAnnotationUpdated;
  resourceStored?: GraphCodecCasesResourceStored;
  resourceRead?: GraphCodecCasesResourceRead;
  conversationStored?: GraphCodecCasesConversationStored;
  turnStored?: GraphCodecCasesTurnStored;
};

export type GraphCodecCasesTable = {
  $comment: string;
  cases: GraphCodecCasesCasesItem[];
};

const graphCodecCasesMotivationShape: Shape = {
  kinds: ['string'],
  enum: ['assessing', 'commenting', 'highlighting', 'linking', 'tagging'],
};

const graphCodecCasesPropertiesShape: Shape = {
  kinds: ['object'],
  required: ['id', 'resourceId', 'type', 'motivation', 'created'],
  members: {
    id: { kinds: ['string'] },
    resourceId: { kinds: ['string'] },
    type: { kinds: ['string'] },
    motivation: graphCodecCasesMotivationShape,
    created: { kinds: ['string'] },
    modified: { kinds: ['string'] },
    exact: { kinds: ['string'] },
    source: { kinds: ['string'] },
  },
  closed: [
    'id',
    'resourceId',
    'type',
    'motivation',
    'created',
    'modified',
    'exact',
    'source',
  ],
};

const graphCodecCasesInstrumentShape: Shape = {
  kinds: ['object'],
  required: ['name'],
  members: {
    name: { kinds: ['string'] },
    provider: { kinds: ['string'] },
    version: { kinds: ['string'] },
    settings: {},
  },
  closed: ['name', 'provider', 'version', 'settings'],
};

const graphCodecCasesJsonShape: Shape = {
  kinds: ['object'],
  required: ['creator'],
  members: {
    creator: {},
    selector: {},
    generator: {},
    instrument: { kinds: ['array'], items: graphCodecCasesInstrumentShape },
  },
  closed: ['creator', 'selector', 'generator', 'instrument'],
};

const graphCodecCasesAnnotationStoredShape: Shape = {
  kinds: ['object'],
  required: ['annotation', 'properties', 'json', 'tags', 'linksTo', 'holds'],
  members: {
    annotation: {},
    properties: graphCodecCasesPropertiesShape,
    json: graphCodecCasesJsonShape,
    tags: { kinds: ['array'], items: { kinds: ['string'] } },
    linksTo: { oneOf: [{ kinds: ['string'] }, { kinds: ['null'] }] },
    holds: {},
  },
  closed: ['annotation', 'properties', 'json', 'tags', 'linksTo', 'holds'],
};

const graphCodecCasesReadPropertiesShape: Shape = {
  kinds: ['object'],
  required: ['type'],
  members: {
    id: { kinds: ['string'] },
    resourceId: { kinds: ['string'] },
    type: { kinds: ['string'] },
    motivation: graphCodecCasesMotivationShape,
    created: { kinds: ['string'] },
    modified: { kinds: ['string'] },
    source: { kinds: ['string'] },
    exact: { kinds: ['string'] },
    selector: { kinds: ['string'] },
    creator: { kinds: ['string'] },
    generator: { kinds: ['string'] },
    instrument: { kinds: ['string'] },
  },
  closed: [
    'id',
    'resourceId',
    'type',
    'motivation',
    'created',
    'modified',
    'source',
    'exact',
    'selector',
    'creator',
    'generator',
    'instrument',
  ],
};

const graphCodecCasesReadShape: Shape = {
  kinds: ['object'],
  required: ['properties', 'tags', 'annotation'],
  members: {
    properties: graphCodecCasesReadPropertiesShape,
    tags: { kinds: ['array'], items: { kinds: ['string'] } },
    annotation: {},
  },
  closed: ['properties', 'tags', 'annotation'],
};

const graphCodecCasesRefusedShape: Shape = {
  kinds: ['object'],
  required: ['properties', 'tags', 'refused'],
  members: {
    properties: graphCodecCasesReadPropertiesShape,
    tags: { kinds: ['array'], items: { kinds: ['string'] } },
    refused: { kinds: ['string'] },
  },
  closed: ['properties', 'tags', 'refused'],
};

const graphCodecCasesAnnotationReadShape: Shape = {
  oneOf: [graphCodecCasesReadShape, graphCodecCasesRefusedShape],
};

const graphCodecCasesUpdatesShape: Shape = {
  kinds: ['object'],
  members: {
    body: { kinds: ['array'], items: {} },
    modified: { kinds: ['string'] },
    target: {},
    id: { kinds: ['string'] },
  },
  closed: ['body', 'modified', 'target', 'id'],
};

const graphCodecCasesUpdatedShape: Shape = {
  kinds: ['object'],
  required: ['current', 'updates', 'annotation'],
  members: {
    current: {},
    updates: graphCodecCasesUpdatesShape,
    annotation: {},
  },
  closed: ['current', 'updates', 'annotation'],
};

const graphCodecCasesAnnotationUpdatedRefusedShape: Shape = {
  kinds: ['object'],
  required: ['current', 'updates', 'refused'],
  members: {
    current: {},
    updates: graphCodecCasesUpdatesShape,
    refused: { kinds: ['string'] },
  },
  closed: ['current', 'updates', 'refused'],
};

const graphCodecCasesAnnotationUpdatedShape: Shape = {
  oneOf: [
    graphCodecCasesUpdatedShape,
    graphCodecCasesAnnotationUpdatedRefusedShape,
  ],
};

const graphCodecCasesMadeAsShape: Shape = {
  kinds: ['string'],
  enum: ['message', 'instructions', 'tool-definitions'],
};

const graphCodecCasesStoredPropertiesShape: Shape = {
  kinds: ['object'],
  required: [
    'id',
    'name',
    'entityTypes',
    'format',
    'archived',
    'created',
    'contentChecksum',
  ],
  members: {
    id: { kinds: ['string'] },
    name: { kinds: ['string'] },
    entityTypes: { kinds: ['array'], items: { kinds: ['string'] } },
    format: { kinds: ['string'] },
    archived: { kinds: ['boolean'] },
    created: { kinds: ['string'] },
    contentChecksum: { kinds: ['string'] },
    storageUri: { kinds: ['string'] },
    madeAs: graphCodecCasesMadeAsShape,
  },
  closed: [
    'id',
    'name',
    'entityTypes',
    'format',
    'archived',
    'created',
    'contentChecksum',
    'storageUri',
    'madeAs',
  ],
};

const graphCodecCasesStoredJsonShape: Shape = {
  kinds: ['object'],
  required: ['creator'],
  members: {
    creator: {},
  },
  closed: ['creator'],
};

const graphCodecCasesStoredShape: Shape = {
  kinds: ['object'],
  required: ['resource', 'properties', 'json', 'holds'],
  members: {
    resource: {},
    properties: graphCodecCasesStoredPropertiesShape,
    json: graphCodecCasesStoredJsonShape,
    holds: {},
  },
  closed: ['resource', 'properties', 'json', 'holds'],
};

const graphCodecCasesResourceStoredRefusedShape: Shape = {
  kinds: ['object'],
  required: ['resource', 'refused'],
  members: {
    resource: {},
    refused: { kinds: ['string'] },
  },
  closed: ['resource', 'refused'],
};

const graphCodecCasesResourceStoredShape: Shape = {
  oneOf: [
    graphCodecCasesStoredShape,
    graphCodecCasesResourceStoredRefusedShape,
  ],
};

const graphCodecCasesResourceReadReadPropertiesShape: Shape = {
  kinds: ['object'],
  required: ['storageUri'],
  members: {
    id: { kinds: ['string'] },
    name: { kinds: ['string'] },
    entityTypes: { kinds: ['array'], items: { kinds: ['string'] } },
    format: { kinds: ['string'] },
    archived: { kinds: ['boolean'] },
    created: { kinds: ['string'] },
    contentChecksum: { kinds: ['string'] },
    storageUri: { kinds: ['string'] },
    madeAs: graphCodecCasesMadeAsShape,
    creator: { kinds: ['string'] },
  },
  closed: [
    'id',
    'name',
    'entityTypes',
    'format',
    'archived',
    'created',
    'contentChecksum',
    'storageUri',
    'madeAs',
    'creator',
  ],
};

const graphCodecCasesResourceReadReadShape: Shape = {
  kinds: ['object'],
  required: ['properties', 'resource'],
  members: {
    properties: graphCodecCasesResourceReadReadPropertiesShape,
    resource: {},
  },
  closed: ['properties', 'resource'],
};

const graphCodecCasesResourceReadRefusedShape: Shape = {
  kinds: ['object'],
  required: ['properties', 'refused'],
  members: {
    properties: graphCodecCasesResourceReadReadPropertiesShape,
    refused: { kinds: ['string'] },
  },
  closed: ['properties', 'refused'],
};

const graphCodecCasesResourceReadShape: Shape = {
  oneOf: [
    graphCodecCasesResourceReadReadShape,
    graphCodecCasesResourceReadRefusedShape,
  ],
};

const graphCodecCasesConversationStoredPropertiesShape: Shape = {
  kinds: ['object'],
  required: ['id', 'created'],
  members: {
    id: { kinds: ['string'] },
    created: { kinds: ['string'] },
  },
  closed: ['id', 'created'],
};

const graphCodecCasesConversationStoredShape: Shape = {
  kinds: ['object'],
  required: ['conversationId', 'began', 'properties'],
  members: {
    conversationId: { kinds: ['string'] },
    began: { kinds: ['string'] },
    properties: graphCodecCasesConversationStoredPropertiesShape,
  },
  closed: ['conversationId', 'began', 'properties'],
};

const graphCodecCasesTurnStoredPropertiesShape: Shape = {
  kinds: ['object'],
  required: ['id', 'conversationId', 'turnId'],
  members: {
    id: { kinds: ['string'] },
    conversationId: { kinds: ['string'] },
    turnId: { kinds: ['string'] },
  },
  closed: ['id', 'conversationId', 'turnId'],
};

const graphCodecCasesTurnStoredShape: Shape = {
  kinds: ['object'],
  required: ['conversationId', 'turnId', 'properties'],
  members: {
    conversationId: { kinds: ['string'] },
    turnId: { kinds: ['string'] },
    properties: graphCodecCasesTurnStoredPropertiesShape,
  },
  closed: ['conversationId', 'turnId', 'properties'],
};

const graphCodecCasesCasesItemShape: Shape = {
  kinds: ['object'],
  required: ['why'],
  members: {
    why: { kinds: ['string'] },
    annotationStored: graphCodecCasesAnnotationStoredShape,
    annotationRead: graphCodecCasesAnnotationReadShape,
    annotationUpdated: graphCodecCasesAnnotationUpdatedShape,
    resourceStored: graphCodecCasesResourceStoredShape,
    resourceRead: graphCodecCasesResourceReadShape,
    conversationStored: graphCodecCasesConversationStoredShape,
    turnStored: graphCodecCasesTurnStoredShape,
  },
  closed: [
    'why',
    'annotationStored',
    'annotationRead',
    'annotationUpdated',
    'resourceStored',
    'resourceRead',
    'conversationStored',
    'turnStored',
  ],
};

const graphCodecCasesTableShape: Shape = {
  kinds: ['object'],
  required: ['$comment', 'cases'],
  members: {
    $comment: { kinds: ['string'] },
    cases: { kinds: ['array'], items: graphCodecCasesCasesItemShape },
  },
  closed: ['$comment', 'cases'],
};

/** protocol/specs/src/graph/codec-cases.json, read as its table's model. */
export function graphCodecCases(root: string): GraphCodecCasesTable {
  return printed<GraphCodecCasesTable>(
    root,
    'specs/src/graph/codec-cases.json',
    graphCodecCasesTableShape,
  );
}

export type GraphDatabaseCasesCasesItem = {
  why: string;
  kb: string;
  database: string;
};

export type GraphDatabaseCasesTable = {
  $comment: string;
  cases: GraphDatabaseCasesCasesItem[];
};

const graphDatabaseCasesCasesItemShape: Shape = {
  kinds: ['object'],
  required: ['why', 'kb', 'database'],
  members: {
    why: { kinds: ['string'] },
    kb: { kinds: ['string'] },
    database: { kinds: ['string'] },
  },
  closed: ['why', 'kb', 'database'],
};

const graphDatabaseCasesTableShape: Shape = {
  kinds: ['object'],
  required: ['$comment', 'cases'],
  members: {
    $comment: { kinds: ['string'] },
    cases: { kinds: ['array'], items: graphDatabaseCasesCasesItemShape },
  },
  closed: ['$comment', 'cases'],
};

/** protocol/specs/src/graph/database-cases.json, read as its table's model. */
export function graphDatabaseCases(root: string): GraphDatabaseCasesTable {
  return printed<GraphDatabaseCasesTable>(
    root,
    'specs/src/graph/database-cases.json',
    graphDatabaseCasesTableShape,
  );
}

const graphSchemaResourceShape: Shape = {
  kinds: ['object'],
  required: ['label', 'key', 'lookups'],
  members: {
    label: { kinds: ['string'] },
    row: { kinds: ['string'] },
    key: { kinds: ['string'] },
    lookups: { kinds: ['array'], items: { kinds: ['string'] } },
  },
  closed: ['label', 'row', 'key', 'lookups'],
};

const graphSchemaNodesShape: Shape = {
  kinds: ['object'],
  required: ['resource', 'annotation', 'entityType', 'conversation', 'turn'],
  members: {
    resource: graphSchemaResourceShape,
    annotation: graphSchemaResourceShape,
    entityType: graphSchemaResourceShape,
    conversation: graphSchemaResourceShape,
    turn: graphSchemaResourceShape,
  },
  closed: ['resource', 'annotation', 'entityType', 'conversation', 'turn'],
};

const graphSchemaBelongsToShape: Shape = {
  kinds: ['object'],
  required: ['type', 'from', 'to', 'says'],
  members: {
    type: { kinds: ['string'] },
    from: { kinds: ['string'] },
    to: { kinds: ['string'] },
    says: { kinds: ['string'] },
  },
  closed: ['type', 'from', 'to', 'says'],
};

const graphSchemaRelationshipsShape: Shape = {
  kinds: ['object'],
  required: [
    'belongsTo',
    'references',
    'taggedAs',
    'partOf',
    'comesAfter',
    'hasMessage',
    'wasGiven',
  ],
  members: {
    belongsTo: graphSchemaBelongsToShape,
    references: graphSchemaBelongsToShape,
    taggedAs: graphSchemaBelongsToShape,
    partOf: graphSchemaBelongsToShape,
    comesAfter: graphSchemaBelongsToShape,
    hasMessage: graphSchemaBelongsToShape,
    wasGiven: graphSchemaBelongsToShape,
  },
  closed: [
    'belongsTo',
    'references',
    'taggedAs',
    'partOf',
    'comesAfter',
    'hasMessage',
    'wasGiven',
  ],
};

const graphSchemaStubShape: Shape = {
  kinds: ['object'],
  required: ['node', 'marker'],
  members: {
    node: { kinds: ['string'] },
    marker: { kinds: ['string'] },
  },
  closed: ['node', 'marker'],
};

const graphSchemaTableShape: Shape = {
  kinds: ['object'],
  required: ['$comment', 'nodes', 'relationships', 'stub'],
  members: {
    $comment: { kinds: ['string'] },
    nodes: graphSchemaNodesShape,
    relationships: graphSchemaRelationshipsShape,
    stub: graphSchemaStubShape,
  },
  closed: ['$comment', 'nodes', 'relationships', 'stub'],
};

/** protocol/specs/src/graph/schema.json, read as its table's model. */
export function graphSchema(root: string): tables['GraphSchema'] {
  return printed<tables['GraphSchema']>(
    root,
    'specs/src/graph/schema.json',
    graphSchemaTableShape,
  );
}

export type GraphStoreCasesResourceStored = {
  write: 'resourceStored';
  resource: Json;
  refused?: string;
};

export type GraphStoreCasesResourceChanged = {
  write: 'resourceChanged';
  resourceId: string;
  archived?: boolean;
  entityTypes?: string[];
  refused?: string;
};

export type GraphStoreCasesResourceDeleted = {
  write: 'resourceDeleted';
  resourceId: string;
};

export type GraphStoreCasesAnnotationStored = {
  write: 'annotationStored';
  annotation: Json;
  refused?: string;
};

export type GraphStoreCasesGraphCodecCasesUpdates = {
  body?: Json[];
  modified?: string;
  target?: Json;
  id?: string;
};

export type GraphStoreCasesAnnotationUpdated = {
  write: 'annotationUpdated';
  annotationId: string;
  updates: GraphStoreCasesGraphCodecCasesUpdates;
  refused?: string;
};

export type GraphStoreCasesAnnotationDeleted = {
  write: 'annotationDeleted';
  annotationId: string;
};

export type GraphStoreCasesTurnStored = {
  write: 'turnStored';
  conversationId: string;
  turnId: string;
  priorTurnId?: string;
  resourceId: string;
  created: string;
  refused?: string;
};

export type GraphStoreCasesTextsGiven = {
  write: 'textsGiven';
  conversationId: string;
  resourceIds: string[];
  refused?: string;
};

export type GraphStoreCasesConversationDeleted = {
  write: 'conversationDeleted';
  conversationId: string;
};

export type GraphStoreCasesCleared = {
  write: 'cleared';
};

export type GraphStoreCasesWritesItem =
  | GraphStoreCasesResourceStored
  | GraphStoreCasesResourceChanged
  | GraphStoreCasesResourceDeleted
  | GraphStoreCasesAnnotationStored
  | GraphStoreCasesAnnotationUpdated
  | GraphStoreCasesAnnotationDeleted
  | GraphStoreCasesTurnStored
  | GraphStoreCasesTextsGiven
  | GraphStoreCasesConversationDeleted
  | GraphStoreCasesCleared;

export type GraphStoreCasesResourceRead = {
  read: 'resourceRead';
  resourceId: string;
  answers?: Json;
};

export type GraphStoreCasesAnswers = {
  resources: string[];
  total: number;
};

export type GraphStoreCasesResourcesListed = {
  read: 'resourcesListed';
  entityTypes: string[];
  search?: string;
  archived?: boolean;
  offset: number;
  limit: number;
  answers: GraphStoreCasesAnswers;
};

export type GraphStoreCasesAnnotationRead = {
  read: 'annotationRead';
  annotationId: string;
  answers?: Json;
};

export type GraphStoreCasesAnnotationsOfResource = {
  read: 'annotationsOfResource';
  resourceId: string;
  answers: string[];
};

export type GraphStoreCasesMotivation =
  'assessing' | 'commenting' | 'highlighting' | 'linking' | 'tagging';

export type GraphStoreCasesKind = 'annotation' | 'conversation';

export type GraphStoreCasesAnswersItem = {
  kind: GraphStoreCasesKind;
  id: string;
};

export type GraphStoreCasesReferencedBy = {
  read: 'referencedBy';
  resourceId: string;
  motivation?: GraphStoreCasesMotivation;
  answers: GraphStoreCasesAnswersItem[];
};

export type GraphStoreCasesTurnsItem = {
  turnId: string;
  priorTurnId?: string;
  resourceId: string;
};

export type GraphStoreCasesConversationReadAnswers = {
  conversationId: string;
  created: string;
  turns: GraphStoreCasesTurnsItem[];
  given: string[];
};

export type GraphStoreCasesConversationRead = {
  read: 'conversationRead';
  conversationId: string;
  answers?: GraphStoreCasesConversationReadAnswers;
};

export type GraphStoreCasesAnswersValue = {
  annotations: string[];
  bidirectional: boolean;
};

export type GraphStoreCasesConnections = {
  read: 'connections';
  resourceId: string;
  answers: { [key: string]: GraphStoreCasesAnswersValue };
};

export type GraphStoreCasesEntityTypesCountedAnswersItem = {
  type: string;
  count: number;
};

export type GraphStoreCasesEntityTypesCounted = {
  read: 'entityTypesCounted';
  answers: GraphStoreCasesEntityTypesCountedAnswersItem[];
};

export type GraphStoreCasesReadsItem =
  | GraphStoreCasesResourceRead
  | GraphStoreCasesResourcesListed
  | GraphStoreCasesAnnotationRead
  | GraphStoreCasesAnnotationsOfResource
  | GraphStoreCasesReferencedBy
  | GraphStoreCasesConversationRead
  | GraphStoreCasesConnections
  | GraphStoreCasesEntityTypesCounted;

export type GraphStoreCasesCasesItem = {
  why: string;
  writes: GraphStoreCasesWritesItem[];
  reads: GraphStoreCasesReadsItem[];
};

export type GraphStoreCasesTable = {
  $comment: string;
  cases: GraphStoreCasesCasesItem[];
};

const graphStoreCasesResourceStoredShape: Shape = {
  kinds: ['object'],
  required: ['write', 'resource'],
  members: {
    write: { enum: ['resourceStored'] },
    resource: {},
    refused: { kinds: ['string'] },
  },
  closed: ['write', 'resource', 'refused'],
};

const graphStoreCasesResourceChangedShape: Shape = {
  kinds: ['object'],
  required: ['write', 'resourceId'],
  members: {
    write: { enum: ['resourceChanged'] },
    resourceId: { kinds: ['string'] },
    archived: { kinds: ['boolean'] },
    entityTypes: { kinds: ['array'], items: { kinds: ['string'] } },
    refused: { kinds: ['string'] },
  },
  closed: ['write', 'resourceId', 'archived', 'entityTypes', 'refused'],
};

const graphStoreCasesResourceDeletedShape: Shape = {
  kinds: ['object'],
  required: ['write', 'resourceId'],
  members: {
    write: { enum: ['resourceDeleted'] },
    resourceId: { kinds: ['string'] },
  },
  closed: ['write', 'resourceId'],
};

const graphStoreCasesAnnotationStoredShape: Shape = {
  kinds: ['object'],
  required: ['write', 'annotation'],
  members: {
    write: { enum: ['annotationStored'] },
    annotation: {},
    refused: { kinds: ['string'] },
  },
  closed: ['write', 'annotation', 'refused'],
};

const graphStoreCasesGraphCodecCasesUpdatesShape: Shape = {
  kinds: ['object'],
  members: {
    body: { kinds: ['array'], items: {} },
    modified: { kinds: ['string'] },
    target: {},
    id: { kinds: ['string'] },
  },
  closed: ['body', 'modified', 'target', 'id'],
};

const graphStoreCasesAnnotationUpdatedShape: Shape = {
  kinds: ['object'],
  required: ['write', 'annotationId', 'updates'],
  members: {
    write: { enum: ['annotationUpdated'] },
    annotationId: { kinds: ['string'] },
    updates: graphStoreCasesGraphCodecCasesUpdatesShape,
    refused: { kinds: ['string'] },
  },
  closed: ['write', 'annotationId', 'updates', 'refused'],
};

const graphStoreCasesAnnotationDeletedShape: Shape = {
  kinds: ['object'],
  required: ['write', 'annotationId'],
  members: {
    write: { enum: ['annotationDeleted'] },
    annotationId: { kinds: ['string'] },
  },
  closed: ['write', 'annotationId'],
};

const graphStoreCasesTurnStoredShape: Shape = {
  kinds: ['object'],
  required: ['write', 'conversationId', 'turnId', 'resourceId', 'created'],
  members: {
    write: { enum: ['turnStored'] },
    conversationId: { kinds: ['string'] },
    turnId: { kinds: ['string'] },
    priorTurnId: { kinds: ['string'] },
    resourceId: { kinds: ['string'] },
    created: { kinds: ['string'] },
    refused: { kinds: ['string'] },
  },
  closed: [
    'write',
    'conversationId',
    'turnId',
    'priorTurnId',
    'resourceId',
    'created',
    'refused',
  ],
};

const graphStoreCasesTextsGivenShape: Shape = {
  kinds: ['object'],
  required: ['write', 'conversationId', 'resourceIds'],
  members: {
    write: { enum: ['textsGiven'] },
    conversationId: { kinds: ['string'] },
    resourceIds: { kinds: ['array'], items: { kinds: ['string'] } },
    refused: { kinds: ['string'] },
  },
  closed: ['write', 'conversationId', 'resourceIds', 'refused'],
};

const graphStoreCasesConversationDeletedShape: Shape = {
  kinds: ['object'],
  required: ['write', 'conversationId'],
  members: {
    write: { enum: ['conversationDeleted'] },
    conversationId: { kinds: ['string'] },
  },
  closed: ['write', 'conversationId'],
};

const graphStoreCasesClearedShape: Shape = {
  kinds: ['object'],
  required: ['write'],
  members: {
    write: { enum: ['cleared'] },
  },
  closed: ['write'],
};

const graphStoreCasesWritesItemShape: Shape = {
  oneOf: [
    graphStoreCasesResourceStoredShape,
    graphStoreCasesResourceChangedShape,
    graphStoreCasesResourceDeletedShape,
    graphStoreCasesAnnotationStoredShape,
    graphStoreCasesAnnotationUpdatedShape,
    graphStoreCasesAnnotationDeletedShape,
    graphStoreCasesTurnStoredShape,
    graphStoreCasesTextsGivenShape,
    graphStoreCasesConversationDeletedShape,
    graphStoreCasesClearedShape,
  ],
};

const graphStoreCasesResourceReadShape: Shape = {
  kinds: ['object'],
  required: ['read', 'resourceId'],
  members: {
    read: { enum: ['resourceRead'] },
    resourceId: { kinds: ['string'] },
    answers: {},
  },
  closed: ['read', 'resourceId', 'answers'],
};

const graphStoreCasesAnswersShape: Shape = {
  kinds: ['object'],
  required: ['resources', 'total'],
  members: {
    resources: { kinds: ['array'], items: { kinds: ['string'] } },
    total: { kinds: ['integer'] },
  },
  closed: ['resources', 'total'],
};

const graphStoreCasesResourcesListedShape: Shape = {
  kinds: ['object'],
  required: ['read', 'entityTypes', 'offset', 'limit', 'answers'],
  members: {
    read: { enum: ['resourcesListed'] },
    entityTypes: { kinds: ['array'], items: { kinds: ['string'] } },
    search: { kinds: ['string'] },
    archived: { kinds: ['boolean'] },
    offset: { kinds: ['integer'] },
    limit: { kinds: ['integer'] },
    answers: graphStoreCasesAnswersShape,
  },
  closed: [
    'read',
    'entityTypes',
    'search',
    'archived',
    'offset',
    'limit',
    'answers',
  ],
};

const graphStoreCasesAnnotationReadShape: Shape = {
  kinds: ['object'],
  required: ['read', 'annotationId'],
  members: {
    read: { enum: ['annotationRead'] },
    annotationId: { kinds: ['string'] },
    answers: {},
  },
  closed: ['read', 'annotationId', 'answers'],
};

const graphStoreCasesAnnotationsOfResourceShape: Shape = {
  kinds: ['object'],
  required: ['read', 'resourceId', 'answers'],
  members: {
    read: { enum: ['annotationsOfResource'] },
    resourceId: { kinds: ['string'] },
    answers: { kinds: ['array'], items: { kinds: ['string'] } },
  },
  closed: ['read', 'resourceId', 'answers'],
};

const graphStoreCasesMotivationShape: Shape = {
  kinds: ['string'],
  enum: ['assessing', 'commenting', 'highlighting', 'linking', 'tagging'],
};

const graphStoreCasesKindShape: Shape = {
  kinds: ['string'],
  enum: ['annotation', 'conversation'],
};

const graphStoreCasesAnswersItemShape: Shape = {
  kinds: ['object'],
  required: ['kind', 'id'],
  members: {
    kind: graphStoreCasesKindShape,
    id: { kinds: ['string'] },
  },
  closed: ['kind', 'id'],
};

const graphStoreCasesReferencedByShape: Shape = {
  kinds: ['object'],
  required: ['read', 'resourceId', 'answers'],
  members: {
    read: { enum: ['referencedBy'] },
    resourceId: { kinds: ['string'] },
    motivation: graphStoreCasesMotivationShape,
    answers: { kinds: ['array'], items: graphStoreCasesAnswersItemShape },
  },
  closed: ['read', 'resourceId', 'motivation', 'answers'],
};

const graphStoreCasesTurnsItemShape: Shape = {
  kinds: ['object'],
  required: ['turnId', 'resourceId'],
  members: {
    turnId: { kinds: ['string'] },
    priorTurnId: { kinds: ['string'] },
    resourceId: { kinds: ['string'] },
  },
  closed: ['turnId', 'priorTurnId', 'resourceId'],
};

const graphStoreCasesConversationReadAnswersShape: Shape = {
  kinds: ['object'],
  required: ['conversationId', 'created', 'turns', 'given'],
  members: {
    conversationId: { kinds: ['string'] },
    created: { kinds: ['string'] },
    turns: { kinds: ['array'], items: graphStoreCasesTurnsItemShape },
    given: { kinds: ['array'], items: { kinds: ['string'] } },
  },
  closed: ['conversationId', 'created', 'turns', 'given'],
};

const graphStoreCasesConversationReadShape: Shape = {
  kinds: ['object'],
  required: ['read', 'conversationId'],
  members: {
    read: { enum: ['conversationRead'] },
    conversationId: { kinds: ['string'] },
    answers: graphStoreCasesConversationReadAnswersShape,
  },
  closed: ['read', 'conversationId', 'answers'],
};

const graphStoreCasesAnswersValueShape: Shape = {
  kinds: ['object'],
  required: ['annotations', 'bidirectional'],
  members: {
    annotations: { kinds: ['array'], items: { kinds: ['string'] } },
    bidirectional: { kinds: ['boolean'] },
  },
  closed: ['annotations', 'bidirectional'],
};

const graphStoreCasesConnectionsShape: Shape = {
  kinds: ['object'],
  required: ['read', 'resourceId', 'answers'],
  members: {
    read: { enum: ['connections'] },
    resourceId: { kinds: ['string'] },
    answers: { kinds: ['object'], values: graphStoreCasesAnswersValueShape },
  },
  closed: ['read', 'resourceId', 'answers'],
};

const graphStoreCasesEntityTypesCountedAnswersItemShape: Shape = {
  kinds: ['object'],
  required: ['type', 'count'],
  members: {
    type: { kinds: ['string'] },
    count: { kinds: ['integer'] },
  },
  closed: ['type', 'count'],
};

const graphStoreCasesEntityTypesCountedShape: Shape = {
  kinds: ['object'],
  required: ['read', 'answers'],
  members: {
    read: { enum: ['entityTypesCounted'] },
    answers: {
      kinds: ['array'],
      items: graphStoreCasesEntityTypesCountedAnswersItemShape,
    },
  },
  closed: ['read', 'answers'],
};

const graphStoreCasesReadsItemShape: Shape = {
  oneOf: [
    graphStoreCasesResourceReadShape,
    graphStoreCasesResourcesListedShape,
    graphStoreCasesAnnotationReadShape,
    graphStoreCasesAnnotationsOfResourceShape,
    graphStoreCasesReferencedByShape,
    graphStoreCasesConversationReadShape,
    graphStoreCasesConnectionsShape,
    graphStoreCasesEntityTypesCountedShape,
  ],
};

const graphStoreCasesCasesItemShape: Shape = {
  kinds: ['object'],
  required: ['why', 'writes', 'reads'],
  members: {
    why: { kinds: ['string'] },
    writes: { kinds: ['array'], items: graphStoreCasesWritesItemShape },
    reads: { kinds: ['array'], items: graphStoreCasesReadsItemShape },
  },
  closed: ['why', 'writes', 'reads'],
};

const graphStoreCasesTableShape: Shape = {
  kinds: ['object'],
  required: ['$comment', 'cases'],
  members: {
    $comment: { kinds: ['string'] },
    cases: { kinds: ['array'], items: graphStoreCasesCasesItemShape },
  },
  closed: ['$comment', 'cases'],
};

/** protocol/specs/src/graph/store-cases.json, read as its table's model. */
export function graphStoreCases(root: string): GraphStoreCasesTable {
  return printed<GraphStoreCasesTable>(
    root,
    'specs/src/graph/store-cases.json',
    graphStoreCasesTableShape,
  );
}

/** protocol/specs/src/identifiers/kinds.json, read as its table's model. */
export function identifiersKinds(
  root: string,
): components['schemas']['IdentifiersKinds'] {
  return printed<components['schemas']['IdentifiersKinds']>(
    root,
    'specs/src/identifiers/kinds.json',
    { ref: 'IdentifiersKinds' },
  );
}

export type IdentifiersLinkCasesKnowledgeBase = {
  kind: 'knowledge-base';
};

export type IdentifiersLinkCasesResource = {
  kind: 'resource';
  resourceId: string;
};

export type IdentifiersLinkCasesAnnotation = {
  kind: 'annotation';
  resourceId: string;
  annotationId: string;
};

export type IdentifiersLinkCasesVocabulary = {
  kind: 'vocabulary';
};

export type IdentifiersLinkCasesPrincipal = {
  kind: 'principal';
  principalDid: string;
};

export type IdentifiersLinkCasesConversation = {
  kind: 'conversation';
  conversationId: string;
};

export type IdentifiersLinkCasesNames =
  | IdentifiersLinkCasesKnowledgeBase
  | IdentifiersLinkCasesResource
  | IdentifiersLinkCasesAnnotation
  | IdentifiersLinkCasesVocabulary
  | IdentifiersLinkCasesPrincipal
  | IdentifiersLinkCasesConversation;

export type IdentifiersLinkCasesLinksItem = {
  why: string;
  link: string;
  knowledgeBase: string;
  names: IdentifiersLinkCasesNames;
};

export type IdentifiersLinkCasesSpellingsItem = {
  why: string;
  spelling: string;
  knowledgeBase: string;
  names: IdentifiersLinkCasesNames;
};

export type IdentifiersLinkCasesRefusedItem = {
  why: string;
  link: string;
};

export type IdentifiersLinkCasesTable = {
  $comment: string;
  links: IdentifiersLinkCasesLinksItem[];
  spellings: IdentifiersLinkCasesSpellingsItem[];
  refused: IdentifiersLinkCasesRefusedItem[];
};

const identifiersLinkCasesKnowledgeBaseShape: Shape = {
  kinds: ['object'],
  required: ['kind'],
  members: {
    kind: { enum: ['knowledge-base'] },
  },
  closed: ['kind'],
};

const identifiersLinkCasesResourceShape: Shape = {
  kinds: ['object'],
  required: ['kind', 'resourceId'],
  members: {
    kind: { enum: ['resource'] },
    resourceId: { kinds: ['string'] },
  },
  closed: ['kind', 'resourceId'],
};

const identifiersLinkCasesAnnotationShape: Shape = {
  kinds: ['object'],
  required: ['kind', 'resourceId', 'annotationId'],
  members: {
    kind: { enum: ['annotation'] },
    resourceId: { kinds: ['string'] },
    annotationId: { kinds: ['string'] },
  },
  closed: ['kind', 'resourceId', 'annotationId'],
};

const identifiersLinkCasesVocabularyShape: Shape = {
  kinds: ['object'],
  required: ['kind'],
  members: {
    kind: { enum: ['vocabulary'] },
  },
  closed: ['kind'],
};

const identifiersLinkCasesPrincipalShape: Shape = {
  kinds: ['object'],
  required: ['kind', 'principalDid'],
  members: {
    kind: { enum: ['principal'] },
    principalDid: { kinds: ['string'] },
  },
  closed: ['kind', 'principalDid'],
};

const identifiersLinkCasesConversationShape: Shape = {
  kinds: ['object'],
  required: ['kind', 'conversationId'],
  members: {
    kind: { enum: ['conversation'] },
    conversationId: { kinds: ['string'] },
  },
  closed: ['kind', 'conversationId'],
};

const identifiersLinkCasesNamesShape: Shape = {
  oneOf: [
    identifiersLinkCasesKnowledgeBaseShape,
    identifiersLinkCasesResourceShape,
    identifiersLinkCasesAnnotationShape,
    identifiersLinkCasesVocabularyShape,
    identifiersLinkCasesPrincipalShape,
    identifiersLinkCasesConversationShape,
  ],
};

const identifiersLinkCasesLinksItemShape: Shape = {
  kinds: ['object'],
  required: ['why', 'link', 'knowledgeBase', 'names'],
  members: {
    why: { kinds: ['string'] },
    link: { kinds: ['string'] },
    knowledgeBase: { kinds: ['string'] },
    names: identifiersLinkCasesNamesShape,
  },
  closed: ['why', 'link', 'knowledgeBase', 'names'],
};

const identifiersLinkCasesSpellingsItemShape: Shape = {
  kinds: ['object'],
  required: ['why', 'spelling', 'knowledgeBase', 'names'],
  members: {
    why: { kinds: ['string'] },
    spelling: { kinds: ['string'] },
    knowledgeBase: { kinds: ['string'] },
    names: identifiersLinkCasesNamesShape,
  },
  closed: ['why', 'spelling', 'knowledgeBase', 'names'],
};

const identifiersLinkCasesRefusedItemShape: Shape = {
  kinds: ['object'],
  required: ['why', 'link'],
  members: {
    why: { kinds: ['string'] },
    link: { kinds: ['string'] },
  },
  closed: ['why', 'link'],
};

const identifiersLinkCasesTableShape: Shape = {
  kinds: ['object'],
  required: ['$comment', 'links', 'spellings', 'refused'],
  members: {
    $comment: { kinds: ['string'] },
    links: { kinds: ['array'], items: identifiersLinkCasesLinksItemShape },
    spellings: {
      kinds: ['array'],
      items: identifiersLinkCasesSpellingsItemShape,
    },
    refused: { kinds: ['array'], items: identifiersLinkCasesRefusedItemShape },
  },
  closed: ['$comment', 'links', 'spellings', 'refused'],
};

/** protocol/specs/src/identifiers/link-cases.json, read as its table's model. */
export function identifiersLinkCases(root: string): IdentifiersLinkCasesTable {
  return printed<IdentifiersLinkCasesTable>(
    root,
    'specs/src/identifiers/link-cases.json',
    identifiersLinkCasesTableShape,
  );
}

export type InferenceDriverCasesInferenceProvider =
  | 'anthropic'
  | 'google'
  | 'llamacpp'
  | 'ollama'
  | 'openai'
  | 'together'
  | 'vllm';

export type InferenceDriverCasesProvidersValue = {
  keyHeader: string;
  keyValue: string;
  atOnce: number;
  checksYield: boolean;
  connectSeconds: number;
  limitsSeconds?: number;
};

export type InferenceDriverCasesModelsValue = {
  provider: InferenceDriverCasesInferenceProvider;
  contextTokens: number;
  maxInputTokens?: number;
  maxOutputTokens: number;
  acceptsTemperature?: boolean;
  holdsToSchema?: boolean;
  thinkingOff?: true;
  efforts?: string[];
  leastBudget?: number;
};

export type InferenceDriverCasesFailure = {
  row: string;
  says: string;
  raises?: string;
  status?: number;
  stopReason?: string;
};

export type InferenceDriverCasesUnmadeItem = {
  why: string;
  name: string;
  model: string;
  failure: InferenceDriverCasesFailure;
};

export type InferenceDriverCasesLimitsItem = {
  why: string;
  name: string;
  model: string;
  asked: string[];
  status?: number;
  answer?: Json;
  answerText?: string;
  limits?: Json;
  failure?: InferenceDriverCasesFailure;
  logged: string[];
};

export type InferenceDriverCasesService = 'worker' | 'librarian';

export type InferenceDriverCasesElements = {
  service: InferenceDriverCasesService;
  format: string;
};

export type InferenceDriverCasesRequestsItem = {
  why: string;
  name: string;
  model: string;
  prompt: string;
  maxTokens: number;
  temperature: number;
  elements?: InferenceDriverCasesElements;
  path?: string;
  body?: { [key: string]: Json };
  failure?: InferenceDriverCasesFailure;
};

export type InferenceDriverCasesAnswersItem = {
  why: string;
  name: string;
  model: string;
  structured: boolean;
  status?: number;
  answer?: Json;
  answerText?: string;
  text?: string;
  elements?: { [key: string]: Json }[];
  stopReason?: string;
  inputTokens?: number;
  outputTokens?: number;
  failure?: InferenceDriverCasesFailure;
  logged: string[];
};

export type InferenceDriverCasesItemAnswersItem = {
  status?: number;
  headers?: { [key: string]: string };
  dateIn?: number;
  body?: { [key: string]: Json };
};

export type InferenceDriverCasesAskingsItem = {
  why: string;
  name: string;
  provider?: InferenceDriverCasesInferenceProvider;
  answers: InferenceDriverCasesItemAnswersItem[];
  leastWaitsMs: number[];
  mostWaitsMs?: number[];
  fails?: string;
};

export type InferenceDriverCasesCountedItem = {
  why: string;
  name: string;
  providers: InferenceDriverCasesInferenceProvider[];
  structured: boolean;
  fails?: string;
  detail?: string;
  outcome?: string;
};

export type InferenceDriverCasesTable = {
  $comment: string;
  providers: Partial<
    Record<
      InferenceDriverCasesInferenceProvider,
      InferenceDriverCasesProvidersValue
    >
  >;
  models: { [key: string]: InferenceDriverCasesModelsValue };
  unmade: InferenceDriverCasesUnmadeItem[];
  limits: InferenceDriverCasesLimitsItem[];
  requests: InferenceDriverCasesRequestsItem[];
  answers: InferenceDriverCasesAnswersItem[];
  askings: InferenceDriverCasesAskingsItem[];
  counted: InferenceDriverCasesCountedItem[];
};

const inferenceDriverCasesInferenceProviderShape: Shape = {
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
};

const inferenceDriverCasesProvidersValueShape: Shape = {
  kinds: ['object'],
  required: [
    'keyHeader',
    'keyValue',
    'atOnce',
    'checksYield',
    'connectSeconds',
  ],
  members: {
    keyHeader: { kinds: ['string'] },
    keyValue: { kinds: ['string'] },
    atOnce: { kinds: ['integer'] },
    checksYield: { kinds: ['boolean'] },
    connectSeconds: { kinds: ['integer'] },
    limitsSeconds: { kinds: ['integer'] },
  },
  closed: [
    'keyHeader',
    'keyValue',
    'atOnce',
    'checksYield',
    'connectSeconds',
    'limitsSeconds',
  ],
};

const inferenceDriverCasesModelsValueShape: Shape = {
  kinds: ['object'],
  required: ['provider', 'contextTokens', 'maxOutputTokens'],
  members: {
    provider: inferenceDriverCasesInferenceProviderShape,
    contextTokens: { kinds: ['integer'] },
    maxInputTokens: { kinds: ['integer'] },
    maxOutputTokens: { kinds: ['integer'] },
    acceptsTemperature: { kinds: ['boolean'] },
    holdsToSchema: { kinds: ['boolean'] },
    thinkingOff: { enum: [true] },
    efforts: { kinds: ['array'], items: { kinds: ['string'] } },
    leastBudget: { kinds: ['integer'] },
  },
  closed: [
    'provider',
    'contextTokens',
    'maxInputTokens',
    'maxOutputTokens',
    'acceptsTemperature',
    'holdsToSchema',
    'thinkingOff',
    'efforts',
    'leastBudget',
  ],
};

const inferenceDriverCasesFailureShape: Shape = {
  kinds: ['object'],
  required: ['row', 'says'],
  members: {
    row: { kinds: ['string'] },
    says: { kinds: ['string'] },
    raises: { kinds: ['string'] },
    status: { kinds: ['integer'] },
    stopReason: { kinds: ['string'] },
  },
  closed: ['row', 'says', 'raises', 'status', 'stopReason'],
};

const inferenceDriverCasesUnmadeItemShape: Shape = {
  kinds: ['object'],
  required: ['why', 'name', 'model', 'failure'],
  members: {
    why: { kinds: ['string'] },
    name: { kinds: ['string'] },
    model: { kinds: ['string'] },
    failure: inferenceDriverCasesFailureShape,
  },
  closed: ['why', 'name', 'model', 'failure'],
};

const inferenceDriverCasesLimitsItemShape: Shape = {
  kinds: ['object'],
  required: ['why', 'name', 'model', 'asked', 'logged'],
  members: {
    why: { kinds: ['string'] },
    name: { kinds: ['string'] },
    model: { kinds: ['string'] },
    asked: { kinds: ['array'], items: { kinds: ['string'] } },
    status: { kinds: ['integer'] },
    answer: {},
    answerText: { kinds: ['string'] },
    limits: {},
    failure: inferenceDriverCasesFailureShape,
    logged: { kinds: ['array'], items: { kinds: ['string'] } },
  },
  closed: [
    'why',
    'name',
    'model',
    'asked',
    'status',
    'answer',
    'answerText',
    'limits',
    'failure',
    'logged',
  ],
};

const inferenceDriverCasesServiceShape: Shape = {
  kinds: ['string'],
  enum: ['worker', 'librarian'],
};

const inferenceDriverCasesElementsShape: Shape = {
  kinds: ['object'],
  required: ['service', 'format'],
  members: {
    service: inferenceDriverCasesServiceShape,
    format: { kinds: ['string'] },
  },
  closed: ['service', 'format'],
};

const inferenceDriverCasesRequestsItemShape: Shape = {
  kinds: ['object'],
  required: ['why', 'name', 'model', 'prompt', 'maxTokens', 'temperature'],
  members: {
    why: { kinds: ['string'] },
    name: { kinds: ['string'] },
    model: { kinds: ['string'] },
    prompt: { kinds: ['string'] },
    maxTokens: { kinds: ['integer'] },
    temperature: { kinds: ['number'] },
    elements: inferenceDriverCasesElementsShape,
    path: { kinds: ['string'] },
    body: { kinds: ['object'], values: {} },
    failure: inferenceDriverCasesFailureShape,
  },
  closed: [
    'why',
    'name',
    'model',
    'prompt',
    'maxTokens',
    'temperature',
    'elements',
    'path',
    'body',
    'failure',
  ],
};

const inferenceDriverCasesAnswersItemShape: Shape = {
  kinds: ['object'],
  required: ['why', 'name', 'model', 'structured', 'logged'],
  members: {
    why: { kinds: ['string'] },
    name: { kinds: ['string'] },
    model: { kinds: ['string'] },
    structured: { kinds: ['boolean'] },
    status: { kinds: ['integer'] },
    answer: {},
    answerText: { kinds: ['string'] },
    text: { kinds: ['string'] },
    elements: { kinds: ['array'], items: { kinds: ['object'], values: {} } },
    stopReason: { kinds: ['string'] },
    inputTokens: { kinds: ['integer'] },
    outputTokens: { kinds: ['integer'] },
    failure: inferenceDriverCasesFailureShape,
    logged: { kinds: ['array'], items: { kinds: ['string'] } },
  },
  closed: [
    'why',
    'name',
    'model',
    'structured',
    'status',
    'answer',
    'answerText',
    'text',
    'elements',
    'stopReason',
    'inputTokens',
    'outputTokens',
    'failure',
    'logged',
  ],
};

const inferenceDriverCasesItemAnswersItemShape: Shape = {
  kinds: ['object'],
  members: {
    status: { kinds: ['integer'] },
    headers: { kinds: ['object'], values: { kinds: ['string'] } },
    dateIn: { kinds: ['integer'] },
    body: { kinds: ['object'], values: {} },
  },
  closed: ['status', 'headers', 'dateIn', 'body'],
};

const inferenceDriverCasesAskingsItemShape: Shape = {
  kinds: ['object'],
  required: ['why', 'name', 'answers', 'leastWaitsMs'],
  members: {
    why: { kinds: ['string'] },
    name: { kinds: ['string'] },
    provider: inferenceDriverCasesInferenceProviderShape,
    answers: {
      kinds: ['array'],
      items: inferenceDriverCasesItemAnswersItemShape,
    },
    leastWaitsMs: { kinds: ['array'], items: { kinds: ['integer'] } },
    mostWaitsMs: { kinds: ['array'], items: { kinds: ['integer'] } },
    fails: { kinds: ['string'] },
  },
  closed: [
    'why',
    'name',
    'provider',
    'answers',
    'leastWaitsMs',
    'mostWaitsMs',
    'fails',
  ],
};

const inferenceDriverCasesCountedItemShape: Shape = {
  kinds: ['object'],
  required: ['why', 'name', 'providers', 'structured'],
  members: {
    why: { kinds: ['string'] },
    name: { kinds: ['string'] },
    providers: {
      kinds: ['array'],
      items: inferenceDriverCasesInferenceProviderShape,
    },
    structured: { kinds: ['boolean'] },
    fails: { kinds: ['string'] },
    detail: { kinds: ['string'] },
    outcome: { kinds: ['string'] },
  },
  closed: [
    'why',
    'name',
    'providers',
    'structured',
    'fails',
    'detail',
    'outcome',
  ],
};

const inferenceDriverCasesTableShape: Shape = {
  kinds: ['object'],
  required: [
    '$comment',
    'providers',
    'models',
    'unmade',
    'limits',
    'requests',
    'answers',
    'askings',
    'counted',
  ],
  members: {
    $comment: { kinds: ['string'] },
    providers: {
      kinds: ['object'],
      names: inferenceDriverCasesInferenceProviderShape,
      values: inferenceDriverCasesProvidersValueShape,
    },
    models: { kinds: ['object'], values: inferenceDriverCasesModelsValueShape },
    unmade: { kinds: ['array'], items: inferenceDriverCasesUnmadeItemShape },
    limits: { kinds: ['array'], items: inferenceDriverCasesLimitsItemShape },
    requests: {
      kinds: ['array'],
      items: inferenceDriverCasesRequestsItemShape,
    },
    answers: { kinds: ['array'], items: inferenceDriverCasesAnswersItemShape },
    askings: { kinds: ['array'], items: inferenceDriverCasesAskingsItemShape },
    counted: { kinds: ['array'], items: inferenceDriverCasesCountedItemShape },
  },
  closed: [
    '$comment',
    'providers',
    'models',
    'unmade',
    'limits',
    'requests',
    'answers',
    'askings',
    'counted',
  ],
};

/** protocol/specs/src/inference/driver-cases.json, read as its table's model. */
export function inferenceDriverCases(root: string): InferenceDriverCasesTable {
  return printed<InferenceDriverCasesTable>(
    root,
    'specs/src/inference/driver-cases.json',
    inferenceDriverCasesTableShape,
  );
}

const inferenceProviderKeysInferenceProviderShape: Shape = {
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
};

const inferenceProviderKeysKeyShape: Shape = {
  kinds: ['string'],
  enum: ['always', 'where-set', 'never'],
};

const inferenceProviderKeysProvidersValueShape: Shape = {
  kinds: ['object'],
  required: ['key', 'called'],
  members: {
    key: inferenceProviderKeysKeyShape,
    called: { kinds: ['string'] },
  },
  closed: ['key', 'called'],
};

const inferenceProviderKeysTableShape: Shape = {
  kinds: ['object'],
  required: ['$comment', 'providers'],
  members: {
    $comment: { kinds: ['string'] },
    providers: {
      kinds: ['object'],
      names: inferenceProviderKeysInferenceProviderShape,
      values: inferenceProviderKeysProvidersValueShape,
    },
  },
  closed: ['$comment', 'providers'],
};

/** protocol/specs/src/inference/provider-keys.json, read as its table's model. */
export function inferenceProviderKeys(
  root: string,
): tables['InferenceProviderKeys'] {
  return printed<tables['InferenceProviderKeys']>(
    root,
    'specs/src/inference/provider-keys.json',
    inferenceProviderKeysTableShape,
  );
}

const jobsBudgetsJobTypeShape: Shape = {
  kinds: ['string'],
  enum: ['mark', 'yield'],
};

const jobsBudgetsJobYieldShape: Shape = {
  kinds: ['string'],
  enum: ['resource', 'anchored-text'],
};

const jobsBudgetsBudgetsItemShape: Shape = {
  kinds: ['object'],
  required: ['jobType', 'maxRetries'],
  members: {
    jobType: jobsBudgetsJobTypeShape,
    yields: jobsBudgetsJobYieldShape,
    maxRetries: { kinds: ['integer'] },
  },
  closed: ['jobType', 'yields', 'maxRetries'],
};

const jobsBudgetsTableShape: Shape = {
  kinds: ['object'],
  required: ['$comment', 'budgets'],
  members: {
    $comment: { kinds: ['string'] },
    budgets: { kinds: ['array'], items: jobsBudgetsBudgetsItemShape },
  },
  closed: ['$comment', 'budgets'],
};

/** protocol/specs/src/jobs/budgets.json, read as its table's model. */
export function jobsBudgets(root: string): tables['JobsBudgets'] {
  return printed<tables['JobsBudgets']>(
    root,
    'specs/src/jobs/budgets.json',
    jobsBudgetsTableShape,
  );
}

export type JobsFilterCasesJobType = 'mark' | 'yield';

export type JobsFilterCasesMotivation =
  'assessing' | 'commenting' | 'highlighting' | 'linking' | 'tagging';

export type JobsFilterCasesJobYield = 'resource' | 'anchored-text';

export type JobsFilterCasesParams = {
  motivation?: JobsFilterCasesMotivation;
  yields?: JobsFilterCasesJobYield;
  mediaType?: 'application/pdf';
  schemaId?: string;
  categories?: string[];
  title?: string;
  storageUri?: string;
  outputMediaType?: string;
  tone?: string;
  language?: string;
  entityTypes?: string[];
  resourceId?: string;
};

export type JobsFilterCasesJob = {
  jobType: JobsFilterCasesJobType;
  params: JobsFilterCasesParams;
};

export type JobsFilterCasesCasesItem = {
  why: string;
  filter: Json;
  job: JobsFilterCasesJob;
  matches: boolean;
};

export type JobsFilterCasesTable = {
  $comment: string;
  cases: JobsFilterCasesCasesItem[];
};

const jobsFilterCasesJobTypeShape: Shape = {
  kinds: ['string'],
  enum: ['mark', 'yield'],
};

const jobsFilterCasesMotivationShape: Shape = {
  kinds: ['string'],
  enum: ['assessing', 'commenting', 'highlighting', 'linking', 'tagging'],
};

const jobsFilterCasesJobYieldShape: Shape = {
  kinds: ['string'],
  enum: ['resource', 'anchored-text'],
};

const jobsFilterCasesParamsShape: Shape = {
  kinds: ['object'],
  members: {
    motivation: jobsFilterCasesMotivationShape,
    yields: jobsFilterCasesJobYieldShape,
    mediaType: { enum: ['application/pdf'] },
    schemaId: { kinds: ['string'] },
    categories: { kinds: ['array'], items: { kinds: ['string'] } },
    title: { kinds: ['string'] },
    storageUri: { kinds: ['string'] },
    outputMediaType: { kinds: ['string'] },
    tone: { kinds: ['string'] },
    language: { kinds: ['string'] },
    entityTypes: { kinds: ['array'], items: { kinds: ['string'] } },
    resourceId: { kinds: ['string'] },
  },
  closed: [
    'motivation',
    'yields',
    'mediaType',
    'schemaId',
    'categories',
    'title',
    'storageUri',
    'outputMediaType',
    'tone',
    'language',
    'entityTypes',
    'resourceId',
  ],
};

const jobsFilterCasesJobShape: Shape = {
  kinds: ['object'],
  required: ['jobType', 'params'],
  members: {
    jobType: jobsFilterCasesJobTypeShape,
    params: jobsFilterCasesParamsShape,
  },
  closed: ['jobType', 'params'],
};

const jobsFilterCasesCasesItemShape: Shape = {
  kinds: ['object'],
  required: ['why', 'filter', 'job', 'matches'],
  members: {
    why: { kinds: ['string'] },
    filter: {},
    job: jobsFilterCasesJobShape,
    matches: { kinds: ['boolean'] },
  },
  closed: ['why', 'filter', 'job', 'matches'],
};

const jobsFilterCasesTableShape: Shape = {
  kinds: ['object'],
  required: ['$comment', 'cases'],
  members: {
    $comment: { kinds: ['string'] },
    cases: { kinds: ['array'], items: jobsFilterCasesCasesItemShape },
  },
  closed: ['$comment', 'cases'],
};

/** protocol/specs/src/jobs/filter-cases.json, read as its table's model. */
export function jobsFilterCases(root: string): JobsFilterCasesTable {
  return printed<JobsFilterCasesTable>(
    root,
    'specs/src/jobs/filter-cases.json',
    jobsFilterCasesTableShape,
  );
}

export type JobsIdCasesCasesItem = {
  why: string;
  requester: string;
  resourceId: string;
  key: string;
  id: string;
};

export type JobsIdCasesTable = {
  $comment: string;
  cases: JobsIdCasesCasesItem[];
};

const jobsIdCasesCasesItemShape: Shape = {
  kinds: ['object'],
  required: ['why', 'requester', 'resourceId', 'key', 'id'],
  members: {
    why: { kinds: ['string'] },
    requester: { kinds: ['string'] },
    resourceId: { kinds: ['string'] },
    key: { kinds: ['string'] },
    id: { kinds: ['string'] },
  },
  closed: ['why', 'requester', 'resourceId', 'key', 'id'],
};

const jobsIdCasesTableShape: Shape = {
  kinds: ['object'],
  required: ['$comment', 'cases'],
  members: {
    $comment: { kinds: ['string'] },
    cases: { kinds: ['array'], items: jobsIdCasesCasesItemShape },
  },
  closed: ['$comment', 'cases'],
};

/** protocol/specs/src/jobs/id-cases.json, read as its table's model. */
export function jobsIdCases(root: string): JobsIdCasesTable {
  return printed<JobsIdCasesTable>(
    root,
    'specs/src/jobs/id-cases.json',
    jobsIdCasesTableShape,
  );
}

export type JobsRetryCasesFailureClass =
  'transient' | 'deterministic' | 'withheld';

export type JobsRetryCasesCasesItem = {
  why: string;
  retryCount: number;
  maxRetries: number;
  failureClass?: JobsRetryCasesFailureClass;
  stopAsked?: true;
  resourceMade?: true;
  retries: boolean;
};

export type JobsRetryCasesTable = {
  $comment: string;
  cases: JobsRetryCasesCasesItem[];
};

const jobsRetryCasesFailureClassShape: Shape = {
  kinds: ['string'],
  enum: ['transient', 'deterministic', 'withheld'],
};

const jobsRetryCasesCasesItemShape: Shape = {
  kinds: ['object'],
  required: ['why', 'retryCount', 'maxRetries', 'retries'],
  members: {
    why: { kinds: ['string'] },
    retryCount: { kinds: ['integer'] },
    maxRetries: { kinds: ['integer'] },
    failureClass: jobsRetryCasesFailureClassShape,
    stopAsked: { enum: [true] },
    resourceMade: { enum: [true] },
    retries: { kinds: ['boolean'] },
  },
  closed: [
    'why',
    'retryCount',
    'maxRetries',
    'failureClass',
    'stopAsked',
    'resourceMade',
    'retries',
  ],
};

const jobsRetryCasesTableShape: Shape = {
  kinds: ['object'],
  required: ['$comment', 'cases'],
  members: {
    $comment: { kinds: ['string'] },
    cases: { kinds: ['array'], items: jobsRetryCasesCasesItemShape },
  },
  closed: ['$comment', 'cases'],
};

/** protocol/specs/src/jobs/retry-cases.json, read as its table's model. */
export function jobsRetryCases(root: string): JobsRetryCasesTable {
  return printed<JobsRetryCasesTable>(
    root,
    'specs/src/jobs/retry-cases.json',
    jobsRetryCasesTableShape,
  );
}

const jobsStorageStreamShape: Shape = {
  kinds: ['object'],
  required: ['name', 'subjectRoot'],
  members: {
    name: { kinds: ['string'] },
    subjectRoot: { kinds: ['string'] },
  },
  closed: ['name', 'subjectRoot'],
};

const jobsStorageConsumerShape: Shape = {
  kinds: ['object'],
  required: ['durableName', 'maxAckPending'],
  members: {
    durableName: { kinds: ['string'] },
    maxAckPending: { kinds: ['integer'] },
  },
  closed: ['durableName', 'maxAckPending'],
};

const jobsStorageBucketShape: Shape = {
  kinds: ['object'],
  required: ['name', 'record'],
  members: {
    name: { kinds: ['string'] },
    record: { kinds: ['string'] },
  },
  closed: ['name', 'record'],
};

const jobsStorageWorkersShape: Shape = {
  kinds: ['object'],
  required: ['name', 'record'],
  members: {
    name: { kinds: ['string'] },
    record: { kinds: ['string'] },
  },
  closed: ['name', 'record'],
};

const jobsStorageTableShape: Shape = {
  kinds: ['object'],
  required: ['$comment', 'stream', 'consumer', 'bucket', 'workers'],
  members: {
    $comment: { kinds: ['string'] },
    stream: jobsStorageStreamShape,
    consumer: jobsStorageConsumerShape,
    bucket: jobsStorageBucketShape,
    workers: jobsStorageWorkersShape,
  },
  closed: ['$comment', 'stream', 'consumer', 'bucket', 'workers'],
};

/** protocol/specs/src/jobs/storage.json, read as its table's model. */
export function jobsStorage(root: string): tables['JobsStorage'] {
  return printed<tables['JobsStorage']>(
    root,
    'specs/src/jobs/storage.json',
    jobsStorageTableShape,
  );
}

export type JobsTurnCasesJobType = 'mark' | 'yield';

export type JobsTurnCasesJobYield = 'resource' | 'anchored-text';

export type JobsTurnCasesStatus =
  'pending' | 'running' | 'complete' | 'failed' | 'cancelled';

export type JobsTurnCasesAskedOf = 'claimant' | 'another';

export type JobsTurnCasesQueueItem = {
  id: string;
  jobType: JobsTurnCasesJobType;
  yields?: JobsTurnCasesJobYield;
  resourceId: string;
  status: JobsTurnCasesStatus;
  created: string;
  rule?: true;
  askedOf?: JobsTurnCasesAskedOf;
  byHand?: true;
  makes?: string;
  replaces?: true;
  stopAsked?: true;
};

export type JobsTurnCasesCasesItem = {
  why: string;
  queue: JobsTurnCasesQueueItem[];
  turns: string[];
};

export type JobsTurnCasesTable = {
  $comment: string;
  cases: JobsTurnCasesCasesItem[];
};

const jobsTurnCasesJobTypeShape: Shape = {
  kinds: ['string'],
  enum: ['mark', 'yield'],
};

const jobsTurnCasesJobYieldShape: Shape = {
  kinds: ['string'],
  enum: ['resource', 'anchored-text'],
};

const jobsTurnCasesStatusShape: Shape = {
  kinds: ['string'],
  enum: ['pending', 'running', 'complete', 'failed', 'cancelled'],
};

const jobsTurnCasesAskedOfShape: Shape = {
  kinds: ['string'],
  enum: ['claimant', 'another'],
};

const jobsTurnCasesQueueItemShape: Shape = {
  kinds: ['object'],
  required: ['id', 'jobType', 'resourceId', 'status', 'created'],
  members: {
    id: { kinds: ['string'] },
    jobType: jobsTurnCasesJobTypeShape,
    yields: jobsTurnCasesJobYieldShape,
    resourceId: { kinds: ['string'] },
    status: jobsTurnCasesStatusShape,
    created: { kinds: ['string'] },
    rule: { enum: [true] },
    askedOf: jobsTurnCasesAskedOfShape,
    byHand: { enum: [true] },
    makes: { kinds: ['string'] },
    replaces: { enum: [true] },
    stopAsked: { enum: [true] },
  },
  closed: [
    'id',
    'jobType',
    'yields',
    'resourceId',
    'status',
    'created',
    'rule',
    'askedOf',
    'byHand',
    'makes',
    'replaces',
    'stopAsked',
  ],
};

const jobsTurnCasesCasesItemShape: Shape = {
  kinds: ['object'],
  required: ['why', 'queue', 'turns'],
  members: {
    why: { kinds: ['string'] },
    queue: { kinds: ['array'], items: jobsTurnCasesQueueItemShape },
    turns: { kinds: ['array'], items: { kinds: ['string'] } },
  },
  closed: ['why', 'queue', 'turns'],
};

const jobsTurnCasesTableShape: Shape = {
  kinds: ['object'],
  required: ['$comment', 'cases'],
  members: {
    $comment: { kinds: ['string'] },
    cases: { kinds: ['array'], items: jobsTurnCasesCasesItemShape },
  },
  closed: ['$comment', 'cases'],
};

/** protocol/specs/src/jobs/turn-cases.json, read as its table's model. */
export function jobsTurnCases(root: string): JobsTurnCasesTable {
  return printed<JobsTurnCasesTable>(
    root,
    'specs/src/jobs/turn-cases.json',
    jobsTurnCasesTableShape,
  );
}

export type JsonBinaryCasesCasesItem = {
  why: string;
  text: string;
  bytes: string | null;
};

export type JsonBinaryCasesTable = {
  $comment: string;
  cases: JsonBinaryCasesCasesItem[];
};

const jsonBinaryCasesCasesItemShape: Shape = {
  kinds: ['object'],
  required: ['why', 'text', 'bytes'],
  members: {
    why: { kinds: ['string'] },
    text: { kinds: ['string'] },
    bytes: { oneOf: [{ kinds: ['string'] }, { kinds: ['null'] }] },
  },
  closed: ['why', 'text', 'bytes'],
};

const jsonBinaryCasesTableShape: Shape = {
  kinds: ['object'],
  required: ['$comment', 'cases'],
  members: {
    $comment: { kinds: ['string'] },
    cases: { kinds: ['array'], items: jsonBinaryCasesCasesItemShape },
  },
  closed: ['$comment', 'cases'],
};

/** protocol/specs/src/json/binary-cases.json, read as its table's model. */
export function jsonBinaryCases(root: string): JsonBinaryCasesTable {
  return printed<JsonBinaryCasesTable>(
    root,
    'specs/src/json/binary-cases.json',
    jsonBinaryCasesTableShape,
  );
}

export type JsonNumberCasesCasesItem = {
  why: string;
  read: string;
  written: string;
};

export type JsonNumberCasesTable = {
  $comment: string;
  cases: JsonNumberCasesCasesItem[];
};

const jsonNumberCasesCasesItemShape: Shape = {
  kinds: ['object'],
  required: ['why', 'read', 'written'],
  members: {
    why: { kinds: ['string'] },
    read: { kinds: ['string'] },
    written: { kinds: ['string'] },
  },
  closed: ['why', 'read', 'written'],
};

const jsonNumberCasesTableShape: Shape = {
  kinds: ['object'],
  required: ['$comment', 'cases'],
  members: {
    $comment: { kinds: ['string'] },
    cases: { kinds: ['array'], items: jsonNumberCasesCasesItemShape },
  },
  closed: ['$comment', 'cases'],
};

/** protocol/specs/src/json/number-cases.json, read as its table's model. */
export function jsonNumberCases(root: string): JsonNumberCasesTable {
  return printed<JsonNumberCasesTable>(
    root,
    'specs/src/json/number-cases.json',
    jsonNumberCasesTableShape,
  );
}

export type KbIdentityCasesCasesItem = {
  why: string;
  dir: string;
  config: string | null;
  refused: boolean;
  name: string | null;
  domain: string | null;
  did: string | null;
  resource: string | null;
};

export type KbIdentityCasesTable = {
  $comment: string;
  cases: KbIdentityCasesCasesItem[];
};

const kbIdentityCasesCasesItemShape: Shape = {
  kinds: ['object'],
  required: [
    'why',
    'dir',
    'config',
    'refused',
    'name',
    'domain',
    'did',
    'resource',
  ],
  members: {
    why: { kinds: ['string'] },
    dir: { kinds: ['string'] },
    config: { oneOf: [{ kinds: ['string'] }, { kinds: ['null'] }] },
    refused: { kinds: ['boolean'] },
    name: { oneOf: [{ kinds: ['string'] }, { kinds: ['null'] }] },
    domain: { oneOf: [{ kinds: ['string'] }, { kinds: ['null'] }] },
    did: { oneOf: [{ kinds: ['string'] }, { kinds: ['null'] }] },
    resource: { oneOf: [{ kinds: ['string'] }, { kinds: ['null'] }] },
  },
  closed: [
    'why',
    'dir',
    'config',
    'refused',
    'name',
    'domain',
    'did',
    'resource',
  ],
};

const kbIdentityCasesTableShape: Shape = {
  kinds: ['object'],
  required: ['$comment', 'cases'],
  members: {
    $comment: { kinds: ['string'] },
    cases: { kinds: ['array'], items: kbIdentityCasesCasesItemShape },
  },
  closed: ['$comment', 'cases'],
};

/** protocol/specs/src/kb-identity/cases.json, read as its table's model. */
export function kbIdentityCases(root: string): KbIdentityCasesTable {
  return printed<KbIdentityCasesTable>(
    root,
    'specs/src/kb-identity/cases.json',
    kbIdentityCasesTableShape,
  );
}

const librarianAnswerFormatsFormatsItemShape: Shape = {
  kinds: ['object'],
  required: ['name', 'about', 'element'],
  members: {
    name: { kinds: ['string'] },
    about: { kinds: ['string'] },
    element: { kinds: ['object', 'boolean'] },
  },
  closed: ['name', 'about', 'element'],
};

const librarianAnswerFormatsTableShape: Shape = {
  kinds: ['object'],
  required: ['$comment', 'formats'],
  members: {
    $comment: { kinds: ['string'] },
    formats: {
      kinds: ['array'],
      items: librarianAnswerFormatsFormatsItemShape,
    },
  },
  closed: ['$comment', 'formats'],
};

/** protocol/specs/src/librarian/answer-formats.json, read as its table's model. */
export function librarianAnswerFormats(
  root: string,
): tables['LibrarianAnswerFormats'] {
  return printed<tables['LibrarianAnswerFormats']>(
    root,
    'specs/src/librarian/answer-formats.json',
    librarianAnswerFormatsTableShape,
  );
}

export type LibrarianDeriveViewsCasesGraphConnection = {
  resourceId: string;
  resourceName: string;
  entityTypes: string[];
  bidirectional: boolean;
};

export type LibrarianDeriveViewsCasesGraphCiter = {
  resourceId: string;
  resourceName: string;
};

export type LibrarianDeriveViewsCasesKnowledgeGraphViews = {
  connections: LibrarianDeriveViewsCasesGraphConnection[];
  citedBy: LibrarianDeriveViewsCasesGraphCiter[];
  citedByCount: number;
  siblingEntityTypes: string[];
};

export type LibrarianDeriveViewsCasesCasesItem = {
  why: string;
  graph: Json;
  resource: string;
  annotation?: string;
  views: LibrarianDeriveViewsCasesKnowledgeGraphViews;
};

export type LibrarianDeriveViewsCasesTable = {
  $comment: string;
  cases: LibrarianDeriveViewsCasesCasesItem[];
};

const librarianDeriveViewsCasesGraphConnectionShape: Shape = {
  kinds: ['object'],
  required: ['resourceId', 'resourceName', 'entityTypes', 'bidirectional'],
  members: {
    resourceId: { kinds: ['string'] },
    resourceName: { kinds: ['string'] },
    entityTypes: { kinds: ['array'], items: { kinds: ['string'] } },
    bidirectional: { kinds: ['boolean'] },
  },
  closed: ['resourceId', 'resourceName', 'entityTypes', 'bidirectional'],
};

const librarianDeriveViewsCasesGraphCiterShape: Shape = {
  kinds: ['object'],
  required: ['resourceId', 'resourceName'],
  members: {
    resourceId: { kinds: ['string'] },
    resourceName: { kinds: ['string'] },
  },
  closed: ['resourceId', 'resourceName'],
};

const librarianDeriveViewsCasesKnowledgeGraphViewsShape: Shape = {
  kinds: ['object'],
  required: ['connections', 'citedBy', 'citedByCount', 'siblingEntityTypes'],
  members: {
    connections: {
      kinds: ['array'],
      items: librarianDeriveViewsCasesGraphConnectionShape,
    },
    citedBy: {
      kinds: ['array'],
      items: librarianDeriveViewsCasesGraphCiterShape,
    },
    citedByCount: { kinds: ['integer'] },
    siblingEntityTypes: { kinds: ['array'], items: { kinds: ['string'] } },
  },
  closed: ['connections', 'citedBy', 'citedByCount', 'siblingEntityTypes'],
};

const librarianDeriveViewsCasesCasesItemShape: Shape = {
  kinds: ['object'],
  required: ['why', 'graph', 'resource', 'views'],
  members: {
    why: { kinds: ['string'] },
    graph: {},
    resource: { kinds: ['string'] },
    annotation: { kinds: ['string'] },
    views: librarianDeriveViewsCasesKnowledgeGraphViewsShape,
  },
  closed: ['why', 'graph', 'resource', 'annotation', 'views'],
};

const librarianDeriveViewsCasesTableShape: Shape = {
  kinds: ['object'],
  required: ['$comment', 'cases'],
  members: {
    $comment: { kinds: ['string'] },
    cases: { kinds: ['array'], items: librarianDeriveViewsCasesCasesItemShape },
  },
  closed: ['$comment', 'cases'],
};

/** protocol/specs/src/librarian/derive-views-cases.json, read as its table's model. */
export function librarianDeriveViewsCases(
  root: string,
): LibrarianDeriveViewsCasesTable {
  return printed<LibrarianDeriveViewsCasesTable>(
    root,
    'specs/src/librarian/derive-views-cases.json',
    librarianDeriveViewsCasesTableShape,
  );
}

const librarianFollowedTableShape: Shape = {
  kinds: ['object'],
  required: ['$comment', 'signals'],
  members: {
    $comment: { kinds: ['string'] },
    signals: { kinds: ['array'], items: { kinds: ['string'] } },
  },
  closed: ['$comment', 'signals'],
};

/** protocol/specs/src/librarian/followed.json, read as its table's model. */
export function librarianFollowed(root: string): tables['LibrarianFollowed'] {
  return printed<tables['LibrarianFollowed']>(
    root,
    'specs/src/librarian/followed.json',
    librarianFollowedTableShape,
  );
}

export type LibrarianKnowledgeGraphCasesConnectionsItem = {
  resource: Json;
  bidirectional: boolean;
};

export type LibrarianKnowledgeGraphCasesFurtherValue = {
  connections: LibrarianKnowledgeGraphCasesConnectionsItem[];
  referencedBy: Json[];
};

export type LibrarianKnowledgeGraphCasesGraph = {
  resource: (Json | null)[];
  connections: LibrarianKnowledgeGraphCasesConnectionsItem[];
  referencedBy: Json[];
  annotations: Json[];
  further?: { [key: string]: LibrarianKnowledgeGraphCasesFurtherValue };
};

export type LibrarianKnowledgeGraphCasesResourceAnnotations = {
  resourceId: string;
  annotations: Json[];
  version: number;
  updatedAt: string;
};

export type LibrarianKnowledgeGraphCasesResourceView = {
  resource: Json;
  annotations: LibrarianKnowledgeGraphCasesResourceAnnotations;
  lastSequence: number;
};

export type LibrarianKnowledgeGraphCasesAnswers = {
  why: string;
  resource: string;
  depth?: number;
  graph: LibrarianKnowledgeGraphCasesGraph;
  views: { [key: string]: LibrarianKnowledgeGraphCasesResourceView };
  applied: boolean;
  waited: number;
  knowledgeGraph: Json;
};

export type LibrarianKnowledgeGraphCasesFailsFails = 'unknown' | 'behind';

export type LibrarianKnowledgeGraphCasesFails = {
  why: string;
  resource: string;
  depth?: number;
  graph: LibrarianKnowledgeGraphCasesGraph;
  views: { [key: string]: LibrarianKnowledgeGraphCasesResourceView };
  applied: boolean;
  waited: number;
  fails: LibrarianKnowledgeGraphCasesFailsFails;
};

export type LibrarianKnowledgeGraphCasesCasesItem =
  LibrarianKnowledgeGraphCasesAnswers | LibrarianKnowledgeGraphCasesFails;

export type LibrarianKnowledgeGraphCasesTable = {
  $comment: string;
  cases: LibrarianKnowledgeGraphCasesCasesItem[];
};

const librarianKnowledgeGraphCasesConnectionsItemShape: Shape = {
  kinds: ['object'],
  required: ['resource', 'bidirectional'],
  members: {
    resource: {},
    bidirectional: { kinds: ['boolean'] },
  },
  closed: ['resource', 'bidirectional'],
};

const librarianKnowledgeGraphCasesFurtherValueShape: Shape = {
  kinds: ['object'],
  required: ['connections', 'referencedBy'],
  members: {
    connections: {
      kinds: ['array'],
      items: librarianKnowledgeGraphCasesConnectionsItemShape,
    },
    referencedBy: { kinds: ['array'], items: {} },
  },
  closed: ['connections', 'referencedBy'],
};

const librarianKnowledgeGraphCasesGraphShape: Shape = {
  kinds: ['object'],
  required: ['resource', 'connections', 'referencedBy', 'annotations'],
  members: {
    resource: { kinds: ['array'], items: { oneOf: [{}, { kinds: ['null'] }] } },
    connections: {
      kinds: ['array'],
      items: librarianKnowledgeGraphCasesConnectionsItemShape,
    },
    referencedBy: { kinds: ['array'], items: {} },
    annotations: { kinds: ['array'], items: {} },
    further: {
      kinds: ['object'],
      values: librarianKnowledgeGraphCasesFurtherValueShape,
    },
  },
  closed: ['resource', 'connections', 'referencedBy', 'annotations', 'further'],
};

const librarianKnowledgeGraphCasesResourceAnnotationsShape: Shape = {
  kinds: ['object'],
  required: ['resourceId', 'annotations', 'version', 'updatedAt'],
  members: {
    resourceId: { kinds: ['string'] },
    annotations: { kinds: ['array'], items: {} },
    version: { kinds: ['integer'] },
    updatedAt: { kinds: ['string'] },
  },
  closed: ['resourceId', 'annotations', 'version', 'updatedAt'],
};

const librarianKnowledgeGraphCasesResourceViewShape: Shape = {
  kinds: ['object'],
  required: ['resource', 'annotations', 'lastSequence'],
  members: {
    resource: {},
    annotations: librarianKnowledgeGraphCasesResourceAnnotationsShape,
    lastSequence: { kinds: ['integer'] },
  },
  closed: ['resource', 'annotations', 'lastSequence'],
};

const librarianKnowledgeGraphCasesAnswersShape: Shape = {
  kinds: ['object'],
  required: [
    'why',
    'resource',
    'graph',
    'views',
    'applied',
    'waited',
    'knowledgeGraph',
  ],
  members: {
    why: { kinds: ['string'] },
    resource: { kinds: ['string'] },
    depth: { kinds: ['integer'] },
    graph: librarianKnowledgeGraphCasesGraphShape,
    views: {
      kinds: ['object'],
      values: librarianKnowledgeGraphCasesResourceViewShape,
    },
    applied: { kinds: ['boolean'] },
    waited: { kinds: ['integer'] },
    knowledgeGraph: {},
  },
  closed: [
    'why',
    'resource',
    'depth',
    'graph',
    'views',
    'applied',
    'waited',
    'knowledgeGraph',
  ],
};

const librarianKnowledgeGraphCasesFailsFailsShape: Shape = {
  kinds: ['string'],
  enum: ['unknown', 'behind'],
};

const librarianKnowledgeGraphCasesFailsShape: Shape = {
  kinds: ['object'],
  required: ['why', 'resource', 'graph', 'views', 'applied', 'waited', 'fails'],
  members: {
    why: { kinds: ['string'] },
    resource: { kinds: ['string'] },
    depth: { kinds: ['integer'] },
    graph: librarianKnowledgeGraphCasesGraphShape,
    views: {
      kinds: ['object'],
      values: librarianKnowledgeGraphCasesResourceViewShape,
    },
    applied: { kinds: ['boolean'] },
    waited: { kinds: ['integer'] },
    fails: librarianKnowledgeGraphCasesFailsFailsShape,
  },
  closed: [
    'why',
    'resource',
    'depth',
    'graph',
    'views',
    'applied',
    'waited',
    'fails',
  ],
};

const librarianKnowledgeGraphCasesCasesItemShape: Shape = {
  oneOf: [
    librarianKnowledgeGraphCasesAnswersShape,
    librarianKnowledgeGraphCasesFailsShape,
  ],
};

const librarianKnowledgeGraphCasesTableShape: Shape = {
  kinds: ['object'],
  required: ['$comment', 'cases'],
  members: {
    $comment: { kinds: ['string'] },
    cases: {
      kinds: ['array'],
      items: librarianKnowledgeGraphCasesCasesItemShape,
    },
  },
  closed: ['$comment', 'cases'],
};

/** protocol/specs/src/librarian/knowledge-graph-cases.json, read as its table's model. */
export function librarianKnowledgeGraphCases(
  root: string,
): LibrarianKnowledgeGraphCasesTable {
  return printed<LibrarianKnowledgeGraphCasesTable>(
    root,
    'specs/src/librarian/knowledge-graph-cases.json',
    librarianKnowledgeGraphCasesTableShape,
  );
}

const librarianMessagesOwnBootRefusalShape: Shape = {
  kinds: ['object'],
  required: ['name', 'situation', 'refusal'],
  members: {
    name: { kinds: ['string'] },
    situation: { kinds: ['string'] },
    refusal: { kinds: ['string'] },
  },
  closed: ['name', 'situation', 'refusal'],
};

const librarianMessagesSharedBootRefusalShape: Shape = {
  kinds: ['object'],
  required: ['name', 'situation', 'bootRefusal'],
  members: {
    name: { kinds: ['string'] },
    situation: { kinds: ['string'] },
    bootRefusal: { kinds: ['string'] },
  },
  closed: ['name', 'situation', 'bootRefusal'],
};

const librarianMessagesWorkerMessagesBootItemShape: Shape = {
  oneOf: [
    librarianMessagesOwnBootRefusalShape,
    librarianMessagesSharedBootRefusalShape,
  ],
};

const librarianMessagesArchivistMessagesUnsentItemShape: Shape = {
  kinds: ['object'],
  required: ['name', 'situation', 'message'],
  members: {
    name: { kinds: ['string'] },
    situation: { kinds: ['string'] },
    message: { kinds: ['string'] },
  },
  closed: ['name', 'situation', 'message'],
};

const librarianMessagesLogLevelShape: Shape = {
  kinds: ['string'],
  enum: ['error', 'warn', 'info', 'http', 'debug'],
};

const librarianMessagesSmelterMessagesLoggedItemShape: Shape = {
  kinds: ['object'],
  required: ['name', 'level', 'situation', 'message', 'fields', 'carries'],
  members: {
    name: { kinds: ['string'] },
    level: librarianMessagesLogLevelShape,
    situation: { kinds: ['string'] },
    message: { kinds: ['string'] },
    fields: { kinds: ['object'], values: { kinds: ['string'] } },
    carries: { kinds: ['array'], items: { kinds: ['string'] } },
  },
  closed: ['name', 'level', 'situation', 'message', 'fields', 'carries'],
};

const librarianMessagesTableShape: Shape = {
  kinds: ['object'],
  required: ['$comment', 'boot', 'failures', 'logged'],
  members: {
    $comment: { kinds: ['string'] },
    boot: {
      kinds: ['array'],
      items: librarianMessagesWorkerMessagesBootItemShape,
    },
    failures: {
      kinds: ['array'],
      items: librarianMessagesArchivistMessagesUnsentItemShape,
    },
    logged: {
      kinds: ['array'],
      items: librarianMessagesSmelterMessagesLoggedItemShape,
    },
  },
  closed: ['$comment', 'boot', 'failures', 'logged'],
};

/** protocol/specs/src/librarian/messages.json, read as its table's model. */
export function librarianMessages(root: string): tables['LibrarianMessages'] {
  return printed<tables['LibrarianMessages']>(
    root,
    'specs/src/librarian/messages.json',
    librarianMessagesTableShape,
  );
}

const librarianPlacesTableShape: Shape = {
  kinds: ['object'],
  required: ['$comment', 'requests', 'atOnce', 'waiting'],
  members: {
    $comment: { kinds: ['string'] },
    requests: { kinds: ['array'], items: { kinds: ['string'] } },
    atOnce: { kinds: ['integer'] },
    waiting: { kinds: ['integer'] },
  },
  closed: ['$comment', 'requests', 'atOnce', 'waiting'],
};

/** protocol/specs/src/librarian/places.json, read as its table's model. */
export function librarianPlaces(root: string): tables['LibrarianPlaces'] {
  return printed<tables['LibrarianPlaces']>(
    root,
    'specs/src/librarian/places.json',
    librarianPlacesTableShape,
  );
}

export type LibrarianPromptCasesElements = {
  score: Json;
  'reference-suggestions': Json;
};

export type LibrarianPromptCasesMotivation =
  'assessing' | 'commenting' | 'highlighting' | 'linking' | 'tagging';

export type LibrarianPromptCasesCandidatesItem = {
  id: string;
  name: string;
  entityTypes: string[];
};

export type LibrarianPromptCasesFrom = {
  selected?: string;
  hint?: string;
  motivation: LibrarianPromptCasesMotivation;
  source: string;
  body?: string;
  entityTypes: string[];
  connected: string[];
  relationship?: string;
  candidates: LibrarianPromptCasesCandidatesItem[];
};

export type LibrarianPromptCasesObject = {
  repeat: string;
  times: number;
};

export type LibrarianPromptCasesTextItem = string | LibrarianPromptCasesObject;

export type LibrarianPromptCasesText = string | LibrarianPromptCasesTextItem[];

export type LibrarianPromptCasesScore = {
  why: string;
  prompt: 'score';
  from: LibrarianPromptCasesFrom;
  text: LibrarianPromptCasesText;
  maxTokens: number;
  temperature: number;
};

export type LibrarianPromptCasesRelationshipFrom = {
  passage: string;
  connected: string[];
  citedBy: string[];
  siblingEntityTypes: string[];
  entityTypes: string[];
};

export type LibrarianPromptCasesRelationship = {
  why: string;
  prompt: 'relationship';
  from: LibrarianPromptCasesRelationshipFrom;
  text: LibrarianPromptCasesText;
  maxTokens: number;
  temperature: number;
};

export type LibrarianPromptCasesResourceSummaryFrom = {
  name: string;
  content: LibrarianPromptCasesText;
  entityTypes: string[];
};

export type LibrarianPromptCasesResourceSummary = {
  why: string;
  prompt: 'resource-summary';
  from: LibrarianPromptCasesResourceSummaryFrom;
  text: LibrarianPromptCasesText;
  maxTokens: number;
  temperature: number;
};

export type LibrarianPromptCasesReferenceSuggestionsFrom = {
  title: string;
  entityType?: string;
  stub?: LibrarianPromptCasesText;
};

export type LibrarianPromptCasesReferenceSuggestions = {
  why: string;
  prompt: 'reference-suggestions';
  from: LibrarianPromptCasesReferenceSuggestionsFrom;
  text: LibrarianPromptCasesText;
  maxTokens: number;
  temperature: number;
};

export type LibrarianPromptCasesAnnotationSummaryFrom = {
  resource: string;
  before: LibrarianPromptCasesText;
  selected: string;
  after: LibrarianPromptCasesText;
  entityTypes: string[];
};

export type LibrarianPromptCasesAnnotationSummary = {
  why: string;
  prompt: 'annotation-summary';
  from: LibrarianPromptCasesAnnotationSummaryFrom;
  text: LibrarianPromptCasesText;
  maxTokens: number;
  temperature: number;
};

export type LibrarianPromptCasesCasesItem =
  | LibrarianPromptCasesScore
  | LibrarianPromptCasesRelationship
  | LibrarianPromptCasesResourceSummary
  | LibrarianPromptCasesReferenceSuggestions
  | LibrarianPromptCasesAnnotationSummary;

export type LibrarianPromptCasesTable = {
  $comment: string;
  elements: LibrarianPromptCasesElements;
  cases: LibrarianPromptCasesCasesItem[];
};

const librarianPromptCasesElementsShape: Shape = {
  kinds: ['object'],
  required: ['score', 'reference-suggestions'],
  members: {
    score: { kinds: ['object', 'boolean'] },
    'reference-suggestions': { kinds: ['object', 'boolean'] },
  },
  closed: ['score', 'reference-suggestions'],
};

const librarianPromptCasesMotivationShape: Shape = {
  kinds: ['string'],
  enum: ['assessing', 'commenting', 'highlighting', 'linking', 'tagging'],
};

const librarianPromptCasesCandidatesItemShape: Shape = {
  kinds: ['object'],
  required: ['id', 'name', 'entityTypes'],
  members: {
    id: { kinds: ['string'] },
    name: { kinds: ['string'] },
    entityTypes: { kinds: ['array'], items: { kinds: ['string'] } },
  },
  closed: ['id', 'name', 'entityTypes'],
};

const librarianPromptCasesFromShape: Shape = {
  kinds: ['object'],
  required: ['motivation', 'source', 'entityTypes', 'connected', 'candidates'],
  members: {
    selected: { kinds: ['string'] },
    hint: { kinds: ['string'] },
    motivation: librarianPromptCasesMotivationShape,
    source: { kinds: ['string'] },
    body: { kinds: ['string'] },
    entityTypes: { kinds: ['array'], items: { kinds: ['string'] } },
    connected: { kinds: ['array'], items: { kinds: ['string'] } },
    relationship: { kinds: ['string'] },
    candidates: {
      kinds: ['array'],
      items: librarianPromptCasesCandidatesItemShape,
    },
  },
  closed: [
    'selected',
    'hint',
    'motivation',
    'source',
    'body',
    'entityTypes',
    'connected',
    'relationship',
    'candidates',
  ],
};

const librarianPromptCasesObjectShape: Shape = {
  kinds: ['object'],
  required: ['repeat', 'times'],
  members: {
    repeat: { kinds: ['string'] },
    times: { kinds: ['integer'] },
  },
  closed: ['repeat', 'times'],
};

const librarianPromptCasesTextItemShape: Shape = {
  oneOf: [{ kinds: ['string'] }, librarianPromptCasesObjectShape],
};

const librarianPromptCasesTextShape: Shape = {
  oneOf: [
    { kinds: ['string'] },
    { kinds: ['array'], items: librarianPromptCasesTextItemShape },
  ],
};

const librarianPromptCasesScoreShape: Shape = {
  kinds: ['object'],
  required: ['why', 'prompt', 'from', 'text', 'maxTokens', 'temperature'],
  members: {
    why: { kinds: ['string'] },
    prompt: { enum: ['score'] },
    from: librarianPromptCasesFromShape,
    text: librarianPromptCasesTextShape,
    maxTokens: { kinds: ['integer'] },
    temperature: { kinds: ['number'] },
  },
  closed: ['why', 'prompt', 'from', 'text', 'maxTokens', 'temperature'],
};

const librarianPromptCasesRelationshipFromShape: Shape = {
  kinds: ['object'],
  required: [
    'passage',
    'connected',
    'citedBy',
    'siblingEntityTypes',
    'entityTypes',
  ],
  members: {
    passage: { kinds: ['string'] },
    connected: { kinds: ['array'], items: { kinds: ['string'] } },
    citedBy: { kinds: ['array'], items: { kinds: ['string'] } },
    siblingEntityTypes: { kinds: ['array'], items: { kinds: ['string'] } },
    entityTypes: { kinds: ['array'], items: { kinds: ['string'] } },
  },
  closed: [
    'passage',
    'connected',
    'citedBy',
    'siblingEntityTypes',
    'entityTypes',
  ],
};

const librarianPromptCasesRelationshipShape: Shape = {
  kinds: ['object'],
  required: ['why', 'prompt', 'from', 'text', 'maxTokens', 'temperature'],
  members: {
    why: { kinds: ['string'] },
    prompt: { enum: ['relationship'] },
    from: librarianPromptCasesRelationshipFromShape,
    text: librarianPromptCasesTextShape,
    maxTokens: { kinds: ['integer'] },
    temperature: { kinds: ['number'] },
  },
  closed: ['why', 'prompt', 'from', 'text', 'maxTokens', 'temperature'],
};

const librarianPromptCasesResourceSummaryFromShape: Shape = {
  kinds: ['object'],
  required: ['name', 'content', 'entityTypes'],
  members: {
    name: { kinds: ['string'] },
    content: librarianPromptCasesTextShape,
    entityTypes: { kinds: ['array'], items: { kinds: ['string'] } },
  },
  closed: ['name', 'content', 'entityTypes'],
};

const librarianPromptCasesResourceSummaryShape: Shape = {
  kinds: ['object'],
  required: ['why', 'prompt', 'from', 'text', 'maxTokens', 'temperature'],
  members: {
    why: { kinds: ['string'] },
    prompt: { enum: ['resource-summary'] },
    from: librarianPromptCasesResourceSummaryFromShape,
    text: librarianPromptCasesTextShape,
    maxTokens: { kinds: ['integer'] },
    temperature: { kinds: ['number'] },
  },
  closed: ['why', 'prompt', 'from', 'text', 'maxTokens', 'temperature'],
};

const librarianPromptCasesReferenceSuggestionsFromShape: Shape = {
  kinds: ['object'],
  required: ['title'],
  members: {
    title: { kinds: ['string'] },
    entityType: { kinds: ['string'] },
    stub: librarianPromptCasesTextShape,
  },
  closed: ['title', 'entityType', 'stub'],
};

const librarianPromptCasesReferenceSuggestionsShape: Shape = {
  kinds: ['object'],
  required: ['why', 'prompt', 'from', 'text', 'maxTokens', 'temperature'],
  members: {
    why: { kinds: ['string'] },
    prompt: { enum: ['reference-suggestions'] },
    from: librarianPromptCasesReferenceSuggestionsFromShape,
    text: librarianPromptCasesTextShape,
    maxTokens: { kinds: ['integer'] },
    temperature: { kinds: ['number'] },
  },
  closed: ['why', 'prompt', 'from', 'text', 'maxTokens', 'temperature'],
};

const librarianPromptCasesAnnotationSummaryFromShape: Shape = {
  kinds: ['object'],
  required: ['resource', 'before', 'selected', 'after', 'entityTypes'],
  members: {
    resource: { kinds: ['string'] },
    before: librarianPromptCasesTextShape,
    selected: { kinds: ['string'] },
    after: librarianPromptCasesTextShape,
    entityTypes: { kinds: ['array'], items: { kinds: ['string'] } },
  },
  closed: ['resource', 'before', 'selected', 'after', 'entityTypes'],
};

const librarianPromptCasesAnnotationSummaryShape: Shape = {
  kinds: ['object'],
  required: ['why', 'prompt', 'from', 'text', 'maxTokens', 'temperature'],
  members: {
    why: { kinds: ['string'] },
    prompt: { enum: ['annotation-summary'] },
    from: librarianPromptCasesAnnotationSummaryFromShape,
    text: librarianPromptCasesTextShape,
    maxTokens: { kinds: ['integer'] },
    temperature: { kinds: ['number'] },
  },
  closed: ['why', 'prompt', 'from', 'text', 'maxTokens', 'temperature'],
};

const librarianPromptCasesCasesItemShape: Shape = {
  oneOf: [
    librarianPromptCasesScoreShape,
    librarianPromptCasesRelationshipShape,
    librarianPromptCasesResourceSummaryShape,
    librarianPromptCasesReferenceSuggestionsShape,
    librarianPromptCasesAnnotationSummaryShape,
  ],
};

const librarianPromptCasesTableShape: Shape = {
  kinds: ['object'],
  required: ['$comment', 'elements', 'cases'],
  members: {
    $comment: { kinds: ['string'] },
    elements: librarianPromptCasesElementsShape,
    cases: { kinds: ['array'], items: librarianPromptCasesCasesItemShape },
  },
  closed: ['$comment', 'elements', 'cases'],
};

/** protocol/specs/src/librarian/prompt-cases.json, read as its table's model. */
export function librarianPromptCases(root: string): LibrarianPromptCasesTable {
  return printed<LibrarianPromptCasesTable>(
    root,
    'specs/src/librarian/prompt-cases.json',
    librarianPromptCasesTableShape,
  );
}

export type LibrarianReplyCasesScoresItem = {
  candidate: number;
  score: number;
};

export type LibrarianReplyCasesScores = {
  why: string;
  reader: 'scores';
  elements: Json[];
  candidates: number;
  scores: LibrarianReplyCasesScoresItem[];
};

export type LibrarianReplyCasesSuggestions = {
  why: string;
  reader: 'suggestions';
  elements: Json[];
  suggestions: string[] | null;
};

export type LibrarianReplyCasesCasesItem =
  LibrarianReplyCasesScores | LibrarianReplyCasesSuggestions;

export type LibrarianReplyCasesTable = {
  $comment: string;
  cases: LibrarianReplyCasesCasesItem[];
};

const librarianReplyCasesScoresItemShape: Shape = {
  kinds: ['object'],
  required: ['candidate', 'score'],
  members: {
    candidate: { kinds: ['integer'] },
    score: { kinds: ['number'] },
  },
  closed: ['candidate', 'score'],
};

const librarianReplyCasesScoresShape: Shape = {
  kinds: ['object'],
  required: ['why', 'reader', 'elements', 'candidates', 'scores'],
  members: {
    why: { kinds: ['string'] },
    reader: { enum: ['scores'] },
    elements: { kinds: ['array'], items: {} },
    candidates: { kinds: ['integer'] },
    scores: { kinds: ['array'], items: librarianReplyCasesScoresItemShape },
  },
  closed: ['why', 'reader', 'elements', 'candidates', 'scores'],
};

const librarianReplyCasesSuggestionsShape: Shape = {
  kinds: ['object'],
  required: ['why', 'reader', 'elements', 'suggestions'],
  members: {
    why: { kinds: ['string'] },
    reader: { enum: ['suggestions'] },
    elements: { kinds: ['array'], items: {} },
    suggestions: {
      oneOf: [
        { kinds: ['array'], items: { kinds: ['string'] } },
        { kinds: ['null'] },
      ],
    },
  },
  closed: ['why', 'reader', 'elements', 'suggestions'],
};

const librarianReplyCasesCasesItemShape: Shape = {
  oneOf: [librarianReplyCasesScoresShape, librarianReplyCasesSuggestionsShape],
};

const librarianReplyCasesTableShape: Shape = {
  kinds: ['object'],
  required: ['$comment', 'cases'],
  members: {
    $comment: { kinds: ['string'] },
    cases: { kinds: ['array'], items: librarianReplyCasesCasesItemShape },
  },
  closed: ['$comment', 'cases'],
};

/** protocol/specs/src/librarian/reply-cases.json, read as its table's model. */
export function librarianReplyCases(root: string): LibrarianReplyCasesTable {
  return printed<LibrarianReplyCasesTable>(
    root,
    'specs/src/librarian/reply-cases.json',
    librarianReplyCasesTableShape,
  );
}

export type LibrarianScoreCasesObject = {
  fails: string;
};

export type LibrarianScoreCasesByName = string[] | LibrarianScoreCasesObject;

export type LibrarianScoreCasesByIdValue = 'held' | 'absent' | 'fails';

export type LibrarianScoreCasesGraph = {
  byName?: LibrarianScoreCasesByName;
  byEntityType?: string[];
  byId?: { [key: string]: LibrarianScoreCasesByIdValue };
};

export type LibrarianScoreCasesHitsItem = {
  resourceId: string;
  score: number;
};

export type LibrarianScoreCasesHits = {
  hits: LibrarianScoreCasesHitsItem[];
};

export type LibrarianScoreCasesFails = {
  fails: true;
};

export type LibrarianScoreCasesVectors =
  LibrarianScoreCasesHits | LibrarianScoreCasesFails;

export type LibrarianScoreCasesViewsValue = 'held' | 'absent';

export type LibrarianScoreCasesLibrarianPromptScore = {
  candidate: number;
  score: number;
};

export type LibrarianScoreCasesAnswers = {
  shown: string[];
  answers: LibrarianScoreCasesLibrarianPromptScore[];
};

export type LibrarianScoreCasesModelFails = {
  shown: string[];
  fails: true;
};

export type LibrarianScoreCasesModel =
  LibrarianScoreCasesAnswers | LibrarianScoreCasesModelFails;

export type LibrarianScoreCasesResultsItem = {
  id: string;
  score: number;
  matchReason: string;
};

export type LibrarianScoreCasesResults = {
  why: string;
  now: string;
  request: Json;
  resources: Json[];
  graph: LibrarianScoreCasesGraph;
  vectors?: LibrarianScoreCasesVectors;
  term: string;
  views?: { [key: string]: LibrarianScoreCasesViewsValue };
  model?: LibrarianScoreCasesModel;
  results: LibrarianScoreCasesResultsItem[];
};

export type LibrarianScoreCasesFailed = {
  why: string;
  now: string;
  request: Json;
  resources: Json[];
  graph: LibrarianScoreCasesGraph;
  vectors?: LibrarianScoreCasesVectors;
  failed: string;
};

export type LibrarianScoreCasesCasesItem =
  LibrarianScoreCasesResults | LibrarianScoreCasesFailed;

export type LibrarianScoreCasesTable = {
  $comment: string;
  cases: LibrarianScoreCasesCasesItem[];
};

const librarianScoreCasesObjectShape: Shape = {
  kinds: ['object'],
  required: ['fails'],
  members: {
    fails: { kinds: ['string'] },
  },
  closed: ['fails'],
};

const librarianScoreCasesByNameShape: Shape = {
  oneOf: [
    { kinds: ['array'], items: { kinds: ['string'] } },
    librarianScoreCasesObjectShape,
  ],
};

const librarianScoreCasesByIdValueShape: Shape = {
  kinds: ['string'],
  enum: ['held', 'absent', 'fails'],
};

const librarianScoreCasesGraphShape: Shape = {
  kinds: ['object'],
  members: {
    byName: librarianScoreCasesByNameShape,
    byEntityType: { kinds: ['array'], items: { kinds: ['string'] } },
    byId: { kinds: ['object'], values: librarianScoreCasesByIdValueShape },
  },
  closed: ['byName', 'byEntityType', 'byId'],
};

const librarianScoreCasesHitsItemShape: Shape = {
  kinds: ['object'],
  required: ['resourceId', 'score'],
  members: {
    resourceId: { kinds: ['string'] },
    score: { kinds: ['number'] },
  },
  closed: ['resourceId', 'score'],
};

const librarianScoreCasesHitsShape: Shape = {
  kinds: ['object'],
  required: ['hits'],
  members: {
    hits: { kinds: ['array'], items: librarianScoreCasesHitsItemShape },
  },
  closed: ['hits'],
};

const librarianScoreCasesFailsShape: Shape = {
  kinds: ['object'],
  required: ['fails'],
  members: {
    fails: { enum: [true] },
  },
  closed: ['fails'],
};

const librarianScoreCasesVectorsShape: Shape = {
  oneOf: [librarianScoreCasesHitsShape, librarianScoreCasesFailsShape],
};

const librarianScoreCasesViewsValueShape: Shape = {
  kinds: ['string'],
  enum: ['held', 'absent'],
};

const librarianScoreCasesLibrarianPromptScoreShape: Shape = {
  kinds: ['object'],
  required: ['candidate', 'score'],
  members: {
    candidate: { kinds: ['number'] },
    score: { kinds: ['number'] },
  },
  closed: ['candidate', 'score'],
};

const librarianScoreCasesAnswersShape: Shape = {
  kinds: ['object'],
  required: ['shown', 'answers'],
  members: {
    shown: { kinds: ['array'], items: { kinds: ['string'] } },
    answers: {
      kinds: ['array'],
      items: librarianScoreCasesLibrarianPromptScoreShape,
    },
  },
  closed: ['shown', 'answers'],
};

const librarianScoreCasesModelFailsShape: Shape = {
  kinds: ['object'],
  required: ['shown', 'fails'],
  members: {
    shown: { kinds: ['array'], items: { kinds: ['string'] } },
    fails: { enum: [true] },
  },
  closed: ['shown', 'fails'],
};

const librarianScoreCasesModelShape: Shape = {
  oneOf: [librarianScoreCasesAnswersShape, librarianScoreCasesModelFailsShape],
};

const librarianScoreCasesResultsItemShape: Shape = {
  kinds: ['object'],
  required: ['id', 'score', 'matchReason'],
  members: {
    id: { kinds: ['string'] },
    score: { kinds: ['number'] },
    matchReason: { kinds: ['string'] },
  },
  closed: ['id', 'score', 'matchReason'],
};

const librarianScoreCasesResultsShape: Shape = {
  kinds: ['object'],
  required: ['why', 'now', 'request', 'resources', 'graph', 'term', 'results'],
  members: {
    why: { kinds: ['string'] },
    now: { kinds: ['string'] },
    request: {},
    resources: { kinds: ['array'], items: {} },
    graph: librarianScoreCasesGraphShape,
    vectors: librarianScoreCasesVectorsShape,
    term: { kinds: ['string'] },
    views: { kinds: ['object'], values: librarianScoreCasesViewsValueShape },
    model: librarianScoreCasesModelShape,
    results: { kinds: ['array'], items: librarianScoreCasesResultsItemShape },
  },
  closed: [
    'why',
    'now',
    'request',
    'resources',
    'graph',
    'vectors',
    'term',
    'views',
    'model',
    'results',
  ],
};

const librarianScoreCasesFailedShape: Shape = {
  kinds: ['object'],
  required: ['why', 'now', 'request', 'resources', 'graph', 'failed'],
  members: {
    why: { kinds: ['string'] },
    now: { kinds: ['string'] },
    request: {},
    resources: { kinds: ['array'], items: {} },
    graph: librarianScoreCasesGraphShape,
    vectors: librarianScoreCasesVectorsShape,
    failed: { kinds: ['string'] },
  },
  closed: ['why', 'now', 'request', 'resources', 'graph', 'vectors', 'failed'],
};

const librarianScoreCasesCasesItemShape: Shape = {
  oneOf: [librarianScoreCasesResultsShape, librarianScoreCasesFailedShape],
};

const librarianScoreCasesTableShape: Shape = {
  kinds: ['object'],
  required: ['$comment', 'cases'],
  members: {
    $comment: { kinds: ['string'] },
    cases: { kinds: ['array'], items: librarianScoreCasesCasesItemShape },
  },
  closed: ['$comment', 'cases'],
};

/** protocol/specs/src/librarian/score-cases.json, read as its table's model. */
export function librarianScoreCases(root: string): LibrarianScoreCasesTable {
  return printed<LibrarianScoreCasesTable>(
    root,
    'specs/src/librarian/score-cases.json',
    librarianScoreCasesTableShape,
  );
}

export type LibrarianSearchCasesMatchResourcesResponseMatchKind =
  'lexical' | 'semantic';

export type LibrarianSearchCasesPagePage = {
  resources: Json[];
  total: number;
  matchKind: LibrarianSearchCasesMatchResourcesResponseMatchKind;
};

export type LibrarianSearchCasesAsked = {
  search: string;
  offset: number;
  limit: number;
  archived?: boolean;
  entityTypes?: string[];
};

export type LibrarianSearchCasesAnswersAnswers = {
  resources: Json[];
  total: number;
};

export type LibrarianSearchCasesAnswers = {
  asked: LibrarianSearchCasesAsked;
  answers: LibrarianSearchCasesAnswersAnswers;
};

export type LibrarianSearchCasesFails = {
  asked: LibrarianSearchCasesAsked;
  fails: true;
};

export type LibrarianSearchCasesGraph =
  LibrarianSearchCasesAnswers | LibrarianSearchCasesFails;

export type LibrarianSearchCasesEmbeddingAnswers = {
  asked: string;
  answers: number[];
};

export type LibrarianSearchCasesEmbeddingFails = {
  asked: string;
  fails: true;
};

export type LibrarianSearchCasesEmbedding =
  LibrarianSearchCasesEmbeddingAnswers | LibrarianSearchCasesEmbeddingFails;

export type LibrarianSearchCasesIndexAnswersAsked = {
  embedding: number[];
  limit: number;
  entityTypes?: string[];
};

export type LibrarianSearchCasesAnswersItem = {
  id: string;
  resourceId: string;
  score: number;
  text: string;
};

export type LibrarianSearchCasesIndexAnswers = {
  asked: LibrarianSearchCasesIndexAnswersAsked;
  answers: LibrarianSearchCasesAnswersItem[];
};

export type LibrarianSearchCasesIndexFails = {
  asked: LibrarianSearchCasesIndexAnswersAsked;
  fails: true;
};

export type LibrarianSearchCasesIndex =
  LibrarianSearchCasesIndexAnswers | LibrarianSearchCasesIndexFails;

export type LibrarianSearchCasesItemGraphAnswers = {
  answers: Json | null;
};

export type LibrarianSearchCasesItemGraphFails = {
  fails: true;
};

export type LibrarianSearchCasesItemGraph =
  LibrarianSearchCasesItemGraphAnswers | LibrarianSearchCasesItemGraphFails;

export type LibrarianSearchCasesResourceAnnotations = {
  resourceId: string;
  annotations: Json[];
  version: number;
  updatedAt: string;
};

export type LibrarianSearchCasesResourceView = {
  resource: Json;
  annotations: LibrarianSearchCasesResourceAnnotations;
  lastSequence: number;
};

export type LibrarianSearchCasesViewAnswers = {
  answers: LibrarianSearchCasesResourceView | null;
};

export type LibrarianSearchCasesViewFails = {
  fails: true;
};

export type LibrarianSearchCasesView =
  LibrarianSearchCasesViewAnswers | LibrarianSearchCasesViewFails;

export type LibrarianSearchCasesHydratedItem = {
  resource: string;
  graph: LibrarianSearchCasesItemGraph;
  view?: LibrarianSearchCasesView;
};

export type LibrarianSearchCasesPage = {
  filters: Json;
  semanticFloor: number;
  page: LibrarianSearchCasesPagePage;
  graph?: LibrarianSearchCasesGraph;
  embedding?: LibrarianSearchCasesEmbedding;
  index?: LibrarianSearchCasesIndex;
  hydrated?: LibrarianSearchCasesHydratedItem[];
};

export type LibrarianSearchCasesSearchSearchFails = {
  filters: Json;
  semanticFloor: number;
  graph?: LibrarianSearchCasesGraph;
  embedding?: LibrarianSearchCasesEmbedding;
  index?: LibrarianSearchCasesIndex;
  hydrated?: LibrarianSearchCasesHydratedItem[];
  fails: true;
};

export type LibrarianSearchCasesSearchSearch =
  LibrarianSearchCasesPage | LibrarianSearchCasesSearchSearchFails;

export type LibrarianSearchCasesSearch = {
  why: string;
  search: LibrarianSearchCasesSearchSearch;
};

export type LibrarianSearchCasesServedValueAnswers = {
  text: string;
  contentType: string;
};

export type LibrarianSearchCasesServedValueFails = {
  fails: true;
};

export type LibrarianSearchCasesServedValue =
  LibrarianSearchCasesServedValueAnswers | LibrarianSearchCasesServedValueFails;

export type LibrarianSearchCasesPreviewPreview = {
  resources: Json[];
  served: { [key: string]: LibrarianSearchCasesServedValue };
  previews: (string | null)[];
};

export type LibrarianSearchCasesPreview = {
  why: string;
  preview: LibrarianSearchCasesPreviewPreview;
};

export type LibrarianSearchCasesCasesItem =
  LibrarianSearchCasesSearch | LibrarianSearchCasesPreview;

export type LibrarianSearchCasesTable = {
  $comment: string;
  cases: LibrarianSearchCasesCasesItem[];
};

const librarianSearchCasesMatchResourcesResponseMatchKindShape: Shape = {
  kinds: ['string'],
  enum: ['lexical', 'semantic'],
};

const librarianSearchCasesPagePageShape: Shape = {
  kinds: ['object'],
  required: ['resources', 'total', 'matchKind'],
  members: {
    resources: { kinds: ['array'], items: {} },
    total: { kinds: ['integer'] },
    matchKind: librarianSearchCasesMatchResourcesResponseMatchKindShape,
  },
  closed: ['resources', 'total', 'matchKind'],
};

const librarianSearchCasesAskedShape: Shape = {
  kinds: ['object'],
  required: ['search', 'offset', 'limit'],
  members: {
    search: { kinds: ['string'] },
    offset: { kinds: ['integer'] },
    limit: { kinds: ['integer'] },
    archived: { kinds: ['boolean'] },
    entityTypes: { kinds: ['array'], items: { kinds: ['string'] } },
  },
  closed: ['search', 'offset', 'limit', 'archived', 'entityTypes'],
};

const librarianSearchCasesAnswersAnswersShape: Shape = {
  kinds: ['object'],
  required: ['resources', 'total'],
  members: {
    resources: { kinds: ['array'], items: {} },
    total: { kinds: ['integer'] },
  },
  closed: ['resources', 'total'],
};

const librarianSearchCasesAnswersShape: Shape = {
  kinds: ['object'],
  required: ['asked', 'answers'],
  members: {
    asked: librarianSearchCasesAskedShape,
    answers: librarianSearchCasesAnswersAnswersShape,
  },
  closed: ['asked', 'answers'],
};

const librarianSearchCasesFailsShape: Shape = {
  kinds: ['object'],
  required: ['asked', 'fails'],
  members: {
    asked: librarianSearchCasesAskedShape,
    fails: { enum: [true] },
  },
  closed: ['asked', 'fails'],
};

const librarianSearchCasesGraphShape: Shape = {
  oneOf: [librarianSearchCasesAnswersShape, librarianSearchCasesFailsShape],
};

const librarianSearchCasesEmbeddingAnswersShape: Shape = {
  kinds: ['object'],
  required: ['asked', 'answers'],
  members: {
    asked: { kinds: ['string'] },
    answers: { kinds: ['array'], items: { kinds: ['number'] } },
  },
  closed: ['asked', 'answers'],
};

const librarianSearchCasesEmbeddingFailsShape: Shape = {
  kinds: ['object'],
  required: ['asked', 'fails'],
  members: {
    asked: { kinds: ['string'] },
    fails: { enum: [true] },
  },
  closed: ['asked', 'fails'],
};

const librarianSearchCasesEmbeddingShape: Shape = {
  oneOf: [
    librarianSearchCasesEmbeddingAnswersShape,
    librarianSearchCasesEmbeddingFailsShape,
  ],
};

const librarianSearchCasesIndexAnswersAskedShape: Shape = {
  kinds: ['object'],
  required: ['embedding', 'limit'],
  members: {
    embedding: { kinds: ['array'], items: { kinds: ['number'] } },
    limit: { kinds: ['integer'] },
    entityTypes: { kinds: ['array'], items: { kinds: ['string'] } },
  },
  closed: ['embedding', 'limit', 'entityTypes'],
};

const librarianSearchCasesAnswersItemShape: Shape = {
  kinds: ['object'],
  required: ['id', 'resourceId', 'score', 'text'],
  members: {
    id: { kinds: ['string'] },
    resourceId: { kinds: ['string'] },
    score: { kinds: ['number'] },
    text: { kinds: ['string'] },
  },
  closed: ['id', 'resourceId', 'score', 'text'],
};

const librarianSearchCasesIndexAnswersShape: Shape = {
  kinds: ['object'],
  required: ['asked', 'answers'],
  members: {
    asked: librarianSearchCasesIndexAnswersAskedShape,
    answers: { kinds: ['array'], items: librarianSearchCasesAnswersItemShape },
  },
  closed: ['asked', 'answers'],
};

const librarianSearchCasesIndexFailsShape: Shape = {
  kinds: ['object'],
  required: ['asked', 'fails'],
  members: {
    asked: librarianSearchCasesIndexAnswersAskedShape,
    fails: { enum: [true] },
  },
  closed: ['asked', 'fails'],
};

const librarianSearchCasesIndexShape: Shape = {
  oneOf: [
    librarianSearchCasesIndexAnswersShape,
    librarianSearchCasesIndexFailsShape,
  ],
};

const librarianSearchCasesItemGraphAnswersShape: Shape = {
  kinds: ['object'],
  required: ['answers'],
  members: {
    answers: { oneOf: [{}, { kinds: ['null'] }] },
  },
  closed: ['answers'],
};

const librarianSearchCasesItemGraphFailsShape: Shape = {
  kinds: ['object'],
  required: ['fails'],
  members: {
    fails: { enum: [true] },
  },
  closed: ['fails'],
};

const librarianSearchCasesItemGraphShape: Shape = {
  oneOf: [
    librarianSearchCasesItemGraphAnswersShape,
    librarianSearchCasesItemGraphFailsShape,
  ],
};

const librarianSearchCasesResourceAnnotationsShape: Shape = {
  kinds: ['object'],
  required: ['resourceId', 'annotations', 'version', 'updatedAt'],
  members: {
    resourceId: { kinds: ['string'] },
    annotations: { kinds: ['array'], items: {} },
    version: { kinds: ['integer'] },
    updatedAt: { kinds: ['string'] },
  },
  closed: ['resourceId', 'annotations', 'version', 'updatedAt'],
};

const librarianSearchCasesResourceViewShape: Shape = {
  kinds: ['object'],
  required: ['resource', 'annotations', 'lastSequence'],
  members: {
    resource: {},
    annotations: librarianSearchCasesResourceAnnotationsShape,
    lastSequence: { kinds: ['integer'] },
  },
  closed: ['resource', 'annotations', 'lastSequence'],
};

const librarianSearchCasesViewAnswersShape: Shape = {
  kinds: ['object'],
  required: ['answers'],
  members: {
    answers: {
      oneOf: [librarianSearchCasesResourceViewShape, { kinds: ['null'] }],
    },
  },
  closed: ['answers'],
};

const librarianSearchCasesViewFailsShape: Shape = {
  kinds: ['object'],
  required: ['fails'],
  members: {
    fails: { enum: [true] },
  },
  closed: ['fails'],
};

const librarianSearchCasesViewShape: Shape = {
  oneOf: [
    librarianSearchCasesViewAnswersShape,
    librarianSearchCasesViewFailsShape,
  ],
};

const librarianSearchCasesHydratedItemShape: Shape = {
  kinds: ['object'],
  required: ['resource', 'graph'],
  members: {
    resource: { kinds: ['string'] },
    graph: librarianSearchCasesItemGraphShape,
    view: librarianSearchCasesViewShape,
  },
  closed: ['resource', 'graph', 'view'],
};

const librarianSearchCasesPageShape: Shape = {
  kinds: ['object'],
  required: ['filters', 'semanticFloor', 'page'],
  members: {
    filters: {},
    semanticFloor: { kinds: ['number'] },
    page: librarianSearchCasesPagePageShape,
    graph: librarianSearchCasesGraphShape,
    embedding: librarianSearchCasesEmbeddingShape,
    index: librarianSearchCasesIndexShape,
    hydrated: {
      kinds: ['array'],
      items: librarianSearchCasesHydratedItemShape,
    },
  },
  closed: [
    'filters',
    'semanticFloor',
    'page',
    'graph',
    'embedding',
    'index',
    'hydrated',
  ],
};

const librarianSearchCasesSearchSearchFailsShape: Shape = {
  kinds: ['object'],
  required: ['filters', 'semanticFloor', 'fails'],
  members: {
    filters: {},
    semanticFloor: { kinds: ['number'] },
    graph: librarianSearchCasesGraphShape,
    embedding: librarianSearchCasesEmbeddingShape,
    index: librarianSearchCasesIndexShape,
    hydrated: {
      kinds: ['array'],
      items: librarianSearchCasesHydratedItemShape,
    },
    fails: { enum: [true] },
  },
  closed: [
    'filters',
    'semanticFloor',
    'graph',
    'embedding',
    'index',
    'hydrated',
    'fails',
  ],
};

const librarianSearchCasesSearchSearchShape: Shape = {
  oneOf: [
    librarianSearchCasesPageShape,
    librarianSearchCasesSearchSearchFailsShape,
  ],
};

const librarianSearchCasesSearchShape: Shape = {
  kinds: ['object'],
  required: ['why', 'search'],
  members: {
    why: { kinds: ['string'] },
    search: librarianSearchCasesSearchSearchShape,
  },
  closed: ['why', 'search'],
};

const librarianSearchCasesServedValueAnswersShape: Shape = {
  kinds: ['object'],
  required: ['text', 'contentType'],
  members: {
    text: { kinds: ['string'] },
    contentType: { kinds: ['string'] },
  },
  closed: ['text', 'contentType'],
};

const librarianSearchCasesServedValueFailsShape: Shape = {
  kinds: ['object'],
  required: ['fails'],
  members: {
    fails: { enum: [true] },
  },
  closed: ['fails'],
};

const librarianSearchCasesServedValueShape: Shape = {
  oneOf: [
    librarianSearchCasesServedValueAnswersShape,
    librarianSearchCasesServedValueFailsShape,
  ],
};

const librarianSearchCasesPreviewPreviewShape: Shape = {
  kinds: ['object'],
  required: ['resources', 'served', 'previews'],
  members: {
    resources: { kinds: ['array'], items: {} },
    served: { kinds: ['object'], values: librarianSearchCasesServedValueShape },
    previews: {
      kinds: ['array'],
      items: { oneOf: [{ kinds: ['string'] }, { kinds: ['null'] }] },
    },
  },
  closed: ['resources', 'served', 'previews'],
};

const librarianSearchCasesPreviewShape: Shape = {
  kinds: ['object'],
  required: ['why', 'preview'],
  members: {
    why: { kinds: ['string'] },
    preview: librarianSearchCasesPreviewPreviewShape,
  },
  closed: ['why', 'preview'],
};

const librarianSearchCasesCasesItemShape: Shape = {
  oneOf: [librarianSearchCasesSearchShape, librarianSearchCasesPreviewShape],
};

const librarianSearchCasesTableShape: Shape = {
  kinds: ['object'],
  required: ['$comment', 'cases'],
  members: {
    $comment: { kinds: ['string'] },
    cases: { kinds: ['array'], items: librarianSearchCasesCasesItemShape },
  },
  closed: ['$comment', 'cases'],
};

/** protocol/specs/src/librarian/search-cases.json, read as its table's model. */
export function librarianSearchCases(root: string): LibrarianSearchCasesTable {
  return printed<LibrarianSearchCasesTable>(
    root,
    'specs/src/librarian/search-cases.json',
    librarianSearchCasesTableShape,
  );
}

export type LibrarianWindowCasesWindow = {
  before: number;
  after: number;
};

export type LibrarianWindowCasesContextContext = {
  before: string;
  selected: string;
  after: string;
};

export type LibrarianWindowCasesContext = {
  text: string;
  selector?: Json;
  window: LibrarianWindowCasesWindow;
  context: LibrarianWindowCasesContextContext;
};

export type LibrarianWindowCasesRefused = {
  text: string;
  selector?: Json;
  window: LibrarianWindowCasesWindow;
  refused: true;
};

export type LibrarianWindowCasesAroundAround =
  LibrarianWindowCasesContext | LibrarianWindowCasesRefused;

export type LibrarianWindowCasesAround = {
  why: string;
  around: LibrarianWindowCasesAroundAround;
};

export type LibrarianWindowCasesGatheredGatheredContext = {
  text: string;
  selector?: Json;
  window: number;
  context: LibrarianWindowCasesContextContext | null;
};

export type LibrarianWindowCasesGatheredGatheredRefused = {
  text: string;
  selector?: Json;
  window: number;
  refused: true;
};

export type LibrarianWindowCasesGatheredGathered =
  | LibrarianWindowCasesGatheredGatheredContext
  | LibrarianWindowCasesGatheredGatheredRefused;

export type LibrarianWindowCasesGathered = {
  why: string;
  gathered: LibrarianWindowCasesGatheredGathered;
};

export type LibrarianWindowCasesCasesItem =
  LibrarianWindowCasesAround | LibrarianWindowCasesGathered;

export type LibrarianWindowCasesTable = {
  $comment: string;
  cases: LibrarianWindowCasesCasesItem[];
};

const librarianWindowCasesWindowShape: Shape = {
  kinds: ['object'],
  required: ['before', 'after'],
  members: {
    before: { kinds: ['integer'] },
    after: { kinds: ['integer'] },
  },
  closed: ['before', 'after'],
};

const librarianWindowCasesContextContextShape: Shape = {
  kinds: ['object'],
  required: ['before', 'selected', 'after'],
  members: {
    before: { kinds: ['string'] },
    selected: { kinds: ['string'] },
    after: { kinds: ['string'] },
  },
  closed: ['before', 'selected', 'after'],
};

const librarianWindowCasesContextShape: Shape = {
  kinds: ['object'],
  required: ['text', 'window', 'context'],
  members: {
    text: { kinds: ['string'] },
    selector: {},
    window: librarianWindowCasesWindowShape,
    context: librarianWindowCasesContextContextShape,
  },
  closed: ['text', 'selector', 'window', 'context'],
};

const librarianWindowCasesRefusedShape: Shape = {
  kinds: ['object'],
  required: ['text', 'window', 'refused'],
  members: {
    text: { kinds: ['string'] },
    selector: {},
    window: librarianWindowCasesWindowShape,
    refused: { enum: [true] },
  },
  closed: ['text', 'selector', 'window', 'refused'],
};

const librarianWindowCasesAroundAroundShape: Shape = {
  oneOf: [librarianWindowCasesContextShape, librarianWindowCasesRefusedShape],
};

const librarianWindowCasesAroundShape: Shape = {
  kinds: ['object'],
  required: ['why', 'around'],
  members: {
    why: { kinds: ['string'] },
    around: librarianWindowCasesAroundAroundShape,
  },
  closed: ['why', 'around'],
};

const librarianWindowCasesGatheredGatheredContextShape: Shape = {
  kinds: ['object'],
  required: ['text', 'window', 'context'],
  members: {
    text: { kinds: ['string'] },
    selector: {},
    window: { kinds: ['integer'] },
    context: {
      oneOf: [librarianWindowCasesContextContextShape, { kinds: ['null'] }],
    },
  },
  closed: ['text', 'selector', 'window', 'context'],
};

const librarianWindowCasesGatheredGatheredRefusedShape: Shape = {
  kinds: ['object'],
  required: ['text', 'window', 'refused'],
  members: {
    text: { kinds: ['string'] },
    selector: {},
    window: { kinds: ['integer'] },
    refused: { enum: [true] },
  },
  closed: ['text', 'selector', 'window', 'refused'],
};

const librarianWindowCasesGatheredGatheredShape: Shape = {
  oneOf: [
    librarianWindowCasesGatheredGatheredContextShape,
    librarianWindowCasesGatheredGatheredRefusedShape,
  ],
};

const librarianWindowCasesGatheredShape: Shape = {
  kinds: ['object'],
  required: ['why', 'gathered'],
  members: {
    why: { kinds: ['string'] },
    gathered: librarianWindowCasesGatheredGatheredShape,
  },
  closed: ['why', 'gathered'],
};

const librarianWindowCasesCasesItemShape: Shape = {
  oneOf: [librarianWindowCasesAroundShape, librarianWindowCasesGatheredShape],
};

const librarianWindowCasesTableShape: Shape = {
  kinds: ['object'],
  required: ['$comment', 'cases'],
  members: {
    $comment: { kinds: ['string'] },
    cases: { kinds: ['array'], items: librarianWindowCasesCasesItemShape },
  },
  closed: ['$comment', 'cases'],
};

/** protocol/specs/src/librarian/window-cases.json, read as its table's model. */
export function librarianWindowCases(root: string): LibrarianWindowCasesTable {
  return printed<LibrarianWindowCasesTable>(
    root,
    'specs/src/librarian/window-cases.json',
    librarianWindowCasesTableShape,
  );
}

export type LocalesRegistryLocalesItem = {
  code: string;
  nativeName: string;
  englishName: string;
};

export type LocalesRegistryTable = {
  $comment: string;
  locales: LocalesRegistryLocalesItem[];
};

const localesRegistryLocalesItemShape: Shape = {
  kinds: ['object'],
  required: ['code', 'nativeName', 'englishName'],
  members: {
    code: { kinds: ['string'] },
    nativeName: { kinds: ['string'] },
    englishName: { kinds: ['string'] },
  },
  closed: ['code', 'nativeName', 'englishName'],
};

const localesRegistryTableShape: Shape = {
  kinds: ['object'],
  required: ['$comment', 'locales'],
  members: {
    $comment: { kinds: ['string'] },
    locales: { kinds: ['array'], items: localesRegistryLocalesItemShape },
  },
  closed: ['$comment', 'locales'],
};

/** protocol/specs/src/locales/registry.json, read as its table's model. */
export function localesRegistry(root: string): LocalesRegistryTable {
  return printed<LocalesRegistryTable>(
    root,
    'specs/src/locales/registry.json',
    localesRegistryTableShape,
  );
}

export type LocalesTagCasesCasesItem = {
  why: string;
  tag: string;
  language: string | null;
  traditionalChinese: boolean;
};

export type LocalesTagCasesTable = {
  $comment: string;
  cases: LocalesTagCasesCasesItem[];
};

const localesTagCasesCasesItemShape: Shape = {
  kinds: ['object'],
  required: ['why', 'tag', 'language', 'traditionalChinese'],
  members: {
    why: { kinds: ['string'] },
    tag: { kinds: ['string'] },
    language: { oneOf: [{ kinds: ['string'] }, { kinds: ['null'] }] },
    traditionalChinese: { kinds: ['boolean'] },
  },
  closed: ['why', 'tag', 'language', 'traditionalChinese'],
};

const localesTagCasesTableShape: Shape = {
  kinds: ['object'],
  required: ['$comment', 'cases'],
  members: {
    $comment: { kinds: ['string'] },
    cases: { kinds: ['array'], items: localesTagCasesCasesItemShape },
  },
  closed: ['$comment', 'cases'],
};

/** protocol/specs/src/locales/tag-cases.json, read as its table's model. */
export function localesTagCases(root: string): LocalesTagCasesTable {
  return printed<LocalesTagCasesTable>(
    root,
    'specs/src/locales/tag-cases.json',
    localesTagCasesTableShape,
  );
}

/** protocol/specs/src/mcp/tools.json, read as its table's model. */
export function mcpTools(root: string): components['schemas']['McpTools'] {
  return printed<components['schemas']['McpTools']>(
    root,
    'specs/src/mcp/tools.json',
    { ref: 'McpTools' },
  );
}

export type MediaTypesCasesCloneFormatItem = {
  why: string;
  source: string | null;
  format: string;
};

export type MediaTypesCasesStorageFileNameItem = {
  why: string;
  name: string;
  format: string;
  fileName: string;
};

export type MediaTypesCasesTextSourceItem = {
  why: string;
  format: string;
  textSource: string;
  yieldsGeometry: boolean;
  derivesText: boolean;
};

export type MediaTypesCasesTable = {
  $comment: string;
  cloneFormat: MediaTypesCasesCloneFormatItem[];
  storageFileName: MediaTypesCasesStorageFileNameItem[];
  textSource: MediaTypesCasesTextSourceItem[];
};

const mediaTypesCasesCloneFormatItemShape: Shape = {
  kinds: ['object'],
  required: ['why', 'source', 'format'],
  members: {
    why: { kinds: ['string'] },
    source: { oneOf: [{ kinds: ['string'] }, { kinds: ['null'] }] },
    format: { kinds: ['string'] },
  },
  closed: ['why', 'source', 'format'],
};

const mediaTypesCasesStorageFileNameItemShape: Shape = {
  kinds: ['object'],
  required: ['why', 'name', 'format', 'fileName'],
  members: {
    why: { kinds: ['string'] },
    name: { kinds: ['string'] },
    format: { kinds: ['string'] },
    fileName: { kinds: ['string'] },
  },
  closed: ['why', 'name', 'format', 'fileName'],
};

const mediaTypesCasesTextSourceItemShape: Shape = {
  kinds: ['object'],
  required: ['why', 'format', 'textSource', 'yieldsGeometry', 'derivesText'],
  members: {
    why: { kinds: ['string'] },
    format: { kinds: ['string'] },
    textSource: { kinds: ['string'] },
    yieldsGeometry: { kinds: ['boolean'] },
    derivesText: { kinds: ['boolean'] },
  },
  closed: ['why', 'format', 'textSource', 'yieldsGeometry', 'derivesText'],
};

const mediaTypesCasesTableShape: Shape = {
  kinds: ['object'],
  required: ['$comment', 'cloneFormat', 'storageFileName', 'textSource'],
  members: {
    $comment: { kinds: ['string'] },
    cloneFormat: {
      kinds: ['array'],
      items: mediaTypesCasesCloneFormatItemShape,
    },
    storageFileName: {
      kinds: ['array'],
      items: mediaTypesCasesStorageFileNameItemShape,
    },
    textSource: { kinds: ['array'], items: mediaTypesCasesTextSourceItemShape },
  },
  closed: ['$comment', 'cloneFormat', 'storageFileName', 'textSource'],
};

/** protocol/specs/src/media-types/cases.json, read as its table's model. */
export function mediaTypesCases(root: string): MediaTypesCasesTable {
  return printed<MediaTypesCasesTable>(
    root,
    'specs/src/media-types/cases.json',
    mediaTypesCasesTableShape,
  );
}

/** protocol/specs/src/media-types/registry.json, read as its table's model. */
export function mediaTypesRegistry(
  root: string,
): components['schemas']['MediaTypesRegistry'] {
  return printed<components['schemas']['MediaTypesRegistry']>(
    root,
    'specs/src/media-types/registry.json',
    { ref: 'MediaTypesRegistry' },
  );
}

export type PrincipalsCasesPeopleItem = {
  why: string;
  domain: string;
  subject: string;
  did: string;
};

export type PrincipalsCasesTable = {
  $comment: string;
  person: string;
  people: PrincipalsCasesPeopleItem[];
  agent: string;
  agents: PrincipalsCasesPeopleItem[];
};

const principalsCasesPeopleItemShape: Shape = {
  kinds: ['object'],
  required: ['why', 'domain', 'subject', 'did'],
  members: {
    why: { kinds: ['string'] },
    domain: { kinds: ['string'] },
    subject: { kinds: ['string'] },
    did: { kinds: ['string'] },
  },
  closed: ['why', 'domain', 'subject', 'did'],
};

const principalsCasesTableShape: Shape = {
  kinds: ['object'],
  required: ['$comment', 'person', 'people', 'agent', 'agents'],
  members: {
    $comment: { kinds: ['string'] },
    person: { kinds: ['string'] },
    people: { kinds: ['array'], items: principalsCasesPeopleItemShape },
    agent: { kinds: ['string'] },
    agents: { kinds: ['array'], items: principalsCasesPeopleItemShape },
  },
  closed: ['$comment', 'person', 'people', 'agent', 'agents'],
};

/** protocol/specs/src/principals/cases.json, read as its table's model. */
export function principalsCases(root: string): PrincipalsCasesTable {
  return printed<PrincipalsCasesTable>(
    root,
    'specs/src/principals/cases.json',
    principalsCasesTableShape,
  );
}

export type PrincipalsKindCasesKind = 'person' | 'software';

export type PrincipalsKindCasesCasesItem = {
  why: string;
  did: string;
  kind: PrincipalsKindCasesKind;
};

export type PrincipalsKindCasesTable = {
  $comment: string;
  cases: PrincipalsKindCasesCasesItem[];
};

const principalsKindCasesKindShape: Shape = {
  kinds: ['string'],
  enum: ['person', 'software'],
};

const principalsKindCasesCasesItemShape: Shape = {
  kinds: ['object'],
  required: ['why', 'did', 'kind'],
  members: {
    why: { kinds: ['string'] },
    did: { kinds: ['string'] },
    kind: principalsKindCasesKindShape,
  },
  closed: ['why', 'did', 'kind'],
};

const principalsKindCasesTableShape: Shape = {
  kinds: ['object'],
  required: ['$comment', 'cases'],
  members: {
    $comment: { kinds: ['string'] },
    cases: { kinds: ['array'], items: principalsKindCasesCasesItemShape },
  },
  closed: ['$comment', 'cases'],
};

/** protocol/specs/src/principals/kind-cases.json, read as its table's model. */
export function principalsKindCases(root: string): PrincipalsKindCasesTable {
  return printed<PrincipalsKindCasesTable>(
    root,
    'specs/src/principals/kind-cases.json',
    principalsKindCasesTableShape,
  );
}

export type PrincipalsNamingCasesProfile = {
  name: string;
  since: string;
};

export type PrincipalsNamingCasesCasesItem = {
  why: string;
  reply: Json;
  profiles: { [key: string]: PrincipalsNamingCasesProfile };
  named: Json;
};

export type PrincipalsNamingCasesTable = {
  $comment: string;
  cases: PrincipalsNamingCasesCasesItem[];
};

const principalsNamingCasesProfileShape: Shape = {
  kinds: ['object'],
  required: ['name', 'since'],
  members: {
    name: { kinds: ['string'] },
    since: { kinds: ['string'] },
  },
  closed: ['name', 'since'],
};

const principalsNamingCasesCasesItemShape: Shape = {
  kinds: ['object'],
  required: ['why', 'reply', 'profiles', 'named'],
  members: {
    why: { kinds: ['string'] },
    reply: {},
    profiles: { kinds: ['object'], values: principalsNamingCasesProfileShape },
    named: {},
  },
  closed: ['why', 'reply', 'profiles', 'named'],
};

const principalsNamingCasesTableShape: Shape = {
  kinds: ['object'],
  required: ['$comment', 'cases'],
  members: {
    $comment: { kinds: ['string'] },
    cases: { kinds: ['array'], items: principalsNamingCasesCasesItemShape },
  },
  closed: ['$comment', 'cases'],
};

/** protocol/specs/src/principals/naming-cases.json, read as its table's model. */
export function principalsNamingCases(
  root: string,
): PrincipalsNamingCasesTable {
  return printed<PrincipalsNamingCasesTable>(
    root,
    'specs/src/principals/naming-cases.json',
    principalsNamingCasesTableShape,
  );
}

/** protocol/specs/src/principals/roles.json, read as its table's model. */
export function principalsRoles(
  root: string,
): components['schemas']['PrincipalsRoles'] {
  return printed<components['schemas']['PrincipalsRoles']>(
    root,
    'specs/src/principals/roles.json',
    { ref: 'PrincipalsRoles' },
  );
}

export type ResourcesReaderCasesRead = {
  why: string;
  resource: Json;
  primaryRepresentation?: Json;
  primaryMediaType?: string;
  entityTypes: string[];
};

export type ResourcesReaderCasesReason = 'lacks' | 'malformed';

export type ResourcesReaderCasesRefused = {
  why: string;
  resource: Json;
  refused: true;
  member: string;
  reason: ResourcesReaderCasesReason;
};

export type ResourcesReaderCasesCasesItem =
  ResourcesReaderCasesRead | ResourcesReaderCasesRefused;

export type ResourcesReaderCasesTable = {
  $comment: string;
  cases: ResourcesReaderCasesCasesItem[];
};

const resourcesReaderCasesReadShape: Shape = {
  kinds: ['object'],
  required: ['why', 'resource', 'entityTypes'],
  members: {
    why: { kinds: ['string'] },
    resource: {},
    primaryRepresentation: {},
    primaryMediaType: { kinds: ['string'] },
    entityTypes: { kinds: ['array'], items: { kinds: ['string'] } },
  },
  closed: [
    'why',
    'resource',
    'primaryRepresentation',
    'primaryMediaType',
    'entityTypes',
  ],
};

const resourcesReaderCasesReasonShape: Shape = {
  kinds: ['string'],
  enum: ['lacks', 'malformed'],
};

const resourcesReaderCasesRefusedShape: Shape = {
  kinds: ['object'],
  required: ['why', 'resource', 'refused', 'member', 'reason'],
  members: {
    why: { kinds: ['string'] },
    resource: {},
    refused: { enum: [true] },
    member: { kinds: ['string'] },
    reason: resourcesReaderCasesReasonShape,
  },
  closed: ['why', 'resource', 'refused', 'member', 'reason'],
};

const resourcesReaderCasesCasesItemShape: Shape = {
  oneOf: [resourcesReaderCasesReadShape, resourcesReaderCasesRefusedShape],
};

const resourcesReaderCasesTableShape: Shape = {
  kinds: ['object'],
  required: ['$comment', 'cases'],
  members: {
    $comment: { kinds: ['string'] },
    cases: { kinds: ['array'], items: resourcesReaderCasesCasesItemShape },
  },
  closed: ['$comment', 'cases'],
};

/** protocol/specs/src/resources/reader-cases.json, read as its table's model. */
export function resourcesReaderCases(root: string): ResourcesReaderCasesTable {
  return printed<ResourcesReaderCasesTable>(
    root,
    'specs/src/resources/reader-cases.json',
    resourcesReaderCasesTableShape,
  );
}

export type RetryCasesBoot = {
  why: string;
  rule: 'boot';
  status: number;
  retries: boolean;
};

export type RetryCasesJob = {
  why: string;
  rule: 'job';
  status: number;
  retries: boolean;
};

export type RetryCasesTransport = {
  why: string;
  rule: 'transport';
  status?: number;
  method?: string;
  keyed?: boolean;
  retries: boolean;
};

export type RetryCasesRefresh = {
  why: string;
  rule: 'refresh';
  status?: number;
  retries: boolean;
};

export type RetryCasesFollow = {
  why: string;
  rule: 'follow';
  code: string;
  retries: boolean;
};

export type RetryCasesRulesItem =
  | RetryCasesBoot
  | RetryCasesJob
  | RetryCasesTransport
  | RetryCasesRefresh
  | RetryCasesFollow;

export type RetryCasesRetryAfterItem = {
  why: string;
  header: string | null;
  ms: number | null;
};

export type RetryCasesTable = {
  $comment: string;
  rules: RetryCasesRulesItem[];
  retryAfter: RetryCasesRetryAfterItem[];
};

const retryCasesBootShape: Shape = {
  kinds: ['object'],
  required: ['why', 'rule', 'status', 'retries'],
  members: {
    why: { kinds: ['string'] },
    rule: { enum: ['boot'] },
    status: { kinds: ['integer'] },
    retries: { kinds: ['boolean'] },
  },
  closed: ['why', 'rule', 'status', 'retries'],
};

const retryCasesJobShape: Shape = {
  kinds: ['object'],
  required: ['why', 'rule', 'status', 'retries'],
  members: {
    why: { kinds: ['string'] },
    rule: { enum: ['job'] },
    status: { kinds: ['integer'] },
    retries: { kinds: ['boolean'] },
  },
  closed: ['why', 'rule', 'status', 'retries'],
};

const retryCasesTransportShape: Shape = {
  kinds: ['object'],
  required: ['why', 'rule', 'retries'],
  members: {
    why: { kinds: ['string'] },
    rule: { enum: ['transport'] },
    status: { kinds: ['integer'] },
    method: { kinds: ['string'] },
    keyed: { kinds: ['boolean'] },
    retries: { kinds: ['boolean'] },
  },
  closed: ['why', 'rule', 'status', 'method', 'keyed', 'retries'],
};

const retryCasesRefreshShape: Shape = {
  kinds: ['object'],
  required: ['why', 'rule', 'retries'],
  members: {
    why: { kinds: ['string'] },
    rule: { enum: ['refresh'] },
    status: { kinds: ['integer'] },
    retries: { kinds: ['boolean'] },
  },
  closed: ['why', 'rule', 'status', 'retries'],
};

const retryCasesFollowShape: Shape = {
  kinds: ['object'],
  required: ['why', 'rule', 'code', 'retries'],
  members: {
    why: { kinds: ['string'] },
    rule: { enum: ['follow'] },
    code: { kinds: ['string'] },
    retries: { kinds: ['boolean'] },
  },
  closed: ['why', 'rule', 'code', 'retries'],
};

const retryCasesRulesItemShape: Shape = {
  oneOf: [
    retryCasesBootShape,
    retryCasesJobShape,
    retryCasesTransportShape,
    retryCasesRefreshShape,
    retryCasesFollowShape,
  ],
};

const retryCasesRetryAfterItemShape: Shape = {
  kinds: ['object'],
  required: ['why', 'header', 'ms'],
  members: {
    why: { kinds: ['string'] },
    header: { oneOf: [{ kinds: ['string'] }, { kinds: ['null'] }] },
    ms: { oneOf: [{ kinds: ['integer'] }, { kinds: ['null'] }] },
  },
  closed: ['why', 'header', 'ms'],
};

const retryCasesTableShape: Shape = {
  kinds: ['object'],
  required: ['$comment', 'rules', 'retryAfter'],
  members: {
    $comment: { kinds: ['string'] },
    rules: { kinds: ['array'], items: retryCasesRulesItemShape },
    retryAfter: { kinds: ['array'], items: retryCasesRetryAfterItemShape },
  },
  closed: ['$comment', 'rules', 'retryAfter'],
};

/** protocol/specs/src/retry/cases.json, read as its table's model. */
export function retryCases(root: string): RetryCasesTable {
  return printed<RetryCasesTable>(
    root,
    'specs/src/retry/cases.json',
    retryCasesTableShape,
  );
}

const retryRulesBootShape: Shape = {
  kinds: ['object'],
  required: ['statuses'],
  members: {
    statuses: { kinds: ['array'], items: { kinds: ['integer'] } },
  },
  closed: ['statuses'],
};

const retryRulesJobShape: Shape = {
  kinds: ['object'],
  required: ['statuses', 'statusFrom'],
  members: {
    statuses: { kinds: ['array'], items: { kinds: ['integer'] } },
    statusFrom: { kinds: ['integer'] },
  },
  closed: ['statuses', 'statusFrom'],
};

const retryRulesTransportShape: Shape = {
  kinds: ['object'],
  required: ['statuses', 'idempotentMethods'],
  members: {
    statuses: { kinds: ['array'], items: { kinds: ['integer'] } },
    idempotentMethods: { kinds: ['array'], items: { kinds: ['string'] } },
  },
  closed: ['statuses', 'idempotentMethods'],
};

const retryRulesRefreshShape: Shape = {
  kinds: ['object'],
  required: ['statuses', 'statusFrom', 'noResponse'],
  members: {
    statuses: { kinds: ['array'], items: { kinds: ['integer'] } },
    statusFrom: { kinds: ['integer'] },
    noResponse: { kinds: ['boolean'] },
  },
  closed: ['statuses', 'statusFrom', 'noResponse'],
};

const retryRulesFollowShape: Shape = {
  kinds: ['object'],
  required: ['codes'],
  members: {
    codes: { kinds: ['array'], items: { kinds: ['string'] } },
  },
  closed: ['codes'],
};

const retryRulesTableShape: Shape = {
  kinds: ['object'],
  required: ['$comment', 'boot', 'job', 'transport', 'refresh', 'follow'],
  members: {
    $comment: { kinds: ['string'] },
    boot: retryRulesBootShape,
    job: retryRulesJobShape,
    transport: retryRulesTransportShape,
    refresh: retryRulesRefreshShape,
    follow: retryRulesFollowShape,
  },
  closed: ['$comment', 'boot', 'job', 'transport', 'refresh', 'follow'],
};

/** protocol/specs/src/retry/rules.json, read as its table's model. */
export function retryRules(root: string): tables['RetryRules'] {
  return printed<tables['RetryRules']>(
    root,
    'specs/src/retry/rules.json',
    retryRulesTableShape,
  );
}

/** protocol/specs/src/sdk-telemetry/telemetry.json, read as its table's model. */
export function sdkTelemetryTelemetry(
  root: string,
): components['schemas']['SdkTelemetryTelemetry'] {
  return printed<components['schemas']['SdkTelemetryTelemetry']>(
    root,
    'specs/src/sdk-telemetry/telemetry.json',
    { ref: 'SdkTelemetryTelemetry' },
  );
}

const serviceEnvironmentBootRefusalsServiceTelemetryTelemetryServicesItemShape: Shape =
  {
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
  };

const serviceEnvironmentBootRefusalsRefusalsItemShape: Shape = {
  kinds: ['object'],
  required: ['name', 'situation', 'refusal'],
  members: {
    name: { kinds: ['string'] },
    situation: { kinds: ['string'] },
    refusal: { kinds: ['string'] },
  },
  closed: ['name', 'situation', 'refusal'],
};

const serviceEnvironmentBootRefusalsTableShape: Shape = {
  kinds: ['object'],
  required: ['$comment', 'services', 'line', 'exitCode', 'refusals'],
  members: {
    $comment: { kinds: ['string'] },
    services: {
      kinds: ['array'],
      items:
        serviceEnvironmentBootRefusalsServiceTelemetryTelemetryServicesItemShape,
    },
    line: { kinds: ['string'] },
    exitCode: { kinds: ['integer'] },
    refusals: {
      kinds: ['array'],
      items: serviceEnvironmentBootRefusalsRefusalsItemShape,
    },
  },
  closed: ['$comment', 'services', 'line', 'exitCode', 'refusals'],
};

/** protocol/specs/src/service-environment/boot-refusals.json, read as its table's model. */
export function serviceEnvironmentBootRefusals(
  root: string,
): tables['ServiceEnvironmentBootRefusals'] {
  return printed<tables['ServiceEnvironmentBootRefusals']>(
    root,
    'specs/src/service-environment/boot-refusals.json',
    serviceEnvironmentBootRefusalsTableShape,
  );
}

const serviceEnvironmentVariablesServiceTelemetryTelemetryServicesItemShape: Shape =
  {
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
  };

const serviceEnvironmentVariablesReadByShape: Shape = {
  kinds: ['string'],
  enum: ['service', 'opentelemetry'],
};

const serviceEnvironmentVariablesProvidedByShape: Shape = {
  kinds: ['string'],
  enum: ['launcher', 'image', 'operator'],
};

const serviceEnvironmentVariablesVariablesItemShape: Shape = {
  kinds: ['object'],
  required: [
    'name',
    'services',
    'readBy',
    'sdk',
    'providedBy',
    'required',
    'effect',
  ],
  members: {
    name: { kinds: ['string'] },
    services: {
      kinds: ['array'],
      items:
        serviceEnvironmentVariablesServiceTelemetryTelemetryServicesItemShape,
    },
    readBy: serviceEnvironmentVariablesReadByShape,
    sdk: { kinds: ['boolean'] },
    providedBy: serviceEnvironmentVariablesProvidedByShape,
    required: { kinds: ['boolean'] },
    effect: { kinds: ['string'] },
  },
  closed: [
    'name',
    'services',
    'readBy',
    'sdk',
    'providedBy',
    'required',
    'effect',
  ],
};

const serviceEnvironmentVariablesTableShape: Shape = {
  kinds: ['object'],
  required: ['$comment', 'variables'],
  members: {
    $comment: { kinds: ['string'] },
    variables: {
      kinds: ['array'],
      items: serviceEnvironmentVariablesVariablesItemShape,
    },
  },
  closed: ['$comment', 'variables'],
};

/** protocol/specs/src/service-environment/variables.json, read as its table's model. */
export function serviceEnvironmentVariables(
  root: string,
): tables['ServiceEnvironmentVariables'] {
  return printed<tables['ServiceEnvironmentVariables']>(
    root,
    'specs/src/service-environment/variables.json',
    serviceEnvironmentVariablesTableShape,
  );
}

const serviceTelemetryLogLinesServicesItemShape: Shape = {
  kinds: ['string'],
  enum: ['archivist', 'dispatcher', 'gateway'],
};

const serviceTelemetryLogLinesJsonShape: Shape = {
  kinds: ['object'],
  required: ['first', 'requestId', 'trace', 'last'],
  members: {
    first: { kinds: ['array'], items: { kinds: ['string'] } },
    requestId: { kinds: ['string'] },
    trace: { kinds: ['array'], items: { kinds: ['string'] } },
    last: { kinds: ['string'] },
  },
  closed: ['first', 'requestId', 'trace', 'last'],
};

const serviceTelemetryLogLinesLoggerShape: Shape = {
  kinds: ['object'],
  required: ['services', 'json', 'simple'],
  members: {
    services: {
      kinds: ['array'],
      items: serviceTelemetryLogLinesServicesItemShape,
    },
    json: serviceTelemetryLogLinesJsonShape,
    simple: { kinds: ['string'] },
  },
  closed: ['services', 'json', 'simple'],
};

const serviceTelemetryLogLinesPartsItemShape: Shape = {
  kinds: ['object'],
  required: ['part', 'text'],
  members: {
    part: { kinds: ['string'] },
    text: { kinds: ['string'] },
    characters: { kinds: ['integer'] },
  },
  closed: ['part', 'text', 'characters'],
};

const serviceTelemetryLogLinesOpsItemShape: Shape = {
  kinds: ['string'],
  enum: ['EMIT', 'RECV', 'SSE', 'PUT', 'GET', 'LINGER'],
};

const serviceTelemetryLogLinesBusShape: Shape = {
  kinds: ['object'],
  required: ['line', 'parts', 'ops', 'lingerNote'],
  members: {
    line: { kinds: ['string'] },
    parts: { kinds: ['array'], items: serviceTelemetryLogLinesPartsItemShape },
    ops: { kinds: ['array'], items: serviceTelemetryLogLinesOpsItemShape },
    lingerNote: { kinds: ['string'] },
  },
  closed: ['line', 'parts', 'ops', 'lingerNote'],
};

const serviceTelemetryLogLinesSupervisorShape: Shape = {
  kinds: ['object'],
  required: ['line', 'counted'],
  members: {
    line: { kinds: ['string'] },
    counted: { kinds: ['string'] },
  },
  closed: ['line', 'counted'],
};

const serviceTelemetryLogLinesTableShape: Shape = {
  kinds: ['object'],
  required: ['$comment', 'logger', 'bus', 'supervisor'],
  members: {
    $comment: { kinds: ['string'] },
    logger: serviceTelemetryLogLinesLoggerShape,
    bus: serviceTelemetryLogLinesBusShape,
    supervisor: serviceTelemetryLogLinesSupervisorShape,
  },
  closed: ['$comment', 'logger', 'bus', 'supervisor'],
};

/** protocol/specs/src/service-telemetry/log-lines.json, read as its table's model. */
export function serviceTelemetryLogLines(
  root: string,
): tables['ServiceTelemetryLogLines'] {
  return printed<tables['ServiceTelemetryLogLines']>(
    root,
    'specs/src/service-telemetry/log-lines.json',
    serviceTelemetryLogLinesTableShape,
  );
}

const serviceTelemetryMessagesServiceTelemetryTelemetryServicesItemShape: Shape =
  {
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
  };

const serviceTelemetryMessagesLogLevelShape: Shape = {
  kinds: ['string'],
  enum: ['error', 'warn', 'info', 'http', 'debug'],
};

const serviceTelemetryMessagesSmelterMessagesLoggedItemShape: Shape = {
  kinds: ['object'],
  required: ['name', 'level', 'situation', 'message', 'fields', 'carries'],
  members: {
    name: { kinds: ['string'] },
    level: serviceTelemetryMessagesLogLevelShape,
    situation: { kinds: ['string'] },
    message: { kinds: ['string'] },
    fields: { kinds: ['object'], values: { kinds: ['string'] } },
    carries: { kinds: ['array'], items: { kinds: ['string'] } },
  },
  closed: ['name', 'level', 'situation', 'message', 'fields', 'carries'],
};

const serviceTelemetryMessagesTableShape: Shape = {
  kinds: ['object'],
  required: ['$comment', 'services', 'logged'],
  members: {
    $comment: { kinds: ['string'] },
    services: {
      kinds: ['array'],
      items: serviceTelemetryMessagesServiceTelemetryTelemetryServicesItemShape,
    },
    logged: {
      kinds: ['array'],
      items: serviceTelemetryMessagesSmelterMessagesLoggedItemShape,
    },
  },
  closed: ['$comment', 'services', 'logged'],
};

/** protocol/specs/src/service-telemetry/messages.json, read as its table's model. */
export function serviceTelemetryMessages(
  root: string,
): tables['ServiceTelemetryMessages'] {
  return printed<tables['ServiceTelemetryMessages']>(
    root,
    'specs/src/service-telemetry/messages.json',
    serviceTelemetryMessagesTableShape,
  );
}

const serviceTelemetryTelemetryServicesItemShape: Shape = {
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
};

const serviceTelemetryTelemetryResourceItemShape: Shape = {
  kinds: ['object'],
  required: ['key', 'services', 'meaning'],
  members: {
    key: { kinds: ['string'] },
    services: {
      kinds: ['array'],
      items: serviceTelemetryTelemetryServicesItemShape,
    },
    meaning: { kinds: ['string'] },
    default: { kinds: ['string'] },
  },
  closed: ['key', 'services', 'meaning', 'default'],
};

const serviceTelemetryTelemetryKindShape: Shape = {
  kinds: ['string'],
  enum: ['client', 'consumer', 'internal', 'producer', 'server'],
};

const serviceTelemetryTelemetryWhenShape: Shape = {
  kinds: ['string'],
  enum: ['export', 'traffic', 'supervised', 'fatal'],
};

const serviceTelemetryTelemetryValuesItemShape: Shape = {
  oneOf: [{ kinds: ['string'] }, { kinds: ['boolean'] }],
};

const serviceTelemetryTelemetryAttributesItemShape: Shape = {
  kinds: ['object'],
  required: ['key'],
  members: {
    key: { kinds: ['string'] },
    only: { kinds: ['string'] },
    values: {
      kinds: ['array'],
      items: serviceTelemetryTelemetryValuesItemShape,
    },
  },
  closed: ['key', 'only', 'values'],
};

const serviceTelemetryTelemetrySpansItemShape: Shape = {
  kinds: ['object'],
  required: ['name', 'services', 'kind', 'when', 'meaning', 'attributes'],
  members: {
    name: { kinds: ['string'] },
    services: {
      kinds: ['array'],
      items: serviceTelemetryTelemetryServicesItemShape,
    },
    kind: serviceTelemetryTelemetryKindShape,
    when: serviceTelemetryTelemetryWhenShape,
    meaning: { kinds: ['string'] },
    attributes: {
      kinds: ['array'],
      items: serviceTelemetryTelemetryAttributesItemShape,
    },
  },
  closed: ['name', 'services', 'kind', 'when', 'meaning', 'attributes'],
};

const serviceTelemetryTelemetryInstrumentShape: Shape = {
  kinds: ['string'],
  enum: ['counter', 'up-down counter', 'gauge', 'histogram'],
};

const serviceTelemetryTelemetryUnitShape: Shape = {
  kinds: ['string'],
  enum: ['ms', 's', 'By'],
};

const serviceTelemetryTelemetryGatewayConfigTypeShape: Shape = {
  kinds: ['string'],
  enum: ['in-process', 'nats'],
};

const serviceTelemetryTelemetryMetricsItemShape: Shape = {
  kinds: ['object'],
  required: ['name', 'services', 'instrument', 'when', 'meaning', 'attributes'],
  members: {
    name: { kinds: ['string'] },
    services: {
      kinds: ['array'],
      items: serviceTelemetryTelemetryServicesItemShape,
    },
    instrument: serviceTelemetryTelemetryInstrumentShape,
    unit: serviceTelemetryTelemetryUnitShape,
    when: serviceTelemetryTelemetryWhenShape,
    planes: {
      kinds: ['array'],
      items: serviceTelemetryTelemetryGatewayConfigTypeShape,
    },
    meaning: { kinds: ['string'] },
    attributes: {
      kinds: ['array'],
      items: serviceTelemetryTelemetryAttributesItemShape,
    },
  },
  closed: [
    'name',
    'services',
    'instrument',
    'unit',
    'when',
    'planes',
    'meaning',
    'attributes',
  ],
};

const serviceTelemetryTelemetryTableShape: Shape = {
  kinds: ['object'],
  required: ['$comment', 'sdk', 'resource', 'spans', 'metrics'],
  members: {
    $comment: { kinds: ['string'] },
    sdk: {
      kinds: ['object'],
      names: serviceTelemetryTelemetryServicesItemShape,
      values: { kinds: ['array'], items: { kinds: ['string'] } },
    },
    resource: {
      kinds: ['array'],
      items: serviceTelemetryTelemetryResourceItemShape,
    },
    spans: { kinds: ['array'], items: serviceTelemetryTelemetrySpansItemShape },
    metrics: {
      kinds: ['array'],
      items: serviceTelemetryTelemetryMetricsItemShape,
    },
  },
  closed: ['$comment', 'sdk', 'resource', 'spans', 'metrics'],
};

/** protocol/specs/src/service-telemetry/telemetry.json, read as its table's model. */
export function serviceTelemetryTelemetry(
  root: string,
): tables['ServiceTelemetryTelemetry'] {
  return printed<tables['ServiceTelemetryTelemetry']>(
    root,
    'specs/src/service-telemetry/telemetry.json',
    serviceTelemetryTelemetryTableShape,
  );
}

export type SessionCacheCasesKeptItem = {
  key: string;
  value: Json;
};

export type SessionCacheCasesResource = {
  name: string;
  query: 'resource';
  stored?: Json;
  storedText?: string;
  kept: SessionCacheCasesKeptItem[];
};

export type SessionCacheCasesAnnotationsKeptItem = {
  key: string;
  value: Json;
};

export type SessionCacheCasesAnnotations = {
  name: string;
  query: 'annotations';
  stored?: Json;
  storedText?: string;
  kept: SessionCacheCasesAnnotationsKeptItem[];
};

export type SessionCacheCasesAnnotationKeptItem = {
  key: string;
  value: Json;
};

export type SessionCacheCasesAnnotation = {
  name: string;
  query: 'annotation';
  stored?: Json;
  storedText?: string;
  kept: SessionCacheCasesAnnotationKeptItem[];
};

export type SessionCacheCasesEntityTypesKeptItem = {
  key: string;
  value: string[];
};

export type SessionCacheCasesEntityTypes = {
  name: string;
  query: 'entityTypes';
  stored?: Json;
  storedText?: string;
  kept: SessionCacheCasesEntityTypesKeptItem[];
};

export type SessionCacheCasesTagSchemasKeptItem = {
  key: string;
  value: Json[];
};

export type SessionCacheCasesTagSchemas = {
  name: string;
  query: 'tagSchemas';
  stored?: Json;
  storedText?: string;
  kept: SessionCacheCasesTagSchemasKeptItem[];
};

export type SessionCacheCasesCasesItem =
  | SessionCacheCasesResource
  | SessionCacheCasesAnnotations
  | SessionCacheCasesAnnotation
  | SessionCacheCasesEntityTypes
  | SessionCacheCasesTagSchemas;

export type SessionCacheCasesHeldItem = {
  key: string;
  value: Json;
};

export type SessionCacheCasesEntriesItem = {
  key: string;
  value: Json;
};

export type SessionCacheCasesWritten = {
  version: number;
  entries: SessionCacheCasesEntriesItem[];
};

export type SessionCacheCasesWritesItemResource = {
  name: string;
  query: 'resource';
  held: SessionCacheCasesHeldItem[];
  written: SessionCacheCasesWritten;
};

export type SessionCacheCasesWritesItemAnnotationsHeldItem = {
  key: string;
  value: Json;
};

export type SessionCacheCasesWrittenEntriesItem = {
  key: string;
  value: Json;
};

export type SessionCacheCasesWritesItemAnnotationsWritten = {
  version: number;
  entries: SessionCacheCasesWrittenEntriesItem[];
};

export type SessionCacheCasesWritesItemAnnotations = {
  name: string;
  query: 'annotations';
  held: SessionCacheCasesWritesItemAnnotationsHeldItem[];
  written: SessionCacheCasesWritesItemAnnotationsWritten;
};

export type SessionCacheCasesWritesItemAnnotationHeldItem = {
  key: string;
  value: Json;
};

export type SessionCacheCasesWritesItemAnnotationWrittenEntriesItem = {
  key: string;
  value: Json;
};

export type SessionCacheCasesWritesItemAnnotationWritten = {
  version: number;
  entries: SessionCacheCasesWritesItemAnnotationWrittenEntriesItem[];
};

export type SessionCacheCasesWritesItemAnnotation = {
  name: string;
  query: 'annotation';
  held: SessionCacheCasesWritesItemAnnotationHeldItem[];
  written: SessionCacheCasesWritesItemAnnotationWritten;
};

export type SessionCacheCasesWritesItemEntityTypesHeldItem = {
  key: string;
  value: string[];
};

export type SessionCacheCasesWritesItemEntityTypesWrittenEntriesItem = {
  key: string;
  value: string[];
};

export type SessionCacheCasesWritesItemEntityTypesWritten = {
  version: number;
  entries: SessionCacheCasesWritesItemEntityTypesWrittenEntriesItem[];
};

export type SessionCacheCasesWritesItemEntityTypes = {
  name: string;
  query: 'entityTypes';
  held: SessionCacheCasesWritesItemEntityTypesHeldItem[];
  written: SessionCacheCasesWritesItemEntityTypesWritten;
};

export type SessionCacheCasesWritesItemTagSchemasHeldItem = {
  key: string;
  value: Json[];
};

export type SessionCacheCasesWritesItemTagSchemasWrittenEntriesItem = {
  key: string;
  value: Json[];
};

export type SessionCacheCasesWritesItemTagSchemasWritten = {
  version: number;
  entries: SessionCacheCasesWritesItemTagSchemasWrittenEntriesItem[];
};

export type SessionCacheCasesWritesItemTagSchemas = {
  name: string;
  query: 'tagSchemas';
  held: SessionCacheCasesWritesItemTagSchemasHeldItem[];
  written: SessionCacheCasesWritesItemTagSchemasWritten;
};

export type SessionCacheCasesWritesItem =
  | SessionCacheCasesWritesItemResource
  | SessionCacheCasesWritesItemAnnotations
  | SessionCacheCasesWritesItemAnnotation
  | SessionCacheCasesWritesItemEntityTypes
  | SessionCacheCasesWritesItemTagSchemas;

export type SessionCacheCasesRefusedWritesItemResourceHeldItem = {
  key: string;
  value: Json;
};

export type SessionCacheCasesRefusedWritesItemResourceWrittenEntriesItem = {
  key: string;
  value: Json;
};

export type SessionCacheCasesRefusedWritesItemResourceWritten = {
  version: number;
  entries: SessionCacheCasesRefusedWritesItemResourceWrittenEntriesItem[];
};

export type SessionCacheCasesRefusedWritesItemResource = {
  name: string;
  query: 'resource';
  held: SessionCacheCasesRefusedWritesItemResourceHeldItem[];
  written: SessionCacheCasesRefusedWritesItemResourceWritten;
};

export type SessionCacheCasesRefusedWritesItemAnnotationsHeldItem = {
  key: string;
  value: Json;
};

export type SessionCacheCasesRefusedWritesItemAnnotationsWrittenEntriesItem = {
  key: string;
  value: Json;
};

export type SessionCacheCasesRefusedWritesItemAnnotationsWritten = {
  version: number;
  entries: SessionCacheCasesRefusedWritesItemAnnotationsWrittenEntriesItem[];
};

export type SessionCacheCasesRefusedWritesItemAnnotations = {
  name: string;
  query: 'annotations';
  held: SessionCacheCasesRefusedWritesItemAnnotationsHeldItem[];
  written: SessionCacheCasesRefusedWritesItemAnnotationsWritten;
};

export type SessionCacheCasesRefusedWritesItemAnnotationHeldItem = {
  key: string;
  value: Json;
};

export type SessionCacheCasesRefusedWritesItemAnnotationWrittenEntriesItem = {
  key: string;
  value: Json;
};

export type SessionCacheCasesRefusedWritesItemAnnotationWritten = {
  version: number;
  entries: SessionCacheCasesRefusedWritesItemAnnotationWrittenEntriesItem[];
};

export type SessionCacheCasesRefusedWritesItemAnnotation = {
  name: string;
  query: 'annotation';
  held: SessionCacheCasesRefusedWritesItemAnnotationHeldItem[];
  written: SessionCacheCasesRefusedWritesItemAnnotationWritten;
};

export type SessionCacheCasesRefusedWritesItemEntityTypesHeldItem = {
  key: string;
  value: string[];
};

export type SessionCacheCasesRefusedWritesItemEntityTypesWrittenEntriesItem = {
  key: string;
  value: string[];
};

export type SessionCacheCasesRefusedWritesItemEntityTypesWritten = {
  version: number;
  entries: SessionCacheCasesRefusedWritesItemEntityTypesWrittenEntriesItem[];
};

export type SessionCacheCasesRefusedWritesItemEntityTypes = {
  name: string;
  query: 'entityTypes';
  held: SessionCacheCasesRefusedWritesItemEntityTypesHeldItem[];
  written: SessionCacheCasesRefusedWritesItemEntityTypesWritten;
};

export type SessionCacheCasesRefusedWritesItemTagSchemasHeldItem = {
  key: string;
  value: Json[];
};

export type SessionCacheCasesRefusedWritesItemTagSchemasWrittenEntriesItem = {
  key: string;
  value: Json[];
};

export type SessionCacheCasesRefusedWritesItemTagSchemasWritten = {
  version: number;
  entries: SessionCacheCasesRefusedWritesItemTagSchemasWrittenEntriesItem[];
};

export type SessionCacheCasesRefusedWritesItemTagSchemas = {
  name: string;
  query: 'tagSchemas';
  held: SessionCacheCasesRefusedWritesItemTagSchemasHeldItem[];
  written: SessionCacheCasesRefusedWritesItemTagSchemasWritten;
};

export type SessionCacheCasesRefusedWritesItem =
  | SessionCacheCasesRefusedWritesItemResource
  | SessionCacheCasesRefusedWritesItemAnnotations
  | SessionCacheCasesRefusedWritesItemAnnotation
  | SessionCacheCasesRefusedWritesItemEntityTypes
  | SessionCacheCasesRefusedWritesItemTagSchemas;

export type SessionCacheCasesPlacesItem = {
  name: string;
  stored?: Json;
  storedText?: string;
  kept: { [key: string]: string };
};

export type SessionCacheCasesTable = {
  $comment: string;
  cases: SessionCacheCasesCasesItem[];
  writes: SessionCacheCasesWritesItem[];
  refusedWrites: SessionCacheCasesRefusedWritesItem[];
  places: SessionCacheCasesPlacesItem[];
};

const sessionCacheCasesKeptItemShape: Shape = {
  kinds: ['object'],
  required: ['key', 'value'],
  members: {
    key: { kinds: ['string'] },
    value: {},
  },
  closed: ['key', 'value'],
};

const sessionCacheCasesResourceShape: Shape = {
  kinds: ['object'],
  required: ['name', 'query', 'kept'],
  members: {
    name: { kinds: ['string'] },
    query: { enum: ['resource'] },
    stored: {},
    storedText: { kinds: ['string'] },
    kept: { kinds: ['array'], items: sessionCacheCasesKeptItemShape },
  },
  closed: ['name', 'query', 'stored', 'storedText', 'kept'],
};

const sessionCacheCasesAnnotationsKeptItemShape: Shape = {
  kinds: ['object'],
  required: ['key', 'value'],
  members: {
    key: { kinds: ['string'] },
    value: {},
  },
  closed: ['key', 'value'],
};

const sessionCacheCasesAnnotationsShape: Shape = {
  kinds: ['object'],
  required: ['name', 'query', 'kept'],
  members: {
    name: { kinds: ['string'] },
    query: { enum: ['annotations'] },
    stored: {},
    storedText: { kinds: ['string'] },
    kept: {
      kinds: ['array'],
      items: sessionCacheCasesAnnotationsKeptItemShape,
    },
  },
  closed: ['name', 'query', 'stored', 'storedText', 'kept'],
};

const sessionCacheCasesAnnotationKeptItemShape: Shape = {
  kinds: ['object'],
  required: ['key', 'value'],
  members: {
    key: { kinds: ['string'] },
    value: {},
  },
  closed: ['key', 'value'],
};

const sessionCacheCasesAnnotationShape: Shape = {
  kinds: ['object'],
  required: ['name', 'query', 'kept'],
  members: {
    name: { kinds: ['string'] },
    query: { enum: ['annotation'] },
    stored: {},
    storedText: { kinds: ['string'] },
    kept: { kinds: ['array'], items: sessionCacheCasesAnnotationKeptItemShape },
  },
  closed: ['name', 'query', 'stored', 'storedText', 'kept'],
};

const sessionCacheCasesEntityTypesKeptItemShape: Shape = {
  kinds: ['object'],
  required: ['key', 'value'],
  members: {
    key: { kinds: ['string'] },
    value: { kinds: ['array'], items: { kinds: ['string'] } },
  },
  closed: ['key', 'value'],
};

const sessionCacheCasesEntityTypesShape: Shape = {
  kinds: ['object'],
  required: ['name', 'query', 'kept'],
  members: {
    name: { kinds: ['string'] },
    query: { enum: ['entityTypes'] },
    stored: {},
    storedText: { kinds: ['string'] },
    kept: {
      kinds: ['array'],
      items: sessionCacheCasesEntityTypesKeptItemShape,
    },
  },
  closed: ['name', 'query', 'stored', 'storedText', 'kept'],
};

const sessionCacheCasesTagSchemasKeptItemShape: Shape = {
  kinds: ['object'],
  required: ['key', 'value'],
  members: {
    key: { kinds: ['string'] },
    value: { kinds: ['array'], items: {} },
  },
  closed: ['key', 'value'],
};

const sessionCacheCasesTagSchemasShape: Shape = {
  kinds: ['object'],
  required: ['name', 'query', 'kept'],
  members: {
    name: { kinds: ['string'] },
    query: { enum: ['tagSchemas'] },
    stored: {},
    storedText: { kinds: ['string'] },
    kept: { kinds: ['array'], items: sessionCacheCasesTagSchemasKeptItemShape },
  },
  closed: ['name', 'query', 'stored', 'storedText', 'kept'],
};

const sessionCacheCasesCasesItemShape: Shape = {
  oneOf: [
    sessionCacheCasesResourceShape,
    sessionCacheCasesAnnotationsShape,
    sessionCacheCasesAnnotationShape,
    sessionCacheCasesEntityTypesShape,
    sessionCacheCasesTagSchemasShape,
  ],
};

const sessionCacheCasesHeldItemShape: Shape = {
  kinds: ['object'],
  required: ['key', 'value'],
  members: {
    key: { kinds: ['string'] },
    value: {},
  },
  closed: ['key', 'value'],
};

const sessionCacheCasesEntriesItemShape: Shape = {
  kinds: ['object'],
  required: ['key', 'value'],
  members: {
    key: { kinds: ['string'] },
    value: {},
  },
  closed: ['key', 'value'],
};

const sessionCacheCasesWrittenShape: Shape = {
  kinds: ['object'],
  required: ['version', 'entries'],
  members: {
    version: { kinds: ['integer'] },
    entries: { kinds: ['array'], items: sessionCacheCasesEntriesItemShape },
  },
  closed: ['version', 'entries'],
};

const sessionCacheCasesWritesItemResourceShape: Shape = {
  kinds: ['object'],
  required: ['name', 'query', 'held', 'written'],
  members: {
    name: { kinds: ['string'] },
    query: { enum: ['resource'] },
    held: { kinds: ['array'], items: sessionCacheCasesHeldItemShape },
    written: sessionCacheCasesWrittenShape,
  },
  closed: ['name', 'query', 'held', 'written'],
};

const sessionCacheCasesWritesItemAnnotationsHeldItemShape: Shape = {
  kinds: ['object'],
  required: ['key', 'value'],
  members: {
    key: { kinds: ['string'] },
    value: {},
  },
  closed: ['key', 'value'],
};

const sessionCacheCasesWrittenEntriesItemShape: Shape = {
  kinds: ['object'],
  required: ['key', 'value'],
  members: {
    key: { kinds: ['string'] },
    value: {},
  },
  closed: ['key', 'value'],
};

const sessionCacheCasesWritesItemAnnotationsWrittenShape: Shape = {
  kinds: ['object'],
  required: ['version', 'entries'],
  members: {
    version: { kinds: ['integer'] },
    entries: {
      kinds: ['array'],
      items: sessionCacheCasesWrittenEntriesItemShape,
    },
  },
  closed: ['version', 'entries'],
};

const sessionCacheCasesWritesItemAnnotationsShape: Shape = {
  kinds: ['object'],
  required: ['name', 'query', 'held', 'written'],
  members: {
    name: { kinds: ['string'] },
    query: { enum: ['annotations'] },
    held: {
      kinds: ['array'],
      items: sessionCacheCasesWritesItemAnnotationsHeldItemShape,
    },
    written: sessionCacheCasesWritesItemAnnotationsWrittenShape,
  },
  closed: ['name', 'query', 'held', 'written'],
};

const sessionCacheCasesWritesItemAnnotationHeldItemShape: Shape = {
  kinds: ['object'],
  required: ['key', 'value'],
  members: {
    key: { kinds: ['string'] },
    value: {},
  },
  closed: ['key', 'value'],
};

const sessionCacheCasesWritesItemAnnotationWrittenEntriesItemShape: Shape = {
  kinds: ['object'],
  required: ['key', 'value'],
  members: {
    key: { kinds: ['string'] },
    value: {},
  },
  closed: ['key', 'value'],
};

const sessionCacheCasesWritesItemAnnotationWrittenShape: Shape = {
  kinds: ['object'],
  required: ['version', 'entries'],
  members: {
    version: { kinds: ['integer'] },
    entries: {
      kinds: ['array'],
      items: sessionCacheCasesWritesItemAnnotationWrittenEntriesItemShape,
    },
  },
  closed: ['version', 'entries'],
};

const sessionCacheCasesWritesItemAnnotationShape: Shape = {
  kinds: ['object'],
  required: ['name', 'query', 'held', 'written'],
  members: {
    name: { kinds: ['string'] },
    query: { enum: ['annotation'] },
    held: {
      kinds: ['array'],
      items: sessionCacheCasesWritesItemAnnotationHeldItemShape,
    },
    written: sessionCacheCasesWritesItemAnnotationWrittenShape,
  },
  closed: ['name', 'query', 'held', 'written'],
};

const sessionCacheCasesWritesItemEntityTypesHeldItemShape: Shape = {
  kinds: ['object'],
  required: ['key', 'value'],
  members: {
    key: { kinds: ['string'] },
    value: { kinds: ['array'], items: { kinds: ['string'] } },
  },
  closed: ['key', 'value'],
};

const sessionCacheCasesWritesItemEntityTypesWrittenEntriesItemShape: Shape = {
  kinds: ['object'],
  required: ['key', 'value'],
  members: {
    key: { kinds: ['string'] },
    value: { kinds: ['array'], items: { kinds: ['string'] } },
  },
  closed: ['key', 'value'],
};

const sessionCacheCasesWritesItemEntityTypesWrittenShape: Shape = {
  kinds: ['object'],
  required: ['version', 'entries'],
  members: {
    version: { kinds: ['integer'] },
    entries: {
      kinds: ['array'],
      items: sessionCacheCasesWritesItemEntityTypesWrittenEntriesItemShape,
    },
  },
  closed: ['version', 'entries'],
};

const sessionCacheCasesWritesItemEntityTypesShape: Shape = {
  kinds: ['object'],
  required: ['name', 'query', 'held', 'written'],
  members: {
    name: { kinds: ['string'] },
    query: { enum: ['entityTypes'] },
    held: {
      kinds: ['array'],
      items: sessionCacheCasesWritesItemEntityTypesHeldItemShape,
    },
    written: sessionCacheCasesWritesItemEntityTypesWrittenShape,
  },
  closed: ['name', 'query', 'held', 'written'],
};

const sessionCacheCasesWritesItemTagSchemasHeldItemShape: Shape = {
  kinds: ['object'],
  required: ['key', 'value'],
  members: {
    key: { kinds: ['string'] },
    value: { kinds: ['array'], items: {} },
  },
  closed: ['key', 'value'],
};

const sessionCacheCasesWritesItemTagSchemasWrittenEntriesItemShape: Shape = {
  kinds: ['object'],
  required: ['key', 'value'],
  members: {
    key: { kinds: ['string'] },
    value: { kinds: ['array'], items: {} },
  },
  closed: ['key', 'value'],
};

const sessionCacheCasesWritesItemTagSchemasWrittenShape: Shape = {
  kinds: ['object'],
  required: ['version', 'entries'],
  members: {
    version: { kinds: ['integer'] },
    entries: {
      kinds: ['array'],
      items: sessionCacheCasesWritesItemTagSchemasWrittenEntriesItemShape,
    },
  },
  closed: ['version', 'entries'],
};

const sessionCacheCasesWritesItemTagSchemasShape: Shape = {
  kinds: ['object'],
  required: ['name', 'query', 'held', 'written'],
  members: {
    name: { kinds: ['string'] },
    query: { enum: ['tagSchemas'] },
    held: {
      kinds: ['array'],
      items: sessionCacheCasesWritesItemTagSchemasHeldItemShape,
    },
    written: sessionCacheCasesWritesItemTagSchemasWrittenShape,
  },
  closed: ['name', 'query', 'held', 'written'],
};

const sessionCacheCasesWritesItemShape: Shape = {
  oneOf: [
    sessionCacheCasesWritesItemResourceShape,
    sessionCacheCasesWritesItemAnnotationsShape,
    sessionCacheCasesWritesItemAnnotationShape,
    sessionCacheCasesWritesItemEntityTypesShape,
    sessionCacheCasesWritesItemTagSchemasShape,
  ],
};

const sessionCacheCasesRefusedWritesItemResourceHeldItemShape: Shape = {
  kinds: ['object'],
  required: ['key', 'value'],
  members: {
    key: { kinds: ['string'] },
    value: {},
  },
  closed: ['key', 'value'],
};

const sessionCacheCasesRefusedWritesItemResourceWrittenEntriesItemShape: Shape =
  {
    kinds: ['object'],
    required: ['key', 'value'],
    members: {
      key: { kinds: ['string'] },
      value: {},
    },
    closed: ['key', 'value'],
  };

const sessionCacheCasesRefusedWritesItemResourceWrittenShape: Shape = {
  kinds: ['object'],
  required: ['version', 'entries'],
  members: {
    version: { kinds: ['integer'] },
    entries: {
      kinds: ['array'],
      items: sessionCacheCasesRefusedWritesItemResourceWrittenEntriesItemShape,
    },
  },
  closed: ['version', 'entries'],
};

const sessionCacheCasesRefusedWritesItemResourceShape: Shape = {
  kinds: ['object'],
  required: ['name', 'query', 'held', 'written'],
  members: {
    name: { kinds: ['string'] },
    query: { enum: ['resource'] },
    held: {
      kinds: ['array'],
      items: sessionCacheCasesRefusedWritesItemResourceHeldItemShape,
    },
    written: sessionCacheCasesRefusedWritesItemResourceWrittenShape,
  },
  closed: ['name', 'query', 'held', 'written'],
};

const sessionCacheCasesRefusedWritesItemAnnotationsHeldItemShape: Shape = {
  kinds: ['object'],
  required: ['key', 'value'],
  members: {
    key: { kinds: ['string'] },
    value: {},
  },
  closed: ['key', 'value'],
};

const sessionCacheCasesRefusedWritesItemAnnotationsWrittenEntriesItemShape: Shape =
  {
    kinds: ['object'],
    required: ['key', 'value'],
    members: {
      key: { kinds: ['string'] },
      value: {},
    },
    closed: ['key', 'value'],
  };

const sessionCacheCasesRefusedWritesItemAnnotationsWrittenShape: Shape = {
  kinds: ['object'],
  required: ['version', 'entries'],
  members: {
    version: { kinds: ['integer'] },
    entries: {
      kinds: ['array'],
      items:
        sessionCacheCasesRefusedWritesItemAnnotationsWrittenEntriesItemShape,
    },
  },
  closed: ['version', 'entries'],
};

const sessionCacheCasesRefusedWritesItemAnnotationsShape: Shape = {
  kinds: ['object'],
  required: ['name', 'query', 'held', 'written'],
  members: {
    name: { kinds: ['string'] },
    query: { enum: ['annotations'] },
    held: {
      kinds: ['array'],
      items: sessionCacheCasesRefusedWritesItemAnnotationsHeldItemShape,
    },
    written: sessionCacheCasesRefusedWritesItemAnnotationsWrittenShape,
  },
  closed: ['name', 'query', 'held', 'written'],
};

const sessionCacheCasesRefusedWritesItemAnnotationHeldItemShape: Shape = {
  kinds: ['object'],
  required: ['key', 'value'],
  members: {
    key: { kinds: ['string'] },
    value: {},
  },
  closed: ['key', 'value'],
};

const sessionCacheCasesRefusedWritesItemAnnotationWrittenEntriesItemShape: Shape =
  {
    kinds: ['object'],
    required: ['key', 'value'],
    members: {
      key: { kinds: ['string'] },
      value: {},
    },
    closed: ['key', 'value'],
  };

const sessionCacheCasesRefusedWritesItemAnnotationWrittenShape: Shape = {
  kinds: ['object'],
  required: ['version', 'entries'],
  members: {
    version: { kinds: ['integer'] },
    entries: {
      kinds: ['array'],
      items:
        sessionCacheCasesRefusedWritesItemAnnotationWrittenEntriesItemShape,
    },
  },
  closed: ['version', 'entries'],
};

const sessionCacheCasesRefusedWritesItemAnnotationShape: Shape = {
  kinds: ['object'],
  required: ['name', 'query', 'held', 'written'],
  members: {
    name: { kinds: ['string'] },
    query: { enum: ['annotation'] },
    held: {
      kinds: ['array'],
      items: sessionCacheCasesRefusedWritesItemAnnotationHeldItemShape,
    },
    written: sessionCacheCasesRefusedWritesItemAnnotationWrittenShape,
  },
  closed: ['name', 'query', 'held', 'written'],
};

const sessionCacheCasesRefusedWritesItemEntityTypesHeldItemShape: Shape = {
  kinds: ['object'],
  required: ['key', 'value'],
  members: {
    key: { kinds: ['string'] },
    value: { kinds: ['array'], items: { kinds: ['string'] } },
  },
  closed: ['key', 'value'],
};

const sessionCacheCasesRefusedWritesItemEntityTypesWrittenEntriesItemShape: Shape =
  {
    kinds: ['object'],
    required: ['key', 'value'],
    members: {
      key: { kinds: ['string'] },
      value: { kinds: ['array'], items: { kinds: ['string'] } },
    },
    closed: ['key', 'value'],
  };

const sessionCacheCasesRefusedWritesItemEntityTypesWrittenShape: Shape = {
  kinds: ['object'],
  required: ['version', 'entries'],
  members: {
    version: { kinds: ['integer'] },
    entries: {
      kinds: ['array'],
      items:
        sessionCacheCasesRefusedWritesItemEntityTypesWrittenEntriesItemShape,
    },
  },
  closed: ['version', 'entries'],
};

const sessionCacheCasesRefusedWritesItemEntityTypesShape: Shape = {
  kinds: ['object'],
  required: ['name', 'query', 'held', 'written'],
  members: {
    name: { kinds: ['string'] },
    query: { enum: ['entityTypes'] },
    held: {
      kinds: ['array'],
      items: sessionCacheCasesRefusedWritesItemEntityTypesHeldItemShape,
    },
    written: sessionCacheCasesRefusedWritesItemEntityTypesWrittenShape,
  },
  closed: ['name', 'query', 'held', 'written'],
};

const sessionCacheCasesRefusedWritesItemTagSchemasHeldItemShape: Shape = {
  kinds: ['object'],
  required: ['key', 'value'],
  members: {
    key: { kinds: ['string'] },
    value: { kinds: ['array'], items: {} },
  },
  closed: ['key', 'value'],
};

const sessionCacheCasesRefusedWritesItemTagSchemasWrittenEntriesItemShape: Shape =
  {
    kinds: ['object'],
    required: ['key', 'value'],
    members: {
      key: { kinds: ['string'] },
      value: { kinds: ['array'], items: {} },
    },
    closed: ['key', 'value'],
  };

const sessionCacheCasesRefusedWritesItemTagSchemasWrittenShape: Shape = {
  kinds: ['object'],
  required: ['version', 'entries'],
  members: {
    version: { kinds: ['integer'] },
    entries: {
      kinds: ['array'],
      items:
        sessionCacheCasesRefusedWritesItemTagSchemasWrittenEntriesItemShape,
    },
  },
  closed: ['version', 'entries'],
};

const sessionCacheCasesRefusedWritesItemTagSchemasShape: Shape = {
  kinds: ['object'],
  required: ['name', 'query', 'held', 'written'],
  members: {
    name: { kinds: ['string'] },
    query: { enum: ['tagSchemas'] },
    held: {
      kinds: ['array'],
      items: sessionCacheCasesRefusedWritesItemTagSchemasHeldItemShape,
    },
    written: sessionCacheCasesRefusedWritesItemTagSchemasWrittenShape,
  },
  closed: ['name', 'query', 'held', 'written'],
};

const sessionCacheCasesRefusedWritesItemShape: Shape = {
  oneOf: [
    sessionCacheCasesRefusedWritesItemResourceShape,
    sessionCacheCasesRefusedWritesItemAnnotationsShape,
    sessionCacheCasesRefusedWritesItemAnnotationShape,
    sessionCacheCasesRefusedWritesItemEntityTypesShape,
    sessionCacheCasesRefusedWritesItemTagSchemasShape,
  ],
};

const sessionCacheCasesPlacesItemShape: Shape = {
  kinds: ['object'],
  required: ['name', 'kept'],
  members: {
    name: { kinds: ['string'] },
    stored: {},
    storedText: { kinds: ['string'] },
    kept: { kinds: ['object'], values: { kinds: ['string'] } },
  },
  closed: ['name', 'stored', 'storedText', 'kept'],
};

const sessionCacheCasesTableShape: Shape = {
  kinds: ['object'],
  required: ['$comment', 'cases', 'writes', 'refusedWrites', 'places'],
  members: {
    $comment: { kinds: ['string'] },
    cases: { kinds: ['array'], items: sessionCacheCasesCasesItemShape },
    writes: { kinds: ['array'], items: sessionCacheCasesWritesItemShape },
    refusedWrites: {
      kinds: ['array'],
      items: sessionCacheCasesRefusedWritesItemShape,
    },
    places: { kinds: ['array'], items: sessionCacheCasesPlacesItemShape },
  },
  closed: ['$comment', 'cases', 'writes', 'refusedWrites', 'places'],
};

/** protocol/specs/src/session/cache-cases.json, read as its table's model. */
export function sessionCacheCases(root: string): SessionCacheCasesTable {
  return printed<SessionCacheCasesTable>(
    root,
    'specs/src/session/cache-cases.json',
    sessionCacheCasesTableShape,
  );
}

export type SessionCasesClaims = {
  iat?: number;
  exp?: number;
};

export type SessionCasesRefreshScheduleItem = {
  why: string;
  claims?: SessionCasesClaims;
  token?: string;
  now: number;
  delay: number | null;
};

export type SessionCasesTokenExpiryItem = {
  why: string;
  token: string;
  exp: number | null;
};

export type SessionCasesStored = 'unexpired' | 'expired' | 'none';

export type SessionCasesGatewayItem = 'accepts' | 'refuses' | 'unreachable';

export type SessionCasesIssuerItem = 'renews' | 'refuses' | 'unreachable';

export type SessionCasesEnds = 'signed-in' | 'signed-out' | 'unconfirmed';

export type SessionCasesSessionEndReason = 'expired' | 'refused';

export type SessionCasesThen = {
  asks: number;
  renewals: number;
  ends: SessionCasesEnds;
};

export type SessionCasesStartupItem = {
  why: string;
  stored: SessionCasesStored;
  gateway: SessionCasesGatewayItem[];
  issuer: SessionCasesIssuerItem[];
  asks: number;
  renewals: number;
  ends: SessionCasesEnds;
  told: SessionCasesSessionEndReason | null;
  error: string | null;
  kept: boolean;
  then?: SessionCasesThen;
};

export type SessionCasesRefused = 'held' | 'replaced';

export type SessionCasesItemThen = {
  asks: number;
  renewals: number;
  ends: SessionCasesEnds;
};

export type SessionCasesRefusalItem = {
  why: string;
  refused: SessionCasesRefused;
  issuer: SessionCasesIssuerItem[];
  gateway: SessionCasesGatewayItem[];
  asks: number;
  renewals: number;
  given: boolean;
  ends: SessionCasesEnds;
  told: SessionCasesSessionEndReason | null;
  error: string | null;
  kept: boolean;
  then?: SessionCasesItemThen;
};

export type SessionCasesTable = {
  $comment: string;
  told: Json;
  refreshSchedule: SessionCasesRefreshScheduleItem[];
  tokenExpiry: SessionCasesTokenExpiryItem[];
  startup: SessionCasesStartupItem[];
  refusal: SessionCasesRefusalItem[];
};

const sessionCasesClaimsShape: Shape = {
  kinds: ['object'],
  members: {
    iat: { kinds: ['integer'] },
    exp: { kinds: ['integer'] },
  },
  closed: ['iat', 'exp'],
};

const sessionCasesRefreshScheduleItemShape: Shape = {
  kinds: ['object'],
  required: ['why', 'now', 'delay'],
  members: {
    why: { kinds: ['string'] },
    claims: sessionCasesClaimsShape,
    token: { kinds: ['string'] },
    now: { kinds: ['integer'] },
    delay: { oneOf: [{ kinds: ['integer'] }, { kinds: ['null'] }] },
  },
  closed: ['why', 'claims', 'token', 'now', 'delay'],
};

const sessionCasesTokenExpiryItemShape: Shape = {
  kinds: ['object'],
  required: ['why', 'token', 'exp'],
  members: {
    why: { kinds: ['string'] },
    token: { kinds: ['string'] },
    exp: { oneOf: [{ kinds: ['integer'] }, { kinds: ['null'] }] },
  },
  closed: ['why', 'token', 'exp'],
};

const sessionCasesStoredShape: Shape = {
  kinds: ['string'],
  enum: ['unexpired', 'expired', 'none'],
};

const sessionCasesGatewayItemShape: Shape = {
  kinds: ['string'],
  enum: ['accepts', 'refuses', 'unreachable'],
};

const sessionCasesIssuerItemShape: Shape = {
  kinds: ['string'],
  enum: ['renews', 'refuses', 'unreachable'],
};

const sessionCasesEndsShape: Shape = {
  kinds: ['string'],
  enum: ['signed-in', 'signed-out', 'unconfirmed'],
};

const sessionCasesSessionEndReasonShape: Shape = {
  kinds: ['string'],
  enum: ['expired', 'refused'],
};

const sessionCasesThenShape: Shape = {
  kinds: ['object'],
  required: ['asks', 'renewals', 'ends'],
  members: {
    asks: { kinds: ['integer'] },
    renewals: { kinds: ['integer'] },
    ends: sessionCasesEndsShape,
  },
  closed: ['asks', 'renewals', 'ends'],
};

const sessionCasesStartupItemShape: Shape = {
  kinds: ['object'],
  required: [
    'why',
    'stored',
    'gateway',
    'issuer',
    'asks',
    'renewals',
    'ends',
    'told',
    'error',
    'kept',
  ],
  members: {
    why: { kinds: ['string'] },
    stored: sessionCasesStoredShape,
    gateway: { kinds: ['array'], items: sessionCasesGatewayItemShape },
    issuer: { kinds: ['array'], items: sessionCasesIssuerItemShape },
    asks: { kinds: ['integer'] },
    renewals: { kinds: ['integer'] },
    ends: sessionCasesEndsShape,
    told: { oneOf: [sessionCasesSessionEndReasonShape, { kinds: ['null'] }] },
    error: { oneOf: [{ kinds: ['string'] }, { kinds: ['null'] }] },
    kept: { kinds: ['boolean'] },
    then: sessionCasesThenShape,
  },
  closed: [
    'why',
    'stored',
    'gateway',
    'issuer',
    'asks',
    'renewals',
    'ends',
    'told',
    'error',
    'kept',
    'then',
  ],
};

const sessionCasesRefusedShape: Shape = {
  kinds: ['string'],
  enum: ['held', 'replaced'],
};

const sessionCasesItemThenShape: Shape = {
  kinds: ['object'],
  required: ['asks', 'renewals', 'ends'],
  members: {
    asks: { kinds: ['integer'] },
    renewals: { kinds: ['integer'] },
    ends: sessionCasesEndsShape,
  },
  closed: ['asks', 'renewals', 'ends'],
};

const sessionCasesRefusalItemShape: Shape = {
  kinds: ['object'],
  required: [
    'why',
    'refused',
    'issuer',
    'gateway',
    'asks',
    'renewals',
    'given',
    'ends',
    'told',
    'error',
    'kept',
  ],
  members: {
    why: { kinds: ['string'] },
    refused: sessionCasesRefusedShape,
    issuer: { kinds: ['array'], items: sessionCasesIssuerItemShape },
    gateway: { kinds: ['array'], items: sessionCasesGatewayItemShape },
    asks: { kinds: ['integer'] },
    renewals: { kinds: ['integer'] },
    given: { kinds: ['boolean'] },
    ends: sessionCasesEndsShape,
    told: { oneOf: [sessionCasesSessionEndReasonShape, { kinds: ['null'] }] },
    error: { oneOf: [{ kinds: ['string'] }, { kinds: ['null'] }] },
    kept: { kinds: ['boolean'] },
    then: sessionCasesItemThenShape,
  },
  closed: [
    'why',
    'refused',
    'issuer',
    'gateway',
    'asks',
    'renewals',
    'given',
    'ends',
    'told',
    'error',
    'kept',
    'then',
  ],
};

const sessionCasesTableShape: Shape = {
  kinds: ['object'],
  required: [
    '$comment',
    'told',
    'refreshSchedule',
    'tokenExpiry',
    'startup',
    'refusal',
  ],
  members: {
    $comment: { kinds: ['string'] },
    told: { kinds: ['object', 'boolean'] },
    refreshSchedule: {
      kinds: ['array'],
      items: sessionCasesRefreshScheduleItemShape,
    },
    tokenExpiry: { kinds: ['array'], items: sessionCasesTokenExpiryItemShape },
    startup: { kinds: ['array'], items: sessionCasesStartupItemShape },
    refusal: { kinds: ['array'], items: sessionCasesRefusalItemShape },
  },
  closed: [
    '$comment',
    'told',
    'refreshSchedule',
    'tokenExpiry',
    'startup',
    'refusal',
  ],
};

/** protocol/specs/src/session/cases.json, read as its table's model. */
export function sessionCases(root: string): SessionCasesTable {
  return printed<SessionCasesTable>(
    root,
    'specs/src/session/cases.json',
    sessionCasesTableShape,
  );
}

export type SessionClientAssertionCasesJwk = {
  kty: string;
  n: string;
  e: string;
};

export type SessionClientAssertionCasesThumbprintsItem = {
  why: string;
  jwk: SessionClientAssertionCasesJwk;
  thumbprint: string;
};

export type SessionClientAssertionCasesHeader = {
  alg: string;
  kid: string;
};

export type SessionClientAssertionCasesClaims = {
  iss: string;
  sub: string;
  aud: string;
  jti: string;
  iat: number;
  exp: number;
};

export type SessionClientAssertionCasesCasesItem = {
  why: string;
  jwk: SessionClientAssertionCasesJwk;
  clientId: string;
  tokenEndpoint: string;
  issuedAt: number;
  jti: string;
  header: SessionClientAssertionCasesHeader;
  claims: SessionClientAssertionCasesClaims;
};

export type SessionClientAssertionCasesTable = {
  $comment: string;
  form: string[];
  grantType: 'client_credentials';
  assertionType: string;
  lifetimeSeconds: number;
  thumbprints: SessionClientAssertionCasesThumbprintsItem[];
  cases: SessionClientAssertionCasesCasesItem[];
};

const sessionClientAssertionCasesJwkShape: Shape = {
  kinds: ['object'],
  required: ['kty', 'n', 'e'],
  members: {
    kty: { kinds: ['string'] },
    n: { kinds: ['string'] },
    e: { kinds: ['string'] },
  },
  closed: ['kty', 'n', 'e'],
};

const sessionClientAssertionCasesThumbprintsItemShape: Shape = {
  kinds: ['object'],
  required: ['why', 'jwk', 'thumbprint'],
  members: {
    why: { kinds: ['string'] },
    jwk: sessionClientAssertionCasesJwkShape,
    thumbprint: { kinds: ['string'] },
  },
  closed: ['why', 'jwk', 'thumbprint'],
};

const sessionClientAssertionCasesHeaderShape: Shape = {
  kinds: ['object'],
  required: ['alg', 'kid'],
  members: {
    alg: { kinds: ['string'] },
    kid: { kinds: ['string'] },
  },
  closed: ['alg', 'kid'],
};

const sessionClientAssertionCasesClaimsShape: Shape = {
  kinds: ['object'],
  required: ['iss', 'sub', 'aud', 'jti', 'iat', 'exp'],
  members: {
    iss: { kinds: ['string'] },
    sub: { kinds: ['string'] },
    aud: { kinds: ['string'] },
    jti: { kinds: ['string'] },
    iat: { kinds: ['integer'] },
    exp: { kinds: ['integer'] },
  },
  closed: ['iss', 'sub', 'aud', 'jti', 'iat', 'exp'],
};

const sessionClientAssertionCasesCasesItemShape: Shape = {
  kinds: ['object'],
  required: [
    'why',
    'jwk',
    'clientId',
    'tokenEndpoint',
    'issuedAt',
    'jti',
    'header',
    'claims',
  ],
  members: {
    why: { kinds: ['string'] },
    jwk: sessionClientAssertionCasesJwkShape,
    clientId: { kinds: ['string'] },
    tokenEndpoint: { kinds: ['string'] },
    issuedAt: { kinds: ['integer'] },
    jti: { kinds: ['string'] },
    header: sessionClientAssertionCasesHeaderShape,
    claims: sessionClientAssertionCasesClaimsShape,
  },
  closed: [
    'why',
    'jwk',
    'clientId',
    'tokenEndpoint',
    'issuedAt',
    'jti',
    'header',
    'claims',
  ],
};

const sessionClientAssertionCasesTableShape: Shape = {
  kinds: ['object'],
  required: [
    '$comment',
    'form',
    'grantType',
    'assertionType',
    'lifetimeSeconds',
    'thumbprints',
    'cases',
  ],
  members: {
    $comment: { kinds: ['string'] },
    form: { kinds: ['array'], items: { kinds: ['string'] } },
    grantType: { enum: ['client_credentials'] },
    assertionType: { kinds: ['string'] },
    lifetimeSeconds: { kinds: ['integer'] },
    thumbprints: {
      kinds: ['array'],
      items: sessionClientAssertionCasesThumbprintsItemShape,
    },
    cases: {
      kinds: ['array'],
      items: sessionClientAssertionCasesCasesItemShape,
    },
  },
  closed: [
    '$comment',
    'form',
    'grantType',
    'assertionType',
    'lifetimeSeconds',
    'thumbprints',
    'cases',
  ],
};

/** protocol/specs/src/session/client-assertion-cases.json, read as its table's model. */
export function sessionClientAssertionCases(
  root: string,
): SessionClientAssertionCasesTable {
  return printed<SessionClientAssertionCasesTable>(
    root,
    'specs/src/session/client-assertion-cases.json',
    sessionClientAssertionCasesTableShape,
  );
}

export type SessionGatewayUrlCasesCasesItem = {
  why: string;
  endpoint: Json;
  origin: string | null;
};

export type SessionGatewayUrlCasesTable = {
  $comment: string;
  cases: SessionGatewayUrlCasesCasesItem[];
};

const sessionGatewayUrlCasesCasesItemShape: Shape = {
  kinds: ['object'],
  required: ['why', 'endpoint', 'origin'],
  members: {
    why: { kinds: ['string'] },
    endpoint: {},
    origin: { oneOf: [{ kinds: ['string'] }, { kinds: ['null'] }] },
  },
  closed: ['why', 'endpoint', 'origin'],
};

const sessionGatewayUrlCasesTableShape: Shape = {
  kinds: ['object'],
  required: ['$comment', 'cases'],
  members: {
    $comment: { kinds: ['string'] },
    cases: { kinds: ['array'], items: sessionGatewayUrlCasesCasesItemShape },
  },
  closed: ['$comment', 'cases'],
};

/** protocol/specs/src/session/gateway-url-cases.json, read as its table's model. */
export function sessionGatewayUrlCases(
  root: string,
): SessionGatewayUrlCasesTable {
  return printed<SessionGatewayUrlCasesTable>(
    root,
    'specs/src/session/gateway-url-cases.json',
    sessionGatewayUrlCasesTableShape,
  );
}

/** protocol/specs/src/session/oauth.json, read as its table's model. */
export function sessionOauth(
  root: string,
): components['schemas']['SessionOauth'] {
  return printed<components['schemas']['SessionOauth']>(
    root,
    'specs/src/session/oauth.json',
    { ref: 'SessionOauth' },
  );
}

export type SessionOpenResourceCasesKb = 'itself' | 'unanswered';

export type SessionOpenResourceCasesResourcesValue =
  'ready' | 'gone' | 'unanswered';

export type SessionOpenResourceCasesCasesItem = {
  why: string;
  kb: SessionOpenResourceCasesKb;
  open: string[];
  resources: { [key: string]: SessionOpenResourceCasesResourcesValue };
  asked: string[];
  stillOpen: string[];
};

export type SessionOpenResourceCasesTable = {
  $comment: string;
  cases: SessionOpenResourceCasesCasesItem[];
};

const sessionOpenResourceCasesKbShape: Shape = {
  kinds: ['string'],
  enum: ['itself', 'unanswered'],
};

const sessionOpenResourceCasesResourcesValueShape: Shape = {
  kinds: ['string'],
  enum: ['ready', 'gone', 'unanswered'],
};

const sessionOpenResourceCasesCasesItemShape: Shape = {
  kinds: ['object'],
  required: ['why', 'kb', 'open', 'resources', 'asked', 'stillOpen'],
  members: {
    why: { kinds: ['string'] },
    kb: sessionOpenResourceCasesKbShape,
    open: { kinds: ['array'], items: { kinds: ['string'] } },
    resources: {
      kinds: ['object'],
      values: sessionOpenResourceCasesResourcesValueShape,
    },
    asked: { kinds: ['array'], items: { kinds: ['string'] } },
    stillOpen: { kinds: ['array'], items: { kinds: ['string'] } },
  },
  closed: ['why', 'kb', 'open', 'resources', 'asked', 'stillOpen'],
};

const sessionOpenResourceCasesTableShape: Shape = {
  kinds: ['object'],
  required: ['$comment', 'cases'],
  members: {
    $comment: { kinds: ['string'] },
    cases: { kinds: ['array'], items: sessionOpenResourceCasesCasesItemShape },
  },
  closed: ['$comment', 'cases'],
};

/** protocol/specs/src/session/open-resource-cases.json, read as its table's model. */
export function sessionOpenResourceCases(
  root: string,
): SessionOpenResourceCasesTable {
  return printed<SessionOpenResourceCasesTable>(
    root,
    'specs/src/session/open-resource-cases.json',
    sessionOpenResourceCasesTableShape,
  );
}

export type SessionPersistedCasesPeopleValue = {
  did: string;
  personKey: string;
};

export type SessionPersistedCasesKeysItem = {
  why: string;
  kbId: string;
  did: string;
  personKey: string;
  lastEventIdKey: string;
  cacheKeys: { [key: string]: string };
};

export type SessionPersistedCasesBy =
  'signOut' | 'removal' | 'signIn' | 'expiry' | 'refusal';

export type SessionPersistedCasesStored = 'expired' | 'unexpired';

export type SessionPersistedCasesSignedIn = 'named' | 'unnamed' | 'none';

export type SessionPersistedCasesRemoves = 'person' | 'nothing';

export type SessionPersistedCasesForgetItem = {
  why: string;
  by: SessionPersistedCasesBy;
  stored?: SessionPersistedCasesStored;
  signedIn: SessionPersistedCasesSignedIn;
  open: boolean;
  removes: SessionPersistedCasesRemoves;
};

export type SessionPersistedCasesGateway = 'names' | 'unreachable';

export type SessionPersistedCasesFirst = 'kept' | 'fresh';

export type SessionPersistedCasesStartupItem = {
  why: string;
  signedIn: SessionPersistedCasesSignedIn;
  gateway: SessionPersistedCasesGateway;
  first: SessionPersistedCasesFirst;
  then: SessionPersistedCasesFirst;
  recorded: string | null;
  place: string | null;
  untouched?: boolean;
};

export type SessionPersistedCasesItemStored = {
  personKey: string | null;
};

export type SessionPersistedCasesCrossTabItem = {
  why: string;
  stored: SessionPersistedCasesItemStored | null;
  saved: boolean;
};

export type SessionPersistedCasesInProcessItemStored = {
  personKey: string | null;
};

export type SessionPersistedCasesInProcessItem = {
  why: string;
  stored: SessionPersistedCasesInProcessItemStored | null;
  saved: boolean;
};

export type SessionPersistedCasesResumeFromItem = {
  why: string;
  frames: string[];
  resumes: string | null;
};

export type SessionPersistedCasesTable = {
  $comment: string;
  people: { [key: string]: SessionPersistedCasesPeopleValue };
  keys: SessionPersistedCasesKeysItem[];
  forgetStorage: { [key: string]: string };
  forget: SessionPersistedCasesForgetItem[];
  whoAmI: Json;
  startupStorage: { [key: string]: string };
  startup: SessionPersistedCasesStartupItem[];
  crossTab: SessionPersistedCasesCrossTabItem[];
  inProcess: SessionPersistedCasesInProcessItem[];
  resumeFrom: SessionPersistedCasesResumeFromItem[];
};

const sessionPersistedCasesPeopleValueShape: Shape = {
  kinds: ['object'],
  required: ['did', 'personKey'],
  members: {
    did: { kinds: ['string'] },
    personKey: { kinds: ['string'] },
  },
  closed: ['did', 'personKey'],
};

const sessionPersistedCasesKeysItemShape: Shape = {
  kinds: ['object'],
  required: ['why', 'kbId', 'did', 'personKey', 'lastEventIdKey', 'cacheKeys'],
  members: {
    why: { kinds: ['string'] },
    kbId: { kinds: ['string'] },
    did: { kinds: ['string'] },
    personKey: { kinds: ['string'] },
    lastEventIdKey: { kinds: ['string'] },
    cacheKeys: { kinds: ['object'], values: { kinds: ['string'] } },
  },
  closed: ['why', 'kbId', 'did', 'personKey', 'lastEventIdKey', 'cacheKeys'],
};

const sessionPersistedCasesByShape: Shape = {
  kinds: ['string'],
  enum: ['signOut', 'removal', 'signIn', 'expiry', 'refusal'],
};

const sessionPersistedCasesStoredShape: Shape = {
  kinds: ['string'],
  enum: ['expired', 'unexpired'],
};

const sessionPersistedCasesSignedInShape: Shape = {
  kinds: ['string'],
  enum: ['named', 'unnamed', 'none'],
};

const sessionPersistedCasesRemovesShape: Shape = {
  kinds: ['string'],
  enum: ['person', 'nothing'],
};

const sessionPersistedCasesForgetItemShape: Shape = {
  kinds: ['object'],
  required: ['why', 'by', 'signedIn', 'open', 'removes'],
  members: {
    why: { kinds: ['string'] },
    by: sessionPersistedCasesByShape,
    stored: sessionPersistedCasesStoredShape,
    signedIn: sessionPersistedCasesSignedInShape,
    open: { kinds: ['boolean'] },
    removes: sessionPersistedCasesRemovesShape,
  },
  closed: ['why', 'by', 'stored', 'signedIn', 'open', 'removes'],
};

const sessionPersistedCasesGatewayShape: Shape = {
  kinds: ['string'],
  enum: ['names', 'unreachable'],
};

const sessionPersistedCasesFirstShape: Shape = {
  kinds: ['string'],
  enum: ['kept', 'fresh'],
};

const sessionPersistedCasesStartupItemShape: Shape = {
  kinds: ['object'],
  required: [
    'why',
    'signedIn',
    'gateway',
    'first',
    'then',
    'recorded',
    'place',
  ],
  members: {
    why: { kinds: ['string'] },
    signedIn: sessionPersistedCasesSignedInShape,
    gateway: sessionPersistedCasesGatewayShape,
    first: sessionPersistedCasesFirstShape,
    then: sessionPersistedCasesFirstShape,
    recorded: { oneOf: [{ kinds: ['string'] }, { kinds: ['null'] }] },
    place: { oneOf: [{ kinds: ['string'] }, { kinds: ['null'] }] },
    untouched: { kinds: ['boolean'] },
  },
  closed: [
    'why',
    'signedIn',
    'gateway',
    'first',
    'then',
    'recorded',
    'place',
    'untouched',
  ],
};

const sessionPersistedCasesItemStoredShape: Shape = {
  kinds: ['object'],
  required: ['personKey'],
  members: {
    personKey: { oneOf: [{ kinds: ['string'] }, { kinds: ['null'] }] },
  },
  closed: ['personKey'],
};

const sessionPersistedCasesCrossTabItemShape: Shape = {
  kinds: ['object'],
  required: ['why', 'stored', 'saved'],
  members: {
    why: { kinds: ['string'] },
    stored: {
      oneOf: [sessionPersistedCasesItemStoredShape, { kinds: ['null'] }],
    },
    saved: { kinds: ['boolean'] },
  },
  closed: ['why', 'stored', 'saved'],
};

const sessionPersistedCasesInProcessItemStoredShape: Shape = {
  kinds: ['object'],
  required: ['personKey'],
  members: {
    personKey: { oneOf: [{ kinds: ['string'] }, { kinds: ['null'] }] },
  },
  closed: ['personKey'],
};

const sessionPersistedCasesInProcessItemShape: Shape = {
  kinds: ['object'],
  required: ['why', 'stored', 'saved'],
  members: {
    why: { kinds: ['string'] },
    stored: {
      oneOf: [
        sessionPersistedCasesInProcessItemStoredShape,
        { kinds: ['null'] },
      ],
    },
    saved: { kinds: ['boolean'] },
  },
  closed: ['why', 'stored', 'saved'],
};

const sessionPersistedCasesResumeFromItemShape: Shape = {
  kinds: ['object'],
  required: ['why', 'frames', 'resumes'],
  members: {
    why: { kinds: ['string'] },
    frames: { kinds: ['array'], items: { kinds: ['string'] } },
    resumes: { oneOf: [{ kinds: ['string'] }, { kinds: ['null'] }] },
  },
  closed: ['why', 'frames', 'resumes'],
};

const sessionPersistedCasesTableShape: Shape = {
  kinds: ['object'],
  required: [
    '$comment',
    'people',
    'keys',
    'forgetStorage',
    'forget',
    'whoAmI',
    'startupStorage',
    'startup',
    'crossTab',
    'inProcess',
    'resumeFrom',
  ],
  members: {
    $comment: { kinds: ['string'] },
    people: {
      kinds: ['object'],
      values: sessionPersistedCasesPeopleValueShape,
    },
    keys: { kinds: ['array'], items: sessionPersistedCasesKeysItemShape },
    forgetStorage: { kinds: ['object'], values: { kinds: ['string'] } },
    forget: { kinds: ['array'], items: sessionPersistedCasesForgetItemShape },
    whoAmI: {},
    startupStorage: { kinds: ['object'], values: { kinds: ['string'] } },
    startup: { kinds: ['array'], items: sessionPersistedCasesStartupItemShape },
    crossTab: {
      kinds: ['array'],
      items: sessionPersistedCasesCrossTabItemShape,
    },
    inProcess: {
      kinds: ['array'],
      items: sessionPersistedCasesInProcessItemShape,
    },
    resumeFrom: {
      kinds: ['array'],
      items: sessionPersistedCasesResumeFromItemShape,
    },
  },
  closed: [
    '$comment',
    'people',
    'keys',
    'forgetStorage',
    'forget',
    'whoAmI',
    'startupStorage',
    'startup',
    'crossTab',
    'inProcess',
    'resumeFrom',
  ],
};

/** protocol/specs/src/session/persisted-cases.json, read as its table's model. */
export function sessionPersistedCases(
  root: string,
): SessionPersistedCasesTable {
  return printed<SessionPersistedCasesTable>(
    root,
    'specs/src/session/persisted-cases.json',
    sessionPersistedCasesTableShape,
  );
}

export type SessionRegistryCasesCasesItem = {
  why: string;
  one: Json;
  other: Json;
  samePlace: boolean;
};

export type SessionRegistryCasesOpenResourceOrderItem = {
  why: string;
  open: Json[];
  shown: string[];
};

export type SessionRegistryCasesActivationsItem = {
  why: string;
  registered: string[];
  active: string | null;
  activates: string;
  refused: boolean;
  activeAfter: string | null;
};

export type SessionRegistryCasesBy = 'signOut' | 'removal';

export type SessionRegistryCasesForgetsItem = {
  why: string;
  by: SessionRegistryCasesBy;
  registered: string[];
  stored: string[];
  active: string | null;
  forgets: string;
  refused: boolean;
  registeredAfter: string[];
  storedAfter: string[];
  activeAfter: string | null;
};

export type SessionRegistryCasesWrittenElsewhereItem = {
  why: string;
  registered: string[];
  stored: string[];
  active: string | null;
  registeredThen: string[];
  storedThen: string[];
  activeThen: string | null;
  rewritten: string[];
  registeredAfter: string[];
  activeAfter: string | null;
  sessionAfter: boolean;
};

export type SessionRegistryCasesOpenWrittenElsewhereItem = {
  why: string;
  open: Json[];
  written: string | null;
  shown: string[];
};

export type SessionRegistryCasesViewedWrittenElsewhereItem = {
  why: string;
  viewed: string | null;
  written: string | null;
  viewedAfter: string | null;
};

export type SessionRegistryCasesTable = {
  $comment: string;
  cases: SessionRegistryCasesCasesItem[];
  openResourceOrder: SessionRegistryCasesOpenResourceOrderItem[];
  activations: SessionRegistryCasesActivationsItem[];
  forgets: SessionRegistryCasesForgetsItem[];
  writtenElsewhere: SessionRegistryCasesWrittenElsewhereItem[];
  openWrittenElsewhere: SessionRegistryCasesOpenWrittenElsewhereItem[];
  viewedWrittenElsewhere: SessionRegistryCasesViewedWrittenElsewhereItem[];
};

const sessionRegistryCasesCasesItemShape: Shape = {
  kinds: ['object'],
  required: ['why', 'one', 'other', 'samePlace'],
  members: {
    why: { kinds: ['string'] },
    one: {},
    other: {},
    samePlace: { kinds: ['boolean'] },
  },
  closed: ['why', 'one', 'other', 'samePlace'],
};

const sessionRegistryCasesOpenResourceOrderItemShape: Shape = {
  kinds: ['object'],
  required: ['why', 'open', 'shown'],
  members: {
    why: { kinds: ['string'] },
    open: { kinds: ['array'], items: {} },
    shown: { kinds: ['array'], items: { kinds: ['string'] } },
  },
  closed: ['why', 'open', 'shown'],
};

const sessionRegistryCasesActivationsItemShape: Shape = {
  kinds: ['object'],
  required: [
    'why',
    'registered',
    'active',
    'activates',
    'refused',
    'activeAfter',
  ],
  members: {
    why: { kinds: ['string'] },
    registered: { kinds: ['array'], items: { kinds: ['string'] } },
    active: { oneOf: [{ kinds: ['string'] }, { kinds: ['null'] }] },
    activates: { kinds: ['string'] },
    refused: { kinds: ['boolean'] },
    activeAfter: { oneOf: [{ kinds: ['string'] }, { kinds: ['null'] }] },
  },
  closed: [
    'why',
    'registered',
    'active',
    'activates',
    'refused',
    'activeAfter',
  ],
};

const sessionRegistryCasesByShape: Shape = {
  kinds: ['string'],
  enum: ['signOut', 'removal'],
};

const sessionRegistryCasesForgetsItemShape: Shape = {
  kinds: ['object'],
  required: [
    'why',
    'by',
    'registered',
    'stored',
    'active',
    'forgets',
    'refused',
    'registeredAfter',
    'storedAfter',
    'activeAfter',
  ],
  members: {
    why: { kinds: ['string'] },
    by: sessionRegistryCasesByShape,
    registered: { kinds: ['array'], items: { kinds: ['string'] } },
    stored: { kinds: ['array'], items: { kinds: ['string'] } },
    active: { oneOf: [{ kinds: ['string'] }, { kinds: ['null'] }] },
    forgets: { kinds: ['string'] },
    refused: { kinds: ['boolean'] },
    registeredAfter: { kinds: ['array'], items: { kinds: ['string'] } },
    storedAfter: { kinds: ['array'], items: { kinds: ['string'] } },
    activeAfter: { oneOf: [{ kinds: ['string'] }, { kinds: ['null'] }] },
  },
  closed: [
    'why',
    'by',
    'registered',
    'stored',
    'active',
    'forgets',
    'refused',
    'registeredAfter',
    'storedAfter',
    'activeAfter',
  ],
};

const sessionRegistryCasesWrittenElsewhereItemShape: Shape = {
  kinds: ['object'],
  required: [
    'why',
    'registered',
    'stored',
    'active',
    'registeredThen',
    'storedThen',
    'activeThen',
    'rewritten',
    'registeredAfter',
    'activeAfter',
    'sessionAfter',
  ],
  members: {
    why: { kinds: ['string'] },
    registered: { kinds: ['array'], items: { kinds: ['string'] } },
    stored: { kinds: ['array'], items: { kinds: ['string'] } },
    active: { oneOf: [{ kinds: ['string'] }, { kinds: ['null'] }] },
    registeredThen: { kinds: ['array'], items: { kinds: ['string'] } },
    storedThen: { kinds: ['array'], items: { kinds: ['string'] } },
    activeThen: { oneOf: [{ kinds: ['string'] }, { kinds: ['null'] }] },
    rewritten: { kinds: ['array'], items: { kinds: ['string'] } },
    registeredAfter: { kinds: ['array'], items: { kinds: ['string'] } },
    activeAfter: { oneOf: [{ kinds: ['string'] }, { kinds: ['null'] }] },
    sessionAfter: { kinds: ['boolean'] },
  },
  closed: [
    'why',
    'registered',
    'stored',
    'active',
    'registeredThen',
    'storedThen',
    'activeThen',
    'rewritten',
    'registeredAfter',
    'activeAfter',
    'sessionAfter',
  ],
};

const sessionRegistryCasesOpenWrittenElsewhereItemShape: Shape = {
  kinds: ['object'],
  required: ['why', 'open', 'written', 'shown'],
  members: {
    why: { kinds: ['string'] },
    open: { kinds: ['array'], items: {} },
    written: { oneOf: [{ kinds: ['string'] }, { kinds: ['null'] }] },
    shown: { kinds: ['array'], items: { kinds: ['string'] } },
  },
  closed: ['why', 'open', 'written', 'shown'],
};

const sessionRegistryCasesViewedWrittenElsewhereItemShape: Shape = {
  kinds: ['object'],
  required: ['why', 'viewed', 'written', 'viewedAfter'],
  members: {
    why: { kinds: ['string'] },
    viewed: { oneOf: [{ kinds: ['string'] }, { kinds: ['null'] }] },
    written: { oneOf: [{ kinds: ['string'] }, { kinds: ['null'] }] },
    viewedAfter: { oneOf: [{ kinds: ['string'] }, { kinds: ['null'] }] },
  },
  closed: ['why', 'viewed', 'written', 'viewedAfter'],
};

const sessionRegistryCasesTableShape: Shape = {
  kinds: ['object'],
  required: [
    '$comment',
    'cases',
    'openResourceOrder',
    'activations',
    'forgets',
    'writtenElsewhere',
    'openWrittenElsewhere',
    'viewedWrittenElsewhere',
  ],
  members: {
    $comment: { kinds: ['string'] },
    cases: { kinds: ['array'], items: sessionRegistryCasesCasesItemShape },
    openResourceOrder: {
      kinds: ['array'],
      items: sessionRegistryCasesOpenResourceOrderItemShape,
    },
    activations: {
      kinds: ['array'],
      items: sessionRegistryCasesActivationsItemShape,
    },
    forgets: { kinds: ['array'], items: sessionRegistryCasesForgetsItemShape },
    writtenElsewhere: {
      kinds: ['array'],
      items: sessionRegistryCasesWrittenElsewhereItemShape,
    },
    openWrittenElsewhere: {
      kinds: ['array'],
      items: sessionRegistryCasesOpenWrittenElsewhereItemShape,
    },
    viewedWrittenElsewhere: {
      kinds: ['array'],
      items: sessionRegistryCasesViewedWrittenElsewhereItemShape,
    },
  },
  closed: [
    '$comment',
    'cases',
    'openResourceOrder',
    'activations',
    'forgets',
    'writtenElsewhere',
    'openWrittenElsewhere',
    'viewedWrittenElsewhere',
  ],
};

/** protocol/specs/src/session/registry-cases.json, read as its table's model. */
export function sessionRegistryCases(root: string): SessionRegistryCasesTable {
  return printed<SessionRegistryCasesTable>(
    root,
    'specs/src/session/registry-cases.json',
    sessionRegistryCasesTableShape,
  );
}

export type SessionRegistryErrorsCasesWhile = 'opening' | 'active';

export type SessionRegistryErrorsCasesOwn = {
  own: string;
};

export type SessionRegistryErrorsCasesTransport = {
  transport: string;
  message: string;
};

export type SessionRegistryErrorsCasesSaidItem =
  SessionRegistryErrorsCasesOwn | SessionRegistryErrorsCasesTransport;

export type SessionRegistryErrorsCasesCasesItem = {
  why: string;
  while: SessionRegistryErrorsCasesWhile;
  said: SessionRegistryErrorsCasesSaidItem[];
  registryErrors: string[];
  permissionDenied?: string;
};

export type SessionRegistryErrorsCasesClosingItem = {
  why: string;
  owed: boolean;
  registryErrors: string[];
};

export type SessionRegistryErrorsCasesTable = {
  $comment: string;
  cases: SessionRegistryErrorsCasesCasesItem[];
  closing: SessionRegistryErrorsCasesClosingItem[];
};

const sessionRegistryErrorsCasesWhileShape: Shape = {
  kinds: ['string'],
  enum: ['opening', 'active'],
};

const sessionRegistryErrorsCasesOwnShape: Shape = {
  kinds: ['object'],
  required: ['own'],
  members: {
    own: { kinds: ['string'] },
  },
  closed: ['own'],
};

const sessionRegistryErrorsCasesTransportShape: Shape = {
  kinds: ['object'],
  required: ['transport', 'message'],
  members: {
    transport: { kinds: ['string'] },
    message: { kinds: ['string'] },
  },
  closed: ['transport', 'message'],
};

const sessionRegistryErrorsCasesSaidItemShape: Shape = {
  oneOf: [
    sessionRegistryErrorsCasesOwnShape,
    sessionRegistryErrorsCasesTransportShape,
  ],
};

const sessionRegistryErrorsCasesCasesItemShape: Shape = {
  kinds: ['object'],
  required: ['why', 'while', 'said', 'registryErrors'],
  members: {
    why: { kinds: ['string'] },
    while: sessionRegistryErrorsCasesWhileShape,
    said: { kinds: ['array'], items: sessionRegistryErrorsCasesSaidItemShape },
    registryErrors: { kinds: ['array'], items: { kinds: ['string'] } },
    permissionDenied: { kinds: ['string'] },
  },
  closed: ['why', 'while', 'said', 'registryErrors', 'permissionDenied'],
};

const sessionRegistryErrorsCasesClosingItemShape: Shape = {
  kinds: ['object'],
  required: ['why', 'owed', 'registryErrors'],
  members: {
    why: { kinds: ['string'] },
    owed: { kinds: ['boolean'] },
    registryErrors: { kinds: ['array'], items: { kinds: ['string'] } },
  },
  closed: ['why', 'owed', 'registryErrors'],
};

const sessionRegistryErrorsCasesTableShape: Shape = {
  kinds: ['object'],
  required: ['$comment', 'cases', 'closing'],
  members: {
    $comment: { kinds: ['string'] },
    cases: {
      kinds: ['array'],
      items: sessionRegistryErrorsCasesCasesItemShape,
    },
    closing: {
      kinds: ['array'],
      items: sessionRegistryErrorsCasesClosingItemShape,
    },
  },
  closed: ['$comment', 'cases', 'closing'],
};

/** protocol/specs/src/session/registry-errors-cases.json, read as its table's model. */
export function sessionRegistryErrorsCases(
  root: string,
): SessionRegistryErrorsCasesTable {
  return printed<SessionRegistryErrorsCasesTable>(
    root,
    'specs/src/session/registry-errors-cases.json',
    sessionRegistryErrorsCasesTableShape,
  );
}

export type SessionStoredKeysItem = {
  member: string;
  key: string;
  docs: string;
};

export type SessionStoredSessionKeyPrefix = {
  prefix: string;
  docs: string;
};

export type SessionStoredExample = {
  kbId: string;
  did: string;
  key: string;
};

export type SessionStoredLastEventIdKeyPrefix = {
  prefix: string;
  docs: string;
  example: SessionStoredExample;
};

export type SessionStoredCacheKeyPrefixExample = {
  kbId: string;
  did: string;
  query: string;
  key: string;
};

export type SessionStoredCacheKeyPrefix = {
  prefix: string;
  docs: string;
  example: SessionStoredCacheKeyPrefixExample;
};

export type SessionStoredWholeKey = {
  key: string;
  docs: string;
};

export type SessionStoredTable = {
  $comment: string;
  keys: SessionStoredKeysItem[];
  sessionKeyPrefix: SessionStoredSessionKeyPrefix;
  lastEventIdKeyPrefix: SessionStoredLastEventIdKeyPrefix;
  cacheKeyPrefix: SessionStoredCacheKeyPrefix;
  wholeKey: SessionStoredWholeKey;
  storedSession: Json;
  pendingAuthorization: Json;
  openResource: Json;
  cacheDocument: Json;
  lastEventIds: Json;
};

const sessionStoredKeysItemShape: Shape = {
  kinds: ['object'],
  required: ['member', 'key', 'docs'],
  members: {
    member: { kinds: ['string'] },
    key: { kinds: ['string'] },
    docs: { kinds: ['string'] },
  },
  closed: ['member', 'key', 'docs'],
};

const sessionStoredSessionKeyPrefixShape: Shape = {
  kinds: ['object'],
  required: ['prefix', 'docs'],
  members: {
    prefix: { kinds: ['string'] },
    docs: { kinds: ['string'] },
  },
  closed: ['prefix', 'docs'],
};

const sessionStoredExampleShape: Shape = {
  kinds: ['object'],
  required: ['kbId', 'did', 'key'],
  members: {
    kbId: { kinds: ['string'] },
    did: { kinds: ['string'] },
    key: { kinds: ['string'] },
  },
  closed: ['kbId', 'did', 'key'],
};

const sessionStoredLastEventIdKeyPrefixShape: Shape = {
  kinds: ['object'],
  required: ['prefix', 'docs', 'example'],
  members: {
    prefix: { kinds: ['string'] },
    docs: { kinds: ['string'] },
    example: sessionStoredExampleShape,
  },
  closed: ['prefix', 'docs', 'example'],
};

const sessionStoredCacheKeyPrefixExampleShape: Shape = {
  kinds: ['object'],
  required: ['kbId', 'did', 'query', 'key'],
  members: {
    kbId: { kinds: ['string'] },
    did: { kinds: ['string'] },
    query: { kinds: ['string'] },
    key: { kinds: ['string'] },
  },
  closed: ['kbId', 'did', 'query', 'key'],
};

const sessionStoredCacheKeyPrefixShape: Shape = {
  kinds: ['object'],
  required: ['prefix', 'docs', 'example'],
  members: {
    prefix: { kinds: ['string'] },
    docs: { kinds: ['string'] },
    example: sessionStoredCacheKeyPrefixExampleShape,
  },
  closed: ['prefix', 'docs', 'example'],
};

const sessionStoredWholeKeyShape: Shape = {
  kinds: ['object'],
  required: ['key', 'docs'],
  members: {
    key: { kinds: ['string'] },
    docs: { kinds: ['string'] },
  },
  closed: ['key', 'docs'],
};

const sessionStoredTableShape: Shape = {
  kinds: ['object'],
  required: [
    '$comment',
    'keys',
    'sessionKeyPrefix',
    'lastEventIdKeyPrefix',
    'cacheKeyPrefix',
    'wholeKey',
    'storedSession',
    'pendingAuthorization',
    'openResource',
    'cacheDocument',
    'lastEventIds',
  ],
  members: {
    $comment: { kinds: ['string'] },
    keys: { kinds: ['array'], items: sessionStoredKeysItemShape },
    sessionKeyPrefix: sessionStoredSessionKeyPrefixShape,
    lastEventIdKeyPrefix: sessionStoredLastEventIdKeyPrefixShape,
    cacheKeyPrefix: sessionStoredCacheKeyPrefixShape,
    wholeKey: sessionStoredWholeKeyShape,
    storedSession: { kinds: ['object', 'boolean'] },
    pendingAuthorization: { kinds: ['object', 'boolean'] },
    openResource: { kinds: ['object', 'boolean'] },
    cacheDocument: {},
    lastEventIds: { kinds: ['object', 'boolean'] },
  },
  closed: [
    '$comment',
    'keys',
    'sessionKeyPrefix',
    'lastEventIdKeyPrefix',
    'cacheKeyPrefix',
    'wholeKey',
    'storedSession',
    'pendingAuthorization',
    'openResource',
    'cacheDocument',
    'lastEventIds',
  ],
};

/** protocol/specs/src/session/stored.json, read as its table's model. */
export function sessionStored(root: string): SessionStoredTable {
  return printed<SessionStoredTable>(
    root,
    'specs/src/session/stored.json',
    sessionStoredTableShape,
  );
}

export type SignInStoreCasesSystem = 'macos' | 'windows' | 'other';

export type SignInStoreCasesCasesItem = {
  why: string;
  os: SignInStoreCasesSystem;
  home: string | null;
  xdgStateHome: string | null;
  localAppData?: string;
  dir: string | null;
};

export type SignInStoreCasesKept = {
  token: string;
  refreshToken: string;
};

export type SignInStoreCasesWhen = 'before' | 'during';

export type SignInStoreCasesDoes = 'renews' | 'signs-out';

export type SignInStoreCasesMeanwhile = {
  when: SignInStoreCasesWhen;
  does: SignInStoreCasesDoes;
  theirs?: SignInStoreCasesKept;
};

export type SignInStoreCasesIssues = {
  token: string;
  refreshToken?: string;
};

export type SignInStoreCasesRenewalsItem = {
  why: string;
  kept: SignInStoreCasesKept;
  holding: string | null;
  meanwhile: SignInStoreCasesMeanwhile | null;
  expired: string[];
  issues: SignInStoreCasesIssues;
  spends: string | null;
  leaves: SignInStoreCasesKept | null;
  gives: string | null;
};

export type SignInStoreCasesLayoutItem = {
  why: string;
  read: string;
  written: string | null;
};

export type SignInStoreCasesTable = {
  $comment: string;
  cases: SignInStoreCasesCasesItem[];
  renewals: SignInStoreCasesRenewalsItem[];
  layout: SignInStoreCasesLayoutItem[];
};

const signInStoreCasesSystemShape: Shape = {
  kinds: ['string'],
  enum: ['macos', 'windows', 'other'],
};

const signInStoreCasesCasesItemShape: Shape = {
  kinds: ['object'],
  required: ['why', 'os', 'home', 'xdgStateHome', 'dir'],
  members: {
    why: { kinds: ['string'] },
    os: signInStoreCasesSystemShape,
    home: { oneOf: [{ kinds: ['string'] }, { kinds: ['null'] }] },
    xdgStateHome: { oneOf: [{ kinds: ['string'] }, { kinds: ['null'] }] },
    localAppData: { kinds: ['string'] },
    dir: { oneOf: [{ kinds: ['string'] }, { kinds: ['null'] }] },
  },
  closed: ['why', 'os', 'home', 'xdgStateHome', 'localAppData', 'dir'],
};

const signInStoreCasesKeptShape: Shape = {
  kinds: ['object'],
  required: ['token', 'refreshToken'],
  members: {
    token: { kinds: ['string'] },
    refreshToken: { kinds: ['string'] },
  },
  closed: ['token', 'refreshToken'],
};

const signInStoreCasesWhenShape: Shape = {
  kinds: ['string'],
  enum: ['before', 'during'],
};

const signInStoreCasesDoesShape: Shape = {
  kinds: ['string'],
  enum: ['renews', 'signs-out'],
};

const signInStoreCasesMeanwhileShape: Shape = {
  kinds: ['object'],
  required: ['when', 'does'],
  members: {
    when: signInStoreCasesWhenShape,
    does: signInStoreCasesDoesShape,
    theirs: signInStoreCasesKeptShape,
  },
  closed: ['when', 'does', 'theirs'],
};

const signInStoreCasesIssuesShape: Shape = {
  kinds: ['object'],
  required: ['token'],
  members: {
    token: { kinds: ['string'] },
    refreshToken: { kinds: ['string'] },
  },
  closed: ['token', 'refreshToken'],
};

const signInStoreCasesRenewalsItemShape: Shape = {
  kinds: ['object'],
  required: [
    'why',
    'kept',
    'holding',
    'meanwhile',
    'expired',
    'issues',
    'spends',
    'leaves',
    'gives',
  ],
  members: {
    why: { kinds: ['string'] },
    kept: signInStoreCasesKeptShape,
    holding: { oneOf: [{ kinds: ['string'] }, { kinds: ['null'] }] },
    meanwhile: { oneOf: [signInStoreCasesMeanwhileShape, { kinds: ['null'] }] },
    expired: { kinds: ['array'], items: { kinds: ['string'] } },
    issues: signInStoreCasesIssuesShape,
    spends: { oneOf: [{ kinds: ['string'] }, { kinds: ['null'] }] },
    leaves: { oneOf: [signInStoreCasesKeptShape, { kinds: ['null'] }] },
    gives: { oneOf: [{ kinds: ['string'] }, { kinds: ['null'] }] },
  },
  closed: [
    'why',
    'kept',
    'holding',
    'meanwhile',
    'expired',
    'issues',
    'spends',
    'leaves',
    'gives',
  ],
};

const signInStoreCasesLayoutItemShape: Shape = {
  kinds: ['object'],
  required: ['why', 'read', 'written'],
  members: {
    why: { kinds: ['string'] },
    read: { kinds: ['string'] },
    written: { oneOf: [{ kinds: ['string'] }, { kinds: ['null'] }] },
  },
  closed: ['why', 'read', 'written'],
};

const signInStoreCasesTableShape: Shape = {
  kinds: ['object'],
  required: ['$comment', 'cases', 'renewals', 'layout'],
  members: {
    $comment: { kinds: ['string'] },
    cases: { kinds: ['array'], items: signInStoreCasesCasesItemShape },
    renewals: { kinds: ['array'], items: signInStoreCasesRenewalsItemShape },
    layout: { kinds: ['array'], items: signInStoreCasesLayoutItemShape },
  },
  closed: ['$comment', 'cases', 'renewals', 'layout'],
};

/** protocol/specs/src/sign-in-store/cases.json, read as its table's model. */
export function signInStoreCases(root: string): SignInStoreCasesTable {
  return printed<SignInStoreCasesTable>(
    root,
    'specs/src/sign-in-store/cases.json',
    signInStoreCasesTableShape,
  );
}

/** protocol/specs/src/sign-in-store/names.json, read as its table's model. */
export function signInStoreNames(
  root: string,
): components['schemas']['SignInStoreNames'] {
  return printed<components['schemas']['SignInStoreNames']>(
    root,
    'specs/src/sign-in-store/names.json',
    { ref: 'SignInStoreNames' },
  );
}

/** protocol/specs/src/sign-in-store/owner-only.json, read as its table's model. */
export function signInStoreOwnerOnly(
  root: string,
): components['schemas']['SignInStoreOwnerOnly'] {
  return printed<components['schemas']['SignInStoreOwnerOnly']>(
    root,
    'specs/src/sign-in-store/owner-only.json',
    { ref: 'SignInStoreOwnerOnly' },
  );
}

const smelterAppliedBusRegistryKindShape: Shape = {
  kinds: ['string'],
  enum: ['resource', 'vocabulary', 'principal', 'conversation'],
};

const smelterAppliedTableShape: Shape = {
  kinds: ['object'],
  required: ['$comment', 'follows', 'events'],
  members: {
    $comment: { kinds: ['string'] },
    follows: { kinds: ['array'], items: smelterAppliedBusRegistryKindShape },
    events: { kinds: ['array'], items: { kinds: ['string'] } },
  },
  closed: ['$comment', 'follows', 'events'],
};

/** protocol/specs/src/smelter/applied.json, read as its table's model. */
export function smelterApplied(root: string): tables['SmelterApplied'] {
  return printed<tables['SmelterApplied']>(
    root,
    'specs/src/smelter/applied.json',
    smelterAppliedTableShape,
  );
}

const smelterMessagesLogLevelShape: Shape = {
  kinds: ['string'],
  enum: ['error', 'warn', 'info', 'http', 'debug'],
};

const smelterMessagesLoggedItemShape: Shape = {
  kinds: ['object'],
  required: ['name', 'level', 'situation', 'message', 'fields', 'carries'],
  members: {
    name: { kinds: ['string'] },
    level: smelterMessagesLogLevelShape,
    situation: { kinds: ['string'] },
    message: { kinds: ['string'] },
    fields: { kinds: ['object'], values: { kinds: ['string'] } },
    carries: { kinds: ['array'], items: { kinds: ['string'] } },
  },
  closed: ['name', 'level', 'situation', 'message', 'fields', 'carries'],
};

const smelterMessagesTableShape: Shape = {
  kinds: ['object'],
  required: ['$comment', 'logged'],
  members: {
    $comment: { kinds: ['string'] },
    logged: { kinds: ['array'], items: smelterMessagesLoggedItemShape },
  },
  closed: ['$comment', 'logged'],
};

/** protocol/specs/src/smelter/messages.json, read as its table's model. */
export function smelterMessages(root: string): tables['SmelterMessages'] {
  return printed<tables['SmelterMessages']>(
    root,
    'specs/src/smelter/messages.json',
    smelterMessagesTableShape,
  );
}

export type SmelterReconcileCasesResourcesItem = {
  id: string;
  checksum?: string;
  mediaType?: string;
  anchoredTextChecksum?: string;
  entityTypes: string[];
};

export type SmelterReconcileCasesDeclinedItem = {
  id: string;
  checksum: string;
  mediaType: string;
  anchoredTextChecksum?: string;
};

export type SmelterReconcileCasesAnnotationsItem = {
  id: string;
  entityTypes: string[];
};

export type SmelterReconcileCasesIndex = {
  resources: SmelterReconcileCasesResourcesItem[];
  declined: SmelterReconcileCasesDeclinedItem[];
  annotations: SmelterReconcileCasesAnnotationsItem[];
};

export type SmelterReconcileCasesAnchoredText = {
  checksum: string;
  contentChecksum: string;
};

export type SmelterReconcileCasesItemAnnotationsItem = {
  id: string;
  quote: string;
  entityTypes: string[];
};

export type SmelterReconcileCasesCatalogItem = {
  id: string;
  mediaType?: string;
  checksum?: string;
  anchoredText?: SmelterReconcileCasesAnchoredText;
  entityTypes: string[];
  annotations: SmelterReconcileCasesItemAnnotationsItem[];
};

export type SmelterReconcileCasesEmbed = {
  kind: 'embed';
  resource: string;
};

export type SmelterReconcileCasesRestamp = {
  kind: 'restamp';
  resource: string;
};

export type SmelterReconcileCasesPurge = {
  kind: 'purge';
  resource: string;
};

export type SmelterReconcileCasesEmbedAnnotation = {
  kind: 'embed-annotation';
  annotation: string;
  resource: string;
};

export type SmelterReconcileCasesPurgeAnnotation = {
  kind: 'purge-annotation';
  annotation: string;
};

export type SmelterReconcileCasesRestampAnnotation = {
  kind: 'restamp-annotation';
  annotation: string;
  resource: string;
};

export type SmelterReconcileCasesWorkItem =
  | SmelterReconcileCasesEmbed
  | SmelterReconcileCasesRestamp
  | SmelterReconcileCasesPurge
  | SmelterReconcileCasesEmbedAnnotation
  | SmelterReconcileCasesPurgeAnnotation
  | SmelterReconcileCasesRestampAnnotation;

export type SmelterReconcileCasesCasesItem = {
  why: string;
  index: SmelterReconcileCasesIndex;
  catalog: SmelterReconcileCasesCatalogItem[];
  work: SmelterReconcileCasesWorkItem[];
};

export type SmelterReconcileCasesTable = {
  $comment: string;
  cases: SmelterReconcileCasesCasesItem[];
};

const smelterReconcileCasesResourcesItemShape: Shape = {
  kinds: ['object'],
  required: ['id', 'entityTypes'],
  members: {
    id: { kinds: ['string'] },
    checksum: { kinds: ['string'] },
    mediaType: { kinds: ['string'] },
    anchoredTextChecksum: { kinds: ['string'] },
    entityTypes: { kinds: ['array'], items: { kinds: ['string'] } },
  },
  closed: [
    'id',
    'checksum',
    'mediaType',
    'anchoredTextChecksum',
    'entityTypes',
  ],
};

const smelterReconcileCasesDeclinedItemShape: Shape = {
  kinds: ['object'],
  required: ['id', 'checksum', 'mediaType'],
  members: {
    id: { kinds: ['string'] },
    checksum: { kinds: ['string'] },
    mediaType: { kinds: ['string'] },
    anchoredTextChecksum: { kinds: ['string'] },
  },
  closed: ['id', 'checksum', 'mediaType', 'anchoredTextChecksum'],
};

const smelterReconcileCasesAnnotationsItemShape: Shape = {
  kinds: ['object'],
  required: ['id', 'entityTypes'],
  members: {
    id: { kinds: ['string'] },
    entityTypes: { kinds: ['array'], items: { kinds: ['string'] } },
  },
  closed: ['id', 'entityTypes'],
};

const smelterReconcileCasesIndexShape: Shape = {
  kinds: ['object'],
  required: ['resources', 'declined', 'annotations'],
  members: {
    resources: {
      kinds: ['array'],
      items: smelterReconcileCasesResourcesItemShape,
    },
    declined: {
      kinds: ['array'],
      items: smelterReconcileCasesDeclinedItemShape,
    },
    annotations: {
      kinds: ['array'],
      items: smelterReconcileCasesAnnotationsItemShape,
    },
  },
  closed: ['resources', 'declined', 'annotations'],
};

const smelterReconcileCasesAnchoredTextShape: Shape = {
  kinds: ['object'],
  required: ['checksum', 'contentChecksum'],
  members: {
    checksum: { kinds: ['string'] },
    contentChecksum: { kinds: ['string'] },
  },
  closed: ['checksum', 'contentChecksum'],
};

const smelterReconcileCasesItemAnnotationsItemShape: Shape = {
  kinds: ['object'],
  required: ['id', 'quote', 'entityTypes'],
  members: {
    id: { kinds: ['string'] },
    quote: { kinds: ['string'] },
    entityTypes: { kinds: ['array'], items: { kinds: ['string'] } },
  },
  closed: ['id', 'quote', 'entityTypes'],
};

const smelterReconcileCasesCatalogItemShape: Shape = {
  kinds: ['object'],
  required: ['id', 'entityTypes', 'annotations'],
  members: {
    id: { kinds: ['string'] },
    mediaType: { kinds: ['string'] },
    checksum: { kinds: ['string'] },
    anchoredText: smelterReconcileCasesAnchoredTextShape,
    entityTypes: { kinds: ['array'], items: { kinds: ['string'] } },
    annotations: {
      kinds: ['array'],
      items: smelterReconcileCasesItemAnnotationsItemShape,
    },
  },
  closed: [
    'id',
    'mediaType',
    'checksum',
    'anchoredText',
    'entityTypes',
    'annotations',
  ],
};

const smelterReconcileCasesEmbedShape: Shape = {
  kinds: ['object'],
  required: ['kind', 'resource'],
  members: {
    kind: { enum: ['embed'] },
    resource: { kinds: ['string'] },
  },
  closed: ['kind', 'resource'],
};

const smelterReconcileCasesRestampShape: Shape = {
  kinds: ['object'],
  required: ['kind', 'resource'],
  members: {
    kind: { enum: ['restamp'] },
    resource: { kinds: ['string'] },
  },
  closed: ['kind', 'resource'],
};

const smelterReconcileCasesPurgeShape: Shape = {
  kinds: ['object'],
  required: ['kind', 'resource'],
  members: {
    kind: { enum: ['purge'] },
    resource: { kinds: ['string'] },
  },
  closed: ['kind', 'resource'],
};

const smelterReconcileCasesEmbedAnnotationShape: Shape = {
  kinds: ['object'],
  required: ['kind', 'annotation', 'resource'],
  members: {
    kind: { enum: ['embed-annotation'] },
    annotation: { kinds: ['string'] },
    resource: { kinds: ['string'] },
  },
  closed: ['kind', 'annotation', 'resource'],
};

const smelterReconcileCasesPurgeAnnotationShape: Shape = {
  kinds: ['object'],
  required: ['kind', 'annotation'],
  members: {
    kind: { enum: ['purge-annotation'] },
    annotation: { kinds: ['string'] },
  },
  closed: ['kind', 'annotation'],
};

const smelterReconcileCasesRestampAnnotationShape: Shape = {
  kinds: ['object'],
  required: ['kind', 'annotation', 'resource'],
  members: {
    kind: { enum: ['restamp-annotation'] },
    annotation: { kinds: ['string'] },
    resource: { kinds: ['string'] },
  },
  closed: ['kind', 'annotation', 'resource'],
};

const smelterReconcileCasesWorkItemShape: Shape = {
  oneOf: [
    smelterReconcileCasesEmbedShape,
    smelterReconcileCasesRestampShape,
    smelterReconcileCasesPurgeShape,
    smelterReconcileCasesEmbedAnnotationShape,
    smelterReconcileCasesPurgeAnnotationShape,
    smelterReconcileCasesRestampAnnotationShape,
  ],
};

const smelterReconcileCasesCasesItemShape: Shape = {
  kinds: ['object'],
  required: ['why', 'index', 'catalog', 'work'],
  members: {
    why: { kinds: ['string'] },
    index: smelterReconcileCasesIndexShape,
    catalog: { kinds: ['array'], items: smelterReconcileCasesCatalogItemShape },
    work: { kinds: ['array'], items: smelterReconcileCasesWorkItemShape },
  },
  closed: ['why', 'index', 'catalog', 'work'],
};

const smelterReconcileCasesTableShape: Shape = {
  kinds: ['object'],
  required: ['$comment', 'cases'],
  members: {
    $comment: { kinds: ['string'] },
    cases: { kinds: ['array'], items: smelterReconcileCasesCasesItemShape },
  },
  closed: ['$comment', 'cases'],
};

/** protocol/specs/src/smelter/reconcile-cases.json, read as its table's model. */
export function smelterReconcileCases(
  root: string,
): SmelterReconcileCasesTable {
  return printed<SmelterReconcileCasesTable>(
    root,
    'specs/src/smelter/reconcile-cases.json',
    smelterReconcileCasesTableShape,
  );
}

export type StackCasesSchema =
  | 'Inference'
  | 'Issuer'
  | 'KnowledgeIndex'
  | 'ProjectConfig'
  | 'StackKnowledgeBase'
  | 'VectorStore'
  | 'WorkerPool';

export type StackCasesPatchAccepted = {
  why: string;
  schema: StackCasesSchema;
  base: string;
  patch: Json;
  verdict: 'accepted';
};

export type StackCasesReason =
  | 'unknown-field'
  | 'missing-required'
  | 'wrong-type'
  | 'not-allowed'
  | 'exactly-one';

export type StackCasesPatchRefused = {
  why: string;
  schema: StackCasesSchema;
  base: string;
  patch: Json;
  verdict: 'refused';
  at: string;
  reason: StackCasesReason;
};

export type StackCasesDocumentAccepted = {
  why: string;
  schema: StackCasesSchema;
  document: string;
  verdict: 'accepted';
};

export type StackCasesDocumentRefused = {
  why: string;
  schema: StackCasesSchema;
  document: string;
  verdict: 'refused';
  at: string;
  reason: StackCasesReason;
};

export type StackCasesCasesItem =
  | StackCasesPatchAccepted
  | StackCasesPatchRefused
  | StackCasesDocumentAccepted
  | StackCasesDocumentRefused;

export type StackCasesTable = {
  $comment: string;
  cases: StackCasesCasesItem[];
};

const stackCasesSchemaShape: Shape = {
  kinds: ['string'],
  enum: [
    'Inference',
    'Issuer',
    'KnowledgeIndex',
    'ProjectConfig',
    'StackKnowledgeBase',
    'VectorStore',
    'WorkerPool',
  ],
};

const stackCasesPatchAcceptedShape: Shape = {
  kinds: ['object'],
  required: ['why', 'schema', 'base', 'patch', 'verdict'],
  members: {
    why: { kinds: ['string'] },
    schema: stackCasesSchemaShape,
    base: { kinds: ['string'] },
    patch: {},
    verdict: { enum: ['accepted'] },
  },
  closed: ['why', 'schema', 'base', 'patch', 'verdict'],
};

const stackCasesReasonShape: Shape = {
  kinds: ['string'],
  enum: [
    'unknown-field',
    'missing-required',
    'wrong-type',
    'not-allowed',
    'exactly-one',
  ],
};

const stackCasesPatchRefusedShape: Shape = {
  kinds: ['object'],
  required: ['why', 'schema', 'base', 'patch', 'verdict', 'at', 'reason'],
  members: {
    why: { kinds: ['string'] },
    schema: stackCasesSchemaShape,
    base: { kinds: ['string'] },
    patch: {},
    verdict: { enum: ['refused'] },
    at: { kinds: ['string'] },
    reason: stackCasesReasonShape,
  },
  closed: ['why', 'schema', 'base', 'patch', 'verdict', 'at', 'reason'],
};

const stackCasesDocumentAcceptedShape: Shape = {
  kinds: ['object'],
  required: ['why', 'schema', 'document', 'verdict'],
  members: {
    why: { kinds: ['string'] },
    schema: stackCasesSchemaShape,
    document: { kinds: ['string'] },
    verdict: { enum: ['accepted'] },
  },
  closed: ['why', 'schema', 'document', 'verdict'],
};

const stackCasesDocumentRefusedShape: Shape = {
  kinds: ['object'],
  required: ['why', 'schema', 'document', 'verdict', 'at', 'reason'],
  members: {
    why: { kinds: ['string'] },
    schema: stackCasesSchemaShape,
    document: { kinds: ['string'] },
    verdict: { enum: ['refused'] },
    at: { kinds: ['string'] },
    reason: stackCasesReasonShape,
  },
  closed: ['why', 'schema', 'document', 'verdict', 'at', 'reason'],
};

const stackCasesCasesItemShape: Shape = {
  oneOf: [
    stackCasesPatchAcceptedShape,
    stackCasesPatchRefusedShape,
    stackCasesDocumentAcceptedShape,
    stackCasesDocumentRefusedShape,
  ],
};

const stackCasesTableShape: Shape = {
  kinds: ['object'],
  required: ['$comment', 'cases'],
  members: {
    $comment: { kinds: ['string'] },
    cases: { kinds: ['array'], items: stackCasesCasesItemShape },
  },
  closed: ['$comment', 'cases'],
};

/** protocol/specs/src/stack/cases.json, read as its table's model. */
export function stackCases(root: string): StackCasesTable {
  return printed<StackCasesTable>(
    root,
    'specs/src/stack/cases.json',
    stackCasesTableShape,
  );
}

const stewardFollowedTableShape: Shape = {
  kinds: ['object'],
  required: ['$comment', 'events'],
  members: {
    $comment: { kinds: ['string'] },
    events: { kinds: ['array'], items: { kinds: ['string'] } },
  },
  closed: ['$comment', 'events'],
};

/** protocol/specs/src/steward/followed.json, read as its table's model. */
export function stewardFollowed(root: string): tables['StewardFollowed'] {
  return printed<tables['StewardFollowed']>(
    root,
    'specs/src/steward/followed.json',
    stewardFollowedTableShape,
  );
}

export type StewardIdCasesCasesItem = {
  why: string;
  rule: string;
  resourceId: string;
  checksum: string;
  number: number;
  id: string;
};

export type StewardIdCasesTable = {
  $comment: string;
  cases: StewardIdCasesCasesItem[];
};

const stewardIdCasesCasesItemShape: Shape = {
  kinds: ['object'],
  required: ['why', 'rule', 'resourceId', 'checksum', 'number', 'id'],
  members: {
    why: { kinds: ['string'] },
    rule: { kinds: ['string'] },
    resourceId: { kinds: ['string'] },
    checksum: { kinds: ['string'] },
    number: { kinds: ['integer'] },
    id: { kinds: ['string'] },
  },
  closed: ['why', 'rule', 'resourceId', 'checksum', 'number', 'id'],
};

const stewardIdCasesTableShape: Shape = {
  kinds: ['object'],
  required: ['$comment', 'cases'],
  members: {
    $comment: { kinds: ['string'] },
    cases: { kinds: ['array'], items: stewardIdCasesCasesItemShape },
  },
  closed: ['$comment', 'cases'],
};

/** protocol/specs/src/steward/id-cases.json, read as its table's model. */
export function stewardIdCases(root: string): StewardIdCasesTable {
  return printed<StewardIdCasesTable>(
    root,
    'specs/src/steward/id-cases.json',
    stewardIdCasesTableShape,
  );
}

export type StewardLookCasesResource = {
  textSource: string;
  archived: boolean;
  text: boolean;
};

export type StewardLookCasesStatus =
  'pending' | 'running' | 'complete' | 'failed' | 'cancelled';

export type StewardLookCasesFailureClass =
  'transient' | 'deterministic' | 'withheld';

export type StewardLookCasesAbout = 'these' | 'others';

export type StewardLookCasesQueueItem = {
  job: string;
  status: StewardLookCasesStatus;
  byName?: true;
  byHand?: true;
  stopAsked?: true;
  completedAt?: string;
  failureClass?: StewardLookCasesFailureClass;
  about?: StewardLookCasesAbout;
};

export type StewardLookCasesEvent =
  | 'job:assigned'
  | 'job:released'
  | 'job:completed'
  | 'job:failed'
  | 'job:cancelled';

export type StewardLookCasesLogItem = {
  job: string;
  event: StewardLookCasesEvent;
  at: string;
  failureClass?: StewardLookCasesFailureClass;
  willRetry?: boolean;
  about?: StewardLookCasesAbout;
};

export type StewardLookCasesNothing = {
  nothing: true;
};

export type StewardLookCasesWaits = {
  waits: string;
};

export type StewardLookCasesAsks = {
  asks: string;
};

export type StewardLookCasesLater = {
  later: string;
};

export type StewardLookCasesGivesUp = {
  givesUp: string;
};

export type StewardLookCasesDoes =
  | StewardLookCasesNothing
  | StewardLookCasesWaits
  | StewardLookCasesAsks
  | StewardLookCasesLater
  | StewardLookCasesGivesUp;

export type StewardLookCasesCasesItem = {
  why: string;
  rule: string;
  resource?: StewardLookCasesResource;
  queue: StewardLookCasesQueueItem[];
  log: StewardLookCasesLogItem[];
  does: StewardLookCasesDoes;
};

export type StewardLookCasesTable = {
  $comment: string;
  now: string;
  cases: StewardLookCasesCasesItem[];
};

const stewardLookCasesResourceShape: Shape = {
  kinds: ['object'],
  required: ['textSource', 'archived', 'text'],
  members: {
    textSource: { kinds: ['string'] },
    archived: { kinds: ['boolean'] },
    text: { kinds: ['boolean'] },
  },
  closed: ['textSource', 'archived', 'text'],
};

const stewardLookCasesStatusShape: Shape = {
  kinds: ['string'],
  enum: ['pending', 'running', 'complete', 'failed', 'cancelled'],
};

const stewardLookCasesFailureClassShape: Shape = {
  kinds: ['string'],
  enum: ['transient', 'deterministic', 'withheld'],
};

const stewardLookCasesAboutShape: Shape = {
  kinds: ['string'],
  enum: ['these', 'others'],
};

const stewardLookCasesQueueItemShape: Shape = {
  kinds: ['object'],
  required: ['job', 'status'],
  members: {
    job: { kinds: ['string'] },
    status: stewardLookCasesStatusShape,
    byName: { enum: [true] },
    byHand: { enum: [true] },
    stopAsked: { enum: [true] },
    completedAt: { kinds: ['string'] },
    failureClass: stewardLookCasesFailureClassShape,
    about: stewardLookCasesAboutShape,
  },
  closed: [
    'job',
    'status',
    'byName',
    'byHand',
    'stopAsked',
    'completedAt',
    'failureClass',
    'about',
  ],
};

const stewardLookCasesEventShape: Shape = {
  kinds: ['string'],
  enum: [
    'job:assigned',
    'job:released',
    'job:completed',
    'job:failed',
    'job:cancelled',
  ],
};

const stewardLookCasesLogItemShape: Shape = {
  kinds: ['object'],
  required: ['job', 'event', 'at'],
  members: {
    job: { kinds: ['string'] },
    event: stewardLookCasesEventShape,
    at: { kinds: ['string'] },
    failureClass: stewardLookCasesFailureClassShape,
    willRetry: { kinds: ['boolean'] },
    about: stewardLookCasesAboutShape,
  },
  closed: ['job', 'event', 'at', 'failureClass', 'willRetry', 'about'],
};

const stewardLookCasesNothingShape: Shape = {
  kinds: ['object'],
  required: ['nothing'],
  members: {
    nothing: { enum: [true] },
  },
  closed: ['nothing'],
};

const stewardLookCasesWaitsShape: Shape = {
  kinds: ['object'],
  required: ['waits'],
  members: {
    waits: { kinds: ['string'] },
  },
  closed: ['waits'],
};

const stewardLookCasesAsksShape: Shape = {
  kinds: ['object'],
  required: ['asks'],
  members: {
    asks: { kinds: ['string'] },
  },
  closed: ['asks'],
};

const stewardLookCasesLaterShape: Shape = {
  kinds: ['object'],
  required: ['later'],
  members: {
    later: { kinds: ['string'] },
  },
  closed: ['later'],
};

const stewardLookCasesGivesUpShape: Shape = {
  kinds: ['object'],
  required: ['givesUp'],
  members: {
    givesUp: { kinds: ['string'] },
  },
  closed: ['givesUp'],
};

const stewardLookCasesDoesShape: Shape = {
  oneOf: [
    stewardLookCasesNothingShape,
    stewardLookCasesWaitsShape,
    stewardLookCasesAsksShape,
    stewardLookCasesLaterShape,
    stewardLookCasesGivesUpShape,
  ],
};

const stewardLookCasesCasesItemShape: Shape = {
  kinds: ['object'],
  required: ['why', 'rule', 'queue', 'log', 'does'],
  members: {
    why: { kinds: ['string'] },
    rule: { kinds: ['string'] },
    resource: stewardLookCasesResourceShape,
    queue: { kinds: ['array'], items: stewardLookCasesQueueItemShape },
    log: { kinds: ['array'], items: stewardLookCasesLogItemShape },
    does: stewardLookCasesDoesShape,
  },
  closed: ['why', 'rule', 'resource', 'queue', 'log', 'does'],
};

const stewardLookCasesTableShape: Shape = {
  kinds: ['object'],
  required: ['$comment', 'now', 'cases'],
  members: {
    $comment: { kinds: ['string'] },
    now: { kinds: ['string'] },
    cases: { kinds: ['array'], items: stewardLookCasesCasesItemShape },
  },
  closed: ['$comment', 'now', 'cases'],
};

/** protocol/specs/src/steward/look-cases.json, read as its table's model. */
export function stewardLookCases(root: string): StewardLookCasesTable {
  return printed<StewardLookCasesTable>(
    root,
    'specs/src/steward/look-cases.json',
    stewardLookCasesTableShape,
  );
}

export type StewardPauseCasesStatus =
  'pending' | 'running' | 'complete' | 'failed' | 'cancelled';

export type StewardPauseCasesFailureClass =
  'transient' | 'deterministic' | 'withheld';

export type StewardPauseCasesQueueItem = {
  rule?: string;
  status: StewardPauseCasesStatus;
  stopAsked?: true;
  completedAt?: string;
  failureClass?: StewardPauseCasesFailureClass;
};

export type StewardPauseCasesAsksFor = 'everything' | 'one' | 'nothing';

export type StewardPauseCasesRulesItem = {
  rule: string;
  asksFor: StewardPauseCasesAsksFor;
};

export type StewardPauseCasesCasesItem = {
  why: string;
  queue: StewardPauseCasesQueueItem[];
  rules: StewardPauseCasesRulesItem[];
};

export type StewardPauseCasesTable = {
  $comment: string;
  cases: StewardPauseCasesCasesItem[];
};

const stewardPauseCasesStatusShape: Shape = {
  kinds: ['string'],
  enum: ['pending', 'running', 'complete', 'failed', 'cancelled'],
};

const stewardPauseCasesFailureClassShape: Shape = {
  kinds: ['string'],
  enum: ['transient', 'deterministic', 'withheld'],
};

const stewardPauseCasesQueueItemShape: Shape = {
  kinds: ['object'],
  required: ['status'],
  members: {
    rule: { kinds: ['string'] },
    status: stewardPauseCasesStatusShape,
    stopAsked: { enum: [true] },
    completedAt: { kinds: ['string'] },
    failureClass: stewardPauseCasesFailureClassShape,
  },
  closed: ['rule', 'status', 'stopAsked', 'completedAt', 'failureClass'],
};

const stewardPauseCasesAsksForShape: Shape = {
  kinds: ['string'],
  enum: ['everything', 'one', 'nothing'],
};

const stewardPauseCasesRulesItemShape: Shape = {
  kinds: ['object'],
  required: ['rule', 'asksFor'],
  members: {
    rule: { kinds: ['string'] },
    asksFor: stewardPauseCasesAsksForShape,
  },
  closed: ['rule', 'asksFor'],
};

const stewardPauseCasesCasesItemShape: Shape = {
  kinds: ['object'],
  required: ['why', 'queue', 'rules'],
  members: {
    why: { kinds: ['string'] },
    queue: { kinds: ['array'], items: stewardPauseCasesQueueItemShape },
    rules: { kinds: ['array'], items: stewardPauseCasesRulesItemShape },
  },
  closed: ['why', 'queue', 'rules'],
};

const stewardPauseCasesTableShape: Shape = {
  kinds: ['object'],
  required: ['$comment', 'cases'],
  members: {
    $comment: { kinds: ['string'] },
    cases: { kinds: ['array'], items: stewardPauseCasesCasesItemShape },
  },
  closed: ['$comment', 'cases'],
};

/** protocol/specs/src/steward/pause-cases.json, read as its table's model. */
export function stewardPauseCases(root: string): StewardPauseCasesTable {
  return printed<StewardPauseCasesTable>(
    root,
    'specs/src/steward/pause-cases.json',
    stewardPauseCasesTableShape,
  );
}

export type StewardRuleCasesStewardRulePart = {
  not?: true;
  word: string;
  of: string[];
};

export type StewardRuleCasesStewardRulesWaysItem = {
  name: string;
  where: StewardRuleCasesStewardRulePart[];
};

export type StewardRuleCasesStewardRulesDefinitionsItem = {
  word: string;
  of: string[];
  ways: StewardRuleCasesStewardRulesWaysItem[];
};

export type StewardRuleCasesStewardRulesHolds = {
  word: string;
  of: string[];
};

export type StewardRuleCasesJobType = 'mark' | 'yield';

export type StewardRuleCasesJobYield = 'resource' | 'anchored-text';

export type StewardRuleCasesStewardRulesMake = {
  jobType: StewardRuleCasesJobType;
  yields?: StewardRuleCasesJobYield;
  of: string[];
};

export type StewardRuleCasesStewardRulesFor = {
  word: 'creator';
  of: string[];
};

export type StewardRuleCasesStewardRulesRetry = {
  count: number;
  everyMs: number;
};

export type StewardRuleCasesStewardRulesRulesItem = {
  name: string;
  where: StewardRuleCasesStewardRulePart[];
  holds: StewardRuleCasesStewardRulesHolds;
  make: StewardRuleCasesStewardRulesMake;
  for: StewardRuleCasesStewardRulesFor;
  retry: StewardRuleCasesStewardRulesRetry;
};

export type StewardRuleCasesDisplay = {
  mediaType: string;
  checksum: string;
};

export type StewardRuleCasesRecordItem = {
  resourceId: string;
  archived: boolean;
  creator: string;
  display?: StewardRuleCasesDisplay;
  texts: string[];
};

export type StewardRuleCasesLacksItem = {
  rule: string;
  requester: string;
  contentChecksum: string;
  job: Json;
};

export type StewardRuleCasesCasesItem = {
  why: string;
  record: StewardRuleCasesRecordItem[];
  lacks: StewardRuleCasesLacksItem[];
};

export type StewardRuleCasesTable = {
  $comment: string;
  definitions: StewardRuleCasesStewardRulesDefinitionsItem[];
  rules: StewardRuleCasesStewardRulesRulesItem[];
  cases: StewardRuleCasesCasesItem[];
};

const stewardRuleCasesStewardRulePartShape: Shape = {
  kinds: ['object'],
  required: ['word', 'of'],
  members: {
    not: { enum: [true] },
    word: { kinds: ['string'] },
    of: { kinds: ['array'], items: { kinds: ['string'] } },
  },
  closed: ['not', 'word', 'of'],
};

const stewardRuleCasesStewardRulesWaysItemShape: Shape = {
  kinds: ['object'],
  required: ['name', 'where'],
  members: {
    name: { kinds: ['string'] },
    where: { kinds: ['array'], items: stewardRuleCasesStewardRulePartShape },
  },
  closed: ['name', 'where'],
};

const stewardRuleCasesStewardRulesDefinitionsItemShape: Shape = {
  kinds: ['object'],
  required: ['word', 'of', 'ways'],
  members: {
    word: { kinds: ['string'] },
    of: { kinds: ['array'], items: { kinds: ['string'] } },
    ways: {
      kinds: ['array'],
      items: stewardRuleCasesStewardRulesWaysItemShape,
    },
  },
  closed: ['word', 'of', 'ways'],
};

const stewardRuleCasesStewardRulesHoldsShape: Shape = {
  kinds: ['object'],
  required: ['word', 'of'],
  members: {
    word: { kinds: ['string'] },
    of: { kinds: ['array'], items: { kinds: ['string'] } },
  },
  closed: ['word', 'of'],
};

const stewardRuleCasesJobTypeShape: Shape = {
  kinds: ['string'],
  enum: ['mark', 'yield'],
};

const stewardRuleCasesJobYieldShape: Shape = {
  kinds: ['string'],
  enum: ['resource', 'anchored-text'],
};

const stewardRuleCasesStewardRulesMakeShape: Shape = {
  kinds: ['object'],
  required: ['jobType', 'of'],
  members: {
    jobType: stewardRuleCasesJobTypeShape,
    yields: stewardRuleCasesJobYieldShape,
    of: { kinds: ['array'], items: { kinds: ['string'] } },
  },
  closed: ['jobType', 'yields', 'of'],
};

const stewardRuleCasesStewardRulesForShape: Shape = {
  kinds: ['object'],
  required: ['word', 'of'],
  members: {
    word: { enum: ['creator'] },
    of: { kinds: ['array'], items: { kinds: ['string'] } },
  },
  closed: ['word', 'of'],
};

const stewardRuleCasesStewardRulesRetryShape: Shape = {
  kinds: ['object'],
  required: ['count', 'everyMs'],
  members: {
    count: { kinds: ['integer'] },
    everyMs: { kinds: ['integer'] },
  },
  closed: ['count', 'everyMs'],
};

const stewardRuleCasesStewardRulesRulesItemShape: Shape = {
  kinds: ['object'],
  required: ['name', 'where', 'holds', 'make', 'for', 'retry'],
  members: {
    name: { kinds: ['string'] },
    where: { kinds: ['array'], items: stewardRuleCasesStewardRulePartShape },
    holds: stewardRuleCasesStewardRulesHoldsShape,
    make: stewardRuleCasesStewardRulesMakeShape,
    for: stewardRuleCasesStewardRulesForShape,
    retry: stewardRuleCasesStewardRulesRetryShape,
  },
  closed: ['name', 'where', 'holds', 'make', 'for', 'retry'],
};

const stewardRuleCasesDisplayShape: Shape = {
  kinds: ['object'],
  required: ['mediaType', 'checksum'],
  members: {
    mediaType: { kinds: ['string'] },
    checksum: { kinds: ['string'] },
  },
  closed: ['mediaType', 'checksum'],
};

const stewardRuleCasesRecordItemShape: Shape = {
  kinds: ['object'],
  required: ['resourceId', 'archived', 'creator', 'texts'],
  members: {
    resourceId: { kinds: ['string'] },
    archived: { kinds: ['boolean'] },
    creator: { kinds: ['string'] },
    display: stewardRuleCasesDisplayShape,
    texts: { kinds: ['array'], items: { kinds: ['string'] } },
  },
  closed: ['resourceId', 'archived', 'creator', 'display', 'texts'],
};

const stewardRuleCasesLacksItemShape: Shape = {
  kinds: ['object'],
  required: ['rule', 'requester', 'contentChecksum', 'job'],
  members: {
    rule: { kinds: ['string'] },
    requester: { kinds: ['string'] },
    contentChecksum: { kinds: ['string'] },
    job: {},
  },
  closed: ['rule', 'requester', 'contentChecksum', 'job'],
};

const stewardRuleCasesCasesItemShape: Shape = {
  kinds: ['object'],
  required: ['why', 'record', 'lacks'],
  members: {
    why: { kinds: ['string'] },
    record: { kinds: ['array'], items: stewardRuleCasesRecordItemShape },
    lacks: { kinds: ['array'], items: stewardRuleCasesLacksItemShape },
  },
  closed: ['why', 'record', 'lacks'],
};

const stewardRuleCasesTableShape: Shape = {
  kinds: ['object'],
  required: ['$comment', 'definitions', 'rules', 'cases'],
  members: {
    $comment: { kinds: ['string'] },
    definitions: {
      kinds: ['array'],
      items: stewardRuleCasesStewardRulesDefinitionsItemShape,
    },
    rules: {
      kinds: ['array'],
      items: stewardRuleCasesStewardRulesRulesItemShape,
    },
    cases: { kinds: ['array'], items: stewardRuleCasesCasesItemShape },
  },
  closed: ['$comment', 'definitions', 'rules', 'cases'],
};

/** protocol/specs/src/steward/rule-cases.json, read as its table's model. */
export function stewardRuleCases(root: string): StewardRuleCasesTable {
  return printed<StewardRuleCasesTable>(
    root,
    'specs/src/steward/rule-cases.json',
    stewardRuleCasesTableShape,
  );
}

const stewardRulesStewardRulePartShape: Shape = {
  kinds: ['object'],
  required: ['word', 'of'],
  members: {
    not: { enum: [true] },
    word: { kinds: ['string'] },
    of: { kinds: ['array'], items: { kinds: ['string'] } },
  },
  closed: ['not', 'word', 'of'],
};

const stewardRulesWaysItemShape: Shape = {
  kinds: ['object'],
  required: ['name', 'where'],
  members: {
    name: { kinds: ['string'] },
    where: { kinds: ['array'], items: stewardRulesStewardRulePartShape },
  },
  closed: ['name', 'where'],
};

const stewardRulesDefinitionsItemShape: Shape = {
  kinds: ['object'],
  required: ['word', 'of', 'ways'],
  members: {
    word: { kinds: ['string'] },
    of: { kinds: ['array'], items: { kinds: ['string'] } },
    ways: { kinds: ['array'], items: stewardRulesWaysItemShape },
  },
  closed: ['word', 'of', 'ways'],
};

const stewardRulesHoldsShape: Shape = {
  kinds: ['object'],
  required: ['word', 'of'],
  members: {
    word: { kinds: ['string'] },
    of: { kinds: ['array'], items: { kinds: ['string'] } },
  },
  closed: ['word', 'of'],
};

const stewardRulesJobTypeShape: Shape = {
  kinds: ['string'],
  enum: ['mark', 'yield'],
};

const stewardRulesJobYieldShape: Shape = {
  kinds: ['string'],
  enum: ['resource', 'anchored-text'],
};

const stewardRulesMakeShape: Shape = {
  kinds: ['object'],
  required: ['jobType', 'of'],
  members: {
    jobType: stewardRulesJobTypeShape,
    yields: stewardRulesJobYieldShape,
    of: { kinds: ['array'], items: { kinds: ['string'] } },
  },
  closed: ['jobType', 'yields', 'of'],
};

const stewardRulesForShape: Shape = {
  kinds: ['object'],
  required: ['word', 'of'],
  members: {
    word: { enum: ['creator'] },
    of: { kinds: ['array'], items: { kinds: ['string'] } },
  },
  closed: ['word', 'of'],
};

const stewardRulesRetryShape: Shape = {
  kinds: ['object'],
  required: ['count', 'everyMs'],
  members: {
    count: { kinds: ['integer'] },
    everyMs: { kinds: ['integer'] },
  },
  closed: ['count', 'everyMs'],
};

const stewardRulesRulesItemShape: Shape = {
  kinds: ['object'],
  required: ['name', 'where', 'holds', 'make', 'for', 'retry'],
  members: {
    name: { kinds: ['string'] },
    where: { kinds: ['array'], items: stewardRulesStewardRulePartShape },
    holds: stewardRulesHoldsShape,
    make: stewardRulesMakeShape,
    for: stewardRulesForShape,
    retry: stewardRulesRetryShape,
  },
  closed: ['name', 'where', 'holds', 'make', 'for', 'retry'],
};

const stewardRulesTableShape: Shape = {
  kinds: ['object'],
  required: ['$comment', 'definitions', 'rules', 'pauseAfterCount'],
  members: {
    $comment: { kinds: ['string'] },
    definitions: { kinds: ['array'], items: stewardRulesDefinitionsItemShape },
    rules: { kinds: ['array'], items: stewardRulesRulesItemShape },
    pauseAfterCount: { kinds: ['integer'] },
  },
  closed: ['$comment', 'definitions', 'rules', 'pauseAfterCount'],
};

/** protocol/specs/src/steward/rules.json, read as its table's model. */
export function stewardRules(root: string): tables['StewardRules'] {
  return printed<tables['StewardRules']>(
    root,
    'specs/src/steward/rules.json',
    stewardRulesTableShape,
  );
}

const stewardWordsWordShape: Shape = {
  kinds: ['string'],
  enum: ['resource', 'archived', 'content', 'decoded', 'derived', 'anchored'],
};

const stewardWordsOfItemShape: Shape = {
  kinds: ['string'],
  enum: ['resource', 'content'],
};

const stewardWordsJobTypeShape: Shape = {
  kinds: ['string'],
  enum: ['mark', 'yield'],
};

const stewardWordsJobYieldShape: Shape = {
  kinds: ['string'],
  enum: ['resource', 'anchored-text'],
};

const stewardWordsMadeByShape: Shape = {
  kinds: ['object'],
  required: ['jobType'],
  members: {
    jobType: stewardWordsJobTypeShape,
    yields: stewardWordsJobYieldShape,
  },
  closed: ['jobType', 'yields'],
};

const stewardWordsFactsItemShape: Shape = {
  kinds: ['object'],
  required: ['word', 'of', 'means'],
  members: {
    word: stewardWordsWordShape,
    of: { kinds: ['array'], items: stewardWordsOfItemShape },
    means: { kinds: ['string'] },
    madeBy: stewardWordsMadeByShape,
  },
  closed: ['word', 'of', 'means', 'madeBy'],
};

const stewardWordsPeopleItemShape: Shape = {
  kinds: ['object'],
  required: ['word', 'of', 'means'],
  members: {
    word: { enum: ['creator'] },
    of: { kinds: ['array'], items: stewardWordsOfItemShape },
    means: { kinds: ['string'] },
  },
  closed: ['word', 'of', 'means'],
};

const stewardWordsTableShape: Shape = {
  kinds: ['object'],
  required: ['$comment', 'facts', 'people'],
  members: {
    $comment: { kinds: ['string'] },
    facts: { kinds: ['array'], items: stewardWordsFactsItemShape },
    people: { kinds: ['array'], items: stewardWordsPeopleItemShape },
  },
  closed: ['$comment', 'facts', 'people'],
};

/** protocol/specs/src/steward/words.json, read as its table's model. */
export function stewardWords(root: string): tables['StewardWords'] {
  return printed<tables['StewardWords']>(
    root,
    'specs/src/steward/words.json',
    stewardWordsTableShape,
  );
}

export type TextAnchoredTextCasesTaken = {
  why: string;
  resource: Json;
  taken: string;
};

export type TextAnchoredTextCasesAbsentAbsent = 'not-yet' | 'no-map';

export type TextAnchoredTextCasesAbsent = {
  why: string;
  resource: Json;
  absent: TextAnchoredTextCasesAbsentAbsent;
};

export type TextAnchoredTextCasesCasesItem =
  TextAnchoredTextCasesTaken | TextAnchoredTextCasesAbsent;

export type TextAnchoredTextCasesTable = {
  $comment: string;
  cases: TextAnchoredTextCasesCasesItem[];
};

const textAnchoredTextCasesTakenShape: Shape = {
  kinds: ['object'],
  required: ['why', 'resource', 'taken'],
  members: {
    why: { kinds: ['string'] },
    resource: {},
    taken: { kinds: ['string'] },
  },
  closed: ['why', 'resource', 'taken'],
};

const textAnchoredTextCasesAbsentAbsentShape: Shape = {
  kinds: ['string'],
  enum: ['not-yet', 'no-map'],
};

const textAnchoredTextCasesAbsentShape: Shape = {
  kinds: ['object'],
  required: ['why', 'resource', 'absent'],
  members: {
    why: { kinds: ['string'] },
    resource: {},
    absent: textAnchoredTextCasesAbsentAbsentShape,
  },
  closed: ['why', 'resource', 'absent'],
};

const textAnchoredTextCasesCasesItemShape: Shape = {
  oneOf: [textAnchoredTextCasesTakenShape, textAnchoredTextCasesAbsentShape],
};

const textAnchoredTextCasesTableShape: Shape = {
  kinds: ['object'],
  required: ['$comment', 'cases'],
  members: {
    $comment: { kinds: ['string'] },
    cases: { kinds: ['array'], items: textAnchoredTextCasesCasesItemShape },
  },
  closed: ['$comment', 'cases'],
};

/** protocol/specs/src/text/anchored-text-cases.json, read as its table's model. */
export function textAnchoredTextCases(
  root: string,
): TextAnchoredTextCasesTable {
  return printed<TextAnchoredTextCasesTable>(
    root,
    'specs/src/text/anchored-text-cases.json',
    textAnchoredTextCasesTableShape,
  );
}

export type TextChunkCasesSmelterChunking = {
  chunkSize: number;
  overlap: number;
};

export type TextChunkCasesCutsItem = {
  at: number;
  piece: string;
  next: number;
};

export type TextChunkCasesCasesItem = {
  why: string;
  text: string;
  estimatedTokens: number;
  chunking: TextChunkCasesSmelterChunking;
  chunks: string[];
  cuts: TextChunkCasesCutsItem[];
};

export type TextChunkCasesChunking = {
  chunkSize: number;
  overlap: number;
};

export type TextChunkCasesRefusedItem = {
  why: string;
  chunking: TextChunkCasesChunking;
};

export type TextChunkCasesTable = {
  $comment: string;
  defaults: TextChunkCasesSmelterChunking;
  cases: TextChunkCasesCasesItem[];
  refused: TextChunkCasesRefusedItem[];
};

const textChunkCasesSmelterChunkingShape: Shape = {
  kinds: ['object'],
  required: ['chunkSize', 'overlap'],
  members: {
    chunkSize: { kinds: ['integer'] },
    overlap: { kinds: ['integer'] },
  },
  closed: ['chunkSize', 'overlap'],
};

const textChunkCasesCutsItemShape: Shape = {
  kinds: ['object'],
  required: ['at', 'piece', 'next'],
  members: {
    at: { kinds: ['integer'] },
    piece: { kinds: ['string'] },
    next: { kinds: ['integer'] },
  },
  closed: ['at', 'piece', 'next'],
};

const textChunkCasesCasesItemShape: Shape = {
  kinds: ['object'],
  required: ['why', 'text', 'estimatedTokens', 'chunking', 'chunks', 'cuts'],
  members: {
    why: { kinds: ['string'] },
    text: { kinds: ['string'] },
    estimatedTokens: { kinds: ['integer'] },
    chunking: textChunkCasesSmelterChunkingShape,
    chunks: { kinds: ['array'], items: { kinds: ['string'] } },
    cuts: { kinds: ['array'], items: textChunkCasesCutsItemShape },
  },
  closed: ['why', 'text', 'estimatedTokens', 'chunking', 'chunks', 'cuts'],
};

const textChunkCasesChunkingShape: Shape = {
  kinds: ['object'],
  required: ['chunkSize', 'overlap'],
  members: {
    chunkSize: { kinds: ['integer'] },
    overlap: { kinds: ['integer'] },
  },
  closed: ['chunkSize', 'overlap'],
};

const textChunkCasesRefusedItemShape: Shape = {
  kinds: ['object'],
  required: ['why', 'chunking'],
  members: {
    why: { kinds: ['string'] },
    chunking: textChunkCasesChunkingShape,
  },
  closed: ['why', 'chunking'],
};

const textChunkCasesTableShape: Shape = {
  kinds: ['object'],
  required: ['$comment', 'defaults', 'cases', 'refused'],
  members: {
    $comment: { kinds: ['string'] },
    defaults: textChunkCasesSmelterChunkingShape,
    cases: { kinds: ['array'], items: textChunkCasesCasesItemShape },
    refused: { kinds: ['array'], items: textChunkCasesRefusedItemShape },
  },
  closed: ['$comment', 'defaults', 'cases', 'refused'],
};

/** protocol/specs/src/text/chunk-cases.json, read as its table's model. */
export function textChunkCases(root: string): TextChunkCasesTable {
  return printed<TextChunkCasesTable>(
    root,
    'specs/src/text/chunk-cases.json',
    textChunkCasesTableShape,
  );
}

export type TextDecodeCasesText = {
  why: string;
  contentType: string;
  bytes: string;
  text: string;
};

export type TextDecodeCasesRefused = {
  why: string;
  contentType: string;
  bytes: string;
  refused: string;
};

export type TextDecodeCasesCasesItem =
  TextDecodeCasesText | TextDecodeCasesRefused;

export type TextDecodeCasesTable = {
  $comment: string;
  cases: TextDecodeCasesCasesItem[];
};

const textDecodeCasesTextShape: Shape = {
  kinds: ['object'],
  required: ['why', 'contentType', 'bytes', 'text'],
  members: {
    why: { kinds: ['string'] },
    contentType: { kinds: ['string'] },
    bytes: { kinds: ['string'] },
    text: { kinds: ['string'] },
  },
  closed: ['why', 'contentType', 'bytes', 'text'],
};

const textDecodeCasesRefusedShape: Shape = {
  kinds: ['object'],
  required: ['why', 'contentType', 'bytes', 'refused'],
  members: {
    why: { kinds: ['string'] },
    contentType: { kinds: ['string'] },
    bytes: { kinds: ['string'] },
    refused: { kinds: ['string'] },
  },
  closed: ['why', 'contentType', 'bytes', 'refused'],
};

const textDecodeCasesCasesItemShape: Shape = {
  oneOf: [textDecodeCasesTextShape, textDecodeCasesRefusedShape],
};

const textDecodeCasesTableShape: Shape = {
  kinds: ['object'],
  required: ['$comment', 'cases'],
  members: {
    $comment: { kinds: ['string'] },
    cases: { kinds: ['array'], items: textDecodeCasesCasesItemShape },
  },
  closed: ['$comment', 'cases'],
};

/** protocol/specs/src/text/decode-cases.json, read as its table's model. */
export function textDecodeCases(root: string): TextDecodeCasesTable {
  return printed<TextDecodeCasesTable>(
    root,
    'specs/src/text/decode-cases.json',
    textDecodeCasesTableShape,
  );
}

export type TextEncodingCasesEveryByte = {
  encoding: string;
  labels: string[];
  everyByte: string;
};

export type TextEncodingCasesBytes = {
  encoding: string;
  labels: string[];
  bytes: string;
  text: string;
};

export type TextEncodingCasesRefused = {
  encoding: string;
  labels: string[];
  refused: true;
};

export type TextEncodingCasesCasesItem =
  | TextEncodingCasesEveryByte
  | TextEncodingCasesBytes
  | TextEncodingCasesRefused;

export type TextEncodingCasesTable = {
  $comment: string;
  cases: TextEncodingCasesCasesItem[];
};

const textEncodingCasesEveryByteShape: Shape = {
  kinds: ['object'],
  required: ['encoding', 'labels', 'everyByte'],
  members: {
    encoding: { kinds: ['string'] },
    labels: { kinds: ['array'], items: { kinds: ['string'] } },
    everyByte: { kinds: ['string'] },
  },
  closed: ['encoding', 'labels', 'everyByte'],
};

const textEncodingCasesBytesShape: Shape = {
  kinds: ['object'],
  required: ['encoding', 'labels', 'bytes', 'text'],
  members: {
    encoding: { kinds: ['string'] },
    labels: { kinds: ['array'], items: { kinds: ['string'] } },
    bytes: { kinds: ['string'] },
    text: { kinds: ['string'] },
  },
  closed: ['encoding', 'labels', 'bytes', 'text'],
};

const textEncodingCasesRefusedShape: Shape = {
  kinds: ['object'],
  required: ['encoding', 'labels', 'refused'],
  members: {
    encoding: { kinds: ['string'] },
    labels: { kinds: ['array'], items: { kinds: ['string'] } },
    refused: { enum: [true] },
  },
  closed: ['encoding', 'labels', 'refused'],
};

const textEncodingCasesCasesItemShape: Shape = {
  oneOf: [
    textEncodingCasesEveryByteShape,
    textEncodingCasesBytesShape,
    textEncodingCasesRefusedShape,
  ],
};

const textEncodingCasesTableShape: Shape = {
  kinds: ['object'],
  required: ['$comment', 'cases'],
  members: {
    $comment: { kinds: ['string'] },
    cases: { kinds: ['array'], items: textEncodingCasesCasesItemShape },
  },
  closed: ['$comment', 'cases'],
};

/** protocol/specs/src/text/encoding-cases.json, read as its table's model. */
export function textEncodingCases(root: string): TextEncodingCasesTable {
  return printed<TextEncodingCasesTable>(
    root,
    'specs/src/text/encoding-cases.json',
    textEncodingCasesTableShape,
  );
}

export type TextOffsetCasesSpansItem = {
  exact: string;
  occurrence: number;
  start: number;
  end: number;
};

export type TextOffsetCasesCasesItem = {
  why: string;
  text: string;
  codePoints: number;
  spans: TextOffsetCasesSpansItem[];
};

export type TextOffsetCasesTable = {
  $comment: string;
  cases: TextOffsetCasesCasesItem[];
};

const textOffsetCasesSpansItemShape: Shape = {
  kinds: ['object'],
  required: ['exact', 'occurrence', 'start', 'end'],
  members: {
    exact: { kinds: ['string'] },
    occurrence: { kinds: ['integer'] },
    start: { kinds: ['integer'] },
    end: { kinds: ['integer'] },
  },
  closed: ['exact', 'occurrence', 'start', 'end'],
};

const textOffsetCasesCasesItemShape: Shape = {
  kinds: ['object'],
  required: ['why', 'text', 'codePoints', 'spans'],
  members: {
    why: { kinds: ['string'] },
    text: { kinds: ['string'] },
    codePoints: { kinds: ['integer'] },
    spans: { kinds: ['array'], items: textOffsetCasesSpansItemShape },
  },
  closed: ['why', 'text', 'codePoints', 'spans'],
};

const textOffsetCasesTableShape: Shape = {
  kinds: ['object'],
  required: ['$comment', 'cases'],
  members: {
    $comment: { kinds: ['string'] },
    cases: { kinds: ['array'], items: textOffsetCasesCasesItemShape },
  },
  closed: ['$comment', 'cases'],
};

/** protocol/specs/src/text/offset-cases.json, read as its table's model. */
export function textOffsetCases(root: string): TextOffsetCasesTable {
  return printed<TextOffsetCasesTable>(
    root,
    'specs/src/text/offset-cases.json',
    textOffsetCasesTableShape,
  );
}

export type TextUnpackCasesUnpacked = {
  why: string;
  packed: string;
  unpacked: Json;
};

export type TextUnpackCasesRefused = {
  why: string;
  packed: string;
  refused: true;
};

export type TextUnpackCasesCasesItem =
  TextUnpackCasesUnpacked | TextUnpackCasesRefused;

export type TextUnpackCasesTable = {
  $comment: string;
  cases: TextUnpackCasesCasesItem[];
};

const textUnpackCasesUnpackedShape: Shape = {
  kinds: ['object'],
  required: ['why', 'packed', 'unpacked'],
  members: {
    why: { kinds: ['string'] },
    packed: { kinds: ['string'] },
    unpacked: {},
  },
  closed: ['why', 'packed', 'unpacked'],
};

const textUnpackCasesRefusedShape: Shape = {
  kinds: ['object'],
  required: ['why', 'packed', 'refused'],
  members: {
    why: { kinds: ['string'] },
    packed: { kinds: ['string'] },
    refused: { enum: [true] },
  },
  closed: ['why', 'packed', 'refused'],
};

const textUnpackCasesCasesItemShape: Shape = {
  oneOf: [textUnpackCasesUnpackedShape, textUnpackCasesRefusedShape],
};

const textUnpackCasesTableShape: Shape = {
  kinds: ['object'],
  required: ['$comment', 'cases'],
  members: {
    $comment: { kinds: ['string'] },
    cases: { kinds: ['array'], items: textUnpackCasesCasesItemShape },
  },
  closed: ['$comment', 'cases'],
};

/** protocol/specs/src/text/unpack-cases.json, read as its table's model. */
export function textUnpackCases(root: string): TextUnpackCasesTable {
  return printed<TextUnpackCasesTable>(
    root,
    'specs/src/text/unpack-cases.json',
    textUnpackCasesTableShape,
  );
}

export type VectorsPayloadCasesResources = {
  distance: 'Cosine';
  indexes: { [key: string]: string };
};

export type VectorsPayloadCasesDeclined = {
  distance: 'Dot';
  size: 1;
  indexes: { [key: string]: string };
};

export type VectorsPayloadCasesCollections = {
  resources: VectorsPayloadCasesResources;
  annotations: VectorsPayloadCasesResources;
  declined: VectorsPayloadCasesDeclined;
};

export type VectorsPayloadCasesChunksItem = {
  index: number;
  text: string;
  embedding: number[];
};

export type VectorsPayloadCasesPayload = {
  resourceId: string;
  chunkIndex: number;
  text: string;
  contentChecksum: string;
  anchoredTextChecksum?: string;
  mediaType: string;
  entityTypes: string[];
  machineRead?: true;
};

export type VectorsPayloadCasesResult = {
  score: number;
  resourceId: string;
  text: string;
  entityTypes: string[];
  machineRead?: true;
};

export type VectorsPayloadCasesPointsItem = {
  qdrantId: string;
  payload: VectorsPayloadCasesPayload;
  result: VectorsPayloadCasesResult;
};

export type VectorsPayloadCasesStamp = {
  contentChecksum: string;
  anchoredTextChecksum?: string;
  mediaType: string;
  entityTypes: string[];
  machineRead?: true;
};

export type VectorsPayloadCasesResourceStoredResourceStored = {
  resourceId: string;
  chunks: VectorsPayloadCasesChunksItem[];
  contentChecksum: string;
  anchoredTextChecksum?: string;
  mediaType: string;
  entityTypes: string[];
  machineRead?: boolean;
  points: VectorsPayloadCasesPointsItem[];
  stamp: VectorsPayloadCasesStamp;
};

export type VectorsPayloadCasesResourceStored = {
  why: string;
  resourceStored: VectorsPayloadCasesResourceStoredResourceStored;
};

export type VectorsPayloadCasesMotivation =
  'assessing' | 'commenting' | 'highlighting' | 'linking' | 'tagging';

export type VectorsPayloadCasesPointPayload = {
  annotationId: string;
  resourceId: string;
  motivation: VectorsPayloadCasesMotivation;
  entityTypes: string[];
  text: string;
  machineRead?: true;
};

export type VectorsPayloadCasesPointResult = {
  score: number;
  resourceId: string;
  annotationId: string;
  text: string;
  entityTypes: string[];
  machineRead?: true;
};

export type VectorsPayloadCasesPoint = {
  qdrantId: string;
  payload: VectorsPayloadCasesPointPayload;
  result: VectorsPayloadCasesPointResult;
};

export type VectorsPayloadCasesAnnotationStoredAnnotationStored = {
  annotationId: string;
  resourceId: string;
  motivation: VectorsPayloadCasesMotivation;
  entityTypes: string[];
  text: string;
  embedding: number[];
  machineRead?: boolean;
  point: VectorsPayloadCasesPoint;
};

export type VectorsPayloadCasesAnnotationStored = {
  why: string;
  annotationStored: VectorsPayloadCasesAnnotationStoredAnnotationStored;
};

export type VectorsPayloadCasesDeclineStoredPointPayload = {
  resourceId: string;
  contentChecksum: string;
  anchoredTextChecksum?: string;
  mediaType: string;
  reason: string;
};

export type VectorsPayloadCasesDeclineStoredPoint = {
  qdrantId: string;
  payload: VectorsPayloadCasesDeclineStoredPointPayload;
};

export type VectorsPayloadCasesDeclineStoredDeclineStored = {
  resourceId: string;
  contentChecksum: string;
  anchoredTextChecksum?: string;
  mediaType: string;
  reason: string;
  point: VectorsPayloadCasesDeclineStoredPoint;
};

export type VectorsPayloadCasesDeclineStored = {
  why: string;
  declineStored: VectorsPayloadCasesDeclineStoredDeclineStored;
};

export type VectorsPayloadCasesStampReadPayload = {
  resourceId?: string;
  chunkIndex: number;
  text: string;
  contentChecksum?: string;
  anchoredTextChecksum?: string;
  mediaType?: string;
  entityTypes?: string[];
  machineRead?: true;
};

export type VectorsPayloadCasesStampReadStamp = {
  contentChecksum?: string;
  anchoredTextChecksum?: string;
  mediaType?: string;
  entityTypes: string[];
  machineRead?: true;
};

export type VectorsPayloadCasesStampReadStampRead = {
  payload: VectorsPayloadCasesStampReadPayload;
  stamp?: VectorsPayloadCasesStampReadStamp;
};

export type VectorsPayloadCasesStampRead = {
  why: string;
  stampRead: VectorsPayloadCasesStampReadStampRead;
};

export type VectorsPayloadCasesAnnotationStampReadPayload = {
  annotationId?: string;
  resourceId?: string;
  motivation: VectorsPayloadCasesMotivation;
  entityTypes?: string[];
  text: string;
  machineRead?: true;
};

export type VectorsPayloadCasesAnnotationStampReadStamp = {
  resourceId?: string;
  entityTypes: string[];
};

export type VectorsPayloadCasesAnnotationStampReadAnnotationStampRead = {
  payload: VectorsPayloadCasesAnnotationStampReadPayload;
  stamp?: VectorsPayloadCasesAnnotationStampReadStamp;
};

export type VectorsPayloadCasesAnnotationStampRead = {
  why: string;
  annotationStampRead: VectorsPayloadCasesAnnotationStampReadAnnotationStampRead;
};

export type VectorsPayloadCasesCollection = 'resources' | 'annotations';

export type VectorsPayloadCasesResultReadPayload = {
  resourceId: string;
  chunkIndex?: number;
  text: string;
  contentChecksum?: string;
  anchoredTextChecksum?: string;
  mediaType?: string;
  entityTypes: string[];
  annotationId?: string;
  motivation?: VectorsPayloadCasesMotivation;
  machineRead?: true;
};

export type VectorsPayloadCasesResultReadResult = {
  score: number;
  resourceId: string;
  text: string;
  entityTypes: string[];
  annotationId?: string;
  machineRead?: true;
};

export type VectorsPayloadCasesResultReadResultRead = {
  collection: VectorsPayloadCasesCollection;
  payload: VectorsPayloadCasesResultReadPayload;
  score: number;
  result: VectorsPayloadCasesResultReadResult;
};

export type VectorsPayloadCasesResultRead = {
  why: string;
  resultRead: VectorsPayloadCasesResultReadResultRead;
};

export type VectorsPayloadCasesNames = {
  resources: string;
  annotations: string;
  declined: string;
};

export type VectorsPayloadCasesCollectionsNamedCollectionsNamed = {
  kb: string;
  names: VectorsPayloadCasesNames;
};

export type VectorsPayloadCasesCollectionsNamed = {
  why: string;
  collectionsNamed: VectorsPayloadCasesCollectionsNamedCollectionsNamed;
};

export type VectorsPayloadCasesCasesItem =
  | VectorsPayloadCasesResourceStored
  | VectorsPayloadCasesAnnotationStored
  | VectorsPayloadCasesDeclineStored
  | VectorsPayloadCasesStampRead
  | VectorsPayloadCasesAnnotationStampRead
  | VectorsPayloadCasesResultRead
  | VectorsPayloadCasesCollectionsNamed;

export type VectorsPayloadCasesTable = {
  $comment: string;
  collections: VectorsPayloadCasesCollections;
  cases: VectorsPayloadCasesCasesItem[];
};

const vectorsPayloadCasesResourcesShape: Shape = {
  kinds: ['object'],
  required: ['distance', 'indexes'],
  members: {
    distance: { enum: ['Cosine'] },
    indexes: { kinds: ['object'], values: { kinds: ['string'] } },
  },
  closed: ['distance', 'indexes'],
};

const vectorsPayloadCasesDeclinedShape: Shape = {
  kinds: ['object'],
  required: ['distance', 'size', 'indexes'],
  members: {
    distance: { enum: ['Dot'] },
    size: { enum: [1] },
    indexes: { kinds: ['object'], values: { kinds: ['string'] } },
  },
  closed: ['distance', 'size', 'indexes'],
};

const vectorsPayloadCasesCollectionsShape: Shape = {
  kinds: ['object'],
  required: ['resources', 'annotations', 'declined'],
  members: {
    resources: vectorsPayloadCasesResourcesShape,
    annotations: vectorsPayloadCasesResourcesShape,
    declined: vectorsPayloadCasesDeclinedShape,
  },
  closed: ['resources', 'annotations', 'declined'],
};

const vectorsPayloadCasesChunksItemShape: Shape = {
  kinds: ['object'],
  required: ['index', 'text', 'embedding'],
  members: {
    index: { kinds: ['integer'] },
    text: { kinds: ['string'] },
    embedding: { kinds: ['array'], items: { kinds: ['number'] } },
  },
  closed: ['index', 'text', 'embedding'],
};

const vectorsPayloadCasesPayloadShape: Shape = {
  kinds: ['object'],
  required: [
    'resourceId',
    'chunkIndex',
    'text',
    'contentChecksum',
    'mediaType',
    'entityTypes',
  ],
  members: {
    resourceId: { kinds: ['string'] },
    chunkIndex: { kinds: ['integer'] },
    text: { kinds: ['string'] },
    contentChecksum: { kinds: ['string'] },
    anchoredTextChecksum: { kinds: ['string'] },
    mediaType: { kinds: ['string'] },
    entityTypes: { kinds: ['array'], items: { kinds: ['string'] } },
    machineRead: { enum: [true] },
  },
  closed: [
    'resourceId',
    'chunkIndex',
    'text',
    'contentChecksum',
    'anchoredTextChecksum',
    'mediaType',
    'entityTypes',
    'machineRead',
  ],
};

const vectorsPayloadCasesResultShape: Shape = {
  kinds: ['object'],
  required: ['score', 'resourceId', 'text', 'entityTypes'],
  members: {
    score: { kinds: ['number'] },
    resourceId: { kinds: ['string'] },
    text: { kinds: ['string'] },
    entityTypes: { kinds: ['array'], items: { kinds: ['string'] } },
    machineRead: { enum: [true] },
  },
  closed: ['score', 'resourceId', 'text', 'entityTypes', 'machineRead'],
};

const vectorsPayloadCasesPointsItemShape: Shape = {
  kinds: ['object'],
  required: ['qdrantId', 'payload', 'result'],
  members: {
    qdrantId: { kinds: ['string'] },
    payload: vectorsPayloadCasesPayloadShape,
    result: vectorsPayloadCasesResultShape,
  },
  closed: ['qdrantId', 'payload', 'result'],
};

const vectorsPayloadCasesStampShape: Shape = {
  kinds: ['object'],
  required: ['contentChecksum', 'mediaType', 'entityTypes'],
  members: {
    contentChecksum: { kinds: ['string'] },
    anchoredTextChecksum: { kinds: ['string'] },
    mediaType: { kinds: ['string'] },
    entityTypes: { kinds: ['array'], items: { kinds: ['string'] } },
    machineRead: { enum: [true] },
  },
  closed: [
    'contentChecksum',
    'anchoredTextChecksum',
    'mediaType',
    'entityTypes',
    'machineRead',
  ],
};

const vectorsPayloadCasesResourceStoredResourceStoredShape: Shape = {
  kinds: ['object'],
  required: [
    'resourceId',
    'chunks',
    'contentChecksum',
    'mediaType',
    'entityTypes',
    'points',
    'stamp',
  ],
  members: {
    resourceId: { kinds: ['string'] },
    chunks: { kinds: ['array'], items: vectorsPayloadCasesChunksItemShape },
    contentChecksum: { kinds: ['string'] },
    anchoredTextChecksum: { kinds: ['string'] },
    mediaType: { kinds: ['string'] },
    entityTypes: { kinds: ['array'], items: { kinds: ['string'] } },
    machineRead: { kinds: ['boolean'] },
    points: { kinds: ['array'], items: vectorsPayloadCasesPointsItemShape },
    stamp: vectorsPayloadCasesStampShape,
  },
  closed: [
    'resourceId',
    'chunks',
    'contentChecksum',
    'anchoredTextChecksum',
    'mediaType',
    'entityTypes',
    'machineRead',
    'points',
    'stamp',
  ],
};

const vectorsPayloadCasesResourceStoredShape: Shape = {
  kinds: ['object'],
  required: ['why', 'resourceStored'],
  members: {
    why: { kinds: ['string'] },
    resourceStored: vectorsPayloadCasesResourceStoredResourceStoredShape,
  },
  closed: ['why', 'resourceStored'],
};

const vectorsPayloadCasesMotivationShape: Shape = {
  kinds: ['string'],
  enum: ['assessing', 'commenting', 'highlighting', 'linking', 'tagging'],
};

const vectorsPayloadCasesPointPayloadShape: Shape = {
  kinds: ['object'],
  required: ['annotationId', 'resourceId', 'motivation', 'entityTypes', 'text'],
  members: {
    annotationId: { kinds: ['string'] },
    resourceId: { kinds: ['string'] },
    motivation: vectorsPayloadCasesMotivationShape,
    entityTypes: { kinds: ['array'], items: { kinds: ['string'] } },
    text: { kinds: ['string'] },
    machineRead: { enum: [true] },
  },
  closed: [
    'annotationId',
    'resourceId',
    'motivation',
    'entityTypes',
    'text',
    'machineRead',
  ],
};

const vectorsPayloadCasesPointResultShape: Shape = {
  kinds: ['object'],
  required: ['score', 'resourceId', 'annotationId', 'text', 'entityTypes'],
  members: {
    score: { kinds: ['number'] },
    resourceId: { kinds: ['string'] },
    annotationId: { kinds: ['string'] },
    text: { kinds: ['string'] },
    entityTypes: { kinds: ['array'], items: { kinds: ['string'] } },
    machineRead: { enum: [true] },
  },
  closed: [
    'score',
    'resourceId',
    'annotationId',
    'text',
    'entityTypes',
    'machineRead',
  ],
};

const vectorsPayloadCasesPointShape: Shape = {
  kinds: ['object'],
  required: ['qdrantId', 'payload', 'result'],
  members: {
    qdrantId: { kinds: ['string'] },
    payload: vectorsPayloadCasesPointPayloadShape,
    result: vectorsPayloadCasesPointResultShape,
  },
  closed: ['qdrantId', 'payload', 'result'],
};

const vectorsPayloadCasesAnnotationStoredAnnotationStoredShape: Shape = {
  kinds: ['object'],
  required: [
    'annotationId',
    'resourceId',
    'motivation',
    'entityTypes',
    'text',
    'embedding',
    'point',
  ],
  members: {
    annotationId: { kinds: ['string'] },
    resourceId: { kinds: ['string'] },
    motivation: vectorsPayloadCasesMotivationShape,
    entityTypes: { kinds: ['array'], items: { kinds: ['string'] } },
    text: { kinds: ['string'] },
    embedding: { kinds: ['array'], items: { kinds: ['number'] } },
    machineRead: { kinds: ['boolean'] },
    point: vectorsPayloadCasesPointShape,
  },
  closed: [
    'annotationId',
    'resourceId',
    'motivation',
    'entityTypes',
    'text',
    'embedding',
    'machineRead',
    'point',
  ],
};

const vectorsPayloadCasesAnnotationStoredShape: Shape = {
  kinds: ['object'],
  required: ['why', 'annotationStored'],
  members: {
    why: { kinds: ['string'] },
    annotationStored: vectorsPayloadCasesAnnotationStoredAnnotationStoredShape,
  },
  closed: ['why', 'annotationStored'],
};

const vectorsPayloadCasesDeclineStoredPointPayloadShape: Shape = {
  kinds: ['object'],
  required: ['resourceId', 'contentChecksum', 'mediaType', 'reason'],
  members: {
    resourceId: { kinds: ['string'] },
    contentChecksum: { kinds: ['string'] },
    anchoredTextChecksum: { kinds: ['string'] },
    mediaType: { kinds: ['string'] },
    reason: { kinds: ['string'] },
  },
  closed: [
    'resourceId',
    'contentChecksum',
    'anchoredTextChecksum',
    'mediaType',
    'reason',
  ],
};

const vectorsPayloadCasesDeclineStoredPointShape: Shape = {
  kinds: ['object'],
  required: ['qdrantId', 'payload'],
  members: {
    qdrantId: { kinds: ['string'] },
    payload: vectorsPayloadCasesDeclineStoredPointPayloadShape,
  },
  closed: ['qdrantId', 'payload'],
};

const vectorsPayloadCasesDeclineStoredDeclineStoredShape: Shape = {
  kinds: ['object'],
  required: ['resourceId', 'contentChecksum', 'mediaType', 'reason', 'point'],
  members: {
    resourceId: { kinds: ['string'] },
    contentChecksum: { kinds: ['string'] },
    anchoredTextChecksum: { kinds: ['string'] },
    mediaType: { kinds: ['string'] },
    reason: { kinds: ['string'] },
    point: vectorsPayloadCasesDeclineStoredPointShape,
  },
  closed: [
    'resourceId',
    'contentChecksum',
    'anchoredTextChecksum',
    'mediaType',
    'reason',
    'point',
  ],
};

const vectorsPayloadCasesDeclineStoredShape: Shape = {
  kinds: ['object'],
  required: ['why', 'declineStored'],
  members: {
    why: { kinds: ['string'] },
    declineStored: vectorsPayloadCasesDeclineStoredDeclineStoredShape,
  },
  closed: ['why', 'declineStored'],
};

const vectorsPayloadCasesStampReadPayloadShape: Shape = {
  kinds: ['object'],
  required: ['chunkIndex', 'text'],
  members: {
    resourceId: { kinds: ['string'] },
    chunkIndex: { kinds: ['integer'] },
    text: { kinds: ['string'] },
    contentChecksum: { kinds: ['string'] },
    anchoredTextChecksum: { kinds: ['string'] },
    mediaType: { kinds: ['string'] },
    entityTypes: { kinds: ['array'], items: { kinds: ['string'] } },
    machineRead: { enum: [true] },
  },
  closed: [
    'resourceId',
    'chunkIndex',
    'text',
    'contentChecksum',
    'anchoredTextChecksum',
    'mediaType',
    'entityTypes',
    'machineRead',
  ],
};

const vectorsPayloadCasesStampReadStampShape: Shape = {
  kinds: ['object'],
  required: ['entityTypes'],
  members: {
    contentChecksum: { kinds: ['string'] },
    anchoredTextChecksum: { kinds: ['string'] },
    mediaType: { kinds: ['string'] },
    entityTypes: { kinds: ['array'], items: { kinds: ['string'] } },
    machineRead: { enum: [true] },
  },
  closed: [
    'contentChecksum',
    'anchoredTextChecksum',
    'mediaType',
    'entityTypes',
    'machineRead',
  ],
};

const vectorsPayloadCasesStampReadStampReadShape: Shape = {
  kinds: ['object'],
  required: ['payload'],
  members: {
    payload: vectorsPayloadCasesStampReadPayloadShape,
    stamp: vectorsPayloadCasesStampReadStampShape,
  },
  closed: ['payload', 'stamp'],
};

const vectorsPayloadCasesStampReadShape: Shape = {
  kinds: ['object'],
  required: ['why', 'stampRead'],
  members: {
    why: { kinds: ['string'] },
    stampRead: vectorsPayloadCasesStampReadStampReadShape,
  },
  closed: ['why', 'stampRead'],
};

const vectorsPayloadCasesAnnotationStampReadPayloadShape: Shape = {
  kinds: ['object'],
  required: ['motivation', 'text'],
  members: {
    annotationId: { kinds: ['string'] },
    resourceId: { kinds: ['string'] },
    motivation: vectorsPayloadCasesMotivationShape,
    entityTypes: { kinds: ['array'], items: { kinds: ['string'] } },
    text: { kinds: ['string'] },
    machineRead: { enum: [true] },
  },
  closed: [
    'annotationId',
    'resourceId',
    'motivation',
    'entityTypes',
    'text',
    'machineRead',
  ],
};

const vectorsPayloadCasesAnnotationStampReadStampShape: Shape = {
  kinds: ['object'],
  required: ['entityTypes'],
  members: {
    resourceId: { kinds: ['string'] },
    entityTypes: { kinds: ['array'], items: { kinds: ['string'] } },
  },
  closed: ['resourceId', 'entityTypes'],
};

const vectorsPayloadCasesAnnotationStampReadAnnotationStampReadShape: Shape = {
  kinds: ['object'],
  required: ['payload'],
  members: {
    payload: vectorsPayloadCasesAnnotationStampReadPayloadShape,
    stamp: vectorsPayloadCasesAnnotationStampReadStampShape,
  },
  closed: ['payload', 'stamp'],
};

const vectorsPayloadCasesAnnotationStampReadShape: Shape = {
  kinds: ['object'],
  required: ['why', 'annotationStampRead'],
  members: {
    why: { kinds: ['string'] },
    annotationStampRead:
      vectorsPayloadCasesAnnotationStampReadAnnotationStampReadShape,
  },
  closed: ['why', 'annotationStampRead'],
};

const vectorsPayloadCasesCollectionShape: Shape = {
  kinds: ['string'],
  enum: ['resources', 'annotations'],
};

const vectorsPayloadCasesResultReadPayloadShape: Shape = {
  kinds: ['object'],
  required: ['resourceId', 'text', 'entityTypes'],
  members: {
    resourceId: { kinds: ['string'] },
    chunkIndex: { kinds: ['integer'] },
    text: { kinds: ['string'] },
    contentChecksum: { kinds: ['string'] },
    anchoredTextChecksum: { kinds: ['string'] },
    mediaType: { kinds: ['string'] },
    entityTypes: { kinds: ['array'], items: { kinds: ['string'] } },
    annotationId: { kinds: ['string'] },
    motivation: vectorsPayloadCasesMotivationShape,
    machineRead: { enum: [true] },
  },
  closed: [
    'resourceId',
    'chunkIndex',
    'text',
    'contentChecksum',
    'anchoredTextChecksum',
    'mediaType',
    'entityTypes',
    'annotationId',
    'motivation',
    'machineRead',
  ],
};

const vectorsPayloadCasesResultReadResultShape: Shape = {
  kinds: ['object'],
  required: ['score', 'resourceId', 'text', 'entityTypes'],
  members: {
    score: { kinds: ['number'] },
    resourceId: { kinds: ['string'] },
    text: { kinds: ['string'] },
    entityTypes: { kinds: ['array'], items: { kinds: ['string'] } },
    annotationId: { kinds: ['string'] },
    machineRead: { enum: [true] },
  },
  closed: [
    'score',
    'resourceId',
    'text',
    'entityTypes',
    'annotationId',
    'machineRead',
  ],
};

const vectorsPayloadCasesResultReadResultReadShape: Shape = {
  kinds: ['object'],
  required: ['collection', 'payload', 'score', 'result'],
  members: {
    collection: vectorsPayloadCasesCollectionShape,
    payload: vectorsPayloadCasesResultReadPayloadShape,
    score: { kinds: ['number'] },
    result: vectorsPayloadCasesResultReadResultShape,
  },
  closed: ['collection', 'payload', 'score', 'result'],
};

const vectorsPayloadCasesResultReadShape: Shape = {
  kinds: ['object'],
  required: ['why', 'resultRead'],
  members: {
    why: { kinds: ['string'] },
    resultRead: vectorsPayloadCasesResultReadResultReadShape,
  },
  closed: ['why', 'resultRead'],
};

const vectorsPayloadCasesNamesShape: Shape = {
  kinds: ['object'],
  required: ['resources', 'annotations', 'declined'],
  members: {
    resources: { kinds: ['string'] },
    annotations: { kinds: ['string'] },
    declined: { kinds: ['string'] },
  },
  closed: ['resources', 'annotations', 'declined'],
};

const vectorsPayloadCasesCollectionsNamedCollectionsNamedShape: Shape = {
  kinds: ['object'],
  required: ['kb', 'names'],
  members: {
    kb: { kinds: ['string'] },
    names: vectorsPayloadCasesNamesShape,
  },
  closed: ['kb', 'names'],
};

const vectorsPayloadCasesCollectionsNamedShape: Shape = {
  kinds: ['object'],
  required: ['why', 'collectionsNamed'],
  members: {
    why: { kinds: ['string'] },
    collectionsNamed: vectorsPayloadCasesCollectionsNamedCollectionsNamedShape,
  },
  closed: ['why', 'collectionsNamed'],
};

const vectorsPayloadCasesCasesItemShape: Shape = {
  oneOf: [
    vectorsPayloadCasesResourceStoredShape,
    vectorsPayloadCasesAnnotationStoredShape,
    vectorsPayloadCasesDeclineStoredShape,
    vectorsPayloadCasesStampReadShape,
    vectorsPayloadCasesAnnotationStampReadShape,
    vectorsPayloadCasesResultReadShape,
    vectorsPayloadCasesCollectionsNamedShape,
  ],
};

const vectorsPayloadCasesTableShape: Shape = {
  kinds: ['object'],
  required: ['$comment', 'collections', 'cases'],
  members: {
    $comment: { kinds: ['string'] },
    collections: vectorsPayloadCasesCollectionsShape,
    cases: { kinds: ['array'], items: vectorsPayloadCasesCasesItemShape },
  },
  closed: ['$comment', 'collections', 'cases'],
};

/** protocol/specs/src/vectors/payload-cases.json, read as its table's model. */
export function vectorsPayloadCases(root: string): VectorsPayloadCasesTable {
  return printed<VectorsPayloadCasesTable>(
    root,
    'specs/src/vectors/payload-cases.json',
    vectorsPayloadCasesTableShape,
  );
}

export type VectorsStoreCasesChunksItem = {
  index: number;
  text: string;
  embedding: number[];
};

export type VectorsStoreCasesResourcePut = {
  write: 'resourcePut';
  resourceId: string;
  chunks: VectorsStoreCasesChunksItem[];
  contentChecksum: string;
  anchoredTextChecksum?: string;
  mediaType: string;
  entityTypes: string[];
  machineRead?: true;
};

export type VectorsStoreCasesMotivation =
  'assessing' | 'commenting' | 'highlighting' | 'linking' | 'tagging';

export type VectorsStoreCasesAnnotationPut = {
  write: 'annotationPut';
  annotationId: string;
  resourceId: string;
  motivation: VectorsStoreCasesMotivation;
  entityTypes: string[];
  text: string;
  embedding: number[];
  machineRead?: true;
};

export type VectorsStoreCasesEntityTypesRewritten = {
  write: 'entityTypesRewritten';
  resourceId: string;
  entityTypes: string[];
};

export type VectorsStoreCasesAnnotationEntityTypesRewritten = {
  write: 'annotationEntityTypesRewritten';
  annotationId: string;
  entityTypes: string[];
};

export type VectorsStoreCasesResourceDeleted = {
  write: 'resourceDeleted';
  resourceId: string;
};

export type VectorsStoreCasesAnnotationDeleted = {
  write: 'annotationDeleted';
  annotationId: string;
};

export type VectorsStoreCasesAnnotationsOfResourceDeleted = {
  write: 'annotationsOfResourceDeleted';
  resourceId: string;
};

export type VectorsStoreCasesResourceDeclined = {
  write: 'resourceDeclined';
  resourceId: string;
  contentChecksum: string;
  anchoredTextChecksum?: string;
  mediaType: string;
  reason: string;
};

export type VectorsStoreCasesMadeAnew = {
  write: 'madeAnew';
  stamp: { [key: string]: Json };
};

export type VectorsStoreCasesWritesItem =
  | VectorsStoreCasesResourcePut
  | VectorsStoreCasesAnnotationPut
  | VectorsStoreCasesEntityTypesRewritten
  | VectorsStoreCasesAnnotationEntityTypesRewritten
  | VectorsStoreCasesResourceDeleted
  | VectorsStoreCasesAnnotationDeleted
  | VectorsStoreCasesAnnotationsOfResourceDeleted
  | VectorsStoreCasesResourceDeclined
  | VectorsStoreCasesMadeAnew;

export type VectorsStoreCasesFilter = {
  entityTypes?: string[];
  excludeEntityTypes?: string[];
  resourceId?: string;
  excludeResourceId?: string;
};

export type VectorsStoreCasesAnswersItem = {
  score: number;
  resourceId: string;
  text: string;
  entityTypes: string[];
  machineRead?: true;
};

export type VectorsStoreCasesResourcesSearched = {
  read: 'resourcesSearched';
  embedding: number[];
  limit: number;
  scoreThreshold?: number;
  filter?: VectorsStoreCasesFilter;
  answers: VectorsStoreCasesAnswersItem[];
};

export type VectorsStoreCasesAnnotationsSearchedFilter = {
  motivation?: VectorsStoreCasesMotivation;
  entityTypes?: string[];
  excludeEntityTypes?: string[];
  resourceId?: string;
  excludeResourceId?: string;
};

export type VectorsStoreCasesAnnotationsSearchedAnswersItem = {
  score: number;
  resourceId: string;
  annotationId: string;
  text: string;
  entityTypes: string[];
  machineRead?: true;
};

export type VectorsStoreCasesAnnotationsSearched = {
  read: 'annotationsSearched';
  embedding: number[];
  limit: number;
  scoreThreshold?: number;
  filter?: VectorsStoreCasesAnnotationsSearchedFilter;
  answers: VectorsStoreCasesAnnotationsSearchedAnswersItem[];
};

export type VectorsStoreCasesSearchedByResource = {
  read: 'searchedByResource';
  resourceId: string;
  limit: number;
  scoreThreshold?: number;
  filter?: VectorsStoreCasesFilter;
  answers: VectorsStoreCasesAnswersItem[];
};

export type VectorsStoreCasesCounted = {
  read: 'counted';
  answers: number;
};

export type VectorsStoreCasesAnswersValue = {
  contentChecksum: string;
  anchoredTextChecksum?: string;
  mediaType: string;
  entityTypes: string[];
  machineRead?: true;
};

export type VectorsStoreCasesStampsListed = {
  read: 'stampsListed';
  answers: { [key: string]: VectorsStoreCasesAnswersValue };
};

export type VectorsStoreCasesStampRead = {
  read: 'stampRead';
  resourceId: string;
  answers?: VectorsStoreCasesAnswersValue;
};

export type VectorsStoreCasesAnnotationStampsListedAnswersValue = {
  resourceId: string;
  entityTypes: string[];
};

export type VectorsStoreCasesAnnotationStampsListed = {
  read: 'annotationStampsListed';
  answers: {
    [key: string]: VectorsStoreCasesAnnotationStampsListedAnswersValue;
  };
};

export type VectorsStoreCasesDeclinedListedAnswersValue = {
  contentChecksum: string;
  anchoredTextChecksum?: string;
  mediaType: string;
  reason: string;
};

export type VectorsStoreCasesDeclinedListed = {
  read: 'declinedListed';
  answers: { [key: string]: VectorsStoreCasesDeclinedListedAnswersValue };
};

export type VectorsStoreCasesIndexStampRead = {
  read: 'indexStampRead';
  answers?: { [key: string]: Json };
};

export type VectorsStoreCasesReadsItem =
  | VectorsStoreCasesResourcesSearched
  | VectorsStoreCasesAnnotationsSearched
  | VectorsStoreCasesSearchedByResource
  | VectorsStoreCasesCounted
  | VectorsStoreCasesStampsListed
  | VectorsStoreCasesStampRead
  | VectorsStoreCasesAnnotationStampsListed
  | VectorsStoreCasesDeclinedListed
  | VectorsStoreCasesIndexStampRead;

export type VectorsStoreCasesCasesItem = {
  why: string;
  writes: VectorsStoreCasesWritesItem[];
  reads: VectorsStoreCasesReadsItem[];
};

export type VectorsStoreCasesTable = {
  $comment: string;
  cases: VectorsStoreCasesCasesItem[];
};

const vectorsStoreCasesChunksItemShape: Shape = {
  kinds: ['object'],
  required: ['index', 'text', 'embedding'],
  members: {
    index: { kinds: ['integer'] },
    text: { kinds: ['string'] },
    embedding: { kinds: ['array'], items: { kinds: ['number'] } },
  },
  closed: ['index', 'text', 'embedding'],
};

const vectorsStoreCasesResourcePutShape: Shape = {
  kinds: ['object'],
  required: [
    'write',
    'resourceId',
    'chunks',
    'contentChecksum',
    'mediaType',
    'entityTypes',
  ],
  members: {
    write: { enum: ['resourcePut'] },
    resourceId: { kinds: ['string'] },
    chunks: { kinds: ['array'], items: vectorsStoreCasesChunksItemShape },
    contentChecksum: { kinds: ['string'] },
    anchoredTextChecksum: { kinds: ['string'] },
    mediaType: { kinds: ['string'] },
    entityTypes: { kinds: ['array'], items: { kinds: ['string'] } },
    machineRead: { enum: [true] },
  },
  closed: [
    'write',
    'resourceId',
    'chunks',
    'contentChecksum',
    'anchoredTextChecksum',
    'mediaType',
    'entityTypes',
    'machineRead',
  ],
};

const vectorsStoreCasesMotivationShape: Shape = {
  kinds: ['string'],
  enum: ['assessing', 'commenting', 'highlighting', 'linking', 'tagging'],
};

const vectorsStoreCasesAnnotationPutShape: Shape = {
  kinds: ['object'],
  required: [
    'write',
    'annotationId',
    'resourceId',
    'motivation',
    'entityTypes',
    'text',
    'embedding',
  ],
  members: {
    write: { enum: ['annotationPut'] },
    annotationId: { kinds: ['string'] },
    resourceId: { kinds: ['string'] },
    motivation: vectorsStoreCasesMotivationShape,
    entityTypes: { kinds: ['array'], items: { kinds: ['string'] } },
    text: { kinds: ['string'] },
    embedding: { kinds: ['array'], items: { kinds: ['number'] } },
    machineRead: { enum: [true] },
  },
  closed: [
    'write',
    'annotationId',
    'resourceId',
    'motivation',
    'entityTypes',
    'text',
    'embedding',
    'machineRead',
  ],
};

const vectorsStoreCasesEntityTypesRewrittenShape: Shape = {
  kinds: ['object'],
  required: ['write', 'resourceId', 'entityTypes'],
  members: {
    write: { enum: ['entityTypesRewritten'] },
    resourceId: { kinds: ['string'] },
    entityTypes: { kinds: ['array'], items: { kinds: ['string'] } },
  },
  closed: ['write', 'resourceId', 'entityTypes'],
};

const vectorsStoreCasesAnnotationEntityTypesRewrittenShape: Shape = {
  kinds: ['object'],
  required: ['write', 'annotationId', 'entityTypes'],
  members: {
    write: { enum: ['annotationEntityTypesRewritten'] },
    annotationId: { kinds: ['string'] },
    entityTypes: { kinds: ['array'], items: { kinds: ['string'] } },
  },
  closed: ['write', 'annotationId', 'entityTypes'],
};

const vectorsStoreCasesResourceDeletedShape: Shape = {
  kinds: ['object'],
  required: ['write', 'resourceId'],
  members: {
    write: { enum: ['resourceDeleted'] },
    resourceId: { kinds: ['string'] },
  },
  closed: ['write', 'resourceId'],
};

const vectorsStoreCasesAnnotationDeletedShape: Shape = {
  kinds: ['object'],
  required: ['write', 'annotationId'],
  members: {
    write: { enum: ['annotationDeleted'] },
    annotationId: { kinds: ['string'] },
  },
  closed: ['write', 'annotationId'],
};

const vectorsStoreCasesAnnotationsOfResourceDeletedShape: Shape = {
  kinds: ['object'],
  required: ['write', 'resourceId'],
  members: {
    write: { enum: ['annotationsOfResourceDeleted'] },
    resourceId: { kinds: ['string'] },
  },
  closed: ['write', 'resourceId'],
};

const vectorsStoreCasesResourceDeclinedShape: Shape = {
  kinds: ['object'],
  required: ['write', 'resourceId', 'contentChecksum', 'mediaType', 'reason'],
  members: {
    write: { enum: ['resourceDeclined'] },
    resourceId: { kinds: ['string'] },
    contentChecksum: { kinds: ['string'] },
    anchoredTextChecksum: { kinds: ['string'] },
    mediaType: { kinds: ['string'] },
    reason: { kinds: ['string'] },
  },
  closed: [
    'write',
    'resourceId',
    'contentChecksum',
    'anchoredTextChecksum',
    'mediaType',
    'reason',
  ],
};

const vectorsStoreCasesMadeAnewShape: Shape = {
  kinds: ['object'],
  required: ['write', 'stamp'],
  members: {
    write: { enum: ['madeAnew'] },
    stamp: { kinds: ['object'], values: {} },
  },
  closed: ['write', 'stamp'],
};

const vectorsStoreCasesWritesItemShape: Shape = {
  oneOf: [
    vectorsStoreCasesResourcePutShape,
    vectorsStoreCasesAnnotationPutShape,
    vectorsStoreCasesEntityTypesRewrittenShape,
    vectorsStoreCasesAnnotationEntityTypesRewrittenShape,
    vectorsStoreCasesResourceDeletedShape,
    vectorsStoreCasesAnnotationDeletedShape,
    vectorsStoreCasesAnnotationsOfResourceDeletedShape,
    vectorsStoreCasesResourceDeclinedShape,
    vectorsStoreCasesMadeAnewShape,
  ],
};

const vectorsStoreCasesFilterShape: Shape = {
  kinds: ['object'],
  members: {
    entityTypes: { kinds: ['array'], items: { kinds: ['string'] } },
    excludeEntityTypes: { kinds: ['array'], items: { kinds: ['string'] } },
    resourceId: { kinds: ['string'] },
    excludeResourceId: { kinds: ['string'] },
  },
  closed: [
    'entityTypes',
    'excludeEntityTypes',
    'resourceId',
    'excludeResourceId',
  ],
};

const vectorsStoreCasesAnswersItemShape: Shape = {
  kinds: ['object'],
  required: ['score', 'resourceId', 'text', 'entityTypes'],
  members: {
    score: { kinds: ['number'] },
    resourceId: { kinds: ['string'] },
    text: { kinds: ['string'] },
    entityTypes: { kinds: ['array'], items: { kinds: ['string'] } },
    machineRead: { enum: [true] },
  },
  closed: ['score', 'resourceId', 'text', 'entityTypes', 'machineRead'],
};

const vectorsStoreCasesResourcesSearchedShape: Shape = {
  kinds: ['object'],
  required: ['read', 'embedding', 'limit', 'answers'],
  members: {
    read: { enum: ['resourcesSearched'] },
    embedding: { kinds: ['array'], items: { kinds: ['number'] } },
    limit: { kinds: ['integer'] },
    scoreThreshold: { kinds: ['number'] },
    filter: vectorsStoreCasesFilterShape,
    answers: { kinds: ['array'], items: vectorsStoreCasesAnswersItemShape },
  },
  closed: ['read', 'embedding', 'limit', 'scoreThreshold', 'filter', 'answers'],
};

const vectorsStoreCasesAnnotationsSearchedFilterShape: Shape = {
  kinds: ['object'],
  members: {
    motivation: vectorsStoreCasesMotivationShape,
    entityTypes: { kinds: ['array'], items: { kinds: ['string'] } },
    excludeEntityTypes: { kinds: ['array'], items: { kinds: ['string'] } },
    resourceId: { kinds: ['string'] },
    excludeResourceId: { kinds: ['string'] },
  },
  closed: [
    'motivation',
    'entityTypes',
    'excludeEntityTypes',
    'resourceId',
    'excludeResourceId',
  ],
};

const vectorsStoreCasesAnnotationsSearchedAnswersItemShape: Shape = {
  kinds: ['object'],
  required: ['score', 'resourceId', 'annotationId', 'text', 'entityTypes'],
  members: {
    score: { kinds: ['number'] },
    resourceId: { kinds: ['string'] },
    annotationId: { kinds: ['string'] },
    text: { kinds: ['string'] },
    entityTypes: { kinds: ['array'], items: { kinds: ['string'] } },
    machineRead: { enum: [true] },
  },
  closed: [
    'score',
    'resourceId',
    'annotationId',
    'text',
    'entityTypes',
    'machineRead',
  ],
};

const vectorsStoreCasesAnnotationsSearchedShape: Shape = {
  kinds: ['object'],
  required: ['read', 'embedding', 'limit', 'answers'],
  members: {
    read: { enum: ['annotationsSearched'] },
    embedding: { kinds: ['array'], items: { kinds: ['number'] } },
    limit: { kinds: ['integer'] },
    scoreThreshold: { kinds: ['number'] },
    filter: vectorsStoreCasesAnnotationsSearchedFilterShape,
    answers: {
      kinds: ['array'],
      items: vectorsStoreCasesAnnotationsSearchedAnswersItemShape,
    },
  },
  closed: ['read', 'embedding', 'limit', 'scoreThreshold', 'filter', 'answers'],
};

const vectorsStoreCasesSearchedByResourceShape: Shape = {
  kinds: ['object'],
  required: ['read', 'resourceId', 'limit', 'answers'],
  members: {
    read: { enum: ['searchedByResource'] },
    resourceId: { kinds: ['string'] },
    limit: { kinds: ['integer'] },
    scoreThreshold: { kinds: ['number'] },
    filter: vectorsStoreCasesFilterShape,
    answers: { kinds: ['array'], items: vectorsStoreCasesAnswersItemShape },
  },
  closed: [
    'read',
    'resourceId',
    'limit',
    'scoreThreshold',
    'filter',
    'answers',
  ],
};

const vectorsStoreCasesCountedShape: Shape = {
  kinds: ['object'],
  required: ['read', 'answers'],
  members: {
    read: { enum: ['counted'] },
    answers: { kinds: ['integer'] },
  },
  closed: ['read', 'answers'],
};

const vectorsStoreCasesAnswersValueShape: Shape = {
  kinds: ['object'],
  required: ['contentChecksum', 'mediaType', 'entityTypes'],
  members: {
    contentChecksum: { kinds: ['string'] },
    anchoredTextChecksum: { kinds: ['string'] },
    mediaType: { kinds: ['string'] },
    entityTypes: { kinds: ['array'], items: { kinds: ['string'] } },
    machineRead: { enum: [true] },
  },
  closed: [
    'contentChecksum',
    'anchoredTextChecksum',
    'mediaType',
    'entityTypes',
    'machineRead',
  ],
};

const vectorsStoreCasesStampsListedShape: Shape = {
  kinds: ['object'],
  required: ['read', 'answers'],
  members: {
    read: { enum: ['stampsListed'] },
    answers: { kinds: ['object'], values: vectorsStoreCasesAnswersValueShape },
  },
  closed: ['read', 'answers'],
};

const vectorsStoreCasesStampReadShape: Shape = {
  kinds: ['object'],
  required: ['read', 'resourceId'],
  members: {
    read: { enum: ['stampRead'] },
    resourceId: { kinds: ['string'] },
    answers: vectorsStoreCasesAnswersValueShape,
  },
  closed: ['read', 'resourceId', 'answers'],
};

const vectorsStoreCasesAnnotationStampsListedAnswersValueShape: Shape = {
  kinds: ['object'],
  required: ['resourceId', 'entityTypes'],
  members: {
    resourceId: { kinds: ['string'] },
    entityTypes: { kinds: ['array'], items: { kinds: ['string'] } },
  },
  closed: ['resourceId', 'entityTypes'],
};

const vectorsStoreCasesAnnotationStampsListedShape: Shape = {
  kinds: ['object'],
  required: ['read', 'answers'],
  members: {
    read: { enum: ['annotationStampsListed'] },
    answers: {
      kinds: ['object'],
      values: vectorsStoreCasesAnnotationStampsListedAnswersValueShape,
    },
  },
  closed: ['read', 'answers'],
};

const vectorsStoreCasesDeclinedListedAnswersValueShape: Shape = {
  kinds: ['object'],
  required: ['contentChecksum', 'mediaType', 'reason'],
  members: {
    contentChecksum: { kinds: ['string'] },
    anchoredTextChecksum: { kinds: ['string'] },
    mediaType: { kinds: ['string'] },
    reason: { kinds: ['string'] },
  },
  closed: ['contentChecksum', 'anchoredTextChecksum', 'mediaType', 'reason'],
};

const vectorsStoreCasesDeclinedListedShape: Shape = {
  kinds: ['object'],
  required: ['read', 'answers'],
  members: {
    read: { enum: ['declinedListed'] },
    answers: {
      kinds: ['object'],
      values: vectorsStoreCasesDeclinedListedAnswersValueShape,
    },
  },
  closed: ['read', 'answers'],
};

const vectorsStoreCasesIndexStampReadShape: Shape = {
  kinds: ['object'],
  required: ['read'],
  members: {
    read: { enum: ['indexStampRead'] },
    answers: { kinds: ['object'], values: {} },
  },
  closed: ['read', 'answers'],
};

const vectorsStoreCasesReadsItemShape: Shape = {
  oneOf: [
    vectorsStoreCasesResourcesSearchedShape,
    vectorsStoreCasesAnnotationsSearchedShape,
    vectorsStoreCasesSearchedByResourceShape,
    vectorsStoreCasesCountedShape,
    vectorsStoreCasesStampsListedShape,
    vectorsStoreCasesStampReadShape,
    vectorsStoreCasesAnnotationStampsListedShape,
    vectorsStoreCasesDeclinedListedShape,
    vectorsStoreCasesIndexStampReadShape,
  ],
};

const vectorsStoreCasesCasesItemShape: Shape = {
  kinds: ['object'],
  required: ['why', 'writes', 'reads'],
  members: {
    why: { kinds: ['string'] },
    writes: { kinds: ['array'], items: vectorsStoreCasesWritesItemShape },
    reads: { kinds: ['array'], items: vectorsStoreCasesReadsItemShape },
  },
  closed: ['why', 'writes', 'reads'],
};

const vectorsStoreCasesTableShape: Shape = {
  kinds: ['object'],
  required: ['$comment', 'cases'],
  members: {
    $comment: { kinds: ['string'] },
    cases: { kinds: ['array'], items: vectorsStoreCasesCasesItemShape },
  },
  closed: ['$comment', 'cases'],
};

/** protocol/specs/src/vectors/store-cases.json, read as its table's model. */
export function vectorsStoreCases(root: string): VectorsStoreCasesTable {
  return printed<VectorsStoreCasesTable>(
    root,
    'specs/src/vectors/store-cases.json',
    vectorsStoreCasesTableShape,
  );
}

export type VectorsTokenCasesSmelter = {
  access: 'm';
};

export type VectorsTokenCasesAccessItem = {
  collection: string;
  access: 'r';
};

export type VectorsTokenCasesLibrarian = {
  access: VectorsTokenCasesAccessItem[];
};

export type VectorsTokenCasesClaims = {
  smelter: VectorsTokenCasesSmelter;
  librarian: VectorsTokenCasesLibrarian;
};

export type VectorsTokenCasesCasesItem = {
  why: string;
  kb: string;
  claims: VectorsTokenCasesClaims;
};

export type VectorsTokenCasesTable = {
  $comment: string;
  cases: VectorsTokenCasesCasesItem[];
};

const vectorsTokenCasesSmelterShape: Shape = {
  kinds: ['object'],
  required: ['access'],
  members: {
    access: { enum: ['m'] },
  },
  closed: ['access'],
};

const vectorsTokenCasesAccessItemShape: Shape = {
  kinds: ['object'],
  required: ['collection', 'access'],
  members: {
    collection: { kinds: ['string'] },
    access: { enum: ['r'] },
  },
  closed: ['collection', 'access'],
};

const vectorsTokenCasesLibrarianShape: Shape = {
  kinds: ['object'],
  required: ['access'],
  members: {
    access: { kinds: ['array'], items: vectorsTokenCasesAccessItemShape },
  },
  closed: ['access'],
};

const vectorsTokenCasesClaimsShape: Shape = {
  kinds: ['object'],
  required: ['smelter', 'librarian'],
  members: {
    smelter: vectorsTokenCasesSmelterShape,
    librarian: vectorsTokenCasesLibrarianShape,
  },
  closed: ['smelter', 'librarian'],
};

const vectorsTokenCasesCasesItemShape: Shape = {
  kinds: ['object'],
  required: ['why', 'kb', 'claims'],
  members: {
    why: { kinds: ['string'] },
    kb: { kinds: ['string'] },
    claims: vectorsTokenCasesClaimsShape,
  },
  closed: ['why', 'kb', 'claims'],
};

const vectorsTokenCasesTableShape: Shape = {
  kinds: ['object'],
  required: ['$comment', 'cases'],
  members: {
    $comment: { kinds: ['string'] },
    cases: { kinds: ['array'], items: vectorsTokenCasesCasesItemShape },
  },
  closed: ['$comment', 'cases'],
};

/** protocol/specs/src/vectors/token-cases.json, read as its table's model. */
export function vectorsTokenCases(root: string): VectorsTokenCasesTable {
  return printed<VectorsTokenCasesTable>(
    root,
    'specs/src/vectors/token-cases.json',
    vectorsTokenCasesTableShape,
  );
}

export type WeaverFoldCasesTurnsItem = {
  turnId: string;
  priorTurnId?: string;
  resourceId: string;
};

export type WeaverFoldCasesConversationsItem = {
  conversationId: string;
  created: string;
  turns: WeaverFoldCasesTurnsItem[];
  given: string[];
};

export type WeaverFoldCasesGraph = {
  resources: Json[];
  annotations: Json[];
  conversations: WeaverFoldCasesConversationsItem[];
};

export type WeaverFoldCasesCasesItem = {
  why: string;
  history: Json[];
  graph: WeaverFoldCasesGraph;
  applied: { [key: string]: number };
  refused?: number;
};

export type WeaverFoldCasesTable = {
  $comment: string;
  cases: WeaverFoldCasesCasesItem[];
};

const weaverFoldCasesTurnsItemShape: Shape = {
  kinds: ['object'],
  required: ['turnId', 'resourceId'],
  members: {
    turnId: { kinds: ['string'] },
    priorTurnId: { kinds: ['string'] },
    resourceId: { kinds: ['string'] },
  },
  closed: ['turnId', 'priorTurnId', 'resourceId'],
};

const weaverFoldCasesConversationsItemShape: Shape = {
  kinds: ['object'],
  required: ['conversationId', 'created', 'turns', 'given'],
  members: {
    conversationId: { kinds: ['string'] },
    created: { kinds: ['string'] },
    turns: { kinds: ['array'], items: weaverFoldCasesTurnsItemShape },
    given: { kinds: ['array'], items: { kinds: ['string'] } },
  },
  closed: ['conversationId', 'created', 'turns', 'given'],
};

const weaverFoldCasesGraphShape: Shape = {
  kinds: ['object'],
  required: ['resources', 'annotations', 'conversations'],
  members: {
    resources: { kinds: ['array'], items: {} },
    annotations: { kinds: ['array'], items: {} },
    conversations: {
      kinds: ['array'],
      items: weaverFoldCasesConversationsItemShape,
    },
  },
  closed: ['resources', 'annotations', 'conversations'],
};

const weaverFoldCasesCasesItemShape: Shape = {
  kinds: ['object'],
  required: ['why', 'history', 'graph', 'applied'],
  members: {
    why: { kinds: ['string'] },
    history: { kinds: ['array'], items: {} },
    graph: weaverFoldCasesGraphShape,
    applied: { kinds: ['object'], values: { kinds: ['integer'] } },
    refused: { kinds: ['integer'] },
  },
  closed: ['why', 'history', 'graph', 'applied', 'refused'],
};

const weaverFoldCasesTableShape: Shape = {
  kinds: ['object'],
  required: ['$comment', 'cases'],
  members: {
    $comment: { kinds: ['string'] },
    cases: { kinds: ['array'], items: weaverFoldCasesCasesItemShape },
  },
  closed: ['$comment', 'cases'],
};

/** protocol/specs/src/weaver/fold-cases.json, read as its table's model. */
export function weaverFoldCases(root: string): WeaverFoldCasesTable {
  return printed<WeaverFoldCasesTable>(
    root,
    'specs/src/weaver/fold-cases.json',
    weaverFoldCasesTableShape,
  );
}

const weaverFoldedBusRegistryKindShape: Shape = {
  kinds: ['string'],
  enum: ['resource', 'vocabulary', 'principal', 'conversation'],
};

const weaverFoldedTableShape: Shape = {
  kinds: ['object'],
  required: ['$comment', 'follows', 'events'],
  members: {
    $comment: { kinds: ['string'] },
    follows: { kinds: ['array'], items: weaverFoldedBusRegistryKindShape },
    events: { kinds: ['array'], items: { kinds: ['string'] } },
  },
  closed: ['$comment', 'follows', 'events'],
};

/** protocol/specs/src/weaver/folded.json, read as its table's model. */
export function weaverFolded(root: string): tables['WeaverFolded'] {
  return printed<tables['WeaverFolded']>(
    root,
    'specs/src/weaver/folded.json',
    weaverFoldedTableShape,
  );
}

const weaverMessagesOwnBootRefusalShape: Shape = {
  kinds: ['object'],
  required: ['name', 'situation', 'refusal'],
  members: {
    name: { kinds: ['string'] },
    situation: { kinds: ['string'] },
    refusal: { kinds: ['string'] },
  },
  closed: ['name', 'situation', 'refusal'],
};

const weaverMessagesSharedBootRefusalShape: Shape = {
  kinds: ['object'],
  required: ['name', 'situation', 'bootRefusal'],
  members: {
    name: { kinds: ['string'] },
    situation: { kinds: ['string'] },
    bootRefusal: { kinds: ['string'] },
  },
  closed: ['name', 'situation', 'bootRefusal'],
};

const weaverMessagesWorkerMessagesBootItemShape: Shape = {
  oneOf: [
    weaverMessagesOwnBootRefusalShape,
    weaverMessagesSharedBootRefusalShape,
  ],
};

const weaverMessagesLogLevelShape: Shape = {
  kinds: ['string'],
  enum: ['error', 'warn', 'info', 'http', 'debug'],
};

const weaverMessagesSmelterMessagesLoggedItemShape: Shape = {
  kinds: ['object'],
  required: ['name', 'level', 'situation', 'message', 'fields', 'carries'],
  members: {
    name: { kinds: ['string'] },
    level: weaverMessagesLogLevelShape,
    situation: { kinds: ['string'] },
    message: { kinds: ['string'] },
    fields: { kinds: ['object'], values: { kinds: ['string'] } },
    carries: { kinds: ['array'], items: { kinds: ['string'] } },
  },
  closed: ['name', 'level', 'situation', 'message', 'fields', 'carries'],
};

const weaverMessagesTableShape: Shape = {
  kinds: ['object'],
  required: ['$comment', 'boot', 'logged'],
  members: {
    $comment: { kinds: ['string'] },
    boot: {
      kinds: ['array'],
      items: weaverMessagesWorkerMessagesBootItemShape,
    },
    logged: {
      kinds: ['array'],
      items: weaverMessagesSmelterMessagesLoggedItemShape,
    },
  },
  closed: ['$comment', 'boot', 'logged'],
};

/** protocol/specs/src/weaver/messages.json, read as its table's model. */
export function weaverMessages(root: string): tables['WeaverMessages'] {
  return printed<tables['WeaverMessages']>(
    root,
    'specs/src/weaver/messages.json',
    weaverMessagesTableShape,
  );
}

const workerAnswerFormatsFormatsItemShape: Shape = {
  kinds: ['object'],
  required: ['name', 'about', 'element'],
  members: {
    name: { kinds: ['string'] },
    about: { kinds: ['string'] },
    element: { kinds: ['object', 'boolean'] },
  },
  closed: ['name', 'about', 'element'],
};

const workerAnswerFormatsTableShape: Shape = {
  kinds: ['object'],
  required: ['$comment', 'formats'],
  members: {
    $comment: { kinds: ['string'] },
    formats: { kinds: ['array'], items: workerAnswerFormatsFormatsItemShape },
  },
  closed: ['$comment', 'formats'],
};

/** protocol/specs/src/worker/answer-formats.json, read as its table's model. */
export function workerAnswerFormats(
  root: string,
): tables['WorkerAnswerFormats'] {
  return printed<tables['WorkerAnswerFormats']>(
    root,
    'specs/src/worker/answer-formats.json',
    workerAnswerFormatsTableShape,
  );
}

export type WorkerChunkPlanCasesSizing = {
  growBelow: number;
  shrinkAbove: number;
  growFactor: number;
  shrinkFactor: number;
};

export type WorkerChunkPlanCasesLimits = {
  contextTokens: number;
  maxOutputTokens: number;
  outputTokensPerHour?: number;
};

export type WorkerChunkPlanCasesBudgetBudget = {
  size: number;
  overlap: number;
  floor: number;
  ceiling: number;
  outputBudget: number;
};

export type WorkerChunkPlanCasesBudget = {
  kind: 'budget';
  why: string;
  limits: WorkerChunkPlanCasesLimits;
  scaffoldTokens: number;
  typesPerCall: number;
  budget: WorkerChunkPlanCasesBudgetBudget;
};

export type WorkerChunkPlanCasesWorkerFailureClassCasesStatus = number | string;

export type WorkerChunkPlanCasesWorkerFailureClassCasesVerdict = {
  found: number;
  counted: number;
  pieceChars: number;
};

export type WorkerChunkPlanCasesWorkerFailureClassCasesFailure = {
  name?: string;
  stopReason?: string;
  aborted?: true;
  status?: WorkerChunkPlanCasesWorkerFailureClassCasesStatus;
  salvage?: string[];
  verdict?: WorkerChunkPlanCasesWorkerFailureClassCasesVerdict;
};

export type WorkerChunkPlanCasesRefused = {
  kind: 'budget';
  why: string;
  limits: WorkerChunkPlanCasesLimits;
  scaffoldTokens: number;
  typesPerCall: number;
  refused: WorkerChunkPlanCasesWorkerFailureClassCasesFailure;
};

export type WorkerChunkPlanCasesRecovered = number | 'uncut';

export type WorkerChunkPlanCasesOutcome = {
  recovered?: WorkerChunkPlanCasesRecovered;
  outputTokens?: number;
};

export type WorkerChunkPlanCasesBounds = {
  floor: number;
  ceiling: number;
  outputBudget: number;
};

export type WorkerChunkPlanCasesNextSize = {
  kind: 'step';
  why: string;
  size: number;
  outcome: WorkerChunkPlanCasesOutcome;
  bounds: WorkerChunkPlanCasesBounds;
  nextSize: number;
};

export type WorkerChunkPlanCasesOutcomesItem = {
  recovered?: WorkerChunkPlanCasesRecovered;
  outputTokens?: number;
  fails?: true;
};

export type WorkerChunkPlanCasesPiecesItem = {
  at: number;
  to: number;
  size: number;
  next: number;
};

export type WorkerChunkPlanCasesPieces = {
  kind: 'walk';
  why: string;
  text: string;
  budget: WorkerChunkPlanCasesBudgetBudget;
  outcomes: WorkerChunkPlanCasesOutcomesItem[];
  pieces: WorkerChunkPlanCasesPiecesItem[];
  completes: boolean;
  resume?: Json;
};

export type WorkerChunkPlanCasesItems = {
  items: string[];
  outputTokens?: number;
  counted?: number;
};

export type WorkerChunkPlanCasesFails = {
  fails: WorkerChunkPlanCasesWorkerFailureClassCasesFailure;
};

export type WorkerChunkPlanCasesRepliesItem =
  WorkerChunkPlanCasesItems | WorkerChunkPlanCasesFails;

export type WorkerChunkPlanCasesAskedItem = {
  from: number;
  to: number;
};

export type WorkerChunkPlanCasesResultResult = {
  items: string[];
  recovered?: WorkerChunkPlanCasesRecovered;
  outputTokens?: number;
  counted: number[];
  underReported: WorkerChunkPlanCasesWorkerFailureClassCasesVerdict[];
};

export type WorkerChunkPlanCasesResult = {
  kind: 'descent';
  why: string;
  piece: string;
  overlap: number;
  replies: WorkerChunkPlanCasesRepliesItem[];
  asked: WorkerChunkPlanCasesAskedItem[];
  result: WorkerChunkPlanCasesResultResult;
};

export type WorkerChunkPlanCasesRaises = {
  kind: 'descent';
  why: string;
  piece: string;
  overlap: number;
  replies: WorkerChunkPlanCasesRepliesItem[];
  asked: WorkerChunkPlanCasesAskedItem[];
  raises: number;
};

export type WorkerChunkPlanCasesCasesItem =
  | WorkerChunkPlanCasesBudget
  | WorkerChunkPlanCasesRefused
  | WorkerChunkPlanCasesNextSize
  | WorkerChunkPlanCasesPieces
  | WorkerChunkPlanCasesResult
  | WorkerChunkPlanCasesRaises;

export type WorkerChunkPlanCasesTable = {
  $comment: string;
  sizing: WorkerChunkPlanCasesSizing;
  cases: WorkerChunkPlanCasesCasesItem[];
};

const workerChunkPlanCasesSizingShape: Shape = {
  kinds: ['object'],
  required: ['growBelow', 'shrinkAbove', 'growFactor', 'shrinkFactor'],
  members: {
    growBelow: { kinds: ['number'] },
    shrinkAbove: { kinds: ['number'] },
    growFactor: { kinds: ['number'] },
    shrinkFactor: { kinds: ['number'] },
  },
  closed: ['growBelow', 'shrinkAbove', 'growFactor', 'shrinkFactor'],
};

const workerChunkPlanCasesLimitsShape: Shape = {
  kinds: ['object'],
  required: ['contextTokens', 'maxOutputTokens'],
  members: {
    contextTokens: { kinds: ['integer'] },
    maxOutputTokens: { kinds: ['integer'] },
    outputTokensPerHour: { kinds: ['integer'] },
  },
  closed: ['contextTokens', 'maxOutputTokens', 'outputTokensPerHour'],
};

const workerChunkPlanCasesBudgetBudgetShape: Shape = {
  kinds: ['object'],
  required: ['size', 'overlap', 'floor', 'ceiling', 'outputBudget'],
  members: {
    size: { kinds: ['integer'] },
    overlap: { kinds: ['integer'] },
    floor: { kinds: ['integer'] },
    ceiling: { kinds: ['integer'] },
    outputBudget: { kinds: ['integer'] },
  },
  closed: ['size', 'overlap', 'floor', 'ceiling', 'outputBudget'],
};

const workerChunkPlanCasesBudgetShape: Shape = {
  kinds: ['object'],
  required: [
    'kind',
    'why',
    'limits',
    'scaffoldTokens',
    'typesPerCall',
    'budget',
  ],
  members: {
    kind: { enum: ['budget'] },
    why: { kinds: ['string'] },
    limits: workerChunkPlanCasesLimitsShape,
    scaffoldTokens: { kinds: ['integer'] },
    typesPerCall: { kinds: ['integer'] },
    budget: workerChunkPlanCasesBudgetBudgetShape,
  },
  closed: ['kind', 'why', 'limits', 'scaffoldTokens', 'typesPerCall', 'budget'],
};

const workerChunkPlanCasesWorkerFailureClassCasesStatusShape: Shape = {
  oneOf: [{ kinds: ['integer'] }, { kinds: ['string'] }],
};

const workerChunkPlanCasesWorkerFailureClassCasesVerdictShape: Shape = {
  kinds: ['object'],
  required: ['found', 'counted', 'pieceChars'],
  members: {
    found: { kinds: ['integer'] },
    counted: { kinds: ['integer'] },
    pieceChars: { kinds: ['integer'] },
  },
  closed: ['found', 'counted', 'pieceChars'],
};

const workerChunkPlanCasesWorkerFailureClassCasesFailureShape: Shape = {
  kinds: ['object'],
  members: {
    name: { kinds: ['string'] },
    stopReason: { kinds: ['string'] },
    aborted: { enum: [true] },
    status: workerChunkPlanCasesWorkerFailureClassCasesStatusShape,
    salvage: { kinds: ['array'], items: { kinds: ['string'] } },
    verdict: workerChunkPlanCasesWorkerFailureClassCasesVerdictShape,
  },
  closed: ['name', 'stopReason', 'aborted', 'status', 'salvage', 'verdict'],
};

const workerChunkPlanCasesRefusedShape: Shape = {
  kinds: ['object'],
  required: [
    'kind',
    'why',
    'limits',
    'scaffoldTokens',
    'typesPerCall',
    'refused',
  ],
  members: {
    kind: { enum: ['budget'] },
    why: { kinds: ['string'] },
    limits: workerChunkPlanCasesLimitsShape,
    scaffoldTokens: { kinds: ['integer'] },
    typesPerCall: { kinds: ['integer'] },
    refused: workerChunkPlanCasesWorkerFailureClassCasesFailureShape,
  },
  closed: [
    'kind',
    'why',
    'limits',
    'scaffoldTokens',
    'typesPerCall',
    'refused',
  ],
};

const workerChunkPlanCasesRecoveredShape: Shape = {
  oneOf: [{ kinds: ['integer'] }, { enum: ['uncut'] }],
};

const workerChunkPlanCasesOutcomeShape: Shape = {
  kinds: ['object'],
  members: {
    recovered: workerChunkPlanCasesRecoveredShape,
    outputTokens: { kinds: ['integer'] },
  },
  closed: ['recovered', 'outputTokens'],
};

const workerChunkPlanCasesBoundsShape: Shape = {
  kinds: ['object'],
  required: ['floor', 'ceiling', 'outputBudget'],
  members: {
    floor: { kinds: ['integer'] },
    ceiling: { kinds: ['integer'] },
    outputBudget: { kinds: ['integer'] },
  },
  closed: ['floor', 'ceiling', 'outputBudget'],
};

const workerChunkPlanCasesNextSizeShape: Shape = {
  kinds: ['object'],
  required: ['kind', 'why', 'size', 'outcome', 'bounds', 'nextSize'],
  members: {
    kind: { enum: ['step'] },
    why: { kinds: ['string'] },
    size: { kinds: ['integer'] },
    outcome: workerChunkPlanCasesOutcomeShape,
    bounds: workerChunkPlanCasesBoundsShape,
    nextSize: { kinds: ['integer'] },
  },
  closed: ['kind', 'why', 'size', 'outcome', 'bounds', 'nextSize'],
};

const workerChunkPlanCasesOutcomesItemShape: Shape = {
  kinds: ['object'],
  members: {
    recovered: workerChunkPlanCasesRecoveredShape,
    outputTokens: { kinds: ['integer'] },
    fails: { enum: [true] },
  },
  closed: ['recovered', 'outputTokens', 'fails'],
};

const workerChunkPlanCasesPiecesItemShape: Shape = {
  kinds: ['object'],
  required: ['at', 'to', 'size', 'next'],
  members: {
    at: { kinds: ['integer'] },
    to: { kinds: ['integer'] },
    size: { kinds: ['integer'] },
    next: { kinds: ['integer'] },
  },
  closed: ['at', 'to', 'size', 'next'],
};

const workerChunkPlanCasesPiecesShape: Shape = {
  kinds: ['object'],
  required: [
    'kind',
    'why',
    'text',
    'budget',
    'outcomes',
    'pieces',
    'completes',
  ],
  members: {
    kind: { enum: ['walk'] },
    why: { kinds: ['string'] },
    text: { kinds: ['string'] },
    budget: workerChunkPlanCasesBudgetBudgetShape,
    outcomes: {
      kinds: ['array'],
      items: workerChunkPlanCasesOutcomesItemShape,
    },
    pieces: { kinds: ['array'], items: workerChunkPlanCasesPiecesItemShape },
    completes: { kinds: ['boolean'] },
    resume: {},
  },
  closed: [
    'kind',
    'why',
    'text',
    'budget',
    'outcomes',
    'pieces',
    'completes',
    'resume',
  ],
};

const workerChunkPlanCasesItemsShape: Shape = {
  kinds: ['object'],
  required: ['items'],
  members: {
    items: { kinds: ['array'], items: { kinds: ['string'] } },
    outputTokens: { kinds: ['integer'] },
    counted: { kinds: ['integer'] },
  },
  closed: ['items', 'outputTokens', 'counted'],
};

const workerChunkPlanCasesFailsShape: Shape = {
  kinds: ['object'],
  required: ['fails'],
  members: {
    fails: workerChunkPlanCasesWorkerFailureClassCasesFailureShape,
  },
  closed: ['fails'],
};

const workerChunkPlanCasesRepliesItemShape: Shape = {
  oneOf: [workerChunkPlanCasesItemsShape, workerChunkPlanCasesFailsShape],
};

const workerChunkPlanCasesAskedItemShape: Shape = {
  kinds: ['object'],
  required: ['from', 'to'],
  members: {
    from: { kinds: ['integer'] },
    to: { kinds: ['integer'] },
  },
  closed: ['from', 'to'],
};

const workerChunkPlanCasesResultResultShape: Shape = {
  kinds: ['object'],
  required: ['items', 'counted', 'underReported'],
  members: {
    items: { kinds: ['array'], items: { kinds: ['string'] } },
    recovered: workerChunkPlanCasesRecoveredShape,
    outputTokens: { kinds: ['integer'] },
    counted: { kinds: ['array'], items: { kinds: ['integer'] } },
    underReported: {
      kinds: ['array'],
      items: workerChunkPlanCasesWorkerFailureClassCasesVerdictShape,
    },
  },
  closed: ['items', 'recovered', 'outputTokens', 'counted', 'underReported'],
};

const workerChunkPlanCasesResultShape: Shape = {
  kinds: ['object'],
  required: ['kind', 'why', 'piece', 'overlap', 'replies', 'asked', 'result'],
  members: {
    kind: { enum: ['descent'] },
    why: { kinds: ['string'] },
    piece: { kinds: ['string'] },
    overlap: { kinds: ['integer'] },
    replies: { kinds: ['array'], items: workerChunkPlanCasesRepliesItemShape },
    asked: { kinds: ['array'], items: workerChunkPlanCasesAskedItemShape },
    result: workerChunkPlanCasesResultResultShape,
  },
  closed: ['kind', 'why', 'piece', 'overlap', 'replies', 'asked', 'result'],
};

const workerChunkPlanCasesRaisesShape: Shape = {
  kinds: ['object'],
  required: ['kind', 'why', 'piece', 'overlap', 'replies', 'asked', 'raises'],
  members: {
    kind: { enum: ['descent'] },
    why: { kinds: ['string'] },
    piece: { kinds: ['string'] },
    overlap: { kinds: ['integer'] },
    replies: { kinds: ['array'], items: workerChunkPlanCasesRepliesItemShape },
    asked: { kinds: ['array'], items: workerChunkPlanCasesAskedItemShape },
    raises: { kinds: ['integer'] },
  },
  closed: ['kind', 'why', 'piece', 'overlap', 'replies', 'asked', 'raises'],
};

const workerChunkPlanCasesCasesItemShape: Shape = {
  oneOf: [
    workerChunkPlanCasesBudgetShape,
    workerChunkPlanCasesRefusedShape,
    workerChunkPlanCasesNextSizeShape,
    workerChunkPlanCasesPiecesShape,
    workerChunkPlanCasesResultShape,
    workerChunkPlanCasesRaisesShape,
  ],
};

const workerChunkPlanCasesTableShape: Shape = {
  kinds: ['object'],
  required: ['$comment', 'sizing', 'cases'],
  members: {
    $comment: { kinds: ['string'] },
    sizing: workerChunkPlanCasesSizingShape,
    cases: { kinds: ['array'], items: workerChunkPlanCasesCasesItemShape },
  },
  closed: ['$comment', 'sizing', 'cases'],
};

/** protocol/specs/src/worker/chunk-plan-cases.json, read as its table's model. */
export function workerChunkPlanCases(root: string): WorkerChunkPlanCasesTable {
  return printed<WorkerChunkPlanCasesTable>(
    root,
    'specs/src/worker/chunk-plan-cases.json',
    workerChunkPlanCasesTableShape,
  );
}

export type WorkerCitationCasesFormat =
  'text/plain' | 'text/markdown' | 'application/pdf';

export type WorkerCitationCasesCitationsItem = {
  resourceId: string;
  annotationId?: string;
  start: number;
  end: number;
  exact: string;
};

export type WorkerCitationCasesResolved = {
  text: string;
  citations: WorkerCitationCasesCitationsItem[];
};

export type WorkerCitationCasesCasesItem = {
  why: string;
  text: string;
  format: WorkerCitationCasesFormat;
  contextResourceIds: string[];
  contextAnnotationIds: string[];
  contextNames: { [key: string]: string };
  resolved: WorkerCitationCasesResolved;
  dropped: string[];
};

export type WorkerCitationCasesContextsItem = {
  why: string;
  context: Json | null;
  resourceIds: string[];
  annotationIds: string[];
  names: { [key: string]: string };
};

export type WorkerCitationCasesTable = {
  $comment: string;
  cases: WorkerCitationCasesCasesItem[];
  contexts: WorkerCitationCasesContextsItem[];
};

const workerCitationCasesFormatShape: Shape = {
  kinds: ['string'],
  enum: ['text/plain', 'text/markdown', 'application/pdf'],
};

const workerCitationCasesCitationsItemShape: Shape = {
  kinds: ['object'],
  required: ['resourceId', 'start', 'end', 'exact'],
  members: {
    resourceId: { kinds: ['string'] },
    annotationId: { kinds: ['string'] },
    start: { kinds: ['integer'] },
    end: { kinds: ['integer'] },
    exact: { kinds: ['string'] },
  },
  closed: ['resourceId', 'annotationId', 'start', 'end', 'exact'],
};

const workerCitationCasesResolvedShape: Shape = {
  kinds: ['object'],
  required: ['text', 'citations'],
  members: {
    text: { kinds: ['string'] },
    citations: {
      kinds: ['array'],
      items: workerCitationCasesCitationsItemShape,
    },
  },
  closed: ['text', 'citations'],
};

const workerCitationCasesCasesItemShape: Shape = {
  kinds: ['object'],
  required: [
    'why',
    'text',
    'format',
    'contextResourceIds',
    'contextAnnotationIds',
    'contextNames',
    'resolved',
    'dropped',
  ],
  members: {
    why: { kinds: ['string'] },
    text: { kinds: ['string'] },
    format: workerCitationCasesFormatShape,
    contextResourceIds: { kinds: ['array'], items: { kinds: ['string'] } },
    contextAnnotationIds: { kinds: ['array'], items: { kinds: ['string'] } },
    contextNames: { kinds: ['object'], values: { kinds: ['string'] } },
    resolved: workerCitationCasesResolvedShape,
    dropped: { kinds: ['array'], items: { kinds: ['string'] } },
  },
  closed: [
    'why',
    'text',
    'format',
    'contextResourceIds',
    'contextAnnotationIds',
    'contextNames',
    'resolved',
    'dropped',
  ],
};

const workerCitationCasesContextsItemShape: Shape = {
  kinds: ['object'],
  required: ['why', 'context', 'resourceIds', 'annotationIds', 'names'],
  members: {
    why: { kinds: ['string'] },
    context: { oneOf: [{}, { kinds: ['null'] }] },
    resourceIds: { kinds: ['array'], items: { kinds: ['string'] } },
    annotationIds: { kinds: ['array'], items: { kinds: ['string'] } },
    names: { kinds: ['object'], values: { kinds: ['string'] } },
  },
  closed: ['why', 'context', 'resourceIds', 'annotationIds', 'names'],
};

const workerCitationCasesTableShape: Shape = {
  kinds: ['object'],
  required: ['$comment', 'cases', 'contexts'],
  members: {
    $comment: { kinds: ['string'] },
    cases: { kinds: ['array'], items: workerCitationCasesCasesItemShape },
    contexts: { kinds: ['array'], items: workerCitationCasesContextsItemShape },
  },
  closed: ['$comment', 'cases', 'contexts'],
};

/** protocol/specs/src/worker/citation-cases.json, read as its table's model. */
export function workerCitationCases(root: string): WorkerCitationCasesTable {
  return printed<WorkerCitationCasesTable>(
    root,
    'specs/src/worker/citation-cases.json',
    workerCitationCasesTableShape,
  );
}

export type WorkerExtractionCasesHeldBeside = {
  encrypted: string;
  legibleScan: string;
  legibleGermanScan: string;
};

export type WorkerExtractionCasesPdfClass = 'A' | 'B' | 'C' | 'D' | 'E';

export type WorkerExtractionCasesExtractionMethod =
  'pdf-text-layer' | 'table' | 'form' | 'ocr' | 'transcribed';

export type WorkerExtractionCasesRead = {
  why: string;
  fixture: string;
  language?: string;
  pdfClass: WorkerExtractionCasesPdfClass;
  method: WorkerExtractionCasesExtractionMethod;
  pagesWithItems: number;
  words: string[];
  onPage?: { [key: string]: number };
  absent?: string[];
  rows?: string[][];
  unreadPages?: number[];
};

export type WorkerExtractionCasesExtractionDeclinedReason =
  | 'no-text-layer'
  | 'encrypted'
  | 'corrupt'
  | 'too-large'
  | 'language-not-taken';

export type WorkerExtractionCasesFileDeclined = {
  why: string;
  fixture: string;
  language?: string;
  declined: WorkerExtractionCasesExtractionDeclinedReason;
};

export type WorkerExtractionCasesUtf8 = {
  utf8: string;
};

export type WorkerExtractionCasesLength = {
  length: number;
};

export type WorkerExtractionCasesBytes =
  WorkerExtractionCasesUtf8 | WorkerExtractionCasesLength;

export type WorkerExtractionCasesBytesDeclined = {
  why: string;
  bytes: WorkerExtractionCasesBytes;
  declined: WorkerExtractionCasesExtractionDeclinedReason;
};

export type WorkerExtractionCasesCasesItem =
  | WorkerExtractionCasesRead
  | WorkerExtractionCasesFileDeclined
  | WorkerExtractionCasesBytesDeclined;

export type WorkerExtractionCasesTable = {
  $comment: string;
  fixtures: string;
  heldBeside: WorkerExtractionCasesHeldBeside;
  largestPdfBytes: number;
  largestTextWords: number;
  largestTextCharacters: number;
  cases: WorkerExtractionCasesCasesItem[];
};

const workerExtractionCasesHeldBesideShape: Shape = {
  kinds: ['object'],
  required: ['encrypted', 'legibleScan', 'legibleGermanScan'],
  members: {
    encrypted: { kinds: ['string'] },
    legibleScan: { kinds: ['string'] },
    legibleGermanScan: { kinds: ['string'] },
  },
  closed: ['encrypted', 'legibleScan', 'legibleGermanScan'],
};

const workerExtractionCasesPdfClassShape: Shape = {
  kinds: ['string'],
  enum: ['A', 'B', 'C', 'D', 'E'],
};

const workerExtractionCasesExtractionMethodShape: Shape = {
  kinds: ['string'],
  enum: ['pdf-text-layer', 'table', 'form', 'ocr', 'transcribed'],
};

const workerExtractionCasesReadShape: Shape = {
  kinds: ['object'],
  required: ['why', 'fixture', 'pdfClass', 'method', 'pagesWithItems', 'words'],
  members: {
    why: { kinds: ['string'] },
    fixture: { kinds: ['string'] },
    language: { kinds: ['string'] },
    pdfClass: workerExtractionCasesPdfClassShape,
    method: workerExtractionCasesExtractionMethodShape,
    pagesWithItems: { kinds: ['integer'] },
    words: { kinds: ['array'], items: { kinds: ['string'] } },
    onPage: { kinds: ['object'], values: { kinds: ['integer'] } },
    absent: { kinds: ['array'], items: { kinds: ['string'] } },
    rows: {
      kinds: ['array'],
      items: { kinds: ['array'], items: { kinds: ['string'] } },
    },
    unreadPages: { kinds: ['array'], items: { kinds: ['integer'] } },
  },
  closed: [
    'why',
    'fixture',
    'language',
    'pdfClass',
    'method',
    'pagesWithItems',
    'words',
    'onPage',
    'absent',
    'rows',
    'unreadPages',
  ],
};

const workerExtractionCasesExtractionDeclinedReasonShape: Shape = {
  kinds: ['string'],
  enum: [
    'no-text-layer',
    'encrypted',
    'corrupt',
    'too-large',
    'language-not-taken',
  ],
};

const workerExtractionCasesFileDeclinedShape: Shape = {
  kinds: ['object'],
  required: ['why', 'fixture', 'declined'],
  members: {
    why: { kinds: ['string'] },
    fixture: { kinds: ['string'] },
    language: { kinds: ['string'] },
    declined: workerExtractionCasesExtractionDeclinedReasonShape,
  },
  closed: ['why', 'fixture', 'language', 'declined'],
};

const workerExtractionCasesUtf8Shape: Shape = {
  kinds: ['object'],
  required: ['utf8'],
  members: {
    utf8: { kinds: ['string'] },
  },
  closed: ['utf8'],
};

const workerExtractionCasesLengthShape: Shape = {
  kinds: ['object'],
  required: ['length'],
  members: {
    length: { kinds: ['integer'] },
  },
  closed: ['length'],
};

const workerExtractionCasesBytesShape: Shape = {
  oneOf: [workerExtractionCasesUtf8Shape, workerExtractionCasesLengthShape],
};

const workerExtractionCasesBytesDeclinedShape: Shape = {
  kinds: ['object'],
  required: ['why', 'bytes', 'declined'],
  members: {
    why: { kinds: ['string'] },
    bytes: workerExtractionCasesBytesShape,
    declined: workerExtractionCasesExtractionDeclinedReasonShape,
  },
  closed: ['why', 'bytes', 'declined'],
};

const workerExtractionCasesCasesItemShape: Shape = {
  oneOf: [
    workerExtractionCasesReadShape,
    workerExtractionCasesFileDeclinedShape,
    workerExtractionCasesBytesDeclinedShape,
  ],
};

const workerExtractionCasesTableShape: Shape = {
  kinds: ['object'],
  required: [
    '$comment',
    'fixtures',
    'heldBeside',
    'largestPdfBytes',
    'largestTextWords',
    'largestTextCharacters',
    'cases',
  ],
  members: {
    $comment: { kinds: ['string'] },
    fixtures: { kinds: ['string'] },
    heldBeside: workerExtractionCasesHeldBesideShape,
    largestPdfBytes: { kinds: ['integer'] },
    largestTextWords: { kinds: ['integer'] },
    largestTextCharacters: { kinds: ['integer'] },
    cases: { kinds: ['array'], items: workerExtractionCasesCasesItemShape },
  },
  closed: [
    '$comment',
    'fixtures',
    'heldBeside',
    'largestPdfBytes',
    'largestTextWords',
    'largestTextCharacters',
    'cases',
  ],
};

/** protocol/specs/src/worker/extraction-cases.json, read as its table's model. */
export function workerExtractionCases(
  root: string,
): WorkerExtractionCasesTable {
  return printed<WorkerExtractionCasesTable>(
    root,
    'specs/src/worker/extraction-cases.json',
    workerExtractionCasesTableShape,
  );
}

export type WorkerFailureClassCasesStatus = number | string;

export type WorkerFailureClassCasesVerdict = {
  found: number;
  counted: number;
  pieceChars: number;
};

export type WorkerFailureClassCasesObject = {
  name?: string;
  stopReason?: string;
  aborted?: true;
  status?: WorkerFailureClassCasesStatus;
  salvage?: string[];
  verdict?: WorkerFailureClassCasesVerdict;
};

export type WorkerFailureClassCasesFailure =
  WorkerFailureClassCasesObject | string;

export type WorkerFailureClassCasesFailureClass =
  'transient' | 'deterministic' | 'withheld';

export type WorkerFailureClassCasesCasesItem = {
  why: string;
  failure: WorkerFailureClassCasesFailure | null;
  failureClass: WorkerFailureClassCasesFailureClass | null;
};

export type WorkerFailureClassCasesTable = {
  $comment: string;
  cases: WorkerFailureClassCasesCasesItem[];
};

const workerFailureClassCasesStatusShape: Shape = {
  oneOf: [{ kinds: ['integer'] }, { kinds: ['string'] }],
};

const workerFailureClassCasesVerdictShape: Shape = {
  kinds: ['object'],
  required: ['found', 'counted', 'pieceChars'],
  members: {
    found: { kinds: ['integer'] },
    counted: { kinds: ['integer'] },
    pieceChars: { kinds: ['integer'] },
  },
  closed: ['found', 'counted', 'pieceChars'],
};

const workerFailureClassCasesObjectShape: Shape = {
  kinds: ['object'],
  members: {
    name: { kinds: ['string'] },
    stopReason: { kinds: ['string'] },
    aborted: { enum: [true] },
    status: workerFailureClassCasesStatusShape,
    salvage: { kinds: ['array'], items: { kinds: ['string'] } },
    verdict: workerFailureClassCasesVerdictShape,
  },
  closed: ['name', 'stopReason', 'aborted', 'status', 'salvage', 'verdict'],
};

const workerFailureClassCasesFailureShape: Shape = {
  oneOf: [workerFailureClassCasesObjectShape, { kinds: ['string'] }],
};

const workerFailureClassCasesFailureClassShape: Shape = {
  kinds: ['string'],
  enum: ['transient', 'deterministic', 'withheld'],
};

const workerFailureClassCasesCasesItemShape: Shape = {
  kinds: ['object'],
  required: ['why', 'failure', 'failureClass'],
  members: {
    why: { kinds: ['string'] },
    failure: {
      oneOf: [workerFailureClassCasesFailureShape, { kinds: ['null'] }],
    },
    failureClass: {
      oneOf: [workerFailureClassCasesFailureClassShape, { kinds: ['null'] }],
    },
  },
  closed: ['why', 'failure', 'failureClass'],
};

const workerFailureClassCasesTableShape: Shape = {
  kinds: ['object'],
  required: ['$comment', 'cases'],
  members: {
    $comment: { kinds: ['string'] },
    cases: { kinds: ['array'], items: workerFailureClassCasesCasesItemShape },
  },
  closed: ['$comment', 'cases'],
};

/** protocol/specs/src/worker/failure-class-cases.json, read as its table's model. */
export function workerFailureClassCases(
  root: string,
): WorkerFailureClassCasesTable {
  return printed<WorkerFailureClassCasesTable>(
    root,
    'specs/src/worker/failure-class-cases.json',
    workerFailureClassCasesTableShape,
  );
}

const workerGenerationChoicesTasksItemShape: Shape = {
  kinds: ['object'],
  required: ['value', 'label', 'asks'],
  members: {
    value: { kinds: ['string'] },
    label: { kinds: ['string'] },
    asks: { kinds: ['string'] },
  },
  closed: ['value', 'label', 'asks'],
};

const workerGenerationChoicesStructuresItemShape: Shape = {
  kinds: ['object'],
  required: ['value', 'label', 'asks'],
  members: {
    value: { kinds: ['string'] },
    label: { kinds: ['string'] },
    asks: { kinds: ['string'] },
  },
  closed: ['value', 'label', 'asks'],
};

const workerGenerationChoicesTableShape: Shape = {
  kinds: ['object'],
  required: ['$comment', 'tasks', 'unsetTask', 'structures'],
  members: {
    $comment: { kinds: ['string'] },
    tasks: { kinds: ['array'], items: workerGenerationChoicesTasksItemShape },
    unsetTask: { kinds: ['string'] },
    structures: {
      kinds: ['array'],
      items: workerGenerationChoicesStructuresItemShape,
    },
  },
  closed: ['$comment', 'tasks', 'unsetTask', 'structures'],
};

/** protocol/specs/src/worker/generation-choices.json, read as its table's model. */
export function workerGenerationChoices(
  root: string,
): tables['WorkerGenerationChoices'] {
  return printed<tables['WorkerGenerationChoices']>(
    root,
    'specs/src/worker/generation-choices.json',
    workerGenerationChoicesTableShape,
  );
}

const workerMessagesOwnBootRefusalShape: Shape = {
  kinds: ['object'],
  required: ['name', 'situation', 'refusal'],
  members: {
    name: { kinds: ['string'] },
    situation: { kinds: ['string'] },
    refusal: { kinds: ['string'] },
  },
  closed: ['name', 'situation', 'refusal'],
};

const workerMessagesSharedBootRefusalShape: Shape = {
  kinds: ['object'],
  required: ['name', 'situation', 'bootRefusal'],
  members: {
    name: { kinds: ['string'] },
    situation: { kinds: ['string'] },
    bootRefusal: { kinds: ['string'] },
  },
  closed: ['name', 'situation', 'bootRefusal'],
};

const workerMessagesBootItemShape: Shape = {
  oneOf: [
    workerMessagesOwnBootRefusalShape,
    workerMessagesSharedBootRefusalShape,
  ],
};

const workerMessagesJobShape: Shape = {
  kinds: ['object'],
  required: ['mark', 'yield'],
  members: {
    mark: { kinds: ['string'] },
    yield: { kinds: ['string'] },
  },
  closed: ['mark', 'yield'],
};

const workerMessagesErrorsItemShape: Shape = {
  kinds: ['object'],
  required: ['name', 'situation', 'error'],
  members: {
    name: { kinds: ['string'] },
    situation: { kinds: ['string'] },
    error: { kinds: ['string'] },
  },
  closed: ['name', 'situation', 'error'],
};

const workerMessagesFactoryItemShape: Shape = {
  kinds: ['object'],
  required: ['name', 'situation', 'refused'],
  members: {
    name: { kinds: ['string'] },
    situation: { kinds: ['string'] },
    refused: { kinds: ['string'] },
  },
  closed: ['name', 'situation', 'refused'],
};

const workerMessagesDetailsItemShape: Shape = {
  kinds: ['object'],
  required: ['name', 'situation', 'detail'],
  members: {
    name: { kinds: ['string'] },
    situation: { kinds: ['string'] },
    detail: { kinds: ['string'] },
  },
  closed: ['name', 'situation', 'detail'],
};

const workerMessagesWaitsItemShape: Shape = {
  kinds: ['object'],
  required: ['name', 'situation', 'said'],
  members: {
    name: { kinds: ['string'] },
    situation: { kinds: ['string'] },
    said: { kinds: ['string'] },
  },
  closed: ['name', 'situation', 'said'],
};

const workerMessagesSaidItemShape: Shape = {
  kinds: ['object'],
  required: ['name', 'situation', 'said'],
  members: {
    name: { kinds: ['string'] },
    situation: { kinds: ['string'] },
    said: { kinds: ['string'] },
  },
  closed: ['name', 'situation', 'said'],
};

const workerMessagesStopDetailsItemShape: Shape = {
  kinds: ['object'],
  required: ['name', 'situation', 'said'],
  members: {
    name: { kinds: ['string'] },
    situation: { kinds: ['string'] },
    said: { kinds: ['string'] },
  },
  closed: ['name', 'situation', 'said'],
};

const workerMessagesLogLevelShape: Shape = {
  kinds: ['string'],
  enum: ['error', 'warn', 'info', 'http', 'debug'],
};

const workerMessagesSmelterMessagesLoggedItemShape: Shape = {
  kinds: ['object'],
  required: ['name', 'level', 'situation', 'message', 'fields', 'carries'],
  members: {
    name: { kinds: ['string'] },
    level: workerMessagesLogLevelShape,
    situation: { kinds: ['string'] },
    message: { kinds: ['string'] },
    fields: { kinds: ['object'], values: { kinds: ['string'] } },
    carries: { kinds: ['array'], items: { kinds: ['string'] } },
  },
  closed: ['name', 'level', 'situation', 'message', 'fields', 'carries'],
};

const workerMessagesTableShape: Shape = {
  kinds: ['object'],
  required: [
    '$comment',
    'boot',
    'job',
    'errors',
    'factory',
    'details',
    'waits',
    'said',
    'stopDetails',
    'logged',
  ],
  members: {
    $comment: { kinds: ['string'] },
    boot: { kinds: ['array'], items: workerMessagesBootItemShape },
    job: workerMessagesJobShape,
    errors: { kinds: ['array'], items: workerMessagesErrorsItemShape },
    factory: { kinds: ['array'], items: workerMessagesFactoryItemShape },
    details: { kinds: ['array'], items: workerMessagesDetailsItemShape },
    waits: { kinds: ['array'], items: workerMessagesWaitsItemShape },
    said: { kinds: ['array'], items: workerMessagesSaidItemShape },
    stopDetails: {
      kinds: ['array'],
      items: workerMessagesStopDetailsItemShape,
    },
    logged: {
      kinds: ['array'],
      items: workerMessagesSmelterMessagesLoggedItemShape,
    },
  },
  closed: [
    '$comment',
    'boot',
    'job',
    'errors',
    'factory',
    'details',
    'waits',
    'said',
    'stopDetails',
    'logged',
  ],
};

/** protocol/specs/src/worker/messages.json, read as its table's model. */
export function workerMessages(root: string): tables['WorkerMessages'] {
  return printed<tables['WorkerMessages']>(
    root,
    'specs/src/worker/messages.json',
    workerMessagesTableShape,
  );
}

export type WorkerParserCasesMotivation =
  'assessing' | 'commenting' | 'highlighting' | 'linking' | 'tagging';

export type WorkerParserCasesElements = {
  elements: Json[];
  stopReason: string;
};

export type WorkerParserCasesText = {
  text: string;
  stopReason: string;
};

export type WorkerParserCasesReply =
  WorkerParserCasesElements | WorkerParserCasesText;

export type WorkerParserCasesFails = {
  fails: true;
};

export type WorkerParserCasesCount =
  WorkerParserCasesElements | WorkerParserCasesText | WorkerParserCasesFails;

export type WorkerParserCasesPassage = {
  exact: string;
  start: number;
  end: number;
  prefix?: string;
  suffix?: string;
  comment?: string;
  assessment?: string;
  category?: string;
};

export type WorkerParserCasesMention = {
  exact: string;
  entityType: string;
  prefix?: string;
  suffix?: string;
};

export type WorkerParserCasesItemsItem =
  WorkerParserCasesPassage | WorkerParserCasesMention;

export type WorkerParserCasesWorkerFailureClassCasesVerdict = {
  found: number;
  counted: number;
  pieceChars: number;
};

export type WorkerParserCasesReadRead = {
  items: WorkerParserCasesItemsItem[];
  dropped: number;
  counted?: number[];
  unchecked?: number;
  underReported?: WorkerParserCasesWorkerFailureClassCasesVerdict[];
};

export type WorkerParserCasesRead = {
  why: string;
  motivation: WorkerParserCasesMotivation;
  text: string;
  category?: string;
  entityType?: string;
  reply: WorkerParserCasesReply;
  count?: WorkerParserCasesCount;
  countCalls?: number;
  calls: number;
  read: WorkerParserCasesReadRead;
};

export type WorkerParserCasesWorkerFailureClassCasesStatus = number | string;

export type WorkerParserCasesWorkerFailureClassCasesFailure = {
  name?: string;
  stopReason?: string;
  aborted?: true;
  status?: WorkerParserCasesWorkerFailureClassCasesStatus;
  salvage?: string[];
  verdict?: WorkerParserCasesWorkerFailureClassCasesVerdict;
};

export type WorkerParserCasesRefused = {
  why: string;
  motivation: WorkerParserCasesMotivation;
  text: string;
  category?: string;
  entityType?: string;
  reply: WorkerParserCasesReply;
  count?: WorkerParserCasesCount;
  countCalls?: number;
  calls: number;
  refused: WorkerParserCasesWorkerFailureClassCasesFailure;
};

export type WorkerParserCasesCasesItem =
  WorkerParserCasesRead | WorkerParserCasesRefused;

export type WorkerParserCasesTable = {
  $comment: string;
  cases: WorkerParserCasesCasesItem[];
};

const workerParserCasesMotivationShape: Shape = {
  kinds: ['string'],
  enum: ['assessing', 'commenting', 'highlighting', 'linking', 'tagging'],
};

const workerParserCasesElementsShape: Shape = {
  kinds: ['object'],
  required: ['elements', 'stopReason'],
  members: {
    elements: { kinds: ['array'], items: {} },
    stopReason: { kinds: ['string'] },
  },
  closed: ['elements', 'stopReason'],
};

const workerParserCasesTextShape: Shape = {
  kinds: ['object'],
  required: ['text', 'stopReason'],
  members: {
    text: { kinds: ['string'] },
    stopReason: { kinds: ['string'] },
  },
  closed: ['text', 'stopReason'],
};

const workerParserCasesReplyShape: Shape = {
  oneOf: [workerParserCasesElementsShape, workerParserCasesTextShape],
};

const workerParserCasesFailsShape: Shape = {
  kinds: ['object'],
  required: ['fails'],
  members: {
    fails: { enum: [true] },
  },
  closed: ['fails'],
};

const workerParserCasesCountShape: Shape = {
  oneOf: [
    workerParserCasesElementsShape,
    workerParserCasesTextShape,
    workerParserCasesFailsShape,
  ],
};

const workerParserCasesPassageShape: Shape = {
  kinds: ['object'],
  required: ['exact', 'start', 'end'],
  members: {
    exact: { kinds: ['string'] },
    start: { kinds: ['integer'] },
    end: { kinds: ['integer'] },
    prefix: { kinds: ['string'] },
    suffix: { kinds: ['string'] },
    comment: { kinds: ['string'] },
    assessment: { kinds: ['string'] },
    category: { kinds: ['string'] },
  },
  closed: [
    'exact',
    'start',
    'end',
    'prefix',
    'suffix',
    'comment',
    'assessment',
    'category',
  ],
};

const workerParserCasesMentionShape: Shape = {
  kinds: ['object'],
  required: ['exact', 'entityType'],
  members: {
    exact: { kinds: ['string'] },
    entityType: { kinds: ['string'] },
    prefix: { kinds: ['string'] },
    suffix: { kinds: ['string'] },
  },
  closed: ['exact', 'entityType', 'prefix', 'suffix'],
};

const workerParserCasesItemsItemShape: Shape = {
  oneOf: [workerParserCasesPassageShape, workerParserCasesMentionShape],
};

const workerParserCasesWorkerFailureClassCasesVerdictShape: Shape = {
  kinds: ['object'],
  required: ['found', 'counted', 'pieceChars'],
  members: {
    found: { kinds: ['integer'] },
    counted: { kinds: ['integer'] },
    pieceChars: { kinds: ['integer'] },
  },
  closed: ['found', 'counted', 'pieceChars'],
};

const workerParserCasesReadReadShape: Shape = {
  kinds: ['object'],
  required: ['items', 'dropped'],
  members: {
    items: { kinds: ['array'], items: workerParserCasesItemsItemShape },
    dropped: { kinds: ['integer'] },
    counted: { kinds: ['array'], items: { kinds: ['integer'] } },
    unchecked: { kinds: ['integer'] },
    underReported: {
      kinds: ['array'],
      items: workerParserCasesWorkerFailureClassCasesVerdictShape,
    },
  },
  closed: ['items', 'dropped', 'counted', 'unchecked', 'underReported'],
};

const workerParserCasesReadShape: Shape = {
  kinds: ['object'],
  required: ['why', 'motivation', 'text', 'reply', 'calls', 'read'],
  members: {
    why: { kinds: ['string'] },
    motivation: workerParserCasesMotivationShape,
    text: { kinds: ['string'] },
    category: { kinds: ['string'] },
    entityType: { kinds: ['string'] },
    reply: workerParserCasesReplyShape,
    count: workerParserCasesCountShape,
    countCalls: { kinds: ['integer'] },
    calls: { kinds: ['integer'] },
    read: workerParserCasesReadReadShape,
  },
  closed: [
    'why',
    'motivation',
    'text',
    'category',
    'entityType',
    'reply',
    'count',
    'countCalls',
    'calls',
    'read',
  ],
};

const workerParserCasesWorkerFailureClassCasesStatusShape: Shape = {
  oneOf: [{ kinds: ['integer'] }, { kinds: ['string'] }],
};

const workerParserCasesWorkerFailureClassCasesFailureShape: Shape = {
  kinds: ['object'],
  members: {
    name: { kinds: ['string'] },
    stopReason: { kinds: ['string'] },
    aborted: { enum: [true] },
    status: workerParserCasesWorkerFailureClassCasesStatusShape,
    salvage: { kinds: ['array'], items: { kinds: ['string'] } },
    verdict: workerParserCasesWorkerFailureClassCasesVerdictShape,
  },
  closed: ['name', 'stopReason', 'aborted', 'status', 'salvage', 'verdict'],
};

const workerParserCasesRefusedShape: Shape = {
  kinds: ['object'],
  required: ['why', 'motivation', 'text', 'reply', 'calls', 'refused'],
  members: {
    why: { kinds: ['string'] },
    motivation: workerParserCasesMotivationShape,
    text: { kinds: ['string'] },
    category: { kinds: ['string'] },
    entityType: { kinds: ['string'] },
    reply: workerParserCasesReplyShape,
    count: workerParserCasesCountShape,
    countCalls: { kinds: ['integer'] },
    calls: { kinds: ['integer'] },
    refused: workerParserCasesWorkerFailureClassCasesFailureShape,
  },
  closed: [
    'why',
    'motivation',
    'text',
    'category',
    'entityType',
    'reply',
    'count',
    'countCalls',
    'calls',
    'refused',
  ],
};

const workerParserCasesCasesItemShape: Shape = {
  oneOf: [workerParserCasesReadShape, workerParserCasesRefusedShape],
};

const workerParserCasesTableShape: Shape = {
  kinds: ['object'],
  required: ['$comment', 'cases'],
  members: {
    $comment: { kinds: ['string'] },
    cases: { kinds: ['array'], items: workerParserCasesCasesItemShape },
  },
  closed: ['$comment', 'cases'],
};

/** protocol/specs/src/worker/parser-cases.json, read as its table's model. */
export function workerParserCases(root: string): WorkerParserCasesTable {
  return printed<WorkerParserCasesTable>(
    root,
    'specs/src/worker/parser-cases.json',
    workerParserCasesTableShape,
  );
}

export type WorkerPromptCasesOptions = {
  num_predict: number;
  num_ctx: number;
  temperature: number;
};

export type WorkerPromptCasesOllama = {
  provider: 'ollama';
  contextLength: number;
  options: WorkerPromptCasesOptions;
};

export type WorkerPromptCasesAnthropic = {
  provider: 'anthropic';
  maxInputTokens: number;
  maxOutputTokens: number;
  maxTokens: number;
  stream: boolean;
};

export type WorkerPromptCasesRequestsItem =
  WorkerPromptCasesOllama | WorkerPromptCasesAnthropic;

export type WorkerPromptCasesMark = {
  why: string;
  name: string;
  job: 'mark';
  params: Json;
  schema?: Json;
  asks: string;
  about?: string;
  piece: string;
  prompt: string;
  requests: WorkerPromptCasesRequestsItem[];
};

export type WorkerPromptCasesRepair = {
  error: string;
  source: string;
};

export type WorkerPromptCasesYield = {
  why: string;
  name: string;
  job: 'yield';
  params: Json;
  repair?: WorkerPromptCasesRepair;
  piece: string;
  prompt: string;
  requests: WorkerPromptCasesRequestsItem[];
};

export type WorkerPromptCasesCasesItem =
  WorkerPromptCasesMark | WorkerPromptCasesYield;

export type WorkerPromptCasesTable = {
  $comment: string;
  cases: WorkerPromptCasesCasesItem[];
};

const workerPromptCasesOptionsShape: Shape = {
  kinds: ['object'],
  required: ['num_predict', 'num_ctx', 'temperature'],
  members: {
    num_predict: { kinds: ['integer'] },
    num_ctx: { kinds: ['integer'] },
    temperature: { kinds: ['number'] },
  },
  closed: ['num_predict', 'num_ctx', 'temperature'],
};

const workerPromptCasesOllamaShape: Shape = {
  kinds: ['object'],
  required: ['provider', 'contextLength', 'options'],
  members: {
    provider: { enum: ['ollama'] },
    contextLength: { kinds: ['integer'] },
    options: workerPromptCasesOptionsShape,
  },
  closed: ['provider', 'contextLength', 'options'],
};

const workerPromptCasesAnthropicShape: Shape = {
  kinds: ['object'],
  required: [
    'provider',
    'maxInputTokens',
    'maxOutputTokens',
    'maxTokens',
    'stream',
  ],
  members: {
    provider: { enum: ['anthropic'] },
    maxInputTokens: { kinds: ['integer'] },
    maxOutputTokens: { kinds: ['integer'] },
    maxTokens: { kinds: ['integer'] },
    stream: { kinds: ['boolean'] },
  },
  closed: [
    'provider',
    'maxInputTokens',
    'maxOutputTokens',
    'maxTokens',
    'stream',
  ],
};

const workerPromptCasesRequestsItemShape: Shape = {
  oneOf: [workerPromptCasesOllamaShape, workerPromptCasesAnthropicShape],
};

const workerPromptCasesMarkShape: Shape = {
  kinds: ['object'],
  required: [
    'why',
    'name',
    'job',
    'params',
    'asks',
    'piece',
    'prompt',
    'requests',
  ],
  members: {
    why: { kinds: ['string'] },
    name: { kinds: ['string'] },
    job: { enum: ['mark'] },
    params: {},
    schema: {},
    asks: { kinds: ['string'] },
    about: { kinds: ['string'] },
    piece: { kinds: ['string'] },
    prompt: { kinds: ['string'] },
    requests: { kinds: ['array'], items: workerPromptCasesRequestsItemShape },
  },
  closed: [
    'why',
    'name',
    'job',
    'params',
    'schema',
    'asks',
    'about',
    'piece',
    'prompt',
    'requests',
  ],
};

const workerPromptCasesRepairShape: Shape = {
  kinds: ['object'],
  required: ['error', 'source'],
  members: {
    error: { kinds: ['string'] },
    source: { kinds: ['string'] },
  },
  closed: ['error', 'source'],
};

const workerPromptCasesYieldShape: Shape = {
  kinds: ['object'],
  required: ['why', 'name', 'job', 'params', 'piece', 'prompt', 'requests'],
  members: {
    why: { kinds: ['string'] },
    name: { kinds: ['string'] },
    job: { enum: ['yield'] },
    params: {},
    repair: workerPromptCasesRepairShape,
    piece: { kinds: ['string'] },
    prompt: { kinds: ['string'] },
    requests: { kinds: ['array'], items: workerPromptCasesRequestsItemShape },
  },
  closed: [
    'why',
    'name',
    'job',
    'params',
    'repair',
    'piece',
    'prompt',
    'requests',
  ],
};

const workerPromptCasesCasesItemShape: Shape = {
  oneOf: [workerPromptCasesMarkShape, workerPromptCasesYieldShape],
};

const workerPromptCasesTableShape: Shape = {
  kinds: ['object'],
  required: ['$comment', 'cases'],
  members: {
    $comment: { kinds: ['string'] },
    cases: { kinds: ['array'], items: workerPromptCasesCasesItemShape },
  },
  closed: ['$comment', 'cases'],
};

/** protocol/specs/src/worker/prompt-cases.json, read as its table's model. */
export function workerPromptCases(root: string): WorkerPromptCasesTable {
  return printed<WorkerPromptCasesTable>(
    root,
    'specs/src/worker/prompt-cases.json',
    workerPromptCasesTableShape,
  );
}

/** Every table's loader, by its name. */
export const TABLES = {
  annotationsBuilderCases: annotationsBuilderCases,
  annotationsIdCases: annotationsIdCases,
  annotationsMediaFragmentCases: annotationsMediaFragmentCases,
  annotationsPdfFragmentCases: annotationsPdfFragmentCases,
  annotationsPdfLocateCases: annotationsPdfLocateCases,
  annotationsReaderCases: annotationsReaderCases,
  annotationsReconcileCases: annotationsReconcileCases,
  annotationsRegionCases: annotationsRegionCases,
  annotationsSvgSizeCases: annotationsSvgSizeCases,
  annotationsTextUnderCases: annotationsTextUnderCases,
  archivistAcceptCases: archivistAcceptCases,
  archivistAskCases: archivistAskCases,
  archivistConversationFileCases: archivistConversationFileCases,
  archivistDefaultEntityTypes: archivistDefaultEntityTypes,
  archivistDerived: archivistDerived,
  archivistEventRuleCases: archivistEventRuleCases,
  archivistExampleCases: archivistExampleCases,
  archivistLayout: archivistLayout,
  archivistLeanAskCases: archivistLeanAskCases,
  archivistLeanEventRuleCases: archivistLeanEventRuleCases,
  archivistMessages: archivistMessages,
  archivistShardCases: archivistShardCases,
  busAnswerCases: busAnswerCases,
  busEventIdCases: busEventIdCases,
  busFrameCases: busFrameCases,
  busLogCases: busLogCases,
  busRegistry: busRegistry,
  busReplyBounds: busReplyBounds,
  clientClockCases: clientClockCases,
  clientConnectionStates: clientConnectionStates,
  clientOptionDefaults: clientOptionDefaults,
  clientRefresh: clientRefresh,
  clientRegistry: clientRegistry,
  clientShapeCases: clientShapeCases,
  clientStateUnits: clientStateUnits,
  clientSurface: clientSurface,
  clientTesting: clientTesting,
  clientTiming: clientTiming,
  controlCli: controlCli,
  controlLeanSequenceCases: controlLeanSequenceCases,
  controlMethods: controlMethods,
  controlRequestCases: controlRequestCases,
  controlRpcCodes: controlRpcCodes,
  controlSequenceCases: controlSequenceCases,
  controlServiceGroups: controlServiceGroups,
  dispatcherMessages: dispatcherMessages,
  embeddingRequests: embeddingRequests,
  errorsCodes: errorsCodes,
  followerFollowCases: followerFollowCases,
  gatewayMediaToken: gatewayMediaToken,
  gatewayMessages: gatewayMessages,
  gatewayResponseHeaders: gatewayResponseHeaders,
  graphCodecCases: graphCodecCases,
  graphDatabaseCases: graphDatabaseCases,
  graphSchema: graphSchema,
  graphStoreCases: graphStoreCases,
  identifiersKinds: identifiersKinds,
  identifiersLinkCases: identifiersLinkCases,
  inferenceDriverCases: inferenceDriverCases,
  inferenceProviderKeys: inferenceProviderKeys,
  jobsBudgets: jobsBudgets,
  jobsFilterCases: jobsFilterCases,
  jobsIdCases: jobsIdCases,
  jobsRetryCases: jobsRetryCases,
  jobsStorage: jobsStorage,
  jobsTurnCases: jobsTurnCases,
  jsonBinaryCases: jsonBinaryCases,
  jsonNumberCases: jsonNumberCases,
  kbIdentityCases: kbIdentityCases,
  librarianAnswerFormats: librarianAnswerFormats,
  librarianDeriveViewsCases: librarianDeriveViewsCases,
  librarianFollowed: librarianFollowed,
  librarianKnowledgeGraphCases: librarianKnowledgeGraphCases,
  librarianMessages: librarianMessages,
  librarianPlaces: librarianPlaces,
  librarianPromptCases: librarianPromptCases,
  librarianReplyCases: librarianReplyCases,
  librarianScoreCases: librarianScoreCases,
  librarianSearchCases: librarianSearchCases,
  librarianWindowCases: librarianWindowCases,
  localesRegistry: localesRegistry,
  localesTagCases: localesTagCases,
  mcpTools: mcpTools,
  mediaTypesCases: mediaTypesCases,
  mediaTypesRegistry: mediaTypesRegistry,
  principalsCases: principalsCases,
  principalsKindCases: principalsKindCases,
  principalsNamingCases: principalsNamingCases,
  principalsRoles: principalsRoles,
  resourcesReaderCases: resourcesReaderCases,
  retryCases: retryCases,
  retryRules: retryRules,
  sdkTelemetryTelemetry: sdkTelemetryTelemetry,
  serviceEnvironmentBootRefusals: serviceEnvironmentBootRefusals,
  serviceEnvironmentVariables: serviceEnvironmentVariables,
  serviceTelemetryLogLines: serviceTelemetryLogLines,
  serviceTelemetryMessages: serviceTelemetryMessages,
  serviceTelemetryTelemetry: serviceTelemetryTelemetry,
  sessionCacheCases: sessionCacheCases,
  sessionCases: sessionCases,
  sessionClientAssertionCases: sessionClientAssertionCases,
  sessionGatewayUrlCases: sessionGatewayUrlCases,
  sessionOauth: sessionOauth,
  sessionOpenResourceCases: sessionOpenResourceCases,
  sessionPersistedCases: sessionPersistedCases,
  sessionRegistryCases: sessionRegistryCases,
  sessionRegistryErrorsCases: sessionRegistryErrorsCases,
  sessionStored: sessionStored,
  signInStoreCases: signInStoreCases,
  signInStoreNames: signInStoreNames,
  signInStoreOwnerOnly: signInStoreOwnerOnly,
  smelterApplied: smelterApplied,
  smelterMessages: smelterMessages,
  smelterReconcileCases: smelterReconcileCases,
  stackCases: stackCases,
  stewardFollowed: stewardFollowed,
  stewardIdCases: stewardIdCases,
  stewardLookCases: stewardLookCases,
  stewardPauseCases: stewardPauseCases,
  stewardRuleCases: stewardRuleCases,
  stewardRules: stewardRules,
  stewardWords: stewardWords,
  textAnchoredTextCases: textAnchoredTextCases,
  textChunkCases: textChunkCases,
  textDecodeCases: textDecodeCases,
  textEncodingCases: textEncodingCases,
  textOffsetCases: textOffsetCases,
  textUnpackCases: textUnpackCases,
  vectorsPayloadCases: vectorsPayloadCases,
  vectorsStoreCases: vectorsStoreCases,
  vectorsTokenCases: vectorsTokenCases,
  weaverFoldCases: weaverFoldCases,
  weaverFolded: weaverFolded,
  weaverMessages: weaverMessages,
  workerAnswerFormats: workerAnswerFormats,
  workerChunkPlanCases: workerChunkPlanCases,
  workerCitationCases: workerCitationCases,
  workerExtractionCases: workerExtractionCases,
  workerFailureClassCases: workerFailureClassCases,
  workerGenerationChoices: workerGenerationChoices,
  workerMessages: workerMessages,
  workerParserCases: workerParserCases,
  workerPromptCases: workerPromptCases,
};

/** Every schema of the printed tree, by its $id. */
export const SCHEMAS = [
  'https://xynolog.org/protocol/CaseTable.json',
  'https://xynolog.org/protocol/HttpStatus.json',
  'https://xynolog.org/protocol/JsonSchema.json',
  'https://xynolog.org/protocol/LeanAxioms.json',
  'https://xynolog.org/protocol/AnnotationsBuilderCases.json',
  'https://xynolog.org/protocol/AnnotationsIdCases.json',
  'https://xynolog.org/protocol/AnnotationsMediaFragmentCases.json',
  'https://xynolog.org/protocol/AnnotationsPdfFragmentCases.json',
  'https://xynolog.org/protocol/AnnotationsPdfLocateCases.json',
  'https://xynolog.org/protocol/AnnotationsReaderCases.json',
  'https://xynolog.org/protocol/AnnotationsReconcileCases.json',
  'https://xynolog.org/protocol/AnnotationsRegionCases.json',
  'https://xynolog.org/protocol/AnnotationsSvgSizeCases.json',
  'https://xynolog.org/protocol/AnnotationsTextUnderCases.json',
  'https://xynolog.org/protocol/ArchivistAcceptCases.json',
  'https://xynolog.org/protocol/ArchivistAskCases.json',
  'https://xynolog.org/protocol/ArchivistConfig.json',
  'https://xynolog.org/protocol/ArchivistConversationFileCases.json',
  'https://xynolog.org/protocol/ArchivistDefaultEntityTypes.json',
  'https://xynolog.org/protocol/ArchivistDerived.json',
  'https://xynolog.org/protocol/ArchivistEventRuleCases.json',
  'https://xynolog.org/protocol/ArchivistEventsResponse.json',
  'https://xynolog.org/protocol/ArchivistExampleCases.json',
  'https://xynolog.org/protocol/ArchivistHealth.json',
  'https://xynolog.org/protocol/ArchivistLayout.json',
  'https://xynolog.org/protocol/ArchivistLeanAskCases.json',
  'https://xynolog.org/protocol/ArchivistLeanEventRuleCases.json',
  'https://xynolog.org/protocol/ArchivistMessages.json',
  'https://xynolog.org/protocol/ArchivistShardCases.json',
  'https://xynolog.org/protocol/ArchivistStream.json',
  'https://xynolog.org/protocol/ArchivistStreamName.json',
  'https://xynolog.org/protocol/ArchivistStreamsResponse.json',
  'https://xynolog.org/protocol/DerivedFile.json',
  'https://xynolog.org/protocol/KnowledgeBaseFile.json',
  'https://xynolog.org/protocol/PathHole.json',
  'https://xynolog.org/protocol/BusAnswerCases.json',
  'https://xynolog.org/protocol/BusEventIdCases.json',
  'https://xynolog.org/protocol/BusFrameCases.json',
  'https://xynolog.org/protocol/BusLogCases.json',
  'https://xynolog.org/protocol/BusRegistry.json',
  'https://xynolog.org/protocol/BusReplyBounds.json',
  'https://xynolog.org/protocol/ClientClockCases.json',
  'https://xynolog.org/protocol/ClientConnectionStates.json',
  'https://xynolog.org/protocol/ClientFaultWords.json',
  'https://xynolog.org/protocol/ClientOptionDefaults.json',
  'https://xynolog.org/protocol/ClientRefresh.json',
  'https://xynolog.org/protocol/ClientRegistry.json',
  'https://xynolog.org/protocol/ClientShapeCases.json',
  'https://xynolog.org/protocol/ClientStateUnits.json',
  'https://xynolog.org/protocol/ClientSurface.json',
  'https://xynolog.org/protocol/ClientTesting.json',
  'https://xynolog.org/protocol/ClientTiming.json',
  'https://xynolog.org/protocol/Expected.json',
  'https://xynolog.org/protocol/KbReadKind.json',
  'https://xynolog.org/protocol/RetryBudget.json',
  'https://xynolog.org/protocol/TabVerdict.json',
  'https://xynolog.org/protocol/AccessToken.json',
  'https://xynolog.org/protocol/AnchorMethod.json',
  'https://xynolog.org/protocol/BeginAuthorizationOptions.json',
  'https://xynolog.org/protocol/ByteSource.json',
  'https://xynolog.org/protocol/ByteStream.json',
  'https://xynolog.org/protocol/CacheState.json',
  'https://xynolog.org/protocol/CacheStatus.json',
  'https://xynolog.org/protocol/ChannelName.json',
  'https://xynolog.org/protocol/ClaimOptions.json',
  'https://xynolog.org/protocol/ClaimRefusal.json',
  'https://xynolog.org/protocol/ConnectionState.json',
  'https://xynolog.org/protocol/CreateFromTokenOptions.json',
  'https://xynolog.org/protocol/DelegationFailureCode.json',
  'https://xynolog.org/protocol/Delivered.json',
  'https://xynolog.org/protocol/DeviceCode.json',
  'https://xynolog.org/protocol/EngineWithLimits.json',
  'https://xynolog.org/protocol/EnginesWithLimits.json',
  'https://xynolog.org/protocol/Envelope.json',
  'https://xynolog.org/protocol/Fault.json',
  'https://xynolog.org/protocol/FrameRefusal.json',
  'https://xynolog.org/protocol/FrameRefusalReason.json',
  'https://xynolog.org/protocol/GatherResourceOptions.json',
  'https://xynolog.org/protocol/HeldJobRecord.json',
  'https://xynolog.org/protocol/HeldJobStall.json',
  'https://xynolog.org/protocol/IssuedTokens.json',
  'https://xynolog.org/protocol/JobCheckpoint.json',
  'https://xynolog.org/protocol/JobFailure.json',
  'https://xynolog.org/protocol/JobReached.json',
  'https://xynolog.org/protocol/JobsState.json',
  'https://xynolog.org/protocol/KbIdentityConflict.json',
  'https://xynolog.org/protocol/MarkAnnotationRequest.json',
  'https://xynolog.org/protocol/MatchQuality.json',
  'https://xynolog.org/protocol/MatchSearchOptions.json',
  'https://xynolog.org/protocol/MediaUrl.json',
  'https://xynolog.org/protocol/OperationName.json',
  'https://xynolog.org/protocol/PdfCoordinate.json',
  'https://xynolog.org/protocol/PendingAnnotation.json',
  'https://xynolog.org/protocol/PermissionDenied.json',
  'https://xynolog.org/protocol/PutAnchoredTextRequest.json',
  'https://xynolog.org/protocol/PutBinaryRequest.json',
  'https://xynolog.org/protocol/PutGivenTextRequest.json',
  'https://xynolog.org/protocol/PutMessageRequest.json',
  'https://xynolog.org/protocol/PutRepresentationRequest.json',
  'https://xynolog.org/protocol/QuotedText.json',
  'https://xynolog.org/protocol/ReconciledSpan.json',
  'https://xynolog.org/protocol/ReferencedByFilters.json',
  'https://xynolog.org/protocol/RequestFailureCode.json',
  'https://xynolog.org/protocol/ResourceRepresentation.json',
  'https://xynolog.org/protocol/ResourceRepresentationStream.json',
  'https://xynolog.org/protocol/ResourceSearchFilters.json',
  'https://xynolog.org/protocol/ScopedChannelName.json',
  'https://xynolog.org/protocol/SearchState.json',
  'https://xynolog.org/protocol/SessionEnded.json',
  'https://xynolog.org/protocol/TextSpan.json',
  'https://xynolog.org/protocol/TraceCarrier.json',
  'https://xynolog.org/protocol/UnscopedChannelName.json',
  'https://xynolog.org/protocol/UploadProgress.json',
  'https://xynolog.org/protocol/WorkerVitals.json',
  'https://xynolog.org/protocol/AddRepresentationResponse.json',
  'https://xynolog.org/protocol/AddedRepresentationRole.json',
  'https://xynolog.org/protocol/Agent.json',
  'https://xynolog.org/protocol/AgentPerson.json',
  'https://xynolog.org/protocol/AgentSoftware.json',
  'https://xynolog.org/protocol/AnchorRect.json',
  'https://xynolog.org/protocol/AnchoredText.json',
  'https://xynolog.org/protocol/AnchoredTextAbsent.json',
  'https://xynolog.org/protocol/AnchoredTextAnswer.json',
  'https://xynolog.org/protocol/AnchoredTextFields.json',
  'https://xynolog.org/protocol/AnchoredTextJobDone.json',
  'https://xynolog.org/protocol/AnchoredTextJobParams.json',
  'https://xynolog.org/protocol/AnchoredTextMade.json',
  'https://xynolog.org/protocol/AnchoredTextUpload.json',
  'https://xynolog.org/protocol/Annotation.json',
  'https://xynolog.org/protocol/AnnotationAddedPayload.json',
  'https://xynolog.org/protocol/AnnotationBodies.json',
  'https://xynolog.org/protocol/AnnotationBody.json',
  'https://xynolog.org/protocol/AnnotationBodyUpdatedPayload.json',
  'https://xynolog.org/protocol/AnnotationId.json',
  'https://xynolog.org/protocol/AnnotationReference.json',
  'https://xynolog.org/protocol/AnnotationRemovedPayload.json',
  'https://xynolog.org/protocol/AnnotationSelector.json',
  'https://xynolog.org/protocol/AnnotationTarget.json',
  'https://xynolog.org/protocol/AnnotationsMade.json',
  'https://xynolog.org/protocol/ArchivistEngines.json',
  'https://xynolog.org/protocol/AssessingJobParams.json',
  'https://xynolog.org/protocol/AssignedJobAppend.json',
  'https://xynolog.org/protocol/AttributedEvent.json',
  'https://xynolog.org/protocol/BeckonFocusEvent.json',
  'https://xynolog.org/protocol/BeckonHoverEvent.json',
  'https://xynolog.org/protocol/BeckonSparkleEvent.json',
  'https://xynolog.org/protocol/Binary.json',
  'https://xynolog.org/protocol/BindBodyOperation.json',
  'https://xynolog.org/protocol/BindBodyUpdated.json',
  'https://xynolog.org/protocol/BindInitiateCommand.json',
  'https://xynolog.org/protocol/BindUpdateBodyCommand.json',
  'https://xynolog.org/protocol/BodyOperation.json',
  'https://xynolog.org/protocol/BodyOperationAdd.json',
  'https://xynolog.org/protocol/BodyOperationRemove.json',
  'https://xynolog.org/protocol/BodyOperationReplace.json',
  'https://xynolog.org/protocol/BodyPurpose.json',
  'https://xynolog.org/protocol/BrowseAnnotationHistoryRequest.json',
  'https://xynolog.org/protocol/BrowseAnnotationHistoryResult.json',
  'https://xynolog.org/protocol/BrowseAnnotationRequest.json',
  'https://xynolog.org/protocol/BrowseAnnotationResult.json',
  'https://xynolog.org/protocol/BrowseClickEvent.json',
  'https://xynolog.org/protocol/BrowseConversationsRequest.json',
  'https://xynolog.org/protocol/BrowseConversationsResult.json',
  'https://xynolog.org/protocol/BrowseDirectoryFailed.json',
  'https://xynolog.org/protocol/BrowseDirectoryRequest.json',
  'https://xynolog.org/protocol/BrowseDirectoryResult.json',
  'https://xynolog.org/protocol/BrowseDirectoryResultResponse.json',
  'https://xynolog.org/protocol/BrowseEnginesRequest.json',
  'https://xynolog.org/protocol/BrowseEnginesResult.json',
  'https://xynolog.org/protocol/BrowseEntityTypeClickedEvent.json',
  'https://xynolog.org/protocol/BrowseEntityTypesRequest.json',
  'https://xynolog.org/protocol/BrowseEntityTypesResult.json',
  'https://xynolog.org/protocol/BrowseEventsRequest.json',
  'https://xynolog.org/protocol/BrowseEventsResult.json',
  'https://xynolog.org/protocol/BrowseExternalNavigateEvent.json',
  'https://xynolog.org/protocol/BrowseKbRequest.json',
  'https://xynolog.org/protocol/BrowseKbResult.json',
  'https://xynolog.org/protocol/BrowseLinkClickedEvent.json',
  'https://xynolog.org/protocol/BrowsePanelOpenEvent.json',
  'https://xynolog.org/protocol/BrowsePanelToggleEvent.json',
  'https://xynolog.org/protocol/BrowseProfilesRequest.json',
  'https://xynolog.org/protocol/BrowseProfilesResult.json',
  'https://xynolog.org/protocol/BrowseResourceCloseEvent.json',
  'https://xynolog.org/protocol/BrowseResourceOpenEvent.json',
  'https://xynolog.org/protocol/BrowseResourceReorderEvent.json',
  'https://xynolog.org/protocol/BrowseResourceRequest.json',
  'https://xynolog.org/protocol/BrowseResourceResult.json',
  'https://xynolog.org/protocol/BrowseResourceViewedEvent.json',
  'https://xynolog.org/protocol/BrowseResourcesRequest.json',
  'https://xynolog.org/protocol/BrowseResourcesResult.json',
  'https://xynolog.org/protocol/BrowseRouterPushEvent.json',
  'https://xynolog.org/protocol/BrowseTagSchemasRequest.json',
  'https://xynolog.org/protocol/BrowseTagSchemasResult.json',
  'https://xynolog.org/protocol/BusEmitAccepted.json',
  'https://xynolog.org/protocol/BusEmitRequest.json',
  'https://xynolog.org/protocol/BusEventMessage.json',
  'https://xynolog.org/protocol/BusFrame.json',
  'https://xynolog.org/protocol/BusPingMessage.json',
  'https://xynolog.org/protocol/BusResumeGap.json',
  'https://xynolog.org/protocol/BusStreamMessage.json',
  'https://xynolog.org/protocol/BusSubscribeRequest.json',
  'https://xynolog.org/protocol/CallId.json',
  'https://xynolog.org/protocol/CancelAcceptedJobAppend.json',
  'https://xynolog.org/protocol/CancelledJobAppend.json',
  'https://xynolog.org/protocol/CloneResourceWithTokenResponse.json',
  'https://xynolog.org/protocol/CommandError.json',
  'https://xynolog.org/protocol/CommentingJobParams.json',
  'https://xynolog.org/protocol/CompletedJobAppend.json',
  'https://xynolog.org/protocol/CompletedJobSettleCommand.json',
  'https://xynolog.org/protocol/ContentFormat.json',
  'https://xynolog.org/protocol/ContextualSummaryResponse.json',
  'https://xynolog.org/protocol/Conversation.json',
  'https://xynolog.org/protocol/ConversationCallToolsCommand.json',
  'https://xynolog.org/protocol/ConversationEndRunCommand.json',
  'https://xynolog.org/protocol/ConversationId.json',
  'https://xynolog.org/protocol/ConversationNamedPayload.json',
  'https://xynolog.org/protocol/ConversationReference.json',
  'https://xynolog.org/protocol/ConversationReturnToolCommand.json',
  'https://xynolog.org/protocol/ConversationRun.json',
  'https://xynolog.org/protocol/ConversationRunDetail.json',
  'https://xynolog.org/protocol/ConversationRunState.json',
  'https://xynolog.org/protocol/ConversationStartRunCommand.json',
  'https://xynolog.org/protocol/ConversationSummary.json',
  'https://xynolog.org/protocol/ConversationTurn.json',
  'https://xynolog.org/protocol/CreateAnnotationRequest.json',
  'https://xynolog.org/protocol/CreateResourceResponse.json',
  'https://xynolog.org/protocol/CursorsPath.json',
  'https://xynolog.org/protocol/DerivedTextMediaType.json',
  'https://xynolog.org/protocol/DirEntry.json',
  'https://xynolog.org/protocol/DirectoryEntry.json',
  'https://xynolog.org/protocol/Engine.json',
  'https://xynolog.org/protocol/EngineEntry.json',
  'https://xynolog.org/protocol/EngineLimits.json',
  'https://xynolog.org/protocol/EnrichedResourceEvent.json',
  'https://xynolog.org/protocol/EntityTagChangedPayload.json',
  'https://xynolog.org/protocol/EntityTypeAddedPayload.json',
  'https://xynolog.org/protocol/EntityTypesProjection.json',
  'https://xynolog.org/protocol/EphemeralEventId.json',
  'https://xynolog.org/protocol/ErrorResponse.json',
  'https://xynolog.org/protocol/EventMetadata.json',
  'https://xynolog.org/protocol/ExtractedText.json',
  'https://xynolog.org/protocol/ExtractionDeclined.json',
  'https://xynolog.org/protocol/ExtractionDeclinedReason.json',
  'https://xynolog.org/protocol/ExtractionMethod.json',
  'https://xynolog.org/protocol/ExtractionOutcome.json',
  'https://xynolog.org/protocol/FailedJobAppend.json',
  'https://xynolog.org/protocol/FailedJobSettleCommand.json',
  'https://xynolog.org/protocol/FailureClass.json',
  'https://xynolog.org/protocol/FileEntry.json',
  'https://xynolog.org/protocol/FragmentSelector.json',
  'https://xynolog.org/protocol/FrameAddEntityTypeCommand.json',
  'https://xynolog.org/protocol/FrameAddOk.json',
  'https://xynolog.org/protocol/FrameAddOkResponse.json',
  'https://xynolog.org/protocol/FrameAddTagSchemaCommand.json',
  'https://xynolog.org/protocol/GatherAnnotationComplete.json',
  'https://xynolog.org/protocol/GatherAnnotationOptions.json',
  'https://xynolog.org/protocol/GatherAnnotationRequest.json',
  'https://xynolog.org/protocol/GatherFailed.json',
  'https://xynolog.org/protocol/GatherReferencedByRequest.json',
  'https://xynolog.org/protocol/GatherReferencedByResult.json',
  'https://xynolog.org/protocol/GatherResourceComplete.json',
  'https://xynolog.org/protocol/GatherResourceFailed.json',
  'https://xynolog.org/protocol/GatherResourceRequest.json',
  'https://xynolog.org/protocol/GatherResourceRequestOptions.json',
  'https://xynolog.org/protocol/GatherSummaryRequest.json',
  'https://xynolog.org/protocol/GatheredContext.json',
  'https://xynolog.org/protocol/GenerationJobParams.json',
  'https://xynolog.org/protocol/GenerationJobRequest.json',
  'https://xynolog.org/protocol/GetAnnotationHistoryResponse.json',
  'https://xynolog.org/protocol/GetAnnotationResponse.json',
  'https://xynolog.org/protocol/GetAnnotationsResponse.json',
  'https://xynolog.org/protocol/GetEntityTypesResponse.json',
  'https://xynolog.org/protocol/GetEventsResponse.json',
  'https://xynolog.org/protocol/GetReferencedByResponse.json',
  'https://xynolog.org/protocol/GetResourceByTokenResponse.json',
  'https://xynolog.org/protocol/GetResourceResponse.json',
  'https://xynolog.org/protocol/GetTagSchemasResponse.json',
  'https://xynolog.org/protocol/GivenTextKind.json',
  'https://xynolog.org/protocol/GivenTextUpload.json',
  'https://xynolog.org/protocol/GraphAnnotationNode.json',
  'https://xynolog.org/protocol/GraphCiter.json',
  'https://xynolog.org/protocol/GraphConnection.json',
  'https://xynolog.org/protocol/GraphResourceNode.json',
  'https://xynolog.org/protocol/HealthResponse.json',
  'https://xynolog.org/protocol/HighlightingJobParams.json',
  'https://xynolog.org/protocol/HttpEndpoint.json',
  'https://xynolog.org/protocol/IncomingReference.json',
  'https://xynolog.org/protocol/InferenceLimits.json',
  'https://xynolog.org/protocol/InferenceLimitsRequest.json',
  'https://xynolog.org/protocol/InferenceLimitsResult.json',
  'https://xynolog.org/protocol/InferenceProvider.json',
  'https://xynolog.org/protocol/Instrument.json',
  'https://xynolog.org/protocol/Job.json',
  'https://xynolog.org/protocol/JobAnnouncement.json',
  'https://xynolog.org/protocol/JobAppendCommand.json',
  'https://xynolog.org/protocol/JobAppendEvent.json',
  'https://xynolog.org/protocol/JobAppendOk.json',
  'https://xynolog.org/protocol/JobAppendOkResponse.json',
  'https://xynolog.org/protocol/JobAskCommand.json',
  'https://xynolog.org/protocol/JobAssignedPayload.json',
  'https://xynolog.org/protocol/JobAttempt.json',
  'https://xynolog.org/protocol/JobCancelAcceptedPayload.json',
  'https://xynolog.org/protocol/JobCancelRequest.json',
  'https://xynolog.org/protocol/JobCancelResult.json',
  'https://xynolog.org/protocol/JobCancelled.json',
  'https://xynolog.org/protocol/JobCancelledPayload.json',
  'https://xynolog.org/protocol/JobCheckpointCommand.json',
  'https://xynolog.org/protocol/JobClaimCommand.json',
  'https://xynolog.org/protocol/JobClaimReply.json',
  'https://xynolog.org/protocol/JobClaimedResult.json',
  'https://xynolog.org/protocol/JobComplete.json',
  'https://xynolog.org/protocol/JobCompletedPayload.json',
  'https://xynolog.org/protocol/JobCreateCommand.json',
  'https://xynolog.org/protocol/JobCreatedResult.json',
  'https://xynolog.org/protocol/JobDeclined.json',
  'https://xynolog.org/protocol/JobDescription.json',
  'https://xynolog.org/protocol/JobError.json',
  'https://xynolog.org/protocol/JobFailed.json',
  'https://xynolog.org/protocol/JobFailedPayload.json',
  'https://xynolog.org/protocol/JobFilter.json',
  'https://xynolog.org/protocol/JobHeld.json',
  'https://xynolog.org/protocol/JobId.json',
  'https://xynolog.org/protocol/JobLastAttempt.json',
  'https://xynolog.org/protocol/JobListRequest.json',
  'https://xynolog.org/protocol/JobListResponse.json',
  'https://xynolog.org/protocol/JobListResult.json',
  'https://xynolog.org/protocol/JobMade.json',
  'https://xynolog.org/protocol/JobMetadata.json',
  'https://xynolog.org/protocol/JobParams.json',
  'https://xynolog.org/protocol/JobPending.json',
  'https://xynolog.org/protocol/JobPosition.json',
  'https://xynolog.org/protocol/JobProgress.json',
  'https://xynolog.org/protocol/JobProgressAnalyzing.json',
  'https://xynolog.org/protocol/JobProgressAnalyzingTags.json',
  'https://xynolog.org/protocol/JobProgressCompleteCreated.json',
  'https://xynolog.org/protocol/JobProgressCompleteGenerated.json',
  'https://xynolog.org/protocol/JobProgressCreatingAnnotations.json',
  'https://xynolog.org/protocol/JobProgressCreatingResource.json',
  'https://xynolog.org/protocol/JobProgressCreatingTagAnnotations.json',
  'https://xynolog.org/protocol/JobProgressDetectingEntities.json',
  'https://xynolog.org/protocol/JobProgressGeneratingResource.json',
  'https://xynolog.org/protocol/JobProgressLoading.json',
  'https://xynolog.org/protocol/JobProgressMessage.json',
  'https://xynolog.org/protocol/JobRecord.json',
  'https://xynolog.org/protocol/JobRegisterWorkersCommand.json',
  'https://xynolog.org/protocol/JobRegisterWorkersResult.json',
  'https://xynolog.org/protocol/JobReleasedPayload.json',
  'https://xynolog.org/protocol/JobReply.json',
  'https://xynolog.org/protocol/JobReportProgressCommand.json',
  'https://xynolog.org/protocol/JobResult.json',
  'https://xynolog.org/protocol/JobRule.json',
  'https://xynolog.org/protocol/JobRunning.json',
  'https://xynolog.org/protocol/JobSettleCommand.json',
  'https://xynolog.org/protocol/JobSettleResult.json',
  'https://xynolog.org/protocol/JobStatusRequest.json',
  'https://xynolog.org/protocol/JobStatusResult.json',
  'https://xynolog.org/protocol/JobStopRequested.json',
  'https://xynolog.org/protocol/JobStoredProgress.json',
  'https://xynolog.org/protocol/JobTakeCommand.json',
  'https://xynolog.org/protocol/JobTakeReply.json',
  'https://xynolog.org/protocol/JobTakeResult.json',
  'https://xynolog.org/protocol/JobType.json',
  'https://xynolog.org/protocol/JobWorker.json',
  'https://xynolog.org/protocol/JobWorkerId.json',
  'https://xynolog.org/protocol/JobWorkersOfAccount.json',
  'https://xynolog.org/protocol/JobWorkersRecord.json',
  'https://xynolog.org/protocol/JobWorkersRequest.json',
  'https://xynolog.org/protocol/JobWorkersResult.json',
  'https://xynolog.org/protocol/JobYield.json',
  'https://xynolog.org/protocol/KbDescription.json',
  'https://xynolog.org/protocol/KbDid.json',
  'https://xynolog.org/protocol/KbEndpoint.json',
  'https://xynolog.org/protocol/KbIdentity.json',
  'https://xynolog.org/protocol/KbRead.json',
  'https://xynolog.org/protocol/KbTarget.json',
  'https://xynolog.org/protocol/KnowledgeBase.json',
  'https://xynolog.org/protocol/KnowledgeGraph.json',
  'https://xynolog.org/protocol/KnowledgeGraphViews.json',
  'https://xynolog.org/protocol/LimitRefusal.json',
  'https://xynolog.org/protocol/LinkingJobParams.json',
  'https://xynolog.org/protocol/ListConversationsResponse.json',
  'https://xynolog.org/protocol/ListResourcesResponse.json',
  'https://xynolog.org/protocol/LocalEndpoint.json',
  'https://xynolog.org/protocol/LogFormat.json',
  'https://xynolog.org/protocol/LogLevel.json',
  'https://xynolog.org/protocol/MadeAs.json',
  'https://xynolog.org/protocol/MarkArchiveCommand.json',
  'https://xynolog.org/protocol/MarkCommitCommand.json',
  'https://xynolog.org/protocol/MarkCommitOk.json',
  'https://xynolog.org/protocol/MarkCreateOk.json',
  'https://xynolog.org/protocol/MarkCreateOkResponse.json',
  'https://xynolog.org/protocol/MarkCreateRequest.json',
  'https://xynolog.org/protocol/MarkDeleteCommand.json',
  'https://xynolog.org/protocol/MarkDeleteOk.json',
  'https://xynolog.org/protocol/MarkJobDescription.json',
  'https://xynolog.org/protocol/MarkJobDone.json',
  'https://xynolog.org/protocol/MarkJobFilter.json',
  'https://xynolog.org/protocol/MarkJobParams.json',
  'https://xynolog.org/protocol/MarkJobResult.json',
  'https://xynolog.org/protocol/MarkNameConversationCommand.json',
  'https://xynolog.org/protocol/MarkRequestedEvent.json',
  'https://xynolog.org/protocol/MarkSubmitEvent.json',
  'https://xynolog.org/protocol/MarkUnarchiveCommand.json',
  'https://xynolog.org/protocol/MarkUpdateBodyCommand.json',
  'https://xynolog.org/protocol/MarkUpdateEntityTypesCommand.json',
  'https://xynolog.org/protocol/MatchResourcesRequest.json',
  'https://xynolog.org/protocol/MatchResourcesResponse.json',
  'https://xynolog.org/protocol/MatchResourcesResult.json',
  'https://xynolog.org/protocol/MatchSearchFailed.json',
  'https://xynolog.org/protocol/MatchSearchRequest.json',
  'https://xynolog.org/protocol/MatchSearchResult.json',
  'https://xynolog.org/protocol/MediaTokenRequest.json',
  'https://xynolog.org/protocol/MediaTokenResponse.json',
  'https://xynolog.org/protocol/MessageUpload.json',
  'https://xynolog.org/protocol/Motivation.json',
  'https://xynolog.org/protocol/NewKnowledgeBase.json',
  'https://xynolog.org/protocol/OcrConfidence.json',
  'https://xynolog.org/protocol/OneOrMoreAgents.json',
  'https://xynolog.org/protocol/OneOrMoreStrings.json',
  'https://xynolog.org/protocol/OneOrMoreUris.json',
  'https://xynolog.org/protocol/OriginLearned.json',
  'https://xynolog.org/protocol/PageAnchoredText.json',
  'https://xynolog.org/protocol/PageAnchoredTextDeclined.json',
  'https://xynolog.org/protocol/PageAnchoredTextExtracted.json',
  'https://xynolog.org/protocol/PdfClass.json',
  'https://xynolog.org/protocol/PdfTextItem.json',
  'https://xynolog.org/protocol/PersistedEventId.json',
  'https://xynolog.org/protocol/PrincipalDid.json',
  'https://xynolog.org/protocol/PrincipalProfileCommand.json',
  'https://xynolog.org/protocol/PrincipalProfiledPayload.json',
  'https://xynolog.org/protocol/Profile.json',
  'https://xynolog.org/protocol/ProfilesProjection.json',
  'https://xynolog.org/protocol/ProtectedResourceMetadata.json',
  'https://xynolog.org/protocol/ReleasedJobAppend.json',
  'https://xynolog.org/protocol/ReleasedJobSettleCommand.json',
  'https://xynolog.org/protocol/ReplyEventId.json',
  'https://xynolog.org/protocol/Representation.json',
  'https://xynolog.org/protocol/RepresentationAddedPayload.json',
  'https://xynolog.org/protocol/RepresentationFields.json',
  'https://xynolog.org/protocol/RepresentationNotAcceptable.json',
  'https://xynolog.org/protocol/RepresentationNotFound.json',
  'https://xynolog.org/protocol/RepresentationRemovedPayload.json',
  'https://xynolog.org/protocol/RepresentationUpload.json',
  'https://xynolog.org/protocol/ResourceAnnotations.json',
  'https://xynolog.org/protocol/ResourceArchivedPayload.json',
  'https://xynolog.org/protocol/ResourceAtChecksum.json',
  'https://xynolog.org/protocol/ResourceClonedPayload.json',
  'https://xynolog.org/protocol/ResourceCreatedPayload.json',
  'https://xynolog.org/protocol/ResourceDescriptor.json',
  'https://xynolog.org/protocol/ResourceErrorEvent.json',
  'https://xynolog.org/protocol/ResourceId.json',
  'https://xynolog.org/protocol/ResourceMade.json',
  'https://xynolog.org/protocol/ResourceMovedPayload.json',
  'https://xynolog.org/protocol/ResourceOrigin.json',
  'https://xynolog.org/protocol/ResourceUnarchivedPayload.json',
  'https://xynolog.org/protocol/ResourceUpdatedPayload.json',
  'https://xynolog.org/protocol/ResourceUpload.json',
  'https://xynolog.org/protocol/ResourceView.json',
  'https://xynolog.org/protocol/RunEnd.json',
  'https://xynolog.org/protocol/RunEndedPayload.json',
  'https://xynolog.org/protocol/RunId.json',
  'https://xynolog.org/protocol/RunStartedPayload.json',
  'https://xynolog.org/protocol/ScoredResource.json',
  'https://xynolog.org/protocol/Selector.json',
  'https://xynolog.org/protocol/SemanticMatch.json',
  'https://xynolog.org/protocol/ServiceAddress.json',
  'https://xynolog.org/protocol/ServiceIdentity.json',
  'https://xynolog.org/protocol/SessionJoinedEvent.json',
  'https://xynolog.org/protocol/SessionLeftEvent.json',
  'https://xynolog.org/protocol/SettingsHoverDelayChangedEvent.json',
  'https://xynolog.org/protocol/SettingsLocaleChangedEvent.json',
  'https://xynolog.org/protocol/SettingsThemeChangedEvent.json',
  'https://xynolog.org/protocol/SmeltSettled.json',
  'https://xynolog.org/protocol/SpecificResource.json',
  'https://xynolog.org/protocol/StatusResponse.json',
  'https://xynolog.org/protocol/StorageUriEntry.json',
  'https://xynolog.org/protocol/StoredEventResponse.json',
  'https://xynolog.org/protocol/SupportedMediaType.json',
  'https://xynolog.org/protocol/SvgSelector.json',
  'https://xynolog.org/protocol/TagCategory.json',
  'https://xynolog.org/protocol/TagSchema.json',
  'https://xynolog.org/protocol/TagSchemaAddedPayload.json',
  'https://xynolog.org/protocol/TagSchemasProjection.json',
  'https://xynolog.org/protocol/TaggingJobParams.json',
  'https://xynolog.org/protocol/TextPositionSelector.json',
  'https://xynolog.org/protocol/TextQuoteSelector.json',
  'https://xynolog.org/protocol/TextualBody.json',
  'https://xynolog.org/protocol/ToolArgument.json',
  'https://xynolog.org/protocol/ToolArguments.json',
  'https://xynolog.org/protocol/ToolCall.json',
  'https://xynolog.org/protocol/ToolCallMade.json',
  'https://xynolog.org/protocol/ToolCallOutcome.json',
  'https://xynolog.org/protocol/ToolCallResult.json',
  'https://xynolog.org/protocol/ToolCallsMade.json',
  'https://xynolog.org/protocol/ToolReturnedPayload.json',
  'https://xynolog.org/protocol/ToolsCalledPayload.json',
  'https://xynolog.org/protocol/TurnAddedPayload.json',
  'https://xynolog.org/protocol/TurnId.json',
  'https://xynolog.org/protocol/UnitCursor.json',
  'https://xynolog.org/protocol/UpdateAnnotationBodyRequest.json',
  'https://xynolog.org/protocol/UserId.json',
  'https://xynolog.org/protocol/UserResponse.json',
  'https://xynolog.org/protocol/WeaveApplied.json',
  'https://xynolog.org/protocol/WeaveRebuildCommand.json',
  'https://xynolog.org/protocol/YieldAddTurnCommand.json',
  'https://xynolog.org/protocol/YieldCloneCreateCommand.json',
  'https://xynolog.org/protocol/YieldCloneCreated.json',
  'https://xynolog.org/protocol/YieldClonePersistCommand.json',
  'https://xynolog.org/protocol/YieldClonePersistOk.json',
  'https://xynolog.org/protocol/YieldCloneResourceRequest.json',
  'https://xynolog.org/protocol/YieldCloneTokenRequest.json',
  'https://xynolog.org/protocol/YieldCreateCommand.json',
  'https://xynolog.org/protocol/YieldCreateOk.json',
  'https://xynolog.org/protocol/YieldJobDescription.json',
  'https://xynolog.org/protocol/YieldJobDone.json',
  'https://xynolog.org/protocol/YieldJobFilter.json',
  'https://xynolog.org/protocol/YieldJobParams.json',
  'https://xynolog.org/protocol/YieldJobRequest.json',
  'https://xynolog.org/protocol/YieldJobResult.json',
  'https://xynolog.org/protocol/YieldUpdateCommand.json',
  'https://xynolog.org/protocol/YieldUpdateOk.json',
  'https://xynolog.org/protocol/YieldedResource.json',
  'https://xynolog.org/protocol/ConformanceBusFetch.json',
  'https://xynolog.org/protocol/ConformanceCase.json',
  'https://xynolog.org/protocol/ConformanceDriverLine.json',
  'https://xynolog.org/protocol/ConformanceFailure.json',
  'https://xynolog.org/protocol/ConformanceHeldJob.json',
  'https://xynolog.org/protocol/ConformanceHttpFetch.json',
  'https://xynolog.org/protocol/ConformanceImplementations.json',
  'https://xynolog.org/protocol/ConformanceStep.json',
  'https://xynolog.org/protocol/AboutParams.json',
  'https://xynolog.org/protocol/AboutResult.json',
  'https://xynolog.org/protocol/ApiVersion.json',
  'https://xynolog.org/protocol/AuthLoginParams.json',
  'https://xynolog.org/protocol/AuthLoginResult.json',
  'https://xynolog.org/protocol/AuthLogoutParams.json',
  'https://xynolog.org/protocol/AuthLogoutResult.json',
  'https://xynolog.org/protocol/Cancelled.json',
  'https://xynolog.org/protocol/CodespaceRoot.json',
  'https://xynolog.org/protocol/ControlCli.json',
  'https://xynolog.org/protocol/ControlLeanSequenceCases.json',
  'https://xynolog.org/protocol/ControlMethods.json',
  'https://xynolog.org/protocol/ControlRequestCases.json',
  'https://xynolog.org/protocol/ControlRpcCodes.json',
  'https://xynolog.org/protocol/ControlSender.json',
  'https://xynolog.org/protocol/ControlSequenceCases.json',
  'https://xynolog.org/protocol/ControlServiceGroups.json',
  'https://xynolog.org/protocol/DiscoveredKB.json',
  'https://xynolog.org/protocol/ErrorData.json',
  'https://xynolog.org/protocol/FieldFault.json',
  'https://xynolog.org/protocol/IdentityUser.json',
  'https://xynolog.org/protocol/IdentityUseraddParams.json',
  'https://xynolog.org/protocol/IdentityUseraddResult.json',
  'https://xynolog.org/protocol/IdentityUsersListParams.json',
  'https://xynolog.org/protocol/IdentityUsersListResult.json',
  'https://xynolog.org/protocol/IdentityWorker.json',
  'https://xynolog.org/protocol/IdentityWorkersGrantParams.json',
  'https://xynolog.org/protocol/IdentityWorkersGrantResult.json',
  'https://xynolog.org/protocol/IdentityWorkersListParams.json',
  'https://xynolog.org/protocol/IdentityWorkersListResult.json',
  'https://xynolog.org/protocol/IdentityWorkersRevokeParams.json',
  'https://xynolog.org/protocol/KbPlacement.json',
  'https://xynolog.org/protocol/KnowledgeBaseStatus.json',
  'https://xynolog.org/protocol/LocalRoot.json',
  'https://xynolog.org/protocol/LocalTarget.json',
  'https://xynolog.org/protocol/LogRecord.json',
  'https://xynolog.org/protocol/LogsFollowParams.json',
  'https://xynolog.org/protocol/LogsFollowResult.json',
  'https://xynolog.org/protocol/MachineWorker.json',
  'https://xynolog.org/protocol/OutputStream.json',
  'https://xynolog.org/protocol/Progress.json',
  'https://xynolog.org/protocol/RequestId.json',
  'https://xynolog.org/protocol/Root.json',
  'https://xynolog.org/protocol/RootsForgetParams.json',
  'https://xynolog.org/protocol/RootsForgetResult.json',
  'https://xynolog.org/protocol/RootsInitParams.json',
  'https://xynolog.org/protocol/RootsInitResult.json',
  'https://xynolog.org/protocol/RootsListParams.json',
  'https://xynolog.org/protocol/RootsListResult.json',
  'https://xynolog.org/protocol/RunInstance.json',
  'https://xynolog.org/protocol/RunService.json',
  'https://xynolog.org/protocol/Runtime.json',
  'https://xynolog.org/protocol/RuntimeStartParams.json',
  'https://xynolog.org/protocol/RuntimeStartResult.json',
  'https://xynolog.org/protocol/RuntimeState.json',
  'https://xynolog.org/protocol/RuntimeVerdict.json',
  'https://xynolog.org/protocol/RuntimesStatusParams.json',
  'https://xynolog.org/protocol/RuntimesStatusResult.json',
  'https://xynolog.org/protocol/ServiceContainer.json',
  'https://xynolog.org/protocol/ServiceGroup.json',
  'https://xynolog.org/protocol/ServiceHostParams.json',
  'https://xynolog.org/protocol/ServiceHostResult.json',
  'https://xynolog.org/protocol/ServiceOutput.json',
  'https://xynolog.org/protocol/ServiceRole.json',
  'https://xynolog.org/protocol/ServiceRunParams.json',
  'https://xynolog.org/protocol/ServiceRunResult.json',
  'https://xynolog.org/protocol/ServiceSignalParams.json',
  'https://xynolog.org/protocol/ServiceSignalResult.json',
  'https://xynolog.org/protocol/ServiceStarted.json',
  'https://xynolog.org/protocol/ServiceStatus.json',
  'https://xynolog.org/protocol/Session.json',
  'https://xynolog.org/protocol/Setting.json',
  'https://xynolog.org/protocol/SettingLine.json',
  'https://xynolog.org/protocol/SettingsGetParams.json',
  'https://xynolog.org/protocol/SettingsListParams.json',
  'https://xynolog.org/protocol/SettingsListResult.json',
  'https://xynolog.org/protocol/SettingsPathParams.json',
  'https://xynolog.org/protocol/SettingsPathResult.json',
  'https://xynolog.org/protocol/SettingsSetParams.json',
  'https://xynolog.org/protocol/SettingsUnsetParams.json',
  'https://xynolog.org/protocol/StackStartParams.json',
  'https://xynolog.org/protocol/StackStartResult.json',
  'https://xynolog.org/protocol/StackStopParams.json',
  'https://xynolog.org/protocol/StackStopResult.json',
  'https://xynolog.org/protocol/StatusSnapshotParams.json',
  'https://xynolog.org/protocol/StatusSnapshotResult.json',
  'https://xynolog.org/protocol/Target.json',
  'https://xynolog.org/protocol/UserAction.json',
  'https://xynolog.org/protocol/WorkerKnowledgeBase.json',
  'https://xynolog.org/protocol/WorkersAddParams.json',
  'https://xynolog.org/protocol/WorkersGiveParams.json',
  'https://xynolog.org/protocol/WorkersListParams.json',
  'https://xynolog.org/protocol/WorkersListResult.json',
  'https://xynolog.org/protocol/WorkersRemoveParams.json',
  'https://xynolog.org/protocol/WorkersWithdrawParams.json',
  'https://xynolog.org/protocol/WorkloadStatus.json',
  'https://xynolog.org/protocol/DispatcherConfig.json',
  'https://xynolog.org/protocol/DispatcherHealth.json',
  'https://xynolog.org/protocol/DispatcherMessages.json',
  'https://xynolog.org/protocol/EmbeddingConfig.json',
  'https://xynolog.org/protocol/EmbeddingRequests.json',
  'https://xynolog.org/protocol/OllamaEmbeddingConfig.json',
  'https://xynolog.org/protocol/VoyageEmbeddingConfig.json',
  'https://xynolog.org/protocol/ErrorsCodes.json',
  'https://xynolog.org/protocol/FollowerFollowCases.json',
  'https://xynolog.org/protocol/FollowerFollowing.json',
  'https://xynolog.org/protocol/GatewayConfig.json',
  'https://xynolog.org/protocol/GatewayMediaToken.json',
  'https://xynolog.org/protocol/GatewayMessages.json',
  'https://xynolog.org/protocol/GatewayResponseHeaders.json',
  'https://xynolog.org/protocol/GraphCodecCases.json',
  'https://xynolog.org/protocol/GraphConfig.json',
  'https://xynolog.org/protocol/GraphDatabaseCases.json',
  'https://xynolog.org/protocol/GraphSchema.json',
  'https://xynolog.org/protocol/GraphStoreCases.json',
  'https://xynolog.org/protocol/JanusGraphConfig.json',
  'https://xynolog.org/protocol/MemoryGraphConfig.json',
  'https://xynolog.org/protocol/Neo4jGraphConfig.json',
  'https://xynolog.org/protocol/Neo4jUri.json',
  'https://xynolog.org/protocol/IdentifiersKinds.json',
  'https://xynolog.org/protocol/IdentifiersLinkCases.json',
  'https://xynolog.org/protocol/InferenceDriverCases.json',
  'https://xynolog.org/protocol/InferenceProviderKeys.json',
  'https://xynolog.org/protocol/JobsBudgets.json',
  'https://xynolog.org/protocol/JobsFilterCases.json',
  'https://xynolog.org/protocol/JobsIdCases.json',
  'https://xynolog.org/protocol/JobsRetryCases.json',
  'https://xynolog.org/protocol/JobsStorage.json',
  'https://xynolog.org/protocol/JobsTurnCases.json',
  'https://xynolog.org/protocol/JsonBinaryCases.json',
  'https://xynolog.org/protocol/JsonNumberCases.json',
  'https://xynolog.org/protocol/KbIdentityCases.json',
  'https://xynolog.org/protocol/ProjectConfig.json',
  'https://xynolog.org/protocol/LibrarianAnswerFormats.json',
  'https://xynolog.org/protocol/LibrarianConfig.json',
  'https://xynolog.org/protocol/LibrarianDeriveViewsCases.json',
  'https://xynolog.org/protocol/LibrarianEngineConfig.json',
  'https://xynolog.org/protocol/LibrarianFollowed.json',
  'https://xynolog.org/protocol/LibrarianHealth.json',
  'https://xynolog.org/protocol/LibrarianKnowledgeGraphCases.json',
  'https://xynolog.org/protocol/LibrarianMessages.json',
  'https://xynolog.org/protocol/LibrarianModelAsked.json',
  'https://xynolog.org/protocol/LibrarianPlaces.json',
  'https://xynolog.org/protocol/LibrarianPromptCases.json',
  'https://xynolog.org/protocol/LibrarianReplyCases.json',
  'https://xynolog.org/protocol/LibrarianScoreCases.json',
  'https://xynolog.org/protocol/LibrarianSearchCases.json',
  'https://xynolog.org/protocol/LibrarianStoreAsked.json',
  'https://xynolog.org/protocol/LibrarianWindowCases.json',
  'https://xynolog.org/protocol/LibrarianPromptScore.json',
  'https://xynolog.org/protocol/LibrarianPromptSuggestion.json',
  'https://xynolog.org/protocol/LocalesRegistry.json',
  'https://xynolog.org/protocol/LocalesTagCases.json',
  'https://xynolog.org/protocol/McpTools.json',
  'https://xynolog.org/protocol/MediaTypesCases.json',
  'https://xynolog.org/protocol/MediaTypesRegistry.json',
  'https://xynolog.org/protocol/PrincipalsCases.json',
  'https://xynolog.org/protocol/PrincipalsKindCases.json',
  'https://xynolog.org/protocol/PrincipalsNamingCases.json',
  'https://xynolog.org/protocol/PrincipalsRoles.json',
  'https://xynolog.org/protocol/ResourcesReaderCases.json',
  'https://xynolog.org/protocol/RetryCases.json',
  'https://xynolog.org/protocol/RetryRules.json',
  'https://xynolog.org/protocol/SdkTelemetryTelemetry.json',
  'https://xynolog.org/protocol/ServiceEnvironmentBootRefusals.json',
  'https://xynolog.org/protocol/ServiceEnvironmentVariables.json',
  'https://xynolog.org/protocol/ServiceTelemetryLogLines.json',
  'https://xynolog.org/protocol/ServiceTelemetryMessages.json',
  'https://xynolog.org/protocol/ServiceTelemetryTelemetry.json',
  'https://xynolog.org/protocol/ClientSecretForm.json',
  'https://xynolog.org/protocol/OpenResource.json',
  'https://xynolog.org/protocol/SessionCacheCases.json',
  'https://xynolog.org/protocol/SessionCases.json',
  'https://xynolog.org/protocol/SessionClientAssertionCases.json',
  'https://xynolog.org/protocol/SessionEndReason.json',
  'https://xynolog.org/protocol/SessionGatewayUrlCases.json',
  'https://xynolog.org/protocol/SessionOauth.json',
  'https://xynolog.org/protocol/SessionOpenResourceCases.json',
  'https://xynolog.org/protocol/SessionPersistedCases.json',
  'https://xynolog.org/protocol/SessionRegistryCases.json',
  'https://xynolog.org/protocol/SessionRegistryErrorsCases.json',
  'https://xynolog.org/protocol/SessionStored.json',
  'https://xynolog.org/protocol/StoredSession.json',
  'https://xynolog.org/protocol/SignIn.json',
  'https://xynolog.org/protocol/SignInStoreCases.json',
  'https://xynolog.org/protocol/SignInStoreNames.json',
  'https://xynolog.org/protocol/SignInStoreOwnerOnly.json',
  'https://xynolog.org/protocol/System.json',
  'https://xynolog.org/protocol/SmelterApplied.json',
  'https://xynolog.org/protocol/SmelterChunking.json',
  'https://xynolog.org/protocol/SmelterConfig.json',
  'https://xynolog.org/protocol/SmelterHealth.json',
  'https://xynolog.org/protocol/SmelterMessages.json',
  'https://xynolog.org/protocol/SmelterReconcileCases.json',
  'https://xynolog.org/protocol/SmelterReconcileSummary.json',
  'https://xynolog.org/protocol/HostPort.json',
  'https://xynolog.org/protocol/Image.json',
  'https://xynolog.org/protocol/Inference.json',
  'https://xynolog.org/protocol/Issuer.json',
  'https://xynolog.org/protocol/JobEngines.json',
  'https://xynolog.org/protocol/KnowledgeIndex.json',
  'https://xynolog.org/protocol/MemoryLimit.json',
  'https://xynolog.org/protocol/Metadata.json',
  'https://xynolog.org/protocol/Provider.json',
  'https://xynolog.org/protocol/Resources.json',
  'https://xynolog.org/protocol/Runner.json',
  'https://xynolog.org/protocol/SecretRef.json',
  'https://xynolog.org/protocol/StackApiVersion.json',
  'https://xynolog.org/protocol/StackCases.json',
  'https://xynolog.org/protocol/StackKnowledgeBase.json',
  'https://xynolog.org/protocol/VectorStore.json',
  'https://xynolog.org/protocol/WorkerName.json',
  'https://xynolog.org/protocol/WorkerPool.json',
  'https://xynolog.org/protocol/StewardFollowed.json',
  'https://xynolog.org/protocol/StewardIdCases.json',
  'https://xynolog.org/protocol/StewardLookCases.json',
  'https://xynolog.org/protocol/StewardPauseCases.json',
  'https://xynolog.org/protocol/StewardRuleCases.json',
  'https://xynolog.org/protocol/StewardRulePart.json',
  'https://xynolog.org/protocol/StewardRules.json',
  'https://xynolog.org/protocol/StewardWords.json',
  'https://xynolog.org/protocol/TextAnchoredTextCases.json',
  'https://xynolog.org/protocol/TextChunkCases.json',
  'https://xynolog.org/protocol/TextDecodeCases.json',
  'https://xynolog.org/protocol/TextEncodingCases.json',
  'https://xynolog.org/protocol/TextOffsetCases.json',
  'https://xynolog.org/protocol/TextUnpackCases.json',
  'https://xynolog.org/protocol/MemoryVectorsConfig.json',
  'https://xynolog.org/protocol/QdrantVectorsConfig.json',
  'https://xynolog.org/protocol/VectorsConfig.json',
  'https://xynolog.org/protocol/VectorsPayloadCases.json',
  'https://xynolog.org/protocol/VectorsStoreCases.json',
  'https://xynolog.org/protocol/VectorsTokenCases.json',
  'https://xynolog.org/protocol/WeaverConfig.json',
  'https://xynolog.org/protocol/WeaverFoldCases.json',
  'https://xynolog.org/protocol/WeaverFolded.json',
  'https://xynolog.org/protocol/WeaverHealth.json',
  'https://xynolog.org/protocol/WeaverMessages.json',
  'https://xynolog.org/protocol/WorkerActiveJob.json',
  'https://xynolog.org/protocol/WorkerAnswerFormats.json',
  'https://xynolog.org/protocol/WorkerChunkPlanCases.json',
  'https://xynolog.org/protocol/WorkerCitationCases.json',
  'https://xynolog.org/protocol/WorkerConfig.json',
  'https://xynolog.org/protocol/WorkerEngineConfig.json',
  'https://xynolog.org/protocol/WorkerEngineHealth.json',
  'https://xynolog.org/protocol/WorkerExtractionCases.json',
  'https://xynolog.org/protocol/WorkerFailureClassCases.json',
  'https://xynolog.org/protocol/WorkerGenerationChoices.json',
  'https://xynolog.org/protocol/WorkerHealth.json',
  'https://xynolog.org/protocol/WorkerKnowledgeBaseConfig.json',
  'https://xynolog.org/protocol/WorkerKnowledgeBaseHealth.json',
  'https://xynolog.org/protocol/WorkerMessages.json',
  'https://xynolog.org/protocol/WorkerModelEngineConfig.json',
  'https://xynolog.org/protocol/WorkerParserCases.json',
  'https://xynolog.org/protocol/WorkerPromptCases.json',
  'https://xynolog.org/protocol/WorkerReaderEngineConfig.json',
] as const;

export type SchemaId = (typeof SCHEMAS)[number];

const schemaFiles: { readonly [id in SchemaId]: string } = {
  'https://xynolog.org/protocol/CaseTable.json': 'specs/src/CaseTable.json',
  'https://xynolog.org/protocol/HttpStatus.json': 'specs/src/HttpStatus.json',
  'https://xynolog.org/protocol/JsonSchema.json': 'specs/src/JsonSchema.json',
  'https://xynolog.org/protocol/LeanAxioms.json': 'specs/src/LeanAxioms.json',
  'https://xynolog.org/protocol/AnnotationsBuilderCases.json':
    'specs/src/annotations/AnnotationsBuilderCases.json',
  'https://xynolog.org/protocol/AnnotationsIdCases.json':
    'specs/src/annotations/AnnotationsIdCases.json',
  'https://xynolog.org/protocol/AnnotationsMediaFragmentCases.json':
    'specs/src/annotations/AnnotationsMediaFragmentCases.json',
  'https://xynolog.org/protocol/AnnotationsPdfFragmentCases.json':
    'specs/src/annotations/AnnotationsPdfFragmentCases.json',
  'https://xynolog.org/protocol/AnnotationsPdfLocateCases.json':
    'specs/src/annotations/AnnotationsPdfLocateCases.json',
  'https://xynolog.org/protocol/AnnotationsReaderCases.json':
    'specs/src/annotations/AnnotationsReaderCases.json',
  'https://xynolog.org/protocol/AnnotationsReconcileCases.json':
    'specs/src/annotations/AnnotationsReconcileCases.json',
  'https://xynolog.org/protocol/AnnotationsRegionCases.json':
    'specs/src/annotations/AnnotationsRegionCases.json',
  'https://xynolog.org/protocol/AnnotationsSvgSizeCases.json':
    'specs/src/annotations/AnnotationsSvgSizeCases.json',
  'https://xynolog.org/protocol/AnnotationsTextUnderCases.json':
    'specs/src/annotations/AnnotationsTextUnderCases.json',
  'https://xynolog.org/protocol/ArchivistAcceptCases.json':
    'specs/src/archivist/ArchivistAcceptCases.json',
  'https://xynolog.org/protocol/ArchivistAskCases.json':
    'specs/src/archivist/ArchivistAskCases.json',
  'https://xynolog.org/protocol/ArchivistConfig.json':
    'specs/src/archivist/ArchivistConfig.json',
  'https://xynolog.org/protocol/ArchivistConversationFileCases.json':
    'specs/src/archivist/ArchivistConversationFileCases.json',
  'https://xynolog.org/protocol/ArchivistDefaultEntityTypes.json':
    'specs/src/archivist/ArchivistDefaultEntityTypes.json',
  'https://xynolog.org/protocol/ArchivistDerived.json':
    'specs/src/archivist/ArchivistDerived.json',
  'https://xynolog.org/protocol/ArchivistEventRuleCases.json':
    'specs/src/archivist/ArchivistEventRuleCases.json',
  'https://xynolog.org/protocol/ArchivistEventsResponse.json':
    'specs/src/archivist/ArchivistEventsResponse.json',
  'https://xynolog.org/protocol/ArchivistExampleCases.json':
    'specs/src/archivist/ArchivistExampleCases.json',
  'https://xynolog.org/protocol/ArchivistHealth.json':
    'specs/src/archivist/ArchivistHealth.json',
  'https://xynolog.org/protocol/ArchivistLayout.json':
    'specs/src/archivist/ArchivistLayout.json',
  'https://xynolog.org/protocol/ArchivistLeanAskCases.json':
    'specs/src/archivist/ArchivistLeanAskCases.json',
  'https://xynolog.org/protocol/ArchivistLeanEventRuleCases.json':
    'specs/src/archivist/ArchivistLeanEventRuleCases.json',
  'https://xynolog.org/protocol/ArchivistMessages.json':
    'specs/src/archivist/ArchivistMessages.json',
  'https://xynolog.org/protocol/ArchivistShardCases.json':
    'specs/src/archivist/ArchivistShardCases.json',
  'https://xynolog.org/protocol/ArchivistStream.json':
    'specs/src/archivist/ArchivistStream.json',
  'https://xynolog.org/protocol/ArchivistStreamName.json':
    'specs/src/archivist/ArchivistStreamName.json',
  'https://xynolog.org/protocol/ArchivistStreamsResponse.json':
    'specs/src/archivist/ArchivistStreamsResponse.json',
  'https://xynolog.org/protocol/DerivedFile.json':
    'specs/src/archivist/DerivedFile.json',
  'https://xynolog.org/protocol/KnowledgeBaseFile.json':
    'specs/src/archivist/KnowledgeBaseFile.json',
  'https://xynolog.org/protocol/PathHole.json':
    'specs/src/archivist/PathHole.json',
  'https://xynolog.org/protocol/BusAnswerCases.json':
    'specs/src/bus/BusAnswerCases.json',
  'https://xynolog.org/protocol/BusEventIdCases.json':
    'specs/src/bus/BusEventIdCases.json',
  'https://xynolog.org/protocol/BusFrameCases.json':
    'specs/src/bus/BusFrameCases.json',
  'https://xynolog.org/protocol/BusLogCases.json':
    'specs/src/bus/BusLogCases.json',
  'https://xynolog.org/protocol/BusRegistry.json':
    'specs/src/bus/BusRegistry.json',
  'https://xynolog.org/protocol/BusReplyBounds.json':
    'specs/src/bus/BusReplyBounds.json',
  'https://xynolog.org/protocol/ClientClockCases.json':
    'specs/src/client/ClientClockCases.json',
  'https://xynolog.org/protocol/ClientConnectionStates.json':
    'specs/src/client/ClientConnectionStates.json',
  'https://xynolog.org/protocol/ClientFaultWords.json':
    'specs/src/client/ClientFaultWords.json',
  'https://xynolog.org/protocol/ClientOptionDefaults.json':
    'specs/src/client/ClientOptionDefaults.json',
  'https://xynolog.org/protocol/ClientRefresh.json':
    'specs/src/client/ClientRefresh.json',
  'https://xynolog.org/protocol/ClientRegistry.json':
    'specs/src/client/ClientRegistry.json',
  'https://xynolog.org/protocol/ClientShapeCases.json':
    'specs/src/client/ClientShapeCases.json',
  'https://xynolog.org/protocol/ClientStateUnits.json':
    'specs/src/client/ClientStateUnits.json',
  'https://xynolog.org/protocol/ClientSurface.json':
    'specs/src/client/ClientSurface.json',
  'https://xynolog.org/protocol/ClientTesting.json':
    'specs/src/client/ClientTesting.json',
  'https://xynolog.org/protocol/ClientTiming.json':
    'specs/src/client/ClientTiming.json',
  'https://xynolog.org/protocol/Expected.json':
    'specs/src/client/Expected.json',
  'https://xynolog.org/protocol/KbReadKind.json':
    'specs/src/client/KbReadKind.json',
  'https://xynolog.org/protocol/RetryBudget.json':
    'specs/src/client/RetryBudget.json',
  'https://xynolog.org/protocol/TabVerdict.json':
    'specs/src/client/TabVerdict.json',
  'https://xynolog.org/protocol/AccessToken.json':
    'specs/src/client/types/AccessToken.json',
  'https://xynolog.org/protocol/AnchorMethod.json':
    'specs/src/client/types/AnchorMethod.json',
  'https://xynolog.org/protocol/BeginAuthorizationOptions.json':
    'specs/src/client/types/BeginAuthorizationOptions.json',
  'https://xynolog.org/protocol/ByteSource.json':
    'specs/src/client/types/ByteSource.json',
  'https://xynolog.org/protocol/ByteStream.json':
    'specs/src/client/types/ByteStream.json',
  'https://xynolog.org/protocol/CacheState.json':
    'specs/src/client/types/CacheState.json',
  'https://xynolog.org/protocol/CacheStatus.json':
    'specs/src/client/types/CacheStatus.json',
  'https://xynolog.org/protocol/ChannelName.json':
    'specs/src/client/types/ChannelName.json',
  'https://xynolog.org/protocol/ClaimOptions.json':
    'specs/src/client/types/ClaimOptions.json',
  'https://xynolog.org/protocol/ClaimRefusal.json':
    'specs/src/client/types/ClaimRefusal.json',
  'https://xynolog.org/protocol/ConnectionState.json':
    'specs/src/client/types/ConnectionState.json',
  'https://xynolog.org/protocol/CreateFromTokenOptions.json':
    'specs/src/client/types/CreateFromTokenOptions.json',
  'https://xynolog.org/protocol/DelegationFailureCode.json':
    'specs/src/client/types/DelegationFailureCode.json',
  'https://xynolog.org/protocol/Delivered.json':
    'specs/src/client/types/Delivered.json',
  'https://xynolog.org/protocol/DeviceCode.json':
    'specs/src/client/types/DeviceCode.json',
  'https://xynolog.org/protocol/EngineWithLimits.json':
    'specs/src/client/types/EngineWithLimits.json',
  'https://xynolog.org/protocol/EnginesWithLimits.json':
    'specs/src/client/types/EnginesWithLimits.json',
  'https://xynolog.org/protocol/Envelope.json':
    'specs/src/client/types/Envelope.json',
  'https://xynolog.org/protocol/Fault.json':
    'specs/src/client/types/Fault.json',
  'https://xynolog.org/protocol/FrameRefusal.json':
    'specs/src/client/types/FrameRefusal.json',
  'https://xynolog.org/protocol/FrameRefusalReason.json':
    'specs/src/client/types/FrameRefusalReason.json',
  'https://xynolog.org/protocol/GatherResourceOptions.json':
    'specs/src/client/types/GatherResourceOptions.json',
  'https://xynolog.org/protocol/HeldJobRecord.json':
    'specs/src/client/types/HeldJobRecord.json',
  'https://xynolog.org/protocol/HeldJobStall.json':
    'specs/src/client/types/HeldJobStall.json',
  'https://xynolog.org/protocol/IssuedTokens.json':
    'specs/src/client/types/IssuedTokens.json',
  'https://xynolog.org/protocol/JobCheckpoint.json':
    'specs/src/client/types/JobCheckpoint.json',
  'https://xynolog.org/protocol/JobFailure.json':
    'specs/src/client/types/JobFailure.json',
  'https://xynolog.org/protocol/JobReached.json':
    'specs/src/client/types/JobReached.json',
  'https://xynolog.org/protocol/JobsState.json':
    'specs/src/client/types/JobsState.json',
  'https://xynolog.org/protocol/KbIdentityConflict.json':
    'specs/src/client/types/KbIdentityConflict.json',
  'https://xynolog.org/protocol/MarkAnnotationRequest.json':
    'specs/src/client/types/MarkAnnotationRequest.json',
  'https://xynolog.org/protocol/MatchQuality.json':
    'specs/src/client/types/MatchQuality.json',
  'https://xynolog.org/protocol/MatchSearchOptions.json':
    'specs/src/client/types/MatchSearchOptions.json',
  'https://xynolog.org/protocol/MediaUrl.json':
    'specs/src/client/types/MediaUrl.json',
  'https://xynolog.org/protocol/OperationName.json':
    'specs/src/client/types/OperationName.json',
  'https://xynolog.org/protocol/PdfCoordinate.json':
    'specs/src/client/types/PdfCoordinate.json',
  'https://xynolog.org/protocol/PendingAnnotation.json':
    'specs/src/client/types/PendingAnnotation.json',
  'https://xynolog.org/protocol/PermissionDenied.json':
    'specs/src/client/types/PermissionDenied.json',
  'https://xynolog.org/protocol/PutAnchoredTextRequest.json':
    'specs/src/client/types/PutAnchoredTextRequest.json',
  'https://xynolog.org/protocol/PutBinaryRequest.json':
    'specs/src/client/types/PutBinaryRequest.json',
  'https://xynolog.org/protocol/PutGivenTextRequest.json':
    'specs/src/client/types/PutGivenTextRequest.json',
  'https://xynolog.org/protocol/PutMessageRequest.json':
    'specs/src/client/types/PutMessageRequest.json',
  'https://xynolog.org/protocol/PutRepresentationRequest.json':
    'specs/src/client/types/PutRepresentationRequest.json',
  'https://xynolog.org/protocol/QuotedText.json':
    'specs/src/client/types/QuotedText.json',
  'https://xynolog.org/protocol/ReconciledSpan.json':
    'specs/src/client/types/ReconciledSpan.json',
  'https://xynolog.org/protocol/ReferencedByFilters.json':
    'specs/src/client/types/ReferencedByFilters.json',
  'https://xynolog.org/protocol/RequestFailureCode.json':
    'specs/src/client/types/RequestFailureCode.json',
  'https://xynolog.org/protocol/ResourceRepresentation.json':
    'specs/src/client/types/ResourceRepresentation.json',
  'https://xynolog.org/protocol/ResourceRepresentationStream.json':
    'specs/src/client/types/ResourceRepresentationStream.json',
  'https://xynolog.org/protocol/ResourceSearchFilters.json':
    'specs/src/client/types/ResourceSearchFilters.json',
  'https://xynolog.org/protocol/ScopedChannelName.json':
    'specs/src/client/types/ScopedChannelName.json',
  'https://xynolog.org/protocol/SearchState.json':
    'specs/src/client/types/SearchState.json',
  'https://xynolog.org/protocol/SessionEnded.json':
    'specs/src/client/types/SessionEnded.json',
  'https://xynolog.org/protocol/TextSpan.json':
    'specs/src/client/types/TextSpan.json',
  'https://xynolog.org/protocol/TraceCarrier.json':
    'specs/src/client/types/TraceCarrier.json',
  'https://xynolog.org/protocol/UnscopedChannelName.json':
    'specs/src/client/types/UnscopedChannelName.json',
  'https://xynolog.org/protocol/UploadProgress.json':
    'specs/src/client/types/UploadProgress.json',
  'https://xynolog.org/protocol/WorkerVitals.json':
    'specs/src/client/types/WorkerVitals.json',
  'https://xynolog.org/protocol/AddRepresentationResponse.json':
    'specs/src/components/schemas/AddRepresentationResponse.json',
  'https://xynolog.org/protocol/AddedRepresentationRole.json':
    'specs/src/components/schemas/AddedRepresentationRole.json',
  'https://xynolog.org/protocol/Agent.json':
    'specs/src/components/schemas/Agent.json',
  'https://xynolog.org/protocol/AgentPerson.json':
    'specs/src/components/schemas/AgentPerson.json',
  'https://xynolog.org/protocol/AgentSoftware.json':
    'specs/src/components/schemas/AgentSoftware.json',
  'https://xynolog.org/protocol/AnchorRect.json':
    'specs/src/components/schemas/AnchorRect.json',
  'https://xynolog.org/protocol/AnchoredText.json':
    'specs/src/components/schemas/AnchoredText.json',
  'https://xynolog.org/protocol/AnchoredTextAbsent.json':
    'specs/src/components/schemas/AnchoredTextAbsent.json',
  'https://xynolog.org/protocol/AnchoredTextAnswer.json':
    'specs/src/components/schemas/AnchoredTextAnswer.json',
  'https://xynolog.org/protocol/AnchoredTextFields.json':
    'specs/src/components/schemas/AnchoredTextFields.json',
  'https://xynolog.org/protocol/AnchoredTextJobDone.json':
    'specs/src/components/schemas/AnchoredTextJobDone.json',
  'https://xynolog.org/protocol/AnchoredTextJobParams.json':
    'specs/src/components/schemas/AnchoredTextJobParams.json',
  'https://xynolog.org/protocol/AnchoredTextMade.json':
    'specs/src/components/schemas/AnchoredTextMade.json',
  'https://xynolog.org/protocol/AnchoredTextUpload.json':
    'specs/src/components/schemas/AnchoredTextUpload.json',
  'https://xynolog.org/protocol/Annotation.json':
    'specs/src/components/schemas/Annotation.json',
  'https://xynolog.org/protocol/AnnotationAddedPayload.json':
    'specs/src/components/schemas/AnnotationAddedPayload.json',
  'https://xynolog.org/protocol/AnnotationBodies.json':
    'specs/src/components/schemas/AnnotationBodies.json',
  'https://xynolog.org/protocol/AnnotationBody.json':
    'specs/src/components/schemas/AnnotationBody.json',
  'https://xynolog.org/protocol/AnnotationBodyUpdatedPayload.json':
    'specs/src/components/schemas/AnnotationBodyUpdatedPayload.json',
  'https://xynolog.org/protocol/AnnotationId.json':
    'specs/src/components/schemas/AnnotationId.json',
  'https://xynolog.org/protocol/AnnotationReference.json':
    'specs/src/components/schemas/AnnotationReference.json',
  'https://xynolog.org/protocol/AnnotationRemovedPayload.json':
    'specs/src/components/schemas/AnnotationRemovedPayload.json',
  'https://xynolog.org/protocol/AnnotationSelector.json':
    'specs/src/components/schemas/AnnotationSelector.json',
  'https://xynolog.org/protocol/AnnotationTarget.json':
    'specs/src/components/schemas/AnnotationTarget.json',
  'https://xynolog.org/protocol/AnnotationsMade.json':
    'specs/src/components/schemas/AnnotationsMade.json',
  'https://xynolog.org/protocol/ArchivistEngines.json':
    'specs/src/components/schemas/ArchivistEngines.json',
  'https://xynolog.org/protocol/AssessingJobParams.json':
    'specs/src/components/schemas/AssessingJobParams.json',
  'https://xynolog.org/protocol/AssignedJobAppend.json':
    'specs/src/components/schemas/AssignedJobAppend.json',
  'https://xynolog.org/protocol/AttributedEvent.json':
    'specs/src/components/schemas/AttributedEvent.json',
  'https://xynolog.org/protocol/BeckonFocusEvent.json':
    'specs/src/components/schemas/BeckonFocusEvent.json',
  'https://xynolog.org/protocol/BeckonHoverEvent.json':
    'specs/src/components/schemas/BeckonHoverEvent.json',
  'https://xynolog.org/protocol/BeckonSparkleEvent.json':
    'specs/src/components/schemas/BeckonSparkleEvent.json',
  'https://xynolog.org/protocol/Binary.json':
    'specs/src/components/schemas/Binary.json',
  'https://xynolog.org/protocol/BindBodyOperation.json':
    'specs/src/components/schemas/BindBodyOperation.json',
  'https://xynolog.org/protocol/BindBodyUpdated.json':
    'specs/src/components/schemas/BindBodyUpdated.json',
  'https://xynolog.org/protocol/BindInitiateCommand.json':
    'specs/src/components/schemas/BindInitiateCommand.json',
  'https://xynolog.org/protocol/BindUpdateBodyCommand.json':
    'specs/src/components/schemas/BindUpdateBodyCommand.json',
  'https://xynolog.org/protocol/BodyOperation.json':
    'specs/src/components/schemas/BodyOperation.json',
  'https://xynolog.org/protocol/BodyOperationAdd.json':
    'specs/src/components/schemas/BodyOperationAdd.json',
  'https://xynolog.org/protocol/BodyOperationRemove.json':
    'specs/src/components/schemas/BodyOperationRemove.json',
  'https://xynolog.org/protocol/BodyOperationReplace.json':
    'specs/src/components/schemas/BodyOperationReplace.json',
  'https://xynolog.org/protocol/BodyPurpose.json':
    'specs/src/components/schemas/BodyPurpose.json',
  'https://xynolog.org/protocol/BrowseAnnotationHistoryRequest.json':
    'specs/src/components/schemas/BrowseAnnotationHistoryRequest.json',
  'https://xynolog.org/protocol/BrowseAnnotationHistoryResult.json':
    'specs/src/components/schemas/BrowseAnnotationHistoryResult.json',
  'https://xynolog.org/protocol/BrowseAnnotationRequest.json':
    'specs/src/components/schemas/BrowseAnnotationRequest.json',
  'https://xynolog.org/protocol/BrowseAnnotationResult.json':
    'specs/src/components/schemas/BrowseAnnotationResult.json',
  'https://xynolog.org/protocol/BrowseClickEvent.json':
    'specs/src/components/schemas/BrowseClickEvent.json',
  'https://xynolog.org/protocol/BrowseConversationsRequest.json':
    'specs/src/components/schemas/BrowseConversationsRequest.json',
  'https://xynolog.org/protocol/BrowseConversationsResult.json':
    'specs/src/components/schemas/BrowseConversationsResult.json',
  'https://xynolog.org/protocol/BrowseDirectoryFailed.json':
    'specs/src/components/schemas/BrowseDirectoryFailed.json',
  'https://xynolog.org/protocol/BrowseDirectoryRequest.json':
    'specs/src/components/schemas/BrowseDirectoryRequest.json',
  'https://xynolog.org/protocol/BrowseDirectoryResult.json':
    'specs/src/components/schemas/BrowseDirectoryResult.json',
  'https://xynolog.org/protocol/BrowseDirectoryResultResponse.json':
    'specs/src/components/schemas/BrowseDirectoryResultResponse.json',
  'https://xynolog.org/protocol/BrowseEnginesRequest.json':
    'specs/src/components/schemas/BrowseEnginesRequest.json',
  'https://xynolog.org/protocol/BrowseEnginesResult.json':
    'specs/src/components/schemas/BrowseEnginesResult.json',
  'https://xynolog.org/protocol/BrowseEntityTypeClickedEvent.json':
    'specs/src/components/schemas/BrowseEntityTypeClickedEvent.json',
  'https://xynolog.org/protocol/BrowseEntityTypesRequest.json':
    'specs/src/components/schemas/BrowseEntityTypesRequest.json',
  'https://xynolog.org/protocol/BrowseEntityTypesResult.json':
    'specs/src/components/schemas/BrowseEntityTypesResult.json',
  'https://xynolog.org/protocol/BrowseEventsRequest.json':
    'specs/src/components/schemas/BrowseEventsRequest.json',
  'https://xynolog.org/protocol/BrowseEventsResult.json':
    'specs/src/components/schemas/BrowseEventsResult.json',
  'https://xynolog.org/protocol/BrowseExternalNavigateEvent.json':
    'specs/src/components/schemas/BrowseExternalNavigateEvent.json',
  'https://xynolog.org/protocol/BrowseKbRequest.json':
    'specs/src/components/schemas/BrowseKbRequest.json',
  'https://xynolog.org/protocol/BrowseKbResult.json':
    'specs/src/components/schemas/BrowseKbResult.json',
  'https://xynolog.org/protocol/BrowseLinkClickedEvent.json':
    'specs/src/components/schemas/BrowseLinkClickedEvent.json',
  'https://xynolog.org/protocol/BrowsePanelOpenEvent.json':
    'specs/src/components/schemas/BrowsePanelOpenEvent.json',
  'https://xynolog.org/protocol/BrowsePanelToggleEvent.json':
    'specs/src/components/schemas/BrowsePanelToggleEvent.json',
  'https://xynolog.org/protocol/BrowseProfilesRequest.json':
    'specs/src/components/schemas/BrowseProfilesRequest.json',
  'https://xynolog.org/protocol/BrowseProfilesResult.json':
    'specs/src/components/schemas/BrowseProfilesResult.json',
  'https://xynolog.org/protocol/BrowseResourceCloseEvent.json':
    'specs/src/components/schemas/BrowseResourceCloseEvent.json',
  'https://xynolog.org/protocol/BrowseResourceOpenEvent.json':
    'specs/src/components/schemas/BrowseResourceOpenEvent.json',
  'https://xynolog.org/protocol/BrowseResourceReorderEvent.json':
    'specs/src/components/schemas/BrowseResourceReorderEvent.json',
  'https://xynolog.org/protocol/BrowseResourceRequest.json':
    'specs/src/components/schemas/BrowseResourceRequest.json',
  'https://xynolog.org/protocol/BrowseResourceResult.json':
    'specs/src/components/schemas/BrowseResourceResult.json',
  'https://xynolog.org/protocol/BrowseResourceViewedEvent.json':
    'specs/src/components/schemas/BrowseResourceViewedEvent.json',
  'https://xynolog.org/protocol/BrowseResourcesRequest.json':
    'specs/src/components/schemas/BrowseResourcesRequest.json',
  'https://xynolog.org/protocol/BrowseResourcesResult.json':
    'specs/src/components/schemas/BrowseResourcesResult.json',
  'https://xynolog.org/protocol/BrowseRouterPushEvent.json':
    'specs/src/components/schemas/BrowseRouterPushEvent.json',
  'https://xynolog.org/protocol/BrowseTagSchemasRequest.json':
    'specs/src/components/schemas/BrowseTagSchemasRequest.json',
  'https://xynolog.org/protocol/BrowseTagSchemasResult.json':
    'specs/src/components/schemas/BrowseTagSchemasResult.json',
  'https://xynolog.org/protocol/BusEmitAccepted.json':
    'specs/src/components/schemas/BusEmitAccepted.json',
  'https://xynolog.org/protocol/BusEmitRequest.json':
    'specs/src/components/schemas/BusEmitRequest.json',
  'https://xynolog.org/protocol/BusEventMessage.json':
    'specs/src/components/schemas/BusEventMessage.json',
  'https://xynolog.org/protocol/BusFrame.json':
    'specs/src/components/schemas/BusFrame.json',
  'https://xynolog.org/protocol/BusPingMessage.json':
    'specs/src/components/schemas/BusPingMessage.json',
  'https://xynolog.org/protocol/BusResumeGap.json':
    'specs/src/components/schemas/BusResumeGap.json',
  'https://xynolog.org/protocol/BusStreamMessage.json':
    'specs/src/components/schemas/BusStreamMessage.json',
  'https://xynolog.org/protocol/BusSubscribeRequest.json':
    'specs/src/components/schemas/BusSubscribeRequest.json',
  'https://xynolog.org/protocol/CallId.json':
    'specs/src/components/schemas/CallId.json',
  'https://xynolog.org/protocol/CancelAcceptedJobAppend.json':
    'specs/src/components/schemas/CancelAcceptedJobAppend.json',
  'https://xynolog.org/protocol/CancelledJobAppend.json':
    'specs/src/components/schemas/CancelledJobAppend.json',
  'https://xynolog.org/protocol/CloneResourceWithTokenResponse.json':
    'specs/src/components/schemas/CloneResourceWithTokenResponse.json',
  'https://xynolog.org/protocol/CommandError.json':
    'specs/src/components/schemas/CommandError.json',
  'https://xynolog.org/protocol/CommentingJobParams.json':
    'specs/src/components/schemas/CommentingJobParams.json',
  'https://xynolog.org/protocol/CompletedJobAppend.json':
    'specs/src/components/schemas/CompletedJobAppend.json',
  'https://xynolog.org/protocol/CompletedJobSettleCommand.json':
    'specs/src/components/schemas/CompletedJobSettleCommand.json',
  'https://xynolog.org/protocol/ContentFormat.json':
    'specs/src/components/schemas/ContentFormat.json',
  'https://xynolog.org/protocol/ContextualSummaryResponse.json':
    'specs/src/components/schemas/ContextualSummaryResponse.json',
  'https://xynolog.org/protocol/Conversation.json':
    'specs/src/components/schemas/Conversation.json',
  'https://xynolog.org/protocol/ConversationCallToolsCommand.json':
    'specs/src/components/schemas/ConversationCallToolsCommand.json',
  'https://xynolog.org/protocol/ConversationEndRunCommand.json':
    'specs/src/components/schemas/ConversationEndRunCommand.json',
  'https://xynolog.org/protocol/ConversationId.json':
    'specs/src/components/schemas/ConversationId.json',
  'https://xynolog.org/protocol/ConversationNamedPayload.json':
    'specs/src/components/schemas/ConversationNamedPayload.json',
  'https://xynolog.org/protocol/ConversationReference.json':
    'specs/src/components/schemas/ConversationReference.json',
  'https://xynolog.org/protocol/ConversationReturnToolCommand.json':
    'specs/src/components/schemas/ConversationReturnToolCommand.json',
  'https://xynolog.org/protocol/ConversationRun.json':
    'specs/src/components/schemas/ConversationRun.json',
  'https://xynolog.org/protocol/ConversationRunDetail.json':
    'specs/src/components/schemas/ConversationRunDetail.json',
  'https://xynolog.org/protocol/ConversationRunState.json':
    'specs/src/components/schemas/ConversationRunState.json',
  'https://xynolog.org/protocol/ConversationStartRunCommand.json':
    'specs/src/components/schemas/ConversationStartRunCommand.json',
  'https://xynolog.org/protocol/ConversationSummary.json':
    'specs/src/components/schemas/ConversationSummary.json',
  'https://xynolog.org/protocol/ConversationTurn.json':
    'specs/src/components/schemas/ConversationTurn.json',
  'https://xynolog.org/protocol/CreateAnnotationRequest.json':
    'specs/src/components/schemas/CreateAnnotationRequest.json',
  'https://xynolog.org/protocol/CreateResourceResponse.json':
    'specs/src/components/schemas/CreateResourceResponse.json',
  'https://xynolog.org/protocol/CursorsPath.json':
    'specs/src/components/schemas/CursorsPath.json',
  'https://xynolog.org/protocol/DerivedTextMediaType.json':
    'specs/src/components/schemas/DerivedTextMediaType.json',
  'https://xynolog.org/protocol/DirEntry.json':
    'specs/src/components/schemas/DirEntry.json',
  'https://xynolog.org/protocol/DirectoryEntry.json':
    'specs/src/components/schemas/DirectoryEntry.json',
  'https://xynolog.org/protocol/Engine.json':
    'specs/src/components/schemas/Engine.json',
  'https://xynolog.org/protocol/EngineEntry.json':
    'specs/src/components/schemas/EngineEntry.json',
  'https://xynolog.org/protocol/EngineLimits.json':
    'specs/src/components/schemas/EngineLimits.json',
  'https://xynolog.org/protocol/EnrichedResourceEvent.json':
    'specs/src/components/schemas/EnrichedResourceEvent.json',
  'https://xynolog.org/protocol/EntityTagChangedPayload.json':
    'specs/src/components/schemas/EntityTagChangedPayload.json',
  'https://xynolog.org/protocol/EntityTypeAddedPayload.json':
    'specs/src/components/schemas/EntityTypeAddedPayload.json',
  'https://xynolog.org/protocol/EntityTypesProjection.json':
    'specs/src/components/schemas/EntityTypesProjection.json',
  'https://xynolog.org/protocol/EphemeralEventId.json':
    'specs/src/components/schemas/EphemeralEventId.json',
  'https://xynolog.org/protocol/ErrorResponse.json':
    'specs/src/components/schemas/ErrorResponse.json',
  'https://xynolog.org/protocol/EventMetadata.json':
    'specs/src/components/schemas/EventMetadata.json',
  'https://xynolog.org/protocol/ExtractedText.json':
    'specs/src/components/schemas/ExtractedText.json',
  'https://xynolog.org/protocol/ExtractionDeclined.json':
    'specs/src/components/schemas/ExtractionDeclined.json',
  'https://xynolog.org/protocol/ExtractionDeclinedReason.json':
    'specs/src/components/schemas/ExtractionDeclinedReason.json',
  'https://xynolog.org/protocol/ExtractionMethod.json':
    'specs/src/components/schemas/ExtractionMethod.json',
  'https://xynolog.org/protocol/ExtractionOutcome.json':
    'specs/src/components/schemas/ExtractionOutcome.json',
  'https://xynolog.org/protocol/FailedJobAppend.json':
    'specs/src/components/schemas/FailedJobAppend.json',
  'https://xynolog.org/protocol/FailedJobSettleCommand.json':
    'specs/src/components/schemas/FailedJobSettleCommand.json',
  'https://xynolog.org/protocol/FailureClass.json':
    'specs/src/components/schemas/FailureClass.json',
  'https://xynolog.org/protocol/FileEntry.json':
    'specs/src/components/schemas/FileEntry.json',
  'https://xynolog.org/protocol/FragmentSelector.json':
    'specs/src/components/schemas/FragmentSelector.json',
  'https://xynolog.org/protocol/FrameAddEntityTypeCommand.json':
    'specs/src/components/schemas/FrameAddEntityTypeCommand.json',
  'https://xynolog.org/protocol/FrameAddOk.json':
    'specs/src/components/schemas/FrameAddOk.json',
  'https://xynolog.org/protocol/FrameAddOkResponse.json':
    'specs/src/components/schemas/FrameAddOkResponse.json',
  'https://xynolog.org/protocol/FrameAddTagSchemaCommand.json':
    'specs/src/components/schemas/FrameAddTagSchemaCommand.json',
  'https://xynolog.org/protocol/GatherAnnotationComplete.json':
    'specs/src/components/schemas/GatherAnnotationComplete.json',
  'https://xynolog.org/protocol/GatherAnnotationOptions.json':
    'specs/src/components/schemas/GatherAnnotationOptions.json',
  'https://xynolog.org/protocol/GatherAnnotationRequest.json':
    'specs/src/components/schemas/GatherAnnotationRequest.json',
  'https://xynolog.org/protocol/GatherFailed.json':
    'specs/src/components/schemas/GatherFailed.json',
  'https://xynolog.org/protocol/GatherReferencedByRequest.json':
    'specs/src/components/schemas/GatherReferencedByRequest.json',
  'https://xynolog.org/protocol/GatherReferencedByResult.json':
    'specs/src/components/schemas/GatherReferencedByResult.json',
  'https://xynolog.org/protocol/GatherResourceComplete.json':
    'specs/src/components/schemas/GatherResourceComplete.json',
  'https://xynolog.org/protocol/GatherResourceFailed.json':
    'specs/src/components/schemas/GatherResourceFailed.json',
  'https://xynolog.org/protocol/GatherResourceRequest.json':
    'specs/src/components/schemas/GatherResourceRequest.json',
  'https://xynolog.org/protocol/GatherResourceRequestOptions.json':
    'specs/src/components/schemas/GatherResourceRequestOptions.json',
  'https://xynolog.org/protocol/GatherSummaryRequest.json':
    'specs/src/components/schemas/GatherSummaryRequest.json',
  'https://xynolog.org/protocol/GatheredContext.json':
    'specs/src/components/schemas/GatheredContext.json',
  'https://xynolog.org/protocol/GenerationJobParams.json':
    'specs/src/components/schemas/GenerationJobParams.json',
  'https://xynolog.org/protocol/GenerationJobRequest.json':
    'specs/src/components/schemas/GenerationJobRequest.json',
  'https://xynolog.org/protocol/GetAnnotationHistoryResponse.json':
    'specs/src/components/schemas/GetAnnotationHistoryResponse.json',
  'https://xynolog.org/protocol/GetAnnotationResponse.json':
    'specs/src/components/schemas/GetAnnotationResponse.json',
  'https://xynolog.org/protocol/GetAnnotationsResponse.json':
    'specs/src/components/schemas/GetAnnotationsResponse.json',
  'https://xynolog.org/protocol/GetEntityTypesResponse.json':
    'specs/src/components/schemas/GetEntityTypesResponse.json',
  'https://xynolog.org/protocol/GetEventsResponse.json':
    'specs/src/components/schemas/GetEventsResponse.json',
  'https://xynolog.org/protocol/GetReferencedByResponse.json':
    'specs/src/components/schemas/GetReferencedByResponse.json',
  'https://xynolog.org/protocol/GetResourceByTokenResponse.json':
    'specs/src/components/schemas/GetResourceByTokenResponse.json',
  'https://xynolog.org/protocol/GetResourceResponse.json':
    'specs/src/components/schemas/GetResourceResponse.json',
  'https://xynolog.org/protocol/GetTagSchemasResponse.json':
    'specs/src/components/schemas/GetTagSchemasResponse.json',
  'https://xynolog.org/protocol/GivenTextKind.json':
    'specs/src/components/schemas/GivenTextKind.json',
  'https://xynolog.org/protocol/GivenTextUpload.json':
    'specs/src/components/schemas/GivenTextUpload.json',
  'https://xynolog.org/protocol/GraphAnnotationNode.json':
    'specs/src/components/schemas/GraphAnnotationNode.json',
  'https://xynolog.org/protocol/GraphCiter.json':
    'specs/src/components/schemas/GraphCiter.json',
  'https://xynolog.org/protocol/GraphConnection.json':
    'specs/src/components/schemas/GraphConnection.json',
  'https://xynolog.org/protocol/GraphResourceNode.json':
    'specs/src/components/schemas/GraphResourceNode.json',
  'https://xynolog.org/protocol/HealthResponse.json':
    'specs/src/components/schemas/HealthResponse.json',
  'https://xynolog.org/protocol/HighlightingJobParams.json':
    'specs/src/components/schemas/HighlightingJobParams.json',
  'https://xynolog.org/protocol/HttpEndpoint.json':
    'specs/src/components/schemas/HttpEndpoint.json',
  'https://xynolog.org/protocol/IncomingReference.json':
    'specs/src/components/schemas/IncomingReference.json',
  'https://xynolog.org/protocol/InferenceLimits.json':
    'specs/src/components/schemas/InferenceLimits.json',
  'https://xynolog.org/protocol/InferenceLimitsRequest.json':
    'specs/src/components/schemas/InferenceLimitsRequest.json',
  'https://xynolog.org/protocol/InferenceLimitsResult.json':
    'specs/src/components/schemas/InferenceLimitsResult.json',
  'https://xynolog.org/protocol/InferenceProvider.json':
    'specs/src/components/schemas/InferenceProvider.json',
  'https://xynolog.org/protocol/Instrument.json':
    'specs/src/components/schemas/Instrument.json',
  'https://xynolog.org/protocol/Job.json':
    'specs/src/components/schemas/Job.json',
  'https://xynolog.org/protocol/JobAnnouncement.json':
    'specs/src/components/schemas/JobAnnouncement.json',
  'https://xynolog.org/protocol/JobAppendCommand.json':
    'specs/src/components/schemas/JobAppendCommand.json',
  'https://xynolog.org/protocol/JobAppendEvent.json':
    'specs/src/components/schemas/JobAppendEvent.json',
  'https://xynolog.org/protocol/JobAppendOk.json':
    'specs/src/components/schemas/JobAppendOk.json',
  'https://xynolog.org/protocol/JobAppendOkResponse.json':
    'specs/src/components/schemas/JobAppendOkResponse.json',
  'https://xynolog.org/protocol/JobAskCommand.json':
    'specs/src/components/schemas/JobAskCommand.json',
  'https://xynolog.org/protocol/JobAssignedPayload.json':
    'specs/src/components/schemas/JobAssignedPayload.json',
  'https://xynolog.org/protocol/JobAttempt.json':
    'specs/src/components/schemas/JobAttempt.json',
  'https://xynolog.org/protocol/JobCancelAcceptedPayload.json':
    'specs/src/components/schemas/JobCancelAcceptedPayload.json',
  'https://xynolog.org/protocol/JobCancelRequest.json':
    'specs/src/components/schemas/JobCancelRequest.json',
  'https://xynolog.org/protocol/JobCancelResult.json':
    'specs/src/components/schemas/JobCancelResult.json',
  'https://xynolog.org/protocol/JobCancelled.json':
    'specs/src/components/schemas/JobCancelled.json',
  'https://xynolog.org/protocol/JobCancelledPayload.json':
    'specs/src/components/schemas/JobCancelledPayload.json',
  'https://xynolog.org/protocol/JobCheckpointCommand.json':
    'specs/src/components/schemas/JobCheckpointCommand.json',
  'https://xynolog.org/protocol/JobClaimCommand.json':
    'specs/src/components/schemas/JobClaimCommand.json',
  'https://xynolog.org/protocol/JobClaimReply.json':
    'specs/src/components/schemas/JobClaimReply.json',
  'https://xynolog.org/protocol/JobClaimedResult.json':
    'specs/src/components/schemas/JobClaimedResult.json',
  'https://xynolog.org/protocol/JobComplete.json':
    'specs/src/components/schemas/JobComplete.json',
  'https://xynolog.org/protocol/JobCompletedPayload.json':
    'specs/src/components/schemas/JobCompletedPayload.json',
  'https://xynolog.org/protocol/JobCreateCommand.json':
    'specs/src/components/schemas/JobCreateCommand.json',
  'https://xynolog.org/protocol/JobCreatedResult.json':
    'specs/src/components/schemas/JobCreatedResult.json',
  'https://xynolog.org/protocol/JobDeclined.json':
    'specs/src/components/schemas/JobDeclined.json',
  'https://xynolog.org/protocol/JobDescription.json':
    'specs/src/components/schemas/JobDescription.json',
  'https://xynolog.org/protocol/JobError.json':
    'specs/src/components/schemas/JobError.json',
  'https://xynolog.org/protocol/JobFailed.json':
    'specs/src/components/schemas/JobFailed.json',
  'https://xynolog.org/protocol/JobFailedPayload.json':
    'specs/src/components/schemas/JobFailedPayload.json',
  'https://xynolog.org/protocol/JobFilter.json':
    'specs/src/components/schemas/JobFilter.json',
  'https://xynolog.org/protocol/JobHeld.json':
    'specs/src/components/schemas/JobHeld.json',
  'https://xynolog.org/protocol/JobId.json':
    'specs/src/components/schemas/JobId.json',
  'https://xynolog.org/protocol/JobLastAttempt.json':
    'specs/src/components/schemas/JobLastAttempt.json',
  'https://xynolog.org/protocol/JobListRequest.json':
    'specs/src/components/schemas/JobListRequest.json',
  'https://xynolog.org/protocol/JobListResponse.json':
    'specs/src/components/schemas/JobListResponse.json',
  'https://xynolog.org/protocol/JobListResult.json':
    'specs/src/components/schemas/JobListResult.json',
  'https://xynolog.org/protocol/JobMade.json':
    'specs/src/components/schemas/JobMade.json',
  'https://xynolog.org/protocol/JobMetadata.json':
    'specs/src/components/schemas/JobMetadata.json',
  'https://xynolog.org/protocol/JobParams.json':
    'specs/src/components/schemas/JobParams.json',
  'https://xynolog.org/protocol/JobPending.json':
    'specs/src/components/schemas/JobPending.json',
  'https://xynolog.org/protocol/JobPosition.json':
    'specs/src/components/schemas/JobPosition.json',
  'https://xynolog.org/protocol/JobProgress.json':
    'specs/src/components/schemas/JobProgress.json',
  'https://xynolog.org/protocol/JobProgressAnalyzing.json':
    'specs/src/components/schemas/JobProgressAnalyzing.json',
  'https://xynolog.org/protocol/JobProgressAnalyzingTags.json':
    'specs/src/components/schemas/JobProgressAnalyzingTags.json',
  'https://xynolog.org/protocol/JobProgressCompleteCreated.json':
    'specs/src/components/schemas/JobProgressCompleteCreated.json',
  'https://xynolog.org/protocol/JobProgressCompleteGenerated.json':
    'specs/src/components/schemas/JobProgressCompleteGenerated.json',
  'https://xynolog.org/protocol/JobProgressCreatingAnnotations.json':
    'specs/src/components/schemas/JobProgressCreatingAnnotations.json',
  'https://xynolog.org/protocol/JobProgressCreatingResource.json':
    'specs/src/components/schemas/JobProgressCreatingResource.json',
  'https://xynolog.org/protocol/JobProgressCreatingTagAnnotations.json':
    'specs/src/components/schemas/JobProgressCreatingTagAnnotations.json',
  'https://xynolog.org/protocol/JobProgressDetectingEntities.json':
    'specs/src/components/schemas/JobProgressDetectingEntities.json',
  'https://xynolog.org/protocol/JobProgressGeneratingResource.json':
    'specs/src/components/schemas/JobProgressGeneratingResource.json',
  'https://xynolog.org/protocol/JobProgressLoading.json':
    'specs/src/components/schemas/JobProgressLoading.json',
  'https://xynolog.org/protocol/JobProgressMessage.json':
    'specs/src/components/schemas/JobProgressMessage.json',
  'https://xynolog.org/protocol/JobRecord.json':
    'specs/src/components/schemas/JobRecord.json',
  'https://xynolog.org/protocol/JobRegisterWorkersCommand.json':
    'specs/src/components/schemas/JobRegisterWorkersCommand.json',
  'https://xynolog.org/protocol/JobRegisterWorkersResult.json':
    'specs/src/components/schemas/JobRegisterWorkersResult.json',
  'https://xynolog.org/protocol/JobReleasedPayload.json':
    'specs/src/components/schemas/JobReleasedPayload.json',
  'https://xynolog.org/protocol/JobReply.json':
    'specs/src/components/schemas/JobReply.json',
  'https://xynolog.org/protocol/JobReportProgressCommand.json':
    'specs/src/components/schemas/JobReportProgressCommand.json',
  'https://xynolog.org/protocol/JobResult.json':
    'specs/src/components/schemas/JobResult.json',
  'https://xynolog.org/protocol/JobRule.json':
    'specs/src/components/schemas/JobRule.json',
  'https://xynolog.org/protocol/JobRunning.json':
    'specs/src/components/schemas/JobRunning.json',
  'https://xynolog.org/protocol/JobSettleCommand.json':
    'specs/src/components/schemas/JobSettleCommand.json',
  'https://xynolog.org/protocol/JobSettleResult.json':
    'specs/src/components/schemas/JobSettleResult.json',
  'https://xynolog.org/protocol/JobStatusRequest.json':
    'specs/src/components/schemas/JobStatusRequest.json',
  'https://xynolog.org/protocol/JobStatusResult.json':
    'specs/src/components/schemas/JobStatusResult.json',
  'https://xynolog.org/protocol/JobStopRequested.json':
    'specs/src/components/schemas/JobStopRequested.json',
  'https://xynolog.org/protocol/JobStoredProgress.json':
    'specs/src/components/schemas/JobStoredProgress.json',
  'https://xynolog.org/protocol/JobTakeCommand.json':
    'specs/src/components/schemas/JobTakeCommand.json',
  'https://xynolog.org/protocol/JobTakeReply.json':
    'specs/src/components/schemas/JobTakeReply.json',
  'https://xynolog.org/protocol/JobTakeResult.json':
    'specs/src/components/schemas/JobTakeResult.json',
  'https://xynolog.org/protocol/JobType.json':
    'specs/src/components/schemas/JobType.json',
  'https://xynolog.org/protocol/JobWorker.json':
    'specs/src/components/schemas/JobWorker.json',
  'https://xynolog.org/protocol/JobWorkerId.json':
    'specs/src/components/schemas/JobWorkerId.json',
  'https://xynolog.org/protocol/JobWorkersOfAccount.json':
    'specs/src/components/schemas/JobWorkersOfAccount.json',
  'https://xynolog.org/protocol/JobWorkersRecord.json':
    'specs/src/components/schemas/JobWorkersRecord.json',
  'https://xynolog.org/protocol/JobWorkersRequest.json':
    'specs/src/components/schemas/JobWorkersRequest.json',
  'https://xynolog.org/protocol/JobWorkersResult.json':
    'specs/src/components/schemas/JobWorkersResult.json',
  'https://xynolog.org/protocol/JobYield.json':
    'specs/src/components/schemas/JobYield.json',
  'https://xynolog.org/protocol/KbDescription.json':
    'specs/src/components/schemas/KbDescription.json',
  'https://xynolog.org/protocol/KbDid.json':
    'specs/src/components/schemas/KbDid.json',
  'https://xynolog.org/protocol/KbEndpoint.json':
    'specs/src/components/schemas/KbEndpoint.json',
  'https://xynolog.org/protocol/KbIdentity.json':
    'specs/src/components/schemas/KbIdentity.json',
  'https://xynolog.org/protocol/KbRead.json':
    'specs/src/components/schemas/KbRead.json',
  'https://xynolog.org/protocol/KbTarget.json':
    'specs/src/components/schemas/KbTarget.json',
  'https://xynolog.org/protocol/KnowledgeBase.json':
    'specs/src/components/schemas/KnowledgeBase.json',
  'https://xynolog.org/protocol/KnowledgeGraph.json':
    'specs/src/components/schemas/KnowledgeGraph.json',
  'https://xynolog.org/protocol/KnowledgeGraphViews.json':
    'specs/src/components/schemas/KnowledgeGraphViews.json',
  'https://xynolog.org/protocol/LimitRefusal.json':
    'specs/src/components/schemas/LimitRefusal.json',
  'https://xynolog.org/protocol/LinkingJobParams.json':
    'specs/src/components/schemas/LinkingJobParams.json',
  'https://xynolog.org/protocol/ListConversationsResponse.json':
    'specs/src/components/schemas/ListConversationsResponse.json',
  'https://xynolog.org/protocol/ListResourcesResponse.json':
    'specs/src/components/schemas/ListResourcesResponse.json',
  'https://xynolog.org/protocol/LocalEndpoint.json':
    'specs/src/components/schemas/LocalEndpoint.json',
  'https://xynolog.org/protocol/LogFormat.json':
    'specs/src/components/schemas/LogFormat.json',
  'https://xynolog.org/protocol/LogLevel.json':
    'specs/src/components/schemas/LogLevel.json',
  'https://xynolog.org/protocol/MadeAs.json':
    'specs/src/components/schemas/MadeAs.json',
  'https://xynolog.org/protocol/MarkArchiveCommand.json':
    'specs/src/components/schemas/MarkArchiveCommand.json',
  'https://xynolog.org/protocol/MarkCommitCommand.json':
    'specs/src/components/schemas/MarkCommitCommand.json',
  'https://xynolog.org/protocol/MarkCommitOk.json':
    'specs/src/components/schemas/MarkCommitOk.json',
  'https://xynolog.org/protocol/MarkCreateOk.json':
    'specs/src/components/schemas/MarkCreateOk.json',
  'https://xynolog.org/protocol/MarkCreateOkResponse.json':
    'specs/src/components/schemas/MarkCreateOkResponse.json',
  'https://xynolog.org/protocol/MarkCreateRequest.json':
    'specs/src/components/schemas/MarkCreateRequest.json',
  'https://xynolog.org/protocol/MarkDeleteCommand.json':
    'specs/src/components/schemas/MarkDeleteCommand.json',
  'https://xynolog.org/protocol/MarkDeleteOk.json':
    'specs/src/components/schemas/MarkDeleteOk.json',
  'https://xynolog.org/protocol/MarkJobDescription.json':
    'specs/src/components/schemas/MarkJobDescription.json',
  'https://xynolog.org/protocol/MarkJobDone.json':
    'specs/src/components/schemas/MarkJobDone.json',
  'https://xynolog.org/protocol/MarkJobFilter.json':
    'specs/src/components/schemas/MarkJobFilter.json',
  'https://xynolog.org/protocol/MarkJobParams.json':
    'specs/src/components/schemas/MarkJobParams.json',
  'https://xynolog.org/protocol/MarkJobResult.json':
    'specs/src/components/schemas/MarkJobResult.json',
  'https://xynolog.org/protocol/MarkNameConversationCommand.json':
    'specs/src/components/schemas/MarkNameConversationCommand.json',
  'https://xynolog.org/protocol/MarkRequestedEvent.json':
    'specs/src/components/schemas/MarkRequestedEvent.json',
  'https://xynolog.org/protocol/MarkSubmitEvent.json':
    'specs/src/components/schemas/MarkSubmitEvent.json',
  'https://xynolog.org/protocol/MarkUnarchiveCommand.json':
    'specs/src/components/schemas/MarkUnarchiveCommand.json',
  'https://xynolog.org/protocol/MarkUpdateBodyCommand.json':
    'specs/src/components/schemas/MarkUpdateBodyCommand.json',
  'https://xynolog.org/protocol/MarkUpdateEntityTypesCommand.json':
    'specs/src/components/schemas/MarkUpdateEntityTypesCommand.json',
  'https://xynolog.org/protocol/MatchResourcesRequest.json':
    'specs/src/components/schemas/MatchResourcesRequest.json',
  'https://xynolog.org/protocol/MatchResourcesResponse.json':
    'specs/src/components/schemas/MatchResourcesResponse.json',
  'https://xynolog.org/protocol/MatchResourcesResult.json':
    'specs/src/components/schemas/MatchResourcesResult.json',
  'https://xynolog.org/protocol/MatchSearchFailed.json':
    'specs/src/components/schemas/MatchSearchFailed.json',
  'https://xynolog.org/protocol/MatchSearchRequest.json':
    'specs/src/components/schemas/MatchSearchRequest.json',
  'https://xynolog.org/protocol/MatchSearchResult.json':
    'specs/src/components/schemas/MatchSearchResult.json',
  'https://xynolog.org/protocol/MediaTokenRequest.json':
    'specs/src/components/schemas/MediaTokenRequest.json',
  'https://xynolog.org/protocol/MediaTokenResponse.json':
    'specs/src/components/schemas/MediaTokenResponse.json',
  'https://xynolog.org/protocol/MessageUpload.json':
    'specs/src/components/schemas/MessageUpload.json',
  'https://xynolog.org/protocol/Motivation.json':
    'specs/src/components/schemas/Motivation.json',
  'https://xynolog.org/protocol/NewKnowledgeBase.json':
    'specs/src/components/schemas/NewKnowledgeBase.json',
  'https://xynolog.org/protocol/OcrConfidence.json':
    'specs/src/components/schemas/OcrConfidence.json',
  'https://xynolog.org/protocol/OneOrMoreAgents.json':
    'specs/src/components/schemas/OneOrMoreAgents.json',
  'https://xynolog.org/protocol/OneOrMoreStrings.json':
    'specs/src/components/schemas/OneOrMoreStrings.json',
  'https://xynolog.org/protocol/OneOrMoreUris.json':
    'specs/src/components/schemas/OneOrMoreUris.json',
  'https://xynolog.org/protocol/OriginLearned.json':
    'specs/src/components/schemas/OriginLearned.json',
  'https://xynolog.org/protocol/PageAnchoredText.json':
    'specs/src/components/schemas/PageAnchoredText.json',
  'https://xynolog.org/protocol/PageAnchoredTextDeclined.json':
    'specs/src/components/schemas/PageAnchoredTextDeclined.json',
  'https://xynolog.org/protocol/PageAnchoredTextExtracted.json':
    'specs/src/components/schemas/PageAnchoredTextExtracted.json',
  'https://xynolog.org/protocol/PdfClass.json':
    'specs/src/components/schemas/PdfClass.json',
  'https://xynolog.org/protocol/PdfTextItem.json':
    'specs/src/components/schemas/PdfTextItem.json',
  'https://xynolog.org/protocol/PersistedEventId.json':
    'specs/src/components/schemas/PersistedEventId.json',
  'https://xynolog.org/protocol/PrincipalDid.json':
    'specs/src/components/schemas/PrincipalDid.json',
  'https://xynolog.org/protocol/PrincipalProfileCommand.json':
    'specs/src/components/schemas/PrincipalProfileCommand.json',
  'https://xynolog.org/protocol/PrincipalProfiledPayload.json':
    'specs/src/components/schemas/PrincipalProfiledPayload.json',
  'https://xynolog.org/protocol/Profile.json':
    'specs/src/components/schemas/Profile.json',
  'https://xynolog.org/protocol/ProfilesProjection.json':
    'specs/src/components/schemas/ProfilesProjection.json',
  'https://xynolog.org/protocol/ProtectedResourceMetadata.json':
    'specs/src/components/schemas/ProtectedResourceMetadata.json',
  'https://xynolog.org/protocol/ReleasedJobAppend.json':
    'specs/src/components/schemas/ReleasedJobAppend.json',
  'https://xynolog.org/protocol/ReleasedJobSettleCommand.json':
    'specs/src/components/schemas/ReleasedJobSettleCommand.json',
  'https://xynolog.org/protocol/ReplyEventId.json':
    'specs/src/components/schemas/ReplyEventId.json',
  'https://xynolog.org/protocol/Representation.json':
    'specs/src/components/schemas/Representation.json',
  'https://xynolog.org/protocol/RepresentationAddedPayload.json':
    'specs/src/components/schemas/RepresentationAddedPayload.json',
  'https://xynolog.org/protocol/RepresentationFields.json':
    'specs/src/components/schemas/RepresentationFields.json',
  'https://xynolog.org/protocol/RepresentationNotAcceptable.json':
    'specs/src/components/schemas/RepresentationNotAcceptable.json',
  'https://xynolog.org/protocol/RepresentationNotFound.json':
    'specs/src/components/schemas/RepresentationNotFound.json',
  'https://xynolog.org/protocol/RepresentationRemovedPayload.json':
    'specs/src/components/schemas/RepresentationRemovedPayload.json',
  'https://xynolog.org/protocol/RepresentationUpload.json':
    'specs/src/components/schemas/RepresentationUpload.json',
  'https://xynolog.org/protocol/ResourceAnnotations.json':
    'specs/src/components/schemas/ResourceAnnotations.json',
  'https://xynolog.org/protocol/ResourceArchivedPayload.json':
    'specs/src/components/schemas/ResourceArchivedPayload.json',
  'https://xynolog.org/protocol/ResourceAtChecksum.json':
    'specs/src/components/schemas/ResourceAtChecksum.json',
  'https://xynolog.org/protocol/ResourceClonedPayload.json':
    'specs/src/components/schemas/ResourceClonedPayload.json',
  'https://xynolog.org/protocol/ResourceCreatedPayload.json':
    'specs/src/components/schemas/ResourceCreatedPayload.json',
  'https://xynolog.org/protocol/ResourceDescriptor.json':
    'specs/src/components/schemas/ResourceDescriptor.json',
  'https://xynolog.org/protocol/ResourceErrorEvent.json':
    'specs/src/components/schemas/ResourceErrorEvent.json',
  'https://xynolog.org/protocol/ResourceId.json':
    'specs/src/components/schemas/ResourceId.json',
  'https://xynolog.org/protocol/ResourceMade.json':
    'specs/src/components/schemas/ResourceMade.json',
  'https://xynolog.org/protocol/ResourceMovedPayload.json':
    'specs/src/components/schemas/ResourceMovedPayload.json',
  'https://xynolog.org/protocol/ResourceOrigin.json':
    'specs/src/components/schemas/ResourceOrigin.json',
  'https://xynolog.org/protocol/ResourceUnarchivedPayload.json':
    'specs/src/components/schemas/ResourceUnarchivedPayload.json',
  'https://xynolog.org/protocol/ResourceUpdatedPayload.json':
    'specs/src/components/schemas/ResourceUpdatedPayload.json',
  'https://xynolog.org/protocol/ResourceUpload.json':
    'specs/src/components/schemas/ResourceUpload.json',
  'https://xynolog.org/protocol/ResourceView.json':
    'specs/src/components/schemas/ResourceView.json',
  'https://xynolog.org/protocol/RunEnd.json':
    'specs/src/components/schemas/RunEnd.json',
  'https://xynolog.org/protocol/RunEndedPayload.json':
    'specs/src/components/schemas/RunEndedPayload.json',
  'https://xynolog.org/protocol/RunId.json':
    'specs/src/components/schemas/RunId.json',
  'https://xynolog.org/protocol/RunStartedPayload.json':
    'specs/src/components/schemas/RunStartedPayload.json',
  'https://xynolog.org/protocol/ScoredResource.json':
    'specs/src/components/schemas/ScoredResource.json',
  'https://xynolog.org/protocol/Selector.json':
    'specs/src/components/schemas/Selector.json',
  'https://xynolog.org/protocol/SemanticMatch.json':
    'specs/src/components/schemas/SemanticMatch.json',
  'https://xynolog.org/protocol/ServiceAddress.json':
    'specs/src/components/schemas/ServiceAddress.json',
  'https://xynolog.org/protocol/ServiceIdentity.json':
    'specs/src/components/schemas/ServiceIdentity.json',
  'https://xynolog.org/protocol/SessionJoinedEvent.json':
    'specs/src/components/schemas/SessionJoinedEvent.json',
  'https://xynolog.org/protocol/SessionLeftEvent.json':
    'specs/src/components/schemas/SessionLeftEvent.json',
  'https://xynolog.org/protocol/SettingsHoverDelayChangedEvent.json':
    'specs/src/components/schemas/SettingsHoverDelayChangedEvent.json',
  'https://xynolog.org/protocol/SettingsLocaleChangedEvent.json':
    'specs/src/components/schemas/SettingsLocaleChangedEvent.json',
  'https://xynolog.org/protocol/SettingsThemeChangedEvent.json':
    'specs/src/components/schemas/SettingsThemeChangedEvent.json',
  'https://xynolog.org/protocol/SmeltSettled.json':
    'specs/src/components/schemas/SmeltSettled.json',
  'https://xynolog.org/protocol/SpecificResource.json':
    'specs/src/components/schemas/SpecificResource.json',
  'https://xynolog.org/protocol/StatusResponse.json':
    'specs/src/components/schemas/StatusResponse.json',
  'https://xynolog.org/protocol/StorageUriEntry.json':
    'specs/src/components/schemas/StorageUriEntry.json',
  'https://xynolog.org/protocol/StoredEventResponse.json':
    'specs/src/components/schemas/StoredEventResponse.json',
  'https://xynolog.org/protocol/SupportedMediaType.json':
    'specs/src/components/schemas/SupportedMediaType.json',
  'https://xynolog.org/protocol/SvgSelector.json':
    'specs/src/components/schemas/SvgSelector.json',
  'https://xynolog.org/protocol/TagCategory.json':
    'specs/src/components/schemas/TagCategory.json',
  'https://xynolog.org/protocol/TagSchema.json':
    'specs/src/components/schemas/TagSchema.json',
  'https://xynolog.org/protocol/TagSchemaAddedPayload.json':
    'specs/src/components/schemas/TagSchemaAddedPayload.json',
  'https://xynolog.org/protocol/TagSchemasProjection.json':
    'specs/src/components/schemas/TagSchemasProjection.json',
  'https://xynolog.org/protocol/TaggingJobParams.json':
    'specs/src/components/schemas/TaggingJobParams.json',
  'https://xynolog.org/protocol/TextPositionSelector.json':
    'specs/src/components/schemas/TextPositionSelector.json',
  'https://xynolog.org/protocol/TextQuoteSelector.json':
    'specs/src/components/schemas/TextQuoteSelector.json',
  'https://xynolog.org/protocol/TextualBody.json':
    'specs/src/components/schemas/TextualBody.json',
  'https://xynolog.org/protocol/ToolArgument.json':
    'specs/src/components/schemas/ToolArgument.json',
  'https://xynolog.org/protocol/ToolArguments.json':
    'specs/src/components/schemas/ToolArguments.json',
  'https://xynolog.org/protocol/ToolCall.json':
    'specs/src/components/schemas/ToolCall.json',
  'https://xynolog.org/protocol/ToolCallMade.json':
    'specs/src/components/schemas/ToolCallMade.json',
  'https://xynolog.org/protocol/ToolCallOutcome.json':
    'specs/src/components/schemas/ToolCallOutcome.json',
  'https://xynolog.org/protocol/ToolCallResult.json':
    'specs/src/components/schemas/ToolCallResult.json',
  'https://xynolog.org/protocol/ToolCallsMade.json':
    'specs/src/components/schemas/ToolCallsMade.json',
  'https://xynolog.org/protocol/ToolReturnedPayload.json':
    'specs/src/components/schemas/ToolReturnedPayload.json',
  'https://xynolog.org/protocol/ToolsCalledPayload.json':
    'specs/src/components/schemas/ToolsCalledPayload.json',
  'https://xynolog.org/protocol/TurnAddedPayload.json':
    'specs/src/components/schemas/TurnAddedPayload.json',
  'https://xynolog.org/protocol/TurnId.json':
    'specs/src/components/schemas/TurnId.json',
  'https://xynolog.org/protocol/UnitCursor.json':
    'specs/src/components/schemas/UnitCursor.json',
  'https://xynolog.org/protocol/UpdateAnnotationBodyRequest.json':
    'specs/src/components/schemas/UpdateAnnotationBodyRequest.json',
  'https://xynolog.org/protocol/UserId.json':
    'specs/src/components/schemas/UserId.json',
  'https://xynolog.org/protocol/UserResponse.json':
    'specs/src/components/schemas/UserResponse.json',
  'https://xynolog.org/protocol/WeaveApplied.json':
    'specs/src/components/schemas/WeaveApplied.json',
  'https://xynolog.org/protocol/WeaveRebuildCommand.json':
    'specs/src/components/schemas/WeaveRebuildCommand.json',
  'https://xynolog.org/protocol/YieldAddTurnCommand.json':
    'specs/src/components/schemas/YieldAddTurnCommand.json',
  'https://xynolog.org/protocol/YieldCloneCreateCommand.json':
    'specs/src/components/schemas/YieldCloneCreateCommand.json',
  'https://xynolog.org/protocol/YieldCloneCreated.json':
    'specs/src/components/schemas/YieldCloneCreated.json',
  'https://xynolog.org/protocol/YieldClonePersistCommand.json':
    'specs/src/components/schemas/YieldClonePersistCommand.json',
  'https://xynolog.org/protocol/YieldClonePersistOk.json':
    'specs/src/components/schemas/YieldClonePersistOk.json',
  'https://xynolog.org/protocol/YieldCloneResourceRequest.json':
    'specs/src/components/schemas/YieldCloneResourceRequest.json',
  'https://xynolog.org/protocol/YieldCloneTokenRequest.json':
    'specs/src/components/schemas/YieldCloneTokenRequest.json',
  'https://xynolog.org/protocol/YieldCreateCommand.json':
    'specs/src/components/schemas/YieldCreateCommand.json',
  'https://xynolog.org/protocol/YieldCreateOk.json':
    'specs/src/components/schemas/YieldCreateOk.json',
  'https://xynolog.org/protocol/YieldJobDescription.json':
    'specs/src/components/schemas/YieldJobDescription.json',
  'https://xynolog.org/protocol/YieldJobDone.json':
    'specs/src/components/schemas/YieldJobDone.json',
  'https://xynolog.org/protocol/YieldJobFilter.json':
    'specs/src/components/schemas/YieldJobFilter.json',
  'https://xynolog.org/protocol/YieldJobParams.json':
    'specs/src/components/schemas/YieldJobParams.json',
  'https://xynolog.org/protocol/YieldJobRequest.json':
    'specs/src/components/schemas/YieldJobRequest.json',
  'https://xynolog.org/protocol/YieldJobResult.json':
    'specs/src/components/schemas/YieldJobResult.json',
  'https://xynolog.org/protocol/YieldUpdateCommand.json':
    'specs/src/components/schemas/YieldUpdateCommand.json',
  'https://xynolog.org/protocol/YieldUpdateOk.json':
    'specs/src/components/schemas/YieldUpdateOk.json',
  'https://xynolog.org/protocol/YieldedResource.json':
    'specs/src/components/schemas/YieldedResource.json',
  'https://xynolog.org/protocol/ConformanceBusFetch.json':
    'specs/src/conformance/ConformanceBusFetch.json',
  'https://xynolog.org/protocol/ConformanceCase.json':
    'specs/src/conformance/ConformanceCase.json',
  'https://xynolog.org/protocol/ConformanceDriverLine.json':
    'specs/src/conformance/ConformanceDriverLine.json',
  'https://xynolog.org/protocol/ConformanceFailure.json':
    'specs/src/conformance/ConformanceFailure.json',
  'https://xynolog.org/protocol/ConformanceHeldJob.json':
    'specs/src/conformance/ConformanceHeldJob.json',
  'https://xynolog.org/protocol/ConformanceHttpFetch.json':
    'specs/src/conformance/ConformanceHttpFetch.json',
  'https://xynolog.org/protocol/ConformanceImplementations.json':
    'specs/src/conformance/ConformanceImplementations.json',
  'https://xynolog.org/protocol/ConformanceStep.json':
    'specs/src/conformance/ConformanceStep.json',
  'https://xynolog.org/protocol/AboutParams.json':
    'specs/src/control/AboutParams.json',
  'https://xynolog.org/protocol/AboutResult.json':
    'specs/src/control/AboutResult.json',
  'https://xynolog.org/protocol/ApiVersion.json':
    'specs/src/control/ApiVersion.json',
  'https://xynolog.org/protocol/AuthLoginParams.json':
    'specs/src/control/AuthLoginParams.json',
  'https://xynolog.org/protocol/AuthLoginResult.json':
    'specs/src/control/AuthLoginResult.json',
  'https://xynolog.org/protocol/AuthLogoutParams.json':
    'specs/src/control/AuthLogoutParams.json',
  'https://xynolog.org/protocol/AuthLogoutResult.json':
    'specs/src/control/AuthLogoutResult.json',
  'https://xynolog.org/protocol/Cancelled.json':
    'specs/src/control/Cancelled.json',
  'https://xynolog.org/protocol/CodespaceRoot.json':
    'specs/src/control/CodespaceRoot.json',
  'https://xynolog.org/protocol/ControlCli.json':
    'specs/src/control/ControlCli.json',
  'https://xynolog.org/protocol/ControlLeanSequenceCases.json':
    'specs/src/control/ControlLeanSequenceCases.json',
  'https://xynolog.org/protocol/ControlMethods.json':
    'specs/src/control/ControlMethods.json',
  'https://xynolog.org/protocol/ControlRequestCases.json':
    'specs/src/control/ControlRequestCases.json',
  'https://xynolog.org/protocol/ControlRpcCodes.json':
    'specs/src/control/ControlRpcCodes.json',
  'https://xynolog.org/protocol/ControlSender.json':
    'specs/src/control/ControlSender.json',
  'https://xynolog.org/protocol/ControlSequenceCases.json':
    'specs/src/control/ControlSequenceCases.json',
  'https://xynolog.org/protocol/ControlServiceGroups.json':
    'specs/src/control/ControlServiceGroups.json',
  'https://xynolog.org/protocol/DiscoveredKB.json':
    'specs/src/control/DiscoveredKB.json',
  'https://xynolog.org/protocol/ErrorData.json':
    'specs/src/control/ErrorData.json',
  'https://xynolog.org/protocol/FieldFault.json':
    'specs/src/control/FieldFault.json',
  'https://xynolog.org/protocol/IdentityUser.json':
    'specs/src/control/IdentityUser.json',
  'https://xynolog.org/protocol/IdentityUseraddParams.json':
    'specs/src/control/IdentityUseraddParams.json',
  'https://xynolog.org/protocol/IdentityUseraddResult.json':
    'specs/src/control/IdentityUseraddResult.json',
  'https://xynolog.org/protocol/IdentityUsersListParams.json':
    'specs/src/control/IdentityUsersListParams.json',
  'https://xynolog.org/protocol/IdentityUsersListResult.json':
    'specs/src/control/IdentityUsersListResult.json',
  'https://xynolog.org/protocol/IdentityWorker.json':
    'specs/src/control/IdentityWorker.json',
  'https://xynolog.org/protocol/IdentityWorkersGrantParams.json':
    'specs/src/control/IdentityWorkersGrantParams.json',
  'https://xynolog.org/protocol/IdentityWorkersGrantResult.json':
    'specs/src/control/IdentityWorkersGrantResult.json',
  'https://xynolog.org/protocol/IdentityWorkersListParams.json':
    'specs/src/control/IdentityWorkersListParams.json',
  'https://xynolog.org/protocol/IdentityWorkersListResult.json':
    'specs/src/control/IdentityWorkersListResult.json',
  'https://xynolog.org/protocol/IdentityWorkersRevokeParams.json':
    'specs/src/control/IdentityWorkersRevokeParams.json',
  'https://xynolog.org/protocol/KbPlacement.json':
    'specs/src/control/KbPlacement.json',
  'https://xynolog.org/protocol/KnowledgeBaseStatus.json':
    'specs/src/control/KnowledgeBaseStatus.json',
  'https://xynolog.org/protocol/LocalRoot.json':
    'specs/src/control/LocalRoot.json',
  'https://xynolog.org/protocol/LocalTarget.json':
    'specs/src/control/LocalTarget.json',
  'https://xynolog.org/protocol/LogRecord.json':
    'specs/src/control/LogRecord.json',
  'https://xynolog.org/protocol/LogsFollowParams.json':
    'specs/src/control/LogsFollowParams.json',
  'https://xynolog.org/protocol/LogsFollowResult.json':
    'specs/src/control/LogsFollowResult.json',
  'https://xynolog.org/protocol/MachineWorker.json':
    'specs/src/control/MachineWorker.json',
  'https://xynolog.org/protocol/OutputStream.json':
    'specs/src/control/OutputStream.json',
  'https://xynolog.org/protocol/Progress.json':
    'specs/src/control/Progress.json',
  'https://xynolog.org/protocol/RequestId.json':
    'specs/src/control/RequestId.json',
  'https://xynolog.org/protocol/Root.json': 'specs/src/control/Root.json',
  'https://xynolog.org/protocol/RootsForgetParams.json':
    'specs/src/control/RootsForgetParams.json',
  'https://xynolog.org/protocol/RootsForgetResult.json':
    'specs/src/control/RootsForgetResult.json',
  'https://xynolog.org/protocol/RootsInitParams.json':
    'specs/src/control/RootsInitParams.json',
  'https://xynolog.org/protocol/RootsInitResult.json':
    'specs/src/control/RootsInitResult.json',
  'https://xynolog.org/protocol/RootsListParams.json':
    'specs/src/control/RootsListParams.json',
  'https://xynolog.org/protocol/RootsListResult.json':
    'specs/src/control/RootsListResult.json',
  'https://xynolog.org/protocol/RunInstance.json':
    'specs/src/control/RunInstance.json',
  'https://xynolog.org/protocol/RunService.json':
    'specs/src/control/RunService.json',
  'https://xynolog.org/protocol/Runtime.json': 'specs/src/control/Runtime.json',
  'https://xynolog.org/protocol/RuntimeStartParams.json':
    'specs/src/control/RuntimeStartParams.json',
  'https://xynolog.org/protocol/RuntimeStartResult.json':
    'specs/src/control/RuntimeStartResult.json',
  'https://xynolog.org/protocol/RuntimeState.json':
    'specs/src/control/RuntimeState.json',
  'https://xynolog.org/protocol/RuntimeVerdict.json':
    'specs/src/control/RuntimeVerdict.json',
  'https://xynolog.org/protocol/RuntimesStatusParams.json':
    'specs/src/control/RuntimesStatusParams.json',
  'https://xynolog.org/protocol/RuntimesStatusResult.json':
    'specs/src/control/RuntimesStatusResult.json',
  'https://xynolog.org/protocol/ServiceContainer.json':
    'specs/src/control/ServiceContainer.json',
  'https://xynolog.org/protocol/ServiceGroup.json':
    'specs/src/control/ServiceGroup.json',
  'https://xynolog.org/protocol/ServiceHostParams.json':
    'specs/src/control/ServiceHostParams.json',
  'https://xynolog.org/protocol/ServiceHostResult.json':
    'specs/src/control/ServiceHostResult.json',
  'https://xynolog.org/protocol/ServiceOutput.json':
    'specs/src/control/ServiceOutput.json',
  'https://xynolog.org/protocol/ServiceRole.json':
    'specs/src/control/ServiceRole.json',
  'https://xynolog.org/protocol/ServiceRunParams.json':
    'specs/src/control/ServiceRunParams.json',
  'https://xynolog.org/protocol/ServiceRunResult.json':
    'specs/src/control/ServiceRunResult.json',
  'https://xynolog.org/protocol/ServiceSignalParams.json':
    'specs/src/control/ServiceSignalParams.json',
  'https://xynolog.org/protocol/ServiceSignalResult.json':
    'specs/src/control/ServiceSignalResult.json',
  'https://xynolog.org/protocol/ServiceStarted.json':
    'specs/src/control/ServiceStarted.json',
  'https://xynolog.org/protocol/ServiceStatus.json':
    'specs/src/control/ServiceStatus.json',
  'https://xynolog.org/protocol/Session.json': 'specs/src/control/Session.json',
  'https://xynolog.org/protocol/Setting.json': 'specs/src/control/Setting.json',
  'https://xynolog.org/protocol/SettingLine.json':
    'specs/src/control/SettingLine.json',
  'https://xynolog.org/protocol/SettingsGetParams.json':
    'specs/src/control/SettingsGetParams.json',
  'https://xynolog.org/protocol/SettingsListParams.json':
    'specs/src/control/SettingsListParams.json',
  'https://xynolog.org/protocol/SettingsListResult.json':
    'specs/src/control/SettingsListResult.json',
  'https://xynolog.org/protocol/SettingsPathParams.json':
    'specs/src/control/SettingsPathParams.json',
  'https://xynolog.org/protocol/SettingsPathResult.json':
    'specs/src/control/SettingsPathResult.json',
  'https://xynolog.org/protocol/SettingsSetParams.json':
    'specs/src/control/SettingsSetParams.json',
  'https://xynolog.org/protocol/SettingsUnsetParams.json':
    'specs/src/control/SettingsUnsetParams.json',
  'https://xynolog.org/protocol/StackStartParams.json':
    'specs/src/control/StackStartParams.json',
  'https://xynolog.org/protocol/StackStartResult.json':
    'specs/src/control/StackStartResult.json',
  'https://xynolog.org/protocol/StackStopParams.json':
    'specs/src/control/StackStopParams.json',
  'https://xynolog.org/protocol/StackStopResult.json':
    'specs/src/control/StackStopResult.json',
  'https://xynolog.org/protocol/StatusSnapshotParams.json':
    'specs/src/control/StatusSnapshotParams.json',
  'https://xynolog.org/protocol/StatusSnapshotResult.json':
    'specs/src/control/StatusSnapshotResult.json',
  'https://xynolog.org/protocol/Target.json': 'specs/src/control/Target.json',
  'https://xynolog.org/protocol/UserAction.json':
    'specs/src/control/UserAction.json',
  'https://xynolog.org/protocol/WorkerKnowledgeBase.json':
    'specs/src/control/WorkerKnowledgeBase.json',
  'https://xynolog.org/protocol/WorkersAddParams.json':
    'specs/src/control/WorkersAddParams.json',
  'https://xynolog.org/protocol/WorkersGiveParams.json':
    'specs/src/control/WorkersGiveParams.json',
  'https://xynolog.org/protocol/WorkersListParams.json':
    'specs/src/control/WorkersListParams.json',
  'https://xynolog.org/protocol/WorkersListResult.json':
    'specs/src/control/WorkersListResult.json',
  'https://xynolog.org/protocol/WorkersRemoveParams.json':
    'specs/src/control/WorkersRemoveParams.json',
  'https://xynolog.org/protocol/WorkersWithdrawParams.json':
    'specs/src/control/WorkersWithdrawParams.json',
  'https://xynolog.org/protocol/WorkloadStatus.json':
    'specs/src/control/WorkloadStatus.json',
  'https://xynolog.org/protocol/DispatcherConfig.json':
    'specs/src/dispatcher/DispatcherConfig.json',
  'https://xynolog.org/protocol/DispatcherHealth.json':
    'specs/src/dispatcher/DispatcherHealth.json',
  'https://xynolog.org/protocol/DispatcherMessages.json':
    'specs/src/dispatcher/DispatcherMessages.json',
  'https://xynolog.org/protocol/EmbeddingConfig.json':
    'specs/src/embedding/EmbeddingConfig.json',
  'https://xynolog.org/protocol/EmbeddingRequests.json':
    'specs/src/embedding/EmbeddingRequests.json',
  'https://xynolog.org/protocol/OllamaEmbeddingConfig.json':
    'specs/src/embedding/OllamaEmbeddingConfig.json',
  'https://xynolog.org/protocol/VoyageEmbeddingConfig.json':
    'specs/src/embedding/VoyageEmbeddingConfig.json',
  'https://xynolog.org/protocol/ErrorsCodes.json':
    'specs/src/errors/ErrorsCodes.json',
  'https://xynolog.org/protocol/FollowerFollowCases.json':
    'specs/src/follower/FollowerFollowCases.json',
  'https://xynolog.org/protocol/FollowerFollowing.json':
    'specs/src/follower/FollowerFollowing.json',
  'https://xynolog.org/protocol/GatewayConfig.json':
    'specs/src/gateway/GatewayConfig.json',
  'https://xynolog.org/protocol/GatewayMediaToken.json':
    'specs/src/gateway/GatewayMediaToken.json',
  'https://xynolog.org/protocol/GatewayMessages.json':
    'specs/src/gateway/GatewayMessages.json',
  'https://xynolog.org/protocol/GatewayResponseHeaders.json':
    'specs/src/gateway/GatewayResponseHeaders.json',
  'https://xynolog.org/protocol/GraphCodecCases.json':
    'specs/src/graph/GraphCodecCases.json',
  'https://xynolog.org/protocol/GraphConfig.json':
    'specs/src/graph/GraphConfig.json',
  'https://xynolog.org/protocol/GraphDatabaseCases.json':
    'specs/src/graph/GraphDatabaseCases.json',
  'https://xynolog.org/protocol/GraphSchema.json':
    'specs/src/graph/GraphSchema.json',
  'https://xynolog.org/protocol/GraphStoreCases.json':
    'specs/src/graph/GraphStoreCases.json',
  'https://xynolog.org/protocol/JanusGraphConfig.json':
    'specs/src/graph/JanusGraphConfig.json',
  'https://xynolog.org/protocol/MemoryGraphConfig.json':
    'specs/src/graph/MemoryGraphConfig.json',
  'https://xynolog.org/protocol/Neo4jGraphConfig.json':
    'specs/src/graph/Neo4jGraphConfig.json',
  'https://xynolog.org/protocol/Neo4jUri.json': 'specs/src/graph/Neo4jUri.json',
  'https://xynolog.org/protocol/IdentifiersKinds.json':
    'specs/src/identifiers/IdentifiersKinds.json',
  'https://xynolog.org/protocol/IdentifiersLinkCases.json':
    'specs/src/identifiers/IdentifiersLinkCases.json',
  'https://xynolog.org/protocol/InferenceDriverCases.json':
    'specs/src/inference/InferenceDriverCases.json',
  'https://xynolog.org/protocol/InferenceProviderKeys.json':
    'specs/src/inference/InferenceProviderKeys.json',
  'https://xynolog.org/protocol/JobsBudgets.json':
    'specs/src/jobs/JobsBudgets.json',
  'https://xynolog.org/protocol/JobsFilterCases.json':
    'specs/src/jobs/JobsFilterCases.json',
  'https://xynolog.org/protocol/JobsIdCases.json':
    'specs/src/jobs/JobsIdCases.json',
  'https://xynolog.org/protocol/JobsRetryCases.json':
    'specs/src/jobs/JobsRetryCases.json',
  'https://xynolog.org/protocol/JobsStorage.json':
    'specs/src/jobs/JobsStorage.json',
  'https://xynolog.org/protocol/JobsTurnCases.json':
    'specs/src/jobs/JobsTurnCases.json',
  'https://xynolog.org/protocol/JsonBinaryCases.json':
    'specs/src/json/JsonBinaryCases.json',
  'https://xynolog.org/protocol/JsonNumberCases.json':
    'specs/src/json/JsonNumberCases.json',
  'https://xynolog.org/protocol/KbIdentityCases.json':
    'specs/src/kb-identity/KbIdentityCases.json',
  'https://xynolog.org/protocol/ProjectConfig.json':
    'specs/src/kb-identity/ProjectConfig.json',
  'https://xynolog.org/protocol/LibrarianAnswerFormats.json':
    'specs/src/librarian/LibrarianAnswerFormats.json',
  'https://xynolog.org/protocol/LibrarianConfig.json':
    'specs/src/librarian/LibrarianConfig.json',
  'https://xynolog.org/protocol/LibrarianDeriveViewsCases.json':
    'specs/src/librarian/LibrarianDeriveViewsCases.json',
  'https://xynolog.org/protocol/LibrarianEngineConfig.json':
    'specs/src/librarian/LibrarianEngineConfig.json',
  'https://xynolog.org/protocol/LibrarianFollowed.json':
    'specs/src/librarian/LibrarianFollowed.json',
  'https://xynolog.org/protocol/LibrarianHealth.json':
    'specs/src/librarian/LibrarianHealth.json',
  'https://xynolog.org/protocol/LibrarianKnowledgeGraphCases.json':
    'specs/src/librarian/LibrarianKnowledgeGraphCases.json',
  'https://xynolog.org/protocol/LibrarianMessages.json':
    'specs/src/librarian/LibrarianMessages.json',
  'https://xynolog.org/protocol/LibrarianModelAsked.json':
    'specs/src/librarian/LibrarianModelAsked.json',
  'https://xynolog.org/protocol/LibrarianPlaces.json':
    'specs/src/librarian/LibrarianPlaces.json',
  'https://xynolog.org/protocol/LibrarianPromptCases.json':
    'specs/src/librarian/LibrarianPromptCases.json',
  'https://xynolog.org/protocol/LibrarianReplyCases.json':
    'specs/src/librarian/LibrarianReplyCases.json',
  'https://xynolog.org/protocol/LibrarianScoreCases.json':
    'specs/src/librarian/LibrarianScoreCases.json',
  'https://xynolog.org/protocol/LibrarianSearchCases.json':
    'specs/src/librarian/LibrarianSearchCases.json',
  'https://xynolog.org/protocol/LibrarianStoreAsked.json':
    'specs/src/librarian/LibrarianStoreAsked.json',
  'https://xynolog.org/protocol/LibrarianWindowCases.json':
    'specs/src/librarian/LibrarianWindowCases.json',
  'https://xynolog.org/protocol/LibrarianPromptScore.json':
    'specs/src/librarian/elements/LibrarianPromptScore.json',
  'https://xynolog.org/protocol/LibrarianPromptSuggestion.json':
    'specs/src/librarian/elements/LibrarianPromptSuggestion.json',
  'https://xynolog.org/protocol/LocalesRegistry.json':
    'specs/src/locales/LocalesRegistry.json',
  'https://xynolog.org/protocol/LocalesTagCases.json':
    'specs/src/locales/LocalesTagCases.json',
  'https://xynolog.org/protocol/McpTools.json': 'specs/src/mcp/McpTools.json',
  'https://xynolog.org/protocol/MediaTypesCases.json':
    'specs/src/media-types/MediaTypesCases.json',
  'https://xynolog.org/protocol/MediaTypesRegistry.json':
    'specs/src/media-types/MediaTypesRegistry.json',
  'https://xynolog.org/protocol/PrincipalsCases.json':
    'specs/src/principals/PrincipalsCases.json',
  'https://xynolog.org/protocol/PrincipalsKindCases.json':
    'specs/src/principals/PrincipalsKindCases.json',
  'https://xynolog.org/protocol/PrincipalsNamingCases.json':
    'specs/src/principals/PrincipalsNamingCases.json',
  'https://xynolog.org/protocol/PrincipalsRoles.json':
    'specs/src/principals/PrincipalsRoles.json',
  'https://xynolog.org/protocol/ResourcesReaderCases.json':
    'specs/src/resources/ResourcesReaderCases.json',
  'https://xynolog.org/protocol/RetryCases.json':
    'specs/src/retry/RetryCases.json',
  'https://xynolog.org/protocol/RetryRules.json':
    'specs/src/retry/RetryRules.json',
  'https://xynolog.org/protocol/SdkTelemetryTelemetry.json':
    'specs/src/sdk-telemetry/SdkTelemetryTelemetry.json',
  'https://xynolog.org/protocol/ServiceEnvironmentBootRefusals.json':
    'specs/src/service-environment/ServiceEnvironmentBootRefusals.json',
  'https://xynolog.org/protocol/ServiceEnvironmentVariables.json':
    'specs/src/service-environment/ServiceEnvironmentVariables.json',
  'https://xynolog.org/protocol/ServiceTelemetryLogLines.json':
    'specs/src/service-telemetry/ServiceTelemetryLogLines.json',
  'https://xynolog.org/protocol/ServiceTelemetryMessages.json':
    'specs/src/service-telemetry/ServiceTelemetryMessages.json',
  'https://xynolog.org/protocol/ServiceTelemetryTelemetry.json':
    'specs/src/service-telemetry/ServiceTelemetryTelemetry.json',
  'https://xynolog.org/protocol/ClientSecretForm.json':
    'specs/src/session/ClientSecretForm.json',
  'https://xynolog.org/protocol/OpenResource.json':
    'specs/src/session/OpenResource.json',
  'https://xynolog.org/protocol/SessionCacheCases.json':
    'specs/src/session/SessionCacheCases.json',
  'https://xynolog.org/protocol/SessionCases.json':
    'specs/src/session/SessionCases.json',
  'https://xynolog.org/protocol/SessionClientAssertionCases.json':
    'specs/src/session/SessionClientAssertionCases.json',
  'https://xynolog.org/protocol/SessionEndReason.json':
    'specs/src/session/SessionEndReason.json',
  'https://xynolog.org/protocol/SessionGatewayUrlCases.json':
    'specs/src/session/SessionGatewayUrlCases.json',
  'https://xynolog.org/protocol/SessionOauth.json':
    'specs/src/session/SessionOauth.json',
  'https://xynolog.org/protocol/SessionOpenResourceCases.json':
    'specs/src/session/SessionOpenResourceCases.json',
  'https://xynolog.org/protocol/SessionPersistedCases.json':
    'specs/src/session/SessionPersistedCases.json',
  'https://xynolog.org/protocol/SessionRegistryCases.json':
    'specs/src/session/SessionRegistryCases.json',
  'https://xynolog.org/protocol/SessionRegistryErrorsCases.json':
    'specs/src/session/SessionRegistryErrorsCases.json',
  'https://xynolog.org/protocol/SessionStored.json':
    'specs/src/session/SessionStored.json',
  'https://xynolog.org/protocol/StoredSession.json':
    'specs/src/session/StoredSession.json',
  'https://xynolog.org/protocol/SignIn.json':
    'specs/src/sign-in-store/SignIn.json',
  'https://xynolog.org/protocol/SignInStoreCases.json':
    'specs/src/sign-in-store/SignInStoreCases.json',
  'https://xynolog.org/protocol/SignInStoreNames.json':
    'specs/src/sign-in-store/SignInStoreNames.json',
  'https://xynolog.org/protocol/SignInStoreOwnerOnly.json':
    'specs/src/sign-in-store/SignInStoreOwnerOnly.json',
  'https://xynolog.org/protocol/System.json':
    'specs/src/sign-in-store/System.json',
  'https://xynolog.org/protocol/SmelterApplied.json':
    'specs/src/smelter/SmelterApplied.json',
  'https://xynolog.org/protocol/SmelterChunking.json':
    'specs/src/smelter/SmelterChunking.json',
  'https://xynolog.org/protocol/SmelterConfig.json':
    'specs/src/smelter/SmelterConfig.json',
  'https://xynolog.org/protocol/SmelterHealth.json':
    'specs/src/smelter/SmelterHealth.json',
  'https://xynolog.org/protocol/SmelterMessages.json':
    'specs/src/smelter/SmelterMessages.json',
  'https://xynolog.org/protocol/SmelterReconcileCases.json':
    'specs/src/smelter/SmelterReconcileCases.json',
  'https://xynolog.org/protocol/SmelterReconcileSummary.json':
    'specs/src/smelter/SmelterReconcileSummary.json',
  'https://xynolog.org/protocol/HostPort.json': 'specs/src/stack/HostPort.json',
  'https://xynolog.org/protocol/Image.json': 'specs/src/stack/Image.json',
  'https://xynolog.org/protocol/Inference.json':
    'specs/src/stack/Inference.json',
  'https://xynolog.org/protocol/Issuer.json': 'specs/src/stack/Issuer.json',
  'https://xynolog.org/protocol/JobEngines.json':
    'specs/src/stack/JobEngines.json',
  'https://xynolog.org/protocol/KnowledgeIndex.json':
    'specs/src/stack/KnowledgeIndex.json',
  'https://xynolog.org/protocol/MemoryLimit.json':
    'specs/src/stack/MemoryLimit.json',
  'https://xynolog.org/protocol/Metadata.json': 'specs/src/stack/Metadata.json',
  'https://xynolog.org/protocol/Provider.json': 'specs/src/stack/Provider.json',
  'https://xynolog.org/protocol/Resources.json':
    'specs/src/stack/Resources.json',
  'https://xynolog.org/protocol/Runner.json': 'specs/src/stack/Runner.json',
  'https://xynolog.org/protocol/SecretRef.json':
    'specs/src/stack/SecretRef.json',
  'https://xynolog.org/protocol/StackApiVersion.json':
    'specs/src/stack/StackApiVersion.json',
  'https://xynolog.org/protocol/StackCases.json':
    'specs/src/stack/StackCases.json',
  'https://xynolog.org/protocol/StackKnowledgeBase.json':
    'specs/src/stack/StackKnowledgeBase.json',
  'https://xynolog.org/protocol/VectorStore.json':
    'specs/src/stack/VectorStore.json',
  'https://xynolog.org/protocol/WorkerName.json':
    'specs/src/stack/WorkerName.json',
  'https://xynolog.org/protocol/WorkerPool.json':
    'specs/src/stack/WorkerPool.json',
  'https://xynolog.org/protocol/StewardFollowed.json':
    'specs/src/steward/StewardFollowed.json',
  'https://xynolog.org/protocol/StewardIdCases.json':
    'specs/src/steward/StewardIdCases.json',
  'https://xynolog.org/protocol/StewardLookCases.json':
    'specs/src/steward/StewardLookCases.json',
  'https://xynolog.org/protocol/StewardPauseCases.json':
    'specs/src/steward/StewardPauseCases.json',
  'https://xynolog.org/protocol/StewardRuleCases.json':
    'specs/src/steward/StewardRuleCases.json',
  'https://xynolog.org/protocol/StewardRulePart.json':
    'specs/src/steward/StewardRulePart.json',
  'https://xynolog.org/protocol/StewardRules.json':
    'specs/src/steward/StewardRules.json',
  'https://xynolog.org/protocol/StewardWords.json':
    'specs/src/steward/StewardWords.json',
  'https://xynolog.org/protocol/TextAnchoredTextCases.json':
    'specs/src/text/TextAnchoredTextCases.json',
  'https://xynolog.org/protocol/TextChunkCases.json':
    'specs/src/text/TextChunkCases.json',
  'https://xynolog.org/protocol/TextDecodeCases.json':
    'specs/src/text/TextDecodeCases.json',
  'https://xynolog.org/protocol/TextEncodingCases.json':
    'specs/src/text/TextEncodingCases.json',
  'https://xynolog.org/protocol/TextOffsetCases.json':
    'specs/src/text/TextOffsetCases.json',
  'https://xynolog.org/protocol/TextUnpackCases.json':
    'specs/src/text/TextUnpackCases.json',
  'https://xynolog.org/protocol/MemoryVectorsConfig.json':
    'specs/src/vectors/MemoryVectorsConfig.json',
  'https://xynolog.org/protocol/QdrantVectorsConfig.json':
    'specs/src/vectors/QdrantVectorsConfig.json',
  'https://xynolog.org/protocol/VectorsConfig.json':
    'specs/src/vectors/VectorsConfig.json',
  'https://xynolog.org/protocol/VectorsPayloadCases.json':
    'specs/src/vectors/VectorsPayloadCases.json',
  'https://xynolog.org/protocol/VectorsStoreCases.json':
    'specs/src/vectors/VectorsStoreCases.json',
  'https://xynolog.org/protocol/VectorsTokenCases.json':
    'specs/src/vectors/VectorsTokenCases.json',
  'https://xynolog.org/protocol/WeaverConfig.json':
    'specs/src/weaver/WeaverConfig.json',
  'https://xynolog.org/protocol/WeaverFoldCases.json':
    'specs/src/weaver/WeaverFoldCases.json',
  'https://xynolog.org/protocol/WeaverFolded.json':
    'specs/src/weaver/WeaverFolded.json',
  'https://xynolog.org/protocol/WeaverHealth.json':
    'specs/src/weaver/WeaverHealth.json',
  'https://xynolog.org/protocol/WeaverMessages.json':
    'specs/src/weaver/WeaverMessages.json',
  'https://xynolog.org/protocol/WorkerActiveJob.json':
    'specs/src/worker/WorkerActiveJob.json',
  'https://xynolog.org/protocol/WorkerAnswerFormats.json':
    'specs/src/worker/WorkerAnswerFormats.json',
  'https://xynolog.org/protocol/WorkerChunkPlanCases.json':
    'specs/src/worker/WorkerChunkPlanCases.json',
  'https://xynolog.org/protocol/WorkerCitationCases.json':
    'specs/src/worker/WorkerCitationCases.json',
  'https://xynolog.org/protocol/WorkerConfig.json':
    'specs/src/worker/WorkerConfig.json',
  'https://xynolog.org/protocol/WorkerEngineConfig.json':
    'specs/src/worker/WorkerEngineConfig.json',
  'https://xynolog.org/protocol/WorkerEngineHealth.json':
    'specs/src/worker/WorkerEngineHealth.json',
  'https://xynolog.org/protocol/WorkerExtractionCases.json':
    'specs/src/worker/WorkerExtractionCases.json',
  'https://xynolog.org/protocol/WorkerFailureClassCases.json':
    'specs/src/worker/WorkerFailureClassCases.json',
  'https://xynolog.org/protocol/WorkerGenerationChoices.json':
    'specs/src/worker/WorkerGenerationChoices.json',
  'https://xynolog.org/protocol/WorkerHealth.json':
    'specs/src/worker/WorkerHealth.json',
  'https://xynolog.org/protocol/WorkerKnowledgeBaseConfig.json':
    'specs/src/worker/WorkerKnowledgeBaseConfig.json',
  'https://xynolog.org/protocol/WorkerKnowledgeBaseHealth.json':
    'specs/src/worker/WorkerKnowledgeBaseHealth.json',
  'https://xynolog.org/protocol/WorkerMessages.json':
    'specs/src/worker/WorkerMessages.json',
  'https://xynolog.org/protocol/WorkerModelEngineConfig.json':
    'specs/src/worker/WorkerModelEngineConfig.json',
  'https://xynolog.org/protocol/WorkerParserCases.json':
    'specs/src/worker/WorkerParserCases.json',
  'https://xynolog.org/protocol/WorkerPromptCases.json':
    'specs/src/worker/WorkerPromptCases.json',
  'https://xynolog.org/protocol/WorkerReaderEngineConfig.json':
    'specs/src/worker/WorkerReaderEngineConfig.json',
};

/** Whether [id] is the $id of a schema of the printed tree. */
export function isSchemaId(id: string): id is SchemaId {
  return Object.hasOwn(schemaFiles, id);
}

/** The schema whose $id is [id], as the JSON it is. */
export function schema(root: string, id: SchemaId): Json {
  return printedJson(root, schemaFiles[id]);
}

/** protocol/specs/src/openapi.json, bundled as one document, as the JSON it is. */
export function openapi(root: string): Json {
  return printedJson(root, 'specs/openapi.json');
}

/** protocol/specs/src/archivist/openapi.json, bundled as one document, as the JSON it is. */
export function archivistOpenapi(root: string): Json {
  return printedJson(root, 'specs/archivist.openapi.json');
}

/** Every case of the conformance corpus's sdk suite, by its name. */
export const SDK_SUITE = [
  'attach-gate',
  'chunked-stream',
  'content-add-anchored-text',
  'content-add-representation',
  'content-read',
  'content-upload',
  'content-upload-representations',
  'conversation-read',
  'dedup-window',
  'emit-answer-lost',
  'emit-budget-renewed',
  'emit-budget-spent',
  'emit-counted',
  'emit-credential-limit-renewed',
  'emit-credential-refused-twice',
  'emit-credential-renewed',
  'emit-keyed',
  'emit-rate-limited',
  'emit-refused',
  'emit-trace-dropped',
  'emit-uncounted',
  'failure-codes',
  'frame-trace',
  'frame-trace-dropped',
  'gateway-operations',
  'given-text-upload',
  'job-cancel-outcomes',
  'job-create',
  'media-url',
  'message-upload',
  'message-upload-answer-lost',
  'number-written',
  'outage',
  'overlap-dedup',
  'passing-across-drop',
  'passing-across-handoff',
  'pending-replies',
  'read-unanswered',
  'refused-across-handoff',
  'representation-answer-lost',
  'representation-refused',
  'request-abandoned',
  'request-abandoned-waiting',
  'request-closed',
  'request-credential-limit-refused-twice',
  'request-credential-renewed',
  'request-reply',
  'request-timeout',
  'request-unanswerable',
  'request-unsubscribed',
  'resumption',
  'stream-credential-limit-renewed',
  'stream-credential-renewed',
  'stream-rate-limited',
  'subscribe-matrix',
  'telemetry',
  'unauthenticated',
  'unreachable',
  'upload-answer-lost',
  'upload-cancelled',
  'upload-credential-renewed',
  'upload-held-resized',
  'upload-keyed',
  'upload-progress',
  'upload-representations-progress',
  'upload-unanswered',
  'upload-unsized-progress',
  'upload-unsized-unanswered',
  'anchored-text-read',
  'body-updated-appends',
  'closed-read',
  'closed-while-fetching',
  'coalescing',
  'concurrent-observations',
  'disposal',
  'failed-is-a-state',
  'first-observation',
  'first-open',
  'fresh',
  'generation-retried',
  'invalidate-empty-key',
  'invalidate-while-fetching',
  'invalidation',
  'job-across-drop',
  'job-announced',
  'job-asked-to-stop',
  'job-cancelled',
  'job-cancelled-unheard',
  'job-created',
  'job-failed',
  'job-failed-unheard',
  'job-given-back',
  'job-let-go',
  'job-refused-announcement',
  'keys-are-independent',
  'missed-while-down',
  'patch-while-fetching',
  'reconnect',
  'recorded-before-the-scope',
  'recorded-while-away',
  'recorded-while-down',
  'refresh-failure-keeps-value',
  'rehydration',
  'removed',
  'retry-once',
  'scope-by-observation',
  'second-observation',
  'vocabulary-added',
  'write-while-fetching',
] as const;

export type SdkSuiteCase = (typeof SDK_SUITE)[number];

const sdkSuiteFiles: { readonly [name in SdkSuiteCase]: string } = {
  'attach-gate': 'conformance/sdk/wire/attach-gate.json',
  'chunked-stream': 'conformance/sdk/wire/chunked-stream.json',
  'content-add-anchored-text':
    'conformance/sdk/wire/content-add-anchored-text.json',
  'content-add-representation':
    'conformance/sdk/wire/content-add-representation.json',
  'content-read': 'conformance/sdk/wire/content-read.json',
  'content-upload': 'conformance/sdk/wire/content-upload.json',
  'content-upload-representations':
    'conformance/sdk/wire/content-upload-representations.json',
  'conversation-read': 'conformance/sdk/wire/conversation-read.json',
  'dedup-window': 'conformance/sdk/wire/dedup-window.json',
  'emit-answer-lost': 'conformance/sdk/wire/emit-answer-lost.json',
  'emit-budget-renewed': 'conformance/sdk/wire/emit-budget-renewed.json',
  'emit-budget-spent': 'conformance/sdk/wire/emit-budget-spent.json',
  'emit-counted': 'conformance/sdk/wire/emit-counted.json',
  'emit-credential-limit-renewed':
    'conformance/sdk/wire/emit-credential-limit-renewed.json',
  'emit-credential-refused-twice':
    'conformance/sdk/wire/emit-credential-refused-twice.json',
  'emit-credential-renewed':
    'conformance/sdk/wire/emit-credential-renewed.json',
  'emit-keyed': 'conformance/sdk/wire/emit-keyed.json',
  'emit-rate-limited': 'conformance/sdk/wire/emit-rate-limited.json',
  'emit-refused': 'conformance/sdk/wire/emit-refused.json',
  'emit-trace-dropped': 'conformance/sdk/wire/emit-trace-dropped.json',
  'emit-uncounted': 'conformance/sdk/wire/emit-uncounted.json',
  'failure-codes': 'conformance/sdk/wire/failure-codes.json',
  'frame-trace': 'conformance/sdk/wire/frame-trace.json',
  'frame-trace-dropped': 'conformance/sdk/wire/frame-trace-dropped.json',
  'gateway-operations': 'conformance/sdk/wire/gateway-operations.json',
  'given-text-upload': 'conformance/sdk/wire/given-text-upload.json',
  'job-cancel-outcomes': 'conformance/sdk/wire/job-cancel-outcomes.json',
  'job-create': 'conformance/sdk/wire/job-create.json',
  'media-url': 'conformance/sdk/wire/media-url.json',
  'message-upload': 'conformance/sdk/wire/message-upload.json',
  'message-upload-answer-lost':
    'conformance/sdk/wire/message-upload-answer-lost.json',
  'number-written': 'conformance/sdk/wire/number-written.json',
  outage: 'conformance/sdk/wire/outage.json',
  'overlap-dedup': 'conformance/sdk/wire/overlap-dedup.json',
  'passing-across-drop': 'conformance/sdk/wire/passing-across-drop.json',
  'passing-across-handoff': 'conformance/sdk/wire/passing-across-handoff.json',
  'pending-replies': 'conformance/sdk/wire/pending-replies.json',
  'read-unanswered': 'conformance/sdk/wire/read-unanswered.json',
  'refused-across-handoff': 'conformance/sdk/wire/refused-across-handoff.json',
  'representation-answer-lost':
    'conformance/sdk/wire/representation-answer-lost.json',
  'representation-refused': 'conformance/sdk/wire/representation-refused.json',
  'request-abandoned': 'conformance/sdk/wire/request-abandoned.json',
  'request-abandoned-waiting':
    'conformance/sdk/wire/request-abandoned-waiting.json',
  'request-closed': 'conformance/sdk/wire/request-closed.json',
  'request-credential-limit-refused-twice':
    'conformance/sdk/wire/request-credential-limit-refused-twice.json',
  'request-credential-renewed':
    'conformance/sdk/wire/request-credential-renewed.json',
  'request-reply': 'conformance/sdk/wire/request-reply.json',
  'request-timeout': 'conformance/sdk/wire/request-timeout.json',
  'request-unanswerable': 'conformance/sdk/wire/request-unanswerable.json',
  'request-unsubscribed': 'conformance/sdk/wire/request-unsubscribed.json',
  resumption: 'conformance/sdk/wire/resumption.json',
  'stream-credential-limit-renewed':
    'conformance/sdk/wire/stream-credential-limit-renewed.json',
  'stream-credential-renewed':
    'conformance/sdk/wire/stream-credential-renewed.json',
  'stream-rate-limited': 'conformance/sdk/wire/stream-rate-limited.json',
  'subscribe-matrix': 'conformance/sdk/wire/subscribe-matrix.json',
  telemetry: 'conformance/sdk/wire/telemetry.json',
  unauthenticated: 'conformance/sdk/wire/unauthenticated.json',
  unreachable: 'conformance/sdk/wire/unreachable.json',
  'upload-answer-lost': 'conformance/sdk/wire/upload-answer-lost.json',
  'upload-cancelled': 'conformance/sdk/wire/upload-cancelled.json',
  'upload-credential-renewed':
    'conformance/sdk/wire/upload-credential-renewed.json',
  'upload-held-resized': 'conformance/sdk/wire/upload-held-resized.json',
  'upload-keyed': 'conformance/sdk/wire/upload-keyed.json',
  'upload-progress': 'conformance/sdk/wire/upload-progress.json',
  'upload-representations-progress':
    'conformance/sdk/wire/upload-representations-progress.json',
  'upload-unanswered': 'conformance/sdk/wire/upload-unanswered.json',
  'upload-unsized-progress':
    'conformance/sdk/wire/upload-unsized-progress.json',
  'upload-unsized-unanswered':
    'conformance/sdk/wire/upload-unsized-unanswered.json',
  'anchored-text-read': 'conformance/sdk/live/anchored-text-read.json',
  'body-updated-appends': 'conformance/sdk/live/body-updated-appends.json',
  'closed-read': 'conformance/sdk/live/closed-read.json',
  'closed-while-fetching': 'conformance/sdk/live/closed-while-fetching.json',
  coalescing: 'conformance/sdk/live/coalescing.json',
  'concurrent-observations':
    'conformance/sdk/live/concurrent-observations.json',
  disposal: 'conformance/sdk/live/disposal.json',
  'failed-is-a-state': 'conformance/sdk/live/failed-is-a-state.json',
  'first-observation': 'conformance/sdk/live/first-observation.json',
  'first-open': 'conformance/sdk/live/first-open.json',
  fresh: 'conformance/sdk/live/fresh.json',
  'generation-retried': 'conformance/sdk/live/generation-retried.json',
  'invalidate-empty-key': 'conformance/sdk/live/invalidate-empty-key.json',
  'invalidate-while-fetching':
    'conformance/sdk/live/invalidate-while-fetching.json',
  invalidation: 'conformance/sdk/live/invalidation.json',
  'job-across-drop': 'conformance/sdk/live/job-across-drop.json',
  'job-announced': 'conformance/sdk/live/job-announced.json',
  'job-asked-to-stop': 'conformance/sdk/live/job-asked-to-stop.json',
  'job-cancelled': 'conformance/sdk/live/job-cancelled.json',
  'job-cancelled-unheard': 'conformance/sdk/live/job-cancelled-unheard.json',
  'job-created': 'conformance/sdk/live/job-created.json',
  'job-failed': 'conformance/sdk/live/job-failed.json',
  'job-failed-unheard': 'conformance/sdk/live/job-failed-unheard.json',
  'job-given-back': 'conformance/sdk/live/job-given-back.json',
  'job-let-go': 'conformance/sdk/live/job-let-go.json',
  'job-refused-announcement':
    'conformance/sdk/live/job-refused-announcement.json',
  'keys-are-independent': 'conformance/sdk/live/keys-are-independent.json',
  'missed-while-down': 'conformance/sdk/live/missed-while-down.json',
  'patch-while-fetching': 'conformance/sdk/live/patch-while-fetching.json',
  reconnect: 'conformance/sdk/live/reconnect.json',
  'recorded-before-the-scope':
    'conformance/sdk/live/recorded-before-the-scope.json',
  'recorded-while-away': 'conformance/sdk/live/recorded-while-away.json',
  'recorded-while-down': 'conformance/sdk/live/recorded-while-down.json',
  'refresh-failure-keeps-value':
    'conformance/sdk/live/refresh-failure-keeps-value.json',
  rehydration: 'conformance/sdk/live/rehydration.json',
  removed: 'conformance/sdk/live/removed.json',
  'retry-once': 'conformance/sdk/live/retry-once.json',
  'scope-by-observation': 'conformance/sdk/live/scope-by-observation.json',
  'second-observation': 'conformance/sdk/live/second-observation.json',
  'vocabulary-added': 'conformance/sdk/live/vocabulary-added.json',
  'write-while-fetching': 'conformance/sdk/live/write-while-fetching.json',
};

/** Every case of the sdk suite, in its order, each by its name, as the JSON it is. */
export function sdkSuite(root: string): SuiteCase<SdkSuiteCase>[] {
  return printedSuite(root, SDK_SUITE, sdkSuiteFiles);
}

/** Every case of the conformance corpus's worker suite, by its name. */
export const WORKER_SUITE = [
  'announcement-while-held',
  'checkpoint-read',
  'claim-on-announcement',
  'claim-on-refused-announcement',
  'claim-on-reopen',
  'claim-on-start',
  'claim-timeout',
  'commit-ack-lost',
  'commit-ack-unreadable',
  'commit-ack-unreadable-twice',
  'commit-acknowledged',
  'commit-empty',
  'commit-forbidden',
  'commit-gateway-unavailable',
  'commit-given-up',
  'commit-never-acknowledged',
  'commit-peer-unavailable',
  'commit-refused',
  'commit-refused-at-last',
  'commit-stop-asked',
  'commit-stopped',
  'commit-time-spent',
  'end-not-found',
  'end-owed',
  'end-refused',
  'end-said-again',
  'fail',
  'handover',
  'held-before',
  'job-trace',
  'job-trace-dropped',
  'job-trace-elsewhere',
  'job-trace-traceless',
  'job-trace-untraced',
  'lifecycle',
  'limits',
  'malformed-params',
  'malformed-reply',
  'no-longer-held',
  'none-pending',
  'not-registered',
  'one-claim-in-flight',
  'refusal',
  'registration-refused',
  'resource-job',
  'stall',
  'stop-asked',
  'stop-asked-before',
  'stop-missed',
  'stop-unanswered',
  'stop-while-claiming',
  'stop-while-ending',
  'stop-while-held',
  'stop-while-idle',
  'text-job',
  'vitals',
] as const;

export type WorkerSuiteCase = (typeof WORKER_SUITE)[number];

const workerSuiteFiles: { readonly [name in WorkerSuiteCase]: string } = {
  'announcement-while-held':
    'conformance/worker/cases/announcement-while-held.json',
  'checkpoint-read': 'conformance/worker/cases/checkpoint-read.json',
  'claim-on-announcement':
    'conformance/worker/cases/claim-on-announcement.json',
  'claim-on-refused-announcement':
    'conformance/worker/cases/claim-on-refused-announcement.json',
  'claim-on-reopen': 'conformance/worker/cases/claim-on-reopen.json',
  'claim-on-start': 'conformance/worker/cases/claim-on-start.json',
  'claim-timeout': 'conformance/worker/cases/claim-timeout.json',
  'commit-ack-lost': 'conformance/worker/cases/commit-ack-lost.json',
  'commit-ack-unreadable':
    'conformance/worker/cases/commit-ack-unreadable.json',
  'commit-ack-unreadable-twice':
    'conformance/worker/cases/commit-ack-unreadable-twice.json',
  'commit-acknowledged': 'conformance/worker/cases/commit-acknowledged.json',
  'commit-empty': 'conformance/worker/cases/commit-empty.json',
  'commit-forbidden': 'conformance/worker/cases/commit-forbidden.json',
  'commit-gateway-unavailable':
    'conformance/worker/cases/commit-gateway-unavailable.json',
  'commit-given-up': 'conformance/worker/cases/commit-given-up.json',
  'commit-never-acknowledged':
    'conformance/worker/cases/commit-never-acknowledged.json',
  'commit-peer-unavailable':
    'conformance/worker/cases/commit-peer-unavailable.json',
  'commit-refused': 'conformance/worker/cases/commit-refused.json',
  'commit-refused-at-last':
    'conformance/worker/cases/commit-refused-at-last.json',
  'commit-stop-asked': 'conformance/worker/cases/commit-stop-asked.json',
  'commit-stopped': 'conformance/worker/cases/commit-stopped.json',
  'commit-time-spent': 'conformance/worker/cases/commit-time-spent.json',
  'end-not-found': 'conformance/worker/cases/end-not-found.json',
  'end-owed': 'conformance/worker/cases/end-owed.json',
  'end-refused': 'conformance/worker/cases/end-refused.json',
  'end-said-again': 'conformance/worker/cases/end-said-again.json',
  fail: 'conformance/worker/cases/fail.json',
  handover: 'conformance/worker/cases/handover.json',
  'held-before': 'conformance/worker/cases/held-before.json',
  'job-trace': 'conformance/worker/cases/job-trace.json',
  'job-trace-dropped': 'conformance/worker/cases/job-trace-dropped.json',
  'job-trace-elsewhere': 'conformance/worker/cases/job-trace-elsewhere.json',
  'job-trace-traceless': 'conformance/worker/cases/job-trace-traceless.json',
  'job-trace-untraced': 'conformance/worker/cases/job-trace-untraced.json',
  lifecycle: 'conformance/worker/cases/lifecycle.json',
  limits: 'conformance/worker/cases/limits.json',
  'malformed-params': 'conformance/worker/cases/malformed-params.json',
  'malformed-reply': 'conformance/worker/cases/malformed-reply.json',
  'no-longer-held': 'conformance/worker/cases/no-longer-held.json',
  'none-pending': 'conformance/worker/cases/none-pending.json',
  'not-registered': 'conformance/worker/cases/not-registered.json',
  'one-claim-in-flight': 'conformance/worker/cases/one-claim-in-flight.json',
  refusal: 'conformance/worker/cases/refusal.json',
  'registration-refused': 'conformance/worker/cases/registration-refused.json',
  'resource-job': 'conformance/worker/cases/resource-job.json',
  stall: 'conformance/worker/cases/stall.json',
  'stop-asked': 'conformance/worker/cases/stop-asked.json',
  'stop-asked-before': 'conformance/worker/cases/stop-asked-before.json',
  'stop-missed': 'conformance/worker/cases/stop-missed.json',
  'stop-unanswered': 'conformance/worker/cases/stop-unanswered.json',
  'stop-while-claiming': 'conformance/worker/cases/stop-while-claiming.json',
  'stop-while-ending': 'conformance/worker/cases/stop-while-ending.json',
  'stop-while-held': 'conformance/worker/cases/stop-while-held.json',
  'stop-while-idle': 'conformance/worker/cases/stop-while-idle.json',
  'text-job': 'conformance/worker/cases/text-job.json',
  vitals: 'conformance/worker/cases/vitals.json',
};

/** Every case of the worker suite, in its order, each by its name, as the JSON it is. */
export function workerSuite(root: string): SuiteCase<WorkerSuiteCase>[] {
  return printedSuite(root, WORKER_SUITE, workerSuiteFiles);
}
