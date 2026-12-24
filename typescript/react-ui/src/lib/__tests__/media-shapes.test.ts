import { describe, it, expect, beforeEach } from 'vitest';
import { MEDIA_TYPES } from '@xynolog/core';
import {
  getSupportedShapes,
  isShapeSupported,
  getSelectorType,
  getSelectedShapeForSelectorType,
  saveSelectedShapeForSelectorType,
} from '../media-shapes';

const rows = Object.entries(MEDIA_TYPES);
/** The registry's types a reader views as a picture. */
const PICTURES = rows
  .filter(([, caps]) => caps.render === 'image')
  .map(([type]) => type);
/** The registry's types that carry no annotation. */
const NOT_ANNOTATED = rows
  .filter(([, caps]) => caps.anchoring === 'none')
  .map(([type]) => type);

describe('media-shapes', () => {
  beforeEach(() => {
    localStorage.clear();
  });

  describe('getSupportedShapes', () => {
    it('returns no shapes for null/undefined mediaType — an unknown medium must not advertise drawing', () => {
      // Mirrors getSelectorType's 'text' fallback for absent media types.
      expect(getSupportedShapes(null)).toEqual([]);
      expect(getSupportedShapes(undefined)).toEqual([]);
    });

    it('returns only rectangle for PDF', () => {
      expect(getSupportedShapes('application/pdf')).toEqual(['rectangle']);
    });

    it.each(PICTURES)('returns all shapes for %s', (type) => {
      expect(getSupportedShapes(type)).toEqual([
        'rectangle',
        'circle',
        'polygon',
      ]);
    });

    it('returns no shapes for text media — text anchors by character offsets', () => {
      // The set is the host-facing contract ("which shapes can this medium
      // draw"); text media have no selector that can carry a shape.
      expect(getSupportedShapes('text/plain')).toEqual([]);
      expect(getSupportedShapes('text/markdown')).toEqual([]);
      expect(getSupportedShapes('text/html')).toEqual([]);
    });

    it.each(NOT_ANNOTATED)('returns no shapes for %s', (type) => {
      expect(getSupportedShapes(type)).toEqual([]);
    });

    // The dispatch asks the registry, never a string prefix: a type is not a
    // picture because its name begins `image/`. Import leniency means stored
    // types need not be members.
    it('returns no shapes on a registry miss — the registry, not the prefix, decides', () => {
      expect(getSupportedShapes('image/x-obscure-raster')).toEqual([]);
      expect(getSupportedShapes('application/x-nonesuch')).toEqual([]);
    });

    it('reads through media-type parameters', () => {
      // capabilitiesOf keys off the base type, so the dispatch inherits that.
      expect(getSupportedShapes('image/png; charset=binary')).toEqual([
        'rectangle',
        'circle',
        'polygon',
      ]);
      expect(getSupportedShapes('text/csv; charset=utf-8')).toEqual([]);
    });
  });

  describe('isShapeSupported', () => {
    it('returns true for supported shapes', () => {
      expect(isShapeSupported('image/png', 'circle')).toBe(true);
      expect(isShapeSupported('application/pdf', 'rectangle')).toBe(true);
    });

    it('returns false for unsupported shapes', () => {
      expect(isShapeSupported('application/pdf', 'circle')).toBe(false);
      expect(isShapeSupported('application/pdf', 'polygon')).toBe(false);
    });

    it('is false for every shape on text media', () => {
      expect(isShapeSupported('text/plain', 'rectangle')).toBe(false);
      expect(isShapeSupported('text/plain', 'circle')).toBe(false);
      expect(isShapeSupported('text/markdown', 'polygon')).toBe(false);
    });
  });

  describe('getSelectorType', () => {
    it('returns text for null/undefined', () => {
      expect(getSelectorType(null)).toBe('text');
      expect(getSelectorType(undefined)).toBe('text');
    });

    it('returns fragment for PDF', () => {
      expect(getSelectorType('application/pdf')).toBe('fragment');
    });

    it.each(PICTURES)('returns svg for %s', (type) => {
      expect(getSelectorType(type)).toBe('svg');
    });

    it('returns text for text types', () => {
      expect(getSelectorType('text/plain')).toBe('text');
      expect(getSelectorType('text/html')).toBe('text');
    });

    // There is no 'none' member of SelectorType, so a type nothing annotates
    // lands on the catch-all; harmless, because getSupportedShapes answers []
    // for it and the write path refuses.
    it.each(NOT_ANNOTATED)('returns text for %s', (type) => {
      expect(getSelectorType(type)).toBe('text');
    });

    it('does not claim svg or fragment on a registry miss', () => {
      expect(getSelectorType('image/x-obscure-raster')).toBe('text');
      expect(getSelectorType('application/x-nonesuch')).toBe('text');
    });
  });

  describe('getSelectedShapeForSelectorType', () => {
    it('returns rectangle for fragment selector', () => {
      expect(getSelectedShapeForSelectorType('fragment')).toBe('rectangle');
    });

    it('returns rectangle for text selector', () => {
      expect(getSelectedShapeForSelectorType('text')).toBe('rectangle');
    });

    it('returns rectangle as default for svg selector', () => {
      expect(getSelectedShapeForSelectorType('svg')).toBe('rectangle');
    });

    it('returns stored shape from localStorage for svg', () => {
      localStorage.setItem('xynolog-toolbar-shape-svg', 'circle');
      expect(getSelectedShapeForSelectorType('svg')).toBe('circle');
    });

    it('ignores invalid stored values', () => {
      localStorage.setItem('xynolog-toolbar-shape-svg', 'triangle');
      expect(getSelectedShapeForSelectorType('svg')).toBe('rectangle');
    });
  });

  describe('saveSelectedShapeForSelectorType', () => {
    it('saves shape to localStorage for svg selector', () => {
      saveSelectedShapeForSelectorType('svg', 'polygon');
      expect(localStorage.getItem('xynolog-toolbar-shape-svg')).toBe('polygon');
    });

    it('does not save for fragment selector', () => {
      saveSelectedShapeForSelectorType('fragment', 'circle');
      expect(localStorage.getItem('xynolog-toolbar-shape-svg')).toBeNull();
    });

    it('does not save for text selector', () => {
      saveSelectedShapeForSelectorType('text', 'circle');
      expect(localStorage.getItem('xynolog-toolbar-shape-svg')).toBeNull();
    });
  });
});
