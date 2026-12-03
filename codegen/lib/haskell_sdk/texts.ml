(* The texts of the services' tables that are filled ([Service_texts.Model]),
   as Xynolog.ServiceTexts, beside the tables (Xynolog.ServiceTables): a
   function for each text, its placeholders its arguments, in the order they
   appear. *)

module H = Haskell_syntax
module M = Service_texts.Model

let name = "Xynolog.ServiceTexts"
let pascal words = String.concat "" (List.map String.capitalize_ascii words)

let camel = function
  | [] -> invalid_arg "Haskell_sdk.Texts: a name of no words"
  | first :: rest -> first ^ pascal rest

(* Haskell's reserved words, and what the Prelude names that an argument
   would shadow: such an argument is written with a prime after it. *)
let taken =
  [
    "case";
    "class";
    "data";
    "default";
    "deriving";
    "do";
    "else";
    "foreign";
    "if";
    "import";
    "in";
    "infix";
    "infixl";
    "infixr";
    "instance";
    "let";
    "module";
    "newtype";
    "of";
    "then";
    "type";
    "where";
    "id";
    "max";
    "min";
    "lines";
    "words";
    "show";
    "read";
    "error";
    "length";
    "head";
    "tail";
    "last";
    "init";
    "filter";
    "map";
    "not";
    "seq";
    "mod";
    "div";
    "rem";
    "sum";
    "product";
    "maybe";
    "either";
    "fst";
    "snd";
    "const";
    "flip";
    "zip";
    "concat";
    "print";
    "span";
    "lookup";
    "until";
  ]

let argument hole =
  let n = camel (M.words hole) in
  if List.mem n taken then n ^ "'" else n

let pieces (t : M.t) = function
  | Placeholders.Literal text -> [ H.Str text ]
  | Hole hole -> (
      let value = H.Name (argument hole) in
      match (List.find (fun (p : M.param) -> p.hole = hole) t.params).form with
      | Text -> [ value ]
      | Digits n ->
          let shown =
            H.Apply (H.Name "T.pack", [ H.Apply (H.Name "show", [ value ]) ])
          in
          [
            H.Apply
              ( H.Name "T.replicate",
                [
                  H.Infix
                    (H.Int n, [ ("-", H.Apply (H.Name "T.length", [ shown ])) ]);
                  H.Str "0";
                ] );
            shown;
          ])

let text (t : M.t) =
  H.Value
    {
      about = Service_texts.Docs.lines t;
      name = camel t.words;
      type_ =
        List.fold_right
          (fun (p : M.param) result ->
            H.T_fun
              ( H.T_name
                  (match p.form with Text -> "Text" | Digits _ -> "Natural"),
                result ))
          t.params (H.T_name "Text");
      clauses =
        [
          {
            H.patterns =
              List.map (fun (p : M.param) -> H.Var (argument p.hole)) t.params;
            body =
              (match List.concat_map (pieces t) t.pieces with
              | [ one ] -> one
              | first :: rest ->
                  H.Infix (first, List.map (fun e -> ("<>", e)) rest)
              | [] -> H.Str "");
          };
        ];
    }

let module_ texts =
  {
    H.banner = Banner.lines ~from_:Service_texts.Docs.from_ __FILE__;
    extensions = [ "OverloadedStrings" ];
    name;
    imports =
      [
        H.import "Data.Text" ~items:[ Plain "Text" ];
        H.import "Data.Text" ~qualified:"T";
        H.import "Numeric.Natural" ~items:[ Plain "Natural" ];
      ];
    body = List.map text texts;
  }

(* Xynolog.Internal.Generated.ServiceTextRows, under test/, which Main.hs
   reads: [Service_texts.Rows], each row its function's name, its table's
   file, its place there and what it answers, and a numbered row the digits
   its number is given before what it answers. *)
let rows_module texts =
  let module R = Service_texts.Rows in
  let plain, numbered = R.split texts in
  let call (t : M.t) =
    match
      List.map
        (fun p ->
          match R.given p with
          | `Text given -> H.Str given
          | `Number n -> H.Int (int_of_string (R.digits n)))
        t.params
    with
    | [] -> H.Name (camel t.words)
    | args -> H.Apply (H.Name (camel t.words), args)
  in
  let row (t : M.t) extra =
    H.Tuple
      ([
         H.Str (camel t.words);
         H.Str t.table;
         H.List (List.map (fun s -> H.Str s) t.path);
       ]
      @ extra
      @ [ call t ])
  in
  let text = H.T_name "Text" in
  {
    H.banner = Banner.lines ~from_:Service_texts.Docs.from_ __FILE__;
    extensions = [ "OverloadedStrings" ];
    name = "Xynolog.Internal.Generated.ServiceTextRows";
    imports = [ H.import "Data.Text" ~items:[ Plain "Text" ]; H.import name ];
    body =
      [
        H.value
          ~about:
            [
              R.about
              ^ " Each that takes no number: its name, its table, its place \
                 there, and what it answers.";
            ]
          "serviceTextRows"
          (H.T_list (H.T_tuple [ text; text; H.T_list text; text ]))
          (H.List (List.map (fun t -> row t []) plain));
        H.value
          ~about:
            [
              R.about
              ^ " Each that takes a number: its name, its table, its place \
                 there, the digits its number is given, and what it answers.";
            ]
          "numberedServiceTextRows"
          (H.T_list (H.T_tuple [ text; text; H.T_list text; text; text ]))
          (H.List
             (List.map (fun (t, digits) -> row t [ H.Str digits ]) numbered));
      ];
  }
