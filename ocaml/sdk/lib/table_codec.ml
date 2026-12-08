let ( let* ) = Result.bind
let fault reason member = Error { Fault.member; reason }
let malformed member = fault Enums.Frame_refusal_reason.Malformed member

let within member (fault : Fault.t) =
  if fault.member = "" then { fault with member }
  else { fault with member = member ^ "." ^ fault.member }

let string member = function `String value -> Ok value | _ -> malformed member

(* Bytes held as a Binary: in JSON, the standard base64 of them, padded
   (RFC 4648 section 4), as json/binary-cases.json states it. *)
let binary member json =
  let* text = string member json in
  match Base64.decode ~pad:true text with
  | Ok bytes -> Ok bytes
  | Error _ -> malformed member

let bool member = function `Bool value -> Ok value | _ -> malformed member
let int member = function `Int value -> Ok value | _ -> malformed member

let float member = function
  | `Float value -> Ok value
  | `Int value -> Ok (Float.of_int value)
  | `Intlit literal -> Ok (float_of_string literal)
  | _ -> malformed member

let enum of_string member json =
  let* text = string member json in
  match of_string text with Some value -> Ok value | None -> malformed member

let identifier of_string member json =
  let* text = string member json in
  match of_string text with Ok value -> Ok value | Error _ -> malformed member

let any _member json = Ok json

let fixed value member json =
  let* text = string member json in
  if text = value then Ok () else malformed member

let record of_json member json = Result.map_error (within member) (of_json json)

let model descriptor member json =
  Result.map_error (within member)
    (Models.read descriptor
       (Yojson.Raw.from_string (Yojson.Safe.to_string json)))

let list read member = function
  | `List values ->
      List.fold_right
        (fun value rest ->
          let* value = read member value in
          let* rest = rest in
          Ok (value :: rest))
        values (Ok [])
  | _ -> malformed member

let map read members =
  List.fold_right
    (fun (member, json) rest ->
      let* value = read member json in
      let* rest = rest in
      Ok ((member, value) :: rest))
    members (Ok [])

let assoc read member = function
  | `Assoc members -> map read members
  | _ -> malformed member

(* An object whose members are named by an identifier, each read by [read]:
   a name [of_string] refuses is malformed. *)
let identified_assoc of_string read member json =
  let* members = assoc read member json in
  List.fold_right
    (fun (name, value) rest ->
      let* rest = rest in
      match of_string name with
      | Ok id -> Ok ((id, value) :: rest)
      | Error _ -> malformed member)
    members (Ok [])

let nullable read member = function
  | `Null -> Ok None
  | json -> Result.map Option.some (read member json)

(* A value fixed to [expected], read by [read]. *)
let constant expected read member json =
  if Yojson.Safe.equal expected json then read member json else malformed member

(* An object whose members are named by an enum's values, each read by
   [read]: a name [of_string] refuses is malformed. *)
let enum_assoc of_string read member json =
  let* members = assoc read member json in
  List.fold_right
    (fun (name, value) rest ->
      let* rest = rest in
      match of_string name with
      | Some key -> Ok ((key, value) :: rest)
      | None -> malformed member)
    members (Ok [])

(* The JSON kind of [json], as a table's model names it (Protocol's
   compiler's [Decode.kind]). *)
let kind : Yojson.Safe.t -> string = function
  | `Null -> "Null"
  | `Bool _ -> "Bool"
  | `Int _ | `Intlit _ -> "Int"
  | `Float _ -> "Number"
  | `String _ -> "String"
  | `List _ -> "Array"
  | `Assoc _ -> "Object"

(* An object case of a union of a table's model: the members it requires
   and states, those it fixes to a value, and its read. *)
type 'a members = {
  required : string list;
  stated : string list;
  fixed : (string * Yojson.Safe.t) list;
  read : Yojson.Safe.t -> ('a, Fault.t) result;
}

(* A case of a union of a table's model: an object of its members, or a
   value of the JSON kinds it names, with its read. *)
type 'a case =
  | Members of 'a members
  | Kinds of string list * (Yojson.Safe.t -> ('a, Fault.t) result)

(* A value of the union whose cases are [cases], as Protocol's compiler
   reads one ([Decode.one_of]): an object as the case whose required and
   fixed members it has, and, of several, the one that states each member it
   has; any other value as the case of its kind. *)
let one_of cases member json =
  let objects =
    List.filter_map (function Members m -> Some m | Kinds _ -> None) cases
  in
  match json with
  | `Assoc fields when objects <> [] -> (
      let has m =
        List.for_all (fun name -> List.mem_assoc name fields) m.required
        && List.for_all
             (fun (name, value) ->
               match List.assoc_opt name fields with
               | Some found -> Yojson.Safe.equal found value
               | None -> true)
             m.fixed
      in
      let states m =
        List.for_all (fun (name, _) -> List.mem name m.stated) fields
      in
      match List.filter has objects with
      | [ m ] -> record m.read member json
      | several -> (
          match List.filter states several with
          | [ m ] -> record m.read member json
          | _ -> malformed member))
  | json -> (
      match
        List.find_map
          (function
            | Kinds (kinds, read) when List.mem (kind json) kinds -> Some read
            | Kinds _ | Members _ -> None)
          cases
      with
      | Some read -> record read member json
      | None -> malformed member)

(* Refuses a member of an object that is none of [keys]. *)
let only keys members =
  match List.find_opt (fun (key, _) -> not (List.mem key keys)) members with
  | Some (key, _) -> malformed key
  | None -> Ok ()

let required read member members =
  match List.assoc_opt member members with
  | None -> fault Enums.Frame_refusal_reason.Lacks member
  | Some json -> read member json

let optional read member members =
  match List.assoc_opt member members with
  | None -> Ok None
  | Some json -> Result.map Option.some (read member json)

let json_string value = `String value
let json_binary bytes = `String (Base64.encode_exn ~pad:true bytes)
let json_bool value = `Bool value
let json_int value = `Int value

(* Yojson writes an [`Intlit] as its text, so a number is written as
   Record_reader writes it; Yojson's own text of a [`Float] is not that. *)
let json_float value = `Intlit (Record_reader.number_text value)
let json_enum to_string value = `String (to_string value)
let json_id to_string value = `String (to_string value)
let json_model value = Yojson.Safe.from_string (Models.encode value)
let json_any value = value
let json_list write values = `List (List.map write values)

let json_map write members =
  `Assoc (List.map (fun (member, value) -> (member, write value)) members)

let json_identified_map to_string write members =
  `Assoc (List.map (fun (id, value) -> (to_string id, write value)) members)

let json_nullable write = function None -> `Null | Some value -> write value

let write stated =
  `Assoc
    (List.filter_map
       (fun (name, value) -> Option.map (fun value -> (name, value)) value)
       stated)
