(** The flat views of a knowledge graph's main resource: what it is connected
    to, which resources cite it, and the entity types of the other annotations
    on it. A pure reading of a graph the Librarian has already built, held by
    Protocol's derive-views case table (librarian/derive-views-cases.json) to
    the derivation the Librarian runs. *)

val derive_views :
  resource:Identifiers.Resource_id.t ->
  ?annotation:Identifiers.Annotation_id.t ->
  Records.Knowledge_graph.t ->
  Records.Knowledge_graph_views.t
(** The views of [resource], read for the focal [annotation]. A citation
    resolves through the citing annotation's [annotation-of] edge, wherever the
    graph states it, never through an edge's type alone. *)
