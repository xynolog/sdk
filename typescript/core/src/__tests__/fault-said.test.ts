/** What is said of a fault, held to each row of Protocol's table (`fault-said-rows.ts`). */

import { describe, it, expect } from 'vitest';
import { said } from '../fault-said';
import { FAULT_SAID_ROWS } from './fault-said-rows';

describe('said', () => {
  it.each(FAULT_SAID_ROWS)('says $words', ({ fault, words }) => {
    expect(said(fault)).toBe(words);
  });
});
