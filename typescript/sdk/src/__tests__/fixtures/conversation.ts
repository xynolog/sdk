import {
  conversationId,
  resourceId,
  runId,
  turnId,
  userId,
} from '@xynolog/core';
import type { Conversation, ConversationRunDetail } from '@xynolog/core';

const by = {
  '@type': 'Person',
  '@id': userId('did:web:test:users:test'),
} as const;

/** A conversation as the gateway answers it, of one turn. */
export const mockConversation = (id: string): Conversation => ({
  conversationId: conversationId(id),
  title: 'Where does it begin?',
  turns: [
    {
      turnId: turnId('t-1'),
      message: {
        resourceId: resourceId('res-1'),
        contentChecksum: 'a'.repeat(64),
      },
      by,
      added: '2026-01-01T00:00:00Z',
    },
  ],
  runs: [],
});

/** A run over a conversation as the gateway answers it, open and with no tool called. */
export const mockConversationRun = (
  id: string,
  run: string,
): ConversationRunDetail => ({
  conversationId: conversationId(id),
  run: {
    runId: runId(run),
    answersTurnId: turnId('t-1'),
    given: [],
    shownFromTurnId: turnId('t-1'),
    by,
    started: '2026-01-01T00:00:00Z',
    state: 'open',
  },
  steps: [],
});
