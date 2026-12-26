(* Generated from protocol/specs/src/weaver/messages.json; do not edit.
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
       "The words of the Weaver's refusals to start and of the messages it \
        logs that a reader of its output relies on (WEAVER.md), word for word. \
        `boot` is each refusal to start whose words are stated, written in \
        definitions/tables/service_environment/boot_refusals.ml's `line`, \
        once, to stderr, before the service exits with that table's \
        `exitCode`: a row that names `bootRefusal` is that table's refusal of \
        that name, its `{service}` `weaver` and its `{schema}` `WeaverConfig`. \
        A refusal to start with no row here is the implementation's to word. \
        `logged` is each message of its own it logs, at its `level`, with the \
        facts named in `fields`, each of the form given, and the facts named \
        in `carries` beside them. A field's `{name}` is filled as the row's \
        `situation` says, and nothing else in it varies. A message other \
        services log too, such as `confirmed`, is \
        definitions/tables/service_telemetry/messages.ml's. Reconcile's \
        divergence has a row for each `reason` it gives, and a resource or a \
        conversation that differs in several ways is logged once, with one of \
        them.";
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
               situation = "The document is not a WeaverConfig.";
               boot_refusal = "invalid";
             }
              : shared_boot_refusal)
           : worker_messages_boot_item);
         (Shared_boot_refusal
            ({
               name = "no-service-account";
               situation =
                 "`XYNOLOG_OIDC_CLIENT_ID` or `XYNOLOG_OIDC_CLIENT_SECRET` is \
                  unset or empty.";
               boot_refusal = "no-service-account";
             }
              : shared_boot_refusal)
           : worker_messages_boot_item);
         (Shared_boot_refusal
            ({
               name = "unset";
               situation =
                 "The variable `graph.passwordEnv` names is unset or empty.";
               boot_refusal = "unset";
             }
              : shared_boot_refusal)
           : worker_messages_boot_item);
       ];
     logged =
       [
         ({
            name = "frame-unrecorded";
            level = (Error : log_level);
            situation =
              "A frame on a channel of the record that carries no recorded \
               event (WEAVER.md \194\167 What it follows): `{channel}` is the \
               channel. `error` says why it carries none.";
            message =
              "A frame on a channel of the record is not a recorded event";
            fields = [ ("channel", "{channel}") ];
            carries = [ "error" ];
          }
           : smelter_messages_logged_item);
         ({
            name = "divergent-missing-node";
            level = (Warn : log_level);
            situation =
              "A resource of the catalog that the graph does not have \
               (WEAVER.md \194\167 Reconcile), before it is healed: \
               `{resourceId}` is the resource.";
            message = "Reconcile divergence: healing from the record";
            fields =
              [ ("resourceId", "{resourceId}"); ("reason", "missing-node") ];
            carries = [];
          }
           : smelter_messages_logged_item);
         ({
            name = "divergent-archived-mismatch";
            level = (Warn : log_level);
            situation =
              "A resource of the catalog whose archived flag in the graph is \
               not the record's (WEAVER.md \194\167 Reconcile), before it is \
               healed: `{resourceId}` is the resource.";
            message = "Reconcile divergence: healing from the record";
            fields =
              [
                ("resourceId", "{resourceId}"); ("reason", "archived-mismatch");
              ];
            carries = [];
          }
           : smelter_messages_logged_item);
         ({
            name = "divergent-entity-types-mismatch";
            level = (Warn : log_level);
            situation =
              "A resource of the catalog whose entity types in the graph are \
               not the record's (WEAVER.md \194\167 Reconcile), before it is \
               healed: `{resourceId}` is the resource.";
            message = "Reconcile divergence: healing from the record";
            fields =
              [
                ("resourceId", "{resourceId}");
                ("reason", "entity-types-mismatch");
              ];
            carries = [];
          }
           : smelter_messages_logged_item);
         ({
            name = "divergent-annotation-set-mismatch";
            level = (Warn : log_level);
            situation =
              "A resource of the catalog of which the graph and the record do \
               not hold the same annotations (WEAVER.md \194\167 Reconcile), \
               before it is healed: `{resourceId}` is the resource.";
            message = "Reconcile divergence: healing from the record";
            fields =
              [
                ("resourceId", "{resourceId}");
                ("reason", "annotation-set-mismatch");
              ];
            carries = [];
          }
           : smelter_messages_logged_item);
         ({
            name = "divergent-annotation-creator-unrecorded";
            level = (Warn : log_level);
            situation =
              "A resource of the catalog with an annotation in the graph whose \
               creator the record does not state (WEAVER.md \194\167 \
               Reconcile), before it is healed: `{resourceId}` is the \
               resource.";
            message = "Reconcile divergence: healing from the record";
            fields =
              [
                ("resourceId", "{resourceId}");
                ("reason", "annotation-creator-unrecorded");
              ];
            carries = [];
          }
           : smelter_messages_logged_item);
         ({
            name = "divergent-annotation-content-mismatch";
            level = (Warn : log_level);
            situation =
              "A resource of the catalog with an annotation in the graph that \
               is not what the graph is to hold of the record's (WEAVER.md \
               \194\167 Reconcile), before it is healed: `{resourceId}` is the \
               resource.";
            message = "Reconcile divergence: healing from the record";
            fields =
              [
                ("resourceId", "{resourceId}");
                ("reason", "annotation-content-mismatch");
              ];
            carries = [];
          }
           : smelter_messages_logged_item);
         ({
            name = "divergent-missing-conversation";
            level = (Warn : log_level);
            situation =
              "A conversation of the knowledge base that the graph does not \
               have (WEAVER.md \194\167 Reconcile), before it is healed: \
               `{conversationId}` is the conversation.";
            message = "Reconcile divergence: healing from the record";
            fields =
              [
                ("conversationId", "{conversationId}");
                ("reason", "missing-conversation");
              ];
            carries = [];
          }
           : smelter_messages_logged_item);
         ({
            name = "divergent-conversation-turns-mismatch";
            level = (Warn : log_level);
            situation =
              "A conversation of the knowledge base of which the graph and the \
               record do not hold the same turns, each after the same one and \
               with the same message (WEAVER.md \194\167 Reconcile), before it \
               is healed: `{conversationId}` is the conversation.";
            message = "Reconcile divergence: healing from the record";
            fields =
              [
                ("conversationId", "{conversationId}");
                ("reason", "conversation-turns-mismatch");
              ];
            carries = [];
          }
           : smelter_messages_logged_item);
         ({
            name = "divergent-conversation-given-mismatch";
            level = (Warn : log_level);
            situation =
              "A conversation of the knowledge base in which the graph and the \
               record do not say a model was given the same texts (WEAVER.md \
               \194\167 Reconcile), before it is healed: `{conversationId}` is \
               the conversation.";
            message = "Reconcile divergence: healing from the record";
            fields =
              [
                ("conversationId", "{conversationId}");
                ("reason", "conversation-given-mismatch");
              ];
            carries = [];
          }
           : smelter_messages_logged_item);
         ({
            name = "rebuild-malformed";
            level = (Error : log_level);
            situation =
              "A `weave:rebuild` whose payload is not its channel's (WEAVER.md \
               \194\167 Rebuild): `{fault}` is the payload's first fault, in \
               the words TRANSPORT-CONTRACT.md \194\167 Identity says a fault \
               in.";
            message = "A weave:rebuild that is no rebuild command was passed by";
            fields = [ ("error", "{fault}") ];
            carries = [];
          }
           : smelter_messages_logged_item);
       ];
   }
    : t)
