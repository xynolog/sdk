# Event internals

How to use the event buses from a React app is in the builder docs:
[EVENTS.md](https://github.com/xynolog/docs/blob/main/builder/react-ui/EVENTS.md). This page holds what
only someone working on react-ui itself needs.

## The wire log

With the wire log on, the page writes a line for each event it sends or
receives, and so does the gateway, so a missing line says where an event was
lost. How to turn it on and read it is in
[images/e2e/docs/bus-logging.md](https://github.com/xynolog/images/blob/main/e2e/docs/bus-logging.md).

## Gotchas in the implementation

- **Large SSE payloads can span multiple reader chunks.** The
  parser in `ActorStateUnit` holds event-assembly state across
  `reader.read()` calls. Any replacement parser must do the same,
  or events larger than the first TCP segment silently disappear.
  Pinned by `actor-state-unit.test.ts` → "reassembles an event whose
  bytes span multiple reader.read() chunks".

## Channels that never leave the page

Some channels are published on a client's own bus and never cross the wire. The
protocol's flow docs say which channels cross ([Browse](https://github.com/xynolog/protocol/blob/main/contract/flows/BROWSE.md),
[Beckon](https://github.com/xynolog/protocol/blob/main/contract/flows/BECKON.md)); this section is the other half.

### The rule: `browse:*` may cross, `nav:*` never does

`browse:*` carries domain intent (*open resource R*) and may cross a transport.
`nav:*` carries framework routing (*push path P*) and never does.

`ResourceViewerPage` is where the two meet: it subscribes to
`browse:resource-open`, calls `routes.resourceDetail(resourceId)`, and emits
`nav:push` with the result. Bridging `nav:push` instead would put host route
paths and locale prefixes on the wire, and force every remote caller (the
launcher, an agent) to know the host app's route shapes.

### Host routing (`nav:*`)

react-ui emits; the app that hosts it performs, on every page. A
`beckon:focus` that names a resource and no annotation becomes routing there
too: the app pushes `routes.resourceDetail(resourceId)` unless that resource is
already shown, whose view then scrolls to its top.

| Channel | Payload | Meaning |
|---|---|---|
| `nav:push` | `{ path, reason? }` | Navigate to a route in the app |
| `nav:external` | `{ url, resourceId?, cancelFallback }` | Navigate to an external URL |
| `nav:link-clicked` | `{ href, label? }` | A tracked link was clicked |

- **`nav:push`** is emitted by `useObservableRouter` (a wrapper around whatever
  router the host supplies), by `ResourceViewerPage` for clone, reference-link
  and entity-type-filter navigation, and by `KnowledgeBasePanel` on a
  knowledge-base switch. `reason` labels the cause: `'clone'`,
  `'reference-link'`, `'entity-type-filter'`, `'kb-switch'`.
- **`nav:external`** is emitted by `useObservableExternalNavigation`. Its
  `cancelFallback` is a live function: a subscriber that handles the navigation
  calls it to prevent the default redirect. A function cannot cross a
  transport, which is a second reason this channel stays local.
- **`nav:link-clicked`** is emitted by `ObservableLink`. Nothing subscribes to it.

react-ui emits intent rather than calling a router because it is a component
library with no router of its own: the host subscribes and translates.

### One more local signal, and one that crosses

**`browse:entity-type-clicked`** `{ entityType }` stays in the page. It is
consumed by `ResourceViewerPage`, which applies the filter by emitting
`nav:push`. Nothing in the repository emits it.

**`browse:resource-viewed`** crosses the wire. It is emitted on the viewer's
load-complete transition by `useResourceViewedReport`, gated on the same
condition as the accessibility load announcement, so "viewed" means the content
reached the screen.

### Panel and sidebar state

Panel state is not an event flow. It is held by `ShellStateUnit` and consumed
through `useShellStateUnit`:

- `activePanel$` tracks which panel is open, or `null`.
- `useShellStateUnit` persists it to `localStorage` under `activeToolbarPanel`
  and restores it as the unit's `initialPanel` on load.
- `COMMON_PANELS` (`knowledge-base`, `user`, `settings`) are available on every
  page. `RESOURCE_PANELS` (`history`, `info`, `annotations`, `collaboration`,
  `jsonld`) are available on resource viewer pages only.

How clicks and hovers on annotations coordinate the panels and the document
view is in [ANNOTATION-CLICK.md](ANNOTATION-CLICK.md).
