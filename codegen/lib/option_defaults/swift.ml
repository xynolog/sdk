(* The option defaults as the Swift SDK reads them
   (swift/sdk/Sources/Xynolog/Generated/OptionDefaults.swift): in the enum
   OptionDefaults a constant per row under its name, a value of an
   enumeration its case, and a value of a named schema built as its model
   builds it. They are public, as a public function's default argument must
   be. *)

module S = Swift_syntax

let path = "swift/sdk/Sources/Xynolog/Generated/OptionDefaults.swift"

(* A value of a named schema as the SDK's models build it: a record by its
   initializer, given each member the value states but those its schema fixes,
   which the initializer sets itself; a union's branch by its case. *)
let rec literal : Table.typed -> S.expr = function
  | T_text s -> S.String s
  | T_integer n -> S.Int n
  | T_boolean b -> S.Bool b
  | T_member { value; _ } ->
      S.Implicit_member (Swift_sdk.Models.enum_case value)
  | T_record { record; fields } ->
      S.Call
        ( S.Name record,
          List.filter_map
            (fun (f : Table.field) ->
              match f.given with
              | Some v when not f.fixed ->
                  Some
                    {
                      S.label = Some (Swift_sdk.Models.member_name f.wire);
                      value = literal v;
                    }
              | _ -> None)
            fields )
  | T_branch { union; variant; value } ->
      S.Call
        ( S.Member (S.Name union, String.uncapitalize_ascii variant),
          [ { S.label = None; value = literal value } ] )

let constant (e : Table.entry) =
  let type_, value =
    match e.value with
    | Text s -> ("String", S.String s)
    | Integer { value; _ } -> ("Int", S.Int value)
    | Boolean b -> ("Bool", S.Bool b)
    | Member { enum; value } ->
        (enum, S.Implicit_member (Swift_sdk.Models.enum_case value))
    | Read { schema; typed; _ } -> (schema, literal typed)
  in
  {
    S.doc = [ e.docs ];
    modifiers = [ "public"; "static" ];
    body =
      S.Property
        {
          var = false;
          name = e.name;
          type_ = Some (S.Named type_);
          value = Some value;
        };
  }

let file (t : Table.t) =
  {
    Output.path;
    text =
      S.print
        {
          banner =
            Banner.lines ~from_:("protocol/specs/src/" ^ Table.file) __FILE__;
          imports = [ { S.module_ = "Foundation"; testable = false } ];
          decls =
            [
              ( S.Blank,
                {
                  S.doc =
                    [
                      "What a public option of the client is when its caller \
                       leaves it out, where the client decides it.";
                    ];
                  modifiers = [ "public" ];
                  body =
                    S.Enum
                      {
                        name = "OptionDefaults";
                        generics = [];
                        inherits = [];
                        layout = S.Lines;
                        members = List.map constant t;
                      };
                } );
            ];
        };
  }
