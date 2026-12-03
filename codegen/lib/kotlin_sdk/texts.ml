(* The texts of the services' tables that are filled ([Service_texts.Model]),
   as xynolog.services.ServiceTexts, beside the tables (ServiceTables): a
   function for each text, its placeholders its parameters, in the order
   they appear. *)

module K = Kotlin_syntax
module M = Service_texts.Model

let name = "ServiceTexts"
let pascal words = String.concat "" (List.map String.capitalize_ascii words)

let camel = function
  | [] -> invalid_arg "Kotlin_sdk.Texts: a name of no words"
  | first :: rest -> first ^ pascal rest

let piece (t : M.t) = function
  | Placeholders.Literal text -> K.Str text
  | Hole hole -> (
      let value = K.Name (camel (M.words hole)) in
      match (List.find (fun (p : M.param) -> p.hole = hole) t.params).form with
      | Text -> value
      | Digits n ->
          K.call
            (K.Member (K.call (K.Member (value, "toString")) [], "padStart"))
            [ K.Int n; K.Char '0' ])

let text (t : M.t) =
  K.function_
    ~about:(K.Doc (Service_texts.Docs.prose t))
    ~visibility:K.Public
    ~params:
      (List.map
         (fun (p : M.param) ->
           K.param
             (camel (M.words p.hole))
             (K.Type
                (match p.form with Text -> "String" | Digits _ -> "ULong")))
         t.params)
    ~returns:(K.Type "String") (camel t.words)
    (K.Same_line
       (match List.map (piece t) t.pieces with
       | first :: rest ->
           List.fold_left (fun sum e -> K.Binary (sum, K.Plus, e)) first rest
       | [] -> K.Str ""))

let declarations texts =
  [
    K.class_
      ~about:
        (K.Doc
           "The texts of the tables the services keep to that are filled, each \
            a function: its placeholders are its parameters, in the order they \
            appear, and it answers the text filled. A number a table states \
            the digits of, as an event file's, is written in them, with \
            leading zeros.")
      ~annotations:[ K.annotation "Generated" ]
      ~visibility:K.Public ~members:(List.map text texts) K.Object name;
  ]

let writer = __FILE__
