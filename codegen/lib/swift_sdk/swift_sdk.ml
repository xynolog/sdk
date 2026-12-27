(* The swift-sdk group: the Swift SDK's models of every component schema, the
   records Protocol states in its tables ([Table_records]), the client types it
   generates and the sign-in store's entry, with the tables as typed values and
   why no launcher was found
   (swift/sdk/Sources/Xynolog/Generated/Models.swift), and its test bridge
   (swift/sdk/Tests/XynologTests/Generated/TestBridge.swift). Models declares
   the schemas, Table_decls the tables, Test_bridge the bridge. *)

module Channel_facts = Channel_facts
module Models = Models
module Spec_values = Spec_values
module Table_decls = Table_decls
module Table_models = Table_models
module Test_bridge = Test_bridge
module S = Swift_syntax
module D = Definitions

let models_path = "swift/sdk/Sources/Xynolog/Generated/Models.swift"
let tables_path = "swift/sdk/Sources/Xynolog/Generated/ServiceTables.swift"
let bridge_path = "swift/sdk/Tests/XynologTests/Generated/TestBridge.swift"
let banner = Banner.lines ~from_:"protocol/specs/src" __FILE__
let import module_ = { S.module_; testable = false }

(* A service table's model: its own schema's ([Places.schema_of]), named as
   that file is. *)
let table_model table = D.stem (Places.schema_of table)

(* Each table of [Roots.carried_tables], a public constant of its schema's model,
   read from the table's text once; and the services' tables by their
   files. *)
let service_tables (protocol : Protocol.t) =
  let spec = protocol.spec in
  let tables = Roots.carried_tables spec in
  let constant table = Models.member_name (Filename.remove_extension table) in
  let read table = Yojson.Safe.to_string (Protocol.json protocol table) in
  List.map
    (fun table ->
      {
        S.doc =
          [
            Printf.sprintf "protocol/specs/src/%s, read as `%s`." table
              (table_model table);
          ];
        modifiers = [ "public" ];
        body =
          S.Property
            {
              var = false;
              name = constant table;
              type_ = Some (S.Named (table_model table));
              value =
                Some
                  (S.Call
                     ( S.Name "readTable",
                       [
                         { label = Some "file"; value = S.String table };
                         { label = None; value = S.String (read table) };
                       ] ));
            };
      })
    tables
  @ [
      {
        S.doc = [ "Every table of the services, by its file." ];
        modifiers = [ "public" ];
        body =
          S.Property
            {
              var = false;
              name = "serviceTables";
              type_ =
                Some
                  (S.Dictionary_of
                     ( S.Named "String",
                       S.Any
                         (S.Composition
                            [ S.Named "Encodable"; S.Named "Sendable" ]) ));
              value =
                Some
                  (S.Dictionary
                     ( S.Lines,
                       List.map
                         (fun table ->
                           (S.String table, S.Name (constant table)))
                         (Roots.service_tables spec) ));
            };
      };
    ]

(* The models of [spec]'s schemas, the Required table's [shapes] the
   schemas it holds a value to. *)
let models (spec : Spec.t) ~(shapes : (string * _) list) =
  let bundle = D.bundle spec in
  Models.create
    [
      Typing.of_spec spec ~tables:(Roots.carried_tables spec);
      Typing.make
        (D.alone ~ids:spec.ids ~name:"SignIn" (D.sign_in spec))
        ~roots:[ "SignIn" ] ~identifiers:[];
    ]
    ~schema:bundle.definitions.schema ~held:(List.map fst shapes)

(* The two files, as Swift. *)
let swift_files (protocol : Protocol.t) =
  let spec = protocol.spec in
  let ( let* ) = Result.bind in
  let* derivation = Required.derive spec in
  let* timing = Timing.Table.derive spec.tables.client_timing in
  let* codes =
    Error_codes.Table.derive ~rpc_codes:spec.tables.control_rpc_codes
      spec.tables.errors_codes
  in
  let* user_field = User_stamp.field spec.tables.identifiers_kinds in
  match
    let bundle = D.bundle spec in
    let models = models spec ~shapes:derivation.shapes in
    let identifiers =
      List.sort String.compare
        (List.map
           (fun (k : Tables.Identifiers_kinds.kinds_item) -> k.schema)
           spec.tables.identifiers_kinds.kinds)
    in
    let tables =
      Table_decls.declarations models ~spec ~view:bundle.view
        ~shapes:derivation.shapes ~timing ~codes ~user_field
    in
    Models.generate models;
    let models_file =
      {
        S.banner;
        imports = [ import "Foundation" ];
        decls =
          List.map (fun d -> (S.Blank, d)) (Models.declarations models)
          @ List.mapi
              (fun i d -> ((if i = 0 then S.Blank else S.Line), d))
              tables;
      }
    in
    let bridge =
      {
        S.banner;
        imports =
          [
            import "Foundation";
            import "Testing";
            { module_ = "Xynolog"; testable = true };
          ];
        decls = Test_bridge.decls ~models ~identifiers;
      }
    in
    let tables_file =
      {
        S.banner =
          Banner.lines ~from_:"the services' tables of protocol/specs/src"
            __FILE__;
        imports = [ import "Foundation" ];
        decls = List.map (fun d -> (S.Blank, d)) (service_tables protocol);
      }
    in
    [
      (models_path, models_file);
      (tables_path, tables_file);
      (bridge_path, bridge);
    ]
  with
  | files -> Ok files
  | exception D.Refused message ->
      Error [ { Decode.file = "openapi.json"; pointer = ""; message } ]

let files ~root:_ protocol =
  Result.map
    (List.map (fun (path, file) -> { Output.path; text = S.print file }))
    (swift_files protocol)
