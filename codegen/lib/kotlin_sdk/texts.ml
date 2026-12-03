(* The texts of the services' tables that are filled ([Service_texts.Model]),
   as xynolog.services.ServiceTexts, beside the tables (ServiceTables): a
   function for each text, its placeholders its parameters, in the order
   they appear. *)

module K = Kotlin_syntax
module M = Service_texts.Model

let name = "ServiceTexts"
let pascal words = String.concat "" (List.map String.capitalize_ascii words)

let camel = function
  | [] -> invalid_arg "Kotlin_sdk.Texts: a name of no words"
  | first :: rest -> first ^ pascal rest

let piece (t : M.t) = function
  | Placeholders.Literal text -> K.Str text
  | Hole hole -> (
      let value = K.Name (camel (M.words hole)) in
      match (List.find (fun (p : M.param) -> p.hole = hole) t.params).form with
      | Text -> value
      | Digits n ->
          K.call
            (K.Member (K.call (K.Member (value, "toString")) [], "padStart"))
            [ K.Int n; K.Char '0' ])

let text (t : M.t) =
  K.function_
    ~about:(K.Doc (Service_texts.Docs.prose t))
    ~visibility:K.Public
    ~params:
      (List.map
         (fun (p : M.param) ->
           K.param
             (camel (M.words p.hole))
             (K.Type
                (match p.form with Text -> "String" | Digits _ -> "ULong")))
         t.params)
    ~returns:(K.Type "String") (camel t.words)
    (K.Same_line
       (match List.map (piece t) t.pieces with
       | first :: rest ->
           List.fold_left (fun sum e -> K.Binary (sum, K.Plus, e)) first rest
       | [] -> K.Str ""))

let declarations texts =
  [
    K.class_
      ~about:
        (K.Doc
           "The texts of the tables the services keep to that are filled, each \
            a function: its placeholders are its parameters, in the order they \
            appear, and it answers the text filled. A number a table states \
            the digits of, as an event file's, is written in them, with \
            leading zeros.")
      ~annotations:[ K.annotation "Generated" ]
      ~visibility:K.Public ~members:(List.map text texts) K.Object name;
  ]

let writer = __FILE__

(* kotlin/sdk/src/test/kotlin/xynolog/services/ServiceTextRows.kt, which
   ServiceTextsTest.kt reads: [Service_texts.Rows]. *)
let rows_path = "kotlin/sdk/src/test/kotlin/xynolog/services/ServiceTextRows.kt"

let rows_file texts =
  let module R = Service_texts.Rows in
  let plain, numbered = R.split texts in
  let call (t : M.t) =
    K.named_call ~layout:K.Inline
      (K.Member (K.Name name, camel t.words))
      (List.map
         (fun (p : M.param) ->
           ( camel (M.words p.hole),
             match R.given p with
             | `Text given -> K.Str given
             | `Number n ->
                 K.call
                   (K.Member (K.Int (int_of_string (R.digits n)), "toULong"))
                   [] ))
         t.params)
  in
  let row type_ (t : M.t) extra =
    K.named_call ~layout:K.Lines (K.Name type_)
      ([
         ("function", K.Str (camel t.words));
         ("table", K.Str t.table);
         ("place", K.call (K.Name "listOf") (List.map (fun s -> K.Str s) t.path));
       ]
      @ extra
      @ [ ("filled", call t) ])
  in
  let field about name type_ =
    K.param ~about:(K.Doc about)
      ~binding:(K.Bound { visibility = K.Default; mutable_ = false })
      name type_
  in
  let string_ = K.Type "String" in
  let common =
    [
      field "The function's name." "function" string_;
      field "The table's file under protocol/specs/src." "table" string_;
      field "The text's place there: each member's name or row's index." "place"
        (K.Generic ("List", [ string_ ]));
    ]
  in
  let filled = field "What the function answers." "filled" string_ in
  let data name about params =
    K.class_ ~about:(K.Doc about) ~visibility:K.Internal
      ~constructor:(K.constructor params) K.Data_class name
  in
  let all name type_ about rows =
    K.property ~about:(K.Doc about)
      ~type_:(K.Generic ("List", [ K.Type type_ ]))
      ~value:(K.Same_line (K.call ~layout:K.Lines (K.Name "listOf") rows))
      name
  in
  {
    Output.path = rows_path;
    text =
      K.text
        {
          banner = Banner.lines ~from_:Service_texts.Docs.from_ writer;
          file_annotations = [];
          package = "xynolog.services";
          imports = [];
          decls =
            [
              data "ServiceTextRow"
                "A text's function, called as `ServiceTextRows.ROWS` says."
                (common @ [ filled ]);
              data "NumberedServiceTextRow"
                "A text's function that takes a number, called as \
                 `ServiceTextRows.NUMBERED` says."
                (common
                @ [
                    field "The digits its number is given." "number" string_;
                    filled;
                  ]);
              K.class_ ~about:(K.Doc R.about) ~visibility:K.Internal
                ~members:
                  [
                    all "ROWS" "ServiceTextRow" "Each that takes no number."
                      (List.map (fun t -> row "ServiceTextRow" t []) plain);
                    all "NUMBERED" "NumberedServiceTextRow"
                      "Each that takes a number."
                      (List.map
                         (fun (t, digits) ->
                           row "NumberedServiceTextRow" t
                             [ ("number", K.Str digits) ])
                         numbered);
                  ]
                K.Object "ServiceTextRows";
            ];
        };
  }
