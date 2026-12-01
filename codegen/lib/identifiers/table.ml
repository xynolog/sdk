(* The kinds of id (protocol/specs/src/identifiers/kinds.json), each with its
   schema under components/schemas: a kind is named PascalCase ending in Id,
   and its schema is a string with a description and a pattern anchored at
   both ends, since Python asks the rule of the whole text and drops the
   anchors. Whether the pattern is a regular expression each SDK's own engine
   decides, when its build compiles it. *)

(* A stretch of a pattern's text: the regular expression as written, or a
   [\S] outside a set, which the spec's ECMAScript patterns read as every code
   point but ECMA-262's white space and each SDK's own engine reads by a white
   space of its own. *)
type term = Written of string | Not_white_space

type kind = {
  name : string;
  description : string;
  pattern : string;
  whole : term list;  (** The pattern without its anchors. *)
}

let file = "identifiers/kinds.json"

let is_name name =
  let n = String.length name in
  n > 2
  && (match name.[0] with 'A' .. 'Z' -> true | _ -> false)
  && String.ends_with ~suffix:"Id" name
  && String.for_all
       (function 'A' .. 'Z' | 'a' .. 'z' -> true | _ -> false)
       name

let anchored pattern =
  let n = String.length pattern in
  n >= 2
  && pattern.[0] = '^'
  && pattern.[n - 1] = '$'
  && not (n >= 3 && pattern.[n - 2] = '\\')

(* [text] as terms, or [None] when it names white space but as [\S] outside
   a set. *)
let terms_of text =
  let n = String.length text in
  let written from upto =
    if upto > from then [ Written (String.sub text from (upto - from)) ] else []
  in
  let rec go from at in_set =
    if at >= n then Some (written from at)
    else
      match text.[at] with
      | '\\' when at + 1 < n -> (
          match (text.[at + 1], in_set) with
          | 'S', false ->
              Option.map
                (fun rest -> written from at @ (Not_white_space :: rest))
                (go (at + 2) (at + 2) false)
          | ('s' | 'S'), _ -> None
          | _ -> go from (at + 2) in_set)
      | '[' when not in_set -> go from (at + 1) true
      | ']' when in_set -> go from (at + 1) false
      | _ -> go from (at + 1) in_set
  in
  go 0 0 false

(* [whole] as a regular expression of an engine whose own [\S] is not
   ECMA-262's: each [\S] spelled as the set of every code point but
   Ecma_classes.white_space, [point] spelling a code point inside a set. *)
let spelled ~point whole =
  let range (low, high) =
    if low = high then point low else point low ^ "-" ^ point high
  in
  let not_white_space =
    "[^" ^ String.concat "" (List.map range Ecma_classes.white_space) ^ "]"
  in
  String.concat ""
    (List.map
       (function Written text -> text | Not_white_space -> not_white_space)
       whole)

let derive (spec : Spec.t) =
  let table = spec.tables.identifiers_kinds in
  let kind i (k : Tables.Identifiers_kinds.kinds_item) =
    let refuse message =
      Error
        {
          Decode.file;
          pointer = Printf.sprintf "/kinds/%d/schema" i;
          message = Printf.sprintf "is %s, %s" k.schema message;
        }
    in
    let schema_file = "components/schemas/" ^ k.schema ^ ".json" in
    if not (is_name k.schema) then
      refuse "which is not a kind's name: PascalCase, ending in Id"
    else
      match List.assoc_opt schema_file spec.schemas with
      | Some
          (Schema
             {
               type_ = Some [ String ];
               description = Some description;
               pattern = Some pattern;
               _;
             }) ->
          if anchored pattern then
            match
              terms_of (String.sub pattern 1 (String.length pattern - 2))
            with
            | Some whole -> Ok { name = k.schema; description; pattern; whole }
            | None ->
                refuse
                  "whose pattern names white space but as \\S outside a set, \
                   the one way each SDK spells ECMA-262's"
          else
            refuse
              "whose pattern is not anchored at both ends (^…$), so Python \
               cannot ask it of the whole text"
      | Some _ ->
          refuse "whose schema is not a string with a description and a pattern"
      | None -> refuse ("and Protocol has no " ^ schema_file)
  in
  match table.kinds with
  | [] ->
      Error [ { Decode.file; pointer = "/kinds"; message = "lists no kinds" } ]
  | kinds -> Required.collect (List.mapi kind kinds)
