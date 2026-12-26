# @xynolog/protocol-data

What [Protocol](https://github.com/xynolog/protocol) prints, read into the types of [`@xynolog/core`](../core/README.md), for the tests of Xynolog's own repositories. It is in the SDK's artifact bundle, and npm does not hold it: a program that runs reads no Protocol. It reads files, so it runs in Node.

Each loader takes the root the printed tree is laid at:

```ts
import * as protocolData from '@xynolog/protocol-data';

const rules = protocolData.retryRules('protocol');
```

- A loader for each table reads it as its type: the one `@xynolog/core` has of it or, for a table the SDK carries no type of, one this package declares. A table that does not read as its type throws. `TABLES` lists them.
- `schema` reads a schema by its `$id`, and `SCHEMAS` lists every one.
- A loader for each OpenAPI document, and one for each suite of the conformance corpus, reads it as the JSON it is.
- `asStated` gives a table's value with each whole number as its text states it, where no double holds it.

`make generate` writes `src/protocol-data.ts` from Protocol's models ([`codegen/lib/loaders/typescript.ml`](../../codegen/lib/loaders/typescript.ml)). The rest is written by hand.
