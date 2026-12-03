(* The Go SDK's namespaces as their types (go/namespaces_gen.go): an
   interface per namespace of client/surface.json, <Namespace>Namespace,
   with a method per row, each taking the row's parameters in order and
   giving what the row's shape gives of what it returns. The client's
   namespaces are these interfaces, and the types behind them implement
   them.

   A parameter is taken as package api's type of its schema, by the table's
   name but for one Go reserves ([go_name]). One a caller need not give, or
   whose schema admits null, is a pointer, nil where it is not given; a
   callback is a func of its value, nil where it is not given. An object a
   caller may leave out whole is its record.

   What a shape gives is the SDK's own: a promise is its value and an error
   (an error alone, where the row returns null), a count how many the
   gateway reached, nil where it kept no count, and an error, a signal an
   error alone, a payload that does not write, a live query a [*Cached], a
   stream a [*Running], a delegation a [*Delegation], an upload an
   [*Upload], a worker's claims [*Claims], and an events row each event
   delivered, or the failure to read one. A promise, a count, an upload and
   an events row take the call's context first. *)

module M = Methods
module G = Go_syntax
module S = Tables.Client_surface
module T = Typing

let path = "go/namespaces_gen.go"
let refuse = Definitions.refuse

(* Go's own types, which package api's are written of. *)
let builtins = [ "string"; "bool"; "int"; "float64"; "byte"; "error"; "any" ]

(* What an [*Upload] gives once waited for (go/content.go). *)
let upload_gives = "CreateResourceResponse"

(* Go's keywords, and the package every signature here names, which a
   parameter of the name would hide. *)
let reserved =
  [
    "break";
    "case";
    "chan";
    "const";
    "continue";
    "default";
    "defer";
    "else";
    "fallthrough";
    "for";
    "func";
    "go";
    "goto";
    "if";
    "import";
    "interface";
    "map";
    "package";
    "range";
    "return";
    "select";
    "struct";
    "switch";
    "type";
    "var";
    "context";
  ]

let go_name name = if List.mem name reserved then name ^ "_" else name
let context = ("ctx", G.Named "context.Context")

let file (spec : Spec.t) (methods : M.method_ list) =
  let typing = Go_types.typing spec in
  let declared = List.map fst (Go_types.declared spec) in
  (* [t] as package xynolog names it: each type package api declares by its
     package. A type package api does not declare would need declaring
     here, which nothing does. *)
  let rec qualified what (t : G.type_) : G.type_ =
    match t with
    | Named n when List.mem n builtins -> t
    | Named n when List.mem n declared -> Named ("api." ^ n)
    | (Named n | Generic (n, _)) when not (List.mem n declared) ->
        refuse "%s: %s is of %s, which package api does not declare"
          Methods.file what n
    | Generic (n, args) -> Generic ("api." ^ n, List.map (qualified what) args)
    | Slice t -> Slice (qualified what t)
    | Map (k, v) -> Map (qualified what k, qualified what v)
    | Pointer t -> Pointer (qualified what t)
    | _ -> refuse "%s: %s is of a type Go writes no name of" Methods.file what
  in
  (* A value's type, and whether its schema admits null. *)
  let held ~what (v : M.value) =
    let owner, part = Option.value v.at ~default:("", "") in
    let ty = typing.place { owner; part } v.view in
    ( qualified what (Go_types.Generate.held typing what ty),
      match ty with T.Nullable _ -> true | _ -> false )
  in
  (* Held where it may be absent: by a pointer, but a value of any type,
     which holds nil itself. *)
  let absent = function G.Named "any" as t -> t | t -> G.Pointer t in
  let value ~what ~required v =
    let t, nullable = held ~what v in
    if required && not nullable then t else absent t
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
  let pointer name args = G.Pointer (G.Generic (name, args)) in
  let gives (m : M.method_) : G.results =
    match (m.shape, m.returns) with
    | Promise, None -> Unnamed [ Named "error" ]
    | Promise, Some _ -> Unnamed [ returned m; Named "error" ]
    | Count, _ -> Unnamed [ Pointer (Named "int64"); Named "error" ]
    | Signal, _ -> Unnamed [ Named "error" ]
    | Cache, _ -> Unnamed [ pointer "Cached" [ returned m ] ]
    | Stream, _ -> Unnamed [ pointer "Running" [ returned m ] ]
    | Delegation, _ -> Unnamed [ pointer "Delegation" [ returned m ] ]
    | Upload, _ ->
        (* An upload's wrapper is no generic: it gives what the Archivist
           answers, as content.go types it. *)
        if returned m <> Named ("api." ^ upload_gives) then
          refuse "%s: %s.%s is an upload, and an Upload gives %s" Methods.file
            m.namespace m.name upload_gives;
        Unnamed [ Pointer (Named "Upload") ]
    | Claims, _ -> Unnamed [ Pointer (Named "Claims") ]
    | Events, _ ->
        Unnamed
          [
            Generic
              ( "iter.Seq2",
                [ Generic ("api.Delivered", [ returned m ]); Named "error" ] );
          ]
  in
  let parameter (m : M.method_) (p : M.parameter) =
    let what = Printf.sprintf "%s.%s's %s" m.namespace m.name p.name in
    let type_ : G.type_ =
      match p.taken with
      | Value v -> value ~what ~required:p.required v
      | Spread { owner; _ } ->
          let record = qualified what (Named owner) in
          if p.required then record else absent record
      | Callback { calls; returns } ->
          Func_type
            ( [ value ~what ~required:true calls ],
              Option.to_list (Option.map (value ~what ~required:true) returns)
            )
    in
    (go_name p.name, type_)
  in
  let method_ (m : M.method_) =
    let takes_context =
      match m.shape with
      | Promise | Count | Upload | Events -> [ context ]
      | Signal | Cache | Stream | Delegation | Claims -> []
    in
    G.method_ ~results:(gives m) (Text.pascal m.name)
      (takes_context @ List.map (parameter m) m.parameters)
  in
  let interfaces =
    List.map
      (fun (ns : S.namespaces_item) ->
        let name = Text.pascal ns.namespace ^ "Namespace" in
        G.Type
          {
            doc = G.prose (name ^ ": " ^ ns.docs);
            name;
            params = [];
            def =
              G.Interface
                (List.map method_
                   (List.filter
                      (fun (m : M.method_) -> m.namespace = ns.namespace)
                      methods));
          })
      spec.tables.client_surface.namespaces
  in
  let iter = List.exists (fun (m : M.method_) -> m.shape = S.Events) methods in
  {
    Output.path;
    text =
      G.text
        {
          header =
            G.verbatim
              ("Code generated from protocol/specs/src/" ^ Methods.file
             ^ " — DO NOT EDIT.\n\nRegenerate: make generate ("
             ^ Banner.writer __FILE__ ^ ")");
          package = "xynolog";
          imports =
            [
              "context" :: (if iter then [ "iter" ] else []);
              [ "github.com/xynolog/sdk/go/api" ];
            ];
          decls = interfaces;
        };
  }
