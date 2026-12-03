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
