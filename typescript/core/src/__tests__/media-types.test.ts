/**
 * Media-Type Registry Test Suite
 *
 * Pins the capability registry's rows and the behavior of its helpers.
 */

import { describe, it, expect } from 'vitest';
import {
  MEDIA_TYPES,
  baseMediaType,
  isSupportedMediaType,
  capabilitiesOf,
  extensionForMediaType,
  mediaTypeForExtension,
  textSourceOf,
  yieldsGeometryOf,
  derivesTextOf,
  AUTHORABLE_MEDIA_TYPES,
  GENERATABLE_MEDIA_TYPES,
} from '../media-types';
import type { SupportedMediaType } from '../types';

describe('media-types registry', () => {
  describe('registry invariants', () => {
    const rows = Object.entries(MEDIA_TYPES);

    it('has a dotted extension and a label on every row', () => {
      for (const [type, caps] of rows) {
        expect(caps.extension.startsWith('.'), `${type} extension`).toBe(true);
        expect(caps.extension.length, `${type} extension`).toBeGreaterThan(1);
        expect(caps.label.length, `${type} label`).toBeGreaterThan(0);
      }
    });

    it('is a big tent: every admitted type is uploadable', () => {
      for (const [type, caps] of rows) {
        expect(caps.uploadable, type).toBe(true);
      }
    });

    it('only offers text-rendered types in the compose editor', () => {
      for (const [type, caps] of rows) {
        if (caps.authorable) {
          expect(caps.render, type).toBe('text');
        }
      }
    });

    // The capability implications, held as invariants: pins against a row
    // edit, not discoveries.
    // Deliberately absent: the converse, `render !== 'none' → annotatable`.
    // Every row satisfies it, and pinning it would make AnnotateView's
    // gate-on-renderability accidentally correct BY RULE; leaving it open
    // keeps renderable-but-unannotatable a reachable row edit.

    it('never offers composing into something that cannot be annotated', () => {
      for (const [type, caps] of rows) {
        if (caps.authorable) {
          expect(caps.anchoring, type).not.toBe('none');
        }
      }
    });

    it('never generates something that cannot be annotated', () => {
      for (const [type, caps] of rows) {
        if (caps.generatable) {
          expect(caps.anchoring, type).not.toBe('none');
        }
      }
    });

    it('never anchors into something the UI cannot display', () => {
      for (const [type, caps] of rows) {
        if (caps.anchoring !== 'none') {
          expect(caps.render, type).not.toBe('none');
        }
      }
    });

    it('extracts text from every text/* row (embed anything that decodes as text)', () => {
      for (const [type, caps] of rows) {
        if (type.startsWith('text/')) {
          expect(caps.textSource, type).toBe('decode');
        }
      }
    });
  });

  describe('full-capability tier', () => {
    it('pins the seven curated rows', () => {
      expect(MEDIA_TYPES['text/markdown']).toEqual({
        extension: '.md',
        label: 'Markdown',
        render: 'text',
        anchoring: 'text-selector',
        textSource: 'decode',
        authorable: true,
        uploadable: true,
        generatable: true,
      });
      expect(MEDIA_TYPES['text/plain']).toEqual({
        extension: '.txt',
        label: 'Plain Text',
        render: 'text',
        anchoring: 'text-selector',
        textSource: 'decode',
        authorable: true,
        uploadable: true,
        generatable: true,
      });
      expect(MEDIA_TYPES['text/html']).toEqual({
        extension: '.html',
        label: 'HTML',
        render: 'text',
        anchoring: 'text-selector',
        textSource: 'decode',
        authorable: true,
        uploadable: true,
        generatable: false,
      });
      expect(MEDIA_TYPES['application/json']).toEqual({
        extension: '.json',
        label: 'JSON',
        render: 'text',
        anchoring: 'text-selector',
        textSource: 'decode',
        authorable: false,
        uploadable: true,
        generatable: false,
      });
      expect(MEDIA_TYPES['image/png']).toEqual({
        extension: '.png',
        label: 'PNG image',
        render: 'image',
        anchoring: 'spatial',
        textSource: 'none',
        authorable: false,
        uploadable: true,
        generatable: false,
      });
      expect(MEDIA_TYPES['image/jpeg']).toEqual({
        extension: '.jpg',
        label: 'JPEG image',
        render: 'image',
        anchoring: 'spatial',
        textSource: 'none',
        authorable: false,
        uploadable: true,
        generatable: false,
      });
      expect(MEDIA_TYPES['application/pdf']).toEqual({
        extension: '.pdf',
        label: 'PDF',
        render: 'pdf',
        anchoring: 'spatial',
        textSource: 'derived',
        authorable: false,
        uploadable: true,
        generatable: true,
      });
    });
  });

  describe('generatable capability', () => {
    // What may be asked of a generation is read from the registry, not from a
    // local table — a second media-type table is what the one registry exists
    // to prevent.
    it('derives GENERATABLE_MEDIA_TYPES from the registry', () => {
      expect(GENERATABLE_MEDIA_TYPES).toEqual([
        'text/markdown',
        'text/plain',
        'application/pdf',
      ]);
    });

    it('application/pdf is generatable — the Typst renderer exists', () => {
      expect(MEDIA_TYPES['application/pdf'].generatable).toBe(true);
    });
  });

  describe('anchoring models', () => {
    it('groups spatial annotation types together (PDFs annotate like images)', () => {
      expect(MEDIA_TYPES['application/pdf'].anchoring).toBe('spatial');
      expect(MEDIA_TYPES['image/png'].anchoring).toBe('spatial');
      expect(MEDIA_TYPES['image/jpeg'].anchoring).toBe('spatial');
      expect(MEDIA_TYPES['image/svg+xml'].anchoring).toBe('spatial');
      expect(MEDIA_TYPES['image/tiff'].anchoring).toBe('spatial');
    });

    it('groups text annotation types together', () => {
      expect(MEDIA_TYPES['text/plain'].anchoring).toBe('text-selector');
      expect(MEDIA_TYPES['text/markdown'].anchoring).toBe('text-selector');
    });

    it('groups audio and video together, by a span of their time', () => {
      expect(MEDIA_TYPES['audio/mpeg'].anchoring).toBe('media-fragment');
      expect(MEDIA_TYPES['video/mp4'].anchoring).toBe('media-fragment');
    });

    it('leaves storage-tier types unannotatable', () => {
      expect(MEDIA_TYPES['application/zip'].anchoring).toBe('none');
      expect(MEDIA_TYPES['text/csv'].anchoring).toBe('none');
    });
  });

  describe('the rows that carry annotations', () => {
    it('are exactly the twenty-six with an anchoring model', () => {
      expect(
        Object.entries(MEDIA_TYPES)
          .filter(([, caps]) => caps.anchoring !== 'none')
          .map(([type]) => type),
      ).toEqual([
        'text/markdown',
        'text/plain',
        'text/html',
        'application/json',
        'image/png',
        'image/jpeg',
        'application/pdf',
        'image/gif',
        'image/webp',
        'image/svg+xml',
        'image/bmp',
        'image/tiff',
        'image/x-icon',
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
      ]);
    });
  });

  describe('derivesTextOf', () => {
    // Decoding is not deriving: a derived text is another file of the
    // resource's, its anchored text, and how it was read is that file's to say.
    it('is true where the text is a file beside the bytes', () => {
      expect(derivesTextOf('application/pdf')).toBe(true);
    });

    it('is false for decoded text — the bytes are the text', () => {
      expect(derivesTextOf('text/markdown')).toBe(false);
      expect(derivesTextOf('application/json')).toBe(false);
      expect(derivesTextOf('text/x-anything')).toBe(false); // RFC 2046 fallback
    });

    it('is false where there is no text at all — a different absence than decoded', () => {
      expect(derivesTextOf('image/png')).toBe(false);
      expect(derivesTextOf('application/x-unknown-binary')).toBe(false);
    });

    it('is a distinct question from geometry, though the answers coincide on every row so far', () => {
      // A recording's text would be derived with NO geometry: it is anchored by
      // time. Conflating the two helpers would make that unrepresentable.
      for (const mt of ['application/pdf', 'text/plain', 'image/png']) {
        expect(derivesTextOf(mt)).toBe(yieldsGeometryOf(mt));
      }
    });
  });

  describe('yieldsGeometryOf', () => {
    // The question is about a MEDIA TYPE, so its row answers it.
    it('is true where a derived text is anchored by where it is on a page', () => {
      expect(yieldsGeometryOf('application/pdf')).toBe(true);
    });

    it('is false for decoded text — the text itself is the coordinate system', () => {
      expect(yieldsGeometryOf('text/markdown')).toBe(false);
      expect(yieldsGeometryOf('text/plain')).toBe(false);
      expect(yieldsGeometryOf('text/html')).toBe(false);
      expect(yieldsGeometryOf('application/json')).toBe(false);
    });

    it('is false where there is no text to extract at all', () => {
      expect(yieldsGeometryOf('image/png')).toBe(false);
      expect(yieldsGeometryOf('image/jpeg')).toBe(false);
    });

    it('is true of exactly one registry row', () => {
      expect(Object.keys(MEDIA_TYPES).filter(yieldsGeometryOf)).toEqual([
        'application/pdf',
      ]);
    });

    it('is what each registry row says of its text and of how it is anchored', () => {
      // An image is anchored by place and has no text; a text is anchored by
      // its own words. Neither column says it alone.
      for (const type of Object.keys(MEDIA_TYPES) as SupportedMediaType[]) {
        expect(yieldsGeometryOf(type), type).toBe(
          textSourceOf(type) === 'derived' &&
            MEDIA_TYPES[type].anchoring === 'spatial',
        );
      }
    });

    it('is lenient like textSourceOf', () => {
      // An unregistered text/* type decodes (textSourceOf's leniency), and
      // decoding yields no geometry — so the answer is a real false, not a
      // refusal.
      expect(textSourceOf('text/x-obscure-notation')).toBe('decode');
      expect(yieldsGeometryOf('text/x-obscure-notation')).toBe(false);
      expect(yieldsGeometryOf('application/x-proprietary')).toBe(false);
      expect(yieldsGeometryOf('')).toBe(false);
    });

    it('tolerates parameters and case, like every other accessor here', () => {
      expect(yieldsGeometryOf('application/pdf; version=1.7')).toBe(true);
      expect(yieldsGeometryOf('APPLICATION/PDF')).toBe(true);
    });
  });

  describe('extension mapping', () => {
    const expectations: Record<SupportedMediaType, string> = {
      'text/plain': '.txt',
      'text/markdown': '.md',
      'text/html': '.html',
      'text/css': '.css',
      'text/csv': '.csv',
      'text/xml': '.xml',
      'application/json': '.json',
      'application/xml': '.xml',
      'application/yaml': '.yaml',
      'application/x-yaml': '.yaml',
      'application/pdf': '.pdf',
      'application/msword': '.doc',
      'application/vnd.openxmlformats-officedocument.wordprocessingml.document':
        '.docx',
      'application/vnd.ms-excel': '.xls',
      'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet':
        '.xlsx',
      'application/vnd.ms-powerpoint': '.ppt',
      'application/vnd.openxmlformats-officedocument.presentationml.presentation':
        '.pptx',
      'application/zip': '.zip',
      'application/gzip': '.gz',
      'application/x-tar': '.tar',
      'application/x-7z-compressed': '.7z',
      'application/octet-stream': '.bin',
      'application/wasm': '.wasm',
      'image/png': '.png',
      'image/jpeg': '.jpg',
      'image/gif': '.gif',
      'image/webp': '.webp',
      'image/svg+xml': '.svg',
      'image/bmp': '.bmp',
      'image/tiff': '.tiff',
      'image/x-icon': '.ico',
      'application/vnd.apple.drawing': '.drawing',
      'application/vnd.xynolog.anchored-text+json': '.json',
      'audio/mpeg': '.mp3',
      'audio/wav': '.wav',
      'audio/ogg': '.ogg',
      'audio/webm': '.webm',
      'audio/aac': '.aac',
      'audio/flac': '.flac',
      'audio/mp4': '.m4a',
      'video/mp4': '.mp4',
      'video/mpeg': '.mpeg',
      'video/webm': '.webm',
      'video/ogg': '.ogv',
      'video/quicktime': '.mov',
      'video/x-msvideo': '.avi',
      'text/javascript': '.js',
      'application/javascript': '.js',
      'text/x-typescript': '.ts',
      'application/typescript': '.ts',
      'text/x-python': '.py',
      'text/x-java': '.java',
      'text/x-c': '.c',
      'text/x-c++': '.cpp',
      'text/x-csharp': '.cs',
      'text/x-go': '.go',
      'text/x-rust': '.rs',
      'text/x-ruby': '.rb',
      'text/x-php': '.php',
      'text/x-swift': '.swift',
      'text/x-kotlin': '.kt',
      'text/x-shell': '.sh',
      'font/woff': '.woff',
      'font/woff2': '.woff2',
      'font/ttf': '.ttf',
      'font/otf': '.otf',
    };

    it('maps every registry type to its canonical extension', () => {
      for (const [type, extension] of Object.entries(expectations)) {
        expect(extensionForMediaType(type), type).toBe(extension);
      }
    });

    it('covers the registry exactly (no unpinned rows)', () => {
      expect(Object.keys(expectations).sort()).toEqual(
        Object.keys(MEDIA_TYPES).sort(),
      );
    });
  });

  describe('baseMediaType', () => {
    it('strips charset parameters', () => {
      expect(baseMediaType('text/plain; charset=utf-8')).toBe('text/plain');
      expect(baseMediaType('text/markdown; charset=windows-1252')).toBe(
        'text/markdown',
      );
    });

    it('strips multiple parameters', () => {
      expect(
        baseMediaType('multipart/form-data; boundary=x; charset=utf-8'),
      ).toBe('multipart/form-data');
    });

    it('lowercases and trims', () => {
      expect(baseMediaType('TEXT/PLAIN')).toBe('text/plain');
      expect(baseMediaType('  image/PNG ; charset=binary')).toBe('image/png');
    });

    it('passes bare base types through', () => {
      expect(baseMediaType('application/pdf')).toBe('application/pdf');
    });
  });

  describe('isSupportedMediaType', () => {
    it('admits registry members', () => {
      expect(isSupportedMediaType('text/markdown')).toBe(true);
      expect(isSupportedMediaType('application/octet-stream')).toBe(true);
      expect(isSupportedMediaType('font/woff2')).toBe(true);
    });

    it('rejects strings carrying parameters (callers strip via baseMediaType)', () => {
      expect(isSupportedMediaType('text/plain; charset=utf-8')).toBe(false);
    });

    it('rejects unknown and malformed types', () => {
      expect(isSupportedMediaType('text/markdwon')).toBe(false);
      expect(isSupportedMediaType('not-a-mime-type')).toBe(false);
      expect(isSupportedMediaType('')).toBe(false);
    });

    it('rejects non-normalized case', () => {
      expect(isSupportedMediaType('TEXT/PLAIN')).toBe(false);
    });

    it('is not fooled by Object prototype properties', () => {
      expect(isSupportedMediaType('toString')).toBe(false);
      expect(isSupportedMediaType('constructor')).toBe(false);
    });
  });

  describe('capabilitiesOf', () => {
    it('looks up registry rows', () => {
      expect(capabilitiesOf('application/pdf')?.render).toBe('pdf');
    });

    it('tolerates parameters and case', () => {
      expect(capabilitiesOf('text/plain; charset=utf-8')?.extension).toBe(
        '.txt',
      );
      expect(capabilitiesOf('IMAGE/PNG')?.render).toBe('image');
    });

    it('returns undefined on registry miss — the mandatory branch', () => {
      expect(capabilitiesOf('application/x-proprietary')).toBeUndefined();
      expect(capabilitiesOf('')).toBeUndefined();
    });
  });

  describe('extensionForMediaType', () => {
    it('returns the canonical extension for registry types', () => {
      expect(extensionForMediaType('text/markdown')).toBe('.md');
      expect(extensionForMediaType('text/markdown; charset=utf-8')).toBe('.md');
    });

    it('answers nothing on registry miss', () => {
      expect(
        extensionForMediaType('application/x-proprietary'),
      ).toBeUndefined();
      expect(extensionForMediaType('')).toBeUndefined();
    });
  });

  describe('mediaTypeForExtension (detection chain)', () => {
    it('inverts the registry', () => {
      expect(mediaTypeForExtension('.md')).toBe('text/markdown');
      expect(mediaTypeForExtension('.txt')).toBe('text/plain');
      expect(mediaTypeForExtension('.pdf')).toBe('application/pdf');
      expect(mediaTypeForExtension('.png')).toBe('image/png');
    });

    it('accepts undotted and mixed-case extensions', () => {
      expect(mediaTypeForExtension('md')).toBe('text/markdown');
      expect(mediaTypeForExtension('.MD')).toBe('text/markdown');
    });

    it('accepts common alternate spellings', () => {
      expect(mediaTypeForExtension('.markdown')).toBe('text/markdown');
      expect(mediaTypeForExtension('.htm')).toBe('text/html');
      expect(mediaTypeForExtension('.jpeg')).toBe('image/jpeg');
      expect(mediaTypeForExtension('.yml')).toBe('application/yaml');
    });

    it('resolves extension collisions to the first registry row', () => {
      expect(mediaTypeForExtension('.xml')).toBe('text/xml');
      expect(mediaTypeForExtension('.yaml')).toBe('application/yaml');
      expect(mediaTypeForExtension('.js')).toBe('text/javascript');
      expect(mediaTypeForExtension('.ts')).toBe('text/x-typescript');
      expect(mediaTypeForExtension('.webm')).toBe('video/webm');
    });

    it('returns undefined for unknown extensions (chains fall back to octet-stream)', () => {
      expect(mediaTypeForExtension('.xyz')).toBeUndefined();
      expect(mediaTypeForExtension('')).toBeUndefined();
    });
  });

  describe('textSourceOf (the Smelter gate)', () => {
    it('answers from registry rows', () => {
      expect(textSourceOf('text/markdown')).toBe('decode');
      expect(textSourceOf('application/json')).toBe('decode');
      expect(textSourceOf('application/pdf')).toBe('derived');
      expect(textSourceOf('image/png')).toBe('none');
      expect(textSourceOf('application/zip')).toBe('none');
    });

    it('decodes unregistered text/* (RFC 2046 — imported text subtypes embed)', () => {
      expect(textSourceOf('text/x-obscure-notation')).toBe('decode');
      expect(textSourceOf('text/x-obscure-notation; charset=iso-8859-1')).toBe(
        'decode',
      );
    });

    it('never decodes unregistered non-text types — no mojibake', () => {
      expect(textSourceOf('application/x-proprietary')).toBe('none');
      expect(textSourceOf('chemical/x-pdb')).toBe('none');
    });

    it('treats SVG as binary despite its XML body (image/* is not text/*)', () => {
      expect(textSourceOf('image/svg+xml')).toBe('none');
    });
  });

  describe('derived lists', () => {
    it('AUTHORABLE_MEDIA_TYPES is exactly the compose-editor set', () => {
      expect(AUTHORABLE_MEDIA_TYPES).toEqual([
        'text/markdown',
        'text/plain',
        'text/html',
      ]);
    });
  });
});
