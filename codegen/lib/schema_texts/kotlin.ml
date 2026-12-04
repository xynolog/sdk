(* Kotlin: kotlin/sdk/src/generated/kotlin/xynolog/SchemaTexts.kt, the object
   xynolog.SchemaTexts. A text by its [$id] is an entry of a read-only map, in
   the order the texts are derived. A class file holds a string constant of
   at most 65,535 bytes of modified UTF-8, so a text past [piece] bytes is
   held as literals of at most that many, cut between characters, and joined
   when the object is first used. *)

module K = Kotlin_syntax

let path = "kotlin/sdk/src/generated/kotlin/xynolog/SchemaTexts.kt"
let piece = 20_000

(* A character's length in modified UTF-8, as a class file holds it: NUL in
   two bytes, and one past U+FFFF as two surrogates of three bytes each. *)
let modified_length u =
  if u = 0 then 2
  else if u < 0x80 then 1
  else if u < 0x800 then 2
  else if u < 0x10000 then 3
  else 6

(* [text] cut between characters into pieces of at most [piece] bytes of
   modified UTF-8. *)
let pieces text =
  let rec cut start i size pieces =
    if i = String.length text then
      List.rev (String.sub text start (i - start) :: pieces)
    else
      let d = String.get_utf_8_uchar text i in
      if not (Uchar.utf_decode_is_valid d) then
        invalid_arg "Schema_texts.Kotlin: a text is no UTF-8";
      let length = modified_length (Uchar.to_int (Uchar.utf_decode_uchar d)) in
      let next = i + Uchar.utf_decode_length d in
      if size + length > piece then
        cut i next length (String.sub text start (i - start) :: pieces)
      else cut start next (size + length) pieces
  in
  cut 0 0 0 []

(* A text as one literal, or as its pieces joined. *)
let literal text =
  match pieces text with
  | [ whole ] -> K.Str whole
  | several ->
      K.call
        (K.Member
           ( K.call ~layout:K.Lines (K.Name "listOf")
               (List.map (fun p -> K.Str p) several),
             "joinToString" ))
        [ K.Str "" ]

let text (t : Model.t) =
  let generated = K.annotation "Generated" in
  let field name about type_ value =
    K.property
      ~about:(K.Doc (String.capitalize_ascii about))
      ~annotations:[ generated; K.annotation "JvmField" ]
      ~visibility:K.Public ~type_ ~value:(K.Below value) name
  in
  let str name about value =
    field name about (K.Type "String") (literal value)
  in
  let map name about pairs =
    field name about
      (K.Generic ("Map", [ K.Type "String"; K.Type "String" ]))
      (K.call ~layout:K.Lines (K.Name "mapOf")
         (List.map (fun (k, v) -> K.Binary (K.Str k, K.To, literal v)) pairs))
  in
  K.text
    {
      banner = Banner.lines ~from_:Model.from_ __FILE__;
      file_annotations = [];
      package = "xynolog";
      imports = [];
      decls =
        [
          K.class_
            ~about:
              (K.Doc
                 "The texts a service or the launcher validates against, each \
                  JSON as Protocol states it.")
            ~annotations:[ generated ] ~visibility:K.Public
            ~members:
              [
                str "GATEWAY_OPENAPI" Model.about_gateway t.gateway_openapi;
                str "ARCHIVIST_OPENAPI" Model.about_archivist
                  t.archivist_openapi;
                str "SERVICE_SCHEMAS" Model.about_services t.service_schemas;
                map "CONTROL_SCHEMAS" Model.about_control t.control_schemas;
                map "STACK_SCHEMAS" Model.about_stack t.stack_schemas;
                map "STACK_KIND_SCHEMAS" Model.about_stack_kinds t.stack_kinds;
              ]
            K.Object "SchemaTexts";
        ];
    }

let file t = { Output.path; text = text t }
