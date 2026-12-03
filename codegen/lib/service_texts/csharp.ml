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
