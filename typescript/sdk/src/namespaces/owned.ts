/**
 * What the sdk's own parts need of a client that it does not expose. A client
 * exposes its namespaces as the interfaces Protocol's surface states
 * (`./surface`); the sdk's own cache persistence reaches past
 * `BrowseNamespace` to the class behind it, here, and a state unit reads the
 * timing the client was given. Nothing outside the sdk imports this module.
 */

import type { ClientTiming } from '@xynolog/core';
import type { XynologClient } from '../client';
import type { Browse } from './browse';

const browses = new WeakMap<XynologClient, Browse>();

export function ownBrowse(client: XynologClient, browse: Browse): void {
  browses.set(client, browse);
}

export function browseOf(client: XynologClient): Browse {
  const browse = browses.get(client);
  if (!browse)
    throw new Error('The sdk built no browse namespace for this client');
  return browse;
}

const timings = new WeakMap<XynologClient, ClientTiming>();

export function ownTiming(client: XynologClient, timing: ClientTiming): void {
  timings.set(client, timing);
}

export function timingOf(client: XynologClient): ClientTiming {
  const timing = timings.get(client);
  if (!timing) throw new Error('The sdk gave this client no timing');
  return timing;
}
