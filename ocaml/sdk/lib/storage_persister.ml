type _ key =
  | Resource_id : Identifiers.Resource_id.t key
  | Annotation_id : Identifiers.Annotation_id.t key
  | Whole : unit key

type 'value value = {
  read : Yojson.Raw.t -> ('value, Fault.t) result;
  json : 'value -> Yojson.Raw.t;
}

let ( let* ) = Result.bind
let text literal = `Stringlit (Yojson.Safe.to_string (`String literal))

(* A number's literal read as a whole number an int holds, of at least 0 when
   [natural]: 1.0 and 1e3 are whole numbers. *)
let whole ?(natural = false) = function
  | `Intlit literal -> (
      match int_of_string_opt literal with
      | Some n when n >= 0 || not natural -> Some n
      | _ -> None)
  | `Floatlit literal ->
      let n = float_of_string literal in
      if Float.is_integer n && Float.abs n < 0x1p62 && ((not natural) || n >= 0.)
      then Some (Float.to_int n)
      else None
  | _ -> None

let read witness json = witness.read json
let json witness value = witness.json value

(* What a scalar is: [kind], as the table reads it, then [taken] from it. *)
let scalar kind taken json =
  let* json =
    Schema_codec.read { Schema_shape.any with kinds = Some [ kind ] } json
  in
  taken json

let model descriptor = { read = Models.read descriptor; json = Models.json }

let list item =
  {
    read =
      (function
      | `List items ->
          List.fold_right
            (fun json rest ->
              let* rest = rest in
              let* value = item.read json in
              Ok (value :: rest))
            items (Ok [])
      | _ -> Schema_codec.malformed "");
    json = (fun values -> `List (List.map item.json values));
  }

let string =
  {
    read =
      scalar Schema_shape.String (fun json -> Ok (Record_reader.string json));
    json = text;
  }

let bool =
  {
    read =
      scalar Schema_shape.Boolean (fun json -> Ok (Record_reader.bool json));
    json = (fun value -> `Bool value);
  }

let int =
  {
    read =
      scalar Schema_shape.Integer (fun json ->
          match whole json with
          | Some n -> Ok n
          | None -> Schema_codec.malformed "");
    json = (fun value -> `Intlit (string_of_int value));
  }

let float =
  {
    read =
      scalar Schema_shape.Number (fun json -> Ok (Record_reader.float json));
    json = (fun value -> `Floatlit (Printf.sprintf "%.17g" value));
  }

let key_json : type k. k key -> k -> Yojson.Raw.t =
 fun witness key ->
  match witness with
  | Resource_id -> text (Identifiers.Resource_id.to_string key)
  | Annotation_id -> text (Identifiers.Annotation_id.to_string key)
  | Whole -> text Registry_facts.whole_key

(* A key read alone: its value is no part of it. *)
let key_of : type k. k key -> Yojson.Raw.t -> k option =
 fun witness json ->
  match json with
  | `Stringlit _ -> (
      let literal = Record_reader.string json in
      match witness with
      | Resource_id ->
          Result.to_option (Identifiers.Resource_id.of_string literal)
      | Annotation_id ->
          Result.to_option (Identifiers.Annotation_id.of_string literal)
      | Whole -> if literal = Registry_facts.whole_key then Some () else None)
  | _ -> None

type ('key, 'value) t = {
  storage : Storage.t;
  key : string;
  clock : Clock.t;
  keyed : 'key key;
  valued : 'value value;
  stamps : (string, string * int) Hashtbl.t;
      (** Each key's value as last loaded or saved, as text, and its stamp. *)
}

let make ~storage ~key ~clock keyed valued =
  { storage; key; clock; keyed; valued; stamps = Hashtbl.create 8 }

(* The entries of a document, each its key, its value and its stamp; None when
   its structure is not [cacheDocument]'s. *)
let entries source =
  match Strict_json.parse source with
  | Ok (`Assoc members) -> (
      let version =
        Option.bind (List.assoc_opt "version" members) (function
          | (`Intlit _ | `Floatlit _) as number -> whole number
          | _ -> None)
      in
      match (version, List.assoc_opt "entries" members) with
      | Some version, Some (`List entries)
        when version = Registry_facts.cache_document_version ->
          List.fold_right
            (fun entry rest ->
              match (entry, rest) with
              | `List [ key; value; stamp ], Some rest ->
                  Option.map
                    (fun stamp -> (key, value, stamp) :: rest)
                    (whole ~natural:true stamp)
              | _ -> None)
            entries (Some [])
      | _ -> None)
  | Ok _ | Error _ -> None

let load t =
  let kept =
    Option.bind (Storage.get t.storage t.key) entries
    |> Option.value ~default:[]
    |> List.filter_map (fun (key, value, stamp) ->
        match (key_of t.keyed key, read t.valued value) with
        | Some key, Ok value -> Some (key, value, stamp)
        | _ -> None)
    |> List.fold_left
         (fun kept ((key, _, _) as entry) ->
           entry :: List.filter (fun (other, _, _) -> other <> key) kept)
         []
    |> List.rev
  in
  Hashtbl.reset t.stamps;
  List.iter
    (fun (key, value, stamp) ->
      Hashtbl.replace t.stamps
        (Yojson.Raw.to_string (key_json t.keyed key))
        (Yojson.Raw.to_string (json t.valued value), stamp))
    kept;
  List.map (fun (key, value, _) -> (key, value)) kept

let document entries =
  Yojson.Raw.to_string
    (`Assoc
       [
         ( "version",
           `Intlit (string_of_int Registry_facts.cache_document_version) );
         ( "entries",
           `List
             (List.map
                (fun (key, value, stamp) ->
                  `List
                    [
                      Yojson.Raw.from_string key;
                      Yojson.Raw.from_string value;
                      `Intlit (string_of_int stamp);
                    ])
                entries) );
       ])

let save t values =
  let now = Float.to_int (Float.round (Clock.wall_now t.clock *. 1000.)) in
  let entries =
    List.map
      (fun (key, value) ->
        let key = Yojson.Raw.to_string (key_json t.keyed key)
        and value = Yojson.Raw.to_string (json t.valued value) in
        let stamp =
          match Hashtbl.find_opt t.stamps key with
          | Some (prior, stamp) when prior = value -> stamp
          | _ -> now
        in
        (key, value, stamp))
      values
  in
  let fits entries =
    String.length (document entries) <= Client_timing.max_stored_bytes_count
  in
  (* The entries that have gone longest without a new value are the first to
     go. *)
  let rec fit = function
    | [] -> []
    | entries when fits entries -> entries
    | _ :: rest -> fit rest
  in
  let kept =
    if fits entries then entries
    else
      fit
        (List.stable_sort
           (fun (_, _, left) (_, _, right) -> compare left right)
           entries)
  in
  Storage.set t.storage t.key (document kept);
  Hashtbl.reset t.stamps;
  List.iter
    (fun (key, value, stamp) -> Hashtbl.replace t.stamps key (value, stamp))
    kept

type persistence = { storage : Storage.t; kb_id : string; person_key : string }

let person_key did =
  Digestif.SHA256.(to_raw_string (digest_string did))
  |> Base64.encode_exn ~pad:false ~alphabet:Base64.uri_safe_alphabet

let cache_key persistence query =
  String.concat ""
    [
      Registry_facts.cache_prefix;
      persistence.kb_id;
      ".";
      persistence.person_key;
      ".";
      query;
    ]

let last_event_id_key persistence =
  Registry_facts.last_event_id_prefix ^ persistence.kb_id ^ "."
  ^ persistence.person_key
