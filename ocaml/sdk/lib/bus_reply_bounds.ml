(* Generated from protocol/specs/src/bus/reply-bounds.json; do not edit.
   Regenerate: make generate (codegen/lib/ocaml_sdk/table_module.ml) *)

type by = { by : string }

let by_json (r : by) =
  `Assoc
    (List.filter_map Fun.id [ Option.Some ("by", (fun s -> `String s) r.by) ])

let by_of_json : Yojson.Safe.t -> (by, Fault.t) Stdlib.result =
  let open Table_codec in
  function
  | `Assoc members ->
      let* () = only [ "by" ] members in
      let* v_by = required string "by" members in
      Ok ({ by = v_by } : by)
  | _ -> malformed ""

type never = { never : string }

let never_json (r : never) =
  `Assoc
    (List.filter_map Fun.id
       [ Option.Some ("never", (fun s -> `String s) r.never) ])

let never_of_json : Yojson.Safe.t -> (never, Fault.t) Stdlib.result =
  let open Table_codec in
  function
  | `Assoc members ->
      let* () = only [ "never" ] members in
      let* v_never = required string "never" members in
      Ok ({ never = v_never } : never)
  | _ -> malformed ""

type grows = { grows : string }

let grows_json (r : grows) =
  `Assoc
    (List.filter_map Fun.id
       [ Option.Some ("grows", (fun s -> `String s) r.grows) ])

let grows_of_json : Yojson.Safe.t -> (grows, Fault.t) Stdlib.result =
  let open Table_codec in
  function
  | `Assoc members ->
      let* () = only [ "grows" ] members in
      let* v_grows = required string "grows" members in
      Ok ({ grows = v_grows } : grows)
  | _ -> malformed ""

type value_value = By of by | Never of never | Grows of grows

let value_value_json = function
  | (By v : value_value) -> by_json v
  | (Never v : value_value) -> never_json v
  | (Grows v : value_value) -> grows_json v

let value_value_of_json : Yojson.Safe.t -> (value_value, Fault.t) Stdlib.result
    =
  let open Table_codec in
  one_of
    [
      Members
        {
          required = [ "by" ];
          stated = [ "by" ];
          fixed = [];
          read =
            (fun json ->
              Result.map
                (fun v -> (By v : value_value))
                ((record by_of_json) "" json));
        };
      Members
        {
          required = [ "never" ];
          stated = [ "never" ];
          fixed = [];
          read =
            (fun json ->
              Result.map
                (fun v -> (Never v : value_value))
                ((record never_of_json) "" json));
        };
      Members
        {
          required = [ "grows" ];
          stated = [ "grows" ];
          fixed = [];
          read =
            (fun json ->
              Result.map
                (fun v -> (Grows v : value_value))
                ((record grows_of_json) "" json));
        };
    ]
    ""

type t = {
  comment : string;
  replies : (string * (string * value_value) list) list;
}

let t_json (r : t) =
  `Assoc
    (List.filter_map Fun.id
       [
         Option.Some ("$comment", (fun s -> `String s) r.comment);
         Option.Some
           ( "replies",
             (fun l ->
               `Assoc
                 (List.map
                    (fun (k, v) ->
                      ( k,
                        (fun l ->
                          `Assoc
                            (List.map (fun (k, v) -> (k, value_value_json v)) l))
                          v ))
                    l))
               r.replies );
       ])

let t_of_json : Yojson.Safe.t -> (t, Fault.t) Stdlib.result =
  let open Table_codec in
  function
  | `Assoc members ->
      let* () = only [ "$comment"; "replies" ] members in
      let* v_comment = required string "$comment" members in
      let* v_replies =
        required (assoc (assoc (record value_value_of_json))) "replies" members
      in
      Ok ({ comment = v_comment; replies = v_replies } : t)
  | _ -> malformed ""

let table : t =
  ({
     comment =
       "How large each answer on the bus can be. A bus message is bounded by \
        its question: an answer whose size follows a document or a collection \
        is read over HTTP. Every list or map an operation's reply carries is \
        bounded by its own schema (`maxItems`, `maxProperties`), or is named \
        here: `by` a member of the request (an array, so the answer is no \
        larger than what was asked, or an integer with a `maximum`), named by \
        the members it is within and its own, joined by dots; as one the \
        operation `never` states, saying why, where its reply's schema is \
        another operation's too; or as one that `grows`, saying with what. A \
        `grows` entry is an answer not yet bounded. Lists inside a resource's \
        descriptor or an annotation are the record's, bounded by the write \
        that made them, and are not walked. The compiler in compiler/ holds \
        the registry to this table both ways: a list it names that is gone or \
        bounded fails, and so does a reply's list it does not name.";
     replies =
       [
         ( "browse:resources-requested",
           [
             ( "response.resources",
               (Grows
                  ({
                     grows =
                       "with the knowledge base: a page whose `limit` states \
                        no maximum";
                   }
                    : grows)
                 : value_value) );
           ] );
         ( "browse:conversations-requested",
           [
             ( "response.conversations",
               (By ({ by = "limit" } : by) : value_value) );
           ] );
         ( "browse:annotation-history-requested",
           [
             ( "response.events",
               (Grows ({ grows = "with the annotation's history" } : grows)
                 : value_value) );
           ] );
         ( "browse:events-requested",
           [
             ( "response.events",
               (Grows
                  ({
                     grows =
                       "with the resource's history: the request's `limit` \
                        states no maximum";
                   }
                    : grows)
                 : value_value) );
           ] );
         ( "browse:entity-types-requested",
           [
             ( "response.entityTypes",
               (Grows
                  ({ grows = "with the knowledge base's entity types" } : grows)
                 : value_value) );
           ] );
         ( "browse:tag-schemas-requested",
           [
             ( "response.tagSchemas",
               (Grows
                  ({ grows = "with the knowledge base's tag schemas" } : grows)
                 : value_value) );
           ] );
         ( "browse:engines-requested",
           [
             ( "response.engines",
               (Grows ({ grows = "with the knowledge base's engines" } : grows)
                 : value_value) );
           ] );
         ( "browse:profiles-requested",
           [
             ( "response.profiles",
               (Grows
                  ({
                     grows =
                       "with whom the knowledge base knows by name, where the \
                        request states no `dids`";
                   }
                    : grows)
                 : value_value) );
           ] );
         ( "browse:directory-requested",
           [
             ( "response.entries",
               (Grows
                  ({ grows = "with one directory of the working tree" } : grows)
                 : value_value) );
           ] );
         ( "gather:requested",
           [
             ( "response.semanticContext.excludedEntityTypes",
               (Never
                  ({
                     never =
                       "since a gather around an annotation excludes no entity \
                        type";
                   }
                    : never)
                 : value_value) );
           ] );
         ( "gather:resource-requested",
           [
             ( "response.semanticContext.excludedEntityTypes",
               (By ({ by = "options.excludeEntityTypes" } : by) : value_value)
             );
           ] );
         ( "gather:referenced-by-requested",
           [
             ( "response.referencedBy",
               (By ({ by = "limit" } : by) : value_value) );
           ] );
         ( "gather:limits-requested",
           [
             ( "response.limits",
               (Grows
                  ({ grows = "with the engines the service holds a client for" }
                    : grows)
                 : value_value) );
           ] );
         ( "match:limits-requested",
           [
             ( "response.limits",
               (Grows
                  ({ grows = "with the engines the service holds a client for" }
                    : grows)
                 : value_value) );
           ] );
         ( "job:status-requested",
           [
             ( "response.metadata.completedUnits",
               (Grows
                  ({ grows = "with the units the job has finished" } : grows)
                 : value_value) );
             ( "response.metadata.unitCursors",
               (Grows ({ grows = "with the units the job has begun" } : grows)
                 : value_value) );
             ( "response.params.schema.tags",
               (Grows ({ grows = "with the tag schema's tags" } : grows)
                 : value_value) );
             ( "response.progress.completedItems",
               (Grows
                  ({ grows = "with the items the job has finished" } : grows)
                 : value_value) );
             ( "response.result.byCategory",
               (Grows ({ grows = "with the tagging job's categories" } : grows)
                 : value_value) );
           ] );
         ( "job:list-requested",
           [ ("response.jobs", (By ({ by = "limit" } : by) : value_value)) ] );
         ( "job:create",
           [
             ( "response.metadata.completedUnits",
               (Grows
                  ({ grows = "with the units the job has finished" } : grows)
                 : value_value) );
             ( "response.metadata.unitCursors",
               (Grows ({ grows = "with the units the job has begun" } : grows)
                 : value_value) );
             ( "response.params.schema.tags",
               (Grows ({ grows = "with the tag schema's tags" } : grows)
                 : value_value) );
             ( "response.progress.completedItems",
               (Grows
                  ({ grows = "with the items the job has finished" } : grows)
                 : value_value) );
             ( "response.result.byCategory",
               (Grows ({ grows = "with the tagging job's categories" } : grows)
                 : value_value) );
           ] );
         ( "job:ask",
           [
             ( "response.metadata.completedUnits",
               (Grows
                  ({ grows = "with the units the job has finished" } : grows)
                 : value_value) );
             ( "response.metadata.unitCursors",
               (Grows ({ grows = "with the units the job has begun" } : grows)
                 : value_value) );
             ( "response.params.schema.tags",
               (Grows ({ grows = "with the tag schema's tags" } : grows)
                 : value_value) );
             ( "response.progress.completedItems",
               (Grows
                  ({ grows = "with the items the job has finished" } : grows)
                 : value_value) );
             ( "response.result.byCategory",
               (Grows ({ grows = "with the tagging job's categories" } : grows)
                 : value_value) );
           ] );
         ( "job:claim",
           [
             ( "response.job.metadata.completedUnits",
               (Grows
                  ({ grows = "with the units the job has finished" } : grows)
                 : value_value) );
             ( "response.job.metadata.unitCursors",
               (Grows ({ grows = "with the units the job has begun" } : grows)
                 : value_value) );
             ( "response.job.params.schema.tags",
               (Grows ({ grows = "with the tag schema's tags" } : grows)
                 : value_value) );
             ( "response.job.progress.completedItems",
               (Grows
                  ({ grows = "with the items the job has finished" } : grows)
                 : value_value) );
             ( "response.context.semanticContext.excludedEntityTypes",
               (Never
                  ({
                     never =
                       "since a job's context is gathered around an \
                        annotation, which excludes no entity type";
                   }
                    : never)
                 : value_value) );
           ] );
         ( "job:take",
           [
             ( "response.job.metadata.completedUnits",
               (Grows
                  ({ grows = "with the units the job has finished" } : grows)
                 : value_value) );
             ( "response.job.metadata.unitCursors",
               (Grows ({ grows = "with the units the job has begun" } : grows)
                 : value_value) );
             ( "response.job.params.schema.tags",
               (Grows ({ grows = "with the tag schema's tags" } : grows)
                 : value_value) );
             ( "response.job.progress.completedItems",
               (Grows
                  ({ grows = "with the items the job has finished" } : grows)
                 : value_value) );
             ( "response.job.result.byCategory",
               (Grows ({ grows = "with the tagging job's categories" } : grows)
                 : value_value) );
             ( "response.context.semanticContext.excludedEntityTypes",
               (Never
                  ({
                     never =
                       "since a job's context is gathered around an \
                        annotation, which excludes no entity type";
                   }
                    : never)
                 : value_value) );
           ] );
         ( "job:settle",
           [
             ( "response.job.metadata.completedUnits",
               (Grows
                  ({ grows = "with the units the job has finished" } : grows)
                 : value_value) );
             ( "response.job.metadata.unitCursors",
               (Grows ({ grows = "with the units the job has begun" } : grows)
                 : value_value) );
             ( "response.job.params.schema.tags",
               (Grows ({ grows = "with the tag schema's tags" } : grows)
                 : value_value) );
             ( "response.job.progress.completedItems",
               (Grows
                  ({ grows = "with the items the job has finished" } : grows)
                 : value_value) );
             ( "response.job.result.byCategory",
               (Grows ({ grows = "with the tagging job's categories" } : grows)
                 : value_value) );
           ] );
         ( "job:cancel-requested",
           [
             ( "response.job.metadata.completedUnits",
               (Grows
                  ({ grows = "with the units the job has finished" } : grows)
                 : value_value) );
             ( "response.job.metadata.unitCursors",
               (Grows ({ grows = "with the units the job has begun" } : grows)
                 : value_value) );
             ( "response.job.params.schema.tags",
               (Grows ({ grows = "with the tag schema's tags" } : grows)
                 : value_value) );
             ( "response.job.progress.completedItems",
               (Grows
                  ({ grows = "with the items the job has finished" } : grows)
                 : value_value) );
             ( "response.job.result.byCategory",
               (Grows ({ grows = "with the tagging job's categories" } : grows)
                 : value_value) );
           ] );
         ( "job:register-workers",
           [
             ( "response.held",
               (Grows ({ grows = "with the account's workers" } : grows)
                 : value_value) );
           ] );
         ( "job:workers-requested",
           [
             ( "response.accounts",
               (Grows ({ grows = "with the accounts that take jobs" } : grows)
                 : value_value) );
           ] );
         ( "mark:commit",
           [
             ( "response.annotationIds",
               (By ({ by = "annotations" } : by) : value_value) );
           ] );
         ( "match:search-requested",
           [ ("response", (By ({ by = "limit" } : by) : value_value)) ] );
         ( "match:resources-requested",
           [
             ("response.resources", (By ({ by = "limit" } : by) : value_value));
           ] );
       ];
   }
    : t)
