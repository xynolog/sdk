(* Protocol's printed tree, laid at [root], as Protocol_data reads it: a file
   of the tree, by its path from the root, as its text, as JSON (Strict_json),
   as a table its decoder reads, or as a schema's model. Each fails, naming
   the file, where the tree is not laid as the model says. *)

let unreadable file why = failwith (file ^ ": " ^ why)

let fault (fault : Fault.t) =
  Enums.Frame_refusal_reason.to_string fault.reason ^ " at " ^ fault.member

let text root file =
  In_channel.with_open_bin (Filename.concat root file) In_channel.input_all

let json root file =
  match Strict_json.read (text root file) with
  | Ok json -> json
  | Error why -> unreadable file why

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
