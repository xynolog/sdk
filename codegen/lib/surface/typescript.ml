(* The TypeScript SDK's namespaces as their types
   (typescript/sdk/src/namespaces/surface.ts): an interface per namespace of
   client/surface.json, <Namespace>Namespace, with a member per method, each
   taking the row's parameters in order and giving what the row's shape gives
   of what it returns. The client's namespaces are these interfaces, and the
   classes behind them implement them.

   What a shape gives is the SDK's own wrapper of the row's value: a promise
   a [Promise] (of nothing, where the row returns null), a count a
   [Promise] of a number or none, a signal nothing, a live query a
   [CacheObservable], a stream a [StreamObservable], a delegation a
   [DelegationObservable], an upload an [UploadObservable], a worker's
   claims a [ClaimsObservable], and an events row a read-only property named
   <method>$, an [Observable] of each event or a refusal. Every parameter is
   taken as its schema's type, an object a caller may leave out whole as its
   record, and one a caller need not give is optional. *)

module M = Methods
module S = Tables.Client_surface
module T = Typescript_syntax
module Types = Typescript_types

let path = "typescript/sdk/src/namespaces/surface.ts"
let refuse = Definitions.refuse

(* The names types.ts and its kin declare in @xynolog/core, by what a type
   names; any other is one of TypeScript's own or the SDK's wrappers. *)
let builtins =
  [
    "string";
    "number";
    "boolean";
    "null";
    "unknown";
    "never";
    "void";
    "undefined";
    "Blob";
    "Error";
    "ReadableStream";
    "Uint8Array";
    "Promise";
  ]

(* Each SDK wrapper a shape gives, with the module that declares it. *)
let wrappers =
  [
    ("CacheObservable", "../awaitable");
    ("StreamObservable", "../awaitable");
    ("DelegationObservable", "../awaitable");
    ("UploadObservable", "../awaitable");
    ("ClaimsObservable", "../claims");
    ("Observable", "rxjs");
  ]

(* What an [UploadObservable] gives once awaited (sdk/src/awaitable.ts). *)
let upload_gives = "CreateResourceResponse"

let rec names_in (t : T.type_) =
  match t with
  | T_name n -> [ n ]
  | T_str _ | T_int _ | T_bool _ | T_typeof _ -> []
  | T_index (a, b) -> names_in a @ names_in b
  | T_generic (n, args) -> n :: List.concat_map names_in args
  | T_union ts | T_intersection ts -> List.concat_map names_in ts
  | T_cases cases -> List.concat_map (fun (c : T.case) -> names_in c.case) cases
  | T_object (_, members) ->
      List.concat_map (fun (m : T.member) -> names_in m.type_) members
  | T_index_signature t | T_keyof t | T_paren t | T_array t | T_readonly t ->
      names_in t
  | T_predicate (_, t) -> names_in t
  | T_function (params, r) ->
      List.concat_map (fun (p : T.fn_param) -> names_in p.fn_type) params
      @ names_in r
  | T_mapped { in_; value; _ } -> names_in in_ @ names_in value
  | T_conditional { check; extends; then_; else_; _ } ->
      List.concat_map names_in [ check; extends; then_; else_ ]

let file (spec : Spec.t) (methods : M.method_ list) =
  let names, _ = Types.written spec in
  (* A value's type where the row states it. A type of its own that types.ts
     does not declare would need declaring here, which nothing does. *)
  let held ~what (v : M.value) =
    let owner, part = Option.value v.at ~default:("", "") in
    let met = names.met in
    let t = Types.type_of ~names (names.typing.place { owner; part } v.view) in
    if names.met != met then
      refuse "%s: %s is of a type types.ts does not declare (%s)" Methods.file
        what
        (String.concat ", " names.met);
    t
  in
  let returns (m : M.method_) =
    Printf.sprintf "%s.%s's return" m.namespace m.name
  in
  let returned (m : M.method_) =
    match m.returns with
    | Some v -> held ~what:(returns m) v
    | None ->
        refuse "%s: %s.%s returns nothing, and its shape gives a value"
          Methods.file m.namespace m.name
  in
  let gives (m : M.method_) : T.type_ =
    match (m.shape, m.returns) with
    | Promise, None -> T_generic ("Promise", [ T_name "void" ])
    | Promise, Some v -> T_generic ("Promise", [ held ~what:(returns m) v ])
    | Count, _ ->
        T_generic
          ("Promise", [ T_union [ T_name "number"; T_name "undefined" ] ])
    | Signal, _ -> T_name "void"
    | Cache, _ -> T_generic ("CacheObservable", [ returned m ])
    | Stream, _ -> T_generic ("StreamObservable", [ returned m ])
    | Delegation, _ -> T_generic ("DelegationObservable", [ returned m ])
    | Upload, _ ->
        (* An upload's wrapper is no generic: it gives what the Archivist
           answers, as awaitable.ts types it. *)
        if returned m <> names.named upload_gives then
          refuse "%s: %s.%s is an upload, and an UploadObservable gives %s"
            Methods.file m.namespace m.name upload_gives;
        T_name "UploadObservable"
    | Claims, _ -> T_name "ClaimsObservable"
    | Events, _ ->
        T_generic ("Observable", [ T_union [ returned m; T_name "Refused" ] ])
  in
  let parameter (m : M.method_) (p : M.parameter) =
    let what = Printf.sprintf "%s.%s's %s" m.namespace m.name p.name in
    let type_ : T.type_ =
      match p.taken with
      | Value v -> held ~what v
      | Spread { owner; _ } -> names.named owner
      | Callback { calls; returns } ->
          T_function
            ( [ T.fn_param "value" (held ~what calls) ],
              Option.fold ~none:(T.T_name "void") ~some:(held ~what) returns )
    in
    T.fn_param ~optional:(not p.required) p.name type_
  in
  let member (m : M.method_) =
    match m.shape with
    | Events -> T.member ~readonly:true (Ident (m.name ^ "$")) (gives m)
    | _ ->
        T.member (Ident m.name)
          (T_function (List.map (parameter m) m.parameters, gives m))
  in
  let interfaces =
    List.map
      (fun (ns : S.namespaces_item) ->
        T.Interface
          {
            about = [ Doc_prose [ Text.Words ns.docs ] ];
            export = true;
            name = Text.pascal ns.namespace ^ "Namespace";
            members =
              List.map member
                (List.filter
                   (fun (m : M.method_) -> m.namespace = ns.namespace)
                   methods);
          })
      spec.tables.client_surface.namespaces
  in
  let used =
    List.sort_uniq compare
      (List.concat_map
         (function
           | T.Interface { members; _ } ->
               List.concat_map (fun (m : T.member) -> names_in m.type_) members
           | _ -> [])
         interfaces)
  in
  let imports =
    let from_core =
      List.filter
        (fun n -> not (List.mem n builtins || List.mem_assoc n wrappers))
        used
    in
    let by_module =
      List.fold_left
        (fun acc (name, from) ->
          if List.mem name used then
            match List.assoc_opt from acc with
            | Some ns -> (from, name :: ns) :: List.remove_assoc from acc
            | None -> (from, [ name ]) :: acc
          else acc)
        [] wrappers
    in
    List.map
      (fun (from, ns) -> T.import ~type_only:true (List.sort compare ns) from)
      (("@xynolog/core", from_core) :: List.rev by_module)
  in
  {
    Output.path;
    text =
      T.text
        {
          banner =
            Banner.typescript_lines
              ~authority:[ "protocol/specs/src/" ^ Methods.file ]
              __FILE__;
          body = imports @ interfaces;
        };
  }
