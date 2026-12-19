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

type log_level = Error | Warn | Info | Http | Debug

let log_level_value = function
  | (Error : log_level) -> "error"
  | (Warn : log_level) -> "warn"
  | (Info : log_level) -> "info"
  | (Http : log_level) -> "http"
  | (Debug : log_level) -> "debug"

let log_level_json v = `String (log_level_value v)

let log_level_of_value = function
  | "error" -> Some (Error : log_level)
  | "warn" -> Some (Warn : log_level)
  | "info" -> Some (Info : log_level)
  | "http" -> Some (Http : log_level)
  | "debug" -> Some (Debug : log_level)
  | _ -> None

type smelter_messages_logged_item = {
  name : string;
  level : log_level;
  situation : string;
  message : string;
  fields : (string * string) list;
  carries : string list;
}

let smelter_messages_logged_item_json (r : smelter_messages_logged_item) =
  `Assoc
    (List.filter_map Fun.id
       [
         Option.Some ("name", (fun s -> `String s) r.name);
         Option.Some ("level", log_level_json r.level);
         Option.Some ("situation", (fun s -> `String s) r.situation);
         Option.Some ("message", (fun s -> `String s) r.message);
         Option.Some
           ( "fields",
             (fun l ->
               `Assoc (List.map (fun (k, v) -> (k, (fun s -> `String s) v)) l))
               r.fields );
         Option.Some
           ( "carries",
             (fun l -> `List (List.map (fun s -> `String s) l)) r.carries );
       ])

let smelter_messages_logged_item_of_json :
    Yojson.Safe.t -> (smelter_messages_logged_item, Fault.t) Stdlib.result =
  let open Table_codec in
  function
  | `Assoc members ->
      let* () =
        only
          [ "name"; "level"; "situation"; "message"; "fields"; "carries" ]
          members
      in
      let* v_name = required string "name" members in
      let* v_level = required (enum log_level_of_value) "level" members in
      let* v_situation = required string "situation" members in
      let* v_message = required string "message" members in
      let* v_fields = required (assoc string) "fields" members in
      let* v_carries = required (list string) "carries" members in
      Ok
        ({
           name = v_name;
           level = v_level;
           situation = v_situation;
           message = v_message;
           fields = v_fields;
           carries = v_carries;
         }
          : smelter_messages_logged_item)
  | _ -> malformed ""

type t = {
  comment : string;
  boot : worker_messages_boot_item list;
  logged : smelter_messages_logged_item list;
}

let t_json (r : t) =
  `Assoc
    (List.filter_map Fun.id
       [
         Option.Some ("$comment", (fun s -> `String s) r.comment);
         Option.Some
           ( "boot",
             (fun l -> `List (List.map worker_messages_boot_item_json l)) r.boot
           );
         Option.Some
           ( "logged",
             (fun l -> `List (List.map smelter_messages_logged_item_json l))
               r.logged );
       ])

let t_of_json : Yojson.Safe.t -> (t, Fault.t) Stdlib.result =
  let open Table_codec in
  function
  | `Assoc members ->
      let* () = only [ "$comment"; "boot"; "logged" ] members in
      let* v_comment = required string "$comment" members in
      let* v_boot =
        required
          (list (record worker_messages_boot_item_of_json))
          "boot" members
      in
      let* v_logged =
        required
          (list (record smelter_messages_logged_item_of_json))
          "logged" members
      in
      Ok ({ comment = v_comment; boot = v_boot; logged = v_logged } : t)
  | _ -> malformed ""

let table : t =
  ({
     comment =
       "The words of a Librarian's refusals to start on its document or its \
        environment (LIBRARIAN.md \194\167 Settings), and of the messages it \
        logs that a reader of its output relies on, word for word. A text's \
        `{name}` is filled as the row's `situation` says, and nothing else in \
        it varies. `boot` is each such refusal, written in \
        definitions/tables/service_environment/boot_refusals.ml's `line`, \
        once, to stderr, before the service exits with that table's \
        `exitCode`: a row that names `bootRefusal` is that table's refusal of \
        that name, its `{service}` `librarian` and its `{schema}` \
        `LibrarianConfig`; any other row is the Librarian's own. A refusal \
        names the member of the document that is refused, and never a variable \
        the document names: a secret written where its variable's name belongs \
        is a value found in the document. `logged` is each such message of its \
        own it logs, at its `level`, with the facts named in `fields`, each of \
        the form given, and the facts named in `carries` beside them. What \
        other services log too is stated once for all of them: `confirmed` in \
        definitions/tables/service_telemetry/messages.ml, and what a driver of \
        a model and a limits answer log in \
        definitions/tables/worker/messages.ml.";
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
         (Shared_boot_refusal
            ({
               name = "invalid";
               situation = "The document is not a LibrarianConfig.";
               boot_refusal = "invalid";
             }
              : shared_boot_refusal)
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
                  cannot be read, states nothing of the model, or names a \
                  least reasoning effort the provider has no level for: \
                  `{catalogue}` is `modelCatalogue`, `{actor}` the actor, \
                  `matcher` or `gatherer`, and `{refused}` \
                  definitions/tables/worker/messages.ml's `factory` row \
                  `catalogue-unreadable`, `catalogue-lacks-model` or \
                  `effort-unsendable`.";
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
                  of, or can make none of: `{actor}` is the actor, `matcher` \
                  or `gatherer`, `{provider}` its provider, and `{refused}` \
                  definitions/tables/worker/messages.ml's `factory` row \
                  `not-made` or `unready`.";
               refusal = "{actor}.engine.provider is {provider}: {refused}";
             }
              : own_boot_refusal)
           : worker_messages_boot_item);
       ];
     logged =
       [
         ({
            name = "request-malformed";
            level = (Error : log_level);
            situation =
              "A request whose payload is not its channel's (LIBRARIAN.md \
               \194\167 What it answers), answered or not: `{channel}` is the \
               channel, and `{fault}` the frame's first fault, in the words of \
               definitions/tables/client/fault_words.ml.";
            message = "A request that is not its channel's was not handled";
            fields = [ ("channel", "{channel}"); ("fault", "{fault}") ];
            carries = [];
          }
           : smelter_messages_logged_item);
         ({
            name = "signal-malformed";
            level = (Error : log_level);
            situation =
              "A signal it follows (definitions/tables/librarian/followed.ml) \
               whose payload is not its channel's: `{channel}` is the channel, \
               and `{fault}` the frame's first fault, in the words of \
               definitions/tables/client/fault_words.ml.";
            message = "A signal that is not its channel's was passed by";
            fields = [ ("channel", "{channel}"); ("fault", "{fault}") ];
            carries = [];
          }
           : smelter_messages_logged_item);
         ({
            name = "view-unread";
            level = (Warn : log_level);
            situation =
              "A view that only adds to an answer and cannot be read \
               (LIBRARIAN.md \194\167 What a failed read does): `{resourceId}` \
               is the resource it is the view of. `error` says why.";
            message =
              "A resource's view could not be read: the answer is made without \
               it";
            fields = [ ("resourceId", "{resourceId}") ];
            carries = [ "error" ];
          }
           : smelter_messages_logged_item);
         ({
            name = "profiles-unread";
            level = (Warn : log_level);
            situation =
              "A reply whose principals are to be named, where the profiles of \
               those it mentions cannot be read (LIBRARIAN.md \194\167 Names). \
               `error` says why.";
            message = "Profiles projection unreadable: this reply names no one";
            fields = [];
            carries = [ "error" ];
          }
           : smelter_messages_logged_item);
         ({
            name = "neighbours-from-views";
            level = (Info : log_level);
            situation =
              "A reference search (LIBRARIAN.md \194\167 Reference search) \
               that had neighbours the graph does not hold, or could not read, \
               and the views do, so that each is described from its view: \
               `{count}` is how many, in decimal digits.";
            message = "[graph lag] neighborhood candidates hydrated from view";
            fields = [ ("count", "{count}") ];
            carries = [];
          }
           : smelter_messages_logged_item);
         ({
            name = "vector-hits-from-views";
            level = (Info : log_level);
            situation =
              "A reference search (LIBRARIAN.md \194\167 Reference search) \
               that had resources the vector index answered the graph does not \
               hold, or could not read, and the views do, so that each is \
               described from its view: `{count}` is how many, in decimal \
               digits.";
            message = "[graph lag] semantic candidates hydrated from view";
            fields = [ ("count", "{count}") ];
            carries = [];
          }
           : smelter_messages_logged_item);
         ({
            name = "text-hits-from-views";
            level = (Info : log_level);
            situation =
              "A text search answered by meaning (LIBRARIAN.md \194\167 Text \
               search) that had resources on its page the graph does not hold, \
               or could not read, and the views do, so that each is described \
               from its view: `{count}` is how many, in decimal digits.";
            message = "[graph lag] text search hits hydrated from view";
            fields = [ ("count", "{count}") ];
            carries = [];
          }
           : smelter_messages_logged_item);
         ({
            name = "text-scores";
            level = (Debug : log_level);
            situation =
              "A text search the vector index answered (LIBRARIAN.md \194\167 \
               Text search): `{chunkHits}` is how many chunks it answered, \
               `{resources}` how many resources they are of, and \
               `{aboveFloor}` and `{belowFloor}` how many of those are kept \
               and are not, each in decimal digits. `topScore` and \
               `bottomScore` are the highest and the lowest score of those \
               resources, each null where there are none, and `floor` the \
               semantic floor: three numbers.";
            message = "Semantic score distribution of a text search";
            fields =
              [
                ("chunkHits", "{chunkHits}");
                ("resources", "{resources}");
                ("aboveFloor", "{aboveFloor}");
                ("belowFloor", "{belowFloor}");
              ];
            carries = [ "topScore"; "bottomScore"; "floor" ];
          }
           : smelter_messages_logged_item);
         ({
            name = "text-unanswered-by-meaning";
            level = (Warn : log_level);
            situation =
              "A text search whose embedding or whose read of the vector index \
               failed (LIBRARIAN.md \194\167 Text search). `reason` says why.";
            message =
              "A text search could not be answered by meaning, and is answered \
               as finding nothing";
            fields = [];
            carries = [ "reason" ];
          }
           : smelter_messages_logged_item);
         ({
            name = "graph-behind";
            level = (Warn : log_level);
            situation =
              "A gather of a resource the views hold, and the graph did not \
               come to hold within the wait for it (LIBRARIAN.md \194\167 The \
               two waits): `{resourceId}` is the resource, and \
               `{lastSequence}` the sequence number its view states, in \
               decimal digits.";
            message =
              "Gather degraded: the graph did not come to hold a resource its \
               view holds";
            fields =
              [
                ("resourceId", "{resourceId}");
                ("lastSequence", "{lastSequence}");
              ];
            carries = [];
          }
           : smelter_messages_logged_item);
         ({
            name = "index-unsettled";
            level = (Warn : log_level);
            situation =
              "A gather of a resource whose bytes the Smelter decided nothing \
               of within the settle bound (LIBRARIAN.md \194\167 The two \
               waits): `{resourceId}` is the resource.";
            message =
              "Gather degraded: no similar passages, the vector index did not \
               settle within the bound";
            fields = [ ("resourceId", "{resourceId}") ];
            carries = [];
          }
           : smelter_messages_logged_item);
         ({
            name = "citations-sought";
            level = (Debug : log_level);
            situation =
              "A request for what refers to a resource, before anything is \
               read (LIBRARIAN.md \194\167 What refers to a resource): \
               `{resourceId}` is the resource, and `{motivation}` the \
               motivation the request names, or `all` where it names none.";
            message = "Looking for annotations referencing resource";
            fields =
              [ ("resourceId", "{resourceId}"); ("motivation", "{motivation}") ];
            carries = [];
          }
           : smelter_messages_logged_item);
         ({
            name = "citing-from-view";
            level = (Info : log_level);
            situation =
              "A resource a page's annotations are on (LIBRARIAN.md \194\167 \
               What refers to a resource) that the graph does not hold, or \
               could not read, and the views do: `{resourceId}` is the \
               resource.";
            message =
              "A citing resource was read from its view: the graph does not \
               hold it";
            fields = [ ("resourceId", "{resourceId}") ];
            carries = [];
          }
           : smelter_messages_logged_item);
         ({
            name = "citing-undescribed";
            level = (Warn : log_level);
            situation =
              "A resource a page's annotations are on that neither the graph \
               nor a view that can be read describes, so that its entries \
               state no name (LIBRARIAN.md \194\167 What refers to a \
               resource): `{resourceId}` is the resource. Where its view could \
               not be read, `view-unread` is logged too.";
            message = "Referenced resource not found in graph or view";
            fields = [ ("resourceId", "{resourceId}") ];
            carries = [];
          }
           : smelter_messages_logged_item);
       ];
   }
    : t)
