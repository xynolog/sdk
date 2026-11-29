(* The option defaults as the OCaml SDK reads them
   (ocaml/sdk/lib/option_defaults.ml): a value per row under its name in snake
   case. The SDK's namespaces take a request's payload whole, so a value of an
   enumeration is the text the payload carries; the gather state unit's
   optional arguments default to these, and so do the payloads the surface
   test builds for a case that leaves an option out. A value of a named schema
   is the SDK's record of it (ocaml/sdk/lib/records.ml), built member by
   member as the records generator names them. *)

module O = Ocaml_syntax

let banner = Banner.ocaml ~from_:("protocol/specs/src/" ^ Table.file) __FILE__
let name (e : Table.entry) = Text.snake e.name

module Records = Ocaml_sdk.Records
module Enums = Ocaml_sdk.Enums

let records name = "Records." ^ Enums.module_name name

(* [value] as the record [holder]'s member [wire] holds it: an enumeration
   stated in place is the holder's module of it, and one named is its module
   of Enums. *)
let rec literal ~holder ~wire : Table.typed -> Parsetree.expression = function
  | T_text s -> O.string s
  | T_integer n -> O.int n
  | T_boolean b -> O.bool b
  | T_member { enum; value; stated } ->
      O.construct
        ((if stated then
            records holder ^ "."
            ^ String.capitalize_ascii (Records.field_name wire)
          else "Enums." ^ Enums.module_name enum)
        ^ "." ^ Enums.constructor value)
  | T_record { record; fields } ->
      O.record
        (List.map
           (fun (f : Table.field) ->
             let field = records record ^ "." ^ Records.field_name f.wire in
             ( field,
               match f.given with
               | Some v when f.required -> literal ~holder:record ~wire:f.wire v
               | Some v -> O.some (literal ~holder:record ~wire:f.wire v)
               | None -> O.none ))
           fields)
  | T_branch { union; variant; value } ->
      O.construct
        (records union ^ "." ^ variant)
        ~arg:(literal ~holder ~wire value)

let value (e : Table.entry) =
  match e.value with
  | Text s | Member { value = s; _ } -> (O.type_ "string", O.string s)
  | Integer { value; _ } -> (O.type_ "int", O.int value)
  | Boolean b -> (O.type_ "bool", O.bool b)
  | Read { schema; typed; _ } ->
      ( O.type_ (records schema ^ ".t"),
        literal ~holder:schema ~wire:e.name typed )

let files (t : Table.t) =
  [
    O.implementation ~path:"ocaml/sdk/lib/option_defaults.ml" ~banner
      (List.map (fun e -> O.let_ (name e) (snd (value e))) t);
    O.interface ~path:"ocaml/sdk/lib/option_defaults.mli" ~banner
      (List.map (fun e -> O.val_ (name e) (fst (value e))) t);
  ]
