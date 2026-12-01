(* The Swift SDK's namespaces as their types
   (swift/sdk/Sources/Xynolog/Generated/Namespaces.swift): a protocol per
   namespace of client/surface.json, <Namespace>NamespaceProtocol, with a
   method per row, each taking the row's parameters in order and giving what
   the row's shape gives of what it returns. The client's namespaces are
   these protocols, and the structs behind them conform.

   A parameter is taken as the model of its schema, by the table's name. A
   method's first parameter is unlabelled when it is the method's only
   required one; every other is labelled by its name. One a caller need not
   give is optional, and one whose schema admits null is; a callback is a
   [@Sendable] function of its value. An object a caller may leave out whole
   is its record.

   A protocol's method states no default, so each protocol's extension gives
   its methods as a caller may call them with any of the parameters it need
   not give left out: each calls the method with nil for those.

   What a shape gives is the SDK's own: a promise its value once awaited, a
   count how many the gateway reached, nil where it kept no count, a signal
   nothing, a live query a [Cached], a stream a [Running], a delegation a
   [Delegation], an upload an [Upload], a worker's claims [Claims], and an
   events row the frames of its channel, [Typed]. A promise and a count are
   [async] and throw; a signal, a delegation and an upload throw. *)

module M = Methods
module S = Swift_syntax
module Tables_surface = Tables.Client_surface
module T = Typing

let path = "swift/sdk/Sources/Xynolog/Generated/Namespaces.swift"
let refuse = Definitions.refuse

(* What an [Upload] gives once awaited (Sources/Xynolog/HTTP/Content.swift). *)
let upload_gives = "CreateResourceResponse"
let protocol_name namespace = Text.pascal namespace ^ "NamespaceProtocol"

(* Whether a shape's method is [async], and whether it throws. *)
let effects : Tables_surface.shape -> bool * bool = function
  | Promise | Count -> (true, true)
  | Signal | Delegation | Upload -> (false, true)
  | Cache | Stream | Claims | Events -> (false, false)

(* Every subset of [l], in order, each in [l]'s order. *)
let rec subsets = function
  | [] -> [ [] ]
  | x :: rest ->
      let without = subsets rest in
      List.map (fun s -> x :: s) without @ without

let file (spec : Spec.t) (methods : M.method_ list) =
  let models =
    match Required.derive spec with
    | Ok derivation -> Swift_sdk.models spec ~shapes:derivation.shapes
    | Error errors ->
        refuse "%s"
          (String.concat "; " (List.map Decode.error_to_string errors))
  in
  Swift_sdk.Models.generate models;
  let declared = Hashtbl.length models.written in
  let typing = Typing.of_spec spec ~tables:(Roots.carried_tables spec) in
  (* [ty] as Models.swift declares it. A type it does not declare would need
     declaring here, which nothing does. *)
  let swift what ty =
    let t = Swift_sdk.Models.type_of models what ty in
    if Hashtbl.length models.written <> declared then
      refuse "%s: %s is of a type Models.swift does not declare" Methods.file
        what;
    t
  in
  (* A value's type, optional where it may be absent or its schema admits
     null. *)
  let held ~what ?(absent = false) (v : M.value) =
    let owner, part = Option.value v.at ~default:("", "") in
    let ty = typing.place { owner; part } v.view in
    let t = swift what ty in
    match ty with
    | T.Nullable _ -> S.Optional t
    | _ when absent -> S.Optional t
    | _ -> t
  in
  let returned (m : M.method_) =
    let what = Printf.sprintf "%s.%s's return" m.namespace m.name in
    match m.returns with
    | Some v -> held ~what v
    | None ->
        refuse "%s: %s.%s returns nothing, and its shape gives a value"
          Methods.file m.namespace m.name
  in
  let gives (m : M.method_) : S.type_ option =
    match (m.shape, m.returns) with
    | Promise, None | Signal, _ -> None
    | Promise, Some _ -> Some (returned m)
    | Count, _ -> Some (S.Optional (S.Named "Int"))
    | Cache, _ -> Some (S.Generic ("Cached", [ returned m ]))
    | Stream, _ -> Some (S.Generic ("Running", [ returned m ]))
    | Delegation, _ -> Some (S.Generic ("Delegation", [ returned m ]))
    | Upload, _ ->
        (* An upload's wrapper is no generic: it gives what the Archivist
           answers, as Content.swift types it. *)
        if returned m <> S.Named upload_gives then
          refuse "%s: %s.%s is an upload, and an Upload gives %s" Methods.file
            m.namespace m.name upload_gives;
        Some (S.Named "Upload")
    | Claims, _ -> Some (S.Named "Claims")
    | Events, _ -> Some (S.Generic ("Typed", [ returned m ]))
  in
  let parameter (m : M.method_) (p : M.parameter) =
    let what = Printf.sprintf "%s.%s's %s" m.namespace m.name p.name in
    let absent = not p.required in
    let type_ : S.type_ =
      match p.taken with
      | Value v -> held ~what ~absent v
      | Spread { owner; _ } ->
          let record = swift what (T.Named owner) in
          if absent then S.Optional record else record
      | Callback { calls; returns } ->
          (* An optional function type is the optional of its parentheses. *)
          S.Optional
            (S.Tuple_of
               [
                 S.Function
                   {
                     sendable = true;
                     params = [ held ~what calls ];
                     async_ = false;
                     throws = false;
                     result =
                       (match returns with
                       | None -> S.Named "Void"
                       | Some r -> held ~what r);
                   };
               ])
    in
    let only_required =
      List.filter (fun (q : M.parameter) -> q.required) m.parameters = [ p ]
    in
    let first = match m.parameters with q :: _ -> q == p | [] -> false in
    {
      S.label = (if first && only_required then Some "_" else None);
      name = p.name;
      type_;
      default = None;
    }
  in
  let requirement (m : M.method_) =
    let async, throws = effects m.shape in
    {
      S.doc = [];
      modifiers = [];
      body =
        Requirement
          {
            name = m.name;
            params = List.map (parameter m) m.parameters;
            async;
            throws;
            result = gives m;
          };
    }
  in
  (* [m] as a caller may call it with the parameters it need not give but
     [given] left out. *)
  let leaving_out (m : M.method_) given =
    let async, throws = effects m.shape in
    let kept =
      List.filter
        (fun (p : M.parameter) -> p.required || List.memq p given)
        m.parameters
    in
    let call =
      S.Call
        ( S.Name m.name,
          List.map
            (fun (p : M.parameter) ->
              let taken = parameter m p in
              {
                S.label = (if taken.label = Some "_" then None else Some p.name);
                value = (if List.memq p kept then S.Name p.name else S.Nil);
              })
            m.parameters )
    in
    let awaited = if async then S.Await call else call in
    {
      S.doc = [];
      modifiers = [ "public" ];
      body =
        Func
          {
            name = m.name;
            generics = [];
            params = List.map (parameter m) kept;
            async;
            throws;
            result = gives m;
            body =
              {
                layout = Inline;
                stmts = [ Expr (if throws then S.Try awaited else awaited) ];
              };
          };
    }
  in
  let shorter (m : M.method_) =
    let optional =
      List.filter (fun (p : M.parameter) -> not p.required) m.parameters
    in
    List.filter_map
      (fun given ->
        if List.length given = List.length optional then None
        else Some (leaving_out m given))
      (subsets optional)
  in
  let declarations (ns : Tables_surface.namespaces_item) =
    let rows =
      List.filter (fun (m : M.method_) -> m.namespace = ns.namespace) methods
    in
    let name = protocol_name ns.namespace in
    let protocol =
      {
        S.doc = [ ns.docs ];
        modifiers = [ "public" ];
        body =
          Protocol
            {
              name;
              inherits = [ S.Named "Sendable" ];
              members = List.map requirement rows;
            };
      }
    in
    match List.concat_map shorter rows with
    | [] -> [ (S.Blank, protocol) ]
    | members ->
        [
          (S.Blank, protocol);
          ( S.Blank,
            {
              S.doc = [];
              modifiers = [];
              body =
                Extension
                  { name; inherits = []; where_ = []; layout = Lines; members };
            } );
        ]
  in
  {
    Output.path;
    text =
      S.print
        {
          banner =
            Banner.lines ~from_:("protocol/specs/src/" ^ Methods.file) __FILE__;
          imports = [ { module_ = "Foundation"; testable = false } ];
          decls =
            List.concat_map declarations spec.tables.client_surface.namespaces;
        };
  }
