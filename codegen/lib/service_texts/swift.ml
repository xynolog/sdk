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
