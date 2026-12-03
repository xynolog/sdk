(* OCaml: ocaml/sdk/lib/service_texts.ml, beside the tables
   (service_tables.ml): a function for each text, each placeholder a
   labelled argument, and a text of none a function of [()]. *)

module O = Ocaml_syntax

let path = "ocaml/sdk/lib/service_texts.ml"
let snake words = String.concat "_" words

(* OCaml's keywords, which no label may be: such a one is written with an
   underscore after it, as the SDK's records write a field. *)
let keywords =
  [
    "and";
    "as";
    "assert";
    "begin";
    "class";
    "constraint";
    "do";
    "done";
    "downto";
    "else";
    "end";
    "exception";
    "external";
    "false";
    "for";
    "fun";
    "function";
    "functor";
    "if";
    "in";
    "include";
    "inherit";
    "initializer";
    "lazy";
    "let";
    "match";
    "method";
    "module";
    "mutable";
    "new";
    "nonrec";
    "object";
    "of";
    "open";
    "or";
    "private";
    "rec";
    "sig";
    "struct";
    "then";
    "to";
    "true";
    "try";
    "type";
    "val";
    "virtual";
    "when";
    "while";
    "with";
  ]

let label hole =
  let n = snake (Model.words hole) in
  if List.mem n keywords then n ^ "_" else n

let piece (t : Model.t) = function
  | Placeholders.Literal text -> O.string text
  | Hole hole -> (
      let value = O.ident (label hole) in
      match
        (List.find (fun (p : Model.param) -> p.hole = hole) t.params).form
      with
      | Text -> value
      | Digits n ->
          O.call "Printf.sprintf"
            [ O.string (Printf.sprintf "%%0%dd" n); value ])

let text (t : Model.t) =
  let body =
    match t.pieces with
    | [ Literal text ] -> O.string text
    | pieces ->
        O.call "String.concat"
          [ O.string ""; O.list (List.map (piece t) pieces) ]
  in
  let value =
    match t.params with
    | [] -> O.fun_ [ O.Pattern.unit ] body
    | params ->
        O.fun_labeled
          (List.map
             (fun (p : Model.param) ->
               (Asttypes.Labelled (label p.hole), O.Pattern.var (label p.hole)))
             params)
          body
  in
  Ast_helper.Str.value Asttypes.Nonrecursive
    [
      Ast_helper.Vb.mk
        ~attrs:[ O.doc (Docs.prose t) ]
        (Ast_helper.Pat.var (O.named (snake t.words)))
        value;
    ]

let file texts =
  O.implementation ~path
    ~banner:(Banner.ocaml ~from_:Docs.from_ __FILE__)
    (List.map text texts)

(* ocaml/sdk/test/service_text_rows.ml, which test/service_texts.ml reads:
   [Rows]. *)
let rows_path = "ocaml/sdk/test/service_text_rows.ml"

let rows_file texts =
  let plain, numbered = Rows.split texts in
  let call (t : Model.t) =
    let f = O.ident ("Xynolog.Service_texts." ^ snake t.words) in
    match t.params with
    | [] -> O.apply f [ O.unit ]
    | params ->
        Ast_helper.Exp.apply f
          (List.map
             (fun (p : Model.param) ->
               ( Asttypes.Labelled (label p.hole),
                 match Rows.given p with
                 | `Text given -> O.string given
                 | `Number n -> O.int (int_of_string (Rows.digits n)) ))
             params)
  in
  let row (t : Model.t) extra =
    let table =
      "Xynolog.Service_tables."
      ^ String.capitalize_ascii (Places.model_of t.table)
    in
    O.record
      ([
         ("function_", O.string (snake t.words));
         ("table", O.string t.table);
         ("json", O.call (table ^ ".t_json") [ O.ident (table ^ ".table") ]);
         ("place", O.list (List.map O.string t.path));
       ]
      @ extra
      @ [ ("filled", call t) ])
  in
  let string_ = O.type_ "string" in
  let common =
    [
      ("function_", string_);
      ("table", string_);
      ("json", O.type_ "Yojson.Safe.t");
      ("place", O.type_ ~args:[ string_ ] "list");
    ]
  in
  O.implementation ~path:rows_path
    ~banner:(Banner.ocaml ~from_:Docs.from_ __FILE__)
    [
      O.type_item
        (O.type_declaration "row" (Record (common @ [ ("filled", string_) ])));
      O.type_item
        (O.type_declaration "numbered"
           (Record (common @ [ ("number", string_); ("filled", string_) ])));
      O.let_
        ~type_:(O.type_ ~args:[ O.type_ "row" ] "list")
        "rows"
        (O.list (List.map (fun t -> row t []) plain));
      O.let_
        ~type_:(O.type_ ~args:[ O.type_ "numbered" ] "list")
        "numbered"
        (O.list
           (List.map
              (fun (t, digits) -> row t [ ("number", O.string digits) ])
              numbered));
    ]
