(* The Kotlin SDK's tables as the generator writes them, and what each writer
   refuses that no group's derivation does. A refusal a derivation makes is
   that group's to test: a union whose members declare different stamps, and
   an operation's channel on a resource's scope, in groups.ml (the bus
   registry's); a query persisted false, one with no value and one whose
   value is no component nor named member by member, in cache_refresh.ml. *)

open Xynolog_codegen
module Types = Kotlin_sdk.Types
module Refresh = Cache_refresh.Table

let case name test = Alcotest.test_case name `Quick test
let holds ~sub text = List.length (Text.split ~sub text) > 1

let contains ~sub text =
  if not (holds ~sub text) then Alcotest.failf "expected\n%s\nin\n%s" sub text

(* What [write] refuses, which must say [sub]. *)
let refuses ~sub write =
  match write () with
  | _ -> Alcotest.failf "expected a refusal saying %s" sub
  | exception Kotlin_sdk.Names.Refused message -> contains ~sub message

(* The references here name schemas by path, so they need no index of [$id]s. *)
let ids = Result.get_ok (Decode.ids [])

(* The Kotlin types of [schemas], each a component of that name. *)
let types schemas =
  Typing.make
    (Fixture.definitions schemas)
    ~roots:(List.map fst schemas) ~identifiers:[]

(* ── The channels ──────────────────────────────────────────────────────── *)

module R = Tables.Bus_registry

let docs : R.docs = { lead = []; trailing = "" }
let prose : R.event_name_item list = [ String "P." ]

let channel ?(said = docs) name schema : R.channels_item =
  Schema
    {
      channel = name;
      schema;
      validate = Some schema;
      docs = said;
      schema_docs = docs;
    }

(* A registry of one limits operation and the events [events], each a channel
   and its payload's schema, which every client hears, of which the registry
   says [said]. *)
let registry ?said events : R.t =
  let names = List.map fst events in
  let operation =
    [ "demo:limits-requested"; "demo:limits-result"; "demo:limits-failed" ]
  in
  {
    comment = "c";
    channel_order = { event_map = operation @ names; schemas = [] };
    channels =
      List.map2 channel operation
        [ "DemoRequest"; "DemoResult"; "CommandError" ]
      @ List.map (fun (name, schema) -> channel ?said name schema) events;
    operations =
      [
        {
          request = "demo:limits-requested";
          result = "demo:limits-result";
          failure = "demo:limits-failed";
          answered_by = Archivist;
          docs;
        };
      ];
    docs =
      {
        event_name = prose;
        enriched_events = prose;
        channel_schemas = prose;
        emittable_channel = prose;
      };
    in_process = { doc = prose; channels = [] };
    kind = { doc = prose; command = []; event = names };
    audience = { doc = prose; everyone = names; scoped = []; declared = [] };
    effect_ = { doc = prose; writes = [ "demo:limits-requested" ]; reads = [] };
    may_emit =
      {
        doc = prose;
        anyone = [ "demo:limits-requested" ];
        roles = [ { role = "xynolog-service"; channels = names } ];
        nobody = [];
        replies = "xynolog-service";
      };
    instrument = { doc = prose; field = "tools"; takes = []; takes_none = [] };
    trace =
      {
        meaning = "Where a relayed frame carries its trace.";
        field = "_carried";
      };
    stamps =
      {
        meaning = "The members of a payload the gateway writes.";
        emitter = "_userId";
        roles = "_roles";
      };
  }

let object_schema = Author.schema ~type_:[ Object ] ()

let schemas =
  [
    ("DemoRequest", object_schema);
    ("DemoResult", object_schema);
    ("CommandError", object_schema);
    ( "A",
      Author.schema ~type_:[ Object ]
        ~properties:
          [
            ("_userId", Author.schema ~type_:[ String ] ());
            ( "kind",
              Author.schema ~type_:[ String ] ~enum:[ String_literal "a" ] () );
          ]
        ~required:[ "kind" ] () );
    ( "B",
      Author.schema ~type_:[ Object ]
        ~properties:
          [
            ( "kind",
              Author.schema ~type_:[ String ] ~enum:[ String_literal "b" ] () );
          ]
        ~required:[ "kind" ] () );
    ( "Either",
      Author.schema
        ~one_of:
          [
            Author.schema ~ref_:(Fixture.r "./A.json") ();
            Author.schema ~ref_:(Fixture.r "./B.json") ();
          ]
        () );
  ]

(* The Channels.kt of a registry of [events], whose payloads are of
   [schemas]: written when it is called. *)
let channels_file ?(schemas = schemas) ?said events () =
  let component name =
    Option.map (Fixture.written "schema.json") (List.assoc_opt name schemas)
  in
  match
    Bus.Registry.derive ~ids ~component ~user_field:"_userId"
      (registry ?said events)
  with
  | Error errors ->
      Alcotest.fail
        (String.concat "\n" (List.map Decode.error_to_string errors))
  | Ok bus -> (Bus.Kotlin.channels_file ~types:(types schemas) bus).text

let channels =
  [
    case "a channel carries the stamps its payload declares" (fun () ->
        let text = channels_file [ ("x:a", "A"); ("x:b", "B") ] () in
        contains ~sub:{|Channel<A> = Channel("x:a", A.serializer())|} text;
        let stamps channel =
          let rec of_row = function
            | line :: rest when String.trim line = ")," -> of_row rest
            | line :: _
              when String.starts_with ~prefix:"stamps = " (String.trim line) ->
                String.trim line
            | _ :: rest -> of_row rest
            | [] -> Alcotest.failf "%s has no facts:\n%s" channel text
          in
          let rec row = function
            | line :: rest
              when String.trim line
                   = Printf.sprintf "%S to ChannelFacts(" channel ->
                of_row rest
            | _ :: rest -> row rest
            | [] -> Alcotest.failf "%s has no row:\n%s" channel text
          in
          row (String.split_on_char '\n' text)
        in
        Alcotest.(check (list string))
          "stamps"
          [ {|stamps = listOf("_userId"),|}; "stamps = emptyList()," ]
          (List.map stamps [ "x:a"; "x:b" ]));
    case "a channel's constant says what the registry says of it" (fun () ->
        let said : R.docs =
          {
            docs with
            lead =
              [
                Doc
                  {
                    doc =
                      [ String "Of it."; Object { items = [ "One."; "Two." ] } ];
                  };
              ];
          }
        in
        contains
          ~sub:
            "    /**\n\
            \     * Of it.\n\
            \     *\n\
            \     * - One.\n\
            \     * - Two.\n\
            \     */\n\
            \    @JvmField\n\
            \    public val X_A: Channel<A> = "
          (channels_file ~said [ ("x:a", "A") ] ()));
    case "a payload named as a type of xynolog.channels is refused" (fun () ->
        refuses
          ~sub:
            "x:response carries Response, which xynolog.channels names a type \
             of its own"
          (channels_file
             ~schemas:(("Response", object_schema) :: schemas)
             [ ("x:response", "Response") ]));
  ]

(* ── The refresh table ─────────────────────────────────────────────────── *)

let refresh_schemas =
  [
    ( "A",
      Author.schema ~type_:[ Object ]
        ~properties:
          [
            ( "m",
              Author.schema ~type_:[ Array ]
                ~items:(Author.schema ~type_:[ String ] ())
                () );
            ( "n",
              Author.schema ~type_:[ Object ]
                ~properties:[ ("o", Author.schema ~type_:[ String ] ()) ]
                () );
          ]
        () );
    ( "B",
      Author.schema ~type_:[ Object ]
        ~properties:[ ("n", Author.schema ~type_:[ String ] ()) ]
        () );
  ]

let query ?per ?(persisted = true) ?(members = []) ~component name :
    Refresh.query =
  (* The type the derivation gives a value is the other SDKs'; the Kotlin
     types type it again. *)
  {
    name;
    docs = String.capitalize_ascii name ^ ".";
    per;
    persisted;
    value = { component; members; type_ = Text };
  }

let held name kind : Refresh.trigger =
  {
    name;
    kind;
    docs = "";
    rows =
      [
        {
          when_ = None;
          reach = Held;
          names = List.map (fun (word, _) -> (word, None)) Refresh.named;
          carries = None;
          refetches = [];
          writes = [];
          removes = [];
        };
      ];
  }

let refresh_file queries =
  (Cache_refresh.Kotlin.file ~types:(types refresh_schemas)
     {
       queries;
       triggers = [ held "reopened" Reopened; held "unreadable" Unreadable ];
     })
    .text

let refresh =
  [
    case
      "the queries a client keeps, in the table's order, each by its key and \
       value" (fun () ->
        let text =
          refresh_file
            [
              query ~per:Resource ~component:"B" "b";
              query ~per:Filters ~persisted:false ~component:"B" "c";
              query ~members:[ "m" ] ~component:"A" "a";
            ]
        in
        contains ~sub:"    val b: Cache<ResourceId, xynolog.types.B>\n" text;
        contains
          ~sub:"    val a: Cache<String, kotlin.collections.List<String>>\n"
          text;
        if holds ~sub:"val c:" text then Alcotest.failf "c is kept:\n%s" text;
        contains
          ~sub:
            "internal val PERSISTED_QUERIES: List<KeptQuery<*, *>> = listOf(\n\
            \    KeptQuery(CacheQuery.B, ResourceId.serializer(), \
             serializer<xynolog.types.B>(), KeptCaches::b),\n\
            \    KeptQuery(CacheQuery.A, WholeKeySerializer, \
             serializer<kotlin.collections.List<String>>(), KeptCaches::a),\n\
             )\n"
          text);
    case "a persisted query kept per filters is refused" (fun () ->
        refuses ~sub:"a is persisted, and kept per filters" (fun () ->
            refresh_file [ query ~per:Filters ~component:"B" "a" ]));
    case "a persisted query kept per a resource and filters is refused"
      (fun () ->
        refuses ~sub:"a is persisted, and kept per filters" (fun () ->
            refresh_file [ query ~per:Resource_filters ~component:"B" "a" ]));
    case "a persisted value that is no one member of its component is refused"
      (fun () ->
        refuses
          ~sub:"a is persisted, and its value n.o names no one member of A"
          (fun () ->
            refresh_file [ query ~members:[ "n"; "o" ] ~component:"A" "a" ]));
  ]

let () =
  Alcotest.run "kotlin tables" [ ("channels", channels); ("refresh", refresh) ]
