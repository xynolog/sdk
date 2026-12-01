(* The C# SDK's namespaces as their types
   (csharp/sdk/src/Xynolog/Generated/Namespaces.g.cs): an interface per
   namespace of client/surface.json, I<Namespace>Namespace, with a method per
   row, each taking the row's parameters in order and giving what the row's
   shape gives of what it returns. The client's namespaces are these
   interfaces, and the classes behind them implement them.

   A parameter is taken as the model of its schema, by the table's name but
   for one C# reserves, which takes a trailing underscore. One a caller need
   not give is nullable, null where it is not given, and one whose schema
   admits null is nullable; a callback is an [Action] or a [Func] of its
   value. An object a caller may leave out whole is its record.

   What a shape gives is the SDK's own: a promise a [Task] (of its value,
   where the row returns one), a count a [Task] of how many the gateway
   reached, null where it kept no count, a signal nothing, a live query a
   [Cached], a stream a [Running], a delegation a [Delegation], an upload an
   [Upload], a worker's claims [Claims], and an events row each event heard,
   or the frame refused. A promise and a count are named for it, with
   [Async]. A promise, a count, an upload and an events row take a
   [CancellationToken] last. *)

module M = Methods
module C = Csharp_syntax
module S = Tables.Client_surface
module T = Typing

let path = "csharp/sdk/src/Xynolog/Generated/Namespaces.g.cs"
let refuse = Definitions.refuse

(* What an [Upload] gives once awaited (Xynolog/Upload.cs). *)
let upload_gives = "CreateResourceResponse"
let sdk name = C.T ("global::Xynolog." ^ name)
let task = "global::System.Threading.Tasks.Task"

let cancellation =
  {
    C.by = `Optional C.Default;
    type_ = C.T "global::System.Threading.CancellationToken";
    name = "cancellation";
  }

let csharp_name name = if List.mem name C.keywords then name ^ "_" else name

let file (spec : Spec.t) (methods : M.method_ list) =
  let models =
    match Csharp_sdk.models spec with
    | Ok (_, models) -> models
    | Error errors ->
        refuse "%s"
          (String.concat "; " (List.map Decode.error_to_string errors))
  in
  let typing = Typing.of_spec spec ~tables:(Roots.carried_tables spec) in
  (* A value's type, nullable where it may be absent or its schema admits
     null. *)
  let held ?(absent = false) (v : M.value) =
    let owner, part = Option.value v.at ~default:("", "") in
    let ty = typing.place { owner; part } v.view in
    let t = models.held v.at ty in
    match ty with
    | T.Nullable _ -> C.Nullable t
    | _ when absent -> C.Nullable t
    | _ -> t
  in
  let returned (m : M.method_) =
    match m.returns with
    | Some v -> held v
    | None ->
        refuse "%s: %s.%s returns nothing, and its shape gives a value"
          Methods.file m.namespace m.name
  in
  let gives (m : M.method_) : C.type_ =
    match (m.shape, m.returns) with
    | Promise, None -> C.T task
    | Promise, Some _ -> C.Generic (task, [ returned m ])
    | Count, _ -> C.Generic (task, [ C.Nullable (C.T "int") ])
    | Signal, _ -> C.T "void"
    | Cache, _ -> C.Generic ("global::Xynolog.Cached", [ returned m ])
    | Stream, _ -> C.Generic ("global::Xynolog.Running", [ returned m ])
    | Delegation, _ -> C.Generic ("global::Xynolog.Delegation", [ returned m ])
    | Upload, _ ->
        (* An upload's wrapper is no generic: it gives what the Archivist
           answers, as Upload.cs types it. *)
        if returned m <> C.T ("global::Xynolog.Types." ^ upload_gives) then
          refuse "%s: %s.%s is an upload, and an Upload gives %s" Methods.file
            m.namespace m.name upload_gives;
        sdk "Upload"
    | Claims, _ -> sdk "Claims"
    | Events, _ ->
        C.Generic
          ( "global::System.Collections.Generic.IAsyncEnumerable",
            [ C.Generic ("global::Xynolog.Heard", [ returned m ]) ] )
  in
  let parameter (m : M.method_) (p : M.parameter) =
    let absent = not p.required in
    let type_ : C.type_ =
      match p.taken with
      | Value v -> held ~absent v
      | Spread { owner; _ } ->
          let record = models.held None (T.Named owner) in
          if absent then C.Nullable record else record
      | Callback { calls; returns } ->
          C.Nullable
            (match returns with
            | None -> C.Generic ("global::System.Action", [ held calls ])
            | Some r -> C.Generic ("global::System.Func", [ held calls; held r ]))
    in
    {
      C.by = (if absent then `Optional C.Null else `Value);
      type_;
      name = csharp_name p.name;
    }
  in
  let member (m : M.method_) =
    let taken = List.map (parameter m) m.parameters in
    (* C# gives an optional parameter after every required one. *)
    ignore
      (List.fold_left
         (fun optional (p : C.param) ->
           match p.by with
           | `Optional _ -> true
           | _ when optional ->
               refuse
                 "%s: %s.%s takes %s after a parameter a caller need not give"
                 Methods.file m.namespace m.name p.name
           | _ -> optional)
         false taken);
    let named, cancels =
      match m.shape with
      | Promise | Count -> (Text.pascal m.name ^ "Async", true)
      | Upload | Events -> (Text.pascal m.name, true)
      | Signal | Cache | Stream | Delegation | Claims ->
          (Text.pascal m.name, false)
    in
    C.Method
      {
        modifiers = [ Public ];
        returns = gives m;
        name = named;
        params = (taken @ if cancels then [ cancellation ] else []);
        body = Declared;
      }
  in
  let interfaces =
    List.map
      (fun (ns : S.namespaces_item) ->
        C.Type
          {
            attributes = [];
            modifiers = [ Public ];
            kind = Interface;
            name = "I" ^ Text.pascal ns.namespace ^ "Namespace";
            generics = [];
            params = None;
            base = None;
            body =
              Some
                ( Packed,
                  List.map member
                    (List.filter
                       (fun (m : M.method_) -> m.namespace = ns.namespace)
                       methods) );
          })
      spec.tables.client_surface.namespaces
  in
  {
    Output.path;
    text =
      C.text
        {
          header =
            [
              "Generated from protocol/specs/src/" ^ Methods.file
              ^ "; do not edit.";
              "Regenerate: make generate (" ^ Banner.writer __FILE__ ^ ")";
            ];
          nullable = true;
          usings = [];
          namespace = "Xynolog.Namespaces";
          decls = interfaces;
        };
  }
