(* Rust: rust/sdk/src/generated/service_texts.rs, which
   rust/sdk/src/service_texts.rs includes beside the tables
   (service_tables.rs): a function for each text, its placeholders its
   parameters, in the order they appear. *)

module R = Rust_syntax

let path = "rust/sdk/src/generated/service_texts.rs"
let snake words = String.concat "_" words

let param (p : Model.param) =
  let name = snake (Model.words p.hole) in
  match p.form with
  | Text -> R.Param (name, R.str_ty)
  | Digits _ -> R.Param (name, R.named "u64")

(* rustfmt keeps a literal whole, so a long one is written in pieces. *)
let width = 64

let piece (t : Model.t) = function
  | Placeholders.Literal text ->
      List.map (fun c -> R.Str c) (Docs.chunks ~width text)
  | Hole hole -> (
      let name = snake (Model.words hole) in
      match
        (List.find (fun (p : Model.param) -> p.hole = hole) t.params).form
      with
      | Text -> [ R.p name ]
      | Digits n ->
          [
            R.Ref_of
              (R.Macro ("format", [ R.Str (Printf.sprintf "{%s:0%d}" name n) ]));
          ])

let text (t : Model.t) =
  R.Fn
    (R.fn_ ~doc:(Docs.lines t) ~vis:Pub ~params:(List.map param t.params)
       ~ret:(R.named "String") (snake t.words)
       [
         R.Tail
           (match t.pieces with
           | [ Literal text ] when String.length text <= width ->
               R.Method (R.Str text, "to_owned", [])
           | pieces ->
               R.Method
                 (R.Array (List.concat_map (piece t) pieces), "concat", []));
       ])

let file texts =
  {
    Output.path;
    text =
      R.text
        ~header:(Banner.lines ~from_:Docs.from_ __FILE__)
        (List.concat_map (fun t -> [ text t; R.Blank ]) texts);
  }
