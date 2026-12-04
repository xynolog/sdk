(* Each operation of the Archivist (archivist/openapi.json and its paths), in
   the document's order: its method, its path, a [{name}] for each parameter,
   which the caller fills, and the operation itself. Every writer of the
   archivist's routes reads them here. *)

type route = { method_ : string; path : string; operation : Openapi.operation }

let all (spec : Spec.t) =
  List.concat_map
    (fun (path, reference) ->
      let file, _ = Decode.resolve spec.ids reference in
      match List.assoc_opt file spec.path_items with
      | None ->
          Definitions.refuse "archivist/openapi.json names no path item %s" file
      | Some (item : Openapi.path_item) ->
          List.filter_map
            (fun (method_, operation) ->
              Option.map
                (fun operation -> { method_; path; operation })
                operation)
            [ ("GET", item.get); ("PUT", item.put); ("POST", item.post) ])
    spec.archivist.paths

(* How long a caller waits for the Archivist: each of its document's
   x-xynolog-limits, by the limit's name, in whole seconds, with what it is,
   the [about] the limit is named after the first clause of. Every writer of
   the Archivist's routes writes each beside them. A limit the document
   states that no wait here describes, or one described that it does not
   state, is refused. *)
type wait = { limit : string; seconds : int; about : string }

let described =
  [
    ("connectSeconds", "How long the Archivist is given to take a connection.");
    ( "readSeconds",
      "How long the Archivist is given for each part of an answer: for the \
       answer to begin once its request is sent whole, and for each next part. \
       No bound is put on a whole answer." );
  ]

let waits (spec : Spec.t) =
  let stated = spec.archivist.limits in
  List.iter
    (fun (limit, _) ->
      if not (List.mem_assoc limit described) then
        Definitions.refuse
          "archivist/openapi.json states x-xynolog-limits.%s, which no wait of \
           codegen/lib/archivist_routes.ml describes"
          limit)
    stated;
  List.map
    (fun (limit, about) ->
      match List.assoc_opt limit stated with
      | Some (Openapi.Count seconds) when seconds > 0 ->
          { limit; seconds; about }
      | _ ->
          Definitions.refuse
            "archivist/openapi.json states no x-xynolog-limits.%s of whole \
             seconds"
            limit)
    described
