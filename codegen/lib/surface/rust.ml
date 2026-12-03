(* The Rust SDK's namespaces as their types
   (rust/sdk/src/generated/namespaces.rs, which xynolog::prelude holds): a
   trait per namespace of client/surface.json, <Namespace>Namespace, with a
   method per row, each taking the row's parameters in order and giving what
   the row's shape gives of what it returns. The client's namespaces
   implement these traits, and have no public method of their own.

   A parameter is taken as its schema's type: text and an id borrowed, any
   other value owned, and one that may be null an [Option] of that. One a
   caller need not give is an [Option] of how it is taken, an object a caller
   may leave out whole taken as its record. A callback is a borrowed [FnMut]
   of a borrowed value, [Send], since the method's future holds it across
   its awaits.

   What a shape gives is the SDK's own: a promise a [Future] of a [Result]
   (of [()], where the row returns null), a count a [Future] of a [Result] of
   an optional count, a signal a [Result] of [()], whose error is the refusal
   of a payload that cannot be written, a live query [Cached], a stream
   [Running], a delegation a [Delegation], an upload an [Upload], a worker's
   claims [Claims], and an events row the [Typed] frames of the channel the
   row observes. Every future is [Send]. *)

module M = Methods
module R = Rust_syntax
module S = Tables.Client_surface

let path = "rust/sdk/src/generated/namespaces.rs"
let refuse = Definitions.refuse

(* The names Rust and the generated file name without importing them. *)
let builtins =
  [ "String"; "Vec"; "Option"; "Result"; "bool"; "u16"; "u64"; "i64"; "f64" ]
  @ [ "str"; "Future"; "Send" ]

(* Each SDK type a shape gives, with the module that declares it. *)
let wrappers =
  [
    ("Cached", [ "crate"; "cached" ]);
    ("Running", [ "crate"; "running" ]);
    ("Delegation", [ "crate"; "namespaces" ]);
    ("Upload", [ "crate"; "transport" ]);
    ("Claims", [ "crate"; "claims" ]);
    ("Typed", [ "crate"; "bus" ]);
    ("BusFrames", [ "crate"; "event_bus" ]);
    ("XynologError", [ "crate"; "errors" ]);
  ]

(* What an [Upload] gives once awaited (rust/sdk/src/transport.rs). *)
let upload_gives = "CreateResourceResponse"
let ty name = R.Named ([ name ], [])
let generic name args = R.Named ([ name ], args)

let future output =
  R.Impl_of [ generic "Future" [ R.Binding ("Output", output) ]; ty "Send" ]

let result value = generic "Result" [ value; ty "XynologError" ]

let rec names_in = function
  | R.Named ([ name ], args) -> name :: List.concat_map names_in args
  | R.Named (_, args) -> List.concat_map names_in args
  | R.Ref (_, t) | R.Mut_ref t | R.Slice t | R.Array_of (t, _) | R.Binding (_, t)
    ->
      names_in t
  | R.Tuple_of ts | R.Impl_of ts | R.Dyn ts -> List.concat_map names_in ts
  | R.Fn_trait (ps, r) | R.Fn_mut_trait (ps, r) ->
      List.concat_map names_in ps @ Option.fold ~none:[] ~some:names_in r
  | R.Lifetime _ | R.Assoc _ -> []

let file ~kinds ~held (spec : Spec.t) (methods : M.method_ list) =
  let held_at ~what (v : M.value) = held ~what ?at:v.at v.view in
  (* How a method takes a value: text and an id borrowed, any other owned. *)
  let rec taken = function
    | R.Named ([ "String" ], []) -> R.str_ty
    | R.Named ([ name ], []) as t when List.mem name kinds -> R.Ref (None, t)
    | R.Named ([ "Option" ], [ t ]) -> generic "Option" [ taken t ]
    | t -> t
  in
  let lent = function
    | R.Named ([ "String" ], []) -> R.str_ty
    | t -> R.Ref (None, t)
  in
  let observed (m : M.method_) =
    let row =
      List.find_map
        (fun (ns : S.namespaces_item) ->
          if ns.namespace = m.namespace then
            List.find_opt
              (fun (r : S.methods_item) -> r.method_ = m.name)
              ns.methods
          else None)
        spec.tables.client_surface.namespaces
    in
    match row with
    | Some { via = Observes { observes }; _ } -> Bus.Rust.marker observes
    | _ ->
        refuse "%s: %s.%s gives events, and observes no channel" Methods.file
          m.namespace m.name
  in
  let returns (m : M.method_) =
    Printf.sprintf "%s.%s's return" m.namespace m.name
  in
  let returned (m : M.method_) =
    match m.returns with
    | Some v -> held_at ~what:(returns m) v
    | None ->
        refuse "%s: %s.%s returns nothing, and its shape gives a value"
          Methods.file m.namespace m.name
  in
  let gives (m : M.method_) =
    match (m.shape, m.returns) with
    | Promise, None -> future (result (R.Tuple_of []))
    | Promise, Some v -> future (result (held_at ~what:(returns m) v))
    | Count, _ -> future (result (generic "Option" [ ty "u64" ]))
    | Signal, _ -> result (R.Tuple_of [])
    | Cache, _ -> generic "Cached" [ returned m ]
    | Stream, _ -> generic "Running" [ returned m; ty "XynologError" ]
    | Delegation, _ -> generic "Delegation" [ returned m ]
    | Upload, _ ->
        (* An upload's wrapper is no generic: it gives what the Archivist
           answers, as transport.rs types it. *)
        if returned m <> ty upload_gives then
          refuse "%s: %s.%s is an upload, and an Upload gives %s" Methods.file
            m.namespace m.name upload_gives;
        ty "Upload"
    | Claims, _ -> ty "Claims"
    | Events, _ -> generic "Typed" [ ty (observed m); ty "BusFrames" ]
  in
  let parameter (m : M.method_) (p : M.parameter) =
    let what = Printf.sprintf "%s.%s's %s" m.namespace m.name p.name in
    let type_ =
      match p.taken with
      | Value v -> taken (held_at ~what v)
      | Spread { owner; _ } -> ty owner
      | Callback { calls; returns } ->
          R.Mut_ref
            (R.Dyn
               [
                 R.Fn_mut_trait
                   ( [ lent (held_at ~what calls) ],
                     Option.map (held_at ~what) returns );
                 ty "Send";
               ])
    in
    R.Param
      (R.snake p.name, if p.required then type_ else generic "Option" [ type_ ])
  in
  let declared (m : M.method_) =
    R.fn_ (R.snake m.name)
      ~params:(R.Self_ref :: List.map (parameter m) m.parameters)
      ~ret:(gives m) []
  in
  let traits =
    List.map
      (fun (ns : S.namespaces_item) ->
        R.Trait
          {
            doc = [ ns.docs ];
            vis = Pub;
            name = Text.pascal ns.namespace ^ "Namespace";
            fns =
              List.map declared
                (List.filter
                   (fun (m : M.method_) -> m.namespace = ns.namespace)
                   methods);
          })
      spec.tables.client_surface.namespaces
  in
  let markers =
    List.filter_map
      (fun (m : M.method_) ->
        match m.shape with Events -> Some (observed m) | _ -> None)
      methods
  in
  let used =
    List.sort_uniq String.compare
      (List.concat_map
         (function
           | R.Trait { fns; _ } ->
               List.concat_map
                 (fun (f : R.fn_) ->
                   Option.fold ~none:[] ~some:names_in f.ret
                   @ List.concat_map
                       (function R.Param (_, t) -> names_in t | _ -> [])
                       f.params)
                 fns
           | _ -> [])
         traits)
  in
  let uses =
    List.sort compare
      (List.filter_map
         (fun name ->
           if List.mem name builtins then None
           else
             Some
               ((match List.assoc_opt name wrappers with
                  | Some home -> home
                  | None when List.mem name markers -> [ "crate"; "channels" ]
                  | None -> [ "crate"; "types" ])
               @ [ name ]))
         used)
  in
  {
    Output.path;
    text =
      R.text
        ~header:
          (Banner.lines ~from_:("protocol/specs/src/" ^ Methods.file) __FILE__)
        (List.map (fun segments -> R.Use segments) uses
        @ List.concat_map (fun t -> [ R.Blank; t ]) traits);
  }
