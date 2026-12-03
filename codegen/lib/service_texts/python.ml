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
