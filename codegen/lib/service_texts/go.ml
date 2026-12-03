(* Go: go/servicetexts/texts_gen.go, beside the tables (package
   servicetables): a function for each text, its placeholders its
   parameters, in the order they appear. *)

module G = Go_syntax

let path = "go/servicetexts/texts_gen.go"
let pascal words = String.concat "" (List.map String.capitalize_ascii words)

(* Go's keywords, which no parameter may be named: such a one is written
   with an underscore after it. *)
let keywords =
  [
    "break";
    "case";
    "chan";
    "const";
    "continue";
    "default";
    "defer";
    "else";
    "fallthrough";
    "for";
    "func";
    "go";
    "goto";
    "if";
    "import";
    "interface";
    "map";
    "package";
    "range";
    "return";
    "select";
    "struct";
    "switch";
    "type";
    "var";
  ]

let name hole =
  match Model.words hole with
  | [] -> invalid_arg "Service_texts.Go: a placeholder of no words"
  | first :: rest ->
      let n = first ^ pascal rest in
      if List.mem n keywords then n ^ "_" else n

let piece (t : Model.t) = function
  | Placeholders.Literal text -> G.Quoted text
  | Hole hole -> (
      match
        (List.find (fun (p : Model.param) -> p.hole = hole) t.params).form
      with
      | Text -> G.Name (name hole)
      | Digits n ->
          G.Call
            ( G.Name "fmt.Sprintf",
              [ G.Quoted (Printf.sprintf "%%0%dd" n); G.Name (name hole) ] ))

let text (t : Model.t) =
  let fn = pascal t.words in
  G.Func
    {
      doc =
        G.prose
          (String.concat " "
             (List.filter (( <> ) "")
                [ fn ^ " fills " ^ Docs.place t; t.about ]));
      receiver = None;
      name = fn;
      params =
        List.map
          (fun (p : Model.param) ->
            ( name p.hole,
              G.Named
                (match p.form with Text -> "string" | Digits _ -> "uint64") ))
          t.params;
      results = Unnamed [ G.Named "string" ];
      body =
        G.Block
          [
            G.Return
              [
                (match List.map (piece t) t.pieces with
                | first :: rest ->
                    List.fold_left
                      (fun sum e -> G.Binary (sum, G.Add, e))
                      first rest
                | [] -> G.Quoted "");
              ];
          ];
    }

let file texts =
  let digits =
    List.exists
      (fun (t : Model.t) ->
        List.exists
          (fun (p : Model.param) ->
            match p.form with Digits _ -> true | Text -> false)
          t.params)
      texts
  in
  {
    Output.path;
    text =
      G.text
        {
          header =
            G.verbatim
              ("Code generated from " ^ Docs.from_
             ^ " — DO NOT EDIT.\n\nRegenerate: make generate ("
             ^ Banner.writer __FILE__ ^ ")");
          package = "servicetexts";
          imports = (if digits then [ [ "fmt" ] ] else []);
          decls = List.map text texts;
        };
  }

(* go/servicetexts/rows_gen_test.go, which servicetexts_test.go reads:
   [Rows]. *)
let rows_path = "go/servicetexts/rows_gen_test.go"

let rows_file texts =
  let plain, numbered = Rows.split texts in
  let call (t : Model.t) =
    G.call (pascal t.words)
      (List.map
         (fun p ->
           match Rows.given p with
           | `Text given -> G.Quoted given
           | `Number n -> G.Int (int_of_string (Rows.digits n)))
         t.params)
  in
  let row (t : Model.t) extra =
    G.item
      (G.lines
         ([
            G.keyed "function" (G.Quoted (pascal t.words));
            G.keyed "file" (G.Quoted t.table);
            G.keyed "table"
              (G.Name ("servicetables." ^ Go_types.table_model t.table));
            G.keyed "place"
              (G.inline ~of_:(G.Slice (G.Named "string"))
                 (List.map (fun s -> G.item (G.Quoted s)) t.path));
          ]
         @ extra
         @ [ G.keyed "filled" (call t) ]))
  in
  let field doc name type_ =
    { G.doc = G.prose doc; names = [ name ]; type_; tag = None }
  in
  let string_ = G.Named "string" in
  let common =
    [
      field "function is the function's name." "function" string_;
      field "file is the table's file under protocol/specs/src." "file" string_;
      field "table is the table, as package servicetables holds it." "table"
        (G.Named "any");
      field
        "place is the text's place there: each member's name or row's index."
        "place" (G.Slice string_);
    ]
  in
  let filled = field "filled is what the function answers." "filled" string_ in
  let type_ name doc fields =
    G.Type
      {
        doc = G.prose doc;
        name;
        params = [];
        def = Struct { fields; spacing = Spaced };
      }
  in
  {
    Output.path = rows_path;
    text =
      G.text
        {
          header =
            G.verbatim
              ("Code generated from " ^ Docs.from_
             ^ " — DO NOT EDIT.\n\nRegenerate: make generate ("
             ^ Banner.writer __FILE__ ^ ")");
          package = "servicetexts";
          imports = [ [ "github.com/xynolog/sdk/go/servicetables" ] ];
          decls =
            [
              type_ "row" "row is a text's function, called as rows says."
                (common @ [ filled ]);
              type_ "numberedRow"
                "numberedRow is a text's function that takes a number, called \
                 as numbered says."
                (common
                @ [
                    field "number is the digits its number is given." "number"
                      string_;
                    filled;
                  ]);
              G.Var
                (G.spec
                   ~doc:
                     (G.prose
                        ("rows is each that takes no number. " ^ Rows.about))
                   "rows"
                   (G.lines ~of_:(G.Slice (G.Named "row"))
                      (List.map (fun t -> row t []) plain)));
              G.Var
                (G.spec
                   ~doc:
                     (G.prose
                        ("numbered is each that takes a number. " ^ Rows.about))
                   "numbered"
                   (G.lines ~of_:(G.Slice (G.Named "numberedRow"))
                      (List.map
                         (fun (t, digits) ->
                           row t [ G.keyed "number" (G.Quoted digits) ])
                         numbered)));
            ];
        };
  }
