(* Generated from protocol/specs/src/service-telemetry/messages.json; do not edit.
   Regenerate: make generate (codegen/lib/case_data/ocaml.ml) *)

type service_telemetry_telemetry_services_item =
  | Archivist
  | Dispatcher
  | Gateway
  | Librarian
  | Smelter
  | Weaver
  | Worker

let service_telemetry_telemetry_services_item_value = function
  | (Archivist : service_telemetry_telemetry_services_item) -> "archivist"
  | (Dispatcher : service_telemetry_telemetry_services_item) -> "dispatcher"
  | (Gateway : service_telemetry_telemetry_services_item) -> "gateway"
  | (Librarian : service_telemetry_telemetry_services_item) -> "librarian"
  | (Smelter : service_telemetry_telemetry_services_item) -> "smelter"
  | (Weaver : service_telemetry_telemetry_services_item) -> "weaver"
  | (Worker : service_telemetry_telemetry_services_item) -> "worker"

let service_telemetry_telemetry_services_item_json v =
  `String (service_telemetry_telemetry_services_item_value v)

type log_level = Error | Warn | Info | Http | Debug

let log_level_value = function
  | (Error : log_level) -> "error"
  | (Warn : log_level) -> "warn"
  | (Info : log_level) -> "info"
  | (Http : log_level) -> "http"
  | (Debug : log_level) -> "debug"

let log_level_json v = `String (log_level_value v)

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

type t = {
  comment : string;
  services : service_telemetry_telemetry_services_item list;
  logged : smelter_messages_logged_item list;
}

let t_json (r : t) =
  `Assoc
    (List.filter_map Fun.id
       [
         Option.Some ("$comment", (fun s -> `String s) r.comment);
         Option.Some
           ( "services",
             (fun l ->
               `List (List.map service_telemetry_telemetry_services_item_json l))
               r.services );
         Option.Some
           ( "logged",
             (fun l -> `List (List.map smelter_messages_logged_item_json l))
               r.logged );
       ])

let table : t =
  ({
     comment =
       "The messages more than one service logs that a reader of its output \
        relies on, word for word: each service's own messages.ml in \
        definitions/tables/ holds the messages it alone logs. `services` is \
        each service that logs every row of `logged`. `logged` is each such \
        message, at its `level`, with the facts named in `fields`, each of the \
        form given, and the facts named in `carries` beside them. A field's \
        `{name}` is filled as the row's `situation` says, and nothing else in \
        it varies.";
     services =
       [
         (Librarian : service_telemetry_telemetry_services_item);
         (Smelter : service_telemetry_telemetry_services_item);
         (Weaver : service_telemetry_telemetry_services_item);
         (Worker : service_telemetry_telemetry_services_item);
       ];
     logged =
       [
         ({
            name = "confirmed";
            level = (Info : log_level);
            situation =
              "A knowledge base that answered `browse:kb-requested` with the \
               domain the service's document names for it, which the service \
               then serves (LIBRARIAN.md \194\167 Boot, SMELTER.md \194\167 \
               Boot, WEAVER.md \194\167 Boot, WORKER-SERVICE.md R1): \
               `{domain}` is that domain, and `{did}` the DID the knowledge \
               base names the service's agent by.";
            message = "Knowledge base confirmed";
            fields = [ ("domain", "{domain}"); ("did", "{did}") ];
            carries = [];
          }
           : smelter_messages_logged_item);
       ];
   }
    : t)
