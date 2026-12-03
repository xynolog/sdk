(* Go: go/servicetexts/texts_gen.go, beside the tables (package
   servicetables): a function for each text, its placeholders its
   parameters, in the order they appear. *)

module G = Go_syntax

let path = "go/servicetexts/texts_gen.go"
let pascal words = String.concat "" (List.map String.capitalize_ascii words)

(* Go's keywords, which no parameter may be named: such a one is written
   with an underscore after it. *)
let keywords =
  [
    "break";
    "case";
    "chan";
    "const";
    "continue";
    "default";
    "defer";
    "else";
    "fallthrough";
    "for";
    "func";
    "go";
    "goto";
    "if";
    "import";
    "interface";
    "map";
    "package";
    "range";
    "return";
    "select";
    "struct";
    "switch";
    "type";
    "var";
  ]

let name hole =
  match Model.words hole with
  | [] -> invalid_arg "Service_texts.Go: a placeholder of no words"
  | first :: rest ->
      let n = first ^ pascal rest in
      if List.mem n keywords then n ^ "_" else n

let piece (t : Model.t) = function
  | Placeholders.Literal text -> G.Quoted text
  | Hole hole -> (
      match
        (List.find (fun (p : Model.param) -> p.hole = hole) t.params).form
      with
      | Text -> G.Name (name hole)
      | Digits n ->
          G.Call
            ( G.Name "fmt.Sprintf",
              [ G.Quoted (Printf.sprintf "%%0%dd" n); G.Name (name hole) ] ))

let text (t : Model.t) =
  let fn = pascal t.words in
  G.Func
    {
      doc =
        G.prose
          (String.concat " "
             (List.filter (( <> ) "")
                [ fn ^ " fills " ^ Docs.place t; t.about ]));
      receiver = None;
      name = fn;
      params =
        List.map
          (fun (p : Model.param) ->
            ( name p.hole,
              G.Named
                (match p.form with Text -> "string" | Digits _ -> "uint64") ))
          t.params;
      results = Unnamed [ G.Named "string" ];
      body =
        G.Block
          [
            G.Return
              [
                (match List.map (piece t) t.pieces with
                | first :: rest ->
                    List.fold_left
                      (fun sum e -> G.Binary (sum, G.Add, e))
                      first rest
                | [] -> G.Quoted "");
              ];
          ];
    }

let file texts =
  let digits =
    List.exists
      (fun (t : Model.t) ->
        List.exists
          (fun (p : Model.param) ->
            match p.form with Digits _ -> true | Text -> false)
          t.params)
      texts
  in
  {
    Output.path;
    text =
      G.text
        {
          header =
            G.verbatim
              ("Code generated from " ^ Docs.from_
             ^ " — DO NOT EDIT.\n\nRegenerate: make generate ("
             ^ Banner.writer __FILE__ ^ ")");
          package = "servicetexts";
          imports = (if digits then [ [ "fmt" ] ] else []);
          decls = List.map text texts;
        };
  }
