# XynologProtocolData

What [Protocol](https://github.com/xynolog/protocol) prints, read into the types of [`Xynolog`](https://github.com/xynolog/sdk/tree/main/swift/sdk), for the tests of Xynolog's own repositories. It is in the SDK's artifact bundle, and no release publishes it: an app that runs reads no Protocol.

The bundle holds two Swift packages, `sdk-swift` and `protocol-data`. Unpack them into one directory, since this one takes the other from beside it. A package whose tests read Protocol then names both, and gives the reader to its tests' target alone:

```swift
.package(path: "packages/sdk-swift"),
.package(path: "packages/protocol-data"),
```

```swift
.product(name: "XynologProtocolData", package: "protocol-data")
```

Each function takes the root the printed tree is laid at:

```swift
import Foundation
import XynologProtocolData

let rules = try ProtocolData.retryRules(URL(fileURLWithPath: "protocol"))
```

- A function for each table reads it as its type: the one `Xynolog` has of it or, for a table the SDK carries no type of, one `ProtocolData` declares. A table that does not read as its type is refused. `tables` lists them.
- `schema` reads a schema by its `$id`, and `schemaIds` lists every one.
- A function for each OpenAPI document, and one for each suite of the conformance corpus, reads it as the JSON it is.

It builds in debug, as tests do. It reads with what the SDK keeps internal, so a release build refuses it.

`make generate` writes the package's sources from Protocol's models ([`codegen/lib/loaders/swift.ml`](https://github.com/xynolog/sdk/blob/main/codegen/lib/loaders/swift.ml)), but for `PrintedTree.swift`, which reads the files.
