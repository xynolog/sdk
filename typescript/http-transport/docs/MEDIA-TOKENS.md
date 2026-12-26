# Media tokens

An `<img>`, a media player, PDF.js and a download link are given an address and nothing else, so none of them can send an `Authorization` header. The address carries the credential itself: a media token, which opens one file of one resource and nothing more. [TRANSPORT-HTTP § An address that opens one file](https://github.com/xynolog/protocol/blob/main/contract/TRANSPORT-HTTP.md#an-address-that-opens-one-file) states the rules.

## The address

```typescript
import { getPrimaryRepresentation } from '@xynolog/core';

const checksum = getPrimaryRepresentation(resource)?.checksum;
if (client.auth && checksum !== undefined) {
  const { url, expiresInSeconds } = await client.auth.mediaUrl(resource['@id'], checksum);
  // Give url to an <img>, a player, pdfjsLib.getDocument({ url }) or an <a download>.
}
```

`checksum` is that of the representation to open: a resource can hold several files, and the address opens the one. The gateway does not look whether the resource has it: the address of a file it has not, or has no more, is a 404. `client.auth` is there on any client built with gateway operations, as one over `HttpTransport` is.

`HttpTransport.getMediaUrl` is what makes it. It asks `POST /api/tokens/media` with the bearer token, naming the resource and the checksum, and answers with a `MediaUrl`:

- **`url`** is `<base URL>/api/resources/{id}?checksum=<checksum>&token=<token>`, whole and encoded. Give it as it is.
- **`expiresInSeconds`** is how long it is good for, as the gateway says it. Count it from when the address was asked for.

Every call asks the gateway again, and nothing is kept between calls.

## While it is good

A read begun before the address ends is answered whole, and the next is a 401, which not every player reports. So a program that shows a file for longer gives its player a new address in time. `renewalDelayMs` from `@xynolog/core` says how long to wait first.

Whoever holds the address can read the file until it ends. Signing out does not end it. It can stand in a proxy's log or a browser's history, which is why it is no access token: it opens no other file, and lasts no longer than the gateway said.

## In React

`useMediaUrl` from `@xynolog/react-ui` asks for the address, and renews it for as long as the component is mounted:

```typescript
import { useMediaUrl } from '@xynolog/react-ui';

const { url, loading } = useMediaUrl(client, resourceId, checksum);
```

- `url` is `undefined` until the first answer, and `loading` says that it is on its way. With no client, a client with no `auth`, or no checksum, nothing is asked and `loading` is `false`.
- An address good for an hour is renewed after 55 minutes. A renewal that fails keeps the address there was, and is tried again ten seconds later. So is a first ask that fails.
- Each renewal gives another `url`, so what shows the file is given a new address while it shows it.

`ResourceViewerPage` calls it for what it shows by address: pictures, PDFs, audio and video. The download link calls it for a file with no viewer, or one that could not be shown. Text is read with the bearer token, by `useResourceContent`.

## What needs no address

A program that can send a header reads bytes with the bearer token: `client.browse.resourceRepresentation`, and `IContentTransport.getBinary` beneath it. Uploads do too.
