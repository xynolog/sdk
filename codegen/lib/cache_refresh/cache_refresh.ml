(* The cache refresh group: what a client's live queries hold, and what each
   event on the bus, the reopening of a dropped stream and an event that
   cannot be read does to them (protocol/specs/src/client/refresh.json), for
   the Go, Python, TypeScript, Haskell, OCaml, Kotlin, Rust and C# SDKs.
   Table holds the table to the registry, the gateway's API and each
   channel's events; Go, Python, Typescript, Haskell, Ocaml, Kotlin and Rust
   write it, and Csharp the queries' names. *)

module Table = Table
module Go = Go
module Python = Python
module Typescript = Typescript
module Haskell = Haskell
module Ocaml = Ocaml
module Kotlin = Kotlin
module Rust = Rust
module Csharp = Csharp

let ( let* ) = Result.bind

(* Each GET of the gateway's API, as the table names one: "GET /template". *)
let reads (spec : Spec.t) =
  List.filter_map
    (fun (template, reference) ->
      let file, _ = Decode.resolve spec.Spec.ids reference in
      match List.assoc file spec.path_items with
      | { Openapi.get = Some _; _ } -> Some ("GET " ^ template)
      | { get = None; _ } -> None)
    spec.gateway.paths

let channels ~known (bus : Bus.Registry.t) =
  Required.collect
    (List.map
       (fun (c : Bus.Registry.channel) ->
         Result.map
           (fun event ->
             let payload, enriched, stream =
               match c.shape with
               | Stored_event { payload; enriched; stream } ->
                   (Some payload, enriched, Some stream.kind)
               | Schema _ | Envelope _ | Void | Empty -> (None, false, None)
             in
             ( c.name,
               {
                 Table.event;
                 payload;
                 enriched;
                 stream;
                 scoped = c.audience = Some Bus.Registry.Scoped;
                 passing = c.delivery = Some Bus.Registry.Passing;
               } ))
           (Required.Event.channel ~known c))
       bus.channels)

let context (spec : Spec.t) =
  let registry = spec.tables.bus_registry in
  let* bus = Bus.Registry.of_spec spec in
  let* components = Required.roots spec in
  let* derivation = Required.derive_roots spec components in
  let shapes = derivation.shapes in
  let* channels =
    channels ~known:(fun name -> List.mem_assoc name shapes) bus
  in
  Ok
    {
      Table.requests =
        List.map
          (fun (o : Tables.Bus_registry.operations_item) -> o.request)
          registry.operations;
      reads = reads spec;
      channels;
      shapes;
      components;
      ids = spec.ids;
    }

let files ~root:_ ({ spec; _ } : Protocol.t) =
  let* context = context spec in
  let* t = Table.derive context spec.tables.client_refresh in
  let* rust = Rust.files spec.tables.client_refresh t in
  let* types = Kotlin_sdk.types_of spec in
  let* kotlin =
    Kotlin_sdk.written ~from_:Table.file (fun () -> Kotlin.file ~types t)
  in
  Ok
    ([ Go.file t; Python.file t; Typescript.file t ]
    @ Haskell.files t
    @ [ Ocaml.file spec.tables.client_refresh; kotlin; Csharp.file t ]
    @ rust)
