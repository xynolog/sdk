/**
 * Every file `@xynolog/core/protocol-data` reads, read from the printed tree
 * the tests lay: each table as its model, each schema by its `$id`, each
 * OpenAPI document, and each case of each suite of the conformance corpus.
 */
import { describe, expect, inject, it } from 'vitest';
import * as protocolData from '../protocol-data';

const root = inject('protocol');

describe("the printed tree, through Protocol's loaders", () => {
  it.each(Object.entries(protocolData.TABLES))(
    '%s reads as its model',
    (_, load) => {
      expect(() => load(root)).not.toThrow();
    },
  );

  it.each(protocolData.SCHEMAS)('%s is the schema of its $id', (id) => {
    expect(protocolData.schema(root, id)).toHaveProperty('$id', id);
  });

  it('reads each OpenAPI document', () => {
    expect(protocolData.openapi(root)).toHaveProperty('openapi');
    expect(protocolData.archivistOpenapi(root)).toHaveProperty('openapi');
  });

  it('reads each case of each suite', () => {
    expect(() => protocolData.sdkSuite(root)).not.toThrow();
    expect(() => protocolData.workerSuite(root)).not.toThrow();
  });
});
