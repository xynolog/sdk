/** Whether a channel is carried on a resource's scope. */

import type { EventName } from './bus-protocol';
import {
  RESOURCE_SCOPED_CHANNELS,
  type ResourceScopedChannel,
} from './bridged-channels';

const SCOPED: ReadonlySet<EventName> = new Set(RESOURCE_SCOPED_CHANNELS);

/** Whether `channel` is delivered on a resource's scope. */
export function isResourceScopedChannel(
  channel: EventName,
): channel is ResourceScopedChannel {
  return SCOPED.has(channel);
}
