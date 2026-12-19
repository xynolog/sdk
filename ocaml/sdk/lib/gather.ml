module B = Bus_registry
module R = Records

let annotation client ?options resource annotation =
  Running.make (fun () ->
      Client_core.answer client B.Operations.gather_requested
        (R.Gather_annotation_request.to_json
           {
             annotation_id = Identifiers.Annotation_id.to_string annotation;
             resource_id = Identifiers.Resource_id.to_string resource;
             options;
           })
        (Client_core.read Models.gather_annotation_complete
           R.Gather_annotation_complete.of_model))

let resource client ?(options : R.Gather_resource_options.t option) resource =
  let given read = Option.bind options read in
  Client_core.answer client B.Operations.gather_resource_requested
    (R.Gather_resource_request.to_json
       {
         resource_id = Identifiers.Resource_id.to_string resource;
         options =
           {
             depth =
               Option.value
                 (given (fun o -> o.depth))
                 ~default:Option_defaults.gather_resource_depth;
             max_resources =
               Option.value
                 (given (fun o -> o.max_resources))
                 ~default:Option_defaults.gather_resource_max_resources;
             include_content =
               Option.value
                 (given (fun o -> o.include_content))
                 ~default:Option_defaults.gather_resource_include_content;
             include_summary =
               Option.value
                 (given (fun o -> o.include_summary))
                 ~default:Option_defaults.gather_resource_include_summary;
             exclude_entity_types =
               (match given (fun o -> o.exclude_entity_types) with
               | Some [] | None -> None
               | excluded -> excluded);
           };
       })
    (Client_core.read Models.gather_resource_complete (fun model ->
         (R.Gather_resource_complete.of_model model).response))

let referenced_by client ?(filters : R.Referenced_by_filters.t option) resource
    =
  let given read = Option.bind filters read in
  let resource_id = Identifiers.Resource_id.to_string resource in
  Client_core.query client
    ( Live_facts.Query.referenced_by,
      Some resource_id,
      Some
        (Yojson.Raw.to_string
           (R.Gather_referenced_by_request.to_json
              {
                resource_id;
                motivation = given (fun f -> f.motivation);
                offset = given (fun f -> f.offset);
                limit = given (fun f -> f.limit);
              })) )
    (Client_core.read Models.get_referenced_by_response
       R.Get_referenced_by_response.of_model)
