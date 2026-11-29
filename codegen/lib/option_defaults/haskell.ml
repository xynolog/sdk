(* The option defaults as the Haskell SDK reads them
   (generated/Xynolog/Internal/Generated/OptionDefaults.hs): a value per row
   under its name, an integer an Integer as the SDK's models hold one, a
   value of an enumeration its constructor, and a value of a named schema
   built as the SDK's models build it. *)

module H = Haskell_syntax

let name = "Xynolog.Internal.Generated.OptionDefaults"

(* A value of a named schema as the SDK's models build it: a record by its
   fields, a member it does not require a Maybe; a union's branch by the
   union's constructor of it; an enumeration's value by its constructor. *)
let rec literal : Table.typed -> H.expr = function
  | T_text s -> H.Str s
  | T_integer n -> H.Int n
  | T_boolean b -> H.Name (if b then "True" else "False")
  | T_member { enum; value; _ } -> H.Name (enum ^ Naming.variant value)
  | T_record { record; fields } ->
      H.Construct
        ( record,
          List.map
            (fun (f : Table.field) ->
              ( H.field record f.wire,
                match f.given with
                | Some v when f.required -> literal v
                | Some v -> H.Apply (H.Name "Just", [ literal v ])
                | None -> H.Name "Nothing" ))
            fields )
  | T_branch { union; variant; value } ->
      H.Apply (H.Name (union ^ variant), [ literal value ])

(* The types whose constructors a value names. *)
let rec types : Table.typed -> string list = function
  | T_text _ | T_integer _ | T_boolean _ -> []
  | T_member { enum; _ } -> [ enum ]
  | T_record { record; fields } ->
      record
      :: List.concat_map
           (fun (f : Table.field) -> Option.fold ~none:[] ~some:types f.given)
           fields
  | T_branch { union; value; _ } -> union :: types value

let constant (e : Table.entry) =
  let type_, body =
    match e.value with
    | Text s -> ("Text", H.Str s)
    | Integer { value; _ } -> ("Integer", H.Int value)
    | Boolean b -> ("Bool", H.Name (if b then "True" else "False"))
    | Member { enum; value } -> (enum, H.Name (enum ^ Naming.variant value))
    | Read { schema; typed; _ } -> (schema, literal typed)
  in
  H.value ~about:[ e.docs ] e.name (H.T_name type_) body

let file (t : Table.t) =
  let named =
    List.sort_uniq String.compare
      (List.concat_map
         (fun (e : Table.entry) ->
           match e.value with
           | Member { enum; _ } -> [ enum ]
           | Read { schema; typed; _ } -> schema :: types typed
           | Text _ | Integer _ | Boolean _ -> [])
         t)
  in
  H.file ~under:"generated"
    {
      H.banner =
        Banner.lines ~from_:("protocol/specs/src/" ^ Table.file) __FILE__;
      extensions = [ "OverloadedStrings" ];
      name;
      imports =
        [
          H.import "Data.Text" ~items:[ Plain "Text" ];
          H.import "Xynolog.Types" ~items:(List.map (fun n -> H.All n) named);
        ];
      body = List.map constant t;
    }
