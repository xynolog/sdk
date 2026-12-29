type t = { fields : (string * Yojson.Raw.t) list; mutable named : string list }

let start fields = { fields; named = [] }
let fields_of = function `Assoc fields -> fields | _ -> assert false

let string = function
  | `Stringlit literal -> (
      match Yojson.Safe.from_string literal with
      | `String text -> text
      | _ -> assert false)
  | _ -> assert false

let bool = function `Bool value -> value | _ -> assert false

(* An integer as the schema reads one: 1.0 is an integer. *)
let int = function
  | `Intlit literal -> int_of_string literal
  | `Floatlit literal -> Float.to_int (float_of_string literal)
  | _ -> assert false

let float = function
  | `Intlit literal | `Floatlit literal -> float_of_string literal
  | _ -> assert false

let enum of_string value = Option.get (of_string (string value))

let list read = function
  | `List values -> List.map read values
  | _ -> assert false

let nullable read = function `Null -> None | value -> Some (read value)
let record project value = project (fields_of value)
let raw value = value

let map read value =
  List.map (fun (name, value) -> (name, read value)) (fields_of value)

let enum_map of_string read value =
  List.map
    (fun (name, value) -> (Option.get (of_string name), read value))
    (fields_of value)

let tabled of_json value =
  match of_json (Yojson.Safe.from_string (Yojson.Raw.to_string value)) with
  | Ok value -> value
  | Error _ -> assert false

let take reader name =
  reader.named <- name :: reader.named;
  List.assoc_opt name reader.fields

let required reader read name = read (Option.get (take reader name))

let optional reader read name =
  match take reader name with
  | None -> Types.Absent
  | Some `Null -> Types.Null
  | Some value -> Types.Present (read value)

(* A member that may be absent but not null: the decoder refuses its null. *)
let maybe reader read name = Option.map read (take reader name)

let rest reader =
  List.filter (fun (name, _) -> not (List.mem name reader.named)) reader.fields

let json_string text = `Stringlit (Yojson.Safe.to_string (`String text))
let json_bool value = `Bool value
let json_int value = `Intlit (string_of_int value)

(* The fewest digits that read back as [value], a positive finite float, and
   the power of ten they are scaled by; of those, the nearest [value]. Below a
   power of two the gap to the next float down is half the gap up, so the
   decimal nearest [value] at a precision may not read back where the one on
   its other side does. *)
let shortest value =
  let rec at precision =
    let text = Printf.sprintf "%.*e" (precision - 1) value in
    let mantissa, exponent =
      match String.split_on_char 'e' text with
      | [ mantissa; exponent ] -> (mantissa, int_of_string exponent)
      | _ -> assert false
    in
    let digits =
      int_of_string (String.concat "" (String.split_on_char '.' mantissa))
    in
    let scale = exponent - (precision - 1) in
    let reads digits =
      Float.equal (float_of_string (Printf.sprintf "%de%d" digits scale)) value
    in
    let other =
      if float_of_string text < value then digits + 1 else digits - 1
    in
    if reads digits then (digits, scale)
    else if reads other then (other, scale)
    else at (precision + 1)
  in
  at 1

let rec trimmed (digits, scale) =
  if digits mod 10 = 0 then trimmed (digits / 10, scale + 1)
  else (string_of_int digits, scale)

(* [value] as [layout] lays out its shortest digits and the point that makes it
   0.digits * 10^point. Zero has none, and is 0. *)
let laid_out layout value =
  if not (Float.is_finite value) then
    invalid_arg "Record_reader: a number that is written is finite"
  else if value = 0. then "0"
  else
    let digits, scale = trimmed (shortest (Float.abs value)) in
    let written = layout digits (scale + String.length digits) in
    if value < 0. then "-" ^ written else written

let after at digits = String.sub digits at (String.length digits - at)

(* The digits with zeros before them or after them as far as the point. *)
let with_no_exponent digits point =
  let length = String.length digits in
  if length <= point then digits ^ String.make (point - length) '0'
  else if 0 < point then String.sub digits 0 point ^ "." ^ after point digits
  else "0." ^ String.make (-point) '0' ^ digits

(* A JSON number as ECMA-262's Number::toString writes it, as RFC 8785
   (3.2.2.3) does: the shortest digits that read back as it, written as a
   whole number below 10^21, as a decimal down to 10^-6, and otherwise with an
   exponent. *)
let number_text =
  laid_out (fun digits point ->
      if -6 < point && point <= 21 then with_no_exponent digits point
      else
        let fraction =
          if String.length digits = 1 then "" else "." ^ after 1 digits
        in
        Printf.sprintf "%c%se%+d" digits.[0] fraction (point - 1))

let decimal_text = laid_out with_no_exponent

let json_float value =
  let text = number_text value in
  if String.exists (fun c -> c = '.' || c = 'e') text then `Floatlit text
  else `Intlit text

let json_number (number : [ `Intlit of string | `Floatlit of string ]) :
    Yojson.Raw.t =
  let (`Intlit literal | `Floatlit literal) = number in
  json_float (float_of_string literal)

let read_number (number : [ `Intlit of string | `Floatlit of string ]) :
    Yojson.Raw.t =
  let (`Intlit literal | `Floatlit literal) = number in
  let value = float_of_string literal in
  if Float.is_finite value then json_float value else (number :> Yojson.Raw.t)

let rec json_numbers number : Yojson.Raw.t -> Yojson.Raw.t = function
  | (`Intlit _ | `Floatlit _) as literal -> number literal
  | `List values -> `List (List.map (json_numbers number) values)
  | `Assoc members ->
      `Assoc
        (List.map
           (fun (key, value) -> (key, json_numbers number value))
           members)
  | (`Null | `Bool _ | `Stringlit _) as value -> value

let json_enum to_string value = json_string (to_string value)
let json_list write values = `List (List.map write values)
let json_nullable write = function None -> `Null | Some value -> write value
let json_raw value = value

let json_map write members =
  `Assoc (List.map (fun (name, value) -> (name, write value)) members)

let json_enum_map to_string write members =
  `Assoc (List.map (fun (key, value) -> (to_string key, write value)) members)

let rec json_safe : Yojson.Safe.t -> Yojson.Raw.t = function
  | `Null -> `Null
  | `Bool value -> json_bool value
  | `Int value -> json_float (Float.of_int value)
  | `Intlit literal -> json_number (`Intlit literal)
  | `Float value -> json_float value
  | `String text -> json_string text
  | `List values -> json_list json_safe values
  | `Assoc members -> json_map json_safe members

let json_tabled to_json value = json_safe (to_json value)

let present write = function
  | Types.Absent -> None
  | Types.Null -> Some `Null
  | Types.Present value -> Some (write value)

type kind =
  | Text_kind
  | Integer_kind
  | Number_kind
  | Boolean_kind
  | List_kind
  | Object_kind
  | Null_kind
  | Any_kind

type literal =
  | Text_value of string
  | Integer_value of int
  | Boolean_value of bool

type signature = {
  kind : kind;
  required : string list;
  allowed : string list option;
  fixed : (string * literal list) list;
  values : literal list option;
}

let integral literal = Float.is_integer (float_of_string literal)

let of_kind kind (value : Yojson.Raw.t) =
  match (kind, value) with
  | Any_kind, _
  | Text_kind, `Stringlit _
  | (Integer_kind | Number_kind), `Intlit _
  | Number_kind, `Floatlit _
  | Boolean_kind, `Bool _
  | List_kind, `List _
  | Object_kind, `Assoc _
  | Null_kind, `Null ->
      true
  | Integer_kind, `Floatlit literal -> integral literal
  | _ -> false

let is literal (value : Yojson.Raw.t) =
  match (literal, value) with
  | Text_value text, `Stringlit _ -> string value = text
  | Integer_value n, (`Intlit _ | `Floatlit _) -> float value = Float.of_int n
  | Boolean_value b, `Bool v -> b = v
  | _ -> false

let admits (s : signature) value =
  of_kind s.kind value
  && (match s.values with
    | Some values -> List.exists (fun l -> is l value) values
    | None -> true)
  &&
  match value with
  | `Assoc members ->
      List.for_all (fun name -> List.mem_assoc name members) s.required
      && (match s.allowed with
        | Some allowed ->
            List.for_all (fun (name, _) -> List.mem name allowed) members
        | None -> true)
      && List.for_all
           (fun (name, values) ->
             match List.assoc_opt name members with
             | Some stated -> List.exists (fun l -> is l stated) values
             | None -> true)
           s.fixed
  | _ -> true

let member members value =
  let rec find i = function
    | [] -> assert false
    | signatures :: rest ->
        if List.exists (fun s -> admits s value) signatures then i
        else find (i + 1) rest
  in
  find 0 members

(* The members [stated], each but the absent, and then those of [extra] that
   no stated one names. *)
let written stated =
  List.filter_map
    (fun (name, value) -> Option.map (fun value -> (name, value)) value)
    stated

let write stated = `Assoc (written stated)

let write_open stated extra =
  `Assoc
    (written stated
    @ List.filter (fun (name, _) -> not (List.mem_assoc name stated)) extra)
