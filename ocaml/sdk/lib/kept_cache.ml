(* What a client keeps of the queries refresh.json marks persisted, for one
   person on one knowledge base: each query's entries, held as its persister
   types them, beside the live cache that holds every query's values as JSON
   under the live key. A query whose held entries changed owes a save until
   its document is written. *)

type query =
  | Query : {
      kept : ('key, 'value) Kept_queries.t;
      persister : ('key, 'value) Storage_persister.t;
      mutable held : ('key * 'value) list;
      mutable owed : bool;
    }
      -> query

type t = { queries : query list }

let make (persistence : Storage_persister.persistence) ~clock =
  {
    queries =
      List.map
        (fun (Kept_queries.Kept kept) ->
          let persister =
            Storage_persister.make ~storage:persistence.storage
              ~key:(Storage_persister.cache_key persistence kept.name)
              ~clock kept.key kept.value
          in
          Query
            {
              kept;
              persister;
              held = Storage_persister.load persister;
              owed = false;
            })
        Kept_queries.all;
  }

(* The entry key of a live key, for a query keyed by [witness]: a resource's
   query names it as the key's scope, an annotation's as its argument. *)
let entry_key : type key.
    key Storage_persister.key -> Live_query.key -> key option =
 fun witness (_, resource, argument) ->
  match witness with
  | Resource_id ->
      Option.bind resource (fun id ->
          Result.to_option (Identifiers.Resource_id.of_string id))
  | Annotation_id ->
      Option.bind argument (fun id ->
          Result.to_option (Identifiers.Annotation_id.of_string id))
  | Whole -> Some ()

let of_query t name =
  List.find_opt (fun (Query q) -> q.kept.name = name) t.queries

let keeps t name = Option.is_some (of_query t name)

let restore t ((name, _, _) as key) =
  Option.bind (of_query t name) (fun (Query q) ->
      Option.bind (entry_key q.kept.key key) (fun entry ->
          List.assoc_opt entry q.held)
      |> Option.map (fun value ->
          Yojson.Safe.from_string
            (Yojson.Raw.to_string (Storage_persister.json q.kept.value value))))

(* A live key's value changed: what its query holds changes with it. A value
   that is not its query's shape is held as none. *)
let note t ((name, _, _) as key) value =
  Option.iter
    (fun (Query q) ->
      Option.iter
        (fun entry ->
          let others = List.filter (fun (other, _) -> other <> entry) q.held in
          let read =
            Option.bind value (fun json ->
                Result.to_option
                  (Storage_persister.read q.kept.value
                     (Yojson.Raw.from_string (Yojson.Safe.to_string json))))
          in
          q.held <-
            (match read with
            | Some value -> others @ [ (entry, value) ]
            | None -> others);
          q.owed <- true)
        (entry_key q.kept.key key))
    (of_query t name)

let owed t = List.exists (fun (Query q) -> q.owed) t.queries

(* Writes the document of each query that owes a save. A write the storage
   refuses stays owed; what it raised is returned, each in the queries'
   order. *)
let write t =
  List.filter_map
    (fun (Query q) ->
      if not q.owed then None
      else
        match Storage_persister.save q.persister q.held with
        | () ->
            q.owed <- false;
            None
        | exception (Eio.Cancel.Cancelled _ as cancelled) -> raise cancelled
        | exception refusal -> Some refusal)
    t.queries
