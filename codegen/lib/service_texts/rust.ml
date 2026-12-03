(* Rust: rust/sdk/src/generated/service_texts.rs, which
   rust/sdk/src/service_texts.rs includes beside the tables
   (service_tables.rs): a function for each text, its placeholders its
   parameters, in the order they appear. *)

module R = Rust_syntax

let path = "rust/sdk/src/generated/service_texts.rs"
let snake words = String.concat "_" words

let param (p : Model.param) =
  let name = snake (Model.words p.hole) in
  match p.form with
  | Text -> R.Param (name, R.str_ty)
  | Digits _ -> R.Param (name, R.named "u64")

(* rustfmt keeps a literal whole, so a long one is written in pieces. *)
let width = 64

let piece (t : Model.t) = function
  | Placeholders.Literal text ->
      List.map (fun c -> R.Str c) (Docs.chunks ~width text)
  | Hole hole -> (
      let name = snake (Model.words hole) in
      match
        (List.find (fun (p : Model.param) -> p.hole = hole) t.params).form
      with
      | Text -> [ R.p name ]
      | Digits n ->
          [
            R.Ref_of
              (R.Macro ("format", [ R.Str (Printf.sprintf "{%s:0%d}" name n) ]));
          ])

let text (t : Model.t) =
  R.Fn
    (R.fn_ ~doc:(Docs.lines t) ~vis:Pub ~params:(List.map param t.params)
       ~ret:(R.named "String") (snake t.words)
       [
         R.Tail
           (match t.pieces with
           | [ Literal text ] when String.length text <= width ->
               R.Method (R.Str text, "to_owned", [])
           | pieces ->
               R.Method
                 (R.Array (List.concat_map (piece t) pieces), "concat", []));
       ])

let file texts =
  {
    Output.path;
    text =
      R.text
        ~header:(Banner.lines ~from_:Docs.from_ __FILE__)
        (List.concat_map (fun t -> [ text t; R.Blank ]) texts);
  }

(* rust/sdk/tests/generated/service_text_rows.rs, which
   rust/sdk/tests/service_texts.rs takes as its module [rows]: [Rows]. *)
let rows_path = "rust/sdk/tests/generated/service_text_rows.rs"

let rows_file texts =
  let plain, numbered = Rows.split texts in
  let call (t : Model.t) =
    R.call (snake t.words)
      (List.map
         (fun p ->
           match Rows.given p with
           | `Text given -> R.Str given
           | `Number n -> R.Int (int_of_string (Rows.digits n)))
         t.params)
  in
  let fields (t : Model.t) =
    [
      ("function", R.Str (snake t.words));
      ("table", R.Str t.table);
      ("place", R.Ref_of (R.Array (List.map (fun s -> R.Str s) t.path)));
    ]
  in
  let common =
    [
      R.field ~doc:[ "The function's name." ] "function" R.static_str;
      R.field
        ~doc:[ "The table's file under protocol/specs/src." ]
        "table" R.static_str;
      R.field
        ~doc:[ "The text's place there: each member's name or row's index." ]
        "place"
        (R.Ref (Some "'static", R.Slice R.static_str));
    ]
  in
  let filled =
    R.field ~doc:[ "What the function answers." ] "filled" (R.named "String")
  in
  let struct_ name doc fields =
    R.Struct_def
      { doc; attrs = []; vis = Pub; name; generics = []; body = Fields fields }
  in
  let list name ty doc rows row =
    R.Fn
      (R.fn_ ~doc ~vis:Pub
         ~ret:(R.Array_of (R.named ty, List.length rows))
         name
         [ R.Tail (R.Array (List.map row rows)) ])
  in
  {
    Output.path = rows_path;
    text =
      R.text
        ~header:(Banner.lines ~from_:Docs.from_ __FILE__)
        [
          R.Use [ "xynolog"; "service_texts"; "*" ];
          R.Blank;
          struct_ "Row"
            [ "A text's function, called as [`rows`] says." ]
            (common @ [ filled ]);
          R.Blank;
          struct_ "Numbered"
            [
              "A text's function that takes a number, called as [`numbered`] \
               says.";
            ]
            (common
            @ [
                R.field
                  ~doc:[ "The digits its number is given." ]
                  "number" R.static_str;
                filled;
              ]);
          R.Blank;
          list "rows" "Row" [ Rows.about; ""; "Each that takes no number." ]
            plain (fun t ->
              R.Struct ([ "Row" ], fields t @ [ ("filled", call t) ], None));
          R.Blank;
          list "numbered" "Numbered"
            [ Rows.about; ""; "Each that takes a number." ] numbered
            (fun (t, digits) ->
              R.Struct
                ( [ "Numbered" ],
                  fields t @ [ ("number", R.Str digits); ("filled", call t) ],
                  None ));
        ];
  }
