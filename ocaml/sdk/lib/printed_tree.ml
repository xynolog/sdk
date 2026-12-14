(* Protocol's printed tree, laid at [root], as Protocol_data reads it: a file
   of the tree, by its path from the root, as its text, as JSON (Strict_json),
   as a table its decoder reads, or as a schema's model. Each fails, naming
   the file, where the tree is not laid as the model says. *)

let unreadable file why = failwith (file ^ ": " ^ why)

let fault (fault : Fault.t) =
  Enums.Frame_refusal_reason.to_string fault.reason ^ " at " ^ fault.member

let text root file =
  In_channel.with_open_bin (Filename.concat root file) In_channel.input_all

(* [json], as Yojson reads [raw], with each number written with a point or an
   exponent that is a whole number an int holds, and that the double Yojson
   reads it as is not, held as that int: [9007199254740993.0] and
   [9.007199254740993e15] are 9007199254740993, not the double 2^53. A table
   read from text holds each whole number at the exact value its text states
   (annotations/id-cases.json). The double nearest a whole number past an int
   is past 2^53, as the number is. *)
let rec exact (raw : Yojson.Raw.t) (json : Yojson.Safe.t) : Yojson.Safe.t =
  match (raw, json) with
  | `Floatlit literal, `Float nearest ->
      let sign, digits, scale = Schema_codec.number literal in
      let places = Z.add scale (Z.of_int (String.length digits)) in
      if digits = "" || Z.sign scale < 0 || Z.gt places (Z.of_int 19) then json
      else
        let value =
          Z.mul (Z.of_int sign)
            Z.(of_string digits * pow (of_int 10) (to_int scale))
        in
        if Z.fits_int value && not (Z.equal value (Z.of_float nearest)) then
          `Int (Z.to_int value)
        else json
  | `Assoc raws, `Assoc members ->
      `Assoc
        (List.map2
           (fun (_, raw) (name, value) -> (name, exact raw value))
           raws members)
  | `List raws, `List values -> `List (List.map2 exact raws values)
  | _ -> json

let json root file =
  let source = text root file in
  match (Strict_json.parse source, Strict_json.read source) with
  | Ok raw, Ok json -> exact raw json
  | Error why, _ | _, Error why -> unreadable file why

(* The table at [file], read by its decoder [read]. *)
let decoded root file read =
  match read (json root file) with
  | Ok value -> value
  | Error found -> unreadable file (fault found)

(* The model of the schema [descriptor] names, at [file]. *)
let modelled root file descriptor =
  match Models.decode descriptor (text root file) with
  | Ok model -> model
  | Error (Models.Invalid_json why) -> unreadable file why
  | Error (Invalid_payload found) -> unreadable file (fault found)

(* A record's JSON as Records writes it, read as Strict_json reads JSON. *)
let written raw =
  match Strict_json.read (Yojson.Raw.to_string raw) with
  | Ok json -> json
  | Error why -> invalid_arg why
