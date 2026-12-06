(* The OCaml SDK's modules that no other group's table owns: the string
   enums, the selector, the records of the component schemas and of
   Protocol's tables, what its
   HTTP transport says, the bus's channels and the methods that are one
   each, the facts of tables no group writes for it, the launcher's control API,
   the held job's members that are its record's, the namespaces' module
   types, the timing a client keeps, and the tables Protocol states for its
   services; and
   the repository's LICENSE, which its package ships. Each group that owns a
   table writes the OCaml SDK's module of it itself. *)

module Enums = Enums
module Selector = Selector
module Records = Records
module Http_facts = Http_facts
module Facts = Facts
module Bus_modules = Bus_modules
module Service_tables = Service_tables
module Control = Control
module Held_job_members = Held_job_members
module Namespace_types = Namespace_types
module Client_timing = Client_timing

let files ~root (protocol : Protocol.t) =
  let spec = protocol.spec in
  let ( let* ) = Result.bind in
  let* table =
    Result.map_error
      (fun message ->
        [ { Decode.file = "protocol/specs/src"; pointer = ""; message } ])
      (Table_records.all spec)
  in
  let* typing =
    match Typing.of_spec spec ~tables:(Roots.service_tables spec) with
    | typing -> Ok typing
    | exception Definitions.Refused message ->
        Error [ { Decode.file = "protocol/specs/src"; pointer = ""; message } ]
  in
  let* enums = Enums.derive spec typing table in
  let* selector = Selector.derive spec in
  let* records = Records.derive spec typing table in
  let* held_job = Held_job_members.file spec records in
  let* namespace_types = Namespace_types.file spec typing records in
  let* codes =
    Error_codes.Table.derive ~rpc_codes:spec.tables.control_rpc_codes
      spec.tables.errors_codes
  in
  let* http = Http_facts.file codes in
  let* facts = Facts.files spec in
  let* user_field = User_stamp.field spec.tables.identifiers_kinds in
  let* bus =
    Bus.Registry.derive ~ids:spec.ids
      ~component:(Bus.Registry.component spec)
      ~user_field spec.tables.bus_registry
  in
  let* shapes = Required.derive spec in
  let* bus_modules = Bus_modules.files spec bus ~shapes:shapes.shapes in
  let* service_tables = Service_tables.files protocol in
  let* control = Control.file spec in
  let* timing = Timing.Table.derive spec.tables.client_timing in
  let license =
    In_channel.with_open_bin
      (Filename.concat root "LICENSE")
      In_channel.input_all
  in
  Ok
    (Enums.files enums @ Selector.files selector @ Records.files records
    @ (http :: control :: held_job :: namespace_types :: facts)
    @ Client_timing.files timing @ bus_modules @ service_tables
    @ [ { Output.path = "ocaml/sdk/LICENSE"; text = license } ])
