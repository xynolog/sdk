(* Swift: swift/sdk/Sources/Xynolog/Generated/ServiceTexts.swift, beside the
   tables (ServiceTables.swift): a function for each text, each placeholder
   a labelled parameter, in the order they appear. *)

module S = Swift_syntax

let path = "swift/sdk/Sources/Xynolog/Generated/ServiceTexts.swift"
let pascal words = String.concat "" (List.map String.capitalize_ascii words)

let camel = function
  | [] -> invalid_arg "Service_texts.Swift: a name of no words"
  | first :: rest -> first ^ pascal rest

let piece (t : Model.t) = function
  | Placeholders.Literal text -> S.String text
  | Hole hole -> (
      let value = S.Name (camel (Model.words hole)) in
      match
        (List.find (fun (p : Model.param) -> p.hole = hole) t.params).form
      with
      | Text -> value
      | Digits n ->
          S.Call
            ( S.Name "String",
              [
                {
                  label = Some "format";
                  value = S.String (Printf.sprintf "%%0%dlu" n);
                };
                { label = None; value };
              ] ))

let text (t : Model.t) =
  ( S.Blank,
    {
      S.doc = Docs.lines t;
      modifiers = [ "public" ];
      body =
        S.Func
          {
            name = camel t.words;
            generics = [];
            params =
              List.map
                (fun (p : Model.param) ->
                  {
                    S.label = None;
                    name = camel (Model.words p.hole);
                    type_ =
                      S.Named
                        (match p.form with
                        | Text -> "String"
                        | Digits _ -> "UInt");
                    default = None;
                  })
                t.params;
            async = false;
            throws = false;
            result = Some (S.Named "String");
            body =
              {
                layout = S.Lines;
                stmts =
                  [
                    S.Return
                      (Some
                         (match t.pieces with
                         | [ Literal text ] -> S.String text
                         | pieces ->
                             S.Call
                               ( S.Member
                                   ( S.Array
                                       (S.Inline, List.map (piece t) pieces),
                                     "joined" ),
                                 [] )));
                  ];
              };
          };
    } )

let file texts =
  {
    Output.path;
    text =
      S.print
        {
          banner = Banner.lines ~from_:Docs.from_ __FILE__;
          imports = [ { S.module_ = "Foundation"; testable = false } ];
          decls = List.map text texts;
        };
  }

(* swift/sdk/Tests/XynologTests/Generated/ServiceTextRows.swift, which
   ServiceTextsTests.swift reads: [Rows]. *)
let rows_path = "swift/sdk/Tests/XynologTests/Generated/ServiceTextRows.swift"

let rows_file texts =
  let plain, numbered = Rows.split texts in
  let arg label value = { S.label = Some label; value } in
  let call (t : Model.t) =
    S.Call
      ( S.Name (camel t.words),
        List.map
          (fun (p : Model.param) ->
            arg
              (camel (Model.words p.hole))
              (match Rows.given p with
              | `Text given -> S.String given
              | `Number n -> S.Int (int_of_string (Rows.digits n))))
          t.params )
  in
  let row type_ (t : Model.t) extra =
    S.Call
      ( S.Name type_,
        [
          arg "function" (S.String (camel t.words));
          arg "table" (S.String t.table);
          arg "place"
            (S.Array (S.Inline, List.map (fun s -> S.String s) t.path));
        ]
        @ extra
        @ [ arg "filled" (call t) ] )
  in
  let field doc name =
    {
      S.doc = [ doc ];
      modifiers = [];
      body =
        S.Property
          { var = false; name; type_ = Some (S.Named "String"); value = None };
    }
  in
  let common =
    [
      field "The function's name." "function";
      field "The table's file under protocol/specs/src." "table";
      {
        S.doc = [ "The text's place there: each member's name or row's index." ];
        modifiers = [];
        body =
          S.Property
            {
              var = false;
              name = "place";
              type_ = Some (S.Array_of (S.Named "String"));
              value = None;
            };
      };
    ]
  in
  let filled = field "What the function answers." "filled" in
  let struct_ name doc members =
    ( S.Blank,
      {
        S.doc = [ doc ];
        modifiers = [];
        body =
          S.Struct
            {
              name;
              generics = [];
              inherits = [ S.Named "Sendable" ];
              layout = S.Lines;
              members;
            };
      } )
  in
  let all name type_ doc rows =
    ( S.Blank,
      {
        S.doc = [ doc ];
        modifiers = [];
        body =
          S.Property
            {
              var = false;
              name;
              type_ = Some (S.Array_of (S.Named type_));
              value = Some (S.Array (S.Lines, rows));
            };
      } )
  in
  {
    Output.path = rows_path;
    text =
      S.print
        {
          banner = Banner.lines ~from_:Docs.from_ __FILE__;
          imports = [ { S.module_ = "Xynolog"; testable = false } ];
          decls =
            [
              struct_ "ServiceTextRow"
                "A text's function, called as `serviceTextRows` says."
                (common @ [ filled ]);
              struct_ "NumberedServiceTextRow"
                "A text's function that takes a number, called as \
                 `numberedServiceTextRows` says."
                (common
                @ [ field "The digits its number is given." "number"; filled ]);
              all "serviceTextRows" "ServiceTextRow"
                (Rows.about ^ " Each that takes no number.")
                (List.map (fun t -> row "ServiceTextRow" t []) plain);
              all "numberedServiceTextRows" "NumberedServiceTextRow"
                (Rows.about ^ " Each that takes a number.")
                (List.map
                   (fun (t, digits) ->
                     row "NumberedServiceTextRow" t
                       [ arg "number" (S.String digits) ])
                   numbered);
            ];
        };
  }
