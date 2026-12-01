(* The kinds of id as the Go SDK's package api declares them
   (go/api/ids_gen.go): a type of its own for each, made only through the
   kind's rule, which spells [\S] as the spec's ECMAScript reads it, which
   RE2 does not.

   The Go types group writes the rest of package api (go/api/types_gen.go)
   but the kinds, which it names and leaves to this. *)

let path = "go/api/ids_gen.go"

module G = Go_syntax

let lower name =
  String.make 1 (Char.lowercase_ascii name.[0])
  ^ String.sub name 1 (String.length name - 1)

let kind (k : Table.kind) =
  let name = k.name in
  let rule = lower name ^ "Rule" and pattern = lower name ^ "Pattern" in
  let id = G.Named name and text = G.Name "text" in
  let invalid value =
    G.Unary
      ( G.Address,
        G.inline ~of_:(G.Named "InvalidIdentifierError")
          [
            G.keyed "Kind" (G.Quoted name);
            G.keyed "Pattern" (G.Name pattern);
            G.keyed "Value" value;
          ] )
  in
  let errors = G.Unnamed [ G.Named "error" ] in
  let held = G.Binary (G.Name "id.text", G.Eq, G.Quoted "") in
  [
    G.Type
      {
        params = [];
        doc =
          G.prose k.description
          @ G.verbatim
              (Printf.sprintf
                 "\n\
                  It is made only by Parse%s, which holds text to the kind's \
                  rule, and\n\
                  by decoding, which goes through the same rule. Its zero \
                  value is no id: it\n\
                  is refused wherever an id is written, and IsZero names it."
                 name);
        name;
        def = G.Is (G.Struct_type ([ "text" ], G.Named "string"));
      };
    G.Const (G.spec pattern (G.Quoted k.pattern));
    G.Var
      (G.spec rule
         (G.call "regexp.MustCompile"
            [
              G.Quoted
                ("^"
                ^ Table.spelled ~point:(Printf.sprintf "\\x{%x}") k.whole
                ^ "$");
            ]));
    G.func
      ~doc:
        (G.verbatim
           (Printf.sprintf
              "Parse%s is text as a %s, or an *InvalidIdentifierError when the\n\
               kind's rule refuses it."
              name name))
      ~params:[ ("text", G.Named "string") ]
      ~results:(G.Unnamed [ id; G.Named "error" ])
      ("Parse" ^ name)
      (G.Block
         [
           G.If
             ( G.Unary (G.Not, G.call (rule ^ ".MatchString") [ text ]),
               [ G.Return [ G.inline ~of_:id []; invalid text ] ] );
           G.Return [ G.inline ~of_:id [ G.keyed "text" text ]; G.Name "nil" ];
         ]);
    G.func
      ~doc:[ G.Line "String is the id's text." ]
      ~receiver:("id", id) ~results:(G.Unnamed [ G.Named "string" ]) "String"
      (G.One_line (G.Return [ G.Name "id.text" ]));
    G.func
      ~doc:
        [
          G.Line "IsZero reports whether id is the zero value, which is no id.";
        ]
      ~receiver:("id", id) ~results:(G.Unnamed [ G.Named "bool" ]) "IsZero"
      (G.One_line (G.Return [ held ]));
    G.func
      ~doc:
        (G.verbatim
           "MarshalText is the id's text. The zero value is refused, as the \
            rule refuses\n\
            empty text.")
      ~receiver:("id", id)
      ~results:(G.Unnamed [ G.Slice (G.Named "byte"); G.Named "error" ])
      "MarshalText"
      (G.Block
         [
           G.If (held, [ G.Return [ G.Name "nil"; invalid (G.Quoted "") ] ]);
           G.Return
             [
               G.Convert (G.Slice (G.Named "byte"), G.Name "id.text");
               G.Name "nil";
             ];
         ]);
    G.func
      ~doc:[ G.Line "UnmarshalText holds decoded text to the kind's rule." ]
      ~receiver:("id", G.Pointer id)
      ~params:[ ("text", G.Slice (G.Named "byte")) ]
      ~results:errors "UnmarshalText"
      (G.Block
         [
           G.Define
             ( [ "parsed"; "err" ],
               G.call ("Parse" ^ name) [ G.Convert (G.Named "string", text) ] );
           G.If
             ( G.Binary (G.Name "err", G.Ne, G.Name "nil"),
               [ G.Return [ G.Name "err" ] ] );
           G.Assign (G.Unary (G.Deref, G.Name "id"), G.Name "parsed");
           G.Return [ G.Name "nil" ];
         ]);
  ]

let text kinds =
  G.text
    {
      header =
        G.verbatim
          ("Code generated from protocol/specs/src/identifiers/kinds.json and \
            each kind's schema — DO NOT EDIT.\n\n\
            Regenerate: make generate (" ^ Banner.writer __FILE__
         ^ ")\n\
            The TypeScript, Python and Rust kinds are generated from the same \
            table.");
      package = "api";
      imports = [ [ "regexp" ] ];
      decls = List.concat_map kind kinds;
    }

let file kinds = { Output.path; text = text kinds }
