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

let node_fields = function
  | Records.Knowledge_graph_nodes_item.GraphResourceNode
      { Records.Graph_resource_node.id; label; entity_types; _ } ->
      (id, label, entity_types)
  | Records.Knowledge_graph_nodes_item.GraphAnnotationNode
      { Records.Graph_annotation_node.id; label; entity_types; _ } ->
      (id, label, entity_types)

let once stated item = if List.mem item stated then stated else item :: stated

let is_citer citers id =
  List.exists (fun (citer : graph_citer) -> citer.resource_id = id) citers

let derive_views ~resource ?annotation (graph : Records.Knowledge_graph.t) =
  let main = Identifiers.Resource_id.to_string resource in
  let focal = Option.map Identifiers.Annotation_id.to_string annotation in
  let nodes = Hashtbl.create 16 in
  List.iter
    (fun node ->
      let id, label, entity_types = node_fields node in
      Hashtbl.replace nodes id (label, Option.value entity_types ~default:[]))
    graph.nodes;
  let named id = Option.value (Hashtbl.find_opt nodes id) ~default:(id, []) in
  (* Every annotation-of edge, wherever it stands: a citation stated before
     its annotation's is still one. *)
  let annotation_of = Hashtbl.create 16 in
  List.iter
    (fun (edge : Records.Knowledge_graph_edges_item.t) ->
      if edge.type_ = "annotation-of" then
        Hashtbl.replace annotation_of edge.source edge.target)
    graph.edges;
  let on_main id = Hashtbl.find_opt annotation_of id = Some main in
  let citation (edge : Records.Knowledge_graph_edges_item.t) =
    if edge.type_ = "cites" && edge.target = main then
      Hashtbl.find_opt annotation_of edge.source
    else None
  in
  let connection (edge : Records.Knowledge_graph_edges_item.t) :
      graph_connection =
    let resource_name, entity_types = named edge.target in
    {
      resource_id = edge.target;
      resource_name;
      entity_types;
      bidirectional = Option.value edge.bidirectional ~default:false;
    }
  in
  let read (connected, citers) (edge : Records.Knowledge_graph_edges_item.t) =
    match citation edge with
    | Some citing when is_citer citers citing -> (connected, citers)
    | Some citing ->
        let resource_name, _ = named citing in
        ( connected,
          ({ resource_id = citing; resource_name } : graph_citer) :: citers )
    | None when edge.source = main -> (connection edge :: connected, citers)
    | None -> (connected, citers)
  in
  let sibling stated = function
    | Records.Knowledge_graph_nodes_item.GraphAnnotationNode
        { Records.Graph_annotation_node.id; entity_types; _ }
      when Some id <> focal && on_main id ->
        List.fold_left once stated (Option.value entity_types ~default:[])
    | Records.Knowledge_graph_nodes_item.GraphAnnotationNode _
    | Records.Knowledge_graph_nodes_item.GraphResourceNode _ ->
        stated
  in
  let connected, citers = List.fold_left read ([], []) graph.edges in
  {
    connections = List.rev connected;
    cited_by = List.rev citers;
    cited_by_count = List.length citers;
    sibling_entity_types = List.rev (List.fold_left sibling [] graph.nodes);
  }
