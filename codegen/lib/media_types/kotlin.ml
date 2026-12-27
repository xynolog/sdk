(* The media types as the Kotlin SDK reads them (xynolog.mediatypes): the
   registry's text sources and anchoring models, and each row's media type,
   extension, text source, anchoring and whether a person authors it and a
   generation writes it, as the hand-written MediaType holds them. [from_] is
   the registry's file. *)

module K = Kotlin_syntax
module T = Tables.Media_types_registry

let word_of vocabulary word =
  K.Member (K.Name vocabulary, Kotlin_sdk.Names.variant_of word)

(* A vocabulary of the registry as an enum of its words. *)
let vocabulary ~about name words =
  K.class_ ~about:(K.Doc about) ~visibility:K.Internal
    ~constructor:
      (K.constructor
         [
           K.param ~about:(K.Doc "The word as the registry spells it.")
             ~binding:(K.Bound { visibility = K.Default; mutable_ = false })
             "word" (K.Type "String");
         ])
    ~entries:
      (List.map
         (fun word ->
           K.entry ~args:[ K.Str word ] (Kotlin_sdk.Names.variant_of word))
         words)
    K.Enum_class name

let file ~from_ (t : T.t) =
  Kotlin_sdk.table ~from_ __FILE__ ~package:"xynolog.mediatypes"
    ~name:"MediaTypesTable" ~imports:[]
    [
      vocabulary "TextSource" t.text_source
        ~about:
          "Where a type's text comes from: decoded from its own bytes, derived \
           by reading them, or nowhere.";
      vocabulary "AnchoringModel" t.anchoring
        ~about:
          "How an annotation is anchored in a type: by character offsets, by \
           geometry, by time, or not at all.";
      K.property
        ~about:
          (K.Doc
             (Printf.sprintf "The registry, in its own order: %d media types."
                (List.length t.media_types)))
        ~visibility:K.Internal
        ~type_:(K.Generic ("List", [ K.Type "MediaType" ]))
        ~value:
          (K.Same_line
             (K.call ~layout:K.Lines (K.Name "listOf")
                (List.map
                   (fun (row : T.media_types_item) ->
                     K.call (K.Name "MediaType")
                       [
                         K.Str row.media_type;
                         K.Str row.extension;
                         word_of "TextSource" row.text_source;
                         word_of "AnchoringModel" row.anchoring;
                         K.Bool row.authorable;
                         K.Bool row.generatable;
                       ])
                   t.media_types)))
        "MEDIA_TYPES";
    ]
