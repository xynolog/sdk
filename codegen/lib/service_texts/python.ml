(* Python: python/sdk/src/xynolog/service_texts.py, beside the tables
   (service_tables.py): a function for each text, each placeholder a
   keyword-only parameter, so a call that leaves one out or names one the
   text has not fails its type check. *)

module P = Python_syntax

let path = "python/sdk/src/xynolog/service_texts.py"
let snake words = String.concat "_" words

let param (p : Model.param) =
  {
    P.param = snake (Model.words p.hole);
    type_ = P.Name (match p.form with Text -> "str" | Digits _ -> "int");
    default = None;
  }

let piece (t : Model.t) = function
  | Placeholders.Literal text -> P.Str text
  | Hole hole -> (
      let name = P.Name (snake (Model.words hole)) in
      match
        (List.find (fun (p : Model.param) -> p.hole = hole) t.params).form
      with
      | Text -> name
      | Digits n ->
          P.call "format"
            [ P.item name; P.item (P.Str (Printf.sprintf "0%dd" n)) ])

let text (t : Model.t) =
  let body =
    match List.map (piece t) t.pieces with
    | first :: rest ->
        List.fold_left (fun sum e -> P.Binary (sum, P.Add, e)) first rest
    | [] -> P.Str ""
  in
  P.Def
    {
      is_async = false;
      name = snake t.words;
      self = false;
      params = [];
      keyword_only = List.map param t.params;
      returns = P.Name "str";
      doc = Some (Wrapped (Docs.prose t));
      body = [ P.Return body ];
    }

let file texts =
  {
    Output.path;
    text =
      P.text
        {
          header = Banner.python_lines ~from_:Docs.from_ __FILE__;
          doc =
            Wrapped
              "The texts of the tables the services keep to that are filled, \
               each a function: its placeholders are its keyword-only \
               parameters, and it answers the text filled. A number a table \
               states the digits of, as an event file's, is written in them, \
               with leading zeros.";
          imports = [];
          body =
            P.assign "__all__"
              ~value:
                (P.List
                   (P.items ~magic:true
                      (List.map
                         (fun (t : Model.t) -> P.item (P.Str (snake t.words)))
                         texts)))
            :: List.map text texts;
        };
  }

(* python/sdk/tests/service_text_rows.py, which tests/test_service_texts.py
   reads: [Rows]. *)
let rows_path = "python/sdk/tests/service_text_rows.py"

let rows_file texts =
  let plain, numbered = Rows.split texts in
  let call (t : Model.t) =
    P.call
      ("service_texts." ^ snake t.words)
      (List.map
         (fun (p : Model.param) ->
           P.keyword
             (snake (Model.words p.hole))
             (match Rows.given p with
             | `Text given -> P.Str given
             | `Number n -> P.Int (int_of_string (Rows.digits n))))
         t.params)
  in
  let fields (t : Model.t) =
    [
      P.keyword "function" (P.Str (snake t.words));
      P.keyword "table" (P.Str t.table);
      P.keyword "place" (P.strings t.path);
    ]
  in
  let str = P.Name "str" in
  let common =
    [
      P.field ~doc:"The function's name." "function" str;
      P.field ~doc:"The table's file under protocol/specs/src." "table" str;
      P.field ~doc:"The text's place there: each member's name or row's index."
        "place"
        (P.sub "tuple" [ P.item str; P.item P.Ellipsis ]);
    ]
  in
  let filled = P.field ~doc:"What the function answers." "filled" str in
  (* The rows' type is stated: pyright infers none for a tuple of as many. *)
  let all name type_ rows row doc =
    P.assign
      ~annotation:
        (P.sub "Final"
           [
             P.item
               (P.sub "tuple" [ P.item (P.Name type_); P.item P.Ellipsis ]);
           ])
      ~value:(P.tuple ~magic:true (List.map (fun r -> P.item (row r)) rows))
      ~doc:(P.As_is doc) name
  in
  {
    Output.path = rows_path;
    text =
      P.text
        {
          header = Banner.python_lines ~from_:Docs.from_ __FILE__;
          doc = Wrapped (Rows.about ^ " A test holds each to the text there.");
          imports =
            [
              [
                From ("dataclasses", [ "dataclass" ]);
                From ("typing", [ "Final"; "final" ]);
              ];
              [ From ("xynolog", [ "service_texts" ]) ];
            ];
          body =
            [
              P.assign "__all__"
                ~value:
                  (P.List
                     (P.items
                        (List.map
                           (fun n -> P.item (P.Str n))
                           [ "NUMBERED"; "ROWS"; "Numbered"; "Row" ])));
              P.frozen_dataclass
                ~doc:(P.As_is "A text's function, called as `ROWS` says.") "Row"
                (common @ [ filled ]);
              P.frozen_dataclass
                ~doc:
                  (P.As_is
                     "A text's function that takes a number, called as \
                      `NUMBERED` says.")
                "Numbered"
                (common
                @ [
                    P.field ~doc:"The digits its number is given." "number" str;
                    filled;
                  ]);
              all "ROWS" "Row" plain
                (fun t ->
                  P.call "Row" (fields t @ [ P.keyword "filled" (call t) ]))
                "Each text's function that takes no number.";
              all "NUMBERED" "Numbered" numbered
                (fun (t, digits) ->
                  P.call "Numbered"
                    (fields t
                    @ [
                        P.keyword "number" (P.Str digits);
                        P.keyword "filled" (call t);
                      ]))
                "Each text's function that takes a number.";
            ];
        };
  }
