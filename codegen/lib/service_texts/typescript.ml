(* TypeScript: typescript/core/src/service-texts.ts, beside the tables
   (service-tables.ts): a function for each text, taking its placeholders as
   the members of one object, so a call that leaves one out or names one the
   text has not fails its type check. *)

module S = Typescript_syntax

let path = "typescript/core/src/service-texts.ts"

let camel = function
  | [] -> ""
  | first :: rest ->
      first ^ String.concat "" (List.map String.capitalize_ascii rest)

(* The parameter each function takes its placeholders in. *)
let placeholders = "placeholders"

let piece (t : Model.t) = function
  | Placeholders.Literal text -> S.Text text
  | Hole hole -> (
      let value = S.Member (S.Name placeholders, camel (Model.words hole)) in
      match
        (List.find (fun (p : Model.param) -> p.hole = hole) t.params).form
      with
      | Text -> S.Hole value
      | Digits n ->
          S.Hole
            (S.Call
               ( S.Member (S.Call (S.Name "String", [ value ]), "padStart"),
                 [ S.Int n; S.Str "0" ] )))

let text (t : Model.t) =
  S.Function
    {
      about =
        [
          Doc_prose
            (List.map
               (fun w -> Text.Words w)
               (List.filter (( <> ) "") [ t.about; Docs.place t ]));
        ];
      export = true;
      name = camel t.words;
      params =
        (match t.params with
        | [] -> []
        | params ->
            [
              {
                S.name = placeholders;
                type_ =
                  T_object
                    ( Inline,
                      List.map
                        (fun (p : Model.param) ->
                          S.member ~readonly:true
                            (S.Ident (camel (Model.words p.hole)))
                            (T_name
                               (match p.form with
                               | Text -> "string"
                               | Digits _ -> "number")))
                        params );
              };
            ]);
      returns = T_name "string";
      body =
        [
          S.Return
            (match t.pieces with
            | [ Literal text ] -> S.Str text
            | pieces -> S.Template (List.map (piece t) pieces));
        ];
    }

let file texts =
  {
    Output.path;
    text =
      S.text
        {
          banner = Banner.typescript_lines ~authority:[ Docs.from_ ] __FILE__;
          body = List.map text texts;
        };
  }

(* typescript/core/src/__tests__/service-text-rows.ts, which
   service-texts.test.ts reads: [Rows]. *)
let rows_path = "typescript/core/src/__tests__/service-text-rows.ts"

let rows_file texts =
  let plain, numbered = Rows.split texts in
  let call (t : Model.t) =
    S.Call
      ( S.Name (camel t.words),
        match t.params with
        | [] -> []
        | params ->
            [
              S.Object
                {
                  layout = Inline;
                  entries =
                    List.map
                      (fun (p : Model.param) ->
                        S.entry
                          (S.Ident (camel (Model.words p.hole)))
                          (match Rows.given p with
                          | `Text given -> S.Str given
                          | `Number n -> S.Int (int_of_string (Rows.digits n))))
                      params;
                };
            ] )
  in
  let row (t : Model.t) extra =
    S.element
      (S.Object
         {
           layout = Rows;
           entries =
             [
               S.entry (S.Ident "function") (S.Str (camel t.words));
               S.entry (S.Ident "table") (S.Str t.table);
               S.entry (S.Ident "place")
                 (S.Array (List.map (fun s -> S.element (S.Str s)) t.path));
             ]
             @ extra
             @ [ S.entry (S.Ident "filled") (call t) ];
         })
  in
  let str = S.T_name "string" in
  let member about name type_ =
    S.member ~about:[ Doc about ] ~readonly:true (S.Ident name) type_
  in
  let common =
    [
      member "The function's name." "function" str;
      member "The table's file under protocol/specs/src." "table" str;
      member "The text's place there: each member's name or row's index."
        "place" (S.T_readonly (S.T_array str));
    ]
  in
  let filled = member "What the function answers." "filled" str in
  {
    Output.path = rows_path;
    text =
      S.text
        {
          banner = Banner.typescript_lines ~authority:[ Docs.from_ ] __FILE__;
          body =
            [
              S.Import
                {
                  type_only = false;
                  names = List.map (fun (t : Model.t) -> camel t.words) texts;
                  from = "../service-texts";
                };
              S.Interface
                {
                  about = [ Doc "A text's function, called as `ROWS` says." ];
                  export = true;
                  name = "Row";
                  members = common @ [ filled ];
                };
              S.Interface
                {
                  about =
                    [
                      Doc
                        "A text's function that takes a number, called as \
                         `NUMBERED` says.";
                    ];
                  export = true;
                  name = "Numbered";
                  members =
                    common
                    @ [
                        member "The digits its number is given." "number" str;
                        filled;
                      ];
                };
              S.const
                ~about:[ Doc (Rows.about ^ " Each that takes no number.") ]
                ~annotation:(S.T_readonly (S.T_array (S.T_name "Row"))) "ROWS"
                (S.Array (List.map (fun t -> row t []) plain));
              S.const
                ~about:[ Doc (Rows.about ^ " Each that takes a number.") ]
                ~annotation:(S.T_readonly (S.T_array (S.T_name "Numbered")))
                "NUMBERED"
                (S.Array
                   (List.map
                      (fun (t, digits) ->
                        row t [ S.entry (S.Ident "number") (S.Str digits) ])
                      numbered));
            ];
        };
  }
