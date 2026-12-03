(* C#: csharp/sdk/src/Xynolog/Generated/ServiceTexts.g.cs, beside the tables
   (ServiceTables.g.cs): a method of ServiceTexts for each text, its
   placeholders its parameters, in the order they appear. *)

module C = Csharp_syntax

let path = "csharp/sdk/src/Xynolog/Generated/ServiceTexts.g.cs"
let pascal words = String.concat "" (List.map String.capitalize_ascii words)

let name hole =
  match Model.words hole with
  | [] -> invalid_arg "Service_texts.Csharp: a placeholder of no words"
  | first :: rest -> C.verbatim (first ^ pascal rest)

let piece (t : Model.t) = function
  | Placeholders.Literal text -> C.Str text
  | Hole hole -> (
      match
        (List.find (fun (p : Model.param) -> p.hole = hole) t.params).form
      with
      | Text -> C.Name (name hole)
      | Digits n ->
          C.Call
            ( C.Member (C.Name (name hole), "ToString"),
              [],
              [
                C.Arg (C.Str (Printf.sprintf "D%d" n));
                C.Arg
                  (C.Name
                     "global::System.Globalization.CultureInfo.InvariantCulture");
              ] ))

let text (t : Model.t) =
  C.Documented
    ( Docs.prose t,
      C.Method
        {
          modifiers = [ Public; Static ];
          returns = C.T "string";
          name = pascal t.words;
          params =
            List.map
              (fun (p : Model.param) ->
                {
                  C.by = `Value;
                  type_ =
                    C.T
                      (match p.form with
                      | Text -> "string"
                      | Digits _ -> "ulong");
                  name = name p.hole;
                })
              t.params;
          body =
            C.Arrow
              (match t.pieces with
              | [ Literal text ] -> C.Str text
              | [ Hole _ ] as pieces -> piece t (List.hd pieces)
              | pieces ->
                  C.Call
                    ( C.Name "global::System.String.Concat",
                      [],
                      List.map (fun p -> C.Arg (piece t p)) pieces ));
        } )

let file texts =
  {
    Output.path;
    text =
      C.text
        {
          header = Banner.lines ~from_:Docs.from_ __FILE__;
          nullable = false;
          usings = [];
          namespace = "Xynolog.Services";
          decls =
            [
              C.Type
                {
                  attributes = [];
                  modifiers = [ Public; Static ];
                  kind = Class;
                  name = "ServiceTexts";
                  generics = [];
                  params = None;
                  base = None;
                  body = Some (Spaced, List.map text texts);
                };
            ];
        };
  }

(* csharp/sdk/tests/Xynolog.Tests/Generated/ServiceTextRows.g.cs, which
   ServiceTextsTests.cs reads: [Rows]. *)
let rows_path = "csharp/sdk/tests/Xynolog.Tests/Generated/ServiceTextRows.g.cs"

let rows_file texts =
  let plain, numbered = Rows.split texts in
  let call (t : Model.t) =
    C.Call
      ( C.Name ("ServiceTexts." ^ pascal t.words),
        [],
        List.map
          (fun p ->
            C.Arg
              (match Rows.given p with
              | `Text given -> C.Str given
              | `Number n -> C.Int (int_of_string (Rows.digits n))))
          t.params )
  in
  let row (t : Model.t) extra =
    ( C.Str (pascal t.words),
      C.New
        {
          type_ = None;
          args =
            Some
              ([
                 C.Arg (C.Str t.table);
                 C.Arg
                   (C.Name
                      ("ServiceTables."
                      ^ Definitions.stem (Places.schema_of t.table)));
                 C.Arg (C.Collection (List.map (fun s -> C.Str s) t.path));
               ]
              @ extra
              @ [ C.Arg (call t) ]);
          init = None;
        } )
  in
  let param type_ name = { C.by = `Value; type_ = C.T type_; name } in
  let list = C.Generic ("IReadOnlyList", [ C.T "string" ]) in
  let common =
    [
      param "string" "Table";
      param "object" "Value";
      { C.by = `Value; type_ = list; name = "Place" };
    ]
  in
  let record name params =
    C.Type
      {
        attributes = [];
        modifiers = [ Internal; Sealed ];
        kind = Record;
        name;
        generics = [];
        params = Some params;
        base = None;
        body = None;
      }
  in
  let by_function name about type_ rows row =
    C.Documented
      ( about,
        C.Property
          {
            attributes = [];
            modifiers = [ Internal; Static ];
            type_ =
              C.Generic ("IReadOnlyDictionary", [ C.T "string"; C.T type_ ]);
            name;
            accessors = [ Get ];
            value =
              Some
                (C.New
                   {
                     type_ =
                       Some
                         (C.Generic ("Dictionary", [ C.T "string"; C.T type_ ]));
                     args = None;
                     init = Some (C.Keyed (List.map row rows));
                   });
          } )
  in
  let records =
    [
      record "ServiceTextRow" (common @ [ param "string" "Filled" ]);
      record "NumberedServiceTextRow"
        (common @ [ param "string" "Number"; param "string" "Filled" ]);
    ]
  in
  {
    Output.path = rows_path;
    text =
      C.text
        {
          header = Banner.lines ~from_:Docs.from_ __FILE__;
          nullable = false;
          usings = [ "System.Collections.Generic"; "Xynolog.Services" ];
          namespace = "Xynolog.Tests";
          decls =
            C.Type
              {
                attributes = [];
                modifiers = [ Internal; Static ];
                kind = Class;
                name = "ServiceTextRows";
                generics = [];
                params = None;
                base = None;
                body =
                  Some
                    ( Spaced,
                      [
                        by_function "Rows"
                          (Rows.about
                         ^ " Each that takes no number, by its function.")
                          "ServiceTextRow" plain (fun t -> row t []);
                        by_function "Numbered"
                          (Rows.about
                         ^ " Each that takes a number, by its function.")
                          "NumberedServiceTextRow" numbered (fun (t, digits) ->
                            row t [ C.Arg (C.Str digits) ]);
                      ] );
              }
            :: records;
        };
  }
