# Haskell conformance drivers

`Main.hs` implements the shared [wire driver protocol](https://github.com/xynolog/protocol/blob/main/conformance/sdk/README.md#the-driver-protocol)
using only the public `xynolog` library. Operations run concurrently; subscriptions
register before their acknowledgements, cancellation joins abandoned work, and
EOF closes the client and its reporters. The operation census compares the actual
dispatcher with the protocol's complete operation table.

With `--worker`, it implements the shared
[worker driver protocol](https://github.com/xynolog/protocol/blob/main/conformance/worker/README.md#the-worker-driver)
over `Xynolog.Job` and `Xynolog.Worker`. Its worker is made by the first `claim`
and outlives the client: a second `open` closes the client and makes another, and
a `claim` that states no filters gives that one the worker there is. The
transport subscribes to the generated worker channel profiles. Each job is run in
a span parented by the carrier its claim's reply brought, which is ended once the
job's end is answered. An operation given `continuing` runs instead in a span
of its own, `elsewhere`, parented by that traceparent, as code serving something
else runs it. `close` stops the worker before its transport, and answers once the
worker has stopped; EOF exits without ending a held job, as the worker protocol
requires.

`LiveMain.hs` implements the live-query protocol over the public client. It
observes all thirteen query families, fresh reads and invalidation, deletion and
Mark/Yield delegation: each copy of a job is a `ready` state of its observer, and
the follower's failure a `failed` one. One storage survives close/reopen for persisted-cache
cases. `LiveQueries.hs` is generated from the refresh table. Both executables
share protocol decoding and reply formatting in `DriverProtocol.hs`.

Build them from the repository root:

```sh
make test-haskell
```

The target copies both executables to `conformance/bin`. Xynolog's implementations
file registers wire, worker and live drivers; the live tier is `parity`. Follow their setup for
the gateway, core package, Node dependencies and NATS. Run npm commands inside
Apple `container` locally.

A case's `timing` is read into the SDK's generated `ClientTiming` and
`TransportTiming`, and a worker's waits into its `ClaimOptions`; a name that
nothing the driver at hand builds holds is `misuse`. The driver uses real
monotonic time, interruptible absolute waits, independent UUIDs and random jitter.
When the harness supplies `OTEL_EXPORTER_OTLP_ENDPOINT`, the driver configures
standard OpenTelemetry providers and exporters and shuts them down before exit.
That setup belongs to this executable; the SDK library uses the host's providers.
