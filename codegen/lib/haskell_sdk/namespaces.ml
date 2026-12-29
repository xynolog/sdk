(* The Haskell SDK's namespaces as their types
   (generated/Xynolog/Internal/Generated/Namespaces.hs): for each method of
   client/surface.json, the type of what its function takes after its
   namespace and what it gives, <Namespace>Namespace<Method>, which the
   function is declared at and its namespace's module exports beside it. A
   test module (test/Xynolog/Internal/Generated/NamespaceMethods.hs) names
   each method of each namespace's module at its type, so one the module
   lacks fails to compile.

   A parameter is taken as the models declare its schema, or the member of
   one it is, and one a caller need not give as a [Maybe] of that, an object
   a caller may leave out whole as its record, and a thing the caller made as
   the SDK's type of it. A callback is a function to [IO] of what it returns.

   What a shape gives is the SDK's own: a promise an [IO] of its value (of
   [()], where the row returns null), or, where the value holds a read-once
   stream, which lives only as long as the reply it is read from, the value
   handed to a continuation; a count an [IO] of an optional count; a signal
   an [STM] of nothing; a live query a [Query]; a stream a [Running] whose
   reports are its value; a delegation a [Running] of the job, each time it changes; an
   upload a [Running] of its progress; a worker's claims [Claims]; and an
   events row a continuation of the stream of each event heard, or refused. *)

module H = Haskell_syntax
module M = Surface.Methods
module S = Tables.Client_surface
module T = Typing

let ( let* ) = Result.bind
let path = "haskell/sdk/generated/Xynolog/Internal/Generated/Namespaces.hs"
let name = "Xynolog.Internal.Generated.Namespaces"
let census = "Xynolog.Internal.Generated.NamespaceMethods"

(* What a type a continuation gives is called: the caller's to decide. *)
let result = "result"

(* The type each namespace's methods are of, by its namespace and method. *)
let type_name namespace method_ =
  Text.pascal namespace ^ "Namespace" ^ Text.pascal method_

let namespace_type namespace = Text.pascal namespace ^ "Namespace"

(* The SDK's module that holds the namespace and exports its methods. *)
let namespace_module namespace = "Xynolog." ^ Text.pascal namespace

(* The modules the names the types use are of: Haskell's and the
   libraries', and the SDK's own wrappers a shape gives. Any other is a
   model, which Xynolog.Types exports. *)
let imported =
  [
    ("Text", Some "Data.Text");
    ("Value", Some "Data.Aeson");
    ("Scientific", Some "Data.Scientific");
    ("STM", Some "Control.Concurrent.STM");
    ("Stream", Some "Streaming");
    ("Of", Some "Streaming");
    ("Query", Some "Xynolog.Internal.Cache");
    ("Running", Some "Xynolog.Internal.Running");
    ("Heard", Some "Xynolog.Internal.Bus");
    ("Claims", Some "Xynolog.Worker");
    ("Worker", Some "Xynolog.Worker");
    ("IO", None);
    ("Maybe", None);
    ("Bool", None);
    ("Integer", None);
    (result, None);
  ]

let refusal what = Error (Printf.sprintf "%s: %s" M.file what)

(* The SDK's type of a thing its caller hands a method. *)
let handed thing =
  match
    M.handed_type ~sdk:"Haskell"
      (function "worker" -> Some (H.T_name "Worker") | _ -> None)
      thing
  with
  | type_ -> Ok type_
  | exception T.D.Refused message -> Error message

(* The fields the models declare of the record [record]. *)
let fields (models : Models.t) record =
  match
    List.find_map
      (fun (m : H.module_) ->
        List.find_map
          (function
            | H.Record { name; params = []; fields; _ } when name = record ->
                Some fields
            | _ -> None)
          m.body)
      models.modules
  with
  | Some fields -> Ok fields
  | None -> refusal (record ^ " is no record the Haskell SDK's models declare")

(* Whether the models declare a type named [type_]. *)
let declared (models : Models.t) type_ =
  List.exists
    (fun (m : H.module_) ->
      List.exists
        (function H.All n | H.Plain n -> n = type_ | _ -> false)
        (List.concat_map H.exports m.body))
    models.modules

(* The type of the value [v], as the models declare it: a member of a
   record as its field, of what it holds where the record need not hold it;
   a whole schema by its name; a scalar the table states as the models write
   one. *)
let held (models : Models.t) ~what (v : M.value) =
  match v.at with
  | Some (record, member) -> (
      let at = record ^ "." ^ member in
      let* fields = fields models record in
      match (List.assoc_opt (H.field record member) fields, v.always) with
      | Some t, true -> Ok t
      | Some (H.T_apply ("Maybe", [ t ])), false -> Ok t
      | Some _, false -> refusal (what ^ ": " ^ at ^ " is optional, no Maybe")
      | None, _ ->
          refusal
            (what ^ ": the models declare no field " ^ H.field record member))
  | None -> (
      match models.typing.place { owner = ""; part = "" } v.view with
      | T.Named type_ when declared models type_ -> Ok (H.T_name type_)
      | T.Named type_ -> refusal (what ^ ": the models declare no " ^ type_)
      | T.Scalar s -> Ok (Models.scalar_of s)
      | _ -> refusal (what ^ " is no schema, member or scalar"))

(* Whether a value of the type [type_] holds a read-once stream: is one, or
   is a record a member of which is one. *)
let holds_stream (models : Models.t) type_ =
  let rec stream = function
    | T.Stream -> true
    | T.Named n -> (
        match (models.typing.find n).form with
        | Alias t -> stream t
        | _ -> false)
    | T.Nullable t -> stream t
    | _ -> false
  in
  match type_ with
  | H.T_name n when List.mem n models.typing.names -> (
      stream (T.Named n)
      ||
      match (models.typing.find n).form with
      | T.Record { members; _ } ->
          List.exists (fun (m : T.member) -> stream m.ty) members
      | _ -> false)
  | _ -> false

let io t = H.T_apply ("IO", [ t ])
let unit = H.T_tuple []

(* [given] handed to a continuation, which gives the caller's [result]. *)
let continued given =
  H.T_fun (H.T_fun (given, io (H.T_name result)), io (H.T_name result))

(* A method's type after its namespace, and whether it holds [result]. *)
let method_type (models : Models.t) (m : M.method_) =
  let what = m.namespace ^ "." ^ m.name in
  let returned () =
    match m.returns with
    | Some v -> held models ~what:(what ^ "'s return") v
    | None -> refusal (what ^ " returns nothing, and its shape gives a value")
  in
  let* gives =
    match (m.shape, m.returns) with
    | Promise, None -> Ok (io unit)
    | Promise, Some v ->
        let* t = held models ~what:(what ^ "'s return") v in
        Ok (if holds_stream models t then continued t else io t)
    | Count, _ -> Ok (io (H.T_apply ("Maybe", [ H.T_name "Integer" ])))
    | Signal, _ -> Ok (H.T_apply ("STM", [ unit ]))
    | Cache, _ ->
        let* t = returned () in
        Ok (H.T_apply ("Query", [ t ]))
    | Stream, _ ->
        let* t = returned () in
        Ok (io (H.T_apply ("Running", [ t; t ])))
    | Delegation, _ ->
        let* t = returned () in
        Ok (io (H.T_apply ("Running", [ H.T_name "Job"; t ])))
    | Upload, _ ->
        let* t = returned () in
        Ok (io (H.T_apply ("Running", [ H.T_name "UploadProgress"; t ])))
    | Claims, _ -> Ok (io (H.T_name "Claims"))
    | Events, _ ->
        let* t = returned () in
        Ok
          (continued
             (H.T_apply
                ( "Stream",
                  [
                    H.T_apply ("Of", [ H.T_apply ("Heard", [ t ]) ]);
                    H.T_name "IO";
                    unit;
                  ] )))
  in
  let parameter (p : M.parameter) =
    let what = what ^ "'s " ^ p.name in
    let* t =
      match p.taken with
      | Value v -> held models ~what v
      | Spread { owner; _ } -> Ok (H.T_name owner)
      | Handed { handed = thing; _ } -> handed thing
      | Callback { calls; returns } ->
          let* called = held models ~what calls in
          let* back =
            match returns with Some r -> held models ~what r | None -> Ok unit
          in
          Ok (H.T_fun (called, io back))
    in
    Ok (if p.required then t else H.T_apply ("Maybe", [ t ]))
  in
  let* taken =
    List.fold_right
      (fun p rest ->
        let* rest = rest in
        let* t = parameter p in
        Ok (t :: rest))
      m.parameters (Ok [])
  in
  let t = List.fold_right (fun a b -> H.T_fun (a, b)) taken gives in
  let rec holds_result = function
    | H.T_name n -> n = result
    | H.T_apply (_, ts) | H.T_tuple ts -> List.exists holds_result ts
    | H.T_list t | H.T_constrained (_, t) -> holds_result t
    | H.T_fun (a, b) -> holds_result a || holds_result b
    | H.T_promoted _ -> false
  in
  Ok (t, holds_result t)

let each f xs =
  List.fold_right
    (fun x found ->
      let* found = found in
      let* y = f x in
      Ok (y :: found))
    xs (Ok [])

(* The generated module of every method's type, and the test module that
   names each method at it. *)
let modules ~banner (spec : Spec.t) (models : Models.t) =
  let* methods =
    match M.derive spec with
    | methods -> Ok methods
    | exception T.D.Refused message -> Error message
  in
  let* typed =
    each
      (fun (m : M.method_) ->
        let* t, generic = method_type models m in
        let name = type_name m.namespace m.name in
        if declared models name then
          refusal (name ^ " is a model's name as well as a method's type")
        else Ok (m, name, t, generic))
      methods
  in
  let aliases =
    List.map
      (fun (_, name, t, generic) ->
        H.alias ~params:(if generic then [ result ] else []) name t)
      typed
  in
  let used = H.uses aliases in
  let* from_types =
    each
      (fun t ->
        match List.assoc_opt t imported with
        | Some _ -> Ok None
        | None when declared models t -> Ok (Some (H.Plain t))
        | None -> refusal ("the models declare no type " ^ t))
      used.types
  in
  let from_libraries =
    List.fold_left
      (fun acc (t, from) ->
        match from with
        | Some m when List.mem t used.types ->
            let items = Option.value (List.assoc_opt m acc) ~default:[] in
            (m, items @ [ H.Plain t ]) :: List.remove_assoc m acc
        | _ -> acc)
      [] imported
  in
  let types =
    {
      H.banner;
      extensions = [];
      name;
      imports =
        H.import "Xynolog.Types" ~items:(List.filter_map Fun.id from_types)
        :: List.map (fun (m, items) -> H.import m ~items) from_libraries;
      body = aliases;
    }
  in
  let namespaces =
    List.sort_uniq compare
      (List.map (fun (m : M.method_) -> m.namespace) methods)
  in
  let qualifier namespace = Text.pascal namespace in
  let named =
    List.map
      (fun ((m : M.method_), type_, _, generic) ->
        let q = qualifier m.namespace in
        H.value
          (m.namespace ^ Text.pascal m.name)
          (H.T_fun
             ( H.T_name (q ^ "." ^ namespace_type m.namespace),
               if generic then H.T_apply (q ^ "." ^ type_, [ H.T_name result ])
               else H.T_name (q ^ "." ^ type_) ))
          (H.Name (q ^ "." ^ m.name)))
      typed
  in
  let census =
    {
      H.banner;
      extensions = [];
      name = census;
      imports =
        List.map
          (fun ns -> H.import (namespace_module ns) ~qualified:(qualifier ns))
          namespaces;
      body = named;
    }
  in
  Ok (types, census)
