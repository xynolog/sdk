(* Each case of Protocol's derive-views cases: the views read off a knowledge
   graph for its main resource, and for its focal annotation where a case
   states one, held to the views the case states. *)
module T = Xynolog.Protocol_data.Librarian_derive_views_cases

let librarian_derive_views_cases =
  Xynolog.Protocol_data.librarian_derive_views_cases Protocol_root.root

module Models = Xynolog.Models
module Identifiers = Xynolog.Identifiers
module Views = Xynolog.Knowledge_graph_views

let graph (row : T.cases_item) =
  match
    Models.decode Models.knowledge_graph (Yojson.Safe.to_string row.graph)
  with
  | Ok model -> Xynolog.Records.Knowledge_graph.of_model model
  | Error (Models.Invalid_json problem) ->
      Alcotest.failf "%s: %s" row.why problem
  | Error (Models.Invalid_payload fault) ->
      Alcotest.failf "%s: the graph is refused at %s" row.why fault.member

let resource (row : T.cases_item) =
  match Identifiers.Resource_id.of_string row.resource with
  | Ok resource -> resource
  | Error problem -> Alcotest.failf "%s: %s" row.why problem

let annotation (row : T.cases_item) =
  Option.map
    (fun annotation ->
      match Identifiers.Annotation_id.of_string annotation with
      | Ok annotation -> annotation
      | Error problem -> Alcotest.failf "%s: %s" row.why problem)
    row.annotation

let as_stated (views : Xynolog.Records.Knowledge_graph_views.t) :
    T.knowledge_graph_views =
  {
    connections =
      List.map
        (fun (connection : Xynolog.Records.Graph_connection.t) :
             T.graph_connection ->
          {
            resource_id = connection.resource_id;
            resource_name = connection.resource_name;
            entity_types = connection.entity_types;
            bidirectional = connection.bidirectional;
          })
        views.connections;
    cited_by =
      List.map
        (fun (citer : Xynolog.Records.Graph_citer.t) : T.graph_citer ->
          {
            resource_id = citer.resource_id;
            resource_name = citer.resource_name;
          })
        views.cited_by;
    cited_by_count = views.cited_by_count;
    sibling_entity_types = views.sibling_entity_types;
  }

let views (row : T.cases_item) () =
  let derived =
    Views.derive_views ~resource:(resource row) ?annotation:(annotation row)
      (graph row)
  in
  Alcotest.(check string)
    row.why
    (Yojson.Safe.pretty_to_string (T.knowledge_graph_views_json row.views))
    (Yojson.Safe.pretty_to_string
       (T.knowledge_graph_views_json (as_stated derived)))

let focal (row : T.cases_item) = Option.is_some row.annotation

let kinds () =
  let focused = List.exists focal librarian_derive_views_cases.cases in
  let unfocused = not (List.for_all focal librarian_derive_views_cases.cases) in
  Alcotest.(check bool) "a case with a focal annotation" true focused;
  Alcotest.(check bool) "a case without one" true unfocused

let () =
  Alcotest.run "derive_views_cases"
    [
      ("table", [ Alcotest.test_case "both kinds of case" `Quick kinds ]);
      ( "views",
        List.map
          (fun (row : T.cases_item) ->
            Alcotest.test_case row.why `Quick (views row))
          librarian_derive_views_cases.cases );
    ]
