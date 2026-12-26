# xynolog-protocol-data

What [Protocol](https://github.com/xynolog/protocol) prints, read into the types of [`xynolog`](https://github.com/xynolog/sdk/tree/main/python/sdk), for the tests of Xynolog's own repositories. It is in the SDK's artifact bundle, and PyPI does not hold it: a program that runs reads no Protocol.

Each function takes the root the printed tree is laid at:

```python
from pathlib import Path

import xynolog_protocol_data

rules = xynolog_protocol_data.retry_rules(Path("protocol"))
```

- A function for each table reads it as its type: the one `xynolog.types` has of it or, for a table the SDK carries no type of, one this package declares. A table that does not read as its type is refused. `TABLES` lists them.
- `schema` reads a schema by its `$id`, and `SCHEMA_IDS` lists every one.
- A function for each OpenAPI document, and one for each suite of the conformance corpus, reads it as the JSON it is.

`make generate` writes the package from Protocol's models ([`codegen/lib/loaders/python.ml`](../../codegen/lib/loaders/python.ml)), but for `_printed.py`, which reads the files.
