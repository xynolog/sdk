import { describe, it, expect } from 'vitest';
import { TransportError, XynologError } from '../errors.js';

describe('@xynolog/core - errors', () => {
  describe('XynologError', () => {
    it('exposes message and details', () => {
      const err = new XynologError('boom', { foo: 'bar' });
      expect(err.message).toBe('boom');
      expect(err.details).toEqual({ foo: 'bar' });
      expect(err.name).toBe('XynologError');
    });

    it('details is optional', () => {
      const err = new XynologError('msg');
      expect(err.details).toBeUndefined();
    });

    it('is an Error and instanceof XynologError', () => {
      const err = new XynologError('m');
      expect(err).toBeInstanceOf(Error);
      expect(err).toBeInstanceOf(XynologError);
    });

    it('captures a stack trace', () => {
      const err = new XynologError('m');
      expect(typeof err.stack).toBe('string');
      expect(err.stack).toContain('XynologError');
    });
  });

  describe('TransportError', () => {
    it('carries its transport code, and is a XynologError', () => {
      const err = new TransportError('down', 'unavailable', { at: 'here' });
      expect(err.code).toBe('unavailable');
      expect(err.details).toEqual({ at: 'here' });
      expect(err.name).toBe('TransportError');
      expect(err).toBeInstanceOf(XynologError);
    });
  });
});
