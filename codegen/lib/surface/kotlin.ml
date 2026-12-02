(* The Kotlin SDK's namespaces as their types
   (kotlin/sdk/src/generated/kotlin/xynolog/namespaces/Namespaces.kt): an
   interface per namespace of client/surface.json, <Namespace>Namespace,
   with a member per method, each taking the row's parameters in order and
   giving what the row's shape gives of what it returns. The classes behind
   the client's namespaces implement them.

   A parameter is taken as the type the SDK's models give its schema. One a
   caller need not give is nullable, null where it is not given, and one
   whose schema admits null is nullable; a callback is a function of its
   value. An object a caller may leave out whole is its record.

   What a shape gives is the SDK's own: a promise is a suspending call of
   its value (of nothing, where the row returns null), a count a suspending
   call of how many the gateway reached, null where it kept no count, a
   signal nothing, a live query a [Cached], a stream a [Running], a
   delegation a [Delegation], an upload an [Upload], a worker's claims
   [Claims], and an events row a [Typed] of each event. A promise and a count
   are each also <method>Future, for Java: the same call as a
   [CompletableFuture], a callback a [Consumer]. *)

module M = Methods
module K = Kotlin_syntax
module S = Tables.Client_surface
module T = Typing
module Types = Kotlin_sdk.Types

let package = "xynolog.namespaces"
let path = Kotlin_sdk.path package "Namespaces"
let refuse = Definitions.refuse

(* Each type a shape gives, or a Java twin takes, with the package that
   declares it. *)
let wrappers =
  [
    ("Cached", "xynolog.cache");
    ("Running", "xynolog");
    ("Delegation", "xynolog");
    ("Upload", "xynolog.transport");
    ("Claims", "xynolog.jobs");
    ("Typed", "xynolog.bus");
    ("CompletableFuture", "java.util.concurrent");
    ("Consumer", "java.util.function");
  ]

(* Kotlin's own types, and the first part of a name written in full. *)
let unimported = [ "String"; "Boolean"; "Long"; "Unit"; "kotlin"; "xynolog" ]

(* What an [Upload] gives once awaited (transport/Content.kt). *)
let upload_gives = "CreateResourceResponse"

let written (spec : Spec.t) (methods : M.method_ list) =
  let types_spec =
    match Kotlin_sdk.spec_of spec with
    | Ok types_spec -> types_spec
    | Error message -> refuse "%s" message
  in
  let typing =
    Typing.of_spec spec ~tables:(Kotlin_sdk.Service_tables.tables spec)
  in
  let st = Types.state types_spec in
  let declared =
    (Types.wire_number :: List.map fst (Types.generate types_spec).types)
    @ Types.identifiers types_spec
  in
  (* A value's type, and whether its schema admits null. *)
  let held ~what (v : M.value) =
    let owner, part = Option.value v.at ~default:("", "") in
    let ty = typing.place { owner; part } v.view in
    (Types.type_of st what ty, match ty with T.Nullable _ -> true | _ -> false)
  in
  let value ~what ~required v =
    let t, nullable = held ~what v in
    if required && not nullable then t else K.Nullable t
  in
  let returns (m : M.method_) =
    Printf.sprintf "%s.%s's return" m.namespace m.name
  in
  let returned (m : M.method_) =
    match m.returns with
    | Some v -> value ~what:(returns m) ~required:true v
    | None ->
        refuse "%s: %s.%s returns nothing, and its shape gives a value"
          Methods.file m.namespace m.name
  in
  (* What a call gives, and whether it suspends. *)
  let gives (m : M.method_) =
    let wrapped name = K.Generic (name, [ returned m ]) in
    match (m.shape, m.returns) with
    | Promise, None -> (None, true)
    | Promise, Some _ -> (Some (returned m), true)
    | Count, _ -> (Some (K.Nullable (K.Type "Long")), true)
    | Signal, _ -> (Some (K.Type "Unit"), false)
    | Cache, _ -> (Some (wrapped "Cached"), false)
    | Stream, _ -> (Some (wrapped "Running"), false)
    | Delegation, _ -> (Some (wrapped "Delegation"), false)
    | Upload, _ ->
        (* An upload's wrapper is no generic: it gives what the Archivist
           answers, as Content.kt types it. *)
        if returned m <> K.Type upload_gives then
          refuse "%s: %s.%s is an upload, and an Upload gives %s" Methods.file
            m.namespace m.name upload_gives;
        (Some (K.Type "Upload"), false)
    | Claims, _ -> (Some (K.Type "Claims"), false)
    | Events, _ -> (Some (wrapped "Typed"), false)
  in
  (* A parameter, its callback taken as Kotlin calls one, or as Java does. *)
  let parameter ~java (m : M.method_) (p : M.parameter) =
    let what = Printf.sprintf "%s.%s's %s" m.namespace m.name p.name in
    let type_ =
      match p.taken with
      | Value v -> value ~what ~required:p.required v
      | Spread { owner; _ } ->
          let record = K.Type (Types.named st owner) in
          if p.required then record else K.Nullable record
      | Callback { returns = Some _; _ } ->
          refuse
            "%s: %s is a callback that returns a value, which Java takes as no \
             Consumer"
            Methods.file what
      | Callback { calls; returns = None } ->
          let calls = value ~what ~required:true calls in
          K.Nullable
            (if java then K.Generic ("Consumer", [ calls ])
             else K.Function_type ([ calls ], K.Type "Unit"))
    in
    K.param ?default:(if p.required then None else Some K.Null) p.name type_
  in
  let members (m : M.method_) =
    let gives, suspend = gives m in
    let kotlin =
      K.abstract_function ~visibility:K.Public ~suspend
        ~params:(List.map (parameter ~java:false m) m.parameters)
        ?returns:gives m.name
    in
    if suspend then
      [
        kotlin;
        K.abstract_function
          ~about:(K.Doc ("`" ^ m.name ^ "`, for Java."))
          ~visibility:K.Public
          ~params:(List.map (parameter ~java:true m) m.parameters)
          ~returns:
            (K.Generic
               ( "CompletableFuture",
                 [ Option.value gives ~default:(K.Type "Unit") ] ))
          (m.name ^ "Future");
      ]
    else [ kotlin ]
  in
  let interfaces =
    List.map
      (fun (ns : S.namespaces_item) ->
        K.class_ ~about:(K.Doc ns.docs) ~visibility:K.Public
          ~members:
            (List.concat_map members
               (List.filter
                  (fun (m : M.method_) -> m.namespace = ns.namespace)
                  methods))
          K.Interface
          (Text.pascal ns.namespace ^ "Namespace"))
      spec.tables.client_surface.namespaces
  in
  let import name =
    match List.assoc_opt name wrappers with
    | Some from -> Some (from ^ "." ^ name)
    | None when List.mem name unimported -> None
    | None when List.mem name declared -> (
        match Types.imports_of types_spec (K.Type name) with
        | [ one ] -> Some one
        | _ -> refuse "%s: %s is imported from no one package" path name)
    | None ->
        refuse "%s: %s is of a type the SDK's models do not declare"
          Methods.file name
  in
  {
    Output.path;
    text =
      K.text
        {
          banner =
            Banner.lines ~from_:("protocol/specs/src/" ^ Methods.file) __FILE__;
          file_annotations = [];
          package;
          imports = List.filter_map import (K.referenced interfaces);
          decls = interfaces;
        };
  }

(* [written], a refusal of the SDK's models one of the table's. *)
let file spec methods =
  try written spec methods
  with Kotlin_sdk.Names.Refused message -> refuse "%s" message
