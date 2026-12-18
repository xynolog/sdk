(* Generated from protocol/specs/src/librarian/messages.json; do not edit.
   Regenerate: make generate (codegen/lib/ocaml_sdk/table_module.ml) *)

type own_boot_refusal = { name : string; situation : string; refusal : string }

let own_boot_refusal_json (r : own_boot_refusal) =
  `Assoc
    (List.filter_map Fun.id
       [
         Option.Some ("name", (fun s -> `String s) r.name);
         Option.Some ("situation", (fun s -> `String s) r.situation);
         Option.Some ("refusal", (fun s -> `String s) r.refusal);
       ])

let own_boot_refusal_of_json :
    Yojson.Safe.t -> (own_boot_refusal, Fault.t) Stdlib.result =
  let open Table_codec in
  function
  | `Assoc members ->
      let* () = only [ "name"; "situation"; "refusal" ] members in
      let* v_name = required string "name" members in
      let* v_situation = required string "situation" members in
      let* v_refusal = required string "refusal" members in
      Ok
        ({ name = v_name; situation = v_situation; refusal = v_refusal }
          : own_boot_refusal)
  | _ -> malformed ""

type shared_boot_refusal = {
  name : string;
  situation : string;
  boot_refusal : string;
}

let shared_boot_refusal_json (r : shared_boot_refusal) =
  `Assoc
    (List.filter_map Fun.id
       [
         Option.Some ("name", (fun s -> `String s) r.name);
         Option.Some ("situation", (fun s -> `String s) r.situation);
         Option.Some ("bootRefusal", (fun s -> `String s) r.boot_refusal);
       ])

let shared_boot_refusal_of_json :
    Yojson.Safe.t -> (shared_boot_refusal, Fault.t) Stdlib.result =
  let open Table_codec in
  function
  | `Assoc members ->
      let* () = only [ "name"; "situation"; "bootRefusal" ] members in
      let* v_name = required string "name" members in
      let* v_situation = required string "situation" members in
      let* v_boot_refusal = required string "bootRefusal" members in
      Ok
        ({
           name = v_name;
           situation = v_situation;
           boot_refusal = v_boot_refusal;
         }
          : shared_boot_refusal)
  | _ -> malformed ""

type worker_messages_boot_item =
  | Own_boot_refusal of own_boot_refusal
  | Shared_boot_refusal of shared_boot_refusal

let worker_messages_boot_item_json = function
  | (Own_boot_refusal v : worker_messages_boot_item) -> own_boot_refusal_json v
  | (Shared_boot_refusal v : worker_messages_boot_item) ->
      shared_boot_refusal_json v

let worker_messages_boot_item_of_json :
    Yojson.Safe.t -> (worker_messages_boot_item, Fault.t) Stdlib.result =
  let open Table_codec in
  one_of
    [
      Members
        {
          required = [ "name"; "situation"; "refusal" ];
          stated = [ "name"; "situation"; "refusal" ];
          fixed = [];
          read =
            (fun json ->
              Result.map
                (fun v -> (Own_boot_refusal v : worker_messages_boot_item))
                ((record own_boot_refusal_of_json) "" json));
        };
      Members
        {
          required = [ "name"; "situation"; "bootRefusal" ];
          stated = [ "name"; "situation"; "bootRefusal" ];
          fixed = [];
          read =
            (fun json ->
              Result.map
                (fun v -> (Shared_boot_refusal v : worker_messages_boot_item))
                ((record shared_boot_refusal_of_json) "" json));
        };
    ]
    ""

type t = { comment : string; boot : worker_messages_boot_item list }

let t_json (r : t) =
  `Assoc
    (List.filter_map Fun.id
       [
         Option.Some ("$comment", (fun s -> `String s) r.comment);
         Option.Some
           ( "boot",
             (fun l -> `List (List.map worker_messages_boot_item_json l)) r.boot
           );
       ])

let t_of_json : Yojson.Safe.t -> (t, Fault.t) Stdlib.result =
  let open Table_codec in
  function
  | `Assoc members ->
      let* () = only [ "$comment"; "boot" ] members in
      let* v_comment = required string "$comment" members in
      let* v_boot =
        required
          (list (record worker_messages_boot_item_of_json))
          "boot" members
      in
      Ok ({ comment = v_comment; boot = v_boot } : t)
  | _ -> malformed ""

let table : t =
  ({
     comment =
       "The words of a Librarian's refusals to start on its document or its \
        environment (LIBRARIAN.md \194\167 Settings), word for word. A text's \
        `{name}` is filled as the row's `situation` says, and nothing else in \
        it varies. `boot` is each such refusal, written in \
        definitions/tables/service_environment/boot_refusals.ml's `line`, \
        once, to stderr, before the service exits with that table's \
        `exitCode`: a row that names `bootRefusal` is that table's refusal of \
        that name, its `{service}` `librarian` and its `{schema}` \
        `LibrarianConfig`; any other row is the Librarian's own. A refusal \
        names the member of the document that is refused, and never a variable \
        the document names: a secret written where its variable's name belongs \
        is a value found in the document.";
     boot =
       [
         (Shared_boot_refusal
            ({
               name = "unnamed";
               situation =
                 "Started without `--config <path>` or `--config=<path>` \
                  naming a path.";
               boot_refusal = "unnamed";
             }
              : shared_boot_refusal)
           : worker_messages_boot_item);
         (Shared_boot_refusal
            ({
               name = "unreadable";
               situation = "The path names no file the service can read.";
               boot_refusal = "unreadable";
             }
              : shared_boot_refusal)
           : worker_messages_boot_item);
         (Shared_boot_refusal
            ({
               name = "not-json";
               situation = "The file is not JSON.";
               boot_refusal = "not-json";
             }
              : shared_boot_refusal)
           : worker_messages_boot_item);
         (Own_boot_refusal
            ({
               name = "invalid";
               situation =
                 "The document is not a LibrarianConfig: `{path}` is the path \
                  as it was given, and `{reasons}` one line of \
                  definitions/tables/worker/messages.ml's `reasons`, for the \
                  first way it is not.";
               refusal =
                 "{path} is not a librarian configuration document \
                  (LibrarianConfig):\n\
                  {reasons}";
             }
              : own_boot_refusal)
           : worker_messages_boot_item);
         (Own_boot_refusal
            ({
               name = "graph-in-memory";
               situation = "A graph whose `type` is `memory`.";
               refusal =
                 "graph.type is memory: a graph held in the librarian's own \
                  memory is not the graph the Weaver writes";
             }
              : own_boot_refusal)
           : worker_messages_boot_item);
         (Own_boot_refusal
            ({
               name = "vectors-in-memory";
               situation = "A vector index whose `type` is `memory`.";
               refusal =
                 "vectors.type is memory: an index held in the librarian's own \
                  memory is not the index the Smelter writes";
             }
              : own_boot_refusal)
           : worker_messages_boot_item);
         (Own_boot_refusal
            ({
               name = "settle-too-long";
               situation =
                 "A `gather.settleTimeoutMs` that, with the milliseconds a \
                  gather can wait for the graph (LIBRARIAN.md \194\167 The \
                  knowledge graph), is not less than `heldJobStallMs` of \
                  definitions/tables/client/timing.ml: `{heldJobStallMs}` is \
                  that, `{graphWaitMs}` the wait for the graph, and `{bound}` \
                  the first less the second, each in decimal digits.";
               refusal =
                 "gather.settleTimeoutMs must be less than {bound}: with the \
                  {graphWaitMs} milliseconds a gather can wait for the graph, \
                  it is to end before a held job is called stalled \
                  (heldJobStallMs, {heldJobStallMs})";
             }
              : own_boot_refusal)
           : worker_messages_boot_item);
         (Own_boot_refusal
            ({
               name = "service-account-unset";
               situation =
                 "`XYNOLOG_OIDC_CLIENT_ID` or `XYNOLOG_OIDC_CLIENT_SECRET` is \
                  unset or empty: `{variable}` is the first of the two that \
                  is, in that order.";
               refusal =
                 "{variable} is not set in the librarian's environment: a \
                  librarian signs in as a service account";
             }
              : own_boot_refusal)
           : worker_messages_boot_item);
         (Own_boot_refusal
            ({
               name = "secret-unset";
               situation =
                 "A member of the document names a variable that is unset or \
                  empty: `{member}` is that member, `graph.passwordEnv`, \
                  `embedding.apiKeyEnv`, `vectors.tokenEnv`, \
                  `matcher.apiKeyEnv` or `gatherer.apiKeyEnv`.";
               refusal =
                 "{member} names a variable that is not set in the librarian's \
                  environment";
             }
              : own_boot_refusal)
           : worker_messages_boot_item);
         (Own_boot_refusal
            ({
               name = "api-key-unnamed";
               situation =
                 "An actor whose provider always takes a key \
                  (definitions/tables/inference/provider_keys.ml) names no \
                  variable for one by its `apiKeyEnv`: `{actor}` is the actor, \
                  `matcher` or `gatherer`, `{provider}` its provider, and \
                  `{refused}` definitions/tables/worker/messages.ml's \
                  `factory` row `key-required`.";
               refusal =
                 "{actor}.apiKeyEnv is not stated, and {actor}.engine.provider \
                  is {provider}: {refused}";
             }
              : own_boot_refusal)
           : worker_messages_boot_item);
         (Own_boot_refusal
            ({
               name = "catalogue-refused";
               situation =
                 "An actor whose client is made with what the model catalogue \
                  says of its model, where the file `modelCatalogue` names \
                  cannot be read or states nothing of the model: `{catalogue}` \
                  is `modelCatalogue`, `{actor}` the actor, `matcher` or \
                  `gatherer`, and `{refused}` \
                  definitions/tables/worker/messages.ml's `factory` row \
                  `catalogue-unreadable` or `catalogue-lacks-model`.";
               refusal =
                 "modelCatalogue names {catalogue}, which does not serve the \
                  {actor}: {refused}";
             }
              : own_boot_refusal)
           : worker_messages_boot_item);
         (Own_boot_refusal
            ({
               name = "provider-unmade";
               situation =
                 "An actor of a provider the implementation makes no client \
                  of: `{actor}` is the actor, `matcher` or `gatherer`, \
                  `{provider}` its provider, and `{refused}` \
                  definitions/tables/worker/messages.ml's `factory` row \
                  `not-made`.";
               refusal = "{actor}.engine.provider is {provider}: {refused}";
             }
              : own_boot_refusal)
           : worker_messages_boot_item);
       ];
   }
    : t)
