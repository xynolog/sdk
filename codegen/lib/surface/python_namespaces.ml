(* The Python SDK's namespaces as their types
   (python/sdk/src/xynolog/namespaces/_surface.py): a [typing.Protocol] per
   namespace of client/surface.json, <Namespace>Namespace, with a method per
   row, each taking the row's parameters in order and giving what the row's
   shape gives of what it returns. The client's namespaces are annotated with
   these protocols, and the classes behind them conform to them.

   A parameter is taken as its schema's type, a list as a sequence, which the
   method does not change. One a caller need not give takes none. An object
   a caller may leave out whole is taken member by member, each by its own
   keyword, and every parameter after it by keyword too. A callback is a
   [Callable] of its value.

   What a shape gives is the SDK's own: a promise is awaited (to None, where
   the row returns null), a count to an int or None, a signal is called
   for nothing, a live query is [Cached], a stream [Running], a delegation a
   [Delegation], an upload an [Upload], a worker's claims [Claims], and an
   events row a method that gives the channel [Typed]. *)

module M = Methods
module P = Python_syntax
module S = Tables.Client_surface

let path = "python/sdk/src/xynolog/namespaces/_surface.py"
let refuse = Definitions.refuse

let builtins =
  [ "str"; "int"; "float"; "bool"; "bytes"; "None"; "list"; "dict" ]

let builtins_module = "builtins"

(* Each SDK wrapper a shape gives, with the module that declares it. *)
let wrappers =
  [
    ("Cached", "xynolog.cached");
    ("Running", "xynolog.running");
    ("Delegation", "xynolog.namespaces.follow");
    ("Upload", "xynolog.transport");
    ("Claims", "xynolog.claims");
    ("Worker", "xynolog.claims");
    ("Typed", "xynolog.bus");
  ]

(* The SDK's type of a thing its caller hands a method. *)
let handed =
  Methods.handed_type ~sdk:"Python" (function
    | "worker" -> Some "Worker"
    | _ -> None)

let rec read_only = function
  | P.Subscript (P.Name "list", items) ->
      P.Subscript (P.Name "Sequence", read_only_items items)
  | P.Subscript (f, items) -> P.Subscript (f, read_only_items items)
  | P.Binary (a, op, b) -> P.Binary (read_only a, op, read_only b)
  | e -> e

and read_only_items (items : P.items) =
  {
    items with
    elements =
      List.map
        (fun (e : P.element) -> { e with value = read_only e.value })
        items.elements;
  }

(* A type as it is said in a class that has a method of each of these names:
   there, one that is a type's own name too is the method. *)
let rec beside named = function
  | P.Name n when List.mem n builtins && List.mem n named ->
      P.Name (builtins_module ^ "." ^ n)
  | P.Subscript (f, items) ->
      P.Subscript (beside named f, beside_all named items)
  | P.List items -> P.List (beside_all named items)
  | P.Binary (a, op, b) -> P.Binary (beside named a, op, beside named b)
  | e -> e

and beside_all named (items : P.items) =
  {
    items with
    elements =
      List.map
        (fun (e : P.element) -> { e with value = beside named e.value })
        items.elements;
  }

let file ~kinds (typing : Typing.t) (spec : Spec.t) (methods : M.method_ list) =
  let held (v : M.value) = Python_types.held typing ?at:v.at v.view in
  let returned (m : M.method_) =
    match m.returns with
    | Some v -> held v
    | None ->
        refuse "%s: %s.%s returns nothing, and its shape gives a value"
          Methods.file m.namespace m.name
  in
  let gives (m : M.method_) =
    match (m.shape, m.returns) with
    | Promise, None -> P.Name "None"
    | Promise, Some v -> held v
    | Count, _ -> P.Binary (P.Name "int", P.Or, P.Name "None")
    | Signal, _ -> P.Name "None"
    | Cache, _ -> P.sub "Cached" [ P.item (returned m) ]
    | Stream, _ -> P.sub "Running" [ P.item (returned m) ]
    | Delegation, _ -> P.Name "Delegation"
    | Upload, _ -> P.sub "Upload" [ P.item (returned m) ]
    | Claims, _ -> P.Name "Claims"
    | Events, _ -> P.sub "Typed" [ P.item (returned m) ]
  in
  let absent t = P.Binary (t, P.Or, P.Name "None") in
  let param ~required name type_ =
    if required then { P.param = Python.python name; type_; default = None }
    else
      {
        P.param = Python.python name;
        type_ = absent type_;
        default = Some P.Ellipsis;
      }
  in
  let def named (m : M.method_) =
    (* Every parameter after one taken member by member is taken by its
       keyword. *)
    let positional, keyword_only, _ =
      List.fold_left
        (fun (positional, keyword_only, spread) (p : M.parameter) ->
          let whole type_ =
            let taken = param ~required:p.required p.name type_ in
            if spread then (positional, keyword_only @ [ taken ], spread)
            else (positional @ [ taken ], keyword_only, spread)
          in
          match p.taken with
          | Spread { members; _ } ->
              ( positional,
                keyword_only
                @ List.map
                    (fun (member, v) ->
                      param ~required:false member (read_only (held v)))
                    members,
                true )
          | Value v -> whole (read_only (held v))
          | Handed { handed = thing; _ } -> whole (P.Name (handed thing))
          | Callback { calls; returns } ->
              whole
                (P.sub "Callable"
                   [
                     P.item (P.List (P.items [ P.item (held calls) ]));
                     P.item
                       (Option.fold ~none:(P.Name "None") ~some:held returns);
                   ]))
        ([], [], false) m.parameters
    in
    let takes =
      List.map (fun (p : P.param) -> { p with type_ = beside named p.type_ })
    in
    let is_async = match m.shape with Promise | Count -> true | _ -> false in
    P.Def
      {
        is_async;
        name = Python.python m.name;
        self = true;
        params = (match m.shape with Events -> [] | _ -> takes positional);
        keyword_only =
          (match m.shape with Events -> [] | _ -> takes keyword_only);
        returns = beside named (gives m);
        doc = None;
        body = [ P.Do P.Ellipsis ];
      }
  in
  let classes =
    List.map
      (fun (ns : S.namespaces_item) ->
        let own =
          List.filter
            (fun (m : M.method_) -> m.namespace = ns.namespace)
            methods
        in
        let named =
          List.map (fun (m : M.method_) -> Python.python m.name) own
        in
        P.Class
          {
            decorators = [];
            name = Text.pascal ns.namespace ^ "Namespace";
            params = [];
            bases = [ P.item (P.Name "Protocol") ];
            doc = Some (Wrapped ns.docs);
            spacing = P.Spaced;
            body = List.map (def named) own;
          })
      spec.tables.client_surface.namespaces
  in
  let rec names = function
    | P.Name n -> [ n ]
    | P.Subscript (f, items) | P.Call (f, items) ->
        names f
        @ List.concat_map (fun (e : P.element) -> names e.value) items.elements
    | P.List items | P.Tuple items ->
        List.concat_map (fun (e : P.element) -> names e.value) items.elements
    | P.Binary (a, _, b) -> names a @ names b
    | _ -> []
  in
  let used =
    List.sort_uniq String.compare
      (List.concat_map
         (function
           | P.Class { body; _ } ->
               List.concat_map
                 (function
                   | P.Def { params; keyword_only; returns; _ } ->
                       names returns
                       @ List.concat_map
                           (fun (p : P.param) -> names p.type_)
                           (params @ keyword_only)
                   | _ -> [])
                 body
           | _ -> [])
         classes)
  in
  let from_abc =
    List.filter (fun n -> List.mem n used) [ "Callable"; "Sequence" ]
  in
  let from_typing = List.filter (fun n -> List.mem n used) [ "Literal" ] in
  let schemas =
    List.filter
      (fun n ->
        not
          (List.mem n builtins
          || String.starts_with ~prefix:(builtins_module ^ ".") n
          || List.mem_assoc n wrappers || List.mem n from_abc
          || List.mem n from_typing))
      used
  in
  let identifiers, types = List.partition (fun n -> List.mem n kinds) schemas in
  let from_wrappers =
    List.filter_map
      (fun home ->
        match
          List.filter (fun (n, h) -> h = home && List.mem n used) wrappers
        with
        | [] -> None
        | ns -> Some (P.From (home, List.sort String.compare (List.map fst ns))))
      (List.sort_uniq String.compare (List.map snd wrappers))
  in
  {
    Output.path;
    text =
      P.text
        {
          header =
            Banner.python_lines
              ~from_:("protocol/specs/src/" ^ Methods.file)
              __FILE__;
          doc =
            As_is
              "The client's namespaces as client/surface.json states them: \
               each a protocol its class conforms to.";
          imports =
            [ [ P.From ("__future__", [ "annotations" ]) ] ]
            @ (if
                 List.exists
                   (String.starts_with ~prefix:(builtins_module ^ "."))
                   used
               then [ [ P.Import builtins_module ] ]
               else [])
            @ (if from_abc = [] then []
               else [ [ P.From ("collections.abc", from_abc) ] ])
            @ [
                [
                  P.From ("typing", "TYPE_CHECKING" :: "Protocol" :: from_typing);
                ];
              ];
          body =
            P.If
              ( P.Name "TYPE_CHECKING",
                [
                  P.Imports
                    [
                      (from_wrappers
                      @ (match identifiers with
                        | [] -> []
                        | ids -> [ P.From ("xynolog.identifiers", ids) ])
                      @
                      match types with
                      | [] -> []
                      | ts -> [ P.From ("xynolog.types", ts) ]);
                    ];
                ] )
            :: classes;
        };
  }
