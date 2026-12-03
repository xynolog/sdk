(* The texts of the services' tables ([Roots.service_tables]) that are
   filled: each a template whose [{name}]s are filled as its table says, and
   which each SDK writes as one function of its own, taking each placeholder
   as a named parameter and answering the filled text.

   A text is one of these when it, or a text in its place in another row of
   its section, holds a placeholder: [/refusals/*/message] is one place, so a
   row of [refusals] whose message holds none is a function of no parameter,
   and a row that comes to hold one changes its function's parameters, which
   its callers' compilers then see. The prose of a table, which says what a
   placeholder is filled with, is no template ([prose]), nor is a row's name,
   nor a place another generator owns ([owned]).

   Every placeholder of a text is one its table states: the [situation] of
   the row it is in, the table's [$comment], or the description its schema
   gives the text or a member it is in. A text that names one none of these
   states is refused, naming the text's place, so a text and what its table
   says of it never disagree in what an SDK writes. *)

type form =
  | Text  (** Written as given. *)
  | Digits of int
      (** A number, written in at least this many decimal digits, with leading
          zeros: what [digits] beside the text states. *)

type param = { hole : string; form : form }

type t = {
  table : string;  (** Its table's file under protocol/specs/src. *)
  pointer : string;  (** Its place in the table. *)
  path : string list;
      (** The same place, each step a member's name or a row's index in decimal.
      *)
  words : string list;
      (** Its function's name, in lower-case words: its table's area and stem,
          then each member and row name on the way to it, a row's own text
          adding none. *)
  about : string;
      (** Its row's situation, or what its schema says of it and of each member
          it is in. *)
  pieces : Placeholders.piece list;
  params : param list;  (** Each placeholder once, in the order it appears. *)
}

(* A step from a value to one it holds. *)
type step = Member of string | Row of int

(* Members whose text is prose that names placeholders, never filled. *)
let prose = [ "$comment"; "situation"; "meaning"; "part" ]

(* Places that hold placeholders whose texts another generator writes, by
   table and the pointer under which it owns them. *)
let owned =
  [
    (* A route the Archivist's HTTP surface matches, which
       Archivist_routes writes as each SDK's route. *)
    ("archivist/messages.json", "/http/*/route");
    (* The bus log's line and parts, which each SDK's bus log writes from the
       table itself, as Bus.Log_lines names its parts: a part's placeholder
       cut to its [characters]. *)
    ("service-telemetry/log-lines.json", "/bus");
    (* The logger's simple line, whose {message} the table's prose does not
       state as it states {timestamp} and {LEVEL}: it is written as the
       table's $comment describes, until the table states it. *)
    ("service-telemetry/log-lines.json", "/logger");
  ]

let error table pointer message = { Decode.file = table; pointer; message }

let escape m =
  Text.replace_all ~sub:"/" ~by:"~1" (Text.replace_all ~sub:"~" ~by:"~0" m)

let pointer steps =
  String.concat ""
    (List.map
       (function Member m -> "/" ^ escape m | Row i -> "/" ^ string_of_int i)
       steps)

(* The place's pattern, each row [*], which every row of a section shares. *)
let place steps =
  String.concat ""
    (List.map (function Member m -> "/" ^ escape m | Row _ -> "/*") steps)

let is_under (t, under) table steps =
  let at = place steps in
  t = table && (at = under || String.starts_with ~prefix:(under ^ "/") at)

let is_owned table steps = List.exists (fun o -> is_under o table steps) owned

(* [resourceId], [event-stream] and [LEVEL] as lower-case words. *)
let words name =
  let out = ref [] and word = Buffer.create 16 in
  let flush () =
    if Buffer.length word > 0 then (
      out := Buffer.contents word :: !out;
      Buffer.clear word)
  in
  String.iteri
    (fun i c ->
      match c with
      | 'A' .. 'Z' ->
          (match if i > 0 then Some name.[i - 1] else None with
          | Some ('a' .. 'z' | '0' .. '9') -> flush ()
          | _ -> ());
          Buffer.add_char word (Char.lowercase_ascii c)
      | 'a' .. 'z' | '0' .. '9' -> Buffer.add_char word c
      | _ -> flush ())
    name;
  flush ();
  List.rev !out

let member key = function
  | `Assoc members -> List.assoc_opt key members
  | _ -> None

let text_member key json =
  match member key json with Some (`String s) -> Some s | _ -> None

(* A row's name: its [name], or its [key] where it is keyed so. *)
let row_name row =
  match text_member "name" row with
  | Some name -> Some name
  | None -> text_member "key" row

type leaf = {
  steps : step list;
  text : string;
  row : Yojson.Safe.t option;  (** The row the text is in, if any. *)
  parent : Yojson.Safe.t;  (** The value that holds the text. *)
}

(* Every text of [json] that is no prose and no row's name, with the row it
   is in. *)
let texts json =
  let rec walk steps row parent value acc =
    match value with
    | `String text -> { steps = List.rev steps; text; row; parent } :: acc
    | `Assoc members ->
        List.fold_left
          (fun acc (key, v) ->
            let is_row_name =
              key = "name" && match steps with Row _ :: _ -> true | _ -> false
            in
            if List.mem key prose || is_row_name then acc
            else walk (Member key :: steps) row value v acc)
          acc members
    | `List items ->
        List.fold_left
          (fun (i, acc) v ->
            let row = match v with `Assoc _ -> Some v | _ -> row in
            (i + 1, walk (Row i :: steps) row value v acc))
          (0, acc) items
        |> snd
    | _ -> acc
  in
  List.rev (walk [] None json json [])

let leaves table json =
  List.filter (fun l -> not (is_owned table l.steps)) (texts json)

let has_hole l =
  match Placeholders.pieces l.text with
  | Ok pieces -> Placeholders.holes pieces <> []
  | Error _ -> false

(* Each place of [owned] that holds no text with a placeholder in the table
   [read] gives, refused: another generator owns nothing there. *)
let unowned read =
  List.filter_map
    (fun ((table, under) as o) ->
      if
        List.exists
          (fun l -> is_under o table l.steps && has_hole l)
          (texts (read table))
      then None
      else
        Some
          (error table under
             "is owned by another generator, and holds no text with a \
              placeholder"))
    owned

let rec value_at steps value =
  match (steps, value) with
  | [], v -> Some v
  | Member m :: rest, v -> Option.bind (member m v) (value_at rest)
  | Row i :: rest, `List items ->
      Option.bind (List.nth_opt items i) (value_at rest)
  | Row _ :: _, _ -> None

let area_and_stem table =
  let area, stem = Places.area_and_stem table in
  words area @ words stem

(* [describe steps] is what the table's schema says of each member on the
   way to [steps], outermost first. *)
let derive ~describe ~table json =
  let comment = Option.to_list (text_member "$comment" json) in
  let refusals = ref [] in
  let refuse steps message =
    refusals := error table (pointer steps) message :: !refusals
  in
  let parsed =
    List.filter_map
      (fun l ->
        match Placeholders.pieces l.text with
        | Ok pieces -> Some (l, pieces)
        | Error why ->
            refuse l.steps why;
            None)
      (leaves table json)
  in
  let templated =
    List.sort_uniq String.compare
      (List.filter_map
         (fun (l, pieces) ->
           if Placeholders.holes pieces <> [] then Some (place l.steps)
           else None)
         parsed)
  in
  let template (l, pieces) =
    let holes = Placeholders.holes pieces in
    let situation =
      Option.bind l.row (fun row -> text_member "situation" row)
    in
    let described = describe l.steps in
    let stated =
      List.concat_map Placeholders.named
        (comment @ Option.to_list situation @ described)
    in
    List.iter
      (fun hole ->
        if not (List.mem hole stated) then
          refuse l.steps
            (Printf.sprintf
               "names {%s}, which neither its row's situation, the table's \
                $comment nor its schema states"
               hole))
      holes;
    let digits =
      match member "digits" l.parent with Some (`Int n) -> Some n | _ -> None
    in
    (match digits with
    | Some _ when not (List.mem "number" holes) ->
        refuse l.steps "is beside digits, and names no {number}"
    | _ -> ());
    let params =
      List.map
        (fun hole ->
          match (hole, digits) with
          | "number", Some n -> { hole; form = Digits n }
          | _ -> { hole; form = Text })
        holes
    in
    if
      List.length (List.sort_uniq compare (List.map words holes))
      <> List.length holes
    then refuse l.steps "names two placeholders whose words are alike";
    (* A row's own text adds no word: the row's name says which it is. *)
    let rec name before = function
      | [] -> Some []
      | [ Member _ ] when match before with Row _ :: _ -> true | _ -> false ->
          Some []
      | (Member m as step) :: rest ->
          Option.map (fun ws -> words m @ ws) (name (step :: before) rest)
      | (Row _ as step) :: rest ->
          Option.bind
            (Option.bind (value_at (List.rev (step :: before)) json) row_name)
            (fun row ->
              Option.map (fun ws -> words row @ ws) (name (step :: before) rest))
    in
    match name [] l.steps with
    | None ->
        refuse l.steps "is in a row with neither a name nor a key";
        None
    | Some named ->
        Some
          {
            table;
            pointer = pointer l.steps;
            path =
              List.map
                (function Member m -> m | Row i -> string_of_int i)
                l.steps;
            words = area_and_stem table @ named;
            about =
              (match situation with
              | Some s -> s
              | None -> String.concat " " described);
            pieces;
            params;
          }
  in
  let texts =
    List.filter_map template
      (List.filter (fun (l, _) -> List.mem (place l.steps) templated) parsed)
  in
  match List.rev !refusals with [] -> Ok texts | errors -> Error errors

(* What the schema of [table] in [spec] says of each member on the way to
   [steps], outermost first: each description of the member's schema and of
   the schemas it refers to. *)
let describe (spec : Spec.t) table steps =
  let schema_at (file, pointer) =
    let segments =
      match String.split_on_char '/' pointer with
      | "" :: segments -> segments
      | segments -> segments
    in
    let rec down (schema : Schema.t) segments =
      match (schema, segments) with
      | _, [] | _, [ "" ] -> Some schema
      | Schema l, "properties" :: key :: rest ->
          Option.bind
            (Option.bind l.properties (List.assoc_opt key))
            (fun s -> down s rest)
      | Schema l, "$defs" :: key :: rest ->
          Option.bind
            (Option.bind l.defs (List.assoc_opt key))
            (fun s -> down s rest)
      | Schema l, "items" :: rest -> Option.bind l.items (fun s -> down s rest)
      | Schema l, "additionalProperties" :: rest ->
          Option.bind l.additional_properties (fun s -> down s rest)
      | _ -> None
    in
    Option.bind (List.assoc_opt file spec.schemas) (fun s -> down s segments)
  in
  (* A schema and those it refers to, each in turn. *)
  let rec chain (schema : Schema.t) =
    match schema with
    | Schema { ref_ = Some r; _ } -> (
        match schema_at (Decode.resolve spec.ids r) with
        | Some target -> schema :: chain target
        | None -> [ schema ])
    | _ -> [ schema ]
  in
  let child step (schema : Schema.t) =
    match (schema, step) with
    | Schema l, Member key -> (
        match Option.bind l.properties (List.assoc_opt key) with
        | Some s -> Some s
        | None -> l.additional_properties)
    | Schema l, Row _ -> l.items
    | Boolean_schema _, _ -> None
  in
  let descriptions schemas =
    List.filter_map
      (function (Schema.Schema l : Schema.t) -> l.description | _ -> None)
      schemas
  in
  let rec walk schemas = function
    | [] -> []
    | step :: rest -> (
        match List.find_map (child step) schemas with
        | Some s ->
            let schemas = chain s in
            descriptions schemas @ walk schemas rest
        | None -> [])
  in
  match schema_at (Places.schema_of table, "") with
  | Some root -> walk (chain root) steps
  | None -> []

(* Every text of the services' tables that is filled, table by table, in
   [Roots.service_tables]' order and each table's; refused where a table
   names what it does not state, or two would be named alike. *)
let all ~root (spec : Spec.t) =
  let read table =
    Yojson.Safe.from_file (Filename.concat root ("protocol/specs/src/" ^ table))
  in
  let results =
    List.map
      (fun table -> derive ~describe:(describe spec table) ~table (read table))
      (Roots.service_tables spec)
  in
  match
    List.concat_map (function Error e -> e | Ok _ -> []) results
    @ unowned read
  with
  | _ :: _ as errors -> Error errors
  | [] ->
      let texts =
        List.concat_map (function Ok t -> t | Error _ -> []) results
      in
      let named = List.map (fun t -> String.concat "_" t.words) texts in
      let clashes =
        List.filter
          (fun t ->
            List.length (List.filter (( = ) (String.concat "_" t.words)) named)
            > 1)
          texts
      in
      if clashes = [] then Ok texts
      else
        Error
          (List.map
             (fun t ->
               error t.table t.pointer
                 (Printf.sprintf "would be named %s, as another text is"
                    (String.concat "_" t.words)))
             clashes)
