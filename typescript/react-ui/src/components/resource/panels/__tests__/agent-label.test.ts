import { describe, it, expect } from 'vitest';
import type { Agent } from '@xynolog/core';
import { renderAgentLabel } from '../agent-label';

const BOB = 'did:web:example.com:users:bob%40example.com';

describe('renderAgentLabel', () => {
  it("is the agent's name, a person's and software's alike", () => {
    const alice: Agent = {
      '@type': 'Person',
      '@id': 'did:web:example.com:users:alice%40example.com',
      name: 'Alice',
    };
    const highlighter: Agent = {
      '@type': 'Software',
      '@id': 'did:web:example.com:agents:my-highlighter',
      name: 'my-highlighter',
    };
    expect(renderAgentLabel(alice)).toBe('Alice');
    expect(renderAgentLabel(highlighter)).toBe('my-highlighter');
  });

  it('is its DID where no name is known', () => {
    expect(renderAgentLabel({ '@type': 'Person', '@id': BOB })).toBe(BOB);
    expect(renderAgentLabel({ '@type': 'Person', '@id': BOB, name: '' })).toBe(
      BOB,
    );
  });
});
