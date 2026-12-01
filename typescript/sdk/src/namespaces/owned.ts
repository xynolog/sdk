/**
 * Each client's browse namespace as the sdk built it. A client exposes its
 * namespaces as the interfaces Protocol's surface states (`./surface`); the
 * sdk's own cache persistence reaches past `BrowseNamespace` to the class
 * behind it, here. Nothing outside the sdk imports this module.
 */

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
