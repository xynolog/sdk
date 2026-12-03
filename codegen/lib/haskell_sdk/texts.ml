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
