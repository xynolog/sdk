(* The Haskell SDK's modules that no other group's table owns: the models of
   every schema it reads or writes, with the module that exports them, the
   schemas it validates against and the round trips its tests drive; its
   HTTP routes; its transport's facts; its bus's channels and operations,
   with each operation's failure; the launcher's control API; and its
   namespaces' methods' types ([Namespaces]). Each group that owns a table
   writes the Haskell SDK's module of it itself. *)

module Models = Models
module Companions = Companions
module Definitions = Definitions
module Http = Http
module Transport = Transport
module Channels = Channels
module Marker = Marker
module Constants = Constants
module Worker = Worker
module Control = Control
module Namespaces = Namespaces
module H = Haskell_syntax

let ( let* ) = Result.bind
let banner from_ = Banner.lines ~from_ __FILE__

(* The client types the SDK models ([Typing.D.client_types]), each read
   whole, as a writer of types reads it ([Typing.D.typed]). *)
let client_types (spec : Spec.t) =
  let typed = Typing.D.typed spec in
  Spec.all
    (List.map
       (fun name ->
         let file = Roots.client_types ^ name ^ ".json" in
         Result.map_error
           (fun message -> [ { Decode.file; pointer = ""; message } ])
           (Result.map
              (fun s -> (name, s))
              (typed (List.assoc file spec.schemas))))
       (Typing.D.client_types spec))

(* The package's manifest: its template with the model modules listed, at
   the version the committed manifest states, which scripts/sdk_version.py
   writes; and the repository's licence, which the package ships. *)
let manifest ~root module_names =
  let template = Marker.read ~root "haskell/sdk/xynolog.cabal.in" in
  let committed = Marker.read ~root "haskell/sdk/xynolog.cabal" in
  let* () =
    match
      List.find_opt
        (fun m -> Marker.count m template <> 1)
        [ "@VERSION@"; "@MODEL_MODULES@" ]
    with
    | Some m -> Error ("the manifest template states " ^ m ^ " other than once")
    | None -> Ok ()
  in
  let* version =
    match
      List.filter_map
        (fun line ->
          if String.starts_with ~prefix:"version:" line then
            Some (String.trim (Marker.drop (String.length "version:") line))
          else None)
        (String.split_on_char '\n' committed)
    with
    | [ version ] -> Ok version
    | _ -> Error "xynolog.cabal must hold exactly one top-level version line"
  in
  let replace marker by text =
    match Marker.find marker text with
    | Some i ->
        String.sub text 0 i ^ by ^ Marker.drop (i + String.length marker) text
    | None -> text
  in
  Ok
    [
      {
        Output.path = "haskell/sdk/xynolog.cabal";
        text =
          template
          |> replace "@VERSION@" version
          |> replace "@MODEL_MODULES@"
               (String.concat "\n"
                  (List.map (fun m -> "    " ^ m) module_names));
      };
      {
        Output.path = "haskell/sdk/LICENSE";
        text = Marker.read ~root "LICENSE";
      };
    ]

(* A model module the models no longer make: one in the models' directory
   that [written] does not name. It is refused rather than removed, so the
   run that drops a schema names the file to delete with it. *)
let stale ~root written =
  let directory = "haskell/sdk/generated/Xynolog/Internal/Generated/Models" in
  let on_disk =
    match Sys.readdir (Filename.concat root directory) with
    | names -> Array.to_list names
    | exception Sys_error _ -> []
  in
  match
    List.find_opt
      (fun name -> not (List.mem (directory ^ "/" ^ name) written))
      (List.sort String.compare on_disk)
  with
  | Some name -> Error ("stale generated module: " ^ directory ^ "/" ^ name)
  | None -> Ok ()

let files ~root (spec : Spec.t) =
  let refused file message = [ { Decode.file; pointer = ""; message } ] in
  let within file result = Result.map_error (refused file) result in
  let* user_field = User_stamp.field spec.tables.identifiers_kinds in
  let transport = Transport.derive ~user_field spec in
  let* http =
    within "openapi.json"
      (Http.routes ~prefix:Http.gateway_prefix ~no_content:false spec
         spec.gateway)
  in
  let* archivist =
    within "archivist/openapi.json"
      (Http.routes ~prefix:Http.archivist_prefix ~no_content:true spec
         spec.archivist)
  in
  let* bus =
    within "bus/registry.json" (Channels.derive spec.tables.bus_registry)
  in
  let* client_types = client_types spec in
  let* definitions, validated_roots =
    within "openapi.json"
      (Definitions.derive spec ~client_types
         ~http:(http.schemas @ archivist.schemas)
         ~headers:(http.headers @ archivist.headers)
         ~envelopes:bus.envelopes)
  in
  let identifiers =
    List.map
      (fun (k : Tables.Identifiers_kinds.kinds_item) -> k.schema)
      spec.tables.identifiers_kinds.kinds
  in
  let* derivation = Required.derive spec in
  let* models =
    within "openapi.json"
      (Result.bind (Schema_names.referred_places spec) (fun referred ->
           Models.generate
             ~banner:(banner "protocol/specs/src")
             ~ids:spec.ids ~sources:spec.schemas ~referred ~identifiers
             ~value_docs:(Typing.D.value_docs spec)
             ~held:(List.map fst derivation.shapes)
             definitions))
  in
  let* () =
    match
      Required.unheld ~file:"haskell/sdk/generated" models.holders
        derivation.shapes
    with
    | [] -> Ok ()
    | refusals -> Error refusals
  in
  let* () =
    within "openapi.json"
      (stale ~root
         (List.map
            (fun (m : H.module_) -> H.path ~under:"generated" m.name)
            models.modules))
  in
  let named = List.map fst definitions in
  let definition name =
    match List.assoc_opt name definitions with
    | Some s -> Ok s
    | None -> Error ("missing schema: " ^ name)
  in
  let normalize =
    Normalize.normalize spec.Spec.ids ~find:(fun r ->
        definition (Definitions.referenced r))
  in
  let* () = within "bus/registry.json" (Channels.check bus ~models:named) in
  let* limits = within "bus/registry.json" (Channels.limits bus) in
  let* readers =
    within "bus/registry.json"
      (Channels.readers bus ~normalize ~definition ~typing:models.typing
         spec.tables.errors_codes)
  in
  let* bus_event =
    within "openapi.json"
      (match Result.bind (definition "BusEventMessage") Normalize.layer with
      | Ok { properties = Some properties; _ } -> (
          match List.assoc_opt "event" properties with
          | Some (Schema { enum = Some [ String_literal event ]; _ }) ->
              Ok event
          | _ -> Error "bus event has no single name")
      | Ok _ -> Error "BusEventMessage has no properties"
      | Error e -> Error e)
  in
  let* constants = within "client/surface.json" (Constants.modules spec) in
  let* bus_log_line =
    Bus.Log_lines.vocabulary spec.tables.service_telemetry_log_lines
  in
  let* texts = Service_texts.Model.all ~root spec in
  let* held_job =
    within "client/surface.json"
      (Held_job_members.module_
         ~banner:
           (banner "protocol/specs/src/client/surface.json and client/types")
         spec models)
  in
  let* namespaces, namespace_methods =
    within "client/surface.json"
      (Namespaces.modules
         ~banner:(banner "protocol/specs/src/client/surface.json")
         spec models)
  in
  let* control =
    within "control/methods.json"
      (Control.module_
         ~banner:(banner "protocol/specs/src/control/methods.json")
         spec.tables.control_methods)
  in
  let tables =
    List.map
      (Companions.tables_module
         ~banner:(banner "the tables of protocol/specs/src")
         ~root)
      (Carried_tables.modules spec)
  in
  let* manifest =
    within "haskell/sdk/xynolog.cabal.in" (manifest ~root models.module_names)
  in
  let* validated =
    (* A root is validated as Protocol states it; what the models mint
       beside the roots, as they type it, with each place within a file they
       name once written where it is referred to. *)
    let places = Schema_names.places_in_place spec in
    let find name =
      match
        ( List.assoc_opt name validated_roots,
          List.assoc_opt name models.definitions )
      with
      | Some s, _ -> Ok s
      | None, Some s -> places s
      | None, None -> Error ("unknown schema reference: " ^ name)
    in
    let merged =
      Normalize.everywhere spec.Spec.ids ~referenced:Definitions.referenced
        ~find
    in
    (* The SDK's validator finds what a [$ref] names by a schema's name in
       the table, which names no place within a file. *)
    let place_named =
      Schema.cata
        ~boolean:(fun _ -> None)
        ~schema:(fun (l : string option Schema.layer) ->
          match l.ref_ with
          | Some (r : Decode.reference) when String.contains r.target '#' ->
              Some r.target
          | _ -> List.find_map Fun.id (Schema.children l))
    in
    Spec.all
      (List.map
         (fun (name, _) ->
           match merged name with
           | Ok s -> (
               match place_named s with
               | None -> Ok (name, s)
               | Some target ->
                   Error
                     (refused "openapi.json"
                        (name ^ ": $ref " ^ target
                       ^ " names a place within a file, which the validated \
                          table holds no schema of")))
           | Error message ->
               Error (refused "openapi.json" (name ^ ": " ^ message)))
         (List.sort
            (fun (a, _) (b, _) -> String.compare a b)
            (models.definitions @ http.headers @ archivist.headers)))
  in
  let* codes =
    Error_codes.Table.derive ~rpc_codes:spec.tables.control_rpc_codes
      spec.tables.errors_codes
  in
  let* round_trip =
    within "openapi.json"
      (Companions.round_trip_module
         ~banner:(banner "protocol/specs/src")
         ~enumerations:models.enumerations ~unions:models.unions
         ~headers:(List.map fst (http.headers @ archivist.headers))
         (List.map
            (fun (n, _) ->
              ( n,
                if List.mem n models.typing.names then
                  List.length (models.typing.find n).parameters
                else 0 ))
            models.definitions))
  in
  let unrecognized =
    Error_codes.Haskell.bus_constructor
      spec.tables.errors_codes.bus_request.unrecognized_failure
  in
  Ok
    (List.map (H.file ~under:"generated") models.modules
    @ [
        H.file ~under:"src"
          (Companions.types_module
             ~banner:(banner "protocol/specs/src")
             models.module_names);
        H.file ~under:"generated"
          (Companions.schemas_module
             ~banner:(banner "protocol/specs/src")
             ~vocabularies:(Error_codes.Table.vocabularies codes)
             validated);
        H.file ~under:"test" round_trip;
        H.file ~under:"src"
          (Http.file
             ~banner:(banner "protocol/specs/src/openapi.json and its paths")
             http ~bus_event);
        H.file ~under:"src"
          (Http.archivist_file
             ~banner:
               (banner "protocol/specs/src/archivist/openapi.json and its paths")
             archivist);
        H.file ~under:"src"
          (Transport.file
             ~banner:
               (banner
                  "client/connection-states.json, bus/registry.json and \
                   identifiers/kinds.json")
             transport);
        H.file ~under:"src"
          (Channels.channels_file
             ~banner:(banner "protocol/specs/src/bus/registry.json")
             bus ~limits);
        H.file ~under:"test"
          (Channels.round_trip_file
             ~banner:(banner "protocol/specs/src/bus/registry.json")
             bus);
        H.file ~under:"generated"
          (Channels.failure_file
             ~banner:
               (banner
                  "protocol/specs/src/bus/registry.json and \
                   protocol/specs/src/errors/codes.json")
             ~unrecognized readers);
      ]
    @ List.map (H.file ~under:"src") (control :: tables)
    @ List.map (H.file ~under:"generated") constants
    @ [
        H.file ~under:"generated" (Bus.Log_lines.haskell bus_log_line);
        H.file ~under:"generated" (Texts.module_ texts);
        H.file ~under:"generated" (Worker.file spec);
        H.file ~under:"generated" held_job;
        H.file ~under:"generated" namespaces;
        H.file ~under:"test" namespace_methods;
      ]
    @ manifest)
