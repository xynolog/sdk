(** The flat views of a knowledge graph's main resource: what it is connected
    to, which resources cite it, and the entity types of the other annotations
    on it. A pure reading of a graph the Librarian has already built, held by
    Protocol's derive-views case table (librarian/derive-views-cases.json) to
    the derivation the Librarian runs. *)

type graph_connection = {
  resource_id : string;
  resource_name : string;
  entity_types : string list;
  bidirectional : bool;
}

type graph_citer = { resource_id : string; resource_name : string }

type graph_views = {
  connections : graph_connection list;
  cited_by : graph_citer list;
  cited_by_count : int;
  sibling_entity_types : string list;
}

val derive_views :
  resource:Identifiers.Resource_id.t ->
  ?annotation:Identifiers.Annotation_id.t ->
  Records.Knowledge_graph.t ->
  graph_views
(** The views of [resource], read for the focal [annotation]. A citation
    resolves through the citing annotation's [annotation-of] edge, wherever the
    graph states it, never through an edge's type alone. *)
