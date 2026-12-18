(* Generated from protocol/specs/src/service-telemetry/messages.json; do not edit.
   Regenerate: make generate (codegen/lib/ocaml_sdk/table_module.ml) *)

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

let service_telemetry_telemetry_services_item_of_value = function
  | "archivist" -> Some (Archivist : service_telemetry_telemetry_services_item)
  | "dispatcher" ->
      Some (Dispatcher : service_telemetry_telemetry_services_item)
  | "gateway" -> Some (Gateway : service_telemetry_telemetry_services_item)
  | "librarian" -> Some (Librarian : service_telemetry_telemetry_services_item)
  | "smelter" -> Some (Smelter : service_telemetry_telemetry_services_item)
  | "weaver" -> Some (Weaver : service_telemetry_telemetry_services_item)
  | "worker" -> Some (Worker : service_telemetry_telemetry_services_item)
  | _ -> None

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

let t_of_json : Yojson.Safe.t -> (t, Fault.t) Stdlib.result =
  let open Table_codec in
  function
  | `Assoc members ->
      let* () = only [ "$comment"; "services"; "logged" ] members in
      let* v_comment = required string "$comment" members in
      let* v_services =
        required
          (list (enum service_telemetry_telemetry_services_item_of_value))
          "services" members
      in
      let* v_logged =
        required
          (list (record smelter_messages_logged_item_of_json))
          "logged" members
      in
      Ok ({ comment = v_comment; services = v_services; logged = v_logged } : t)
  | _ -> malformed ""

let table : t =
  ({
     comment =
       "The messages more than one service logs that a reader of its output \
        relies on, word for word: each service's own messages.ml in \
        definitions/tables/ holds the messages it alone logs, and \
        definitions/tables/worker/messages.ml holds what the inference drivers \
        and a limits answer log, which a Worker service and a Librarian both \
        log. `services` is each service that logs every row of `logged`. \
        `logged` is each such message, at its `level`, with the facts named in \
        `fields`, each of the form given, and the facts named in `carries` \
        beside them. A field's `{name}` is filled as the row's `situation` \
        says, and nothing else in it varies.";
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
