module B = Bus_registry
module R = Records

let search client ?(options : R.Match_search_options.t option) resource
    reference_id context =
  Running.make (fun () ->
      Client_core.answer client B.Operations.match_search_requested
        (R.Match_search_request.to_json
           {
             resource_id = Identifiers.Resource_id.to_string resource;
             reference_id = Identifiers.Annotation_id.to_string reference_id;
             context;
             limit =
               Some
                 (Option.value
                    (Option.bind options (fun o -> o.limit))
                    ~default:Option_defaults.match_search_limit);
             use_semantic_scoring =
               Option.bind options (fun o -> o.use_semantic_scoring);
           })
        (Client_core.read Models.match_search_result
           R.Match_search_result.of_model))

let request_search client request correlation_id =
  Client_core.send client ~correlation_id B.Channels.match_search_requested
    (R.Match_search_request.to_json request)

let resources client ?(filters : R.Resource_search_filters.t option) search =
  let given read = Option.bind filters read in
  Client_core.query client
    ( Live_facts.Query.matched_resources,
      None,
      Some
        (Yojson.Raw.to_string
           (R.Match_resources_request.to_json
              {
                search;
                archived = given (fun f -> f.archived);
                entity_type = given (fun f -> f.entity_type);
                offset = given (fun f -> f.offset);
                limit = given (fun f -> f.limit);
              })) )
    (Client_core.read Models.match_resources_response
       R.Match_resources_response.of_model)
