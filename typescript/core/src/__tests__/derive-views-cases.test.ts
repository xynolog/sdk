/**
 * The flat views read off a knowledge graph, held to
 * protocol/specs/src/librarian/derive-views-cases.json: the table every
 * implementation of the reading runs, so that one graph gives one set of
 * connections, citations and sibling entity types in any language.
 */

import { describe, it, expect, inject } from 'vitest';
import { deriveViews } from '../knowledge-graph-views';
import { said } from '../fault-said';
import { faultOf } from '../required';
import type { KnowledgeGraph } from '../types';
import * as protocolData from '@xynolog/protocol-data';

const table = protocolData.librarianDeriveViewsCases(inject('protocol'));

describe('the views read off a knowledge graph', () => {
  it('has cases, with a focal annotation and with none', () => {
    expect(table.cases.length).toBeGreaterThan(0);
    for (const stated of table.cases) {
      expect(typeof stated.why).toBe('string');
      expect(Object.keys(stated)).toEqual(
        expect.arrayContaining(['graph', 'resource', 'views']),
      );
    }
    expect(table.cases.some((stated) => stated.annotation !== undefined)).toBe(
      true,
    );
    expect(table.cases.some((stated) => stated.annotation === undefined)).toBe(
      true,
    );
  });

  it('states only graphs the spec accepts', () => {
    for (const stated of table.cases) {
      const fault = faultOf('KnowledgeGraph', stated.graph);
      expect(fault === undefined ? null : said(fault), stated.why).toBeNull();
    }
  });

  it.each(table.cases)('$why', ({ graph, resource, annotation, views }) => {
    expect(
      deriveViews(graph as KnowledgeGraph, resource, annotation),
    ).toStrictEqual(views);
  });
});
