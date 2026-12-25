import type { Agent } from '@xynolog/core';

/**
 * What an agent goes by: its `name`, what its profile says it is called,
 * filled in when the record is read, or its `@id` where no name is known.
 */
export function renderAgentLabel(agent: Agent): string {
  return agent.name || agent['@id'];
}
