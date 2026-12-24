(* Every schema the Haskell SDK's models type, by name: the gateway's
   component schemas, each carried table's own ([Carried_tables]), and the
   schemas the SDK derives beside them. A component is named by its file.
   Beside them are the form a resource's upload states its metadata in
   (ResourceUpload without its files), the client types, the records of the
   client registry and of how a session ends, the stored sign-in, session and
   resources, what an HTTP operation states in place, and each bus envelope. None may take a
   component's name. *)

let ( let* ) = Result.bind

module Named = Map.Make (String)

let each f xs =
  Result.map List.rev
    (List.fold_left
       (fun found x ->
         let* found = found in
         let* y = f x in
         Ok (y :: found))
       (Ok []) xs)

exception Unresolved of string

(* [schema] as the models name it: a reference by what it names, rewritten by
   [rewrite] if that names it otherwise. A reference to a place within a file
   that [rewrite] leaves as it is keeps where the place is, which the models
   name once ([Schema_names.referred_places]). *)
let canonical ~rewrite : Schema.t -> Schema.t =
  Schema.cata
    ~boolean:(fun b -> Schema.Boolean_schema b)
    ~schema:(fun s ->
      Schema.Schema
        {
          s with
          ref_ =
            Option.map
              (fun (r : Decode.reference) ->
                let target = rewrite r in
                if r.pointer <> "" && target = r.target then r
                else { Decode.target; file = ""; pointer = "" })
              s.ref_;
          examples = Option.map (List.map Yojson.Safe.sort) s.examples;
        })

let stem file = Filename.remove_extension (Filename.basename file)
let unchanged (r : Decode.reference) = r.target

(* A reference names the schema of its file's base name. *)
let referenced (r : Decode.reference) = stem r.target

let layer name = function
  | Schema.Schema s -> Ok s
  | Boolean_schema _ -> Error (name ^ " is no schema object")

let without_properties keys (s : Schema.schema) =
  {
    s with
    properties =
      Option.map
        (List.filter (fun (k, _) -> not (List.mem k keys)))
        s.properties;
  }

(* The roots ([Roots]), each the schema of the file its reference
   names, as the models type it ([Normalize.shape_only]), each place of
   several types the [anyOf] of each ([Normalize.several_types_throughout]),
   with each file it refers to that no generation names written in its place
   ([Schema_names.in_place]). *)
let components (spec : Spec.t) =
  let in_place = Schema_names.in_place spec ~places:false in
  let rooted name s =
    let* typed =
      in_place (Normalize.shape_only (Normalize.several_types_throughout s))
    in
    Ok (name, typed)
  in
  let* roots =
    each
      (fun (name, (r : Decode.reference)) ->
        let file, fragment = Decode.resolve spec.Spec.ids r in
        if
          fragment <> ""
          || Filename.extension file <> ".json"
          || stem file <> name
        then
          Error
            ("OpenAPI schema reference needs an explicit Haskell naming rule: "
           ^ name)
        else
          match List.assoc_opt file spec.schemas with
          | Some s -> rooted name s
          | None -> Error ("no schema file " ^ file))
      (Roots.all spec)
  in
  let* tables = Carried_tables.schemas spec in
  let* tables = each (fun (name, s) -> rooted name s) tables in
  Ok (roots @ tables)

(* A table's record that a reference into the table names is named by its
   title. *)
let titled ids records (r : Decode.reference) =
  if snd (Decode.resolve ids r) = "" then r.target
  else
    let key = Table_records.key ids r in
    match List.find_opt (fun (k, _, _) -> k = key) records with
    | Some (_, title, _) -> title ^ ".json"
    | None ->
        raise (Unresolved ("reference into a table not read: " ^ r.target))

(* The members of an upload that are files: bytes, or a list of them. *)
let files_of components (upload : Schema.schema) =
  let named = function
    | Schema.Schema { ref_ = Some r; _ } as s ->
        Option.value (List.assoc_opt (referenced r) components) ~default:s
    | s -> s
  in
  let bytes = function
    | Schema.Schema { format = Some Binary; _ } -> true
    | _ -> false
  in
  List.filter_map
    (fun (name, member) ->
      let held =
        match named member with
        | Schema.Schema { items = Some item; _ } -> named item
        | s -> s
      in
      if bytes held then Some name else None)
    (Option.value upload.properties ~default:[])

let derive (spec : Spec.t) ~client_types ~http ~envelopes =
  let* components = components spec in
  let component name =
    match List.assoc_opt name components with
    | Some s -> Ok s
    | None -> Error (name ^ " schema missing")
  in
  let* upload =
    Result.bind (component "ResourceUpload") (layer "ResourceUpload")
  in
  let* files =
    match files_of components upload with
    | [] -> Error "ResourceUpload has no member that is a file"
    | files -> Ok files
  in
  let* required =
    Option.to_result ~none:"ResourceUpload has no required list" upload.required
  in
  let metadata =
    Schema.Schema
      {
        (without_properties files upload) with
        required =
          Some (List.filter (fun name -> not (List.mem name files)) required);
      }
  in
  let* table_records = Table_records.all spec in
  let* records =
    match
      List.map
        (fun (_, title, s) ->
          (title, canonical ~rewrite:(titled spec.ids table_records) s))
        table_records
    with
    | records -> Ok records
    | exception Unresolved message -> Error message
  in
  let stored_names = List.map fst client_types @ List.map fst records in
  let* () =
    if
      List.length (List.sort_uniq String.compare stored_names)
      <> List.length stored_names
    then Error "a client type and a record of the spec share a name"
    else Ok ()
  in
  let* sign_in =
    Option.to_result ~none:"SignIn schema missing"
      (List.assoc_opt Roots.sign_in_entry spec.schemas)
  in
  let stored =
    List.sort (fun (a, _) (b, _) -> String.compare a b) (client_types @ records)
    @ [ ("SignIn", sign_in) ]
  in
  let derived =
    [ ("ResourceUploadMetadata", metadata) ] @ stored @ http @ envelopes
  in
  let* () =
    match List.find_opt (fun (n, _) -> List.mem_assoc n components) derived with
    | Some (n, _) -> Error ("a derived schema's name is owned by OpenAPI: " ^ n)
    | None -> Ok ()
  in
  let all = components @ derived in
  let names = List.map fst all in
  let* () =
    if List.length (List.sort_uniq String.compare names) <> List.length names
    then Error "two schemas the models type share a name"
    else Ok ()
  in
  Ok
    (List.sort
       (fun (a, _) (b, _) -> String.compare a b)
       (List.map (fun (n, s) -> (n, canonical ~rewrite:unchanged s)) all))
