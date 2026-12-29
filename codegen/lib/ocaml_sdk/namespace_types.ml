(* The OCaml SDK's namespaces as their types (ocaml/sdk/lib/namespace_types.ml):
   for each namespace of client/surface.json a module type, of a value per
   method, which takes the client and the row's parameters and gives what
   its shape gives of what it returns. The client's interface (client.mli)
   holds each namespace's module to its module type, so a method the module
   lacks, or one of another type, fails to compile.

   A value is of the type Records states it as ([Records.derive]): a member
   of a record as the record's field holds it, of what it holds where the
   record need not hold it; a whole schema as its record, a kind of id as its
   [Identifiers] module, a string enum as its [Enums] one, and a scalar as its
   OCaml type. The module opens [Records], so a record's type is written as
   Records writes it.

   A parameter a caller need not give is optional ([?name]); one of a type
   another of the row's required parameters is of too is labelled ([~name]);
   any other is positional, after the optional ones. A row that takes
   optional parameters and nothing positional after them takes [()] last, so
   they can be left out. A thing the caller made is of the SDK's type of it, and
   a callback is a function to what it returns.

   What a shape gives is the SDK's own: a promise a result of its value (of
   [unit], where the row returns null), or, where the value holds a
   read-once stream, which lives only as long as the reply it is read from,
   the result of the reader it is handed to; a count a result of an optional
   count; a signal nothing; a live query a [Client_core.query] of its value;
   a stream a [Running.t] of its result; a delegation the job each time it
   changes, its failure and its end handed to callbacks, until released; an upload an
   [Upload.t] of its value, its progress handed to a callback; a worker's
   claims [Claims.t]; and an events row each event handed to a callback,
   until unsubscribed. *)

module O = Ocaml_syntax
module M = Surface.Methods
module T = Typing

let ( let* ) = Result.bind
let path = "ocaml/sdk/lib/namespace_types.ml"

(* The SDK's type of a thing its caller hands a method. *)
let handed thing =
  match
    M.handed_type ~sdk:"OCaml"
      (function "worker" -> Some (O.type_ "Worker.t") | _ -> None)
      thing
  with
  | type_ -> Ok type_
  | exception T.D.Refused message -> Error message

(* The module type of each namespace, and the value of each method. *)
let module_type namespace = Text.pascal namespace
let value_name method_ = Records.field_name method_
let refusal what = Error (Printf.sprintf "%s: %s" M.file what)
let failure = O.type_ "Request_failure.t"
let result t = O.type_ "result" ~args:[ t; failure ]
let unit = O.type_ "unit"
let callback given = O.arrow given unit

(* The record Records writes of the schema [name]: a component's, one stated
   in place within one, or a table's. *)
let record_of (entries, tabled) name =
  match
    List.find_opt
      (fun (e : Records.entry) -> e.module_ = Enums.module_name name)
      (entries : Records.entry list)
  with
  | Some e -> Some (`Entry e)
  | None ->
      List.find_map
        (fun (t : Records.tabled) ->
          if t.module_ = Enums.module_name name then Some (`Tabled t) else None)
        tabled

(* The type of a whole schema named [name]. *)
let named records (typing : T.t) ~what name =
  match ((typing.find name).form, record_of records name) with
  | T.Identifier _, _ ->
      Ok (O.type_ ("Identifiers." ^ Identifiers.Ocaml.module_name name ^ ".t"))
  | _, Some (`Entry e) -> Ok (O.type_ (e.module_ ^ ".t"))
  | _, Some (`Tabled t) -> Ok (O.type_ (t.module_ ^ ".t"))
  | T.Enum { base = Some (T.Text _); _ }, None ->
      Ok (O.type_ ("Enums." ^ Enums.module_name name ^ ".t"))
  | T.Alias (T.Scalar s), None | T.Enum { base = Some s; _ }, None ->
      Ok (Records.held_type (Records.scalar_of s))
  | _ -> refusal (what ^ ": Records writes no type of " ^ name)

(* The kind of id the member [v] is of [record], where it is one, and whether
   it may be null: a record of the components holds one as its text. *)
let identifier (typing : T.t) record member (v : M.value) =
  let kind = function
    | T.Named name -> (
        match (typing.find name).form with
        | T.Identifier _ -> Some name
        | _ -> None)
    | _ -> None
  in
  match typing.place { owner = record; part = member } v.view with
  | T.Nullable ty when v.always ->
      Option.map (fun name -> (name, true)) (kind ty)
  | ty -> Option.map (fun name -> (name, false)) (kind ty)

(* How [holder]'s member is held, an enum stated in place named within
   [holder]'s module, where Records writes it. *)
let rec within holder : Records.held -> Records.held = function
  | Stated e -> Stated { e with module_ = holder ^ "." ^ e.module_ }
  | List_of h -> List_of (within holder h)
  | Map_of h -> Map_of (within holder h)
  | Enum_map_of (m, h) -> Enum_map_of (m, within holder h)
  | Nullable h -> Nullable (within holder h)
  | (Text | Bool | Int | Float | Enum _ | Record _ | Union _ | Tabled _ | Raw)
    as h ->
      h

(* The type of a value a row names, as Records holds it, but a kind of id
   as its [Identifiers] module. *)
let held records (typing : T.t) ~what (v : M.value) =
  match v.at with
  | Some (record, member) -> (
      let at = record ^ "." ^ member in
      match (identifier typing record member v, record_of records record) with
      | Some (name, nullable), _ ->
          let* t = named records typing ~what name in
          Ok (if nullable then O.type_ "option" ~args:[ t ] else t)
      | None, written -> (
          match written with
          | Some (`Entry { shape = Object { members; _ }; module_; _ }) -> (
              match
                List.find_opt
                  (fun (f : Records.held_member) -> f.member.wire = member)
                  members
              with
              | Some { held = Raw; _ } ->
                  refusal (what ^ ": " ^ at ^ " is raw JSON, of no type")
              | Some { held; nullable = true; member = { required = true; _ } }
                ->
                  Ok
                    (O.type_ "option"
                       ~args:[ Records.held_type (within module_ held) ])
              | Some { held; _ } -> Ok (Records.held_type (within module_ held))
              | None -> refusal (what ^ ": " ^ at ^ " is no member"))
          | Some (`Tabled { form = Fields { fields; _ }; _ }) -> (
              match
                List.find_opt
                  (fun (f : Records.field) -> f.json = member)
                  fields
              with
              | Some f when f.required && f.nullable ->
                  Ok (O.type_ "option" ~args:[ Records.base_type f.base ])
              | Some f -> Ok (Records.base_type f.base)
              | None -> refusal (what ^ ": " ^ at ^ " is no member"))
          | _ -> refusal (what ^ ": " ^ record ^ " is no record Records writes")
          ))
  | None ->
      let rec type_of = function
        | T.Named name -> named records typing ~what name
        | T.Scalar s -> Ok (Records.held_type (Records.scalar_of s))
        | T.List item ->
            let* item = type_of item in
            Ok (O.type_ "list" ~args:[ item ])
        | _ -> refusal (what ^ " is no schema, member, scalar or list of one")
      in
      type_of (typing.place { owner = ""; part = "" } v.view)

(* Whether the value a row returns holds a read-once stream. *)
let holds_stream (typing : T.t) (v : M.value) =
  match v.at with
  | Some _ -> false
  | None ->
      T.holds typing
        (function T.Stream -> true | _ -> false)
        (typing.place { owner = ""; part = "" } v.view)

let each f xs =
  List.fold_right
    (fun x found ->
      let* found = found in
      let* y = f x in
      Ok (y :: found))
    xs (Ok [])

(* What a method gives, after what it takes: the arguments its shape adds
   last, and its result. *)
let gives records typing (m : M.method_) ~what =
  let returned () =
    match m.returns with
    | Some v -> held records typing ~what:(what ^ "'s return") v
    | None -> refusal (what ^ " returns nothing, and its shape gives a value")
  in
  match (m.shape, m.returns) with
  | Promise, None -> Ok ([], result unit)
  | Promise, Some v when holds_stream typing v ->
      let* t = returned () in
      let read = O.type_var "a" in
      Ok ([ (Asttypes.Nolabel, O.arrow t read) ], result read)
  | Promise, Some _ ->
      let* t = returned () in
      Ok ([], result t)
  | Count, _ -> Ok ([], result (O.type_ "option" ~args:[ O.type_ "int" ]))
  | Signal, _ -> Ok ([], unit)
  | Cache, _ ->
      let* t = returned () in
      Ok ([], O.type_ "Client_core.query" ~args:[ t ])
  | Stream, _ ->
      let* t = returned () in
      Ok ([], O.type_ "Running.t" ~args:[ result t ])
  | Delegation, _ ->
      Ok
        ( [
            (Asttypes.Labelled "on_report", callback (O.type_ "Job.t"));
            ( Asttypes.Labelled "on_failure",
              callback (O.type_ "Delegation.failure") );
            (Asttypes.Labelled "on_close", callback unit);
            (Asttypes.Nolabel, unit);
          ],
          O.type_ "Delegation.release" )
  | Upload, _ ->
      let* t = returned () in
      let* progress =
        named records typing ~what:(what ^ "'s progress") "UploadProgress"
      in
      Ok
        ( [ (Asttypes.Labelled "on_progress", callback progress) ],
          O.type_ "Upload.t" ~args:[ t ] )
  | Claims, _ -> Ok ([], O.type_ "Claims.t")
  | Events, _ ->
      let* t = returned () in
      Ok ([ (Asttypes.Nolabel, callback t) ], O.type_ "Client_core.unsubscribe")

(* A method's value: the client, what it takes, and what it gives. *)
let method_value records typing (m : M.method_) =
  let what = m.namespace ^ "." ^ m.name in
  let* taken =
    each
      (fun (p : M.parameter) ->
        let what = what ^ "'s " ^ p.name in
        let* t =
          match p.taken with
          | Value v -> held records typing ~what v
          | Spread { owner; _ } -> named records typing ~what owner
          | Handed { handed = thing; _ } -> handed thing
          | Callback { calls; returns } ->
              let* called = held records typing ~what calls in
              let* back =
                match returns with
                | Some r -> held records typing ~what r
                | None -> Ok unit
              in
              Ok (O.arrow called back)
        in
        Ok (p, t))
      m.parameters
  in
  let* added, gives = gives records typing m ~what in
  let printed t = Format.asprintf "%a" Pprintast.core_type t in
  let optional, required =
    List.partition (fun ((p : M.parameter), _) -> not p.required) taken
  in
  let shared t =
    List.length (List.filter (fun (_, u) -> printed u = printed t) required) > 1
  in
  let label (p : M.parameter) t =
    if not p.required then Asttypes.Optional (Records.field_name p.name)
    else if shared t then Asttypes.Labelled (Records.field_name p.name)
    else Asttypes.Nolabel
  in
  let arguments =
    List.map (fun (p, t) -> (label p t, t)) (optional @ required) @ added
  in
  let arguments =
    if
      optional <> []
      && not (List.exists (fun (l, _) -> l = Asttypes.Nolabel) arguments)
    then arguments @ [ (Asttypes.Nolabel, unit) ]
    else arguments
  in
  let type_ =
    List.fold_right
      (fun (label, t) rest -> Ast_helper.Typ.arrow label t rest)
      ((Asttypes.Nolabel, O.type_ "Client_core.t") :: arguments)
      gives
  in
  Ok (O.val_ (value_name m.name) type_)

(* The module of every namespace's module type. *)
let file (spec : Spec.t) (typing : T.t) records =
  Result.map_error (fun message ->
      [
        { Decode.file = "protocol/specs/src/" ^ M.file; pointer = ""; message };
      ])
  @@
  let* methods =
    match M.derive spec with
    | methods -> Ok methods
    | exception Definitions.Refused message -> Error message
  in
  let namespaces =
    List.fold_left
      (fun found (m : M.method_) ->
        if List.mem m.namespace found then found else found @ [ m.namespace ])
      [] methods
  in
  let* types =
    each
      (fun namespace ->
        let* values =
          each
            (method_value records typing)
            (List.filter
               (fun (m : M.method_) -> m.namespace = namespace)
               methods)
        in
        Ok (O.module_type (module_type namespace) values))
      namespaces
  in
  Ok
    (O.implementation ~path
       ~banner:(Banner.ocaml ~from_:("protocol/specs/src/" ^ M.file) __FILE__)
       (O.open_ "Records" :: types))
