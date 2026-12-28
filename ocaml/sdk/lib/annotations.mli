type t

val of_model : [ `Annotation ] Models.t -> t
val body_source : t -> string option
val is_body_resolved : t -> bool
val target_source : t -> string
val target_selector : t -> Yojson.Safe.t option
val is_highlight : t -> bool
val is_reference : t -> bool
val is_assessment : t -> bool
val is_comment : t -> bool
val is_tag : t -> bool
val is_stub_reference : t -> bool
val is_resolved_reference : t -> bool
val comment_text : t -> string option
val text_quote_selector : Yojson.Safe.t -> Selector.text_quote_selector option

val text_position_selector :
  Yojson.Safe.t -> Selector.text_position_selector option

val svg_selector : Yojson.Safe.t -> Selector.svg_selector option
val fragment_selector : Yojson.Safe.t -> Selector.fragment_selector option
val exact_text : Yojson.Safe.t option -> string
val annotation_exact_text : t -> string
val entity_types : t -> string list
val tag_category : t -> string option
val tag_schema_id : t -> string option

type spanned = Text of string | Pdf of [ `AnchoredText ] Models.t
type span_refusal = Error_codes.Span_refusal.t
type span_refused_error = { code : span_refusal }

exception Span_refused of span_refused_error

val annotation_of_resource :
  created:string ->
  resource:Identifiers.Resource_id.t ->
  motivation:Enums.Motivation.t ->
  ?body:Yojson.Safe.t ->
  unit ->
  ([ `Annotation ] Models.t, Models.decode_error) result

val annotation_of_span :
  created:string ->
  resource:Identifiers.Resource_id.t ->
  motivation:Enums.Motivation.t ->
  ?body:Yojson.Safe.t ->
  spanned ->
  Records.Text_span.t ->
  ([ `Annotation ] Models.t, Models.decode_error) result

val reconcile :
  string -> Records.Quoted_text.t -> Records.Reconciled_span.t option

val locate_pdf :
  Records.Pdf_text_item.t list ->
  int ->
  int ->
  Records.Pdf_text_item.t list * Records.Pdf_coordinate.t list

val pdf_fragment : Records.Pdf_coordinate.t -> Selector.fragment_selector
(** The selector of a rectangle on a page of a PDF, for an annotation drawn
    there. {!pdf_rectangle} reads it back as the same rectangle. Raises
    [Invalid_argument] for a rectangle that no reader would find: one on a page
    below 1 or above 9007199254740991, or with a number that is not finite. *)

val pdf_rectangle :
  Selector.fragment_selector -> Records.Pdf_coordinate.t option
(** The rectangle on a page of a PDF that a selector finds. [None] where it
    finds none: a recording's selector, or one whose value lacks a [page] or a
    [viewrect] or has one that is none. What the selector conforms to is not
    read. *)

val text_under : Records.Anchored_text.t -> Records.Pdf_coordinate.t -> string
(** The text under a rectangle on a page of a PDF, for the quote of an
    annotation drawn there: the items at least half of which it covers, in the
    text's order, each whole. Between two of them stands the text's own white
    space, or one space for words the rectangle missed. Empty where it covers
    none, and then the annotation has no quote. Raises [Span_refused] when an
    item is no stretch of the text. *)
