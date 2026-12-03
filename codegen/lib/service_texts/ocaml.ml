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
