# Protocol-derived SDK code

`protocol/` is the SDK's sole Protocol input. It is a Git submodule, and its
revision is part of every SDK source revision. SDK builds reject an uninitialized,
mismatched, or modified submodule. They never select a sibling checkout or a
branch tip.

One generator, [`codegen/`](codegen/README.md) (`xynolog-codegen`), reads the
pinned `protocol/specs/src/` and writes the Protocol-derived files of all nine
SDKs: their types, tables and the texts the tables state. Those files are
committed, and `make generate` writes them. No build step of any SDK runs a
generator. Generated SDK code belongs to this repository, not Protocol, and it
is derived data and types only: logic stays hand-written.

Each generated file opens with the generator's banner, which names what it is
generated from and the writer that writes it again: `Generated from …; do not
edit.`, and in Go, whose tools read that line, `Code generated … DO NOT EDIT.`

## The gate

`make check-generated`, which CI's generated job runs and CI Gate waits on,
holds the committed files to the generator:

- It empties, in a copy of the checkout, every file that says it is generated,
  runs the generator into the copy, and fails on each file that differs from
  the committed one. A hand edit fails, and so does a writer that reads its
  own output.
- Its census, [`scripts/generated-census.py`](scripts/generated-census.py),
  fails on a committed file that says it is generated, or lies in a generated
  directory, that the run doesn't write; on a file the run writes that doesn't
  say it is generated; and on a build step, of each kind a generator could run
  as, that it doesn't name with its reason. A file another tool writes, such as
  a lockfile, is named there by its path with that tool, so a new one fails
  until it is named.

The census reads build configuration: npm's build and lifecycle scripts,
Cargo's build scripts and build dependencies, Gradle's plugins and tasks,
SwiftPM's plugins, MSBuild's targets, analyzers and packages, `//go:generate`,
Python's build backend and hooks, Cabal's build type and build tools, and
dune's rules, preprocessors and instrumentation. A compiler's expansion of the
source's own declarations, such as a Rust derive or C#'s `[LibraryImport]`, is
no build step: it derives code from the source, not from Protocol.

A Protocol change therefore follows one path: update the SDK's submodule pointer,
regenerate and drift-check the SDK-owned outputs, build the affected native
packages, and record that Protocol commit in the artifact manifest. Product
repositories consume those packages; they do not regenerate SDK types from a
separate Protocol checkout.

The code generator does not translate a single AST into nine languages. It
reads Protocol into typed OCaml models, validates and derives shared meaning,
then each language writer builds that language's own syntax representation and
prints it. The [Codegen guide](codegen/README.md#from-a-protocol-row-to-generated-language-code)
walks through one bus channel from its Protocol row to concrete Go and Kotlin
output.
