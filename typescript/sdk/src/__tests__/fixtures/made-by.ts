import type { Agent, UserId } from '@xynolog/core';

/** What the knowledge base sets on a resource somebody made for themself: they made it, and asked for it. */
export function madeBy(who: UserId): {
  generator: Agent;
  creator: Agent;
  wasAttributedTo: Agent;
} {
  const agent: Agent = { '@type': 'Person', '@id': who };
  return { generator: agent, creator: agent, wasAttributedTo: agent };
}
